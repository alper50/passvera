import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:passvera/application/authenticatorBloc/authenticator_bloc.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/presentation/core/theme/brand_surface.dart';
import 'package:passvera/presentation/core/theme/colors.dart';
import 'package:passvera/presentation/core/theme/text_styles.dart';
import 'package:passvera/presentation/core/utils/failure_messages.dart';
import 'package:passvera/presentation/core/widgets/form_dialog.dart';
import 'package:passvera/presentation/core/widgets/my_tag_chip.dart';

/// How a new authenticator code is added.
enum AddAuthenticatorMethod { scanQr, enterKey }

/// Asks whether to scan a QR code or type the setup key. Null if dismissed.
Future<AddAuthenticatorMethod?> showAddAuthenticatorSheet(
  BuildContext context,
) {
  return showModalBottomSheet<AddAuthenticatorMethod>(
    context: context,
    backgroundColor: MyColors.transparent,
    barrierColor: MyColors.ink.withValues(alpha: 0.35),
    builder: (sheetContext) => BrandSurface(
      child: Container(
        decoration: const BoxDecoration(
          color: MyColors.brand,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          border: Border(
            top: BorderSide(color: MyColors.ink, width: 4),
            left: BorderSide(color: MyColors.ink, width: 4),
            right: BorderSide(color: MyColors.ink, width: 4),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add a code',
                  style: MyTextStyles.headline2Bold,
                ),
                const SizedBox(height: 16),
                _MethodTile(
                  icon: Icons.qr_code_scanner_rounded,
                  title: 'Scan a QR code',
                  subtitle: 'Or a Google Authenticator export',
                  onTap: () => Navigator.of(sheetContext)
                      .pop(AddAuthenticatorMethod.scanQr),
                ),
                const SizedBox(height: 12),
                _MethodTile(
                  icon: Icons.keyboard_rounded,
                  title: 'Enter a setup key',
                  subtitle: 'The key shown under the QR code',
                  onTap: () => Navigator.of(sheetContext)
                      .pop(AddAuthenticatorMethod.enterKey),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MyColors.surfaceWhite.withValues(alpha: 0.72),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: MyColors.ink, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 30, color: MyColors.ink),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: MyTextStyles.bodyLargeBold),
                    const SizedBox(height: 2),
                    Text(subtitle, style: MyTextStyles.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: MyColors.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form for a setup key typed by hand. Saves through [bloc]; resolves to true
/// once the entry is stored.
Future<bool> showManualEntryDialog({
  required BuildContext context,
  required AuthenticatorBloc bloc,
}) async {
  final added = await showDialog<bool>(
    context: context,
    barrierColor: MyColors.ink.withValues(alpha: 0.35),
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: const BrandSurface(child: ManualEntryDialog()),
    ),
  );
  return added ?? false;
}

class ManualEntryDialog extends StatefulWidget {
  const ManualEntryDialog({super.key});

  @override
  State<ManualEntryDialog> createState() => _ManualEntryDialogState();
}

class _ManualEntryDialogState extends State<ManualEntryDialog> {
  static const List<int> _digitOptions = [6, 7, 8];
  static const List<int> _periodOptions = [30, 60];

  final _issuerController = TextEditingController();
  final _accountController = TextEditingController();
  final _secretController = TextEditingController();

  int _digits = 6;
  int _period = 30;
  TotpAlgorithm _algorithm = TotpAlgorithm.sha1;
  bool _showAdvanced = false;
  String? _error;

  @override
  void dispose() {
    _issuerController.dispose();
    _accountController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  void _submit() {
    context.read<AuthenticatorBloc>().add(
          AuthenticatorEvent.addManual(
            issuer: _issuerController.text,
            account: _accountController.text,
            secret: _secretController.text,
            digits: _digits,
            period: _period,
            algorithm: _algorithm,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthenticatorBloc, AuthenticatorState>(
      listenWhen: (previous, current) =>
          previous.addFailureOrSuccess != current.addFailureOrSuccess,
      listener: (context, state) {
        state.addFailureOrSuccess.fold(
          () {},
          (either) => either.fold(
            (failure) => setState(() => _error = failure.message),
            (_) => Navigator.of(context).pop(true),
          ),
        );
      },
      child: Dialog(
        backgroundColor: MyColors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: MyColors.brand,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: MyColors.ink, width: 4),
            boxShadow: const [
              BoxShadow(
                color: MyColors.inkSoft,
                offset: Offset(-4, 6),
                blurRadius: 12,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Text(
                  'Enter a setup key',
                  style: MyTextStyles.headline2Bold,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _Label('Service'),
                      MyTextField(
                        text: 'e.g. GitHub',
                        controller: _issuerController,
                        onChanged: (_) => _clearError(),
                      ),
                      const SizedBox(height: 10),
                      const _Label('Account (optional)'),
                      MyTextField(
                        text: 'e.g. me@example.com',
                        controller: _accountController,
                        onChanged: (_) => _clearError(),
                      ),
                      const SizedBox(height: 10),
                      const _Label('Setup key'),
                      MyTextField(
                        text: 'e.g. JBSW Y3DP EHPK 3PXP',
                        controller: _secretController,
                        isSecret: true,
                        startRevealed: true,
                        onChanged: (_) => _clearError(),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: _error == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: _ErrorBox(message: _error!),
                              ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: MyColors.ink,
                            padding: EdgeInsets.zero,
                            textStyle: MyTextStyles.bodyLargeBold,
                          ),
                          onPressed: () =>
                              setState(() => _showAdvanced = !_showAdvanced),
                          icon: AnimatedRotation(
                            turns: _showAdvanced ? 0.5 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: const Icon(Icons.expand_more_rounded),
                          ),
                          label: const Text('Advanced'),
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: _showAdvanced
                            ? _AdvancedPanel(
                                digits: _digits,
                                period: _period,
                                algorithm: _algorithm,
                                digitOptions: _digitOptions,
                                periodOptions: _periodOptions,
                                onDigits: (v) => setState(() => _digits = v),
                                onPeriod: (v) => setState(() => _period = v),
                                onAlgorithm: (v) =>
                                    setState(() => _algorithm = v),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: MyColors.ink, width: 2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: MyFormButton(
                          title: 'Close',
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BlocSelector<AuthenticatorBloc,
                            AuthenticatorState, bool>(
                          selector: (state) => state.isLoading,
                          builder: (context, isLoading) => MyFormButton(
                            title: 'Add',
                            onPressed: isLoading ? null : _submit,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdvancedPanel extends StatelessWidget {
  const _AdvancedPanel({
    required this.digits,
    required this.period,
    required this.algorithm,
    required this.digitOptions,
    required this.periodOptions,
    required this.onDigits,
    required this.onPeriod,
    required this.onAlgorithm,
  });

  final int digits;
  final int period;
  final TotpAlgorithm algorithm;
  final List<int> digitOptions;
  final List<int> periodOptions;
  final ValueChanged<int> onDigits;
  final ValueChanged<int> onPeriod;
  final ValueChanged<TotpAlgorithm> onAlgorithm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MyColors.surfaceWhite.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MyColors.ink, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Leave these as they are unless the service says otherwise.',
            style: MyTextStyles.bodySmall,
          ),
          const SizedBox(height: 10),
          const Text('Digits', style: MyTextStyles.bodySmallBold),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in digitOptions)
                MyTagChip(
                  label: '$option',
                  selected: digits == option,
                  onTap: () => onDigits(option),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Refresh every', style: MyTextStyles.bodySmallBold),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in periodOptions)
                MyTagChip(
                  label: '${option}s',
                  selected: period == option,
                  onTap: () => onPeriod(option),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Algorithm', style: MyTextStyles.bodySmallBold),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in TotpAlgorithm.values)
                MyTagChip(
                  label: option.wireName,
                  selected: algorithm == option,
                  onTap: () => onAlgorithm(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: MyColors.error,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MyColors.ink, width: 2),
      ),
      child: Text(message, style: MyTextStyles.bodySmallBold),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: MyTextStyles.bodyLargeBold),
    );
  }
}
