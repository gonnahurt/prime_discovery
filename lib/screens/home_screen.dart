import 'package:flutter/material.dart';
import 'package:prime_discovery/models/statistics_model.dart';

import '../services/statistics_service.dart';
import '../models/recovery_model.dart';
import '../models/statistics_model.dart';

import 'dart:async';

class HomeScreen extends StatefulWidget {
  final RecoveryData recoveryData;
  final PerTenSecondsStatisticsModel perTenSecondsStatisticsModel;

  const HomeScreen(this.recoveryData, this.perTenSecondsStatisticsModel);
  // @override
  // State<HomeScreen> createState() {
  //   return _HomeScreenState();
  // }
  //the commented @override section above is the same as @override below
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  //String wheel = '';
  late Timer refreshTimer;
  @override
  void initState() {
    super.initState();

    refreshTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    refreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prime Discovery')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildCurrentStatus(),
              const SizedBox(height: 16),

              _buildDiscoveryStats(),
              const SizedBox(height: 16),

              _buildPerformanceStats(),
              const SizedBox(height: 16),

              _buildControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStatus() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'CURRENT STATUS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 12),

            // ENGINE STATUS
            Text(
              widget.recoveryData.engineStatus.name.toUpperCase(),
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 12),

            Text('Current Prime'),
            Text('${widget.recoveryData.currentPrime}'),

            SizedBox(height: 12),

            Text('Current Candidate'),
            Text('${widget.recoveryData.currentCandidate}'),

            SizedBox(height: 12),

            Text('Current Wheel'),
            Text('${widget.recoveryData.wheel}'),

            SizedBox(height: 12),

            Text('Runtime'),
            Text(getFormattedRuntime()),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveryStats() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'DISCOVERY STATISTICS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 12),

            Text('Primes Discovered'),
            Text('${widget.recoveryData.primesCount}'),

            SizedBox(height: 12),

            Text('Candidates Tested'),
            Text('${widget.recoveryData.currentCandidateCount}'),

            SizedBox(height: 12),

            Text('Files Generated'),
            Text('${widget.recoveryData.fileCount}'),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceStats() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'LAST 10 SECONDS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 12),

            Text('Candidates Tested'),
            Text(
              '${widget.perTenSecondsStatisticsModel.lastCandidateCount10Sec}',
            ),

            SizedBox(height: 12),

            Text('Candidates / Second'),
            Text(
              widget.perTenSecondsStatisticsModel.lastCandidatesPerSecond
                  .toStringAsFixed(3),
            ),

            SizedBox(height: 12),

            Text('Primes Discovered'),
            Text('${widget.perTenSecondsStatisticsModel.lastPrimeCount10Sec}'),

            SizedBox(height: 12),

            Text('Primes / Second'),
            Text(
              widget.perTenSecondsStatisticsModel.lastPrimesPerSecond
                  .toStringAsFixed(3),
            ),

            SizedBox(height: 12),

            Text('Wheel Efficiency'),
            Text(
              '${widget.perTenSecondsStatisticsModel.lastWheelEfficiency.toStringAsFixed(3)}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(onPressed: () {}, child: const Text('START')),

            ElevatedButton(
              onPressed: () {
                if (widget.recoveryData.engineStatus == EngineStatus.paused) {
                  widget.recoveryData.engineStatus = EngineStatus.running;
                } else {
                  widget.recoveryData.engineStatus = EngineStatus.paused;
                }
              },
              child: const Text('PAUSE'),
            ),

            ElevatedButton(
              onPressed: () {
                widget.recoveryData.engineStatus = EngineStatus.paused;
              },
              child: const Text('STOP'),
            ),
          ],
        ),
      ),
    );
  }

  //Calculate and format running time
  String getFormattedRuntime() {
    int elapsedMilliseconds =
        DateTime.now().millisecondsSinceEpoch -
        widget.recoveryData.cycleStartTime;

    Duration duration = Duration(milliseconds: elapsedMilliseconds);

    int totalDays = duration.inDays;

    int years = totalDays ~/ 365;
    int months = (totalDays % 365) ~/ 30;
    int weeks = ((totalDays % 365) % 30) ~/ 7;
    int days = ((totalDays % 365) % 30) % 7;

    int hours = duration.inHours % 24;
    int minutes = duration.inMinutes % 60;
    int seconds = duration.inSeconds % 60;

    return '$years y '
        '$months m '
        '$weeks w '
        '$days d\n'
        '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String getCandidatesPerSecond() {
    double value = widget.perTenSecondsStatisticsModel.candidateCount10Sec / 10;

    return value.toStringAsFixed(3);
  }

  String getPrimesPerSecond() {
    double value =
        widget.perTenSecondsStatisticsModel.current10SecondPrimeCount / 10;

    return value.toStringAsFixed(3);
  }

  String getWheelEfficiency() {
    PerTenSecondsStatisticsService service = PerTenSecondsStatisticsService();

    double wheelEfficiency = service.wheelEffectivenessService(
      widget.recoveryData,
      widget.perTenSecondsStatisticsModel,
    );

    return '${wheelEfficiency.toStringAsFixed(3)}%';
  }
}
