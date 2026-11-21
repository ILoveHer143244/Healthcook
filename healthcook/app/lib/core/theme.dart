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
