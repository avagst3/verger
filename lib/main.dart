import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:verger/ui/widgets/app.dart';

void main() async {
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(MainApp());
}
