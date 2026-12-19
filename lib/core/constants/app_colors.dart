import 'package:material_ui/material_ui.dart';

/// Every color constant of the app (functional names).
///
/// Widgets should read colors from `Theme.of(context)` first. Use these
/// constants only for colors that the theme has no slot for (status colors,
/// tints, charts). Appointment and order status colors live in
/// `status_palette.dart`.
class AppColors {
  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------

  /// Olive brand color (#6B7E3F).
  static const Color kBrandPrimary = Color(0xFF6B7E3F);

  /// Darker brand color for pressed states (#556331).
  static const Color kPrimaryDark = Color(0xFF556331);

  /// Lighter brand color (#8B9D5F).
  static const Color kPrimaryLight = Color(0xFF8B9D5F);

  // ---------------------------------------------------------------------------
  // Light mode: surfaces
  // ---------------------------------------------------------------------------

  /// Screen background (#FAFAF7).
  static const Color kSurfaceBackground = Color(0xFFFAFAF7);

  /// Card background (white).
  static const Color kSurfaceCard = Color(0xFFFFFFFF);

  /// Alternate surface / light grey-beige (#F5F3ED).
  static const Color kSurfaceAlt = Color(0xFFF5F3ED);

  /// Neutral light grey for buttons (#F3F4F6).
  static const Color kSurfaceMuted = Color(0xFFF3F4F6);

  /// Grey box shown while an image has no picture (#DEDFE1).
  static const Color kPlaceholderGrey = Color(0xFFDEDFE1);

  // ---- Neutral greys (same values as the Material grey shades) ----
  static const Color kNeutral50 = Color(0xFFFAFAFA);
  static const Color kNeutral100 = Color(0xFFF5F5F5);
  static const Color kNeutral200 = Color(0xFFEEEEEE);
  static const Color kNeutral300 = Color(0xFFE0E0E0);
  static const Color kNeutral400 = Color(0xFFBDBDBD);
  static const Color kNeutral500 = Color(0xFF9E9E9E);
  static const Color kNeutral600 = Color(0xFF757575);
  static const Color kNeutral700 = Color(0xFF616161);
  static const Color kNeutral800 = Color(0xFF424242);

  /// Inactive page-indicator dot (#E0E0E0).
  static const Color kIndicatorInactive = Color(0xFFE0E0E0);

  // ---------------------------------------------------------------------------
  // Light mode: content
  // ---------------------------------------------------------------------------

  /// Main text (#2D3319).
  static const Color kContentPrimary = Color(0xFF2D3319);

  /// Secondary / muted text (#6B7558).
  static const Color kContentSecondary = Color(0xFF6B7558);


  /// Bright green for gauges and highlights (#05DF72).
  static const Color kContentGreenDark = Color(0xFF05DF72);

  /// Success text/icon (#00A63E).
  static const Color kContentSuccess = Color(0xFF00A63E);

  /// Danger text/icon, also the "cancelled" color (#E7000B).
  static const Color kContentWarning = Color(0xFFE7000B);

  /// Text on dark backgrounds (white).
  static const Color kContentInverse = Color(0xFFFFFFFF);

  // ---------------------------------------------------------------------------
  // Status and tints (shared by light and dark mode)
  // ---------------------------------------------------------------------------

  static const Color kStatusSuccess = Color(0xFFDCFCE7);
  static const Color kStatusSuccessDark = Color(0xFF153D25);

  /// Online / healthy green (#00C950).
  static const Color kSuccess = Color(0xFF00C950);

  /// Light tint behind a success item (#F0FDF4).
  static const Color kSuccessTint = Color(0xFFF0FDF4);

  /// Stars and ratings (#FDC700).
  static const Color kStatusWarning = Color(0xFFFDC700);

  /// Error color (#FB2C36), also used as `ColorScheme.error`.
  static const Color kStatusError = Color(0xFFFB2C36);

  /// Light error background (#FFE2E2).
  static const Color kStatusErrorBackground = Color(0xFFFFE2E2);

  /// Light tint behind a danger action, light mode (#FEF2F2).
  static const Color kDangerTint = Color(0xFFFEF2F2);

