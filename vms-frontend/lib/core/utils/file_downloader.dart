import 'dart:typed_data';

import 'file_downloader_stub.dart'
    if (dart.library.html) 'file_downloader_web.dart' as impl;

Future<void> saveBytesAsFile(Uint8List bytes, String fileName) =>
    impl.saveBytesAsFile(bytes, fileName);
