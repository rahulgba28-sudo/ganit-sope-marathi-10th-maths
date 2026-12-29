import 'dart:math' as math;
import '../models/curriculum.dart';

class TeacherReply {
  final String text;
  final String speechText;
  final String mood; // teaching | happy | thinking | celebrate
  final List<String> steps;
  final String? formula;
  final String? visualType;
  final Map<String, dynamic>? visualData;
  final String? imageAsset;
  final String? chapterId;
  final List<String> suggestions;

  const TeacherReply({
    required this.text,
    required this.speechText,
    this.mood = 'teaching',
    this.steps = const [],
    this.formula,
    this.visualType,
    this.visualData,
    this.imageAsset,
    this.chapterId,
    this.suggestions = const [],
  });
}

class TeacherEngine {
  final Curriculum curriculum;

  TeacherEngine(this.curriculum);

  static String toSpeechMarathi(String s) {
    return s
        .replaceAll('²', ' वर्ग ')
        .replaceAll('³', ' घन ')
        .replaceAll('√', ' वर्गमूळ ')
        .replaceAll('π', ' पाय ')
        .replaceAll('θ', ' थीटा ')
        .replaceAll('Δ', ' डेल्टा ')
        .replaceAll('±', ' अधिक किंवा वजा ')
        .replaceAll('⊥', ' लंब ')
        .replaceAll('||', ' समांतर ')
        .replaceAll('∠', ' कोन ')
        .replaceAll('×', ' गुणिले ')
        .replaceAll('÷', ' भागिले ')
        .replaceAll('−', ' वजा ')
        .replaceAll('⇒', ' म्हणजेच ')
        .replaceAll('•', ' ')
        .replaceAll('|', ' ');
  }

  TeacherReply greet() {
    return const TeacherReply(
      text:
          'नमस्कार विद्यार्थी मित्र! मी आरव सर — तुमचे गणित सोपे करणारे शिक्षक.\n'
          'तुम्हाला कोणताही प्रश्न, शंका किंवा प्रकरण समजून घ्यायचे असेल तर मला थेट बोलून (🎤) किंवा टाईप करून विचारा! '
          'मी तुम्हाला फळ्यावर आकृती व पायऱ्यांसह समजावून सांगेन.',
      speechText:
          'नमस्कार विद्यार्थी मित्र! मी आरव सर. तुम्हाला कोणतीही शंका असेल तर मला थेट बोलून किंवा टाईप करून विचारा. मी तुम्हाला आकृती आणि पायऱ्यांसह समजावून सांगेन.',
      mood: 'happy',
      visualType: 'number_line',
      visualData: {'a': -3, 'b': 5, 'res': 2},
      suggestions: [
        '-7 + 4 समजावून सांगा',
        '2x + 5 = 13 सोडवा',
        'पायथागोरस 9 12',
        'GST 1000 18%',
        'sin 30 किती?',
        'वर्गसमीकरण शिकवा',
      ],
    );
  }

