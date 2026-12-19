import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/clinics/presentation/cubit/appointments_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/add_appointment_flow.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_card.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_filters.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointments_calendar.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointments_day_header.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  int _selectedFilterIndex = 0;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AppointmentsCubit>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<AppointmentsCubit>().state;

    // The appointments of the selected day, then the chosen status filter.
    final dayKey = appointmentDayKey(_selectedDay);
    final dayAppointments = state.appointments
        .where((app) => app.date.startsWith(dayKey))
        .toList();
    final filteredAppointments = dayAppointments
        .where((app) => appointmentMatchesFilter(app, _selectedFilterIndex))
        .toList();

    return RafiqScaffold(
      padding: EdgeInsets.zero,
      appBar: AppBar(
        title: Text(context.l10n.myAppointmentsTitle),
        centerTitle: false,
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: CircleIconButton(
              "assets/icons/add.svg",
              size: 38.h,
              iconSize: 18.h,
              bgColor: theme.colorScheme.primary,
              color: theme.colorScheme.onPrimary,
              onTap: () => showAddAppointmentFlow(context),
            ),
          ),
        ],
      ),
      body: state.isLoading && state.appointments.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.errorKey != null && state.appointments.isEmpty
          ? ErrorStateView(
              errorKey: state.errorKey,
              onRetry: () => context.read<AppointmentsCubit>().load(),
            )
          : RefreshIndicator(
              onRefresh: () => context.read<AppointmentsCubit>().load(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: AppointmentsCalendar(
                      appointments: state.appointments,
                      focusedDay: _focusedDay,
                      selectedDay: _selectedDay,
                      onFocusedDayChanged: (day) =>
                          setState(() => _focusedDay = day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                          _selectedFilterIndex = 0;
                        });
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: AppointmentsDayHeader(
                      selectedDay: _selectedDay,
                      dayAppointments: dayAppointments,
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                  SliverToBoxAdapter(
                    child: AppointmentFilters(
                      dayAppointments: dayAppointments,
                      selectedIndex: _selectedFilterIndex,
                      onSelected: (index) =>
                          setState(() => _selectedFilterIndex = index),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                  if (filteredAppointments.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(30.h),
                          child: Text(
                            context.l10n.noAppointmentsToday,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.only(
                        left: AppDimensions.padding,
                        right: AppDimensions.padding,
                        bottom: 40.h,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => AppointmentCard(
                            appointment: filteredAppointments[index],
                          ),
                          childCount: filteredAppointments.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
