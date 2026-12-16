part of 'collar_monitor_cubit.dart';

class CollarMonitorState extends Equatable {
  const CollarMonitorState({
    this.petId,
    this.reading,
    this.isLoading = false,
    this.readingErrorKey,
    this.diagnosis,
    this.isAiLoading = false,
    this.aiCollecting = false,
    this.aiErrorKey,
  });

  /// The pet being watched. Null when nothing is watched.
  final int? petId;

  /// The latest reading. Kept when a later call fails.
  final CollarReading? reading;

  /// The first reading is loading and there is nothing to show yet.
  final bool isLoading;

  /// The last readings call failed (the old reading, if any, stays).
  final String? readingErrorKey;

  final AiDiagnosis? diagnosis;
  final bool isAiLoading;

  /// The server has too few readings for a diagnosis yet.
  final bool aiCollecting;
  final String? aiErrorKey;

  CollarMonitorState copyWith({
    CollarReading? reading,
    bool? isLoading,
    String? readingErrorKey,
    bool clearReadingError = false,
    AiDiagnosis? diagnosis,
    bool? isAiLoading,
    bool? aiCollecting,
    String? aiErrorKey,
    bool clearAiError = false,
  }) => CollarMonitorState(
    petId: petId,
    reading: reading ?? this.reading,
    isLoading: isLoading ?? this.isLoading,
    readingErrorKey: clearReadingError
        ? null
        : (readingErrorKey ?? this.readingErrorKey),
    diagnosis: diagnosis ?? this.diagnosis,
    isAiLoading: isAiLoading ?? this.isAiLoading,
    aiCollecting: aiCollecting ?? this.aiCollecting,
    aiErrorKey: clearAiError ? null : (aiErrorKey ?? this.aiErrorKey),
  );

  @override
  List<Object?> get props => [
    petId,
    reading,
    isLoading,
    readingErrorKey,
    diagnosis,
    isAiLoading,
    aiCollecting,
    aiErrorKey,
  ];
}
