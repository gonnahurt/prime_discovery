import 'dart:io';
import 'dart:typed_data';

void main() async {
  // int w5 = (2 * 3 * 5) - 1; //29
  // int w7 = (2 * 3 * 5 * 7) - 1; //209
  // int w11 = (2 * 3 * 5 * 7 * 11) - 1; //2,309
  // int w13 = (2 * 3 * 5 * 7 * 11 * 13) - 1; //30,029
  // int w17 = (2 * 3 * 5 * 7 * 11 * 13 * 17) - 1; //510,509
  // int w19 = (2 * 3 * 5 * 7 * 11 * 13 * 17 * 19) - 1; //9,699,689
  // int w23 = (2 * 3 * 5 * 7 * 11 * 13 * 17 * 19 * 23) - 1; //223,092,869
  // int w29 = (2 * 3 * 5 * 7 * 11 * 13 * 17 * 19 * 23 * 29) - 1; //6,469,693,229
  // int w31 = (2 * 3 * 5 * 7 * 11 * 13 * 17 * 19 * 23 * 29 * 31) - 1; //200,560,490,129

  //====================================================================
  // Configuration Section
  // Defines the wheel to generate and initializes
  // variables used throughout wheel creation.
  //====================================================================
  final start = DateTime.now().millisecondsSinceEpoch;
  const int wheelNumber = 31;

  int wheelIndex = 0;

  // Wheel period (primorial of wheel primes)
  // Starts at 2 because the wheel always includes 2.
  int wheelPeriod = 2;

  List<int> primeCheck = [3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37];

  int startingPoint = 2;
  int endingPoint = 1;
  int patternSize = 1;
  int checkStop = 1;

  int currentCandidate = 0;
  int lastSurvivor = 0;

  int largestGap = 2;
  bool identical = true;
  int survivorCount = 0;

  //====================================================================
  // Wheel Setup Section
  //
  // Calculates:
  //
  // startingPoint
  // endingPoint
  // patternSize
  // checkStop
  // wheelPeriod
  //
  // Example for Wheel 7:
  //
  // startingPoint = 209
  // endingPoint   = 2309
  // patternSize   = 48
  // wheelPeriod   = 210
  //====================================================================

  for (int i = 0; i < primeCheck.length; i++) {
    startingPoint *= primeCheck[i];

    // Primorial of wheel
    wheelPeriod *= primeCheck[i];
    patternSize *= (primeCheck[i] - 1);

    if (primeCheck[i] == wheelNumber) {
      checkStop = i;

      endingPoint = (startingPoint * primeCheck[i + 1]) - 1;

      startingPoint--;

      print('Stopping at index $i with value ${primeCheck[i]}');

      break;
    }
  }

  print('Wheel Period: $wheelPeriod');

  //====================================================================
  // Primary Wheel Generation Section
  //
  // Generates one complete wheel pattern by finding all
  // survivors that are not divisible by wheel primes.
  //
  // Stores the gaps between survivors in the wheel array.
  //====================================================================
  List<int> wheel = List.filled(patternSize, 0);
  List<int> wheelCompare = List.filled(patternSize, 0);
  // startingPoint--;
  // endingPoint--;
  currentCandidate = startingPoint;
  //lastSurvivor = startingPoint;
  //repeat 5 times so I can verify the first 5 loops are identical
  //for (int verifyLoops = 1; verifyLoops <= 5; verifyLoops++) {

  //while pointer less than repeating sequence of gaps

  //wheelIndex aka wheel.length will remain less than 8
  while (wheelIndex < (patternSize)) {
    bool survivor = true;

    //loop through list of primes to determine survivors
    for (int checkIndex = 0; checkIndex <= checkStop; checkIndex++) {
      if (currentCandidate % primeCheck[checkIndex] == 0) {
        survivor = false;
        break;
      }
    }

    if (currentCandidate == startingPoint) {
      lastSurvivor = currentCandidate;
    }
    if (survivor && currentCandidate != startingPoint) {
      final gap = currentCandidate - lastSurvivor;
      if (gap > largestGap) {
        largestGap = gap;
      }

      wheel[wheelIndex] = gap;
      //print(gap);
      survivorCount++;
      if (survivorCount % 1000000 == 0) {
        print('${survivorCount / 1000000}');
      }
      lastSurvivor = currentCandidate;
      wheelIndex++;
    }

    currentCandidate += 2;
  }

  for (int i = 0; i < wheel.length; i++) {
    //print('wheel[$i] = ${wheel[i]}');
  }
  print('startingPoint: $startingPoint');
  print('currentCandidate: $currentCandidate');
  print('lastSurvivor: $lastSurvivor');

  survivorCount = 0;
  wheelIndex = 0;

  await generateFile(wheel: wheel, wheelNumber: wheelNumber);

  //====================================================================
  // First Pattern Validation Section
  //
  // Prints the first cycle of survivors and gaps so
  // wheel contents can be manually verified.
  //====================================================================
  print('\n===== FIRST 30 SURVIVORS/GAPS =====');

  int survivor = startingPoint;

  for (int i = 0; i < 30 && i < wheel.length; i++) {
    print('$survivor : ${wheel[i]}');
    survivor += wheel[i];
  }
  print('====================================\n');

  //====================================================================
  // Pattern Repeat Validation Section
  //
  // Generates additional wheel cycles and verifies
  // that every cycle produces identical gap patterns.
  //
  // Wheel      = Original pattern
  // WheelCompare = Newly generated pattern
  //====================================================================
  for (int verifyLoops = 2; verifyLoops <= 5; verifyLoops++) {
    //while pointer less than repeating sequence of gaps
    while (wheelIndex < (patternSize)) {
      bool survivor = true;

      //loop through list of primes to determine survivors
      for (int checkIndex = 0; checkIndex <= checkStop; checkIndex++) {
        if (currentCandidate % primeCheck[checkIndex] == 0) {
          survivor = false;
          break;
        }
      }

      if (survivor) {
        final gap = currentCandidate - lastSurvivor;
        if (gap > largestGap) {
          largestGap = gap;
        }

        wheelCompare[wheelIndex] = gap;
        //print(gap);

        lastSurvivor = currentCandidate;
        wheelIndex++;
      }

      currentCandidate += 2;
    }
    print('loop$verifyLoops complete');

    identical = true;
    for (int i = 0; i < patternSize; i++) {
      if (wheel[i] != wheelCompare[i]) {
        identical = false;
        break;
      }
    }
    if (identical) {
      print('Loop$verifyLoops: Passed');
    } else {
      print('Loop$verifyLoops: Failed');
    }
    wheelIndex = 0;
    survivorCount = 0;
  }

  //===========================================
  // Rotation Validation Section
  //
  // Verifies the first survivor of each wheel
  // rotation.
  //
  // Wheel 5:
  // 29, 59, 89, 119...
  //
  // Wheel 7:
  // 209, 419, 629, 839...
  //
  // Confirms the wheel period is correct by showing
  // the first survivor of successive wheel rotations.
  //
  //===========================================

  print('\n===== FIRST SURVIVOR OF EACH ROTATION =====');

  for (int rotation = 0; rotation < 16; rotation++) {
    int firstSurvivor = startingPoint + (rotation * wheelPeriod);

    print(
      'Rotation ${rotation + 1}: '
      'Prime $firstSurvivor',
    );
  }
  final end = DateTime.now().millisecondsSinceEpoch;
  String totalTime = '';
  totalTime = await calculatedRunTime(start, end);
  print('Wheel number: $wheelNumber');
  print('Wheel begins at: $startingPoint');
  print('Wheel ends at: $endingPoint');
  print('Pattern length: $patternSize');
  print('Largest gap in wheel $wheelNumber: $largestGap');
  print(totalTime);
}

