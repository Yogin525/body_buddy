// lib/app/screens/bmi_result_screen.dart
import 'package:body_buddy/app/utils/const_colors.dart';
import 'package:body_buddy/app/utils/custom_textstyle.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class BmiResultScreen extends StatelessWidget {
  final double bmi;
  final List<double> history; // previous bmi values including current
  final double weightKg;
  final double heightMeters;

  const BmiResultScreen({
    Key? key,
    required this.bmi,
    required this.history,
    required this.weightKg,
    required this.heightMeters,
  }) : super(key: key);

  String _category(double b) {
    if (b < 18.5) return 'Underweight';
    if (b < 25) return 'Normal';
    if (b < 30) return 'Overweight';
    return 'Obese';
  }

  Color _categoryColor(double b) {
    if (b < 18.5) return Colors.orange;
    if (b < 25) return Colors.green;
    if (b < 30) return Colors.deepOrange;
    return Colors.red;
  }

  // basic ideal weight range for the given height (BMI 18.5 - 24.9)
  String _idealWeightRange(double heightM) {
    final low = 18.5 * heightM * heightM;
    final high = 24.9 * heightM * heightM;
    return '${low.toStringAsFixed(1)}kg - ${high.toStringAsFixed(1)}kg';
  }

  @override
  Widget build(BuildContext context) {
    final category = _category(bmi);
    final catColor = _categoryColor(bmi);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ConstColors.primaryColor,
        title: const Text('BMI Result'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: ConstColors.primaryColor,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your BMI', style: CustomTextstyle().bold18().copyWith(color: Colors.white)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(bmi.toStringAsFixed(1), style: CustomTextstyle().bold18().copyWith(color: Colors.white, fontSize: 48)),
                    const SizedBox(width: 12),
                    Chip(
                      backgroundColor: catColor,
                      label: Text(category, style: const TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Ideal weight range: ${_idealWeightRange(heightMeters)}', style: CustomTextstyle().bold18().copyWith(color: Colors.white70)),
              ],
            ),
          ),

          // Graph + details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('BMI Trend', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Expanded(
                        child: history.isNotEmpty
                            ? CustomPaint(
                                painter: _SparklinePainter(history),
                                size: Size(double.infinity, double.infinity),
                              )
                            : Center(child: Text('No history available')),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _smallInfo('Weight', '${weightKg.toStringAsFixed(1)} kg'),
                          _smallInfo('Height', '${(heightMeters * 100).toStringAsFixed(0)} cm'),
                          _smallInfo('Category', category),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallInfo(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: CustomTextstyle().bold18().copyWith(fontSize: 12)),
        const SizedBox(height: 6),
        Text(value, style: CustomTextstyle().bold18().copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Simple painter to draw a sparkline-like graph from a list of doubles
class _SparklinePainter extends CustomPainter {
  final List<double> data;
  _SparklinePainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paintLine = Paint()
      ..color = ConstColors.primaryColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintFill = Paint()
      ..color = ConstColors.primaryColor.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    final padding = 12.0;
    final usableW = size.width - padding * 2;
    final usableH = size.height - padding * 2;

    final minVal = data.reduce(min);
    final maxVal = data.reduce(max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final dx = padding + (usableW / (data.length - 1)) * i;
      final normalized = (data[i] - minVal) / range;
      final dy = padding + (1 - normalized) * usableH;
      if (i == 0) path.moveTo(dx, dy);
      else path.lineTo(dx, dy);
    }

    // draw fill
    final fillPath = Path.from(path);
    fillPath.lineTo(padding + usableW, padding + usableH);
    fillPath.lineTo(padding, padding + usableH);
    fillPath.close();
    canvas.drawPath(fillPath, paintFill);

    // draw line
    canvas.drawPath(path, paintLine);

    // draw circles
    final dotPaint = Paint()..color = ConstColors.primaryColor;
    for (var i = 0; i < data.length; i++) {
      final dx = padding + (usableW / (data.length - 1)) * i;
      final normalized = (data[i] - minVal) / range;
      final dy = padding + (1 - normalized) * usableH;
      canvas.drawCircle(Offset(dx, dy), i == data.length - 1 ? 5 : 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => oldDelegate.data != data;
}
