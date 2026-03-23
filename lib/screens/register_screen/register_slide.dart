import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'register_provider.dart';

class RegisterSlide extends StatefulWidget {
  final String title;
  final List<String> formFields;
  final String button;
  final VoidCallback onTap;

  const RegisterSlide({
    super.key,
    required this.title,
    required this.formFields,
    required this.button,
    required this.onTap,
  });

  @override
  State<RegisterSlide> createState() => _RegisterSlideState();
}

class _RegisterSlideState extends State<RegisterSlide> {
  late Map<String, double> sliderValues;
  late Map<String, TextEditingController> textControllers;
  late Map<String, String?> validationErrors;
  late Map<String, bool> passwordVisibility;

  String _gender = 'Male';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final register = context.read<RegisterProvider>();
    if (_gender != register.gender) {
      _gender = register.gender;
    }
  }

  String? get title => widget.title;

  @override
  void initState() {
    super.initState();
    sliderValues = {'Age': 50, 'Height': 125, 'Weight': 90};
    textControllers = {
      'Name': TextEditingController(),
      'DeviceID': TextEditingController(),
      'Email': TextEditingController(),
      'Password': TextEditingController(),
      'Confirm Password': TextEditingController(),
    };
    validationErrors = {
      'Name': null,
      'DeviceID': null,
      'Email': null,
      'Password': null,
      'Confirm Password': null,
    };
    passwordVisibility = {
      'Password': false,
      'Confirm Password': false,
    };
  }

  @override
  void dispose() {
    for (var c in textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? validateField(String field, String value) {
    if (field == 'Name') {
      if (value.isEmpty) return 'Name is required';
      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
        return 'Name should only contain alphabets';
      }
    } else if (field == 'DeviceID') {
      if (value.isEmpty) return 'DeviceID is required';
      if (!RegExp(r'^\d{5}$').hasMatch(value)) {
        return 'DeviceID must be exactly 5 digits';
      }
    } else if (field == 'Email') {
      if (value.isEmpty) return 'Email is required';
      const emailPattern =
          r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$';
      if (!RegExp(emailPattern).hasMatch(value)) {
        return 'Enter a valid email address';
      }
    } else if (field == 'Password') {
      if (value.isEmpty) return 'Password is required';
      if (value.length < 8) return 'Password must be at least 8 characters';
    } else if (field == 'Confirm Password') {
      if (value != textControllers['Password']!.text) {
        return 'Passwords do not match';
      }
    }
    return null;
  }
  Widget _genderToggle(ThemeData t, RegisterProvider register) {
    final isMale = _gender == 'Male';

    Widget pill({
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? t.colorScheme.primary : t.colorScheme.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? t.colorScheme.primary : t.colorScheme.outlineVariant,
                width: 1,
              ),
              boxShadow: selected
                  ? [
                BoxShadow(
                  color: t.colorScheme.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                )
                  ]
                  : const [],
            ),
            child: Center(
              child: Text(
                label,
                style: t.textTheme.labelLarge?.copyWith(
                  color: selected ? t.colorScheme.onPrimary : t.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gender', style: t.textTheme.bodyMedium),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                pill(
                  label: 'Male',
                  selected: isMale,
                  onTap: () {
                    setState(() => _gender = 'Male');
                    register.setGender('Male');
                  },
                ),
                const SizedBox(width: 6),
                pill(
                  label: 'Female',
                  selected: !isMale,
                  onTap: () {
                    setState(() => _gender = 'Female');
                    register.setGender('Female'); 
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        
          Text(
            isMale ? 'Value: 1' : 'Value: 0',
            style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

 
  Widget _styledMetricSlider({
    required ThemeData t,
    required String field,
    required double value,
    required String unit,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    final primary = t.colorScheme.primary;
    final faint = primary.withValues(alpha: 0.20);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
    
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(field, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              Row(
                children: [
                  Text(unit, style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: t.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${value.toInt()}',
                      style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          Stack(
            alignment: Alignment.center,
            children: [
              // tick row
              SizedBox(
                height: 28,
                child: LayoutBuilder(
                  builder: (context, c) {
           
                    final ticks = 18;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(ticks, (i) {
                        final isCenter = i == (ticks ~/ 2);
                        return Container(
                          width: 2,
                          height: isCenter ? 22 : 14,
                          decoration: BoxDecoration(
                            color: isCenter ? primary : faint,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),

              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: primary,
                  inactiveTrackColor: faint,
                  thumbColor: primary,
                  overlayColor: primary.withValues(alpha: 0.10),
                  tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 0), 
                  valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
                  valueIndicatorColor: primary,
                  showValueIndicator: ShowValueIndicator.never,
                ),
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final register = context.watch<RegisterProvider>();
    final t = Theme.of(context);


    final numericalFields = ['Age', 'Height', 'Weight'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/icons/app_icon.png', width: 64),
          const SizedBox(height: 24),
          Text(title!, style: t.textTheme.displaySmall, textAlign: TextAlign.center),
          const SizedBox(height: 24),

          ...widget.formFields.map((field) {
     
            if (field == 'Gender') {
              return _genderToggle(t, register);
            }

            if (numericalFields.contains(field)) {
              final value = sliderValues[field]!;
              final unit = (field == 'Age')
                  ? 'yrs'
                  : (field == 'Height')
                  ? 'cm'
                  : 'kg';

              final min = field == 'Age' ? 1.0 : (field == 'Height' ? 50.0 : 1.0);
              final max = field == 'Age' ? 120.0 : (field == 'Height' ? 250.0 : 300.0);
              final divisions = field == 'Age' ? 119 : (field == 'Height' ? 200 : 299);

              return _styledMetricSlider(
                t: t,
                field: field,
                value: value,
                unit: unit,
                min: min,
                max: max,
                divisions: divisions,
                onChanged: (v) {
                  setState(() => sliderValues[field] = v);
                  if (field == 'Age') register.setAge(v.toInt());
                  if (field == 'Height') register.setHeight(v.toInt());
                  if (field == 'Weight') register.setWeight(v.toInt());
                },
              );
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                controller: textControllers[field],
                obscureText: (field == 'Password' || field == 'Confirm Password')
                    ? !passwordVisibility[field]!
                    : false,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: field,
                  errorText: validationErrors[field],
                  suffixIcon: (field == 'Password' || field == 'Confirm Password')
                      ? IconButton(
                    icon: Icon(
                      passwordVisibility[field]!
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        passwordVisibility[field] = !passwordVisibility[field]!;
                      });
                    },
                  )
                      : null,
                ),
                onChanged: (value) {
                  setState(() {
                    validationErrors[field] = validateField(field, value);
                  });

                  if (field == 'Name') register.setName(value);
                  if (field == 'DeviceID') register.setDeviceId(value);
                  if (field == 'Email') register.setEmail(value);
                  if (field == 'Password') register.setPassword(value);
                },
              ),
            );
          }),

          const SizedBox(height: 16),
          if (register.feedbackMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                register.feedbackMessage!,
                textAlign: TextAlign.center,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: register.registrationStored == true
                      ? t.colorScheme.primary
                      : t.colorScheme.error,
                ),
              ),
            ),
          Stack(
            alignment: Alignment.center,
            children: [
              FilledButton(
                onPressed: register.isLoading ? null : widget.onTap,
                child: Opacity(
                  opacity: register.isLoading ? 0 : 1,
                  child: Text(widget.button),
                ),
              ),
              if (register.isLoading)
                SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: t.colorScheme.onPrimary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
