import 'phone_material.dart';
import 'package:flutter_ics_homescreen/core/constants/colors.dart';

enum PhoneTone {
  primary,
  muted,
  accent,
  positive,
  negative,
  missed,
  warning,
  onAction,
  onSent
}

enum PhoneSurface { card, glass, banner, sent, inset, key, error }

enum PhoneActionKind {
  icon,
  circle,
  pill,
  hero,
  secondary,
  utility,
  callPrimary,
  filledCircle
}

enum PhoneTextRole {
  caller,
  device,
  title,
  section,
  body,
  subtitle,
  caption,
  label,
  button,
  key,
  keyHint,
  number,
  error,
  secondary,
  badge,
  utility,
  primaryAction
}

/// Phone and Messages share one four-pixel spacing scale and touch metrics.
abstract final class PhoneSpace {
  static const xs = 4.0,
      sm = 8.0,
      md = 12.0,
      lg = 16.0,
      xl = 24.0,
      xxl = 32.0,
      xxxl = 48.0;
}

abstract final class PhoneMetrics {
  static const searchWithKeyboard = 784.0,
      suggestionsPortrait = 288.0,
      suggestionsLandscape = 280.0;
  static const primaryActionWidth = 320.0,
      navigationTop = 80.0,
      navigationHeight = 120.0;
  static double textScale(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(20) / 20;
  static const wide = 700.0, bannerWide = 560.0;
  static const bannerMargin = 24.0,
      bannerTopMargin = 16.0,
      bannerAvatar = 112.0,
      bannerActionHeight = 84.0,
      bannerActionIcon = 36.0,
      listAction = 76.0;
  static const pageLeft = 120.0,
      pageRight = 24.0,
      dock = 160.0,
      listPage = 900.0;
  static const row = 128.0, avatar = 56.0, contactAvatar = 76.0, touch = 76.0;
  static const action = 96.0, hero = 120.0, key = 100.0, keypadStage = 488.0;
  static const callButton = 80.0, expandedKey = 144.0;
  static const callDeviceBar = 112.0, callWaitingAction = 80.0;
  static const callUtility = 112.0,
      callUtilityIcon = 40.0,
      callUtilityGridWidth = 560.0,
      callUtilityRowGap = 16.0,
      callUtilityFourColumnWidth = 4 * controlWidth + 3 * callUtilityRowGap,
      callPrimaryHeight = 108.0,
      callPrimaryWidth = 440.0,
      callBottomMargin = 72.0;
  static const callProfileAvatarMax = 300.0,
      callProfileStatus = 36.0,
      callProfileName = 56.0,
      callProfileNumber = 64.0,
      callParticipants = 116.0,
      callError = 112.0,
      callMinimumBody = 240.0;
  static double callProfileAvatarSize(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return (screen.width * .5)
        .clamp(0.0, (screen.height * .28).clamp(0.0, callProfileAvatarMax));
  }

  static double callProfileHeight(BuildContext context) =>
      callProfileAvatarSize(context) +
      (callProfileStatus + callProfileName + callProfileNumber) *
          callGridScale(context) +
      2 * PhoneSpace.lg +
      PhoneSpace.sm +
      2 * PhoneSpace.xs;
  static double callUtilityCellHeight(BuildContext context) =>
      callUtility + PhoneSpace.sm + 60 * callGridScale(context);
  static double callGridScale(BuildContext context) =>
      textScale(context).clamp(1.0, double.infinity);
  static double dialKeyHeight(double availableHeight,
          {required bool suggestions}) =>
      ((availableHeight -
                  inputHeight -
                  callButton -
                  3 * PhoneSpace.xl -
                  3 * PhoneSpace.sm -
                  (suggestions ? suggestionsPortrait : 0)) /
              4)
          .clamp(key, expandedKey);
  static double dialFooterHeight(double keyHeight, {double textScale = 1}) =>
      4 * keyHeight +
      3 * PhoneSpace.sm +
      PhoneSpace.lg +
      ((24 * 1.2 * textScale).ceilToDouble() + 2 * PhoneSpace.lg)
          .clamp(callButton, double.infinity) +
      PhoneSpace.xxl;
  static const controlWidth = 128.0,
      inputHeight = callButton,
      replyAction = inputHeight,
      listIcon = 24.0;
  static const inputPadding =
      EdgeInsets.only(left: PhoneSpace.lg, right: searchEndInset);
  static const badgePadding = EdgeInsets.symmetric(horizontal: 6, vertical: 2);
  static const searchIcon = 22.0, searchAction = 76.0, searchEndInset = 6.0;
  static const keyboard = 560.0, searchKeyboard = 564.0;
  static const messagePage = 600.0, conversationPage = 900.0;
  static const listInset =
      EdgeInsets.only(right: PhoneSpace.md, bottom: PhoneSpace.xl);
}

@immutable
class PhoneColors extends ThemeExtension<PhoneColors> {
  const PhoneColors(
      {required this.scheme,
      required this.card,
      required this.glass,
      required this.banner,
      required this.positive,
      required this.missed,
      required this.page});
  final ColorScheme scheme;
  final Color card, glass, banner, positive, missed, page;
  static const dark = PhoneColors(
      scheme: ColorScheme.dark(
          primary: AGLDemoColors.jordyBlueColor,
          primaryContainer: AGLDemoColors.buttonFillEnabledColor,
          onPrimaryContainer: Colors.white,
          secondary: AGLDemoColors.callPositiveColor,
          secondaryContainer: AGLDemoColors.callPositiveColor,
          onSecondaryContainer: Colors.white,
          error: AGLDemoColors.callNegativeColor,
          tertiary: AGLDemoColors.yellowColor,
          surface: AGLDemoColors.backgroundInsetColor,
          onSurface: Colors.white,
          onSurfaceVariant: AGLDemoColors.periwinkleColor,
          onSecondary: Colors.white,
          onError: Colors.white),
      card: AGLDemoColors.resolutionBlueColor,
      glass: AGLDemoColors.backgroundInsetColor,
      banner: AGLDemoColors.gradientBackgroundDarkColor,
      positive: AGLDemoColors.greenColor,
      missed: AGLDemoColors.lightRedColor,
      page: AGLDemoColors.backgroundInsetColor);
  Color tone(PhoneTone value) => switch (value) {
        PhoneTone.primary => scheme.onSurface,
        PhoneTone.onAction => scheme.onSecondary,
        PhoneTone.onSent => scheme.onPrimaryContainer,
        PhoneTone.muted => scheme.onSurfaceVariant,
        PhoneTone.accent => scheme.primary,
        PhoneTone.positive => positive,
        PhoneTone.negative => missed,
        PhoneTone.missed => missed,
        PhoneTone.warning => scheme.tertiary,
      };
  @override
  PhoneColors copyWith(
          {ColorScheme? scheme,
          Color? card,
          Color? glass,
          Color? banner,
          Color? positive,
          Color? missed,
          Color? page}) =>
      PhoneColors(
          scheme: scheme ?? this.scheme,
          card: card ?? this.card,
          glass: glass ?? this.glass,
          banner: banner ?? this.banner,
          positive: positive ?? this.positive,
          missed: missed ?? this.missed,
          page: page ?? this.page);
  @override
  PhoneColors lerp(covariant PhoneColors? other, double t) => other == null
      ? this
      : PhoneColors(
          scheme: ColorScheme.lerp(scheme, other.scheme, t),
          card: Color.lerp(card, other.card, t)!,
          glass: Color.lerp(glass, other.glass, t)!,
          banner: Color.lerp(banner, other.banner, t)!,
          positive: Color.lerp(positive, other.positive, t)!,
          missed: Color.lerp(missed, other.missed, t)!,
          page: Color.lerp(page, other.page, t)!);
}

abstract final class PhoneTheme {
  static const transparent = Colors.transparent;
  static const feedbackDuration = Durations.short2;
  static const feedbackCurve = Easing.standard;
  static BorderRadius cardRadius(PhoneSurface surface) =>
      BorderRadius.circular(surface == PhoneSurface.banner ? 20 : 24);
  static Color feedbackColor(BuildContext context) =>
      colors(context).scheme.primary.withValues(alpha: .12);

