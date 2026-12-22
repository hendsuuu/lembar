import 'package:material_ui/material_ui.dart';

/// Colour roles. Green is money you have, orange is money that leaves,
/// gold is the accent.
@immutable
class LembarColors extends ThemeExtension<LembarColors> {
  const LembarColors({
    required this.background,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.soft,
    required this.knockout,
    required this.reference,
    required this.primary,
    required this.onPrimary,
    required this.hero,
    required this.onHero,
    required this.onHeroMuted,
    required this.spend,
    required this.spendMuted,
    required this.spendSoft,
    required this.danger,
    required this.food,
    required this.shopping,
    required this.bills,
    required this.transport,
    required this.fun,
    required this.other,
  });

  final Color background;
  final Color card;
  final Color ink;
  final Color muted;
  final Color line;
  final Color soft;

  /// Details cut out of solid icons.
  final Color knockout;

  /// Quiet marks: last month's line, empty rosettes, inactive dots.
  final Color reference;
  final Color primary;
  final Color onPrimary;
  final Color hero;
  final Color onHero;
  final Color onHeroMuted;
  final Color spend;
  final Color spendMuted;
  final Color spendSoft;
  final Color danger;
  final Color food;
  final Color shopping;
  final Color bills;
  final Color transport;
  final Color fun;
  final Color other;

  static const gold = Color(0xFFFFC83D);
  static const warning = Color(0xFFFFD45E);

  /// Dark ink for text on gold, warning yellow and hot heatmap cells.
  static const fir = Color(0xFF0B2A1F);

  static const light = LembarColors(
    background: Color(0xFFF1F9F4),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF0B2A1F),
    muted: Color(0xFF4F6B60),
    line: Color(0xFFDCEBE3),
    soft: Color(0xFFDDF3E7),
    knockout: Color(0xFFFFFFFF),
    reference: Color(0xFFA9C7B9),
    primary: Color(0xFF067F54),
    onPrimary: Color(0xFFFFFFFF),
    hero: Color(0xFF2BD08A),
    onHero: Color(0xFF08291D),
    onHeroMuted: Color(0xFF0B4430),
    spend: Color(0xFFFF7E3F),
    spendMuted: Color(0xFFFFD2BC),
    spendSoft: Color(0xFFFFEFE7),
    danger: Color(0xFFC8323C),
    food: Color(0xFFEE4266),
    shopping: Color(0xFF2F6BF2),
    bills: Color(0xFFE08A00),
    transport: Color(0xFF8B5CF6),
    fun: Color(0xFF0EA5A0),
    other: Color(0xFF6B8A9A),
  );

  static const dark = LembarColors(
    background: Color(0xFF0D1B15),
    card: Color(0xFF15291F),
    ink: Color(0xFFEAF7F0),
    muted: Color(0xFF9DBBAE),
    line: Color(0xFF24402F),
    soft: Color(0xFF1F382C),
    knockout: Color(0xFF15291F),
    reference: Color(0xFF4C7061),
    primary: Color(0xFF2BD08A),
    onPrimary: Color(0xFF08291D),
    hero: Color(0xFF0D7550),
    onHero: Color(0xFFF2FFF8),
    onHeroMuted: Color(0xFFC9F2DE),
    spend: Color(0xFFF2703D),
    spendMuted: Color(0xFF6B3E2B),
    spendSoft: Color(0xFF3A261D),
    danger: Color(0xFFFF8A8F),
    food: Color(0xFFF2506F),
    shopping: Color(0xFF4C83FF),
    bills: Color(0xFFD98A1A),
    transport: Color(0xFF9A72F5),
    fun: Color(0xFF17A8A2),
    other: Color(0xFF87A3B1),
  );

  @override
  LembarColors copyWith() => this;

  @override
  LembarColors lerp(LembarColors? other, double t) {
    if (other == null) return this;
    Color mix(Color Function(LembarColors c) role) => Color.lerp(role(this), role(other), t)!;
    return LembarColors(
      background: mix((c) => c.background),
      card: mix((c) => c.card),
      ink: mix((c) => c.ink),
      muted: mix((c) => c.muted),
      line: mix((c) => c.line),
      soft: mix((c) => c.soft),
      knockout: mix((c) => c.knockout),
      reference: mix((c) => c.reference),
      primary: mix((c) => c.primary),
      onPrimary: mix((c) => c.onPrimary),
      hero: mix((c) => c.hero),
      onHero: mix((c) => c.onHero),
      onHeroMuted: mix((c) => c.onHeroMuted),
      spend: mix((c) => c.spend),
      spendMuted: mix((c) => c.spendMuted),
      spendSoft: mix((c) => c.spendSoft),
      danger: mix((c) => c.danger),
      food: mix((c) => c.food),
      shopping: mix((c) => c.shopping),
      bills: mix((c) => c.bills),
      transport: mix((c) => c.transport),
      fun: mix((c) => c.fun),
      other: mix((c) => c.other),
    );
  }
}

extension LembarContext on BuildContext {
  LembarColors get colors => Theme.of(this).extension<LembarColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
