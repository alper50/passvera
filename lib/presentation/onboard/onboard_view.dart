import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:passvera/application/onboardBloc/onboard_bloc.dart';
import 'package:passvera/injection.dart';
import 'package:passvera/presentation/core/route/route.dart';
import 'package:passvera/presentation/core/theme/colors.dart';
import 'package:passvera/presentation/core/widgets/form_dialog.dart';
import 'package:passvera/presentation/core/widgets/my_small_button.dart';
import 'package:passvera/presentation/onboard/onboard_view_body.dart';

@RoutePage()
class OnboardView extends StatelessWidget {
  const OnboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OnboardBloc>(),
      child: const _OnboardViewContent(),
    );
  }
}

class _OnboardViewContent extends StatefulWidget {
  const _OnboardViewContent();

  @override
  State<_OnboardViewContent> createState() => _OnboardViewContentState();
}

class _OnboardViewContentState extends State<_OnboardViewContent> {
  final PageController _pageController = PageController(initialPage: 0);
  bool _finishing = false;
  static const _pages = [
    (
      icon: Icons.lock_outline_rounded,
      title: 'Your vault, offline',
      description: 'Passwords stay on this device in secure storage. '
          'Google Drive backup is optional and end-to-end encrypted.',
    ),
    (
      icon: Icons.qr_code_scanner_rounded,
      title: 'Codes built in',
      description: 'Scan a QR code or enter a setup key to keep your '
          'two-factor codes right next to your passwords.',
    ),
    (
      icon: Icons.pin_outlined,
      title: 'Locked when you leave',
      description: 'Set a PIN in Profile and Passvera relocks every time '
          'the app goes to the background.',
    ),
  ];
  int currentPage = 0;

  bool get _isLastPage => currentPage == _pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardBloc, OnboardState>(
      listener: (context, state) {
        state.maybeMap(
          onboardShowed: (_) {
            AutoRouter.of(context).pushAndPopUntil(
              const HomeRoute(),
              predicate: (_) => false,
            );
          },
          orElse: () {},
        );
      },
      child: Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: (index) {
                setState(() {
                  currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                final page = _pages[index];
                return OnboardViewBody(
                  icon: page.icon,
                  title: page.title,
                  description: page.description,
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const SizedBox(),
              buildIndicator(),
              buildButton(),
            ],
          ),
          // Reinstalled or new phone: bring the vault back from Drive.
          SizedBox(
            height: 82,
            child: _isLastPage
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
                    child: MyFormButton(
                      title: 'Restore from Google Drive',
                      onPressed: () =>
                          AutoRouter.of(context).push(const RestoreRoute()),
                    ),
                  )
                : null,
          ),
        ],
      ),
      ),
    );
  }

  Widget buildButton() {
    return MySmallButton(
      icon: Icon(_isLastPage ? Icons.start_outlined : Icons.skip_next_outlined),
      onTap: () {
        if (_isLastPage) {
          if (_finishing) return;
          _finishing = true;
          context.read<OnboardBloc>().add(const OnboardEvent.setOnboard());
        } else {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
    );
  }

  Widget buildIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pages.length,
        (index) => buildIndicatorDot(index),
      ),
    );
  }

  Widget buildIndicatorDot(int index) {
    final isSelected = index == currentPage;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 14,
      width: isSelected ? 32 : 14,
      decoration: BoxDecoration(
        color: isSelected ? MyColors.brand : context.colors.surfaceWhite,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: context.colors.ink, width: 2),
      ),
    );
  }
}
