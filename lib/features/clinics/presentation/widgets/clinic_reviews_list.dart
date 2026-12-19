import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/menu_utils.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_details_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/add_review_bottom_sheet.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/pages/profile_screen.dart';
import 'package:rafiq/core/widgets/network_avatar.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class ClinicReviewsList extends StatefulWidget {
  final ClinicEntity clinic;

  const ClinicReviewsList({super.key, required this.clinic});

  @override
  State<ClinicReviewsList> createState() => _ClinicReviewsListState();
}

class _ClinicReviewsListState extends State<ClinicReviewsList> {
  Offset _tapPosition = Offset.zero;

  void _getTapPosition(TapDownDetails details) {
    _tapPosition = details.globalPosition;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clinic.reviews.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 16.h),
      itemCount: widget.clinic.reviews.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final review = widget.clinic.reviews[index];
        final bool isMyReview = review.isOwner;

        String formattedTime = review.timeAgo;
        DateTime? parsedDate = DateTime.tryParse(review.timeAgo);
        if (parsedDate != null) {
          formattedTime = DateHelper.timeAgo(parsedDate, context);
        }

        return CustomContainer(
          margin: EdgeInsets.symmetric(horizontal: AppDimensions.padding),
          padding: EdgeInsets.all(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        final reviewUser = UserModel(
                          id: review.reviewerId,
                          firstName: review.userName,
                          lastName: "",
                          email: "",
                          role: UserType.petOwner,
                          photoUrl: review.userImageUrl,
                        );

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(
                              user: reviewUser,
                              isMe: isMyReview,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(8.r),
                      child: Row(
                        children: [
                          NetworkAvatar(radius: 26, url: review.userImageUrl),
                          SizedBox(width: 12.w),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        review.userName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .copyWith(
                                              fontWeight: FontWeight.w500,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      "• $formattedTime",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  children: List.generate(5, (starIndex) {
                                    return SvgPicture.asset(
                                      starIndex < review.rating.round()
                                          ? "assets/icons/star.svg"
                                          : "assets/icons/unstar.svg",
                                      width: 15.r,
                                      height: 15.r,
                                      colorFilter: ColorFilter.mode(
                                        starIndex < review.rating.round()
                                            ? AppColors.kStatusWarning
                                            : AppColors.kNeutral300,
                                        BlendMode.srcIn,
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (isMyReview) ...[
                    SizedBox(width: 8.w),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: _getTapPosition,
                      onTap: () {
                        MenuUtils.showContextMenu(
                          context,
                          _tapPosition,
                          onEdit: () {
                            _showEditReviewSheet(context, review);
                          },
                          onDelete: () => _confirmDelete(context, review.id),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
                        child: Icon(Icons.more_vert, size: 20.r),
                      ),
                    ),
                  ],
                ],
              ),

              if (review.comment.isNotEmpty)
                Padding(
                  padding: EdgeInsetsDirectional.only(top: 4.h, start: 64.w),
                  child: Text(
                    review.comment,
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

    void _showEditReviewSheet(BuildContext context, ReviewEntity review) {
    final details = context.read<ClinicDetailsCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddReviewBottomSheet(
        initialRating: review.rating.toInt(),
        initialComment: review.comment,
        isEdit: true,
        onSubmit: (rating, comment) async {
          Navigator.pop(ctx);
          final errorKey = await details.updateReview(
            review.id,
            rating,
            comment,
          );
          if (errorKey != null && context.mounted) _showError(context, errorKey);
        },
      ),
    );
  }

    void _confirmDelete(BuildContext context, int reviewId) {
    final details = context.read<ClinicDetailsCubit>();
    showDialog(
      context: context,
      builder: (ctx) => CustomInfoDialog(
        title: context.l10n.deleteReviewTitle,
        description: context.l10n.deleteReviewMessage,
        confirmBtnText: context.l10n.deleteAction,
        onConfirm: () async {
          Navigator.pop(ctx);
          final errorKey = await details.deleteReview(reviewId);
          if (errorKey != null && context.mounted) _showError(context, errorKey);
        },
      ),
    );
  }

  void _showError(BuildContext context, String errorKey) {
    showSnackBar(
      context,
      errorMessage(context, errorKey),
      isError: true,
    );
  }
}
