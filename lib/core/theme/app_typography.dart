import 'package:flutter/material.dart';

/// Central text styles. All sizes/spacings follow the 4/8dp grid.
class AppTypography {
  AppTypography._();

  static TextStyle resultHero(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.w800,
          );

  static TextStyle resultLabel(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontSize: 13,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black54,
          );
}
