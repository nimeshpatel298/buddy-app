import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/service_model.dart';
import '../../services/service_locator.dart';

class TrainingPage extends StatefulWidget {
  final String mobileNumber;
  final String serviceId;

  const TrainingPage({
    super.key,
    required this.mobileNumber,
    required this.serviceId,
  });

  @override
  State<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends State<TrainingPage> {
  final _serviceManager = ServiceLocator.serviceManager;

  // Tracks watch progress (0.0 to 1.0) for each module index
  final Map<int, double> _moduleProgress = {};

  // Tracks which module is currently playing
  int? _activePlayingIndex;
  Timer? _playbackTimer;

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  void _startWatching(int index, ServiceDefinition serviceDef) {
    // Prevent starting if already completed or another is playing
    if (_moduleProgress[index] == 1.0 || _activePlayingIndex != null) return;

    setState(() {
      _activePlayingIndex = index;
      _moduleProgress[index] ??= 0.0;
    });

    // Simulate video playback (takes 5 seconds to "watch fully" for demo purposes)
    const totalDurationSeconds = 5;
    const intervalMilliseconds = 100;
    const increment = 0.1 / totalDurationSeconds; // Step size

    _playbackTimer = Timer.periodic(
      const Duration(milliseconds: intervalMilliseconds),
      (timer) {
        setState(() {
          double current = _moduleProgress[index] ?? 0.0;
          current += increment;

          if (current >= 1.0) {
            _moduleProgress[index] = 1.0;
            _activePlayingIndex = null;
            timer.cancel();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Completed: ${serviceDef.trainingModules[index]} 🎉',
                ),
              ),
            );
          } else {
            _moduleProgress[index] = current;
          }
        });
      },
    );
  }

  void _pauseVideo() {
    _playbackTimer?.cancel();
    setState(() {
      _activePlayingIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    ServiceDefinition? serviceDef;
    try {
      serviceDef = _serviceManager.availableServices.firstWhere(
        (s) => s.id == widget.serviceId,
      );
    } catch (_) {
      serviceDef = null;
    }

    if (serviceDef == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Service training not found.')),
      );
    }

    // Check if all modules are 100% watched
    bool allCompleted = serviceDef.trainingModules.asMap().entries.every((
      entry,
    ) {
      return _moduleProgress[entry.key] == 1.0;
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Training: ${serviceDef.name}'),
        automaticallyImplyLeading:
            _activePlayingIndex == null, // Prevent backing out while watching
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Mandatory Video Training',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Strict Rule: You must watch each training video fully in sequence without skipping to unlock your service activation.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: serviceDef.trainingModules.length,
                itemBuilder: (context, index) {
                  final moduleTitle = serviceDef!.trainingModules[index];
                  final progress = _moduleProgress[index] ?? 0.0;
                  final isCompleted = progress == 1.0;
                  final isPlaying = _activePlayingIndex == index;

                  // Sequential check: Can user watch this module?
                  // Module 0 is always unlocked. Module N is unlocked only if Module N-1 is completed.
                  bool isUnlocked =
                      index == 0 || (_moduleProgress[index - 1] == 1.0);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: isPlaying ? 4 : 1,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween, // <-- Corrected from MainAxisAlignment.between
                            children: [
                              Expanded(
                                child: Text(
                                  'Module ${index + 1}: $moduleTitle',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: isUnlocked
                                        ? Colors.black87
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                              if (isCompleted)
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                )
                              else if (!isUnlocked)
                                const Icon(
                                  Icons.lock,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Mock Video Player Box
                          Container(
                            height: 140,
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: isCompleted
                                  ? const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.verified,
                                          color: Colors.green,
                                          size: 36,
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          'Watched Fully (100%)',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    )
                                  : isPlaying
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const CircularProgressIndicator(
                                          color: Colors.blueAccent,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Playing... ${(progress * 100).toInt()}% watched',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        TextButton.icon(
                                          onPressed: _pauseVideo,
                                          icon: const Icon(
                                            Icons.pause,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          label: const Text(
                                            'Pause',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : isUnlocked
                                  ? ElevatedButton.icon(
                                      onPressed: () =>
                                          _startWatching(index, serviceDef!),
                                      icon: const Icon(Icons.play_arrow),
                                      label: const Text('Watch Video'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        foregroundColor: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Locked: Complete previous video first',
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Linear Progress Indicator
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey.shade200,
                            color: isCompleted ? Colors.green : Colors.blue,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: allCompleted
                  ? () {
                      _serviceManager.completeTraining(
                        widget.mobileNumber,
                        widget.serviceId,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'All training completed! Service is now ACTIVE 🎉',
                          ),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Activate Service',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}