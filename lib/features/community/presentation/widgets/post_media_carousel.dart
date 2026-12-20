import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/widgets/smart_image_display.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/presentation/widgets/full_screen_image_viewer.dart';
import 'package:rafiq/features/community/presentation/widgets/post_video_player.dart';

/// The swipeable photos and videos of a post. A tap on a photo opens it full
/// screen. Dots show only when there is more than one item.
class PostMediaCarousel extends StatefulWidget {
  const PostMediaCarousel({
    super.key,
    required this.postId,
    required this.media,
  });

  final String postId;
  final List<PostMedia> media;

  @override
  State<PostMediaCarousel> createState() => _PostMediaCarouselState();
}

class _PostMediaCarouselState extends State<PostMediaCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 280.h),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            PageView.builder(
              itemCount: widget.media.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) => _buildItem(context, index),
            ),
            if (widget.media.length > 1) _buildDots(),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    final media = widget.media[index];
    final isLocal = !media.url.startsWith('http');

    if (media.isVideo) {
      return PostVideoPlayer(videoUrl: media.url, isLocal: isLocal);
    }

    final heroTag = 'image_${widget.postId}_$index';
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                FullScreenImageViewer(imageUrl: media.url, heroTag: heroTag),
          ),
        );
      },
      child: Hero(
        tag: heroTag,
        child: isLocal
            ? Image.file(File(media.url), fit: BoxFit.cover)
            : SmartImageDisplay(path: media.url, fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildDots() {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(widget.media.length, (index) {
          final isCurrent = _currentIndex == index;
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            width: isCurrent ? 8.r : 6.r,
            height: isCurrent ? 8.r : 6.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCurrent
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.5),
            ),
          );
        }),
      ),
    );
  }
}
