import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class SmartImageDisplay extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final double radius;
  final BorderRadiusGeometry? customBorderRadius;
  final BoxFit fit;
  final Color? assetBgColor;
  final double iconSize;
  final bool showLoader;

  /// When false, a failed image is a plain grey box (no broken-image icon).
  final bool showErrorIcon;

  const SmartImageDisplay({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.customBorderRadius,
    this.radius = 16,
    this.fit = BoxFit.cover,
    this.assetBgColor,
    this.iconSize = 48,
    this.showLoader = true,
    this.showErrorIcon = true,
  });

  bool get _isNetwork =>
      path.startsWith('http://') || path.startsWith('https://');

  bool get _isAsset => path.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: customBorderRadius ?? BorderRadius.circular(radius.r),
      child: SizedBox(
        width: width,
        height: height ?? 250.h,
        child: _buildImage(),
      ),
    );
  }

  // A real image: network, local file or asset.
  Widget _buildImage() {
    if (_isNetwork) {
      return _NetworkPhoto(
        url: path,
        fit: fit,
        showLoader: showLoader,
        errorBuilder: _buildError,
      );
    }

    if (_isAsset) {
      return Image.asset(
        path,
        fit: fit,
        errorBuilder: (_, _, _) => _buildError(),
      );
    }

    // Local File
    final file = File(path);
    if (!file.existsSync()) return _buildError();
    return Image.file(file, fit: fit, errorBuilder: (_, _, _) => _buildError());
  }

  // Error state: a grey box, with a broken-image icon unless turned off.
  Widget _buildError() {
    return Container(
      color: AppColors.kNeutral200,
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      child: !showErrorIcon
          ? null
          : Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.kNeutral400,
            size: iconSize.r,
          ),
        ],
      ),
    );
  }
}

/// A network image that never spins forever: after [_timeout] without a
/// result (for example a stalled image server) it shows the error view, and
/// a tap on the error view tries again.
class _NetworkPhoto extends StatefulWidget {
  const _NetworkPhoto({
    required this.url,
    required this.fit,
    required this.showLoader,
    required this.errorBuilder,
  });

  final String url;
  final BoxFit fit;
  final bool showLoader;
  final Widget Function() errorBuilder;

  @override
  State<_NetworkPhoto> createState() => _NetworkPhotoState();
}

class _NetworkPhotoState extends State<_NetworkPhoto> {
  static const _timeout = Duration(seconds: 12);

  Timer? _timer;
  bool _loaded = false;
  bool _timedOut = false;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(_timeout, () {
      if (mounted && !_loaded) setState(() => _timedOut = true);
    });
  }

  void _retry() {
    setState(() {
      _attempt++;
      _timedOut = false;
      _loaded = false;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (_timedOut) {
      return GestureDetector(onTap: _retry, child: widget.errorBuilder());
    }

    return CachedNetworkImage(
      key: ValueKey(_attempt),
      imageUrl: widget.url,
      // The signed query changes on every request, the file does not.
      cacheKey: widget.url.contains('?')
          ? widget.url.split('?').first
          : widget.url,
      useOldImageOnUrlChange: true,
      maxWidthDiskCache: 1000,
      maxHeightDiskCache: 1000,
      fit: widget.fit,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      imageBuilder: (context, image) {
        _loaded = true;
        _timer?.cancel();
        return Image(image: image, fit: widget.fit);
      },
      placeholder: (context, _) => widget.showLoader
          ? const Center(child: CircularProgressIndicator.adaptive())
          : const SizedBox.shrink(),
      errorWidget: (context, _, _) {
        _timer?.cancel();
        return GestureDetector(onTap: _retry, child: widget.errorBuilder());
      },
    );
  }
}
