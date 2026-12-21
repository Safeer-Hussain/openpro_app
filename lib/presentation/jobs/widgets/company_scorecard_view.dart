import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_feedback.dart';
import '../../../domain/entities/company_scorecard.dart';
import '../../../domain/entities/job_entity.dart';
import '../../job_feed/views/widgets/salary_distribution_card.dart';
import '../viewmodels/company_scorecard_viewmodel.dart';

class CompanyScorecardView extends StatelessWidget {
  final CompanyScorecard? scorecard;
  final String? companyName;
  final JobEntity? job;
  final bool showReviews;
  final bool showCompensationSummary;
  final EdgeInsetsGeometry? margin;

  const CompanyScorecardView({
    super.key,
    this.scorecard,
    this.companyName,
    this.job,
    this.showReviews = true,
    this.showCompensationSummary = true,
    this.margin,
  });

  CompanyScorecardViewModel? _tryWatchViewModel(BuildContext context) {
    try {
      return Provider.of<CompanyScorecardViewModel>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }

  CompanyScorecard _resolveScorecard(CompanyScorecardViewModel? vm) {
    if (scorecard != null) return scorecard!;
    final targetCompany = companyName ?? job?.company ?? 'OpenPro Partner';
    if (vm != null) {
      return vm.scorecardFor(targetCompany);
    }
    return CompanyScorecard.forCompany(targetCompany);
  }

  @override
  Widget build(BuildContext context) {
    final vm = _tryWatchViewModel(context);
    final resolved = _resolveScorecard(vm);
    final colorScheme = Theme.of(context).colorScheme;
    final dimensions = resolved.dimensionBreakdown;

    return Container(
      width: double.infinity,
      margin: margin ?? const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row: Company & Verified Overall Score
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Company Culture & Insights',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.verified_user_outlined,
                          size: 14,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${resolved.companyName} • ${resolved.verifiedReviewCount} Verified Reviews',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                key: const Key('scorecard_overall_badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          resolved.formattedOverallRating,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'out of 5.0',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Executive Trust & Compensation Metrics Strip
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _MetricBadgeChip(
                icon: Icons.workspace_premium_outlined,
                label: resolved.cultureTier,
                foreground: colorScheme.onPrimaryContainer,
                background: colorScheme.primaryContainer.withValues(
                  alpha: 0.65,
                ),
              ),
              if (showCompensationSummary)
                _MetricBadgeChip(
                  icon: Icons.payments_outlined,
                  label:
                      'Compensation ${resolved.formattedCompensationRating}/5.0',
                  foreground: colorScheme.onSecondaryContainer,
                  background: colorScheme.secondaryContainer,
                ),
              _MetricBadgeChip(
                icon: Icons.thumb_up_alt_outlined,
                label: '${resolved.recommendToFriendPercent}% Recommend',
                foreground: colorScheme.onSurface,
                background: colorScheme.surfaceContainerHighest,
              ),
              _MetricBadgeChip(
                icon: Icons.supervisor_account_outlined,
                label: '${resolved.ceoApprovalPercent}% Leadership Approval',
                foreground: colorScheme.onSurfaceVariant,
                background: colorScheme.surfaceContainerHighest,
              ),
            ],
          ),

          const SizedBox(height: 16),
          Text(
            '5-Point Engineering Culture Breakdown',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),

          // 5 Core Dimensions with LinearProgressIndicators
          ...dimensions.map(
            (rating) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _DimensionProgressRow(rating: rating),
            ),
          ),

          if (resolved.cultureHighlights.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: resolved.cultureHighlights.map((highlight) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.7,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    highlight,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          if (showReviews) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Verified Employee Insights',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  key: const Key('write_company_review_button'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                  icon: const Icon(Icons.rate_review_outlined, size: 15),
                  label: const Text(
                    'Add Review',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => SubmitCompanyReviewModal(
                        companyName: resolved.companyName,
                        viewModel: vm,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...resolved.reviews
                .take(3)
                .map((review) => _VerifiedReviewTile(review: review)),
          ],
        ],
      ),
    );
  }
}

class _DimensionProgressRow extends StatelessWidget {
  final DimensionRating rating;

  const _DimensionProgressRow({required this.rating});

