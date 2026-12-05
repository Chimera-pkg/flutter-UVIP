import 'package:dio/dio.dart';
import 'package:uvip/core/network/dio_client.dart';

class ResultService {
  final Dio _dio = DioClient.instance;

  Future<Response> getSegmentationResultByPhoto(String photoId) async {
    try {
      final response = await _dio.get(
        '/segmentation-results/by-photo/$photoId',
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getVideoSegmentationResultByPhoto(String photoId) async {
    try {
      final response = await _dio.get(
        '/video-output-segmentations/by-photo/$photoId',
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> submitGeneratedImageFeedback({
    required String predictionId,
    required String reaction,
  }) async {
    try {
      try {
        return await _dio.post(
          '/generated-image-feedbacks/$predictionId',
          data: {'reaction': reaction},
        );
      } on DioException catch (e) {
        if (e.response?.statusCode == 405) {
          return await _dio.put(
            '/generated-image-feedbacks/$predictionId',
            data: {'reaction': reaction},
          );
        }
        rethrow;
      }
    } catch (e) {
      rethrow;
    }
  }
}
