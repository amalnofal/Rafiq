import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// Full-area message for a failed load, with a retry button.
/// Use [NoInternetWidget] directly for a connection problem, or
/// [ErrorStateView] when you only have an error key.
class NoInternetWidget extends StatelessWidget {
  final VoidCallback onRetry;

  /// Shown instead of the default "no internet" texts, for other errors.
  final String? title;
  final String? message;
  final IconData icon;

  const NoInternetWidget({
    super.key,
    required this.onRetry,
    this.title,
    this.message,
    this.icon = Icons.wifi_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500);

    final bodyText = message ?? context.l10n.noInternetMessage;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: AppColors.kNeutral50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 80.w,
                color: Theme.of(context).colorScheme.onTertiary,
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              title ?? context.l10n.noInternetTitle,
              textAlign: TextAlign.center,
              style: textStyle,
            ),
            if (bodyText.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Text(bodyText, textAlign: TextAlign.center, style: textStyle),
            ],
            SizedBox(height: 32.h),
            CustomButton(title: context.l10n.retryBtn, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
