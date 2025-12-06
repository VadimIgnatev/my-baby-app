import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sound.dart';
import 'notifications_service.dart';

/// Сервис для управления аудио плеером белого шума
class AudioPlayerService extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final NotificationsService? _notificationsService;
  
  Sound? _currentSound;
  bool _isPlaying = false;
  bool _isLoading = false;
  double _volume = 0.7;
  Timer? _sleepTimer;
  Duration? _timerDuration;
  DateTime? _timerStartTime;
  String? _errorMessage;

  // Getters
  Sound? get currentSound => _currentSound;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  double get volume => _volume;
  Duration? get timerDuration => _timerDuration;
  String? get errorMessage => _errorMessage;

  // Ключи для хранения настроек
  static const String _keyLastSoundId = 'last_sound_id';
  static const String _keyVolume = 'volume';
  static const String _keyTimerMinutes = 'timer_minutes';

  AudioPlayerService({NotificationsService? notificationsService})
      : _notificationsService = notificationsService {
    _init();
  }

  /// Инициализация плеера
  Future<void> _init() async {
    // Настройка зацикливания
    await _audioPlayer.setLoopMode(LoopMode.one);
    
    // Загрузка сохранённых настроек
    await _loadSettings();
    
    // Подписка на события плеера
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isLoading = state.processingState == ProcessingState.loading ||
                   state.processingState == ProcessingState.buffering;
      notifyListeners();
    });

    // Подписка на ошибки
    _audioPlayer.playbackEventStream.listen(
      (event) {},
      onError: (Object e, StackTrace stackTrace) {
        _errorMessage = 'Ошибка воспроизведения: ${e.toString()}';
        _isPlaying = false;
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Загрузка сохранённых настроек
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Загрузка громкости
      final savedVolume = prefs.getDouble(_keyVolume);
      if (savedVolume != null) {
        _volume = savedVolume;
        await _audioPlayer.setVolume(_volume);
      } else {
        await _audioPlayer.setVolume(_volume);
      }

      // Загрузка последнего звука
      final lastSoundId = prefs.getString(_keyLastSoundId);
      if (lastSoundId != null) {
        _currentSound = Sound.findById(lastSoundId);
      }

      notifyListeners();
    } catch (e) {
      print('Ошибка загрузки настроек: $e');
    }
  }

  /// Сохранение настроек
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (_currentSound != null) {
        await prefs.setString(_keyLastSoundId, _currentSound!.id);
      }
      
      await prefs.setDouble(_keyVolume, _volume);
    } catch (e) {
      print('Ошибка сохранения настроек: $e');
    }
  }

  /// Воспроизведение звука
  Future<void> play(Sound sound) async {
    try {
      _errorMessage = null;
      _isLoading = true;
      notifyListeners();

      // Если уже играет тот же звук, просто возобновляем
      if (_currentSound?.id == sound.id && _audioPlayer.processingState != ProcessingState.idle) {
        await _audioPlayer.play();
        _currentSound = sound;
        await _saveSettings();
        return;
      }

      // Останавливаем текущее воспроизведение
      await stop();

      // Загружаем новый звук
      _currentSound = sound;
      await _audioPlayer.setUrl(sound.audioUrl);
      await _audioPlayer.setLoopMode(LoopMode.one);
      await _audioPlayer.play();
      
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Не удалось загрузить звук: ${e.toString()}';
      _isPlaying = false;
      _isLoading = false;
      notifyListeners();
      print('Ошибка воспроизведения: $e');
    }
  }

  /// Пауза
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Ошибка паузы: ${e.toString()}';
      notifyListeners();
      print('Ошибка паузы: $e');
    }
  }

  /// Остановка
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      _cancelTimer();
      
      // Отменить уведомление о таймере
      await _notificationsService?.cancelTimerNotification();
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Ошибка остановки: ${e.toString()}';
      notifyListeners();
      print('Ошибка остановки: $e');
    }
  }

  /// Установка громкости (0.0 - 1.0)
  Future<void> setVolume(double volume) async {
    try {
      _volume = volume.clamp(0.0, 1.0);
      await _audioPlayer.setVolume(_volume);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      print('Ошибка установки громкости: $e');
    }
  }

  /// Установка таймера сна
  void setTimer(Duration? duration) {
    _cancelTimer();

    if (duration == null) {
      _timerDuration = null;
      _timerStartTime = null;
      
      // Отменить уведомление о таймере
      _notificationsService?.cancelTimerNotification();
      
      notifyListeners();
      return;
    }

    _timerDuration = duration;
    _timerStartTime = DateTime.now();

    // Запланировать уведомление о завершении таймера
    _notificationsService?.scheduleTimerEndNotification(duration);

    _sleepTimer = Timer(duration, () {
      stop();
      _timerDuration = null;
      _timerStartTime = null;
      notifyListeners();
    });

    notifyListeners();
  }

  /// Отмена таймера
  void _cancelTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
  }

  /// Получение оставшегося времени таймера
  Duration? getRemainingTime() {
    if (_timerDuration == null || _timerStartTime == null) {
      return null;
    }

    final elapsed = DateTime.now().difference(_timerStartTime!);
    final remaining = _timerDuration! - elapsed;

    if (remaining.isNegative) {
      return Duration.zero;
    }

    return remaining;
  }

  /// Очистка ресурсов
  @override
  void dispose() {
    _cancelTimer();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Получение последнего использованного звука
  Sound? getLastSound() {
    return _currentSound;
  }

  /// Список предустановленных длительностей таймера
  static final List<TimerPreset> timerPresets = [
    TimerPreset(duration: const Duration(minutes: 15), label: '15 минут'),
    TimerPreset(duration: const Duration(minutes: 30), label: '30 минут'),
    TimerPreset(duration: const Duration(hours: 1), label: '1 час'),
    TimerPreset(duration: const Duration(hours: 2), label: '2 часа'),
    TimerPreset(duration: const Duration(hours: 4), label: '4 часа'),
    TimerPreset(duration: const Duration(hours: 8), label: '8 часов'),
    TimerPreset(duration: null, label: 'Бесконечно'),
  ];
}

/// Класс для предустановок таймера
class TimerPreset {
  final Duration? duration;
  final String label;

  const TimerPreset({
    required this.duration,
    required this.label,
  });
}
