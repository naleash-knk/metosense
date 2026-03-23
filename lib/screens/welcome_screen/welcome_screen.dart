import 'package:flutter/material.dart';
import 'package:metosense/main.dart';
import 'package:metosense/medical_floating_background.dart';
import 'welcome_slide.dart';


class WelcomeSliderScreen extends StatefulWidget {
  const WelcomeSliderScreen({super.key});

  @override
  State<WelcomeSliderScreen> createState() => _WelcomeSliderScreenState();
}

class _WelcomeSliderScreenState extends State<WelcomeSliderScreen> {
  final PageController controller = PageController();
  int index = 0;

  void next() {
    if (index == 0) {
      controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      controller.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    final media = MediaQuery.of(context);
    final size = media.size;
    final w = size.width;
    final h = size.height;
    final unit = (w < h ? w : h);
    final headerHPad = (w * 0.04).clamp(12.0, 24.0);
    final bottomPad = (h * 0.03).clamp(14.0, 28.0);
    final dotHMargin = (w * 0.012).clamp(3.0, 8.0);
    final dotHeight = (unit * 0.012).clamp(5.0, 8.0);
    final dotWidthInactive = (unit * 0.012).clamp(5.0, 8.0);
    final dotWidthActive = (unit * 0.04).clamp(14.0, 24.0);
    final dotRadius = (dotHeight * 0.9).clamp(4.0, 10.0);

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.primary.withValues(alpha:0.08), c.surface],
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
                        onPressed: next,
                        child: Text(index == 0 ? 'Login' : 'Register'),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: PageView(
                    controller: controller,
                    onPageChanged: (i) => setState(() => index = i),
                    children: [
                      WelcomeSlide(
                        title: 'Medical Insights',
                        subtitle:
                            'Smart healthcare analytics.',
                        image: 'assets/illustrations/register.png',
                        button: 'Create Account',
                        onTap: () =>
                            Navigator.pushNamed(context, '/register'),
                      ),
                      WelcomeSlide(
                        title: 'Welcome Back',
                        subtitle:
                            'Login and manage your medical intelligence platform.',
                        image: 'assets/illustrations/login.png',
                        button: 'Login',
                        onTap: () =>
                            Navigator.pushNamed(context, '/login'),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(bottom: bottomPad),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      2,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.symmetric(horizontal: dotHMargin),
                        width: index == i ? dotWidthActive : dotWidthInactive,
                        height: dotHeight,
                        decoration: BoxDecoration(
                          color: index == i
                              ? c.primary
                              : c.primary.withValues(alpha:0.3),
                          borderRadius: BorderRadius.circular(dotRadius),
                        ),
                      ),
                    ),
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
