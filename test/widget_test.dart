import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

import "package:kahoot_mvp/screens/home_screen.dart";

void main() {
  testWidgets("HomeScreen: boshlovchi va o‘yinchi tugmalari ko‘rinadi", (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text("Kahoot MVP"), findsOneWidget);
    expect(find.text("Men boshlovchiman"), findsOneWidget);
    expect(find.textContaining("yinchiman"), findsOneWidget);
  });
}
