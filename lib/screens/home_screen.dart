import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
          children: const [
            Text(
              'CURRENT STATUS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 12),

            Text('Current Prime'),
            Text('0'),

            SizedBox(height: 12),

            Text('Current Candidate'),
            Text('0'),

            SizedBox(height: 12),

            Text('Current Wheel'),
            Text('Wheel 05'),

            SizedBox(height: 12),

            Text('Runtime'),
            Text('00:00:00'),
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
          children: const [
            Text(
              'DISCOVERY STATISTICS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 12),

            Text('Primes Discovered'),
            Text('0'),

            SizedBox(height: 12),

            Text('Candidates Tested'),
            Text('0'),

            SizedBox(height: 12),

            Text('Files Generated'),
            Text('0'),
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
          children: const [
            Text(
              'LAST 10 SECONDS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 12),

            Text('Candidates Tested'),
            Text('0'),

            SizedBox(height: 12),

            Text('Candidates / Second'),
            Text('0'),

            SizedBox(height: 12),

            Text('Primes Discovered'),
            Text('0'),

            SizedBox(height: 12),

            Text('Primes / Second'),
            Text('0'),

            SizedBox(height: 12),

            Text('Wheel Efficiency'),
            Text('0%'),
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

            ElevatedButton(onPressed: () {}, child: const Text('PAUSE')),

            ElevatedButton(onPressed: () {}, child: const Text('STOP')),
          ],
        ),
      ),
    );
  }
}
