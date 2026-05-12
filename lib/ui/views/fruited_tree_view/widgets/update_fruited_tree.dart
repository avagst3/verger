import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/models/converters/fruited_tree.dart';
import 'package:verger/data/repositories/trees_repository.dart';
import 'package:verger/data/repositories/fruits_repository.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/add_fruit/add_fruit_form.dart';
import 'package:verger/ui/views/add_tree/converters.dart';
import 'package:verger/ui/views/add_tree/methods.dart';
import 'package:verger/ui/widgets/display/labeled_field.dart';
import 'package:verger/ui/widgets/verger_app_bar.dart';

class UpdateTreeForm extends StatefulWidget {
  final FruitedTree tree;

  const UpdateTreeForm({Key? key, required this.tree}) : super(key: key);

  @override
  _UpdateTreeForm createState() => _UpdateTreeForm();
}

class _UpdateTreeForm extends State<UpdateTreeForm> {
  final _formKey = GlobalKey<FormState>();
  late TreesRepository _treesRepo;
  late FruitsRepository _fruitsRepo;

  // Prefilled from widget.tree
  late DateTime _dateController;
  String? _selectedColumn;
  final _rowController = TextEditingController();
  final _nameController = TextEditingController();
  SkeletonFruits? _selectedFruit;

  List<String> _existingColumns = [];
  List<Tree> _allOrchardTrees = [];
  List<SkeletonFruits> _existingFruits = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // 1. Prefill data immediately on startup
    _rowController.text = widget.tree.tree.row;
    _nameController.text = widget.tree.tree.name;
    _selectedColumn = widget.tree.tree.column.toUpperCase();
    _dateController = widget.tree.tree.datePlant;
    _selectedFruit = SkeletonFruits(
      name: widget.tree.fruit.name,
      id: widget.tree.fruit.id,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _treesRepo = Provider.of<TreesRepository>(context, listen: false);
    _fruitsRepo = Provider.of<FruitsRepository>(context, listen: false);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    _allOrchardTrees = await _treesRepo.getTreesForCalculation(
      widget.tree.tree.orchardId,
    );

    final cols = _allOrchardTrees
        .map((t) => t.column.toUpperCase())
        .toSet()
        .toList();

    await _refreshFruitList();

    if (mounted) {
      setState(() {
        _existingColumns = cols;
        // Logic check: only default if we don't already have a column (unlikely for Update)
        if (_selectedColumn == null && _existingColumns.isNotEmpty) {
          _onColumnChanged(_existingColumns.first);
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshFruitList() async {
    final fruits = await _fruitsRepo.getAllFruits();
    setState(() {
      _existingFruits = fruits
          .map((e) => SkeletonFruits(name: e.name, id: e.id))
          .toList();
      _existingFruits.sort((a, b) => a.name.compareTo(b.name));
    });
  }

  void _onColumnChanged(String? newValue) {
    if (newValue == null) return;
    setState(() {
      _selectedColumn = newValue;
      // Note: During Update, we usually don't want the row to auto-change
      // when switching columns unless the user explicitly clears it.
    });
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedColumn == null || _selectedFruit == null) return;

    await _treesRepo.updateTree(
      widget.tree.tree,
      _nameController.text,
      widget.tree.tree.orchardId,
      _selectedFruit!.id,
      _rowController.text, // User can keep the same row or a new one
      _selectedColumn!,
      _dateController,
    );

    Navigator.pop(context);
  }

  // Same logic as your original methods...
  Future<void> _navigateAndAddFruit() async {
    final newFruitId = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (context) => AddFruitForm()),
    );
    if (newFruitId != null) {
      await _refreshFruitList();
      final newFruit = _existingFruits.firstWhere((f) => f.id == newFruitId);
      _existingFruits.sort((a, b) => a.name.compareTo(b.name));
      setState(() => _selectedFruit = newFruit);
    }
  }

  void _createNewColumn() {
    final newCol = getNextColumnLabel(_existingColumns);
    setState(() {
      _existingColumns.add(newCol);
      _selectedColumn = newCol;
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateController,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale("fr", "FR"),
    );
    if (picked != null) setState(() => _dateController = picked);
  }

  Future<List<String>> _filterRequest(String query) async {
    return await Future.delayed(const Duration(seconds: 1), () {
      return _existingColumns.where((e) {
        return e.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  Future<List<SkeletonFruits>> _filterFruitRequest(String query) async {
    return await Future.delayed(const Duration(seconds: 1), () {
      return _existingFruits.where((e) {
        return e.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  Widget build(BuildContext context) {
    final double spacing = 12;
    if (_isLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: VergerAppBar(title: "Modifier l'arbre"),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                SizedBox(
                  width: double.maxFinite,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      Expanded(
                        flex: 3,
                        child: LabeledField(
                          label: "Rangée",
                          spacing: spacing,
                          child: Row(
                            spacing: 2,
                            children: [
                              Expanded(
                                child: CustomDropdown.searchRequest(
                                  items: _existingColumns,
                                  initialItem: _selectedColumn,
                                  decoration: dropdownDecoration,
                                  hintText: "Sélectionner",
                                  futureRequest: _filterRequest,
                                  onChanged: (value) => _onColumnChanged(value),
                                  validateOnChange: false,
                                  validator: (value) {
                                    if (value == null || value.isEmpty)
                                      return "Requis";
                                    return null;
                                  },
                                ),
                              ),
                              IconButton(
                                onPressed: () => _createNewColumn(),
                                icon: Icon(
                                  Icons.add_circle_outlined,
                                  size: 32,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                tooltip: "Nouvelle rangée",
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: LabeledField(
                          label: "Numéro",
                          spacing: spacing,
                          child: TextFormField(
                            controller: _rowController,
                            keyboardType: TextInputType.text,
                            decoration: fieldStyle("1"),
                            validator: (value) {
                              if (value == null || value.isEmpty)
                                return "Requis";
                              return null;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                LabeledField(
                  label: "Nom de l'arbre",
                  spacing: spacing,
                  child: SizedBox(
                    width: double.maxFinite,
                    child: TextFormField(
                      decoration: fieldStyle("Nom de l'arbre"),
                      controller: _nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'veuillez renseigner se champ';
                        }
                        return null;
                      },
                    ),
                  ),
                ),

                LabeledField(
                  label: "Date de plantation",
                  spacing: spacing,
                  child: SizedBox(
                    width: double.maxFinite,
                    child: InkWell(
                      onTap: _pickDate,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFFE2E2E2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Color(0xFFAFAFAF)),
                        ),
                        child: Text(
                          "${_dateController.day}/${_dateController.month}/${_dateController.year}",
                        ),
                      ),
                    ),
                  ),
                ),
                LabeledField(
                  label: "Fiche",
                  spacing: spacing,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        Expanded(
                          flex: 5,
                          child: CustomDropdown<SkeletonFruits>.searchRequest(
                            decoration: dropdownDecoration,
                            initialItem: _selectedFruit,
                            items: _existingFruits,
                            maxlines: 1,
                            futureRequest: _filterFruitRequest,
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
                        Expanded(
                          child: IconButton(
                            onPressed: () => _navigateAndAddFruit(),
                            style: IconButton.styleFrom(
                              backgroundColor: orange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(12),
                              ),
                            ),
                            icon: Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _submit(),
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
