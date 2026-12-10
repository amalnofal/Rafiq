import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/features/settings/presentation/Widgets/account_info_row.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class VersionSection extends StatelessWidget {
  const VersionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: AppDimensions.paddingS),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingL,
          vertical: AppDimensions.paddingM,
        ),
        child: Column(
          children: [
            AccountInfoRow(
              padding: AppDimensions.paddingS,
              label: AppLocalizations.of(context)!.version,
              value: "1.0.0",
            ),
          ],
        ),
      ),
    );
  }
}
