// lib/services/tools_loader_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import '../models/tool_item.dart';

class SyncResult {
  final EcosystemSummary summary;
  final bool ranPythonScript;
  final String? scriptLog;

  const SyncResult({
    required this.summary,
    required this.ranPythonScript,
    this.scriptLog,
  });
}

class ToolsLoaderService {
  static const String _assetPath = 'assets/tools.json';
  static const String _scriptRelativePath = 'script/generate_checklist.py';

  Directory? _resolveProjectRoot() {
    if (kIsWeb) return null;

    final candidates = <Directory>[
      Directory.current,
      File(Platform.resolvedExecutable).parent,
      File(Platform.resolvedExecutable).parent.parent.parent,
    ];

    for (final dir in candidates) {
      var current = dir.absolute;
      for (int i = 0; i < 6; i++) {
        final hasJson = File('${current.path}/$_assetPath').existsSync();
        final hasScript = File('${current.path}/$_scriptRelativePath').existsSync();
        if (hasJson && hasScript) {
          return current;
        }
        final parent = current.parent;
        if (parent.path == current.path) break;
        current = parent;
      }
    }
    return null;
  }

  Future<SyncResult> syncAndLoad({bool runScript = true}) async {
    String rawJson;
    bool ranScript = false;
    String? scriptLog;

    final projectRoot = _resolveProjectRoot();

    if (!kIsWeb && runScript && projectRoot != null) {
      final pythonExecutable = Platform.isWindows ? 'python' : 'python3';
      final result = await Process.run(
        pythonExecutable,
        [_scriptRelativePath],
        workingDirectory: projectRoot.path,
        runInShell: true,
      );

      ranScript = true;
      final out = result.stdout?.toString().trim() ?? '';
      final err = result.stderr?.toString().trim() ?? '';
      scriptLog = [out, err].where((s) => s.isNotEmpty).join('\n');

      if (result.exitCode != 0) {
        throw ProcessException(
          pythonExecutable,
          [_scriptRelativePath],
          scriptLog.isNotEmpty ? scriptLog : 'اسکریپت پایتون با خطا متوقف شد.',
          result.exitCode,
        );
      }

      final diskFile = File('${projectRoot.path}/$_assetPath');
      rawJson = await diskFile.readAsString(encoding: utf8);
    } else {
      rawJson = await rootBundle.loadString(_assetPath);
    }

    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('ساختار tools.json باید یک لیست (JSON Array) باشد.');
    }

    final List<ToolItem> tools = [];
    for (final item in decoded) {
      if (item is Map) {
        tools.add(ToolItem.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    if (tools.isEmpty) {
      return SyncResult(
        summary: EcosystemSummary(
          tools: const [],
          overallProgress: 0,
          categoryProgress: const {},
          lastUpdated: DateTime.now(),
        ),
        ranPythonScript: ranScript,
        scriptLog: scriptLog,
      );
    }

    double totalScore = 0;
    final Map<String, List<double>> groupedScores = {};

    for (final tool in tools) {
      final score = tool.progressPercent.toDouble();
      totalScore += score;
      groupedScores.putIfAbsent(tool.category, () => []).add(score);
    }

    final double overallProgress = totalScore / tools.length;
    final Map<String, double> categoryProgress = {
      for (final entry in groupedScores.entries)
        entry.key: entry.value.reduce((a, b) => a + b) / entry.value.length,
    };

    return SyncResult(
      summary: EcosystemSummary(
        tools: tools,
        overallProgress: overallProgress,
        categoryProgress: categoryProgress,
        lastUpdated: DateTime.now(),
      ),
      ranPythonScript: ranScript,
      scriptLog: scriptLog,
    );
  }
}