import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../core/widgets/error_view.dart';
import '../data/terms_api.dart';
import '../data/terms_dto.dart';

class TermsPage extends StatefulWidget {
  const TermsPage({super.key});

  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage> {
  TermsDto? _terms;
  bool _loading = true;
  String? _errorKey;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final terms = await context.read<TermsApi>().getCurrentTerms();
      if (!mounted) return;
      setState(() {
        _terms = terms;
        _loading = false;
      });
    } on ApiException catch (e) {
      _fail(text: e.message);
    } on NetworkException {
      _fail(key: 'errNetwork');
    } catch (_) {
      _fail(key: 'errGeneric');
    }
  }

  void _fail({String? key, String? text}) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _errorKey = key;
      _errorText = text;
    });
  }

  void _retry() {
    setState(() {
      _loading = true;
      _errorKey = null;
      _errorText = null;
    });
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final terms = _terms;

    final Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (terms == null) {
      body = ErrorView(
        message: _errorText ?? s.t(_errorKey ?? 'errGeneric'),
        retryLabel: s.t('retry'),
        onRetry: _retry,
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            terms.title,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${s.t('termsVersion')} ${terms.version} · '
                '${s.t('termsUpdated')} ${terms.updatedOn}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          SelectableText(terms.content, style: theme.textTheme.bodyMedium),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.t('termsTitle'))),
      body: SafeArea(child: body),
    );
  }
}