import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:passvera/application/appearanceBloc/appearance_bloc.dart';
import 'package:passvera/application/lockBloc/lock_bloc.dart';
import 'package:passvera/domain/appearance_mode.dart';
import 'package:passvera/domain/errors/lock_failures.dart';
import 'package:passvera/domain/lock_constants.dart';
import 'package:passvera/injection.dart';
import 'package:passvera/presentation/backup/backup_view.dart';
import 'package:passvera/presentation/core/route/route.dart';
import 'package:passvera/presentation/core/theme/text_styles.dart';
import 'package:passvera/presentation/core/utils/failure_messages.dart';
import 'package:passvera/presentation/core/widgets/my_custom_container.dart';
import 'package:passvera/presentation/core/widgets/my_segmented_control.dart';
import 'package:passvera/presentation/core/widgets/my_small_button.dart';
import 'package:passvera/presentation/core/widgets/my_snackbar.dart';
import 'package:passvera/presentation/core/widgets/pin_pad.dart';

enum _PinFlow { none, set, changeCurrent, changeNew, remove }

@RoutePage()
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LockBloc>()..add(const LockEvent.checkPinStatus()),
      child: const _ProfileViewBody(),
    );
  }
}

class _ProfileViewBody extends StatefulWidget {
  const _ProfileViewBody();

  @override
  State<_ProfileViewBody> createState() => _ProfileViewBodyState();
}

class _ProfileViewBodyState extends State<_ProfileViewBody> {
  _PinFlow _flow = _PinFlow.none;
  String _pin = '';
  String _confirmPin = '';
  String _currentPin = '';
  String? _error;
  bool _awaitingConfirm = false;
  Timer? _lockoutTimer;

