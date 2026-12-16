import 'package:rafiq/features/collar/domain/entities/ai_diagnosis.dart';

class AiDiagnosisModel extends AiDiagnosis {
  const AiDiagnosisModel({
    required super.motionStatus,
    required super.vitalStatus,
    required super.finalStatus,
    required super.motionReasons,
    required super.vitalReasons,
    required super.combinedReasons,
    required super.severityScore,
    required super.alertLevel,
  });

  factory AiDiagnosisModel.fromJson(Map<String, dynamic> json) {
    final data = (json.containsKey('data') && json['data'] != null)
        ? json['data']
        : json;

    List<String> motionR = [];
    List<String> vitalR = [];
    List<String> combinedR = [];

    if (data['reason'] != null && data['reason'] is Map) {
      motionR = List<String>.from(data['reason']['motion'] ?? []);
      vitalR = List<String>.from(data['reason']['vital'] ?? []);
      combinedR = List<String>.from(data['reason']['combined'] ?? []);
    } else {
      motionR = List<String>.from(
        data['motionReasons'] ?? data['motion_reasons'] ?? [],
      );
      vitalR = List<String>.from(
        data['vitalReasons'] ?? data['vital_reasons'] ?? [],
      );
      combinedR = List<String>.from(
        data['combinedReasons'] ?? data['combined_reasons'] ?? [],
      );
    }

    return AiDiagnosisModel(
      motionStatus: data['motionStatus'] ?? data['motion_status'] ?? 'Unknown',
      vitalStatus: data['vitalStatus'] ?? data['vital_status'] ?? 'Unknown',
      finalStatus: data['finalStatus'] ?? data['final_status'] ?? 'Unknown',
      motionReasons: motionR,
      vitalReasons: vitalR,
      combinedReasons: combinedR,
      severityScore:
          ((data['severityScore'] ?? data['severity_score']) as num?)
              ?.toInt() ??
          0,
      alertLevel: data['alertLevel'] ?? data['alert_level'] ?? 'Unknown',
    );
  }
}
