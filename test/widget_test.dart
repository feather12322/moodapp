import 'package:flutter_test/flutter_test.dart';
import 'package:mood_app/main.dart';

void main() {
  testWidgets('shows all mood choices', (tester) async {
    await tester.pumpWidget(const MoodApp());

    expect(find.text('今天的心情是什么颜色？'), findsOneWidget);
    expect(find.text('开心'), findsOneWidget);
    expect(find.text('难过'), findsOneWidget);
    expect(find.text('烦躁'), findsOneWidget);
    expect(find.text('愤怒'), findsOneWidget);
    expect(find.text('平静'), findsOneWidget);
    expect(find.text('疲倦'), findsOneWidget);
  });

  testWidgets('selecting happy mood shows message', (tester) async {
    await tester.pumpWidget(const MoodApp());

    await tester.tap(find.text('开心'));
    await tester.pump();

    expect(find.text('今日快乐满满、要保持好心情~'), findsOneWidget);
  });
}
