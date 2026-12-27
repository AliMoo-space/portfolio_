import 'package:flutter/foundation.dart';

import 'package:portfolio/core/errors/exception.dart';
import 'package:portfolio/core/network/api_consumer.dart';
import 'package:portfolio/core/network/endpoints/api_endpoints.dart';
import 'package:portfolio/features/portfolio/data/catalog/curated_projects_catalog.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';

@immutable
class ProjectsFetchResult {
  const ProjectsFetchResult({
    required this.projects,
    this.isFromLocalFallback = false,
  });

  final List<ProjectModel> projects;
  final bool isFromLocalFallback;
}

abstract interface class ProjectsRepository {
  /// Fetches GitHub repositories enriched with curated showcase metadata.
  /// Falls back to local curated projects whenever the remote API fails.
  Future<ProjectsFetchResult> fetchProjects();
}

class ProjectsRepositoryImpl implements ProjectsRepository {
  const ProjectsRepositoryImpl({required ApiConsumer apiConsumer})
      : _apiConsumer = apiConsumer;

  final ApiConsumer _apiConsumer;

  @override
  Future<ProjectsFetchResult> fetchProjects() async {
    try {
      final response = await _apiConsumer.get(ApiEndpoints.githubUserRepos);
      final data = response.data;
      if (data is! List) {
        throw const ServerException(
          'Unexpected response format from GitHub API.',
        );
      }

      final projects = _parseAndCurate(data);
      return ProjectsFetchResult(projects: projects);
    } on AppException {
      return ProjectsFetchResult(
        projects: CuratedProjectsCatalog.localFallbackProjects,
        isFromLocalFallback: true,
      );
    } catch (_) {
      return ProjectsFetchResult(
        projects: CuratedProjectsCatalog.localFallbackProjects,
        isFromLocalFallback: true,
      );
    }
  }

  List<ProjectModel> _parseAndCurate(List<dynamic> data) {
    final parsedProjects = data.whereType<Map<String, dynamic>>().map((json) {
      final rawModel = ProjectModel.fromJson(json);
      final meta =
          CuratedProjectsCatalog.byRepoName[rawModel.name.toLowerCase().trim()];
      return meta != null ? meta.mergeInto(rawModel) : rawModel;
    }).toList();

    final relevantProjects = parsedProjects.where((project) {
      final nameLower = project.name.toLowerCase().trim();
      if (CuratedProjectsCatalog.excludedRepoNames.contains(nameLower)) {
        return false;
      }
      if (CuratedProjectsCatalog.byRepoName.containsKey(nameLower)) {
        return true;
      }
      return project.language != null;
    }).toList();

    // Deduplicate standalone fallbacks by both repo name and display title so
    // renamed repos (e.g. personal_expense_tracker -> AMizan) never duplicate.
    final existingNames =
        relevantProjects.map((p) => p.name.toLowerCase().trim()).toSet();
    final existingTitles =
        relevantProjects.map((p) => p.title.toLowerCase().trim()).toSet();

    final missingStandalone =
        CuratedProjectsCatalog.standaloneCuratedProjects.where((project) {
      final nameKey = project.name.toLowerCase().trim();
      final titleKey = project.title.toLowerCase().trim();
      return !existingNames.contains(nameKey) &&
          !existingTitles.contains(titleKey);
    });

    final combinedRelevant = [...relevantProjects, ...missingStandalone];

    final curatedProjects = combinedRelevant
        .where(
          (p) => CuratedProjectsCatalog.byRepoName
              .containsKey(p.name.toLowerCase().trim()),
        )
        .toList()
      ..sort(
        (a, b) => CuratedProjectsCatalog.priorityOf(a)
            .compareTo(CuratedProjectsCatalog.priorityOf(b)),
      );

    if (curatedProjects.isNotEmpty) {
      return curatedProjects;
    }

    combinedRelevant.sort(
      (a, b) => CuratedProjectsCatalog.priorityOf(a)
          .compareTo(CuratedProjectsCatalog.priorityOf(b)),
    );
    return combinedRelevant.take(6).toList();
  }
}
