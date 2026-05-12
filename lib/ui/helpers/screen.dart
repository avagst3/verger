import 'dart:ui';

import 'package:flutter/material.dart';

/// Responsive screen util class
///
class Screen {
  static num DESIGN_WIDTH = 412;
  static num DESIGN_HEIGHT = 892;
  static num DESIGN_STATUS_BAR = MediaQueryData.fromView(
    PlatformDispatcher.instance.views.first,
  ).viewPadding.top;

  static num _width = 0;
  static num _height = 0;

  void adaptDeviceScreenSize(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _width = size.width;
    _height = size.height;
  }

  static double getScaleFactor() {
    double scaleWidth = _width / DESIGN_WIDTH;
    double scaleHeight = _height / DESIGN_HEIGHT;

    return scaleWidth < scaleHeight ? scaleWidth : scaleHeight;
  }

  static double get width => _width * 1.0;
  static double get height => _height * 1.0;

  static double getSafeHeight(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.padding.bottom;
  }

  static double getHorizontalSize(double px) => ((px * width) / DESIGN_WIDTH);

  static double getVerticalSize(double px) => ((px * height) / DESIGN_HEIGHT);

  static double getSize(double px) {
    var scaleFactor = getScaleFactor();
    return px * scaleFactor;
  }

  static double getFontSize(double px) =>
      (px * _width / DESIGN_WIDTH).clamp(8.0, 40.0);

  static EdgeInsets getPadding({
    double? all,
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return getMarginOrPadding(
      all: all,
      left: left,
      top: top,
      right: right,
      bottom: bottom,
    );
  }

  static EdgeInsets getMargin({
    double? all,
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return getMarginOrPadding(
      all: all,
      left: left,
      top: top,
      right: right,
      bottom: bottom,
    );
  }

  static EdgeInsets getMarginOrPadding({
    double? all,
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    if (all != null) {
      left = all;
      top = all;
      right = all;
      bottom = all;
    }
    return EdgeInsets.only(
      left: getHorizontalSize(left ?? 0),
      top: getVerticalSize(top ?? 0),
      right: getHorizontalSize(right ?? 0),
      bottom: getVerticalSize(bottom ?? 0),
    );
  }
}
