import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Events
abstract class EducationEvent extends Equatable {
  const EducationEvent();

  @override
  List<Object> get props => [];
}

class SelectEducationLevel extends EducationEvent {
  final int levelId;

  const SelectEducationLevel(this.levelId);

  @override
  List<Object> get props => [levelId];
}

// States
abstract class EducationState extends Equatable {
  const EducationState();
  
  @override
  List<Object> get props => [];
}

class EducationInitial extends EducationState {}

class EducationLevelSelected extends EducationState {
  final int levelId;
  
  const EducationLevelSelected(this.levelId);
  
  @override
  List<Object> get props => [levelId];
}

// Bloc
class EducationBloc extends Bloc<EducationEvent, EducationState> {
  EducationBloc() : super(EducationInitial()) {
    on<SelectEducationLevel>(_onSelectEducationLevel);
  }

  void _onSelectEducationLevel(
    SelectEducationLevel event,
    Emitter<EducationState> emit,
  ) {
    emit(EducationLevelSelected(event.levelId));
  }
}