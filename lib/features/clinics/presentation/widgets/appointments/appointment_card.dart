import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/presentation/cubit/appointments_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/action_buttons.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_info_box.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_party_card.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_ui.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/date_time_card.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/edit_appointment.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/private_appointment_header.dart';
import 'package:rafiq/features/clinics/presentation/widgets/clinic_appointment_header.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/constants/status_palette.dart';

class AppointmentCard extends StatefulWidget {
  final AppointmentEntity appointment;

  const AppointmentCard({super.key, required this.appointment});

  @override
  State<AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<AppointmentCard> {
  String? _errorMessage;

  void _onDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomInfoDialog(
        title: context.l10n.deleteAppointmentTitle,
        description: context.l10n.deleteConfirmationMessage,
        confirmBtnText: context.l10n.deleteAction,
        onConfirm: () => Navigator.pop(context, true),
      ),
    );

    if (confirm != true || !mounted) return;

    await _run((c) => c.delete(widget.appointment.id));
  }

  /// Runs a cubit action behind a loading dialog and shows its error, if any.
  Future<void> _run(Future<String?> Function(AppointmentsCubit) action) async {
    final cubit = context.read<AppointmentsCubit>();
    final navigator = Navigator.of(context, rootNavigator: true);
    setState(() => _errorMessage = null);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final errorKey = await action(cubit);

    // The card can be gone already (a deleted appointment leaves the list).
    navigator.pop();
    if (!mounted) return;

    if (errorKey != null) {
      setState(() => _errorMessage = errorMessage(context, errorKey));
    }
  }

  void _onEdit() => showEditAppointment(context, widget.appointment);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    final myPets = context.watch<PetsCubit>().state.pets;
    final bool isDoctor =
        context.watch<ProfileCubit>().user?.role == UserType.vet;

    // Is the booked pet one of the current user's pets?
    final bool isMyPet = myPets.any(
      (p) => p.id.toString() == widget.appointment.petId.toString(),
    );

    // Act as a doctor (accept/reject) only if you are a doctor and the pet is not yours
    final bool actingAsDoctor = isDoctor && !isMyPet;

    final bool isDoctorClinicBlock = isDoctor && !widget.appointment.hasPet;

    final bool isVisuallyPrivate =
        widget.appointment.isPrivate || isDoctorClinicBlock;

    final AppointmentStatus status = widget.appointment.status;
    final bool isPending = status.isPending;

    return CustomContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          isVisuallyPrivate
              ? PrivateAppointmentHeader(
                  status: status,
                  statusText: widget.appointment.statusText(context),
                  statusColor: widget.appointment.statusColor,
                  onEdit: _onEdit,
                  onDelete: _onDelete,
                )
              : ClinicAppointmentHeader(
                  clinicName:
                      widget.appointment.clinicName ??
                      context.l10n.clinicNameFallback,
                  clinicAddress:
                      widget.appointment.clinicAddress ??
                      context.l10n.addressNotAvailable,
                  status: status,
                  statusText: widget.appointment.statusText(context),
                  statusColor: widget.appointment.statusColor,
                  statusBgColor: widget.appointment.statusColor.withValues(alpha: 0.09),
                  onEdit: null,
                  onDelete: null,
                ),

          Divider(
            height: 32.h,
            thickness: 1,
            color: isDarkMode ? AppColors.kNeutral800 : AppColors.kNeutral200,
          ),

          // Clinic (doctor's own block) or pet, with the owner for a doctor
          AppointmentPartyCard(
            appointment: widget.appointment,
            isClinicBlock: isDoctorClinicBlock,
            showOwner: actingAsDoctor && !isVisuallyPrivate,
          ),

          SizedBox(height: 12.h),

          // Date and time card
          DateTimeCard(appointment: widget.appointment),
          SizedBox(height: 6.h),

          // Visit reason and notes
          AppointmentInfoBox(
            label: context.l10n.visitReasonLabel,
            value: widget.appointment.visitReason,
            backgroundColor: InfoTone.cardBackground(isDarkMode),
            labelColor: AppColors.kInfoLabel,
          ),

          if (widget.appointment.notes != null &&
              widget.appointment.notes!.isNotEmpty)
            AppointmentInfoBox(
              label: context.l10n.additionalNotesLabel,
              value: widget.appointment.notes!,
              backgroundColor: isDarkMode
                  ? AppColors.kDarkNoteTint
                  : AppColors.kNoteTint,
              labelColor: AppColors.kNoteLabel,
            ),

          if (_errorMessage != null)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h, right: 8.w),
              child: Text(
                _errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          SizedBox(height: 8.h),

          // Action buttons
          if (!status.isFinished) ...[
            if (isVisuallyPrivate) ...[
              // 1. Private appointment: always shows the "Complete" button
              AppointmentActionButtons(
                primaryText: context.l10n.markAsCompleted,
                onPrimaryPressed: () => _run((c) => c.complete(widget.appointment.id)),
              ),
            ] else ...[
              // 2. Clinic appointments
              if (isPending) ...[
                if (actingAsDoctor) ...[
                  AppointmentActionButtons(
                    primaryText: context.l10n.accept,
                    onPrimaryPressed: () => _run((c) => c.approve(widget.appointment.id)),
                    showSecondary: true,
                    secondaryText: context.l10n.decline,
                    onSecondaryPressed: () => _run((c) => c.reject(widget.appointment.id)),
                  ),
                ] else ...[
                  // b. Pending appointment seen by the owner: edit / cancel
                  AppointmentActionButtons(
                    primaryText: context.l10n.editAction,
                    onPrimaryPressed: _onEdit,
                    showSecondary: true,
                    secondaryText: context.l10n.cancel,
                    onSecondaryPressed: _onDelete,
                  ),
                ],
              ] else if (status == AppointmentStatus.confirmed) ...[
                // c. Confirmed appointment (doctor or owner): complete / cancel
                AppointmentActionButtons(
                  primaryText: context.l10n.markAsCompleted,
                  onPrimaryPressed: () => _run((c) => c.complete(widget.appointment.id)),
                  showSecondary: true,
                  secondaryText: context.l10n.cancel,
                  onSecondaryPressed: _onDelete,
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
