part of 'home_bloc.dart';

@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.initial() = _Initial;
  const factory HomeState.valuesLoading() = _ValuesLoading;

  /// [values] is the list to show (tag filter applied); [allValues] keeps the
  /// full list so the filter can change without reloading storage.
  const factory HomeState.loadSuccess({
    required List<ApplicationModel> values,
    required List<ApplicationModel> allValues,
    required List<String> tags,
    String? selectedTag,
  }) = _LoadSuccess;
  const factory HomeState.loadSuccessEmpty() = _LoadSuccessEmpty;
  const factory HomeState.loadFailed({
    required Option<StorageFailure> storageFailureOrSuccessOption,
  }) = _LoadFailed;
}
