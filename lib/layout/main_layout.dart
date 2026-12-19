import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/widgets/custom_nav_bar.dart';
import 'package:rafiq/features/clinics/presentation/pages/clinics_screen.dart';
import 'package:rafiq/features/home/presentation/pages/home_screen.dart';
import 'package:rafiq/features/community/presentation/pages/community_screen.dart';
import 'package:rafiq/features/collar/presentation/pages/smart_collar_screen.dart';
import 'package:rafiq/features/store/presentation/pages/store_screen.dart';
import 'package:rafiq/layout/navigation_cubit.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_profile_cubit.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  static const List<Widget> _screens = [
    HomeScreen(), // 0
    CommunityScreen(), // 1
    SmartCollarScreen(), // 2 (center button)
    ClinicsScreen(), // 3
    StoreScreen(), // 4
  ];

  /// One scroll controller per tab. Each tab gets it as its primary
  /// controller, so tapping the active tab can scroll that tab to the top.
  final List<ScrollController> _controllers = List.generate(
    _screens.length,
    (_) => ScrollController(),
  );

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onTabTap(NavigationCubit navigation, int index) {
    if (index != navigation.state) {
      navigation.setIndex(index);
      return;
    }
    // The tab is already open: go back to its top.
    for (final position in _controllers[index].positions) {
      if (position.pixels > 0) {
        position.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        // The pet profile shown on the home dashboard.
        BlocProvider(create: (_) => getIt<PetProfileCubit>()),
      ],
      child: BlocBuilder<NavigationCubit, int>(
        builder: (context, index) {
          final navigation = context.read<NavigationCubit>();

          return Scaffold(
            body: IndexedStack(
              index: index,
              children: [
                for (var i = 0; i < _screens.length; i++)
                  PrimaryScrollController(
                    controller: _controllers[i],
                    child: _screens[i],
                  ),
              ],
            ),
            bottomNavigationBar: CustomNavBar(
              currentIndex: index,
              onTap: (i) => _onTabTap(navigation, i),
              onFabTap: () => _onTabTap(navigation, 2),
            ),
          );
        },
      ),
    );
  }
}
