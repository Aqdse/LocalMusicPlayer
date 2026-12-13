import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/app/app_dependencies.dart';
import 'package:local_music_player/app/lmp_app.dart';
import 'package:local_music_player/core/database/database.dart';

void main() {
  testWidgets('LMP application starts and main navigation works', (
    WidgetTester tester,
  ) async {
    final dependencies = AppDependencies(
      database: AppDatabase(NativeDatabase.memory()),
    );

    await tester.pumpWidget(LmpApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    // Check the visible destinations rather than relying on a concrete
    // NavigationRail implementation from the UI package.
    expect(find.text('Sources'), findsNWidgets(2));
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Player'), findsOneWidget);

    await tester.tap(find.text('Library').first);
    await tester.pumpAndSettle();

    expect(find.text('В Library пока нет треков.'), findsOneWidget);

    await tester.tap(find.text('Player'));
    await tester.pump();

    expect(find.text('Открыть аудиофайл'), findsOneWidget);
    expect(find.text('Выбранный файл'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
