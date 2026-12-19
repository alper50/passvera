import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:passvera/application/clipboardBloc/clipboard_bloc.dart';
import 'package:passvera/application/passActionBloc/pass_action_bloc.dart';
import 'package:passvera/domain/application_model.dart';
import 'package:passvera/domain/tag_palette.dart';
import 'package:passvera/injection.dart';
import 'package:passvera/presentation/core/theme/brand_surface.dart';
import 'package:passvera/presentation/core/theme/colors.dart';
import 'package:passvera/presentation/core/utils/failure_messages.dart';
import 'package:passvera/presentation/core/widgets/clipboard_snackbar_listener.dart';
import 'package:passvera/presentation/core/widgets/my_snackbar.dart';
import 'package:passvera/presentation/home/passwordDetailView/pass_detail_view_body.dart';

@RoutePage()
class PassDetailView extends StatelessWidget {
  final ApplicationModel model;
  const PassDetailView({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<PassActionBloc>(),
        ),
        BlocProvider(
          create: (context) => getIt<ClipboardBloc>(),
        ),
      ],
      child: _PassDetailScaffold(initialModel: model),
    );
  }
}

class _PassDetailScaffold extends StatefulWidget {
  const _PassDetailScaffold({required this.initialModel});

  final ApplicationModel initialModel;

  @override
  State<_PassDetailScaffold> createState() => _PassDetailScaffoldState();
}

class _PassDetailScaffoldState extends State<_PassDetailScaffold> {
  late ApplicationModel _model = widget.initialModel;
  ApplicationModel? _pendingUpdate;
  bool _hasChanges = false;
  bool _editDialogOpen = false;

  void _onEditDialogStateChanged(bool isOpen) {
    _editDialogOpen = isOpen;
  }

  void _onUpdateRequested(ApplicationModel draft) {
    final trimmedTag = draft.tag.trim();
    _pendingUpdate = draft.copyWith(
      key: draft.key.trim(),
      tag: trimmedTag.isEmpty ? TagPalette.defaultTag : trimmedTag,
    );
    context.read<PassActionBloc>().add(
          PassActionEvent.updatePass(
            pass: draft,
            oldKey: _model.key,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        ClipboardSnackBarListener(),
        BlocListener<PassActionBloc, PassActionState>(
          listenWhen: (previous, current) =>
              previous.deleteFailureOrSuccess != current.deleteFailureOrSuccess,
          listener: (context, state) {
            state.deleteFailureOrSuccess.fold(
              () {},
              (either) => either.fold(
                (failure) => showMySnackBar(
                  isError: true,
                  context: context,
                  message: failure.message,
                ),
                (_) {
                  showMySnackBar(
                    context: context,
                    message: 'Successfully Deleted',
                  );
                  AutoRouter.of(context).pop(true);
                },
              ),
            );
          },
        ),
        BlocListener<PassActionBloc, PassActionState>(
          listenWhen: (previous, current) =>
              previous.updateFailureOrSuccess != current.updateFailureOrSuccess,
          listener: (context, state) {
            state.updateFailureOrSuccess.fold(
              () {},
              (either) => either.fold(
                (failure) {
                  _pendingUpdate = null;
                  showMySnackBar(
                    isError: true,
                    context: context,
                    message: failure.message,
                  );
                },
                (_) {
                  if (_editDialogOpen) {
                    _editDialogOpen = false;
                    Navigator.of(context).pop();
                  }
                  setState(() {
                    if (_pendingUpdate != null) {
                      _model = _pendingUpdate!;
                      _pendingUpdate = null;
                    }
                    _hasChanges = true;
                  });
                  showMySnackBar(
                    context: context,
                    message: 'Successfully Updated',
                  );
                },
              ),
            );
          },
        ),
      ],
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            AutoRouter.of(context).pop(_hasChanges);
          }
        },
        // The whole screen is painted in the entry's tag color.
        child: BrandSurface(
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Color(_model.colorValue),
              elevation: 0,
              automaticallyImplyLeading: false,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: MyColors.ink,
                ),
                onPressed: () {
                  AutoRouter.of(context).pop(_hasChanges);
                },
              ),
            ),
            backgroundColor: Color(_model.colorValue),
            body: SafeArea(
              top: false,
              child: PassDetailBody(
                model: _model,
                onUpdateRequested: _onUpdateRequested,
                onEditDialogStateChanged: _onEditDialogStateChanged,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
