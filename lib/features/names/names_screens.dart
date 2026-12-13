import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/widgets/error_text.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'names_data.dart';

String genderLabel(AppLocalizations l, String g) => switch (g) { 'boy' => l.namesGenderBoy, 'girl' => l.namesGenderGirl, _ => l.namesGenderUnisex };

String originLabel(AppLocalizations l, String o) => switch (o) {
      'sanskrit' => l.namesOriginSanskrit,
      'bengali' => l.namesOriginBengali,
      'hindi' => l.namesOriginHindi,
      'tamil' => l.namesOriginTamil,
      'telugu' => l.namesOriginTelugu,
      'marathi' => l.namesOriginMarathi,
      'gujarati' => l.namesOriginGujarati,
      _ => l.namesOriginOther,
    };

IconData _genderIcon(String g) => switch (g) { 'boy' => Icons.male, 'girl' => Icons.female, _ => Icons.transgender };

Widget _retry(BuildContext context, Object e, VoidCallback f) => Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(errorMessage(context, e), textAlign: TextAlign.center),
          TextButton(onPressed: f, child: Text(context.l10n.retry)),
        ]),
      ),
    );

class _FavButton extends ConsumerWidget {
  const _FavButton(this.id);
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authProvider) is! SignedIn) return const SizedBox.shrink();
    final l = context.l10n;
    final on = ref.watch(nameFavoriteIdsProvider).contains(id);
    return IconButton(
      tooltip: on ? l.removeFromFavorites : l.addToFavorites,
      icon: Icon(on ? Icons.favorite : Icons.favorite_border, color: on ? Theme.of(context).colorScheme.error : null),
      onPressed: () => toggleNameFavorite(ref, id, !on),
    );
  }
}

class NameTile extends ConsumerWidget {
  const NameTile(this.n, {super.key});
  final BabyName n;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider).languageCode;
    final others = n.others(lang);
    return ListTile(
      leading: Icon(_genderIcon(n.gender), semanticLabel: genderLabel(context.l10n, n.gender)),
      title: Text(n.native(lang), style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text([if (others.isNotEmpty) others.join(' · '), n.meaning.pick(lang)].join('\n'), maxLines: 2, overflow: TextOverflow.ellipsis),
      isThreeLine: others.isNotEmpty,
      trailing: _FavButton(n.id),
      onTap: () => context.push('/names/${n.id}'),
    );
  }
}

