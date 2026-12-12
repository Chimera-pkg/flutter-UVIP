class ProjectModel {
  final String id;
  final String name;
  final String location;
  final String description;
  final String createdAt;
  final String? lastOpenedAt;

  /// Waktu upload media terakhir (foto/video) pada project ini.
  /// Diisi dari `last_upload_at` (jika backend menyediakannya) atau hasil
  /// agregasi endpoint media di ProjectProvider.
  final String? lastUploadAt;
  final double? beautyScore;
  final double? safetyScore;
  final double? comfortScore;
  final int? totalPhotos;
  final int? totalVideos;
  final String? thumbnailUrl;
  final String? projectAvatar;
  final String? status;

  ProjectModel({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.createdAt,
    this.lastOpenedAt,
    this.lastUploadAt,
    this.beautyScore,
    this.safetyScore,
    this.comfortScore,
    this.totalPhotos,
    this.totalVideos,
    this.thumbnailUrl,
    this.projectAvatar,
    this.status,
  });

  int get photoCount => totalPhotos ?? 0;
  int get videoCount => totalVideos ?? 0;

  factory ProjectModel.fromJson(dynamic rawData) {
    if (rawData == null) {
      return ProjectModel(
        id: '',
        name: '',
        location: '',
        description: '',
        createdAt: '',
      );
    }
    Map<String, dynamic> json;
    if (rawData is Map) {
      json = Map<String, dynamic>.from(rawData);
    } else {
      return ProjectModel(
        id: '',
        name: '',
        location: '',
        description: '',
        createdAt: '',
      );
    }

    return ProjectModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      lastOpenedAt: json['last_opened_at']?.toString(),
      lastUploadAt: json['last_upload_at']?.toString(),
      beautyScore: _parseDouble(json['beauty_score'] ?? json['beauty'] ?? json['Beauty']),
      safetyScore: _parseDouble(json['safety_score'] ?? json['safety'] ?? json['Safety']),
      comfortScore: _parseDouble(json['comfort_score'] ?? json['comfort'] ?? json['Comfort']),
      totalPhotos: _parseInt(json['total_photos'] ?? json['photo_count'] ?? json['photos_count']),
      totalVideos: _parseInt(json['total_videos'] ?? json['video_count'] ?? json['videos_count']),
      projectAvatar: json['project_avatar']?.toString() ?? json['projectAvatar']?.toString(),
      thumbnailUrl: json['project_avatar']?.toString() ??
          json['thumbnail_url']?.toString() ??
          json['thumbnail']?.toString() ??
          json['image_url']?.toString(),
      status: json['status']?.toString(),
    );
  }

  static double? _parseDouble(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val);
    return null;
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'description': description,
      'created_at': createdAt,
      'last_opened_at': lastOpenedAt,
      'last_upload_at': lastUploadAt,
      'beauty_score': beautyScore,
      'safety_score': safetyScore,
      'comfort_score': comfortScore,
      'total_photos': totalPhotos,
      'total_videos': totalVideos,
      'thumbnail_url': thumbnailUrl,
      'project_avatar': projectAvatar,
      'status': status,
    };
  }

  double? get averageUVI {
    if (beautyScore == null || safetyScore == null || comfortScore == null) {
      return null;
    }
    return (beautyScore! + safetyScore! + comfortScore!) / 3;
  }

  ProjectModel copyWith({
    String? id,
    String? name,
    String? location,
    String? description,
    String? createdAt,
    String? lastOpenedAt,
    String? lastUploadAt,
    double? beautyScore,
    double? safetyScore,
    double? comfortScore,
    int? totalPhotos,
    int? totalVideos,
    String? thumbnailUrl,
    String? projectAvatar,
    String? status,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      lastUploadAt: lastUploadAt ?? this.lastUploadAt,
      beautyScore: beautyScore ?? this.beautyScore,
      safetyScore: safetyScore ?? this.safetyScore,
      comfortScore: comfortScore ?? this.comfortScore,
      totalPhotos: totalPhotos ?? this.totalPhotos,
      totalVideos: totalVideos ?? this.totalVideos,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      projectAvatar: projectAvatar ?? this.projectAvatar,
      status: status ?? this.status,
    );
  }
}
