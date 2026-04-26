// ANDROID: aktif | WEB: comment
import 'dart:io'; // kalo di web comment ya maniezzzzz

// WEB helper (UNTUK WEB: uncomment baris import ini)
// import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

import 'package:flutter/material.dart';
import 'package:media_store_plus/media_store_plus.dart';

import 'pages/welcome_page.dart'; // sesuaikan

// Helper aman untuk web (UNTUK WEB: uncomment blok ini)
// bool get _isAndroid {
//   if (kIsWeb) return false;
//   return defaultTargetPlatform == TargetPlatform.android;
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // // ✅ ANDROID MODE (firda cantik)
  // // WEB: comment blok ini karena ini hanya untuk web saja
  if (Platform.isAndroid) {
    await MediaStore.ensureInitialized();
    MediaStore.appFolder = "AppFirda"; // nama folder untuk MediaStore (boleh ganti)
  }

  // ✅ WEB MODE (kalau nanti testing web) FIRDA CANTIK
  // ANDROID: boleh tetap comment (karena sudah pakai Platform.isAndroid)
  // WEB: uncomment blok ini + helper _isAndroid + import foundation
  // if (_isAndroid) {
  //   await MediaStore.ensureInitialized();
  //   MediaStore.appFolder = "AppFirda"; // nama folder untuk MediaStore (boleh ganti)
  // }
  // =====================================================

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App Firda',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const WelcomePage(), // sesuaikan
    );
  }
}