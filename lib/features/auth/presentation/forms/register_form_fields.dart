import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/features/auth/domain/entities/account_type.dart';
import 'package:rafiq/features/auth/domain/entities/register_params.dart';
import 'package:rafiq/features/auth/presentation/cubit/register_form_cubit/register_form_cubit.dart';

/// The text fields of the register form. Owned (and disposed) by
/// `RegisterScreen`, shared with the pages it opens.
class RegisterFormFields {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final dateOfBirth = TextEditingController(); // dd/MM/yyyy
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  // Doctor only.
  final specialization = TextEditingController();
  final subSpecialization = TextEditingController();

  void dispose() {
    firstName.dispose();
    lastName.dispose();
    email.dispose();
    phone.dispose();
    dateOfBirth.dispose();
    password.dispose();
    confirmPassword.dispose();
    specialization.dispose();
    subSpecialization.dispose();
  }

  /// Builds the register request from the form and the chosen interests.
  RegisterParams toParams(RegisterFormState form, List<int> interests) {
    bool has(PostCategory c) => interests.contains(c.id);
    final type = form.accountType!;
    final isDoctor = type == AccountType.doctor;

    return RegisterParams(
      firstName: firstName.text.trim(),
      lastName: lastName.text.trim(),
      email: email.text.trim(),
      phone: phone.text.trim(),
      password: password.text,
      confirmPassword: confirmPassword.text,
      gender: form.gender!,
      role: type.apiValue,
      dateOfBirth: DateFormat('dd/MM/yyyy').parse(dateOfBirth.text),
      isHealthAndCare: has(PostCategory.health),
      isNutritionAndFood: has(PostCategory.food),
      isTrainingAndBehavior: has(PostCategory.training),
      isGroomingAndAppearances: has(PostCategory.grooming),
      isStoriesAndExperiences: has(PostCategory.stories),
      isTravelAndTransport: has(PostCategory.travel),
      isAdoptionAndRescue: has(PostCategory.adoption),
      isUpbringingAndParenting: has(PostCategory.activities),
      specialization: isDoctor ? specialization.text.trim() : null,
      subSpecialization: isDoctor ? subSpecialization.text.trim() : null,
      frontId: isDoctor ? form.frontId : null,
      backId: isDoctor ? form.backId : null,
      unionCard: isDoctor ? form.unionCard : null,
    );
  }
}
