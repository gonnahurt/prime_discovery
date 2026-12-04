class ConfigData {
  //int sessionStartTime;
  String fileNameJson;
  String fileNameCache;
  String fileNameLog;
  String primeStorageFolderName = r'PrimeDiscovery';
  //currentDriveLetter changes as drive fills with prime binary files
  String currentDriveLetter = r'P:\';
  //constantDriveLetter remains constant to hold changing files
  //00000state.json, 00000redundancy.json, 00000statistics.txt & log file
  String constantDriveLetter = r'P:\';

  ConfigData({
    //required this.sessionStartTime,
    required this.fileNameJson,
    required this.fileNameCache,
    required this.fileNameLog,
    required this.primeStorageFolderName,
    required this.currentDriveLetter,
    required this.constantDriveLetter,
  });

  ConfigData.initial()
    : //sessionStartTime = DateTime.now().millisecondsSinceEpoch,
      fileNameJson = '00000state.Json',
      fileNameCache = '00000cache.JSON',
      fileNameLog = '00000statistics.log',
      primeStorageFolderName = r'PrimeDiscovery',
      currentDriveLetter = r'P:\';
}
