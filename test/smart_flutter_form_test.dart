import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_flutter_form/smart_flutter_form.dart';

void main() {
  testWidgets('SmartForm renders correctly with multiple fields', (WidgetTester tester) async {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartForm(
            fields: [
              SmartField.email(controller: emailCtrl),
              SmartField.password(controller: passCtrl),
            ],
            buttonText: 'Submit Now',
            onSubmit: () async => true,
          ),
        ),
      ),
    );

    // Verify that the button text is present.
    expect(find.text('Submit Now'), findsOneWidget);

    // Verify the TextFields are rendered (we expect 2 of them)
    expect(find.byType(TextFormField), findsNWidgets(2));
    
    // Verify the ElevatedButton is rendered
    expect(find.byType(ElevatedButton), findsOneWidget);

    // Test entering text
    await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
    expect(emailCtrl.text, 'test@example.com');
  });
}
