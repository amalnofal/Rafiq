import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';

/// How an appointment is shown: status color and text.
extension AppointmentUi on AppointmentEntity {
  /// A doctor's clinic block has no pet (the name is empty or "-").
  bool get hasPet => petName.isNotEmpty && petName.trim() != '-';

  Color get statusColor => switch (status) {
    AppointmentStatus.completed => const Color(0xFF34C759),
    AppointmentStatus.pending => const Color(0xFFE87E41),
    AppointmentStatus.confirmed => const Color(0xFF155DFC),
    AppointmentStatus.cancelled ||
    AppointmentStatus.unknown => Colors.grey[600]!,
  };

  String statusText(BuildContext context) => switch (status) {
    AppointmentStatus.completed => context.l10n.completed,
    AppointmentStatus.pending => context.l10n.pending,
    AppointmentStatus.confirmed => context.l10n.confirmed,
    AppointmentStatus.cancelled || AppointmentStatus.unknown => statusLabel,
  };
}
