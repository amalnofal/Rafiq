import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/auth/domain/entities/account_type.dart';
import 'package:rafiq/features/auth/presentation/cubit/register_form_cubit/register_form_cubit.dart';
import 'package:rafiq/features/auth/presentation/forms/register_form_fields.dart';
import 'package:rafiq/features/auth/presentation/pages/interests_screen.dart';
import 'package:rafiq/features/auth/presentation/pages/vet_verification.dart';
import 'package:rafiq/features/auth/presentation/widgets/auth_header.dart';
import 'package:rafiq/features/auth/presentation/widgets/register_step_indicator.dart';
import 'package:rafiq/features/auth/presentation/widgets/register_steps/step1_name.dart';
import 'package:rafiq/features/auth/presentation/widgets/register_steps/step2_contact.dart';
import 'package:rafiq/features/auth/presentation/widgets/register_steps/step3_personal_info.dart';
import 'package:rafiq/features/auth/presentation/widgets/register_steps/step4_password.dart';
import 'package:rafiq/features/auth/presentation/widgets/register_steps/step5_account_type.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const int _lastPage = 4;

  final RegisterFormFields _fields = RegisterFormFields();
  final PageController _pageController = PageController();
  late final RegisterFormCubit _form = RegisterFormCubit();

  @override
  void dispose() {
    _pageController.dispose();
    _fields.dispose();
    _form.close();
    super.dispose();
  }

  void _nextPage() {
    if (_form.state.currentPage < _lastPage) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _back() {
    if (_form.state.currentPage == 0) {
      Navigator.pop(context);
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onTypeSelected(AccountType type) {
    _form.setAccountType(type);
    Navigator.push(
      context,
      type == AccountType.petOwner
          ? InterestsScreen.route(context, _form, _fields)
          : VetVerification.route(context, _form, _fields),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider.value(
      value: _form,
      child: Scaffold(
        body: BlocBuilder<RegisterFormCubit, RegisterFormState>(
          builder: (context, form) {
            return Column(
              children: [
                AuthHeader(
                  title: l10n.create_new_account,
                  subtitle: l10n.joinRafiq,
                  onBackTap: _back,
                  bottomWidget: form.currentPage == _lastPage
                      ? const SizedBox()
                      : RegisterStepIndicator(
                          currentStep: form.currentPage,
                          totalSteps: _lastPage + 1,
                        ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: _form.setPage,
                    children: [
                      Step1Name(
                        fNameController: _fields.firstName,
                        lNameController: _fields.lastName,
                        onNext: _nextPage,
                      ),
                      Step2Contact(
                        emailController: _fields.email,
                        phoneController: _fields.phone,
                        onNext: _nextPage,
                      ),
                      Step3PersonalInfo(
                        dobController: _fields.dateOfBirth,
                        onGenderChanged: _form.setGender,
                        onNext: _nextPage,
                        selectedGender: form.gender,
                      ),
                      Step4Password(
                        passController: _fields.password,
                        confirmController: _fields.confirmPassword,
                        onNext: _nextPage,
                      ),
                      Step5AccountType(onTypeSelected: _onTypeSelected),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
