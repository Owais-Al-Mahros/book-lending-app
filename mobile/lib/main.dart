<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/home/ui/login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final client = ApiClient();
  final authRepository = AuthRepository(client);

  runApp(MyApp(authRepository: authRepository));
=======
//import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
//import 'package:device_preview/device_preview.dart';
import 'package:mobile/features/pages/splash_screen.dart';

//import 'core/api_config.dart';

void main() {
//DevicePreview.enable();
  runApp(const MyApp());
>>>>>>> a5c9aefb4ff9d4366ad05c890bbdf2b3fc073ca8
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;

  const MyApp({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    // الـ Bloc فوق MaterialApp ليكون متاح لكل الشاشات
    return BlocProvider(
      create: (_) => AuthBloc(authRepository),
      child: MaterialApp(
        title: 'Book Lending',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const LoginPage(),
      ),
    );
  }
}
=======
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen());
  }
}

// class PingScreen extends StatefulWidget {
//   const PingScreen({super.key});

//   @override
//   State<PingScreen> createState() => _PingScreenState();
// }

// class _PingScreenState extends State<PingScreen> {
//   String result = 'اضغط الزر لاختبار الاتصال';

//   Future<void> testConnection() async {
//     try {
//       final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
//       final res = await dio.get('/ping');
//       setState(() => result = '✅ ${res.data}');
//     } catch (e) {
//       setState(() => result = '❌ $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Connection Test')),
//       body: Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(result, textAlign: TextAlign.center),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: testConnection,
//               child: const Text('Test API'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
>>>>>>> a5c9aefb4ff9d4366ad05c890bbdf2b3fc073ca8
