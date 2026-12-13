import 'package:material_ui/material_ui.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_input.dart';
import 'package:rafiq/features/clinics/presentation/cubit/appointments_cubit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_form.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/dialog_header.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/pet_selector_widget.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddPetAppointmentDialog extends StatefulWidget {
  final AppointmentEntity? appointment;
  const AddPetAppointmentDialog({super.key, this.appointment});

  @override
  State<AddPetAppointmentDialog> createState() =>
      _AddPetAppointmentDialogState();
}

class _AddPetAppointmentDialogState extends State<AddPetAppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  AppointmentInput? _input;
  bool _isLoading = false;

  String? _selectedPetId;

  @override
  void initState() {
    super.initState();
    if (widget.appointment != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final pets = context.read<PetsCubit>().state.pets;
        if (pets.isNotEmpty) {
          final pet = pets.firstWhere(
            (p) => p.name == widget.appointment!.petName,
            orElse: () => pets.first,
          );
          setState(() {
            _selectedPetId = pet.id;
          });
        }
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final petId = int.tryParse(_selectedPetId ?? '');
    final formInput = _input;
    if (petId == null || formInput == null) {
      showSnackBar(context, context.l10n.selectPetLabel, isError: true);
      return;
    }

    final input = formInput.copyWith(petId: petId);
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

    setState(() => _isLoading = true);
    final errorKey = await (widget.appointment == null
        ? cubit.addPrivate(input)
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
          ? context.l10n.appointmentAddedSuccess
          : context.l10n.appointmentUpdatedSuccess,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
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
                  ? context.l10n.addPrivateAppointment
                  : context.l10n.editAppointment,
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    AppointmentForm(
                      isClinicBooking: false,
                      formKey: _formKey,
                      appointment: widget.appointment,
                      selectorWidget: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.selectPetLabel,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          SizedBox(height: 4.h),
                          PetSelectorWidget(
                            pets: context.watch<PetsCubit>().state.pets,
                            selectedPetId: _selectedPetId,
                            onPetSelected: (id) {
                              setState(() => _selectedPetId = id);
                            },
                          ),
                        ],
                      ),
                      onDataReady: (input) => _input = input,
                    ),
                    SizedBox(height: 16.h),
                    // Save button
                    CustomButton(
                      title: context.l10n.save,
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
