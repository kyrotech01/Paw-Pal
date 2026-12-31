import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paw_and_pal/design_widgets.dart';

Future<void> _capture(WidgetTester tester, String name) async {
  final directory = Platform.environment['PAW_PREVIEW_DIR'];
  if (directory == null) return;
  final context = tester.element(find.byType(Scaffold));
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage('assets/branding/paw_pal_mark.png'),
      context,
    );
    await precacheImage(
      const AssetImage('assets/stitch/onboarding_1.jpg'),
      context,
    );
  });
  await tester.pump();
  await tester.runAsync(() async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('preview')),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await File('$directory/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
  image.dispose();
  });
}

void main() {
  setUpAll(() async {
    for (final font in [
      ('RedHatText', 'assets/branding/RedHatText.ttf'),
      ('InstrumentSans', 'assets/branding/InstrumentSans.ttf'),
    ]) {
      final loader = FontLoader(font.$1)..addFont(rootBundle.load(font.$2));
      await loader.load();
    }
  });

  testWidgets('Splash continues to all three onboarding slides', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var stage = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => RepaintBoundary(
          key: const ValueKey('preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'InstrumentSans'),
            home: stage == 0
                ? PawSplash(
                    returning: false,
                    onContinue: () => setState(() => stage = 1),
                  )
                : PawOnboarding(onComplete: () => setState(() => stage = 2)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
    await _capture(tester, 'splash');
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Find your companion'), findsOneWidget);
    await _capture(tester, 'onboarding');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Verified health first'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Chat, shop & care'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(stage, 2);
  });
}
