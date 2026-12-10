import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/validation_helper.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/features/settings/domain/entities/account_info.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_info_cubit.dart';

class SaveButton extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;

  const SaveButton({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.emailController,
    required this.phoneController,
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      title: context.l10n.save_changes,
      fontWeight: FontWeight.w500,
      onPressed: () {
        final fNameError = ValidationHelper.validateName(
          firstNameController.text,
          context,
        );
        final lNameError = ValidationHelper.validateName(
          lastNameController.text,
          context,
        );
        final emailError = ValidationHelper.validateEmail(
          emailController.text,
          context,
        );

        final phoneText = phoneController.text.trim();
        final phoneError = phoneText.isEmpty
            ? null
            : ValidationHelper.validatePhone(
                phoneText,
                context,
                isOptional: true,
              );

        if (fNameError != null ||
            lNameError != null ||
            emailError != null ||
            phoneError != null) {
          showSnackBar(
            context,
            fNameError ??
                lNameError ??
                emailError ??
                phoneError ??
                context.l10n.unexpectedError,
            isError: true,
          );
          return;
        }

        context.read<AccountInfoCubit>().save(
          AccountInfo(
            firstName: firstNameController.text.trim(),
            lastName: lastNameController.text.trim(),
            email: emailController.text.trim(),
            phone: phoneText,
          ),
        );
      },
    );
  }
}
