import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/clinics/presentation/cubit/my_clinics_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/add_clinic_apppointment_dialog.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/add_pet_appointment_dialog.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_type_selector.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

/// Starts the "add appointment" flow of the "+" button.
/// A pet owner books for a pet. A doctor first picks the type (pet or clinic).
/// When the user has no pet or clinic yet, an alert leads to the add screen.
void showAddAppointmentFlow(BuildContext context) {
  final pets = context.read<PetsCubit>().state.pets;
  final myClinics = context.read<MyClinicsCubit>().state.clinics;
  final isDoctor = context.read<ProfileCubit>().user?.role == UserType.vet;

  void showEmptyAlert({
    required String title,
    required String description,
    required String buttonText,
    required String route,
  }) {
    showDialog(
      context: context,
      builder: (alertContext) => CustomInfoDialog(
        title: title,
        description: description,
        confirmBtnText: buttonText,
        mainColor: Theme.of(context).colorScheme.primary,
        onConfirm: () {
          Navigator.pop(alertContext);
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }

  void openPetAppointment() {
    if (pets.isEmpty) {
      showEmptyAlert(
        title: context.l10n.noPetsFoundTitle,
        description: context.l10n.noPetsFoundDescription,
        buttonText: context.l10n.addPetBtn,
        route: '/add_pet_screen',
      );
    } else {
      showDialog(
        context: context,
        builder: (_) => const AddPetAppointmentDialog(),
      );
    }
  }

  void openClinicAppointment() {
    if (myClinics.isEmpty) {
      showEmptyAlert(
        title: context.l10n.noClinicsFoundTitle,
        description: context.l10n.noClinicsFoundDescription,
        buttonText: context.l10n.addClinicBtn,
        route: '/add_clinic_screen',
      );
    } else {
      showDialog(
        context: context,
        builder: (_) => const AddClinicApppointmentDialog(),
      );
    }
  }

  if (!isDoctor) {
    openPetAppointment();
    return;
  }

  showDialog(
    context: context,
    builder: (dialogContext) => AppointmentTypeSelector(
      onPetAppointmentTap: () {
        Navigator.pop(dialogContext);
        openPetAppointment();
      },
      onClinicAppointmentTap: () {
        Navigator.pop(dialogContext);
        openClinicAppointment();
      },
    ),
  );
}
