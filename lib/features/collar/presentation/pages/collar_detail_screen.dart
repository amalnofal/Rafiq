import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/collar/domain/entities/collar_link.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_monitor_cubit.dart';
import 'package:rafiq/features/collar/presentation/widgets/ai_diagnosis_section.dart';
import 'package:rafiq/features/collar/presentation/widgets/collar_detail_header.dart';
import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/home/presentation/widgets/dashboard/detailed_statistics/heart_rate_detailed_card.dart';
import 'package:rafiq/features/home/presentation/widgets/dashboard/detailed_statistics/location_detailed_card.dart';
import 'package:rafiq/features/home/presentation/widgets/dashboard/detailed_statistics/temperature_detailed_card.dart';

class CollarDetailScreen extends StatefulWidget {
  final CollarLink collar;
  final PetEntity pet;

  const CollarDetailScreen({
    super.key,
    required this.collar,
    required this.pet,
  });

  @override
  State<CollarDetailScreen> createState() => _CollarDetailScreenState();
}

class _CollarDetailScreenState extends State<CollarDetailScreen> {
  // Own cubit: it polls only while this screen is open.
  final CollarMonitorCubit _cubit = getIt<CollarMonitorCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.start(int.tryParse(widget.collar.petId) ?? 0);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RafiqScaffold(
      padding: EdgeInsets.zero,
      body: BlocBuilder<CollarMonitorCubit, CollarMonitorState>(
        bloc: _cubit,
        builder: (context, state) {
          final reading = state.reading;

          return Column(
            children: [
              CollarDetailHeader(
                collar: widget.collar,
                pet: widget.pet,
                // The time of the newest reading is the sync time.
                lastSync: reading == null
                    ? null
                    : DateTime.tryParse(reading.timestamp),
                onBackTap: () => Navigator.pop(context),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _cubit.refresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.all(AppDimensions.paddingS),
                      child: _buildStatsContent(state),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsContent(CollarMonitorState state) {
    if (state.isLoading && state.reading == null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(50.r),
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    if (state.readingErrorKey != null && state.reading == null) {
      return SizedBox(
        height: 0.5.sh,
        child: ErrorStateView(
          errorKey: state.readingErrorKey,
          onRetry: _cubit.refresh,
        ),
      );
    }

    final reading = state.reading;

    return Column(
      children: [
        HeartRateDetailedCard(
          heartRate: reading?.validHeartRate?.round(),
          history: state.heartRateHistory,
        ),
        TemperatureDetailedCard(temperature: reading?.validTemperature),
        LocationDetailedCard(
          latitude: reading?.latitude ?? 0.0,
          longitude: reading?.longitude ?? 0.0,
        ),
        AiDiagnosisSection(state: state),
      ],
    );
  }
}
