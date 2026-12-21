import '../constants/app_strings.dart';

class Validators {
  Validators._();

  static String? required(String? value) =>
      (value == null || value.trim().isEmpty) ? AppStrings.required : null;

  static String? email(String? value) {
    if (required(value) != null) return AppStrings.required;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim());
    return ok ? null : AppStrings.invalidEmail;
  }

  static String? password(String? value) {
    if (required(value) != null) return AppStrings.required;
    return value!.length < 6 ? AppStrings.passwordTooShort : null;
  }

  static String? name(String? value) {
    if (required(value) != null) return AppStrings.required;
    final length = value!.trim().length;
    return (length < 2 || length > 50) ? AppStrings.nameLength : null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return RegExp(r'^07[789]\d{7}$').hasMatch(value.trim())
        ? null
        : AppStrings.invalidPhone;
  }

  static String? intInRange(String? value, int min, int max) {
    if (required(value) != null) return AppStrings.required;
    final number = int.tryParse(value!.trim());
    if (number == null) return AppStrings.invalidNumber;
    if (number < min || number > max) return 'Between $min and $max';
    return null;
  }
}
