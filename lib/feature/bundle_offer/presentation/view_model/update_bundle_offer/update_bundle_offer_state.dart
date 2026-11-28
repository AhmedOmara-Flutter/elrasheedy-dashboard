part of 'update_bundle_offer_cubit.dart';

@immutable
sealed class UpdateBundleOfferState {}

final class UpdateBundleOfferInitial extends UpdateBundleOfferState {}

final class UpdateBundleOfferLoading extends UpdateBundleOfferState {}

final class UpdateBundleOfferSuccess extends UpdateBundleOfferState {}

final class UpdateBundleOfferFailure extends UpdateBundleOfferState {
  final String errMessage;

  UpdateBundleOfferFailure(this.errMessage);
}