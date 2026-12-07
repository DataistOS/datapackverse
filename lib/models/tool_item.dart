// lib/models/tool_item.dart
class ToolItem {
  final String name;
  final String version;
  final String category;
  final String? description;
  final String? status;

  const ToolItem({
    required this.name,
    required this.version,
    required this.category,
    this.description,
    this.status,
  });

  factory ToolItem.fromJson(Map<String, dynamic> json) {
    return ToolItem(
      name: (json['name'] ?? 'unknown').toString(),
      version: (json['version'] ?? '0.0.0').toString(),
      category: (json['category'] ?? 'uncategorized').toString(),
      description: json['description']?.toString(),
      status: json['status']?.toString(),
    );
  }

  int get progressPercent {
    final cleanVersion = version.split('-').first.trim();
    final parts = cleanVersion.split('.');
    if (parts.length < 3) return 5;

    final major = int.tryParse(parts[0]);
    final minor = int.tryParse(parts[1]);
    final patch = int.tryParse(parts[2]);

    if (major == null || minor == null || patch == null) return 5;
    if (major >= 1) return 100;
    if (minor > 0) {
      final calc = 20 + (minor * 10);
      return calc > 90 ? 90 : calc;
    }
    if (patch > 0) {
      final calc = patch * 5;
      return calc > 15 ? 15 : calc;
    }
    return 5;
  }

  double get progressFraction => progressPercent / 100.0;
}

class EcosystemSummary {
  final List<ToolItem> tools;
  final double overallProgress;
  final Map<String, double> categoryProgress;
  final DateTime lastUpdated;

  const EcosystemSummary({
    required this.tools,
    required this.overallProgress,
    required this.categoryProgress,
    required this.lastUpdated,
  });
}