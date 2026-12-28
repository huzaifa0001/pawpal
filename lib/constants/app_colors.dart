import 'package:flutter/material.dart';

/// PawPal palette, copied from the "Colour and style guide" frame in Figma.
/// Every colour used by the app is defined here and nowhere else.
class AppColors {
  const AppColors._();

  // Surfaces and actions
  static const Color cream = Color(0xFFFFF8EC); // screen background
  static const Color white = Color(0xFFFFFFFF); // cards and inputs
  static const Color orange = Color(0xFFE8873A); // primary action
  static const Color peach = Color(0xFFFCE3C4); // secondary action
  static const Color lightBlue = Color(0xFFD6E6F5); // info cards
  static const Color navy = Color(0xFF1B2A44); // headings and dark cards

  // Text
  static const Color text = Color(0xFF2B2B2B);
  static const Color muted = Color(0xFF8A847C);
  static const Color mutedText = Color(0xFF5E5953); // secondary text

  // Status
  static const Color done = Color(0xFF2E9E5B);
  static const Color doneTint = Color(0xFFE7F5EB);
  static const Color doneText = Color(0xFF176536);
  static const Color pending = Color(0xFFF2A93B);
  static const Color missed = Color(0xFFD9483B);
  static const Color missedTint = Color(0xFFFBE5E1);
  static const Color missedText = Color(0xFF9D2420);

  // Lines and disabled states
  static const Color divider = Color(0xFFE8DFD3);
  static const Color inputBorder = Color(0xFFC9C2B9);
  static const Color disabled = Color(0xFFE9E1D7);
  static const Color cardShadow = Color(0x121B2A44);
}
