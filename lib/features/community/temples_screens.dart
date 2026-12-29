import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/location/location.dart';
import '../../core/settings/settings.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';
import 'common.dart';
import 'temples_data.dart';

const _tiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

Widget _osmMap({required LatLng center, double zoom = 12, List<Marker> markers = const [], void Function(LatLng p)? onTap}) => FlutterMap(
      options: MapOptions(initialCenter: center, initialZoom: zoom, onTap: onTap == null ? null : (_, p) => onTap(p)),
      children: [
        TileLayer(urlTemplate: _tiles, userAgentPackageName: 'app.upasona.mobile'),
        MarkerLayer(markers: markers),
        SimpleAttributionLayer(builder: (_) => const Text('© OpenStreetMap contributors')),
      ],
    );

/// Search temples, find ones near you (list or map), favourites and submissions.
class TemplesScreen extends ConsumerStatefulWidget {
  const TemplesScreen({super.key});
  @override
  ConsumerState<TemplesScreen> createState() => _TemplesScreenState();
}

class _TemplesScreenState extends ConsumerState<TemplesScreen> {
  final _q = TextEditingController();
  TempleQuery _query = (q: '', lat: null, lng: null, radiusKm: 25);
  bool _map = false, _locating = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _nearMe() async {
    final l = context.l10n;
    setState(() => _locating = true);
    final p = await ref.read(deviceLocationProvider).current();
    if (!mounted) return;
    setState(() => _locating = false);
    if (p == null) return snack(context, l.templesLocationDenied);
    setState(() => _query = (q: '', lat: p.lat, lng: p.lng, radiusKm: _query.radiusKm));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(templesProvider(_query));
    final near = _query.lat != null;
    final signedIn = ref.watch(authProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(l.templesTitle), actions: [
        IconButton(tooltip: _map ? l.templesList : l.templesMap, icon: Icon(_map ? Icons.list : Icons.map_outlined), onPressed: () => setState(() => _map = !_map)),
        if (signedIn)
          PopupMenuButton<String>(
            tooltip: l.moreActions,
            onSelected: (v) => context.push(v),
            itemBuilder: (_) => [
              PopupMenuItem(value: '/temples/favorites', child: Text(l.favorites)),
              PopupMenuItem(value: '/temples/submit', child: Text(l.templesSubmit)),
              PopupMenuItem(value: '/temples/submissions', child: Text(l.templesMySubmissions)),
            ],
          ),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            controller: _q,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(hintText: l.templesSearch, prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder()),
            onSubmitted: (v) => setState(() => _query = (q: v, lat: null, lng: null, radiusKm: _query.radiusKm)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            FilterChip(
              avatar: _locating ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location, size: 18),
              label: Text(l.templesNearMe),
              selected: near,
              onSelected: (on) => on ? _nearMe() : setState(() => _query = (q: _q.text, lat: null, lng: null, radiusKm: _query.radiusKm)),
            ),
            if (near)
              DropdownButton<int>(
                value: _query.radiusKm,
                underline: const SizedBox.shrink(),
                items: [for (final r in const [5, 10, 25, 50, 100]) DropdownMenuItem(value: r, child: Text('${l.templesRadius} $r km'))],
                onChanged: (r) => setState(() => _query = (q: '', lat: _query.lat, lng: _query.lng, radiusKm: r ?? 25)),
              ),
          ]),
        ),
        Expanded(
          child: switch (res) {
            AsyncValue(:final value?) when value.items.isEmpty => emptyView(near ? l.templesNoneNear(_query.radiusKm) : l.templesEmpty),
            AsyncValue(:final value?) when _map => _TemplesMap(temples: value.items, me: near ? LatLng(_query.lat!, _query.lng!) : null),
            AsyncValue(:final value?) => NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.extentAfter < 300) ref.read(templesProvider(_query).notifier).loadMore();
                  return false;
                },
                child: ListView(children: [for (final t in value.items) _TempleTile(t, lang: lang)]),
              ),
            AsyncError(:final error) => retryView(context, error, () => ref.invalidate(templesProvider(_query))),
            _ => spinner,
          },
        ),
      ]),
    );
  }
}

class _TempleTile extends StatelessWidget {
  const _TempleTile(this.t, {required this.lang});
  final Temple t;
  final String lang;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListTile(
      leading: const Icon(Icons.temple_hindu),
      title: Row(children: [
        Flexible(child: Text(t.name.pick(lang))),
        if (t.verified) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.verified, size: 16, color: Theme.of(context).colorScheme.primary, semanticLabel: l.templesVerified)),
      ]),
      subtitle: Text([t.city ?? t.address, if (t.distanceM != null) distanceLabel(t.distanceM!)].where((s) => s.isNotEmpty).join(' · ')),
      onTap: () => context.push('/temples/${t.id}'),
    );
  }
}

