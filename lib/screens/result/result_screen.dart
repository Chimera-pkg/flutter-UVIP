import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:uvip/core/theme/app_theme.dart';
import 'package:uvip/providers/result_provider.dart';
import 'package:uvip/widgets/result/score_box.dart';
import 'package:uvip/widgets/result/shap_card.dart';
import 'package:uvip/widgets/common/section_header.dart';
import 'package:uvip/models/street_photo_model.dart';
import 'package:uvip/models/street_video_model.dart';

class ResultScreen extends StatefulWidget {
  final StreetPhotoModel? photo;
  final StreetVideoModel? video;
  final bool isVideo;

  const ResultScreen({super.key, this.photo, this.video, this.isVideo = false});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isDownloadingOverlay = false;
  double _comparisonSliderPosition = 0.5;

  bool get _isVideo => widget.isVideo || widget.video != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isVideo = _isVideo;
      final id = isVideo
          ? (widget.video?.id ?? widget.photo?.id ?? '')
          : (widget.photo?.id ?? widget.video?.id ?? '');
      if (id.isNotEmpty) {
        Provider.of<ResultProvider>(
          context,
          listen: false,
        ).fetchSegmentationResult(id, isVideo: isVideo);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: context.colors.textPrimary),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Hasil Segmentasi',
          style: TextStyle(
            color: context.colors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.download_rounded,
              color: AppTheme.primaryColor,
            ),
            onPressed: _downloadReport,
          ),
        ],
      ),
      body: Consumer<ResultProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  provider.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (provider.segmentationResult == null &&
              provider.videoSegmentationResult == null) {
            return const Center(child: Text('Hasil tidak ditemukan.'));
          }

          String? fullImageUrl;
          String? originalUrl;
          if (_isVideo) {
            fullImageUrl = provider.videoSegmentationResult?.videoUrl;
            originalUrl = widget.video?.filePath ?? '';
          } else {
            fullImageUrl = provider.segmentationResult?.segmentationOverlayUrl;
            originalUrl = provider.segmentationResult?.privacyMaskedUrl;
          }

          if (fullImageUrl == null || fullImageUrl.isEmpty) {
            fullImageUrl = _isVideo
                ? (widget.video?.filePath ?? '')
                : (widget.photo?.filePath ?? '');
          }
          if (fullImageUrl.isNotEmpty && !fullImageUrl.startsWith('http')) {
            const baseUrl =
                'https://auctions-chemicals-latitude-typing.trycloudflare.com';
            fullImageUrl =
                '$baseUrl/${fullImageUrl.startsWith('/') ? fullImageUrl.substring(1) : fullImageUrl}';
          }

          if (originalUrl == null || originalUrl.isEmpty) {
            originalUrl = _isVideo
                ? (widget.video?.filePath ?? '')
                : (widget.photo?.filePath ?? '');
          }
          if (originalUrl.isNotEmpty && !originalUrl.startsWith('http')) {
            final baseUrl = _isVideo
                ? 'https://admin.urbanlens.id/api'
                : 'https://auctions-chemicals-latitude-typing.trycloudflare.com';
            originalUrl =
                '$baseUrl/${originalUrl.startsWith('/') ? originalUrl.substring(1) : originalUrl}';
          }

          final String projectName = _isVideo
              ? (provider.videoSegmentationResult?.project?.name ?? '-')
              : (provider.segmentationResult?.project?.name ?? '-');

          final bool isVideoMedia =
              _isVideo ||
              fullImageUrl.toLowerCase().endsWith('.mp4') ||
              fullImageUrl.toLowerCase().endsWith('.mov');

          return SingleChildScrollView(
            child: Screenshot(
              controller: _screenshotController,
              child: Container(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Metadata Card with Original Image
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: context.colors.borderSubtle,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.teal.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.folder_outlined,
                                          color: Colors.teal,
                                          size: 16,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Proyek',
                                              style: TextStyle(
                                                color: context
                                                    .colors
                                                    .textSecondary,
                                                fontSize: 12,
                                              ),
                                            ),
                                            Text(
                                              projectName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.teal.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.image_outlined,
                                          color: Colors.teal,
                                          size: 16,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Nama File',
                                              style: TextStyle(
                                                color: context
                                                    .colors
                                                    .textSecondary,
                                                fontSize: 12,
                                              ),
                                            ),
                                            Text(
                                              _isVideo
                                                  ? (widget
                                                            .video
                                                            ?.originalFilename ??
                                                        widget
                                                            .photo
                                                            ?.originalFilename ??
                                                        'video.mp4')
                                                  : (widget
                                                            .photo
                                                            ?.originalFilename ??
                                                        widget
                                                            .video
                                                            ?.originalFilename ??
                                                        'photo.jpg'),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: originalUrl.isNotEmpty
                                  ? (isVideoMedia
                                        ? _InlineVideoPlayer(
                                            videoUrl: originalUrl,
                                          )
                                        : Image.network(
                                            originalUrl,
                                            height: 200,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    Container(
                                                      height: 200,
                                                      width: double.infinity,
                                                      color: context
                                                          .colors
                                                          .surfaceAlt,
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        size: 64,
                                                        color: context
                                                            .colors
                                                            .textMuted,
                                                      ),
                                                    ),
                                          ))
                                  : Container(
                                      height: 200,
                                      width: double.infinity,
                                      color: context.colors.surfaceAlt,
                                      child: Icon(
                                        Icons.image,
                                        size: 64,
                                        color: context.colors.textMuted,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Segmentasi AI Header
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.0),
                      child: SectionHeader(title: 'Segmentasi AI'),
                    ),
                    const SizedBox(height: 16),

                    // Segmentasi AI Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: context.colors.borderSubtle,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Foto Overlay AI',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                if (fullImageUrl.isNotEmpty)
                                  InkWell(
                                    onTap: _isDownloadingOverlay
                                        ? null
                                        : () => _downloadOverlayImage(
                                            fullImageUrl ?? "",
                                            isVideo: isVideoMedia,
                                          ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: _isDownloadingOverlay
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppTheme.primaryColor,
                                              ),
                                            )
                                          : const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.download_rounded,
                                                  size: 16,
                                                  color: AppTheme.primaryColor,
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Unduh',
                                                  style: TextStyle(
                                                    color:
                                                        AppTheme.primaryColor,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: fullImageUrl.isNotEmpty
                                  ? (isVideoMedia
                                        ? _InlineVideoPlayer(
                                            videoUrl: fullImageUrl,
                                          )
                                        : Image.network(
                                            fullImageUrl,
                                            height: 200,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    Container(
                                                      height: 200,
                                                      width: double.infinity,
                                                      color: context
                                                          .colors
                                                          .surfaceAlt,
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        size: 64,
                                                        color: context
                                                            .colors
                                                            .textMuted,
                                                      ),
                                                    ),
                                          ))
                                  : Container(
                                      height: 200,
                                      width: double.infinity,
                                      color: context.colors.surfaceAlt,
                                      child: Icon(
                                        Icons.image,
                                        size: 64,
                                        color: context.colors.textMuted,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 16),
                            // Legend Grid
                            GridView.count(
                              crossAxisCount: 3,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: 3.5,
                              children: [
                                _buildLegendItem(
                                  Color(0xFF22c55e),
                                  'Vegetation',
                                ),
                                _buildLegendItem(Color(0xFF00b4d8), 'Sky'),
                                _buildLegendItem(Color(0xFFef4444), 'Vehicles'),
                                _buildLegendItem(Color(0xFF8b5cf6), 'Building'),
                                _buildLegendItem(Color(0xFFf97316), 'Human'),
                                _buildLegendItem(Color(0xFFeab308), 'Sidewalk'),
                                _buildLegendItem(Color(0xFF334155), 'Road'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Proportional Vegetation Index Section
                    _buildUrbanVisualIndexSection(provider),
                    const SizedBox(height: 32),

                    // Skor Prediksi Section
                    _buildSkorPrediksiSection(provider),
                    const SizedBox(height: 32),

                    // Faktor Pengaruh UVI Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'Faktor Pengaruh UVI'),
                          const SizedBox(height: 4),
                          Text(
                            'Kombinasi faktor positif dan negatif berikut membentuk nilai UVI.',
                            style: TextStyle(
                              color: context.colors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ShapCard(
                            isPositive: true,
                            factors: provider.positiveFactors,
                          ),
                          ShapCard(
                            isPositive: false,
                            factors: provider.negativeFactors,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Visual Environment Indicators Section
                    _buildVisualQualityIndex(provider),
                    const SizedBox(height: 32),

                    // Rekomendasi AI Section (Foto Only)
                    if (!_isVideo) ...[
                      _buildRekomendasiAiSection(context, provider),
                      const SizedBox(height: 32),
                    ],

                    // Bottom Buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          ElevatedButton(
                            onPressed: _downloadReport,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Unduh Laporan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.popUntil(
                                context,
                                (route) => route.isFirst,
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppTheme.primaryColor,
                                width: 1.5,
                              ),
                              foregroundColor: AppTheme.primaryColor,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Text(
                              'Kembali ke Beranda',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _downloadReport() async {
    try {
      final image = await _screenshotController.capture(
        delay: const Duration(milliseconds: 10),
      );
      if (image != null) {
        final directory = await getTemporaryDirectory();
        final imagePath = await File(
          '${directory.path}/report_${DateTime.now().millisecondsSinceEpoch}.png',
        ).create();
        await imagePath.writeAsBytes(image);

        await Gal.putImage(imagePath.path);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Laporan berhasil disimpan ke galeri'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan laporan: $e')));
      }
    }
  }

  Future<void> _downloadOverlayImage(String url, {bool isVideo = false}) async {
    if (url.isEmpty) return;

    setState(() {
      _isDownloadingOverlay = true;
    });

    try {
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: false);
        if (!granted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Izin akses galeri ditolak'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      String cleanUrl = url.replaceAll('\\', '/');
      final uri = Uri.parse(Uri.encodeFull(cleanUrl));

      String ext = 'jpg';
      final pathLower = uri.path.toLowerCase();
      if (pathLower.endsWith('.png')) {
        ext = 'png';
      } else if (pathLower.endsWith('.mp4')) {
        ext = 'mp4';
      } else if (pathLower.endsWith('.mov')) {
        ext = 'mov';
      } else if (pathLower.endsWith('.jpeg')) {
        ext = 'jpeg';
      } else if (isVideo) {
        ext = 'mp4';
      }

      final tempDir = await getTemporaryDirectory();
      final savePath =
          '${tempDir.path}/overlay_${DateTime.now().millisecondsSinceEpoch}.$ext';

      final dio = Dio();
      await dio.download(uri.toString(), savePath);

      final isVideoFile = ext == 'mp4' || ext == 'mov' || isVideo;
      if (isVideoFile) {
        await Gal.putVideo(savePath);
      } else {
        await Gal.putImage(savePath);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isVideoFile
                  ? 'Video overlay berhasil disimpan ke galeri'
                  : 'Gambar overlay berhasil disimpan ke galeri',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error downloading overlay image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengunduh overlay: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDownloadingOverlay = false;
        });
      }
    }
  }

  Widget _buildUrbanVisualIndexSection(ResultProvider provider) {
    final num? rawScore = provider.currentPrediction?.uviScore;
    final double uviScore = rawScore?.toDouble() ?? 0.0;

    String uviDisplay = "1";
    if (rawScore != null) {
      if (uviScore % 1 == 0) {
        uviDisplay = uviScore.toInt().toString();
      } else {
        uviDisplay = uviScore.toString();
      }
    }

    String uviCategory = "Sangat rendah";
    Color uviColor = const Color(0xFFC62828);

    if (rawScore == null || uviScore < 0.0) {
      uviCategory = "Sangat rendah";
      uviColor = const Color(0xFFC62828);
    } else if (uviScore < 0.0492) {
      uviCategory = "Rendah";
      uviColor = const Color(0xFFE53935);
    } else if (uviScore < 0.1704) {
      uviCategory = "Cenderung rendah";
      uviColor = const Color(0xFFFF7043);
    } else if (uviScore < 0.2917) {
      uviCategory = "Sedang";
      uviColor = const Color(0xFFFFA000);
    } else if (uviScore < 0.4130) {
      uviCategory = "Cenderung tinggi";
      uviColor = const Color(0xFF4CAF50);
    } else if (uviScore < 0.5343) {
      uviCategory = "Tinggi";
      uviColor = const Color(0xFF00BFA5);
    } else {
      uviCategory = "Sangat tinggi";
      uviColor = AppTheme.primaryColor;
    }

    // Sentence taken from prediction->llm_generate_response->suggestions[0]
    final suggestions =
        provider.currentPrediction?.llmGenerateResponse?.suggestions;
    final String suggestionText =
        (suggestions != null && suggestions.isNotEmpty)
        ? suggestions.first
        : "UVI adalah tingkat visual ruang suatu kota yang memberikan gambaran kualitas visual dari suatu lokasi, nilai ini diperoleh dari pemrosesan gambar jalan menggunakan AI.";

    final lat =
        provider.currentSegmentation?.latitude ??
        widget.video?.latitude ??
        widget.photo?.latitude;
    final lng =
        provider.currentSegmentation?.longitude ??
        widget.video?.longitude ??
        widget.photo?.longitude;
    final String latLngDisplay = (lat != null && lng != null)
        ? "${lat is double ? lat.toStringAsFixed(4) : lat}, ${lng is double ? lng.toStringAsFixed(4) : lng}"
        : "-";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Urban Visual Indicator'),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.borderSubtle),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: uviColor, width: 6),
                      ),
                      alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            uviDisplay,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: uviColor,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.star, color: uviColor, size: 20),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  uviCategory,
                                  style: TextStyle(
                                    color: uviColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            suggestionText,
                            style: TextStyle(
                              fontSize: 12,
                              color: context.colors.textPrimary,
                              height: 1.45,
                            ),
                            maxLines: 6,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Divider(height: 1, color: context.colors.borderSubtle),
                const SizedBox(height: 16),
                Text(
                  'Informasi Lokasi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: context.colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            provider.currentSegmentation?.streetName ??
                                widget.video?.streetName ??
                                widget.photo?.streetName ??
                                '-',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.colors.textPrimary,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: AppTheme.primaryColor,
                            size: 18,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${provider.locationInfo['date'] ?? '-'}\n${provider.locationInfo['time'] ?? '-'}",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.colors.textPrimary,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.explore_outlined,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Lat/Long\n$latLngDisplay",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.colors.textPrimary,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double? _normalizePredictionScore(num? rawScore) {
    if (rawScore == null) return null;
    final double score = rawScore.toDouble();
    if (score < 0.0) return score;
    if (score > 10.0) {
      return score / 100.0;
    } else if (score > 1.0) {
      return score / 10.0;
    }
    return score;
  }

  String _getPredictionCategory(num? rawScore) {
    if (rawScore == null) return 'Sangat Tinggi';
    final double? normScore = _normalizePredictionScore(rawScore);
    if (normScore == null || normScore <= 0.0) {
      return 'Sangat Rendah';
    } else if (normScore < 0.0492) {
      return 'Rendah';
    } else if (normScore < 0.1704) {
      return 'Cenderung Rendah';
    } else if (normScore < 0.2917) {
      return 'Sedang';
    } else if (normScore < 0.4130) {
      return 'Cenderung Tinggi';
    } else if (normScore < 0.5343) {
      return 'Tinggi';
    } else {
      return 'Sangat Tinggi';
    }
  }

  String _formatPredictionScore(num? rawScore, {String fallback = "10.0"}) {
    if (rawScore == null) return fallback;
    final double val = rawScore.toDouble();
    if (val <= 1.0) {
      return val.toStringAsFixed(2);
    }
    return val.toStringAsFixed(1);
  }

  Widget _buildSkorPrediksiSection(ResultProvider provider) {
    final beautyScore = provider.currentPrediction?.beautyScore;
    final safetyScore = provider.currentPrediction?.safetyScore;
    final comfortScore = provider.currentPrediction?.comfortScore;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Skor Prediksi'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ScoreBox(
                  title: 'Beauty',
                  icon: Icons.star_rounded,
                  score: _formatPredictionScore(beautyScore, fallback: "1.00"),
                  category: _getPredictionCategory(beautyScore),
                  bgColor: const Color(0xFFFF3B70),
                  textColor: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ScoreBox(
                  title: 'Safety',
                  icon: Icons.verified_user_rounded,
                  score: _formatPredictionScore(safetyScore, fallback: "10.0"),
                  category: _getPredictionCategory(safetyScore),
                  bgColor: const Color(0xFF00CBA9),
                  textColor: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ScoreBox(
                  title: 'Comfort',
                  icon: Icons.cloud_rounded,
                  score: _formatPredictionScore(comfortScore, fallback: "10.0"),
                  category: _getPredictionCategory(comfortScore),
                  bgColor: const Color(0xFFFF9E1B),
                  textColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVisualQualityIndex(ResultProvider provider) {
    final segResult = provider.currentSegmentation;
    if (segResult == null) return const SizedBox.shrink();

    final double buildingPct =
        (segResult.buildingCoveragePct ?? segResult.buildingPct)?.toDouble() ??
        87.4;
    final double vegetationPct =
        (segResult.greenCoveragePct ?? segResult.vegetationPct)?.toDouble() ??
        76.4;
    final double skyPct =
        (segResult.skyVisibilityPct ?? segResult.skyPct)?.toDouble() ?? 12.0;

    double walkabilityPct = 45.7;
    if (segResult.walkabilityRatio != null) {
      final double ratio = segResult.walkabilityRatio!.toDouble();
      walkabilityPct = ratio <= 1.0 ? ratio * 100 : ratio;
    }

    final double commercialPct = (segResult.signagePct?.toDouble() ?? 0.0) > 0
        ? (segResult.signagePct!.toDouble() +
              (segResult.streetFurniturePct?.toDouble() ?? 0.0))
        : 39.8;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Visual Quality Index'),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.borderSubtle),
            ),
            child: Column(
              children: [
                _buildIndicatorRow(
                  icon: Icons.apartment,
                  title: 'Visibilitas Bangunan',
                  subtitle: 'Tingkat dominasi bangunan terhadap lanskap',
                  percentage: buildingPct,
                ),
                Divider(height: 1, color: context.colors.borderSubtle),
                _buildIndicatorRow(
                  icon: Icons.park_outlined,
                  title: 'Tutupan Vegetasi',
                  subtitle: 'Proporsi area hijau seperti pohon dan taman',
                  percentage: vegetationPct,
                ),
                Divider(height: 1, color: context.colors.borderSubtle),
                _buildIndicatorRow(
                  icon: Icons.wb_sunny_outlined,
                  title: 'Keterbukaan Langit',
                  subtitle: 'Tingkat keterbukaan ruang langit',
                  percentage: skyPct,
                ),
                Divider(height: 1, color: context.colors.borderSubtle),
                _buildIndicatorRow(
                  icon: Icons.directions_walk,
                  title: 'Aksesibilitas Area',
                  subtitle: 'Tingkat kemudahan akses bagi pejalan kaki',
                  percentage: walkabilityPct,
                ),
                Divider(height: 1, color: context.colors.borderSubtle),
                _buildIndicatorRow(
                  icon: Icons.storefront_outlined,
                  title: 'Dominasi Visual',
                  subtitle: 'Tingkat aktivitas komersial di area sekitar',
                  percentage: commercialPct,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required double percentage,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: context.colors.textPrimary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: context.colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: (percentage / 100).clamp(0.0, 1.0),
                  backgroundColor: context.colors.borderSubtle,
                  color: context.colors.textPrimary,
                  strokeWidth: 4,
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    color: context.colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatComparisonUvi(num? rawScore) {
    if (rawScore == null) return '-';
    final double score = rawScore.toDouble();
    return score.toStringAsFixed(2);
  }

  Widget _buildComparisonImage(String url, {required bool isAi}) {
    if (url.isEmpty) {
      return Container(
        color: context.colors.surfaceAlt,
        child: Center(
          child: Icon(
            isAi ? Icons.auto_awesome : Icons.image_outlined,
            size: 48,
            color: context.colors.textMuted,
          ),
        ),
      );
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => Container(
        color: context.colors.surfaceAlt,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isAi ? Icons.auto_awesome : Icons.broken_image,
                size: 36,
                color: context.colors.textMuted,
              ),
              const SizedBox(height: 6),
              Text(
                isAi
                    ? 'Gambar AI belum tersedia'
                    : 'Gambar asli tidak dapat dimuat',
                style: TextStyle(
                  fontSize: 11,
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleFeedbackTap(
    ResultProvider provider,
    String reaction,
  ) async {
    final error = await provider.submitFeedback(reaction);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
      );
    }
  }

  Widget _buildFeedbackButton({
    required IconData icon,
    required int count,
    required bool isSelected,
    required bool isLike,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final Color activeColor = isLike
        ? AppTheme.primaryColor
        : const Color(0xFFEF4444);
    final Color bgColor = isSelected
        ? activeColor.withValues(alpha: 0.12)
        : context.colors.surface;
    final Color borderColor = isSelected
        ? activeColor
        : context.colors.borderSubtle;
    final Color contentColor = isSelected
        ? activeColor
        : context.colors.textSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: contentColor),
              const SizedBox(width: 6),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: contentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRekomendasiAiSection(
    BuildContext context,
    ResultProvider provider,
  ) {
    // Sentence taken from prediction->llm_generate_response->suggestions[0]
    final suggestions =
        provider.currentPrediction?.llmGenerateResponse?.suggestions;
    final String suggestionText =
        (suggestions != null && suggestions.isNotEmpty)
        ? suggestions.first
        : "-";

    // Image URL taken from prediction->llm_generate_response->generated_image_url
    final String? rawGeneratedPath =
        provider.currentPrediction?.llmGenerateResponse?.generatedImageUrl;
    String fullGeneratedUrl = '';
    if (rawGeneratedPath != null && rawGeneratedPath.isNotEmpty) {
      if (rawGeneratedPath.startsWith('http')) {
        fullGeneratedUrl = rawGeneratedPath;
      } else {
        final cleanPath = rawGeneratedPath.startsWith('/')
            ? rawGeneratedPath.substring(1)
            : rawGeneratedPath;
        fullGeneratedUrl =
            'https://auctions-chemicals-latitude-typing.trycloudflare.com/$cleanPath';
      }
    }

    // Infographic URL taken from prediction->llm_infographic_response->infographic_url
    final String? rawInfographicPath =
        provider
            .currentPrediction
            ?.llmInfographicResponse
            ?.infographicPortraitUrl ??
        widget
            .photo
            ?.prediction
            ?.llmInfographicResponse
            ?.infographicPortraitUrl ??
        widget
            .video
            ?.prediction
            ?.llmInfographicResponse
            ?.infographicPortraitUrl;
    String fullInfographicUrl = '';
    if (rawInfographicPath != null && rawInfographicPath.isNotEmpty) {
      if (rawInfographicPath.startsWith('http')) {
        fullInfographicUrl = rawInfographicPath;
      } else {
        final cleanPath = rawInfographicPath.startsWith('/')
            ? rawInfographicPath.substring(1)
            : rawInfographicPath;
        fullInfographicUrl =
            'https://auctions-chemicals-latitude-typing.trycloudflare.com/$cleanPath';
      }
    }

    String? fullImageUrl;
    String? originalUrl;
    fullImageUrl = provider.segmentationResult?.segmentationOverlayUrl;
    originalUrl = provider.segmentationResult?.privacyMaskedUrl;

    if (fullImageUrl == null || fullImageUrl.isEmpty) {
      fullImageUrl = _isVideo
          ? (widget.video?.filePath ?? '')
          : (widget.photo?.filePath ?? '');
    }
    if (fullImageUrl.isNotEmpty && !fullImageUrl.startsWith('http')) {
      const baseUrl =
          'https://auctions-chemicals-latitude-typing.trycloudflare.com';
      fullImageUrl =
          '$baseUrl/${fullImageUrl.startsWith('/') ? fullImageUrl.substring(1) : fullImageUrl}';
    }

    if (originalUrl == null || originalUrl.isEmpty) {
      originalUrl = _isVideo
          ? (widget.video?.filePath ?? '')
          : (widget.photo?.filePath ?? '');
    }
    if (originalUrl.isNotEmpty && !originalUrl.startsWith('http')) {
      final baseUrl = _isVideo
          ? 'https://admin.urbanlens.id/api'
          : 'https://auctions-chemicals-latitude-typing.trycloudflare.com';
      originalUrl =
          '$baseUrl/${originalUrl.startsWith('/') ? originalUrl.substring(1) : originalUrl}';
    }

    final num? rawScoreOld =
        provider.currentPrediction?.uviScore ??
        provider
            .currentPrediction
            ?.llmGenerateResponse
            ?.evaluation
            ?.before
            ?.scores
            ?.uviScore ??
        provider
            .currentPrediction
            ?.llmGenerateResponse
            ?.target
            ?.perceptionPrediction
            ?.uviScore ??
        widget.photo?.prediction?.uviScore ??
        widget.video?.prediction?.uviScore;

    final num? rawScoreNew =
        provider
            .currentPrediction
            ?.llmGenerateResponse
            ?.generatedScores
            ?.uviScore ??
        provider
            .currentPrediction
            ?.llmGenerateResponse
            ?.evaluation
            ?.after
            ?.scores
            ?.uviScore;

    final String fileName = _isVideo
        ? (widget.video?.originalFilename ??
              widget.photo?.originalFilename ??
              'video.mp4')
        : (widget.photo?.originalFilename ??
              widget.video?.originalFilename ??
              'photo.jpg');

    final String streetName =
        (provider.currentSegmentation?.streetName != null &&
            provider.currentSegmentation!.streetName.trim().isNotEmpty)
        ? provider.currentSegmentation!.streetName.trim()
        : ((widget.photo?.streetName != null &&
                  widget.photo!.streetName!.trim().isNotEmpty)
              ? widget.photo!.streetName!.trim()
              : ((widget.video?.streetName != null &&
                        widget.video!.streetName!.trim().isNotEmpty)
                    ? widget.video!.streetName!.trim()
                    : ''));

    final String fileAndLocation = streetName.isNotEmpty
        ? '$fileName · $streetName'
        : fileName;

    final String uviDisplayOld = _formatComparisonUvi(rawScoreOld);
    final String uviDisplayNew = _formatComparisonUvi(rawScoreNew);

    final feedback =
        provider.currentPrediction?.llmGenerateFeedback ??
        widget.photo?.prediction?.llmGenerateFeedback ??
        widget.video?.prediction?.llmGenerateFeedback;
    final String? feedbackPredictionId =
        (feedback?.predictionId != null && feedback!.predictionId!.isNotEmpty)
        ? feedback.predictionId
        : provider.currentPrediction?.id;
    final bool hasPredictionId =
        feedbackPredictionId != null && feedbackPredictionId.isNotEmpty;
    final String? userReaction = feedback?.userReaction?.toLowerCase();
    final int likesCount = feedback?.likesCount ?? 0;
    final int dislikesCount = feedback?.dislikesCount ?? 0;
    final bool isLiked = userReaction == 'like';
    final bool isDisliked = userReaction == 'dislike';
    final bool canLike =
        !provider.isSubmittingFeedback && hasPredictionId && !isLiked;
    final bool canDislike =
        !provider.isSubmittingFeedback && hasPredictionId && !isDisliked;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Rekomendasi AI'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Suggestion row with icon
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.push_pin,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        suggestionText,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.colors.textPrimary,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Top comparison header row: "⇋ Geser untuk membandingkan" & "filename · location"
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.compare_arrows_rounded,
                          size: 16,
                          color: context.colors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Geser untuk membandingkan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fileAndLocation,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.colors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Comparison Slider Container
                Container(
                  height: 240,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.colors.borderSubtle,
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final totalWidth = constraints.maxWidth;
                      final splitX = totalWidth * _comparisonSliderPosition;

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragUpdate: (details) {
                          setState(() {
                            _comparisonSliderPosition =
                                (_comparisonSliderPosition +
                                        details.delta.dx / totalWidth)
                                    .clamp(0.0, 1.0);
                          });
                        },
                        onTapDown: (details) {
                          setState(() {
                            _comparisonSliderPosition =
                                (details.localPosition.dx / totalWidth).clamp(
                                  0.0,
                                  1.0,
                                );
                          });
                        },
                        child: Stack(
                          children: [
                            // 1. Bottom Layer: Sesudah / Konsep AI
                            Positioned.fill(
                              child: _buildComparisonImage(
                                fullGeneratedUrl,
                                isAi: true,
                              ),
                            ),

                            // 2. Top Layer: Sebelum / Foto Awalan (Clipped to splitX)
                            Positioned.fill(
                              child: ClipRect(
                                clipper: _BeforeImageClipper(
                                  _comparisonSliderPosition,
                                ),
                                child: _buildComparisonImage(
                                  originalUrl ?? "",
                                  isAi: false,
                                ),
                              ),
                            ),

                            // 3. Badges on Left (Sebelum & UVI)
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Opacity(
                                opacity: (_comparisonSliderPosition / 0.15)
                                    .clamp(0.0, 1.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF0F172A,
                                        ).withValues(alpha: 0.85),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Sebelum',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (rawScoreOld != null) ...[
                                      const SizedBox(height: 5),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFF0F172A,
                                          ).withValues(alpha: 0.85),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: const Color(
                                              0xFF38BDF8,
                                            ).withValues(alpha: 0.5),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text(
                                              'UVI: ',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              uviDisplayOld,
                                              style: const TextStyle(
                                                color: Color(0xFF38BDF8),
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),

                            // 4. Badges on Right (Sesudah · Konsep AI & UVI)
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Opacity(
                                opacity:
                                    ((1.0 - _comparisonSliderPosition) / 0.15)
                                        .clamp(0.0, 1.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.colors.surface
                                            .withValues(alpha: 0.95),
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.2,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        'Sesudah · Konsep AI',
                                        style: TextStyle(
                                          color: context.colors.textPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (rawScoreNew != null) ...[
                                      const SizedBox(height: 5),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFF0F172A,
                                          ).withValues(alpha: 0.85),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: const Color(
                                              0xFF38BDF8,
                                            ).withValues(alpha: 0.5),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text(
                                              'UVI: ',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              uviDisplayNew,
                                              style: const TextStyle(
                                                color: Color(0xFF38BDF8),
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),

                            // 5. Divider Line
                            Positioned(
                              left: splitX - 1,
                              top: 0,
                              bottom: 0,
                              width: 2,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // 6. Circular Drag Handle in Middle
                            Positioned(
                              left: splitX - 18,
                              top: (240 - 36) / 2,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.chevron_left_rounded,
                                      size: 16,
                                      color: Color(0xFF334155),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: Color(0xFF334155),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),

                // Bottom actions row: "Lihat foto asli" - ⇋ - "Lihat konsep AI"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setState(() {
                            _comparisonSliderPosition = 1.0;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Text(
                            'Lihat foto asli',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _comparisonSliderPosition >= 0.8
                                  ? AppTheme.primaryColor
                                  : context.colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          setState(() {
                            if (_comparisonSliderPosition == 0.5) {
                              _comparisonSliderPosition = 1.0;
                            } else if (_comparisonSliderPosition == 1.0) {
                              _comparisonSliderPosition = 0.0;
                            } else {
                              _comparisonSliderPosition = 0.5;
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: context.colors.surfaceAlt,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.swap_horiz_rounded,
                            size: 18,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setState(() {
                            _comparisonSliderPosition = 0.0;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Text(
                            'Lihat konsep AI',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _comparisonSliderPosition <= 0.2
                                  ? AppTheme.primaryColor
                                  : context.colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Image caption
                Text(
                  'Simulasi perbaikan koridor jalan dengan penambahan pohon peneduh dan pelebaran trotoar ramah pejalan kaki.',
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Like & Dislike Rating Row for AI Photo
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.colors.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Penilaian visualisasi AI',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ),
                      if (provider.isSubmittingFeedback) ...[
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                      ],
                      _buildFeedbackButton(
                        icon: isLiked
                            ? Icons.thumb_up_alt_rounded
                            : Icons.thumb_up_off_alt_rounded,
                        count: likesCount,
                        isSelected: isLiked,
                        isLike: true,
                        enabled: canLike,
                        onTap: () => _handleFeedbackTap(provider, 'like'),
                      ),
                      const SizedBox(width: 8),
                      _buildFeedbackButton(
                        icon: isDisliked
                            ? Icons.thumb_down_alt_rounded
                            : Icons.thumb_down_off_alt_rounded,
                        count: dislikesCount,
                        isSelected: isDisliked,
                        isLike: false,
                        enabled: canDislike,
                        onTap: () => _handleFeedbackTap(provider, 'dislike'),
                      ),
                    ],
                  ),
                ),

                // Infographic section
                if (fullInfographicUrl.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Infografis Rekomendasi AI',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => Dialog(
                          backgroundColor: Colors.black.withValues(alpha: 0.9),
                          insetPadding: const EdgeInsets.all(12),
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              InteractiveViewer(
                                minScale: 0.5,
                                maxScale: 4.0,
                                child: Center(
                                  child: Image.network(
                                    fullInfographicUrl,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.colors.borderSubtle),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Image.network(
                            fullInfographicUrl,
                            width: double.infinity,
                            fit: BoxFit.fitWidth,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  height: 180,
                                  width: double.infinity,
                                  color: context.colors.surfaceAlt,
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.image_not_supported_outlined,
                                          size: 40,
                                          color: context.colors.textMuted,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Infografis tidak dapat dimuat',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: context.colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                          ),
                          Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.fullscreen_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Ketuk untuk perbesar',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Button "Lihat Rekomendasi AI"
                OutlinedButton(
                  onPressed: () => _showAdviceModal(context, provider),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    side: BorderSide(color: context.colors.textMuted),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Lihat Rekomendasi AI',
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAdviceModal(BuildContext context, ResultProvider provider) {
    final advice = provider.currentSegmentation?.llmAdviceResponse?.advice;
    final suggestions =
        provider.currentPrediction?.llmGenerateResponse?.suggestions ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.colors.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Rekomendasi & Analisis AI',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: context.colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (advice?.diagnosis != null &&
                      advice!.diagnosis!.isNotEmpty) ...[
                    Text(
                      'Diagnosis',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      advice.diagnosis!,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.colors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                  ],

                  if (advice != null && advice.rekomendasi.isNotEmpty) ...[
                    Text(
                      'Tindakan Rekomendasi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...advice.rekomendasi.map((item) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.teal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.teal.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    item.peran
                                        .replaceAll('_', ' ')
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (item.prioritas != null)
                                  Text(
                                    'Prioritas ${item.prioritas}',
                                    style: TextStyle(
                                      color: context.colors.textSecondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.tindakan,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: context.colors.textPrimary,
                              ),
                            ),
                            if (item.dampak != null &&
                                item.dampak!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Dampak: ${item.dampak}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.teal,
                                ),
                              ),
                            ],
                            if (item.standar != null &&
                                item.standar!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Standar: ${item.standar}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                  ],

                  if (suggestions.isNotEmpty) ...[
                    Text(
                      'Saran Perbaikan Visual',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...suggestions.map((sug) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '• ',
                              style: TextStyle(
                                color: AppTheme.primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                sug,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: context.colors.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                  ],

                  if (advice?.caveat != null && advice!.caveat!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.amber.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 18,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? context.colors.warning
                                : Colors.amber.shade900,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              advice.caveat!,
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? context.colors.warning
                                    : Colors.amber.shade900,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: context.colors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _InlineVideoPlayer extends StatefulWidget {
  final String videoUrl;
  const _InlineVideoPlayer({required this.videoUrl});

  @override
  State<_InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<_InlineVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    String cleanUrl = widget.videoUrl.replaceAll('\\', '/');
    _controller =
        VideoPlayerController.networkUrl(Uri.parse(Uri.encodeFull(cleanUrl)))
          ..initialize()
              .then((_) {
                if (mounted) {
                  setState(() {
                    _isInitialized = true;
                  });
                  _controller.setVolume(0.0);
                  _controller.setLooping(true);
                  _controller.play();
                }
              })
              .catchError((e) {
                debugPrint("Error loading inline video: $e");
              });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        height: 220,
        width: double.infinity,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        ),
      );
    }
    return GestureDetector(
      onTap: () {
        setState(() {
          _controller.value.isPlaying
              ? _controller.pause()
              : _controller.play();
        });
      },
      child: Container(
        height: 220,
        width: double.infinity,
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            ),
            if (!_controller.value.isPlaying)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            Positioned(
              bottom: 8,
              right: 8,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _controller.setVolume(
                      _controller.value.volume > 0 ? 0.0 : 1.0,
                    );
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _controller.value.volume > 0
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BeforeImageClipper extends CustomClipper<Rect> {
  final double fraction;

  _BeforeImageClipper(this.fraction);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * fraction, size.height);
  }

  @override
  bool shouldReclip(_BeforeImageClipper oldClipper) {
    return oldClipper.fraction != fraction;
  }
}
