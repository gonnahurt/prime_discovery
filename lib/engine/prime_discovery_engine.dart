/*=============================
Author: Kvoc
Erosthenes Sieve
Date Started: 10/29/26
Complete Rewrite: 11/17/26
Last Worked:  11/18/26


=============================*/

import 'dart:math';
import 'dart:io';
import 'dart:typed_data';

import '../data_management/json_manager.dart';

import '../models/config_model.dart';
import '../models/recovery_model.dart';
import '../models/session_model.dart';
import '../models/statistics_model.dart';
import 'process_candidate_prime.dart';
import 'process_candidate_not_prime.dart';

class PrimeDiscoveryEngine {
  // #region Discovery State
  final RecoveryData recoveryData;
  final ConfigData configData;
  final SessionData sessionData;
  final PerTenSecondsStatisticsModel perTenSecondsStatisticsModel;
  final Per1MinuteStatisticsModel per1MinuteStatisticsModel;
  final PerMillionStatisticsModel perMillionStatisticsModel;
  final CycleStatisticsModel cycleStatisticsModel;
  final SessionStatisticsModel sessionStatisticsModel;

  PrimeDiscoveryEngine(
    this.recoveryData,
    this.configData,
    this.sessionData,
    this.perTenSecondsStatisticsModel,
    this.per1MinuteStatisticsModel,
    this.perMillionStatisticsModel,
    this.cycleStatisticsModel,
    this.sessionStatisticsModel,
  );

  //int currentCandidate = 2;

  int skipInitialPrimes = 0;

  // List to store determined primes
  Int64List primeCache = Int64List(156000000);
  //List to store gaps to only evaluate candidates indivisible by numbers up to wheel number
  final primeWheel = List<int>.of([], growable: true);

  int candidateSqrt = 0;

  int w5 = (2 * 3 * 5) - 1; //29
  int w7 = (2 * 3 * 5 * 7) - 1; //209
  int w11 = (2 * 3 * 5 * 7 * 11) - 1; //2,309
  int w13 = (2 * 3 * 5 * 7 * 11 * 13) - 1; //30,029
  int w17 = (2 * 3 * 5 * 7 * 11 * 13 * 17) - 1; //510,509
  int w19 = (2 * 3 * 5 * 7 * 11 * 13 * 17 * 19) - 1; //9,699,689
  int w23 = (2 * 3 * 5 * 7 * 11 * 13 * 17 * 19 * 23) - 1; //223,092,869
  int w29 = (2 * 3 * 5 * 7 * 11 * 13 * 17 * 19 * 23 * 29) - 1; //6,469,693,229

  bool isPrime = true;

  int maxInt64 = 9223372036854775807;

  Future<void> primeDetermination() async {
    //===============================================================
    // Prime Discovery Loop
    //
    // Main discovery engine.
    //
    // Responsibilities:
    // 1. Select wheel if necessary.
    // 2. Prepare candidate for evaluation.
    // 3. Test candidate for primality.
    // 4. Process prime/composite results.
    // 5. Advance to next wheel survivor.
    //
    // Continues until Int64 limit is reached.
    //===============================================================
    while (recoveryData.currentCandidate <= maxInt64) {
      isPrime = true;

      //===============================================================
      // Wheel Transition Section
      //
      // Determines whether the current candidate has crossed into
      // a new primorial range and therefore requires a different wheel.
      //
      // Examples:
      //
      // Candidate >= 209       -> Load Wheel 7
      // Candidate >= 2309      -> Load Wheel 11
      // Candidate >= 30029     -> Load Wheel 13
      // Candidate >= 510509    -> Load Wheel 17
      //
      // Once Wheel 29 is loaded, wheelChecksComplete becomes true
      // and this check is skipped forever.
      //===============================================================
      if (!recoveryData.wheelChecksComplete) {
        await wheelDetermine();
      }

      //=============================================================
      // Candidate Preparation Section
      //
      // Calculates values needed for primality testing.
      //
      // Only divisors <= sqrt(candidate) need to be tested.
      //
      // Example:
      // Candidate = 100
      // sqrt(100) = 10
      // No divisor greater than 10 needs checking.
      //=============================================================
      candidateSqrt = sqrt(recoveryData.currentCandidate).floor();

      //=============================================================
      // Trial Division Section
      //
      // Tests the current candidate against all previously
      // discovered primes up to sqrt(candidate).
      //
      // Candidate is composite if any stored prime divides evenly.
      //
      // Candidate is prime if no divisor is found.
      //
      // skipInitialPrimes avoids testing wheel primes that are
      // already guaranteed absent by wheel construction.
      //=============================================================
      for (
        int i = skipInitialPrimes;
        i < recoveryData.primesDiscoveredCount;
        i++
      ) {
        //BENCHMARK AT LATER DATE
        // if (candidateSqrt == sqrt(recoveryData.currentCandidate).floorToDouble()) {
        //   isPrime = false;
        //   break;
        // } else {
        //   candidateSqrt = sqrt(recoveryData.currentCandidate).floorToDouble();
        // }
        // int gapValue =
        // if (determinedPrime >= 30029 && determinedPrime < 30179) {

        if (primeCache[i] > candidateSqrt) {
          break;
        }
        if (recoveryData.currentCandidate % primeCache[i] == 0) {
          isPrime = false;
          break;
        }
      }

      if (isPrime) {
        primeCache[recoveryData.primesDiscoveredCount] =
            recoveryData.currentCandidate;

        await processCandidatePrime(
          recoveryData.currentCandidate,
          recoveryData,
          sessionData,
          per1MinuteStatisticsModel,
          perTenSecondsStatisticsModel,
          primeCache,
          configData,
        );

        //=============================================================
        // Composite Processing Section
        //
        // Candidate was divisible by a previously determined prime.
        //
        // Update statistics and continue.
        //=============================================================
      } else {
        processCandidateNotPrime(
          recoveryData,
          sessionData,
          per1MinuteStatisticsModel,
          perTenSecondsStatisticsModel,
        );
      }

      //=============================================================
      // Wheel Advancement Section
      //
      // Move directly to the next wheel survivor.
      //
      // Example (Wheel 5):
      //
      // 29 + 2 = 31
      // 31 + 6 = 37
      // 37 + 4 = 41
      //
      // This eliminates trivial composites before
      // any primality testing occurs.
      //=============================================================
      recoveryData.currentCandidate =
          recoveryData.currentCandidate +
          primeWheel[recoveryData.wheelPosition];
      wheelPositionLoop();
    } //END while
  } //END Method Prime Determination

