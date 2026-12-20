import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/field_label.dart';
import 'package:rafiq/features/auth/presentation/widgets/custom_date_picker.dart';

/// The pet's date of birth: a label and a date field. The date must be
/// before today. When [readOnly] the date cannot be changed.
class PetBirthDateField extends StatelessWidget {
  const PetBirthDateField({
    super.key,
    required this.controller,
    required this.selectedDate,
    required this.onDateSelected,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final bool readOnly;

  String? _validate(BuildContext context, String? text) {
    if (text == null || text.isEmpty) return context.l10n.fieldRequired;

    final picked = selectedDate;
    if (picked != null) {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final day = DateTime(picked.year, picked.month, picked.day);
      if (day.isAfter(yesterday)) return context.l10n.invalidDate;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(context.l10n.dateOfBirthLabel),
        IgnorePointer(
          ignoring: readOnly,
          child: CustomDatePickerField(
            controller: controller,
            hintText: context.l10n.dobHint,
            initialDate: selectedDate,
            readOnly: readOnly,
            onDateSelected: onDateSelected,
            firstDate: DateTime(1995),
            lastDate: DateTime.now().subtract(const Duration(days: 1)),
            validator: (text) => _validate(context, text),
          ),
        ),
      ],
    );
  }
}
