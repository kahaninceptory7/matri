import 'package:flutter/widgets.dart';

/// Corner radii taken from the Matri Figma file.
abstract final class AppRadii {
  /// Email address / city select fields.
  static const Radius sm = Radius.circular(5);
  static const BorderRadius smAll = BorderRadius.all(sm);

  /// Full name / date of birth fields.
  static const Radius md = Radius.circular(8);
  static const BorderRadius mdAll = BorderRadius.all(md);

  /// About You card and its white fields (`468:3758`).
  static const Radius field = Radius.circular(28);
  static const BorderRadius fieldAll = BorderRadius.all(field);

  /// Primary buttons, OTP boxes, option cards.
  static const Radius lg = Radius.circular(12);
  static const BorderRadius lgAll = BorderRadius.all(lg);

  /// Pill option cards in the questionnaire steps (half of the 62px height).
  static const Radius optionCard = Radius.circular(31);
  static const BorderRadius optionCardAll = BorderRadius.all(optionCard);

  /// 8px progress track — a full pill at that height.
  static const Radius bar = Radius.circular(4);
  static const BorderRadius barAll = BorderRadius.all(bar);

  /// Text button ("Another Time").
  static const Radius pill = Radius.circular(24);
  static const BorderRadius pillAll = BorderRadius.all(pill);
}
