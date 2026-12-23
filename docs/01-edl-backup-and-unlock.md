# 01. EDL, бэкап и разблокировка загрузчика

Цель: снять полный бэкап критичных разделов **до** любых записей, разблокировать загрузчик
(стоковый «OEM unlock» серый), поставить TWRP. Хост: Linux-ПК (Arch Linux). Пути `<BACKUP_DIR>` ниже — ваша локальная папка для бэкапов.

## Предыстория: почему EDL

20.12 попытка штатной разблокировки (`fastboot oem unlock-go`) упёрлась в выключенный
«OEM unlock» (`sys.oem_unlock_allowed` ≠ 1) — на стоке Android 8.1 прошивка его блокирует.
Рабочий путь — EDL (Qualcomm 9008) и правка раздела `devinfo`.

## 1. Вход в EDL

- Вариант 1: на выключенном планшете **`Vol+` + `Vol-` + Power** при подключённом USB.
- Вариант 2: с включённого и подключённого по ADB: `adb reboot edl` (способ из наших заметок; на стоке 8.1 основным путём были кнопки; `adb reboot edl` проверяйте на своей сборке).
- **Грабля:** `Vol+` один загружает в **fastboot**, а не в EDL.

| Режим | Как войти |
|---|---|
| EDL (9008) | `Vol+` + `Vol-` + Power с USB-кабелем, или `adb reboot edl` |
| fastboot | `Vol+` один (с USB) или `adb reboot bootloader` |
| recovery (TWRP) | `adb reboot recovery` |
- Признак успеха на ПК: `lsusb` показывает `05c6:9008` (Qualcomm HS-USB QDLoader 9008).

### udev-правило (на Linux-ПК)

Файл `/etc/udev/rules.d/99-edl.rules` (копия: [scripts/99-edl.rules](../scripts/99-edl.rules)):

```
SUBSYSTEM=="usb", ATTRS{idVendor}=="05c6", ATTRS{idProduct}=="9008", MODE="0660", GROUP="uucp"
```

Применить: `sudo udevadm control --reload-rules && sudo udevadm trigger`. Добавьте себя в группу: `sudo usermod -aG uucp $USER` (перелогиньтесь). Группа `uucp` есть в
Arch; на Debian/Ubuntu замените на `plugdev`/`dialout` или используйте `TAG+="uaccess"`.
**Грабля:** ModemManager/qcserial могут перехватывать порт 9008 — на время работы
`sudo systemctl stop ModemManager`. До и после изменения снят снимок состояния ПК (см. docs/04).

## 2. Инструмент и firehose-лоадер

- Инструмент: **bkerler/edl** (git `2ce7cf2`, 2026-11-26), запускается как `edl`.
  Предупреждения «Capstone/Keystone library is missing (optional)» и
  «Sector size in XML 4096 does not match disk sector size 512» на работу **не влияли**.
- Лоадер: `TB-X304L.mbn` (380 636 байт), MSM8917, **HWID `0x000560e1`**, OEM_ID `0x0000`,
  QCVER `BOOT.BF.3.3-00209`. SHA256 лоадера:
  `e66e47d79bae75ee833984e2d8f781dc6e8180e15cf6a47a01880f211000a7d5`.
- Лоадер лежит локально: `<BACKUP_DIR>/loaders/TB-X304L.mbn`. Это файл Qualcomm/Lenovo — в репозиторий не кладём; ищите `TB-X304L.mbn` в EDL-гайдах/репозиториях лоадеров (сверяйте HWID и SHA256).
- Режим после загрузки лоадера: `firehose`.

## 3. Полный read-only дамп

- Снято **45 критичных разделов** + GPT (`gpt_main0.bin`, `gpt_backup0.bin`,
  `gpt_backup0_header.bin`): 48 файлов, **887 765 504 байт (~847 МиБ)**.
- Намеренно **пропущены**: `system` (4 ГиБ), `cache` (256 МиБ), `userdata` (~9 ГиБ) — они
  восстановимы или не содержат уникального.
