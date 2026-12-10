import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/settings/presentation/cubit/privacy_settings_cubit.dart';
import 'package:rafiq/features/settings/presentation/error_message.dart';
import 'package:rafiq/features/settings/presentation/sections/security_sections/password_section.dart';
import 'package:rafiq/features/settings/presentation/sections/security_sections/privacy_section.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class PrivacySecurity extends StatelessWidget {
  const PrivacySecurity({super.key});

  @override
  Widget build(BuildContext context) {
    return RafiqScaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.privacy_security),
      ),
      body: BlocConsumer<PrivacySettingsCubit, PrivacySettingsState>(
        // A failed save restores the old value and shows a snackbar.
        listenWhen: (_, curr) =>
            curr is PrivacySettingsLoaded && curr.saveErrorKey != null,
        listener: (context, state) {
          final key = (state as PrivacySettingsLoaded).saveErrorKey;
          showSnackBar(context, settingsErrorMessage(context, key), isError: true);
        },
        builder: (context, state) => switch (state) {
          PrivacySettingsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          PrivacySettingsError(:final errorKey) => _ErrorView(
            message: settingsErrorMessage(context, errorKey),
            onRetry: () => context.read<PrivacySettingsCubit>().load(),
          ),
          PrivacySettingsLoaded(:final settings) => SingleChildScrollView(
            clipBehavior: Clip.none,
            child: Column(
              children: [
                const PasswordSection(),
                PrivacySection(settings: settings),
                SizedBox(height: 8.h),
                Card(
                  color: Theme.of(context).colorScheme.secondary,
                  elevation: 1,
                  child: Padding(
                    padding: EdgeInsets.all(AppDimensions.padding),
                    child: Text(
                      AppLocalizations.of(context)!.privacyNote,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        },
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
