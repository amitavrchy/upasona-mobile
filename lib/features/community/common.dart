import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app.dart';
import '../../core/widgets/error_text.dart';

Widget retryView(BuildContext context, Object e, VoidCallback f) => Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(errorMessage(context, e), textAlign: TextAlign.center),
          TextButton(onPressed: f, child: Text(context.l10n.retry)),
        ]),
      ),
    );

const spinner = Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));

Widget emptyView(String text) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(text, textAlign: TextAlign.center)));

Widget signInPrompt(BuildContext context, String text, String next) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => context.push('/sign-in?next=$next'), child: Text(context.l10n.signInTitle)),
        ]),
      ),
    );

void snack(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Runs [f]; shows the error as a snackbar. Returns true on success.
Future<bool> guarded(BuildContext context, Future<void> Function() f) async {
  try {
    await f();
    return true;
  } catch (e) {
    if (context.mounted) snack(context, errorMessage(context, e));
    return false;
  }
}

/// Opens a URL (checkout pages, receipts); a seam so tests can record instead.
typedef UrlOpener = Future<bool> Function(Uri uri, {LaunchMode mode});
final urlOpenerProvider = Provider<UrlOpener>((ref) => (uri, {mode = LaunchMode.platformDefault}) => launchUrl(uri, mode: mode));
