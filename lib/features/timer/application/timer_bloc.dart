import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:buildingatimer/features/timer/domain/repositories/timer_repository.dart';
import 'package:buildingatimer/core/services/audio_service.dart';

part 'timer_event.dart';
part 'timer_state.dart';

/// The TimerBloc class in Dart is responsible for managing timer events and states, utilizing a
/// TimerRepository for functionality like starting, ticking, pausing, and resetting timers.
class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc({required TimerRepository timerRepository})
    : _timerRepository = timerRepository,
      super(const TimerInitial(_duration)) {
    on<TimerStarted>(_onStarted);
    on<TimerTicked>(_onTicked);
    on<TimerPaused>(_onPaused);
    on<TimerReset>(_onReset);
    on<TimerLapRecorded>(_onLapRecorded);
  }

  final TimerRepository _timerRepository;
  static const int _duration = 60;

  StreamSubscription<int>? _tickerSubscription;

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    // Stop any playing audio when a new timer starts.
    AudioService.instance.stop();
    emit(TimerTicking(event.duration, initialDuration: event.duration));
    _tickerSubscription?.cancel();
    _tickerSubscription = _timerRepository.ticker().listen(
      (ticks) => add(TimerTicked(duration: event.duration - ticks)),
    );
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    if (event.duration > 0) {
      emit(
        TimerTicking(
          event.duration,
          initialDuration: (state as TimerTicking).initialDuration!,
          laps: state.laps,
        ),
      );
    } else {
      AudioService.instance.playTimerComplete();
      emit(TimerFinished(laps: state.laps));
    }
  }

  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      _tickerSubscription?.pause();
      // Stop audio when pausing
      AudioService.instance.stop();
      emit(TimerInitial(state.duration));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    // Stop any playback when resetting
    AudioService.instance.stop();
    emit(const TimerInitial(_duration));
  }

  void _onLapRecorded(TimerLapRecorded event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      final currentState = state as TimerTicking;
      final updatedLaps = List<int>.from(currentState.laps)
        ..add(currentState.duration);
      emit(
        TimerTicking(
          currentState.duration,
          initialDuration: currentState.initialDuration!,
          laps: updatedLaps,
        ),
      );
    }
  }
}
