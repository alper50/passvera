part of 'pass_action_bloc.dart';

@freezed
abstract class PassActionState with _$PassActionState {
  const factory PassActionState({
    required Option<Either<StorageFailure, Unit>> deleteFailureOrSuccess,
    required Option<Either<StorageFailure, Unit>> updateFailureOrSuccess,
  }) = _PassActionState;

  factory PassActionState.initial() => PassActionState(
        deleteFailureOrSuccess: none(),
        updateFailureOrSuccess: none(),
      );
}
