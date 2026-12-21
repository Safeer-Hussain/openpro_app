import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_pro/core/theme/app_theme.dart';
import 'package:open_pro/domain/entities/job_entity.dart';
import 'package:open_pro/presentation/job_feed/viewmodels/job_feed_viewmodel.dart';
import 'package:open_pro/presentation/job_feed/views/widgets/job_card.dart';
import 'package:open_pro/presentation/jobs/viewmodels/company_scorecard_viewmodel.dart';
import 'package:open_pro/presentation/jobs/widgets/company_scorecard_view.dart';
import 'package:provider/provider.dart';

import '../helpers/mock_repositories.dart';

void main() {
  late MockScorecardRepository mockScorecardRepo;
  late CompanyScorecardViewModel scorecardViewModel;
  late MockJobRepository mockJobRepo;
  late JobFeedViewModel jobFeedViewModel;

  setUp(() async {
    mockScorecardRepo = MockScorecardRepository();
    scorecardViewModel = CompanyScorecardViewModel(
      repository: mockScorecardRepo,
    );
    mockJobRepo = MockJobRepository();
    jobFeedViewModel = JobFeedViewModel(repository: mockJobRepo);
    await Future<void>.delayed(Duration.zero);
  });

  Widget createScorecardWidget({
    String companyName = 'CloudScale Global',
    ThemeMode themeMode = ThemeMode.dark,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CompanyScorecardViewModel>.value(
          value: scorecardViewModel,
        ),
        ChangeNotifierProvider<JobFeedViewModel>.value(value: jobFeedViewModel),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: CompanyScorecardView(companyName: companyName),
          ),
        ),
      ),
    );
  }

  group('CompanyScorecardView Widget Tests', () {
    testWidgets(
      'Renders all 5 core dimensions with linear progress indicators and 5-point scores',
      (tester) async {
        await tester.pumpWidget(createScorecardWidget());
        await tester.pumpAndSettle();

        expect(find.text('Company Culture & Insights'), findsOneWidget);
        expect(
          find.byKey(const Key('scorecard_overall_badge')),
          findsOneWidget,
        );
        expect(find.textContaining('142 Verified Reviews'), findsOneWidget);

        // Verify all 5 core dimensions
        expect(find.text('Engineering Velocity'), findsOneWidget);
        expect(find.text('Mentorship'), findsOneWidget);
        expect(find.text('Work-Life Balance'), findsOneWidget);
        expect(find.text('Tech Stack Modernity'), findsOneWidget);
        expect(find.text('Remote Flexibility'), findsOneWidget);

        // Verify 5 LinearProgressIndicators rendered
        expect(
          find.byKey(const Key('dimension_bar_engineeringVelocity')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('dimension_bar_mentorship')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('dimension_bar_workLifeBalance')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('dimension_bar_techStackModernity')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('dimension_bar_remoteFlexibility')),
          findsOneWidget,
        );

        final progressBar = tester.widget<LinearProgressIndicator>(
          find.byKey(const Key('dimension_bar_engineeringVelocity')),
        );
        expect(progressBar.value, closeTo(4.7 / 5.0, 0.01));

        // Verify compensation chip & verified reviews section
        expect(find.textContaining('Compensation 4.8/5.0'), findsOneWidget);
        expect(find.text('Verified Employee Insights'), findsOneWidget);
        expect(find.textContaining('Staff Mobile Architect'), findsOneWidget);
      },
    );

    testWidgets(
      'Add Review modal validates required inputs and updates scorecard reactively',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createScorecardWidget());
        await tester.pumpAndSettle();

        final writeReviewBtn = find.byKey(
          const Key('write_company_review_button'),
        );
        await tester.ensureVisible(writeReviewBtn);
        await tester.tap(writeReviewBtn);
        await tester.pumpAndSettle();

        expect(find.text('Submit Review • CloudScale Global'), findsOneWidget);

        // Submit empty form to assert inline validation
        final submitBtn = find.byKey(const Key('review_form_submit'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.text('Role is required'), findsOneWidget);
        expect(
          find.text('Please share at least 10 characters'),
          findsOneWidget,
        );

        // Enter valid review data
        await tester.enterText(
          find.byKey(const Key('review_form_role')),
          'Principal Systems Architect',
        );
        await tester.enterText(
          find.byKey(const Key('review_form_pros')),
          'Unmatched async velocity and transparent compensation growth.',
        );
        await tester.enterText(
          find.byKey(const Key('review_form_tradeoffs')),
          'Requires strong architectural ownership.',
        );

        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.textContaining('143 Verified Reviews'), findsOneWidget);
        expect(
          find.textContaining('Principal Systems Architect'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Verified review published to CloudScale Global scorecard.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'JobCard displays scorecard preview strip and opens full modal sheet on tap',
      (tester) async {
        const sampleJob = JobEntity(
          id: 'job_score_test',
          title: 'Principal Flutter Architect',
          company: 'CloudScale Global',
          companyLogo: 'assets/images/cloudscale.png',
          location: 'San Francisco, CA (Remote)',
          workplaceType: 'Remote',
          employmentType: 'Full-time',
          salaryMin: 195000,
          salaryMax: 245000,
          salaryCurrency: 'USD',
          equity: '0.15%',
          description: 'Lead mobile platform architecture.',
          requirements: ['7+ years engineering experience'],
          skills: ['Flutter', 'Dart', 'Provider'],
          postedDate: '1 hour ago',
          isBookmarked: false,
          applicationStatus: 'none',
          matchScore: 96,
          recruiterName: 'Sarah Vance',
          recruiterTitle: 'VP Talent',
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<CompanyScorecardViewModel>.value(
                value: scorecardViewModel,
              ),
              ChangeNotifierProvider<JobFeedViewModel>.value(
                value: jobFeedViewModel,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: SingleChildScrollView(child: JobCard(job: sampleJob)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final trigger = find.byKey(
          const Key('company_insights_trigger_job_score_test'),
        );
        expect(trigger, findsOneWidget);
        expect(find.textContaining('Culture Scorecard'), findsOneWidget);

        await tester.ensureVisible(trigger);
        await tester.tap(trigger);
        await tester.pumpAndSettle();

        expect(find.text('Company Culture & Insights'), findsOneWidget);
        expect(
          find.text('5-Point Engineering Culture Breakdown'),
          findsOneWidget,
        );
        expect(find.text('Role Qualifications'), findsOneWidget);
      },
    );

    testWidgets(
      'Landscape 800x360 viewport and Light Mode render with zero overflow',
      (tester) async {
        tester.view.physicalSize = const Size(800, 360);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          createScorecardWidget(themeMode: ThemeMode.light),
        );
        await tester.pumpAndSettle();

        expect(find.text('Company Culture & Insights'), findsOneWidget);
        expect(find.text('Engineering Velocity'), findsOneWidget);
        expect(find.text('Remote Flexibility'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
