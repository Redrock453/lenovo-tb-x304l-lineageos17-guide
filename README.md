# Lenovo Tab 4 10 LTE (TB-X304L) — LineageOS 17.1 + Magisk + Termux

Рабочая документация по планшету **Lenovo Tab 4 10 LTE, модель TB-X304L**: как он был
разблокирован через EDL, перепрошит и доведён до рабочего состояния. Всё описано пошагово,
с граблями, версиями ПО и скриптами. Состояние на конец 2026-12-22.

> ⚠️ **Риск.** Разблокировка загрузчика и перепрошивка стирают данные и могут окирпичить
> устройство. Всё здесь проверено на одном экземпляре TB-X304L; на другой ревизии/модели
> (TB-X304F/X) действуйте на свой страх и риск. Перед любыми записями сделайте полный дамп (docs/01).
>
> Документация обезличена: серийные номера, IMEI/IMSI/ICCID, MAC, параметры сот, WAN-IP, ключи и
> токены сюда не попадают. Бинарные дампы разделов (в них есть IMEI и калибровки) публиковать
> **нельзя** — храните их только локально.

## Железо

| Параметр | Значение |
|---|---|
| Модель | Lenovo Tab 4 10 LTE, TB-X304L |
| SoC | Qualcomm MSM8917 (Snapdragon 425), 4×Cortex-A53 |
| GPU | Adreno 308 |
| RAM / ROM | 2 ГБ / 16 ГБ eMMC (30 535 680 секторов по 512 Б, 48 разделов GPT) |
| Стоковая ОС | Android 8.1, загрузчик заблокирован, «OEM unlock» неактивен |
| Ядро | 3.18.140 (сборка LineageOS 2021-04-08); аудио-библиотеки на этой сборке 32-битные |

## Рекомендуемый стартовый набор

