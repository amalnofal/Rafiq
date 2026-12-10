import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/settings/domain/entities/privacy_settings.dart';
import 'package:rafiq/features/settings/presentation/Widgets/setting_switch_tile.dart';
import 'package:rafiq/features/settings/presentation/cubit/privacy_settings_cubit.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class PrivacySection extends StatelessWidget {
  const PrivacySection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PrivacySettingsCubit, PrivacySettingsState>(
      listenWhen: (_, curr) =>
          curr is PrivacySettingsLoaded && curr.saveErrorKey != null,
      listener: (context, state) {
        final key = (state as PrivacySettingsLoaded).saveErrorKey;
        showSnackBar(
          context,
          key == 'connectionError'
              ? context.l10n.connectionError
              : context.l10n.unexpectedError,
          isError: true,
        );
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.privacy_settings,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            CustomContainer(
              padding: const EdgeInsets.all(0),
              child: switch (state) {
                PrivacySettingsLoading() => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                PrivacySettingsError(:final errorKey) => _ErrorView(
                  message: errorKey == 'connectionError'
                      ? context.l10n.connectionError
                      : context.l10n.unexpectedError,
                  onRetry: () => context.read<PrivacySettingsCubit>().load(),
                ),
                PrivacySettingsLoaded(:final settings) => _Switches(
                  settings: settings,
                ),
              },
            ),
          ],
        );
      },
    );
  }
}

class _Switches extends StatelessWidget {
  const _Switches({required this.settings});

  final PrivacySettings settings;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrivacySettingsCubit>();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        SettingSwitchTile(
          icon: "assets/icons/show.svg",
          title: l10n.displayPetsTitle,
          subtitle: l10n.displayPetsSubtitle,
          value: settings.publicPetView,
          onChanged: cubit.setPublicPetView,
        ),
        const Divider(),
        SettingSwitchTile(
          icon: "assets/icons/notifications.svg",
          title: l10n.allowMessagesTitle,
          subtitle: l10n.allowMessagesSubtitle,
          value: settings.receiveChatFromOtherUsers,
          onChanged: cubit.setReceiveChat,
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retryBtn)),
        ],
      ),
    );
  }
}
