import 'package:flutter/material.dart';

export 'package:vide/core/theme/app_icons.dart';

class AppAssets {
  AppAssets._();

  static const authBackground = 'assets/images/auth/auth_bg.png';
  static const authWordmark = 'assets/images/icons/wordmark_white_72.png';
}

/// All color tokens for VIDE, organised by brightness.
///
/// Access via [AppColors.light] or [AppColors.dark].
class AppColors {
  const AppColors._({
    required this.green,
    required this.background,
    required this.card,
    required this.line,
    required this.hover,
    required this.ink,
    required this.gray,
    required this.send,
    required this.focusTimerRunning,
    required this.onFocusTimerRunning,
    required this.yellow,
    required this.onYellow,
    required this.error,
    required this.activeRow,
    required this.sidebar,
    required this.frame,
    required this.foreground,
    required this.sidebarSurface,
    required this.sidebarLine,
    required this.sidebarMuted,
    required this.scrim,
    required this.white,
    required this.overlayFill,
    required this.overlayStroke,
    required this.cameraScannerBackground,
  });

  // ─── Tokens ──────────────────────────────────────────────────────────
  final Color green;
  final Color background;
  final Color card;
  final Color line;
  final Color hover;
  final Color ink;
  final Color gray;
  final Color send;
  final Color focusTimerRunning;
  final Color onFocusTimerRunning;
  final Color yellow;
  final Color onYellow;
  final Color error;
  final Color activeRow;
  final Color sidebar;
  final Color frame;
  final Color foreground;
  final Color sidebarSurface;
  final Color sidebarLine;
  final Color sidebarMuted;
  final Color scrim;
  final Color white;
  final Color overlayFill;
  final Color overlayStroke;

  // ─── Attach scanner ──────────────────────────────────────────────────
  final Color cameraScannerBackground;

  // ─── Light palette ───────────────────────────────────────────────────
  static const light = AppColors._(
    green: Color(0xFF005548),
    background: Color(0xFFF6F0E0),
    card: Color(0xFFFDFAF0),
    line: Color(0xFFDDD7C9),
    hover: Color(0xFFEDE6D3),
    ink: Color(0xFF111111),
    gray: Color(0xFF6A7282),
    send: Color(0xFF7AA193),
    focusTimerRunning: Color(0xFF22C55E),
    onFocusTimerRunning: Color(0xFF052E16),
    yellow: Color(0xFFF4BC14),
    onYellow: Color(0xFF3A2E00),
    error: Color(0xFFB8453D),
    activeRow: Color(0xFF266E63),
    // Not used in light – fallback to transparent.
    sidebar: Colors.transparent,
    frame: Colors.transparent,
    foreground: Colors.transparent,
    sidebarSurface: Color(0xFF1B5E52),
    sidebarLine: Color(0xFF34796D),
    sidebarMuted: Color(0xFFA9C4BB),
    scrim: Color(0x66000000),
    white: Colors.white,
    overlayFill: Color(0x14FFFFFF),
    overlayStroke: Color(0x24FFFFFF),
    cameraScannerBackground: Color(0xFF000000),
  );

  // ─── Dark palette ────────────────────────────────────────────────────
  static const dark = AppColors._(
    green: Color(0xFF005548),
    background: Color(0xFF0F1F1B),
    card: Color(0xFF162B26),
    line: Color(0xFF2B433C),
    hover: Color(0xFF1D352F),
    ink: Color(0xFFE8EDE9),
    gray: Color(0xFF8FA39A),
    send: Color(0xFF2E7D6B),
    focusTimerRunning: Color(0xFF4ADE80),
    onFocusTimerRunning: Color(0xFF052E16),
    yellow: Color(0xFFF4BC14),
    onYellow: Color(0xFF3A2E00),
    error: Color(0xFFB8453D),
    activeRow: Color(0xFF14574B),
    sidebar: Color(0xFF00372F),
    frame: Color(0xFF08130F),
    foreground: Color(0xFFD3E6DE),
    sidebarSurface: Color(0xFF1D4C43),
    sidebarLine: Color(0xFF3B5D55),
    sidebarMuted: Color(0xFF8FA39A),
    scrim: Color(0x66000000),
    white: Colors.white,
    overlayFill: Color(0x14FFFFFF),
    overlayStroke: Color(0x24FFFFFF),
    cameraScannerBackground: Color(0xFF000000),
  );