- Проверка: `sha256sum -c SHA256SUMS` → **48/48 OK**.
- Проверка GPT: защитный MBR `55AA`, основной и резервный заголовки `EFI PART`, CRC32
  заголовков и массива записей совпадают, пересечений разделов нет, размеры 45 разделов
  совпадают с таблицей.
- Путь: `<BACKUP_DIR>/edl-dump/` (`partitions/`, `gpt.txt`,
  `SHA256SUMS`, `METADATA.md`, `RECOVERY-MAP.md`). Серийные поля в `gpt.txt` замаскированы.
- Снятые разделы: DDR, aboot(+bak), apdp, boot, cmnlib(64)(+bak), config, devcfg(+bak),
  devinfo, dip, dpo, dsp, fsc, fsg, keymaster(+bak), keystore, lenovocust, limits, logdump,
  mcfg, mdtp, misc, modem, modemst1, modemst2, mota, msadp, oem, persist, recovery, rpm(+bak),
  sbl1(+bak), sec, splash, ssd, syscfg, tz(+bak).

> **Важно:** `modemst1/2`, `fsg`, `fsc`, `persist` содержат IMEI, калибровки LTE и другие
> уникальные данные устройства. Это бэкап «на случай беды»: хранить только локально,
> **никогда** не публиковать и не коммитить.

Принцип «сначала полный дамп, потом любые записи» — обязательный: без него при ошибке вернуть
оригинальную прошивку будет нечем.

## 4. Разблокировка загрузчика через `devinfo`

Раздел `devinfo` (1 МиБ, старт на секторе 1 052 672, 2048 секторов по 512 Б). Флаг
разблокировки в нём правится байтом: смещение **`0x10`: `0x00` → `0x01`**.

Порядок (команды — ориентир для bkerler/edl, синтаксис сверяйте с `edl --help` своей версии; везде нужен `--loader=TB-X304L.mbn`):

1. Прочитать `devinfo` в файл (`edl --loader=TB-X304L.mbn r devinfo devinfo.bin`; он уже есть в дампе), сделать копию `devinfo_unlocked.bin`.
2. **Проверить формат:** `xxd -l 32 devinfo.bin` — в начале ожидается сигнатура `ANDROID-BOOT!`, а байт по смещению `0x10` должен быть `00`. Если иначе — **остановиться**: разметка другая, правка вслепую опасна. Способ проверен только на TB-X304L с этим aboot.
3. В копии изменить байт по смещению `0x10` на `0x01`, остальное не трогать.
4. Записать копию (`edl --loader=TB-X304L.mbn w devinfo devinfo_unlocked.bin`), затем прочитать обратно
   в `devinfo_readback.bin` и сравнить побайтно (`cmp`).
5. Перезагрузить (`edl --loader=TB-X304L.mbn reset`). Проверка: в fastboot `Device unlocked: true`.

Результат 2026-12-22: подтверждено `Device unlocked: true`. Рабочие файлы:
`<BACKUP_DIR>/edl-work/` (`devinfo_unlocked.bin`, `devinfo_readback.bin`,
журналы `w-devinfo.log`, `r-devinfo.log`).

> Замечание: `edl reset` может вернуть `USBError(19, No such device)` — планшет уже
> перезагружается, это не ошибка.

## 5. TWRP 3.4.0

- Образ: `tbx304-twrp-3.4.0-20201207.img` (25 180 160 байт),
  SHA256 `eb39059470ae4cf299af8f8603c3a3b4b6cfba370bc6e93735a434d708e1783d`.
- Записан в раздел `recovery` тем же способом через EDL (49 180 секторов), проверен
  обратным чтением (`recovery_readback.bin`).
- Вход в TWRP: `adb reboot recovery`.
- Внутри TWRP: `/data` отформатирован в **ext4** (обязательно при переходе со стока 8.1:
  шифрование несовместимо) — но см. фикс бутлупа в docs/02.

Дальше: [02 — LineageOS и Magisk](02-lineageos-and-magisk.md).
