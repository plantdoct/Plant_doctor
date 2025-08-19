import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

extension ContextExtensions on BuildContext {
  // Theme extensions
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  // ScreenUtil responsive extensions
  Size get screenSize => Size(1.sw, 1.sh);
  double get screenWidth => 1.sw;
  double get screenHeight => 1.sh;
  EdgeInsets get padding => MediaQuery.of(this).padding;

  // Navigation extensions
  void pop() => Navigator.of(this).pop();
  void pushNamed(String routeName) => Navigator.of(this).pushNamed(routeName);
  void pushReplacementNamed(String routeName) =>
      Navigator.of(this).pushReplacementNamed(routeName);

  // Responsive extensions using ScreenUtil
  bool get isMobile => screenWidth < 768.w;
  bool get isTablet => screenWidth >= 768.w && screenWidth < 1024.w;
  bool get isDesktop => screenWidth >= 1024.w;
}

extension StringExtensions on String {
  // Validation extensions
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  bool get isValidPhoneNumber {
    return RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(this);
  }

  bool get isNotNullOrEmpty => trim().isNotEmpty;

  // Text formatting
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  String get capitalizeWords {
    return split(' ').map((word) => word.capitalize).join(' ');
  }
}

extension DoubleExtensions on double {
  // Spacing extensions
  SizedBox get verticalSpace => SizedBox(height: this);
  SizedBox get horizontalSpace => SizedBox(width: this);

  // Padding extensions
  EdgeInsets get allPadding => EdgeInsets.all(this);
  EdgeInsets get horizontalPadding => EdgeInsets.symmetric(horizontal: this);
  EdgeInsets get verticalPadding => EdgeInsets.symmetric(vertical: this);
}

extension IntExtensions on int {
  // Spacing extensions for int
  SizedBox get verticalSpace => SizedBox(height: toDouble());
  SizedBox get horizontalSpace => SizedBox(width: toDouble());

  // Padding extensions for int
  EdgeInsets get allPadding => EdgeInsets.all(toDouble());
  EdgeInsets get horizontalPadding =>
      EdgeInsets.symmetric(horizontal: toDouble());
  EdgeInsets get verticalPadding => EdgeInsets.symmetric(vertical: toDouble());
}

extension WidgetExtensions on Widget {
  // Padding extensions
  Widget paddingAll(double value) => Padding(
        padding: EdgeInsets.all(value),
        child: this,
      );

  Widget paddingSymmetric({double horizontal = 0, double vertical = 0}) =>
      Padding(
        padding:
            EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
        child: this,
      );

  Widget paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) =>
      Padding(
        padding: EdgeInsets.only(
          left: left,
          top: top,
          right: right,
          bottom: bottom,
        ),
        child: this,
      );

  // Center extension
  Widget get center => Center(child: this);

  // Expanded extension
  Widget get expanded => Expanded(child: this);
}