/// Browse names by first letter, gender, nakshatra, rashi and origin, with search.
class NamesScreen extends ConsumerStatefulWidget {
  const NamesScreen({super.key});
  @override
  ConsumerState<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends ConsumerState<NamesScreen> {
  NameFilters? _f;
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  NameFilters _copy(NameFilters f, {String? letter, String? gender, int? Function()? nakshatra, int? Function()? rashi, String? origin, String? q}) => (
        script: f.script,
        letter: letter ?? f.letter,
        gender: gender ?? f.gender,
        nakshatra: nakshatra != null ? nakshatra() : f.nakshatra,
        rashi: rashi != null ? rashi() : f.rashi,
        origin: origin ?? f.origin,
        q: q ?? f.q,
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final f = _f ??= (script: scriptFor(lang), letter: '', gender: '', nakshatra: null, rashi: null, origin: '', q: '');
    void set(NameFilters v) => setState(() => _f = v);
    final meta = ref.watch(namesMetaProvider).value ?? const NamesMeta();
    final letters = ref.watch(lettersProvider(f.script)).value ?? const <String>[];
    final res = ref.watch(namesProvider(f));
    final count = activeFilters(f);
    final syllables = f.nakshatra == null ? null : meta.nakshatras.where((n) => n.number == f.nakshatra).firstOrNull?.syllables;

    return Scaffold(
      appBar: AppBar(title: Text(l.namesTitle), actions: [
        IconButton(tooltip: l.favorites, icon: const Icon(Icons.favorite_border), onPressed: () => context.push('/names/favorites')),
      ]),
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 400) ref.read(namesProvider(f).notifier).loadMore();
          return false;
        },
        child: ListView(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _q,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: l.namesSearch, prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder()),
              onSubmitted: (v) => set(_copy(f, q: v)),
            ),
          ),
          if (letters.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [
                for (final x in letters)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: ChoiceChip(
                      label: Text(x),
                      tooltip: '${l.namesLetter}: $x',
                      selected: f.letter == x,
                      onSelected: (on) => set(_copy(f, letter: on ? x : '')),
                    ),
                  ),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final g in const ['boy', 'girl', 'unisex'])
                FilterChip(label: Text(genderLabel(l, g)), selected: f.gender == g, onSelected: (on) => set(_copy(f, gender: on ? g : ''))),
              _Picker<int>(
                label: l.namesNakshatra,
                value: f.nakshatra,
                items: [for (final n in meta.nakshatras) (n.number, n.name.pick(lang))],
                onChanged: (v) => set(_copy(f, nakshatra: () => v)),
              ),
              _Picker<int>(
                label: l.namesRashi,
                value: f.rashi,
                items: [for (final r in meta.rashis) (r.number, r.name.pick(lang))],
                onChanged: (v) => set(_copy(f, rashi: () => v)),
              ),
              _Picker<String>(
                label: l.namesOrigin,
                value: f.origin.isEmpty ? null : f.origin,
                items: [for (final o in meta.origins) (o, originLabel(l, o))],
                onChanged: (v) => set(_copy(f, origin: v ?? '')),
              ),
              if (count > 0)
                TextButton(
                  onPressed: () {
                    _q.clear();
                    set((script: f.script, letter: '', gender: '', nakshatra: null, rashi: null, origin: '', q: ''));
                  },
                  child: Text(l.namesClear(count)),
                ),
            ]),
          ),
          if (syllables != null && syllables.isNotEmpty)
            Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: Text(l.namesSyllables(syllables.join(', ')), style: Theme.of(context).textTheme.bodySmall)),
          switch (res) {
            AsyncValue(:final value?) when value.items.isEmpty => Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(l.namesEmpty))),
            AsyncValue(:final value?) => Column(children: [
                for (final n in value.items) NameTile(n, key: ValueKey(n.id)),
                if (value.next != null) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              ]),
            AsyncError(:final error) => _retry(context, error, () => ref.invalidate(namesProvider(f))),
            _ => const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
          },
        ]),
      ),
    );
  }
}

/// A chip that opens a picker; shows the chosen value and clears on re-select.
class _Picker<T> extends StatelessWidget {
  const _Picker({required this.label, required this.value, required this.items, required this.onChanged});
  final String label;
  final T? value;
  final List<(T, String)> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = items.where((i) => i.$1 == value).firstOrNull;
    return InputChip(
      label: Text(current == null ? label : '$label: ${current.$2}'),
      selected: current != null,
      onDeleted: current == null ? null : () => onChanged(null),
      avatar: current == null ? const Icon(Icons.arrow_drop_down, size: 18) : null,
      onPressed: items.isEmpty
          ? null
          : () async {
              final picked = await showModalBottomSheet<(T, String)>(
                context: context,
                isScrollControlled: true,
                builder: (ctx) => SafeArea(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
                    child: ListView(shrinkWrap: true, children: [
                      ListTile(title: Text(label, style: Theme.of(ctx).textTheme.titleMedium)),
                      for (final i in items) ListTile(title: Text(i.$2), selected: i.$1 == value, onTap: () => Navigator.pop(ctx, i)),
                    ]),
                  ),
                ),
              );
              if (picked != null) onChanged(picked.$1);
            },
    );
  }
}

class NameScreen extends ConsumerWidget {
  const NameScreen({super.key, required this.id});
  final String id;

