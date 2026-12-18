import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/features/auth/domain/entities/account_type.dart';
import 'package:rafiq/features/auth/presentation/widgets/next_button.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class Step5AccountType extends StatefulWidget {
  final ValueChanged<AccountType> onTypeSelected;

  const Step5AccountType({super.key, required this.onTypeSelected});

  @override
  State<Step5AccountType> createState() => _Step5AccountTypeState();
}

class _Step5AccountTypeState extends State<Step5AccountType> {
  AccountType? _selectedType;

  bool _showError = false;

  void _onNextPressed() {
    final type = _selectedType;
    if (type == null) {
      setState(() {
        _showError = true;
      });
      return;
    }
    widget.onTypeSelected(type);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context)!.chooseAccountType,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(context)!.chooseAccountTypeSubtitle,
            style: Theme.of(context).textTheme.labelMedium,
          ),

          SizedBox(height: 24.h),

          // pet owner card
          _buildTypeCard(
            title: AppLocalizations.of(context)!.petOwnerTitle,
            subtitle: AppLocalizations.of(context)!.petOwnerSubtitle,
            svgPath: "assets/icons/pet_owner.svg",
            value: AccountType.petOwner,
          ),

          SizedBox(height: 16.h),

          // vet card
          _buildTypeCard(
            title: AppLocalizations.of(context)!.vetTitle,
            subtitle: AppLocalizations.of(context)!.vetSubtitle,
            svgPath: "assets/icons/vet.svg",
            value: AccountType.doctor,
          ),

          NextButton(onNext: _onNextPressed),
        ],
      ),
    );
  }

  Widget _buildTypeCard({
    required String title,
    required String subtitle,
    required String svgPath,
    required AccountType value,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isSelected = _selectedType == value;

    final borderColor = isSelected
        ? scheme.primary
        : _showError
        ? scheme.error
        : scheme.outline;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = value;
          _showError = false;
        });
      },
      borderRadius: BorderRadius.circular(16.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          border: Border.all(
            color: borderColor,
            width: 1.5.w,
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(AppDimensions.paddingM),
                child: SvgPicture.asset(svgPath),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(height: 6.h),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