  /// Convenience resolver.
  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// Opacity values used for de-emphasised content and tap feedback.
class AppOpacity {
  AppOpacity._();

  static const double transparent = 0;
  static const double opaque = 1;
  static const double muted = 0.55;
  static const double subtle = 0.70;
  static const double secondary = 0.75;
  static const double ripple = 0.08;
  static const double authBackFill = 0.15;
  static const double attachSheetScrim = 0.35;
  static const double attachSheetIconFill = 0.10;
  static const double attachSheetBorder = 0.25;

  // ─── Attach scanner ──────────────────────────────────────────────────
  static const double attachSheetScannerSubtitle = 0.70;
  static const double attachSheetScannerScrim = 0.70;
  static const double attachSheetAddChatSubtitle = 0.80;

  // ─── Focus timer ────────────────────────────────────────────────────────
  static const double focusTimerPausedFill = 0.62;
  static const double focusPopoverBorder = 0.18;
  static const double focusPopoverShadow = 0.10;
  static const double focusSessionCardShadow = 0.06;
  static const double focusSessionEndBorder = 0.40;
}

class AppMotion {
  AppMotion._();

  static const drawerDuration = Duration(milliseconds: 280);
  static const chatComposerDuration = Duration(milliseconds: 200);
  static const chatComposerIconDuration = Duration(milliseconds: 100);
  static const buttonPressDuration = Duration(milliseconds: 120);
  static const authKeyboardDuration = Duration(milliseconds: 220);
  static const double drawerOpenThreshold = 0.5;
  static const double drawerFlingVelocity = 700;
  static const double buttonRestScale = 1;
  static const double buttonPressedScale = 0.97;
  static const double chatComposerButtonPressedScale = 0.95;

  // ─── Attach sheet ──────────────────────────────────────────────────────
  static const sheetOpenDuration = Duration(milliseconds: 280);
  static const sheetCloseDuration = Duration(milliseconds: 220);
  static const sheetShimmerDuration = Duration(milliseconds: 900);
  static const double sheetTilePressedScale = 0.97;

  // ─── Attach scanner ────────────────────────────────────────────────────
  static const attachSheetPreviewFadeDuration = Duration(milliseconds: 200);
  static const attachSheetScannerDuration = Duration(milliseconds: 350);

  // ─── Focus timer ────────────────────────────────────────────────────────
  static const focusPopoverOpenDuration = Duration(milliseconds: 180);
  static const focusTimerSwitcherDuration = Duration(milliseconds: 200);
  static const focusTimerTickInterval = Duration(seconds: 1);
  static const onboardingIllustrationDuration = Duration(milliseconds: 700);
  static const onboardingDotDuration = Duration(milliseconds: 240);
  static const onboardingInactiveSlideOffset = 0.04;
  static const resetResendInterval = Duration(seconds: 30);
  static const focusFinishNoticeDuration = Duration(seconds: 2);
  static const double focusPopoverStartScale = 0.92;
}

/// Shared border-radius constants for VIDE.
class AppRadii {
  AppRadii._();

  // ─── Raw values ──────────────────────────────────────────────────────
  static const double pillValue = 999;
  static const double composerValue = 22;
  static const double cardsValue = 18;
  static const double menuValue = 16;
  static const double optionValue = 10;
  static const double drawerNavValue = 12;
  static const double drawerPageValue = 36;
  static const double chatComposerExpandedValue = 28;
  static const double searchValue = 9;
  static const double rowValue = 8;
  static const double chatUserBubbleValue = 20;
  static const double chatUserBubbleCornerValue = 8;
  static const double sidebarPopupValue = 14;
  static const double tagValue = 4;
  static const double authCheckboxValue = 6;
  static const double sheetsTopSmallValue = 24;
  static const double sheetsTopMediumValue = 28;
  static const double sheetsTopLargeValue = 32;
  static const double attachSheetTileValue = 24;
  static const double attachSheetPillValue = 20;
  static const double attachSheetThumbnailValue = 18;

