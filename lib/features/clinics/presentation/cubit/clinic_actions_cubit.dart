import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_input.dart';
import 'package:rafiq/features/clinics/domain/repositories/clinic_repository.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_error_key.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

part 'clinic_actions_state.dart';

/// Add, edit, delete a clinic and change its photo. My clinics come with the
/// profile, so after every change we reload the profile.
class ClinicActionsCubit extends Cubit<ClinicActionsState> {
  ClinicActionsCubit(this._repository, this._profileCubit)
    : super(const ClinicActionsState());

  final ClinicRepository _repository;
  final ProfileCubit _profileCubit;

  /// Loads the full clinic data for the edit form. Returns null on failure.
  Future<ClinicEntity?> loadForEdit(int clinicId) async {
    try {
      return await _repository.getClinicForEdit(clinicId);
    } catch (_) {
      return null;
    }
  }

  /// Adds a clinic, or edits it when [clinicId] is given.
  /// Returns null on success, or an error key.
  Future<String?> save(ClinicInput input, {int? clinicId}) async {
    if (state.isBusy) return 'unexpectedError';
    _setBusy(true);
    try {
      if (clinicId == null) {
        await _repository.addClinic(input);
      } else {
        await _repository.updateClinic(clinicId, input);
      }
    } catch (e) {
      _setBusy(false);
      return clinicErrorKey(e);
    }
    await _profileCubit.refresh();
    _setBusy(false);
    return null;
  }

  /// Returns null on success, or an error key.
  Future<String?> delete(int clinicId) async {
    if (state.isBusy) return 'unexpectedError';
    _setBusy(true);
    try {
      await _repository.deleteClinic(clinicId);
    } catch (e) {
      _setBusy(false);
      return clinicErrorKey(e);
    }
    final photos = {...state.localPhotos}..remove(clinicId);
    emit(ClinicActionsState(localPhotos: photos));
    await _profileCubit.refresh();
    _setBusy(false);
    return null;
  }

  /// Shows [photo] at once, then uploads it. Returns null on success, or an
  /// error key (the picked photo is dropped on failure).
  Future<String?> changePhoto(int clinicId, File photo) async {
    _setPhoto(clinicId, photo);
    try {
      await _repository.uploadClinicPhoto(clinicId, photo);
    } catch (e) {
      _setPhoto(clinicId, null);
      return clinicErrorKey(e);
    }
    await _profileCubit.refresh();
    return null;
  }

  /// Forgets the picked photos (logout).
  void clear() => emit(const ClinicActionsState());

  void _setBusy(bool value) =>
      emit(ClinicActionsState(isBusy: value, localPhotos: state.localPhotos));

  void _setPhoto(int clinicId, File? photo) {
    final photos = {...state.localPhotos};
    if (photo == null) {
      photos.remove(clinicId);
    } else {
      photos[clinicId] = photo;
    }
    emit(ClinicActionsState(isBusy: state.isBusy, localPhotos: photos));
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(ClinicActionsState state) {
    if (!isClosed) super.emit(state);
  }
}
