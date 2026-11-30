import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/locale_notifier.dart';
import '../../core/session/session.dart';
import '../../core/session/session_notifier.dart';
import '../../core/util/format.dart';
import '../../core/util/open_url.dart';
import '../../support/presentation/terms_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.session});

  final Session session;

  String get _initial {
    final name = session.fullName.trim();
    return name.isEmpty ? '?' : name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('navProfile'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: theme.colorScheme.primary,
              child: Text(
                _initial,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            session.fullName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(session.email, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Text(s.t('profileAccount'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(s.t('profileAccountId')),
                  subtitle: Text(session.accountId),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(s.t('profileSessionExpires')),
                  subtitle: Text(formatDateTime(session.expiresAt.toIso8601String())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(s.t('profileLegal'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(s.t('termsTitle')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const TermsPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(s.t('privacyPolicy')),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => openExternalUrl(context, AppConfig.privacyPolicyUrl),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(s.t('language'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const _LanguageSelector(),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => context.read<SessionNotifier>().signOut(),
            icon: const Icon(Icons.logout),
            label: Text(s.t('signOut')),
          ),
        ],
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final notifier = context.watch<LocaleNotifier>();
    final selected = notifier.locale?.languageCode ?? 'system';
    return SegmentedButton<String>(
      segments: [
        const ButtonSegment(value: 'en', label: Text('English')),
        const ButtonSegment(value: 'es', label: Text('Español')),
        ButtonSegment(value: 'system', label: Text(s.t('languageSystem'))),
      ],
      selected: {selected},
      onSelectionChanged: (value) =>
          notifier.setLanguage(value.first == 'system' ? null : value.first),
    );
  }
}