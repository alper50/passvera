import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/domain/errors/authenticator_failures.dart';
import 'package:passvera/domain/i_authenticator_repository.dart';
import 'package:passvera/domain/otp_auth_parser.dart';

part 'authenticator_event.dart';
part 'authenticator_state.dart';
part 'authenticator_bloc.freezed.dart';

@injectable
class AuthenticatorBloc extends Bloc<AuthenticatorEvent, AuthenticatorState> {
  AuthenticatorBloc(this._repository) : super(AuthenticatorState.initial()) {
    on<AuthenticatorEvent>((event, emit) async {
      await event.map(
        loadAll: (_) async {
          emit(state.copyWith(isLoading: true, loadFailureOrSuccess: none()));
          final result = await _repository.loadAll();
          result.fold(
            (failure) => emit(
              state.copyWith(
                isLoading: false,
                entries: const [],
                loadFailureOrSuccess: optionOf(Left(failure)),
              ),
            ),
            (loaded) => emit(
              state.copyWith(
                isLoading: false,
                entries: loaded.entries,
                loadFailureOrSuccess: loaded.hasCorrupted
                    ? optionOf(
                        Left(
                          AuthenticatorFailure.corruptedEntries(
                            count: loaded.corruptedCount,
                          ),
                        ),
                      )
                    : optionOf(Right(loaded.entries)),
              ),
            ),
          );
        },
        addFromUri: (e) async {
          emit(state.copyWith(isLoading: true, addFailureOrSuccess: none()));
          await _afterAdd(await _repository.addFromOtpAuthUri(e.uri), emit);
        },
        addManual: (e) async {
          emit(state.copyWith(isLoading: true, addFailureOrSuccess: none()));
          final parsed = OtpAuthParser.fromManual(
            issuer: e.issuer,
            account: e.account,
            secret: e.secret,
            digits: e.digits,
            period: e.period,
            algorithm: e.algorithm,
          );
          final result = await parsed.fold(
            (failure) async => Left<AuthenticatorFailure, Unit>(failure),
            _repository.addEntry,
          );
          await _afterAdd(result, emit);
        },
        delete: (e) async {
          emit(state.copyWith(isLoading: true, deleteFailureOrSuccess: none()));
          final result = await _repository.delete(id: e.id);
          await result.fold(
            (failure) async => emit(
              state.copyWith(
                isLoading: false,
                deleteFailureOrSuccess: optionOf(Left(failure)),
              ),
            ),
            (_) async {
              final refreshed = await _repository.getAll();
              refreshed.fold(
                (failure) => emit(
                  state.copyWith(
                    isLoading: false,
                    deleteFailureOrSuccess: optionOf(Left(failure)),
                  ),
                ),
                (entries) => emit(
                  state.copyWith(
                    isLoading: false,
                    entries: entries,
                    deleteFailureOrSuccess: optionOf(const Right(unit)),
                  ),
                ),
              );
            },
          );
        },
        clearMessages: (_) async => emit(
          state.copyWith(
            addFailureOrSuccess: none(),
            deleteFailureOrSuccess: none(),
            loadFailureOrSuccess: none(),
          ),
        ),
      );
    });
  }

  final IAuthenticatorRepository _repository;

  /// Reports an add and, when it saved, refreshes the list.
  Future<void> _afterAdd(
    Either<AuthenticatorFailure, Unit> result,
    Emitter<AuthenticatorState> emit,
  ) async {
    if (result.isLeft()) {
      emit(state.copyWith(isLoading: false, addFailureOrSuccess: some(result)));
      return;
    }
    final refreshed = await _repository.getAll();
    refreshed.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          addFailureOrSuccess: optionOf(Left(failure)),
        ),
      ),
      (entries) => emit(
        state.copyWith(
          isLoading: false,
          entries: entries,
          addFailureOrSuccess: optionOf(const Right(unit)),
        ),
      ),
    );
  }
}
