import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/controller/community_provider.dart';

import 'package:rafiq/core/controller/user_provider.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/image_picker_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/back_button.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/core/widgets/smart_image_display.dart';
import 'package:rafiq/features/community/data/models/post_model.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/public_profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/pages/all_posts_screen.dart';
import 'package:rafiq/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:rafiq/features/profile/presentation/widgets/profile_posts_section.dart';
import 'package:rafiq/features/profile/presentation/widgets/user_specific_section.dart';

class ProfileScreen extends StatefulWidget {
  final UserModel user;
  final bool isMe;

  const ProfileScreen({super.key, required this.user, this.isMe = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  /// Only used when showing another user's profile.
  PublicProfileCubit? _publicCubit;

  // Only used for my own profile. The first time, the page waits for the
  // profile and the post details together. After that it shows what it has
  // and refreshes quietly.
  late bool _isLoadingMine;
  String? _myErrorKey;

  @override
  void initState() {
    super.initState();
    if (widget.isMe) {
      final hasFreshProfile = context.read<ProfileCubit>().hasFreshProfile;
      _isLoadingMine = !hasFreshProfile;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _loadMyProfile(refresh: hasFreshProfile),
      );
    } else {
      _publicCubit = getIt<PublicProfileCubit>(
        param1: widget.user.id,
        param2: context.read<CommunityProvider>().getPostDetails,
      )..load();
    }
  }

  @override
  void dispose() {
    _publicCubit?.close();
    super.dispose();
  }

  /// A refresh ([refresh] = true) keeps the current content on failure.
  Future<void> _loadMyProfile({bool refresh = false}) async {
    if (!refresh) {
      setState(() {
        _isLoadingMine = true;
        _myErrorKey = null;
      });
    }

    final userProvider = context.read<UserProvider>();
    final errorKey = await userProvider.loadUserData();
    if (errorKey == null) await _loadPostDetails(userProvider);

    if (!mounted) return;
    setState(() {
      _isLoadingMine = false;
      _myErrorKey = refresh ? null : errorKey;
    });
  }

  Future<void> _loadPostDetails(UserProvider userProvider) async {
    final posts = userProvider.user?.posts;
    if (posts == null || !mounted) return;

    final communityProvider = context.read<CommunityProvider>();
    try {
      await Future.wait(
        posts.map((p) => communityProvider.getPostDetails(p.id)),
      );
    } catch (_) {
      // The posts already in the profile are still shown.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isMe) {
      return BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) =>
            _buildPage(
              context,
              currentUser: state.user ?? widget.user,
              isLoading: _isLoadingMine,
              errorKey: _myErrorKey,
              onRetry: _loadMyProfile,
            ),
      );
    }

    return BlocProvider.value(
      value: _publicCubit!,
      child: BlocConsumer<PublicProfileCubit, PublicProfileState>(
        listenWhen: (_, curr) =>
            curr is PublicProfileLoaded && curr.followFailed,
        listener: (context, _) =>
            showSnackBar(context, context.l10n.unexpectedError, isError: true),
        builder: (context, state) => _buildPage(
          context,
          currentUser: state is PublicProfileLoaded ? state.user : widget.user,
          isLoading: state is PublicProfileLoading,
          errorKey: state is PublicProfileError ? state.errorKey : null,
          onRetry: _publicCubit!.load,
          onToggleFollow: state is PublicProfileLoaded && !state.isFollowBusy
              ? _publicCubit!.toggleFollow
              : null,
        ),
      ),
    );
  }

  Widget _buildPage(
    BuildContext context, {
    required UserModel currentUser,
    required VoidCallback onRetry,
    bool isLoading = false,
    String? errorKey,
    VoidCallback? onToggleFollow,
  }) {
    // Until everything is loaded, the whole page shows the loader or the error.
    if (isLoading || errorKey != null) {
      return RafiqScaffold(
        padding: EdgeInsets.zero,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: isLoading
                    ? const CircularProgressIndicator.adaptive()
                    : ErrorStateView(errorKey: errorKey, onRetry: onRetry),
              ),
              PositionedDirectional(
                top: 16.h,
                start: 16.w,
                child: const BackButtonWidget(),
              ),
            ],
          ),
        ),
      );
    }

    final userProvider = context.read<UserProvider>();
    String? coverPath;
    if (widget.isMe && userProvider.localCoverImage != null) {
      coverPath = userProvider.localCoverImage!.path;
    } else {
      coverPath = currentUser.coverUrl;
    }

    return RafiqScaffold(
      padding: EdgeInsets.zero,
      body: RefreshIndicator(
        onRefresh: () async {
          if (widget.isMe) {
            await _loadMyProfile(refresh: true);
          } else {
            await _publicCubit!.load();
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 150.h,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: (coverPath != null && coverPath.isNotEmpty)
                          ? SmartImageDisplay(
                              path: coverPath,
                              height: 135.h,
                              radius: 0,
                              fit: BoxFit.cover,
                              showLoader: false,
                            )
                          : null,
                    ),

                    if (widget.isMe)
                      PositionedDirectional(
                        top: 16.h,
                        end: 16.w,
                        child: CircleIconButton(
                          bgColor: Theme.of(context).cardColor,
                          "assets/icons/camera.svg",
                          size: 35.h,
                          onTap: () {
                            ImagePickerHelper.showOptionSheet(context, (
                              file,
                            ) async {
                              try {
                                await userProvider.uploadCoverImage(file);
                                if (context.mounted) {
                                  showSnackBar(
                                    context,
                                    context.l10n.imageUpdated,
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  showSnackBar(
                                    context,
                                    context.l10n.unexpectedError,
                                    isError: true,
                                  );
                                }
                              }
                            });
                          },
                        ),
                      ),

                    PositionedDirectional(
                      top: 16.h,
                      start: 16.w,
                      child: const BackButtonWidget(),
                    ),

                    Padding(
                      padding: EdgeInsets.only(top: 90.h),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.padding,
                        ),
                        child: ProfileHeaderCard(
                          user: currentUser,
                          isMe: widget.isMe,
                          onToggleFollow: onToggleFollow,
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.padding,
                  ),
                  child: Builder(
                    builder: (context) {
                      final List<PostModel> userPosts =
                          currentUser.posts ?? [];

                      return Column(
                        children: [
                          UserSpecificSection(
                            user: currentUser,
                            isMe: widget.isMe,
                          ),
                          ProfilePostsSection(
                            key: ValueKey(currentUser.posts?.length ?? 0),
                            posts: userPosts,
                            isMe: widget.isMe,
                            onSeeAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AllPostsScreen(posts: userPosts),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
