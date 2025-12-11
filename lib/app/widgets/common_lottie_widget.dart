import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class CommonLottie extends StatelessWidget {
  final String assetPath;
  final double? height;
  final double? width;
  final bool repeat;
  final bool animate;
  final BoxFit fit;

  const CommonLottie({
    super.key,
    required this.assetPath,
    this.height,
    this.width,
    this.repeat = true,
    this.animate = true,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: Lottie.asset(
        assetPath,
        repeat: repeat,
        animate: animate,
        fit: fit,
      ),
    );
  }
}
