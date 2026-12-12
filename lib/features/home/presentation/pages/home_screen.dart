import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/home/presentation/widgets/app_bar/home_app_bar.dart';
import 'package:rafiq/features/home/presentation/widgets/empty_home/home_empty_state.dart';
import 'package:rafiq/features/home/presentation/widgets/dashboard/home_dashboard.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_profile_cubit.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedPetIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isProfileLoading = context.select<ProfileCubit, bool>(
      (cubit) => cubit.state is ProfileLoading,
    );
    final myPets = context.watch<PetsCubit>().state.pets;

    if (isProfileLoading && myPets.isEmpty) {
      return RafiqScaffold(
        padding: EdgeInsets.only(
          top: AppDimensions.paddingS,
          left: AppDimensions.paddingS,
          right: AppDimensions.paddingS,
        ),
        appBar: homeAppBar(),
        body: const LoadingOverlay(),
        hasMainBottomNav: true,
      );
    }

    if (_selectedPetIndex >= myPets.length && myPets.isNotEmpty) {
      _selectedPetIndex = 0;
    }

    final currentPet = myPets.isNotEmpty ? myPets[_selectedPetIndex] : null;

    return RafiqScaffold(
      padding: EdgeInsets.only(
        top: AppDimensions.paddingS,
        left: AppDimensions.paddingS,
        right: AppDimensions.paddingS,
      ),
      appBar: homeAppBar(),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<ProfileCubit>().refresh();

          if (!context.mounted) return;
          final pets = context.read<PetsCubit>().state.pets;
          if (pets.isNotEmpty) {
            final index = _selectedPetIndex < pets.length
                ? _selectedPetIndex
                : 0;
            await context.read<PetProfileCubit>().load(pets[index].id);
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: 20.h),
          child: myPets.isEmpty
              ? const HomeEmptyState()
              : HomeDashboard(
                  pets: myPets,
                  currentPet: currentPet!,
                  onPetChanged: (index) {
                    // The dashboard loads the profile of the new pet.
                    setState(() {
                      _selectedPetIndex = index;
                    });
                  },
                ),
        ),
      ),
      hasMainBottomNav: true,
    );
  }
}
