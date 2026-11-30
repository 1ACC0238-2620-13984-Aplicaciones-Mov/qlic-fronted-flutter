import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/util/format.dart';
import '../../core/widgets/error_view.dart';
import '../../monitoring/presentation/devices_controller.dart';
import '../data/alert_dto.dart';
import 'alerts_controller.dart';
import 'thresholds_page.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  void _openThresholds(BuildContext context) {
    final waterPointIds = context.read<DevicesController>().waterPointIds;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ThresholdsPage(waterPointIds: waterPointIds),
      ),
    );
  }

  Future<void> _acknowledge(
      BuildContext context,
      AlertsController c,
      AlertDto alert,
      ) async {
    final s = AppStrings.of(context);
    final action = await showDialog<String>(
      context: context,
      builder: (_) => const _AcknowledgeDialog(),
    );
    if (action == null || !context.mounted) return;
    final error = await c.acknowledge(alert.id, action, s);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? s.t('alertAttended'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = context.watch<AlertsController>();

    final Widget body;
    if (c.loading && c.alerts.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (c.hasError && c.alerts.isEmpty) {
      body = ErrorView(
        message: c.errorMessage(s),
        retryLabel: s.t('retry'),
        onRetry: c.load,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: c.load,
        child: c.alerts.isEmpty
            ? ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 120),
            Center(child: Text(s.t('noAlerts'), textAlign: TextAlign.center)),
          ],
        )
            : ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: c.alerts.length,
          itemBuilder: (_, i) => _AlertCard(
            alert: c.alerts[i],
            onAcknowledge: () => _acknowledge(context, c, c.alerts[i]),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('navAlerts')),
        actions: [
          IconButton(
            onPressed: () => _openThresholds(context),
            icon: const Icon(Icons.tune),
            tooltip: s.t('thresholds'),
          ),
          IconButton(
            onPressed: c.loading ? null : c.load,
            icon: const Icon(Icons.refresh),
            tooltip: s.t('retry'),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.onAcknowledge});

  final AlertDto alert;
  final VoidCallback onAcknowledge;

  Color _urgencyColor() {
    switch (alert.urgency) {
      case 'CRITICAL':
        return Colors.red.shade700;
      case 'MODERATE':
        return Colors.orange.shade800;
      default:
        return Colors.blue.shade700;
    }
  }

  String _label(AppStrings s, String prefix, String value) {
    final key = '$prefix$value';
    return s.t(key) == key ? value : s.t(key);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final isActive = alert.state == 'ACTIVE';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Pill(
                  label: _label(s, 'urgency', alert.urgency),
                  color: _urgencyColor(),
                ),
                if (!isActive) ...[
                  const SizedBox(width: 8),
                  _Pill(
                    label: _label(s, 'state', alert.state),
                    color: Colors.green.shade700,
                  ),
                ],
                const Spacer(),
                Text(formatDateTime(alert.detectedAt), style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),
            Text(s.t('recommendedAction'), style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(alert.recommendedAction),
            if (alert.acknowledgedAction != null) ...[
              const SizedBox(height: 12),
              Text(s.t('actionTaken'), style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(alert.acknowledgedAction!),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${s.t('estimatedVolume')}: '
                        '${alert.estimatedVolumeLiters.toStringAsFixed(1)} L',
                  ),
                ),
                Text(
                  '${s.t('estimatedCost')}: '
                      'S/ ${alert.estimatedCostSoles.toStringAsFixed(2)}',
                ),
              ],
            ),
            if (isActive)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onAcknowledge,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(s.t('markAttended')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AcknowledgeDialog extends StatefulWidget {
  const _AcknowledgeDialog();

  @override
  State<_AcknowledgeDialog> createState() => _AcknowledgeDialogState();
}

class _AcknowledgeDialogState extends State<_AcknowledgeDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = AppStrings.of(context).t('errActionRequired'));
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return AlertDialog(
      title: Text(s.t('markAttended')),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: s.t('actionTaken'),
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.t('cancel')),
        ),
        TextButton(onPressed: _submit, child: Text(s.t('save'))),
      ],
    );
  }
}