import 'package:flutter/material.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/ui/helpers/build_illustration.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/fruit_view/fruit_view.dart';

class FruitCard extends StatelessWidget {
  const FruitCard({super.key, required this.fruit});
  final Fruit fruit;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Flex(
        direction: Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsGeometry.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  spacing: 16,
                  children: [
                    SizedBox(
                      height: 84,
                      width: 84,
                      child: ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(16),
                        child: buildIllustration(fruit.illustrationPath),
                      ),
                    ),
                    Column(
                      spacing: 8,
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        SizedBox(
                          width: 130,
                          child: Text(
                            fruit.name,
                            style: labelStyle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          spacing: 4,
                          children: [
                            Icon(
                              Icons.nature_rounded,
                              color: Color(0xFFEC5228),
                            ),
                            Text(
                              fruit.type,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => FruitView(fruit: fruit),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
