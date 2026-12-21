import 'package:flutter/foundation.dart';

import '../../../domain/entities/company_scorecard.dart';
import '../../../domain/repositories/scorecard_repository_interface.dart';

class CompanyScorecardViewModel extends ChangeNotifier {
  final ScorecardRepositoryInterface repository;

  CompanyScorecardViewModel({required this.repository}) {
    loadAllScorecards();
  }

  final Map<String, CompanyScorecard> _scorecardsByCompany = {};
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<CompanyScorecard> get allScorecards =>
      List.unmodifiable(_scorecardsByCompany.values);

  String _normalizeKey(String companyName) => companyName.toLowerCase().trim();

  CompanyScorecard scorecardFor(String companyName) {
    final key = _normalizeKey(companyName);
    return _scorecardsByCompany[key] ??
        CompanyScorecard.forCompany(companyName);
  }

  Future<void> loadAllScorecards() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await repository.getAllScorecards();
      for (final card in list) {
        _scorecardsByCompany[_normalizeKey(card.companyName)] = card;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<CompanyScorecard> fetchScorecardForCompany(String companyName) async {
    final key = _normalizeKey(companyName);
    try {
      final result = await repository.getScorecardForCompany(companyName);
      if (result != null) {
        _scorecardsByCompany[key] = result;
        notifyListeners();
        return result;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
    return scorecardFor(companyName);
  }

  Future<bool> submitReview({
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
    final key = _normalizeKey(companyName);
    final previous = scorecardFor(companyName);

    final optimistic = previous.withAddedReview(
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

    _scorecardsByCompany[key] = optimistic;
    notifyListeners();

    try {
      final saved = await repository.submitReview(
        companyName: companyName,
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
      _scorecardsByCompany[key] = saved;
      notifyListeners();
      return true;
    } catch (e) {
      _scorecardsByCompany[key] = previous;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
