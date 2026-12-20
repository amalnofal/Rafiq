import 'package:rafiq/core/helper/error_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/validation_helper.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/field_label.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/auth/presentation/widgets/custom_gender_selector.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_birth_date_field.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_specs_row.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_type_selector.dart';
import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/pets/domain/entities/pet_input.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_actions_cubit.dart';

/// Add a pet, or edit [petToEdit]. In edit mode the type, birth date and color
/// cannot be changed. The photo is changed from the pet profile screen.
class AddPetScreen extends StatefulWidget {
  final PetModel? petToEdit;
  const AddPetScreen({super.key, this.petToEdit});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  static const double _weightStep = 0.5;
  static const double _maxWeight = 100.0;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int? _selectedType;
  int? _selectedGender;
  DateTime? _selectedDate;
  double _weight = 0.0;

  String? _typeError;
  String? _genderError;
  bool _isFetchingDetails = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _breedController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _weightController = TextEditingController(
    text: "0.0",
  );

  bool get _isEditing => widget.petToEdit != null;

  @override
  void initState() {
    super.initState();

    final pet = widget.petToEdit;
    if (pet != null) {
      _isFetchingDetails = true;
      _fillFields(pet);
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadFullDetails(pet));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _dobController.dispose();
    _colorController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  /// The profile only has the basic pet data: load the full pet from the server.
  Future<void> _loadFullDetails(PetModel pet) async {
    final fullPet = await context.read<PetActionsCubit>().loadForEdit(pet.id);
    if (!mounted) return;

    setState(() {
      if (fullPet != null) _fillFields(fullPet);
      _isFetchingDetails = false;
    });
  }

  void _fillFields(PetEntity pet) {
    _nameController.text = pet.name;
    _breedController.text = pet.breed;
    _colorController.text = pet.color;
    _dobController.text = DateHelper.toInputDate(pet.dob);

    _selectedType = pet.type;
    _selectedGender = pet.gender;
    _selectedDate = pet.dob;
    _setWeight(pet.weight);
  }

  void _setWeight(double value) {
    _weight = value.clamp(0.0, _maxWeight);
    _weightController.text = _weight.toStringAsFixed(1);
  }

  Future<void> _submit() async {
    final l10n = context.l10n;

    setState(() {
      _typeError = _selectedType == null ? l10n.petTypeRequiredError : null;
      _genderError = _selectedGender == null ? l10n.genderRequiredError : null;
    });

    final date = _selectedDate;
    if (!_formKey.currentState!.validate() ||
        _typeError != null ||
        _genderError != null ||
        date == null) {
      return;
    }

    final input = PetInput(
      name: _nameController.text.trim(),
      type: _selectedType!,
      gender: _selectedGender!,
      breed: _breedController.text.trim(),
      dob: date,
      weight: double.tryParse(_weightController.text) ?? 0.0,
      color: _colorController.text.trim(),
    );

    final petId = widget.petToEdit?.id;
    final result = await context.read<PetActionsCubit>().save(
      input,
      petId: petId,
    );
    if (!mounted) return;

    final errorKey = result.errorKey;
    if (errorKey != null) {
      showSnackBar(context, errorMessage(context, errorKey), isError: true);
    } else {
      showSnackBar(
        context,
        petId == null ? l10n.addPetSuccess : l10n.save_changes,
        isError: false,
      );
    }
    // The pet exists on the server, even if only its photo failed.
    if (result.saved) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBusy = context.watch<PetActionsCubit>().state.isBusy;

    return RafiqScaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editPetTitle : l10n.addNewPetTitle),
      ),
      body: Stack(
        children: [
          if (_isFetchingDetails)
            const Center(child: CircularProgressIndicator())
          else
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                vertical: AppDimensions.padding,
                horizontal: AppDimensions.paddingS,
              ),
              child: Form(key: _formKey, child: _buildFields(context, isBusy)),
            ),
          if (isBusy) LoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildFields(BuildContext context, bool isBusy) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          labelText: l10n.name,
          prefixIcon: "assets/icons/pet.svg",
          controller: _nameController,
          validator: (val) => ValidationHelper.validateName(val, context),
          rejectNumbers: true,
        ),
        SizedBox(height: 16.h),

        FieldLabel(l10n.petTypeLabel),
        SizedBox(height: 8.h),
        IgnorePointer(
          ignoring: _isEditing,
          child: Opacity(
            opacity: _isEditing ? 0.6 : 1.0,
            child: PetTypeSelector(
              selectedType: _selectedType,
              errorText: _typeError,
              onTypeSelected: (type) => setState(() {
                _selectedType = type;
                _typeError = null;
              }),
            ),
          ),
        ),
        SizedBox(height: 16.h),

        CustomTextField(
          labelText: l10n.breedLabel,
          prefixIcon: "assets/icons/pet.svg",
          controller: _breedController,
          validator: (val) =>
              ValidationHelper.validatePetAttribute(val, context),
          rejectNumbers: true,
        ),
        SizedBox(height: 16.h),

        FieldLabel(l10n.genderLabel),
        SizedBox(height: 8.h),
        CustomGenderSelector(
          selectedGender: _selectedGender,
          maleLabel: l10n.male,
          femaleLabel: l10n.female,
          errorText: _genderError,
          onGenderChanged: (value) => setState(() {
            _selectedGender = value;
            _genderError = null;
          }),
        ),
        SizedBox(height: 16.h),

        PetBirthDateField(
          controller: _dobController,
          selectedDate: _selectedDate,
          readOnly: _isEditing,
          onDateSelected: (date) => setState(() => _selectedDate = date),
        ),
        SizedBox(height: 16.h),

        PetSpecsRow(
          weightController: _weightController,
          colorController: _colorController,
          onAddWeight: () => setState(() => _setWeight(_weight + _weightStep)),
          onRemoveWeight: () =>
              setState(() => _setWeight(_weight - _weightStep)),
          isColorReadOnly: _isEditing,
        ),
        SizedBox(height: 24.h),

        CustomButton(
          title: _isEditing ? l10n.save_changes : l10n.addPetBtn,
          onPressed: isBusy ? () {} : _submit,
        ),
      ],
    );
  }
}
