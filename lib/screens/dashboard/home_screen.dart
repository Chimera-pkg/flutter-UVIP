import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:uvip/core/theme/app_theme.dart';
import 'package:uvip/providers/home_provider.dart';
import 'package:uvip/providers/auth_provider.dart';
import 'package:uvip/providers/project_provider.dart';
import 'package:uvip/providers/map_provider.dart';
import 'package:uvip/screens/project/project_list_screen.dart';
import 'package:uvip/screens/upload/upload_screen.dart';
import 'package:uvip/providers/theme_provider.dart';
import 'package:uvip/widgets/common/brand_logo.dart';
import 'package:uvip/widgets/summary_card.dart';
import 'package:uvip/widgets/survey_item_tile.dart';
import 'package:uvip/widgets/common/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize providers after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final projectProvider = Provider.of<ProjectProvider>(
        context,
        listen: false,
      );
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
      final mapProvider = Provider.of<MapProvider>(context, listen: false);

      // Set the project provider reference in home provider
      homeProvider.setProjectProvider(projectProvider);

      // Fetch projects to populate the dashboard
      projectProvider.fetchProjects();

      // Fetch home dashboard summary scores
      homeProvider.fetchHomeDashboard();

      // Ambil lokasi terkini saat membuka HomeScreen
      mapProvider.determinePosition();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Consumer3<HomeProvider, AuthProvider, ProjectProvider>(
          builder: (context, provider, authProvider, projectProvider, child) {
            return RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  provider.fetchHomeDashboard(),
                  projectProvider.fetchProjects(),
                  Provider.of<MapProvider>(
                    context,
                    listen: false,
                  ).determinePosition(),
                ]);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Custom Header
                    _buildHeader(context),
                    // const SizedBox(height: 16),

                    // Welcome Texts
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang, ${authProvider.user?.name ?? 'User'}',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: context.colors.textPrimary,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Berikut ringkasan survei Anda hari ini.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Main Chart Card
                    _buildChartCard(context, provider),

                    const SizedBox(height: 16),

                    // UVI Average Score below chart
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 10.0,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(color: context.colors.borderSubtle),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? 0.4
                                    : 0.03,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Rata-rata UVI',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: context.colors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              provider.rataRataUvi,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: context.colors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: provider.uviStatusColor.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: provider.uviStatusColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Text(
                                provider.uviStatus,
                                style: TextStyle(
                                  color: provider.uviStatusColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Summary Cards Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              icon:
                                  Icons.verified_user_rounded, // Shield approx
                              iconColor: Colors.white,
                              iconBgColor: Colors.lightGreen,
                              title: 'Safety Score',
                              score: provider.safetyScore,
                              status: provider.safetyStatus,
                              statusColor: provider.safetyStatusColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryCard(
                              icon: Icons.star_rounded, // Star approx
                              iconColor: Colors.white,
                              iconBgColor: Colors.pinkAccent.shade100,
                              title: 'Beauty Score',
                              score: provider.beautyScore,
                              status: provider.beautyStatus,
                              statusColor: provider.beautyStatusColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryCard(
                              icon: Icons.cloud_rounded, // Cloud approx
                              iconColor: Colors.white,
                              iconBgColor: Colors.orange.shade300,
                              title: 'Comfort Score',
                              score: provider.comfortScore,
                              status: provider.comfortStatus,
                              statusColor: provider.comfortStatusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // lanjutkat misi banner
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Consumer<ProjectProvider>(
                        builder: (context, projectProvider, child) {
                          final lastProject = projectProvider
                              .getLastOpenedProject();
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20.0),
                            decoration: BoxDecoration(
                              color: AppTheme.secondaryColor, // Navy blue
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Lanjutkan Misi Upload',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Unggah Foto dan Video Kota',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: lastProject != null
                                          ? () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      UploadScreen(
                                                        // project: lastProject,
                                                        projectId:
                                                            lastProject.id,
                                                      ),
                                                ),
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: AppTheme.primaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 10,
                                        ),
                                      ),
                                      child: const Icon(Icons.arrow_forward),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Survei Terbaru Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: SectionHeader(
                        title: 'Hasil Survei Terbaru',
                        actionText: 'Lihat Semua',
                        onActionPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProjectListScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Survei List
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.recentSurveys.length,
                        itemBuilder: (context, index) {
                          final survey = provider.recentSurveys[index];
                          return SurveyItemTile(
                            title: survey.title,
                            subtitle: survey.subtitle,
                            uviScore: survey.uviScore,
                            time: survey.time,
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 100), // padding for bottom nav
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Row(
        children: [
          BrandLogo(width: 168, dark: isDark),
          const Spacer(),
          IconButton(
            onPressed: () => themeProvider.toggleFrom(
              Theme.of(context).brightness,
            ),
            tooltip: isDark ? 'Mode terang' : 'Mode gelap',
            style: IconButton.styleFrom(
              backgroundColor: context.colors.surfaceAlt,
              foregroundColor: context.colors.textPrimary,
              side: BorderSide(color: context.colors.borderSubtle),
            ),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(BuildContext context, HomeProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.9), // Dark teal
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Survei',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${provider.totalSurvei}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          '+16%',
                          style: TextStyle(
                            color: Colors.yellowAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Chart Area
            SizedBox(
              height: 150,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 50,
                    getDrawingHorizontalLine: (value) {
                      return const FlLine(
                        color: Colors.white24,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 50,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final days = [
                            'Monday',
                            'Tuesday',
                            'Wednesday',
                            'Thursday',
                            'Friday',
                          ];
                          if (value.toInt() >= 0 &&
                              value.toInt() < days.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                days[value.toInt()],
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 4,
                  minY: 0,
                  maxY: 150,
                  lineBarsData: [
                    LineChartBarData(
                      spots: provider.chartData
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: false,
                      color: Colors.yellowAccent,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.yellowAccent.withValues(alpha: 0.3),
                            Colors.yellowAccent.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (touchedSpot) => Colors.black87,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            spot.y.toString(),
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList();
                      },
                    ),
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
