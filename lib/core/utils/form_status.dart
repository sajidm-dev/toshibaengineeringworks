enum FormStatus { idle, submitting, success, error }

class FormError {
  final String message;
  final Object? cause;

  FormError(this.message, [this.cause]);
}
