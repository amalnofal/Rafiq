import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class PostShimmerItem extends StatelessWidget {
  const PostShimmerItem({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AppColors.kNeutral800 : AppColors.kNeutral300;
    final highlightColor = isDark ? AppColors.kNeutral700 : AppColors.kNeutral100;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      margin: EdgeInsets.only(bottom: 8.h),
      color: Theme.of(context).cardColor,
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (user photo and name)
            Row(
              children: [
                CircleAvatar(radius: 20.r, backgroundColor: Colors.white),
                SizedBox(width: 12.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 120.w, height: 12.h, color: Colors.white),
                    SizedBox(height: 6.h),
                    Container(width: 80.w, height: 10.h, color: Colors.white),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),
            // Text
            Container(width: double.infinity, height: 12.h, color: Colors.white),
            SizedBox(height: 6.h),
            Container(width: 200.w, height: 12.h, color: Colors.white),
            SizedBox(height: 16.h),
            // Post image
            Container(width: double.infinity, height: 200.h, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r))),
          ],
        ),
      ),
    );
  }
}