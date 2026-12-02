import 'package:flutter/material.dart';

/// Design tokens taken from specs/README.md and the prototype screens.
abstract final class AppColors {
  static const background = Color(0xFFF2F3F5);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF14181F);
  static const textSecondary = Color(0xFF3E4654);
  static const muted = Color(0xFF5A6371);
  static const placeholder = Color(0xFF6B7280);

  static const border = Color(0xFFE3E5E9);
  static const rowDivider = Color(0xFFEDEEF1);
  static const inputBorder = Color(0xFFD5D9E0);
  static const dashed = Color(0xFFC5CAD3);
  static const dashedStrong = Color(0xFFAEB5C0);
  static const tableHeader = Color(0xFFE9ECF0);
  static const progressTrack = Color(0xFFDADEE5);

  static const primary = Color(0xFF1F4E9E);
  static const primaryTint = Color(0xFFE6EDF8);
  static const primaryRing = Color(0xFFDCE5F4);

  static const success = Color(0xFF1E7F5C);
  static const successText = Color(0xFF176B4D);
  static const successTint = Color(0xFFE3F3EC);
  static const successField = Color(0xFFEAF6F0);

  static const error = Color(0xFFC23B2B);
  static const errorText = Color(0xFFA12D1F);
  static const errorTint = Color(0xFFFBE4E0);
  static const errorField = Color(0xFFFDF3F1);

  static const destructive = Color(0xFFB3322A);
  static const scrim = Color(0x8014181F); // text colour at 50%
}

abstract final class AppSpace {
  static const double xs = 4, s6 = 6, s = 8, s10 = 10, m = 12, s14 = 14;
  static const double l = 16, xl = 20, xxl = 24;

  /// Horizontal padding of page content.
  static const double page = 16;

  /// Bottom padding of a list that keeps the FAB off the last row.
  static const double fabClearance = 110;
}

abstract final class AppRadius {
  static const double input = 12, chip = 12;
  static const double button = 14, buttonLarge = 16;
  static const double cardSmall = 16, card = 20, cardLarge = 24;
  static const double learnCard = 28, dialog = 24, pill = 22, fab = 28;
}

abstract final class AppSize {
  static const double touch = 44, iconButton = 48;
  static const double appBar = 64;
  static const double input = 48;
  static const double button = 48, buttonLarge = 56;
  static const double fab = 56;
  static const double badge = 30;
}

abstract final class AppShadow {
  static const learnCard = BoxShadow(
      color: Color(0x1414181F), offset: Offset(0, 10), blurRadius: 32);
  static const fab = BoxShadow(
      color: Color(0x591F4E9E), offset: Offset(0, 10), blurRadius: 24);
}
