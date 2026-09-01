import '../data/models/verification_request_model.dart';

abstract class VerificationListState {}

class VerificationListInitial extends VerificationListState {}

class VerificationListLoading extends VerificationListState {}

class VerificationListLoaded extends VerificationListState {
  final List<VerificationRequest> requests;
  VerificationListLoaded(this.requests);
}

class VerificationListError extends VerificationListState {
  final String message;
  VerificationListError(this.message);
}
