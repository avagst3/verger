import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/fruits_repository.dart';
import 'package:verger/ui/helpers/build_illustration.dart';
import 'package:verger/ui/views/fruit_view/widgets/update_fruits.dart';
import 'package:verger/ui/views/fruited_tree_view/widgets/labeled_text.dart';
import 'package:verger/ui/widgets/verger_app_bar.dart';

class FruitView extends StatelessWidget {
  const FruitView({super.key, required this.fruit});
  final Fruit fruit;
  @override
  Widget build(BuildContext context) {
    FruitsRepository _fruitRepo = Provider.of<FruitsRepository>(
      context,
      listen: false,
    );
    return StreamBuilder<Fruit>(
      stream: context.read<FruitsRepository>().watchFruitById(fruit.id),
      initialData: fruit,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final fruit = snapshot.data!;
        return Scaffold(
          appBar: VergerAppBar(
            title: fruit.name,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => UpdateFruitForm(fruit: fruit),
                    ),
                  );
                },
                icon: Icon(Icons.edit_rounded),
              ),
              IconButton(
                onPressed: () => _confirmDelete(context, _fruitRepo, fruit),
                icon: Icon(Icons.delete_rounded, color: Color(0xFFEC5228)),
              ),
            ],
          ),
          body: Padding(
            padding: EdgeInsetsGeometry.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 32,
              children: [
                Flexible(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(12),
                    child: buildIllustration(fruit.illustrationPath),
                  ),
                ),
                Flexible(
                  flex: 8,
                  child: Column(
                    spacing: 32,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LabeledText(
                            label: "Type d'arbre",
                            child: Text(
                              fruit.type,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LabeledText(
                            label: "Période de floraison",
                            child: Row(
                              spacing: 12,
                              children: [
                                Icon(
                                  Symbols.deceased_rounded,
                                  fill: 1,
                                  color: Color(0xFF55B07A),
                                  size: 32,
                                ),
                                Text(
                                  fruit.timePlant,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          LabeledText(
                            label: "Période de cueillette",
                            child: Row(
                              spacing: 12,
                              children: [
                                Icon(
                                  Symbols.nutrition,
                                  fill: 1,
                                  color: Color(0xFFEC5228),
                                  size: 32,
                                ),
                                Text(
                                  fruit.timeRipe,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      LabeledText(
                        label: "Description",
                        child: AutoSizeText(
                          fruit.description,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    FruitsRepository repo,
    Fruit fruit,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),
        content: const Text("Voulez-vous vraiment supprimer cette fiche ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              repo.deleteFruits(fruit); // The stream will auto-update the UI!
              if (context.mounted) {
                Navigator.pop(ctx);
                Navigator.pop(ctx);
              } else {
                Navigator.pop(ctx);
              }
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
