import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_feedback.dart';
import '../../../domain/entities/portfolio_project.dart';
import '../viewmodels/portfolio_viewmodel.dart';

class PortfolioGallery extends StatelessWidget {
  const PortfolioGallery({super.key});

  PortfolioViewModel? _tryWatchViewModel(BuildContext context) {
    try {
      return Provider.of<PortfolioViewModel>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = _tryWatchViewModel(context);
    if (vm == null) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final items = vm.filteredProjects;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.architecture_rounded,
                size: 18,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Technical Portfolio',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${vm.projects.length} Systems',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              TextButton.icon(
                key: const Key('portfolio_add_button'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text(
                  'Add',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                onPressed: () {
                  _openFormModal(context, vm, null);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildCategoryChips(context, vm, colorScheme),
          const SizedBox(height: 12),
          if (vm.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty)
            _buildEmptyState(context, vm, colorScheme)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 560 ? 2 : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 236,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final project = items[index];
                    return _PortfolioProjectCard(
                      project: project,
                      onTap: () => _openDetailModal(context, vm, project),
                      onCopyRepo: () =>
                          _copyRepositoryLink(context, project.repositoryUrl),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(
    BuildContext context,
    PortfolioViewModel vm,
    ColorScheme colorScheme,
  ) {
    final categories = <PortfolioCategory?>[null, ...PortfolioCategory.values];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: categories.map((category) {
          final isSelected = vm.selectedCategory == category;
          final label = category == null ? 'All' : category.shortLabel;
          final count = vm.countForCategory(category);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              key: Key(
                'portfolio_chip_${category == null ? 'all' : category.name}',
              ),
              selected: isSelected,
              showCheckmark: false,
              avatar: Icon(
                category == null ? Icons.apps_rounded : category.icon,
                size: 14,
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
              label: Text(
                '$label ($count)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                ),
              ),
              backgroundColor: colorScheme.surfaceContainerHighest,
              selectedColor: colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              onSelected: (_) => vm.setCategory(category),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    PortfolioViewModel vm,
    ColorScheme colorScheme,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.dashboard_customize_outlined,
            size: 32,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            'No Portfolio Projects in Category',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Showcase system architecture diagrams, shipped apps, and production repositories.',
            style: TextStyle(
              fontSize: 11.5,
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Add Portfolio Item'),
            onPressed: () => _openFormModal(context, vm, null),
          ),
        ],
      ),
    );
  }

  Future<void> _copyRepositoryLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      AppFeedback.showSuccess(context, 'Repository link copied to clipboard.');
    }
  }

  void _openDetailModal(
    BuildContext context,
    PortfolioViewModel vm,
    PortfolioProject project,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PortfolioProjectDetailModal(
        project: project,
        viewModel: vm,
        onEditRequested: (proj) {
          _openFormModal(context, vm, proj);
        },
      ),
    );
  }

  void _openFormModal(
    BuildContext context,
    PortfolioViewModel vm,
    PortfolioProject? existingProject,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PortfolioProjectFormModal(
        viewModel: vm,
        existingProject: existingProject,
      ),
    );
  }
}

class _PortfolioProjectCard extends StatelessWidget {
  final PortfolioProject project;
  final VoidCallback onTap;
  final VoidCallback onCopyRepo;

  const _PortfolioProjectCard({
    required this.project,
    required this.onTap,
    required this.onCopyRepo,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shortRepo = project.repositoryUrl
        .replaceFirst('https://', '')
        .replaceFirst('http://', '');

    return Material(
      key: Key('portfolio_card_${project.id}'),
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // System Architecture Schematic Header Preview
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: _buildMiniNodes(colorScheme)),
                      ),
                    ),
                    if (project.impactMetric.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          project.impactMetric,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Category Icon & Title
              Row(
                children: [
                  Icon(
                    project.category.icon,
                    size: 15,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      project.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Description (clamped to 2 lines)
              Text(
                project.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.3,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              // Tech Stack Chips
              SizedBox(
                height: 24,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: project.techStack.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 4),
                  itemBuilder: (context, idx) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: Text(
                        project.techStack[idx],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Spacer(),
              Divider(
                height: 12,
                thickness: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
              // Footer Row: Repo link & Inspect prompt
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      key: Key('repo_link_${project.id}'),
                      onTap: onCopyRepo,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Icon(
                              Icons.link_rounded,
                              size: 13,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                shortRepo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.secondary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Inspect',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMiniNodes(ColorScheme colorScheme) {
    final nodes = project.architectureNodes.isNotEmpty
        ? project.architectureNodes
        : ['Client', 'State', 'Storage'];

    final widgets = <Widget>[];
    for (var i = 0; i < nodes.length; i++) {
      widgets.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: i == 0
                ? colorScheme.primary.withValues(alpha: 0.16)
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: i == 0
                  ? colorScheme.primary.withValues(alpha: 0.5)
                  : colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Text(
            nodes[i],
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: i == 0 ? colorScheme.primary : colorScheme.onSurface,
            ),
          ),
        ),
      );
      if (i < nodes.length - 1) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 11,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        );
      }
    }
    return widgets;
  }
}

class PortfolioArchitectureDiagram extends StatelessWidget {
  final PortfolioProject project;

  const PortfolioArchitectureDiagram({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final nodes = project.architectureNodes.isNotEmpty
        ? project.architectureNodes
        : ['Presentation', 'ViewModel', 'Domain', 'SQLite'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hub_outlined, size: 16, color: colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'System Architecture Diagram',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${nodes.length} Layers',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < nodes.length; i++) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          nodes[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < nodes.length - 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        Icons.trending_flat_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              project.architectureSummary,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PortfolioProjectDetailModal extends StatelessWidget {
  final PortfolioProject project;
  final PortfolioViewModel viewModel;
  final ValueChanged<PortfolioProject> onEditRequested;

  const PortfolioProjectDetailModal({
    super.key,
    required this.project,
    required this.viewModel,
    required this.onEditRequested,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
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
                // Title & Category Header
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
                        project.category.icon,
                        size: 22,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  project.category.label,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              if (project.impactMetric.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.tertiaryContainer,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    project.impactMetric,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onTertiaryContainer,
                                    ),
                                  ),
                                ),
                            ],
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
                const SizedBox(height: 14),
                if (project.mediaAsset.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 110,
                      width: double.infinity,
                      child: Image.asset(
                        project.mediaAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: colorScheme.surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.schema_outlined,
                            size: 36,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                // Interactive System Architecture Diagram
                PortfolioArchitectureDiagram(project: project),
                const SizedBox(height: 14),
                Text(
                  'Engineering Overview',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  project.description,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Technology Stack',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: project.techStack.map((tech) {
                    return Chip(
                      label: Text(
                        tech,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      side: BorderSide.none,
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                // Links Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.code_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              project.repositoryUrl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            key: const Key('modal_copy_repo_btn'),
                            icon: const Icon(
                              Icons.content_copy_rounded,
                              size: 14,
                            ),
                            label: const Text(
                              'Copy',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: project.repositoryUrl),
                              );
                              if (context.mounted) {
                                AppFeedback.showSuccess(
                                  context,
                                  'Repository URL copied to clipboard.',
                                );
                              }
                            },
                          ),
                        ],
                      ),
                      if (project.liveDemoUrl.isNotEmpty) ...[
                        const Divider(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.open_in_new_rounded,
                              size: 16,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                project.liveDemoUrl,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.secondary,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              key: const Key('modal_copy_demo_btn'),
                              icon: const Icon(
                                Icons.content_copy_rounded,
                                size: 14,
                              ),
                              label: const Text(
                                'Copy',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: project.liveDemoUrl),
                                );
                                if (context.mounted) {
                                  AppFeedback.showSuccess(
                                    context,
                                    'Demo URL copied to clipboard.',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                // Action Buttons: Edit & Delete
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('modal_edit_project_btn'),
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Edit Project'),
                        onPressed: () {
                          Navigator.pop(context);
                          onEditRequested(project);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      key: const Key('modal_delete_project_btn'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: const Text('Delete'),
                      onPressed: () async {
                        await viewModel.deleteProject(project.id);
                        if (context.mounted) {
                          Navigator.pop(context);
                          AppFeedback.showInfo(
                            context,
                            'Portfolio item removed.',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PortfolioProjectFormModal extends StatefulWidget {
  final PortfolioViewModel viewModel;
  final PortfolioProject? existingProject;

  const PortfolioProjectFormModal({
    super.key,
    required this.viewModel,
    this.existingProject,
  });

  @override
  State<PortfolioProjectFormModal> createState() =>
      _PortfolioProjectFormModalState();
}

class _PortfolioProjectFormModalState extends State<PortfolioProjectFormModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _techStackController;
  late final TextEditingController _nodesController;
  late final TextEditingController _archSummaryController;
  late final TextEditingController _repoUrlController;
  late final TextEditingController _liveUrlController;
  late final TextEditingController _impactMetricController;
  late PortfolioCategory _selectedCategory;
  bool _isSaving = false;

  bool get _isEditMode => widget.existingProject != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProject;
    _titleController = TextEditingController(text: p?.title ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _techStackController = TextEditingController(
      text: p != null ? p.techStack.join(', ') : '',
    );
    _nodesController = TextEditingController(
      text: p != null ? p.architectureNodes.join(', ') : '',
    );
    _archSummaryController = TextEditingController(
      text: p?.architectureSummary ?? '',
    );
    _repoUrlController = TextEditingController(text: p?.repositoryUrl ?? '');
    _liveUrlController = TextEditingController(text: p?.liveDemoUrl ?? '');
    _impactMetricController = TextEditingController(
      text: p?.impactMetric ?? '',
    );
    _selectedCategory = p?.category ?? PortfolioCategory.architecture;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _techStackController.dispose();
    _nodesController.dispose();
    _archSummaryController.dispose();
    _repoUrlController.dispose();
    _liveUrlController.dispose();
    _impactMetricController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final techList = _techStackController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final nodesList = _nodesController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (_isEditMode) {
      final updated = widget.existingProject!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        techStack: techList,
        architectureNodes: nodesList,
        architectureSummary: _archSummaryController.text.trim(),
        repositoryUrl: _repoUrlController.text.trim(),
        liveDemoUrl: _liveUrlController.text.trim(),
        impactMetric: _impactMetricController.text.trim(),
      );
      await widget.viewModel.updateProject(updated);
    } else {
      await widget.viewModel.addProject(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        techStack: techList,
        architectureNodes: nodesList,
        architectureSummary: _archSummaryController.text.trim(),
        repositoryUrl: _repoUrlController.text.trim(),
        liveDemoUrl: _liveUrlController.text.trim(),
        impactMetric: _impactMetricController.text.trim(),
      );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.pop(context);
      AppFeedback.showSuccess(
        context,
        _isEditMode
            ? 'Portfolio project updated.'
            : 'Portfolio project published to gallery.',
      );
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
                          _isEditMode
                              ? 'Edit Portfolio Project'
                              : 'Add Portfolio Project',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Category *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: PortfolioCategory.values.map((cat) {
                      final selected = _selectedCategory == cat;
                      return ChoiceChip(
                        key: Key('form_cat_${cat.name}'),
                        label: Text(
                          cat.shortLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurface,
                          ),
                        ),
                        selected: selected,
                        selectedColor: colorScheme.primary,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  _buildLabel('Project Title *', colorScheme),
                  TextFormField(
                    key: const Key('portfolio_form_title'),
                    controller: _titleController,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Distributed Event Mesh Engine',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 3) {
                        return 'Project title must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildLabel('Engineering Description *', colorScheme),
                  TextFormField(
                    key: const Key('portfolio_form_description'),
                    controller: _descriptionController,
                    maxLines: 3,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Describe architecture decisions, scale, and reliability outcomes...',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 10) {
                        return 'Description must be at least 10 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildLabel('Tech Stack (comma-separated) *', colorScheme),
                  TextFormField(
                    key: const Key('portfolio_form_tech'),
                    controller: _techStackController,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Flutter, Dart, SQLite, Provider',
                    ),
                    validator: (v) {
                      final items = (v ?? '')
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();
                      if (items.isEmpty) {
                        return 'At least one technology tag is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildLabel(
                    'Architecture Diagram Nodes (comma-separated) *',
                    colorScheme,
                  ),
                  TextFormField(
                    key: const Key('portfolio_form_nodes'),
                    controller: _nodesController,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Client UI, Provider Store, Domain, DB',
                    ),
                    validator: (v) {
                      final items = (v ?? '')
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();
                      if (items.length < 2) {
                        return 'Enter at least 2 architecture layers separated by commas';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildLabel('Architecture Topology Summary *', colorScheme),
                  TextFormField(
                    key: const Key('portfolio_form_arch_summary'),
                    controller: _archSummaryController,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Offline-first CQRS flow with deterministic SQLite replay.',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Architecture summary is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildLabel('GitHub / Repository URL *', colorScheme),
                  TextFormField(
                    key: const Key('portfolio_form_repo_url'),
                    controller: _repoUrlController,
                    keyboardType: TextInputType.url,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'https://github.com/Safeer-Hussain/project',
                    ),
                    validator: (v) {
                      if (!PortfolioViewModel.isValidUrl(v ?? '')) {
                        return 'Enter a valid http/https repository URL';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Live Demo URL', colorScheme),
                            TextFormField(
                              key: const Key('portfolio_form_live_url'),
                              controller: _liveUrlController,
                              keyboardType: TextInputType.url,
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurface,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'https://openpro.dev',
                              ),
                              validator: (v) {
                                if (v != null &&
                                    v.trim().isNotEmpty &&
                                    !PortfolioViewModel.isValidUrl(v)) {
                                  return 'Invalid URL';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Impact Metric', colorScheme),
                            TextFormField(
                              key: const Key('portfolio_form_impact'),
                              controller: _impactMetricController,
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurface,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'e.g. 99.9% SLA',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      key: const Key('portfolio_form_submit'),
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : Text(
                              _isEditMode ? 'Update Project' : 'Save Project',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }
}
