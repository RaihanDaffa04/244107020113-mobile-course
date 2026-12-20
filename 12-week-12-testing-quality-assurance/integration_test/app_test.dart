import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week5_offline_notes/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('user creates, opens, and deletes a note', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    final title = 'Integration ${DateTime.now().microsecondsSinceEpoch}';
    const body = 'Catatan dibuat melalui alur aplikasi.';

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('note-title-field')),
      title,
    );
    await tester.enterText(find.byKey(const ValueKey('note-body-field')), body);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);

    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    expect(find.text(body), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final noteTile = find.ancestor(
      of: find.text(title),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: noteTile, matching: find.byTooltip('Hapus catatan')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text(title), findsNothing);
  });
}
