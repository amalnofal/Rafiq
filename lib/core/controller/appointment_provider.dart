import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/services/appointment_service.dart';

/// Booking and slots. The appointments list lives in `AppointmentsCubit`:
/// callers reload it after a successful change.
class AppointmentProvider extends ChangeNotifier {
  List<dynamic> _doctorClinics = [];
  List<dynamic> get doctorClinics => _doctorClinics;

  List<String> _availableSlots = [];
  List<String> get availableSlots => _availableSlots;

  bool _isLoadingSlots = false;
  bool get isLoadingSlots => _isLoadingSlots;

  Future<void> addPrivateAppointment(Map<String, dynamic> data) async {
    try {
      await getIt<AppointmentService>().addPrivateAppointment(data);
      log("[AppointmentProvider]: Private appointment added successfully.");
    } catch (e) {
      log("[AppointmentProvider]: Failed to add appointment - $e");
      throw Exception("failed_to_add_appointment");
    }
  }

  Future<void> updateAppointment(
    int appointmentId,
    Map<String, dynamic> data,
  ) async {
    try {
      await getIt<AppointmentService>().updateAppointment(appointmentId, data);
      log("[AppointmentProvider]: Appointment updated successfully.");
    } catch (e) {
      log("[AppointmentProvider]: Failed to update appointment - $e");
      throw Exception("failed_to_update_appointment");
    }
  }

  Future<void> fetchDoctorClinics() async {
    try {
      final response = await getIt<AppointmentService>().getDoctorClinics();
      _doctorClinics = response.data['data'] ?? response.data;
      notifyListeners();
    } catch (e) {
      log("[AppointmentProvider]: Failed to fetch clinics - $e");
    }
  }

  /// The doctor blocks a time in his own clinic.
  Future<void> createDoctorClinicAppointment(Map<String, dynamic> data) async {
    try {
      await getIt<AppointmentService>().addDoctorClinicAppointment(data);
    } catch (e) {
      throw Exception("failed_to_add_clinic_appointment");
    }
  }

  /// Books an appointment in a clinic. When the doctor books in his own
  /// clinic, the appointment is approved at once.
  Future<void> bookClinicAppointment(
    Map<String, dynamic> data, {
    bool isSelfBooking = false,
  }) async {
    try {
      final clinicId = data['ClinicId'] ?? data['clinicId'];

      // Is it my own clinic?
      bool isMyClinic = isSelfBooking;
      if (!isMyClinic && clinicId != null) {
        if (_doctorClinics.isEmpty) {
          await fetchDoctorClinics();
        }

        isMyClinic = _doctorClinics.any((c) {
          final id = c is Map ? (c['id'] ?? c['clinicId']) : (c.id ?? 0);
          return id.toString() == clinicId.toString();
        });
      }

      if (isMyClinic) {
        log("[AppointmentProvider]: Self-booking, asking for Confirmed.");
        data['Status'] = 2;
        data['status'] = 2;
        data['StatusLabel'] = 'Confirmed';
      }

      final response = await getIt<AppointmentService>().bookClinicAppointment(
        data,
      );

      // Fallback: if the server ignored the status and kept it Pending,
      // approve it right away.
      if (isMyClinic) {
        try {
          final responseData = response.data is Map
              ? response.data['data'] ?? response.data
              : null;
          if (responseData != null) {
            final newId = responseData['appointmentId'] ?? responseData['id'];
            if (newId != null) {
              int parsedId = newId is int ? newId : int.parse(newId.toString());
              await getIt<AppointmentService>().approveAppointment(parsedId);
              log("[AppointmentProvider]: Auto-approved the self-booked one.");
            }
          }
        } catch (e) {
          log("[AppointmentProvider]: Auto-approve skipped. ($e)");
        }
      }
    } catch (e) {
      log("[AppointmentProvider]: Error booking clinic appointment: $e");
      rethrow;
    }
  }

  Future<void> fetchAvailableSlots(int clinicId, String date) async {
    _isLoadingSlots = true;
    _availableSlots = [];
    notifyListeners();

    try {
      final response = await getIt<AppointmentService>().getAvailableSlots(
        clinicId,
        date,
      );

      dynamic responseData;
      if (response.data is Map && (response.data as Map).containsKey('data')) {
        responseData = response.data['data'];
      } else {
        responseData = response.data;
      }

      if (responseData is List) {
        _availableSlots = responseData.map((e) {
          if (e is Map && e.containsKey('startTime')) {
            return e['startTime'].toString();
          }
          return e.toString();
        }).toList();
      }
      log(
        "[AppointmentProvider]: Fetched ${_availableSlots.length} available slots for $date.",
      );
    } on DioException catch (e) {
      log("[AppointmentProvider]: Backend error ${e.response?.statusCode}: "
          "${e.response?.data}");
    } catch (e) {
      log("[AppointmentProvider]: Failed to fetch slots - $e");
    } finally {
      _isLoadingSlots = false;
      notifyListeners();
    }
  }
}
