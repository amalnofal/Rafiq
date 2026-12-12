import 'dart:convert';
import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/cache_helper.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/core/services/pet_service.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

class PetProvider extends ChangeNotifier {
  final List<PetModel> _pets = [];
  List<PetModel> get pets => _pets;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Map<String, dynamic>? _currentPetProfile;
  Map<String, dynamic>? get currentPetProfile => _currentPetProfile;

  List<dynamic> get upcomingAppointments =>
      _currentPetProfile?['upcomingAppointments'] ?? [];
  List<dynamic> get medicalRecords =>
      _currentPetProfile?['medicalRecord'] ?? [];

  // Receives the pets list from the profile response.
  void setPetsFromProfile(dynamic responseData) {
    if (responseData == null) return;

    List<dynamic>? petsList;

    if (responseData is List) {
      petsList = responseData;
    } else if (responseData is Map<String, dynamic>) {
      if (responseData['pets'] != null) {
        petsList = responseData['pets'];
      } else if (responseData['petOwnerDetails'] != null &&
          responseData['petOwnerDetails']['pets'] != null) {
        petsList = responseData['petOwnerDetails']['pets'];
      } else if (responseData['doctorDetails'] != null &&
          responseData['doctorDetails']['pets'] != null) {
        petsList = responseData['doctorDetails']['pets'];
      }
    }

    if (petsList != null) {
      _pets.clear();
      for (var petJson in petsList.reversed) {
        _pets.add(PetModel.fromJson(petJson));
      }
      log("[PetProvider]: Successfully loaded ${_pets.length} pets.");

      syncLocalCollars();
    } else {
      _pets.clear();
      log("[PetProvider]: Warning - No pets list found in response.");
    }

    notifyListeners();
  }

  // Reloads the profile, which carries the pets list.
  Future<void> fetchMyPets(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      await getIt<ProfileCubit>().refresh();

      log("[PetProvider]: pets reloaded from the profile.");
    } catch (e) {
      log("[PetProvider]: reload failed: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Pet profile (moves to its own Cubit in the next slice).
  Future<void> fetchPetProfile(String petId) async {
    final currentId =
        _currentPetProfile?['id']?.toString() ??
        _currentPetProfile?['petId']?.toString();

    if (currentId != petId.toString()) {
      _currentPetProfile = null;
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await getIt<PetService>().getPetProfile(petId);

      _currentPetProfile = response.data['data'] ?? response.data;
      log("[PetProvider]: pet profile loaded.");
    } catch (e) {
      log("[PetProvider]: loading the pet profile failed: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Collar link is local only for now (Phase 7).
  void linkCollarLocally(dynamic petId, String collarId) {
    final index = _pets.indexWhere((p) => p.id.toString() == petId.toString());
    if (index != -1) {
      _pets[index] = _pets[index].copyWith(collarId: collarId);
      notifyListeners();
    }
  }

  void unlinkCollarLocally(dynamic petId) {
    final index = _pets.indexWhere((p) => p.id.toString() == petId.toString());
    if (index != -1) {
      _pets[index] = _pets[index].copyWith(collarId: '');
      notifyListeners();
    }
  }

  void syncLocalCollars() {
    try {
      final savedData = CacheHelper.getData(key: 'connected_collars');
      if (savedData != null) {
        final List<dynamic> decoded = jsonDecode(savedData);
        for (var collar in decoded) {
          final cPetId = collar['petId'];
          final cId = collar['id'];
          if (cPetId != null && cId != null) {
            final index = _pets.indexWhere(
              (p) => p.id.toString() == cPetId.toString(),
            );
            if (index != -1) {
              _pets[index] = _pets[index].copyWith(collarId: cId.toString());
            }
          }
        }
        notifyListeners();
      }
    } catch (e) {
      log("[PetProvider]: syncing local collars failed: $e");
    }
  }
}
