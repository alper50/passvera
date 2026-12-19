part of 'onboard_bloc.dart';

@freezed
sealed class OnboardState with _$OnboardState {
  const factory OnboardState.initial() = _Initial;
  const factory OnboardState.onboardNotShowed() = _OnboardNotShowed;
  const factory OnboardState.onboardShowed() = _OnboardShowed;
}
