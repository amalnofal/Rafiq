import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// THE pet picture, used everywhere (profile, carousel, collar). It fills its
/// parent and never shows a broken image: the placeholder stays underneath
/// and the photo fades in on top, so a missing photo, a 403 from the image
/// server or a slow load all look the same.
class PetPhoto extends StatelessWidget {
  const PetPhoto({super.key, required this.imageUrl, this.cacheWidth});

  /// A network url, an `assets/...` path or a picked file path.
  final String? imageUrl;

  /// Decode the photo at this width (in pixels) to save memory and keep
  /// scrolling smooth.
  final int? cacheWidth;

  static const placeholderAsset = 'assets/images/pet_placeholder.png';

  ImageProvider? _provider(String url) {
    if (url.isEmpty) return null;
    if (url.startsWith('http')) {
      return CachedNetworkImageProvider(
        url,
        // The signed query changes on every request, the file does not.
        cacheKey: url.contains('?') ? url.split('?').first : url,
      );
    }
    if (url.startsWith('assets')) return AssetImage(url);
    final file = File(url);
    return file.existsSync() ? FileImage(file) : null;
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = Image.asset(placeholderAsset, fit: BoxFit.cover);
    final provider = _provider(imageUrl?.trim() ?? '');
    if (provider == null) return placeholder;

    final width = cacheWidth;
    return Stack(
      fit: StackFit.expand,
      children: [
        placeholder,
        Image(
          image: width == null ? provider : ResizeImage(provider, width: width),
          fit: BoxFit.cover,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 250),
              child: child,
            );
          },
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}
