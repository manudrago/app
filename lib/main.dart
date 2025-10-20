import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'screens/splash_screen.dart';
import 'screens/webview_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lock orientation to portrait (optional)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize OneSignal
  initializeOneSignal();
  
  runApp(MegastarNutritionApp());
}

void initializeOneSignal() {
  // Replace with your OneSignal App ID
  OneSignal.initialize("32737505-a888-45ec-9849-6fb8c51ba248");
  
  // Request notification permissions
  OneSignal.Notifications.requestPermission(true);
  
  // Handle notification opened
  OneSignal.Notifications.addClickListener((event) {
    print('Notification clicked: ${event.notification.jsonRepresentation()}');
  });
  
  // Handle notification received while app is in foreground
  OneSignal.Notifications.addForegroundWillDisplayListener((event) {
    print('Notification received: ${event.notification.jsonRepresentation()}');
  });
}

class MegastarNutritionApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Megastar Nutrition',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(),
      routes: {
        '/webview': (context) => WebViewScreen(),
      },
    );
  }
}