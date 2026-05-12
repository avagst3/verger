import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/repositories/trees_repository.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/widgets/display/labeled_field.dart';

class AddCommentDialog extends StatelessWidget {
  const AddCommentDialog({super.key, required this.treeId});

  final int treeId;

  @override
  Widget build(BuildContext context) {
    final TextEditingController _controller = TextEditingController();
    TreesRepository _treesRepo = Provider.of<TreesRepository>(
      context,
      listen: false,
    );
    return AlertDialog(
      title: Text(
        "Ajouter un commentaire",
        style: TextStyle(
          fontSize: 16,
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w400,
        ),
      ),
      content: SizedBox(
        width: 700,
        height: 150,
        child: LabeledField(
          spacing: 16,
          label: 'Commentaire',
          child: TextField(
            decoration: fieldStyle("..."),
            controller: _controller,
            minLines: 4,
            maxLines: 5,
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Annuler"),
        ),
        FilledButton(
          onPressed: () async {
            await _treesRepo.addComment(treeId, _controller.text);
            Navigator.pop(context);
          },
          child: Text("Ajouter"),
        ),
      ],
    );
  }
}
