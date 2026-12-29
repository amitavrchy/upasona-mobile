import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/audio/player_widgets.dart';
import '../core/settings/settings.dart';
import '../core/site/site_settings.dart';
import '../core/tenant/tenant.dart';
import '../core/tenant/tenant_screens.dart';
import '../core/widgets/brand.dart';
import '../features/ashtanga/ashtanga_screens.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/starting_screen.dart';
import '../features/bhajan/bhajan_screens.dart';
import '../features/chat/chat_screens.dart';
import '../features/community/donations.dart';
import '../features/community/events.dart';
import '../features/community/forum.dart';
import '../features/community/membership.dart';
import '../features/community/onusthan.dart';
import '../features/community/pandits_screens.dart';
import '../features/community/temples_screens.dart';
import '../features/conduct/conduct.dart';
import '../features/daily/daily.dart';
import '../features/hub/feature_catalog.dart';
import '../features/kids/kids_data.dart';
import '../features/kids/kids_screens.dart';
import '../features/library/library_screens.dart';
import '../features/names/names_screens.dart';
import '../features/nityakarma/nityakarma_screens.dart';
import '../features/panjika/panjika_screens.dart';
import '../features/quiz/quiz_screens.dart';
import '../features/hub/hub_screen.dart';
import '../features/inbox/inbox.dart';
import '../features/manage/messaging_screens.dart';
import '../features/manage/payment_review.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/pranayam/pranayam_models.dart' show Level;
import '../features/pranayam/pranayam_screens.dart';
import '../features/premium/premium.dart';
import '../features/profile/profile_screen.dart';
import '../features/sanskrit/sanskrit_screens.dart';
import '../features/sangathan/sangathan_screen.dart';
import '../features/scripture/scripture_screens.dart';
import '../features/settings/notification_prefs.dart';
import '../features/settings/settings_screen.dart';
import '../features/today/today_screen.dart';
import '../features/upasona/alarm_help.dart';
import '../features/upasona/upasona_models.dart';
import '../features/upasona/upasona_screens.dart';
import '../features/videos/videos.dart';
import 'app.dart';
import 'shell.dart';

/// Route paths, shared by navigation code and deep links.
abstract final class Routes {
  static const today = '/';
  static const practice = '/practice';
  static const nityakarma = '/nityakarma';
  static const learn = '/learn';
  static const listen = '/listen';
  static const chat = '/chat';
  static const sangathan = '/sangathan';
  static const more = '/more';
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
  static const splash = '/starting';
  static const inbox = '/inbox';
  static const profile = '/profile';
  static const settings = '/settings';
  static const player = '/player';
  static const about = '/about';
  static const messages = '/manage/messages';
  static const messageLog = '/manage/messages/log';
  static const paymentReview = '/manage/payments';
  static const premium = '/premium';
  static const tracker = '/tracker';
}

/// Pure redirect rules (unit-tested).
String? redirectFor(
  String location, {
  required bool onboarded,
  required AuthState auth,
  bool kidMode = false,
  bool Function(String? feature)? featureOn,
  bool Function(String? feature)? premiumLocked,
  Uri? uri,
}) {
  // Signing in comes first: until then only the sign-in screen (with its code step and language switch) is open.
  final next = uri?.queryParameters['next'];
  if (auth is AuthUnknown) return location == Routes.splash ? null : _withNext(Routes.splash, location, uri);
  if (auth is SignedOut) {
    if (location == Routes.signIn) return null;
    final gate = location == Routes.splash || location == Routes.onboarding;
    return gate ? _withNext(Routes.signIn, _safeNext(next), null) : _withNext(Routes.signIn, location, uri);
  }
  // Signed in: region and notifications are set up once, then on to where the person was going.
  if (!onboarded) {
    if (location == Routes.onboarding) return null;
    final gate = location == Routes.splash || location == Routes.signIn;
    return gate ? _withNext(Routes.onboarding, _safeNext(next), null) : _withNext(Routes.onboarding, location, uri);
  }
  if (location == Routes.splash || location == Routes.signIn || location == Routes.onboarding) return _safeNext(next) ?? Routes.today;
  // A feature the organisation turned off can't be reached by a link or a notification either.
  if (featureOn != null && !featureOn(featureOfLocation(location))) return Routes.today;
  // Premium-only features open the premium page instead (the server refuses them anyway).
  final feature = featureOfLocation(location);
  if (premiumLocked != null && !kidMode && premiumLocked(feature)) return '${Routes.premium}?locked=$feature';
  // Kid mode keeps the device in the kids corner (the parents page inside it can leave).
  if (kidMode && !location.startsWith('/kids') && location != Routes.player) return '/kids';
  // Listen became a section of Learn.
  if (location == Routes.listen) return Routes.learn;
  return null;
}

