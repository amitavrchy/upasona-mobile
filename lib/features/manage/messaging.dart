// Messaging people through the staff member's own phone: the app opens the SMS app or WhatsApp
// with the number and the text filled in, and the person presses send. No SMS or WhatsApp API
// is used; the server only keeps a log of what was opened.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

enum Channel { sms, whatsapp }

const audiences = ['members', 'owing', 'pending', 'staff', 'all'];

/// Placeholders a message can use; the first four differ per person.
const placeholders = ['name', 'memberNo', 'owed', 'months', 'org'];
const personalPlaceholders = {'name', 'memberNo', 'owed', 'months'};

class MessagingSettings {
  const MessagingSettings({this.sms = true, this.whatsapp = true, this.signature = '', this.org = ''});
  final bool sms;
  final bool whatsapp;
  final String signature;
  final String org;

  factory MessagingSettings.fromJson(Map<String, dynamic> j) => MessagingSettings(
        sms: j['sms'] as bool? ?? true,
        whatsapp: j['whatsapp'] as bool? ?? true,
        signature: j['signature'] as String? ?? '',
        org: j['org'] as String? ?? '',
      );

  List<Channel> get channels => [if (sms) Channel.sms, if (whatsapp) Channel.whatsapp];
}

class Recipient {
  const Recipient({required this.userId, required this.phone, this.name, this.whatsapp, this.memberNo, this.owedMonths = 0, this.vars = const {}});
  final String userId;
  final String? name;
  final String phone;
  final String? whatsapp;
  final String? memberNo;
  final int owedMonths;
  final Map<String, String> vars;

  factory Recipient.fromJson(Map<String, dynamic> j) => Recipient(
        userId: j['userId'] as String,
        name: j['name'] as String?,
        phone: j['phone'] as String,
        whatsapp: j['whatsapp'] as String?,
        memberNo: j['memberNo'] as String?,
        owedMonths: (j['owedMonths'] as num?)?.toInt() ?? 0,
        vars: {for (final e in ((j['vars'] as Map?) ?? const {}).entries) '${e.key}': e.value == null ? '' : '${e.value}'},
      );
}

class Template {
  const Template({required this.id, required this.name, required this.body, this.channel = 'any'});
  final String id;
  final String name;
  final String body;
  final String channel;

  factory Template.fromJson(Map<String, dynamic> j) =>
      Template(id: j['id'] as String, name: j['name'] as String? ?? '', body: j['body'] as String? ?? '', channel: j['channel'] as String? ?? 'any');

  bool fits(Channel c) => channel == 'any' || channel == c.name;
}

/// Fill `{placeholders}`; unknown or empty ones stay visible so a typo shows.
String render(String body, Map<String, String> vars) => body.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
      final v = vars[m[1]];
      return v == null || v.isEmpty ? m[0]! : v;
    });

/// The message for one person, with the organisation's signature when it has one.
String messageFor(String body, Map<String, String> vars, String signature) {
  final text = render(body, vars).trim();
  final sig = signature.trim();
  return sig.isNotEmpty && !text.endsWith(sig) ? '$text\n$sig' : text;
}

/// Placeholders left in a text (empty values or typos).
Set<String> unfilled(String text) => {for (final m in RegExp(r'\{(\w+)\}').allMatches(text)) m[1]!};

/// The same text suits everyone: it can go as one group SMS.
bool isSameForAll(String body) => unfilled(body).intersection(personalPlaceholders).isEmpty;

/// Opens the phone's SMS app; several numbers make a group message where the phone supports it.
/// iOS reads `&body=` after the number(s), Android `?body=`.
Uri smsUri(List<String> phones, String text, {bool ios = false}) {
  final to = phones.map((p) => p.replaceAll(RegExp(r'[^\d+]'), '')).join(',');
  return Uri.parse('sms:$to${ios ? '&' : '?'}body=${Uri.encodeComponent(text)}');
}

/// Opens WhatsApp (app or web) on a chat with the number and the text typed in.
Uri whatsappUri(String number, String text) => Uri.parse('https://wa.me/${number.replaceAll(RegExp(r'\D'), '')}?text=${Uri.encodeComponent(text)}');

typedef RecipientQuery = ({String audience, String q});

final recipientsProvider = FutureProvider.autoDispose.family<({MessagingSettings settings, List<Recipient> people}), RecipientQuery>((ref, query) async {
  final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>(
    '/admin/messaging/recipients',
    query: {'audience': query.audience, 'q': query.q.trim(), 'limit': 500},
  );
  return (
    settings: MessagingSettings.fromJson((j['settings'] as Map).cast<String, dynamic>()),
    people: [for (final r in (j['recipients'] as List? ?? const [])) Recipient.fromJson((r as Map).cast<String, dynamic>())],
  );
});

final templatesProvider = FutureProvider.autoDispose<List<Template>>((ref) async {
  final j = await ref.read(apiClientProvider).get<List<dynamic>>('/admin/messaging/templates/active');
  return [for (final t in j) Template.fromJson((t as Map).cast<String, dynamic>())];
});

class LogEntry {
  const LogEntry({required this.channel, required this.phone, required this.body, required this.createdAt, this.userName, this.sentBy, this.template});
  final String channel;
  final String phone;
  final String body;
  final DateTime createdAt;
  final String? userName;
  final String? sentBy;
  final String? template;

  factory LogEntry.fromJson(Map<String, dynamic> j) => LogEntry(
        channel: j['channel'] as String? ?? 'sms',
        phone: j['phone'] as String? ?? '',
        body: j['body'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        userName: j['userName'] as String?,
        sentBy: j['sentBy'] as String?,
        template: j['template'] as String?,
      );
}

final messageLogProvider = FutureProvider.autoDispose<List<LogEntry>>((ref) async {
  final j = await ref.read(apiClientProvider).get<List<dynamic>>('/admin/messaging/log', query: {'limit': 200});
  return [for (final e in j) LogEntry.fromJson((e as Map).cast<String, dynamic>())];
});
