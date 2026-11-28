import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helper_function/custom_show_snake_bar.dart';
import '../../../../core/utils/app_color.dart';
import '../../../../core/utils/style_manager.dart';
import '../../../../core/widgets/custom_bottom_sheet_container.dart';
import '../../../../core/widgets/custom_bottom_sheet_loading_overlay.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_image_picker.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../domain/entities/bundle_offer_entity.dart';
import '../view_model/update_bundle_offer/update_bundle_offer_cubit.dart';

class EditBundleOfferBottomSheet extends StatefulWidget {
  const EditBundleOfferBottomSheet({super.key, required this.bundleOffer});

  final BundleOfferEntity bundleOffer;

  @override
  State<EditBundleOfferBottomSheet> createState() =>
      _EditBundleOfferBottomSheetState();
}

class _EditBundleOfferBottomSheetState
    extends State<EditBundleOfferBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;

  /// الصورة الجديدة (لو null يبقى الصورة القديمة زي ما هي)
  File? _selectedImage;

  /// لو true يظهر الـ picker بدل معاينة الصورة القديمة
  bool _isChangingImage = false;

  bool get _hasOldImage =>
      widget.bundleOffer.image?.trim().isNotEmpty ?? false;

  bool get _isFormComplete {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final price = double.tryParse(_priceController.text.trim());

    // الصورة القديمة كفاية لو ما اختارش صورة جديدة
    return (_selectedImage != null || _hasOldImage) &&
        title.isNotEmpty &&
        description.isNotEmpty &&
        price != null &&
        price > 0;
  }

  @override
  void initState() {
    super.initState();

    final offer = widget.bundleOffer;

    _titleController = TextEditingController(text: offer.title);
    _descriptionController = TextEditingController(text: offer.description);
    _priceController = TextEditingController(
      text: offer.price % 1 == 0
          ? offer.price.toStringAsFixed(0)
          : offer.price.toString(),
    );

    // لو مفيش صورة قديمة نعرض الـ picker على طول
    _isChangingImage = !_hasOldImage;

    _titleController.addListener(_onFormChanged);
    _descriptionController.addListener(_onFormChanged);
    _priceController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_onFormChanged);
    _descriptionController.removeListener(_onFormChanged);
    _priceController.removeListener(_onFormChanged);
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  void _updateBundleOffer() {
    FocusScope.of(context).unfocus();

    if (!_isFormComplete) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // لازم يكون فيه صورة قديمة أو صورة جديدة
    if (_selectedImage == null && !_hasOldImage) {
      customShowSnakeBar(
        context,
        color: AppColor.red,
        label: 'برجاء إدخال صورة للباكدج',
      );
      return;
    }

    context.read<UpdateBundleOfferCubit>().updateBundleOffer(
      BundleOfferEntity(
        id: widget.bundleOffer.id,
        imageUrl: _selectedImage, // null لو ما غيرش الصورة
        image: widget.bundleOffer.image,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        createdAt: widget.bundleOffer.createdAt,
      ),
    );
  }

  Widget _buildImageSection() {
    // الـ picker (صورة جديدة)
    if (_isChangingImage) {
      return Column(
        children: [
          CustomImagePicker(
            onImagePicked: (value) {
              setState(() {
                _selectedImage = value;
              });
            },
          ),
          if (_hasOldImage)
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedImage = null;
                  _isChangingImage = false;
                });
              },
              child: Text(
                'إلغاء تغيير الصورة',
                style: StyleManager.font14Weight600(
                  context,
                ).copyWith(color: AppColor.mainColor),
              ),
            ),
        ],
      );
    }

    // معاينة الصورة القديمة
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            height: 180,
            color: AppColor.backgroundDark,
            child: CachedNetworkImage(
              imageUrl: widget.bundleOffer.image!,
              fit: BoxFit.contain,
              placeholder: (context, url) => const Center(
                child: CircularProgressIndicator(
                  color: AppColor.mainColor,
                  strokeWidth: 2,
                ),
              ),
              errorWidget: (context, url, error) => Icon(
                Icons.fastfood_rounded,
                size: 42,
                color: AppColor.mainColor.withOpacity(.7),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () {
            setState(() {
              _isChangingImage = true;
            });
          },
          icon: const Icon(
            Icons.image_outlined,
            size: 18,
            color: AppColor.mainColor,
          ),
          label: Text(
            'تغيير الصورة',
            style: StyleManager.font14Weight600(
              context,
            ).copyWith(color: AppColor.mainColor),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UpdateBundleOfferCubit, UpdateBundleOfferState>(
      listener: (context, state) {
        if (state is UpdateBundleOfferFailure) {
          customShowSnakeBar(
            context,
            color: AppColor.red,
            label: state.errMessage,
          );
        }

        if (state is UpdateBundleOfferSuccess) {
          Navigator.pop(context);

          customShowSnakeBar(
            context,
            color: AppColor.green,
            label: 'تم تعديل الباكدج بنجاح',
          );
        }
      },
      builder: (context, state) {
        final isFormComplete = _isFormComplete;
        final isLoading = state is UpdateBundleOfferLoading;

        return Stack(
          children: [
            CustomBottomSheetContainer(
              title: 'تعديل الباكدج',
              subtitle: 'عدّل الصورة والاسم والسعر والتفاصيل.',
              icon: Icons.edit_rounded,
              maxHeightFactor: 0.9,
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
              headerSpacing: 18,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildImageSection(),

                    const SizedBox(height: 20),

                    Text(
                      'بيانات الباكدج',
                      style: StyleManager.font14Weight600(
                        context,
                      ).copyWith(color: AppColor.textPrimary),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextFormField(
                            keyboardType: TextInputType.text,
                            autoValidateMode:
                            AutovalidateMode.onUserInteraction,
                            label: 'اسم الباكدج',
                            controller: _titleController,
                            hintText: 'مثال: وجبة العيلة',
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'أدخل اسم الباكدج';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextFormField(
                            keyboardType:
                            const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            autoValidateMode:
                            AutovalidateMode.onUserInteraction,
                            label: 'السعر',
                            controller: _priceController,
                            hintText: '0.00',
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'أدخل السعر';
                              }

                              final price = double.tryParse(value.trim());

                              if (price == null || price <= 0) {
                                return 'أدخل سعرًا صحيحًا';
                              }

                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    CustomTextFormField(
                      keyboardType: TextInputType.text,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      label: 'وصف الباكدج',
                      controller: _descriptionController,
                      maxLines: 3,
                      hintText: 'اكتب مكونات الباكدج...',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'أدخل وصف الباكدج';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: CustomButton(
                        onPressed: isFormComplete && !isLoading
                            ? _updateBundleOffer
                            : null,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_rounded,
                              color: AppColor.textOnDark,
                              size: 19,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'حفظ التعديلات',
                              style: StyleManager.font14Weight600(
                                context,
                              ).copyWith(color: AppColor.textOnDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (isLoading)
              CustomBottomSheetLoadingOverlay(),
          ],
        );
      },
    );
  }
}