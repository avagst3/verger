import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/models/converters/fruited_tree.dart';
import 'package:verger/data/repositories/trees_repository.dart';
import 'package:verger/ui/helpers/build_illustration.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/fruit_view/fruit_view.dart';
import 'package:verger/ui/views/fruited_tree_view/widgets/add_comment_dialog.dart';
import 'package:verger/ui/views/fruited_tree_view/widgets/labeled_text.dart';
import 'package:verger/ui/views/fruited_tree_view/widgets/update_fruited_tree.dart';
import 'package:verger/ui/widgets/verger_app_bar.dart';

class FruitedTreeView extends StatelessWidget {
  const FruitedTreeView({super.key, required this.tree});
  final FruitedTree tree;

  @override
  Widget build(BuildContext context) {
    TreesRepository _treesRepo = Provider.of<TreesRepository>(
      context,
      listen: false,
    );
    return StreamBuilder<FruitedTree>(
      stream: context.read<TreesRepository>().watchFruitedTree(tree.tree.id),
      initialData: tree,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final tree = snapshot.data!;
        return Scaffold(
          appBar: VergerAppBar(
            title: tree.tree.name,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => UpdateTreeForm(tree: tree),
                    ),
                  );
                },
                icon: Icon(Icons.edit_rounded),
              ),
              IconButton(
                onPressed: () =>
                    _confirmDeleteOrchard(context, _treesRepo, tree.tree),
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
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(12),
                    child: buildIllustration(tree.fruit.illustrationPath),
                  ),
                ),
                Flexible(
                  flex: 7,
                  child: Column(
                    spacing: 20,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabeledText(
                        label: "Position",
                        child: Text(
                          "${tree.tree.column}-${tree.tree.row}",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LabeledText(
                            label: "Variété de l'arbre",
                            child: Text(
                              tree.fruit.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      FruitView(fruit: tree.fruit),
                                ),
                              );
                            },
                            child: Text("Voir la fiche"),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LabeledText(
                            label: "Date de plantation",
                            child: Row(
                              spacing: 12,
                              children: [
                                Icon(
                                  Icons.agriculture_rounded,
                                  color: Color(0xFF55B07A),
                                  size: 32,
                                ),
                                Text(
                                  "${tree.tree.datePlant.day}/${tree.tree.datePlant.month}/${tree.tree.datePlant.year}",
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
                                  Symbols.nutrition_rounded,
                                  fill: 1,
                                  color: Color(0xFFEC5228),
                                  size: 32,
                                ),
                                Text(
                                  tree.fruit.timeRipe,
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
                      Column(
                        spacing: 0,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Commentaire",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: orange,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AddCommentDialog(
                                        treeId: tree.tree.id,
                                      );
                                    },
                                  );
                                },
                                label: Text("Nouveau"),
                                icon: Icon(Icons.add_rounded),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 150,
                            child: StreamBuilder<List<CommentData>>(
                              stream: _treesRepo.watchTreeComment(tree.tree.id),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                if (snapshot.hasError) {
                                  return Center(
                                    child: Text("Erreur: ${snapshot.error}"),
                                  );
                                }
                                final comments = snapshot.data ?? [];
                                if (comments.isEmpty) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(20.0),
                                      child: Text(
                                        "Aucun commentaire pour cet arbre.",
                                      ),
                                    ),
                                  );
                                }

                                return Scrollbar(
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: comments.length,
                                    separatorBuilder: (context, index) =>
                                        const Divider(),
                                    itemBuilder: (context, index) {
                                      final comment = comments[index];
                                      return ListTile(
                                        title: Text(comment.data),
                                        trailing: IconButton(
                                          icon: Icon(
                                            Icons.delete_rounded,
                                            color: Color(0xFFEC5228),
                                          ),
                                          onPressed: () => _confirmDelete(
                                            context,
                                            _treesRepo,
                                            comment.id,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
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
    TreesRepository repo,
    int commentId,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),
        content: const Text("Voulez-vous vraiment supprimer ce commentaire ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              repo.deleteComment(
                commentId,
              ); // The stream will auto-update the UI!
              Navigator.pop(ctx);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteOrchard(
    BuildContext context,
    TreesRepository repo,
    Tree tree,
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
              repo.deleteTrees(tree); // The stream will auto-update the UI!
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
