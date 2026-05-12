import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/trees_repository.dart';
import 'package:verger/ui/helpers/build_illustration.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/orchard_view/orchard_view.dart';

class OrchardCard extends StatelessWidget {
  const OrchardCard({super.key, required this.data});
  final OrchardData data;
  @override
  Widget build(BuildContext context) {
    TreesRepository _treesRepo = Provider.of<TreesRepository>(
      context,
      listen: false,
    );

    return Stack(
      children: [
        Container(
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
                    Text(
                      data.name,
                      style: labelStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          spacing: 4,
                          children: [
                            Icon(Icons.location_on_rounded),
                            SizedBox(
                              width: 200,
                              child: Text(
                                data.location,
                                style: TextStyle(fontSize: 16),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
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
        ),
        Positioned(
          right: 0,
          top: 82,
          child: Container(
            decoration: BoxDecoration(
              color: Color(0x97FAFAFA),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12)),
            ),
            padding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: FutureBuilder<int>(
              future: _treesRepo.getTreeNumbers(data.id),
              builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                }
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }

                if (snapshot.hasData) {
                  return Text(
                    "${snapshot.data} arbres",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  );
                }
                return const Text("-");
              },
            ),
          ),
        ),
      ],
    );
  }
}
