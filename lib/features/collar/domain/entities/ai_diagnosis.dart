/// The AI health result for a pet. The backend computes it.
class AiDiagnosis {
  const AiDiagnosis({
    required this.motionStatus,
    required this.vitalStatus,
    required this.finalStatus,
    required this.motionReasons,
    required this.vitalReasons,
    required this.combinedReasons,
    required this.severityScore,
    required this.alertLevel,
  });

  final String motionStatus;
  final String vitalStatus;
  final String finalStatus;
  final List<String> motionReasons;
  final List<String> vitalReasons;
  final List<String> combinedReasons;
  final int severityScore;
  final String alertLevel;
}
