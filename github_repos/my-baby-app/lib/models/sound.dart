import 'package:flutter/material.dart';

/// Модель звука белого шума
class Sound {
  final String id;
  final String name;
  final IconData iconData;
  final String audioUrl;
  final Color color;

  const Sound({
    required this.id,
    required this.name,
    required this.iconData,
    required this.audioUrl,
    required this.color,
  });

  /// Список предустановленных звуков
  static final List<Sound> predefinedSounds = [
    Sound(
      id: 'white_noise',
      name: 'Белый шум',
      iconData: Icons.blur_on,
      audioUrl: 'https://www.soundjay.com/nature/sounds/rain-01.mp3',
      color: const Color(0xFFE0E0E0),
    ),
    Sound(
      id: 'pink_noise',
      name: 'Розовый шум',
      iconData: Icons.waves,
      audioUrl: 'https://www.soundjay.com/nature/sounds/wind-01.mp3',
      color: const Color(0xFFFFB6C1),
    ),
    Sound(
      id: 'brown_noise',
      name: 'Коричневый шум',
      iconData: Icons.graphic_eq,
      audioUrl: 'https://www.soundjay.com/nature/sounds/thunder-01.mp3',
      color: const Color(0xFF8B4513),
    ),
    Sound(
      id: 'rain',
      name: 'Дождь',
      iconData: Icons.water_drop,
      audioUrl: 'https://www.soundjay.com/nature/sounds/rain-02.mp3',
      color: const Color(0xFF4A90E2),
    ),
    Sound(
      id: 'ocean',
      name: 'Океан',
      iconData: Icons.water,
      audioUrl: 'https://www.soundjay.com/nature/sounds/ocean-wave-1.mp3',
      color: const Color(0xFF006994),
    ),
    Sound(
      id: 'hairdryer',
      name: 'Фен',
      iconData: Icons.air,
      audioUrl: 'https://www.soundjay.com/mechanical/sounds/fan-1.mp3',
      color: const Color(0xFF9E9E9E),
    ),
    Sound(
      id: 'heartbeat',
      name: 'Сердцебиение',
      iconData: Icons.favorite,
      audioUrl: 'https://www.soundjay.com/human/sounds/heartbeat-01.mp3',
      color: const Color(0xFFE91E63),
    ),
    Sound(
      id: 'womb',
      name: 'Звуки утробы',
      iconData: Icons.circle,
      audioUrl: 'https://www.soundjay.com/nature/sounds/wind-02.mp3',
      color: const Color(0xFFFFDAB9),
    ),
    Sound(
      id: 'lullaby1',
      name: 'Колыбельная 1',
      iconData: Icons.music_note,
      audioUrl: 'https://www.soundjay.com/music/sounds/music-box-01.mp3',
      color: const Color(0xFFB5EAD7),
    ),
    Sound(
      id: 'lullaby2',
      name: 'Колыбельная 2',
      iconData: Icons.piano,
      audioUrl: 'https://www.soundjay.com/music/sounds/piano-01.mp3',
      color: const Color(0xFFC7CEEA),
    ),
    Sound(
      id: 'fan',
      name: 'Вентилятор',
      iconData: Icons.toys,
      audioUrl: 'https://www.soundjay.com/mechanical/sounds/fan-2.mp3',
      color: const Color(0xFF90A4AE),
    ),
    Sound(
      id: 'stream',
      name: 'Ручей',
      iconData: Icons.stream,
      audioUrl: 'https://www.soundjay.com/nature/sounds/stream-1.mp3',
      color: const Color(0xFF81C784),
    ),
  ];

  /// Поиск звука по ID
  static Sound? findById(String id) {
    try {
      return predefinedSounds.firstWhere((sound) => sound.id == id);
    } catch (e) {
      return null;
    }
  }
}
