import 'package:material_ui/material_ui.dart';
import '../models/curriculum.dart';
import '../services/progress_store.dart';
import '../widgets/math_diagram.dart';
import '../widgets/tv_focusable.dart';

class ChapterScreen extends StatefulWidget {
  final Chapter chapter;
  final SectionInfo section;
  final ProgressStore progress;
  final VoidCallback onProgressChanged;

  const ChapterScreen({
    super.key,
    required this.chapter,
    required this.section,
    required this.progress,
    required this.onProgressChanged,
  });

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  final Map<int, int> _revealedSteps = {};
  final Map<int, int> _pickedAnswers = {};
  final Map<int, bool> _showHints = {};

  Color get _accent => Color(widget.section.colorValue);

  @override
  Widget build(BuildContext context) {
    final ch = widget.chapter;
    final done = widget.progress.completed.contains(ch.id);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(ch.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              tooltip: done ? 'पूर्ण झाले' : 'पूर्ण म्हणून नोंदवा',
              icon: Icon(
                done ? Icons.check_circle : Icons.check_circle_outline,
                color: done ? Colors.teal : null,
              ),
              onPressed: () async {
                await widget.progress.toggleChapterCompleted(ch.id);
                widget.onProgressChanged();
                setState(() {});
              },
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              const Tab(text: '1. का शिकायचे?'),
              Tab(text: '2. शिका (${ch.concepts.length})'),
              Tab(text: '3. उदाहरणे (${ch.workedExamples.length})'),
              Tab(text: '4. चाचणी (${ch.quiz.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOverview(context),
            _buildConcepts(context),
            _buildExamples(context),
            _buildQuiz(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(BuildContext context) {
    final ch = widget.chapter;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoCard(
          context,
          title: '${ch.number}  •  ${ch.bookPages}',
          badge: '${ch.estimatedMinutes} मिनिटे • ${ch.difficulty}',
          body: ch.title,
          accent: _accent,
          largeBody: true,
        ),
        const SizedBox(height: 12),
        if (ch.realLife != null) ...[
          _buildRealLifeCard(context, ch.realLife!),
          const SizedBox(height: 12),
        ],
        _infoCard(
          context,
          icon: Icons.lightbulb_outline,
          title: 'सोप्या भाषेत सारांश',
          body: ch.whyLearn,
          accent: cs.primary,
        ),
        const SizedBox(height: 12),
        _infoCard(
          context,
          icon: Icons.key_outlined,
          title: 'आधीचे सोपे ज्ञान (जेवढे लागते)',
          body: ch.prerequisite,
          accent: Colors.teal,
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: Colors.amber.shade700.withValues(alpha: 0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'सावधान! इथे चूक होऊ शकते',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.amber.shade800,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...ch.commonMistakes.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $m', style: const TextStyle(height: 1.45)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ch.practiceSets
              .map((ps) => Chip(label: Text(ps, style: const TextStyle(fontSize: 12))))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildConcepts(BuildContext context) {
    final ch = widget.chapter;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MathDiagramCard(diagramType: ch.diagramType, accent: _accent),
        const SizedBox(height: 12),
        ...List.generate(ch.concepts.length, (i) {
          final con = ch.concepts[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Card(
              elevation: 0,
              color: cs.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: _accent.withValues(alpha: 0.16),
                          child: Text('${i + 1}',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold, color: _accent)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(con.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(con.simpleExplanation, style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('मुख्य सूत्र / नियम',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.bold, color: cs.primary)),
                          const SizedBox(height: 4),
                          Text(con.formula,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, height: 1.5, fontSize: 14)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...con.symbolMeanings.map(
                      (sm) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $sm', style: const TextStyle(fontSize: 13, height: 1.4)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: cs.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'लक्षात ठेवायची युक्ती: ${con.analogy}',
                        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildExamples(BuildContext context) {
    final ch = widget.chapter;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'एकाच वेळी सगळे पाहून घाबरू नका — एक-एक पायरी उघडून समजून घ्या!',
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        ...List.generate(ch.workedExamples.length, (exIdx) {
          final ex = ch.workedExamples[exIdx];
          final shown = _revealedSteps[exIdx] ?? 1;
          final allShown = shown >= ex.steps.length;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Card(
              elevation: 0,
              color: cs.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(ex.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        Chip(
                          label: Text(ex.source, style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(ex.problem,
                          style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4)),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(shown.clamp(0, ex.steps.length), (sIdx) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _accent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('पायरी ${sIdx + 1}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text(ex.steps[sIdx], style: const TextStyle(height: 1.45))),
                          ],
                        ),
                      );
                    }),
                    if (allShown)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.teal.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.teal),
                        ),
                        child: Text('✅ अंतिम उत्तर: ${ex.answer}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.teal)),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton.tonal(
                            onPressed: () {
                              setState(() => _revealedSteps[exIdx] = shown + 1);
                            },
                            child: Text('पुढची पायरी पहा ($shown/${ex.steps.length})'),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() => _revealedSteps[exIdx] = ex.steps.length);
                            },
                            child: const Text('सगळ्या पायऱ्या'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuiz(BuildContext context) {
    final ch = widget.chapter;
    final cs = Theme.of(context).colorScheme;
    int correct = 0;
    for (int i = 0; i < ch.quiz.length; i++) {
      if (_pickedAnswers[i] == ch.quiz[i].answerIndex) correct++;
    }
    final allAnswered = _pickedAnswers.length == ch.quiz.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...List.generate(ch.quiz.length, (qi) {
          final q = ch.quiz[qi];
          final picked = _pickedAnswers[qi];
          final answered = picked != null;
          final isCorrect = picked == q.answerIndex;
          final hintOn = _showHints[qi] ?? false;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Card(
              elevation: 0,
              color: cs.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text('प्र. ${qi + 1}. ${q.question}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700, height: 1.4)),
                        ),
                        TextButton.icon(
                          onPressed: () => setState(() => _showHints[qi] = !hintOn),
                          icon: const Icon(Icons.lightbulb_outline, size: 16),
                          label: const Text('मदत', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                    if (hintOn)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('हिंट: ${q.hint}', style: const TextStyle(fontSize: 13)),
                      ),
                    ...List.generate(q.options.length, (oi) {
                      Color? borderColor;
                      Color? bg;
                      if (answered) {
                        if (oi == q.answerIndex) {
                          borderColor = Colors.teal;
                          bg = Colors.teal.withValues(alpha: 0.14);
                        } else if (oi == picked) {
                          borderColor = Colors.redAccent;
                          bg = Colors.redAccent.withValues(alpha: 0.12);
                        }
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TvFocusable(
                          borderRadius: BorderRadius.circular(12),
                          focusScale: 1.015,
                          onPressed: answered
                              ? null
                              : () async {
                                  setState(() => _pickedAnswers[qi] = oi);
                                  if (oi == q.answerIndex) {
                                    await widget.progress.addXp(10);
                                    widget.onProgressChanged();
                                  }
                                },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                            decoration: BoxDecoration(
                              color: bg ?? cs.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor ?? cs.outlineVariant),
                            ),
                            child: Text(
                              '${String.fromCharCode(65 + oi)}. ${q.options[oi]}',
                              style: TextStyle(
                                fontWeight: (answered && (oi == q.answerIndex || oi == picked))
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (answered)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isCorrect ? Colors.teal : Colors.amber.shade700),
                        ),
                        child: Text(
                          '${isCorrect ? 'शाब्बास! बरोबर उत्तर!' : 'काळजी करू नका, समजून घ्या:'} ${q.explanation}',
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
        if (allAnswered)
          Card(
            elevation: 0,
            color: cs.primaryContainer.withValues(alpha: 0.45),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(
                    'चाचणी निकाल: $correct / ${ch.quiz.length} बरोबर (${(correct * 100 / ch.quiz.length).round()}%)',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => setState(() => _pickedAnswers.clear()),
                        child: const Text('पुन्हा सोडवा'),
                      ),
                      FilledButton.icon(
                        icon: const Icon(Icons.check),
                        label: const Text('प्रकरण पूर्ण नोंदवा (+25 गुण)'),
                        onPressed: () async {
                          final pct = (correct * 100 / ch.quiz.length).round();
                          await widget.progress.markChapterCompleted(ch.id, scorePct: pct);
                          widget.onProgressChanged();
                          if (context.mounted) Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _infoCard(
    BuildContext context, {
    IconData? icon,
    required String title,
    String? badge,
    required String body,
    required Color accent,
    bool largeBody = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: accent, size: 20),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(color: accent, fontWeight: FontWeight.w700)),
                ),
                if (badge != null)
                  Text(badge, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: largeBody
                  ? Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
                  : const TextStyle(height: 1.5, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRealLifeCard(BuildContext context, RealLifeInfo rl) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  rl.image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 28, 14, 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black87],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'खऱ्या आयुष्यात कुठे व का वापरतात?',
                        style: TextStyle(
                            color: Colors.amberAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rl.headline,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rl.whyUse, style: const TextStyle(height: 1.45, fontSize: 13.5)),
                const SizedBox(height: 12),
                ...List.generate(rl.places.length, (i) {
                  final p = rl.places[i];
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${i + 1}. ${p.title}',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: cs.primary)),
                        const SizedBox(height: 2),
                        Text(p.detail, style: const TextStyle(fontSize: 12.5, height: 1.4)),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 2),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Text(
                    'घरी करून पहा: ${rl.tryThink}',
                    style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
