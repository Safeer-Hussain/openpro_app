import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_tables.dart';
import '../../domain/entities/portfolio_project.dart';
import '../../domain/repositories/portfolio_repository_interface.dart';

class PortfolioRepository implements PortfolioRepositoryInterface {
  final AppDatabase database;

  PortfolioRepository({required this.database});

  @override
  Future<List<PortfolioProject>> getProjects({
    String? userId = AppConstants.defaultUserId,
  }) async {
    final db = await database.database;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (userId != null && userId.isNotEmpty) {
      whereClauses.add('user_id = ?');
      whereArgs.add(userId);
    }

    final results = await db.query(
      DatabaseTables.portfolioProjects,
      where: whereClauses.isNotEmpty ? whereClauses.join(' AND ') : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'created_at DESC',
    );

    return results.map((map) => PortfolioProject.fromMap(map)).toList();
  }

  @override
  Future<PortfolioProject> saveProject(PortfolioProject project) async {
    final db = await database.database;
    await db.insert(
      DatabaseTables.portfolioProjects,
      project.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return project;
  }

  @override
  Future<void> deleteProject(String projectId) async {
    final db = await database.database;
    await db.delete(
      DatabaseTables.portfolioProjects,
      where: 'id = ?',
      whereArgs: [projectId],
    );
  }
}
