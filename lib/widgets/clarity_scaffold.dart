import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'animated_aurora_background.dart';

class ClarityScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  final bool showLogo;
  final double titleFontSize;
  final double logoSize;

  const ClarityScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.bottom,
    this.showLogo = true,
    this.titleFontSize = 22,
    this.logoSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedAuroraBackground(
      enabled: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight((bottom?.preferredSize.height ?? 0) + 64),
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: AppBar(
                toolbarHeight: 64,
                backgroundColor: cs.surface.withValues(alpha: 0.08),
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                titleSpacing: 14,
                title: Row(
                  children: [
                    if (showLogo) ...[
                      SvgPicture.asset(
                        'assets/logo/claritycheck_logo.svg',
                        width: logoSize,
                        height: logoSize,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      title.toUpperCase(),
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0, // premium spacing between letters
                      ),
                    ),
                  ],
                ),
                actions: actions,
                bottom: bottom,
              ),
            ),
          ),
        ),
        body: SafeArea(child: body),
      ),
    );
  }
}
