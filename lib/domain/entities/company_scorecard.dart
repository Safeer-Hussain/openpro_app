import 'dart:convert';

import 'package:flutter/material.dart';

enum ScorecardDimension {
  engineeringVelocity,
  mentorship,
  workLifeBalance,
  techStackModernity,
  remoteFlexibility;

  String get label {
    switch (this) {
      case ScorecardDimension.engineeringVelocity:
        return 'Engineering Velocity';
      case ScorecardDimension.mentorship:
        return 'Mentorship';
      case ScorecardDimension.workLifeBalance:
        return 'Work-Life Balance';
      case ScorecardDimension.techStackModernity:
        return 'Tech Stack Modernity';
      case ScorecardDimension.remoteFlexibility:
        return 'Remote Flexibility';
    }
  }

  String get description {
    switch (this) {
      case ScorecardDimension.engineeringVelocity:
        return 'Release cadence, CI/CD speed, and autonomy to ship.';
      case ScorecardDimension.mentorship:
        return 'Staff-level coaching, code reviews, and growth tracks.';
      case ScorecardDimension.workLifeBalance:
        return 'Sustainable on-call rotations and focus hours.';
      case ScorecardDimension.techStackModernity:
        return 'Up-to-date frameworks, tooling, and test coverage.';
      case ScorecardDimension.remoteFlexibility:
        return 'Async culture, distributed collaboration, and schedule freedom.';
    }
  }

  IconData get icon {
    switch (this) {
      case ScorecardDimension.engineeringVelocity:
        return Icons.speed_rounded;
      case ScorecardDimension.mentorship:
        return Icons.school_outlined;
      case ScorecardDimension.workLifeBalance:
        return Icons.balance_rounded;
      case ScorecardDimension.techStackModernity:
        return Icons.memory_rounded;
      case ScorecardDimension.remoteFlexibility:
        return Icons.public_rounded;
    }
  }

  static ScorecardDimension fromString(String value) {
    final normalized = value.toLowerCase().trim();
    for (final dim in ScorecardDimension.values) {
      if (dim.name.toLowerCase() == normalized ||
          dim.label.toLowerCase() == normalized) {
        return dim;
      }
    }
    return ScorecardDimension.engineeringVelocity;
  }
}

class DimensionRating {
  final ScorecardDimension dimension;
  final double score;
  final double benchmarkDelta;

  const DimensionRating({
    required this.dimension,
    required this.score,
    this.benchmarkDelta = 0.0,
  });

  double get clampedScore => score.clamp(0.0, 5.0);

  double get normalizedProgress => (clampedScore / 5.0).clamp(0.0, 1.0);

  String get formattedScore => clampedScore.toStringAsFixed(1);
}

class VerifiedEmployeeReview {
  final String id;
  final String companyName;
  final String reviewerRole;
  final String tenureLabel;
  final double rating;
  final String pros;
  final String tradeoffs;
  final bool isVerifiedEmployee;
  final DateTime createdAt;

  const VerifiedEmployeeReview({
    required this.id,
    required this.companyName,
    required this.reviewerRole,
    required this.tenureLabel,
    required this.rating,
    required this.pros,
    required this.tradeoffs,
    this.isVerifiedEmployee = true,
    required this.createdAt,
  });

  String get formattedRating => rating.clamp(0.0, 5.0).toStringAsFixed(1);

