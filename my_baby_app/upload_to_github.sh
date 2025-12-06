#!/bin/bash

echo "🚀 Скрипт загрузки проекта 'Мой Малыш 0-2 года' на GitHub"
echo "=========================================================="
echo ""

# Проверяем, что мы в правильной директории
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Ошибка: Запустите скрипт из корневой директории проекта!"
    exit 1
fi

# Получаем username
USERNAME="VadimIgnatev"
REPO_NAME="my-baby-app"

echo "📝 Настройки:"
echo "   GitHub Username: $USERNAME"
echo "   Repository Name: $REPO_NAME"
echo ""

# Проверяем статус git
echo "🔍 Проверка статуса git..."
git status --short

echo ""
echo "📊 История коммитов:"
git log --oneline -5

echo ""
echo "⚠️  ВАЖНО!"
echo "   Перед запуском этого скрипта убедитесь, что вы:"
echo "   1. Создали публичный репозиторий 'my-baby-app' на GitHub"
echo "   2. НЕ инициализировали его с README, .gitignore или LICENSE"
echo ""
read -p "Вы создали репозиторий на GitHub? (y/n): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Отменено. Сначала создайте репозиторий на GitHub:"
    echo "   https://github.com/new"
    exit 1
fi

# Проверяем, есть ли уже remote
if git remote | grep -q "origin"; then
    echo "⚠️  Remote 'origin' уже существует. Удаляем..."
    git remote remove origin
fi

# Добавляем remote
echo "🔗 Добавление remote origin..."
git remote add origin "https://github.com/$USERNAME/$REPO_NAME.git"

# Переименовываем ветку в main (если нужно)
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" != "main" ]; then
    echo "🔄 Переименование ветки $CURRENT_BRANCH -> main..."
    git branch -M main
fi

# Загружаем код
echo "📤 Загрузка кода на GitHub..."
echo "   (Может потребоваться ввод токена доступа)"
echo ""

git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Успешно! Проект загружен на GitHub!"
    echo ""
    echo "🔗 Ссылка на репозиторий:"
    echo "   https://github.com/$USERNAME/$REPO_NAME"
    echo ""
    echo "📝 Не забудьте:"
    echo "   1. Обновить ссылки в README.md (замените YOUR_USERNAME на $USERNAME)"
    echo "   2. Поставить звезду своему проекту ⭐"
    echo "   3. Поделиться ссылкой с друзьями!"
else
    echo ""
    echo "❌ Ошибка при загрузке. Возможные причины:"
    echo "   1. Репозиторий не создан на GitHub"
    echo "   2. Неверный токен доступа"
    echo "   3. Нет прав на запись в репозиторий"
    echo ""
    echo "💡 Попробуйте:"
    echo "   - Создать Personal Access Token: https://github.com/settings/tokens"
    echo "   - Выбрать scope: 'repo' (полный доступ)"
    echo "   - Использовать токен вместо пароля при запросе"
fi