class _TemplesMap extends ConsumerWidget {
  const _TemplesMap({required this.temples, this.me});
  final List<Temple> temples;
  final LatLng? me;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider).languageCode;
    final cs = Theme.of(context).colorScheme;
    final center = me ?? (temples.isEmpty ? const LatLng(23.81, 90.41) : LatLng(temples.first.lat, temples.first.lng));
    return _osmMap(center: center, zoom: me != null ? 12 : 6, markers: [
      if (me != null) Marker(point: me!, width: 20, height: 20, child: Icon(Icons.my_location, color: cs.primary, size: 20)),
      for (final t in temples)
        Marker(
          point: LatLng(t.lat, t.lng),
          width: 40,
          height: 40,
          child: Semantics(
            button: true,
            label: t.name.pick(lang),
            child: GestureDetector(onTap: () => context.push('/temples/${t.id}'), child: Icon(Icons.location_on, color: cs.error, size: 40)),
          ),
        ),
    ]);
  }
}

class TempleScreen extends ConsumerWidget {
  const TempleScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(templeProvider(id));
    final signedIn = ref.watch(authProvider) is SignedIn;
    final fav = (ref.watch(templeFavoritesProvider).value ?? const []).any((t) => t.id == id);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.name.pick(lang) ?? l.templesTitle), actions: [
        if (signedIn && res.hasValue)
          IconButton(
            tooltip: fav ? l.removeFromFavorites : l.addToFavorites,
            icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
            onPressed: () => guarded(context, () => setTempleFavorite(ref, id, !fav)),
          ),
      ]),
      body: switch (res) {
        AsyncData(value: final x) => ListView(children: [
            if (x.coverUrl != null) AspectRatio(aspectRatio: 16 / 9, child: SavedImage(x.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(x.name.pick(lang), style: t.headlineSmall),
                Text(x.verified ? l.templesVerified : l.templesUnverified, style: t.bodySmall),
                if (x.description != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(x.description!.pick(lang), style: t.bodyLarge)),
              ]),
            ),
            ListTile(leading: const Icon(Icons.place_outlined), title: Text(l.templesAddress), subtitle: Text([x.address, x.city, x.country].whereType<String>().where((s) => s.isNotEmpty).join(', '))),
            ListTile(
              leading: const Icon(Icons.directions),
              title: Text(l.templesDirections),
              onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/directions?to=${x.lat},${x.lng}'), mode: LaunchMode.externalApplication),
            ),
            SizedBox(height: 200, child: _osmMap(center: LatLng(x.lat, x.lng), zoom: 15, markers: [Marker(point: LatLng(x.lat, x.lng), width: 40, height: 40, child: const Icon(Icons.location_on, size: 40, color: Colors.red))])),
            if (x.arati.isNotEmpty) ...[
              Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: Text(l.templesArati, style: t.titleMedium)),
              for (final a in x.arati) ListTile(dense: true, leading: const Icon(Icons.schedule), title: Text(a.label.pick(lang)), trailing: Text(a.time)),
            ],
            if (x.openingHours != null) ListTile(leading: const Icon(Icons.access_time), title: Text(x.openingHours!.pick(lang))),
            if (x.phone != null || x.email != null || x.website != null) Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: Text(l.templesContact, style: t.titleMedium)),
            if (x.phone != null) ListTile(leading: const Icon(Icons.phone), title: Text(x.phone!), onTap: () => launchUrl(Uri(scheme: 'tel', path: x.phone))),
            if (x.email != null) ListTile(leading: const Icon(Icons.email_outlined), title: Text(x.email!), onTap: () => launchUrl(Uri(scheme: 'mailto', path: x.email))),
            if (x.website != null) ListTile(leading: const Icon(Icons.language), title: Text(x.website!), onTap: () => launchUrl(Uri.parse(x.website!), mode: LaunchMode.externalApplication)),
            if (signedIn) ListTile(leading: const Icon(Icons.edit_note), title: Text(l.templesSuggestEdit), onTap: () => context.push('/temples/submit?templeId=${x.id}')),
            if (x.attribution != null) Padding(padding: const EdgeInsets.all(16), child: Text(x.attribution!, style: t.bodySmall)),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(templeProvider(id))),
        _ => spinner,
      },
    );
  }
}

class TempleFavoritesScreen extends ConsumerWidget {
  const TempleFavoritesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(templeFavoritesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.favorites)),
      body: switch (res) {
        AsyncData(:final value) when value.isEmpty => emptyView(l.emptyList),
        AsyncData(:final value) => ListView(children: [for (final t in value) _TempleTile(t, lang: lang)]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(templeFavoritesProvider)),
        _ => spinner,
      },
    );
  }
}

