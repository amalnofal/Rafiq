import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/settings/presentation/Widgets/confirm_delete_dialog.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_action_state.dart';
import 'package:rafiq/features/settings/presentation/cubit/delete_account_cubit.dart';
import 'package:rafiq/features/settings/presentation/error_message.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class DeleteAccButton extends StatelessWidget {
  const DeleteAccButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DeleteAccountCubit>(),
      child: BlocListener<DeleteAccountCubit, AccountActionState>(
        listener: _onStateChanged,
        child: const _DeleteAccTile(),
      ),
    );
  }

  void _onStateChanged(BuildContext context, AccountActionState state) {
    switch (state) {
      case ActionInProgress():
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );
      case ActionSuccess():
        // Removes the loading and confirm dialogs as well.
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
      case ActionFailed(:final errorKey):
        Navigator.pop(context); // closes the loading dialog
        // The network layer already shows a message for connection errors.
        if (errorKey != 'connectionError') {
          showSnackBar(
            context,
            settingsErrorMessage(context, errorKey),
            isError: true,
          );
        }
      case ActionIdle():
        break;
    }
  }
}

class _DeleteAccTile extends StatelessWidget {
  const _DeleteAccTile();

  @override
  Widget build(BuildContext context) {
    final Color alertcolor = AppColors.kStatusError;
    final cubit = context.read<DeleteAccountCubit>();
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.radius),
      child: CustomContainer(
        padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingXS),
        borderColor: alertcolor.withAlpha(50),
        child: ListTile(
          leading: CircleIconButton(
            "assets/icons/trash.svg",
            color: alertcolor,
            bgColor: alertcolor.withValues(alpha: 0.1),
          ),
          title: Text(
            AppLocalizations.of(context)!.delete_account,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.kContentWarning),
          ),
          subtitle: Text(
            AppLocalizations.of(context)!.warning_delete_account,
            style: TextStyle(color: alertcolor),
          ),
        ),
      ),
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => DeleteAccountDialog(onConfirm: cubit.delete),
        );
      },
    );
  }
}
