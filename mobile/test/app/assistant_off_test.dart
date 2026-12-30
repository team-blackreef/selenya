// The store version leaves the assistant out. Nothing may lead to it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:selenya/app/providers.dart';
import 'package:selenya/app/router.dart';
import 'package:selenya/domain/setting_keys.dart';
import 'package:selenya/services/secure_vault.dart';
import 'package:selenya/ui/design/rows.dart';
import 'package:selenya/ui/screens/assistant.dart';
import 'package:selenya/ui/screens/learn.dart';
import 'package:selenya/ui/screens/update_notice.dart';

import '../support/app.dart';

/// An adult with a saved key, for whom the assistant would be on.
Future<void> _start(
  TestApp app, {
  Map<String, String> settings = const {},
}) async {
  app
    ..assistant = false
    ..vault.secrets[SecureSecretKeys.anthropicApiKey] = 'sk-secret-value';
  await app.seed(settings: {...onboarded, ...settings});
  await app.start();
}

final _named = find.textContaining(
  RegExp('assistant|Selenya AI|ask a question', caseSensitive: false),
);

void main() {
  test('a build without the switch has no assistant', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(assistantOnProvider), false);
  });

  for (final goal in ['cycle', 'ttc', 'pregnancy', 'peri']) {
    testApp('Summary offers only the articles, goal $goal', (app) async {
      await _start(app, settings: {SK.goal: goal});
      expect(_named, findsNothing);
      await app.tap(find.text('All articles'));
      expect(find.byType(LearnScreen), findsOneWidget);
    });
  }

  testApp('Learn does not offer it, also when nothing is found', (app) async {
    await _start(app);
    await app.open(Routes.insights);
    expect(_named, findsNothing);
    await app.tester.enterText(find.byType(TextField), 'zzzz');
    await app.settle();
    expect(find.text('Nothing found'), findsOneWidget);
    expect(_named, findsNothing);
  });

  testApp('You does not offer it', (app) async {
    await _start(app);
    await app.open(Routes.you);
    await app.tester.scrollUntilVisible(find.text('Learn'), 200);
    await app.tester.scrollUntilVisible(find.text('Help and about'), 200);
    expect(_named, findsNothing);
  });

  testApp('its address leads to Summary', (app) async {
    await _start(app);
    app.container.read(routerProvider).go(Routes.assistant);
    await app.settle();
    expect(find.byType(AssistantScreen), findsNothing);
    expect(find.text('All articles'), findsOneWidget);
  });

  testApp('Privacy says that nothing is sent and that the key stays', (
    app,
  ) async {
    await _start(app);
    await app.open(Routes.privacy);
    await app.tester.scrollUntilVisible(find.text('Assistant'), 200);
    final row = app.tester
        .widgetList<PetalRow>(find.byType(PetalRow))
        .singleWhere((row) => row.title == 'Assistant');
    expect(row.filled, false);
    expect(row.state, 'Off');
    expect(
      row.text,
      'Not available in this version, so no questions are sent. '
      'A key you saved stays on this phone, unused.',
    );
  });

  testApp('the notice after the update says that it is gone', (app) async {
    await _start(app);
    for (final assistant in [false, true]) {
      showUpdateNotice(
        app.tester.element(find.text('All articles')),
        assistant: assistant,
        shared: false,
        subscriptionToken: false,
      ).ignore();
      await app.settle();
      expect(
        find.text('No AI assistant', skipOffstage: false),
        assistant ? findsNothing : findsOneWidget,
      );
      await app.tap(find.text('Got it'));
    }
  });
}
