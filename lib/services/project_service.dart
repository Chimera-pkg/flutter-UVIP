import 'package:dio/dio.dart';
import 'package:uvip/core/network/dio_client.dart';

class ProjectService {
  final Dio _dio = DioClient.instance;

  Future<Response> getProjects({int page = 1, int size = 10}) async {
    try {
      final response = await _dio.get(
        '/projects/',
        queryParameters: {'page': page, 'size': size},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Halaman media (foto/video). Dipakai untuk menghitung tanggal upload
  /// terakhir per project selama backend belum menyediakan agregatnya.
  Future<Response> getMediaPage(
    String path, {
    int page = 1,
    int size = 100,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: {'page': page, 'size': size},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getHomeDashboard() async {
    try {
      final response = await _dio.get('/projects/home-dashboard');
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> createProject({
    required String name,
    required String location,
    required String description,
  }) async {
    try {
      final response = await _dio.post(
        '/projects/',
        data: {'name': name, 'location': location, 'description': description},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> updateProject(
    String projectId, {
    String? name,
    String? location,
    String? description,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (location != null) data['location'] = location;
      if (description != null) data['description'] = description;

      final response = await _dio.put('/projects/$projectId', data: data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> openProject(String projectId) async {
    try {
      final response = await _dio.put('/projects/$projectId/open');
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> deleteProject(String projectId) async {
    try {
      final response = await _dio.delete('/projects/$projectId');
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
