import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class ToolsTab extends StatefulWidget {
  const ToolsTab({super.key});

  @override
  State<ToolsTab> createState() => _ToolsTabState();
}

class _ToolsTabState extends State<ToolsTab> {
  String _active = 'signs';

  // Sign explorer controllers
  final _sa = TextEditingController(text: '-7');
  final _sb = TextEditingController(text: '4');
  String _sop = '+';
  String _sOut = '';

  // Cramer controllers
  final _ca1 = TextEditingController(text: '5');
  final _cb1 = TextEditingController(text: '3');
  final _cc1 = TextEditingController(text: '9');
  final _ca2 = TextEditingController(text: '2');
  final _cb2 = TextEditingController(text: '-3');
  final _cc2 = TextEditingController(text: '12');
  String _cOut = '';

  // Quadratic controllers
  final _qa = TextEditingController(text: '1');
  final _qb = TextEditingController(text: '-4');
  final _qc = TextEditingController(text: '-5');
  String _qOut = '';

  // GST controllers
  final _gAmt = TextEditingController(text: '1000');
  double _gRate = 18;
  String _gOut = '';

  // Pythagoras controllers
  final _pa = TextEditingController(text: '9');
  final _pb = TextEditingController(text: '12');
  String _pOut = '';

  // Probability simulator
  final _rng = math.Random();
  String _probOut = 'बटण दाबून प्रत्यक्ष प्रयोग करा!';

  @override
  void initState() {
    super.initState();
    _calcSigns();
    _calcCramer();
    _calcQuad();
    _calcGst();
    _calcPyth();
  }

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  void _calcSigns() {
    final a = _d(_sa), b = _d(_sb);
    double r;
    String why;
    if (_sop == '+') {
      r = a + b;
      why = a * b >= 0
          ? 'समान चिन्हे → बेरीज करा आणि तेच चिन्ह द्या.'
          : 'वेगळी चिन्हे → वजाबाकी करा आणि मोठ्या संख्येचे चिन्ह द्या.';
    } else if (_sop == '-') {
      r = a - b;
      why = '($a) − ($b) म्हणजेच ($a) + (${-b}).';
    } else if (_sop == '×') {
      r = a * b;
      why = a * b >= 0
          ? 'सारखी चिन्हे → गुणाकार नेहमी धन (+).'
          : 'वेगळी चिन्हे → गुणाकार नेहमी ऋण (−).';
    } else {
      if (b == 0) {
        setState(() => _sOut = 'शून्याने भागता येत नाही!');
        return;
      }
      r = a / b;
      why = a * b >= 0
          ? 'सारखी चिन्हे → भागाकार धन (+).'
          : 'वेगळी चिन्हे → भागाकार ऋण (−).';
    }
    setState(() => _sOut = 'उत्तर: ${r == r.roundToDouble() ? r.toInt() : r.toStringAsFixed(2)}\n$why');
  }

  void _calcCramer() {
    final a1 = _d(_ca1), b1 = _d(_cb1), c1 = _d(_cc1);
    final a2 = _d(_ca2), b2 = _d(_cb2), c2 = _d(_cc2);
    final d = a1 * b2 - a2 * b1;
    final dx = c1 * b2 - c2 * b1;
    final dy = a1 * c2 - a2 * c1;
    if (d == 0) {
      setState(() => _cOut = 'D = 0 असल्याने एकमेव उकल नाही!');
    } else {
      setState(() => _cOut =
          'D = $d\nDx = $dx  |  Dy = $dy\nx = Dx/D = ${(dx / d).toStringAsFixed(2)}\ny = Dy/D = ${(dy / d).toStringAsFixed(2)}');
    }
  }

  void _calcQuad() {
    final a = _d(_qa), b = _d(_qb), c = _d(_qc);
    if (a == 0) {
      setState(() => _qOut = 'a ही संख्या 0 असू शकत नाही.');
      return;
    }
    final disc = b * b - 4 * a * c;
    if (disc > 0) {
      final r1 = (-b + math.sqrt(disc)) / (2 * a);
      final r2 = (-b - math.sqrt(disc)) / (2 * a);
      setState(() => _qOut =
          'विवेचक Δ = $disc (> 0)\nमुळे वास्तव व असमान आहेत:\nx = ${r1.toStringAsFixed(2)} किंवा x = ${r2.toStringAsFixed(2)}');
    } else if (disc == 0) {
      final r = -b / (2 * a);
      setState(() => _qOut = 'विवेचक Δ = 0\nमुळे वास्तव व समान:\nx = ${r.toStringAsFixed(2)}');
    } else {
      setState(() => _qOut = 'विवेचक Δ = $disc (< 0)\nवास्तव मुळे नाहीत.');
    }
  }

  void _calcGst() {
    final amt = _d(_gAmt);
    final gst = amt * _gRate / 100;
    final half = gst / 2;
    setState(() => _gOut =
        'CGST (${_gRate / 2}%): ${half.toStringAsFixed(2)} रु.\nSGST (${_gRate / 2}%): ${half.toStringAsFixed(2)} रु.\nएकूण GST: ${gst.toStringAsFixed(2)} रु.\nएकूण बिल: ${(amt + gst).toStringAsFixed(2)} रु.');
  }

  void _calcPyth() {
    final a = _d(_pa), b = _d(_pb);
    final c2 = a * a + b * b;
    final c = math.sqrt(c2);
    setState(() => _pOut =
        'कर्ण² = ${a * a} + ${b * b} = $c2\nकर्ण = ${c == c.roundToDouble() ? c.toInt() : c.toStringAsFixed(2)} सेमी');
  }

