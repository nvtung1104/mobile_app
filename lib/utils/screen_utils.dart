import 'package:flutter/material.dart';
import 'dart:math' show sqrt;

/// Helper class để tính toán responsive sizing dựa trên tỷ lệ màn hình
class ScreenUtils {
  final BuildContext context;
  late final Size size;
  late final Orientation orientation;
  late final bool isLandscape;
  late final bool isTablet;
  late final double aspectRatio;
  late final ScreenType screenType;

  ScreenUtils(this.context) {
    size = MediaQuery.of(context).size;
    orientation = MediaQuery.of(context).orientation;
    isLandscape = orientation == Orientation.landscape;
    isTablet = size.shortestSide >= 600;
    aspectRatio = size.width / size.height;
    screenType = _determineScreenType();
  }

  /// Xác định loại màn hình dựa trên kích thước và tỷ lệ
  ScreenType _determineScreenType() {
    final diagonal = _getDiagonalInches();
    
    if (diagonal >= 10) {
      // iPad Pro, Tablet lớn
      return ScreenType.largeTablet;
    } else if (diagonal >= 7) {
      // iPad, Tablet trung bình
      return ScreenType.tablet;
    } else if (diagonal >= 6) {
      // Điện thoại lớn (phablet)
      return ScreenType.largeMobile;
    } else {
      // Điện thoại thông thường
      return ScreenType.mobile;
    }
  }

  /// Tính đường chéo màn hình (inches)
  double _getDiagonalInches() {
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    final widthInches = size.width / (pixelRatio * 160);
    final heightInches = size.height / (pixelRatio * 160);
    return sqrt(widthInches * widthInches + heightInches * heightInches);
  }

  /// Lấy padding responsive
  double get padding {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? size.height * 0.04 : size.width * 0.05;
      case ScreenType.tablet:
        return isLandscape ? size.height * 0.035 : size.width * 0.045;
      case ScreenType.largeMobile:
        return isLandscape ? size.height * 0.03 : size.width * 0.04;
      case ScreenType.mobile:
        return isLandscape ? size.height * 0.025 : size.width * 0.035;
    }
  }

  /// Lấy font size cho title
  double get titleFontSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 32 : 40;
      case ScreenType.tablet:
        return isLandscape ? 28 : 36;
      case ScreenType.largeMobile:
        return isLandscape ? 24 : 30;
      case ScreenType.mobile:
        return isLandscape ? 20 : 26;
    }
  }

  /// Lấy font size cho text thông thường
  double get bodyFontSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 20 : 24;
      case ScreenType.tablet:
        return isLandscape ? 18 : 22;
      case ScreenType.largeMobile:
        return isLandscape ? 16 : 20;
      case ScreenType.mobile:
        return isLandscape ? 14 : 18;
    }
  }

  /// Lấy font size cho số
  double get numberFontSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 40 : 50;
      case ScreenType.tablet:
        return isLandscape ? 36 : 44;
      case ScreenType.largeMobile:
        return isLandscape ? 32 : 38;
      case ScreenType.mobile:
        return isLandscape ? 28 : 34;
    }
  }

  /// Lấy kích thước emoji
  double get emojiSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 70 : 85;
      case ScreenType.tablet:
        return isLandscape ? 60 : 75;
      case ScreenType.largeMobile:
        return isLandscape ? 52 : 65;
      case ScreenType.mobile:
        return isLandscape ? 45 : 58;
    }
  }

  /// Lấy kích thước button
  double get buttonSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 80 : 90;
      case ScreenType.tablet:
        return isLandscape ? 70 : 80;
      case ScreenType.largeMobile:
        return isLandscape ? 65 : 75;
      case ScreenType.mobile:
        return isLandscape ? 60 : 70;
    }
  }

  /// Lấy kích thước icon
  double get iconSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 28 : 32;
      case ScreenType.tablet:
        return isLandscape ? 24 : 28;
      case ScreenType.largeMobile:
        return isLandscape ? 22 : 26;
      case ScreenType.mobile:
        return isLandscape ? 20 : 24;
    }
  }

  /// Lấy kích thước box (cho matching, missing number, etc.)
  double get boxSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 130 : 150;
      case ScreenType.tablet:
        return isLandscape ? 110 : 130;
      case ScreenType.largeMobile:
        return isLandscape ? 90 : 110;
      case ScreenType.mobile:
        return isLandscape ? 75 : 90;
    }
  }

  /// Lấy kích thước nhỏ cho emoji trong matching
  double get smallEmojiSize {
    switch (screenType) {
      case ScreenType.largeTablet:
        return isLandscape ? 36 : 42;
      case ScreenType.tablet:
        return isLandscape ? 32 : 38;
      case ScreenType.largeMobile:
        return isLandscape ? 28 : 34;
      case ScreenType.mobile:
        return isLandscape ? 24 : 30;
    }
  }

  /// Lấy border radius
  double get borderRadius {
    switch (screenType) {
      case ScreenType.largeTablet:
        return 20;
      case ScreenType.tablet:
        return 18;
      case ScreenType.largeMobile:
        return 16;
      case ScreenType.mobile:
        return 15;
    }
  }

  /// Scale một giá trị dựa trên màn hình
  double scale(double baseValue) {
    switch (screenType) {
      case ScreenType.largeTablet:
        return baseValue * 1.4;
      case ScreenType.tablet:
        return baseValue * 1.2;
      case ScreenType.largeMobile:
        return baseValue * 1.1;
      case ScreenType.mobile:
        return baseValue;
    }
  }

  /// Kiểm tra xem có phải màn hình hẹp không (aspect ratio < 0.6)
  bool get isNarrowScreen => aspectRatio < 0.6;

  /// Kiểm tra xem có phải màn hình rộng không (aspect ratio > 2.0)
  bool get isWideScreen => aspectRatio > 2.0;
}

enum ScreenType {
  mobile,        // < 6 inches
  largeMobile,   // 6-7 inches
  tablet,        // 7-10 inches
  largeTablet,   // > 10 inches
}

/// Extension để dễ dàng sử dụng
extension ScreenUtilsExtension on BuildContext {
  ScreenUtils get screen => ScreenUtils(this);
}
