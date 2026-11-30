import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_pro/core/theme/app_theme.dart';
import 'package:open_pro/presentation/profile/viewmodels/portfolio_viewmodel.dart';
import 'package:open_pro/presentation/profile/widgets/portfolio_gallery.dart';
import 'package:provider/provider.dart';

import '../helpers/mock_repositories.dart';

void main() {
  late MockPortfolioRepository mockRepo;
  late PortfolioViewModel viewModel;

  setUp(() async {
    mockRepo = MockPortfolioRepository();
    viewModel = PortfolioViewModel(repository: mockRepo);
    await Future<void>.delayed(Duration.zero);
  });

  Widget createGalleryTestWidget({ThemeMode themeMode = ThemeMode.dark}) {
    return ChangeNotifierProvider<PortfolioViewModel>.value(
      value: viewModel,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(12),
            child: PortfolioGallery(),
          ),
        ),
      ),
    );
  }

  group('PortfolioGallery Widget Tests', () {
    testWidgets(
      'Renders GridView cards with title, description, tech stack, and repo link',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createGalleryTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('Technical Portfolio'), findsOneWidget);
        expect(find.text('2 Systems'), findsOneWidget);

        // Card 1 details
        expect(find.text('OpenPro Edge-AI Graph Architecture'), findsOneWidget);
        expect(find.text('120 FPS UI'), findsOneWidget);
        expect(find.text('Flutter'), findsOneWidget);
        expect(find.text('SQLite WAL'), findsWidgets);
        expect(
          find.text('github.com/Safeer-Hussain/openpro_app'),
          findsOneWidget,
        );

        // Card 2 details
        expect(find.text('Neural Talent Vector Matcher'), findsOneWidget);
        expect(find.text('98% Precision'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Filters portfolio cards by category chips and shows empty state',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createGalleryTestWidget());
        await tester.pumpAndSettle();

        final aiChip = find.byKey(const Key('portfolio_chip_aiEngine'));
        await tester.ensureVisible(aiChip);
        await tester.pumpAndSettle();
        await tester.tap(aiChip);
        await tester.pumpAndSettle();

        expect(find.text('Neural Talent Vector Matcher'), findsOneWidget);
        expect(find.text('OpenPro Edge-AI Graph Architecture'), findsNothing);

        final openSourceChip = find.byKey(
          const Key('portfolio_chip_openSource'),
        );
        await tester.ensureVisible(openSourceChip);
        await tester.tap(openSourceChip);
        await tester.pumpAndSettle();

        expect(find.text('No Portfolio Projects in Category'), findsOneWidget);

        final allChip = find.byKey(const Key('portfolio_chip_all'));
        await tester.ensureVisible(allChip);
        await tester.tap(allChip);
        await tester.pumpAndSettle();

        expect(find.text('OpenPro Edge-AI Graph Architecture'), findsOneWidget);
        expect(find.text('Neural Talent Vector Matcher'), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping repository link copies URL to clipboard and shows AppFeedback',
      (tester) async {
        String? copiedClipboardText;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                copiedClipboardText =
                    (call.arguments as Map<dynamic, dynamic>)['text']
                        as String?;
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        await tester.pumpWidget(createGalleryTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('repo_link_mock_port_1')));
        await tester.pumpAndSettle();

        expect(
          copiedClipboardText,
          equals('https://github.com/Safeer-Hussain/openpro_app'),
        );
        expect(
          find.text('Repository link copied to clipboard.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Tapping project card opens modal viewer with system architecture diagram',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createGalleryTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('portfolio_card_mock_port_1')));
        await tester.pumpAndSettle();

        expect(find.text('System Architecture Diagram'), findsOneWidget);
        expect(find.text('4 Layers'), findsOneWidget);
        expect(find.text('Engineering Overview'), findsOneWidget);
        expect(find.text('Technology Stack'), findsOneWidget);
        expect(find.byKey(const Key('modal_edit_project_btn')), findsOneWidget);
        expect(
          find.byKey(const Key('modal_delete_project_btn')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Add form validates empty fields and creates new portfolio project',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createGalleryTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('portfolio_add_button')));
        await tester.pumpAndSettle();

        expect(find.text('Add Portfolio Project'), findsOneWidget);

        // Submit empty form to trigger inline validation messages
        final submitBtn = find.byKey(const Key('portfolio_form_submit'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Project title must be at least 3 characters'),
          findsOneWidget,
        );
        expect(
          find.text('Description must be at least 10 characters'),
          findsOneWidget,
        );
        expect(
          find.text('At least one technology tag is required'),
          findsOneWidget,
        );
        expect(
          find.text('Enter a valid http/https repository URL'),
          findsOneWidget,
        );

        // Fill valid project data
        await tester.enterText(
          find.byKey(const Key('portfolio_form_title')),
          'HyperScale Stream Bus',
        );
        await tester.enterText(
          find.byKey(const Key('portfolio_form_description')),
          'Deterministic multi-channel event bus processing 50k messages/sec.',
        );
        await tester.enterText(
          find.byKey(const Key('portfolio_form_tech')),
          'Dart, gRPC, Isolate Pool',
        );
        await tester.enterText(
          find.byKey(const Key('portfolio_form_nodes')),
          'Ingest, Isolate Ring, Dispatcher, WAL',
        );
        await tester.enterText(
          find.byKey(const Key('portfolio_form_arch_summary')),
          'Lock-free message passing over Dart SendPort channels.',
        );
        await tester.enterText(
          find.byKey(const Key('portfolio_form_repo_url')),
          'https://github.com/Safeer-Hussain/stream-bus',
        );
        await tester.enterText(
          find.byKey(const Key('portfolio_form_impact')),
          '50k msg/s',
        );

        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.text('HyperScale Stream Bus'), findsOneWidget);
        expect(find.text('3 Systems'), findsOneWidget);
        expect(
          find.text('Portfolio project published to gallery.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Edit form updates existing project and Delete removes item cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createGalleryTestWidget());
        await tester.pumpAndSettle();

        // Open detail modal for card 2
        await tester.tap(find.byKey(const Key('portfolio_card_mock_port_2')));
        await tester.pumpAndSettle();

        final editBtn = find.byKey(const Key('modal_edit_project_btn'));
        await tester.ensureVisible(editBtn);
        await tester.tap(editBtn);
        await tester.pumpAndSettle();

        expect(find.text('Edit Portfolio Project'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('portfolio_form_title')),
          'Neural Matcher v2 Enterprise',
        );

        final submitBtn = find.byKey(const Key('portfolio_form_submit'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.text('Neural Matcher v2 Enterprise'), findsOneWidget);
        expect(find.text('Portfolio project updated.'), findsOneWidget);

        // Delete edited project
        await tester.tap(find.byKey(const Key('portfolio_card_mock_port_2')));
        await tester.pumpAndSettle();

        final deleteBtn = find.byKey(const Key('modal_delete_project_btn'));
        await tester.ensureVisible(deleteBtn);
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        expect(find.text('Neural Matcher v2 Enterprise'), findsNothing);
        expect(find.text('1 Systems'), findsOneWidget);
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
          createGalleryTestWidget(themeMode: ThemeMode.light),
        );
        await tester.pumpAndSettle();

        expect(find.text('Technical Portfolio'), findsOneWidget);
        expect(find.text('OpenPro Edge-AI Graph Architecture'), findsOneWidget);
        expect(find.text('Neural Talent Vector Matcher'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Open detail modal in 800x360 landscape viewport
        await tester.tap(find.byKey(const Key('portfolio_card_mock_port_1')));
        await tester.pumpAndSettle();

        expect(find.text('System Architecture Diagram'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