  bool get _needsCurrentPin =>
      _flow == _PinFlow.changeCurrent || _flow == _PinFlow.remove;

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }

  void _startLockoutTicker() {
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      context.read<LockBloc>().add(const LockEvent.refreshLockout());
    });
  }

  void _stopLockoutTicker() {
    _lockoutTimer?.cancel();
    _lockoutTimer = null;
  }

  void _resetFlow() {
    _stopLockoutTicker();
    setState(() {
      _flow = _PinFlow.none;
      _pin = '';
      _confirmPin = '';
      _currentPin = '';
      _error = null;
      _awaitingConfirm = false;
    });
  }

  void _startFlow(_PinFlow flow) {
    _stopLockoutTicker();
    final bloc = context.read<LockBloc>();
    final needsCurrent =
        flow == _PinFlow.changeCurrent || flow == _PinFlow.remove;
    final lockedOut = needsCurrent && bloc.state.isLockedOut;
    setState(() {
      _flow = flow;
      _pin = '';
      _confirmPin = '';
      _currentPin = '';
      _error = lockedOut
          ? 'Too many attempts. Try again in ${bloc.state.lockoutRemainingSeconds}s'
          : null;
      _awaitingConfirm = false;
    });
    if (needsCurrent) {
      bloc.add(const LockEvent.refreshLockout());
      if (lockedOut) _startLockoutTicker();
    }
  }

  void _onPinInput(String value) {
    setState(() {
      _error = null;
      if (_awaitingConfirm) {
        _confirmPin = value;
      } else {
        _pin = value;
      }
    });

    final active = _awaitingConfirm ? _confirmPin : _pin;
    if (active.length != kAppPinLength) return;

    final bloc = context.read<LockBloc>();
    switch (_flow) {
      case _PinFlow.set:
        if (!_awaitingConfirm) {
          setState(() {
            _awaitingConfirm = true;
            _pin = active;
            _confirmPin = '';
          });
        } else {
          bloc.add(LockEvent.setPin(pin: _pin, confirmPin: active));
        }
        break;
      case _PinFlow.changeCurrent:
        _currentPin = active;
        bloc.add(LockEvent.verifyPin(pin: active));
        break;
      case _PinFlow.changeNew:
        if (!_awaitingConfirm) {
          setState(() {
            _awaitingConfirm = true;
            _pin = active;
            _confirmPin = '';
          });
        } else {
          bloc.add(
            LockEvent.updatePin(
              currentPin: _currentPin,
              newPin: _pin,
              confirmNewPin: active,
            ),
          );
        }
        break;
      case _PinFlow.remove:
        bloc.add(LockEvent.removePin(currentPin: active));
        break;
      case _PinFlow.none:
        break;
    }
  }

  String _flowTitle() {
    switch (_flow) {
      case _PinFlow.set:
        return _awaitingConfirm ? 'Confirm new PIN' : 'Create PIN';
      case _PinFlow.changeCurrent:
        return 'Enter current PIN';
      case _PinFlow.changeNew:
        return _awaitingConfirm ? 'Confirm new PIN' : 'Enter new PIN';
      case _PinFlow.remove:
        return 'Enter PIN to remove';
      case _PinFlow.none:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LockBloc, AppLockState>(
          listenWhen: (p, c) => p.setFailureOrSuccess != c.setFailureOrSuccess,
          listener: (context, state) {
            state.setFailureOrSuccess.fold(
              () {},
              (either) => either.fold(
                (failure) => setState(() {
                  _error = failure.message;
                  _pin = '';
                  _confirmPin = '';
                  _awaitingConfirm = false;
                }),
                (_) {
                  showMySnackBar(context: context, message: 'PIN set');
                  _resetFlow();
                  context
                      .read<LockBloc>()
                      .add(const LockEvent.checkPinStatus());
                },
              ),
            );
          },
        ),
        BlocListener<LockBloc, AppLockState>(
          listenWhen: (p, c) =>
              p.verifyFailureOrSuccess != c.verifyFailureOrSuccess,
          listener: (context, state) {
            if (_flow != _PinFlow.changeCurrent) return;
            state.verifyFailureOrSuccess.fold(
              () {},
              (either) => either.fold(
                (failure) {
                  setState(() {
                    _error = failure.message;
                    _pin = '';
                    _currentPin = '';
                  });
                  if (state.isLockedOut) _startLockoutTicker();
                },
                (_) {
                  _stopLockoutTicker();
                  setState(() {
                    _flow = _PinFlow.changeNew;
                    _pin = '';
                    _confirmPin = '';
                    _awaitingConfirm = false;
                    _error = null;
                  });
                },
              ),
            );
          },
        ),
        BlocListener<LockBloc, AppLockState>(
          listenWhen: (p, c) =>
              p.lockoutRemainingSeconds != c.lockoutRemainingSeconds,
          listener: (context, state) {
            if (!_needsCurrentPin) return;
            if (state.isLockedOut) {
              setState(() {
                _error =
                    'Too many attempts. Try again in ${state.lockoutRemainingSeconds}s';
              });
              _startLockoutTicker();
            } else {
              _stopLockoutTicker();
              if (_error != null && _error!.startsWith('Too many attempts')) {
                setState(() => _error = null);
              }
            }
          },
        ),
        BlocListener<LockBloc, AppLockState>(
          listenWhen: (p, c) =>
              p.updateFailureOrSuccess != c.updateFailureOrSuccess,
          listener: (context, state) {
            state.updateFailureOrSuccess.fold(
              () {},
              (either) => either.fold(
                (failure) {
                  final stayOnNew = failure.maybeWhen(
                    pinMismatch: () => true,
                    invalidPin: () => true,
                    orElse: () => false,
                  );
                  setState(() {
                    _error = failure.message;
                    _pin = '';
                    _confirmPin = '';
                    _awaitingConfirm = false;
                    if (!stayOnNew) {
                      _flow = _PinFlow.changeCurrent;
                      _currentPin = '';
                    }
                  });
                  if (state.isLockedOut) _startLockoutTicker();
                },
                (_) {
                  showMySnackBar(context: context, message: 'PIN updated');
                  _resetFlow();
                  context
                      .read<LockBloc>()
                      .add(const LockEvent.checkPinStatus());
                },
              ),
            );
          },
        ),
        BlocListener<LockBloc, AppLockState>(
          listenWhen: (p, c) =>
              p.removeFailureOrSuccess != c.removeFailureOrSuccess,
          listener: (context, state) {
            state.removeFailureOrSuccess.fold(
              () {},
              (either) => either.fold(
                (failure) {
                  setState(() {
                    _error = failure.message;
                    _pin = '';
                  });
                  if (state.isLockedOut) _startLockoutTicker();
                },
                (_) {
                  showMySnackBar(context: context, message: 'PIN removed');
                  _resetFlow();
                  context
                      .read<LockBloc>()
                      .add(const LockEvent.checkPinStatus());
                },
              ),
            );
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              if (_flow != _PinFlow.none) {
                _resetFlow();
              } else {
                AutoRouter.of(context).pop();
              }
            },
          ),
        ),
        body: BlocBuilder<LockBloc, AppLockState>(
          builder: (context, state) {
            if (_flow != _PinFlow.none) {
              final lockedOut = _needsCurrentPin && state.isLockedOut;
              return Padding(
                padding: const EdgeInsets.all(24),
                child: PinPad(
                  pin: _awaitingConfirm ? _confirmPin : _pin,
                  title: _flowTitle(),
                  errorText: _error,
                  enabled: !state.isLoading && !lockedOut,
                  onChanged: _onPinInput,
                ),
              );
            }

            // Scrolls: with a PIN set the cards outgrow small phones.
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MyCustomContainer(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('App Lock',
                            style: MyTextStyles.headline2Bold),
                        Text(
                          state.isPinEnabled ? 'On' : 'Off',
                          style: MyTextStyles.headline3,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (!state.isPinEnabled)
                    _ProfileAction(
                      label: 'Set PIN',
                      icon: Icons.lock_outline,
                      onTap: () => _startFlow(_PinFlow.set),
                    )
                  else ...[
                    _ProfileAction(
                      label: 'Change PIN',
                      icon: Icons.lock_reset_outlined,
                      onTap: () => _startFlow(_PinFlow.changeCurrent),
                    ),
                    const SizedBox(height: 16),
                    _ProfileAction(
                      label: 'Remove PIN',
                      icon: Icons.lock_open_outlined,
                      onTap: () => _startFlow(_PinFlow.remove),
                    ),
                  ],
                  const SizedBox(height: 32),
                  const _BackupEntry(),
                  const SizedBox(height: 32),
                  const _AppearanceEntry(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MyCustomContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: MyTextStyles.headline3Bold),
          MySmallButton(
            icon: Icon(icon, size: 32),
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

/// Light/dark preference. Device-only: not part of Drive backups.
class _AppearanceEntry extends StatelessWidget {
  const _AppearanceEntry();

  static final _segments = [
    for (final mode in AppearanceMode.values)
      switch (mode) {
        AppearanceMode.system => const MySegment(
            label: 'System',
            icon: Icons.brightness_auto_outlined,
          ),
        AppearanceMode.light =>
          const MySegment(label: 'Light', icon: Icons.light_mode_outlined),
        AppearanceMode.dark =>
          const MySegment(label: 'Dark', icon: Icons.dark_mode_outlined),
      },
  ];

  @override
  Widget build(BuildContext context) {
    return MyCustomContainer(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Appearance', style: MyTextStyles.headline3Bold),
          const SizedBox(height: 10),
          BlocBuilder<AppearanceBloc, AppearanceState>(
            builder: (context, state) => MySegmentedControl(
              segments: _segments,
              selectedIndex: state.mode.index,
              onSelected: (i) => context.read<AppearanceBloc>().add(
                    AppearanceEvent.modeChanged(AppearanceMode.values[i]),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Drive backup status with a way into the backup screen.
class _BackupEntry extends StatelessWidget {
  const _BackupEntry();

  @override
  Widget build(BuildContext context) {
    return MyCustomContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Google Drive backup', style: MyTextStyles.headline3Bold),
                SizedBox(height: 2),
                BackupSyncStatusText(style: MyTextStyles.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          MySmallButton(
            icon: const Icon(Icons.cloud_outlined, size: 32),
            onTap: () => context.router.push(const BackupRoute()),
          ),
        ],
      ),
    );
  }
}
