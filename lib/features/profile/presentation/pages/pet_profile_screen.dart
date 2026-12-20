import 'dart:io';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_actions_cubit.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_profile_cubit.dart';
import 'package:rafiq/core/widgets/back_button.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/pets/presentation/widgets/latest_medical_record_card.dart';
import 'package:rafiq/features/pets/presentation/widgets/upcoming_appointment_card.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_details_card.dart';

class PetProfileScreen extends StatefulWidget {
  final PetEntity pet;
  final bool isMe;

  const PetProfileScreen({super.key, required this.pet, this.isMe = true});

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  File? _localPetImage;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() => context.read<PetProfileCubit>().load(widget.pet.id);

  /// Shows the picked photo at once, uploads it, then reloads the profile.
  Future<void> _changePhoto(File file) async {
    setState(() {
      _localPetImage = file;
      _isUploadingImage = true;
    });

    try {
      final errorKey = await context.read<PetActionsCubit>().changePhoto(
        widget.pet.id,
        file,
      );
      if (!mounted) return;

      if (errorKey != null) {
        setState(() => _localPetImage = null);
        showSnackBar(context, errorMessage(context, errorKey), isError: true);
        return;
      }

      await _load();
      if (!mounted) return;
      showSnackBar(context, context.l10n.imageUpdated, isError: false);
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<PetProfileCubit>().state;
    final profile = profileState.profile;

    final isInitialLoading = profileState.isLoading && profile == null;
    final PetEntity displayPet = profile?.pet ?? widget.pet;

    return RafiqScaffold(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingS,
        vertical: AppDimensions.paddingS,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingM,
                  ),
                  child: const BackButtonWidget(),
                ),
                SizedBox(height: 12.h),

                if (isInitialLoading)
                  Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  )
                // The data view (no separate error screen).
                else
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _load,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PetDetailsCard(
                              pet: displayPet,
                              photoPath: _localPetImage?.path,
                              canChangePhoto: widget.isMe,
                              onPhotoPicked: _changePhoto,
                            ),
                            SizedBox(height: 8.h),
                            LatestMedicalRecordCard(
                              records: profile?.medicalRecords ?? const [],
                              showOnlyLatest: false,
                            ),
                            UpcomingAppointmentCard(
                              appointments:
                                  profile?.upcomingAppointments ?? const [],
                              showOnlyNext: false,
                            ),
                            SizedBox(height: 40.h),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_isUploadingImage) const LoadingOverlay(),
        ],
      ),
    );
  }
}
