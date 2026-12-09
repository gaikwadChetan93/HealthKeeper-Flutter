import 'package:file_picker/file_picker.dart';

/// The file picker copies each report the person chooses into the app's
/// private folder before we read it. Once read (or at the next start, after a
/// crash), the copy is removed: health reports live on the server, not here.
Future<void> clearPickedFiles() async {
  try {
    await FilePicker.clearTemporaryFiles();
  } catch (_) {
    // Best effort: not every platform keeps copies, and the phone clears its
    // temporary folder by itself.
  }
}
