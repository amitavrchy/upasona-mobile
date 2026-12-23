import 'package:material_ui/material_ui.dart';

import '../../core/tenant/tenant.dart';
import '../../l10n/app_localizations.dart';

/// One app feature reachable from a hub. [route] is null until the feature screen exists.
class FeatureEntry {
  const FeatureEntry(this.icon, this.label, {this.route});
  final IconData icon;
  final String Function(AppLocalizations) label;
  final String? route;

  /// The organisation feature this belongs to (hidden when the organisation turns it off).
  String? get feature => route == null ? null : featureOfLocation(route!);
}

/// Hub contents. Features register their route here as they are built.
abstract final class FeatureCatalog {
  static final practice = [
    FeatureEntry(Icons.wb_twilight, (l) => l.featUpasona, route: '/upasona'),
    FeatureEntry(Icons.air, (l) => l.featPranayam, route: '/pranayam'),
    FeatureEntry(Icons.self_improvement, (l) => l.featAshtanga, route: '/ashtanga'),
    FeatureEntry(Icons.auto_awesome, (l) => l.featMantra, route: '/daily'),
    FeatureEntry(Icons.bedtime_outlined, (l) => l.nightMantra, route: '/daily?slot=night'),
    FeatureEntry(Icons.task_alt, (l) => l.trackerTitle, route: '/tracker'),
  ];
  static final learn = [
    FeatureEntry(Icons.menu_book, (l) => l.featScripture, route: '/scripture'),
    FeatureEntry(Icons.translate, (l) => l.featSanskrit, route: '/sanskrit'),
    FeatureEntry(Icons.abc, (l) => l.featHindi, route: '/sanskrit?subject=hindi'),
    FeatureEntry(Icons.local_library, (l) => l.featLibrary, route: '/library'),
    FeatureEntry(Icons.quiz, (l) => l.featQuiz, route: '/quiz'),
    FeatureEntry(Icons.child_care, (l) => l.featKids, route: '/kids'),
    FeatureEntry(Icons.question_answer_outlined, (l) => l.chatTitle, route: '/chat'),
  ];
  static final listen = [
    FeatureEntry(Icons.music_note, (l) => l.featBhajan, route: '/bhajan'),
    FeatureEntry(Icons.smart_display, (l) => l.featVideos, route: '/videos'),
    FeatureEntry(Icons.co_present_outlined, (l) => l.featSadhayClass, route: '/videos?category=sadhay_class'),
  ];
  static final more = [
    FeatureEntry(Icons.calendar_month, (l) => l.featPanjika, route: '/panjika'),
    FeatureEntry(Icons.badge_outlined, (l) => l.featNames, route: '/names'),
    FeatureEntry(Icons.workspace_premium_outlined, (l) => l.premiumTitle, route: '/premium'),
  ];
  static final community = [
    FeatureEntry(Icons.temple_hindu, (l) => l.featTemples, route: '/temples'),
    FeatureEntry(Icons.person_outline, (l) => l.featPandits, route: '/pandits'),
  ];

  /// Taking part in the organisation (the Songothon tab).
  static final sangathan = [
    FeatureEntry(Icons.card_membership, (l) => l.featMembership, route: '/membership'),
    FeatureEntry(Icons.event, (l) => l.featEvents, route: '/events'),
    FeatureEntry(Icons.volunteer_activism, (l) => l.featDonations, route: '/donate'),
    FeatureEntry(Icons.forum, (l) => l.featForum, route: '/forum'),
  ];
}
