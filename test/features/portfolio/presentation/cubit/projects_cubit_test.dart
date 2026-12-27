import 'package:flutter_test/flutter_test.dart';

import 'package:portfolio/features/portfolio/data/catalog/curated_projects_catalog.dart';
import 'package:portfolio/features/portfolio/data/repositories/projects_repository.dart';
import 'package:portfolio/features/portfolio/presentation/cubit/projects_cubit.dart';
import 'package:portfolio/features/portfolio/presentation/cubit/projects_state.dart';

class _FakeProjectsRepository implements ProjectsRepository {
  _FakeProjectsRepository({this.result, this.error});

  final ProjectsFetchResult? result;
  final Object? error;

  @override
  Future<ProjectsFetchResult> fetchProjects() async {
    if (error != null) throw error!;
    return result!;
  }
}

void main() {
  group('ProjectsCubit', () {
    test('emits Loading then Loaded with remote projects', () async {
      final projects = CuratedProjectsCatalog.localFallbackProjects;
      final cubit = ProjectsCubit(
        repository: _FakeProjectsRepository(
          result: ProjectsFetchResult(projects: projects),
        ),
      );

      final states = <ProjectsState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.fetchProjects();
      await Future<void>.delayed(Duration.zero);

      expect(
        states,
        equals([
          const ProjectsLoading(),
          ProjectsLoaded(projects: projects),
        ]),
      );

      await sub.cancel();
      await cubit.close();
    });

    test('emits Loaded with isFromLocalFallback=true on offline fallback',
        () async {
      final projects = CuratedProjectsCatalog.localFallbackProjects;
      final cubit = ProjectsCubit(
        repository: _FakeProjectsRepository(
          result: ProjectsFetchResult(
            projects: projects,
            isFromLocalFallback: true,
          ),
        ),
      );

      await cubit.fetchProjects();

      expect(
        cubit.state,
        equals(ProjectsLoaded(projects: projects, isFromLocalFallback: true)),
      );
      await cubit.close();
    });

    test('emits Error when repository throws an unrecovered exception',
        () async {
      final cubit = ProjectsCubit(
        repository: _FakeProjectsRepository(error: Exception('Boom')),
      );

      await cubit.fetchProjects();

      expect(cubit.state, isA<ProjectsError>());
      expect((cubit.state as ProjectsError).message, contains('Boom'));
      await cubit.close();
    });
  });
}
