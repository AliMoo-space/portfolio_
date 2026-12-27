import 'package:equatable/equatable.dart';

import 'package:portfolio/features/portfolio/data/models/project_model.dart';

sealed class ProjectsState extends Equatable {
  const ProjectsState();

  @override
  List<Object?> get props => [];
}

final class ProjectsInitial extends ProjectsState {
  const ProjectsInitial();
}

final class ProjectsLoading extends ProjectsState {
  const ProjectsLoading();
}

final class ProjectsLoaded extends ProjectsState {
  const ProjectsLoaded({
    required this.projects,
    this.isFromLocalFallback = false,
  });

  final List<ProjectModel> projects;
  final bool isFromLocalFallback;

  @override
  List<Object?> get props => [projects, isFromLocalFallback];
}

final class ProjectsError extends ProjectsState {
  const ProjectsError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
