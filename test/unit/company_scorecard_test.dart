import 'package:flutter_test/flutter_test.dart';
import 'package:open_pro/domain/entities/company_scorecard.dart';
import 'package:open_pro/presentation/jobs/viewmodels/company_scorecard_viewmodel.dart';

import '../helpers/mock_repositories.dart';

void main() {
  group('ScorecardDimension & DimensionRating Tests', () {
    test('Exposes exact 5 core dimensions with valid labels and parsing', () {
      expect(ScorecardDimension.values.length, equals(5));
      expect(
        ScorecardDimension.engineeringVelocity.label,
        equals('Engineering Velocity'),
      );
      expect(ScorecardDimension.mentorship.label, equals('Mentorship'));
      expect(
        ScorecardDimension.workLifeBalance.label,
        equals('Work-Life Balance'),
      );
      expect(
        ScorecardDimension.techStackModernity.label,
        equals('Tech Stack Modernity'),
      );
      expect(
        ScorecardDimension.remoteFlexibility.label,
        equals('Remote Flexibility'),
      );

      expect(
        ScorecardDimension.fromString('Work-Life Balance'),
        equals(ScorecardDimension.workLifeBalance),
      );
      expect(
        ScorecardDimension.fromString('techStackModernity'),
        equals(ScorecardDimension.techStackModernity),
      );
      expect(
        ScorecardDimension.fromString('unknown'),
        equals(ScorecardDimension.engineeringVelocity),
      );
    });

    test('Clamps score on 5-point scale and normalizes progress ratio', () {
      const high = DimensionRating(
        dimension: ScorecardDimension.engineeringVelocity,
        score: 6.4,
      );
      expect(high.clampedScore, equals(5.0));
      expect(high.normalizedProgress, equals(1.0));
      expect(high.formattedScore, equals('5.0'));

      const low = DimensionRating(
        dimension: ScorecardDimension.mentorship,
        score: -1.2,
      );
      expect(low.clampedScore, equals(0.0));
      expect(low.normalizedProgress, equals(0.0));

      const mid = DimensionRating(
        dimension: ScorecardDimension.workLifeBalance,
        score: 4.0,
      );
      expect(mid.clampedScore, equals(4.0));
      expect(mid.normalizedProgress, closeTo(0.8, 0.001));
      expect(mid.formattedScore, equals('4.0'));
    });
  });

  group('CompanyScorecard Entity Tests', () {
    test('Computes overall rating, culture tier, and 5-dimension breakdown accurately', () {
      final now = DateTime.now();
      final scorecard = CompanyScorecard(
        id: 'score_test',
        companyName: 'Apex Engineering',
        industry: 'Distributed Systems',
        verifiedReviewCount: 50,
        compensationSatisfaction: 4.6,
        engineeringVelocity: 4.8,
        mentorship: 4.4,
        workLifeBalance: 4.6,
        techStackModernity: 4.9,
        remoteFlexibility: 4.8,
        recommendToFriendPercent: 92,
        ceoApprovalPercent: 94,
        cultureHighlights: const ['Async First', 'High Ownership'],
        reviews: [
          VerifiedEmployeeReview(
            id: 'rev_1',
            companyName: 'Apex Engineering',
            reviewerRole: 'Staff Engineer',
            tenureLabel: '3 years',
            rating: 4.8,
            pros: 'Fast CI pipeline and strong mentoring culture.',
            tradeoffs: 'Fast-paced roadmap.',
            createdAt: now,
          ),
        ],
        updatedAt: now,
      );

      // Mean of (4.8 + 4.4 + 4.6 + 4.9 + 4.8) / 5 = 23.5 / 5 = 4.7
      expect(scorecard.overallRating, equals(4.7));
      expect(scorecard.formattedOverallRating, equals('4.7'));
      expect(scorecard.formattedCompensationRating, equals('4.6'));
      expect(scorecard.cultureTier, equals('Top Engineering Culture'));

      final breakdown = scorecard.dimensionBreakdown;
      expect(breakdown.length, equals(5));
      expect(
        breakdown.map((d) => d.dimension).toList(),
        equals([
          ScorecardDimension.engineeringVelocity,
          ScorecardDimension.mentorship,
          ScorecardDimension.workLifeBalance,
          ScorecardDimension.techStackModernity,
          ScorecardDimension.remoteFlexibility,
        ]),
      );
      expect(breakdown[3].score, equals(4.9));
      expect(breakdown[3].normalizedProgress, closeTo(0.98, 0.001));
    });

    test(
      'Supports toMap / fromMap serialization and copyWith immutability',
      () {
        final original = CompanyScorecard.forCompany('CloudScale Global');
        final map = original.toMap();

        expect(map['company_name'], equals('CloudScale Global'));
        expect(map['verified_review_count'], equals(142));

        final restored = CompanyScorecard.fromMap(map);
        expect(restored.id, equals(original.id));
        expect(restored.companyName, equals(original.companyName));
        expect(restored.overallRating, equals(original.overallRating));
        expect(
          restored.dimensionBreakdown.length,
          equals(original.dimensionBreakdown.length),
        );
        expect(restored.reviews.length, equals(original.reviews.length));
        expect(
          restored.reviews.first.reviewerRole,
          equals(original.reviews.first.reviewerRole),
        );

        final updated = original.copyWith(workLifeBalance: 3.2);
        expect(updated.workLifeBalance, equals(3.2));
        expect(original.workLifeBalance, equals(4.6));
      },
    );

    test(
      'withAddedReview recalculates weighted averages and prepends review',
      () {
        final now = DateTime.now();
        final baseline = CompanyScorecard(
          id: 'score_base',
          companyName: 'TestCo',
          industry: 'Software',
          verifiedReviewCount: 3,
          compensationSatisfaction: 4.0,
          engineeringVelocity: 4.0,
          mentorship: 4.0,
          workLifeBalance: 4.0,
          techStackModernity: 4.0,
          remoteFlexibility: 4.0,
          recommendToFriendPercent: 75,
          ceoApprovalPercent: 80,
          cultureHighlights: const ['Test Highlight'],
          reviews: const [],
          updatedAt: now,
        );

        // With count = 3 and old mean = 4.0, adding a 5.0 review => (12 + 5)/4 = 4.25
        final next = baseline.withAddedReview(
          reviewerRole: 'Principal Engineer',
          tenureLabel: '1 year',
          velocityRating: 5.0,
          mentorshipRating: 5.0,
          workLifeRating: 5.0,
          techStackRating: 5.0,
          remoteRating: 5.0,
          compensationRating: 5.0,
          pros: 'Exceptional technical autonomy and compensation.',
          tradeoffs: 'Growing fast.',
        );

        expect(next.verifiedReviewCount, equals(4));
        expect(next.engineeringVelocity, equals(4.25));
        expect(next.workLifeBalance, equals(4.25));
        expect(next.compensationSatisfaction, equals(4.25));
        expect(next.reviews.length, equals(1));
        expect(next.reviews.first.reviewerRole, equals('Principal Engineer'));
        expect(next.reviews.first.rating, equals(5.0));
      },
    );
  });

  group('CompanyScorecardViewModel Unit Tests', () {
    late MockScorecardRepository mockRepo;
    late CompanyScorecardViewModel viewModel;

    setUp(() async {
      mockRepo = MockScorecardRepository();
      viewModel = CompanyScorecardViewModel(repository: mockRepo);
      await Future<void>.delayed(Duration.zero);
    });

    test('Loads scorecards and resolves known and fallback companies', () {
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.allScorecards.length, equals(3));

      final cloudScale = viewModel.scorecardFor('CloudScale Global');
      expect(cloudScale.companyName, equals('CloudScale Global'));
      expect(cloudScale.dimensionBreakdown.length, equals(5));

      final unknown = viewModel.scorecardFor('Unlisted Startup Inc');
      expect(unknown.companyName, equals('Unlisted Startup Inc'));
      expect(unknown.dimensionBreakdown.length, equals(5));
    });

    test('submitReview persists review and updates state reactively', () async {
      final before = viewModel.scorecardFor('QuantumAI Labs');
      final beforeCount = before.verifiedReviewCount;

      final success = await viewModel.submitReview(
        companyName: 'QuantumAI Labs',
        reviewerRole: 'Staff Mobile Engineer',
        tenureLabel: '1.5 years',
        velocityRating: 5.0,
        mentorshipRating: 4.5,
        workLifeRating: 4.5,
        techStackRating: 5.0,
        remoteRating: 4.5,
        compensationRating: 5.0,
        pros: 'Rapid shipping velocity with supportive leadership.',
        tradeoffs: 'High expectations on system design quality.',
      );

      expect(success, isTrue);

      final after = viewModel.scorecardFor('QuantumAI Labs');
      expect(after.verifiedReviewCount, equals(beforeCount + 1));
      expect(after.reviews.first.reviewerRole, equals('Staff Mobile Engineer'));

      final persisted = await mockRepo.getScorecardForCompany('QuantumAI Labs');
      expect(persisted?.verifiedReviewCount, equals(beforeCount + 1));
    });

    test(
      'submitReview rolls back optimistic state if persistence fails',
      () async {
        mockRepo.shouldThrowOnSubmit = true;
        final before = viewModel.scorecardFor('FinTech Prime');
        final beforeCount = before.verifiedReviewCount;

        final success = await viewModel.submitReview(
          companyName: 'FinTech Prime',
          reviewerRole: 'Engineer',
          tenureLabel: '1 year',
          velocityRating: 5.0,
          mentorshipRating: 5.0,
          workLifeRating: 5.0,
          techStackRating: 5.0,
          remoteRating: 5.0,
          compensationRating: 5.0,
          pros: 'Great engineering mentorship.',
          tradeoffs: 'Strict compliance checks.',
        );

        expect(success, isFalse);
        final after = viewModel.scorecardFor('FinTech Prime');
        expect(after.verifiedReviewCount, equals(beforeCount));
        expect(viewModel.errorMessage, isNotNull);
      },
    );
  });
}
