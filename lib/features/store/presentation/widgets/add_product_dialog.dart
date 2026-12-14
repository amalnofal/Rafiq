import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/image_picker_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/custom_text_field.dart';
import 'package:rafiq/core/widgets/image_upload_card.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/dialog_header.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';
import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/domain/entities/product_input.dart';
import 'package:rafiq/features/store/presentation/cubit/products_cubit.dart';

class AddProductDialog extends StatefulWidget {
  final ProductEntity? product;

  const AddProductDialog({super.key, this.product});

  @override
  State<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();

  File? _selectedImage;
  String? _existingImageUrl;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();
  bool _imageError = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toString();
      _qtyController.text = widget.product!.stockQuantity.toString();
      _existingImageUrl = widget.product!.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.product == null && _selectedImage == null) {
      setState(() => _imageError = true);
      return;
    }

    final cubit = context.read<ProductsCubit>();
    final input = ProductInput(
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      stockQuantity: int.parse(_qtyController.text.trim()),
      image: _selectedImage,
    );

    setState(() => _isLoading = true);
    final errorKey = await cubit.save(input, productId: widget.product?.id);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (errorKey == null) {
      Navigator.pop(context, true);
    } else {
      showSnackBar(
        context,
        imageUploadErrorMessage(context, errorKey),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      backgroundColor: Theme.of(context).cardColor,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          children: [
            Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DialogHeader(
                    title: widget.product == null
                        ? context.l10n.addProductTitle
                        : context.l10n.editProductTitle,
                  ),

                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product image
                                ImageUploadCard(
                                  height: 180.h,
                                  imageFile: _selectedImage,
                                  imageUrl: _existingImageUrl,
                                  showError: _imageError,
                                  onTap: () {
                                    ImagePickerHelper.showOptionSheet(context, (
                                      file,
                                    ) {
                                      setState(() {
                                        _selectedImage = file;
                                        _existingImageUrl = null;
                                        _imageError = false;
                                      });
                                    });
                                  },
                                  onRemove: () {
                                    setState(() {
                                      _selectedImage = null;
                                      _existingImageUrl = null;
                                    });
                                  },
                                ),
                                SizedBox(height: 16.h),
                                // Product name
                                Text(
                                  context.l10n.productNameLabel,
                                  style: Theme.of(context).textTheme.labelSmall!
                                      .copyWith(fontWeight: FontWeight.w500),
                                ),
                                CustomTextField(controller: _nameController),
                                SizedBox(height: 16.h),

                                // Product description
                                Text(
                                  context.l10n.productDescLabel,
                                  style: Theme.of(context).textTheme.labelSmall!
                                      .copyWith(fontWeight: FontWeight.w500),
                                ),
                                CustomTextField(
                                  controller: _descController,
                                  maxLines: 5,
                                  minLines: 3,
                                  textInputAction: TextInputAction.newline,
                                  keyboardType: TextInputType.multiline,
                                ),
                                SizedBox(height: 16.h),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Stock quantity
                                          Text(
                                            context.l10n.quantityLabel,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall!
                                                .copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          CustomTextField(
                                            controller: _qtyController,
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            validator: (value) {
                                              if (int.tryParse(
                                                    value?.trim() ?? '',
                                                  ) ==
                                                  null) {
                                                return context
                                                    .l10n
                                                    .fieldRequired;
                                              }
                                              return null;
                                            },
                                            contentpadding:
                                                EdgeInsets.symmetric(
                                                  vertical: 10.h,
                                                  horizontal: 12.w,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Product price
                                          Text(
                                            "${context.l10n.priceLabel} (${context.l10n.currencyEGP})",
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall!
                                                .copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          CustomTextField(
                                            controller: _priceController,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'^\d*\.?\d*'),
                                              ),
                                            ],
                                            validator: (value) {
                                              if (double.tryParse(value?.trim() ?? '') == null) {
                                                return context
                                                    .l10n
                                                    .fieldRequired;
                                              }
                                              return null;
                                            },
                                            contentpadding:
                                                EdgeInsets.symmetric(
                                                  vertical: 10.h,
                                                  horizontal: 12.w,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),

                                CustomButton(
                                  title: widget.product == null
                                      ? context.l10n.save
                                      : context.l10n.editAction,
                                  fontWeight: FontWeight.w500,
                                  onPressed: _save,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading) const LoadingOverlay(),
          ],
        ),
      ),
    );
  }
}