  // ─── BorderRadius helpers ────────────────────────────────────────────
  static final pill = BorderRadius.circular(pillValue);
  static final composer = BorderRadius.circular(composerValue);
  static final cards = BorderRadius.circular(cardsValue);
  static final menu = BorderRadius.circular(menuValue);
  static final option = BorderRadius.circular(optionValue);
  static final drawerNav = BorderRadius.circular(drawerNavValue);
  static final chatComposerExpanded = BorderRadius.circular(
    chatComposerExpandedValue,
  );
  static final search = BorderRadius.circular(searchValue);
  static final row = BorderRadius.circular(rowValue);
  static const chatUserBubble = BorderRadius.only(
    topLeft: Radius.circular(chatUserBubbleValue),
    topRight: Radius.circular(chatUserBubbleValue),
    bottomLeft: Radius.circular(chatUserBubbleValue),
    bottomRight: Radius.circular(chatUserBubbleCornerValue),
  );
  static final sidebarPopup = BorderRadius.circular(sidebarPopupValue);
  static final tag = BorderRadius.circular(tagValue);
  static final authCheckbox = BorderRadius.circular(authCheckboxValue);
  static final attachSheetTile = BorderRadius.circular(attachSheetTileValue);
  static final attachSheetPill = BorderRadius.circular(attachSheetPillValue);
  static final attachSheetThumbnail = BorderRadius.circular(
    attachSheetThumbnailValue,
  );

  // ─── Focus timer ────────────────────────────────────────────────────────
  static const double focusPopoverValue = 28;
  static const double focusSessionCardValue = 24;
  static const double focusSessionActionValue = 14;
  static const double focusPresetValue = 18;
  static const double focusActionValue = 20;
  static const double focusStepperValue = 18;
  static const double focusTimerPillValue = 16;
  static final focusPopover = BorderRadius.circular(focusPopoverValue);
  static final focusSessionCard = BorderRadius.circular(focusSessionCardValue);
  static final focusSessionAction = BorderRadius.circular(
    focusSessionActionValue,
  );
  static final focusPreset = BorderRadius.circular(focusPresetValue);
  static final focusAction = BorderRadius.circular(focusActionValue);
  static final focusStepper = BorderRadius.circular(focusStepperValue);
  static final focusTimerPill = BorderRadius.circular(focusTimerPillValue);

  /// Bottom-sheet top corners (small variant – 24 px).
  static const sheetsTopSmall = BorderRadius.only(
    topLeft: Radius.circular(sheetsTopSmallValue),
    topRight: Radius.circular(sheetsTopSmallValue),
  );

  /// Bottom-sheet top corners (large variant – 32 px).
  static const sheetsTopLarge = BorderRadius.only(
    topLeft: Radius.circular(sheetsTopLargeValue),
    topRight: Radius.circular(sheetsTopLargeValue),
  );

  static const sheetsTopMedium = BorderRadius.only(
    topLeft: Radius.circular(sheetsTopMediumValue),
    topRight: Radius.circular(sheetsTopMediumValue),
  );
}

class AppShadows {
  AppShadows._();

  static const drawerFloating = BoxShadow(
    color: Color(0x26000000),
    blurRadius: 18,
    offset: Offset(-4, 4),
  );

  static const List<BoxShadow> pageEdgeShadow = [
    BoxShadow(color: Color(0x4D000000), blurRadius: 32, offset: Offset(-8, 0)),
    BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(-1, 0)),
  ];

  static const List<BoxShadow> sheetTop = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 18, offset: Offset(0, -6)),
  ];
}

class AppSpacing {
  AppSpacing._();

  static const double space1 = 1;
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space5 = 5;
  static const double space6 = 6;
  static const double space7 = 7;
  static const double space8 = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space14 = 14;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space22 = 22;
  static const double space24 = 24;
  static const double authInputHorizontalPadding = 16;
  static const double authInputVerticalPadding = 14;
  static const double onboardingIllustrationTextGap = 32;
  static const double drawerHorizontalMargin = 24;
  static const double drawerBottomMargin = 16;
  static const double drawerListBottomPadding = 96;
  static const double emptyStateTopGap = 266;
  static const double sidebarRecentsGap = 34;
  static const double sidebarPopupGap = 28;

  // ─── Attach sheet revision ────────────────────────────────────────────
  static const double attachSheetPadding = 20;
  static const double attachSheetHeaderToContent = 16;
  static const double attachSheetBentoToRecent = 24;
  static const double attachSheetRecentLabelToStrip = 12;
  static const double attachSheetStripToAddChat = 20;
  static const double attachSheetBottomPadding = 16;
  static const double attachSheetTitleGap = 2;
  static const double attachSheetActionHeight = 132;
  static const double attachSheetUtilityTileHeight = 60;
  static const double attachSheetUtilityGap = 12;
  static const double attachSheetUtilityPadding = 14;
  static const double attachSheetUtilityIconGap = 10;
  static const double attachSheetThumbnailGap = 10;

