import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

abstract class EducationState extends Equatable {
  const EducationState();
  @override
  List<Object?> get props => [];
}

class EducationInitial extends EducationState {}

class EducationLevelSelected extends EducationState {
  final int levelId;
  const EducationLevelSelected(this.levelId);

  @override
  List<Object?> get props => [levelId];
}

class EducationCubit extends Cubit<EducationState> {
  EducationCubit() : super(EducationInitial());

  void selectEducationLevel(int levelId) {
    emit(EducationLevelSelected(levelId));
  }
}