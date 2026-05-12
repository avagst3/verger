import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/core/fruits_types.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/fruits_repository.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/add_orchard/widgets/image_input.dart';
import 'package:verger/ui/widgets/display/labeled_field.dart';

class UpdateFruitForm extends StatefulWidget {
  final Fruit fruit;

  const UpdateFruitForm({super.key, required this.fruit});
  @override
  _UpdateFruitFormState createState() => _UpdateFruitFormState();
}

class _UpdateFruitFormState extends State<UpdateFruitForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _imageController = TextEditingController();
  final _ripeController = TextEditingController();
  final _plantController = TextEditingController();
  String? _selectedFruit;

  void _saveFruit() async {
    if (!_formKey.currentState!.validate()) return;

    final repo = Provider.of<FruitsRepository>(context, listen: false);

    await repo.updateFruit(
      widget.fruit,
      _nameController.text,
      _descController.text,
      _ripeController.text,
      _plantController.text,
      _imageController.text,
      _selectedFruit ?? "Sans variété",
    );
    Navigator.pop(context);
  }

  Future<List<String>> _filterFruitRequest(String query) async {
    return await Future.delayed(const Duration(seconds: 1), () {
      return fruitsType.where((e) {
        return e.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  void initState() {
    _nameController.text = widget.fruit.name;
    _descController.text = widget.fruit.description;
    _plantController.text = widget.fruit.timePlant;
    _ripeController.text = widget.fruit.timeRipe;
    _selectedFruit = widget.fruit.type;
    if (widget.fruit.illustrationPath != null) {
      _imageController.text = widget.fruit.illustrationPath!;
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: 300,
              child: AutoSizeText(
                textAlign: TextAlign.right,
                maxLines: 1,
                "Nouveau fruit",
                style: titleStyle(context),
              ),
            ),
          ),
        ],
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
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 16,
              children: [
                LabeledField(
                  label: "Nom",
                  spacing: 12,
                  child: TextFormField(
                    controller: _nameController,
                    decoration: fieldStyle("Nom de la fiche"),
                    validator: (v) => v!.isEmpty ? "Required" : null,
                  ),
                ),
                LabeledField(
                  label: "Variété",
                  spacing: 12,
                  child: CustomDropdown<String>.searchRequest(
                    decoration: dropdownDecoration,
                    items: fruitsType,
                    futureRequest: _filterFruitRequest,
                    maxlines: 1,
                    initialItem: _selectedFruit,
                    hintText: "Sélectionner",
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedFruit = value;
                        });
                      }
                    },
                    validateOnChange: true,
                    validator: (value) {
                      if (value == null) {
                        return 'veuillez renseigner se champ';
                      }
                      return null;
                    },
                  ),
                ),
                LabeledField(
                  label: "Description",
                  spacing: 12,
                  child: TextFormField(
                    maxLines: 5,
                    minLines: 4,
                    controller: _descController,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      filled: true,
                      fillColor: Color(0xFFE2E2E2),
                      hintText: "Desciption",
                      hintStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF929292),
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFAFAFAF)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0xFF3F7D58),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    validator: (v) => v!.isEmpty ? "Required" : null,
                  ),
                ),
                Row(
                  spacing: 16,
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: "Floraison",
                        spacing: 12,
                        child: TextFormField(
                          controller: _plantController,
                          decoration: fieldStyle("Période  de floraison"),
                          validator: (v) => v!.isEmpty ? "Required" : null,
                        ),
                      ),
                    ),
                    Expanded(
                      child: LabeledField(
                        label: "Récolte",
                        spacing: 12,
                        child: TextFormField(
                          controller: _ripeController,
                          decoration: fieldStyle("Période de récolte"),
                          validator: (v) => v!.isEmpty ? "Required" : null,
                        ),
                      ),
                    ),
                  ],
                ),

                ImageInput(
                  label: "Illustation",
                  imageController: _imageController,
                ),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _saveFruit(),
                        child: Text(
                          "Mettre à jour",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
