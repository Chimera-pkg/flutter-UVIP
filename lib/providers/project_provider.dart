import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uvip/models/project_model.dart';
import 'package:uvip/services/project_service.dart';

class ProjectProvider with ChangeNotifier {
  final ProjectService _projectService = ProjectService();

  /// Maksimum `size` yang diterima backend.
  static const int _pageSize = 100;

  /// Media (foto/video) diambil hanya saat daftar project dibutuhkan,
  /// dan di-cache sebentar agar pindah tab tidak memicu request berulang.
  static const Duration _uploadCacheTtl = Duration(seconds: 30);

  List<ProjectModel> _projects = [];
  List<ProjectModel> get projects => _projects;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  ProjectModel? _selectedProject;
  ProjectModel? get selectedProject => _selectedProject;

  // Pagination (data diambil sekaligus; field dipertahankan untuk UI lama)
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isFetchingMore = false;
  bool get isFetchingMore => _isFetchingMore;
  int _totalData = 0;
  int get totalData => _totalData;

  // Tanggal upload terakhir per project (hasil agregasi endpoint media).
  Map<String, DateTime> _lastUploadById = {};
  DateTime? _lastUploadFetchedAt;

  Future<void> fetchProjects({
    bool isLoadMore = false,
    bool isRefresh = false,
    bool withUploadDates = false,
    bool refreshUploads = false,
  }) async {
    if (isLoadMore) {
      if (_currentPage >= _totalPages || _isFetchingMore) return;
      _isFetchingMore = true;
      notifyListeners();
    } else {
      if (!isRefresh) {
        _isLoading = true;
        _projects.clear();
      }
      _errorMessage = null;
      notifyListeners();
    }

    try {
      if (withUploadDates) {
        await _loadLastUploads(force: refreshUploads);
      }
      final fetched = await _fetchAllProjects();
      _projects = fetched
          .map(_withUploadDate)
          .toList(growable: true);
    } catch (e) {
      _errorMessage = 'Gagal memuat project: $e';
    } finally {
      _isFetchingMore = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Ambil seluruh halaman project (backend membatasi 100 per halaman).
  Future<List<ProjectModel>> _fetchAllProjects() async {
    final all = <ProjectModel>[];
    var page = 1;
    var totalPages = 1;

    do {
      final response = await _projectService.getProjects(
        page: page,
        size: _pageSize,
      );
      final parsed = _parsePage(response.data);
      all.addAll(parsed.projects);
      totalPages = parsed.totalPages;
      if (parsed.totalData > 0) _totalData = parsed.totalData;
      page++;
    } while (page <= totalPages);

    _totalPages = totalPages <= 0 ? 1 : totalPages;
    _currentPage = _totalPages;
    if (_totalData == 0) _totalData = all.length;
    return all;
  }

  ({
    List<ProjectModel> projects,
    int totalPages,
    int totalData,
  }) _parsePage(dynamic rawData) {
    dynamic data = rawData;
    if (data is String) {
      try {
        data = jsonDecode(data);
      } catch (_) {}
    }

    List<dynamic> rows = [];
    var totalPages = 1;
    var totalData = 0;

    if (data is List) {
      rows = data;
    } else if (data is Map) {
      if (data['data'] is List) {
        rows = data['data'];
        totalPages = data['total_pages'] is int ? data['total_pages'] : 1;
        totalData = data['total_data'] is int ? data['total_data'] : 0;
      } else if (data['projects'] is List) {
        rows = data['projects'];
      }
    }

    return (
      projects: rows.map((json) => ProjectModel.fromJson(json)).toList(),
      totalPages: totalPages,
      totalData: totalData,
    );
  }

  /// Agregasi tanggal upload terakhir dari endpoint foto & video.
  /// Gagal jaringan tidak dianggap error: urutan jatuh ke `created_at`.
  Future<void> _loadLastUploads({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _lastUploadFetchedAt != null &&
        now.difference(_lastUploadFetchedAt!) < _uploadCacheTtl) {
      return;
    }

    final latest = <String, DateTime>{};
    try {
      await _collectMediaDates('/street-photos/', latest);
      await _collectMediaDates('/street-videos/', latest);
      _lastUploadById = latest;
      _lastUploadFetchedAt = now;
    } catch (_) {
      // biarkan cache lama / fallback ke created_at
    }
  }

  Future<void> _collectMediaDates(
    String path,
    Map<String, DateTime> out,
  ) async {
    var page = 1;
    var totalPages = 1;

    do {
      final response = await _projectService.getMediaPage(
        path,
        page: page,
        size: _pageSize,
      );

      dynamic data = response.data;
      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (_) {}
      }

      List<dynamic> rows = const [];
      if (data is Map) {
        if (data['data'] is List) rows = data['data'];
        if (data['total_pages'] is int) totalPages = data['total_pages'];
      } else if (data is List) {
        rows = data;
      }

      for (final row in rows) {
        if (row is! Map) continue;
        final projectId = row['project_id']?.toString();
        final createdAt = row['created_at']?.toString();
        if (projectId == null || createdAt == null) continue;
        final at = DateTime.tryParse(createdAt);
        if (at == null) continue;
        final prev = out[projectId];
        if (prev == null || at.isAfter(prev)) out[projectId] = at;
      }

      page++;
    } while (page <= totalPages);
  }

  ProjectModel _withUploadDate(ProjectModel project) {
    final at = _lastUploadById[project.id];
    if (at == null) return project;
    return project.copyWith(lastUploadAt: at.toIso8601String());
  }

  Future<ProjectModel?> createProject({
    required String name,
    required String location,
    required String description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _projectService.createProject(
        name: name,
        location: location,
        description: description,
      );
      final newProject = _withUploadDate(ProjectModel.fromJson(response.data));
      _projects.insert(0, newProject);
      _isLoading = false;
      notifyListeners();
      return newProject;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal membuat project: $e';
      notifyListeners();
      return null;
    }
  }

  Future<ProjectModel?> updateProject(
    String projectId, {
    required String name,
    required String location,
    required String description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _projectService.updateProject(
        projectId,
        name: name,
        location: location,
        description: description,
      );

      dynamic data = response.data;
      if (data is Map && data.containsKey('data') && data['data'] is Map) {
        data = data['data'];
      }
      final updatedProject = ProjectModel.fromJson(data);

      final index = _projects.indexWhere((p) => p.id == projectId);
      final finalProject = updatedProject.id.isNotEmpty
          ? updatedProject
          : (index != -1
              ? _projects[index].copyWith(
                  name: name,
                  location: location,
                  description: description,
                )
              : updatedProject);

      final withUpload = _withUploadDate(finalProject);
      if (index != -1) {
        _projects[index] = withUpload;
      }
      if (_selectedProject?.id == projectId) {
        _selectedProject = withUpload;
      }
      _isLoading = false;
      notifyListeners();
      return withUpload;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memperbarui project: $e';
      notifyListeners();
      return null;
    }
  }

  Future<void> openProject(String projectId) async {
    try {
      final response = await _projectService.openProject(projectId);
      final updatedProject = ProjectModel.fromJson(response.data);

      final index = _projects.indexWhere((p) => p.id == projectId);
      if (index != -1) {
        final withUpload = _withUploadDate(updatedProject);
        _projects[index] = withUpload;
        _selectedProject = withUpload;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Gagal membuka project: $e';
      notifyListeners();
    }
  }

  Future<void> deleteProject(String projectId) async {
    try {
      await _projectService.deleteProject(projectId);
      _projects.removeWhere((p) => p.id == projectId);
      _lastUploadById.remove(projectId);
      if (_selectedProject?.id == projectId) {
        _selectedProject = null;
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal menghapus project: $e';
      notifyListeners();
    }
  }

  void setSelectedProject(ProjectModel? project) {
    _selectedProject = project;
    notifyListeners();
  }

  ProjectModel? getLastOpenedProject() {
    if (_projects.isEmpty) return null;

    final sorted = List<ProjectModel>.from(_projects)
      ..sort((a, b) {
        if (a.lastOpenedAt == null && b.lastOpenedAt == null) return 0;
        if (a.lastOpenedAt == null) return 1;
        if (b.lastOpenedAt == null) return -1;
        return b.lastOpenedAt!.compareTo(a.lastOpenedAt!);
      });

    return sorted.first;
  }

  List<ProjectModel> getRecentProjects({int limit = 3}) {
    final sorted = List<ProjectModel>.from(_projects)
      ..sort((a, b) {
        if (a.lastOpenedAt == null && b.lastOpenedAt == null) return 0;
        if (a.lastOpenedAt == null) return 1;
        if (b.lastOpenedAt == null) return -1;
        return b.lastOpenedAt!.compareTo(a.lastOpenedAt!);
      });

    return sorted.take(limit).toList();
  }

  double getAverageUVI() {
    if (_projects.isEmpty) return 0.0;

    final projectsWithScores = _projects.where((p) => p.averageUVI != null).toList();
    if (projectsWithScores.isEmpty) return 0.0;

    final total = projectsWithScores.fold<double>(
      0.0,
      (sum, project) => sum + project.averageUVI!,
    );

    return total / projectsWithScores.length;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
