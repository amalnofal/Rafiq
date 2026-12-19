import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_image.dart';
import 'package:rafiq/features/collar/domain/entities/collar_link.dart';
import 'package:rafiq/features/collar/presentation/widgets/unlink_button.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class SmartCollarCard extends StatelessWidget {
  final CollarLink link;
  final PetEntity pet;
  final VoidCallback onTap;
  final VoidCallback onUnlink;

  const SmartCollarCard({
    super.key,
    required this.link,
    required this.pet,
    required this.onTap,
    required this.onUnlink,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: CustomContainer(
        padding: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.symmetric(
          horizontal: AppDimensions.padding,
          vertical: AppDimensions.paddingS,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =====================================
            // 1. Top part (collar image and badge)
            // =====================================
            Container(
              height: 150.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.08),

                image: const DecorationImage(
                  image: AssetImage('assets/images/smart_collar.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  // "Connected" badge
                  Positioned.directional(
                    textDirection: Directionality.of(context),
                    top: 12.h,
                    start: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: const BoxDecoration(
                              color: AppColors.kSuccess,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Text(
                              context.l10n.connected,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // =====================================
            // 2. Bottom part (data and unlink button)
            // =====================================
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  Row(
                    children: [
                      // --------- Collar ID (start) ---------
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.collarIdLabel,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            link.collarId,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      Spacer(),
                      // --------- Pet (end) ---------
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.linkedToLabel,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Text(
                                pet.name,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.kNeutral500.withValues(alpha: 0.2),
                            width: 1.w,
                          ),
                        ),
                        child: PetImage(imageUrl: pet.imageUrl, size: 44.r),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // --------- Unlink button ---------
                  UnlinkButton(
                    btnHeight: 45.h,
                    iconSize: 18.sp,
                    fontSize: 14.sp,
                    onPressed: onUnlink,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
