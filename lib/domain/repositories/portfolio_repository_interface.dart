import '../entities/portfolio_project.dart';

abstract class PortfolioRepositoryInterface {
  Future<List<PortfolioProject>> getProjects({String? userId});

  Future<PortfolioProject> saveProject(PortfolioProject project);

  Future<void> deleteProject(String projectId);
}
