import 'package:rafiq/features/collar/domain/entities/ai_diagnosis.dart';
import 'package:rafiq/features/collar/domain/entities/collar_reading.dart';

/// Collar data of a pet. Methods throw a `Failure`.
abstract class CollarRepository {
  /// The newest reading. With [after], only a reading newer than that time.
  /// Returns null when there is nothing new (HTTP 204).
  Future<CollarReading?> getLatestReading(int petId, {String? after});

  /// Throws `BadRequestFailure` while the model has too few readings.
  Future<AiDiagnosis> getAiDiagnosis(int petId);
}
