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

  int maxInt64 = 9223372036854775807; // 9,223,372,036,854,775,807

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
      //===========================================================
      // TEMPORARY DEBUG: Pause / Resume Validation
      //
      // Purpose:
      // Verify that the engine actually reaches the top of the
      // loop and correctly responds to pause requests.
      //
      // Remove after Pause/Resume is fully validated.
      //===========================================================
      // print('TOP OF LOOP');

      //===========================================================
      // Stop Processing
      //
      // Breaks completely out of the engine loop.
      // Future enhancement:
      // Save recovery state before breaking.
      //===========================================================
      if (recoveryData.engineStatus == EngineStatus.paused) {
        break;
      }

      //===========================================================
      // Pause Processing
      //
      // While paused:
      // 1. Do NOT evaluate candidates.
      // 2. Do NOT discover primes.
      // 3. Do NOT update statistics.
      // 4. Do NOT advance wheel position.
      //
      // Check every 100ms to see if pause has been released.
      //===========================================================
      if (recoveryData.engineStatus == EngineStatus.paused) {
        //=======================================================
        // TEMPORARY DEBUG
        //
        // Should continuously print while paused.
        // Remove after testing.
        //=======================================================
        // print('ENGINE PAUSED');

        await Future.delayed(const Duration(milliseconds: 100));

        continue;
      }

      //===========================================================
      // TEMPORARY DEBUG
      //
      // Should only print when actively processing.
      // Remove after testing.
      //===========================================================
      // print('ENGINE RUNNING');

      isPrime = true;

      // Temporary UI-yield experiment.
      // Remove later when isolates are implemented.
      await Future.delayed(const Duration(milliseconds: 1));

      //===========================================================
      // Wheel Transition Section
      //===========================================================
      if (!recoveryData.wheelChecksComplete) {
        await wheelDetermine();
      }

      //===========================================================
      // Candidate Preparation Section
      //===========================================================
      candidateSqrt = sqrt(recoveryData.currentCandidate).floor();

      //===========================================================
      // Trial Division Section
      //===========================================================
      for (int i = skipInitialPrimes; i < recoveryData.primesCount; i++) {
        if (primeCache[i] > candidateSqrt) {
          break;
        }

        if (recoveryData.currentCandidate % primeCache[i] == 0) {
          isPrime = false;
          break;
        }
      }

      //===========================================================
      // Prime / Composite Processing
      //===========================================================
      if (isPrime) {
        primeCache[recoveryData.primesCount] = recoveryData.currentCandidate;

        await processCandidatePrime(
          recoveryData.currentCandidate,
          recoveryData,
          sessionData,
          per1MinuteStatisticsModel,
          perTenSecondsStatisticsModel,
          primeCache,
          configData,
        );
      } else {
        processCandidateNotPrime(
          recoveryData,
          sessionData,
          per1MinuteStatisticsModel,
          perTenSecondsStatisticsModel,
        );
      }

      //===========================================================
      // Wheel Advancement Section
      //===========================================================
      recoveryData.currentCandidate =
          recoveryData.currentCandidate +
          primeWheel[recoveryData.wheelPosition];

      wheelPositionLoop();
    } // END while
  } // END primeDetermination()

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
      recoveryData.wheel = 'wheel_01';
      recoveryData.skipInitialPrimes = 0;
      return;
    }

    if (recoveryData.currentCandidate >= 5 &&
        recoveryData.currentCandidate < 209 &&
        !recoveryData.wheel_05) {
      recoveryData.currentCandidate = w5;
      String fileName = '$filePath/wheel_05.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_05 = true;
      recoveryData.wheel = 'wheel_05';
      //1 is intentionally skipped as wheel_05 uses gaps not divisible by 2,3 & 5
      recoveryData.skipInitialPrimes = 2;
      return;
    }

    if (recoveryData.currentCandidate >= w7 &&
        recoveryData.currentCandidate < w11 &&
        !recoveryData.wheel_07) {
      recoveryData.currentCandidate = w7;
      String fileName = '$filePath/wheel_07.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_07 = true;
      recoveryData.wheel = 'wheel_07';
      recoveryData.skipInitialPrimes = 3;
      return;
    }

    //if (recoveryData.currentCandidate >= 2297 && !wheel_11) {
    if (recoveryData.currentCandidate >= w11 &&
        recoveryData.currentCandidate < w13 &&
        !recoveryData.wheel_11) {
      recoveryData.currentCandidate = w11;
      String fileName = '$filePath/wheel_11.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_11 = true;
      recoveryData.wheel = 'wheel_11';
      recoveryData.skipInitialPrimes = 4;
      return;
    }

    if (recoveryData.currentCandidate >= w13 &&
        recoveryData.currentCandidate < w17 &&
        !recoveryData.wheel_13) {
      recoveryData.currentCandidate = w13;
      String fileName = '$filePath/wheel_13.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_13 = true;
      recoveryData.wheel = 'wheel_13';
      recoveryData.skipInitialPrimes = 5;
      return;
    }

    if (recoveryData.currentCandidate >= w17 &&
        recoveryData.currentCandidate < w19 &&
        !recoveryData.wheel_17) {
      recoveryData.currentCandidate = w17;
      String fileName = '$filePath/wheel_17.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_17 = true;
      recoveryData.wheel = 'wheel_17';
      recoveryData.skipInitialPrimes = 6;
      return;
    }

    if (recoveryData.currentCandidate >= w19 &&
        recoveryData.currentCandidate < w23 &&
        !recoveryData.wheel_19) {
      recoveryData.currentCandidate = w19;
      String fileName = '$filePath/wheel_19.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_19 = true;
      recoveryData.wheel = 'wheel_19';
      recoveryData.skipInitialPrimes = 7;
      return;
    }

    if (recoveryData.currentCandidate >= w23 &&
        recoveryData.currentCandidate < w29 &&
        !recoveryData.wheel_23) {
      recoveryData.currentCandidate = w23;
      String fileName = '$filePath/wheel_23.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_23 = true;
      recoveryData.wheel = 'wheel_23';
      recoveryData.skipInitialPrimes = 8;
      return;
    }

    if (recoveryData.currentCandidate >= w29 &&
        recoveryData.currentCandidate < maxInt64 &&
        !recoveryData.wheel_29) {
      recoveryData.currentCandidate = w29;
      String fileName = '$filePath/wheel_29.bin';
      await wheelEmploy(fileName);
      recoveryData.wheel_29 = true;
      recoveryData.wheelChecksComplete = true;
      recoveryData.wheel = 'wheel_29';
      recoveryData.skipInitialPrimes = 9;
      return;
    }
  }

  //import the gaps from the file into primeWheel
  Future<void> wheelEmploy(String fileName) async {
    primeWheel.clear();

    final file = File(fileName);
    final Uint8List bytes = await file.readAsBytes();

    primeWheel.addAll(bytes);

    recoveryData.wheelPosition = 0;

    //print('Loaded ${primeWheel.length} gaps');
  }

  Future<void> recoveryRestart() async {
    //assign critical variables
    await jsonRecovery(recoveryData, configData, perMillionStatisticsModel);
  }
} //END Class PrimeDiscoveryEngine
