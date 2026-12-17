import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_monitor_cubit.dart';
import 'package:rafiq/features/collar/presentation/widgets/ai_diagnosis_section.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/features/collar/presentation/widgets/location_detailed_card.dart';
import 'package:rafiq/features/pets/presentation/widgets/latest_medical_record_card.dart';
import 'package:rafiq/features/pets/presentation/widgets/upcoming_appointment_card.dart';
import 'package:rafiq/features/pets/presentation/widgets/pets_carousel_section.dart';
import 'package:rafiq/features/collar/presentation/widgets/pet_stats_row.dart';
import 'package:rafiq/features/home/presentation/widgets/dashboard/no_collar_card.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_profile_cubit.dart';

class HomeDashboard extends StatefulWidget {
  final List<PetModel> pets;
  final PetModel currentPet;
  final Function(int) onPetChanged;

  const HomeDashboard({
    super.key,
    required this.pets,
    required this.currentPet,
    required this.onPetChanged,
  });

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  // Own cubit: it follows the selected pet and stops with this widget.
  final CollarMonitorCubit _collar = getIt<CollarMonitorCubit>();

  @override
  void initState() {
    super.initState();
    _loadPetProfile();
    _syncCollar();
  }

  bool _hasCollar(PetModel pet) =>
      pet.collarId != null && pet.collarId!.isNotEmpty;

  void _loadPetProfile() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PetProfileCubit>().load(widget.currentPet.id);
      }
    });
  }

  /// Watches the collar of the selected pet, or stops when it has none.
  void _syncCollar() {
    final pet = widget.currentPet;
    if (_hasCollar(pet)) {
      _collar.start(int.tryParse(pet.id) ?? 0);
    } else {
      _collar.stop();
    }
  }

  @override
  void didUpdateWidget(covariant HomeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final petChanged = oldWidget.currentPet.id != widget.currentPet.id;
    if (petChanged) _loadPetProfile();
    if (petChanged ||
        _hasCollar(oldWidget.currentPet) != _hasCollar(widget.currentPet)) {
      _syncCollar();
    }
  }

  @override
  void dispose() {
    _collar.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<PetProfileCubit>().state;
    final petProfile = profileState.profile;
    // Dim the two cards while a newly selected pet loads, so they do not
    // flash the "no records" text before the data arrives.
    final isWaiting = profileState.isLoading && petProfile == null;

    return Column(
      children: [
        SizedBox(height: 12.h),

        // 1. Carousel
        PetsCarouselSection(
          pets: widget.pets,
          onPageChanged: widget.onPetChanged,
        ),
        SizedBox(height: 8.h),

        // 2. Collar cards
        if (_hasCollar(widget.currentPet))
          BlocBuilder<CollarMonitorCubit, CollarMonitorState>(
            bloc: _collar,
            builder: (context, state) => Column(
              children: [
                PetStatsRow(reading: state.reading),
                LocationDetailedCard(
                  latitude: state.reading?.latitude ?? 0.0,
                  longitude: state.reading?.longitude ?? 0.0,
                ),
                AiDiagnosisSection(state: state),
              ],
            ),
          )
        else
          const NoCollarCard(),

        // 3. Records and appointments
        AnimatedOpacity(
          opacity: isWaiting ? 0.35 : 1,
          duration: const Duration(milliseconds: 250),
          child: Column(
            children: [
              LatestMedicalRecordCard(
                records: petProfile?.medicalRecords ?? const [],
              ),
              UpcomingAppointmentCard(
                appointments: petProfile?.upcomingAppointments ?? const [],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
