import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'cosmic_background.dart';

class CosmicScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showLogo;
  final bool showBack;
  final bool animatedBackground;

  const CosmicScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.showLogo = true,
    this.showBack = true,
    this.animatedBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final canPop = Navigator.of(context).canPop();

    return CosmicBackground(
      enabled: animatedBackground,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(66),
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cs.surface.withValues(alpha: 0.50),
                      cs.surface.withValues(alpha: 0.22),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(color: cs.outline.withValues(alpha: 0.25)),
                  ),
                ),
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  centerTitle: false,
                  leading: (showBack && canPop)
                      ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  )
                      : null,
                  titleSpacing: (showBack && canPop) ? 0 : 16,
                  title: Row(
                    children: [
                      if (showLogo)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SvgPicture.asset(
                            'assets/logo/claritycheck_logo.svg',
                            height: 26,
                            width: 26,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          title.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  actions: actions,
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(child: body),
      ),
    );
  }
}
