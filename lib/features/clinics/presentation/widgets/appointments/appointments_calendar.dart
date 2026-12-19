import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:table_calendar/table_calendar.dart';

/// "yyyy-MM-dd": the prefix of `AppointmentEntity.date` for that day.
String appointmentDayKey(DateTime day) =>
    "${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";

/// The month calendar. A dot marks a day with an appointment that is not
/// finished yet.
class AppointmentsCalendar extends StatelessWidget {
  const AppointmentsCalendar({
    super.key,
    required this.appointments,
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
  });

  final List<AppointmentEntity> appointments;
  final DateTime focusedDay;
  final DateTime selectedDay;
  final void Function(DateTime selectedDay, DateTime focusedDay) onDaySelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomContainer(
      margin: EdgeInsets.all(AppDimensions.padding),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      // TableCalendar needs a Material ancestor for its ink effects.
      child: Material(
        type: MaterialType.transparency,
        child: TableCalendar(
          availableGestures: AvailableGestures.horizontalSwipe,
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: focusedDay,
          selectedDayPredicate: (day) => isSameDay(selectedDay, day),
          onDaySelected: onDaySelected,
          eventLoader: (day) {
            final key = appointmentDayKey(day);
            final hasActive = appointments.any(
              (app) => app.date.startsWith(key) && !app.status.isFinished,
            );
            return hasActive ? ['event'] : [];
          },
          headerStyle: HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: theme.textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.w500,
            ),
            leftChevronIcon: _chevron(context, Icons.chevron_left),
            rightChevronIcon: _chevron(context, Icons.chevron_right),
          ),
          calendarStyle: _style(theme),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, day, events) =>
                _marker(context, day, events),
          ),
        ),
      ),
    );
  }

  Widget _chevron(BuildContext context, IconData icon) {
    return Container(
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 22.r),
    );
  }

  CalendarStyle _style(ThemeData theme) {
    return CalendarStyle(
      outsideDaysVisible: false,
      defaultTextStyle: theme.textTheme.bodyMedium!,
      weekendTextStyle: theme.textTheme.bodyMedium!,
      selectedDecoration: BoxDecoration(
        color: theme.colorScheme.primary,
        shape: BoxShape.circle,
      ),
      selectedTextStyle: theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.onPrimary,
        fontWeight: FontWeight.bold,
      ),
      todayDecoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      todayTextStyle: theme.textTheme.bodyMedium!,
    );
  }

  Widget? _marker(BuildContext context, DateTime day, List events) {
    if (events.isEmpty) return null;
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      bottom: 6.h,
      child: Container(
        width: 6.r,
        height: 6.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSameDay(selectedDay, day) ? scheme.onPrimary : scheme.primary,
        ),
      ),
    );
  }
}
