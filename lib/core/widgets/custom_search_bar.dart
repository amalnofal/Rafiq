import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class CustomSearchBar extends StatelessWidget {
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final TextEditingController? controller;
  final bool autofocus;
  final VoidCallback? onClear;

  const CustomSearchBar({
    super.key,
    this.hintText,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.controller,
    this.autofocus = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    // Show the clear (X) button when there is text, the search icon otherwise.
    bool hasText = controller != null && controller!.text.isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppDimensions.padding),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        onChanged: onChanged,
        onTap: onTap,
        readOnly: readOnly,
        textAlignVertical: TextAlignVertical.center,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(
          isDense: true,
          fillColor: Theme.of(context).colorScheme.surface,
          filled: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 12.h,
          ),
          hintText: hintText ?? context.l10n.search,
          hintStyle: Theme.of(context).textTheme.labelLarge,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),

          suffixIcon: hasText
              ? IconButton(
                  icon: const Icon(Icons.close, color: AppColors.kNeutral500),
                  onPressed: () {
                    controller?.clear();
                    if (onClear != null) onClear!();
                  },
                )
              : Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  child: SvgPicture.asset(
                    "assets/icons/search.svg",
                    width: 22.w,
                    height: 22.w,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.onSecondary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