  static InputDecoration searchDecoration(
    BuildContext context, {
    required String hintText,
    Widget? suffixIcon,
  }) =>
      InputDecoration(
        hintText: hintText,
        hintStyle: text(context, PhoneTextRole.section)
            ?.copyWith(color: colors(context).scheme.onSurfaceVariant),
        filled: false,
        hoverColor: transparent,
        focusColor: transparent,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: PhoneSpace.md),
        suffixIcon: suffixIcon,
      );
  static PhoneColors colors(BuildContext context) =>
      Theme.of(context).extension<PhoneColors>() ?? PhoneColors.dark;
  static ThemeData data(ThemeData base) {
    final c = base.extension<PhoneColors>() ?? PhoneColors.dark;
    final text = base.textTheme;
    final body = (text.bodyMedium ?? const TextStyle())
        .copyWith(fontStyle: FontStyle.normal, height: 1.2);
    return base.copyWith(
      colorScheme: c.scheme,
      iconTheme: IconThemeData(color: c.scheme.onSurface),
      dialogTheme: DialogThemeData(backgroundColor: c.card),
      extensions: [
        ...base.extensions.values.where((e) => e is! PhoneColors),
        c
      ],
      textTheme: text.copyWith(
        headlineLarge: body.copyWith(
            fontSize: 40,
            fontWeight: FontWeight.w600,
            color: c.scheme.onSurface),
        headlineMedium: body.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.normal,
            color: c.scheme.onSurface),
        headlineSmall: body.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.normal,
            color: c.scheme.onSurface),
        titleLarge: body.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: c.scheme.onSurface),
        titleMedium: body.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: c.scheme.onSurface),
        titleSmall: body.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.normal,
            color: c.scheme.onSurface),
        bodyLarge: body.copyWith(fontSize: 24, color: c.scheme.onSurface),
        bodyMedium: text.bodyMedium?.copyWith(
            fontSize: 24,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: c.scheme.onSurfaceVariant),
        bodySmall: text.bodySmall
            ?.copyWith(fontSize: 24, color: c.scheme.onSurfaceVariant),
        labelLarge: body.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: c.scheme.onSurface),
        labelMedium: body.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: c.scheme.onSurface),
        labelSmall: body.copyWith(
            fontSize: 24,
            height: 1,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w600,
            color: c.scheme.onSurfaceVariant),
        displayMedium: body.copyWith(
            fontSize: 30,
            height: 1,
            fontWeight: FontWeight.w500,
            color: c.scheme.onSurface),
        displaySmall: body.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: c.scheme.onSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 80),
              padding: const EdgeInsets.symmetric(
                  horizontal: PhoneSpace.xl, vertical: PhoneSpace.lg),
              shape: const StadiumBorder(),
              elevation: 0)),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 80),
              padding: const EdgeInsets.symmetric(
                  horizontal: PhoneSpace.xl, vertical: PhoneSpace.lg),
              foregroundColor: c.scheme.onSurface,
              backgroundColor: c.scheme.surface,
              side: BorderSide(color: c.scheme.primary),
              shape: const StadiumBorder())),
      textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
              minimumSize: const Size(76, 76),
              foregroundColor: c.scheme.onSurfaceVariant)),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: c.scheme.surface,
          contentPadding: const EdgeInsets.all(PhoneSpace.xl),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none)),
    );
  }

  static TextStyle? text(BuildContext context, PhoneTextRole role) {
    final theme = Theme.of(context);
    final t = (theme.extension<PhoneColors>() == null ? data(theme) : theme)
        .textTheme;
    return switch (role) {
      PhoneTextRole.utility =>
        t.labelMedium?.copyWith(fontSize: 24, fontWeight: FontWeight.normal),
      PhoneTextRole.primaryAction =>
        t.labelLarge?.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
      PhoneTextRole.caller => t.headlineLarge,
      PhoneTextRole.device => t.headlineMedium,
      PhoneTextRole.title => t.titleLarge,
      PhoneTextRole.section => t.titleMedium,
      PhoneTextRole.body => t.bodyLarge,
      PhoneTextRole.subtitle => t.bodyMedium,
      PhoneTextRole.caption => t.bodySmall,
      PhoneTextRole.label => t.labelMedium,
      PhoneTextRole.button => t.labelLarge,
      PhoneTextRole.key => t.displayMedium,
      PhoneTextRole.keyHint => t.labelSmall,
      PhoneTextRole.number => t.displaySmall,
      PhoneTextRole.error => t.bodySmall?.copyWith(fontWeight: FontWeight.w500),
      PhoneTextRole.badge =>
        t.labelSmall?.copyWith(fontSize: 24, height: 1.2, letterSpacing: 0),
      PhoneTextRole.secondary =>
        t.labelMedium?.copyWith(fontSize: 24, fontWeight: FontWeight.w500),
    };
  }

  static BoxDecoration decoration(BuildContext context, PhoneSurface surface,
      {bool round = false,
      PhoneTone? borderTone,
      bool hovered = false,
      bool focused = false}) {
    final c = colors(context);
    final fill = switch (surface) {
      PhoneSurface.card => c.card,
      PhoneSurface.glass => c.glass,
      PhoneSurface.banner => c.banner,
      PhoneSurface.sent => c.scheme.primaryContainer,
      PhoneSurface.inset => c.scheme.surface,
      PhoneSurface.key => c.scheme.surface,
      PhoneSurface.error => c.card
    };
    return BoxDecoration(
      color: focused || hovered
          ? Color.alphaBlend(
              c.scheme.primary.withValues(alpha: focused ? .12 : .08), fill)
          : fill,
      shape: round ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: round ? null : cardRadius(surface),
      border: Border.all(
          color: borderTone == null
              ? c.scheme.primary.withValues(
                  alpha: focused
                      ? .8
                      : hovered
                          ? .45
                          : .2)
              : c.tone(borderTone),
          width: round && borderTone != null ? 2 : 1),
      boxShadow: round && borderTone != null
          ? [
              BoxShadow(
                  color: c.tone(borderTone).withValues(alpha: .35),
                  blurRadius: 24)
            ]
          : surface == PhoneSurface.banner
              ? [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: .5),
                      blurRadius: 24,
                      offset: const Offset(0, 8)),
                  BoxShadow(
                      color: c.scheme.primary.withValues(alpha: .12),
                      blurRadius: 12)
                ]
              : null,
    );
  }

  static ButtonStyle actionStyle(
      BuildContext context, PhoneTone tone, PhoneActionKind kind) {
    final c = colors(context);
    final fill = switch (tone) {
      PhoneTone.positive => c.scheme.secondary,
      PhoneTone.negative => c.scheme.error,
      _ => kind == PhoneActionKind.secondary
          ? c.card.withValues(alpha: .78)
          : c.scheme.surface
    };
    final theme = Theme.of(context);
    final base = (theme.extension<PhoneColors>() == null ? data(theme) : theme)
        .elevatedButtonTheme
        .style!;
    return base.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.disabled) ? c.scheme.surface : fill),
      foregroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.disabled)
              ? c.scheme.onSurfaceVariant.withValues(alpha: .4)
              : c.scheme.onSecondary),
      padding: kind == PhoneActionKind.callPrimary
          ? const WidgetStatePropertyAll(EdgeInsets.symmetric(
              horizontal: PhoneSpace.lg, vertical: PhoneSpace.sm))
          : base.padding,
      side: WidgetStatePropertyAll(BorderSide(
          color: c
              .tone(tone)
              .withValues(alpha: kind == PhoneActionKind.secondary ? .85 : .4),
          width: kind == PhoneActionKind.secondary ? 1.5 : 1)),
      minimumSize: WidgetStatePropertyAll(kind == PhoneActionKind.hero
          ? const Size(0, 120)
          : kind == PhoneActionKind.secondary
              ? const Size(0, PhoneMetrics.callWaitingAction)
              : kind == PhoneActionKind.callPrimary
                  ? const Size(0, PhoneMetrics.callPrimaryHeight)
                  : const Size(0, 80)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              kind == PhoneActionKind.secondary ? 27 : 40))),
    );
  }

  static BoxDecoration deviceBadgeDecoration(
          BuildContext context, bool ready) =>
      BoxDecoration(
          color: colors(context)
              .tone(ready ? PhoneTone.positive : PhoneTone.muted)
              .withValues(alpha: .12),
          borderRadius: BorderRadius.circular(40));

  static ButtonStyle filledIconStyle(BuildContext context, PhoneTone tone) {
    final c = colors(context);
    final fill = tone == PhoneTone.negative
        ? c.scheme.error
        : c.scheme.secondaryContainer;
    return ElevatedButton.styleFrom(
      backgroundColor: fill,
      foregroundColor: c.scheme.onSecondaryContainer,
      disabledBackgroundColor: fill.withValues(alpha: .25),
      disabledForegroundColor:
          c.scheme.onSecondaryContainer.withValues(alpha: .4),
      padding: EdgeInsets.zero,
      elevation: 0,
      minimumSize: const Size.square(PhoneMetrics.replyAction),
      side: BorderSide.none,
      shape: const CircleBorder(),
    );
  }

  static BoxDecoration unreadBadgeDecoration(BuildContext context) =>
      BoxDecoration(
          color: colors(context).scheme.secondary,
          borderRadius: BorderRadius.circular(14));

  static ButtonStyle inlineIconStyle(BuildContext context, PhoneTone tone) =>
      IconButton.styleFrom(
          foregroundColor: colors(context).tone(tone),
          disabledForegroundColor:
              colors(context).tone(tone).withValues(alpha: .4),
          backgroundColor: Colors.transparent,
          side: BorderSide.none,
          padding: EdgeInsets.zero,
          minimumSize: const Size.square(PhoneMetrics.searchAction),
          fixedSize: const Size.square(PhoneMetrics.searchAction),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap);

  static ButtonStyle iconStyle(
      BuildContext context, PhoneTone tone, bool selected,
      {bool control = false}) {
    final c = colors(context);
    final foreground = control && !selected ? c.scheme.onSurface : c.tone(tone);
    final neutral = !control && tone == PhoneTone.muted;
    return ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        elevation: 0,
        backgroundColor: neutral
            ? c.scheme.onSurface.withValues(alpha: .08)
            : control && !selected
                ? c.scheme.surface
                : foreground.withValues(alpha: .08),
        foregroundColor: foreground,
        disabledBackgroundColor: neutral
            ? c.scheme.onSurface.withValues(alpha: .08)
            : c.scheme.surface,
        disabledForegroundColor:
            c.scheme.onSurfaceVariant.withValues(alpha: .4),
        side: BorderSide(
            color: control && !selected
                ? c.scheme.primary.withValues(alpha: .2)
                : foreground.withValues(alpha: selected ? 1 : .4),
            width: selected ? 2 : 1),
        shape: const CircleBorder());
  }
}