String? _safeNext(String? next) =>
    next != null && next.startsWith('/') && !next.startsWith('//') && !next.startsWith(Routes.signIn) && !next.startsWith(Routes.splash) && !next.startsWith(Routes.onboarding) ? next : null;

/// [target] remembering where the person was headed (not for the home screen or the gates).
String _withNext(String target, String? location, Uri? uri) {
  final to = uri?.toString() ?? location;
  if (to == null || !to.startsWith('/') || to == Routes.today || to.startsWith(Routes.signIn) || to.startsWith(Routes.splash) || to.startsWith(Routes.onboarding)) {
    return target;
  }
  return Uri(path: target, queryParameters: {'next': to}).toString();
}

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(settingsProvider.select((s) => s.onboarded), (_, _) => refresh.value++);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.listen(kidModeProvider, (_, _) => refresh.value++);
  ref.listen(featureOnProvider, (_, _) => refresh.value++);
  ref.listen(premiumProvider.select((p) => p.value), (_, _) => refresh.value++);
  GoRoute tab(String path, Widget Function(BuildContext) b) => GoRoute(path: path, builder: (c, _) => b(c));
  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.today,
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      state.matchedLocation,
      onboarded: ref.read(settingsProvider).onboarded,
      auth: ref.read(authProvider),
      kidMode: ref.read(kidModeProvider),
      featureOn: ref.read(featureOnProvider),
      premiumLocked: (f) => ref.read(premiumProvider).value?.locks(f) ?? false,
      uri: state.uri,
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [tab(Routes.today, (_) => const TodayScreen())]),
          StatefulShellBranch(routes: [
            tab(Routes.practice, (c) => HubScreen(title: c.l10n.navPractice, sections: [(title: null, entries: FeatureCatalog.practice)])),
          ]),
          StatefulShellBranch(routes: [tab(Routes.nityakarma, (_) => const NityakarmaScreen())]),
          StatefulShellBranch(routes: [
            tab(
              Routes.learn,
              (c) => HubScreen(title: c.l10n.navLearn, sections: [(title: null, entries: FeatureCatalog.learn), (title: c.l10n.navListen, entries: FeatureCatalog.listen)]),
            ),
          ]),
          StatefulShellBranch(routes: [tab(Routes.sangathan, (_) => const SangathanScreen())]),
          StatefulShellBranch(routes: [tab(Routes.more, (c) => const _MoreScreen())]),
        ],
      ),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.onboarding, builder: (_, state) => OnboardingScreen(redirect: state.uri.queryParameters['next'])),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.splash, builder: (_, _) => const StartingScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.signIn, builder: (_, state) => SignInScreen(redirect: state.uri.queryParameters['next'])),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.inbox, builder: (_, _) => const InboxScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/settings/notifications', builder: (_, _) => const NotificationPrefsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/upasona', builder: (_, _) => const UpasonaScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/upasona/history', builder: (_, _) => const UpasonaHistoryScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/upasona/settings', builder: (_, _) => const UpasonaSettingsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/upasona/alarm-help', builder: (_, _) => const AlarmHelpScreen()),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/upasona/session/:slot',
        builder: (_, state) => UpasonaSessionScreen(slot: slotOf(state.pathParameters['slot']) ?? Slot.morning),
      ),
      GoRoute(parentNavigatorKey: _rootKey, path: '/pranayam', builder: (_, _) => const PranayamListScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/pranayam/history', builder: (_, _) => const PranayamHistoryScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/pranayam/:slug', builder: (_, s) => PranayamDetailScreen(slug: s.pathParameters['slug']!)),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/pranayam/:slug/session',
        builder: (_, s) => BreathingScreen(
          slug: s.pathParameters['slug']!,
          level: Level.values.where((l) => l.name == s.uri.queryParameters['level']).firstOrNull ?? Level.beginner,
          rounds: (int.tryParse(s.uri.queryParameters['rounds'] ?? '') ?? 5).clamp(1, 60),
        ),
      ),
      GoRoute(parentNavigatorKey: _rootKey, path: '/ashtanga', builder: (_, _) => const AshtangaScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/ashtanga/journal', builder: (_, _) => const JournalScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/scripture', builder: (_, _) => const ScriptureHomeScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/scripture/search', builder: (_, _) => const ScriptureSearchScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/scripture/bookmarks', builder: (_, _) => const BookmarksScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/scripture/plan/:id', builder: (_, s) => PlanReadingScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/scripture/:slug', builder: (_, s) => TextScreen(slug: s.pathParameters['slug']!)),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/scripture/:slug/:chapter',
        builder: (_, s) => ChapterScreen(slug: s.pathParameters['slug']!, number: int.tryParse(s.pathParameters['chapter']!) ?? 1),
      ),
      GoRoute(parentNavigatorKey: _rootKey, path: '/library', builder: (_, _) => const LibraryScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/library/:id', builder: (_, s) => BookScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/library/:id/read', builder: (_, s) => ReaderScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/daily', builder: (_, s) => DailyScreen(night: s.uri.queryParameters['slot'] == 'night')),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.tracker, builder: (_, s) => ConductScreen(date: s.uri.queryParameters['date'])),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.premium, builder: (_, s) => PremiumScreen(locked: s.uri.queryParameters['locked'])),
      GoRoute(parentNavigatorKey: _rootKey, path: '/panjika', builder: (_, s) => PanjikaScreen(key: ValueKey(s.uri.queryParameters['date']), date: s.uri.queryParameters['date'])),
      GoRoute(parentNavigatorKey: _rootKey, path: '/forum', builder: (_, _) => const ForumScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/forum/new', builder: (_, _) => const NewForumPostScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/videos', builder: (_, s) => VideosScreen(key: ValueKey(s.uri.queryParameters['category']), category: s.uri.queryParameters['category'] ?? '')),
      GoRoute(parentNavigatorKey: _rootKey, path: '/videos/favorites', builder: (_, _) => const VideoFavoritesScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/videos/:id', builder: (_, s) => VideoScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/forum/:id', builder: (_, s) => ForumPostScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/events', builder: (_, _) => const EventsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/events/mine', builder: (_, _) => const MyEventsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/events/:id', builder: (_, s) => EventScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/events/:id/contribute', builder: (_, s) => ContributeScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/donate', builder: (_, _) => const CampaignsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/donate/mine', builder: (_, _) => const MyDonationsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/donate/status/:id', builder: (_, s) => DonationStatusScreen(id: s.pathParameters['id']!, token: s.uri.queryParameters['token'])),
      GoRoute(parentNavigatorKey: _rootKey, path: '/donate/appeals/:id', builder: (_, s) => AppealScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/membership', builder: (_, _) => const MembershipScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/membership/pay', builder: (_, s) => PayDuesScreen(months: int.tryParse(s.uri.queryParameters['months'] ?? ''))),
      GoRoute(parentNavigatorKey: _rootKey, path: '/donate/:id', builder: (_, s) => CampaignScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/pandits', builder: (_, _) => const PanditsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/pandits/bookings', builder: (_, _) => const MyBookingsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/pandits/:id', builder: (_, s) => PanditScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/pandits/:id/book', builder: (_, s) => BookPanditScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/temples', builder: (_, _) => const TemplesScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/temples/favorites', builder: (_, _) => const TempleFavoritesScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/temples/submissions', builder: (_, _) => const TempleSubmissionsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/temples/submit', builder: (_, s) => TempleSubmitScreen(templeId: s.uri.queryParameters['templeId'])),
      GoRoute(parentNavigatorKey: _rootKey, path: '/temples/:id', builder: (_, s) => TempleScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/kids', builder: (_, _) => const KidsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/kids/story/:id', builder: (_, s) => KidsStoryScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/kids/parents', builder: (_, _) => const KidsParentsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/quiz', builder: (_, _) => const QuizHomeScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/quiz/play/:id', builder: (_, s) => QuizPlayScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/quiz/history', builder: (_, _) => const QuizHistoryScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/quiz/badges', builder: (_, _) => const BadgesScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/quiz/leaderboards', builder: (_, _) => const LeaderboardScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/names', builder: (_, _) => const NamesScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/names/favorites', builder: (_, _) => const NameFavoritesScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/names/shared/:token', builder: (_, s) => SharedNamesScreen(token: s.pathParameters['token']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/names/:id', builder: (_, s) => NameScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.chat, builder: (_, _) => const ChatScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/chat/history', builder: (_, _) => const ChatHistoryScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/bhajan', builder: (_, _) => const BhajanScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/bhajan/album/:id', builder: (_, s) => AlbumScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/bhajan/playlist/:id', builder: (_, s) => PlaylistScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/bhajan/track/:id', builder: (_, s) => TrackScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/panjika/festivals', builder: (_, _) => const FestivalsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/panjika/reminders', builder: (_, _) => const PanjikaRemindersScreen()),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/sanskrit',
        builder: (_, s) => SanskritHomeScreen(key: ValueKey(s.uri.queryParameters['subject']), subject: s.uri.queryParameters['subject'] == 'hindi' ? 'hindi' : 'sanskrit'),
      ),
      GoRoute(parentNavigatorKey: _rootKey, path: '/sanskrit/course/:slug', builder: (_, s) => CourseScreen(slug: s.pathParameters['slug']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/sanskrit/lesson/:id', builder: (_, s) => LessonScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/sanskrit/test/:id', builder: (_, s) => TestScreen(id: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: _rootKey, path: '/sanskrit/review', builder: (_, _) => const ReviewScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/sanskrit/certificates', builder: (_, _) => const CertificatesScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.player, builder: (_, _) => const PlayerScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.about, builder: (_, _) => const AboutOrganisationScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.messages, builder: (_, _) => const MessagingScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.messageLog, builder: (_, _) => const MessageLogScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: Routes.paymentReview, builder: (_, _) => const PaymentReviewScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class _MoreScreen extends ConsumerWidget {
  const _MoreScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tenant = ref.watch(tenantProvider);
    Widget link(IconData icon, String label, String route) =>
        ListTile(leading: Icon(icon), title: Text(label), trailing: const Icon(Icons.chevron_right), onTap: () => context.push(route));
    return HubScreen(
      title: l10n.navMore,
      sections: [(title: null, entries: FeatureCatalog.more), (title: l10n.sectionCommunity, entries: FeatureCatalog.community)],
      footer: [
        if (tenant != null) ...[
          Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 8), child: Text(tenant.name, style: Theme.of(context).textTheme.titleMedium)),
          link(Icons.info_outline, l10n.aboutOrganisation, Routes.about),
        ],
        Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 8), child: Text(l10n.sectionAccount, style: Theme.of(context).textTheme.titleMedium)),
        link(Icons.account_circle_outlined, l10n.profile, Routes.profile),
        link(Icons.notifications_none, l10n.inbox, Routes.inbox),
        link(Icons.settings_outlined, l10n.settings, Routes.settings),
        const PoweredByLine(),
        if (tenant == null) const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 24), child: OrgMark()),
      ],
    );
  }
}
