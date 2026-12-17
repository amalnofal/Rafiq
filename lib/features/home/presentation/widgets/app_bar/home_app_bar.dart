import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/features/chat/presentation/screens/conversations_screen.dart';
import 'package:rafiq/features/home/presentation/widgets/app_bar/settings_icon.dart';
import 'package:rafiq/features/home/presentation/widgets/app_bar/user_greeting.dart';
import 'package:rafiq/features/home/presentation/widgets/app_bar/badged_icon_button.dart';

AppBar homeAppBar() {
  return AppBar(
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        UserGreeting(),
        Row(
          children: [
            // Chat icon
            BadgedIconButton(
              iconPath: "assets/icons/chat.svg",
              onTap: (context) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ConversationsScreen(),
                  ),
                );
              },
            ),
            SizedBox(width: AppDimensions.paddingM),

            // Settings icon
            SettingsIcon(),
          ],
        ),
      ],
    ),
  );
}
