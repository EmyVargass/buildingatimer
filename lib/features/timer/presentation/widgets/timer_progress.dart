import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:buildingatimer/features/timer/application/timer_bloc.dart';

/// A widget that displays a circular progress indicator around the timer text.
class TimerProgress extends StatelessWidget {
  final Widget child;
  final int initialDuration;
  final double? size;
  // allow customizing the ring width so we can ensure it doesn't overflow
  final double strokeWidth;

  const TimerProgress({
    super.key,
    required this.child,
    required this.initialDuration,
    this.size,
    this.strokeWidth = 8,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        final double progress = (initialDuration > 0)
            ? (state.duration / initialDuration).clamp(0, 1).toDouble()
            : 0.0;
        
        final double finalSize = size ?? 200;
        // Hacer el stroke más grueso y responsivo
        final double responsiveStrokeWidth = (finalSize * 0.06).clamp(8.0, 16.0);
        
        return Container(
          width: finalSize,
          height: finalSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Progress indicator con mejor styling
              SizedBox(
                width: finalSize,
                height: finalSize,
                child: CircularProgressIndicator(
                  value: progress.isFinite ? progress : 0.0,
                  strokeWidth: responsiveStrokeWidth,
                  backgroundColor: Colors.grey.withOpacity(0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                  strokeCap: StrokeCap.round, // Extremos redondeados
                ),
              ),
              // Child content con más espacio
              Container(
                width: finalSize * 0.7,  // Área más grande para el texto
                height: finalSize * 0.7,
                alignment: Alignment.center,
                child: child,
              ),
            ],
          ),
        );
      },
    );
  }
}
