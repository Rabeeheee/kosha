// presentation/screens/login_screen/widgets/resend_row.dart
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ResendRow extends StatelessWidget {
  final bool canResend;
  final int remaining; // seconds
  final VoidCallback onResend;

  const ResendRow({
    super.key,
    required this.canResend,
    required this.remaining,
    required this.onResend,
  });

  String _format(int s) {
    final m = s ~/ 60;
    final r = s % 60;
    return '${m.toString().padLeft(2, '0')}:${r.toString().padLeft(2, '0')}';
    }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
          Text(
            '${_format(remaining)}',
            style: TextStyle(fontSize: 14, color: AppColors.darkGrey, fontWeight: FontWeight.w500),
          ),
       const SizedBox(width: 10),
        TextButton(
          onPressed: canResend ? onResend : null,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          
          
          child: Text(
            'Resend OTP',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
