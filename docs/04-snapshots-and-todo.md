# 04. Снимки состояния, бэкапы и отложенные задачи

## Снимки «до/после»

Перед и после каждого значимого изменения (пакет, модуль, настройка) снимается текстовый
снимок состояния — чтобы любую регрессию можно было сравнить (`diff`) с последним
рабочим состоянием. Скрипт: [scripts/snap-tb.sh](../scripts/snap-tb.sh).

```sh
TB_ADB=<TABLET_IP>:5555 ./snap-tb.sh before-brave
# ...ставим...
TB_ADB=<TABLET_IP>:5555 ./snap-tb.sh after-brave
diff snapshots/tb-*-before-brave.txt snapshots/tb-*-after-brave.txt
```

Что в снимке: версия Android/Lineage, ABI, версия Magisk, батарея, адрес wlan0, `df -h`,
`free`, `/proc/meminfo`, топ процессов по CPU, данные Brave, проверка SSH, списки
включённых и отключённых пакетов.

Пример журнала снимков: before/after для EDL-правила udev,
Magisk+Termux, Magisk 27, Termux SSH, Brave, JamesDSP, виджета нагрузки, фикса JamesDSP,
заставки (всего 17 файлов).

## Бэкапы (только локально, не публиковать)

| Что | Путь |
|---|---|
| EDL-дамп 45 разделов + GPT (847 МиБ, 48/48 SHA256) | `<BACKUP_DIR>/edl-dump/` |
| firehose-лоадер | `<BACKUP_DIR>/loaders/TB-X304L.mbn` |
| Рабочие файлы разблокировки/TWRP/boot (devinfo до/после, boot без Magisk и с Magisk) | `<BACKUP_DIR>/edl-work/` |
| Скачанные образы и APK | `<BACKUP_DIR>/flash/` |
| Копия SD-карты (до форматирования) | `<BACKUP_DIR>/sdcard-backup/` |

## Отложенные и открытые задачи

1. **Автозапуск sshd после перезагрузки.** Один раз открыть Termux:Boot на планшете и
   создать `~/.termux/boot/start-sshd.sh` (первой строкой `#!/data/data/com.termux/files/usr/bin/sh`, затем `termux-wake-lock` и `sshd`; `chmod +x`).
   Наблюдение: пока этого нет, после перезагрузки порт 8022 закрыт; Wi-Fi ADB (5555) тоже
   сбрасывается.
2. **Доступ Termux к общему хранилищу** — `termux-setup-storage` (разрешение
   READ/WRITE_EXTERNAL_STORAGE), чтобы появился `~/storage`.
3. **Остальные пакеты Termux** — базовый набор ставит [scripts/termux-starter-setup.sh](../scripts/termux-starter-setup.sh);
   дальше доустановить остальные 81 пакет из сохранённого `termux-pkgs.txt` (nodejs, termux-services и др.).
4. **SD-карта.** 64 ГБ: проверить, отформатировать (или Adoptable Storage — не рекомендуется
   на слабой eMMC/2 ГБ RAM) и решить, что на ней хранить. Копия данных карты уже снята.
5. (Необязательно) Удалить **Brave Nightly**, оставить stable.
6. (Необязательно) Выдать DroidTop разрешение на оверлей.
7. Дописать причину отказа от Magisk v31.1 (docs/02) и версии Termux:Boot/Styling (docs/03).

## Перед публикацией репозитория

- `git config user.email <id>+<login>@users.noreply.github.com` и проверка `git log --format='%an %ae'`.
- Не коммитить локальные дампы, снимки и логи (см. `.gitignore`).
