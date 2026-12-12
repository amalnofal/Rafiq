import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/validation_helper.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_input.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_actions_cubit.dart';
import 'package:rafiq/features/profile/presentation/widgets/clinics/clinic_schedule_section.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class AddClinicScreen extends StatefulWidget {
  final ClinicEntity? clinicToEdit;
  const AddClinicScreen({super.key, this.clinicToEdit});

  @override
  State<AddClinicScreen> createState() => _AddClinicScreenState();
}

class _AddClinicScreenState extends State<AddClinicScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _specializationController =
      TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  TimeOfDay? _openingTime;
  TimeOfDay? _closingTime;

  bool _is24Hours = false;

  final Map<String, bool> _days = {
    'Saturday': false,
    'Sunday': false,
    'Monday': false,
    'Tuesday': false,
    'Wednesday': false,
    'Thursday': false,
    'Friday': false,
  };

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.clinicToEdit != null) {
      _isLoading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchFullClinicData();
      });
    }
  }

  Future<void> _fetchFullClinicData() async {
    final fullClinic = await context.read<ClinicActionsCubit>().loadForEdit(
      widget.clinicToEdit!.id,
    );
    if (!mounted) return;

    if (fullClinic == null) {
      Navigator.pop(context);
      showSnackBar(context, context.l10n.unexpectedError, isError: true);
      return;
    }

    setState(() {
      _nameController.text = fullClinic.name;
      _specializationController.text = fullClinic.specialization;
      _descController.text = fullClinic.description ?? "";
      _addressController.text = fullClinic.address;
      _phoneController.text = fullClinic.phone;

      for (final day in _days.keys) {
        _days[day] = fullClinic.workingDays[day] ?? false;
      }

      _openingTime = _parseTime(fullClinic.openingTime);
      _closingTime = _parseTime(fullClinic.closingTime);

      // An edited clinic that is open all day turns the 24 hours switch on.
      _is24Hours =
          _openingTime?.hour == 0 &&
          _openingTime?.minute == 0 &&
          _closingTime?.hour == 23 &&
          _closingTime?.minute == 59;

      _isLoading = false;
    });
  }

  /// Reads "HH:mm" (or "HH:mm:ss"). Returns null when it is empty or bad.
  TimeOfDay? _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specializationController.dispose();
    _descController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.clinicToEdit != null;

    return RafiqScaffold(
      appBar: AppBar(
        title: Text(isEdit ? l10n.editClinicTitle : l10n.addNewClinicTitle),
      ),
      padding: EdgeInsets.all(AppDimensions.paddingXL),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                clipBehavior: Clip.none,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      prefixIcon: "assets/icons/clinics.svg",
                      labelText: l10n.clinicNameLabel,
                      controller: _nameController,
                      validator: (val) =>
                          ValidationHelper.validateName(val, context),
                    ),
                    SizedBox(height: 12.h),

                    CustomTextField(
                      prefixIcon: "assets/icons/work.svg",
                      labelText: l10n.specializationLabel,
                      controller: _specializationController,
                      validator: (val) =>
                          ValidationHelper.validateSpecialization(val, context),
                    ),
                    SizedBox(height: 12.h),

                    CustomTextField(
                      prefixIcon: "assets/icons/location.svg",
                      labelText: l10n.clinicAddressLabel,
                      controller: _addressController,
                      validator: (val) =>
                          ValidationHelper.validateAddress(val, context),
                    ),
                    SizedBox(height: 12.h),

                    CustomTextField(
                      prefixIcon: "assets/icons/phone.svg",
                      labelText: l10n.phone_number,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (val) =>
                          ValidationHelper.validatePhone(val, context),
                    ),
                    SizedBox(height: 20.h),

                    ClinicScheduleSection(
                      selectedDays: _days,
                      openingTime: _openingTime,
                      closingTime: _closingTime,
                      is24Hours: _is24Hours,
                      onDayToggled: (key, isSelected) {
                        setState(() => _days[key] = isSelected);
                      },
                      onOpeningTimeChanged: (newTime) {
                        setState(() => _openingTime = newTime);
                      },
                      onClosingTimeChanged: (newTime) {
                        setState(() => _closingTime = newTime);
                      },
                      on24HoursToggled: (val) {
                        setState(() {
                          _is24Hours = val;
                          if (_is24Hours) {
                            _openingTime = const TimeOfDay(hour: 0, minute: 0);
                            _closingTime = const TimeOfDay(
                              hour: 23,
                              minute: 59,
                            );
                          }
                        });
                      },
                    ),
                    SizedBox(height: 20.h),

                    CustomTextField(
                      hintText: context.l10n.clinicDescriptionHint,
                      controller: _descController,
                      maxLines: 4,
                      validator: (val) =>
                          ValidationHelper.validateDescription(val, context),
                    ),
                    SizedBox(height: 20.h),

                    CustomButton(
                      title: isEdit
                          ? context.l10n.save_changes
                          : context.l10n.addClinicBtn,
                      onPressed: _submitForm,
                    ),
                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _submitForm() async {
    if (!_days.values.contains(true)) {
      showSnackBar(context, context.l10n.selectAtLeastOneDay, isError: true);
      return;
    }

    if (_openingTime == null || _closingTime == null) {
      showSnackBar(context, context.l10n.selectTimeError, isError: true);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final desc = _descController.text.trim();
    final input = ClinicInput(
      name: _nameController.text.trim(),
      specialization: _specializationController.text.trim(),
      description: desc.isEmpty ? null : desc,
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      openingTime: _formatTime(_openingTime!),
      closingTime: _formatTime(_closingTime!),
      workingDays: Map.of(_days),
    );

    setState(() => _isLoading = true);
    final errorKey = await context.read<ClinicActionsCubit>().save(
      input,
      clinicId: widget.clinicToEdit?.id,
    );
    if (!mounted) return;

    if (errorKey == null) {
      Navigator.pop(context, true);
    } else {
      setState(() => _isLoading = false);
      showSnackBar(
        context,
        imageUploadErrorMessage(context, errorKey),
        isError: true,
      );
    }
  }

  String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}
