import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/api_exception.dart';
import '../../data/providers.dart';

class Citation {
  const Citation({required this.n, required this.documentId, required this.title, this.url, this.page, this.citedText = ''});
  final int n;
  final String documentId, title, citedText;
  final String? url;
  final int? page;
  factory Citation.fromJson(Map j) => Citation(
        n: (j['n'] as num?)?.toInt() ?? 0,
        documentId: j['documentId'] as String? ?? '',
        title: j['title'] as String? ?? '',
        url: j['url'] as String?,
        page: (j['page'] as num?)?.toInt(),
        citedText: j['citedText'] as String? ?? '',
      );
}

/// One SSE event from /chat/ask.
typedef ChatEvent = ({String event, Map<String, dynamic> data});

/// Split a chunk stream into SSE events; returns parsed events and the unfinished tail.
({List<ChatEvent> events, String rest}) parseSse(String buffer) {
  final blocks = buffer.replaceAll('\r\n', '\n').split('\n\n');
  final rest = blocks.removeLast();
  final events = <ChatEvent>[];
  for (final block in blocks) {
    var event = 'message';
    final data = <String>[];
    for (final line in block.split('\n')) {
      if (line.startsWith('event:')) {
        event = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        data.add(line.substring(5).replaceFirst(RegExp('^ '), ''));
      }
    }
    if (data.isEmpty) continue;
    try {
      final j = jsonDecode(data.join('\n'));
      if (j is Map<String, dynamic>) events.add((event: event, data: j));
    } catch (_) {}
  }
  return (events: events, rest: rest);
}

/// A question and its (possibly streaming) answer; [marks] place citation numbers in the text.
class Turn {
  const Turn({
    required this.key,
    required this.question,
    this.text = '',
    this.marks = const [],
    this.citations = const [],
    this.status,
    this.messageId,
    this.conversationId,
    this.feedback,
    this.streaming = true,
    this.failed,
  });
  final String key, question, text;
  final List<({int at, int n})> marks;
  final List<Citation> citations;
  final String? status, messageId, conversationId, failed;
  final int? feedback;
  final bool streaming;

  Turn copyWith({String? text, List<({int at, int n})>? marks, List<Citation>? citations, String? status, String? messageId, String? conversationId, int? feedback, bool? streaming, String? failed}) =>
      Turn(
        key: key,
        question: question,
        text: text ?? this.text,
        marks: marks ?? this.marks,
        citations: citations ?? this.citations,
        status: status ?? this.status,
        messageId: messageId ?? this.messageId,
        conversationId: conversationId ?? this.conversationId,
        feedback: feedback ?? this.feedback,
        streaming: streaming ?? this.streaming,
        failed: failed ?? this.failed,
      );

  factory Turn.stored(Map j, String conversationId) => Turn(
        key: j['id'] as String,
        question: j['question'] as String? ?? '',
        text: j['answer'] as String? ?? '',
        citations: [for (final c in j['citations'] as List? ?? const []) Citation.fromJson(c as Map)],
        status: j['status'] as String?,
        messageId: j['id'] as String,
        conversationId: conversationId,
        feedback: (j['feedback'] as num?)?.toInt(),
        streaming: false,
      );

  /// Apply one server event.
  Turn apply(ChatEvent ev) {
    final d = ev.data;
    switch (ev.event) {
      case 'meta':
        return copyWith(messageId: d['messageId'] as String?, conversationId: d['conversationId'] as String?);
      case 'delta':
        return copyWith(text: text + (d['text'] as String? ?? ''));
      case 'citation':
        final c = Citation.fromJson(d);
        final dup = marks.any((m) => m.at == text.length && m.n == c.n);
        return copyWith(citations: citations.any((x) => x.n == c.n) ? citations : [...citations, c], marks: dup ? marks : [...marks, (at: text.length, n: c.n)]);
      case 'replace':
        return copyWith(text: d['text'] as String? ?? '', marks: const [], citations: const []);
      case 'done':
        final cs = [for (final c in d['citations'] as List? ?? const []) Citation.fromJson(c as Map)];
        return copyWith(
            status: d['status'] as String?, messageId: d['messageId'] as String?, conversationId: d['conversationId'] as String?, citations: cs.isEmpty ? citations : cs, streaming: false);
      case 'error':
        return copyWith(failed: d['message'] as String? ?? 'error', streaming: false, status: 'error');
    }
    return this;
  }
}

/// Text with citation numbers inserted at their positions: each item is a String or an int.
List<Object> segments(String text, List<({int at, int n})> marks) {
  final out = <Object>[];
  var pos = 0;
  for (final m in [...marks]..sort((a, b) => a.at.compareTo(b.at))) {
    final at = m.at.clamp(0, text.length);
    if (at > pos) out.add(text.substring(pos, at));
    out.add(m.n);
    if (at > pos) pos = at;
  }
  if (pos < text.length) out.add(text.substring(pos));
  return out;
}

