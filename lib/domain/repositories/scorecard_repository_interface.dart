import '../entities/company_scorecard.dart';

abstract class ScorecardRepositoryInterface {
  Future<List<CompanyScorecard>> getAllScorecards();

  Future<CompanyScorecard?> getScorecardForCompany(String companyName);

  Future<CompanyScorecard> saveScorecard(CompanyScorecard scorecard);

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
  });
}
