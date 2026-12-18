import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/image_picker_helper.dart';
import 'package:rafiq/core/helper/validation_helper.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/core/widgets/image_upload_card.dart';
import 'package:rafiq/features/auth/presentation/cubit/register_cubit/register_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/register_form_cubit/register_form_cubit.dart';
import 'package:rafiq/features/auth/presentation/forms/register_form_fields.dart';
import 'package:rafiq/features/auth/presentation/pages/interests_screen.dart';
import 'package:rafiq/features/auth/presentation/widgets/auth_header.dart';
import 'package:rafiq/features/auth/presentation/widgets/review_note.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class VetVerification extends StatefulWidget {
  final RegisterFormFields fields;

  const VetVerification({super.key, required this.fields});

  /// Opens the screen with the register cubits of the current route.
  static Route<void> route(
    BuildContext context,
    RegisterFormCubit form,
    RegisterFormFields fields,
  ) {
    final register = context.read<RegisterCubit>();
    return MaterialPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: register),
          BlocProvider.value(value: form),
        ],
        child: VetVerification(fields: fields),
      ),
    );
  }

  @override
  State<VetVerification> createState() => _VetVerificationState();
}

class _VetVerificationState extends State<VetVerification> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _attemptedSubmit = false;

  void _validateAndSubmit() {
    setState(() => _attemptedSubmit = true);

    final form = context.read<RegisterFormCubit>();
    final isTextValid = _formKey.currentState!.validate();

    if (isTextValid && form.state.hasAllDoctorDocuments) {
      Navigator.push(
        context,
        InterestsScreen.route(context, form, widget.fields),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<RegisterFormCubit>();
    final docs = form.state;

    return Scaffold(
      body: Column(
        children: [
          AuthHeader(
            title: AppLocalizations.of(context)!.professionalInfoTitle,
            subtitle: AppLocalizations.of(context)!.professionalInfoSubtitle,
            onBackTap: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: widget.fields.specialization,
                            hintText: AppLocalizations.of(
                              context,
                            )!.specializationLabel,
                            prefixIcon: "assets/icons/vet.svg",
                            validator: (val) =>
                                ValidationHelper.validateSpecialization(
                                  val,
                                  context,
                                ),
                          ),

                          CustomTextField(
                            controller: widget.fields.subSpecialization,
                            hintText: AppLocalizations.of(
                              context,
                            )!.subSpecializationLabel,
                            prefixIcon: "assets/icons/work.svg",
                            validator: (val) =>
                                ValidationHelper.validateSpecialization(
                                  val,
                                  context,
                                ),
                          ),

                          SizedBox(height: 24.h),

                          ImageUploadCard(
                            label:
                                "${AppLocalizations.of(context)!.idFrontLabel}*",
                            imageFile: docs.frontId,
                            showError:
                                _attemptedSubmit && docs.frontId == null,
                            onTap: () {
                              ImagePickerHelper.showOptionSheet(context, (
                                file,
                              ) {
                                form.setFrontId(file);
                              });
                            },
                            onRemove: () => form.setFrontId(null),
                          ),

                          SizedBox(height: 16.h),

                          ImageUploadCard(
                            label:
                                "${AppLocalizations.of(context)!.idBackLabel}*",
                            imageFile: docs.backId,
                            showError: _attemptedSubmit && docs.backId == null,
                            onTap: () {
                              ImagePickerHelper.showOptionSheet(context, (
                                file,
                              ) {
                                form.setBackId(file);
                              });
                            },
                            onRemove: () => form.setBackId(null),
                          ),

                          SizedBox(height: 16.h),

                          ImageUploadCard(
                            label:
                                "${AppLocalizations.of(context)!.vetCardLabel}*",
                            imageFile: docs.unionCard,
                            showError:
                                _attemptedSubmit && docs.unionCard == null,
                            onTap: () {
                              ImagePickerHelper.showOptionSheet(context, (
                                file,
                              ) {
                                form.setUnionCard(file);
                              });
                            },
                            onRemove: () => form.setUnionCard(null),
                          ),

                          const ReviewNote(),

                          CustomButton(
                            title: AppLocalizations.of(
                              context,
                            )!.submitForReviewBtn,
                            onPressed: _validateAndSubmit,
                          ),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
