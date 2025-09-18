import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:math' as math;

class RotatingPattern extends StatefulWidget {
  final String patternAsset; // Path to SVG asset (logo_circle.svg)
  final Duration rotationDuration; // Duration of one rotation cycle
  final double scale; // Base scale factor for SVG size
  final double orbitRadius; // Radius for orbital movement (0.0 in this case)
  final double? fixedWidth; // Optional fixed width for the SVG
  final double? fixedHeight; // Optional fixed height for the SVG

  const RotatingPattern({
    super.key,
    required this.patternAsset,
    this.rotationDuration = const Duration(seconds: 6),
    this.scale = 4.0,
    this.orbitRadius = 0.0,
    this.fixedWidth,
    this.fixedHeight,
  });

  @override
  State<RotatingPattern> createState() => _RotatingPatternState();
}

class _RotatingPatternState extends State<RotatingPattern> with TickerProviderStateMixin {
  late final AnimationController _rot; // Controller for rotation animation

  @override
  void initState() {
    super.initState();
    // Initialize rotation controller with specified duration
    _rot = AnimationController(
      vsync: this,
      duration: widget.rotationDuration,
    )..repeat(); // Continuous rotation
  }

  @override
  void dispose() {
    _rot.dispose(); // Clean up rotation controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _rot,
      builder: (_, __) {
        final t = _rot.value; // Animation progress (0.0 to 1.0)
        return Transform.translate(
          // Apply orbital movement (not used here since orbitRadius is 0.0)
          offset: Offset(
            math.sin(t * math.pi * 2) * widget.orbitRadius,
            math.cos(t * math.pi * 2) * widget.orbitRadius,
          ),
          child: Transform.rotate(
            // Rotate anticlockwise (0.2 turns per cycle)
            angle: -t * math.pi * 0.2,
            child: OverflowBox(
              minWidth: 0,
              minHeight: 0,
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              alignment: Alignment.center,
              child: SvgPicture.asset(
                widget.patternAsset, // logo_circle.svg
                width: widget.fixedWidth ?? 
                       (MediaQuery.of(context).size.width * widget.scale), // Use fixed width if provided, otherwise scale
                height: widget.fixedHeight, // Use fixed height if provided
                fit: BoxFit.contain,
                allowDrawingOutsideViewBox: true,
                colorFilter: ColorFilter.mode(
                  Colors.grey.withOpacity(0.1), // More visible subtle effect
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}