import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../alerting/data/alert_dto.dart';
import '../../alerting/presentation/alerts_controller.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/summary_card.dart';

enum _Period { week, month, all }

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  _Period _period = _Period.week;

  List<AlertDto> _inPeriod(List<AlertDto> alerts) {
    final days = switch (_period) {
      _Period.week => 7,
      _Period.month => 30,
      _Period.all => null,
    };
    if (days == null) return alerts;
    final limit = DateTime.now().subtract(Duration(days: days));
    return alerts.where((a) {
      final date = DateTime.tryParse(a.detectedAt);
      return date != null && date.isAfter(limit);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final c = context.watch<AlertsController>();

    final Widget content;
    if (c.loading && c.alerts.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (c.hasError && c.alerts.isEmpty) {
      content = ErrorView(
        message: c.errorMessage(s),
        retryLabel: s.t('retry'),
        onRetry: c.load,
      );
    } else {
      final list = _inPeriod(c.alerts);
      final volume = list.fold<double>(0, (sum, a) => sum + a.estimatedVolumeLiters);
      final cost = list.fold<double>(0, (sum, a) => sum + a.estimatedCostSoles);
      int count(String urgency) => list.where((a) => a.urgency == urgency).length;

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  icon: Icons.notifications_active_outlined,
                  value: '${list.length}',
                  label: s.t('reportAlertsCount'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  icon: Icons.water_drop_outlined,
                  value: '${volume.toStringAsFixed(1)} L',
                  label: s.t('estimatedVolume'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SummaryCard(
            icon: Icons.payments_outlined,
            value: 'S/ ${cost.toStringAsFixed(2)}',
            label: s.t('estimatedCost'),
          ),
          const SizedBox(height: 24),
          Text(s.t('reportByUrgency'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (list.isEmpty)
            Text(s.t('noAlertsInPeriod'))
          else
            Card(
              child: Column(
                children: [
                  _UrgencyRow(
                    label: s.t('urgencyCRITICAL'),
                    count: count('CRITICAL'),
                    color: Colors.red.shade700,
                  ),
                  _UrgencyRow(
                    label: s.t('urgencyMODERATE'),
                    count: count('MODERATE'),
                    color: Colors.orange.shade800,
                  ),
                  _UrgencyRow(
                    label: s.t('urgencyINFORMATIONAL'),
                    count: count('INFORMATIONAL'),
                    color: Colors.blue.shade700,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text(s.t('reportNote'), style: theme.textTheme.bodySmall),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.t('navReports'))),
      body: RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<_Period>(
              segments: [
                ButtonSegment(value: _Period.week, label: Text(s.t('periodWeek'))),
                ButtonSegment(value: _Period.month, label: Text(s.t('periodMonth'))),
                ButtonSegment(value: _Period.all, label: Text(s.t('periodAll'))),
              ],
              selected: {_period},
              onSelectionChanged: (selection) =>
                  setState(() => _period = selection.first),
            ),
            const SizedBox(height: 16),
            content,
          ],
        ),
      ),
    );
  }
}

class _UrgencyRow extends StatelessWidget {
  const _UrgencyRow({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text('$count', style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}