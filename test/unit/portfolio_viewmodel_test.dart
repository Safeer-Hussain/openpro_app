import 'package:flutter_test/flutter_test.dart';
import 'package:open_pro/domain/entities/portfolio_project.dart';
import 'package:open_pro/presentation/profile/viewmodels/portfolio_viewmodel.dart';

import '../helpers/mock_repositories.dart';

void main() {
  group('PortfolioProject Entity Tests', () {
    test('Supports copyWith, enum parsing, and serialization parity', () {
      final now = DateTime.now();
      final project = PortfolioProject(
        id: 'port_unit_1',
        userId: 'usr_safeer_001',
        title: 'Distributed Sync Architecture',
        description: 'Offline-first persistence with FIFO outbox queue.',
        category: PortfolioCategory.architecture,
        techStack: const ['Flutter', 'Dart', 'SQLite WAL'],
        repositoryUrl: 'https://github.com/Safeer-Hussain/sync-engine',
        liveDemoUrl: 'https://openpro.dev',
        architectureSummary: 'Client -> Outbox -> Worker -> Remote Ledger',
        architectureNodes: const ['Client', 'Outbox', 'Worker', 'Ledger'],
        mediaAsset: 'assets/images/flutter_architects.png',
        impactMetric: '99.99% Uptime',
        starsCount: 150,
        createdAt: now,
      );

      final map = project.toMap();
      expect(map['id'], equals('port_unit_1'));
      expect(map['category'], equals('architecture'));
      expect(map['stars_count'], equals(150));

      final fromMap = PortfolioProject.fromMap(map);
      expect(fromMap.id, equals(project.id));
      expect(fromMap.title, equals(project.title));
      expect(fromMap.category, equals(PortfolioCategory.architecture));
      expect(fromMap.techStack, equals(['Flutter', 'Dart', 'SQLite WAL']));
      expect(
        fromMap.architectureNodes,
        equals(['Client', 'Outbox', 'Worker', 'Ledger']),
      );
      expect(fromMap.impactMetric, equals('99.99% Uptime'));

      final updated = project.copyWith(
        title: 'Updated Sync Architecture',
        category: PortfolioCategory.mobileApp,
      );
      expect(updated.title, equals('Updated Sync Architecture'));
      expect(updated.category, equals(PortfolioCategory.mobileApp));
      expect(project.title, equals('Distributed Sync Architecture'));
    });

    test('PortfolioCategory.fromString parses all labels and fallbacks', () {
      expect(
        PortfolioCategory.fromString('architecture'),
        equals(PortfolioCategory.architecture),
      );
      expect(
        PortfolioCategory.fromString('mobileApp'),
        equals(PortfolioCategory.mobileApp),
      );
      expect(
        PortfolioCategory.fromString('AI & ML Pipeline'),
        equals(PortfolioCategory.aiEngine),
      );
      expect(
        PortfolioCategory.fromString('Open Source SDK'),
        equals(PortfolioCategory.openSource),
      );
      expect(
        PortfolioCategory.fromString('unknown_value'),
        equals(PortfolioCategory.architecture),
      );
    });
  });

  group('PortfolioViewModel Unit Tests', () {
    late MockPortfolioRepository mockRepo;
    late PortfolioViewModel viewModel;

    setUp(() async {
      mockRepo = MockPortfolioRepository();
      viewModel = PortfolioViewModel(repository: mockRepo);
      await Future<void>.delayed(Duration.zero);
    });

    test(
      'Initializes with repository projects and calculates category counts',
      () {
        expect(viewModel.isLoading, isFalse);
        expect(viewModel.projects.length, equals(2));
        expect(viewModel.countForCategory(null), equals(2));
        expect(
          viewModel.countForCategory(PortfolioCategory.architecture),
          equals(1),
        );
        expect(
          viewModel.countForCategory(PortfolioCategory.aiEngine),
          equals(1),
        );
        expect(
          viewModel.countForCategory(PortfolioCategory.mobileApp),
          equals(0),
        );
      },
    );

    test('Filters projects by category accurately', () {
      viewModel.setCategory(PortfolioCategory.aiEngine);
      expect(viewModel.filteredProjects.length, equals(1));
      expect(
        viewModel.filteredProjects.first.title,
        equals('Neural Talent Vector Matcher'),
      );

      viewModel.setCategory(PortfolioCategory.openSource);
      expect(viewModel.filteredProjects, isEmpty);

      viewModel.setCategory(null);
      expect(viewModel.filteredProjects.length, equals(2));
    });

    test('addProject prepends new item and persists to repository', () async {
      final created = await viewModel.addProject(
        title: 'Realtime Telemetry Mesh',
        description:
            'High-frequency telemetry ingestion pipeline for mobile devices.',
        category: PortfolioCategory.openSource,
        techStack: ['Dart FFI', 'gRPC', 'SQLite'],
        repositoryUrl: 'https://github.com/Safeer-Hussain/telemetry-mesh',
        architectureSummary: 'Sensor -> Isolates -> Binary Frame -> Sink',
        architectureNodes: ['Sensor', 'Isolates', 'Frame', 'Sink'],
        impactMetric: '0.2ms Latency',
      );

      expect(viewModel.projects.length, equals(3));
      expect(viewModel.projects.first.id, equals(created.id));
      expect(viewModel.projects.first.title, equals('Realtime Telemetry Mesh'));

      final repoItems = await mockRepo.getProjects();
      expect(repoItems.length, equals(3));
    });

    test(
      'updateProject replaces item immutably and persists changes',
      () async {
        final existing = viewModel.projects.first;
        final edited = existing.copyWith(
          title: 'OpenPro v2 Graph Architecture',
          impactMetric: '120 FPS Guaranteed',
        );

        await viewModel.updateProject(edited);

        final inVm = viewModel.projects.firstWhere((p) => p.id == existing.id);
        expect(inVm.title, equals('OpenPro v2 Graph Architecture'));
        expect(inVm.impactMetric, equals('120 FPS Guaranteed'));

        final repoItems = await mockRepo.getProjects();
        final inRepo = repoItems.firstWhere((p) => p.id == existing.id);
        expect(inRepo.title, equals('OpenPro v2 Graph Architecture'));
      },
    );

    test('deleteProject removes item from state and repository', () async {
      final targetId = viewModel.projects.first.id;
      await viewModel.deleteProject(targetId);

      expect(viewModel.projects.length, equals(1));
      expect(viewModel.projects.any((p) => p.id == targetId), isFalse);

      final repoItems = await mockRepo.getProjects();
      expect(repoItems.length, equals(1));
    });

    test('isValidUrl validates repository and demo URLs strictly', () {
      expect(
        PortfolioViewModel.isValidUrl(
          'https://github.com/Safeer-Hussain/openpro_app',
        ),
        isTrue,
      );
      expect(PortfolioViewModel.isValidUrl('http://localhost:8080'), isTrue);
      expect(PortfolioViewModel.isValidUrl(''), isFalse);
      expect(PortfolioViewModel.isValidUrl('not-a-valid-url'), isFalse);
      expect(PortfolioViewModel.isValidUrl('ftp://invalid.com'), isFalse);
    });
  });
}
