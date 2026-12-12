import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/features/clinics/data/models/clinic_list_parser.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_actions_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/my_clinics_cubit.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/pages/add_clinic_screen.dart';
import 'package:rafiq/features/profile/presentation/widgets/clinics/vet_clinic_card.dart';
import 'package:rafiq/features/profile/presentation/widgets/empty_state_card.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class ClinicsSection extends StatefulWidget {
  final bool isMe;
  final UserModel? user;

  const ClinicsSection({super.key, required this.isMe, this.user});

  @override
  State<ClinicsSection> createState() => _ClinicsSectionState();
}

class _ClinicsSectionState extends State<ClinicsSection> {
  int _visibleCount = 2;

  Future<void> _deleteClinic(int clinicId) async {
    final actions = context.read<ClinicActionsCubit>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: LoadingOverlay()),
    );

    final errorKey = await actions.delete(clinicId);
    if (!mounted) return;

    Navigator.pop(context);
    showSnackBar(
      context,
      errorKey == null
          ? AppLocalizations.of(context)!.deleteClinicSuccess
          : imageUploadErrorMessage(context, errorKey),
      isError: errorKey != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    // My own clinics come from MyClinicsCubit, other doctors' from their profile.
    final List<ClinicEntity> clinicsList = widget.isMe
        ? context.watch<MyClinicsCubit>().state.clinics
        : parseClinics(widget.user?.doctorDetails);

    String title = widget.isMe
        ? AppLocalizations.of(context)!.myClinicsTitle
        : AppLocalizations.of(context)!.clinics;

    if (clinicsList.isNotEmpty) {
      title += " (${clinicsList.length})";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: Theme.of(context).textTheme.bodyLarge),
            Spacer(),
            if (widget.isMe)
              CircleIconButton(
                "assets/icons/add.svg",
                size: 32.r,
                iconSize: 18.r,
                bgColor: Theme.of(context).colorScheme.primary,
                color: Colors.white,
                onTap: () async {
                  final saved = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddClinicScreen(),
                    ),
                  );

                  if (saved == true && context.mounted) {
                    showSnackBar(
                      context,
                      AppLocalizations.of(context)!.addClinicSuccess,
                    );
                  }
                },
              ),
          ],
        ),
        SizedBox(height: 12.h),

        clinicsList.isEmpty
            ? EmptyStateCard(
                message: AppLocalizations.of(context)!.noClinicsAdded,
              )
            : AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    ...clinicsList
                        .take(_visibleCount)
                        .map(
                          (clinic) => VetClinicCard(
                            clinic: clinic,
                            isMe: widget.isMe,
                            onEdit: () async {
                              final saved = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AddClinicScreen(clinicToEdit: clinic),
                                ),
                              );

                              if (saved == true && context.mounted) {
                                showSnackBar(
                                  context,
                                  AppLocalizations.of(context)!.changes_saved,
                                );
                              }
                            },
                            onDelete: () => _deleteClinic(clinic.id),
                          ),
                        ),
                    if (clinicsList.length > 2)
                      Padding(
                        padding: EdgeInsets.only(top: 12.h),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (_visibleCount >= clinicsList.length) {
                                _visibleCount = 2;
                              } else {
                                _visibleCount += 2;
                              }
                            });
                          },
                          child: Text(
                            _visibleCount >= clinicsList.length
                                ? AppLocalizations.of(context)!.showLessBtn
                                : AppLocalizations.of(context)!.showMoreBtn,
                            style: Theme.of(context).textTheme.titleMedium!
                                .copyWith(fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ],
    );
  }
}