//====================================================================
// File Generation Section
//
// Converts wheel gaps to Uint8 and writes the
// wheel file to assets/wheels.
//====================================================================
Future<void> generateFile({
  required List<int> wheel,
  required int wheelNumber,
}) async {
  final Uint8List bytes = Uint8List.fromList(wheel);

  const String folder = 'assets/wheels';
  final Directory directory = Directory(folder);

  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  final String filePath = '$folder/wheel_$wheelNumber.bin';

  final File file = File(filePath);

  await file.writeAsBytes(bytes, flush: true);

  print('File created: $filePath');
  print('Entries: ${bytes.length}');
  print('Size: ${bytes.lengthInBytes} bytes');
}

//TIME passed between values sent
Future<String> calculatedRunTime(int timeStart, int timeEnd) async {
  int ms = timeEnd - timeStart;
  //int ms = calculatedTime;

  int years = (ms / 31795200000).floor();
  int months = ((ms % 31795200000) / 2419200000).floor();
  int weeks = ((ms % 2419200000) / 604800000).floor();
  int days = ((ms % 604800000) / 86400000).floor();
  int hours = ((ms % 86400000) / 3600000).floor();
  int mins = ((ms % 3600000) / 60000).floor();
  int secs = ((ms % 60000) / 1000).floor();
  int milli = (ms % 1000).floor();
  //int micro = 0;

  return ('''
          Time to Complete: 
          $years years : $months months : $weeks weeks : $days days 
          $hours hours : $mins minutes : $secs seconds : $milli ms
          ''');
}
