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

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  static const List<Widget> _screens = [
    HomeScreen(), // 0
    CommunityScreen(), // 1
    SmartCollarScreen(), // 2 (center button)
    ClinicsScreen(), // 3
    StoreScreen(), // 4
  ];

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
            body: IndexedStack(index: index, children: _screens),
            bottomNavigationBar: CustomNavBar(
              currentIndex: index,
              onTap: navigation.setIndex,
              onFabTap: () => navigation.setIndex(2),
            ),
          );
        },
      ),
    );
  }
}
