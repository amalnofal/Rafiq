import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/features/pets/presentation/widgets/pet_photo.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_info_card.dart';

class PetCarouselCard extends StatelessWidget {
  const PetCarouselCard({
    super.key,
    required this.pet,
    required this.currentIndex,
    required this.totalPets,
  });

  final PetModel pet;
  final int currentIndex;
  final int totalPets;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final surfaceOverlay85 = colorScheme.surface.withValues(alpha: 0.85);
    final surfaceOverlay80 = colorScheme.surface.withValues(alpha: 0.80);

    return CustomContainer(
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: PetPhoto(
              imageUrl: pet.imageUrl,
              cacheWidth: (MediaQuery.sizeOf(context).width *
                      MediaQuery.devicePixelRatioOf(context))
                  .round(),
            ),
          ),

          // Pet counter
          if (totalPets > 1)
            Positioned(
              top: AppDimensions.paddingM,
              left: Directionality.of(context) == TextDirection.ltr
                  ? AppDimensions.paddingM
                  : null,
              right: Directionality.of(context) == TextDirection.rtl
                  ? AppDimensions.paddingM
                  : null,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingM,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: surfaceOverlay85,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusL),
                ),
                child: Text(
                  "${currentIndex + 1} / $totalPets",
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

          Positioned(
            bottom: 12.h,
            left: 12.w,
            right: 12.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: surfaceOverlay80,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  Expanded(child: PetInfoCard(pet: pet, isInline: true)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