  /// Tint behind a danger action, dark mode (#3F1D1D).
  static const Color kDarkDangerTint = Color(0xFF3F1D1D);

  /// AI diagnosis levels: warning and critical.
  static const Color kDiagnosisWarning = Color(0xFFF5A623);
  static const Color kDiagnosisCritical = Color(0xFFD0021B);

  /// Notification badge / alert dot (#E63946).
  static const Color kBadge = Color(0xFFE63946);

  /// Info blue: icons and links (#155DFC).
  static const Color kInfo = Color(0xFF155DFC);

  /// Info blue used with alpha as a dark-mode background (#2B7FFF).
  static const Color kInfoBase = Color(0xFF2B7FFF);

  /// Info blue for icons in dark mode (#51A2FF).
  static const Color kInfoLight = Color(0xFF51A2FF);

  /// Label color inside an info box (#3B82F6).
  static const Color kInfoLabel = Color(0xFF3B82F6);

  /// Info box background, light mode (#EFF6FF).
  static const Color kInfoTint = Color(0xFFEFF6FF);

  /// Light blue circle behind an info icon (#DBEAFE).
  static const Color kStatusInfoBackground = Color(0xFFDBEAFE);

  /// Notes box: label, light background, dark background.
  static const Color kNoteLabel = Color(0xFFB45309);
  static const Color kNoteTint = Color(0xFFFEFCE8);
  static const Color kDarkNoteTint = Color(0x1AF0B100);

  /// Product stock badge backgrounds.
  static const Color kStockInTint = Color(0xFFE8F5E9);
  static const Color kStockOutTint = Color(0xFFFFEBEE);

  /// Pet gender icons.
  static const Color kGenderMale = Color(0xFF5A9BD5);
  static const Color kGenderFemale = Color(0xFFE06B9A);

  /// Temperature card: accent, tint and the hot end of the gauge.
  static const Color kTemperature = Color(0xFFFF6900);
  static const Color kTemperatureTint = Color(0xFFFFF7ED);
  static const Color kGaugeHot = Color(0xFFFF6467);

  /// Map card background (light / dark).
  static const Color kMapBackground = Color(0xFFFDFBF7);
  static const Color kDarkMapBackground = Color(0xFF2A2A2A);

  // ---------------------------------------------------------------------------
  // Borders and shadows
  // ---------------------------------------------------------------------------

  static const Color kDividerDefault = Color(0x266B7E3F);

  /// Accent beige for toggles and input backgrounds (#D4CDB8).
  static const Color kAccentBeige = Color(0xFFD4CDB8);

  /// Shadow color (black, about 74% alpha).
  static const Color kShadowOverlay = Color(0xBD000000);

  // ---------------------------------------------------------------------------
  // Dark mode
  // ---------------------------------------------------------------------------

  static const Color kDarkBrandPrimary = Color(0xFF5A6C35);
  static const Color kDarkBrandPrimaryDarker = Color(0xFF4A5C2D);
  static const Color kDarkBrandPrimaryLighter = Color(0xFF6B7E3F);

  /// Screen background.
  static const Color kDarkSurfaceBackground = Color(0xFF121212);

  /// Container background (#1A1A1A).
  static const Color kDarkContainer = Color(0xFF1A1A1A);

  /// Card background (#202020).
  static const Color kDarkSurfaceCard = Color(0xFF202020);

  /// Muted background, also used for inputs (#1E1E1E).
  static const Color kDarkMutedBackground = Color(0xFF1E1E1E);

  /// Track of a circular indicator (#262626).
  static const Color kDarkTrack = Color(0xFF262626);

  static const Color kDarkContentPrimary = Color(0xFFF5F5F5);
  static const Color kDarkContentSecondary = Color(0xFF9CA3AF);

  /// White at 10% alpha.
  static const Color kDarkBorder = Color(0x1AFFFFFF);
  static const Color kDarkDivider = Color(0xFF404040);
  static const Color kDarkInputBackground = Color(0xFF1E1E1E);
  static const Color kDarkSwitchBackground = Color(0xFF2D2D2D);
}
