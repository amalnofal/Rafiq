import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/core/widgets/custom_time_picker.dart';
import 'package:rafiq/core/widgets/selection_chip.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_input.dart';
import 'package:rafiq/features/clinics/presentation/cubit/available_slots_cubit.dart';
import 'package:rafiq/core/constants/app_colors.dart';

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
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _selectedDate;
  String _apiDate = "";
  bool _showAllSlots = false;

  @override
  void initState() {
    super.initState();

    if (widget.appointment != null) {
      _reasonController.text = widget.appointment!.visitReason;
      _timeController.text = widget.appointment!.time;
      _notesController.text = widget.appointment!.notes ?? "";

      _selectedDate = DateTime.tryParse(widget.appointment!.date);
      if (_selectedDate != null) {
        _apiDate = widget.appointment!.date;

        _dateController.text =
            "${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}";
      }
    } else {
      _selectedDate = DateTime.now();
      _apiDate =
          "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";

      _dateController.text =
          "${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}";
    }

    if (widget.isClinicBooking && widget.clinicId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<AvailableSlotsCubit>().load(
          widget.clinicId!,
          _selectedDate!,
          keepTime: widget.appointment?.time,
        );
      });
    }

    collectData();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateDate(DateTime pickedDate) {
    setState(() {
      _selectedDate = pickedDate;

      _apiDate =
          "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";

      _dateController.text =
          "${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}";

      _timeController.clear();
      _showAllSlots = false;
    });

    if (widget.isClinicBooking && widget.clinicId != null) {
      context.read<AvailableSlotsCubit>().load(widget.clinicId!, pickedDate);
    }
    collectData();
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
            "${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}";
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

          Text(
            context.l10n.visitReasonLabel,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          CustomTextField(
            controller: _reasonController,
            onChanged: (_) => collectData(),
            hintText: context.l10n.visitReasonHint,
            validator: (value) => value == null || value.isEmpty
                ? context.l10n.fieldRequired
                : null,
          ),
          SizedBox(height: 16.h),

          Text(
            context.l10n.dateLabel,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Stack(
            children: [
              CustomTextField(
                controller: _dateController,
                prefixIcon: "assets/icons/calendar.svg",
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      DateTime now = DateTime.now();
                      DateTime today = DateTime(now.year, now.month, now.day);
                      DateTime lastYear = DateTime(
                        now.year - 1,
                        now.month,
                        now.day,
                      );

                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate ?? now,

                        firstDate: widget.isClinicBooking ? today : lastYear,

                        lastDate: now.add(const Duration(days: 365)),
                      );

                      if (!mounted) return;

                      if (pickedDate != null) {
                        _updateDate(pickedDate);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          Text(
            context.l10n.timeLabel,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 4.h),

          if (!widget.isClinicBooking)
            Stack(
              children: [
                CustomTextField(
                  controller: TextEditingController(
                    text: _timeController.text.isNotEmpty
                        ? DateHelper.formatTime(_timeController.text, context)
                        : "",
                  ),
                  hintText: "00:00",
                  prefixIcon: "assets/icons/clock.svg",
                ),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(onTap: _pickTime),
                  ),
                ),
              ],
            )
          else
            BlocBuilder<AvailableSlotsCubit, AvailableSlotsState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allSlots = state.slots;

                if (allSlots.isEmpty) {
                  return Text(
                    context.l10n.noAvailableSlots,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: AppColors.kStatusError),
                  );
                }

                final bool hasMoreSlots = allSlots.length > 9;
                final displaySlots = (_showAllSlots || !hasMoreSlots)
                    ? allSlots
                    : allSlots.take(9).toList();

                return Wrap(
                  spacing: 8.w,
                  runSpacing: 12.h,
                  children: [
                    ...displaySlots.map((slot) {
                      String slotPrefix = slot.length >= 5
                          ? slot.substring(0, 5)
                          : slot;
                      String controllerPrefix = _timeController.text.length >= 5
                          ? _timeController.text.substring(0, 5)
                          : _timeController.text;

                      final isSelected = slotPrefix == controllerPrefix;
                      final displayTime = DateHelper.formatTime(slot, context);

                      return SelectionChip(
                        label: displayTime,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() => _timeController.text = slot);
                          collectData();
                        },
                      );
                    }),

                    if (hasMoreSlots && !_showAllSlots)
                      GestureDetector(
                        onTap: () {
                          setState(() => _showAllSlots = true);
                        },
                        child: Container(
                          margin: EdgeInsets.only(top: 8.h),
                          width: double.infinity,
                          child: Center(
                            child: Text(
                              "${context.l10n.showMoreBtn} (+${allSlots.length - 9})",
                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),

          if (widget.middleContent != null) widget.middleContent!,
          SizedBox(height: 16.h),

          Text(
            context.l10n.additionalNotesLabel,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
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
