import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/features/pets/presentation/widgets/pet_photo.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// The round pet picture. It is [PetPhoto] in a circle.
class PetImage extends StatelessWidget {
  final String? imageUrl;
  final double? size;

  const PetImage({super.key, required this.imageUrl, this.size});

  @override
  Widget build(BuildContext context) {
    final double finalSize = size ?? 55.r;
    final pixels = (finalSize * MediaQuery.devicePixelRatioOf(context)).round();

    return Container(
      width: finalSize,
      height: finalSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.kNeutral200,
      ),
      child: ClipOval(
        child: PetPhoto(imageUrl: imageUrl, cacheWidth: pixels),
      ),
    );
  }
}