  @override
  Widget build(BuildContext context) {
    final items = const [
      ('signs', 'चिन्ह नियम'),
      ('cramer', 'क्रेमर पद्धत'),
      ('quad', 'वर्गसमीकरण'),
      ('gst', 'GST बिल'),
      ('pyth', 'पायथागोरस'),
      ('prob', 'नाणे व फासा'),
      ('trig', 'त्रिकोणमिती कोष्टक'),
    ];
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: items
                .map((it) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(it.$2),
                        selected: _active == it.$1,
                        onSelected: (_) => setState(() => _active = it.$1),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          elevation: 0,
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: cs.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildToolBody(context),
          ),
        ),
      ],
    );
  }

  Widget _field(TextEditingController c, String label) {
    return Expanded(
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _resultBox(BuildContext context, String text) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.5)),
    );
  }

  Widget _buildToolBody(BuildContext context) {
    switch (_active) {
      case 'signs':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('चिन्हांचा नियम तपासा', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                _field(_sa, 'संख्या 1'),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _sop,
                  items: ['+', '-', '×', '÷'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _sop = v ?? '+'),
                ),
                const SizedBox(width: 8),
                _field(_sb, 'संख्या 2'),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _calcSigns, child: const Text('समजून घ्या')),
            _resultBox(context, _sOut),
          ],
        );
      case 'cramer':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('क्रेमरची पद्धत सोडवणारा', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(children: [_field(_ca1, 'a₁'), const SizedBox(width: 8), _field(_cb1, 'b₁'), const SizedBox(width: 8), _field(_cc1, 'c₁')]),
            const SizedBox(height: 10),
            Row(children: [_field(_ca2, 'a₂'), const SizedBox(width: 8), _field(_cb2, 'b₂'), const SizedBox(width: 8), _field(_cc2, 'c₂')]),
            const SizedBox(height: 12),
            FilledButton(onPressed: _calcCramer, child: const Text('उकल काढा')),
            _resultBox(context, _cOut),
          ],
        );
      case 'quad':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('वर्गसमीकरण सोडवणारा (ax² + bx + c = 0)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(children: [_field(_qa, 'a'), const SizedBox(width: 8), _field(_qb, 'b'), const SizedBox(width: 8), _field(_qc, 'c')]),
            const SizedBox(height: 12),
            FilledButton(onPressed: _calcQuad, child: const Text('मुळे काढा')),
            _resultBox(context, _qOut),
          ],
        );
      case 'gst':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('GST बिल कॅल्क्युलेटर', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                _field(_gAmt, 'करपात्र किंमत (रु.)'),
                const SizedBox(width: 12),
                DropdownButton<double>(
                  value: _gRate,
                  items: [5.0, 12.0, 18.0, 28.0]
                      .map((r) => DropdownMenuItem(value: r, child: Text('${r.toInt()}%')))
                      .toList(),
                  onChanged: (v) => setState(() => _gRate = v ?? 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _calcGst, child: const Text('बिल काढा')),
            _resultBox(context, _gOut),
          ],
        );
      case 'pyth':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('पायथागोरस कर्ण कॅल्क्युलेटर', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(children: [_field(_pa, 'बाजू 1 (सेमी)'), const SizedBox(width: 10), _field(_pb, 'बाजू 2 (सेमी)')]),
            const SizedBox(height: 12),
            FilledButton(onPressed: _calcPyth, child: const Text('कर्ण काढा')),
            _resultBox(context, _pOut),
          ],
        );
      case 'prob':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('नाणे व फासा सिम्युलेटर', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: [
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.monetization_on_outlined),
                  label: const Text('नाणे फेका'),
                  onPressed: () => setState(() =>
                      _probOut = 'निकाल: ${_rng.nextBool() ? "छापा (H)" : "काटा (T)"}  (संभाव्यता = 1/2)'),
                ),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.casino_outlined),
                  label: const Text('फासा टाका'),
                  onPressed: () => setState(() =>
                      _probOut = 'फाशावरील संख्या: ${_rng.nextInt(6) + 1}  (संभाव्यता = 1/6)'),
                ),
              ],
            ),
            _resultBox(context, _probOut),
          ],
        );
      default:
        const rows = [
          ['sin θ', '0', '1/2', '1/√2', '√3/2', '1'],
          ['cos θ', '1', '√3/2', '1/√2', '1/2', '0'],
          ['tan θ', '0', '1/√3', '1', '√3', '—'],
          ['cosec θ', '—', '2', '√2', '2/√3', '1'],
          ['sec θ', '1', '2/√3', '√2', '2', '—'],
          ['cot θ', '—', '√3', '1', '1/√3', '0'],
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('त्रिकोणमिती विशेष कोन कोष्टक', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                columns: const [
                  DataColumn(label: Text('गुणोत्तर')),
                  DataColumn(label: Text('0°')),
                  DataColumn(label: Text('30°')),
                  DataColumn(label: Text('45°')),
                  DataColumn(label: Text('60°')),
                  DataColumn(label: Text('90°')),
                ],
                rows: rows
                    .map((r) => DataRow(
                          cells: List.generate(
                            r.length,
                            (i) => DataCell(Text(r[i],
                                style: TextStyle(
                                    fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal))),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        );
    }
  }
}
