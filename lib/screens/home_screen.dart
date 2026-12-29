import 'package:material_ui/material_ui.dart';
import '../models/curriculum.dart';
import '../services/device_mode.dart';
import '../services/progress_store.dart';
import '../widgets/tv_focusable.dart';
import 'chapter_screen.dart';
import 'teacher_tab.dart';
import 'tools_tab.dart';

class HomeScreen extends StatefulWidget {
  final Curriculum curriculum;
  final ProgressStore progress;

  const HomeScreen({
    super.key,
    required this.curriculum,
    required this.progress,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  String _sectionFilter = 'all';
  String _search = '';
  String _formulaFilter = 'all';
  String _formulaSearch = '';

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _openChapter(Chapter ch) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChapterScreen(
          chapter: ch,
          section: widget.curriculum.sectionById(ch.sectionId),
          progress: widget.progress,
          onProgressChanged: _refresh,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.curriculum.chapters.length;
    final done = widget.progress.completed.length;
    final isTv = DeviceMode.useTvLayout(context);

    final pages = IndexedStack(
      index: _tab,
      children: [
        _buildLearnTab(context),
        TeacherTab(curriculum: widget.curriculum, onOpenChapter: _openChapter),
        _buildRealLifeGallery(context),
        const ToolsTab(),
        _buildFormulasTab(context),
      ],
    );

    final appBar = AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(widget.curriculum.appTitle,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: isTv ? 22 : 19)),
              if (isTv) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade600,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text('TV',
                      style: TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w900, color: Colors.black87)),
                ),
              ],
            ],
          ),
          Text(widget.curriculum.subtitle,
              style: TextStyle(
                  fontSize: isTv ? 12 : 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
      actions: [
        if (isTv)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Chip(
              visualDensity: VisualDensity.compact,
              label: const Text('रिमोट: ▲▼◄► OK', style: TextStyle(fontSize: 11)),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: ActionChip(
            visualDensity: VisualDensity.compact,
            avatar: const Icon(Icons.emoji_events_outlined, size: 16),
            label: Text('${widget.progress.xp} • $done/$total',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('माझी प्रगती')),
                    body: _buildProgressTab(context),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );

    if (isTv) {
      return Scaffold(
        appBar: appBar,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book),
                      label: Text('अभ्यास')),
                  NavigationRailDestination(
                      icon: Icon(Icons.record_voice_over_outlined),
                      selectedIcon: Icon(Icons.record_voice_over),
                      label: Text('शिक्षक')),
                  NavigationRailDestination(
                      icon: Icon(Icons.public_outlined),
                      selectedIcon: Icon(Icons.public),
                      label: Text('उपयोग')),
                  NavigationRailDestination(
                      icon: Icon(Icons.calculate_outlined),
                      selectedIcon: Icon(Icons.calculate),
                      label: Text('साधने')),
                  NavigationRailDestination(
                      icon: Icon(Icons.functions_outlined),
                      selectedIcon: Icon(Icons.functions),
                      label: Text('सूत्रे')),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: pages),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: pages,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'अभ्यास'),
          NavigationDestination(
              icon: Icon(Icons.record_voice_over_outlined),
              selectedIcon: Icon(Icons.record_voice_over),
              label: 'शिक्षक'),
          NavigationDestination(
              icon: Icon(Icons.public_outlined),
              selectedIcon: Icon(Icons.public),
              label: 'उपयोग'),
          NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'साधने'),
          NavigationDestination(
              icon: Icon(Icons.functions_outlined),
              selectedIcon: Icon(Icons.functions),
              label: 'सूत्रे'),
        ],
      ),
    );
  }

  Widget _buildLearnTab(BuildContext context) {
    final cur = widget.curriculum;
    final cs = Theme.of(context).colorScheme;
    final nextCh = cur.chapters.firstWhere(
      (c) => !widget.progress.completed.contains(c.id),
      orElse: () => cur.chapters.first,
    );
    final pct = widget.progress.completed.length / cur.chapters.length;
    final enc = cur.encouragements[widget.progress.completed.length % cur.encouragements.length];

    final sections = _sectionFilter == 'all'
        ? cur.sections
        : cur.sections.where((s) => s.id == _sectionFilter).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          color: cs.primaryContainer.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('सुरुवात इथून करा',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary)),
                const SizedBox(height: 4),
                Text('${nextCh.number}: ${nextCh.title}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(enc, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${(pct * 100).round()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openChapter(nextCh),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('पुढे शिका'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'प्रकरण किंवा सरावसंच शोधा...',
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ('all', 'सर्व (19)'),
              ('foundation', 'पाया (6)'),
              ('part1', 'भाग १ बीजगणित (6)'),
              ('part2', 'भाग २ भूमिती (7)'),
            ]
                .map((e) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(e.$2),
                        selected: _sectionFilter == e.$1,
                        onSelected: (_) => setState(() => _sectionFilter = e.$1),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        ...sections.expand((sec) {
          final color = Color(sec.colorValue);
          final chs = cur.chapters.where((ch) {
            if (ch.sectionId != sec.id) return false;
            if (_search.isEmpty) return true;
            return ch.title.toLowerCase().contains(_search) ||
                ch.number.toLowerCase().contains(_search) ||
                ch.practiceSets.join(' ').toLowerCase().contains(_search);
          }).toList();
          if (chs.isEmpty) return <Widget>[];
          return [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 6),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(sec.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                  Text(sec.subtitle,
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            if (DeviceMode.useTvLayout(context))
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: chs.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 104,
                ),
                itemBuilder: (_, idx) => _chapterCard(context, chs[idx], color, isGrid: true),
              )
            else
              ...chs.map((ch) => _chapterCard(context, ch, color)),
            const SizedBox(height: 8),
          ];
        }),
      ],
    );
  }

  Widget _chapterCard(BuildContext context, Chapter ch, Color color, {bool isGrid = false}) {
    final cs = Theme.of(context).colorScheme;
    final done = widget.progress.completed.contains(ch.id);
    final score = widget.progress.quizScores[ch.id];

    return Padding(
      padding: EdgeInsets.only(bottom: isGrid ? 0 : 10),
      child: TvFocusable(
        borderRadius: BorderRadius.circular(18),
        focusScale: 1.02,
        onPressed: () => _openChapter(ch),
        child: Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: done ? Colors.teal.withValues(alpha: 0.6) : cs.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                if (ch.realLife != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      ch.realLife!.image,
                      width: 68,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: color.withValues(alpha: 0.14),
                    child: Icon(
                      done ? Icons.check_circle : Icons.auto_stories_outlined,
                      color: done ? Colors.teal : color,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${ch.number} • ${ch.bookPages}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                      const SizedBox(height: 2),
                      Text(ch.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        '${ch.practiceSets.take(2).join(', ')} • ${ch.estimatedMinutes} मि.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (score != null)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('$score%', style: const TextStyle(fontSize: 11)),
                  )
                else if (done)
                  const Icon(Icons.check_circle, color: Colors.teal)
                else
                  const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRealLifeGallery(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          color: cs.primaryContainer.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('खऱ्या आयुष्यात गणित कुठे वापरतात?',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  'प्रत्येक प्रकरणाचे चित्र व रोजच्या जीवनातील खरे उदाहरण पहा — कार्ड दाबून थेट शिका!',
                  style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...widget.curriculum.chapters.map((ch) {
          final rl = ch.realLife;
          if (rl == null) return const SizedBox.shrink();
          final sec = widget.curriculum.sectionById(ch.sectionId);
          final color = Color(sec.colorValue);
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Card(
              elevation: 0,
              clipBehavior: Clip.antiAlias,
              color: cs.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: InkWell(
                onTap: () => _openChapter(ch),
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
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(ch.number,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rl.headline,
                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(ch.title,
                              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          const SizedBox(height: 8),
                          Text(rl.whyUse, style: const TextStyle(fontSize: 13, height: 1.4)),
                          const SizedBox(height: 8),
                          ...rl.places.map((p) => Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text('• ${p.title}: ${p.detail}',
                                    style: const TextStyle(fontSize: 12, height: 1.35)),
                              )),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.tonal(
                              onPressed: () => _openChapter(ch),
                              child: const Text('हे प्रकरण शिका →'),
                            ),
                          ),
                        ],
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

  Widget _buildFormulasTab(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final list = widget.curriculum.formulas.where((f) {
      if (_formulaFilter != 'all' && f.sectionId != _formulaFilter) return false;
      if (_formulaSearch.isEmpty) return true;
      return f.title.toLowerCase().contains(_formulaSearch) ||
          f.formula.toLowerCase().contains(_formulaSearch) ||
          f.chapterTitle.toLowerCase().contains(_formulaSearch);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          onChanged: (v) => setState(() => _formulaSearch = v.trim().toLowerCase()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'सूत्र किंवा प्रकरण शोधा...',
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ('all', 'सर्व सूत्रे'),
              ('foundation', 'पाया'),
              ('part1', 'भाग १'),
              ('part2', 'भाग २'),
            ]
                .map((e) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(e.$2),
                        selected: _formulaFilter == e.$1,
                        onSelected: (_) => setState(() => _formulaFilter = e.$1),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        ...list.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              elevation: 0,
              color: cs.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${f.chapterNumber}: ${f.chapterTitle}',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700, color: cs.primary)),
                    const SizedBox(height: 4),
                    Text(f.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(f.formula,
                          style: const TextStyle(fontWeight: FontWeight.w700, height: 1.45)),
                    ),
                    const SizedBox(height: 6),
                    Text(f.note,
                        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressTab(BuildContext context) {
    final cur = widget.curriculum;
    final cs = Theme.of(context).colorScheme;
    final done = widget.progress.completed.length;
    final total = cur.chapters.length;
    final pct = (done * 100 / total).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _statCard(context, '$pct%', 'पूर्ण अभ्यास', cs.primary),
            const SizedBox(width: 10),
            _statCard(context, '⭐ ${widget.progress.xp}', 'मिळालेले गुण', Colors.amber.shade800),
            const SizedBox(width: 10),
            _statCard(context, '$done/$total', 'पूर्ण प्रकरणे', Colors.teal),
          ],
        ),
        const SizedBox(height: 16),
        Card(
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
                const Text('विभागानुसार प्रगती',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 14),
                ...cur.sections.map((sec) {
                  final chs = cur.chapters.where((c) => c.sectionId == sec.id).toList();
                  final sd = chs.where((c) => widget.progress.completed.contains(c.id)).length;
                  final sp = sd / chs.length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(sec.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text('$sd / ${chs.length} (${(sp * 100).round()}%)'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: sp,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                          color: Color(sec.colorValue),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('प्रगती रीसेट करा'),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('प्रगती रीसेट करायची का?'),
                content: const Text('तुमचे सर्व गुण आणि पूर्ण केलेली प्रकरणे शून्यावर जातील.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('नाही')),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('होय, रीसेट करा')),
                ],
              ),
            );
            if (ok == true) {
              await widget.progress.resetAll();
              _refresh();
            }
          },
        ),
      ],
    );
  }

  Widget _statCard(BuildContext context, String val, String label, Color color) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: cs.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cs.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Text(val, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
