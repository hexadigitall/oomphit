import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oomph_it/app/theme.dart';
import 'package:oomph_it/ui/widgets.dart';

void main() {
  testWidgets('brand components render with the Oomph theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildOomphTheme(brightness: Brightness.light),
        home: const Scaffold(
          body: Column(
            children: [
              OomphLogo(),
              Pill(label: 'Ready to train'),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(OomphLogo), findsOneWidget);
    expect(find.text('Ready to train'), findsOneWidget);
  });
}
