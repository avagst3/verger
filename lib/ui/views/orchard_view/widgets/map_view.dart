import 'dart:io';

import 'package:flutter/material.dart';
import 'package:verger/ui/widgets/verger_app_bar.dart';

class MapView extends StatelessWidget {
  const MapView({super.key, required this.mapPath});
  final String mapPath;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: VergerAppBar(title: "Plan du verger"),
      body: Center(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 20,
          panEnabled: true,
          scaleEnabled: true,
          boundaryMargin: EdgeInsets.all(0),
          child: SizedBox(
            height: 800,
            child: Image.file(File(mapPath), fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
