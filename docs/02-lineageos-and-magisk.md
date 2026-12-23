# 02. LineageOS 17.1, OpenGApps и Magisk

Дата: 2026-12-22. Предварительно выполнено всё из [01](01-edl-backup-and-unlock.md).

## 1. Файлы

| Файл | Размер | SHA256 |
|---|---:|---|
| `lineage-17.1-20210408-UNOFFICIAL-TBX304.zip` | 619 064 766 | `17cf841b51da90ea0a11b53a133601ca8eb52e8fb36883b27a3531218058418c` |
| `open_gapps-arm64-10.0-pico-20220503.zip` | 149 994 980 | `2f2dda03f57297f15011982f0b773fb36ef8c81ae14a805509073f44f63a3370` |
| `tbx304-twrp-3.4.0-20201207.img` | 25 180 160 | `eb39059470ae4cf299af8f8603c3a3b4b6cfba370bc6e93735a434d708e1783d` |

Источники:
- LineageOS 17.1 (Android 10), неофициальная, автор HighwayStar, сборка 2021-04-08 — тема на
  XDA: «[ROM][UNOFFICIAL][10.0] TBX304F/L/X LineageOS 17.1 for Lenovo Tab4 10» (xdaforums.com),
  файл с Google Drive / облака Mail.ru (ссылки в теме и на 4PDA, showtopic=849554).
- TWRP 3.4.0 для TBX304 — XDA, тема «TWRP and root for Tab 4 8/10/Plus…» (там же есть
  образ `tbx304-twrp-3.4.0-20201207.img`).
- OpenGApps: SourceForge, `opengapps/files/arm64/20220503/`, вариант **pico**, ARM64, Android 10.

Скачивание при медленном канале шло с докачкой (`curl -C -`), целостность — `unzip -tq` и
`sha256sum`. Не подходят для TB-X304L: LOS 17.1 от deadman96385 (только X304F), LOS 18.1 от
adazem009 (только TB-8504).

## 2. Установка (из TWRP)

1. TWRP → Wipe → Format Data (ext4) и Advanced Wipe system/cache/dalvik (типовой порядок для Lineage; сверяйтесь с инструкцией сборки).
2. Установить `lineage-17.1-…zip`.
3. Установить `open_gapps-arm64-10.0-pico-….zip` (до первой загрузки системы).
4. Перезагрузка в систему.

## 3. Грабля: бутлуп из-за `forceencrypt=footer`

**Симптом:** после установки Lineage система уходит в бесконечную перезагрузку.

**Причина:** fstab сборки использует `forceencrypt=footer` — шифрование хранит метаданные
в **последних 16 КБ** раздела userdata. Если ext4 занимает раздел целиком, футеру нет места.

**Фикс** (из TWRP, раздел userdata пересоздаётся — данные стираются):

```sh
P=/dev/block/bootdevice/by-name/userdata
umount /data 2>/dev/null                           # раздел не должен быть смонтирован
PART_BYTES=$(blockdev --getsize64 $P)            # размер раздела в байтах
[ -n "$PART_BYTES" ] || { echo 'нет размера раздела'; exit 1; }
BLOCKS=$(( (PART_BYTES - 16384) / 4096 ))          # ФС короче раздела минимум на 16 КиБ
mke2fs -t ext4 -b 4096 -O ^64bit,^metadata_csum $P $BLOCKS
# обнулить последние 16384 байта раздела под футер шифрования
dd if=/dev/zero of=$P bs=512 count=32 seek=$(( PART_BYTES/512 - 32 ))
```

- На нашем экземпляре получилось **2 356 597** блоков по 4 КиБ (≈ 9 ГиБ); у вас число будет своё — считайте по размеру раздела, как выше. (Если `blockdev` в TWRP нет, возьмите размер из `cat /proc/partitions`.)
- `-O ^64bit,^metadata_csum` — отключить эти фичи ext4; с ними бутлуп не уходил (рабочий вариант).
- Хвост 16 384 байт должен быть нулевым и свободным.

**Результат:** чистая загрузка в LineageOS 17.1 (Android 10) + OpenGApps pico; шифрованный
/data 8,7 ГБ (свободно 8,5 ГБ), модем и LTE (baseband) целы. Загрузочный образ без Magisk
сохранён локально: `<BACKUP_DIR>/edl-work/lineage_clean_boot.img` (11 161 600 байт).

> Если в будущем форматировать /data из TWRP «Format Data» — повторить этот фикс, иначе
> бутлуп вернётся.

## 4. Magisk

### Что установлено сейчас: Magisk v27.0

- `Magisk-v27.0.apk`/`.zip` (12 498 796 байт), SHA256
  `f511bd33d3242911d05b0939f910a3133ef2ba0e0ff1e098128f9f3cd0c16610`.
- Установка: zip из TWRP (патчит boot). Проверка: `su -c magisk -v` → `27.0:MAGISK:R`,
  `su -c id` → `uid=0(root)`.
- Загрузка в систему ≈ **40 с**. Патченный boot: `<BACKUP_DIR>/edl-work/boot_after_magisk27.bin`.
- Root нужен для JamesDSP (Magisk-модуль), DroidTop (GPU) и `service.d`-скриптов.

### Что было до этого: Magisk v31.1 (откатили)

- `Magisk-v31.1.apk`/`.zip` (10 679 283 байт), SHA256
  `89cefac0a318afa39fb3880c45c87b036c05bc1ebf02a7a715b7f8d7c26ac6e7`.
- Установился формально чисто (RC=0, ramdisk виден в патченом boot), но на этой сборке
  (ядро 3.18, Android 10) вёл себя хуже v27.0, поэтому был заменён на v27.0 — тот дал
  стабильную загрузку и root. Рекомендация: на этом устройстве брать **v27.0**.
- Причину («хуже») автор в журналах не зафиксировал: это **субъективная рекомендация, не проверенный факт** — проверяйте сами.

### Откат / восстановление boot

На ПК, в fastboot (загрузчик разблокирован; из TWRP `fastboot` не работает — сначала `adb reboot bootloader`):

```sh
fastboot flash boot lineage_clean_boot.img   # вернуть boot без root (11 МБ — это образ boot, не снимок раздела)
```

Файлы `boot_after_magisk*.bin` — **полные снимки раздела boot (64 МиБ)**; это архив, для отката проще использовать `lineage_clean_boot.img`. Чтобы вернуть root, заново установите zip Magisk v27.0 из TWRP.

Дальше: [03 — ПО и твики](03-software-and-mods.md).