/// In-app route for a library source (`upasona:library/<id>`), the web URL for http(s), else null.
String? sourceTarget(Citation c) {
  final url = c.url;
  if (url == null) return null;
  final m = RegExp(r'^upasona:(?://)?library/([\w-]+)').firstMatch(url);
  if (m != null) return '/library/${m.group(1)}';
  return RegExp('^https?://').hasMatch(url) ? url : null;
}

const traditions = ['general', 'vaishnava', 'shaiva', 'shakta', 'smarta', 'advaita', 'dvaita', 'vishishtadvaita'];

class ChatState {
  const ChatState({this.turns = const [], this.conversationId, this.traditions = const {}, this.error});
  final List<Turn> turns;
  final String? conversationId;
  final Set<String> traditions;
  final Object? error;
  bool get streaming => turns.any((t) => t.streaming);
}

class ChatController extends Notifier<ChatState> {
  CancelToken? _cancel;

  @override
  ChatState build() {
    ref.onDispose(() => _cancel?.cancel());
    return const ChatState();
  }

  void _update(String key, Turn Function(Turn t) f) =>
      state = ChatState(turns: [for (final t in state.turns) t.key == key ? f(t) : t], conversationId: state.conversationId, traditions: state.traditions, error: state.error);

  void _set({List<Turn>? turns, String? conversationId, Set<String>? traditions, Object? error, bool clearError = false, bool newChat = false}) => state = ChatState(
        turns: turns ?? state.turns,
        conversationId: newChat ? null : conversationId ?? state.conversationId,
        traditions: traditions ?? state.traditions,
        error: clearError ? null : error ?? state.error,
      );

  void toggleTradition(String t) => _set(traditions: state.traditions.contains(t) ? ({...state.traditions}..remove(t)) : {...state.traditions, t});

  void reset() {
    _cancel?.cancel();
    _set(turns: const [], newChat: true, clearError: true);
  }

  void stop() => _cancel?.cancel();

  void setFeedback(String key, int rating) => _update(key, (t) => t.copyWith(feedback: rating));

  Future<void> open(String id) async {
    _cancel?.cancel();
    final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/chat/conversations/$id');
    _set(turns: [for (final m in j['messages'] as List? ?? const []) Turn.stored(m as Map, id)], conversationId: id, clearError: true);
  }

  Future<void> ask(String question) async {
    final q = question.trim();
    if (q.isEmpty || state.streaming) return;
    final key = const Uuid().v4();
    _set(turns: [...state.turns, Turn(key: key, question: q)], clearError: true);
    final cancel = _cancel = CancelToken();
    try {
      final res = await ref.read(apiClientProvider).dio.post<ResponseBody>(
            '/chat/ask',
            data: {'question': q, 'conversationId': ?state.conversationId, if (state.traditions.isNotEmpty) 'traditions': state.traditions.toList(), 'stream': true},
            options: Options(responseType: ResponseType.stream, headers: {'Accept': 'text/event-stream'}, validateStatus: (_) => true, receiveTimeout: const Duration(minutes: 3)),
            cancelToken: cancel,
          );
      final status = res.statusCode ?? 0;
      final body = res.data!.stream.cast<List<int>>().transform(utf8.decoder);
      if (status >= 400) {
        final raw = await body.join();
        Object? j;
        try {
          j = jsonDecode(raw);
        } catch (_) {}
        final ra = int.tryParse(res.headers.value('retry-after') ?? '');
        throw ApiException(status, ApiException.messageOf(j, status), retryAfter: ra == null ? null : Duration(seconds: ra));
      }
      var buf = '';
      await for (final chunk in body) {
        final p = parseSse(buf + chunk);
        buf = p.rest;
        for (final ev in p.events) {
          _update(key, (t) => t.apply(ev));
          if (ev.event == 'meta' || ev.event == 'done') _set(conversationId: ev.data['conversationId'] as String?);
        }
      }
      if (buf.trim().isNotEmpty) {
        for (final ev in parseSse('$buf\n\n').events) {
          _update(key, (t) => t.apply(ev));
        }
      }
      _update(key, (t) => t.streaming ? t.copyWith(streaming: false, status: t.status ?? (t.text.isEmpty ? 'error' : 'answered')) : t);
      ref.invalidate(conversationsProvider);
    } catch (e) {
      final stopped = e is DioException && CancelToken.isCancel(e);
      _update(key, (t) => t.copyWith(streaming: false, status: stopped ? 'stopped' : (t.status ?? 'error')));
      if (!stopped) _set(error: e is DioException ? ApiException.fromDio(e) : e);
    }
  }
}

final chatProvider = NotifierProvider<ChatController, ChatState>(ChatController.new);

typedef Conversation = ({String id, String? title, String updatedAt});

final conversationsProvider = FutureProvider<List<Conversation>>((ref) async => [
      for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/chat/conversations'))
        (id: (c as Map)['id'] as String, title: c['title'] as String?, updatedAt: c['updatedAt'] as String? ?? ''),
    ]);
