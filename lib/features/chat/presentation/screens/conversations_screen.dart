import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/chat/presentation/cubit/conversations_cubit.dart';
import 'package:rafiq/features/chat/presentation/screens/chat_details_screen.dart';
import 'package:rafiq/features/chat/presentation/widgets/conversation_shimmer.dart';
import '../widgets/conversation_tile.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ConversationsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return RafiqScaffold(
      appBar: AppBar(title: Text(context.l10n.conversationsTitle)),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      body: Stack(
        children: [
          BlocBuilder<ConversationsCubit, ConversationsState>(
            builder: (context, state) {
              if (state.isLoading) return const ConversationShimmer();

              if (state.errorKey != null && state.conversations.isEmpty) {
                return ErrorStateView(
                  errorKey: state.errorKey,
                  onRetry: () => context.read<ConversationsCubit>().load(),
                );
              }

              final conversations = state.conversations;

              if (conversations.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble_outline, size: 60),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.noConversationsYet,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => context.read<ConversationsCubit>().load(),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: conversations.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final conversation = conversations[index];

                    return ConversationTile(
                      name: conversation.fullName,
                      lastMessage: conversation.lastMessageContent,
                      time: DateHelper.timeAgo(
                        conversation.lastMessageSentAt,
                        context,
                      ),
                      isOnline: state.onlineUsers.contains(
                        conversation.otherUserId,
                      ),
                      isTyping: state.typingUsers.contains(
                        conversation.otherUserId,
                      ),
                      photoUrl: conversation.photoUrl,
                      onTap: () {
                        final cubit = context.read<ConversationsCubit>();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatDetailsScreen(
                              otherUserId: conversation.otherUserId,
                              otherUserName: conversation.fullName,
                              otherUserPhotoUrl: conversation.photoUrl,
                            ),
                          ),
                        ).then((_) => cubit.load());
                      },
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
