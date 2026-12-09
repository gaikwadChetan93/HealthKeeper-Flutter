// Exported ZIPs aren't left on the phone: the downloaded copy and the share
// sheet's copy are removed; other files in the temporary folder are not.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/core/state/export_providers.dart';

void main() {
  test('clearExportFiles removes only exported ZIPs', () async {
    final tmp = await Directory.systemTemp.createTemp('hk_export_test');
    addTearDown(() => tmp.delete(recursive: true));
    final share = await Directory('${tmp.path}/share_plus').create();

    final mine = File('${tmp.path}/health-keeper-export-2026-12-09.zip');
    final shared = File('${share.path}/health-keeper-export-2026-12-08.zip');
    final other = File('${tmp.path}/report.pdf');
    final otherShared = File('${share.path}/photo.jpg');
    for (final f in [mine, shared, other, otherShared]) {
      await f.writeAsString('x');
    }

    expect(await clearExportFiles(tmp), 2);
    expect(await mine.exists(), isFalse);
    expect(await shared.exists(), isFalse);
    expect(await other.exists(), isTrue);
    expect(await otherShared.exists(), isTrue);
  });

  test('clearExportFiles copes with a missing folder', () async {
    final gone = Directory(
        '${Directory.systemTemp.path}/hk_missing_${DateTime.now().microsecondsSinceEpoch}');
    expect(await clearExportFiles(gone), 0);
  });
}