Минимальный «рабочий набор» после прошивки (подробности и шаги — в
[docs/03](docs/03-software-and-mods.md#стартовый-рабочий-набор)):

| # | Программа | Версия (проверено) | Зачем | Подробности |
|---|---|---|---|---|
| 1 | **Magisk** | v27.0 | root + Zygisk, Enforce DenyList, скрытие приложения Magisk для банковских приложений | [docs/02](docs/02-lineageos-and-magisk.md#5-скрытие-root-для-банковских-приложений), [docs/03](docs/03-software-and-mods.md#1-magisk--root-и-скрытие) |
| 2 | **Termux** (сборка F-Droid) + **Termux:Boot** | 0.118.3 | полноценный Linux-userspace, `sshd` на порту 8022, базовые CLI-утилиты | [docs/03](docs/03-software-and-mods.md#2-termux--termuxboot), [scripts/termux-starter-setup.sh](scripts/termux-starter-setup.sh) |
| 3 | **DroidTop** | 1.12.1 (root-режим) | живой монитор CPU / RAM / GPU / температур | [docs/03](docs/03-software-and-mods.md#3-droidtop) |
| 4 | **Brave Browser** (Stable, arm64) | 1.101.68 | браузер со встроенным блокировщиком рекламы, достаточно лёгкий для Snapdragon 425 / 2 ГБ | [docs/03](docs/03-software-and-mods.md#4-brave-browser) |

**Опционально:** [JamesDSP](docs/03-software-and-mods.md#опционально-jamesdsp-системный-эквалайзер) v6.1 —
системный аудио-эквалайзер (Magisk-модуль + `james.dsp`). Приятный мод, но в базовый набор не входит.

Привычка, которая окупается: снимок состояния до и после каждого изменения —
[scripts/snap-tb.sh](scripts/snap-tb.sh), см. [docs/04](docs/04-snapshots-and-todo.md).

## Итоговое состояние

| Слой | Что стоит |
|---|---|
| Прошивка | LineageOS 17.1 (Android 10), неофициальная сборка 2021-04-08 (HighwayStar), тема tbx304f/l/x |
| Рекавери | TWRP 3.4.0 (tbx304-twrp-3.4.0-20201207.img) |
| GApps | OpenGApps arm64 10.0 **pico** 2022-05-03 |
| Root | **Magisk v27.0** (`27.0:MAGISK:R`), загрузка ~40 с (Magisk v31.1 откатили, см. docs/02) |
| Терминал | Termux 0.118.3 (F-Droid) + Termux:Boot + Termux:Styling, openssh 10.6p2, sshd :8022 |
| Браузер | Brave stable 1.101.68 |
| Звук | JamesDSP (ainur_jamesdsp v6.1, пакет `james.dsp`), `org.lineageos.audiofx` отключён |
| Мониторинг | DroidTop 1.12.1 (root-режим: CPU/RAM/GPU Adreno 308) |
| Оформление | Тёмная тема (`ui_night_mode=2`), своя горизонтальная заставка 2048×1280 |
| Доступ | `ssh tablet` (Termux sshd, порт 8022); Wi-Fi ADB `<TABLET_IP>:5555` (LAN-адрес планшета) |

## Карта документации

| Файл | Содержание |
|---|---|
| [docs/01-edl-backup-and-unlock.md](docs/01-edl-backup-and-unlock.md) | EDL, firehose-лоадер, read-only дамп 45 критичных разделов (system/cache/userdata пропущены), разблокировка через `devinfo`, TWRP |
| [docs/02-lineageos-and-magisk.md](docs/02-lineageos-and-magisk.md) | LineageOS 17.1 + GApps, бутлуп `forceencrypt=footer` и его фикс, Magisk v31.1 → v27.0 |
| [docs/03-software-and-mods.md](docs/03-software-and-mods.md) | Стартовый рабочий набор, каталог ПО с версиями, источниками и SHA256, JamesDSP (опционально) и гонка загрузки, системные настройки |
| [docs/04-snapshots-and-todo.md](docs/04-snapshots-and-todo.md) | Снимки состояния до/после, пути бэкапов, отложенные задачи |
| [scripts/99-edl.rules](scripts/99-edl.rules) | udev-правило для EDL (05c6:9008) на Linux-ПК |
| [scripts/snap-tb.sh](scripts/snap-tb.sh) | Снимок состояния планшета через ADB |
| [scripts/termux-starter-setup.sh](scripts/termux-starter-setup.sh) | Стартовая настройка Termux: базовые пакеты, `sshd`, автозапуск через Termux:Boot |
| [scripts/99-jamesdsp-audio-restart.sh](scripts/99-jamesdsp-audio-restart.sh) | Magisk service.d: перезапуск аудио-HAL после загрузки |
| [scripts/SetWp.java](scripts/SetWp.java) | Установка обоев (дом + экран блокировки) через `WallpaperManager` |

## Безопасность после установки

Сборка — Android 10 с патчами 2021 года + root + sshd + ADB по Wi-Fi. Не используйте её в чужих
сетях: выключайте `adb tcpip`, оставляйте sshd только с входом по ключам (`PasswordAuthentication no`).

## Быстрые факты и грабли

- **EDL** = `Vol+` + `Vol-` + Power или `adb reboot edl`. **`Vol+` один — это fastboot, не EDL.**
- Бутлуп после установки Lineage на шифрованный /data: нужен свободный хвост 16 КБ в userdata (`forceencrypt=footer`).
- JamesDSP без фикса не подхватывается: аудио-HAL стартует раньше, чем Magisk смонтирует модули.
- Wi-Fi ADB после перезагрузки сбрасывается; sshd сам не поднимается, пока не настроен Termux:Boot (в списке отложенного).
- Не публиковать: дампы `modemst1/2`, `fsg`, `persist`, `devinfo` и всё, где есть IMEI/серийники.

## English summary

Step-by-step notes for the **Lenovo Tab 4 10 LTE (TB-X304L, MSM8917, 2 GB/16 GB)** whose stock bootloader
cannot be unlocked via the greyed-out "OEM unlock": EDL (9008) full read-only backup → unlock by flipping a
byte in `devinfo` → TWRP 3.4.0 → unofficial LineageOS 17.1 (Android 10) + OpenGApps pico → Magisk v27.0 →
Termux/SSH, Brave, JamesDSP (with a boot-order fix) and DroidTop. The text is in Russian; commands, hashes
and file names are language-neutral. Key pitfalls: `Vol+` alone = fastboot (EDL = `Vol+ + Vol- + Power` or
`adb reboot edl`); `forceencrypt=footer` bootloop needs the last 16 KB of userdata free; Magisk v31.1 was
worse than v27.0 on this build; the audio HAL starts before Magisk mounts modules, so JamesDSP needs a
`service.d` restart script.

## Лицензия и источники

Скрипты — лицензия MIT, текст — CC BY-SA 4.0 (см. `LICENSE`). Сторонние файлы
(LineageOS, TWRP, OpenGApps, Magisk, Brave, JamesDSP, DroidTop, Termux) принадлежат своим авторам и здесь не распространяются — только ссылки и хэши.
