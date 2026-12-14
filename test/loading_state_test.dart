import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Displays CircularProgressIndicator when state is loading', (WidgetTester tester) async {
    // 1. App/Screen ko loading state mock karke pump karein
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(), // Yahan apna main weather loading widget lagayein
          ),
        ),
      ),
    );

    // 2. Verify karein ke loader Screen par mojood hai
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}