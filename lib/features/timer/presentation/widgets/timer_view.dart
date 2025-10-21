import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:buildingatimer/features/timer/presentation/widgets/actions_buttons.dart';
import 'package:buildingatimer/features/timer/presentation/widgets/background.dart';
import 'package:buildingatimer/features/timer/presentation/widgets/timer_text.dart';
import 'package:buildingatimer/features/timer/presentation/widgets/timer_progress.dart';
import 'package:buildingatimer/features/timer/presentation/widgets/laps_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:buildingatimer/features/timer/application/timer_bloc.dart';

/// The TimerView class in Dart defines a widget for displaying a timer with associated actions in a
/// responsive layout.
class TimerView extends StatelessWidget {
  const TimerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Timer')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isPortrait = constraints.maxHeight > constraints.maxWidth;
          final verticalPadding = isPortrait
              ? constraints.maxHeight * 0.08
              : constraints.maxHeight * 0.04;
          return Stack(
            children: [
              const Background(),
              _TimerView(
                verticalPadding: verticalPadding,
                constraints: constraints,
                isPortrait: isPortrait,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The _TimerView class is a StatelessWidget in Dart that displays a TimerText widget with specified
/// vertical padding and ActionButtons below it.
class _TimerView extends StatefulWidget {
  const _TimerView({
    required this.verticalPadding,
    required this.constraints,
    required this.isPortrait,
  });

  final double verticalPadding;
  final BoxConstraints constraints;
  final bool isPortrait;

  @override
  State<_TimerView> createState() => _TimerViewState();
}

class _TimerViewState extends State<_TimerView> {






  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: widget.constraints.maxHeight - MediaQuery.of(context).padding.top,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Timer Section - Más espacio para el círculo
                Container(
                  height: widget.isPortrait
                    ? widget.constraints.maxHeight * 0.5  // Más espacio en portrait
                    : widget.constraints.maxHeight * 0.6,  // Más espacio en landscape
                  child: Center(
                    child: TimerProgress(
                      size: widget.isPortrait
                        ? math.min(widget.constraints.maxWidth * 0.85, widget.constraints.maxHeight * 0.4)
                        : math.min(widget.constraints.maxHeight * 0.55, widget.constraints.maxWidth * 0.3),
                      initialDuration: context.select(
                        (TimerBloc bloc) => bloc.state is TimerTicking
                            ? (bloc.state as TimerTicking).initialDuration!
                            : bloc.state.duration,
                      ),
                      child: const TimerText(),
                    ),
                  ),
                ),



                // Action Buttons - Con padding flexible
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: const ActionsButtons(),
                ),

                // Laps List - Espacio restante
                Container(
                  height: widget.isPortrait
                    ? widget.constraints.maxHeight * 0.3
                    : widget.constraints.maxHeight * 0.25,
                  width: double.infinity,
                  child: const LapsList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
