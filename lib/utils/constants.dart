import 'package:flutter/material.dart';

class AppColors {
  // Add this to AppColors class
  static Color getTextColor(BuildContext context, {bool secondary = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (secondary) {
      return isDark ? darkTextSecondary : textSecondary;
    }
    return isDark ? darkTextPrimary : textPrimary;
  }

  // Light theme colors
  static const Color primaryColor = Color(0xFF6366F1);
  static const Color accentColor = Color(0xFF10B981);
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color successColor = Color(0xFF059669);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color dangerColor = Color(0xFFDC2626);
  static const Color cardBackground = Colors.white;

  // Dark theme colors
  static const Color darkBackgroundColor = Color(0xFF121212);
  static const Color darkCardBackground = Color(0xFF1E1E1E);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0B0B0);

  // Helper method to get theme-aware colors
  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkBackgroundColor
        : backgroundColor;
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCardBackground
        : cardBackground;
  }

  static Color getTextPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkTextPrimary
        : textPrimary;
  }

  static Color getTextSecondaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkTextSecondary
        : textSecondary;
  }
}

class AppStrings {
  static const String appName = 'My Tasks';
  static const String greeting = 'Hello!';
  static const String noTasks = 'No tasks yet';
  static const String addTaskPrompt = 'Create your first task to get started';
  static const String searchHint = 'Search tasks...';
}

class AppDimensions {
  static const double padding = 20.0;
  static const double cardPadding = 16.0;
  static const double borderRadius = 16.0;
  static const double buttonHeight = 48.0;
}
