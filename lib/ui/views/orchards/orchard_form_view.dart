import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verger/core/validators.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/state/common/form_submit_cubit.dart';
import 'package:verger/ui/views/common/current_user.dart';
import 'package:verger/ui/views/common/form_page.dart';
import 'package:verger/ui/views/common/image_picker_field.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';

/// Creates an orchard, or edits it when [orchardId] is given.
class OrchardFormView extends StatelessWidget {
  final String? orchardId;

  const OrchardFormView({super.key, this.orchardId});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FormSubmitCubit(),
    child: _OrchardForm(orchardId: orchardId),
  );
}

class _OrchardForm extends StatefulWidget {
  final String? orchardId;

  const _OrchardForm({this.orchardId});

  @override
  State<_OrchardForm> createState() => _OrchardFormState();
}

class _OrchardFormState extends State<_OrchardForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _place = TextEditingController();
  final _description = TextEditingController();
  String? _illustrationPath;
  String? _mapPath;
  late bool _loading = widget.orchardId != null;

  bool get _isEdit => widget.orchardId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    final orchard = await context.read<OrchardRepository>().getOrchard(
      widget.orchardId!,
    );
    if (!mounted) return;
    setState(() {
      _name.text = orchard.name;
      _place.text = orchard.place;
      _description.text = orchard.description ?? '';
      _illustrationPath = orchard.illustrationPath;
      _mapPath = orchard.mapPath;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick(void Function(String path) assign) async {
    final path = await pickAppImage(context);
    if (path != null && mounted) setState(() => assign(path));
  }

  void _submit() {
    if (_loading || !_formKey.currentState!.validate()) return;
    final repository = context.read<OrchardRepository>();
    final userId = context.currentUser.id;
    final input = OrchardInput(
      name: _name.text,
      place: _place.text,
      description: _description.text,
      illustrationPath: _illustrationPath,
      mapPath: _mapPath,
    );
    context.read<FormSubmitCubit>().submit(
      () => _isEdit
          ? repository.updateOrchard(widget.orchardId!, input)
          : repository.createOrchard(userId, input),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: _isEdit ? 'Modifier le verger' : 'Nouveau verger',
      submitLabel: _isEdit ? 'Enregistrer' : 'Créer le verger',
      successMessage: _isEdit ? 'Verger modifié' : 'Verger créé',
      onSubmit: _submit,
      children: _loading
          ? const [Center(child: CircularProgressIndicator())]
          : [
              Form(
                key: _formKey,
                child: Column(
                  spacing: 20,
                  children: [
                    AppTextFormField(
                      label: 'Nom du verger',
                      placeholder: 'Verger du Moulin',
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, field: 'Le nom'),
                    ),
                    AppTextFormField(
                      label: 'Localisation',
                      placeholder: 'Lieu du verger',
                      controller: _place,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.required(v, field: 'La localisation'),
                    ),
                    AppTextFormField(
                      label: 'Description',
                      placeholder: 'Optionnelle',
                      controller: _description,
                      minLines: 2,
                      maxLines: 5,
                    ),
                  ],
                ),
              ),
              ImagePickerField(
                label: "Image d'illustration",
                imagePath: _illustrationPath,
                onPick: () => _pick((p) => _illustrationPath = p),
              ),
              ImagePickerField(
                label: 'Plan du verger',
                imagePath: _mapPath,
                onPick: () => _pick((p) => _mapPath = p),
              ),
            ],
    );
  }
}
