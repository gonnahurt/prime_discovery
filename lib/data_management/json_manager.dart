import 'dart:convert';
import 'dart:io';

import 'package:prime_discovery/models/config_model.dart';
import 'package:prime_discovery/models/recovery_model.dart';
import 'package:prime_discovery/models/statistics_model.dart';

String constantDriveLetter = 'P:\\';
//==================================
//All things 00000state.json related
//==================================
//Verify JSON file exists or create it
//Called by startup_manager -  initial query calls determine first run
//first run calls json search
Future<bool> jsonSearch(
  RecoveryData recoveryData,
  ConfigData configData,
) async {
  File file = File(
    '${configData.constantDriveLetter}'
    '${configData.primeStorageFolderName}\\'
    '${configData.fileNameJson}',
  );

  // Validate file existence
  return !await file.exists();
} //End jsonSearch

//Write to JSON file
Future<void> jsonWrite(
  RecoveryData recoveryData,
  ConfigData configData,
  PerMillionStatisticsModel perMillionData,
) async {
  final Map<String, dynamic> stateData = {
    "start": recoveryData.editStart,
    "version": recoveryData.versionNum,
    "fileCount": recoveryData.fileCount,
    "primesDiscoveredCount": recoveryData.primesCount,
    "currentPrime": recoveryData.currentPrime,
    "dateTimeCycleRun": recoveryData.cycleStartTime,
    "totalTimeActive": recoveryData.totalRuntime,
    "primeStorageFolderName": configData.primeStorageFolderName,
    "currentconstantDriveLetterLetter": configData.constantDriveLetter,
    "numberOfGaps": recoveryData.numGaps,
    "sumOfAllGaps": recoveryData.gapSumTotal,
    "numOfGapsInLastMillion": perMillionData.millNumGaps,
    "sumOfGapsInLastMillion": perMillionData.millGapSumTotal,
    "largestGapFound": recoveryData.largestGap,
    "currentCandidate": recoveryData.currentCandidate,
    "wheel": recoveryData.wheel,
    "wheelPosition": recoveryData.wheelPosition,
    "wheelChecksComplete": recoveryData.wheelChecksComplete,
    "engineStatus": recoveryData.engineStatus.name,
    "skipInitialPrimes": recoveryData.skipInitialPrimes,
    "end": recoveryData.editEnd,
  };

  final File jsonFile = File(
    '$constantDriveLetter${configData.primeStorageFolderName}\\${configData.fileNameJson}',
  );

  try {
    // 3. Convert the Dart map into a pretty-printed JSON string
    // (Using JsonEncoder.withIndent('  ') adds clean line breaks and indents)
    final String jsonString = const JsonEncoder.withIndent('  ')
        .convert(stateData);

    // 4. Write the string asynchronously to the file
    await jsonFile.writeAsString(jsonString);

    print('Successfully created JSON file at: ${jsonFile.absolute.path}');
  } catch (e) {
    print('An error occurred while creating the file: $e');
  }
} //End jsonWrite

//Read from JSON file
Future<void> jsonRecovery(
  RecoveryData recoveryData,
  ConfigData configData,
  PerMillionStatisticsModel perMillionStatisticsModel,
) async {
  final File jsonFile = File(
    '${constantDriveLetter}'
    '${configData.primeStorageFolderName}\\'
    '${configData.fileNameJson}',
  );

  final String jsonString = await jsonFile.readAsString();

  final Map<String, dynamic> data = jsonDecode(jsonString);
  recoveryData.editStart = data['start'];
  recoveryData.versionNum = data['version'];
  recoveryData.fileCount = data['fileCount'];
  recoveryData.primesCount = data['primesDiscoveredCount'];
  recoveryData.currentPrime = data['currentPrime'];
  recoveryData.cycleStartTime = data['dateTimeCycleRun'];
  recoveryData.totalRuntime = data['totalTimeActive'];
  configData.primeStorageFolderName = data['primeStorageFolderName'];
  configData.constantDriveLetter = data['currentconstantDriveLetterLetter'];
  recoveryData.numGaps = data['numberOfGaps'];
  recoveryData.gapSumTotal = data['sumOfAllGaps'];
  perMillionStatisticsModel.millNumGaps = data['numOfGapsInLastMillion'];
  perMillionStatisticsModel.millGapSumTotal = data['sumOfGapsInLastMillion'];
  recoveryData.largestGap = data['largestGapFound'];
  recoveryData.currentCandidate = data['currentCandidate'];
  recoveryData.wheel = data['wheel'];
  recoveryData.wheelPosition = data['wheelPosition'];
  recoveryData.wheelChecksComplete = data['wheelChecksComplete'];
  recoveryData.engineStatus = EngineStatus.values.firstWhere(
    (e) => e.name == data['engineStatus'],
  );
  recoveryData.skipInitialPrimes = data['skipInitialPrimes'];
  recoveryData.editEnd = data['end'];
} //End jsonRead

