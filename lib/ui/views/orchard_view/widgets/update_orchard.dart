import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/ui/views/add_orchard/widgets/image_input.dart';
import 'package:verger/ui/views/add_orchard/widgets/labeled_input.dart';
import 'package:verger/ui/widgets/verger_app_bar.dart';

class UpdateOrchard extends StatelessWidget {
  const UpdateOrchard({super.key, required this.orchard});
  final OrchardData orchard;
  @override
  Widget build(BuildContext context) {
    final imageController = TextEditingController(
      text: orchard.illustrationPath,
    );
    final planController = TextEditingController(text: orchard.mapPath);
    final nameController = TextEditingController(text: orchard.name);
    final locationController = TextEditingController(text: orchard.location);
    return Scaffold(
      appBar: VergerAppBar(title: "Modifier le verger"),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            spacing: 32,
            children: [
              LabeledInput(
                label: "Nom du verger",
                placeholder: "Nom du verger",
                controller: nameController,
              ),
              LabeledInput(
                label: "Localisation",
                placeholder: "Lieu dit du verger",
                controller: locationController,
              ),
              ImageInput(
                label: "Image du verger",
                imageController: imageController,
              ),
              ImageInput(
                label: "Plan du verger",
                imageController: planController,
              ),
              SizedBox(
                width: double.maxFinite,

                child: FilledButton(
                  onPressed: () {
                    if (nameController.text.isEmpty ||
                        locationController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Veuillez remplir tous les champs"),
                        ),
                      );
                    } else {
                      _updateOrchard(
                        context,
                        orchard,
                        nameController.text,
                        locationController.text,
                        imageController.text,
                        planController.text,
                      );
                    }
                  },
                  child: Text("Mettre à jour"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateOrchard(
    BuildContext context,
    OrchardData original,
    String name,
    String location,
    String image,
    String plan,
  ) {
    final orchardRepository = context.read<OrchardRepository>();
    orchardRepository.updateOrchard(
      currentOrchard: original,
      newName: name,
      newLocation: location,
      newIllustrationImage: image,
      newMapImage: plan,
    );
    Navigator.pop(context);
  }
}