  TeacherReply teachStep(Chapter ch, int stepIndex) {
    final totalConcepts = ch.concepts.length;
    final totalExamples = ch.workedExamples.length;
    final section = curriculum.sectionById(ch.sectionId);

    // 0: Intro + real-life image
    if (stepIndex == 0) {
      final rl = ch.realLife;
      return TeacherReply(
        text:
            'चला, आपण "${ch.title}" हे प्रकरण अगदी शून्यापासून शिकूया!\n'
            '${rl != null ? "${rl.headline}\n${rl.whyUse}" : ch.whyLearn}\n\n'
            'समजले का हे का महत्त्वाचे आहे?',
        speechText: toSpeechMarathi(
            'चला आपण ${ch.title} हे प्रकरण शून्यापासून शिकूया. ${rl?.whyUse ?? ch.whyLearn} समजले का?'),
        mood: 'happy',
        imageAsset: rl?.image,
        visualType: rl != null ? 'image' : ch.diagramType,
        chapterId: ch.id,
        visualData: {'accent': section.colorValue},
        suggestions: ['हो समजले, पुढे शिकवा', 'आकृती दाखवा', 'चाचणी घ्या'],
      );
    }

    // 1..totalConcepts: Concepts
    if (stepIndex <= totalConcepts) {
      final c = ch.concepts[stepIndex - 1];
      return TeacherReply(
        text:
            'मुद्दा $stepIndex/${ch.concepts.length}: ${c.title}\n\n'
            '${c.simpleExplanation}\n\n'
            'लक्षात ठेवायची युक्ती: ${c.analogy}',
        speechText: toSpeechMarathi(
            'मुद्दा $stepIndex. ${c.title}. ${c.simpleExplanation} लक्षात ठेवायची युक्ती: ${c.analogy}'),
        mood: 'teaching',
        formula: c.formula,
        steps: c.symbolMeanings,
        visualType: ch.diagramType,
        visualData: {'accent': section.colorValue},
        chapterId: ch.id,
        suggestions: ['हो समजले, पुढे शिकवा', 'सोपे उदाहरण द्या', 'मला एक शंका आहे'],
      );
    }

    // Worked Examples
    final exIdx = stepIndex - totalConcepts - 1;
    if (exIdx < totalExamples) {
      final ex = ch.workedExamples[exIdx];
      return TeacherReply(
        text:
            'छान! आता एक खरे उदाहरण सोडवूया: ${ex.title}\n'
            'प्रश्न: ${ex.problem}\n\n'
            'फळ्यावरील प्रत्येक पायरी शांतपणे पहा. शेवटी उत्तर: ${ex.answer}',
        speechText: toSpeechMarathi(
            'आता एक उदाहरण सोडवूया. ${ex.problem}. अंतिम उत्तर आहे ${ex.answer}.'),
        mood: 'teaching',
        steps: [...ex.steps, 'अंतिम उत्तर: ${ex.answer}'],
        visualType: ch.diagramType,
        chapterId: ch.id,
        suggestions: ['हो समजले, पुढे शिकवा', 'याची चाचणी घ्या', 'आणखी एक उदाहरण?'],
      );
    }

    // Complete!
    return TeacherReply(
      text:
          'शाब्बास! तुम्ही "${ch.title}" हे संपूर्ण प्रकरण माझ्यासोबत शिकून पूर्ण केले! 🎉\n'
          'आता खालील "पूर्ण प्रकरण उघडा" बटण दाबून सराव चाचणी द्या किंवा कोणतीही शंका विचारा!',
      speechText:
          'शाब्बास! तुम्ही ${ch.title} हे संपूर्ण प्रकरण शिकून पूर्ण केले. आता सराव चाचणी द्या!',
      mood: 'celebrate',
      imageAsset: ch.realLife?.image,
      visualType: ch.diagramType,
      chapterId: ch.id,
      suggestions: ['दुसरे प्रकरण शिकवा', '1/2 + 1/4 सोडवा', 'पायथागोरस 6 8'],
    );
  }

