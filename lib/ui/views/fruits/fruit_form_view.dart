import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verger/core/fruit_types.dart';
import 'package:verger/core/validators.dart';
import 'package:verger/data/models/fruit_periods.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/state/common/form_submit_cubit.dart';
import 'package:verger/ui/views/common/choice_tile.dart';
import 'package:verger/ui/views/common/current_user.dart';
import 'package:verger/ui/views/common/form_page.dart';
import 'package:verger/ui/views/common/image_picker_field.dart';
import 'package:verger/ui/widgets/inputs/app_month_range_field.dart';
import 'package:verger/ui/widgets/inputs/app_search_dropdown.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';

/// Creates a fruit sheet (pops its id), or edits it when [fruitId] is given.
class FruitFormView extends StatelessWidget {
  final String? fruitId;

  const FruitFormView({super.key, this.fruitId});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FormSubmitCubit(),
    child: _FruitForm(fruitId: fruitId),
  );
}

class _FruitForm extends StatefulWidget {
  final String? fruitId;

  const _FruitForm({this.fruitId});

  @override
  State<_FruitForm> createState() => _FruitFormState();
}

class _FruitFormState extends State<_FruitForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  String? _type;
  MonthRange? _flowering;
  MonthRange? _harvest;
  String? _illustrationPath;
  String? _createdId;
  late bool _loading = widget.fruitId != null;

  bool get _isEdit => widget.fruitId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    final fruit = await context.read<FruitRepository>().getFruit(
      widget.fruitId!,
    );
    if (!mounted) return;
    setState(() {
      _name.text = fruit.name;
      _description.text = fruit.description ?? '';
      _type = fruit.type;
      _flowering = fruit.flowering;
      _harvest = fruit.harvest;
      _illustrationPath = fruit.illustrationPath;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (_loading || !_formKey.currentState!.validate()) return;
    final repository = context.read<FruitRepository>();
    final userId = context.currentUser.id;
    final input = FruitInput(
      name: _name.text,
      type: _type,
      flowering: _flowering,
      harvest: _harvest,
      description: _description.text,
      illustrationPath: _illustrationPath,
    );
    context.read<FormSubmitCubit>().submit(() async {
      if (_isEdit) {
        await repository.updateFruit(widget.fruitId!, input);
      } else {
        _createdId = (await repository.createFruit(userId, input)).id;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: _isEdit ? 'Modifier la fiche' : 'Nouvelle fiche',
      submitLabel: _isEdit ? 'Enregistrer' : 'Créer la fiche',
      successMessage: _isEdit ? 'Fiche modifiée' : 'Fiche créée',
      onSubmit: _submit,
      result: () => _createdId,
      children: _loading
          ? const [Center(child: CircularProgressIndicator())]
          : [
              Form(
                key: _formKey,
                child: AppTextFormField(
                  label: 'Nom du fruit',
                  placeholder: 'Pomme Golden',
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, field: 'Le nom'),
                ),
              ),
              LabeledField(
                label: 'Type de fruit',
                child: AppSearchDropdown(
                  hint: 'Choisir un type',
                  items: kFruitTypes,
                  selectedItem: _type,
                  onChanged: (type) => setState(() => _type = type),
                ),
              ),
              AppMonthRangeField(
                label: 'Période de floraison',
                value: _flowering,
                onChanged: (r) => setState(() => _flowering = r),
              ),
              AppMonthRangeField(
                label: 'Période de récolte',
                value: _harvest,
                onChanged: (r) => setState(() => _harvest = r),
              ),
              AppTextFormField(
                label: 'Description',
                placeholder: 'Variété, goût, conseils…',
                controller: _description,
                minLines: 3,
                maxLines: 8,
              ),
              ImagePickerField(
                label: 'Illustration',
                imagePath: _illustrationPath,
                onPick: () async {
                  final path = await pickAppImage(context);
                  if (path != null && mounted) {
                    setState(() => _illustrationPath = path);
                  }
                },
              ),
            ],
    );
  }
}
