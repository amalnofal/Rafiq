import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/services/clinic_service.dart';
import 'package:rafiq/features/clinics/data/models/clinic_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

class ClinicProvider extends ChangeNotifier {
  final ClinicService _clinicService;
  final List<ClinicModel> _clinics = [];

  final Map<int, File> _localClinicImages = {};
  File? getLocalClinicImage(int clinicId) => _localClinicImages[clinicId];

  ClinicProvider(this._clinicService);

  List<ClinicModel> get clinics => _clinics;

  bool _isLoading = false;
  bool get isLoading => _isLoading;




  void setClinicsFromProfile(dynamic responseData) {
    if (responseData == null) {
      _localClinicImages.clear();
      _clinics.clear();
      notifyListeners();
      return;
    }
    List<dynamic>? clinicsList;

    if (responseData is Map<String, dynamic>) {
      if (responseData['clinics'] != null) {
        clinicsList = responseData['clinics'];
      } else if (responseData['doctorDetails'] != null &&
          responseData['doctorDetails']['clinics'] != null) {
        clinicsList = responseData['doctorDetails']['clinics'];
      } else if (responseData['data'] != null &&
          responseData['data']['doctorDetails'] != null &&
          responseData['data']['doctorDetails']['clinics'] != null) {
        clinicsList = responseData['data']['doctorDetails']['clinics'];
      }
    }

    if (clinicsList != null) {
      _clinics.clear();
      for (var clinicJson in clinicsList.reversed) {
        try {
          _clinics.add(ClinicModel.fromJson(clinicJson));
        } catch (e) {
          log("[ClinicProvider]: ❌ Error in Clinic: $e");
        }
      }
      log("[ClinicProvider]: Successfully loaded ${_clinics.length} clinics.");
    } else {
      _clinics.clear();
      log("[ClinicProvider]: Warning - No clinics list found in profile data.");
    }

    notifyListeners();
  }

  Future<void> fetchMyClinics(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      await getIt<ProfileCubit>().refresh();
      log("[ClinicProvider]: Clinics updated from profile request.");
    } catch (e) {
      log("[ClinicProvider]: Failed to fetch clinics: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addClinicToServer(
    BuildContext context,
    Map<String, dynamic> clinicData,
  ) async {
    try {
      final newClinic = ClinicModel(
        id: 0,
        name: clinicData['name'] ?? '',
        specialization: clinicData['specialization'] ?? '',
        description: clinicData['description'],
        address: clinicData['address'] ?? '',
        phone: clinicData['phone'] ?? '',
        openingTime: clinicData['OpeningTime'] ?? '00:00',
        closingTime: clinicData['ClosingTime'] ?? '00:00',
        workingDays: {
          'Saturday': clinicData['Saturday'] ?? false,
          'Sunday': clinicData['Sunday'] ?? false,
          'Monday': clinicData['Monday'] ?? false,
          'Tuesday': clinicData['Tuesday'] ?? false,
          'Wednesday': clinicData['Wednesday'] ?? false,
          'Thursday': clinicData['Thursday'] ?? false,
          'Friday': clinicData['Friday'] ?? false,
        },
      );

      await _clinicService.addClinic(newClinic.toRequestJson());

      if (context.mounted) {
        await fetchMyClinics(context);
      }
      log("[ClinicProvider]: Clinic added successfully.");
    } catch (e) {
      log("[ClinicProvider]: Error adding clinic: $e");
      rethrow;
    }
  }

  Future<ClinicModel> fetchClinicForEdit(int clinicId) async {
    try {
      final response = await _clinicService.getClinicForEdit(
        clinicId.toString(),
      );
      final data = response.data['data'] ?? response.data;
      return ClinicModel.fromJson(data);
    } catch (e) {
      log("[ClinicProvider]: فشل جلب بيانات العيادة للتعديل: $e");
      throw Exception("fetch_clinic_failed");
    }
  }

  Future<void> updateClinicInServer(
    BuildContext context,
    int id,
    Map<String, dynamic> clinicData,
  ) async {
    try {
      final updatedModel = ClinicModel(
        id: id,
        name: clinicData['name'] ?? '',
        specialization: clinicData['specialization'] ?? '',
        description: clinicData['description'],
        address: clinicData['address'] ?? '',
        phone: clinicData['phone'] ?? '',
        openingTime: clinicData['OpeningTime'] ?? '00:00',
        closingTime: clinicData['ClosingTime'] ?? '00:00',
        workingDays: {
          'Saturday': clinicData['Saturday'] ?? false,
          'Sunday': clinicData['Sunday'] ?? false,
          'Monday': clinicData['Monday'] ?? false,
          'Tuesday': clinicData['Tuesday'] ?? false,
          'Wednesday': clinicData['Wednesday'] ?? false,
          'Thursday': clinicData['Thursday'] ?? false,
          'Friday': clinicData['Friday'] ?? false,
        },
      );

      await _clinicService.updateClinic(id.toString(), updatedModel.toRequestJson());

      if (context.mounted) {
        await fetchMyClinics(context);
      }
      log("[ClinicProvider]: Clinic updated successfully.");
    } catch (e) {
      log("[ClinicProvider]: Error updating clinic: $e");
      rethrow;
    }
  }

  Future<void> deleteClinicFromServer(BuildContext context, int id) async {
    try {
      await _clinicService.deleteClinic(id.toString());

      _clinics.removeWhere((c) => c.id == id);
      _localClinicImages.remove(id);
      notifyListeners();

      log("[ClinicProvider]: Clinic deleted successfully.");
    } catch (e) {
      log("[ClinicProvider]: Error deleting clinic: $e");
      rethrow;
    }
  }

  Future<void> uploadClinicPhoto(
    BuildContext context,
    int clinicId,
    File file,
  ) async {
    try {
      _localClinicImages[clinicId] = file;
      notifyListeners();

      await _clinicService.uploadClinicPhoto(clinicId.toString(), file);

      if (context.mounted) {
        await fetchMyClinics(context);
      }
      log("[ClinicProvider]: تم تحديث صورة العيادة بنجاح.");
    } catch (e) {
      _localClinicImages.remove(clinicId);
      notifyListeners();
      log("[ClinicProvider]: Error uploading clinic photo: $e");
      rethrow;
    }
  }

  Future<bool> submitReview(int clinicId, double rating, String comment) async {
    try {
      await _clinicService.addReview({
        "ClinicID": clinicId,
        "Rating": rating.toInt(),
        "ReviewText": comment,
      });

      return true;
    } catch (e) {
      log("[ClinicProvider]: فشل إضافة التقييم: $e");
      if (e is DioException) {
        log("[ClinicProvider]: ${e.response?.data}");
      }
      return false;
    }
  }

  Future<bool> updateReview(
    int reviewId,
    double rating,
    String comment,
  ) async {
    try {
      await _clinicService.updateReview(reviewId, {
        "Rating": rating.toInt(),
        "ReviewText": comment,
      });
      return true;
    } catch (e) {
      log("[ClinicProvider]: فشل تعديل التقييم: $e");
      return false;
    }
  }

  Future<bool> deleteReview(int reviewId) async {
    try {
      await _clinicService.deleteReview(reviewId);
      return true;
    } catch (e) {
      log("[ClinicProvider]: فشل حذف التقييم: $e");
      return false;
    }
  }
}
