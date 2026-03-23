import 'package:flutter/material.dart';
import 'package:metosense/main.dart';
import 'package:metosense/medical_floating_background.dart';
import 'package:metosense/progress_indicators/indicator.dart';
import 'package:metosense/screens/register_screen/register_provider.dart';
import 'package:metosense/screens/register_screen/register_slide.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    final w = MediaQuery.of(context).size.width;
    final headerHPad = (w * 0.04).clamp(12.0, 24.0);
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.primary.withAlpha(20), c.surface],
              ),
            ),
          ),
          const MedicalFloatingBackground(child: SizedBox.shrink()),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: headerHPad),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          t.brightness == Brightness.dark
                              ? Icons.light_mode
                              : Icons.dark_mode,
                        ),
                        onPressed: () {
                          final newTheme = t.brightness == Brightness.dark
                              ? ThemeMode.light
                              : ThemeMode.dark;
                          MyApp.of(context).setThemeMode(newTheme);
                        },
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/register'),
                        child: Text('Register'),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: RegisterSlide(
                    title: "Login",
                    formFields: const ['DeviceID', 'Password'],
                    button: "Login",
                    onTap: () async {
                      final navigator = Navigator.of(context);
                      final login = context.read<RegisterProvider>(); 
                      await login.login();

                      if (!mounted) return;
                      if (login.registrationStored == true) {
                        navigator.pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => Indicator(path: '/dashboard'),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
