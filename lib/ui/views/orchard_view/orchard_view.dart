import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/trees_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/ui/views/add_tree/add_tree.dart';
import 'package:verger/ui/views/fruited_tree_view/fruited_tree_view.dart';
import 'package:verger/ui/views/orchard_view/widgets/map_view.dart';
import 'package:verger/ui/views/orchard_view/widgets/update_orchard.dart';
import 'package:verger/ui/widgets/verger_app_bar.dart';

class OrchardView extends StatelessWidget {
  const OrchardView({super.key, required this.initialData});

  final OrchardData initialData;

  @override
  Widget build(BuildContext context) {
    final treeRepo = Provider.of<TreesRepository>(context);
    final orchardRepo = Provider.of<OrchardRepository>(context);

    return StreamBuilder<OrchardData>(
      stream: orchardRepo.watchOrchardsById(initialData.id),
      initialData: initialData,
      builder: (context, orchardSnapshot) {
        final currentOrchard = orchardSnapshot.data ?? initialData;

        return Scaffold(
          appBar: VergerAppBar(
            title: currentOrchard.name,
            actions: [
              IconButton(
                onPressed: () =>
                    _confirmDelete(context, orchardRepo, currentOrchard),
                icon: Icon(Icons.delete_rounded, color: Color(0xFFEC5228)),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                AddTree(orchardId: currentOrchard.id),
                          ),
                        );
                      },
                      child: const Text(
                        "Ajouter un arbre",
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                UpdateOrchard(orchard: currentOrchard),
                          ),
                        );
                      },
                      child: const Text(
                        "Modifier le verger",
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 16,
                ), // Replacement for Column spacing if Flutter version is older
                Flexible(
                  child: StreamBuilder(
                    // 2. We watch the trees separately.
                    // Changes to trees won't trigger the AppBar to rebuild.
                    stream: treeRepo.watchTree(currentOrchard.id),
                    builder: (context, treeSnapshot) {
                      if (treeSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!treeSnapshot.hasData) {
                        return const Center(
                          child: Text("Aucune donnée trouvée"),
                        );
                      }

                      final groupedTrees = treeSnapshot.data!;

                      if (groupedTrees.isEmpty) {
                        return const Center(
                          child: Text("Aucun arbre pour le moment"),
                        );
                      }

                      return ListView(
                        shrinkWrap: true, // Add this
                        physics: const ClampingScrollPhysics(),
                        children: groupedTrees.entries.map((entry) {
                          final column = entry.key;
                          final fruitedTrees = entry.value;

                          return ExpansionTile(
                            title: Text(
                              "Rang $column",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            children: fruitedTrees.map((fruitedTree) {
                              return ListTile(
                                dense: true,
                                title: Text(
                                  fruitedTree.tree.row,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  fruitedTree.tree.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                trailing: FilledButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            FruitedTreeView(tree: fruitedTree),
                                      ),
                                    );
                                  },
                                  child: const Text("Voir la fiche"),
                                ),
                              );
                            }).toList(),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              // Now the floating action button always uses the latest map path
              if (currentOrchard.mapPath == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Aucun plan ajouté")),
                );
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        MapView(mapPath: currentOrchard.mapPath!),
                  ),
                );
              }
            },
            child: const Icon(Icons.explore_rounded, size: 42),
          ),
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    OrchardRepository repo,
    OrchardData data,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),
        content: const Text("Voulez-vous vraiment supprimer ce verger ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              repo.deleteOrchard(data); // The stream will auto-update the UI!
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
