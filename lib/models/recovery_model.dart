class RecoveryData {
  // Recovery / Versioning
  int editStart;
  int versionNum;
  int fileCount;

  String wheel;

  // Prime Discovery
  int currentPrime;
  int primesCount;
  int currentCandidate;
  int currentCandidateCount;

  // Wheel State
  int wheelPosition;

  // Runtime Tracking
  int cycleStartTime;
  int totalRuntime;
  int activeRunTime;

  // Lifetime Gap Tracking
  int numGaps;
  int gapSumTotal;
  int largestGap;

  // wheel bools
  bool wheel_01;
  bool wheel_05;
  bool wheel_07;
  bool wheel_11;
  bool wheel_13;
  bool wheel_17;
  bool wheel_19;
  bool wheel_23;
  bool wheel_29;
  bool wheelChecksComplete;

  EngineStatus engineStatus;
  RecoveryStatus recoveryStatus;

  int skipInitialPrimes;
  int editEnd;

  RecoveryData({
    required this.editStart,
    required this.versionNum,
    required this.fileCount,
    required this.wheel,

    required this.currentPrime,
    required this.primesCount,
    required this.currentCandidate,
    required this.currentCandidateCount,

    required this.wheelPosition,

    required this.cycleStartTime,
    required this.totalRuntime,
    required this.activeRunTime,

    required this.numGaps,
    required this.gapSumTotal,
    required this.largestGap,

    required this.wheel_01,
    required this.wheel_05,
    required this.wheel_07,
    required this.wheel_11,
    required this.wheel_13,
    required this.wheel_17,
    required this.wheel_19,
    required this.wheel_23,
    required this.wheel_29,
    required this.wheelChecksComplete,

    required this.engineStatus,
    required this.recoveryStatus,

    required this.skipInitialPrimes,
    required this.editEnd,
  });

  RecoveryData.initial()
    : editStart = 1,
      versionNum = 1,
      fileCount = 1,
      wheel = 'wheel_01',
      currentPrime = 2,
      primesCount = 0,
      currentCandidate = 2,
      currentCandidateCount = 1,

      wheelPosition = 0,

      cycleStartTime = DateTime.now().millisecondsSinceEpoch,
      totalRuntime = 0,
      activeRunTime = 0,

      numGaps = 1,
      gapSumTotal = 1,
      largestGap = 2,

      wheel_01 = false,
      wheel_05 = false,
      wheel_07 = false,
      wheel_11 = false,
      wheel_13 = false,
      wheel_17 = false,
      wheel_19 = false,
      wheel_23 = false,
      wheel_29 = false,
      wheelChecksComplete = false,

      engineStatus = EngineStatus.running,
      recoveryStatus = RecoveryStatus.standby,

      skipInitialPrimes = 0,
      editEnd = 1;
}

enum EngineStatus { running, paused, idle }

enum RecoveryStatus { standby, intentional, crash, recovering }
