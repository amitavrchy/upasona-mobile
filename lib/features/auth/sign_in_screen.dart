import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/error_text.dart';
import '../onboarding/onboarding_screen.dart' show languageNames;
import 'auth_controller.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.redirect});

  /// Where to go after signing in.
  final String? redirect;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  var _channel = OtpChannel.email;
  final _dest = TextEditingController();
  final _code = TextEditingController();
  String? _sentTo;
  String? _error;
  bool _busy = false;
  bool _apple = false;
  int _cooldown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    ref.read(socialSignInProvider).appleAvailable().then((v) => mounted ? setState(() => _apple = v) : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _dest.dispose();
    _code.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _cooldown <= 1) {
        t.cancel();
        if (mounted) setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  String? _normalized() => _channel == OtpChannel.email ? (AuthInput.isEmail(_dest.text) ? _dest.text.trim() : null) : AuthInput.phone(_dest.text);

  Future<void> _run(Future<void> Function() fn) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await fn();
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final d = _normalized();
    if (d == null) {
      setState(() => _error = _channel == OtpChannel.email ? context.l10n.invalidEmail : context.l10n.invalidPhone);
      return;
    }
    await _run(() async {
      await ref.read(authProvider.notifier).requestOtp(_channel, d);
      setState(() => _sentTo = d);
      _startCooldown();
    });
  }

  Future<void> _verify() async {
    if (!AuthInput.isCode(_code.text)) {
      setState(() => _error = context.l10n.invalidCode);
      return;
    }
    await _run(() async {
      await ref.read(authProvider.notifier).verifyOtp(_channel, _sentTo!, _code.text.trim());
      _done();
    });
  }

  Future<void> _social(Future<bool> Function() fn) => _run(() async {
    if (await fn()) _done();
  });

  void _changeDestination() {
    _code.clear();
    setState(() {
      _sentTo = null;
      _error = null;
    });
  }

  void _done() {
    if (mounted) context.go(widget.redirect ?? '/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final social = ref.watch(socialSignInProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.signInTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          children: [
            ContentWidth(
              maxWidth: 480,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    const _LanguageSwitch(),
                    const SizedBox(height: 16),
                    const Center(child: BrandLogo(size: 88, label: true)),
                    const SizedBox(height: 16),
                    Semantics(header: true, child: Text(l10n.welcomeTitle, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center)),
                    const SizedBox(height: 8),
                    Text(l10n.signInSubtitle, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    _Hint(icon: Icons.login, text: l10n.signInReturning),
                    const SizedBox(height: 8),
                    _Hint(icon: Icons.person_add_alt_1_outlined, text: l10n.signInNewUser),
                    const SizedBox(height: 24),
                    if (_sentTo == null) ...[
                      SegmentedButton<OtpChannel>(
                        segments: [
                          ButtonSegment(value: OtpChannel.email, label: Text(l10n.email), icon: const Icon(Icons.email_outlined)),
                          ButtonSegment(value: OtpChannel.sms, label: Text(l10n.phone), icon: const Icon(Icons.phone_outlined)),
                        ],
                        selected: {_channel},
                        onSelectionChanged: _busy
                            ? null
                            : (s) => setState(() {
                                _channel = s.first;
                                _error = null;
                              }),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('destination'),
                        controller: _dest,
                        enabled: !_busy,
                        keyboardType: _channel == OtpChannel.email ? TextInputType.emailAddress : TextInputType.phone,
                        autofillHints: [_channel == OtpChannel.email ? AutofillHints.email : AutofillHints.telephoneNumber],
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          labelText: _channel == OtpChannel.email ? l10n.email : l10n.phone,
                          hintText: _channel == OtpChannel.email ? l10n.emailHint : l10n.phoneHint,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: _busy ? null : _send, child: Text(l10n.sendCode)),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(child: Text(l10n.codeSentTo(_sentTo!), style: theme.textTheme.bodyMedium)),
                          TextButton(onPressed: _busy ? null : _changeDestination, child: Text(l10n.changeDestination)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('code'),
                        controller: _code,
                        enabled: !_busy,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _verify(),
                        style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 8),
                        decoration: InputDecoration(labelText: l10n.enterCode),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: _busy ? null : _verify, child: Text(l10n.verify)),
                      TextButton(onPressed: _busy || _cooldown > 0 ? null : _send, child: Text(_cooldown > 0 ? l10n.resendIn(_cooldown) : l10n.resendCode)),
                    ],
                    if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                        ),
                      ),
                    if (social.googleAvailable || _apple) ...[
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(l10n.or)),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (social.googleAvailable)
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _social(ref.read(authProvider.notifier).signInWithGoogle),
                        icon: const Icon(Icons.g_mobiledata, size: 28),
                        label: Text(l10n.continueWithGoogle),
                      ),
                    if (_apple) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _social(ref.read(authProvider.notifier).signInWithApple),
                        icon: const Icon(Icons.apple),
                        label: Text(l10n.continueWithApple),
                      ),
                    ],
                    const SizedBox(height: 32),
                    const OrgMark(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// bn / en / hi, right on the sign-in screen so the first screen is already readable.
class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(settingsProvider.select((s) => s.languageCode));
    return Semantics(
      label: context.l10n.language,
      container: true,
      child: Center(
        child: SegmentedButton<String>(
          key: const Key('language-switch'),
          showSelectedIcon: false,
          segments: [for (final e in languageNames.entries) ButtonSegment(value: e.key, label: Text(e.value))],
          selected: {languageNames.containsKey(code) ? code : 'bn'},
          onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setLanguage(s.first),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      Icon(icon, size: 20, color: cs.primary),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
    ]);
  }
}
