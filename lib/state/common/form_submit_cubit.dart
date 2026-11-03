import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verger/data/exceptions.dart';

enum FormStatus { idle, submitting, success, failure }

class FormSubmitState {
  final FormStatus status;
  final String? error;

  const FormSubmitState(this.status, [this.error]);
}

/// Tracks the submission of a creation form.
class FormSubmitCubit extends Cubit<FormSubmitState> {
  FormSubmitCubit() : super(const FormSubmitState(FormStatus.idle));

  Future<void> submit(Future<void> Function() action) async {
    if (state.status == FormStatus.submitting) return;
    emit(const FormSubmitState(FormStatus.submitting));
    try {
      await action();
      emit(const FormSubmitState(FormStatus.success));
    } on AppException catch (e) {
      emit(FormSubmitState(FormStatus.failure, e.message));
    } catch (_) {
      emit(
        const FormSubmitState(
          FormStatus.failure,
          "Une erreur est survenue lors de l'enregistrement",
        ),
      );
    }
  }
}
