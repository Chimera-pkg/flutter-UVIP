import 'package:dio/dio.dart';
import 'package:uvip/core/network/dio_client.dart';

class AuthService {
  final Dio _dio = DioClient.instance;

  Future<Response> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> register(
    String name,
    String email,
    String password, {
    String role = 'surveyor',
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getMe() async {
    try {
      final response = await _dio.get('/auth/me');
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> updateAvatar(String filePath) async {
    try {
      final fileName = filePath.split(RegExp(r'[/\\]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });

      try {
        final response = await _dio.patch(
          '/users/me/avatar',
          data: formData,
        );
        return response;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          final fallbackFormData = FormData.fromMap({
            'file': await MultipartFile.fromFile(
              filePath,
              filename: fileName,
            ),
          });
          return await _dio.patch(
            '/user/me/avatar',
            data: fallbackFormData,
          );
        }
        rethrow;
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Verifies [email] and [oldPassword] via login, then updates the password
  /// using the temporary access token on `/users/me/password`.
  Future<Response> changePasswordWithCredentials(
    String email,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final loginResponse = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': oldPassword},
        options: Options(extra: {'skipAuthRedirect': true}),
      );

      final accessToken = loginResponse.data?['access_token'] as String?;
      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Gagal memverifikasi akun.');
      }

      return await _dio.patch(
        '/users/me/password',
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
          extra: {'skipAuthRedirect': true},
        ),
      );
    } catch (e) {
      rethrow;
    }
  }
}
