import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_booking/main.dart';

void main() {
  testWidgets('SportBooking prikazuje glavnu navigaciju',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SportBookingApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Početna'), findsWidgets);
    expect(find.text('Tereni'), findsWidgets);
    expect(find.text('Rezervacije'), findsWidgets);
  });
}
