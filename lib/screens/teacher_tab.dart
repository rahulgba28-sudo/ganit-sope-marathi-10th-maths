import 'package:material_ui/material_ui.dart';
import '../models/curriculum.dart';
import '../services/device_mode.dart';
import '../services/teacher_engine.dart';
import '../services/teacher_voice.dart';
import '../widgets/math_diagram.dart';

class _ChatItem {
  final bool fromTeacher;
  final String text;
  final TeacherReply? reply;

  const _ChatItem({
    required this.fromTeacher,
    required this.text,
    this.reply,
  });
}

class TeacherTab extends StatefulWidget {
  final Curriculum curriculum;
  final void Function(Chapter chapter) onOpenChapter;

  const TeacherTab({
    super.key,
    required this.curriculum,
    required this.onOpenChapter,
  });

  @override
  State<TeacherTab> createState() => _TeacherTabState();
}

class _TeacherTabState extends State<TeacherTab> with SingleTickerProviderStateMixin {
  late final TeacherEngine _engine;
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_ChatItem> _messages = [];

  late final AnimationController _pulseCtrl;
  TeacherReply? _board;
  bool _speaking = false;
  bool _listening = false;
  bool _voiceOn = true;
  String? _teachingChapterId;
  int _teachingStep = 0;

  @override
  void initState() {
    super.initState();
    _engine = TeacherEngine(widget.curriculum);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    TeacherVoice.setSpeakingListener((speaking) {
      if (!mounted) return;
      setState(() => _speaking = speaking);
      if (speaking) {
        _pulseCtrl.repeat(reverse: true);
      } else {
        _pulseCtrl.stop();
        _pulseCtrl.value = 0;
      }
    });

    final g = _engine.greet();
    _messages.add(_ChatItem(fromTeacher: true, text: g.text, reply: g));
    _board = g;
  }

  @override
  void dispose() {
    TeacherVoice.stop();
    _pulseCtrl.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    if (!_voiceOn) return;
    await TeacherVoice.speak(text);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startGuidedTeach(String chId) {
    final ch = widget.curriculum.chapters.firstWhere(
      (c) => c.id == chId,
      orElse: () => widget.curriculum.chapters.first,
    );
    final r = _engine.teachStep(ch, 0);
    setState(() {
      _teachingChapterId = ch.id;
      _teachingStep = 0;
      _messages.add(_ChatItem(fromTeacher: true, text: r.text, reply: r));
      _board = r;
    });
    _speak(r.speechText);
    _scrollToBottom();
  }

  void _sendDoubt([String? preset]) {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty) return;
    if (preset == null) _input.clear();

    // Open full chapter shortcut
    if ((text == 'पूर्ण धडा उघडा' || text == 'चाचणी घ्या') && _board?.chapterId != null) {
      final ch = widget.curriculum.chapters.firstWhere(
        (c) => c.id == _board!.chapterId,
        orElse: () => widget.curriculum.chapters.first,
      );
      widget.onOpenChapter(ch);
      return;
    }

    setState(() {
      _messages.add(_ChatItem(fromTeacher: false, text: text));
    });

    TeacherReply reply;
    if ((text.contains('पुढे') || text.contains('समजले')) && _teachingChapterId != null) {
      final ch = widget.curriculum.chapters.firstWhere(
        (c) => c.id == _teachingChapterId,
        orElse: () => widget.curriculum.chapters.first,
      );
      _teachingStep++;
      reply = _engine.teachStep(ch, _teachingStep);
    } else {
      reply = _engine.answerDoubt(text);
    }

    setState(() {
      _messages.add(_ChatItem(fromTeacher: true, text: reply.text, reply: reply));
      _board = reply;
    });
    _speak(reply.speechText);
    _scrollToBottom();
  }

