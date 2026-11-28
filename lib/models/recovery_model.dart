class RecoveryData {
  // Recovery / Versioning
  int versionNum;
  int fileCount;

  // Prime Discovery
  int currentPrime;
  int primesDiscoveredCount;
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

  RecoveryData({
    required this.versionNum,
    required this.fileCount,

    required this.currentPrime,
    required this.primesDiscoveredCount,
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
  });

  RecoveryData.initial()
    : versionNum = 1,
      fileCount = 1,

      currentPrime = 2,
      primesDiscoveredCount = 0,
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
      wheelChecksComplete = false;
}