  // ─── Focus timer ──────────────────────────────────────────────────────
  static const double focusTimerPillIconGap = 6;
}

class AppSizes {
  AppSizes._();

  static const double iconMenu = 20;
  static const double iconSmall = 12;
  static const double iconAction = 18;
  static const double authVisibilityIcon = 20;
  static const double authCheckbox = 20;
  static const double iconSend = 15;
  static const double navIcon = 24;
  static const double panelIcon = 16;
  static const double sendButton = 30;
  static const double wordmarkWidth = 88;
  static const double wordmarkHeight = 22;
  static const double sidebarWordmarkWidth = 72;
  static const double sidebarWordmarkHeight = 18;
  static const double headerHeight = 56;
  static const double headerIconTapTarget = 44;
  static const double composerCardHeight = 82;
  static const double attachMenuWidth = 267;
  static const double quotaBadgeHeight = 19;
  static const double sidebarWidth = 268;
  static const double sidebarLogoWidth = 72;
  static const double sidebarLogoHeight = 19;
  static const double sidebarButtonHeight = 38;
  static const double sidebarSearchHeight = 31;
  static const double sidebarUserCardHeight = 44;
  static const double drawerNavRowHeight = 44;
  static const double drawerRecentRowHeight = 40;
  static const double chatComposerHeight = 56;
  static const double chatComposerButtonSize = 40;
  static const double chatComposerIconSize = 22;
  static const double chatResponseActionSize = 32;
  static const int chatComposerMinLines = 1;
  static const int chatComposerMaxLines = 5;
  static const double chatGreetingLogoScaleThreshold = 80;
  static const double chatGreetingLogoHideThreshold = 52;
  static const double chatGreetingLogoFullScale = 1;
  static const double chatGreetingLogoCompactScale = 0.7;
  static const double drawerWidthFactor = 0.8;
  static const double chatUserBubbleMaxWidthFactor = 0.8;
  static const double drawerAvatarSize = 48;
  static const double drawerFloatingButtonHeight = 48;
  static const double drawerListFadeHeight = 96;
  static const double sidebarAvatarSize = 30;
  static const double sidebarPopupWidth = 240;
  static const double sidebarPopupRowHeight = 32;
  static const double sheetHandleWidth = 36;
  static const double sheetHandleHeight = 4;
  static const double studyModeSheetMaxHeightFactor = 0.85;
  static const double buttonHeight = 50;
  static const double authFieldHeight = 56;
  static const double authButtonHeight = 56;
  static const double authSheetMaxHeightFactor = 0.68;
  static const double buttonMinTapTarget = 48;
  static const double buttonSpinnerSize = 20;
  static const double buttonSpinnerStroke = 2;
  static const double onboardingHeroHeightFactor = 0.38;
  static const double onboardingIllustrationHeight = 188;
  static const double onboardingIllustrationPageFactor = 0.36;
  static const double onboardingIllustrationWidthFactor = 1;
  static const double onboardingCardHeight = 160;
  static const double onboardingTimerSize = 142;
  static const double onboardingTimerStrokeWidth = 8;
  static const double onboardingDotSize = 8;
  static const double onboardingActiveDotWidth = 24;
  static const double resetEnvelopeTileSize = 52;
  static const double resetEnvelopeIconSize = 24;

  // ─── Attach sheet ──────────────────────────────────────────────────────
  static const double attachSheetHandleWidth = 40;
  static const double attachSheetHandleHeight = 4;
  static const double attachSheetCloseButton = 36;
  static const double attachSheetBentoHeight = 208;
  static const double attachSheetBentoGap = 12;
  static const double attachSheetSideTileHeight = 98;
  static const double attachSheetCameraIcon = 24;
  static const double attachSheetTileIcon = 22;
  static const double attachSheetRowHeight = 56;
  static const double attachSheetAddChatHeight = 68;
  static const double attachSheetAddChatIcon = 40;
  static const double attachSheetBorderWidth = 1.5;
  static const double attachSheetQuotaPillHeight = 24;
  static const double attachSheetCompactLayoutWidth = 280;
  static const double attachSheetCompactTextScale = 1.2;
  static const double attachSheetThumbnail = 96;
  static const int attachSheetRecentPhotosCount = 12;

