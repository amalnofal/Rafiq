import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/arabic_numbers_formatter.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/animated_input_area.dart';
import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_state_banner.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

/// The comment input: adds a comment, or edits one after [CommentComposerState.startEdit].
/// It needs a [CommentsCubit] and a [ProfileCubit] above it.
class CommentComposer extends StatefulWidget {
  const CommentComposer({super.key, this.onNewComment});

  /// Called when a new comment is sent (not an edit), before the server answers.
  final VoidCallback? onNewComment;

  @override
  State<CommentComposer> createState() => CommentComposerState();
}

class CommentComposerState extends State<CommentComposer> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  CommentEntity? _commentToEdit;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Puts [comment] in the input and switches to edit mode.
  void startEdit(CommentEntity comment) {
    setState(() {
      _commentToEdit = comment;
      _controller.text = comment.content;
    });
    _focusNode.requestFocus();
  }

  void _reset() {
    setState(() {
      _controller.clear();
      _commentToEdit = null;
    });
  }

  void _showError(String errorKey) {
    showSnackBar(context, errorMessage(context, errorKey), isError: true);
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final cubit = context.read<CommentsCubit>();
    final user = context.read<ProfileCubit>().user;
    if (user == null) return;

    FocusScope.of(context).unfocus();

    final editing = _commentToEdit;
    if (editing != null) {
      final errorKey = await cubit.edit(editing, text);
      if (!mounted) return;
      if (errorKey == null) {
        _reset();
      } else {
        _showError(errorKey);
      }
      return;
    }

    _controller.clear();
    widget.onNewComment?.call();
    final errorKey = await cubit.add(text, user);
    if (errorKey != null && mounted) _showError(errorKey);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_commentToEdit != null)
          CommentStatusBanner(
            text: context.l10n.editingCommentHint,
            onCancel: _reset,
          ),
        AnimatedInputArea(
          controller: _controller,
          focusNode: _focusNode,
          maxLines: 3,
          hintText: context.l10n.writeCommentHint,
          textDirection: ArabicToEnglishNumbersFormatter.getTextDirection(
            _controller.text,
          ),
          onChanged: (_) => setState(() {}),
          onSend: _send,
        ),
      ],
    );
  }
}
