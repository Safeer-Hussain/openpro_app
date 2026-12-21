# Changelog

All notable changes to OpenPro will be documented in this file.

## [1.0.3+4] - 2026-12-21

### Added
- **Company Culture and Review Scorecard (Sprint 11):**
  - Added `CompanyScorecard`, `DimensionRating`, `VerifiedEmployeeReview`, and `ScorecardDimension` domain models covering Engineering Velocity, Mentorship, Work-Life Balance, Tech Stack Modernity, and Remote Flexibility alongside Compensation Satisfaction and Leadership metrics.
  - Added SQLite persistence (`company_scorecards` table), seeded enterprise company benchmarks, and `ScorecardRepository` / `ScorecardRepositoryInterface` supporting weighted review aggregation.
  - Implemented `CompanyScorecardViewModel` registered via `get_it` and `MultiProvider`.
  - Built `CompanyScorecardView` (5-point ratings rendered with `LinearProgressIndicator` bars, verified employee review feed, `CompanyScorecardModal`, and validated `SubmitCompanyReviewModal`) wired into `JobCard` and `JobFeedView` landscape detail panes.
  - Added comprehensive unit and widget tests in `test/unit/company_scorecard_test.dart` and `test/widget/company_scorecard_view_test.dart`.

## [1.0.2+3] - 2026-11-30

### Added
- **Technical Portfolio Media Gallery (Sprint 10):**
  - Added `PortfolioProject` domain entity, `PortfolioCategory` classification, and `PortfolioRepositoryInterface` / `PortfolioRepository` backed by SQLite `portfolio_projects` table.
  - Built `PortfolioViewModel` supporting category filtering, immutable state updates, URL validation, and full CRUD persistence.
  - Implemented responsive `PortfolioGallery` grid (`mainAxisExtent: 236`), interactive `PortfolioArchitectureDiagram` vector layer visualizer, `PortfolioProjectDetailModal`, and validated Add/Edit form modal (`PortfolioProjectFormModal`) integrated into `ProfileView`.
  - Added full unit and widget test suites in `test/unit/portfolio_viewmodel_test.dart` and `test/widget/portfolio_gallery_test.dart`.

## [1.0.1+2] - 2026-11-18

### Added
- **Offline Queue and Sync Engine (Sprint 09):**
  - Implemented SQLite `sync_queue` table with mutation payload persistence.
  - Built `SyncMutationEntity`, `OfflineSyncQueue`, and `SyncManager` supporting FIFO sequential replay of offline mutations.
  - Added real-time connectivity listener via `connectivity_plus` that automatically replays pending operations upon connection restore.
  - Added `OfflineSyncModal` interface providing live queue inspection, retry handling, and manual synchronization.
  - Integrated offline sync queue indicator and badge into `AdaptiveScaffold` top bar.
  - Added comprehensive test suites in `test/unit/offline_sync_queue_test.dart` and `test/widget/offline_sync_modal_test.dart`.

### Changed
- Configured `analysis_options.yaml` to ignore deprecated Flutter 3.50+ member notices.
- Updated `tool/sprint_gate.dart` to execute static analysis with `--no-fatal-infos`.
- Added GitHub Actions release workflow `.github/workflows/release.yml` for automated APK publishing.

## [1.0.0+1] - 2026-11-17

### Added
- **Push Notification History Center (Sprint 08):** Centralized notification history with SQLite persistence and category filters.
- **Application Stage Progression Pipeline (Sprint 07):** Interactive Kanban tracker for candidate applications.
- **Resume PDF Generator and Exporter (Sprint 06):** On-device standardized executive resume export.
- **Recruiter Direct InMail Simulator (Sprint 05):** Inbound outreach messaging and templated replies.
- **Markdown Technical Post Editor (Sprint 04):** Dual-mode live preview markdown composer.
- **Interview Availability Calendar Picker (Sprint 03):** Multi-slot interview scheduling modal.
- **Interactive Skill Endorsement Graph (Sprint 02):** Peer endorsements with avatar clusters.
- **Salary Band Percentile Calculator (Sprint 01):** Interactive compensation benchmark tool.
