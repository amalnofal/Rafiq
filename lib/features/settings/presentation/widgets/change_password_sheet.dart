import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/validation_helper.dart';
import 'package:rafiq/core/widgets/cancel_button.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/features/auth/presentation/widgets/password_field.dart';
import 'package:rafiq/core/widgets/password_rules.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_action_state.dart';
import 'package:rafiq/features/settings/presentation/cubit/change_password_cubit.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key});

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<ChangePasswordCubit>().submit(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
        confirmPassword: _confirmController.text,
      );
    }
  }

  void _onStateChanged(BuildContext context, AccountActionState state) {
    if (state is ActionSuccess) {
      Navigator.pop(context);
      showSnackBar(context, context.l10n.passwordChangedSuccessfully);
    } else if (state is ActionFailed) {
      // The network layer already shows a message for connection errors.
      if (state.errorKey == 'connectionError') return;
      showSnackBar(
        context,
        errorMessage(context, state.errorKey),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return BlocConsumer<ChangePasswordCubit, AccountActionState>(
      listener: _onStateChanged,
      builder: (context, state) => _buildSheet(
        context,
        bottomPadding,
        isLoading: state is ActionInProgress,
      ),
    );
  }

  Widget _buildSheet(
    BuildContext context,
    double bottomPadding, {
    required bool isLoading,
  }) {
    return Container(
      padding: EdgeInsets.only(
        top: 24.h,
        left: 24.w,
        right: 24.w,
        bottom: bottomPadding + 24.h,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXL),
        ),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. Header ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.changePassword,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: AppColors.kNeutral500,
                      size: AppDimensions.iconM,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.paddingM),

              // --- 2. Fields ---

              PasswordField(
                controller: _currentController,
                labelText: context.l10n.currentPassword,
                textInputAction: TextInputAction.next,
              ),

              PasswordField(
                controller: _newController,
                labelText: context.l10n.newPassword,
                textInputAction: TextInputAction.next,
                validator: (val) =>
                    ValidationHelper.validateStrongPassword(val, context),
              ),

              PasswordField(
                controller: _confirmController,
                labelText: context.l10n.confirmPassword,
                textInputAction: TextInputAction.done,
                validator: (val) => ValidationHelper.validateMatch(
                  val,
                  _newController.text,
                  context,
                ),
              ),
              SizedBox(height: AppDimensions.paddingM),
              const PasswordRules(),

              // --- Buttons ---
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppDimensions.padding),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              title: context.l10n.save,
                              fontWeight: FontWeight.w500,
                              height: AppDimensions.buttonHeightS,
                              elevation: 0,
                              onPressed: _submit,
                            ),
                          ),
                          SizedBox(width: AppDimensions.paddingM),
                          Expanded(child: CancelButton()),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