  Future<void> _listenMic() async {
    await TeacherVoice.stop();
    setState(() => _listening = true);
    final heard = await TeacherVoice.listenMarathi();
    if (!mounted) return;
    setState(() => _listening = false);
    if (heard != null && heard.trim().isNotEmpty) {
      _sendDoubt(heard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final b = _board;
    final sugg = (b?.suggestions.isNotEmpty == true)
        ? b!.suggestions
        : const ['-7 + 4 समजावून सांगा', '2x + 5 = 13 सोडवा', 'पायथागोरस 9 12'];

    return Column(
      children: [
        // Live Teacher Avatar Bar
        Container(
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, _) => CustomPaint(
                      size: const Size(54, 54),
                      painter: _AvatarPainter(
                        talking: _speaking,
                        pulse: _pulseCtrl.value,
                        primary: cs.primary,
                        bg: cs.secondaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('आरव सर (Live शिक्षक)',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5)),
                        Text(
                          _listening
                              ? 'ऐकत आहेत... बोला!'
                              : _speaking
                                  ? 'बोलून समजावून सांगत आहेत...'
                                  : 'तयार! बोलून किंवा टाईप करून विचारा',
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _voiceOn ? 'आवाज बंद करा' : 'आवाज चालू करा',
                    icon: Icon(_voiceOn ? Icons.volume_up : Icons.volume_off,
                        color: _voiceOn ? cs.primary : cs.onSurfaceVariant),
                    onPressed: () {
                      setState(() => _voiceOn = !_voiceOn);
                      if (!_voiceOn) TeacherVoice.stop();
                    },
                  ),
                  IconButton(
                    tooltip: 'पुन्हा ऐका',
                    icon: const Icon(Icons.replay),
                    onPressed: () {
                      if (b != null) _speak(b.speechText);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _teachingChapterId,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  labelText: 'धडा टप्प्याटप्प्याने शिकायचा निवडा',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: widget.curriculum.chapters
                    .map((ch) => DropdownMenuItem(
                          value: ch.id,
                          child: Text('${ch.number}: ${ch.title}',
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                        ))
                    .toList(),
                onChanged: (id) {
                  if (id != null) _startGuidedTeach(id);
                },
              ),
            ],
          ),
        ),

        // Scrollable Blackboard + Chat (side-by-side classroom smartboard on TV!)
        Expanded(
          child: DeviceMode.useTvLayout(context)
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          child: b != null ? _buildBlackboard(context, b) : const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 5,
                        child: ListView(
                          controller: _scroll,
                          children: _messages.map((m) => _buildBubble(context, m)).toList(),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  children: [
                    if (b != null) _buildBlackboard(context, b),
                    const SizedBox(height: 8),
                    ..._messages.map((m) => _buildBubble(context, m)),
                  ],
                ),
        ),

        // Quick suggestions + Voice Input Bar
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: sugg
                      .map((s) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(s, style: const TextStyle(fontSize: 12)),
                              onPressed: () => _sendDoubt(s),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: 'माईकने बोला',
                    onPressed: _listenMic,
                    icon: Icon(_listening ? Icons.mic : Icons.mic_none,
                        color: _listening ? Colors.red : null),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendDoubt(),
                      decoration: InputDecoration(
                        hintText: 'शंका विचारा (उदा. 2x + 5 = 13)...',
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: () => _sendDoubt(),
                    child: const Text('विचारा'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBlackboard(BuildContext context, TeacherReply b) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cs.primary.withValues(alpha: 0.45), width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.draw_outlined, size: 18, color: cs.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('आरव सरांचा फळा (Visual Blackboard)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary)),
                ),
                if (b.chapterId != null)
                  TextButton(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    onPressed: () {
                      final ch = widget.curriculum.chapters.firstWhere(
                        (c) => c.id == b.chapterId,
                        orElse: () => widget.curriculum.chapters.first,
                      );
                      widget.onOpenChapter(ch);
                    },
                    child: const Text('पूर्ण धडा →', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
            if (b.imageAsset != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(b.imageAsset!, width: double.infinity, fit: BoxFit.cover),
                ),
              ),
            ],
            if (b.formula != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(b.formula!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ],
            if (b.visualType == 'balance_scale' && b.visualData != null) ...[
              const SizedBox(height: 8),
              _BalanceScaleWidget(data: b.visualData!),
            ] else if (b.visualType == 'fraction_bar' && b.visualData != null) ...[
              const SizedBox(height: 8),
              _FractionBarWidget(data: b.visualData!),
            ] else if (b.visualType != null && b.visualType != 'image') ...[
              const SizedBox(height: 6),
              MathDiagramCard(diagramType: b.visualType!, accent: cs.primary),
            ],
            if (b.steps.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...List.generate(
                b.steps.length,
                (i) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: cs.primary,
                        child: Text('${i + 1}',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(b.steps[i], style: const TextStyle(fontSize: 12.5, height: 1.35))),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(BuildContext context, _ChatItem m) {
    final cs = Theme.of(context).colorScheme;
    if (m.fromTeacher) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.teal,
              child: const Text('सर', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Text(m.text, style: const TextStyle(fontSize: 13.5, height: 1.4)),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Text(m.text, style: TextStyle(color: cs.onPrimary, fontSize: 13.5)),
        ),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  final bool talking;
  final double pulse;
  final Color primary;
  final Color bg;

  _AvatarPainter({required this.talking, required this.pulse, required this.primary, required this.bg});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      Paint()..color = bg,
    );
    // Shoulders
    canvas.drawArc(Rect.fromLTWH(w * 0.14, h * 0.72, w * 0.72, h * 0.56), 3.14, 3.14, true,
        Paint()..color = Colors.teal);
    // Head
    final c = Offset(w * 0.5, h * 0.46);
    canvas.drawCircle(c, w * 0.28, Paint()..color = const Color(0xFFFDE68A));
    canvas.drawCircle(c, w * 0.28,
        Paint()..color = const Color(0xFF334155)..strokeWidth = 1.6..style = PaintingStyle.stroke);
    // Hair
    canvas.drawArc(Rect.fromCenter(center: Offset(w * 0.5, h * 0.36), width: w * 0.54, height: h * 0.34),
        3.14, 3.14, true, Paint()..color = const Color(0xFF1E293B));
    // Glasses + eyes
    final gp = Paint()..color = primary..strokeWidth = 1.4..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(w * 0.39, h * 0.44), w * 0.085, gp);
    canvas.drawCircle(Offset(w * 0.61, h * 0.44), w * 0.085, gp);
    canvas.drawCircle(Offset(w * 0.39, h * 0.44), 2.4, Paint()..color = const Color(0xFF1E293B));
    canvas.drawCircle(Offset(w * 0.61, h * 0.44), 2.4, Paint()..color = const Color(0xFF1E293B));
    // Animated mouth
    if (talking) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.5, h * 0.58), width: 11, height: 3 + pulse * 6),
        Paint()..color = const Color(0xFF7C2D12),
      );
    } else {
      canvas.drawArc(Rect.fromCenter(center: Offset(w * 0.5, h * 0.54), width: 16, height: 10),
          0.2, 2.7, false, Paint()..color = const Color(0xFF7C2D12)..strokeWidth = 2..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter old) =>
      old.talking != talking || old.pulse != pulse;
}

class _BalanceScaleWidget extends StatelessWidget {
  final Map<String, dynamic> data;
  const _BalanceScaleWidget({required this.data});

  @override
  Widget build(BuildContext context) {
    final a = data['a'];
    final b = (data['b'] as num?) ?? 0;
    final c = data['c'];
    final x = data['x'];
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${a}x ${b >= 0 ? '+ $b' : '− ${b.abs()}'}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('=  (x=$x)', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.teal,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$c',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

class _FractionBarWidget extends StatelessWidget {
  final Map<String, dynamic> data;
  const _FractionBarWidget({required this.data});

  Widget _bar(String label, num n, num d, Color color) {
    final frac = d == 0 ? 0.0 : (n.abs() / d).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(width: 46, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          Expanded(
            child: LinearProgressIndicator(
              value: frac,
              minHeight: 14,
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n1 = data['n1'] as num, d1 = data['d1'] as num;
    final n2 = data['n2'] as num, d2 = data['d2'] as num;
    final sn = data['sn'] as num, sd = data['sd'] as num;
    return Column(
      children: [
        _bar('$n1/$d1', n1, d1, const Color(0xFF4F46E5)),
        _bar('$n2/$d2', n2, d2, Colors.teal),
        _bar('$sn/$sd', sn, sd, Colors.amber.shade700),
      ],
    );
  }
}
