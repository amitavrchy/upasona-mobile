import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The product's name, the same in every interface language.
const productName = 'Daily Vedic Life';

/// Bangladesh Agniveer's own tagline: Bangla from its logo and website, English from its
/// YouTube channel. It publishes no Hindi version, so Hindi shows the Bangla.
({String text, Locale locale}) orgTagline(String lang) => lang == 'en'
    ? (text: 'Fearless Knights of Truth', locale: const Locale('en'))
    : (text: 'সত্য প্রকাশে নির্ভীক সৈনিক', locale: const Locale('bn'));

/// The Daily Vedic Life mark (the Om with the flame on the saffron tile).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 48, this.label = false});
  final double size;

  /// Announce the logo to screen readers (off where the name is printed next to it).
  final bool label;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset('assets/images/dvl_logo.png', width: size, height: size, filterQuality: FilterQuality.medium, errorBuilder: (_, _, _) => SizedBox(width: size, height: size));
    return label ? Semantics(image: true, label: AppLocalizations.of(context).appLogoLabel, child: ExcludeSemantics(child: img)) : ExcludeSemantics(child: img);
  }
}

/// Bangladesh Agniveer's logo, round.
class AgniveerLogo extends StatelessWidget {
  const AgniveerLogo({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: AppLocalizations.of(context).orgLogoLabel,
    child: ExcludeSemantics(
      child: ClipOval(
        child: Image.asset('assets/images/agniveer_logo.jpg', width: size, height: size, fit: BoxFit.cover, filterQuality: FilterQuality.medium, errorBuilder: (_, _, _) => SizedBox(width: size, height: size)),
      ),
    ),
  );
}

/// "Daily Vedic Life by Bangladesh Agniveer": the organisation's logo, name and tagline.
class OrgMark extends StatelessWidget {
  const OrgMark({super.key, this.logoSize = 44, this.color, this.center = true});
  final double logoSize;
  final Color? color;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final fg = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final tagline = orgTagline(Localizations.localeOf(context).languageCode);
    return Semantics(
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          AgniveerLogo(size: logoSize),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.brandByOrg, style: t.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w600, decoration: TextDecoration.none)),
                Text(tagline.text, locale: tagline.locale, style: t.bodySmall?.copyWith(color: fg, fontStyle: FontStyle.italic, decoration: TextDecoration.none)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
