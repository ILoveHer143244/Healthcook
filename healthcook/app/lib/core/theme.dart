import 'package:flutter/material.dart';

// Colors taken from the Figma screens.
// Adjust the hex values if you copy exact ones from Figma.
const kGreen = Color(0xFF35C995); // main green (button right side, active step)
const kGreenDark = Color(0xFF4AA88A); // button gradient left side
const kGreenText = Color(0xFF1E9E6A); // "Sign in", "Create account", "See more", "View All"
const kMint = Color(0xFFB8F0DA); // selected page number, selected option fill
const kMintBorder = Color(0xFF8EDDBF); // border of the mint cards
const kMintBox = Color(0xFF8FE3C8); // "Essential Health Benefits" box
const kTileGreen = Color(0xFF55BE97); // ingredient tiles, organ picture boxes
const kTagGreen = Color(0xFF47D6A6); // small green tags ("High Protein")
const kChipGreen = Color(0xFFD3E8D5); // food chips on the wellness screens
const kChipGreenText = Color(0xFF2E7D32);
const kLime = Color(0xFFCDEB9C); // "4 dishes" pill
const kFieldBorder = Color(0xFFC9C9C9); // text field and option borders
const kHint = Color(0xFF9E9E9E); // placeholder text, "425 cal • Medium"
const kTextDark = Color(0xFF1E1E1E); // titles and labels
const kTextGrey = Color(0xFF555555); // subtitles
const kStepInactive = Color(0xFFD9D9D9); // step circle not reached yet, grey boxes
const kStepDone = Color(0xFF616161); // step circle already passed
const kRed = Color(0xFFE53935); // "Avoid these", health risks, warning tags
const kRedSoft = Color(0xFFF28B82); // border of "avoid" items
const kOrange = Color(0xFFE8630A); // "Learn more", orange dots
const kDisclaimerBg = Color(0xFFFCFFEA);
const kDisclaimerBorder = Color(0xFFB9CF5B);
const kDisclaimerText = Color(0xFFC0570B);

/// Serif font of the "HEALTH COOK" brand text (assets/fonts/NotoSerif-Bold.ttf, see pubspec.yaml).
const kBrandFont = 'NotoSerif';

const kButtonGradient = LinearGradient(colors: [kGreenDark, kGreen]);

/// Light mint background at the top of Home and Recipe Library.
const kPageGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFE6F2EC), Colors.white],
);

final ThemeData appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kGreen),
  scaffoldBackgroundColor: Colors.white,
  useMaterial3: true,
);

/// Dark mode colors (Profile > Dark Mode). Not in Figma: chosen to keep the same look on a dark background.
/// The phone screens get the right color through core/app_colors.dart; the admin panel stays light.
abstract final class DarkColors {
  static const background = Color(0xFF121212); // page background
  static const surface = Color(0xFF1E1E1E); // cards, bottom bar, fields
  static const greenText = Color(0xFF4FD6A3);
  static const mint = Color(0xFF1E4D3C);
  static const mintBorder = Color(0xFF2F7A5F);
  static const mintBox = Color(0xFF24594A);
  static const chipGreen = Color(0xFF1F3B26);
  static const chipGreenText = Color(0xFF8FD694);
  static const lime = Color(0xFF3E5121);
  static const fieldBorder = Color(0xFF4A4A4A);
  static const hint = Color(0xFF8C8C8C);
  static const textDark = Color(0xFFEDEDED);
  static const textGrey = Color(0xFFB3B3B3);
  static const stepInactive = Color(0xFF3A3A3A);
  static const stepDone = Color(0xFF8A8A8A);
  static const red = Color(0xFFEF5350);
  static const redSoft = Color(0xFFE57373);
  static const orange = Color(0xFFFF8A3D);
  static const disclaimerBg = Color(0xFF2A2D1A);
  static const disclaimerBorder = Color(0xFF8A9A45);
  static const disclaimerText = Color(0xFFF2A35E);
  static const pageGradientTop = Color(0xFF173027);
}

final ThemeData darkAppTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: kGreen,
    primary: kGreen,
    brightness: Brightness.dark,
    surface: DarkColors.surface,
  ),
  scaffoldBackgroundColor: DarkColors.background,
  useMaterial3: true,
);
