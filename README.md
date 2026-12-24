# TechShop

Учебный мобильный каталог электроники на Flutter/Dart.

## Возможности

- каталог DummyJSON через Dio и Retrofit;
- поиск, категории, сортировка и фильтрация;
- избранное и корзина с подсчётом суммы;
- Firebase Authentication, Firestore CRUD и FCM;
- Cubit/BLoC, Material 3, светлая и тёмная темы;
- русский, казахский и английский языки;
- SharedPreferences для локальных настроек;
- Android-платформа и generated Retrofit client.

## Реализованные пользовательские сценарии

- каталог DummyJSON через Retrofit/Dio с переводом цен в KZT и дополнительными товарами Firestore;
- поиск, категории, сортировка, фильтры, рекомендации, просмотренные товары и сравнение до трёх товаров;
- карточка товара с реальной галереей `images`, описанием, рейтингом, отзывами и быстрым добавлением в корзину;
- локальная корзина с количеством, удалением и итоговой суммой;
- создание заказа с адресом и способом доставки, demo-оплата, история заказов, детали и отмена до обработки;
- Firebase Authentication с подтверждением email, восстановлением пароля, гостевым режимом и сессией;
- TechAI через Firebase AI Logic/Gemini Developer API без API-ключа в приложении и локальным fallback-подбором;
- админские CRUD-операции Firestore только по custom claim `admin`;
- светлая/тёмная тема, App Check debug для Android, FCM и SharedPreferences.

## Проверка

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
flutter run -d 53983e97
```

Для Firebase Console отдельно включаются Email/Password, Firestore, App Check debug token и custom claim `admin`. Платёжная страница в `hosting/payment` демонстрационная и не принимает банковские данные.

## Структура

`lib/models` — модели, `lib/screens` — экраны, `lib/widgets` — UI, `lib/cubit` — состояние, `lib/services` — API/Firebase, `lib/repositories` — доступ к данным, `lib/l10n` — локализация.

## Запуск и проверка

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release
```

Настройка Firebase описана в [docs/FIREBASE.md](docs/FIREBASE.md). `google-services.json`, ключи подписи, токены и локальные настройки не должны попадать в Git.

## Ветки

- `main` — стабильная интеграционная ветка;
- `design` — UI, темы, анимации и локализация;
- `database` — Firebase, Firestore и FCM;
- `logic` — Cubit, модели, API и тесты.

## Лицензия

Учебный проект.