//==================================
//All things 00000cache.json related
//==================================
Future<bool> cacheSearch(
  RecoveryData recoveryData,
  ConfigData configData,
) async {
  File redundancy = File(
    '$constantDriveLetter${configData.primeStorageFolderName}\\${configData.fileNameCache}',
  );
  // Validate cache file existence

  return !await redundancy.exists();
} //End jsonSearch

//Write to cache file
Future<void> cacheWrite(
  RecoveryData recoveryData,
  ConfigData configData,
) async {
  final Map<String, dynamic> cacheData = {
    "start": recoveryData.editStart,
    "fileCount": recoveryData.fileCount,
    "primesDiscoveredCount": recoveryData.primesCount,
    "currentPrime": recoveryData.currentPrime,
    "primeStorageFolderName": configData.primeStorageFolderName,
    "currentconstantDriveLetterLetter": configData.constantDriveLetter,
    "currentCandidate": recoveryData.currentCandidate,
    "wheel": recoveryData.wheel,
    "wheelPosition": recoveryData.wheelPosition,
    "engineStatus": recoveryData.engineStatus.name,
    "skipInitialPrimes": recoveryData.skipInitialPrimes,
    "end": recoveryData.editEnd,
  };

  final File cacheFile = File(
    '$constantDriveLetter${configData.primeStorageFolderName}\\${configData.fileNameCache}',
  );

  try {
    // 3. Convert the Dart map into a pretty-printed JSON string
    // (Using JsonEncoder.withIndent('  ') adds clean line breaks and indents)
    final String jsonString = const JsonEncoder.withIndent('  ')
        .convert(cacheData);

    // 4. Write the string asynchronously to the file
    await cacheFile.writeAsString(jsonString);

    print('Successfully created JSON file at: ${cacheFile.absolute.path}');
  } catch (e) {
    print('An error occurred while creating the file: $e');
  }
} //End cacheWrite

//Read from JSON file
Future<void> cacheRecovery(
  RecoveryData recoveryData,
  ConfigData configData,
) async {
  final File cacheFile = File(
    '$constantDriveLetter'
    '${configData.primeStorageFolderName}\\'
    '${configData.fileNameCache}',
  );

  final String jsonString = await cacheFile.readAsString();

  final Map<String, dynamic> data = jsonDecode(jsonString);
  recoveryData.editStart = data['start'];
  recoveryData.fileCount = data['fileCount'];
  recoveryData.primesCount = data['primesDiscoveredCount'];
  recoveryData.currentPrime = data['currentPrime'];
  configData.primeStorageFolderName = data['primeStorageFolderName'];
  configData.constantDriveLetter = data['currentconstantDriveLetterLetter'];
  recoveryData.currentCandidate = data['currentCandidate'];
  recoveryData.wheel = data['wheel'];
  recoveryData.wheelPosition = data['wheelPosition'];
  recoveryData.engineStatus = EngineStatus.values.firstWhere(
    (e) => e.name == data['engineStatus'],
  );
  recoveryData.skipInitialPrimes = data['skipInitialPrimes'];
  recoveryData.editEnd = data['end'];
} //End cacheRead

bool integrityCheck(int start, int end) {
  bool passed = true;
  if (start != end) {
    passed = false;
  }
  return (passed);
}
//End - File