  void wheelPositionLoop() {
    recoveryData.wheelPosition++;
    if (recoveryData.wheelPosition < primeWheel.length) {
    } else {
      recoveryData.wheelPosition = 0;
    }
  }

  //===============================================================
  // Wheel Selection Logic
  //
  // Chooses the appropriate wheel based on currentCandidate.
  //
  // Responsibilities:
  //
  // 1. Move candidate to proper wheel start point.
  // 2. Set number of wheel primes to skip during division.
  // 3. Load wheel gap file.
  // 4. Enable wheel flag.
  // 5. Prevent reloading same wheel.
  //
  // Example:
  //
  // Candidate 2500
  // -> Wheel 11 loaded
  //
  // Candidate 600000
  // -> Wheel 17 loaded
  //===============================================================
  Future<void> wheelDetermine() async {
    String filePath = 'assets/wheels';

    if (recoveryData.currentCandidate >= 2 &&
        recoveryData.currentCandidate < 5 &&
        !recoveryData.wheel_01) {
      String fileName = '$filePath/wheel_01.bin';
      recoveryData.currentCandidate = 2;
      await wheelEmploy(fileName);
      recoveryData.wheel_01 = true;
      wheelData(fileName);
      return;
    }

    if (recoveryData.currentCandidate >= 5 &&
        recoveryData.currentCandidate < 209 &&
        !recoveryData.wheel_05) {
      skipInitialPrimes += 2;
      recoveryData.currentCandidate = w5;
      String fileName = '$filePath/wheel_05.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_05 = true;
      wheelData(fileName);
      return;
    }

    if (recoveryData.currentCandidate >= w7 &&
        recoveryData.currentCandidate < w11 &&
        !recoveryData.wheel_07) {
      skipInitialPrimes += 1;
      recoveryData.currentCandidate = w7;
      String fileName = '$filePath/wheel_07.bin';
      await wheelEmploy(fileName);
      debugWheelContents(w7, 15);
      recoveryData.wheel_07 = true;
      wheelData(fileName);
      return;
    }

    //if (recoveryData.currentCandidate >= 2297 && !wheel_11) {
    if (recoveryData.currentCandidate >= w11 &&
        recoveryData.currentCandidate < w13 &&
        !recoveryData.wheel_11) {
      skipInitialPrimes += 1;
      recoveryData.currentCandidate = w11;
      String fileName = '$filePath/wheel_11.bin';
      await wheelEmploy(fileName);
      debugWheelContents(w11, 15);
      recoveryData.wheel_11 = true;
      wheelData(fileName);
      return;
    }

    if (recoveryData.currentCandidate >= w13 &&
        recoveryData.currentCandidate < w17 &&
        !recoveryData.wheel_13) {
      skipInitialPrimes += 1;
      recoveryData.currentCandidate = w13;
      String fileName = '$filePath/wheel_13.bin';
      await wheelEmploy(fileName);
      debugWheelContents(w13, 15);
      recoveryData.wheel_13 = true;
      wheelData(fileName);
      return;
    }

    if (recoveryData.currentCandidate >= w17 &&
        recoveryData.currentCandidate < w19 &&
        !recoveryData.wheel_17) {
      skipInitialPrimes += 1;
      recoveryData.currentCandidate = w17;
      String fileName = '$filePath/wheel_17.bin';
      await wheelEmploy(fileName);
      debugWheelContents(w17, 15);
      recoveryData.wheel_17 = true;
      wheelData(fileName);
      return;
    }

    if (recoveryData.currentCandidate >= w19 &&
        recoveryData.currentCandidate < w23 &&
        !recoveryData.wheel_19) {
      skipInitialPrimes += 1;
      recoveryData.currentCandidate = w19;
      String fileName = '$filePath/wheel_19.bin';
      await wheelEmploy(fileName);
      debugWheelContents(w19, 15);
      recoveryData.wheel_19 = true;
      wheelData(fileName);
      return;
    }

    if (recoveryData.currentCandidate >= w23 &&
        recoveryData.currentCandidate < w29 &&
        !recoveryData.wheel_23) {
      skipInitialPrimes += 1;
      recoveryData.currentCandidate = w23;
      String fileName = '$filePath/wheel_23.bin';
      await wheelEmploy(fileName);
      debugWheelContents(w23, 15);
      recoveryData.wheel_23 = true;
      wheelData(fileName);
      return;
    }

    if (recoveryData.currentCandidate >= w29 &&
        recoveryData.currentCandidate < maxInt64 &&
        !recoveryData.wheel_29) {
      skipInitialPrimes += 1;
      recoveryData.currentCandidate = w29;
      String fileName = '$filePath/wheel_29.bin';
      await wheelEmploy(fileName);
      debugWheelContents(w29, 15);
      recoveryData.wheel_29 = true;
      wheelData(fileName);
      recoveryData.wheelChecksComplete = true;
      return;
    }
  }

