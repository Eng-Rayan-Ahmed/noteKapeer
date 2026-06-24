import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final bool showAppBar;

  const GradientBackground({
    Key? key,
    required this.child,
    this.colors,
    this.showAppBar = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors ?? [
            Colors.deepPurple,
            Colors.purple.shade300,
          ],
        ),
      ),
      child: showAppBar
          ? Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Colors.white,
              ),
              body: child,
            )
          : Scaffold(
              backgroundColor: Colors.transparent,
              body: child,
            ),
    );
  }
}