import 'package:flutter/material.dart';
import 'package:verger/ui/widgets/display/labled_text.dart';

class DebugView extends StatelessWidget {
  const DebugView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
        children: [
          LabledText(title: "Test label", text: "Contenu du label",height: 42,)
        ],
      ),
    );
  }
}