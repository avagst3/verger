import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:verger/core/validators.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/tree_repository.dart';
import 'package:verger/state/common/form_submit_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/choice_tile.dart';
import 'package:verger/ui/views/common/current_user.dart';
import 'package:verger/ui/views/common/form_page.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/inputs/app_date_field.dart';
import 'package:verger/ui/widgets/inputs/app_search_dropdown.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';

/// Adds a tree to an orchard ([orchardId], optional preselected [lineId]),
/// or edits a tree when [treeId] is given (line and number are then fixed).
class TreeFormView extends StatelessWidget {
  final String? orchardId;
  final String? lineId;
  final String? treeId;

  const TreeFormView({super.key, this.orchardId, this.lineId, this.treeId})
    : assert(orchardId != null || treeId != null);

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FormSubmitCubit(),
    child: _TreeForm(orchardId: orchardId, lineId: lineId, treeId: treeId),
  );
}

class _TreeForm extends StatefulWidget {
  final String? orchardId;
  final String? lineId;
  final String? treeId;

  const _TreeForm({this.orchardId, this.lineId, this.treeId});

  @override
  State<_TreeForm> createState() => _TreeFormState();
}

const _noFruit = 'Aucun fruit';

class _TreeFormState extends State<_TreeForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  DateTime? _plantedAt;

  bool _loading = true;
  List<Line> _lines = const [];
  String? _lineId;
  List<Tree> _lineTrees = const [];
  bool _atEnd = true;
  String? _beforeTreeId;

  /// Edit mode: e.g. "B3".
  String? _fixedLabel;

  List<Fruit> _fruits = const [];
  String? _fruitId;
  StreamSubscription<List<Fruit>>? _fruitsSub;

  bool get _isEdit => widget.treeId != null;

  @override
  void initState() {
    super.initState();
    _fruitsSub = context
        .read<FruitRepository>()
        .watchFruits(context.currentUser.id)
        .listen((fruits) => setState(() => _fruits = fruits));
    _load();
  }

  Future<void> _load() async {
    if (_isEdit) {
      final detail = await context
          .read<TreeRepository>()
          .watchTree(widget.treeId!)
          .first;
      if (!mounted || detail == null) return;
      setState(() {
        _name.text = detail.tree.name;
        _description.text = detail.tree.description ?? '';
        _plantedAt = detail.tree.plantedAt;
        _fruitId = detail.tree.fruitId;
        _fixedLabel = detail.label;
        _loading = false;
      });
      return;
    }
    final lines = await context.read<OrchardRepository>().getLines(
      widget.orchardId!,
    );
    if (!mounted) return;
    final preselected = lines.where((l) => l.id == widget.lineId).firstOrNull;
    _lines = lines;
    await _selectLine((preselected ?? lines.firstOrNull)?.id);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _selectLine(String? lineId) async {
    final trees = lineId == null
        ? const <Tree>[]
        : await context.read<TreeRepository>().getTrees(lineId);
    if (!mounted) return;
    setState(() {
      _lineId = lineId;
      _lineTrees = trees;
      _beforeTreeId = trees.firstOrNull?.id;
      _atEnd = true;
    });
  }

  @override
  void dispose() {
    _fruitsSub?.cancel();
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  // Dropdown items are strings: build unique labels for fruits.
  Map<String, String> get _fruitLabels {
    final labels = <String, String>{};
    for (final fruit in _fruits) {
      var label = fruit.type == null
          ? fruit.name
          : '${fruit.name} (${fruit.type})';
      var n = 2;
      final base = label;
      while (labels.containsKey(label)) {
        label = '$base #${n++}';
      }
      labels[label] = fruit.id;
    }
    return labels;
  }

  String _lineLabel(Line line) => 'Rangée ${line.code}';
  String _treeLabel(Tree tree) => 'n°${tree.position} · ${tree.name}';

  Line? get _line => _lines.where((l) => l.id == _lineId).firstOrNull;

  Future<void> _createFruit() async {
    final id = await context.push<String>(Routes.fruitCreate);
    if (id != null && mounted) setState(() => _fruitId = id);
  }

  void _submit() {
    if (_loading || !_formKey.currentState!.validate()) return;
    final repository = context.read<TreeRepository>();
    final input = TreeInput(
      name: _name.text,
      fruitId: _fruitId,
      description: _description.text,
      plantedAt: _plantedAt,
    );
    if (_isEdit) {
      context.read<FormSubmitCubit>().submit(
        () => repository.updateTree(widget.treeId!, input),
      );
      return;
    }
    final lineId = _lineId;
    if (lineId == null) return;
    final InsertPosition at = _atEnd || _beforeTreeId == null
        ? const InsertAtEnd()
        : InsertBefore(_beforeTreeId!);
    context.read<FormSubmitCubit>().submit(
      () => repository.createTree(lineId, at, input),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: _isEdit ? "Modifier l'arbre" : 'Nouvel arbre',
      submitLabel: _isEdit ? 'Enregistrer' : "Ajouter l'arbre",
      successMessage: _isEdit ? 'Arbre modifié' : 'Arbre ajouté',
      onSubmit: _submit,
      children: _loading
          ? const [Center(child: CircularProgressIndicator())]
          : [
              if (_isEdit)
                InfoCard(
                  child: Text(
                    'Position : $_fixedLabel',
                    style: TextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else ...[
                LabeledField(
                  label: 'Rangée',
                  child: AppSearchDropdown(
                    hint: 'Choisir une rangée',
                    items: [for (final l in _lines) _lineLabel(l)],
                    selectedItem: _line == null ? null : _lineLabel(_line!),
                    onChanged: (label) => _selectLine(
                      _lines.firstWhere((l) => _lineLabel(l) == label).id,
                    ),
                  ),
                ),
                _positionChoice(),
              ],
              Form(
                key: _formKey,
                child: AppTextFormField(
                  label: "Nom de l'arbre",
                  placeholder: 'Pommier du portail',
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, field: 'Le nom'),
                ),
              ),
              _fruitField(),
              AppDateField(
                label: 'Date de plantation',
                value: _plantedAt,
                clearable: true,
                lastDate: DateTime.now().add(const Duration(days: 365)),
                onChanged: (d) => setState(() => _plantedAt = d),
              ),
              AppTextFormField(
                label: 'Description',
                placeholder: 'Optionnelle',
                controller: _description,
                minLines: 2,
                maxLines: 5,
              ),
            ],
    );
  }

  Widget _positionChoice() {
    final code = _line?.code ?? '';
    final next = (_lineTrees.lastOrNull?.position ?? 0) + 1;
    final before = _lineTrees.where((t) => t.id == _beforeTreeId).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('Position', style: TextStyles.h3),
        ChoiceTile(
          selected: _atEnd,
          title: 'À la fin de la rangée',
          subtitle: 'Arbre $code-$next',
          onTap: () => setState(() => _atEnd = true),
        ),
        if (_lineTrees.isNotEmpty)
          ChoiceTile(
            selected: !_atEnd,
            title: 'Entre deux arbres',
            subtitle: 'Les numéros suivants sont décalés de 1',
            onTap: () => setState(() => _atEnd = false),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text('Insérer avant :', style: TextStyles.body),
                AppSearchDropdown(
                  hint: 'Choisir un arbre',
                  items: [for (final t in _lineTrees) _treeLabel(t)],
                  selectedItem: before == null ? null : _treeLabel(before),
                  onChanged: (label) => setState(
                    () => _beforeTreeId = _lineTrees
                        .firstWhere((t) => _treeLabel(t) == label)
                        .id,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _fruitField() {
    final labels = _fruitLabels;
    final selected = labels.entries
        .where((e) => e.value == _fruitId)
        .firstOrNull
        ?.key;
    return LabeledField(
      label: 'Fruit',
      action: AppButton(
        label: 'Créer une nouvelle fiche',
        variant: AppButtonVariant.secondary,
        size: AppButtonSize.sm,
        onTap: _createFruit,
      ),
      child: AppSearchDropdown(
        hint: 'Choisir une fiche fruit',
        items: [_noFruit, ...labels.keys],
        selectedItem: selected,
        onChanged: (label) => setState(() => _fruitId = labels[label]),
      ),
    );
  }
}
