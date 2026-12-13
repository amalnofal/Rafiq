import 'package:material_ui/material_ui.dart';
import 'package:rafiq/features/clinics/presentation/cubit/available_slots_cubit.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/features/clinics/presentation/cubit/my_clinics_cubit.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_input.dart';
import 'package:rafiq/features/clinics/presentation/cubit/appointments_cubit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/validation_helper.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_form.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/dialog_header.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/pet_selector_widget.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookClinicAppointmentDialog extends StatefulWidget {
  final ClinicEntity clinic;
  final AppointmentEntity? appointment;

  const BookClinicAppointmentDialog({
    super.key,
    required this.clinic,
    this.appointment,
  });

  @override
  State<BookClinicAppointmentDialog> createState() =>
      _BookClinicAppointmentDialogState();
}

class _BookClinicAppointmentDialogState
    extends State<BookClinicAppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  AppointmentInput? _input;
  bool _isLoading = false;

  String? _selectedPetId;
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.appointment != null) {
      _selectedPetId = widget.appointment!.petId.toString();
      _phoneController.text = widget.appointment!.phoneNumber ?? "";
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final petId = int.tryParse(_selectedPetId ?? '');
    final formInput = _input;
    if (petId == null || formInput == null) {
      showSnackBar(context, context.l10n.selectPetLabel, isError: true);
      return;
    }

    final input = formInput.copyWith(
      petId: petId,
      clinicId: widget.clinic.id,
      phoneNumber: _phoneController.text.trim(),
    );
    final cubit = context.read<AppointmentsCubit>();
    if (cubit.hasConflict(
      input,
      ignoreAppointmentId: widget.appointment?.id,
    )) {
      showSnackBar(
        context,
        context.l10n.appointmentConflictError,
        isError: true,
      );
      return;
    }

    final isOwnClinic = context.read<MyClinicsCubit>().state.clinics.any(
      (c) => c.id == widget.clinic.id,
    );

    setState(() => _isLoading = true);
    final errorKey = await (widget.appointment == null
        ? cubit.bookClinic(input, isOwnClinic: isOwnClinic)
        : cubit.update(widget.appointment!.id, input));
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (errorKey != null) {
      showSnackBar(
        context,
        imageUploadErrorMessage(context, errorKey),
        isError: true,
      );
      return;
    }

    Navigator.pop(context);
    showSnackBar(
      context,
      widget.appointment == null
          ? context.l10n.appointmentBookingSuccess
          : context.l10n.appointmentUpdatedSuccess,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AvailableSlotsCubit>(),
      child: _buildDialog(context),
    );
  }

  Widget _buildDialog(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialogHeader(
              title: widget.appointment == null
                  ? context.l10n.bookAppointment
                  : context.l10n.editAppointment,
              subtitle: widget.clinic.name,
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppointmentForm(
                      formKey: _formKey,
                      appointment: widget.appointment,
                      clinicId: widget.clinic.id,

                      selectorWidget: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.selectPetLabel,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          SizedBox(height: 8.h),
                          Builder(
                            builder: (context) {
                              final pets = context.watch<PetsCubit>().state.pets;

                              // Handle the case of no pets
                              if (pets.isEmpty) {
                                return SizedBox(
                                  height: 90.h,
                                  child: Center(
                                    child: Text(context.l10n.noPetsFoundTitle),
                                  ),
                                );
                              }

                              return PetSelectorWidget(
                                pets: pets,
                                selectedPetId: _selectedPetId,
                                onPetSelected: (id) =>
                                    setState(() => _selectedPetId = id),
                              );
                            },
                          ),
                        ],
                      ),

                      onDataReady: (input) => _input = input,
                      middleContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 12.h),
                          Text(
                            context.l10n.phone_number,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          CustomTextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            prefixIcon: "assets/icons/phone.svg",
                            validator: (v) =>
                                ValidationHelper.validatePhone(v, context),
                          ),
                        ],
                      ),
                      isClinicBooking: true,
                    ),

                    SizedBox(height: 16.h),

                    // Save / confirm button
                    CustomButton(
                      title: widget.appointment == null
                          ? context.l10n.confirmBooking
                          : context.l10n.save,
                      elevation: 0,
                      fontWeight: FontWeight.w500,
                      onPressed: _isLoading ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
