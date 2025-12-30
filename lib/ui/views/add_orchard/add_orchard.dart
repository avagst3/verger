import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/add_orchard/widgets/image_input.dart';
import 'package:verger/ui/views/add_orchard/widgets/labeled_input.dart';

class AddOrchard extends StatelessWidget {
  const AddOrchard({super.key});

  @override
  Widget build(BuildContext context) {
    final imageController = TextEditingController();
    final planController = TextEditingController();
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: Text('Nouveau verger', style: titleStyle(context)),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: Theme.of(context).colorScheme.secondary,
            size: 40,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey[300], height: 1.0),
        ),
      ),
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
                      _createOrchard(
                        context,
                        nameController.text,
                        locationController.text,
                        imageController.text,
                        planController.text,
                      );
                    }
                  },
                  child: Text("Créer le verger"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _createOrchard(
    BuildContext context,
    String name,
    String location,
    String image,
    String plan,
  ) {
    final orchardRepository = context.read<OrchardRepository>();
    orchardRepository.addOrchard(name, location, image, plan);
    Navigator.pop(context);
  }
}
