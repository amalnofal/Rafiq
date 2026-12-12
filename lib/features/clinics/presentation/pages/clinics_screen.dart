import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/empty_state_weidget.dart';
import 'package:rafiq/core/widgets/main_header.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/clinics/presentation/pages/appointments_screen.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_details_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinics_cubit.dart';
import 'package:rafiq/features/clinics/presentation/pages/clinic_profile_screen.dart';
import 'package:rafiq/features/clinics/presentation/widgets/clinic_card.dart';

class ClinicsScreen extends StatelessWidget {
  const ClinicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ClinicsCubit>()..load(),
      child: const _ClinicsView(),
    );
  }
}

class _ClinicsView extends StatefulWidget {
  const _ClinicsView();

  @override
  State<_ClinicsView> createState() => _ClinicsViewState();
}

class _ClinicsViewState extends State<_ClinicsView> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<ClinicsCubit>().search(query);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshClinics() async {
    _searchController.clear();
    final cubit = context.read<ClinicsCubit>()..clearSearch();
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return RafiqScaffold(
      padding: const EdgeInsets.all(0),
      hasMainBottomNav: true,
      body: Column(
        children: [
          MainHeader(
            title: context.l10n.vetClinicsTitle,
            icon: "assets/icons/calendar.svg",
            onIconTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
              );
            },
            searchHintText: context.l10n.searchClinicHint,
            onSearchChanged: _onSearchChanged,
            readOnlySearch: false,
            searchController: _searchController,
            onClearSearch: () {
              _searchController.clear();
              context.read<ClinicsCubit>().clearSearch();
              FocusScope.of(context).unfocus();
            },
          ),
          Expanded(
            child: BlocBuilder<ClinicsCubit, ClinicsState>(
              builder: (context, state) {
                if (state.isLoading && state.clinics.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.errorKey != null && state.clinics.isEmpty) {
                  return ErrorStateView(
                    errorKey: state.errorKey,
                    onRetry: () => context.read<ClinicsCubit>().load(),
                  );
                }

                final isSearching = state.hasQuery;
                final displayList = state.visibleClinics;

                return RefreshIndicator(
                  onRefresh: _refreshClinics,
                  color: Theme.of(context).colorScheme.primary,
                  child: displayList.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(height: 150.h),
                            if (isSearching && state.isSearching)
                              const Center(child: CircularProgressIndicator())
                            else if (isSearching)
                              Center(
                                child: Text(
                                  context.l10n.noMatchingResults(state.query),
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              )
                            else
                              EmptyStateWidget(
                                iconPath: "assets/icons/clinics.svg",
                                title: context.l10n.noClinicsAvailable,
                              ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 8.h,
                          ),
                          itemCount: displayList.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 0.h),
                          itemBuilder: (context, index) {
                            final clinic = displayList[index];

                            return ClinicCard(
                              clinic: clinic,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider(
                                      create: (_) =>
                                          getIt<ClinicDetailsCubit>(
                                            param1: clinic.id,
                                          )..load(),
                                      child: ClinicProfileScreen(
                                        clinic: clinic,
                                        isMe: false,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
