// lib/app/screens/home_screen.dart
import 'package:body_buddy/app/utils/const_colors.dart';
import 'package:body_buddy/app/utils/const_string.dart';
import 'package:body_buddy/app/utils/custom_textstyle.dart';
import 'package:body_buddy/app/widgets/common_lottie_widget.dart';
import 'package:flutter/material.dart';
import 'bmi_result_screen.dart';

enum Gender { male, female, none }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

  Gender selectedGender = Gender.none;
  String weightUnit = 'Kg';
  String heightUnit = 'Cm';

  // in-memory BMI history (oldest -> newest)
  final List<double> _bmiHistory = [];

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _onGenderSelected(Gender g) {
    setState(() => selectedGender = g);
  }

  void _onCalculatePressed() {
    final ageText = _ageController.text.trim();
    final weightText = _weightController.text.trim();
    final heightText = _heightController.text.trim();

    if (selectedGender == Gender.none || ageText.isEmpty || weightText.isEmpty || heightText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields and select gender')));
      return;
    }

    final weightVal = double.tryParse(weightText.replaceAll(',', '.'));
    final heightVal = double.tryParse(heightText.replaceAll(',', '.'));

    if (weightVal == null || heightVal == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid numbers for weight and height')));
      return;
    }

    // convert to kg and meters
    final weightKg = weightUnit == 'Kg' ? weightVal : _lbsToKg(weightVal);
    final heightMeters = heightUnit == 'Cm' ? heightVal / 100.0 : _ftToMeter(heightVal);

    if (heightMeters <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Height must be greater than zero')));
      return;
    }

    final bmi = weightKg / (heightMeters * heightMeters);

    // store in memory history
    setState(() {
      _bmiHistory.add(double.parse(bmi.toStringAsFixed(2)));
      if (_bmiHistory.length > 20) _bmiHistory.removeAt(0);
    });

    // navigate to results with history
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BmiResultScreen(
          bmi: double.parse(bmi.toStringAsFixed(2)),
          history: List<double>.from(_bmiHistory),
          weightKg: weightKg,
          heightMeters: heightMeters,
        ),
      ),
    );
  }

  double _lbsToKg(double lbs) => lbs * 0.45359237;
  double _ftToMeter(double ft) => ft * 0.3048;

  @override
  Widget build(BuildContext context) {
    const radius = 14.0;
    return Scaffold(
      backgroundColor: ConstColors.primaryColor,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Greeting
            Padding(
              padding: const EdgeInsets.only(top: 28.0, left: 20, right: 20),
              child: Text(
                ConstString.hello,
                style: CustomTextstyle().bold24().copyWith(color: Colors.white),
              ),
            ),

            // Bottom sheet-like card
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.78,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(radius),
                    topRight: Radius.circular(radius),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Handle
                        Center(
                          child: Container(
                            width: 72,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                    
                        // Title
                        Text(
                          "Tell me about yourself",
                          style: CustomTextstyle().bold18().copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                    
                        // Gender selector
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _GenderCard(
                              label: 'Man',
                              lottieAssetPath: ConstString.genderMan2Lottie,
                              isSelected: selectedGender == Gender.male,
                              onTap: () => _onGenderSelected(Gender.male),
                              cardColor: Colors.blue.shade50,
                            ),
                            _GenderCard(
                              label: 'Woman',
                              lottieAssetPath: ConstString.genderWomanLottie,
                              isSelected: selectedGender == Gender.female,
                              onTap: () => _onGenderSelected(Gender.female),
                              cardColor: Colors.pink.shade50,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                    
                        // Age
                        Text(
                          "Your Age",
                          style: CustomTextstyle().bold18().copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        NumberInput(
                          controller: _ageController,
                          hintText: 'Enter age',
                          suffix: Text('yrs', style: TextStyle(color: Colors.grey[700])),
                        ),
                    
                        const SizedBox(height: 16),
                    
                        // Weight row
                        LabeledInputRow(
                          label: 'Weight',
                          controller: _weightController,
                          unit: weightUnit,
                          unitOptions: const ['Kg', 'Lbs'],
                          onUnitChanged: (v) => setState(() => weightUnit = v),
                          hintText: 'Your weight',
                        ),
                    
                        const SizedBox(height: 12),
                    
                        // Height row
                        LabeledInputRow(
                          label: 'Height',
                          controller: _heightController,
                          unit: heightUnit,
                          unitOptions: const ['Cm', 'Ft'],
                          onUnitChanged: (v) => setState(() => heightUnit = v),
                          hintText: 'Your height',
                        ),
                    
                        const SizedBox(height: 22),
                    
                        // CTA Row
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ConstColors.primaryColor,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _onCalculatePressed,
                                child: Text('Calculate BMI', style: CustomTextstyle().buttonText()),
                              ),
                            ),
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
      ),
    );
  }
}

/// Gender card that uses the controller-backed CommonLottie and plays only when selected.
class _GenderCard extends StatelessWidget {
  final String lottieAssetPath;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color cardColor;

  const _GenderCard({
    required this.lottieAssetPath,
    required this.label,
    required this.onTap,
    required this.isSelected,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected ? ConstColors.primaryColor : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        width: MediaQuery.of(context).size.width * 0.40,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: ConstColors.primaryColor.withOpacity(0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  )
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lottie animation (only plays when isSelected)
            SizedBox(
              height: 110,
              child: CommonLottie(
                assetPath: lottieAssetPath,
                height: 110,
                width: 110,
                repeat: true,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: CustomTextstyle().bold18().copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

/// A labelled row where label is left and input + unit dropdown is on the right.
class LabeledInputRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String unit;
  final List<String> unitOptions;
  final ValueChanged<String> onUnitChanged;
  final String? hintText;

  const LabeledInputRow({
    required this.label,
    required this.controller,
    required this.unit,
    required this.unitOptions,
    required this.onUnitChanged,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    // left label + right composed input
    return Row(
      children: [
        // Label (fixed width)
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: CustomTextstyle().bold18().copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),

        // Input + unit
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: ConstColors.lightBg ,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                // Input
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: hintText,
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    style: CustomTextstyle().bold18(),
                  ),
                ),

                // Vertical divider
                Container(
                  width: 1,
                  height: 28,
                  color: Colors.grey.shade300,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),

                // Unit dropdown
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: unit,
                    items: unitOptions
                        .map(
                          (u) => DropdownMenuItem(
                            value: u,
                            child: Text(u, style: CustomTextstyle().bold18().copyWith(fontWeight: FontWeight.w600)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) onUnitChanged(val);
                    },
                    icon: const Icon(Icons.keyboard_arrow_down),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Simple numeric input for Age with optional suffix (yrs)
class NumberInput extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final Widget? suffix;

  const NumberInput({required this.controller, this.hintText, this.suffix});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ConstColors.lightBg ,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: false),
              decoration: InputDecoration(
                hintText: hintText ?? 'Enter value',
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              style: CustomTextstyle().bold18(),
            ),
          ),
          if (suffix != null) suffix!,
        ],
      ),
    );
  }
}
