import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:passvera/domain/application_model.dart';
import 'package:passvera/domain/errors/storage_failures.dart';
import 'package:passvera/domain/i_keys_repository.dart';
import 'package:passvera/domain/tag_palette.dart';

part 'home_action_event.dart';
part 'home_action_state.dart';
part 'home_action_bloc.freezed.dart';

@injectable
class HomeActionBloc extends Bloc<HomeActionEvent, HomeActionState> {
  final IKeysRepository _keysRepository;
  HomeActionBloc(this._keysRepository) : super(HomeActionState.initial()) {
    on<HomeActionEvent>((event, emit) async {
      await event.map(
        encryptValue: (e) async {
          emit(state.copyWith(verifyFailureOrSuccess: none()));
          final key = e.appKey.trim();
          if (key.isEmpty || e.appValue.isEmpty) {
            emit(
              state.copyWith(
                verifyFailureOrSuccess: optionOf(
                  const Left(StorageFailure.emptyKey()),
                ),
              ),
            );
            return;
          }

          final model = ApplicationModel(
            key: key,
            value: e.appValue,
            tag: e.tag.trim().isEmpty ? TagPalette.defaultTag : e.tag.trim(),
            colorValue: e.colorValue,
          );
          final result = await _keysRepository.encryptValue(appModel: model);
          emit(state.copyWith(verifyFailureOrSuccess: optionOf(result)));
        },
      );
    });
  }
}