class TempleSubmissionsScreen extends ConsumerWidget {
  const TempleSubmissionsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(templeSubmissionsProvider);
    String status(String s) => switch (s) { 'approved' => l.templesStatusApproved, 'rejected' => l.templesStatusRejected, _ => l.templesStatusPending };
    return Scaffold(
      appBar: AppBar(title: Text(l.templesMySubmissions)),
      body: switch (res) {
        AsyncData(:final value) when value.isEmpty => emptyView(l.emptyList),
        AsyncData(:final value) => ListView(children: [
            for (final s in value) ListTile(title: Text(s.name.pick(lang)), subtitle: s.note == null ? null : Text(s.note!), trailing: Chip(label: Text(status(s.status)))),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(templeSubmissionsProvider)),
        _ => spinner,
      },
    );
  }
}

/// Add a temple, or suggest a correction to one ([templeId]); a moderator reviews it.
class TempleSubmitScreen extends ConsumerStatefulWidget {
  const TempleSubmitScreen({super.key, this.templeId});
  final String? templeId;
  @override
  ConsumerState<TempleSubmitScreen> createState() => _TempleSubmitScreenState();
}

class _TempleSubmitScreenState extends ConsumerState<TempleSubmitScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _address = TextEditingController(), _city = TextEditingController(), _country = TextEditingController(text: 'BD');
  final _phone = TextEditingController(), _website = TextEditingController(), _note = TextEditingController();
  LatLng? _point;
  bool _busy = false, _prefilled = false;

  @override
  void dispose() {
    for (final c in [_name, _address, _city, _country, _phone, _website, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    if (!_form.currentState!.validate()) return;
    if (_point == null) return snack(context, l.templesPickOnMap);
    setState(() => _busy = true);
    final lang = ref.read(settingsProvider).languageCode;
    final ok = await guarded(context, () async {
      await ref.read(apiClientProvider).post<dynamic>('/me/temples/submissions', body: {
        'templeId': ?widget.templeId,
        'data': {
          'name': {lang: _name.text.trim()},
          'address': _address.text.trim(),
          if (_city.text.trim().isNotEmpty) 'city': _city.text.trim(),
          'country': _country.text.trim().toUpperCase(),
          'latitude': _point!.latitude,
          'longitude': _point!.longitude,
          if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
          if (_website.text.trim().isNotEmpty) 'website': _website.text.trim(),
        },
        if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
      });
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(templeSubmissionsProvider);
      snack(context, l.templesSubmitted);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    if (widget.templeId != null && !_prefilled) {
      final t = ref.watch(templeProvider(widget.templeId!)).value;
      if (t != null) {
        _prefilled = true;
        _name.text = t.name.pick(lang);
        _address.text = t.address;
        _city.text = t.city ?? '';
        _country.text = t.country;
        _phone.text = t.phone ?? '';
        _website.text = t.website ?? '';
        _point = LatLng(t.lat, t.lng);
      }
    }
    String? req(String? v) => (v?.trim().length ?? 0) < 2 ? l.templesName : null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.templeId == null ? l.templesSubmit : l.templesSuggestEdit)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(l.templesSubmitHelp, style: Theme.of(context).textTheme.bodySmall),
          TextFormField(controller: _name, decoration: InputDecoration(labelText: l.templesName), validator: req),
          TextFormField(controller: _address, decoration: InputDecoration(labelText: l.templesAddress), validator: (v) => (v?.trim().length ?? 0) < 3 ? l.templesAddress : null),
          TextFormField(controller: _city, decoration: InputDecoration(labelText: l.templesCity)),
          TextFormField(
            controller: _country,
            maxLength: 2,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l.templesCountry),
            validator: (v) => RegExp(r'^[A-Za-z]{2}$').hasMatch(v?.trim() ?? '') ? null : l.templesCountry,
          ),
          TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.templesPhone)),
          TextFormField(controller: _website, keyboardType: TextInputType.url, decoration: InputDecoration(labelText: l.templesWebsite)),
          const SizedBox(height: 12),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
            Text(_point == null ? l.templesNoLocation : '${_point!.latitude.toStringAsFixed(4)}, ${_point!.longitude.toStringAsFixed(4)}'),
            TextButton.icon(
              icon: const Icon(Icons.my_location),
              label: Text(l.templesUseLocation),
              onPressed: () async {
                final p = await ref.read(deviceLocationProvider).current();
                if (!context.mounted) return;
                p == null ? snack(context, l.templesLocationDenied) : setState(() => _point = LatLng(p.lat, p.lng));
              },
            ),
          ]),
          Text(l.templesPickOnMap, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          SizedBox(
            height: 220,
            child: _osmMap(
              center: _point ?? const LatLng(23.81, 90.41),
              zoom: _point == null ? 6 : 14,
              markers: [if (_point != null) Marker(point: _point!, width: 40, height: 40, child: const Icon(Icons.location_on, size: 40, color: Colors.red))],
              onTap: (p) => setState(() => _point = p),
            ),
          ),
          TextFormField(controller: _note, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: l.templesNote)),
          const SizedBox(height: 12),
          FilledButton(onPressed: _busy ? null : _submit, child: Text(l.submit)),
        ]),
      ),
    );
  }
}
