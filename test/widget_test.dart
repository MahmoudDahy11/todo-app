import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:todo_app/di/injection_container.dart' as di;
import 'package:todo_app/main.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('todo_test_');
    await di.init(hivePath: tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await GetIt.instance.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();

    expect(find.text('My Tasks'), findsOneWidget);
  });
}
