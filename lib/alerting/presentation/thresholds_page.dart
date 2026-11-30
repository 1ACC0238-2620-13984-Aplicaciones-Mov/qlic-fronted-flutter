import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/session/session_notifier.dart';
import '../../core/widgets/error_view.dart';
import '../data/alert_api.dart';
import '../data/threshold_dto.dart';
import 'thresholds_controller.dart';

class ThresholdsPage extends StatefulWidget {
  const ThresholdsPage({super.key, required this.waterPointIds});

  final List<String> waterPointIds;

  @override
  State<ThresholdsPage> createState() => _ThresholdsPageState();
}

class _ThresholdsPageState extends State<ThresholdsPage> {
  late final ThresholdsController _controller;

  @override
  void initState() {
    super.initState();
    final accountId = context.read<SessionNotifier>().session?.accountId ?? '';
    _controller = ThresholdsController(context.read<AlertApi>(), accountId)..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('thresholds'))),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final c = _controller;
          if (widget.waterPointIds.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(s.t('noWaterPoints'), textAlign: TextAlign.center),
              ),
            );
          }
          if (c.loading && c.thresholds.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (c.hasError && c.thresholds.isEmpty) {
            return ErrorView(
              message: c.errorMessage(s),
              retryLabel: s.t('retry'),
              onRetry: c.load,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(s.t('thresholdsIntro')),
              const SizedBox(height: 16),
              for (final id in widget.waterPointIds)
                _ThresholdCard(
                  key: ValueKey(id),
                  waterPointId: id,
                  threshold: c.forWaterPoint(id),
                  controller: c,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ThresholdCard extends StatefulWidget {
  const _ThresholdCard({
    super.key,
    required this.waterPointId,
    required this.threshold,
    required this.controller,
  });

  final String waterPointId;
  final ThresholdDto? threshold;
  final ThresholdsController controller;

  @override
  State<_ThresholdCard> createState() => _ThresholdCardState();
}

class _ThresholdCardState extends State<_ThresholdCard> {
  final _limit = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = AppStrings.of(context);
    final value = double.tryParse(_limit.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0) {
      setState(() => _error = s.t('errInvalidNumber'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.controller.save(widget.waterPointId, value, s);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = error;
    });
    if (error == null) {
      _limit.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.t('thresholdSaved'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final id = widget.waterPointId;
    final shortId = id.length > 8 ? '${id.substring(0, 8)}…' : id;
    final t = widget.threshold;
    final sourceKey = t == null ? '' : 'source${t.source}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${s.t('waterPointLabel')}: $shortId',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (t != null) ...[
              Text(
                '${s.t('effectiveLimit')}: '
                    '${t.effectiveLimitLitersPerHour.toStringAsFixed(1)} L/h',
              ),
              Text(
                s.t(sourceKey) == sourceKey ? t.source : s.t(sourceKey),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: s.t('fieldLimit')),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : Text(s.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}