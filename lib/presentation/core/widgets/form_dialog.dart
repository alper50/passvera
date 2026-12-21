import 'package:flutter/material.dart';
import 'package:passvera/domain/password_generator.dart';
import 'package:passvera/domain/tag_palette.dart';
import 'package:passvera/presentation/core/theme/brand_surface.dart';
import 'package:passvera/presentation/core/theme/colors.dart';
import 'package:passvera/presentation/core/theme/text_styles.dart';
import 'package:passvera/presentation/core/widgets/my_tag_chip.dart';
import 'package:password_strength_checker/password_strength_checker.dart';

Future<void> showFormDialog({
  required BuildContext context,
  required void Function({
    required String appKey,
    required String appValue,
    required String tag,
    required int colorValue,
  }) onPressed,
  String title = 'Lets Add New One',
  String initialKey = '',
  String initialValue = '',
  String initialTag = TagPalette.defaultTag,
  int initialColorValue = TagPalette.defaultColorValue,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: MyColors.ink.withValues(alpha: 0.35),
    // Painted in the entry's tag color: a brand surface in both themes.
    builder: (BuildContext context) => BrandSurface(
      child: _SecretFormDialog(
        title: title,
        initialKey: initialKey,
        initialValue: initialValue,
        initialTag: initialTag,
        initialColorValue: initialColorValue,
        onPressed: onPressed,
      ),
    ),
  );
}

/// Create/edit form. Title and actions stay pinned; only the fields scroll,
/// so the buttons remain reachable on small screens and with the keyboard up.
class _SecretFormDialog extends StatefulWidget {
  const _SecretFormDialog({
    required this.title,
    required this.initialKey,
    required this.initialValue,
    required this.initialTag,
    required this.initialColorValue,
    required this.onPressed,
  });

  final String title;
  final String initialKey;
  final String initialValue;
  final String initialTag;
  final int initialColorValue;
  final void Function({
    required String appKey,
    required String appValue,
    required String tag,
    required int colorValue,
  }) onPressed;

  @override
  State<_SecretFormDialog> createState() => _SecretFormDialogState();
}

class _SecretFormDialogState extends State<_SecretFormDialog> {
  late final TextEditingController _keyController =
      TextEditingController(text: widget.initialKey);
  late final TextEditingController _valueController =
      TextEditingController(text: widget.initialValue);
  late final TextEditingController _tagController =
      TextEditingController(text: widget.initialTag);
  late final ValueNotifier<PasswordStrength?> _strength =
      ValueNotifier(_strengthOf(widget.initialValue));
  late int _selectedColor = widget.initialColorValue;
  PasswordGeneratorOptions _generatorOptions = const PasswordGeneratorOptions();
  bool _showGeneratorOptions = false;

  static const double _strengthBarHeight = 22;

