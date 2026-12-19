import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/application/onboardBloc/onboard_bloc.dart';

import 'fakes.dart';

void main() {
  test('setOnboard persists completion and emits onboardShowed', () async {
    final keys = FakeKeysRepository();
    final bloc = OnboardBloc(keys);
    addTearDown(bloc.close);

    bloc.add(const OnboardEvent.setOnboard());
    await Future<void>.delayed(Duration.zero);

    expect(keys.onboardCompleted, isTrue);
    expect(bloc.state, const OnboardState.onboardShowed());
  });
}
