import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'alerting/data/alert_api.dart';
import 'app.dart';
import 'core/l10n/locale_notifier.dart';
import 'core/network/api_client.dart';
import 'core/session/session_notifier.dart';
import 'core/session/session_store.dart';
import 'iam/data/auth_repository_impl.dart';
import 'iam/domain/auth_repository.dart';
import 'monitoring/data/device_api.dart';
import 'support/data/terms_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sessionNotifier = SessionNotifier(SessionStore());
  await sessionNotifier.load();

  final localeNotifier = LocaleNotifier();
  await localeNotifier.load();

  final apiClient = ApiClient(sessionNotifier, locale: localeNotifier);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionNotifier>.value(value: sessionNotifier),
        ChangeNotifierProvider<LocaleNotifier>.value(value: localeNotifier),
        Provider<ApiClient>.value(value: apiClient),
        Provider<AuthRepository>.value(
          value: AuthRepositoryImpl(apiClient, sessionNotifier),
        ),
        Provider<AlertApi>.value(value: AlertApi(apiClient)),
        Provider<DeviceApi>.value(value: DeviceApi(apiClient)),
        Provider<TermsApi>.value(value: TermsApi(apiClient)),
      ],
      child: const QlicApp(),
    ),
  );
}