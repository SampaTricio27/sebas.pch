import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Biggie's moods (guide, section 2). Each one is its own SVG.
enum BiggieMood {
  /// «Listo»: the normal state. Home, headers, empty states.
  ready('assets/biggie/biggie-listo.svg'),

  /// «¡Vamos!»: finishing a workout, starting a routine.
  letsGo('assets/biggie/biggie-vamos.svg'),

  /// «Sin aire»: days without training, small errors.
  outOfBreath('assets/biggie/biggie-sin-aire.svg'),

  /// «¡Racha!»: streaks, personal records, goals reached.
  streak('assets/biggie/biggie-racha.svg');

  const BiggieMood(this.asset);

  final String asset;

  String altText(AppLocalizations l10n) => switch (this) {
    ready => l10n.biggieAltReady,
    letsGo => l10n.biggieAltLetsGo,
    outOfBreath => l10n.biggieAltOutOfBreath,
    streak => l10n.biggieAltStreak,
  };
}

/// Biggie, the mascot. Rules from the guide:
/// - Always the SVG file, only scaled proportionally (never redrawn or
///   recolored in code).
/// - At most one Biggie per screen, never during an exercise in progress.
/// - On white, grey-blue or dark blue; never on orange.
/// - 10 % of its size as margin around it (included here).
/// - Alt text for screen readers, unless [decorative] (when a text next to
///   it already says the same).
class Biggie extends StatelessWidget {
  const Biggie({
    super.key,
    required this.mood,
    this.size = 96,
    this.decorative = false,
  });

  final BiggieMood mood;

  /// Height and width of the drawing, without the margin.
  final double size;
  final bool decorative;

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.asset(
      mood.asset,
      width: size,
      height: size,
      fit: BoxFit.contain, // keeps its proportions
      excludeFromSemantics: true,
    );
    return Padding(
      padding: EdgeInsets.all(size * 0.1),
      child: decorative
          ? picture
          : Semantics(
              image: true,
              label: mood.altText(AppLocalizations.of(context)),
              child: picture,
            ),
    );
  }
}

/// Biggie with a short, friendly text below: empty states and errors.
class BiggieMessage extends StatelessWidget {
  const BiggieMessage({
    super.key,
    required this.text,
    this.mood = BiggieMood.ready,
    this.size = 120,
  });

  final String text;
  final BiggieMood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Biggie(mood: mood, size: size),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
