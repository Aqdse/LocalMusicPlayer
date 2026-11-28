import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/app/lmp_app.dart';

void main() {
  testWidgets('LMP application starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const LmpApp());

    expect(find.text('Local Music Player'), findsOneWidget);
    expect(find.text('Открыть аудиофайл'), findsOneWidget);
    expect(find.text('Выбранный файл'), findsNothing);
  });
}
