// presentation/screens/login_screen/otp_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kosha/presentation/widgets/otp_pin_row.dart';
import 'package:kosha/presentation/widgets/resend_row.dart';
import 'package:kosha/state/auth_bloc/auth_bloc.dart';
import 'package:kosha/state/auth_bloc/auth_event.dart';
import 'package:kosha/state/auth_bloc/auth_state.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/rotating_pattern.dart';

class OtpPage extends StatelessWidget {
  final String mobile;
  const OtpPage({super.key, required this.mobile});

  @override
  Widget build(BuildContext context) {
    // Controllers and timer live inside a small Inherited/Stateful scope widget
    return _OtpCoordinator(mobile: mobile);
  }
}

/// Holds ephemeral UI state (controllers, timer) but keeps the page API stateless.
class _OtpCoordinator extends StatefulWidget {
  final String mobile;
  const _OtpCoordinator({required this.mobile});

  @override
  State<_OtpCoordinator> createState() => _OtpCoordinatorState();
}

class _OtpCoordinatorState extends State<_OtpCoordinator> {
  final _formKey = GlobalKey<FormState>();
  final _otpCtrls = List.generate(4, (_) => TextEditingController());
  final _focusNodes = List.generate(4, (_) => FocusNode());

  Timer? _timer;
  int _remaining = 60;
  bool _canResend = false;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNodes.first.requestFocus());
    // backspace behavior
    for (var i = 0; i < _focusNodes.length; i++) {
      final idx = i;
      _focusNodes[idx].onKey = (node, event) {
        if (event is RawKeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.backspace &&
            _otpCtrls[idx].text.isEmpty &&
            idx > 0) {
          _focusNodes[idx - 1].requestFocus();
          _otpCtrls[idx - 1].text = '';
          setState(() {});
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      };
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _otpCtrls) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  // ----- timer -----
  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _remaining = 60;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remaining > 0) {
        setState(() => _remaining--);
      } else {
        setState(() => _canResend = true);
        t.cancel();
      }
    });
  }

  // ----- otp helpers -----
  String get _otp => _otpCtrls.map((c) => c.text).join();
  void _setFromPaste(String text) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    for (int i = 0; i < 4; i++) {
      _otpCtrls[i].text = i < digits.length ? digits[i] : '';
    }
    final filled = digits.length.clamp(0, 4);
    if (filled < 4) {
      _focusNodes[filled].requestFocus();
    } else {
      _focusNodes.last.unfocus();
      _autoVerify();
    }
    setState(() {});
  }

  void _onChanged(int index, String v) {
    if (v.length > 1) {
      _setFromPaste(v);
      return;
    }
    if (v.isNotEmpty && index < 3) _focusNodes[index + 1].requestFocus();
    if (index == 3 && v.isNotEmpty) _autoVerify();
    setState(() {});
  }

  void _autoVerify() {
    if (_otp.length == 4 && !_isVerifying) _verify();
  }

  void _verify() {
    if (_isVerifying) return;
    if (!RegExp(r'^\d{4}$').hasMatch(_otp)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 4-digit OTP')),
      );
      return;
    }
    setState(() => _isVerifying = true);
    context.read<AuthBloc>().add(VerifyOtpEvent(widget.mobile, _otp));
  }

  void _resend() {
    if (!_canResend) return;
    context.read<AuthBloc>().add(SendOtpEvent(widget.mobile));
    for (final c in _otpCtrls) c.clear();
    _focusNodes.first.requestFocus();
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (_, state) {
        if (state is! AuthLoading && mounted) setState(() => _isVerifying = false);
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
        if (state is OtpSent) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OTP sent successfully'), backgroundColor: Colors.green),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            Positioned.fill(
              child: RotatingPattern(
                patternAsset: 'assets/logos/logo_circle_gray.svg',
                rotationDuration: const Duration(seconds: 6),
                fixedWidth: 1000,
                orbitRadius: 0.0,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(35.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Never miss a warranty again.',
                        style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: AppColors.secondary, height: 1.0)),
                    const SizedBox(height: 5),
                    Text("Let's get started.",
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.black)),
                  
                    const SizedBox(height: 20),

                    // 4 OTP boxes
                    OtpPinRow(
                      controllers: _otpCtrls,
                      focusNodes: _focusNodes,
                      onChanged: _onChanged,
                    ),

                    const SizedBox(height: 16),

                    ResendRow(
                      canResend: _canResend,
                      remaining: _remaining,
                      onResend: _resend,
                    ),
                     const SizedBox(height: 10),

                    // Terms & Privacy text
                    RichText(
                      text: TextSpan(
                        text: 'By continuing you agree to the \n',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.darkGrey,
                        ),
                        children: [
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                // Handle terms & privacy tap
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Terms & Privacy page not implemented yet'),
                                  ),
                                );
                              },
                              child: Text(
                                'terms & Privacy',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkGrey,
                                  fontWeight: FontWeight.w500,
                                  // decoration: TextDecoration.underline,
                                ),
                              ),
                             ),
                          ),
                          TextSpan(
                            text: '.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.darkGrey,
                            ),
                          ),
                        ],
                      ),
                    ),


                    const SizedBox(height: 20),

                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isVerifying ? AppColors.darkGrey : AppColors.primary,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                        ),
                        onPressed: _isVerifying ? null : _verify,
                        child: _isVerifying
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.white)),
                                  ),
                                  SizedBox(width: 8),
                                  Text('Verifying...', style: TextStyle(fontSize: 16)),
                                ],
                              )
                            : const Text('Verify & Continue', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
