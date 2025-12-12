import 'package:flutter_test/flutter_test.dart';
import 'package:tetris/main.dart';

void main() {
  testWidgets('Tetris app starts successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TetrisApp());

    // Verify the game board renders
    expect(find.text('START GAME'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
  });
}
