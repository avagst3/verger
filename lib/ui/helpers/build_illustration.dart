import 'dart:io';

import 'package:flutter/material.dart';

Widget buildIllustration(String? illustrationImage) {
  if (illustrationImage != null) {
    return Image.file(
      File(illustrationImage),
      fit: BoxFit.fitWidth,
      width: double.maxFinite,
    );
  } else {
    return Container(
      height: double.maxFinite,
      width: double.maxFinite,
      color: Color(0xFFD9D9D9),
      child: Icon(Icons.image_outlined, size: 42, color: Color(0xFFA4A4A4)),
    );
  }
}
