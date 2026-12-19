import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// A round photo that never throws when the image fails to load
/// (for example a 403 from the image server). It falls back to
/// [placeholderAsset] instead.
class NetworkAvatar extends StatelessWidget {
  const NetworkAvatar({
    super.key,
    required this.radius,
    this.url,
    this.localFile,
    this.placeholderAsset = 'assets/images/user_placeholder.jpg',
    this.backgroundColor,
  });

  /// Radius in design pixels (`.r` is applied here).
  final double radius;
  final String? url;

  /// A picked file. It wins over [url].
  final File? localFile;
  final String placeholderAsset;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.kNeutral200;
    final file = localFile;
    if (file != null) {
      return CircleAvatar(
        radius: radius.r,
        backgroundColor: bg,
        backgroundImage: FileImage(file),
      );
    }

    final link = url?.trim() ?? '';
    final fallback = CircleAvatar(
      radius: radius.r,
      backgroundColor: bg,
      backgroundImage: AssetImage(placeholderAsset),
    );
    if (!link.startsWith('http')) return fallback;

    return CachedNetworkImage(
      imageUrl: link,
      // The signed query changes on every request, the file does not.
      cacheKey: link.contains('?') ? link.split('?').first : link,
      useOldImageOnUrlChange: true,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      imageBuilder: (context, image) => CircleAvatar(
        radius: radius.r,
        backgroundColor: bg,
        backgroundImage: image,
      ),
      placeholder: (context, _) => CircleAvatar(
        radius: radius.r,
        backgroundColor: bg,
      ),
      errorWidget: (context, _, _) => fallback,
    );
  }
}