  void wheelData(String filename) {
    print('\n==================================================');
    print('LOADING ${filename.split('/').last}');
    print('==================================================');
    print('File: $filename');
    print('Start Candidate: ${recoveryData.currentCandidate}');
    print('Skip Initial Primes: $skipInitialPrimes');
  }

  //import the gaps from the file into primeWheel
  Future<void> wheelEmploy(String fileName) async {
    primeWheel.clear();

    final file = File(fileName);
    final Uint8List bytes = await file.readAsBytes();

    primeWheel.addAll(bytes);

    recoveryData.wheelPosition = 0;

    print('Loaded ${primeWheel.length} gaps');
  }

  Future<void> recoveryRestart() async {
    //assign critical variables
    await jsonRecovery(recoveryData, configData, perMillionStatisticsModel);
  }

  void debugWheel07Candidate() {
    // Only show Wheel 07 range
    if (recoveryData.currentCandidate < 199 ||
        recoveryData.currentCandidate >= 2297) {
      return;
    }

    bool candidateVerified =
        recoveryData.currentCandidate % 2 != 0 &&
        recoveryData.currentCandidate % 3 != 0 &&
        recoveryData.currentCandidate % 5 != 0 &&
        recoveryData.currentCandidate % 7 != 0;

    print(
      'Candidate: ${recoveryData.currentCandidate.toString().padRight(6)}'
      'WheelPos: ${recoveryData.wheelPosition.toString().padRight(4)}'
      'Gap: ${primeWheel[recoveryData.wheelPosition].toString().padRight(4)}'
      'CandidateVerified: ${candidateVerified ? 'Y' : 'N'}',
    );
  }

  void debugPrimeValidation() {
    if (recoveryData.currentCandidate < 199 ||
        recoveryData.currentCandidate >= 2297) {
      return;
    }

    bool actualPrime = true;
    int divisor = 0;

    for (int i = 2; i <= sqrt(recoveryData.currentCandidate).floor(); i++) {
      if (recoveryData.currentCandidate % i == 0) {
        actualPrime = false;
        divisor = i;
        break;
      }
    }

    if (actualPrime) {
      print(
        'Candidate: ${recoveryData.currentCandidate.toString().padRight(6)}'
        'Actual Prime: ${(actualPrime ? 'Y' : 'N').padRight(3)}'
        'Determined Prime: ${(isPrime ? 'Y' : 'N').padRight(3)}'
        'Divisor: ${divisor == 0 ? '-' : divisor}',
      );
    }
  }

  void debugWheelContents(int startValue, int count) {
    int survivor = startValue;

    print('\nSTART: $survivor');

    for (int i = 0; i < count; i++) {
      int gap = primeWheel[i];
      survivor += gap;

      print(
        'Gap[$i]: ${gap.toString().padRight(3)} '
        '-> Survivor: $survivor',
      );
    }
  }
} //END Class PrimeDiscoveryEngine
