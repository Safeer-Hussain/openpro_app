import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../domain/entities/portfolio_project.dart';
import '../../../domain/repositories/portfolio_repository_interface.dart';

class PortfolioViewModel extends ChangeNotifier {
  final PortfolioRepositoryInterface repository;

  PortfolioViewModel({required this.repository}) {
    loadProjects();
  }

  List<PortfolioProject> _projects = [];
  bool _isLoading = false;
  String? _errorMessage;
  PortfolioCategory? _selectedCategory;

  List<PortfolioProject> get projects => List.unmodifiable(_projects);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PortfolioCategory? get selectedCategory => _selectedCategory;

  List<PortfolioProject> get filteredProjects {
    if (_selectedCategory == null) return _projects;
    return _projects.where((p) => p.category == _selectedCategory).toList();
  }

  int countForCategory(PortfolioCategory? category) {
    if (category == null) return _projects.length;
    return _projects.where((p) => p.category == category).length;
  }

  Future<void> loadProjects({
    String? userId = AppConstants.defaultUserId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _projects = await repository.getProjects(userId: userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(PortfolioCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Future<PortfolioProject> addProject({
    required String title,
    required String description,
    required PortfolioCategory category,
    required List<String> techStack,
    required String repositoryUrl,
    String liveDemoUrl = '',
    required String architectureSummary,
    required List<String> architectureNodes,
    String impactMetric = 'Production Ready',
    String? mediaAsset,
    String userId = AppConstants.defaultUserId,
  }) async {
    final newProject = PortfolioProject(
      id: 'port_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      techStack: techStack,
      repositoryUrl: repositoryUrl.trim(),
      liveDemoUrl: liveDemoUrl.trim(),
      architectureSummary: architectureSummary.trim(),
      architectureNodes: architectureNodes,
      mediaAsset: mediaAsset ?? _defaultAssetForCategory(category),
      impactMetric: impactMetric.trim().isEmpty
          ? 'Production Ready'
          : impactMetric.trim(),
      starsCount: 1,
      createdAt: DateTime.now(),
    );

    _projects = [newProject, ..._projects];
    notifyListeners();

    try {
      await repository.saveProject(newProject);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }

    return newProject;
  }

  Future<void> updateProject(PortfolioProject updated) async {
    final index = _projects.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;

    final previous = _projects[index];
    final nextList = List<PortfolioProject>.from(_projects);
    nextList[index] = updated;
    _projects = nextList;
    notifyListeners();

    try {
      await repository.saveProject(updated);
    } catch (e) {
      final rollbackList = List<PortfolioProject>.from(_projects);
      rollbackList[index] = previous;
      _projects = rollbackList;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteProject(String projectId) async {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index == -1) return;

    final removed = _projects[index];
    final nextList = List<PortfolioProject>.from(_projects)..removeAt(index);
    _projects = nextList;
    notifyListeners();

    try {
      await repository.deleteProject(projectId);
    } catch (e) {
      final rollbackList = List<PortfolioProject>.from(_projects)
        ..insert(index, removed);
      _projects = rollbackList;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  static String _defaultAssetForCategory(PortfolioCategory category) {
    switch (category) {
      case PortfolioCategory.architecture:
        return AssetPaths.flutterArchitectsCover;
      case PortfolioCategory.mobileApp:
        return AssetPaths.cloudDevopsCover;
      case PortfolioCategory.aiEngine:
        return AssetPaths.aiLlmCover;
      case PortfolioCategory.openSource:
        return AssetPaths.fintechLeadersCover;
    }
  }

  static bool isValidUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }
}
