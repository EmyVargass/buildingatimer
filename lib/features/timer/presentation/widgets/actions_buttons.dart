import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:buildingatimer/features/timer/application/timer_bloc.dart';

/// The `ActionsButtons` class in Dart is a stateless widget that displays different action buttons
/// based on the state of a `TimerBloc` in a Flutter application.
class ActionsButtons extends StatelessWidget {
  const ActionsButtons({super.key});



  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      buildWhen: (prev, state) => prev.runtimeType != state.runtimeType,
      builder: (context, state) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Wrap(
            spacing: 16,
            alignment: WrapAlignment.center,
            children: [
              ...switch (state) {
                TimerInitial() => [
                  FloatingActionButton(
                    heroTag: "play",
                    child: const Icon(Icons.play_arrow),
                    onPressed: () {
                      final duration = state.duration;
                      context.read<TimerBloc>().add(
                        TimerStarted(duration: duration),
                      );
                    },
                  ),
                ],
                TimerTicking() => [
                  FloatingActionButton(
                    heroTag: "pause",
                    child: const Icon(Icons.pause),
                    onPressed: () =>
                        context.read<TimerBloc>().add(const TimerPaused()),
                  ),
                  FloatingActionButton(
                    heroTag: "lap",
                    child: const Icon(Icons.flag),
                    onPressed: () =>
                        context.read<TimerBloc>().add(const TimerLapRecorded()),
                  ),
                  FloatingActionButton(
                    heroTag: "reset",
                    child: const Icon(Icons.replay),
                    onPressed: () =>
                        context.read<TimerBloc>().add(const TimerReset()),
                  ),
                ],
                TimerFinished() => [
                  FloatingActionButton(
                    heroTag: "replay",
                    child: const Icon(Icons.replay),
                    onPressed: () =>
                        context.read<TimerBloc>().add(const TimerReset()),
                  ),
                ],
              },
            ],
          ),
        );
      },
    );
  }
}