  VerifiedEmployeeReview copyWith({
    String? id,
    String? companyName,
    String? reviewerRole,
    String? tenureLabel,
    double? rating,
    String? pros,
    String? tradeoffs,
    bool? isVerifiedEmployee,
    DateTime? createdAt,
  }) {
    return VerifiedEmployeeReview(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      reviewerRole: reviewerRole ?? this.reviewerRole,
      tenureLabel: tenureLabel ?? this.tenureLabel,
      rating: rating ?? this.rating,
      pros: pros ?? this.pros,
      tradeoffs: tradeoffs ?? this.tradeoffs,
      isVerifiedEmployee: isVerifiedEmployee ?? this.isVerifiedEmployee,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'company_name': companyName,
      'reviewer_role': reviewerRole,
      'tenure_label': tenureLabel,
      'rating': rating,
      'pros': pros,
      'tradeoffs': tradeoffs,
      'is_verified_employee': isVerifiedEmployee ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory VerifiedEmployeeReview.fromMap(Map<String, dynamic> map) {
    final createdStr =
        map['created_at'] as String? ?? DateTime.now().toIso8601String();
    final rawVerified = map['is_verified_employee'];
    final verified = rawVerified is int
        ? rawVerified == 1
        : (rawVerified as bool? ?? true);

    return VerifiedEmployeeReview(
      id: map['id'] as String? ?? '',
      companyName: map['company_name'] as String? ?? '',
      reviewerRole: map['reviewer_role'] as String? ?? 'Senior Engineer',
      tenureLabel: map['tenure_label'] as String? ?? '2+ years',
      rating: ((map['rating'] as num?)?.toDouble() ?? 4.5).clamp(0.0, 5.0),
      pros: map['pros'] as String? ?? '',
      tradeoffs: map['tradeoffs'] as String? ?? '',
      isVerifiedEmployee: verified,
      createdAt: DateTime.tryParse(createdStr) ?? DateTime.now(),
    );
  }
}

class CompanyScorecard {
  final String id;
  final String companyName;
  final String industry;
  final int verifiedReviewCount;
  final double compensationSatisfaction;
  final double engineeringVelocity;
  final double mentorship;
  final double workLifeBalance;
  final double techStackModernity;
  final double remoteFlexibility;
  final int recommendToFriendPercent;
  final int ceoApprovalPercent;
  final List<String> cultureHighlights;
  final List<VerifiedEmployeeReview> reviews;
  final DateTime updatedAt;

  const CompanyScorecard({
    required this.id,
    required this.companyName,
    required this.industry,
    required this.verifiedReviewCount,
    required this.compensationSatisfaction,
    required this.engineeringVelocity,
    required this.mentorship,
    required this.workLifeBalance,
    required this.techStackModernity,
    required this.remoteFlexibility,
    required this.recommendToFriendPercent,
    required this.ceoApprovalPercent,
    required this.cultureHighlights,
    required this.reviews,
    required this.updatedAt,
  });

  static double clampScore(double value) => value.clamp(0.0, 5.0);

  double get overallRating {
    final total =
        clampScore(engineeringVelocity) +
        clampScore(mentorship) +
        clampScore(workLifeBalance) +
        clampScore(techStackModernity) +
        clampScore(remoteFlexibility);
    return double.parse((total / 5.0).toStringAsFixed(2));
  }

  String get formattedOverallRating => overallRating.toStringAsFixed(1);

  String get formattedCompensationRating =>
      clampScore(compensationSatisfaction).toStringAsFixed(1);

  String get cultureTier {
    if (overallRating >= 4.5) return 'Top Engineering Culture';
    if (overallRating >= 4.0) return 'Strong Culture';
    if (overallRating >= 3.5) return 'Solid Benchmark';
    return 'Developing Benchmark';
  }

  List<DimensionRating> get dimensionBreakdown {
    return [
      DimensionRating(
        dimension: ScorecardDimension.engineeringVelocity,
        score: clampScore(engineeringVelocity),
        benchmarkDelta: clampScore(engineeringVelocity) - 3.9,
      ),
      DimensionRating(
        dimension: ScorecardDimension.mentorship,
        score: clampScore(mentorship),
        benchmarkDelta: clampScore(mentorship) - 3.8,
      ),
      DimensionRating(
        dimension: ScorecardDimension.workLifeBalance,
        score: clampScore(workLifeBalance),
        benchmarkDelta: clampScore(workLifeBalance) - 3.9,
      ),
      DimensionRating(
        dimension: ScorecardDimension.techStackModernity,
        score: clampScore(techStackModernity),
        benchmarkDelta: clampScore(techStackModernity) - 4.0,
      ),
      DimensionRating(
        dimension: ScorecardDimension.remoteFlexibility,
        score: clampScore(remoteFlexibility),
        benchmarkDelta: clampScore(remoteFlexibility) - 3.8,
      ),
    ];
  }

  CompanyScorecard withAddedReview({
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
  }) {
    final prevCount = verifiedReviewCount;
    final nextCount = prevCount + 1;

    double weightedAverage(double currentVal, double newVal) {
      final sum = (clampScore(currentVal) * prevCount) + clampScore(newVal);
      return double.parse((sum / nextCount).clamp(0.0, 5.0).toStringAsFixed(2));
    }

    final reviewOverall = double.parse(
      ((clampScore(velocityRating) +
                  clampScore(mentorshipRating) +
                  clampScore(workLifeRating) +
                  clampScore(techStackRating) +
                  clampScore(remoteRating)) /
              5.0)
          .toStringAsFixed(1),
    );

    final newReview = VerifiedEmployeeReview(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      companyName: companyName,
      reviewerRole: reviewerRole.trim(),
      tenureLabel: tenureLabel.trim(),
      rating: reviewOverall,
      pros: pros.trim(),
      tradeoffs: tradeoffs.trim(),
      isVerifiedEmployee: true,
      createdAt: DateTime.now(),
    );

    final recommendSample = reviewOverall >= 4.0 ? 100.0 : 0.0;
    final updatedRecommend =
        (((recommendToFriendPercent * prevCount) + recommendSample) / nextCount)
            .round()
            .clamp(0, 100);

    return copyWith(
      verifiedReviewCount: nextCount,
      engineeringVelocity: weightedAverage(engineeringVelocity, velocityRating),
      mentorship: weightedAverage(mentorship, mentorshipRating),
      workLifeBalance: weightedAverage(workLifeBalance, workLifeRating),
      techStackModernity: weightedAverage(techStackModernity, techStackRating),
      remoteFlexibility: weightedAverage(remoteFlexibility, remoteRating),
      compensationSatisfaction: weightedAverage(
        compensationSatisfaction,
        compensationRating,
      ),
      recommendToFriendPercent: updatedRecommend,
      reviews: [newReview, ...reviews],
      updatedAt: DateTime.now(),
    );
  }

  CompanyScorecard copyWith({
    String? id,
    String? companyName,
    String? industry,
    int? verifiedReviewCount,
    double? compensationSatisfaction,
    double? engineeringVelocity,
    double? mentorship,
    double? workLifeBalance,
    double? techStackModernity,
    double? remoteFlexibility,
    int? recommendToFriendPercent,
    int? ceoApprovalPercent,
    List<String>? cultureHighlights,
    List<VerifiedEmployeeReview>? reviews,
    DateTime? updatedAt,
  }) {
    return CompanyScorecard(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      industry: industry ?? this.industry,
      verifiedReviewCount: verifiedReviewCount ?? this.verifiedReviewCount,
      compensationSatisfaction:
          compensationSatisfaction ?? this.compensationSatisfaction,
      engineeringVelocity: engineeringVelocity ?? this.engineeringVelocity,
      mentorship: mentorship ?? this.mentorship,
      workLifeBalance: workLifeBalance ?? this.workLifeBalance,
      techStackModernity: techStackModernity ?? this.techStackModernity,
      remoteFlexibility: remoteFlexibility ?? this.remoteFlexibility,
      recommendToFriendPercent:
          recommendToFriendPercent ?? this.recommendToFriendPercent,
      ceoApprovalPercent: ceoApprovalPercent ?? this.ceoApprovalPercent,
      cultureHighlights: cultureHighlights ?? this.cultureHighlights,
      reviews: reviews ?? this.reviews,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'company_name': companyName,
      'industry': industry,
      'verified_review_count': verifiedReviewCount,
      'compensation_satisfaction': compensationSatisfaction,
      'engineering_velocity': engineeringVelocity,
      'mentorship': mentorship,
      'work_life_balance': workLifeBalance,
      'tech_stack_modernity': techStackModernity,
      'remote_flexibility': remoteFlexibility,
      'recommend_percent': recommendToFriendPercent,
      'ceo_approval_percent': ceoApprovalPercent,
      'culture_highlights': jsonEncode(cultureHighlights),
      'reviews': jsonEncode(reviews.map((r) => r.toMap()).toList()),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory CompanyScorecard.fromMap(Map<String, dynamic> map) {
    List<String> parseHighlights(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      try {
        final decoded = jsonDecode(raw.toString());
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
      return [];
    }

    List<VerifiedEmployeeReview> parseReviews(dynamic raw) {
      if (raw == null) return [];
      try {
        final decoded = raw is String ? jsonDecode(raw) : raw;
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(VerifiedEmployeeReview.fromMap)
              .toList();
        }
      } catch (_) {}
      return [];
    }

    final updatedStr =
        map['updated_at'] as String? ?? DateTime.now().toIso8601String();

    return CompanyScorecard(
      id: map['id'] as String? ?? '',
      companyName: map['company_name'] as String? ?? '',
      industry: map['industry'] as String? ?? 'Enterprise Software',
      verifiedReviewCount: (map['verified_review_count'] as num?)?.toInt() ?? 0,
      compensationSatisfaction:
          ((map['compensation_satisfaction'] as num?)?.toDouble() ?? 4.0).clamp(
            0.0,
            5.0,
          ),
      engineeringVelocity:
          ((map['engineering_velocity'] as num?)?.toDouble() ?? 4.0).clamp(
            0.0,
            5.0,
          ),
      mentorship: ((map['mentorship'] as num?)?.toDouble() ?? 4.0).clamp(
        0.0,
        5.0,
      ),
      workLifeBalance: ((map['work_life_balance'] as num?)?.toDouble() ?? 4.0)
          .clamp(0.0, 5.0),
      techStackModernity:
          ((map['tech_stack_modernity'] as num?)?.toDouble() ?? 4.0).clamp(
            0.0,
            5.0,
          ),
      remoteFlexibility:
          ((map['remote_flexibility'] as num?)?.toDouble() ?? 4.0).clamp(
            0.0,
            5.0,
          ),
      recommendToFriendPercent:
          (map['recommend_percent'] as num?)?.toInt() ?? 85,
      ceoApprovalPercent: (map['ceo_approval_percent'] as num?)?.toInt() ?? 90,
      cultureHighlights: parseHighlights(map['culture_highlights']),
      reviews: parseReviews(map['reviews']),
      updatedAt: DateTime.tryParse(updatedStr) ?? DateTime.now(),
    );
  }

  factory CompanyScorecard.forCompany(String companyName) {
    final normalized = companyName.toLowerCase().trim();
    final now = DateTime.now();

    if (normalized.contains('cloudscale')) {
      return CompanyScorecard(
        id: 'score_cloudscale',
        companyName: 'CloudScale Global',
        industry: 'Cloud Infrastructure & Mobile Platforms',
        verifiedReviewCount: 142,
        compensationSatisfaction: 4.8,
        engineeringVelocity: 4.7,
        mentorship: 4.5,
        workLifeBalance: 4.6,
        techStackModernity: 4.9,
        remoteFlexibility: 4.9,
        recommendToFriendPercent: 94,
        ceoApprovalPercent: 96,
        cultureHighlights: const [
          'Async-First Engineering',
          'Zero-Meeting Wednesdays',
          'Top-Quartile Equity',
          'Staff Coaching Track',
        ],
        reviews: [
          VerifiedEmployeeReview(
            id: 'rev_cs_1',
            companyName: 'CloudScale Global',
            reviewerRole: 'Staff Mobile Architect',
            tenureLabel: '3 years',
            rating: 4.8,
            pros: 'High engineering autonomy, modern Flutter + Rust tooling, and genuine asynchronous collaboration across timezones.',
            tradeoffs: 'Fast release cadence requires strong automated test discipline from week one.',
            createdAt: now.subtract(const Duration(days: 6)),
          ),
          VerifiedEmployeeReview(
            id: 'rev_cs_2',
            companyName: 'CloudScale Global',
            reviewerRole: 'Senior Platform Engineer',
            tenureLabel: '2 years',
            rating: 4.6,
            pros: 'Compensation bands are transparent and benchmarked above the 75th percentile with quarterly refreshes.',
            tradeoffs: 'Design doc reviews are thorough and can take several iterations for multi-region features.',
            createdAt: now.subtract(const Duration(days: 19)),
          ),
        ],
        updatedAt: now,
      );
    }

    if (normalized.contains('quantumai')) {
      return CompanyScorecard(
        id: 'score_quantumai',
        companyName: 'QuantumAI Labs',
        industry: 'Applied AI & Foundation Systems',
        verifiedReviewCount: 98,
        compensationSatisfaction: 4.9,
        engineeringVelocity: 4.9,
        mentorship: 4.6,
        workLifeBalance: 4.0,
        techStackModernity: 5.0,
        remoteFlexibility: 4.2,
        recommendToFriendPercent: 91,
        ceoApprovalPercent: 93,
        cultureHighlights: const [
          'Research-to-Prod Speed',
          'AI Compute Budget',
          'Top Comp + Equity',
          'Direct Researcher Access',
        ],
        reviews: [
          VerifiedEmployeeReview(
            id: 'rev_qa_1',
            companyName: 'QuantumAI Labs',
            reviewerRole: 'Principal ML Systems Engineer',
            tenureLabel: '2 years',
            rating: 4.7,
            pros: 'Leading-edge on-device inference stack and exceptionally high-caliber engineering peers.',
            tradeoffs: 'Pre-launch cycles around major model drops can occasionally demand intense sprint focus.',
            createdAt: now.subtract(const Duration(days: 4)),
          ),
        ],
        updatedAt: now,
      );
    }

    if (normalized.contains('fintech')) {
      return CompanyScorecard(
        id: 'score_fintech',
        companyName: 'FinTech Prime',
        industry: 'Global Financial Technology',
        verifiedReviewCount: 116,
        compensationSatisfaction: 4.6,
        engineeringVelocity: 4.3,
        mentorship: 4.5,
        workLifeBalance: 4.4,
        techStackModernity: 4.5,
        remoteFlexibility: 4.7,
        recommendToFriendPercent: 89,
        ceoApprovalPercent: 90,
        cultureHighlights: const [
          'Ledger Precision Culture',
          'Annual Learning Stipend',
          'Flexible Remote Pods',
        ],
        reviews: [
          VerifiedEmployeeReview(
            id: 'rev_ft_1',
            companyName: 'FinTech Prime',
            reviewerRole: 'Lead Flutter Engineer',
            tenureLabel: '3 years',
            rating: 4.5,
            pros: 'Clean architectural standards, predictable on-call rotations, and strong mentorship for senior ICs.',
            tradeoffs: 'Compliance sign-offs add deliberate review steps before production payouts.',
            createdAt: now.subtract(const Duration(days: 9)),
          ),
        ],
        updatedAt: now,
      );
    }

    if (normalized.contains('cybercore')) {
      return CompanyScorecard(
        id: 'score_cybercore',
        companyName: 'CyberCore Infrastructure',
        industry: 'DevSecOps & Release Automation',
        verifiedReviewCount: 74,
        compensationSatisfaction: 4.4,
        engineeringVelocity: 4.6,
        mentorship: 4.2,
        workLifeBalance: 4.5,
        techStackModernity: 4.7,
        remoteFlexibility: 4.8,
        recommendToFriendPercent: 87,
        ceoApprovalPercent: 88,
        cultureHighlights: const [
          'Automated CI/CD',
          'Remote-First Global',
          'Blameless Postmortems',
        ],
        reviews: [
          VerifiedEmployeeReview(
            id: 'rev_cc_1',
            companyName: 'CyberCore Infrastructure',
            reviewerRole: 'Staff Release Engineer',
            tenureLabel: '2 years',
            rating: 4.5,
            pros: 'True continuous delivery mindset with hermetic build tooling and healthy work-life boundaries.',
            tradeoffs: 'Smaller mobile core team means engineers wear multiple platform hats.',
            createdAt: now.subtract(const Duration(days: 12)),
          ),
        ],
        updatedAt: now,
      );
    }

    if (normalized.contains('healthflow')) {
      return CompanyScorecard(
        id: 'score_healthflow',
        companyName: 'HealthFlow Telehealth',
        industry: 'Digital Healthcare & Diagnostics',
        verifiedReviewCount: 83,
        compensationSatisfaction: 4.2,
        engineeringVelocity: 4.1,
        mentorship: 4.6,
        workLifeBalance: 4.7,
        techStackModernity: 4.3,
        remoteFlexibility: 3.6,
        recommendToFriendPercent: 86,
        ceoApprovalPercent: 91,
        cultureHighlights: const [
          'High Mission Impact',
          'Strong WLB Protection',
          'Accessible Engineering',
        ],
        reviews: [
          VerifiedEmployeeReview(
            id: 'rev_hf_1',
            companyName: 'HealthFlow Telehealth',
            reviewerRole: 'Senior Mobile Specialist',
            tenureLabel: '2 years',
            rating: 4.3,
            pros: 'Respectful leadership, thorough mentorship pairing, and deeply meaningful patient telemetry work.',
            tradeoffs: 'Hardware BLE lab testing requires periodic on-site presence in Boston.',
            createdAt: now.subtract(const Duration(days: 14)),
          ),
        ],
        updatedAt: now,
      );
    }

    return CompanyScorecard(
      id: 'score_${normalized.replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
      companyName: companyName,
      industry: 'Technology Partner',
      verifiedReviewCount: 42,
      compensationSatisfaction: 4.3,
      engineeringVelocity: 4.3,
      mentorship: 4.2,
      workLifeBalance: 4.4,
      techStackModernity: 4.4,
      remoteFlexibility: 4.3,
      recommendToFriendPercent: 86,
      ceoApprovalPercent: 88,
      cultureHighlights: const [
        'Verified Engineering Org',
        'Peer Code Reviews',
        'Competitive Total Comp',
      ],
      reviews: [
        VerifiedEmployeeReview(
          id: 'rev_default_1',
          companyName: companyName,
          reviewerRole: 'Senior Software Engineer',
          tenureLabel: '2 years',
          rating: 4.3,
          pros: 'Collaborative engineering pods with structured onboarding and steady technical growth.',
          tradeoffs: 'Cross-team roadmap alignment takes upfront documentation before sprint execution.',
          createdAt: now.subtract(const Duration(days: 10)),
        ),
      ],
      updatedAt: now,
    );
  }
}
