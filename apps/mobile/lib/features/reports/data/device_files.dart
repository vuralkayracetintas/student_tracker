import 'package:flutter_file_dialog/flutter_file_dialog.dart';

import '../domain/report.dart';

/// The system's own save dialog. Its temporary copy is deleted afterwards.
class DeviceFiles implements FileSaver {
  const DeviceFiles();
  @override
  Future<bool> save(ReportFile file) async =>
      await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: file.bytes,
          fileName: file.name,
          mimeTypesFilter: [file.mime],
        ),
      ) !=
      null;
}
