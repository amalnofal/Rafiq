import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_monitor_cubit.dart';
import 'package:rafiq/features/collar/presentation/widgets/ai_diagnosis_card.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// The AI part of the collar screens: the diagnosis, or why there is none yet.
class AiDiagnosisSection extends StatelessWidget {
  const AiDiagnosisSection({super.key, required this.state});

  final CollarMonitorState state;

  @override
  Widget build(BuildContext context) {
    final diagnosis = state.diagnosis;
    if (diagnosis != null) return AiDiagnosisCard(diagnosis: diagnosis);

    if (state.isAiLoading) {
      return Padding(
        padding: EdgeInsets.all(30.r),
        child: const CircularProgressIndicator(),
      );
    }

    if (state.aiCollecting) return const _CollectingDataCard();

    final errorKey = state.aiErrorKey;
    if (errorKey != null) {
      return Padding(
        padding: EdgeInsets.all(20.r),
        child: Text(
          errorMessage(context, errorKey),
          style: const TextStyle(color: AppColors.kStatusError),
          textAlign: TextAlign.center,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _CollectingDataCard extends StatelessWidget {
  const _CollectingDataCard();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return CustomContainer(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: SvgPicture.asset(
            'assets/icons/ai_spark.svg',
            width: 24.r,
            height: 24.r,
            colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
          ),
        ),
        title: Text(
          context.l10n.collectingDataForAnalysis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        subtitle: Text(
          context.l10n.modelRequiresMinimumReadings,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }
}
