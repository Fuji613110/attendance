import 'package:face_camera/face_camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'splash_screen.dart';
import 'ui/login_screen.dart';
import 'ui/navigation_screen.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting("id_ID", null);

  var status = await Permission.camera.request();
  if (!status.isGranted) {
    print("Camera permission denied!");
    return;
  }
  await FaceCamera.initialize();
  print("FaceCamera initialized successfully");
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Attendance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/navigation': (context) =>  NavigationScreen(),
      },
    );
  }
}