  TeacherReply answerDoubt(String rawInput) {
    final q = rawInput.trim();
    if (q.isEmpty) return greet();
    final low = q.toLowerCase();

    // Normalize minus signs & multiplication symbols
    final norm = q
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('×', '*')
        .replaceAll('x', '*')
        .replaceAll('÷', '/');

    // 1. Simple greeting
    if (RegExp(r'^(hi|hello|namaskar|namaste|नमस्कार|हॅलो|हाय)', caseSensitive: false).hasMatch(low)) {
      return const TeacherReply(
        text: 'नमस्कार! मी आरव सर आहे. तुम्ही कोणते गणित, सूत्र किंवा प्रकरण समजून घेऊ इच्छिता? मला बिनधास्त विचारा!',
        speechText: 'नमस्कार! मी आरव सर आहे. तुम्ही कोणते गणित किंवा प्रकरण समजून घेऊ इच्छिता?',
        mood: 'happy',
        suggestions: ['-7 + 4 समजावून सांगा', '2x + 5 = 13 सोडवा', 'समरूपता शिकवा', 'GST 1000 18%'],
      );
    }

    // 2. GST calculator doubt (e.g. "GST 1000 18%" or "1000 वर 18% GST")
    if (low.contains('gst') || low.contains('जीएसटी') || low.contains('कर')) {
      final nums = _extractNumbers(q);
      if (nums.length >= 2) {
        final a = nums[0], b = nums[1];
        final amt = a >= b ? a : b;
        final rate = a >= b ? b : a;
        final gst = amt * rate / 100;
        final half = gst / 2;
        final total = amt + gst;
        return TeacherReply(
          text:
              'बघा, GST काढणे किती सोपे आहे! ₹$amt वर $rate% GST लागल्यास केंद्र (CGST) आणि राज्य (SGST) सरकारमध्ये तो निम्मा-निम्मा वाटला जातो.',
          speechText:
              'रुपये ${amt.toStringAsFixed(0)} वर ${rate.toStringAsFixed(0)} टक्के जीएसटी म्हणजे ${gst.toStringAsFixed(2)} रुपये. यात केंद्र आणि राज्याचा प्रत्येकी ${half.toStringAsFixed(2)} रुपये वाटा आहे. एकूण बिल ${total.toStringAsFixed(2)} रुपये होईल.',
          mood: 'celebrate',
          formula: 'GST = करपात्र किंमत × (दर / 100)',
          steps: [
            'करपात्र किंमत = ₹${amt.toStringAsFixed(2)}',
            'GST ($rate%) = $amt × $rate ÷ 100 = ₹${gst.toStringAsFixed(2)}',
            'CGST (${rate / 2}%) = ₹${half.toStringAsFixed(2)} (केंद्र सरकार)',
            'SGST (${rate / 2}%) = ₹${half.toStringAsFixed(2)} (राज्य सरकार)',
            'एकूण देय बिल = ₹$amt + ₹${gst.toStringAsFixed(2)} = ₹${total.toStringAsFixed(2)}',
          ],
          visualType: 'gst_split',
          visualData: {'rate': rate, 'half': half, 'amt': amt, 'total': total},
          imageAsset: 'assets/images/reallife_money.jpg',
          chapterId: 'p1_ch4',
          suggestions: ['GST 500 5%', 'अर्थनियोजन शिकवा', 'दुसरा प्रश्न विचारा'],
        );
      }
      return _chapterExplain('p1_ch4');
    }

    // 3. Pythagoras doubt (e.g. "पायथागोरस 9 12" or "कर्ण 6 8")
    if (low.contains('pyth') ||
        low.contains('पायथागोरस') ||
        low.contains('कर्ण') ||
        low.contains('hypotenuse')) {
      final nums = _extractNumbers(q);
      if (nums.length >= 2) {
        final a = nums[0].abs(), b = nums[1].abs();
        final c2 = a * a + b * b;
        final c = math.sqrt(c2);
        final cStr = c == c.roundToDouble() ? '${c.toInt()}' : c.toStringAsFixed(2);
        return TeacherReply(
          text:
              'छान प्रश्न! काटकोन त्रिकोणात 90° कोनासमोरच्या बाजूला "कर्ण" म्हणतात. बाजू $a व $b असताना कर्ण $cStr येतो!',
          speechText:
              'बाजू $a आणि $b असल्यास कर्णाचा वर्ग येतो ${c2.toStringAsFixed(0)}. त्याचे वर्गमूळ काढल्यावर कर्ण येतो $cStr.',
          mood: 'celebrate',
          formula: 'कर्ण² = बाजू₁² + बाजू₂²',
          steps: [
            'बाजू₁ = $a, बाजू₂ = $b',
            'कर्ण² = $a² + $b² = ${_fmt(a * a)} + ${_fmt(b * b)} = ${_fmt(c2)}',
            'दोन्ही बाजूंचे वर्गमूळ घेऊन: कर्ण = √${_fmt(c2)} = $cStr',
          ],
          visualType: 'pythagoras',
          visualData: {'a': a, 'b': b, 'c': cStr},
          imageAsset: 'assets/images/reallife_ladder_pyth.jpg',
          chapterId: 'p2_ch2',
          suggestions: ['पायथागोरस 3 4', 'त्रिकूट म्हणजे काय?', 'पायथागोरसचे प्रमेय शिकवा'],
        );
      }
      return _chapterExplain('p2_ch2');
    }

    // 4. Trigonometry quick values (sin 30, cos 45, tan 60...)
    final trigMatch = RegExp(r'(sin|cos|tan|cosec|sec|cot)\s*(\d+)', caseSensitive: false).firstMatch(low);
    if (trigMatch != null) {
      final fn = trigMatch.group(1)!.toLowerCase();
      final deg = int.tryParse(trigMatch.group(2)!) ?? 0;
      const table = {
        'sin': {0: '0', 30: '1/2', 45: '1/√2', 60: '√3/2', 90: '1'},
        'cos': {0: '1', 30: '√3/2', 45: '1/√2', 60: '1/2', 90: '0'},
        'tan': {0: '0', 30: '1/√3', 45: '1', 60: '√3', 90: 'अपरिभाषित'},
        'cosec': {0: 'अपरिभाषित', 30: '2', 45: '√2', 60: '2/√3', 90: '1'},
        'sec': {0: '1', 30: '2/√3', 45: '√2', 60: '2', 90: 'अपरिभाषित'},
        'cot': {0: 'अपरिभाषित', 30: '√3', 45: '1', 60: '1/√3', 90: '0'},
      };
      final val = table[fn]?[deg];
      if (val != null) {
        return TeacherReply(
          text: '$fn $deg° ची अचूक किंमत आहे: $val!\nलक्षात ठेवा सोपी युक्ती: "सक-लक-सल" (sin = स/क, cos = ल/क, tan = स/ल).',
          speechText: toSpeechMarathi('$fn $deg अंशाची अचूक किंमत आहे $val.'),
          mood: 'celebrate',
          formula: '$fn $deg° = $val',
          steps: [
            'काटकोन त्रिकोणात θ = $deg° समजा.',
            'sin = समोरील / कर्ण | cos = लगतची / कर्ण | tan = समोरील / लगतची',
            'म्हणून $fn $deg° = $val',
          ],
          visualType: 'trig_triangle',
          visualData: {'deg': deg},
          imageAsset: 'assets/images/reallife_tower_trig.jpg',
          chapterId: 'p2_ch6',
          suggestions: ['cos 60 किती?', 'tan 45 किती?', 'त्रिकोणमिती शिकवा'],
        );
      }
    }

    // 5. Linear equation in one variable: ax + b = c (e.g., "2x + 5 = 13", "3x - 4 = 11")
    final linMatch = RegExp(
      r'^\s*([+-]?\d*\.?\d*)\s*[a-zA-Z]\s*([+-]\s*\d+\.?\d*)?\s*=\s*([+-]?\d+\.?\d*)',
    ).firstMatch(q.replaceAll('−', '-'));
    if (linMatch != null && !q.contains('²') && !q.contains('^2') && !q.toLowerCase().contains('y')) {
      final aRaw = linMatch.group(1) ?? '';
      final a = aRaw.isEmpty || aRaw == '+'
          ? 1.0
          : (aRaw == '-' ? -1.0 : (double.tryParse(aRaw) ?? 1.0));
      final bStr = (linMatch.group(2) ?? '0').replaceAll(' ', '');
      final b = double.tryParse(bStr) ?? 0.0;
      final c = double.tryParse(linMatch.group(3)!) ?? 0.0;
      if (a != 0) {
        final rhs = c - b;
        final x = rhs / a;
        final opp = b >= 0 ? '− ${_fmt(b)}' : '+ ${_fmt(b.abs())}';
        return TeacherReply(
          text:
              'हा "पक्षांतर" नियमाचा अगदी सोपा प्रश्न आहे! "=" चिन्ह पूल समजा — पूल ओलांडताना संख्या चिन्ह बदलते.',
          speechText:
              'पक्षांतर नियमाने ${b.abs()} पलीकडे नेल्यास उजवीकडे ${_fmt(rhs)} येते. नंतर ${_fmt(a)} ने भागल्यावर उत्तर x बरोबर ${_fmt(x)} मिळते.',
          mood: 'celebrate',
          formula: 'पक्षांतर:  + ↔ −   |   × ↔ ÷',
          steps: [
            'दिलेले समीकरण: ${_fmt(a)}x ${b >= 0 ? "+ ${_fmt(b)}" : "− ${_fmt(b.abs())}"} = ${_fmt(c)}',
            '${b >= 0 ? "+${_fmt(b)}" : "−${_fmt(b.abs())}"} पलीकडे न्या ⇒ ${_fmt(a)}x = ${_fmt(c)} $opp = ${_fmt(rhs)}',
            'दोन्ही बाजूंना ${_fmt(a)} ने भागा ⇒ x = ${_fmt(rhs)} ÷ ${_fmt(a)} = ${_fmt(x)}',
            'पडताळा: डावी बाजू = ${_fmt(a)}(${_fmt(x)}) ${b >= 0 ? "+ ${_fmt(b)}" : "− ${_fmt(b.abs())}"} = ${_fmt(c)} ✔',
          ],
          visualType: 'balance_scale',
          visualData: {'a': a, 'b': b, 'c': c, 'x': x},
          chapterId: 'f5',
          suggestions: ['3x - 4 = 11 सोडवा', 'बेसिक बीजगणित शिकवा', 'दुसरा प्रश्न'],
        );
      }
    }

    // 6. Simple fraction addition/subtraction (e.g., "1/2 + 1/4")
    final fracMatch = RegExp(r'(\d+)\s*/\s*(\d+)\s*([+\-])\s*(\d+)\s*/\s*(\d+)').firstMatch(norm);
    if (fracMatch != null) {
      final n1 = int.parse(fracMatch.group(1)!);
      final d1 = int.parse(fracMatch.group(2)!);
      final op = fracMatch.group(3)!;
      final n2 = int.parse(fracMatch.group(4)!);
      final d2 = int.parse(fracMatch.group(5)!);
      if (d1 != 0 && d2 != 0) {
        final num = op == '+' ? (n1 * d2 + n2 * d1) : (n1 * d2 - n2 * d1);
        final den = d1 * d2;
        final g = _gcd(num.abs(), den);
        final sn = num ~/ g;
        final sd = den ~/ g;
        return TeacherReply(
          text:
              'अपूर्णांक म्हणजे भाकरीचे समान तुकडे! छेद वेगळे असतील तर तिरपा गुणाकार करा — कधीच थेट छेद जोडू नका!',
          speechText:
              'तिरपा गुणाकार करून उत्तर मिळते $sn छेद $sd.',
          mood: 'celebrate',
          formula: 'a/b $op c/d = (ad $op bc) / (bd)',
          steps: [
            'दिलेले गणित: $n1/$d1 $op $n2/$d2',
            'अंश (तिरपा गुणाकार): ($n1 × $d2) $op ($n2 × $d1) = ${n1 * d2} $op ${n2 * d1} = $num',
            'छेद: $d1 × $d2 = $den',
            'संक्षिप्त रूप: $num/$den = $sn/$sd',
          ],
          visualType: 'fraction_bar',
          visualData: {'n1': n1, 'd1': d1, 'n2': n2, 'd2': d2, 'sn': sn, 'sd': sd},
          imageAsset: 'assets/images/reallife_kitchen_fractions.jpg',
          chapterId: 'f3',
          suggestions: ['2/3 + 1/4 सोडवा', 'अपूर्णांक शिकवा', 'दशांश म्हणजे काय?'],
        );
      }
    }

    // 7. Square root (e.g., "√144" or "वर्गमूळ 72")
    if (q.contains('√') || low.contains('वर्गमूळ') || low.contains('sqrt')) {
      final nums = _extractNumbers(q);
      if (nums.isNotEmpty && nums.first >= 0) {
        final n = nums.first;
        final r = math.sqrt(n);
        final exact = r == r.roundToDouble();
        return TeacherReply(
          text: exact
              ? '√${_fmt(n)} चे अचूक उत्तर ${_fmt(r)} आहे, कारण ${_fmt(r)} × ${_fmt(r)} = ${_fmt(n)}!'
              : '√${_fmt(n)} ची अंदाजे किंमत ${r.toStringAsFixed(2)} येते.',
          speechText: '${_fmt(n)} चे वर्गमूळ आहे ${exact ? _fmt(r) : r.toStringAsFixed(2)}.',
          mood: 'celebrate',
          formula: '√(a × a) = a',
          steps: [
            'दिलेली संख्या: ${_fmt(n)}',
            exact ? '${_fmt(r)} × ${_fmt(r)} = ${_fmt(n)}' : 'जवळचे वर्ग शोधा → ${r.toStringAsFixed(2)}',
            'उत्तर: ${exact ? _fmt(r) : r.toStringAsFixed(2)}',
          ],
          chapterId: 'f2',
          suggestions: ['पाढे व वर्ग शिकवा', '√50 किती?', 'पायथागोरस 9 12'],
        );
      }
    }

    // 8. Quadratic quick hint / solver via a, b, c numbers
    if (low.contains('वर्गसमीकरण') || low.contains('quadratic') || q.contains('²') || q.contains('^2')) {
      final nums = _extractNumbers(q);
      if (nums.length == 3 && nums[0] != 0) {
        final a = nums[0], b = nums[1], c = nums[2];
        final d = b * b - 4 * a * c;
        final steps = [
          'a = ${_fmt(a)}, b = ${_fmt(b)}, c = ${_fmt(c)}',
          'विवेचक Δ = b² − 4ac = (${_fmt(b)})² − 4(${_fmt(a)})(${_fmt(c)}) = ${_fmt(d)}',
        ];
        if (d >= 0) {
          final r1 = (-b + math.sqrt(d)) / (2 * a);
          final r2 = (-b - math.sqrt(d)) / (2 * a);
          steps.add(d == 0
              ? 'Δ = 0 ⇒ दोन्ही मुळे समान: x = ${_fmt(r1)}'
              : 'मुळे वास्तव व असमान: x = ${_fmt(r1)} किंवा x = ${_fmt(r2)}');
        } else {
          steps.add('Δ < 0 असल्याने वास्तव मुळे नाहीत.');
        }
        return TeacherReply(
          text: 'हे वर्गसमीकरण आपण सूत्र पद्धतीने सोडवूया! आधी Δ (विवेचक) काढा.',
          speechText: toSpeechMarathi('विवेचक डेल्टा आला ${_fmt(d)}.'),
          mood: 'celebrate',
          formula: 'x = (−b ± √(b² − 4ac)) / 2a',
          steps: steps,
          visualType: 'parabola',
          imageAsset: 'assets/images/reallife_cricket_arc.jpg',
          chapterId: 'p1_ch2',
          suggestions: ['वर्गसमीकरणे शिकवा', 'क्रिकेटमध्ये याचा वापर कसा?'],
        );
      }
      return _chapterExplain('p1_ch2');
    }

    // 9. Simple two-number arithmetic with sign coaching! (e.g., "-7 + 4", "(-5) x (-6)")
    final arithMatch = RegExp(
      r'^\s*\(?([+-]?\d+\.?\d*)\)?\s*([+\-*/])\s*\(?([+-]?\d+\.?\d*)\)?',
    ).firstMatch(norm);
    if (arithMatch != null) {
      final a = double.parse(arithMatch.group(1)!);
      final op = arithMatch.group(2)!;
      final b = double.parse(arithMatch.group(3)!);
      double res;
      String rule;
      String spOp;
      if (op == '+') {
        res = a + b;
        spOp = 'अधिक';
        rule = (a * b >= 0)
            ? 'दोन्ही चिन्हे समान आहेत → बेरीज करा आणि तेच चिन्ह द्या.'
            : 'चिन्हे वेगळी आहेत → मोठ्या संख्येतून लहान वजा करा आणि मोठ्याचे चिन्ह द्या.';
      } else if (op == '-') {
        res = a - b;
        spOp = 'वजा';
        rule = 'वजा म्हणजेच दुसऱ्या संख्येचे चिन्ह उलट करून बेरीज करा: (${_fmt(a)}) + (${_fmt(-b)}).';
      } else if (op == '*') {
        res = a * b;
        spOp = 'गुणिले';
        rule = (a * b >= 0)
            ? 'गुणाकारात सारखी चिन्हे असतील तर उत्तर नेहमी धन (+)!'
            : 'गुणाकारात वेगळी चिन्हे असतील तर उत्तर नेहमी ऋण (−)!';
      } else {
        if (b == 0) {
          return const TeacherReply(
            text: 'अरे वाह, छान प्रश्न! कोणत्याही संख्येला शून्याने (0) भागता येत नाही — ते अपरिभाषित असते.',
            speechText: 'कोणत्याही संख्येला शून्याने भागता येत नाही.',
            mood: 'thinking',
            suggestions: ['-9 + 4 किती?', '(-5) × (-6)'],
          );
        }
        res = a / b;
        spOp = 'भागिले';
        rule = (a * b >= 0)
            ? 'भागाकारात सारखी चिन्हे → उत्तर धन (+).'
            : 'भागाकारात वेगळी चिन्हे → उत्तर ऋण (−).';
      }
      return TeacherReply(
        text: 'याचे उत्तर ${_fmt(res)} येते!\nनियम: $rule',
        speechText: '${_fmt(a)} $spOp ${_fmt(b)} बरोबर ${_fmt(res)}. $rule',
        mood: 'celebrate',
        formula: '${_fmt(a)} ${op == '*' ? '×' : op == '/' ? '÷' : op == '-' ? '−' : '+'} ${_fmt(b)} = ${_fmt(res)}',
        steps: [
          'दिलेले गणित: $q',
          rule,
          'पहा खालील संख्यारेषेवर (Number Line) उत्तर = ${_fmt(res)}!',
        ],
        visualType: 'number_line',
        visualData: {'a': a, 'b': b, 'res': res},
        chapterId: 'f1',
        suggestions: ['(-5) × (-6)', '-9 - 5 किती?', 'चिन्हांचे नियम शिकवा'],
      );
    }

    // 10. Match any chapter by keyword (Marathi or English)
    const keywords = {
      'f1': ['चिन्ह', 'पैसे', 'कर्ज', 'sign', 'integer', 'ऋण', 'धन'],
      'f2': ['वर्ग', 'पाढे', 'square', 'table'],
      'f3': ['अपूर्णांक', 'दशांश', 'fraction', 'decimal', 'भाकरी'],
      'f4': ['bodmas', 'कंचेभागुबेव', 'क्रम'],
      'f5': ['पक्षांतर', 'बीजगणित', 'algebra', 'विस्तार', 'बेसिक'],
      'f6': ['कोन', 'परिमिती', 'angle', 'क्षेत्रफळ'],
      'p1_ch1': ['रेषीय', 'क्रेमर', 'निश्चयक', 'linear', 'cramer', 'निरसन', 'एकसामयिक'],
      'p1_ch2': ['वर्गसमीकरण', 'विवेचक', 'अवयव', 'quadratic', 'discriminant', 'सूत्र पद्धत'],
      'p1_ch3': ['अंकगणित', 'श्रेढी', 'ap', 'tn', 'sn'],
      'p1_ch4': ['अर्थनियोजन', 'शेअर', 'gst', 'म्युच्युअल', 'लाभांश', 'finance', 'share'],
      'p1_ch5': ['संभाव्यता', 'फासा', 'नाणे', 'पत्ते', 'probability', 'dice', 'coin'],
      'p1_ch6': ['सांख्यिकी', 'मध्य', 'मध्यक', 'बहुलक', 'वृत्तालेख', 'stats', 'mean', 'median', 'mode', 'pie'],
      'p2_ch1': ['समरूपता', 'bpt', 'प्रमाणाचे', 'कोनदुभाजक', 'similarity'],
      'p2_ch2': ['पायथागोरस', 'त्रिकूट', 'अपोलोनियस', 'भूमितीमध्य', 'pythagoras'],
      'p2_ch3': ['वर्तुळ', 'स्पर्शिका', 'चक्रीय', 'जीवा', 'circle', 'tangent', 'cyclic'],
      'p2_ch4': ['भौमितिक', 'रचना', 'कंपास', 'construction'],
      'p2_ch5': ['निर्देशक', 'अंतर', 'विभाजन', 'चढ', 'coordinate', 'slope', 'midpoint'],
      'p2_ch6': ['त्रिकोणमिती', 'sin', 'cos', 'tan', 'उन्नत', 'अवनत', 'trig'],
      'p2_ch7': ['महत्त्वमापन', 'शंकू', 'वृत्तचिती', 'गोल', 'घनफळ', 'पृष्ठफळ', 'mensuration', 'cylinder', 'cone'],
    };
    for (final entry in keywords.entries) {
      if (entry.value.any((kw) => low.contains(kw))) {
        return _chapterExplain(entry.key);
      }
    }

    // 11. Friendly fallback coaching!
    return const TeacherReply(
      text:
          'हा खूप चांगला प्रश्न आहे! मी सध्या 10 वी मराठी माध्यमाचे सर्व 19 प्रकरणे, सूत्रे आणि गणिते (उदा. चिन्हे, समीकरणे, पायथागोरस, GST, अपूर्णांक, त्रिकोणमिती) थेट सोडवू शकतो.\n'
          'तुमचा प्रश्न थोडा सोप्या स्वरूपात लिहून किंवा खालीलपैकी एखादे बटण दाबून पहा!',
      speechText:
          'तुम्ही मला समीकरण, चिन्हांचे नियम, पायथागोरस, जीएसटी किंवा कोणतेही दहावीचे प्रकरण विचारू शकता.',
      mood: 'thinking',
      suggestions: [
        '-7 + 4 समजावून सांगा',
        '2x + 5 = 13 सोडवा',
        'पायथागोरस 9 12',
        'GST 1000 18%',
        'समरूपता शिकवा',
      ],
    );
  }

