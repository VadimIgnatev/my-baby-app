import 'package:flutter/material.dart';

/// Экран с часто задаваемыми вопросами
class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Часто задаваемые вопросы'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Заголовок
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Здесь вы найдёте ответы на популярные вопросы',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Вопрос 1
            _buildFAQItem(
              question: 'Как добавить замеры ребёнка?',
              answer:
                  'Перейдите во вкладку "Замеры" в нижней навигации. Нажмите на кнопку "+" или "Добавить замер" в верхней части экрана. Заполните поля: рост, вес, окружность головы. Дата замера заполнится автоматически, но вы можете её изменить. Нажмите "Сохранить".\n\nВаши замеры автоматически сравнятся со стандартами ВОЗ, и вы увидите перцентили на графиках.',
              icon: Icons.straighten,
              color: colorScheme.primary,
            ),

            const SizedBox(height: 12),

            // Вопрос 2
            _buildFAQItem(
              question: 'Как отметить прививку как выполненную?',
              answer:
                  'Перейдите во вкладку "Здоровье" и выберите раздел "Прививки". Найдите нужную прививку в календаре и нажмите на неё. В открывшемся диалоге нажмите "Отметить как выполненную".\n\nВы также можете указать дату прививки и добавить заметку (например, реакцию ребёнка или название вакцины).',
              icon: Icons.vaccines,
              color: Colors.green,
            ),

            const SizedBox(height: 12),

            // Вопрос 3
            _buildFAQItem(
              question: 'Как работает плеер белого шума?',
              answer:
                  'Плеер белого шума помогает успокоить малыша и создать комфортную атмосферу для сна.\n\nКак использовать:\n1. Перейдите во вкладку "Белый шум"\n2. Выберите один из 12 звуков (белый шум, дождь, океан и др.)\n3. Настройте громкость\n4. Установите таймер (15, 30, 45, 60 минут)\n5. Нажмите кнопку воспроизведения\n\nЗвук будет автоматически остановлен по истечении времени таймера.',
              icon: Icons.music_note,
              color: Colors.purple,
            ),

            const SizedBox(height: 12),

            // Вопрос 4
            _buildFAQItem(
              question: 'Как настроить уведомления?',
              answer:
                  'Перейдите в раздел "Ещё" → "Настройки уведомлений".\n\nВы можете настроить:\n• Напоминания о прививках (за 3 дня)\n• Напоминания о замерах (еженедельно или ежемесячно)\n• Напоминания об упражнениях для развития\n• Уведомление об окончании таймера белого шума\n\nДля каждого типа напоминаний можно выбрать день недели и время.',
              icon: Icons.notifications_active,
              color: Colors.orange,
            ),

            const SizedBox(height: 12),

            // Вопрос 5
            _buildFAQItem(
              question: 'Как экспортировать данные?',
              answer:
                  'Перейдите в раздел "Ещё" → "Экспортировать данные".\n\nПриложение создаст JSON-файл со всеми вашими данными:\n• Профиль ребёнка\n• Все замеры\n• Прививки\n• Зубы\n• Записи о здоровье\n• Прогресс по навыкам развития\n\nВы сможете сохранить файл на устройстве или поделиться им через любое приложение (почта, мессенджеры, облачные хранилища).',
              icon: Icons.file_download,
              color: Colors.blue,
            ),

            const SizedBox(height: 12),

            // Вопрос 6
            _buildFAQItem(
              question: 'Как отслеживать развитие ребёнка?',
              answer:
                  'Во вкладке "Развитие" вы найдёте 104 недели развития (от рождения до 2 лет).\n\nДля каждой недели:\n• Описание, что происходит с ребёнком\n• Рекомендации по развитию\n• Список навыков для отметки\n• Упражнения для тренировки\n\nОтмечайте освоенные навыки галочками, чтобы видеть прогресс вашего малыша!',
              icon: Icons.child_care,
              color: Colors.pink,
            ),

            const SizedBox(height: 12),

            // Вопрос 7
            _buildFAQItem(
              question: 'Как редактировать профиль ребёнка?',
              answer:
                  'Перейдите в раздел "Ещё" и найдите карточку с профилем вашего ребёнка в самом верху. Нажмите на кнопку "Редактировать профиль".\n\nВы можете изменить:\n• Фото ребёнка\n• Имя\n• Дату рождения\n• Пол\n\nПосле внесения изменений нажмите "Сохранить изменения".',
              icon: Icons.edit,
              color: Colors.teal,
            ),

            const SizedBox(height: 12),

            // Вопрос 8
            _buildFAQItem(
              question: 'Что означают перцентили на графиках?',
              answer:
                  'Перцентили показывают, как параметры вашего ребёнка соотносятся со стандартами ВОЗ.\n\n• P3 (нижняя линия) - 3-й перцентиль\n• P50 (средняя линия) - медиана\n• P97 (верхняя линия) - 97-й перцентиль\n\nЕсли точка находится:\n• Между P3 и P97 - норма (всё хорошо)\n• Ниже P3 - возможно отставание\n• Выше P97 - возможное опережение\n\nЕсли значения выходят за пределы нормы, рекомендуется проконсультироваться с педиатром.',
              icon: Icons.show_chart,
              color: Colors.indigo,
            ),

            const SizedBox(height: 32),

            // Блок помощи
            Card(
              color: colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.help_outline,
                      size: 48,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Не нашли ответ?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Свяжитесь с нами через раздел\n"Ещё" → "Связаться с нами"',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem({
    required String question,
    required String answer,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          title: Text(
            question,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: 16,
              ),
              child: Text(
                answer,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
