import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';

/// A read-only field that opens a picker (date, time) when tapped.
class AppointmentPickField extends StatefulWidget {
  const AppointmentPickField({
    super.key,
    required this.text,
    required this.icon,
    required this.onTap,
    this.hintText,
  });

  /// What the field shows. Empty shows [hintText].
  final String text;
  final String icon;
  final String? hintText;
  final VoidCallback onTap;

  @override
  State<AppointmentPickField> createState() => _AppointmentPickFieldState();
}

class _AppointmentPickFieldState extends State<AppointmentPickField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(AppointmentPickField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CustomTextField(
          controller: _controller,
          hintText: widget.hintText,
          prefixIcon: widget.icon,
        ),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(onTap: widget.onTap),
          ),
        ),
      ],
    );
  }
}