  static PasswordStrength? _strengthOf(String text) =>
      text.isEmpty ? null : PasswordStrength.calculate(text: text);

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    _tagController.dispose();
    _strength.dispose();
    super.dispose();
  }

  void _generatePassword() {
    final password = VaultPasswordGenerator.generate(
      options: _generatorOptions,
    );
    _valueController.value = TextEditingValue(text: password);
    _strength.value = _strengthOf(password);
  }

  void _updateGeneratorOptions(PasswordGeneratorOptions next) {
    if (!next.hasAnyGroup) return;
    setState(() => _generatorOptions = next);
    _generatePassword();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: MyColors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Color(_selectedColor),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text(widget.title, style: MyTextStyles.headline2Bold),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _SectionLabel('App'),
                    MyTextField(
                      text: 'e.g. Gmail',
                      controller: _keyController,
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 10),
                    const _SectionLabel('Password'),
                    MyTextField(
                      text: 'Type or generate one',
                      isSecret: true,
                      controller: _valueController,
                      onChanged: (value) =>
                          _strength.value = _strengthOf(value),
                    ),
                    // The generator sits next to the meter it fills. Aligned
                    // to the bar, not the row: the meter adds a status line
                    // below the bar once there is a password.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: (_GeneratorIconButton.size -
                                      _strengthBarHeight) /
                                  2,
                            ),
                            child: PasswordStrengthChecker(
                              strength: _strength,
                              configuration:
                                  const PasswordStrengthCheckerConfiguration(
                                height: _strengthBarHeight,
                                borderWidth: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _GeneratorIconButton(
                          tooltip: 'Generator options',
                          icon: Icons.tune_rounded,
                          selected: _showGeneratorOptions,
                          onPressed: () => setState(
                            () =>
                                _showGeneratorOptions = !_showGeneratorOptions,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _GeneratorIconButton(
                          tooltip: 'Generate password',
                          icon: Icons.auto_awesome,
                          onPressed: _generatePassword,
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: _showGeneratorOptions
                          ? Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: _GeneratorOptionsPanel(
                                options: _generatorOptions,
                                onChanged: _updateGeneratorOptions,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 18),
                    const _SectionLabel('Tag'),
                    MyTextField(
                      text: 'e.g. Work, Social',
                      controller: _tagController,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TagPalette.suggestedTags
                          .map(
                            (tag) => MyTagChip(
                              label: tag,
                              selected:
                                  _tagController.text.trim().toLowerCase() ==
                                      tag.toLowerCase(),
                              onTap: () =>
                                  setState(() => _tagController.text = tag),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 18),
                    const _SectionLabel('Color'),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: TagPalette.colorValues
                          .map(
                            (colorValue) => _ColorDot(
                              colorValue: colorValue,
                              selected: _selectedColor == colorValue,
                              onTap: () =>
                                  setState(() => _selectedColor = colorValue),
                            ),
                          )
                          .toList(),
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
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MyFormButton(
                        title: 'Save',
                        onPressed: () => widget.onPressed(
                          appKey: _keyController.text,
                          appValue: _valueController.text,
                          tag: _tagController.text,
                          colorValue: _selectedColor,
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
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: MyTextStyles.bodyLargeBold),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.colorValue,
    required this.selected,
    required this.onTap,
  });

  final int colorValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Color(colorValue),
            shape: BoxShape.circle,
            border: Border.all(
              color: MyColors.ink,
              width: selected ? 3.5 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    MyColors.inkSoft.withValues(alpha: selected ? 0.55 : 0.25),
                offset: Offset(
                  selected ? -2.5 : -1.5,
                  selected ? 2.5 : 1.5,
                ),
                blurRadius: selected ? 5 : 3,
              ),
            ],
          ),
          child: AnimatedOpacity(
            opacity: selected ? 1 : 0,
            duration: const Duration(milliseconds: 160),
            child: const Icon(Icons.check, size: 18),
          ),
        ),
      ),
    );
  }
}

