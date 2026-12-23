# 03. Установленное ПО и твики

Состояние на 2026-12-22, LineageOS 17.1 + Magisk v27.0. Адрес планшета в локальной сети
ниже обозначен `<TABLET_IP>` (пример: `192.168.x.x`).

## Стартовый рабочий набор

Это минимум, с которого стоит начать на свежепрошитом TB-X304L: **Magisk, Termux (+ Termux:Boot),
DroidTop, Brave**. Всё остальное (JamesDSP и т. п.) — по желанию, см. ниже «Опционально».
Порядок установки — как в списке: сначала root, затем остальное.

### 1. Magisk — root и скрытие

- Версия **v27.0** (`27.0:MAGISK:R`), ставится zip-ом из TWRP — см. [docs/02](02-lineageos-and-magisk.md#4-magisk).
  Magisk v31.1 на этой сборке вёл себя хуже — не рекомендуется.
- Для банковских приложений: Zygisk → Enforce DenyList → Configure DenyList (приложения,
  `com.google.android.gms` + `com.google.android.gms.unstable`, `com.android.vending`) → Hide the Magisk app →
  перезагрузка. Пошагово: [docs/02, раздел 5](02-lineageos-and-magisk.md#5-скрытие-root-для-банковских-приложений).
- Если приложение всё ещё проверяет Play Integrity — модули PlayIntegrityFix / Shamiko (не проверялись).

### 2. Termux + Termux:Boot

- Источник: **F-Droid** (f-droid.org) — основной источник открытого ПО для Android, и именно
  оттуда нужно брать Termux и его плагины. **Не из Play Store.** Версия, с которой всё проверено: 0.118.3.
- Поставьте F-Droid, из него — **Termux** и **Termux:Boot** (при желании и Termux:Styling). Все три —
  из одного источника.
- Запустите Termux и выполните скрипт [scripts/termux-starter-setup.sh](../scripts/termux-starter-setup.sh):
  он ставит стартовый набор CLI (`openssh git python curl wget rsync tmux htop nano vim jq ripgrep`)
  и создаёт автозапуск `sshd`. Вручную то же самое:

```sh
pkg update -y && pkg upgrade -y
pkg install -y openssh git python curl wget rsync tmux htop nano vim jq ripgrep
termux-setup-storage        # разрешение на общее хранилище (появится ~/storage)
```

- **Termux:Boot** нужно один раз открыть (иначе Android не разрешит ему запускаться при загрузке).
- `sshd` слушает порт **8022**; детали входа по ключам и `ssh tablet` — в разделе
  «Termux, Termux:Boot, Termux:Styling, SSH» ниже.

### 3. DroidTop

- Версия **1.12.1** (GPL-3.0), **Root-режим**: живой оверлей/монитор CPU, RAM, GPU (Adreno 308 по
  спецификации SoC) и температур, где их отдаёт ядро; без root часть данных недоступна.
- Ставится APK-файлом (хэш — в сводной таблице ниже). При первом запуске выберите Root-режим и разрешите `su`
  во всплывающем окне Magisk. Не добавляйте DroidTop в DenyList.
- Необязательно: разрешение «Поверх других окон» для оверлея.

### 4. Brave Browser

- **Stable, arm64** — проверено `1.101.68` (`BraveMonoarm64.apk`, minSdk 29 — подходит для Android 10).
- Встроенный блокировщик рекламы (Shields) и достаточно лёгкий для Snapdragon 425 / 2 ГБ RAM;
  не держите много открытых вкладок.
- Play Store может предложить Brave **Nightly** — ставьте именно stable.

### Привычки: тёмная тема и снимки состояния

- Тёмная тема: `settings put secure ui_night_mode 2`.
- Снимок состояния до и после каждого изменения — [scripts/snap-tb.sh](../scripts/snap-tb.sh), см. [docs/04](04-snapshots-and-todo.md).

### Опционально

- **JamesDSP** (системный эквалайзер) — приятный аудио-мод, но не часть базового набора:
  [раздел ниже](#опционально-jamesdsp-системный-эквалайзер).

## Сводка

Ядро стартового набора — Magisk, Termux (+ Termux:Boot), DroidTop, Brave; JamesDSP — опционально.

| Компонент | Версия | Источник | SHA256 |
|---|---|---|---|
| Magisk | v27.0 (`27.0:MAGISK:R`) | github.com/topjohnwu/Magisk, релиз v27.0 | `f511bd33d3242911d05b0939f910a3133ef2ba0e0ff1e098128f9f3cd0c16610` |
| Termux | 0.118.3 | F-Droid (`com.termux`) | `e6265a57eb5ca363808488e3b01955958bed93bc0c8a0d281849b363b11027ec` |
| Termux:Boot | F-Droid | F-Droid (`com.termux.boot`) | версию и хэш уточнить |
| Termux:Styling | F-Droid | F-Droid (`com.termux.styling`) | версию и хэш уточнить |
| openssh (Termux) | 10.6p2 | `pkg install openssh` | — |
| Brave Browser (stable) | 1.101.68, `BraveMonoarm64.apk` | github.com/brave/brave-browser, релиз v1.101.68 | `2fb9ecfc5d74da03ca4cb0e6ef63541eed9e192c2babc43e144a5027de095143` |
| JamesDSP (модуль `ainur_jamesdsp`) | v6.1 (11-27-2023) | github.com/therealahrion/JamesDSPManager | `f2b852438e86cf162bec21b717e73d8945c023640d4a3f4bed08a70b5b84de68` |
| DroidTop | 1.12.1 (GPL-3.0), `io.github.xtratter.droidtop` | GitHub-релиз DroidTop | `40aa5d1e01ac5a66d2712d984f1c82dc0935fd86f449f6b2dccb890f985e8479` |

Все APK ставились вручную (`adb install` или через файловый менеджер): Play Store на сборке
есть (OpenGApps pico), но загрузки через него были слишком медленными, а Brave Nightly
из Play оказался лишним (см. ниже).

## Termux, Termux:Boot, Termux:Styling, SSH

1. Ставить **только F-Droid-сборки** Termux и плагинов (сборки из разных источников — F-Droid, GitHub, Play — подписаны по-разному, поэтому
   Termux и плагины нельзя смешивать между источниками).
2. В Termux: `pkg update && pkg install openssh` (получили openssh 10.6p2).
3. Пароль и ключ: задать пароль `passwd` или положить публичный ключ ПК в
   `~/.ssh/authorized_keys`. Рекомендуется вход только по ключам (`PasswordAuthentication no`).
4. Запуск: `sshd` (слушает порт **8022**, не 22). Пользователь — тот, что назначил Android
   (вида `u0_aNNN`, `whoami` покажет).
5. На ПК в `~/.ssh/config`:

```
Host tablet
    HostName <TABLET_IP>
    Port 8022
    User <termux-user>
    IdentityFile ~/.ssh/<ваш_ключ>
```

   после этого `ssh tablet`.
6. Автозапуск после перезагрузки — через Termux:Boot (пока в списке отложенного, см. docs/04).

## Brave

- Stable **1.101.68** (`com.brave.browser`, `BraveMonoarm64.apk`, minSdk 29 — подходит для Android 10).
- В Play Store на планшете предлагается **Brave Nightly** (`com.brave.browser_nightly`);
  он тоже оказался установлен. Для стабильной работы используем stable; Nightly можно удалить.

## Опционально: JamesDSP (системный эквалайзер)

- Модуль Magisk `ainur_jamesdsp` v6.1, пакет `james.dsp` (вариант интерфейса выбирается при установке модуля), 32-битная
  `libjamesdsp.so` (userspace аудио на этой сборке — 32-битный).
- Штатный `org.lineageos.audiofx` (AudioFX) **отключён** (`pm disable-user --user 0 org.lineageos.audiofx`),
  чтобы не конфликтовал.
- Проверка загрузки: `dumpsys media.audio_flinger | grep -i jamesdsp`; смонтированная библиотека —
  `/vendor/lib/soundfx/libjamesdsp.so`.

### Гонка загрузки и фикс

**Диагноз:** на TB-X304L сервис `vendor.audio-hal-2-0` и `audioserver` стартуют примерно
на 5 секунд **раньше**, чем Magisk смонтирует модули. Аудио-HAL успевает прочитать
`audio_effects` без JamesDSP, и эффект не подхватывается.

**Фикс:** скрипт `/data/adb/service.d/99-jamesdsp-audio-restart.sh` (копия:
[scripts/99-jamesdsp-audio-restart.sh](../scripts/99-jamesdsp-audio-restart.sh)). Он ждёт
`sys.boot_completed`, проверяет, что модуль включён и библиотека смонтирована, и если JamesDSP
ещё не в audio_flinger — перезапускает `vendor.audio-hal-2-0` и `audioserver`. Журнал —
`/cache/jamesdsp-audio-restart.log`.

```sh
su -c 'cp 99-jamesdsp-audio-restart.sh /data/adb/service.d/ && chmod 755 /data/adb/service.d/99-jamesdsp-audio-restart.sh'
```

Проверка после перезагрузки: `su -c 'cat /cache/jamesdsp-audio-restart.log'`.

Имя сервиса `vendor.audio-hal-2-0` зависит от сборки: проверьте `getprop | grep 'init.svc.*audio'`.

Состав модулей Magisk на планшете: только `ainur_jamesdsp`.

## DroidTop 1.12.1

Монитор нагрузки (CPU, RAM, GPU Adreno 308 по спецификации SoC) в **Root-режиме** — без root GPU-данные не читаются.
Выбран из нескольких кандидатов (CPU Info, AnotherMonitor, DeviceWatch, RTMON).
Необязательно: разрешение «Поверх других окон» для оверлея (в списке отложенного).

## Системные настройки

| Настройка | Как |
|---|---|
| Тёмная тема | `settings put secure ui_night_mode 2` (`settings get secure ui_night_mode` → 2) |
| Wi-Fi ADB | `adb tcpip 5555`, затем `adb connect <TABLET_IP>:5555`. **После перезагрузки `adb tcpip` сбрасывается** — повторять по USB (постоянная настройка на нашей сборке не делалась) |
| Заставка (экран блокировки + рабочий стол) | `WallpaperManager.setStream(…, FLAG_SYSTEM \| FLAG_LOCK)` через маленькую Java-программу [scripts/SetWp.java](../scripts/SetWp.java): горизонтальное изображение под экран 2048×1280, запускается через `app_process` (без UI и перезагрузки). Подготовка картинки — на ПК (масштабирование, при необходимости размытый фон по бокам) |

## Прочее

- Модем/LTE работает (baseband цел после прошивки).
- Свободно после установки: /data 8,7 ГБ (около 8,5 ГБ свободно на момент первой загрузки).
- Оперативной памяти мало (≈2 ГБ, активно используется swap) — лишние фоновые приложения не ставить.
