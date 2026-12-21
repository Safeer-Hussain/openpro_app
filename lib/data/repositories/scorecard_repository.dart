import 'package:sqflite/sqflite.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_tables.dart';
import '../../domain/entities/company_scorecard.dart';
import '../../domain/repositories/scorecard_repository_interface.dart';

class ScorecardRepository implements ScorecardRepositoryInterface {
  final AppDatabase database;

  ScorecardRepository({required this.database});

  @override
  Future<List<CompanyScorecard>> getAllScorecards() async {
    final db = await database.database;
    final maps = await db.query(
      DatabaseTables.companyScorecards,
      orderBy: 'verified_review_count DESC',
    );
    return maps.map(CompanyScorecard.fromMap).toList();
  }

  @override
  Future<CompanyScorecard?> getScorecardForCompany(String companyName) async {
    final db = await database.database;
    final maps = await db.query(
      DatabaseTables.companyScorecards,
      where: 'LOWER(company_name) = ?',
      whereArgs: [companyName.toLowerCase().trim()],
      limit: 1,
    );
    if (maps.isEmpty) {
      return CompanyScorecard.forCompany(companyName);
    }
    return CompanyScorecard.fromMap(maps.first);
  }

  @override
  Future<CompanyScorecard> saveScorecard(CompanyScorecard scorecard) async {
    final db = await database.database;
    await db.insert(
      DatabaseTables.companyScorecards,
      scorecard.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return scorecard;
  }

  @override
  Future<CompanyScorecard> submitReview({
    required String companyName,
    required String reviewerRole,
    required String tenureLabel,
    required double velocityRating,
    required double mentorshipRating,
    required double workLifeRating,
    required double techStackRating,
    required double remoteRating,
    required double compensationRating,
    required String pros,
    required String tradeoffs,
  }) async {
    final existing =
        await getScorecardForCompany(companyName) ??
        CompanyScorecard.forCompany(companyName);

    final updated = existing.withAddedReview(
      reviewerRole: reviewerRole,
      tenureLabel: tenureLabel,
      velocityRating: velocityRating,
      mentorshipRating: mentorshipRating,
      workLifeRating: workLifeRating,
      techStackRating: techStackRating,
      remoteRating: remoteRating,
      compensationRating: compensationRating,
      pros: pros,
      tradeoffs: tradeoffs,
    );

    return saveScorecard(updated);
  }
}
