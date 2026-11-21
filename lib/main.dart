import 'package:flutter/material.dart';
import 'src/core/app/app.dart';
import 'src/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await configureDependencies();
    runApp(const UPigApp());
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'U-PIG could not start. Check the .env server configuration and device storage, then restart.',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
