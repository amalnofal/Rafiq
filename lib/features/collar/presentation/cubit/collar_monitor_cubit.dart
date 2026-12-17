import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/collar/domain/entities/ai_diagnosis.dart';
import 'package:rafiq/features/collar/domain/entities/collar_reading.dart';
import 'package:rafiq/features/collar/domain/repositories/collar_repository.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_error_key.dart';

part 'collar_monitor_state.dart';

/// Watches ONE pet's collar: the latest reading every few seconds (near
/// real-time polling) and the AI diagnosis. Each screen that shows live data
/// creates its own cubit and closes it, which stops the timer.
class CollarMonitorCubit extends Cubit<CollarMonitorState> {
  CollarMonitorCubit(this._repository) : super(const CollarMonitorState());

  static const _pollInterval = Duration(seconds: 3);

  /// How many heart-rate values the bars show.
  static const historySize = 9;

  final CollarRepository _repository;

  Timer? _timer;
  int? _petId;

  // Changes on every start/stop, so a late answer for an old pet is ignored.
  int _session = 0;
  bool _fetching = false;

  // Ignore emits after the cubit is closed.
  @override
  void emit(CollarMonitorState state) {
    if (!isClosed) super.emit(state);
  }

  /// Starts watching [petId]. Calling it again for the same pet does nothing
  /// (never a second timer). Another pet starts again from an empty state.
  void start(int petId) {
    if (petId <= 0) return;
    if (_petId == petId && _timer != null) return;

    _timer?.cancel();
    _petId = petId;
    _session++;
    _fetching = false;

    emit(CollarMonitorState(petId: petId, isLoading: true, isAiLoading: true));
    _fetchReading(petId);
    loadDiagnosis();
    _timer = Timer.periodic(_pollInterval, (_) => _fetchReading(petId));
  }

  /// Stops watching and forgets the data of the pet.
  void stop() {
    _timer?.cancel();
    _timer = null;
    _petId = null;
    _session++;
    _fetching = false;
    emit(const CollarMonitorState());
  }

  /// Pull-to-refresh: loads the reading and the diagnosis now.
  Future<void> refresh() async {
    final petId = _petId;
    if (petId == null) return;
    await Future.wait([_fetchReading(petId), loadDiagnosis()]);
  }

  Future<void> _fetchReading(int petId) async {
    if (_fetching) return;
    _fetching = true;
    final session = _session;
    try {
      final reading = await _repository.getLatestReading(
        petId,
        after: state.reading?.timestamp,
      );
      if (session != _session) return;

      // A null answer (204) or the same time again is not a new reading.
      final isNew = reading != null && reading.timestamp != state.reading?.timestamp;
      emit(
        state.copyWith(
          reading: reading,
          isLoading: false,
          heartRateHistory: isNew
              ? _withNewest(state.heartRateHistory, reading.heartRateBpm ?? 0)
              : null,
          clearReadingError: true,
        ),
      );
    } catch (e) {
      if (session != _session) return;
      emit(state.copyWith(isLoading: false, readingErrorKey: collarErrorKey(e)));
    } finally {
      if (session == _session) _fetching = false;
    }
  }

  List<double> _withNewest(List<double> history, double value) {
    final all = [...history, value];
    return all.length > historySize
        ? all.sublist(all.length - historySize)
        : all;
  }

  Future<void> loadDiagnosis() async {
    final petId = _petId;
    if (petId == null) return;
    final session = _session;

    if (state.diagnosis == null) {
      emit(
        state.copyWith(
          isAiLoading: true,
          aiCollecting: false,
          clearAiError: true,
        ),
      );
    }

    try {
      final diagnosis = await _repository.getAiDiagnosis(petId);
      if (session != _session) return;
      emit(
        state.copyWith(
          diagnosis: diagnosis,
          isAiLoading: false,
          aiCollecting: false,
          clearAiError: true,
        ),
      );
    } on BadRequestFailure {
      if (session != _session) return;
      emit(state.copyWith(isAiLoading: false, aiCollecting: true));
    } catch (e) {
      if (session != _session) return;
      emit(state.copyWith(isAiLoading: false, aiErrorKey: collarErrorKey(e)));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
