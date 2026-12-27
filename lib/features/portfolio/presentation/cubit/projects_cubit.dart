import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:portfolio/features/portfolio/data/repositories/projects_repository.dart';
import 'package:portfolio/features/portfolio/presentation/cubit/projects_state.dart';

class ProjectsCubit extends Cubit<ProjectsState> {
  ProjectsCubit({required ProjectsRepository repository})
      : _repository = repository,
        super(const ProjectsInitial());

  final ProjectsRepository _repository;

  Future<void> fetchProjects() async {
    if (isClosed) return;
    emit(const ProjectsLoading());
    try {
      final result = await _repository.fetchProjects();
      if (isClosed) return;
      emit(
        ProjectsLoaded(
          projects: result.projects,
          isFromLocalFallback: result.isFromLocalFallback,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(ProjectsError(message: e.toString()));
    }
  }
}
