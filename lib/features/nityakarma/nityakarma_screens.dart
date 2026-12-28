import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/shell.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tts/tts.dart';
import 'nityakarma_data.dart';
import 'nityakarma_search.dart';

/// The texts are Bangla in every interface language, so their numbers are too.
String _no(int n) => NumberFormat.decimalPattern('bn').format(n);

class _RiteBody extends StatelessWidget {
  const _RiteBody({required this.rite, required this.id});
  final Rite rite;
  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final note = t.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.5);
    final mantra = t.titleMedium?.copyWith(height: 1.75, fontWeight: FontWeight.w600);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (rite.note != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(rite.note!, style: note)),
      for (final v in rite.verses)
        if (v.at != null)
          // Said while touching a part of the body: the mantra, then the part.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 3, child: Text(v.text, style: mantra)),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: Padding(padding: const EdgeInsets.only(top: 4), child: Text(v.at!, style: note))),
            ]),
          )
        else ...[
          Text(v.text, style: mantra),
          if (v.ref != null) Text('[${v.ref}]', style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
          const SizedBox(height: 10),
        ],
      if (rite.after != null) Text(rite.after!, style: note),
      if (rite.meaning != null) ...[
        const Divider(),
        Row(children: [
          Text(l.mantraMeaning, style: t.labelLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.w700)),
          SpeakButton(id: 'rite:$id', text: rite.meaning!, lang: 'bn'),
        ]),
        Text(rite.meaning!, style: t.bodyMedium?.copyWith(height: 1.6)),
      ],
    ]);
  }
}

/// Credit for the texts.
class NityakarmaSource extends StatelessWidget {
  const NityakarmaSource({super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text('${context.l10n.textSource}: $nityakarmaSource', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      );
}

/// One step of the sandhya, shown inside an upasona session. Works without a connection.
class SandhyaStepCard extends StatelessWidget {
  const SandhyaStepCard({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(
              header: true,
              child: Text(sandhyaSteps[index].title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
            ),
            const SizedBox(height: 8),
            _RiteBody(rite: sandhyaSteps[index], id: 'sandhya-$index'),
          ]),
        ),
      );
}

/// The Mantras tab (/nityakarma) — mantras for the acts of a day; each opens to its verses and
/// meaning. The search icon opens a field that takes Bangla or Banglish.
class NityakarmaScreen extends StatefulWidget {
  const NityakarmaScreen({super.key});
  @override
  State<NityakarmaScreen> createState() => _NityakarmaScreenState();
}

class _NityakarmaScreenState extends State<NityakarmaScreen> {
  final _query = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _close() => setState(() {
        _searching = false;
        _query.clear();
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final found = searchNityakarma(_query.text);
    return PopScope(
      // The phone's back button leaves the search first.
      canPop: !_searching,
      onPopInvokedWithResult: (popped, _) => popped ? null : _close(),
      child: Scaffold(
        appBar: _searching
            ? AppBar(
                automaticallyImplyLeading: false,
                leading: IconButton(tooltip: l.close, icon: const Icon(Icons.arrow_back), onPressed: _close),
                titleSpacing: 0,
                title: TextField(
                  controller: _query,
                  autofocus: true,
                  // Autocorrect would rewrite Banglish as English words.
                  autocorrect: false,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(hintText: l.nityakarmaSearch, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
                  onChanged: (_) => setState(() {}),
                ),
                actions: [if (_query.text.isNotEmpty) IconButton(tooltip: l.clear, icon: const Icon(Icons.close), onPressed: () => setState(_query.clear))],
              )
            : AppBar(title: Text(l.featNityakarma), actions: [
                IconButton(tooltip: l.search, icon: const Icon(Icons.search), onPressed: () => setState(() => _searching = true)),
                const ShellActions(),
              ]),
        // Not SelectableText: inside a tile it would read the tile's saved open state as its scroll offset.
        body: SelectionArea(child: ListView.builder(
          padding: const EdgeInsets.only(top: 12),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: found.length + 1,
          itemBuilder: (_, i) {
            if (i == found.length) {
              return ContentWidth(
                child: found.isEmpty ? Padding(padding: const EdgeInsets.all(24), child: Text(l.noResults, textAlign: TextAlign.center)) : const NityakarmaSource(),
              );
            }
            final (no, rite) = found[i];
            return ContentWidth(
              key: ValueKey(no),
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  key: PageStorageKey('nityakarma-$no'),
                  title: Text('${_no(no)}. ${rite.title}'),
                  shape: const Border(),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [_RiteBody(rite: rite, id: 'nityakarma-$no')],
                ),
              ),
            );
          },
        )),
      ),
    );
  }
}
