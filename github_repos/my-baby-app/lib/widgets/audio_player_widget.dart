import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sound.dart';
import '../services/audio_player_service.dart';

/// Виджет плеера белого шума
class AudioPlayerWidget extends StatefulWidget {
  const AudioPlayerWidget({super.key});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Timer? _timerUpdateTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Таймер для обновления оставшегося времени
    _timerUpdateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timerUpdateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioPlayerService>(
      builder: (context, audioService, child) {
        final currentSound = audioService.currentSound;

        if (currentSound == null) {
          return _buildEmptyState(context);
        }

        return _buildPlayer(context, audioService, currentSound);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.music_note,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Выберите звук',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Выберите звук из списка ниже\nдля начала воспроизведения',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer(
    BuildContext context,
    AudioPlayerService audioService,
    Sound sound,
  ) {
    final theme = Theme.of(context);
    final isPlaying = audioService.isPlaying;
    final isLoading = audioService.isLoading;
    final volume = audioService.volume;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              sound.color.withOpacity(0.2),
              sound.color.withOpacity(0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Иконка с анимацией
              _buildAnimatedIcon(sound, isPlaying),

              const SizedBox(height: 24),

              // Название звука
              Text(
                sound.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Кнопки управления
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Кнопка Stop
                  _buildControlButton(
                    icon: Icons.stop,
                    onPressed: isPlaying || isLoading
                        ? () => audioService.stop()
                        : null,
                    color: Colors.red,
                  ),

                  const SizedBox(width: 24),

                  // Кнопка Play/Pause
                  _buildLargePlayButton(
                    isPlaying: isPlaying,
                    isLoading: isLoading,
                    onPressed: () {
                      if (isPlaying) {
                        audioService.pause();
                      } else {
                        audioService.play(sound);
                      }
                    },
                    color: theme.colorScheme.primary,
                  ),

                  const SizedBox(width: 24),

                  // Placeholder для симметрии
                  const SizedBox(width: 64),
                ],
              ),

              const SizedBox(height: 32),

              // Регулятор громкости
              _buildVolumeControl(audioService, volume),

              const SizedBox(height: 24),

              // Таймер
              _buildTimerControl(context, audioService),

              // Оставшееся время
              if (audioService.timerDuration != null) ...[
                const SizedBox(height: 16),
                _buildRemainingTime(audioService),
              ],

              // Сообщение об ошибке
              if (audioService.errorMessage != null) ...[
                const SizedBox(height: 16),
                _buildErrorMessage(audioService.errorMessage!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(Sound sound, bool isPlaying) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: sound.color.withOpacity(0.3),
            boxShadow: isPlaying
                ? [
                    BoxShadow(
                      color: sound.color.withOpacity(0.4),
                      blurRadius: 20 + (10 * _animationController.value),
                      spreadRadius: 5 + (5 * _animationController.value),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            sound.iconData,
            size: 60,
            color: sound.color,
          ),
        );
      },
    );
  }

  Widget _buildLargePlayButton({
    required bool isPlaying,
    required bool isLoading,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                : Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 48,
                    color: Colors.white,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required Color color,
  }) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onPressed != null ? color.withOpacity(0.2) : Colors.grey[300],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Icon(
            icon,
            size: 32,
            color: onPressed != null ? color : Colors.grey[500],
          ),
        ),
      ),
    );
  }

  Widget _buildVolumeControl(AudioPlayerService audioService, double volume) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Громкость',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            Text(
              '${(volume * 100).round()}%',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.volume_mute, color: Colors.grey[600]),
            Expanded(
              child: Slider(
                value: volume,
                onChanged: (value) => audioService.setVolume(value),
                min: 0.0,
                max: 1.0,
                divisions: 20,
              ),
            ),
            Icon(Icons.volume_up, color: Colors.grey[600]),
          ],
        ),
      ],
    );
  }

  Widget _buildTimerControl(
    BuildContext context,
    AudioPlayerService audioService,
  ) {
    final currentTimer = audioService.timerDuration;
    final currentPreset = AudioPlayerService.timerPresets.firstWhere(
      (preset) => preset.duration == currentTimer,
      orElse: () => AudioPlayerService.timerPresets.last,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Таймер сна',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AudioPlayerService.timerPresets.map((preset) {
            final isSelected = preset.duration == currentTimer;
            return ChoiceChip(
              label: Text(preset.label),
              selected: isSelected,
              onSelected: (_) {
                audioService.setTimer(preset.duration);
              },
              selectedColor: Theme.of(context).colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRemainingTime(AudioPlayerService audioService) {
    final remaining = audioService.getRemainingTime();
    
    if (remaining == null) {
      return const SizedBox.shrink();
    }

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);
    final seconds = remaining.inSeconds.remainder(60);

    String timeString;
    if (hours > 0) {
      timeString = '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      timeString = '$minutes:${seconds.toString().padLeft(2, '0')}';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timer,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'Осталось: $timeString',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[300]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[700]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
