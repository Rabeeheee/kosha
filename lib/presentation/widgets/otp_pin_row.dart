// presentation/screens/login_screen/widgets/otp_pin_row.dart
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class OtpPinRow extends StatelessWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(int index, String value) onChanged;

  const OtpPinRow({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget box(int i) => SizedBox(
          width: 60,
          child: TextFormField(
            controller: controllers[i],
            focusNode: focusNodes[i],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            // keep single-char UX but allow paste; length limiting at UI level is optional
            inputFormatters: const [],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 2, color: AppColors.black),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.white.withOpacity(0.9),
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.lightGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.secondary, width: 2),
              ),
            ),
            onChanged: (v) => onChanged(i, v),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            onEditingComplete: () {
              if (i < 3) FocusScope.of(context).requestFocus(focusNodes[i + 1]);
            },
            onTap: () {
              controllers[i].selection = TextSelection(baseOffset: 0, extentOffset: controllers[i].text.length);
            },
            autofocus: i == 0,
          ),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        box(0),
        const SizedBox(width: 12),
        box(1),
        const SizedBox(width: 12),
        box(2),
        const SizedBox(width: 12),
        box(3),
      ],
    );
  }
}
