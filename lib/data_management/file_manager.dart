//import 'dart:math';
import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:prime_discovery/models/recovery_model.dart';
import 'package:prime_discovery/models/config_model.dart';

//import '../engine/prime_discovery_engine.dart';

//======================
//Function Write to File
//======================
Future<void> writeFile(
  RecoveryData recoveryData,
  ConfigData configData,
  Int64List primeCache,
) async {
  // Create a space-separated string from the array
  try {
    DateTime start = DateTime.now();

    //format numeric part of file name to always be 5 digits
    String formatted = recoveryData.fileCount.toString().padLeft(5, '0');
    String fileName = '${formatted}prime.bin';

    File file = File(
      '${configData.currentDriveLetter}${configData.primeStorageFolderName}\\$fileName',
    );

    print('Writing...');
    print('Prime Count: ${recoveryData.primesDiscoveredCount}');
    print('Cache Length: ${primeCache.length}');
    print('Byte Length: ${primeCache.buffer.asUint8List().length}');

    print(
      'Expected Write Size: '
      '${recoveryData.primesDiscoveredCount * 8} bytes',
    );
    // Write asynchronously to .dat file
    await file.writeAsBytes(primeCache.buffer.asUint8List());

    print('Write Complete');
    print('File Exists: ${await file.exists()}');
    print('File Size: ${await file.length()} bytes');
    DateTime end = DateTime.now();

    print('Write time: ${end.difference(start).inMilliseconds} ms');
  } catch (e) {
    print('error writing file: $e');
  }
  recoveryData.fileCount = recoveryData.fileCount + 1;
} //END Write to File

//=======================
//Function Read from file
//=======================
Future<List<int>> readBinary({
  required RecoveryData recoveryData,
  required ConfigData configData,
  Endian endian = Endian.little,
}) async {
  //format numeric part of file name to always be 5 digits
  String formatted = recoveryData.fileCount.toString().padLeft(5, '0');
  String fileName = ('${formatted}prime.dat');
  File file = File(
    '${configData.currentDriveLetter}${configData.primeStorageFolderName}\\$fileName',
  );

  // Validate file existence
  if (!await file.exists()) {
    throw FileSystemException(
      "File not found",
      ('${configData.currentDriveLetter}${configData.primeStorageFolderName}\\${fileName}'),
    );
  }

  // Read all bytes from the file
  final bytes = await file.readAsBytes();

  // Ensure file length is a multiple of 8 bytes (64-bit integers)
  if (bytes.length % 8 != 0) {
    throw FormatException("File length is not a multiple of 8 bytes.");
  }

  // Wrap bytes in ByteData for easy integer extraction
  final byteData = ByteData.sublistView(bytes);

  // Extract integers
  final intCount = bytes.length ~/ 8;
  final List<int> integers = List<int>.generate(
    intCount,
    (i) => byteData.getInt64(i * 8, endian),
  );

  return integers;
} //END Read from file
