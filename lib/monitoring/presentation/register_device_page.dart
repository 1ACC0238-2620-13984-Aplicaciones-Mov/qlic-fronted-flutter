import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import 'devices_controller.dart';
import 'qr_scanner_page.dart';

class RegisterDevicePage extends StatefulWidget {
  const RegisterDevicePage({super.key, required this.controller});

  final DevicesController controller;

  @override
  State<RegisterDevicePage> createState() => _RegisterDevicePageState();
}

class _RegisterDevicePageState extends State<RegisterDevicePage> {
  final _qr = TextEditingController();
  final _serial = TextEditingController();
  final _model = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _qr.dispose();
    _serial.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final value = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const QrScannerPage()),
    );
    if (value == null || !mounted) return;
    setState(() => _qr.text = value);
    _prefillFrom(value);
  }

  void _prefillFrom(String raw) {
    try {
      final data = jsonDecode(raw);
      if (data is Map) {
        final serial = data['serialNumber'];
        final model = data['model'];
        setState(() {
          if (serial is String) _serial.text = serial;
          if (model is String) _model.text = model;
        });
      }
    } catch (_) {
    }
  }

  Future<void> _submit() async {
    final s = AppStrings.of(context);
    final empty = [_qr, _serial, _model].any((c) => c.text.trim().isEmpty);
    if (empty) {
      setState(() => _error = s.t('errFieldsRequired'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await widget.controller.register(
      qrCodePayload: _qr.text.trim(),
      serialNumber: _serial.text.trim(),
      model: _model.text.trim(),
      s: s,
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('registerDevice'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            OutlinedButton.icon(
              onPressed: _loading ? null : _scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(s.t('scanQr')),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _qr,
              decoration: InputDecoration(labelText: s.t('fieldQrPayload')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _serial,
              decoration: InputDecoration(labelText: s.t('fieldSerial')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _model,
              decoration: InputDecoration(labelText: s.t('fieldModel')),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : Text(s.t('registerDevice')),
            ),
          ],
        ),
      ),
    );
  }
}