class _GeneratorIconButton extends StatelessWidget {
  const _GeneratorIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  static const double size = 36;

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    // Icon only: the tooltip names it (long press, screen readers).
    return Tooltip(
      message: tooltip,
      child: Material(
        color: MyColors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? MyColors.ink
                  : MyColors.surfaceWhite.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: MyColors.ink, width: 2),
            ),
            child: Icon(
              icon,
              size: 20,
              color: selected ? MyColors.surfaceWhite : MyColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _GeneratorOptionsPanel extends StatelessWidget {
  const _GeneratorOptionsPanel({
    required this.options,
    required this.onChanged,
  });

  final PasswordGeneratorOptions options;
  final ValueChanged<PasswordGeneratorOptions> onChanged;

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
          const Text('Length', style: MyTextStyles.bodySmallBold),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in PasswordGeneratorOptions.presets)
                MyTagChip(
                  label: '$preset',
                  selected: options.length == preset,
                  onTap: () => onChanged(options.copyWith(length: preset)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Characters', style: MyTextStyles.bodySmallBold),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MyTagChip(
                label: 'A-Z',
                selected: options.uppercase,
                onTap: () =>
                    onChanged(options.copyWith(uppercase: !options.uppercase)),
              ),
              MyTagChip(
                label: 'a-z',
                selected: options.lowercase,
                onTap: () =>
                    onChanged(options.copyWith(lowercase: !options.lowercase)),
              ),
              MyTagChip(
                label: '0-9',
                selected: options.digits,
                onTap: () =>
                    onChanged(options.copyWith(digits: !options.digits)),
              ),
              MyTagChip(
                label: '!@#',
                selected: options.symbols,
                onTap: () =>
                    onChanged(options.copyWith(symbols: !options.symbols)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MyFormButton extends StatelessWidget {
  const MyFormButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isDestructive = false,
  });
  final String title;

  /// `null` disables the button.
  final void Function()? onPressed;

  /// Irreversible action (delete): error fill so it is not mistaken for
  /// the neutral choice next to it.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          // The error fill is a brand surface: black ink in both themes.
          foregroundColor: isDestructive ? MyColors.ink : colors.ink,
          disabledForegroundColor: colors.ink.withValues(alpha: 0.4),
          disabledBackgroundColor: colors.surfaceWhite.withValues(alpha: 0.4),
          backgroundColor: isDestructive
              ? MyColors.error
              : colors.surfaceWhite.withValues(alpha: 0.72),
          textStyle: MyTextStyles.bodyLargeBold,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
            side: BorderSide(
              color: colors.ink,
              width: 2.0,
            ),
          ),
          elevation: 0.0,
        ),
        onPressed: onPressed,
        child: Text(title),
      ),
    );
  }
}

class MyTextField extends StatefulWidget {
  final String text;
  final TextEditingController controller;
  final void Function(String) onChanged;

  /// Hides the value and keeps it away from keyboard learning/suggestions
  /// and platform autofill.
  final bool isSecret;

  /// For a secret that is easier to type in the clear (a 2FA setup key):
  /// starts revealed but keeps the keyboard privacy of [isSecret].
  final bool startRevealed;

  const MyTextField({
    super.key,
    required this.text,
    required this.controller,
    required this.onChanged,
    this.isSecret = false,
    this.startRevealed = false,
  });

  @override
  State<MyTextField> createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<MyTextField> {
  bool _focused = false;
  late bool _revealed = widget.startRevealed;

  @override
  Widget build(BuildContext context) {
    // Symmetric inset so fields align with action buttons.
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Focus(
        onFocusChange: (hasFocus) {
          setState(() => _focused = hasFocus);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0.0, _focused ? -1.0 : 0.0, 0.0),
          decoration: BoxDecoration(
            color: MyColors.surfaceWhite.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(15.0),
            border: Border.all(
              color: MyColors.ink,
              width: _focused ? 3.5 : 3.0,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    MyColors.inkSoft.withValues(alpha: _focused ? 0.45 : 0.32),
                offset: Offset(_focused ? -3.0 : -4.0, _focused ? 4.0 : 5.0),
                blurRadius: _focused ? 10.0 : 8.0,
                spreadRadius: 0,
              ),
            ],
          ),
          child: TextFormField(
            onChanged: (string) => widget.onChanged(string),
            controller: widget.controller,
            obscureText: widget.isSecret && !_revealed,
            enableSuggestions: !widget.isSecret,
            autocorrect: !widget.isSecret,
            enableIMEPersonalizedLearning: !widget.isSecret,
            keyboardType:
                widget.isSecret ? TextInputType.visiblePassword : null,
            autofillHints: widget.isSecret ? null : const <String>[],
            style: const TextStyle(
              fontSize: 16.0,
              color: MyColors.ink,
              decoration: TextDecoration.none,
            ),
            decoration: InputDecoration(
              labelText: widget.text,
              labelStyle: const TextStyle(
                fontSize: 18.0,
                color: MyColors.ink,
              ),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide.none,
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide.none,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              suffixIcon: widget.isSecret
                  ? IconButton(
                      tooltip: _revealed ? 'Hide password' : 'Show password',
                      icon: Icon(
                        _revealed
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: MyColors.ink,
                      ),
                      onPressed: () => setState(() => _revealed = !_revealed),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
