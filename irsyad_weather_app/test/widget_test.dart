import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/main.dart';

void main() {
  testWidgets('WeatherApp renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const WeatherApp());
    // App should render the main scaffold
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}