  Color _progressColor(ColorScheme colorScheme, double score) {
    if (score >= 4.5) return colorScheme.tertiary;
    if (score >= 4.0) return colorScheme.primary;
    return colorScheme.secondary;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final barColor = _progressColor(colorScheme, rating.clampedScore);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(rating.dimension.icon, size: 15, color: colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                rating.dimension.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: barColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${rating.formattedScore} / 5.0',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: barColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            key: Key('dimension_bar_${rating.dimension.name}'),
            value: rating.normalizedProgress,
            minHeight: 7,
            backgroundColor: colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

class _MetricBadgeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;

  const _MetricBadgeChip({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedReviewTile extends StatelessWidget {
  final VerifiedEmployeeReview review;

  const _VerifiedReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.verified_outlined,
                size: 14,
                color: colorScheme.tertiary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${review.reviewerRole} • ${review.tenureLabel}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${review.formattedRating}/5.0',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Strengths: ${review.pros}',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.35,
              color: colorScheme.onSurface,
            ),
          ),
          if (review.tradeoffs.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Considerations: ${review.tradeoffs}',
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CompanyScorecardModal extends StatelessWidget {
  final JobEntity job;

  const CompanyScorecardModal({super.key, required this.job});

  static Future<void> show(BuildContext context, {required JobEntity job}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CompanyScorecardModal(job: job),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxHeight = MediaQuery.of(context).size.height * 0.92;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: AssetImage(job.companyLogo),
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.title,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${job.company} • ${job.location}',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CompanyScorecardView(
                  job: job,
                  companyName: job.company,
                  margin: EdgeInsets.zero,
                ),
                const SizedBox(height: 12),
                SalaryDistributionCard(job: job),
                if (job.requirements.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Role Qualifications',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...job.requirements.map(
                          (req) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.arrow_right_rounded,
                                  size: 16,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    req,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.35,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SubmitCompanyReviewModal extends StatefulWidget {
  final String companyName;
  final CompanyScorecardViewModel? viewModel;

  const SubmitCompanyReviewModal({
    super.key,
    required this.companyName,
    this.viewModel,
  });

  @override
  State<SubmitCompanyReviewModal> createState() =>
      _SubmitCompanyReviewModalState();
}

class _SubmitCompanyReviewModalState extends State<SubmitCompanyReviewModal> {
  final _formKey = GlobalKey<FormState>();
  final _roleController = TextEditingController();
  final _tenureController = TextEditingController(text: '2 years');
  final _prosController = TextEditingController();
  final _tradeoffsController = TextEditingController();

  double _velocity = 4.5;
  double _mentorship = 4.5;
  double _workLife = 4.5;
  double _techStack = 4.5;
  double _remote = 4.5;
  double _compensation = 4.5;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _roleController.dispose();
    _tenureController.dispose();
    _prosController.dispose();
    _tradeoffsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final vm =
        widget.viewModel ??
        () {
          try {
            return Provider.of<CompanyScorecardViewModel>(
              context,
              listen: false,
            );
          } on ProviderNotFoundException {
            return null;
          }
        }();

    setState(() => _isSubmitting = true);

    bool success = true;
    if (vm != null) {
      success = await vm.submitReview(
        companyName: widget.companyName,
        reviewerRole: _roleController.text.trim(),
        tenureLabel: _tenureController.text.trim(),
        velocityRating: _velocity,
        mentorshipRating: _mentorship,
        workLifeRating: _workLife,
        techStackRating: _techStack,
        remoteRating: _remote,
        compensationRating: _compensation,
        pros: _prosController.text.trim(),
        tradeoffs: _tradeoffsController.text.trim(),
      );
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        Navigator.pop(context);
        AppFeedback.showSuccess(
          context,
          'Verified review published to ${widget.companyName} scorecard.',
        );
      } else {
        AppFeedback.showError(
          context,
          'Unable to publish review. Please try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxHeight = MediaQuery.of(context).size.height * 0.92;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Submit Review • ${widget.companyName}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          key: const Key('review_form_role'),
                          controller: _roleController,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurface,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Your Role *',
                            hintText: 'e.g. Senior Flutter Engineer',
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Role is required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          key: const Key('review_form_tenure'),
                          controller: _tenureController,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurface,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Tenure *',
                            hintText: '2 years',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildSlider(
                    label: ScorecardDimension.engineeringVelocity.label,
                    value: _velocity,
                    onChanged: (v) => setState(() => _velocity = v),
                    colorScheme: colorScheme,
                  ),
                  _buildSlider(
                    label: ScorecardDimension.mentorship.label,
                    value: _mentorship,
                    onChanged: (v) => setState(() => _mentorship = v),
                    colorScheme: colorScheme,
                  ),
                  _buildSlider(
                    label: ScorecardDimension.workLifeBalance.label,
                    value: _workLife,
                    onChanged: (v) => setState(() => _workLife = v),
                    colorScheme: colorScheme,
                  ),
                  _buildSlider(
                    label: ScorecardDimension.techStackModernity.label,
                    value: _techStack,
                    onChanged: (v) => setState(() => _techStack = v),
                    colorScheme: colorScheme,
                  ),
                  _buildSlider(
                    label: ScorecardDimension.remoteFlexibility.label,
                    value: _remote,
                    onChanged: (v) => setState(() => _remote = v),
                    colorScheme: colorScheme,
                  ),
                  _buildSlider(
                    label: 'Compensation & Equity',
                    value: _compensation,
                    onChanged: (v) => setState(() => _compensation = v),
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    key: const Key('review_form_pros'),
                    controller: _prosController,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Engineering Strengths *',
                      hintText: 'Share highlights on autonomy, tooling, and mentorship...',
                    ),
                    validator: (v) => (v == null || v.trim().length < 10)
                        ? 'Please share at least 10 characters'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    key: const Key('review_form_tradeoffs'),
                    controller: _tradeoffsController,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Balanced Tradeoffs',
                      hintText: 'Optional constructive context...',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      key: const Key('review_form_submit'),
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Text(
                              'Publish Verified Review',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
    required ColorScheme colorScheme,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 5,
            child: Slider(
              value: value,
              min: 1.0,
              max: 5.0,
              divisions: 8,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              value.toStringAsFixed(1),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
