import 'package:flutter/material.dart';
import '../services/appearance.dart';
import 'theme.dart' as t;

export 'theme.dart' show kBrandFont;

/// The colors of the phone screens. Same names as in theme.dart, but each one follows dark mode
/// (Profile > Dark Mode): the Figma color when it is off, the DarkColors one when it is on.
/// The admin panel imports theme.dart instead, so it always stays light.
///
/// These are not const, so a widget that uses one cannot be const either.

bool get _dark => Appearance.instance.isDark;

// Page and card backgrounds (white in Figma).
Color get kBackground => _dark ? t.DarkColors.background : Colors.white;
Color get kSurface => _dark ? t.DarkColors.surface : Colors.white;

// Greens that stay the same (buttons, tags with white text).
Color get kGreen => t.kGreen;
Color get kGreenDark => t.kGreenDark;
Color get kTileGreen => t.kTileGreen;
Color get kTagGreen => t.kTagGreen;
LinearGradient get kButtonGradient => t.kButtonGradient;

Color get kGreenText => _dark ? t.DarkColors.greenText : t.kGreenText;
Color get kMint => _dark ? t.DarkColors.mint : t.kMint;
Color get kMintBorder => _dark ? t.DarkColors.mintBorder : t.kMintBorder;
Color get kMintBox => _dark ? t.DarkColors.mintBox : t.kMintBox;
Color get kChipGreen => _dark ? t.DarkColors.chipGreen : t.kChipGreen;
Color get kChipGreenText => _dark ? t.DarkColors.chipGreenText : t.kChipGreenText;
Color get kLime => _dark ? t.DarkColors.lime : t.kLime;
Color get kFieldBorder => _dark ? t.DarkColors.fieldBorder : t.kFieldBorder;
Color get kHint => _dark ? t.DarkColors.hint : t.kHint;
Color get kTextDark => _dark ? t.DarkColors.textDark : t.kTextDark;
Color get kTextGrey => _dark ? t.DarkColors.textGrey : t.kTextGrey;
Color get kStepInactive => _dark ? t.DarkColors.stepInactive : t.kStepInactive;
Color get kStepDone => _dark ? t.DarkColors.stepDone : t.kStepDone;
Color get kRed => _dark ? t.DarkColors.red : t.kRed;
Color get kRedSoft => _dark ? t.DarkColors.redSoft : t.kRedSoft;
Color get kOrange => _dark ? t.DarkColors.orange : t.kOrange;
Color get kDisclaimerBg => _dark ? t.DarkColors.disclaimerBg : t.kDisclaimerBg;
Color get kDisclaimerBorder => _dark ? t.DarkColors.disclaimerBorder : t.kDisclaimerBorder;
Color get kDisclaimerText => _dark ? t.DarkColors.disclaimerText : t.kDisclaimerText;

/// Light mint (dark green in dark mode) at the top of Home and Recipe Library.
LinearGradient get kPageGradient => _dark
    ? const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [t.DarkColors.pageGradientTop, t.DarkColors.background],
      )
    : t.kPageGradient;

/// A light-mode color and its dark-mode version, for the few colors used on one screen only.
Color pick(Color light, Color dark) => _dark ? dark : light;
