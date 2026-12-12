import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uvip/core/theme/app_theme.dart';
import 'package:uvip/main.dart';
import 'package:uvip/models/project_model.dart';
import 'package:uvip/providers/project_provider.dart';
import 'package:uvip/providers/upload_provider.dart';
import 'package:uvip/screens/project/create_project_bottom_sheet.dart';
import 'package:uvip/screens/upload/upload_screen.dart';
import 'package:uvip/widgets/project_card.dart';

class ProjectListScreen extends StatefulWidget {
  final bool isActive;

  const ProjectListScreen({super.key, this.isActive = true});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _CustomMenuDivider extends PopupMenuEntry<Never> {
  const _CustomMenuDivider();

  @override
  final double height = 1.0;

  @override
  bool represents(void value) => false;

  @override
  State<_CustomMenuDivider> createState() => _CustomMenuDividerState();
}

class _CustomMenuDividerState extends State<_CustomMenuDivider> {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: context.colors.borderSubtle,
    );
  }
}

class _ProjectListScreenState extends State<ProjectListScreen> with RouteAware {
  final ScrollController _scrollController = ScrollController();
  bool _isGridView = false;
  bool _isAscending = false;

  void _getProjects({bool refreshUploads = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = Provider.of<ProjectProvider>(context, listen: false);
        provider.fetchProjects(
          isRefresh: provider.projects.isNotEmpty,
          withUploadDates: true,
          refreshUploads: refreshUploads,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.isActive) {
      _getProjects();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didUpdateWidget(covariant ProjectListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _getProjects();
    }
  }

  @override
  void didPush() {
    _getProjects(refreshUploads: true);
  }

  @override
  void didPopNext() {
    _getProjects(refreshUploads: true);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      if (!provider.isFetchingMore) {
        provider.fetchProjects(isLoadMore: true);
      }
    }
  }

  Future<void> _createProject() async {
    final result = await showCreateProjectBottomSheet(context);
    if (result != null && mounted) {
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      await provider.fetchProjects(
        withUploadDates: true,
        refreshUploads: true,
      );
    }
  }

  Future<void> _editProject(ProjectModel project) async {
    final result = await showCreateProjectBottomSheet(
      context,
      project: project,
    );
    if (result != null && mounted) {
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      await provider.fetchProjects(
        withUploadDates: true,
        refreshUploads: true,
      );
    }
  }

  Future<void> _deleteProject(String projectId, String projectName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Project'),
        content: Text(
          'Apakah Anda yakin ingin menghapus project "$projectName"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      await provider.deleteProject(projectId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Project berhasil dihapus'),
            backgroundColor: context.colors.success,
          ),
        );
      }
    }
  }

  Future<void> _openProject(ProjectModel project) async {
    final uploadProvider = Provider.of<UploadProvider>(context, listen: false);
    uploadProvider.setCurrentProjectId(project.id);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UploadScreen(
          projectId: project.id,
          project: project,
          initialTab: 0,
        ),
      ),
    );

    if (mounted) {
      _getProjects(refreshUploads: true);
    }
  }

  void _showProjectDropdown(
    BuildContext? buttonContext,
    ProjectModel project,
  ) async {
    RelativeRect position;
    if (buttonContext != null) {
      final RenderBox? button = buttonContext.findRenderObject() as RenderBox?;
      final RenderBox? overlay =
          Overlay.of(context).context.findRenderObject() as RenderBox?;
      if (button != null && overlay != null) {
        final buttonTopLeft = button.localToGlobal(
          Offset.zero,
          ancestor: overlay,
        );
        final buttonBottomRight = button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        );
        position = RelativeRect.fromRect(
          Rect.fromPoints(
            Offset(buttonTopLeft.dx, buttonBottomRight.dy),
            buttonBottomRight,
          ),
          Offset.zero & overlay.size,
        );
      } else {
        position = const RelativeRect.fromLTRB(100, 200, 20, 0);
      }
    } else {
      position = const RelativeRect.fromLTRB(100, 200, 20, 0);
    }

    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: context.colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: context.colors.borderSubtle, width: 1),
      ),
      constraints: const BoxConstraints(minWidth: 175, maxWidth: 220),
      items: [
        PopupMenuItem<String>(
          value: 'open',
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Icon(
                Icons.folder_open_outlined,
                color: context.colors.textPrimary,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Buka proyek',
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const _CustomMenuDivider(),
        PopupMenuItem<String>(
          value: 'edit',
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Icon(
                Icons.edit_outlined,
                color: context.colors.textPrimary,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Edit proyek',
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const _CustomMenuDivider(),
        PopupMenuItem<String>(
          value: 'delete',
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Icon(
                Icons.delete_outline_rounded,
                color: context.colors.danger,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Hapus proyek',
                  style: TextStyle(
                    color: context.colors.danger,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == 'open') {
      _openProject(project);
    } else if (selected == 'edit') {
      _editProject(project);
    } else if (selected == 'delete') {
      _deleteProject(project.id, project.name);
    }
  }

  /// Tanggal acuan urutan: upload media terakhir, fallback ke tanggal dibuat.
  DateTime _sortDate(ProjectModel project) {
    final upload = DateTime.tryParse(project.lastUploadAt ?? '');
    if (upload != null) return upload;
    return DateTime.tryParse(project.createdAt) ?? DateTime(1970);
  }

  List<ProjectModel> _getSortedProjects(List<ProjectModel> projects) {
    final list = List<ProjectModel>.from(projects);
    list.sort((a, b) {
      final dateA = _sortDate(a);
      final dateB = _sortDate(b);
      final cmp = _isAscending
          ? dateA.compareTo(dateB)
          : dateB.compareTo(dateA);
      // Tiebreaker agar urutan stabil antar refresh.
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        title: Text(
          'Projects',
          style: TextStyle(
            color: context.colors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<ProjectProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.projects.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.projects.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => provider.fetchProjects(
        isRefresh: true,
        withUploadDates: true,
        refreshUploads: true,
      ),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: context.colors.danger,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              provider.errorMessage!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: context.colors.danger),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () => provider.fetchProjects(withUploadDates: true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Coba Lagi',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (provider.projects.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => provider.fetchProjects(
        isRefresh: true,
        withUploadDates: true,
        refreshUploads: true,
      ),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 80,
                            color: context.colors.textMuted,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada project',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: context.colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Mulai dengan membuat project baru',
                            style: TextStyle(
                              fontSize: 14,
                              color: context.colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final sortedProjects = _getSortedProjects(provider.projects);

          return RefreshIndicator(
            onRefresh: () => provider.fetchProjects(
        isRefresh: true,
        withUploadDates: true,
        refreshUploads: true,
      ),
            child: Column(
              children: [
                // Subheader: "Latest" sort indicator & Grid/List view toggle
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Latest sort button
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isAscending = !_isAscending;
                          });
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _isAscending
                                    ? 'Terlama diunggah'
                                    : 'Terbaru diunggah',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: context.colors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: context.colors.textPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _isAscending
                                      ? Icons.arrow_upward_rounded
                                      : Icons.arrow_downward_rounded,
                                  color: context.colors.surface,
                                  size: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Grid / List toggle button
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: context.colors.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.colors.borderSubtle),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          splashRadius: 20,
                          icon: Icon(
                            _isGridView
                                ? Icons.view_list_rounded
                                : Icons.grid_view_outlined,
                            size: 20,
                            color: context.colors.textSecondary,
                          ),
                          onPressed: () {
                            setState(() {
                              _isGridView = !_isGridView;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Projects Content (List or Grid)
                Expanded(
                  child: _isGridView
                      ? _buildGridView(sortedProjects, provider.isFetchingMore)
                      : _buildListView(sortedProjects, provider.isFetchingMore),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createProject,
        backgroundColor: AppTheme.primaryColor,
        elevation: 3,
        highlightElevation: 5,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add, color: Colors.white, size: 22),
        label: const Text(
          'Project',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildListView(List<ProjectModel> projects, bool isFetchingMore) {
    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
      itemCount: projects.length + (isFetchingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == projects.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final project = projects[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: ProjectCard(
            project: project,
            onTap: () => _openProject(project),
            onDelete: () => _deleteProject(project.id, project.name),
            onMorePressed: (btnContext) =>
                _showProjectDropdown(btnContext, project),
          ),
        );
      },
    );
  }

  Widget _buildGridView(List<ProjectModel> projects, bool isFetchingMore) {
    return GridView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.82,
      ),
      itemCount: projects.length + (isFetchingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == projects.length) {
          return const Center(child: CircularProgressIndicator());
        }

        final project = projects[index];
        return _buildGridCard(project);
      },
    );
  }

  Widget _buildGridCard(ProjectModel project) {
    final fileCount = project.photoCount + project.videoCount;

    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _openProject(project),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: Theme.of(context).brightness == Brightness.dark
                      ? 0.4
                      : 0.03,
                ),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: _buildGridThumbnail(project),
                  ),
                ),
              ),
              // Info
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$fileCount files',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Builder(
                      builder: (btnContext) {
                        return IconButton(
                          icon: const Icon(Icons.more_horiz),
                          color: colors.textSecondary,
                          iconSize: 20,
                          splashRadius: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () =>
                              _showProjectDropdown(btnContext, project),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridThumbnail(ProjectModel project) {
    final url = project.projectAvatar ?? project.thumbnailUrl;
    if (url != null && url.isNotEmpty) {
      String fullUrl = url.replaceAll('\\', '/');
      if (!fullUrl.startsWith('http')) {
        const baseUrl = 'https://admin.urbanlens.id/api';
        fullUrl =
            '$baseUrl/${fullUrl.startsWith('/') ? fullUrl.substring(1) : fullUrl}';
      }
      return Image.network(
        fullUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallbackGridThumbnail(),
      );
    }
    return _fallbackGridThumbnail();
  }

  Widget _fallbackGridThumbnail() {
    return Image.asset(
      'assets/empty_project.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: context.colors.surfaceAlt,
        child: Center(
          child: Icon(
            Icons.streetview,
            color: context.colors.textMuted,
            size: 26,
          ),
        ),
      ),
    );
  }
}
