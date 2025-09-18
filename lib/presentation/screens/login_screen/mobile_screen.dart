import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kosha/presentation/widgets/rotating_pattern.dart';
import 'package:kosha/state/auth_bloc/auth_bloc.dart';
import 'package:kosha/state/auth_bloc/auth_event.dart';
import 'package:kosha/state/auth_bloc/auth_state.dart';
import '../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';

class MobileScreen extends StatefulWidget {
  const MobileScreen({super.key});

  @override
  State<MobileScreen> createState() => _MobileScreenState();
}

class _MobileScreenState extends State<MobileScreen> {
  final _mobileController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSendingOtp = false;

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_formKey.currentState!.validate() && !_isSendingOtp) {
      setState(() {
        _isSendingOtp = true;
      });

      // Clean the mobile number (remove any non-digits)
      final cleanMobile = _mobileController.text.replaceAll(RegExp(r'[^\d]'), '');
      
      print('Sending OTP to: $cleanMobile'); // Debug log
      
      context.read<AuthBloc>().add(SendOtpEvent(cleanMobile));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Reset sending state when we get a response
        if (state is! AuthLoading) {
          setState(() {
            _isSendingOtp = false;
          });
        }
        
        if (state is OtpSent) {
          // Clean mobile number before navigating
          final cleanMobile = _mobileController.text.replaceAll(RegExp(r'[^\d]'), '');
          Navigator.pushNamed(
            context,
            AppRoutes.otp,
            arguments: cleanMobile,
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background, // #f2f2f2
        body: Stack(
          children: [
            // Fixed size rotating background SVG
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: RotatingPattern(
                patternAsset: 'assets/logos/logo_circle_gray.svg',
                rotationDuration: const Duration(seconds: 6),
                fixedWidth: 1000, // Fixed width instead of scale
                orbitRadius: 0.0,
              ),
            ),

            // Main content on top
            Padding(
              padding: const EdgeInsets.all(35.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Never miss a warranty again.',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Let's get started.",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Mobile input field
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.8), // semi-transparent
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10, // Limit to 10 digits
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly, // Only allow digits
                          LengthLimitingTextInputFormatter(10), // Limit to 10 characters
                        ],
                        style: const TextStyle(
                          color: AppColors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Mobile Number',
                          labelStyle: TextStyle(color: AppColors.darkGrey),
                         
                          prefixStyle: TextStyle(
                            color: AppColors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          filled: true,
                          fillColor: AppColors.lightGrey.withOpacity(0.5),
                          border: OutlineInputBorder(borderSide: BorderSide.none),
                          enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                          counterText: '', // Hide character counter
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a mobile number';
                          }
                          
                          // Remove any non-digits for validation
                          final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
                          
                          if (cleanValue.length != 10) {
                            return 'Please enter a valid 10-digit mobile number';
                          }
                          
                          // Check if it starts with a valid digit (6-9 for Indian numbers)
                          // if (!RegExp(r'^[6-9]').hasMatch(cleanValue)) {
                          //   return 'Mobile number should start with 6, 7, 8, or 9';
                          // }
                          
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Email login button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Email login not implemented yet'),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Use email instead',
                          style: TextStyle(
                            color: AppColors.darkGrey,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Send OTP button
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSendingOtp ? AppColors.darkGrey : AppColors.primary,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                        ),
                        onPressed: _isSendingOtp ? null : _sendOtp,
                        child: _isSendingOtp
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Sending...',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ],
                              )
                            : const Text(
                                'Send OTP',
                                style: TextStyle(fontSize: 16),
                              ),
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