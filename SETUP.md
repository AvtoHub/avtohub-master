# AvtoHub Мастер — Настройка проекта

## 1. Firebase

1. Перейдите в Firebase Console → проект `avtohub-uz`
2. Добавьте Android-приложение с package name: `uz.avtohub.provider`
3. Скачайте `google-services.json` и поместите в `android/app/`
4. Включите Google Sign-In в Authentication
5. Добавьте SHA-1 ключ приложения в Firebase

## 2. Установка зависимостей

```bash
cd <путь к проекту>
flutter pub get
```

## 3. Запуск

```bash
flutter run
```

## 4. Структура проекта

```
lib/
  core/
    l10n/           # Строки локализации
    theme/          # AppColors, AppTextStyles, AppTheme
    models/         # ProviderModel, AssistanceRequest и др.
    providers/      # Riverpod провайдеры (auth, location)
    services/       # FCMService, LocationService
  features/
    auth/           # Вход, регистрация, онбординг
    dashboard/      # Главный экран
    requests/       # Входящие заявки (stream)
    active_job/     # Активная заявка с картой
    history/        # История заявок
    profile/        # Профиль мастера
    earnings/       # Финансы
    chat/           # Чат с клиентами
    notifications/  # Уведомления
    support/        # Поддержка и FAQ
  routes/
    app_router.dart # GoRouter конфигурация
  shared/
    widgets/        # Переиспользуемые компоненты
  main.dart
```

## 5. Firestore правила безопасности

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Провайдеры
    match /providers/{uid} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == uid;
    }

    // Заявки
    match /assistance_requests/{id} {
      allow read: if request.auth != null;
      allow update: if request.auth != null &&
        (resource.data.providerId == request.auth.uid ||
         resource.data.status == 'searching');
    }

    // Предложения
    match /provider_offers/{id} {
      allow read, write: if request.auth != null;
    }

    // Диспетчеризация
    match /dispatches/{id} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }

    // Чат
    match /chat_messages/{chatId}/messages/{msgId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 6. Зависимости (pubspec.yaml)

Основные пакеты:
- `flutter_riverpod` — state management
- `go_router` — навигация
- `firebase_*` — Firebase SDK
- `flutter_map` + `latlong2` — карта OSM
- `geolocator` — геолокация
- `google_fonts` — шрифты
- `flutter_screenutil` — адаптивный UI
