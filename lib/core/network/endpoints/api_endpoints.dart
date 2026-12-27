abstract final class ApiEndpoints {
  const ApiEndpoints._();

  static const String githubUsername = 'AliMoo-space';

  /// Public GitHub repositories sorted by latest update.
  static const String githubUserRepos =
      '/users/$githubUsername/repos?sort=updated';
}
