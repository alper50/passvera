import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:passvera/application/clipboardBloc/clipboard_bloc.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/domain/totp_generator.dart';
import 'package:passvera/presentation/core/theme/brand_surface.dart';
import 'package:passvera/presentation/core/theme/colors.dart';
import 'package:passvera/presentation/core/theme/text_styles.dart';
import 'package:passvera/presentation/core/widgets/confirm_dialog.dart';
import 'package:passvera/presentation/core/widgets/my_small_button.dart';

class AuthenticatorTile extends StatefulWidget {
  const AuthenticatorTile({
    super.key,
    required this.entry,
    required this.onDelete,
    this.clock,
  });

  final AuthenticatorEntry entry;
  final VoidCallback onDelete;

  /// Shared 1-second UTC clock so every visible tile flips in lockstep.
  final ValueListenable<DateTime>? clock;

  @override
  State<AuthenticatorTile> createState() => _AuthenticatorTileState();
}

class _AuthenticatorTileState extends State<AuthenticatorTile> {
  int? _cachedCounter;
  late String _code;
  late double _progress;

  @override
  void initState() {
    super.initState();
    _syncClock(widget.clock?.value ?? DateTime.now().toUtc());
    widget.clock?.addListener(_onClockTick);
  }

  @override
  void didUpdateWidget(covariant AuthenticatorTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clock != widget.clock) {
      oldWidget.clock?.removeListener(_onClockTick);
      widget.clock?.addListener(_onClockTick);
    }
    if (oldWidget.entry != widget.entry || oldWidget.clock != widget.clock) {
      if (oldWidget.entry != widget.entry) {
        _cachedCounter = null;
      }
      _syncClock(widget.clock?.value ?? DateTime.now().toUtc());
    }
  }

  @override
  void dispose() {
    widget.clock?.removeListener(_onClockTick);
    super.dispose();
  }

  void _onClockTick() {
    setState(() {
      _syncClock(widget.clock!.value);
    });
  }

  void _syncClock(DateTime now) {
    final counter = now.millisecondsSinceEpoch ~/ 1000 ~/ widget.entry.period;
    if (_cachedCounter != counter) {
      _cachedCounter = counter;
      _code = TotpGenerator.generateForCounter(widget.entry, counter);
    }
    _progress = TotpGenerator.progress(period: widget.entry.period, at: now);
  }

  /// 6 digits as `123 456`, 8 digits as `1234 5678`.
  String get _formattedCode {
    if (_code.length == 6 || _code.length == 8) {
      final half = _code.length ~/ 2;
      return '${_code.substring(0, half)} ${_code.substring(half)}';
    }
    return _code;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10.0),
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: MyColors.brand,
        borderRadius: BorderRadius.circular(15.0),
        border: Border.all(
          color: MyColors.ink,
          width: 3.0,
        ),
        boxShadow: [
          BoxShadow(
            color: context.colors.inkSoft,
            offset: const Offset(-5.0, 7.0),
            blurRadius: 5.0,
            blurStyle: BlurStyle.solid,
          ),
        ],
      ),
      child: BrandSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.entry.displayTitle,
                        style: MyTextStyles.headline2Bold,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.entry.displaySubtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.entry.displaySubtitle,
                          style: MyTextStyles.bodySmallBold,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context: context,
                      title: 'Delete code?',
                      message:
                          'Remove ${widget.entry.displayTitle} from authenticator?',
                    );
                    if (confirmed) {
                      widget.onDelete();
                    }
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formattedCode,
                    style: MyTextStyles.headline1Bold.copyWith(
                      letterSpacing: 2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    value: _progress,
                    strokeWidth: 4,
                    color: MyColors.ink,
                    backgroundColor: MyColors.inkSoft.withValues(alpha: 0.2),
                  ),
                ),
                const SizedBox(width: 12),
                MySmallButton(
                  icon: const Icon(Icons.copy_rounded, size: 35),
                  onTap: () => context.read<ClipboardBloc>().add(
                        ClipboardEvent.copySensitive(text: _code),
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