  // ─── Attach sheet revision ────────────────────────────────────────────
  static const double attachSheetMaxHeightFactor = 0.92;
  static const double attachSheetBentoHeightFactor = 0.26;
  static const double attachSheetBentoMinHeight = 180;
  static const double attachSheetBentoMaxHeight = 232;
  static const double attachSheetScannerControlSize = 48;
  static const double attachSheetScannerShutterSize = 72;
  static const double attachSheetScannerCloseSize = 44;
  static const double attachSheetScannerShutterBorderWidth = 4;
  static const double attachSheetScannerShutterGap = 6;
  static const double attachSheetScannerShutterInnerSize = 52;
  static const double attachSheetAddChatIconCircle = 44;

  // ─── Focus timer ────────────────────────────────────────────────────────
  static const double focusTimerHeaderSlotWidth = 88;
  static const double focusTimerButtonSize = 44;
  static const double focusTimerPillHeight = 32;
  static const double focusTimerPillMaxWidth = 84;
  static const double focusTimerPillHorizontalPadding = 10;
  static const double focusTimerPillIconSize = 16;
  static const double focusPopoverHorizontalMargin = 16;
  static const double focusPopoverMaxWidth = 360;
  static const double focusDialogMaxWidth = 340;
  static const double focusSessionButtonHeight = 48;
  static const double focusPopoverAnchorGap = 8;
  static const double focusPopoverBottomMargin = 16;
  static const double focusPopoverPadding = 24;
  static const double focusSessionCardSideMargin = 20;
  static const double focusPopoverPresetHeight = 52;
  static const double focusPopoverPresetGap = 8;
  static const double focusPopoverStepperButtonSize = 48;
  static const double focusPopoverStepperGap = 12;
  static const double focusPopoverStartButtonHeight = 56;
  static const double focusPopoverBorderWidth = 1;
  static const double focusPopoverShadowBlur = 24;
  static const double focusPopoverShadowOffset = 8;
}

/// Reusable text-style scale for VIDE.
///
/// **Fraunces** – main / display font.
/// **Inter** – small UI / secondary font.
class AppTextStyles {
  AppTextStyles._();

  // ─── Font families ───────────────────────────────────────────────────
  static const String _fraunces = 'Fraunces';
  static const String _inter = 'Inter';

  // ─── Fraunces-based styles ───────────────────────────────────────────

  /// Chat body text – 15.5 px, line-height 1.8
  static const chatBody = TextStyle(
    fontFamily: _fraunces,
    fontSize: 15.5,
    height: 1.8,
    fontWeight: FontWeight.w400,
  );

  /// User-sent message – 14.5 px
  static const userMessage = TextStyle(
    fontFamily: _fraunces,
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
  );

  /// Section / page header – 15 px, semi-bold
  static const header = TextStyle(
    fontFamily: _fraunces,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  /// Large empty-state greeting – 36 px
  static const emptyGreetingLarge = TextStyle(
    fontFamily: _fraunces,
    fontSize: 36,
    fontWeight: FontWeight.w500,
  );

  /// Smaller empty-state greeting – 24 px
  static const emptyGreetingSmall = TextStyle(
    fontFamily: _fraunces,
    fontSize: 24,
    fontWeight: FontWeight.w500,
  );

  /// Composer / input field text – 15.5 px
  static const input = TextStyle(
    fontFamily: _fraunces,
    fontSize: 15.5,
    fontWeight: FontWeight.w400,
  );

  // ─── Inter-based styles (small UI text) ──────────────────────────────

  /// Caption / helper text – 12 px
  static const caption = TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );

  /// Button label – 14 px, medium
  static const button = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  /// Small label – 13 px
  static const label = TextStyle(
    fontFamily: _inter,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  /// Overline / tiny UI text – 11 px, semi-bold
  static const overline = TextStyle(
    fontFamily: _inter,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );

  static const displayHero = TextStyle(
    fontFamily: _fraunces,
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.68,
  );

  static const headingH1 = TextStyle(
    fontFamily: _fraunces,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.36,
  );

  static const headingH2 = TextStyle(
    fontFamily: _fraunces,
    fontSize: 19,
    height: 25 / 19,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.19,
  );

  static const headingH3 = TextStyle(
    fontFamily: _fraunces,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w400,
  );

  static const dashboardTitle = TextStyle(
    fontFamily: _fraunces,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );

  static const composerText = TextStyle(
    fontFamily: _fraunces,
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
  );

  static const uiBody = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );

