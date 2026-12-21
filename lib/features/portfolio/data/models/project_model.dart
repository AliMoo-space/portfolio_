import 'package:equatable/equatable.dart';

class ProjectModel extends Equatable {
  final String name;
  final String description;
  final String? language;
  final String htmlUrl;
  final bool fork;
  final String? playStoreUrl;
  final String? appStoreUrl;
  final String? imageAsset;
  final String? imageUrl;
  final String? category;
  final String? displayTitle;
  final List<String> highlights;
  final List<String> techStack;
  final List<String> galleryAssets;

  const ProjectModel({
    required this.name,
    required this.description,
    this.language,
    required this.htmlUrl,
    required this.fork,
    this.playStoreUrl,
    this.appStoreUrl,
    this.imageAsset,
    this.imageUrl,
    this.category,
    this.displayTitle,
    this.highlights = const [],
    this.techStack = const [],
    this.galleryAssets = const [],
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      name: json['name'] as String? ?? 'Unknown Project',
      description: json['description'] as String? ?? '',
      language: json['language'] as String?,
      htmlUrl: json['html_url'] as String? ?? '',
      fork: json['fork'] as bool? ?? false,
      playStoreUrl: json['play_store_url'] as String?,
      appStoreUrl: json['app_store_url'] as String?,
      imageAsset: json['image_asset'] as String?,
      imageUrl: (json['image_url'] ?? json['homepage']) as String?,
      category: json['category'] as String?,
      displayTitle: json['display_title'] as String?,
      highlights: (json['highlights'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      techStack: (json['tech_stack'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      galleryAssets: (json['gallery_assets'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
    );
  }

  ProjectModel copyWith({
    String? name,
    String? description,
    String? language,
    String? htmlUrl,
    bool? fork,
    String? playStoreUrl,
    String? appStoreUrl,
    String? imageAsset,
    String? imageUrl,
    String? category,
    String? displayTitle,
    List<String>? highlights,
    List<String>? techStack,
    List<String>? galleryAssets,
  }) {
    return ProjectModel(
      name: name ?? this.name,
      description: description ?? this.description,
      language: language ?? this.language,
      htmlUrl: htmlUrl ?? this.htmlUrl,
      fork: fork ?? this.fork,
      playStoreUrl: playStoreUrl ?? this.playStoreUrl,
      appStoreUrl: appStoreUrl ?? this.appStoreUrl,
      imageAsset: imageAsset ?? this.imageAsset,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      displayTitle: displayTitle ?? this.displayTitle,
      highlights: highlights ?? this.highlights,
      techStack: techStack ?? this.techStack,
      galleryAssets: galleryAssets ?? this.galleryAssets,
    );
  }

  /// Human-readable category derived either from curated metadata or repo name.
  String get resolvedCategory {
    if (category != null && category!.isNotEmpty) return category!;
    final lower = name.toLowerCase();
    if (lower.contains('workwise')) return 'Enterprise HR App';
    if (lower.contains('serv5')) return 'Workforce & HR Platform';
    if (lower.contains('expense') || lower.contains('amizan')) {
      return 'Personal Finance App';
    }
    if (lower.contains('islam') || lower.contains('discover')) {
      return 'Islamic Learning App';
    }
    if (lower.contains('trendora')) return 'E-Commerce App';
    if (lower.contains('cosmetics')) return 'Store & Delivery';
    if (lower.contains('rental')) return 'Sharing Platform';
    if (lower.contains('tranqulity')) return 'Mindfulness App';
    if (lower.contains('tharad')) return 'Mobile Application';
    return 'Flutter Application';
  }

  /// Effective tech tags for cards and detail sheets.
  List<String> get resolvedTechStack {
    if (techStack.isNotEmpty) return techStack;
    return [
      if (language != null && language!.isNotEmpty) language!,
      'Flutter',
      'Clean Architecture',
    ];
  }

  @override
  List<Object?> get props => [
        name,
        description,
        language,
        htmlUrl,
        fork,
        playStoreUrl,
        appStoreUrl,
        imageAsset,
        imageUrl,
        category,
        displayTitle,
        highlights,
        techStack,
        galleryAssets,
      ];
}
