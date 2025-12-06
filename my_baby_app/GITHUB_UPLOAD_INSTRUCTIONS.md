# 📤 Инструкция по загрузке проекта на GitHub

## ⚠️ Важно!

К сожалению, GitHub App не имеет прав на создание репозиториев. Вам нужно будет создать репозиторий вручную на GitHub, а затем загрузить код.

---

## 🎯 Шаг 1: Создайте репозиторий на GitHub

1. Перейдите на [GitHub](https://github.com)
2. Нажмите на кнопку **"New"** (или **"+"** → **"New repository"**)
3. Заполните форму:
   - **Repository name**: `my-baby-app`
   - **Description**: `Flutter-приложение для молодых мам: отслеживание развития ребёнка от 0 до 2 лет 👶📊`
   - **Visibility**: ✅ **Public** (публичный)
   - **⚠️ НЕ ОТМЕЧАЙТЕ**: "Add a README file", "Add .gitignore", "Choose a license"
4. Нажмите **"Create repository"**

---

## 🚀 Шаг 2: Загрузите код в репозиторий

После создания репозитория GitHub покажет вам инструкции. Используйте команды ниже:

### Вариант 1: Через командную строку (рекомендуется)

```bash
cd /home/ubuntu/my_baby_app

# Добавьте remote origin (замените YOUR_USERNAME на ваш GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/my-baby-app.git

# Переименуйте ветку в main (если нужно)
git branch -M main

# Загрузите код
git push -u origin main
```

### Вариант 2: Если у вас уже есть remote

```bash
cd /home/ubuntu/my_baby_app

# Проверьте текущие remote
git remote -v

# Если remote уже существует, обновите URL
git remote set-url origin https://github.com/YOUR_USERNAME/my-baby-app.git

# Загрузите код
git push -u origin main
```

---

## ✅ Шаг 3: Проверьте результат

После успешной загрузки:

1. Перейдите на страницу вашего репозитория: `https://github.com/YOUR_USERNAME/my-baby-app`
2. Убедитесь, что:
   - ✅ Все файлы загружены
   - ✅ README.md отображается на главной странице
   - ✅ История коммитов сохранена (8 коммитов)

---

## 📊 Статистика проекта

- **Всего коммитов**: 8
- **Основная ветка**: main (или master)
- **Файлов в проекте**: ~100+
- **Строк кода**: ~5000+

---

## 🔧 Если возникли проблемы

### Проблема: "remote origin already exists"

```bash
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/my-baby-app.git
```

### Проблема: "failed to push some refs"

```bash
# Сначала получите изменения с GitHub
git pull origin main --allow-unrelated-histories

# Затем загрузите код
git push -u origin main
```

### Проблема: Требуется аутентификация

Если GitHub запрашивает логин и пароль:
- Используйте **Personal Access Token** вместо пароля
- Создайте токен: GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token
- Выберите scope: `repo` (полный доступ к репозиториям)

---

## 🎉 Готово!

После успешной загрузки ваш проект будет доступен по адресу:

**https://github.com/YOUR_USERNAME/my-baby-app**

Не забудьте:
- ⭐ Поставить звезду своему проекту
- 📝 Обновить ссылки в README.md (замените YOUR_USERNAME на ваш username)
- 🔗 Поделиться ссылкой с друзьями!

---

**Удачи! 🚀👶**
