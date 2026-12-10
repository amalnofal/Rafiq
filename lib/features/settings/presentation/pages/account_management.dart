import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_info_cubit.dart';
import 'package:rafiq/features/settings/presentation/error_message.dart';
import 'package:rafiq/features/settings/presentation/sections/acc_manage_sections/danger_zone.dart';
import 'package:rafiq/features/settings/presentation/sections/acc_manage_sections/personal_info.dart';
import 'package:rafiq/features/settings/presentation/sections/acc_manage_sections/save_button.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class AccountManagement extends StatelessWidget {
  const AccountManagement({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AccountInfoCubit>()..load(),
      child: const _AccountManagementView(),
    );
  }
}

class _AccountManagementView extends StatefulWidget {
  const _AccountManagementView();

  @override
  State<_AccountManagementView> createState() => _AccountManagementViewState();
}

class _AccountManagementViewState extends State<_AccountManagementView> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void _fillFields(AccountInfoLoaded state) {
    firstNameController.text = state.info.firstName;
    lastNameController.text = state.info.lastName;
    emailController.text = state.info.email;
    phoneController.text = state.info.phone;
  }

  void _showSaveResult(BuildContext context, AccountInfoLoaded state) {
    if (state.saved) {
      showSnackBar(context, context.l10n.changes_saved);
    } else if (state.saveErrorKey != null &&
        state.saveErrorKey != 'connectionError') {
      // The network layer already shows a message for connection errors.
      showSnackBar(
        context,
        settingsErrorMessage(context, state.saveErrorKey),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RafiqScaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.account_management),
      ),
      body: MultiBlocListener(
        listeners: [
          // Fill the fields when the data first arrives (or after a retry).
          BlocListener<AccountInfoCubit, AccountInfoState>(
            listenWhen: (prev, curr) =>
                prev is! AccountInfoLoaded && curr is AccountInfoLoaded,
            listener: (_, state) => _fillFields(state as AccountInfoLoaded),
          ),
          BlocListener<AccountInfoCubit, AccountInfoState>(
            listenWhen: (_, curr) =>
                curr is AccountInfoLoaded &&
                (curr.saved || curr.saveErrorKey != null),
            listener: (context, state) =>
                _showSaveResult(context, state as AccountInfoLoaded),
          ),
        ],
        child: BlocBuilder<AccountInfoCubit, AccountInfoState>(
          builder: (context, state) => switch (state) {
            AccountInfoLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            AccountInfoError(:final errorKey) => _ErrorView(
              message: settingsErrorMessage(context, errorKey),
              onRetry: () => context.read<AccountInfoCubit>().load(),
            ),
            AccountInfoLoaded(:final isSaving) => Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      PersonalInfo(
                        firstNameController: firstNameController,
                        lastNameController: lastNameController,
                        emailController: emailController,
                        phoneController: phoneController,
                      ),
                      SaveButton(
                        firstNameController: firstNameController,
                        lastNameController: lastNameController,
                        emailController: emailController,
                        phoneController: phoneController,
                      ),
                      SizedBox(height: AppDimensions.paddingXL),
                      const DangerZone(),
                    ],
                  ),
                ),
                if (isSaving) const LoadingOverlay(),
              ],
            ),
          },
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: Text(context.l10n.retryBtn)),
          ],
        ),
      ),
    );
  }
}
