import 'dart:convert';

import 'package:flutter/material.dart';

enum PortfolioCategory {
  architecture,
  mobileApp,
  aiEngine,
  openSource;

  String get label {
    switch (this) {
      case PortfolioCategory.architecture:
        return 'System Architecture';
      case PortfolioCategory.mobileApp:
        return 'Mobile Platform';
      case PortfolioCategory.aiEngine:
        return 'AI & ML Pipeline';
      case PortfolioCategory.openSource:
        return 'Open Source SDK';
    }
  }

  String get shortLabel {
    switch (this) {
      case PortfolioCategory.architecture:
        return 'Architecture';
      case PortfolioCategory.mobileApp:
        return 'Mobile';
      case PortfolioCategory.aiEngine:
        return 'AI Engine';
      case PortfolioCategory.openSource:
        return 'Open Source';
    }
  }

  IconData get icon {
    switch (this) {
      case PortfolioCategory.architecture:
        return Icons.account_tree_outlined;
      case PortfolioCategory.mobileApp:
        return Icons.smartphone_rounded;
      case PortfolioCategory.aiEngine:
        return Icons.psychology_outlined;
      case PortfolioCategory.openSource:
        return Icons.code_rounded;
    }
  }

  static PortfolioCategory fromString(String value) {
    final normalized = value.toLowerCase().trim();
    for (final category in PortfolioCategory.values) {
      if (category.name.toLowerCase() == normalized ||
          category.label.toLowerCase() == normalized) {
        return category;
      }
    }
    if (normalized.contains('ai') || normalized.contains('ml')) {
      return PortfolioCategory.aiEngine;
    }
    if (normalized.contains('mobile') || normalized.contains('app')) {
      return PortfolioCategory.mobileApp;
    }
    if (normalized.contains('open') || normalized.contains('sdk')) {
      return PortfolioCategory.openSource;
    }
    return PortfolioCategory.architecture;
  }
}

class PortfolioProject {
  final String id;
  final String userId;
  final String title;
  final String description;
  final PortfolioCategory category;
  final List<String> techStack;
  final String repositoryUrl;
  final String liveDemoUrl;
  final String architectureSummary;
  final List<String> architectureNodes;
  final String mediaAsset;
  final String impactMetric;
  final int starsCount;
  final DateTime createdAt;

  const PortfolioProject({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.techStack,
    required this.repositoryUrl,
    this.liveDemoUrl = '',
    required this.architectureSummary,
    required this.architectureNodes,
    this.mediaAsset = '',
    this.impactMetric = '',
    this.starsCount = 0,
    required this.createdAt,
  });

  PortfolioProject copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    PortfolioCategory? category,
    List<String>? techStack,
    String? repositoryUrl,
    String? liveDemoUrl,
    String? architectureSummary,
    List<String>? architectureNodes,
    String? mediaAsset,
    String? impactMetric,
    int? starsCount,
    DateTime? createdAt,
  }) {
    return PortfolioProject(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      techStack: techStack ?? this.techStack,
      repositoryUrl: repositoryUrl ?? this.repositoryUrl,
      liveDemoUrl: liveDemoUrl ?? this.liveDemoUrl,
      architectureSummary: architectureSummary ?? this.architectureSummary,
      architectureNodes: architectureNodes ?? this.architectureNodes,
      mediaAsset: mediaAsset ?? this.mediaAsset,
      impactMetric: impactMetric ?? this.impactMetric,
      starsCount: starsCount ?? this.starsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'category': category.name,
      'tech_stack': jsonEncode(techStack),
      'repository_url': repositoryUrl,
      'live_demo_url': liveDemoUrl,
      'architecture_summary': architectureSummary,
      'architecture_nodes': jsonEncode(architectureNodes),
      'media_asset': mediaAsset,
      'impact_metric': impactMetric,
      'stars_count': starsCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory PortfolioProject.fromMap(Map<String, dynamic> map) {
    List<String> parseStringList(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      try {
        final decoded = jsonDecode(raw.toString());
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
      return raw
          .toString()
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final createdStr =
        map['created_at'] as String? ?? DateTime.now().toIso8601String();

    return PortfolioProject(
      id: map['id'] as String? ?? '',
      userId: map['user_id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: PortfolioCategory.fromString(
        map['category'] as String? ?? 'architecture',
      ),
      techStack: parseStringList(map['tech_stack']),
      repositoryUrl: map['repository_url'] as String? ?? '',
      liveDemoUrl: map['live_demo_url'] as String? ?? '',
      architectureSummary: map['architecture_summary'] as String? ?? '',
      architectureNodes: parseStringList(map['architecture_nodes']),
      mediaAsset: map['media_asset'] as String? ?? '',
      impactMetric: map['impact_metric'] as String? ?? '',
      starsCount: (map['stars_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(createdStr) ?? DateTime.now(),
    );
  }
}
