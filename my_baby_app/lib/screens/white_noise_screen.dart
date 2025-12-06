import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sound.dart';
import '../services/audio_player_service.dart';
import '../widgets/audio_player_widget.dart';

/// Экран белого шума с плеером и списком звуков
class WhiteNoiseScreen extends StatelessWidget {
  const WhiteNoiseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Белый шум'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Плеер
              const AudioPlayerWidget(),

              const SizedBox(height: 32),

              // Заголовок списка звуков
              Text(
                'Выберите звук',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 16),

              // Список звуков в Grid
              _buildSoundsGrid(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoundsGrid(BuildContext context) {
    final sounds = Sound.predefinedSounds;
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: sounds.length,
      itemBuilder: (context, index) {
        return _buildSoundCard(context, sounds[index]);
      },
    );
  }

  Widget _buildSoundCard(BuildContext context, Sound sound) {
    return Consumer<AudioPlayerService>(
      builder: (context, audioService, child) {
        final isCurrentSound = audioService.currentSound?.id == sound.id;
        final isPlaying = isCurrentSound && audioService.isPlaying;

        return Card(
          elevation: isCurrentSound ? 8 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: isCurrentSound
                ? BorderSide(
                    color: sound.color,
                    width: 3,
                  )
                : BorderSide.none,
          ),
          child: InkWell(
            onTap: () {
              audioService.play(sound);
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    sound.color.withOpacity(0.3),
                    sound.color.withOpacity(0.1),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Иконка
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sound.color.withOpacity(0.3),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          sound.iconData,
                          size: 36,
                          color: sound.color,
                        ),
                        if (isPlaying)
                          Positioned.fill(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                sound.color,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Название
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      sound.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isCurrentSound ? FontWeight.bold : FontWeight.w600,
                        color: isCurrentSound
                            ? sound.color
                            : Colors.grey[800],
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  if (isPlaying) ...[
                    const SizedBox(height: 4),
                    Icon(
                      Icons.play_arrow,
                      size: 16,
                      color: sound.color,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('О белом шуме'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Белый шум помогает малышам:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Быстрее засыпать'),
              Text('• Спать дольше и глубже'),
              Text('• Меньше просыпаться'),
              Text('• Успокаиваться при плаче'),
              SizedBox(height: 16),
              Text(
                'Рекомендации:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Устанавливайте комфортную громкость'),
              Text('• Размещайте устройство на расстоянии от ребёнка'),
              Text('• Используйте таймер для автоматического отключения'),
              Text('• Не используйте слишком громко'),
              SizedBox(height: 16),
              Text(
                'Примечание:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Для фонового воспроизведения в браузере могут быть ограничения. '
                'Для лучшей работы используйте мобильное приложение.',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }
}
