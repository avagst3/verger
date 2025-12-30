import 'package:flutter/material.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/ui/helpers/build_illustration.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/orchard_view/orchard_view.dart';

class OrchardCard extends StatelessWidget {
  const OrchardCard({super.key, required this.data});
  final OrchardData data;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Flex(
        direction: Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              child: buildIllustration(data.illustrationPath),
            ),
          ),
          Padding(
            padding: EdgeInsetsGeometry.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.name, style: labelStyle),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      spacing: 4,
                      children: [
                        Icon(Icons.location_on_rounded),
                        Text(data.location, style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                OrchardView(initialData: data),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(shape: StadiumBorder()),
                      child: Text("Ouvrir"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
