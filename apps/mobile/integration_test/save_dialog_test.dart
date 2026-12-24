import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/features/reports/data/device_files.dart';

/// Opens the real save dialog of a device. Save or cancel it by hand and pass
/// the expected outcome: --dart-define=DD_SAVE=false after cancelling.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('the save dialog reports whether a file was stored', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Text('Ders Defteri')));
    final saved = await const DeviceFiles().save((
      name: 'Ornek-2026-12.pdf',
      mime: 'application/pdf',
      bytes: Uint8List.fromList('%PDF-1.4 sentetik'.codeUnits),
      pages: 1,
    ));
    expect(saved, const bool.fromEnvironment('DD_SAVE', defaultValue: true));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
