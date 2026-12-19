import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/l10n_extension.dart'; 
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/dialog_header.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_links_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/pet_selector_widget.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class LinkCollarDialog extends StatefulWidget {
  const LinkCollarDialog({super.key});

  @override
  State<LinkCollarDialog> createState() => _LinkCollarDialogState();
}

class _LinkCollarDialogState extends State<LinkCollarDialog> {
  final TextEditingController _idController = TextEditingController();

  String? _selectedPetId;

  // Demo check: the API has no pairing endpoint, so linking is local only
  // and only this serial number is accepted.
  static const _demoCollarId = 'RC-100';

  String? _errorMessage;

  void _onLinkTapped() {
    if (_idController.text.trim() != _demoCollarId) {
      setState(() => _errorMessage = context.l10n.invalidCollarIdError);
      return;
    }
    if (_selectedPetId == null) {
      setState(() => _errorMessage = context.l10n.selectPetFirstError);
      return;
    }

    final petsList = context.read<PetsCubit>().state.pets;
    final selectedPet = petsList.firstWhere((pet) => pet.id == _selectedPetId);

    context.read<CollarLinksCubit>().link(
      petId: selectedPet.id,
      collarId: _demoCollarId,
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final petsList = context.watch<PetsCubit>().state.pets;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DialogHeader(title: context.l10n.linkSmartCollarTitle),

          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.collarSerialNumberLabel, 
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8.h),

                CustomTextField(
                  controller: _idController,
                  hintText: context.l10n.enterCollarNumberHint,
                  prefixIcon: "assets/icons/qr_scan.svg",
                  textCapitalization: TextCapitalization.characters,
                ),

                SizedBox(height: 24.h),

                Text(
                  context.l10n.selectPetLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 12.h),

                if (petsList.isEmpty)
                  Text(
                    context.l10n.noPetsFoundTitle,
                    style: Theme.of(context).textTheme.labelMedium,
                  )
                else
                  PetSelectorWidget(
                    pets: petsList,
                    selectedPetId: _selectedPetId,
                    onPetSelected: (id) {
                      setState(() {
                        _selectedPetId = id;
                        _errorMessage = null;
                      });
                    },
                  ),

                SizedBox(height: 16.h),

                if (_errorMessage != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: AppColors.kStatusError, fontSize: 12.sp),
                    ),
                  ),

                CustomButton(
                  title: context.l10n.linkCollarBtn,
                  onPressed: _onLinkTapped,
                  elevation: 0,
                  radius: 12.r,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}