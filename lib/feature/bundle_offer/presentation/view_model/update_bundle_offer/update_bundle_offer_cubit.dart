import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../../../../../core/repos/upload_image_repo/upload_image_repo.dart';
import '../../../domain/entities/bundle_offer_entity.dart';
import '../../../domain/repos/bundle_offer_repo.dart';

part 'update_bundle_offer_state.dart';

class UpdateBundleOfferCubit extends Cubit<UpdateBundleOfferState> {
  UpdateBundleOfferCubit(
      this._bundleOfferRepo,
      this._uploadImageRepo,
      ) : super(UpdateBundleOfferInitial());

  final BundleOfferRepo _bundleOfferRepo;
  final UploadImageRepo _uploadImageRepo;

  /// [offer.imageUrl] = ملف الصورة الجديدة (لو null يبقى الصورة القديمة هي هي)
  /// [offer.image]    = رابط الصورة القديمة
  Future<void> updateBundleOffer(BundleOfferEntity offer) async {
    emit(UpdateBundleOfferLoading());

    String? finalImage = offer.image;

    // لو المستخدم اختار صورة جديدة نرفعها الأول
    if (offer.imageUrl != null) {
      final imageResult = await _uploadImageRepo.uploadImage(offer.imageUrl!);

      String? errorMessage;

      imageResult.fold(
            (failure) => errorMessage = failure.errMessage,
            (url) => finalImage = url,
      );

      if (errorMessage != null) {
        emit(UpdateBundleOfferFailure(errorMessage!));
        return;
      }
    }

    final updatedOffer = BundleOfferEntity(
      id: offer.id,
      image: finalImage,
      title: offer.title,
      description: offer.description,
      price: offer.price,
      createdAt: offer.createdAt,
    );

    final result = await _bundleOfferRepo.updateBundleOffer(updatedOffer);

    result.fold(
          (failure) => emit(UpdateBundleOfferFailure(failure.errMessage)),
          (_) => emit(UpdateBundleOfferSuccess()),
    );
  }
}