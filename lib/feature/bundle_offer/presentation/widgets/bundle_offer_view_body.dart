import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helper_function/custom_show_dialog.dart';
import '../../../../core/repos/upload_image_repo/upload_image_repo.dart';
import '../../../../core/services/services_locator.dart';
import '../../../../core/utils/app_color.dart';
import '../../../../core/utils/style_manager.dart';
import '../../../../core/widgets/empty_widget.dart';
import '../../domain/entities/bundle_offer_entity.dart';
import '../../domain/repos/bundle_offer_repo.dart';
import '../view_model/delete_bundle_offer_cubit/delete_bundle_offer_cubit.dart';
import '../view_model/get_bundle_offer_cubit/get_bundle_offer_cubit.dart';
import '../view_model/update_bundle_offer/update_bundle_offer_cubit.dart';
import 'bundle_offer_card.dart';
import 'edit_bundle_offer_bottom_sheet.dart';

class BundleOfferViewBody extends StatelessWidget {
  const BundleOfferViewBody({super.key});

  void _showEditSheet(BuildContext context, BundleOfferEntity bundleOffer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.background,
      builder: (_) {
        return BlocProvider(
          create: (_) => UpdateBundleOfferCubit(
            instance<BundleOfferRepo>(),
            instance<UploadImageRepo>(),
          ),
          child: EditBundleOfferBottomSheet(bundleOffer: bundleOffer),
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, BundleOfferEntity bundleOffer) {
    CustomShowDialog.show(
      context,
      title: 'حذف الباكدج',
      content: Text(
        'هل أنت متأكد أنك تريد حذف هذا الباكدج؟',
        style: StyleManager.font12Weight500(
          context,
        ).copyWith(height: 1.5, color: AppColor.textSecondary),
      ),
      cancel: () {
        Navigator.pop(context);
      },
      accept: () async {
        Navigator.pop(context);

        await context
            .read<DeleteBundleOfferCubit>()
            .deleteBundleOffer(bundleOffer);
      },
      flag: Icons.local_offer_outlined,
      color: AppColor.red,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetBundleOfferCubit, GetBundleOfferState>(
      builder: (context, state) {
        if (state is GetBundleOfferLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColor.mainColor,
              strokeWidth: 2,
            ),
          );
        }

        if (state is GetBundleOfferFailure) {
          return Center(
            child: Text(
              state.errMessage,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (state is GetBundleOfferSuccess) {
          final bundleOffers = state.bundleOffers;

          if (bundleOffers.isEmpty) {
            return EmptyWidget();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(10),
            itemCount: bundleOffers.length,
            separatorBuilder: (_, __) {
              return const SizedBox(height: 10);
            },
            itemBuilder: (_, index) {
              final bundleOffer = bundleOffers[index];

              // بنستخدم context بتاع الشاشة مش بتاع العنصر
              return BundleOfferCard(
                bundleOffer: bundleOffer,
                onEdit: () => _showEditSheet(context, bundleOffer),
                onDelete: () => _showDeleteDialog(context, bundleOffer),
              );
            },
          );
        }

        return const SizedBox();
      },
    );
  }
}