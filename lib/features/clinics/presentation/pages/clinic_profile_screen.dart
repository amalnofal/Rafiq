import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:rafiq/core/controller/clinic_provider.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/image_picker_helper.dart';
import 'package:rafiq/core/widgets/back_button.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/core/widgets/smart_image_display.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_details_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/clinic_profile_card.dart';
import 'package:rafiq/features/clinics/presentation/widgets/clinic_rating_card.dart';
import 'package:rafiq/features/clinics/presentation/widgets/clinic_reviews_list.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/l10n/app_localizations.dart';

/// Needs a [ClinicDetailsCubit] above it (create one per push).
class ClinicProfileScreen extends StatelessWidget {
  /// Shown until the full data loads, and kept if the load fails.
  final ClinicEntity clinic;
  final bool isMe;

  const ClinicProfileScreen({
    super.key,
    required this.clinic,
    this.isMe = false,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<ProfileCubit>().user;
    final detailsState = context.watch<ClinicDetailsCubit>().state;

    final bool isInitialLoading =
        detailsState.isLoading && detailsState.details == null;

    final currentClinic = detailsState.details ?? clinic;
    final localImage = context.select<ClinicProvider, File?>(
      (p) => p.getLocalClinicImage(currentClinic.id),
    );

    return RafiqScaffold(
      padding: EdgeInsets.zero,
      body: SafeArea(
        child: isInitialLoading
            ? Stack(
                children: [
                  Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  PositionedDirectional(
                    top: 16.h,
                    start: 16.w,
                    child: const BackButtonWidget(),
                  ),
                ],
              )
            : Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: () => context.read<ClinicDetailsCubit>().load(),
                    color: Theme.of(context).colorScheme.primary,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Builder(
                                builder: (context) {
                                  String? coverPath;
                                  if (localImage != null) {
                                    coverPath = localImage.path;
                                  } else if (currentClinic.hasImage) {
                                    coverPath = currentClinic.imageUrl;
                                  }

                                  return Column(
                                    children: [
                                      Container(
                                        height: 150.h,
                                        width: double.infinity,
                                        color: Colors.grey[200],
                                        child:
                                            (coverPath != null &&
                                                coverPath.isNotEmpty)
                                            ? SmartImageDisplay(
                                                path: coverPath,
                                                height: 135.h,
                                                radius: 0,
                                                fit: BoxFit.cover,
                                                showLoader: false,
                                              )
                                            : null,
                                      ),
                                    ],
                                  );
                                },
                              ),

                              if (isMe)
                                PositionedDirectional(
                                  top: 16.h,
                                  end: 16.w,
                                  child: CircleIconButton(
                                    bgColor: Theme.of(context).cardColor,
                                    "assets/icons/camera.svg",
                                    size: 35.h,
                                    onTap: () {
                                      final provider = context
                                          .read<ClinicProvider>();
                                      final details = context
                                          .read<ClinicDetailsCubit>();
                                      ImagePickerHelper.showOptionSheet(
                                        context,
                                        (file) async {
                                          try {
                                            showDialog(
                                              context: context,
                                              barrierDismissible: false,
                                              builder: (_) => const Center(
                                                child: LoadingOverlay(),
                                              ),
                                            );

                                            await provider.uploadClinicPhoto(
                                              context,
                                              currentClinic.id,
                                              file,
                                            );
                                            await details.load();

                                            if (context.mounted) {
                                              Navigator.pop(context);
                                              showSnackBar(
                                                context,
                                                AppLocalizations.of(
                                                  context,
                                                )!.imageUpdated,
                                              );
                                            }
                                          } catch (e) {
                                            if (context.mounted) {
                                              Navigator.pop(context);
                                              showSnackBar(
                                                context,
                                                AppLocalizations.of(
                                                  context,
                                                )!.unexpectedError,
                                                isError: true,
                                              );
                                            }
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ),

                              PositionedDirectional(
                                top: 16.h,
                                start: 16.w,
                                child: const BackButtonWidget(),
                              ),

                                                            ClinicProfileCard(
                                currentClinic: currentClinic,
                                currentUser: currentUser,
                                isMe: isMe,
                              ),
                            ],
                          ),

                          ClinicRatingCard(
                            clinic: currentClinic,
                            isMe: isMe,
                            isDoctor: currentUser?.role == UserType.vet,
                          ),

                          ClinicReviewsList(clinic: currentClinic),

                          SizedBox(height: 40.h),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
