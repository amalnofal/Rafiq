import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/animated_input_area.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/helper/arabic_numbers_formatter.dart';
import 'package:rafiq/features/chat/presentation/widgets/chat_bubble.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/pages/profile_screen.dart';
import '../cubit/chat_messages_cubit.dart';
import '../widgets/chat_shimmer_loading.dart';
import 'package:rafiq/core/widgets/network_avatar.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class ChatDetailsScreen extends StatefulWidget {
  final String otherUserId;
  final String otherUserName;
  final String? otherUserPhotoUrl;

  const ChatDetailsScreen({
    super.key,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserPhotoUrl,
  });

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatMessagesCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<ChatMessagesCubit>(param1: widget.otherUserId)..load();
    _messageController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _cubit.close();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    _scrollToBottom();

    final errorKey = await _cubit.send(text);
    if (errorKey != null && mounted) {
      showSnackBar(
        context,
        errorMessage(context, errorKey),
        isError: true,
      );
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  // True when both dates are on the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Date separator (today, yesterday, or the full date)
  Widget _buildDateSeparator(DateTime date, BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);
    final difference = today.difference(messageDate).inDays;

    String dateText;
    if (difference == 0) {
      dateText = context.l10n.today;
    } else if (difference == 1) {
      dateText = context.l10n.yesterday;
    } else {
      // Plain date for older days
      dateText =
          "${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}";
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 16.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        dateText,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(value: _cubit, child: _buildScreen(context));
  }

  Widget _buildScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            final basicUserModel = UserModel(
              id: widget.otherUserId,
              firstName: widget.otherUserName,
              lastName: '',
              email: '',
              role: UserType.petOwner,
              photoUrl: widget.otherUserPhotoUrl,
            );

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ProfileScreen(user: basicUserModel, isMe: false),
              ),
            );
          },
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(3.r),
                width: 45.r,
                height: 45.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    width: 2.w,
                  ),
                ),
                child: NetworkAvatar(
                  radius: 25,
                  backgroundColor: AppColors.kNeutral100,
                  url: widget.otherUserPhotoUrl,
                ),
              ),
              SizedBox(width: 12.w),
              BlocBuilder<ChatMessagesCubit, ChatMessagesState>(
                builder: (context, state) {
                  final isOnline = state.isOtherUserOnline;
                  final isTyping = state.isOtherUserTyping;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.otherUserName,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      // Show "typing..." or "online"
                      if (isTyping)
                        Text(
                          context.l10n.isTyping,
                          style: Theme.of(context).textTheme.labelSmall!,
                        )
                      else if (isOnline)
                        Text(
                          context.l10n.online,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<ChatMessagesCubit, ChatMessagesState>(
              listenWhen: (prev, curr) =>
                  prev.messages.length != curr.messages.length,
              listener: (context, state) => _scrollToBottom(),
              builder: (context, state) {
                if (state.isLoading) return const ChatShimmerLoading();

                if (state.errorKey != null && state.messages.isEmpty) {
                  return ErrorStateView(
                    errorKey: state.errorKey,
                    onRetry: _cubit.load,
                  );
                }

                final reversedMessages = state.messages.reversed.toList();

                return ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  padding: EdgeInsets.all(AppDimensions.padding),
                  itemCount: reversedMessages.length,
                  itemBuilder: (context, index) {
                    final message = reversedMessages[index];
                    final currentMessageDate = message.sentAt.toLocal();

                    bool showDateSeparator = false;

                    if (index == reversedMessages.length - 1) {
                      showDateSeparator = true;
                    } else {
                      final previousMessageDate = reversedMessages[index + 1]
                          .sentAt
                          .toLocal();

                      if (!_isSameDay(
                        currentMessageDate,
                        previousMessageDate,
                      )) {
                        showDateSeparator = true;
                      }
                    }

                    return Column(
                      children: [
                        if (showDateSeparator)
                          _buildDateSeparator(currentMessageDate, context),

                        ChatBubble(
                          message: message.content,
                          time: TimeOfDay.fromDateTime(
                            currentMessageDate,
                          ).format(context),
                          isMe: message.senderId != widget.otherUserId,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          Container(
            color: Theme.of(context).cardColor,
            child: AnimatedInputArea(
              controller: _messageController,
              hintText: context.l10n.writeMessageHint,
              textDirection: ArabicToEnglishNumbersFormatter.getTextDirection(
                _messageController.text,
              ),
              onChanged: (text) {
                setState(() {});
                _cubit.notifyTyping();
              },
              onSend: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
