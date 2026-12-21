import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/settings/domain/entities/privacy_settings.dart';
import 'package:rafiq/features/settings/presentation/widgets/setting_switch_tile.dart';
import 'package:rafiq/features/settings/presentation/cubit/privacy_settings_cubit.dart';
import 'package:rafiq/l10n/app_localizations.dart';

/// The privacy switches. The page handles loading and errors.
class PrivacySection extends StatelessWidget {
  const PrivacySection({super.key, required this.settings});

  final PrivacySettings settings;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrivacySettingsCubit>();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.privacy_settings,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        CustomContainer(
          padding: const EdgeInsets.all(0),
            clipBehavior: Clip.antiAlias,
          child: Column(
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
          ),
        ),
      ],
    );
  }
}
