import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/clinics/data/models/clinic_list_parser.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

part 'my_clinics_state.dart';

/// The clinics of the logged-in doctor. There is no "my clinics" endpoint:
/// the list comes with the profile, so this Cubit follows [ProfileCubit] and
/// resets with it on logout.
class MyClinicsCubit extends Cubit<MyClinicsState> {
  MyClinicsCubit(this._profileCubit) : super(const MyClinicsState()) {
    _apply(_profileCubit.user);
    _subscription = _profileCubit.stream.listen((state) {
      final user = state.user;
      if (_sameSource(_lastUser, user)) return;
      _apply(user);
    });
  }

  final ProfileCubit _profileCubit;
  late final StreamSubscription<ProfileState> _subscription;
  UserModel? _lastUser;

  void _apply(UserModel? user) {
    _lastUser = user;
    emit(MyClinicsState(clinics: parseClinics(user?.doctorDetails)));
  }

  /// The clinics only change when the profile carries new doctor details.
  bool _sameSource(UserModel? a, UserModel? b) =>
      a != null && b != null && identical(a.doctorDetails, b.doctorDetails);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
