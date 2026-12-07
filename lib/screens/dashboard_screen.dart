// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import '../models/tool_item.dart';
import '../services/tools_loader_service.dart';
import '../widgets/category_progress_card.dart';
import '../widgets/summary_header.dart';
import '../widgets/tool_tile.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ToolsLoaderService _loaderService = ToolsLoaderService();
  final TextEditingController _searchController = TextEditingController();

  EcosystemSummary? _summary;
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedCategory = 'ALL';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _refreshData(runScript: false);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData({required bool runScript}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final syncResult = await _loaderService.syncAndLoad(runScript: runScript);
      if (!mounted) return;

      final validCategories = {'ALL', ...syncResult.summary.categoryProgress.keys};
      setState(() {
        _summary = syncResult.summary;
        if (!validCategories.contains(_selectedCategory)) {
          _selectedCategory = 'ALL';
        }
        _isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            runScript && syncResult.ranPythonScript
                ? 'اسکریپت پایتون اجرا و آمار tools.json به‌روز شد.'
                : 'آمار از فایل محلی رفرش شد.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<ToolItem> _filteredTools(List<ToolItem> tools) {
    return tools.where((tool) {
      final matchesCategory =
          _selectedCategory == 'ALL' || tool.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          tool.name.toLowerCase().contains(_searchQuery) ||
          tool.category.toLowerCase().contains(_searchQuery) ||
          tool.version.toLowerCase().contains(_searchQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final categories = summary == null
        ? const <String>['ALL']
        : <String>['ALL', ...summary.categoryProgress.keys.toList()..sort()];
    final filteredTools =
    summary == null ? const <ToolItem>[] : _filteredTools(summary.tools);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Datapackverse Dashboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : () => _refreshData(runScript: false),
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 4),
            child: FilledButton.tonalIcon(
              onPressed: _isLoading ? null : () => _refreshData(runScript: true),
              icon: _isLoading
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.cloud_sync),
              label: const Text('Sync'),
            ),
          ),
        ],
      ),
      body: _isLoading && summary == null
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && summary == null
          ? _ErrorView(
        message: _errorMessage!,
        onRetry: () => _refreshData(runScript: false),
      )
          : summary == null
          ? const SizedBox.shrink()
          : RefreshIndicator(
        onRefresh: () => _refreshData(runScript: false),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_errorMessage != null) ...[
              MaterialBanner(
                content: Text('خطا در به‌روزرسانی: $_errorMessage'),
                actions: [
                  TextButton(
                    onPressed: () => _refreshData(runScript: false),
                    child: const Text('تلاش مجدد'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            SummaryHeader(summary: summary),
            const SizedBox(height: 16),
            CategoryProgressCard(
              categoryProgress: summary.categoryProgress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'جستجوی ابزار، دسته یا نسخه...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _searchController.clear(),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(
                        category == 'ALL' ? 'همه دسته‌ها' : category,
                      ),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'لیست ابزارها (${filteredTools.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (filteredTools.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('هیچ ابزاری با این فیلتر پیدا نشد.'),
                ),
              )
            else
              ...filteredTools.map((tool) => ToolTile(tool: tool)),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('تلاش مجدد'),
            ),
          ],
        ),
      ),
    );
  }
}