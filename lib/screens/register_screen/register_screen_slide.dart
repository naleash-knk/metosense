import 'package:flutter/material.dart';
import 'package:metosense/main.dart';
import 'package:metosense/medical_floating_background.dart';
import 'package:metosense/progress_indicators/indicator.dart';
import 'package:metosense/screens/register_screen/register_provider.dart';
import 'package:metosense/screens/register_screen/register_slide.dart';
import 'package:provider/provider.dart';

class RegisterScreenSlide extends StatefulWidget {
  const RegisterScreenSlide({super.key});

  @override
  State<RegisterScreenSlide> createState() => _RegisterScreenSlideState();
}

class _RegisterScreenSlideState extends State<RegisterScreenSlide> {
  final PageController controller = PageController();
  int index = 0;

  void next() {
    controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    final register = context.watch<RegisterProvider>();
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
                colors: [c.primary.withValues(alpha: 0.08), c.surface],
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
                        onPressed: () => Navigator.pushNamed(context, '/login'),
                        child: Text('Login'),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: PageView(
                    controller: controller,
                    onPageChanged: (value) {
                      setState(() {
                        index = value;
                      });
                    },
                    children: [
                      RegisterSlide(
                        title: "Personal Info",
                        formFields: const ['Gender', 'Age', 'Weight', 'Height'],
                        button: "Next",
                        onTap: next,
                      ),
                      RegisterSlide(
                        title: "Create Account",
                        formFields: const [
                          "Name",
                          "DeviceID",
                          "Email",
                          "Password",
                          "Confirm Password",
                        ],
                        button: "Register",
                        onTap: () async {
                          final navigator = Navigator.of(context);
                          await register.register();
                          if (register.registrationStored == true) {
                            navigator.pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => Indicator(path: '/dashboard'),
                              ),
                            );
                          }
                        },
                      ),
                    ],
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
