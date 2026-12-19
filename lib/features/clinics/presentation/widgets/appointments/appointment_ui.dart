import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/core/constants/status_palette.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// How an appointment is shown: status color and text.
extension AppointmentUi on AppointmentEntity {
  /// A doctor's clinic block has no pet (the name is empty or "-").
  bool get hasPet => petName.isNotEmpty && petName.trim() != '-';

  Color get statusColor => switch (status) {
    AppointmentStatus.completed => StatusPalette.completed.color,
    AppointmentStatus.pending => StatusPalette.pending.color,
    AppointmentStatus.confirmed => StatusPalette.confirmed.color,
    AppointmentStatus.cancelled ||
    AppointmentStatus.unknown => AppColors.kNeutral600,
  };

  String statusText(BuildContext context) => switch (status) {
    AppointmentStatus.completed => context.l10n.completed,
    AppointmentStatus.pending => context.l10n.pending,
    AppointmentStatus.confirmed => context.l10n.confirmed,
    AppointmentStatus.cancelled || AppointmentStatus.unknown => statusLabel,
  };
}
