import 'package:flutter/material.dart';

class WelcomeSlide extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;
  final String button;
  final VoidCallback onTap;

  const WelcomeSlide({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.button,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final media = MediaQuery.of(context);
    final size = media.size;
    final w = size.width;
    final h = size.height;
    final unit = (w < h ? w : h);

    final hPad = (w * 0.06).clamp(16.0, 40.0);
    final iconSize = (unit * 0.16).clamp(44.0, 84.0);
    final gapSm = (h * 0.015).clamp(10.0, 18.0);
    final gapMd = (h * 0.028).clamp(16.0, 28.0);
    final gapLg = (h * 0.04).clamp(20.0, 36.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/icons/app_icon.png', width: iconSize),

          SizedBox(height: gapMd),

          Expanded(
            child: Image.asset(image, fit: BoxFit.contain),
          ),

          SizedBox(height: gapMd),

          Text(title, style: t.textTheme.displaySmall, textAlign: TextAlign.center),

          SizedBox(height: gapSm),

          Text(subtitle, style: t.textTheme.bodyMedium, textAlign: TextAlign.center),

          SizedBox(height: gapLg),

          FilledButton(onPressed: onTap, child: Text(button)),

          SizedBox(height: gapMd),
        ],
      ),
    );
  }
}
