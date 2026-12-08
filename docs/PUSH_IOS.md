# Push-уведомления на iPhone (TestFlight)

Android уже регистрирует FCM-токен при входе. Для iOS нужны три шага в Firebase и Apple.

## 1. Firebase — iOS-приложение

1. [Firebase Console](https://console.firebase.google.com) → проект приложения (тот же, что для Android).
2. **Add app** → iOS, Bundle ID: `ru.app72.vagmarket`.
3. Скачать **GoogleService-Info.plist** → положить в `prototype/ios/Runner/GoogleService-Info.plist`.
4. В Xcode (Runner) убедиться, что plist добавлен в target **Runner** (Copy Bundle Resources).

## 2. Apple — ключ APNs

Ключ уже создан: **`AuthKey_Z53M239SM5.p8`**

| Поле | Значение |
|------|----------|
| **Team ID** | `9GWY643NV7` (Apple Developer → Membership; тот же, что в Xcode и Firebase) |
| **Key ID** | новый ключ, созданный в команде `9GWY643NV7` |

Старый ключ `AuthKey_Z53M239SM5.p8` выпущен командой `9D79UST58L` и на Team ID `9GWY643NV7` не действует. Создайте ключ заново: Developer → Keys → Apple Push Notifications service (APNs). Файл `.p8` скачивается один раз; в git не класть.

## 3. Firebase — загрузка APNs (обязательно для push в шторку)

1. [Firebase Console](https://console.firebase.google.com/project/stocrm-edf31/settings/cloudmessaging) → **Project settings** → вкладка **Cloud Messaging**.
2. Блок **Apple app configuration** → приложение **ru.app72.vagmarket**.
3. **Upload** → новый файл `.p8` команды `9GWY643NV7`.
4. **Key ID** этого ключа · **Team ID:** `9GWY643NV7` → **Upload**.

Без этого шага FCM принимает запросы с BFF, но **Apple не доставит** push на iPhone.

## 4. Xcode / Codemagic

- В Xcode: **Signing & Capabilities** → **Push Notifications** (+ **Background Modes** → Remote notifications, если ещё нет).
- Пересобрать TestFlight в Codemagic (`codemagic.yaml`, `--build-name=1.0.3`).

## 5. Apple Developer — capability Push

В [Identifiers](https://developer.apple.com/account/resources/identifiers/list) для `ru.app72.vagmarket` должна быть включена **Push Notifications**. После этого пересоздать provisioning profile (Codemagic: `fetch-signing-files --create`).

В Xcode-проекте уже есть entitlements (`aps-environment`) и `UIBackgroundModes` → `remote-notification`.

## 6. Codemagic — GoogleService-Info.plist

Файл лежит в репозитории: `prototype/ios/Runner/GoogleService-Info.plist` (проект `stocrm-edf31`, bundle `ru.app72.vagmarket`). Шаг в `codemagic.yaml` по-прежнему может перезаписать plist из `GOOGLE_SERVICE_INFO_PLIST`, если задан.

Без plist Firebase на iOS не инициализируется — системные push и FCM-токен не работают.

## 7. Проверка

1. Установить **новую** сборку из TestFlight (старые без entitlements не покажут переключатель в iOS).
2. При первом запуске разрешить уведомления в системном диалоге.
3. **Настройки → VAG Market → Уведомления** — должен появиться системный вкл/выкл.
4. Войти в приложение (токен уйдёт на `POST /v1/devices`).
5. В админке BFF — рассылка на свой номер или ответ в чат; push в шторке, не только в inbox.

Если пункта «Уведомления» в настройках iOS нет: приложение ещё не запрашивало разрешение (нет plist / не пересобрали) или пользователь не прошёл диалог.

Если push не приходит: BFF `devices` в `week3.json`, Firebase → Cloud Messaging — ошибки доставки для iOS.

## 8. Бейдж есть, баннеров в шторке нет

На iPhone это **три разных переключателя**:

1. **Настройки → VAG Market → Уведомления** — «Допуск уведомлений» **Вкл.**
2. Там же включите **Экран блокировки**, **Центр уведомлений** и **Баннеры** (стиль «Временные» или «Постоянные»).
3. **Фокусирование / «Не беспокоить»** — разрешите уведомления от VAG Market.

В приложении (сборка **18+**): при открытом приложении баннер дублируется через локальное уведомление; в фоне — через APNs. Если в Firebase Cloud Messaging для iOS ошибка **`Invalid APNs credential`**, загрузите `.p8`, созданный в команде **`9GWY643NV7`**, с её Key ID. Ключ другой команды Apple не примет.

Проверка с сервера: админка → рассылка на **89829209223** или `POST /v1/notifications/test` из приложения (после входа).
