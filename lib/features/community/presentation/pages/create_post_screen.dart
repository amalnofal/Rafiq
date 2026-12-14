import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/post_categories_selector.dart';
import 'package:rafiq/features/community/presentation/widgets/post_input_area.dart';
import 'package:rafiq/features/community/presentation/widgets/post_tips_card.dart';
import 'package:rafiq/features/community/presentation/widgets/post_user_header.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class CreatePostScreen extends StatefulWidget {
  final PostEntity? postToEdit;

  const CreatePostScreen({super.key, this.postToEdit});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _postController = TextEditingController();

  final List<File> _selectedImages = [];
  List<PostMedia> _existingMedia = [];
  final List<int> _mediaIdsToRemove = [];

  final List<int> _selectedCategoryIds = [];

  @override
  void initState() {
    super.initState();

    if (widget.postToEdit != null) {
      final post = widget.postToEdit!;
      _postController.text = post.text;
      _selectedCategoryIds.addAll(post.categories.map((c) => c.id));
      _existingMedia = List.from(post.media);
    }

    _postController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  Future<void> _handlePostAction({
    required bool isEditing,
    required UserEntity currentUser,
  }) async {
    final cubit = context.read<CommunityCubit>();

    final selectedCategories = _selectedCategoryIds
        .map(PostCategory.fromId)
        .toList();

    if (isEditing) {
      final errorKey = await cubit.updatePost(
        post: widget.postToEdit!,
        text: _postController.text.trim(),
        categories: selectedCategories,
        newMediaFiles: _selectedImages,
        mediaIdsToRemove: _mediaIdsToRemove,
      );

      if (!mounted) return;

      if (errorKey == null) {
        Navigator.of(context).pop(true);
      } else {
        showSnackBar(
          context,
          imageUploadErrorMessage(context, errorKey),
          isError: true,
        );
      }
    } else {
      final tempMedia = _selectedImages
          .asMap()
          .entries
          .map((e) => PostMedia(id: e.key, url: e.value.path))
          .toList();

      final tempPost = PostEntity(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
        userId: currentUser.id,
        user: currentUser,
        text: _postController.text.trim(),
        categories: selectedCategories,
        media: tempMedia,
        isUploading: true,
      );

      // The upload runs in the background, so the screen closes at once.
      cubit.createPost(tempPost: tempPost, mediaFiles: _selectedImages);
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<ProfileCubit>().user;
    final isEditing = widget.postToEdit != null;

    final isLoading = context.watch<CommunityCubit>().state.isBusy;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bool hasContent =
        _postController.text.trim().isNotEmpty ||
        _selectedImages.isNotEmpty ||
        _existingMedia.isNotEmpty;

    final bool hasCategory = _selectedCategoryIds.isNotEmpty;
    final bool isButtonEnabled = hasContent && hasCategory;

    return Stack(
      children: [
        RafiqScaffold(
          appBar: AppBar(
            title: Text(
              isEditing
                  ? AppLocalizations.of(context)!.editPost
                  : AppLocalizations.of(context)!.newPostTitle,
            ),
            actions: [
              Padding(
                padding: EdgeInsets.all(AppDimensions.padding),
                child: CustomButton(
                  title: isEditing
                      ? AppLocalizations.of(context)!.save
                      : AppLocalizations.of(context)!.postBtn,
                  height: 35.h,
                  width: 80.w,
                  radius: 50.r,
                  elevation: 0,
                  onPressed: (isButtonEnabled && !isLoading)
                      ? () => _handlePostAction(
                          isEditing: isEditing,
                          currentUser: currentUser,
                        )
                      : null,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PostUserHeader(user: currentUser),
                SizedBox(height: 20.h),

                PostInputArea(
                  controller: _postController,
                  selectedImages: _selectedImages,
                  existingMedia: _existingMedia,
                  onImageAdded: (file) {
                    if (!mounted) return;
                    setState(() {
                      _selectedImages.add(file);
                    });
                  },
                  onNewImageRemoved: (index) {
                    if (!mounted) return;
                    setState(() {
                      _selectedImages.removeAt(index);
                    });
                  },
                  onExistingImageRemoved: (index) {
                    if (!mounted) return;
                    setState(() {
                      _mediaIdsToRemove.add(_existingMedia[index].id);
                      _existingMedia.removeAt(index);
                    });
                  },
                ),

                SizedBox(height: 16.h),

                PostCategoriesSelector(
                  selectedIds: _selectedCategoryIds,
                  onToggle: (id) {
                    if (!mounted) return;

                    setState(() {
                      if (_selectedCategoryIds.contains(id)) {
                        _selectedCategoryIds.remove(id);
                      } else {
                        _selectedCategoryIds.add(id);
                      }
                    });
                  },
                ),

                SizedBox(height: 20.h),

                const PostTipsCard(),

                SizedBox(height: 30.h),
              ],
            ),
          ),
        ),

        if (isLoading) const Positioned.fill(child: LoadingOverlay()),
      ],
    );
  }
}