  static const uiBodyMedium = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
  );

  static const uiButton = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
  );

  static const uiLabel = TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
  );

  static const uiCaption = TextStyle(
    fontFamily: _inter,
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w400,
  );

  static const disclaimer = TextStyle(
    fontFamily: _inter,
    fontSize: 10,
    height: 15 / 10,
    fontWeight: FontWeight.w400,
  );

  static const sidebarSectionLabel = TextStyle(
    fontFamily: 'monospace',
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 1.1,
  );

  static const sidebarTag = TextStyle(
    fontFamily: 'monospace',
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.55,
  );

  static const sidebarRecentsLabel = TextStyle(
    fontFamily: _inter,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  static const attachSheetTitle = TextStyle(
    fontFamily: _fraunces,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );

  static const attachSheetHeaderSubtitle = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );

  static const attachSheetSectionLabel = TextStyle(
    fontFamily: _inter,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static const attachSheetCameraTitle = TextStyle(
    fontFamily: _fraunces,
    fontSize: 20,
    height: 25 / 20,
    fontWeight: FontWeight.w500,
  );

  static const attachSheetCameraSubtitle = TextStyle(
    fontFamily: _inter,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  static const attachSheetActionLabel = TextStyle(
    fontFamily: _fraunces,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
  );

  static const attachSheetChatSubtitle = TextStyle(
    fontFamily: _inter,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  // ─── Attach scanner ────────────────────────────────────────────────────
  static const attachSheetAddChatTitle = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
  );

  static const attachSheetScannerLabel = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );

  static const drawerItem = TextStyle(
    fontFamily: _inter,
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );

  static const drawerSectionLabel = TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );

  /// UI/Badge Mono – 10 px, letter-spacing 0.04em.
  static const badgeMono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
  );

  static const code = TextStyle(
    fontFamily: 'monospace',
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.disable('liga'), FontFeature.disable('calt')],
  );

  // ─── Focus timer ────────────────────────────────────────────────────────
  static const focusPopoverTitle = TextStyle(
    fontFamily: _fraunces,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
  );

  static const focusSessionTitle = TextStyle(
    fontFamily: _fraunces,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
  );

  static const focusSessionTimer = TextStyle(
    fontFamily: _fraunces,
    fontSize: 56,
    height: 64 / 56,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const focusSessionButton = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w500,
  );

  static const focusSessionDialogBody = TextStyle(
    fontFamily: _inter,
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w400,
  );

  static const focusPopoverDescription = TextStyle(
    fontFamily: _inter,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
  );

  static const focusPopoverStepperValue = TextStyle(
    fontFamily: _fraunces,
    fontSize: 40,
    height: 48 / 40,
    fontWeight: FontWeight.w500,
  );

  static const focusPopoverTimerValue = TextStyle(
    fontFamily: _fraunces,
    fontSize: 48,
    height: 56 / 48,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const focusPopoverPreset = TextStyle(
    fontFamily: _inter,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
  );

  static const focusTimerPill = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const focusPopoverAction = TextStyle(
    fontFamily: _fraunces,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w500,
  );

  static const focusPopoverMeta = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );
}

/// Builds the Material [ThemeData] for light and dark modes.
class AppTheme {
  AppTheme._();

  // ─── Light theme ─────────────────────────────────────────────────────
  static ThemeData get light {
    const c = AppColors.light;
    return _build(Brightness.light, c);
  }

  // ─── Dark theme ──────────────────────────────────────────────────────
  static ThemeData get dark {
    const c = AppColors.dark;
    return _build(Brightness.dark, c);
  }

  // ─── Shared builder ──────────────────────────────────────────────────
  static ThemeData _build(Brightness brightness, AppColors c) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.green,
      onPrimary: Colors.white,
      secondary: c.send,
      onSecondary: Colors.white,
      error: c.error,
      onError: Colors.white,
      surface: c.card,
      onSurface: c.ink,
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: 'Fraunces',
      dividerColor: c.line,
      hoverColor: c.hover,
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cards),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card,
        border: OutlineInputBorder(
          borderRadius: AppRadii.composer,
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.composer,
          borderSide: BorderSide(color: c.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.composer,
          borderSide: BorderSide(color: c.green, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: AppTextStyles.input.copyWith(color: c.gray),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.pill),
          textStyle: AppTextStyles.button,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.green,
          side: BorderSide(color: c.line),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.pill),
          textStyle: AppTextStyles.button,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.green,
          textStyle: AppTextStyles.button,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.sheetsTopLarge,
        ),
        dragHandleColor: c.gray.withValues(alpha: 0.4),
        showDragHandle: true,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