  Future<void> _share(BuildContext context, WidgetRef ref, BabyName n, String lang) async {
    String text = '${n.native(lang)}: ${n.meaning.pick(lang)}';
    try {
      final s = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/names/${n.id}/share', query: {'locale': lang});
      text = [s['text'] as String? ?? text, if (s['url'] != null) s['url'] as String].join('\n');
    } catch (_) {}
    await SharePlus.instance.share(ShareParams(text: text, subject: n.native(lang)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(nameProvider(id));
    final meta = ref.watch(namesMetaProvider).value ?? const NamesMeta();
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(actions: [
        if (res.value case final n?) ...[
          _FavButton(n.id),
          IconButton(tooltip: l.share, icon: const Icon(Icons.share), onPressed: () => _share(context, ref, n, lang)),
        ],
      ]),
      body: switch (res) {
        AsyncData(value: final n) => ListView(padding: const EdgeInsets.all(20), children: [
            Text(n.native(lang), style: t.displaySmall),
            if (n.others(lang).isNotEmpty) Text(n.others(lang).join(' · '), style: t.titleMedium),
            const SizedBox(height: 16),
            Text(l.namesMeaning, style: t.labelLarge),
            Text(n.meaning.pick(lang), style: t.bodyLarge),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Chip(avatar: Icon(_genderIcon(n.gender), size: 18), label: Text(genderLabel(l, n.gender))),
              Chip(label: Text('${l.namesOrigin}: ${originLabel(l, n.origin)}')),
              for (final x in n.nakshatras)
                if (meta.nakshatras.where((m) => m.number == x).firstOrNull case final m?) Chip(label: Text('${l.namesNakshatra}: ${m.name.pick(lang)}')),
              for (final x in n.rashis)
                if (meta.rashis.where((m) => m.number == x).firstOrNull case final m?) Chip(label: Text('${l.namesRashi}: ${m.name.pick(lang)}')),
            ]),
            if (n.attribution != null) Padding(padding: const EdgeInsets.only(top: 24), child: Text(n.attribution!, style: t.bodySmall)),
          ]),
        AsyncError(:final error) => _retry(context, error, () => ref.invalidate(nameProvider(id))),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class NameFavoritesScreen extends ConsumerWidget {
  const NameFavoritesScreen({super.key});

  Future<void> _shareList(BuildContext context, WidgetRef ref, List<String> ids) async {
    final l = context.l10n;
    final c = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.namesShareList),
        content: TextField(controller: c, maxLength: 80, decoration: InputDecoration(labelText: l.namesListTitle)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(l.share)),
        ],
      ),
    );
    if (title == null || !context.mounted) return;
    try {
      final r = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/me/names/shares', body: {if (title.isNotEmpty) 'title': title, 'nameIds': ids.take(100).toList()});
      final heading = title.isEmpty ? l.namesShared : title;
      await SharePlus.instance.share(ShareParams(text: '$heading\n${r['url']}', subject: heading));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) {
      return Scaffold(
        appBar: AppBar(title: Text(l.favorites)),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(l.namesSignInToSave),
            TextButton(onPressed: () => context.push('/sign-in?next=/names/favorites'), child: Text(l.signInTitle)),
          ]),
        ),
      );
    }
    final ids = ref.watch(nameFavoriteIdsProvider);
    final key = ids.join(',');
    final res = ref.watch(favoriteNamesProvider(key));
    return Scaffold(
      appBar: AppBar(title: Text(l.favorites), actions: [
        if (ids.isNotEmpty) IconButton(tooltip: l.namesShareList, icon: const Icon(Icons.ios_share), onPressed: () => _shareList(context, ref, ids)),
      ]),
      body: ids.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.namesNoFavorites, textAlign: TextAlign.center)))
          : switch (res) {
              AsyncValue(:final value?) => ListView(children: [for (final n in value) NameTile(n, key: ValueKey(n.id))]),
              AsyncError(:final error) => _retry(context, error, () => ref.invalidate(favoriteNamesProvider(key))),
              _ => const Center(child: CircularProgressIndicator()),
            },
    );
  }
}

/// A favourites list someone shared (opened from its link).
class SharedNamesScreen extends ConsumerWidget {
  const SharedNamesScreen({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(sharedListProvider(token));
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.title ?? l.namesShared)),
      body: switch (res) {
        AsyncData(:final value) => ListView(children: [
            if (DateTime.tryParse(value.createdAt) case final d?)
              Padding(padding: const EdgeInsets.all(16), child: Text(l.namesSharedCount(value.names.length, DateFormat.yMMMd(lang).format(d.toLocal())))),
            for (final n in value.names) NameTile(n, key: ValueKey(n.id)),
          ]),
        AsyncError(:final error) => _retry(context, error, () => ref.invalidate(sharedListProvider(token))),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
