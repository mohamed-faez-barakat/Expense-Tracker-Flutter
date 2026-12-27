import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/main.dart';
import 'package:project/Login.dart';
import 'package:project/Signup.dart';
Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('test-screenshots');
    await dir.create(recursive: true);
    await File('${dir.path}/$name').writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}
void main() {
  testWidgets('real welcome and login screens render and navigate', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const MyApp()));
    await tester.pumpAndSettle();
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    await capture(tester, key, 'expense-welcome.png');
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(Login), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    await capture(tester, key, 'expense-login.png');
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.byType(Signup), findsOneWidget);
    await capture(tester, key, 'expense-signup.png');
    expect(tester.takeException(), isNull);
  });
}