  TeacherReply _chapterExplain(String chId) {
    final ch = curriculum.chapters.firstWhere(
      (c) => c.id == chId,
      orElse: () => curriculum.chapters.first,
    );
    final first = ch.concepts.first;
    final rl = ch.realLife;
    return TeacherReply(
      text:
          '${ch.title} (${ch.number})\n\n'
          '${rl != null ? "खऱ्या आयुष्यात वापर: ${rl.headline} — ${rl.whyUse}\n\n" : ""}'
          'सगळ्यात महत्त्वाचा नियम:\n${first.simpleExplanation}',
      speechText: toSpeechMarathi(
          '${ch.title}. ${first.simpleExplanation} लक्षात ठेवायची युक्ती: ${first.analogy}'),
      mood: 'teaching',
      formula: first.formula,
      steps: [
        ...first.symbolMeanings,
        'युक्ती: ${first.analogy}',
      ],
      visualType: ch.diagramType,
      imageAsset: rl?.image,
      chapterId: ch.id,
      suggestions: [
        'मला याचे टप्प्याटप्प्याने शिक्षण द्या',
        'या प्रकरणाची चाचणी घ्या',
        'दुसरा प्रश्न विचारा',
      ],
    );
  }

  List<double> _extractNumbers(String s) {
    final matches = RegExp(r'-?\d+\.?\d*').allMatches(s.replaceAll('−', '-'));
    return matches.map((m) => double.tryParse(m.group(0)!) ?? 0).toList();
  }

  int _gcd(int a, int b) => b == 0 ? (a == 0 ? 1 : a) : _gcd(b, a % b);

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
}
