import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/core/widgets/custom_time_picker.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_input.dart';
import 'package:rafiq/features/clinics/presentation/cubit/available_slots_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_form_fields.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_time_slots.dart';

class AppointmentForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;

  /// Called on every change with what the user filled so far. The caller adds
  /// the ids (pet, clinic) and the phone.
  final void Function(AppointmentInput input) onDataReady;
  final AppointmentEntity? appointment;
  final bool isClinicBooking;

  final Widget selectorWidget;
  final Widget? middleContent;

  /// Needed when [isClinicBooking]: the clinic whose free times are shown.
  final int? clinicId;

  const AppointmentForm({
    super.key,
    required this.formKey,
    required this.onDataReady,
    required this.selectorWidget,
    this.clinicId,
    this.appointment,
    this.middleContent,
    required this.isClinicBooking,
  });

  @override
  State<AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends State<AppointmentForm> {
  final _reasonController = TextEditingController();
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();

  late DateTime _selectedDate;
  String _apiDate = "";

  @override
  void initState() {
    super.initState();

    final saved = widget.appointment;
    if (saved != null) {
      _reasonController.text = saved.visitReason;
      _timeController.text = saved.time;
      _notesController.text = saved.notes ?? "";
    }

    final savedDate = saved == null ? null : DateTime.tryParse(saved.date);
    _selectedDate = savedDate ?? DateTime.now();
    _apiDate = savedDate != null ? saved!.date : _apiDateOf(_selectedDate);

    if (widget.isClinicBooking && widget.clinicId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<AvailableSlotsCubit>().load(
          widget.clinicId!,
          _selectedDate,
          keepTime: widget.appointment?.time,
        );
      });
    }

    collectData();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// "yyyy-MM-dd", the format the API expects.
  static String _apiDateOf(DateTime d) => "${d.year}-${_two(d.month)}-${_two(d.day)}";

  /// "dd/MM/yyyy", shown in the date field.
  static String _displayDate(DateTime d) => "${_two(d.day)}/${_two(d.month)}/${d.year}";

  void _updateDate(DateTime pickedDate) {
    setState(() {
      _selectedDate = pickedDate;
      _apiDate = _apiDateOf(pickedDate);
      _timeController.clear();
    });

    if (widget.isClinicBooking && widget.clinicId != null) {
      context.read<AvailableSlotsCubit>().load(widget.clinicId!, pickedDate);
    }
    collectData();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastYear = DateTime(now.year - 1, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: widget.isClinicBooking ? today : lastYear,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (!mounted || picked == null) return;
    _updateDate(picked);
  }

  void collectData() {
    widget.onDataReady(
      AppointmentInput(
        visitReason: _reasonController.text.trim(),
        date: _apiDate,
        startTime: _timeController.text,
        notes: _notesController.text.trim(),
      ),
    );
  }

  Future<void> _pickTime() async {
    TimeOfDay? pickedTime = await showCustomTimePickerDialog(
      context: context,
      title: context.l10n.timeLabel,
      initialTime: _timeController.text.isNotEmpty
          ? TimeOfDay(
              hour: int.parse(_timeController.text.split(':')[0]),
              minute: int.parse(_timeController.text.split(':')[1]),
            )
          : TimeOfDay.now(),
    );

    if (pickedTime != null) {
      if (!mounted) return;
      setState(() {
        _timeController.text =
            "${_two(pickedTime.hour)}:${_two(pickedTime.minute)}";
      });
      collectData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widget.selectorWidget,
          SizedBox(height: 16.h),

          AppointmentFieldLabel(context.l10n.visitReasonLabel),
          CustomTextField(
            controller: _reasonController,
            onChanged: (_) => collectData(),
            hintText: context.l10n.visitReasonHint,
            validator: (value) => value == null || value.isEmpty
                ? context.l10n.fieldRequired
                : null,
          ),
          SizedBox(height: 16.h),

          AppointmentFieldLabel(context.l10n.dateLabel),
          AppointmentPickField(
            text: _displayDate(_selectedDate),
            icon: "assets/icons/calendar.svg",
            onTap: _pickDate,
          ),
          SizedBox(height: 16.h),

          AppointmentFieldLabel(context.l10n.timeLabel),
          SizedBox(height: 4.h),

          if (!widget.isClinicBooking)
            AppointmentPickField(
              text: _timeController.text.isNotEmpty
                  ? DateHelper.formatTime(_timeController.text, context)
                  : "",
              hintText: "00:00",
              icon: "assets/icons/clock.svg",
              onTap: _pickTime,
            )
          else
            AppointmentTimeSlots(
              key: ValueKey(_apiDate),
              selectedTime: _timeController.text,
              onSelected: (slot) {
                setState(() => _timeController.text = slot);
                collectData();
              },
            ),

          if (widget.middleContent != null) widget.middleContent!,
          SizedBox(height: 16.h),

          AppointmentFieldLabel(context.l10n.additionalNotesLabel),
          CustomTextField(
            controller: _notesController,
            maxLines: 3,
            onChanged: (_) => collectData(),
            hintText: context.l10n.notesHint,
            validator: (value) => null,
          ),

          if (widget.isClinicBooking)
            Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: Text(
                context.l10n.clinicConfirmationNotice,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
        ],
      ),
    );
  }
}
