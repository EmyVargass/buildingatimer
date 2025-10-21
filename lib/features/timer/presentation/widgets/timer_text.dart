import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:buildingatimer/features/timer/application/timer_bloc.dart';
import 'dart:math' as math;

/// The TimerText class is a StatelessWidget in Dart that displays a timer in minutes and seconds
/// format.
class TimerText extends StatelessWidget {
  const TimerText({super.key});

  Future<void> _showDurationDialog(BuildContext context) async {
    final TextEditingController controller = TextEditingController();

    final result = await showDialog<String?>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        // Use AnimatedPadding with MediaQuery.viewInsets so the dialog
        // moves above the keyboard when it appears instead of being
        // overlapped. Keep a max width constraint similar to before.
        final viewInsets = MediaQuery.of(context).viewInsets;
        return AnimatedPadding(
          padding:
              viewInsets +
              const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 400,
                // Keep maximum height but allow the AnimatedPadding to
                // shrink the available space when keyboard opens.
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Establecer Duración',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          autofocus: true,
                          decoration: InputDecoration(
                            labelText: 'Duración en segundos',
                            hintText: 'Ej: 60 para 1 minuto',
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            suffixIcon: const Icon(Icons.timer),
                          ),
                          onSubmitted: (value) {
                            Navigator.pop(context, value);
                          },
                        ),
                        const SizedBox(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.pop(context, controller.text),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                child: const Text('Iniciar'),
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
          ),
        );
      },
    );

    if (result != null && context.mounted) {
      final duration = int.tryParse(result);
      if (duration != null && duration > 0) {
        context.read<TimerBloc>().add(TimerStarted(duration: duration));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TimerBloc>().state;
    final int rawDuration = state.duration;
    final int duration = (rawDuration.isFinite && rawDuration >= 0)
        ? rawDuration
        : 0;
    final int minutes = (duration / 60).floor();
    final int seconds = duration % 60;
    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive font size based on available space
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        final minSize = math.min(maxWidth, maxHeight);

        double fontSize;
        if (minSize < 120) {
          fontSize = minSize * 0.35;
        } else if (minSize < 250) {
          fontSize = minSize * 0.3;
        } else {
          fontSize = minSize * 0.25;
        }

        // Ensure minimum and maximum font sizes - más grande
        fontSize = fontSize.clamp(32.0, 100.0);

        return GestureDetector(
          onTap: state is TimerInitial
              ? () => _showDurationDialog(context)
              : null,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$minutesStr:$secondsStr',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.w300,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }
}
