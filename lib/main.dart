import 'package:flutter/material.dart';
import 'package:sport_booking/core/navigation.dart';
import 'package:sport_booking/core/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SportBookingApp());
}

class SportBookingApp extends StatelessWidget {
  const SportBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SportBooking',
      debugShowCheckedModeBanner: false,
      theme: SportBookingTheme.light,
      darkTheme: SportBookingTheme.dark,
      themeMode: ThemeMode.system,
      home: const MainNavigation(),
    );
  }
}
