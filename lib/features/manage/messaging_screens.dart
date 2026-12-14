import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../data/providers.dart';
import '../community/common.dart';
import 'messaging.dart';

/// Pick people, write (or pick) a message, then tap a person: their SMS app or WhatsApp opens
/// with the number and text filled in, and the staff member presses send there.
class MessagingScreen extends ConsumerStatefulWidget {
  const MessagingScreen({super.key});

  @override
  ConsumerState<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends ConsumerState<MessagingScreen> {
  final _body = TextEditingController();
  final _search = TextEditingController();
  String _audience = 'members';
  String _q = '';
  Channel? _channel;
  Template? _template;
  final _done = <String>{};

  @override
  void initState() {
    super.initState();
    _body.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _body.dispose();
    _search.dispose();
    super.dispose();
  }

  bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  void _insert(String key) {
    final sel = _body.selection;
    final at = sel.isValid ? sel.start : _body.text.length;
    final end = sel.isValid ? sel.end : _body.text.length;
    final token = '{$key}';
    _body.value = TextEditingValue(text: _body.text.replaceRange(at, end, token), selection: TextSelection.collapsed(offset: at + token.length));
  }

  Future<void> _log(Channel channel, List<({String? userId, String phone, String body})> entries) async {
    try {
      await ref.read(apiClientProvider).post<Object?>('/admin/messaging/log', body: {
        'channel': channel.name,
        if (_template != null) 'templateId': _template!.id,
        'entries': [for (final e in entries) {if (e.userId != null) 'userId': e.userId, 'phone': e.phone, 'body': e.body}],
      });
    } catch (_) {
      // The message itself went through the phone; a missed log line is not worth stopping for.
    }
  }

  Future<void> _sendTo(Recipient r, Channel channel, MessagingSettings s) async {
    final l10n = context.l10n;
    final text = messageFor(_body.text, r.vars, s.signature);
    if (channel == Channel.whatsapp && r.whatsapp == null) return snack(context, l10n.noWhatsAppNumber);
    final uri = channel == Channel.sms ? smsUri([r.phone], text, ios: _ios) : whatsappUri(r.whatsapp!, text);
    final ok = await ref.read(urlOpenerProvider)(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!ok) return snack(context, channel == Channel.sms ? l10n.couldNotOpenSms : l10n.couldNotOpenWhatsApp);
    setState(() => _done.add(r.userId));
    unawaited(_log(channel, [(userId: r.userId, phone: r.phone, body: text)]));
  }

  Future<void> _sendGroup(List<Recipient> people, MessagingSettings s) async {
    final text = messageFor(_body.text, {'org': s.org}, s.signature);
    final ok = await ref.read(urlOpenerProvider)(smsUri([for (final r in people) r.phone], text, ios: _ios), mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!ok) return snack(context, context.l10n.couldNotOpenSms);
    setState(() => _done.addAll(people.map((r) => r.userId)));
    unawaited(_log(Channel.sms, [for (final r in people) (userId: r.userId, phone: r.phone, body: text)]));
  }

  String _audienceLabel(String a) {
    final l = context.l10n;
    return switch (a) {
      'members' => l.audienceMembers,
      'owing' => l.audienceOwing,
      'pending' => l.audiencePending,
      'staff' => l.audienceStaff,
      _ => l.audienceAll,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = Theme.of(context).textTheme;
    final query = (audience: _audience, q: _q);
    final data = ref.watch(recipientsProvider(query));
    final templates = ref.watch(templatesProvider).value ?? const <Template>[];
    final settings = data.value?.settings;
    final channels = settings?.channels ?? const [Channel.sms, Channel.whatsapp];
    final channel = channels.contains(_channel) ? _channel! : channels.firstOrNull;
    final people = data.value?.people ?? const <Recipient>[];
    final ready = _body.text.trim().isNotEmpty && channel != null;
    final left = unfilled(_body.text).difference(placeholders.toSet());

    return Scaffold(
      appBar: AppBar(title: Text(l10n.messagePeople), actions: [
        IconButton(tooltip: l10n.messageLog, icon: const Icon(Icons.history), onPressed: () => context.push('/manage/messages/log')),
      ]),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(recipientsProvider(query).future),
        child: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l10n.messagingHowItWorks, style: t.bodySmall)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Text(l10n.messageTo, style: t.titleSmall),
              const SizedBox(height: 4),
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final a in audiences)
                  ChoiceChip(label: Text(_audienceLabel(a)), selected: _audience == a, onSelected: (_) => setState(() => _audience = a)),
              ]),
              const SizedBox(height: 8),
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.searchPeople,
                  suffixIcon: _q.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clear,
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() {
                            _search.clear();
                            _q = '';
                          }),
                        ),
                ),
                onSubmitted: (v) => setState(() => _q = v),
              ),
              const SizedBox(height: 16),
              if (channels.isEmpty)
                Text(l10n.messagingOff, style: t.bodyMedium)
              else ...[
                if (channels.length > 1)
                  SegmentedButton<Channel>(
                    segments: [
                      ButtonSegment(value: Channel.sms, icon: const Icon(Icons.sms_outlined), label: Text(l10n.channelSms)),
                      ButtonSegment(value: Channel.whatsapp, icon: const Icon(Icons.chat_outlined), label: Text(l10n.channelWhatsApp)),
                    ],
                    selected: {channel!},
                    onSelectionChanged: (s) => setState(() => _channel = s.first),
                  ),
                const SizedBox(height: 12),
                if (templates.where((x) => channel == null || x.fits(channel)).isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: _template?.id,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.messageTemplate),
                    items: [
                      for (final x in templates.where((x) => channel == null || x.fits(channel)))
                        DropdownMenuItem(value: x.id, child: Text(x.name, overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (id) {
                      final x = templates.firstWhere((x) => x.id == id);
                      setState(() => _template = x);
                      _body.text = x.body;
                    },
                  ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('message-body'),
                  controller: _body,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: l10n.messageText, alignLabelWithHint: true),
                ),
                const SizedBox(height: 4),
                Wrap(spacing: 6, children: [
                  for (final p in placeholders) ActionChip(label: Text('{$p}'), onPressed: () => _insert(p), visualDensity: VisualDensity.compact),
                ]),
                if (left.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l10n.unknownPlaceholders(left.map((k) => '{$k}').join(', ')), style: t.bodySmall)),
                if (settings != null && settings.signature.trim().isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 4), child: Text(l10n.signatureAdded(settings.signature.trim()), style: t.bodySmall)),
                if (channel == Channel.sms && ready && people.length > 1 && isSameForAll(_body.text)) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.groups_outlined),
                    label: Text(l10n.groupSms(people.length)),
                    onPressed: () => _sendGroup(people, settings!),
                  ),
                ],
              ],
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Text(l10n.peopleCount(people.length), style: t.titleSmall)),
                if (_done.isNotEmpty) Text(l10n.openedCount(_done.length), style: t.bodySmall),
              ]),
            ]),
          ),
          ...switch (data) {
            AsyncData() when people.isEmpty => [emptyView(l10n.noPeopleWithPhone)],
            AsyncData() => [
                for (final r in people)
                  ContentWidth(
                    child: ListTile(
                      key: ValueKey('recipient-${r.userId}'),
                      contentPadding: EdgeInsets.zero,
                      leading: _done.contains(r.userId) ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.person_outline),
                      title: Text(r.name?.isNotEmpty == true ? r.name! : r.phone),
                      subtitle: Text([
                        r.phone,
                        if (r.memberNo != null) r.memberNo!,
                        if (r.owedMonths > 0 && (r.vars['owed'] ?? '').isNotEmpty) l10n.owes(r.vars['owed']!),
                      ].join(' · ')),
                      trailing: channel == null
                          ? null
                          : IconButton.filledTonal(
                              tooltip: channel == Channel.sms ? l10n.sendSms : l10n.sendWhatsApp,
                              icon: Icon(channel == Channel.sms ? Icons.sms_outlined : Icons.chat_outlined),
                              onPressed: ready && (channel == Channel.sms || r.whatsapp != null) ? () => _sendTo(r, channel, settings!) : null,
                            ),
                    ),
                  ),
              ],
            AsyncError(:final error) => [retryView(context, error, () => ref.invalidate(recipientsProvider(query)))],
            _ => [spinner],
          },
        ]),
      ),
    );
  }
}

/// Messages staff opened their phone for, newest first.
class MessageLogScreen extends ConsumerWidget {
  const MessageLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final log = ref.watch(messageLogProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.messageLog)),
      body: switch (log) {
        AsyncData(:final value) when value.isEmpty => emptyView(l10n.noMessagesYet),
        AsyncData(:final value) => RefreshIndicator(
            onRefresh: () => ref.refresh(messageLogProvider.future),
            child: ListView.separated(
              itemCount: value.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final e = value[i];
                return ContentWidth(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(e.channel == 'whatsapp' ? Icons.chat_outlined : Icons.sms_outlined),
                    title: Text(e.userName?.isNotEmpty == true ? '${e.userName} · ${e.phone}' : e.phone),
                    subtitle: Text(
                      [e.body, [DateFormat.yMMMd(lang).add_jm().format(e.createdAt.toLocal()), if (e.sentBy != null) l10n.sentBy(e.sentBy!)].join(' · ')].join('\n'),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
            ),
          ),
        AsyncError(:final error) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(errorMessage(context, error)))),
        _ => spinner,
      },
    );
  }
}
