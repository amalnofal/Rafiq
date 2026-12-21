import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/settings/presentation/widgets/setting_choice_tile.dart';
import 'package:rafiq/features/settings/presentation/widgets/setting_switch_tile.dart';
import 'package:rafiq/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rafiq/features/settings/presentation/pages/change_language.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class GeneralSection extends StatelessWidget {
  const GeneralSection({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.general,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          CustomContainer(
            padding: EdgeInsets.all(0),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SettingChoiceTile(
                  icon: 'assets/icons/language.svg',
                  title: AppLocalizations.of(context)!.language,
                  subtitle: AppLocalizations.of(context)!.lan,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChangeLanguage(),
                      ),
                    );
                  },
                ),
                Divider(),
                SettingSwitchTile(
                  icon: "assets/icons/theme.svg",
                  title: AppLocalizations.of(context)!.dark_mode,
                  value: settings.state.isDarkMode,
                  onChanged: (_) => settings.toggleTheme(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
