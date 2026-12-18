import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';

/// The index of a filter chip: 0 all, 1 pending, 2 confirmed, 3 completed.
bool appointmentMatchesFilter(AppointmentEntity app, int filterIndex) =>
    switch (filterIndex) {
      1 => app.status == AppointmentStatus.pending,
      2 => app.status == AppointmentStatus.confirmed,
      3 => app.status == AppointmentStatus.completed,
      _ => true,
    };

/// The row of status filter chips with the count of each status.
class AppointmentFilters extends StatelessWidget {
  const AppointmentFilters({
    super.key,
    required this.dayAppointments,
    required this.selectedIndex,
    required this.onSelected,
  });

  /// The appointments of the selected day (the counts are for this day).
  final List<AppointmentEntity> dayAppointments;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  int _count(AppointmentStatus status) =>
      dayAppointments.where((app) => app.status == status).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    final filters = [
      _Filter(
        title: '${l10n.allAppointments} (${dayAppointments.length})',
        background: theme.cardColor,
        text: isDark ? Colors.grey[400]! : Colors.grey[600]!,
      ),
      _Filter(
        title:
            '${l10n.pendingApproval} (${_count(AppointmentStatus.pending)})',
        background: isDark
            ? const Color(0xFFE87E41).withValues(alpha: 0.15)
            : const Color(0xFFFFF3EB),
        text: const Color(0xFFE87E41),
      ),
      _Filter(
        title:
            '${l10n.confirmedAppointments} (${_count(AppointmentStatus.confirmed)})',
        background: isDark
            ? const Color(0xFF155DFC).withValues(alpha: 0.15)
            : const Color(0xFFE0EFFF),
        text: const Color(0xFF155DFC),
      ),
      _Filter(
        title:
            '${l10n.completedAppointments} (${_count(AppointmentStatus.completed)})',
        background: isDark
            ? const Color(0xFF34C759).withValues(alpha: 0.15)
            : const Color(0xFFE0FBE8),
        text: const Color(0xFF34C759),
      ),
    ];

    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.padding),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedIndex == index;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: isSelected ? primary : filter.background,
                borderRadius: BorderRadius.circular(20.r),
              ),
              alignment: Alignment.center,
              child: Text(
                filter.title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isSelected ? Colors.white : filter.text,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Filter {
  const _Filter({
    required this.title,
    required this.background,
    required this.text,
  });

  final String title;
  final Color background;
  final Color text;
}
