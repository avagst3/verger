import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';

class LabledText extends StatelessWidget {
  const LabledText({super.key, required this.title, required this.text,required this.height});
  final String title;
  final String text;
  final double height;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Column(
        spacing: 8,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: orange,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            text,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w300),
          ),
        ],
      ),
    );
  }
}
