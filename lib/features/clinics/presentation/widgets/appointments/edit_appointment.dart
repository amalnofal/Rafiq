import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/presentation/cubit/my_clinics_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/add_clinic_apppointment_dialog.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/add_pet_appointment_dialog.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/appointment_ui.dart';
import 'package:rafiq/features/clinics/presentation/widgets/book_clinic_appointment_dialog.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

/// Opens the edit dialog that fits the kind of [appointment]:
/// a doctor's clinic block, a private pet appointment, or a clinic booking.
void showEditAppointment(BuildContext context, AppointmentEntity appointment) {
  final isDoctor = context.read<ProfileCubit>().user?.role == UserType.vet;

  if (isDoctor && !appointment.hasPet) {
    showDialog(
      context: context,
      builder: (_) => AddClinicApppointmentDialog(appointment: appointment),
    );
    return;
  }

  if (appointment.isPrivate) {
    showDialog(
      context: context,
      builder: (_) => AddPetAppointmentDialog(appointment: appointment),
    );
    return;
  }

  final myClinics = context.read<MyClinicsCubit>().state.clinics;
  final clinic = myClinics
      .where((c) => c.id == appointment.clinicId)
      .firstOrNull;

  showDialog(
    context: context,
    builder: (_) => BookClinicAppointmentDialog(
      // A clinic of another doctor: only what the appointment knows about it.
      clinic: clinic ?? _clinicFromAppointment(context, appointment),
      appointment: appointment,
    ),
  );
}

ClinicEntity _clinicFromAppointment(
  BuildContext context,
  AppointmentEntity appointment,
) {
  return ClinicEntity(
    id: appointment.clinicId ?? 0,
    name: appointment.clinicName ?? context.l10n.clinicNameFallback,
    address: appointment.clinicAddress ?? "",
    openingTime: "00:00",
    closingTime: "00:00",
    workingDays: const {
      'Saturday': false,
      'Sunday': false,
      'Monday': false,
      'Tuesday': false,
      'Wednesday': false,
      'Thursday': false,
      'Friday': false,
    },
    specialization: "",
    phone: "",
    doctorName: "",
    doctorSpecialization: "",
    doctorSubSpecialization: "",
  );
}
