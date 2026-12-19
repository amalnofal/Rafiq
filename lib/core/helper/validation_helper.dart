import 'package:material_ui/material_ui.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class ValidationHelper {
  // Email regex
  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
  );

  // Phone regex (international or local)
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{8,15}$');

  // 1. Generic required field
  static String? validateRequired(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    return null;
  }

  // 2. Name (required, 2 to 50 characters)
  static String? validateName(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    if (val.trim().length < 2) {
      return AppLocalizations.of(context)!.nameTooShort;
    }
    if (val.trim().length > 50) {
      return AppLocalizations.of(context)!.nameTooLong;
    }
    return null;
  }

  // 3. Email
  static String? validateEmail(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    if (!_emailRegex.hasMatch(val.trim())) {
      return AppLocalizations.of(context)!.invalidEmailAddress;
    }
    return null;
  }

  // 4. Phone number (optional or required)
  static String? validatePhone(
    String? val,
    BuildContext context, {
    bool isOptional = false,
  }) {
    // Optional and empty: fine
    if (isOptional && (val == null || val.trim().isEmpty)) {
      return null;
    }

    // Required and empty: error
    if (!isOptional && (val == null || val.trim().isEmpty)) {
      return AppLocalizations.of(context)!.fieldRequired;
    }

    // Check the format
    if (!_phoneRegex.hasMatch(val!.trim())) {
      return AppLocalizations.of(context)!.invalidPhoneNumber;
    }

    return null;
  }

  // 5. Password (the backend's strict rules)
  static String? validateStrongPassword(String? val, BuildContext context) {
    if (val == null || val.isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    // Length (8 to 100)
    if (val.length < 8) {
      return AppLocalizations.of(context)!.passwordRuleLength;
    }
    if (val.length > 100) {
      return AppLocalizations.of(context)!.passwordTooLong;
    }
    // Uppercase letter
    if (!val.contains(RegExp(r'[A-Z]'))) {
      return AppLocalizations.of(context)!.passwordRuleUpperCase;
    }
    // Lowercase letter
    if (!val.contains(RegExp(r'[a-z]'))) {
      return AppLocalizations.of(context)!.passwordRuleLowerCase;
    }
    // Digit
    if (!val.contains(RegExp(r'[0-9]'))) {
      return AppLocalizations.of(context)!.passwordRuleNumber;
    }
    if (!val.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return AppLocalizations.of(context)!.passwordRuleSymbol;
    }

    return null;
  }

  // 6. Password match
  static String? validateMatch(
    String? val,
    String originalPass,
    BuildContext context,
  ) {
    if (val == null || val.isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    if (val != originalPass) {
      return AppLocalizations.of(context)!.passwordsDoNotMatch;
    }
    return null;
  }

  static String? validateAge(DateTime? dateOfBirth, BuildContext context) {
    if (dateOfBirth == null) {
      return AppLocalizations.of(context)!.fieldRequired;
    }

    final DateTime today = DateTime.now();

    // Difference in years
    int age = today.year - dateOfBirth.year;

    // Birthday not reached yet this year: subtract one year
    if (today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
      age--;
    }

    if (age < 18) {
      return AppLocalizations.of(context)!.ageTooYoung;
    }

    return null;
  }

  // 3. Address (at least 4 characters)
  static String? validateAddress(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    if (val.trim().length < 4) {
      return AppLocalizations.of(context)!.addressTooShort;
    }
    return null;
  }

  // 4. Working hours (at least 3 characters, e.g. 9-5)
  static String? validateWorkingHours(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    if (val.trim().length < 3) {
      return AppLocalizations.of(context)!.hoursTooShort;
    }
    return null;
  }

  // 5. Description (at least 10 characters)
  static String? validateDescription(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return null;
    }

    if (val.trim().length < 10) {
      return AppLocalizations.of(context)!.descTooShort;
    }

    return null;
  }

  // 6. Specialty (at least 3 characters)
  static String? validateSpecialization(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    if (val.trim().length < 3) {
      return AppLocalizations.of(context)!.specializationTooShort;
    }
    return null;
  }

  // 7. Short texts (breed or color, at least 3 characters)
  static String? validatePetAttribute(String? val, BuildContext context) {
    if (val == null || val.trim().isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired;
    }
    if (val.trim().length < 3) {
      return AppLocalizations.of(context)!.textTooShort3;
    }
    return null;
  }
}
