import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/no_internet_widget.dart';
import 'package:rafiq/core/widgets/search_header.dart';
import 'package:rafiq/features/community/presentation/cubit/user_search_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/pages/profile_screen.dart';

class CommunitySearchScreen extends StatelessWidget {
  const CommunitySearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<UserSearchCubit>(),
      child: const _CommunitySearchView(),
    );
  }
}

class _CommunitySearchView extends StatefulWidget {
  const _CommunitySearchView();

  @override
  State<_CommunitySearchView> createState() => _CommunitySearchViewState();
}

class _CommunitySearchViewState extends State<_CommunitySearchView> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<UserSearchCubit>().search(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Column(
        children: [
          SearchHeader(
            controller: _searchController,
            onChanged: _onSearchChanged,
          ),
          Expanded(
            child: BlocBuilder<UserSearchCubit, UserSearchState>(
              builder: (context, state) => _buildBody(theme, state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme, UserSearchState state) {
    if (state is UserSearchLoading) {
      return Center(
        child: CircularProgressIndicator(color: theme.colorScheme.primary),
      );
    }

    if (state is UserSearchError) {
      return NoInternetWidget(
        onRetry: () => context.read<UserSearchCubit>().search(state.query),
      );
    }

    // Nothing typed yet.
    if (state is! UserSearchLoaded) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 80.w,
              color: theme.colorScheme.onSecondary,
            ),
            SizedBox(height: 16.h),
            Text(
              context.l10n.searchStartMessage,
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
      );
    }

    // No results.
    if (state.users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 85.w),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                context.l10n.noSearchResults(state.query),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      );
    }

    // Results.
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      itemCount: state.users.length,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final user = state.users[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: EdgeInsets.all(2.r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: CircleAvatar(
              radius: 24.r,
              backgroundColor: Colors.grey[100],
              backgroundImage:
                  user.photoUrl != null && user.photoUrl!.isNotEmpty
                  ? CachedNetworkImageProvider(user.photoUrl!)
                  : const AssetImage("assets/images/user_placeholder.jpg")
                        as ImageProvider,
            ),
          ),
          title: Text(
            user.fullName,
            style: theme.textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          onTap: () {
            final currentUserId = context.read<ProfileCubit>().user?.id;

            final isMyProfile =
                currentUserId != null && currentUserId == user.id;

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ProfileScreen(user: user, isMe: isMyProfile),
              ),
            );
          },
        );
      },
    );
  }
}
