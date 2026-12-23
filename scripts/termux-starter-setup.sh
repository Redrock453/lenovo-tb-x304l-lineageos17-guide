#!/data/data/com.termux/files/usr/bin/sh
# Стартовая настройка Termux на TB-X304L (запускать ВНУТРИ Termux, сборка F-Droid).
# Что делает: ставит базовые CLI-пакеты, запрашивает доступ к хранилищу, создаёт автозапуск sshd
# для Termux:Boot. Пароли и ключи не создаёт и не трогает.
# Запуск:  sh termux-starter-setup.sh
set -eu

echo "== 1/4 Обновление пакетов =="
pkg update -y && pkg upgrade -y

echo "== 2/4 Стартовый набор CLI =="
pkg install -y openssh git python curl wget rsync tmux htop nano vim jq ripgrep

echo "== 3/4 Доступ к общему хранилищу (появится ~/storage) =="
# Откроется системный запрос разрешения — подтвердите его на планшете.
termux-setup-storage || echo "пропущено: подтвердите разрешение вручную и повторите"

echo "== 4/4 Автозапуск sshd через Termux:Boot =="
# Termux:Boot нужно ОДИН РАЗ открыть вручную после установки, иначе Android не даст ему стартовать при загрузке.
mkdir -p "$HOME/.termux/boot"
cat > "$HOME/.termux/boot/start-sshd.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
sshd
EOF
chmod +x "$HOME/.termux/boot/start-sshd.sh"

# Запустить sshd сейчас, если ещё не запущен
pgrep -x sshd >/dev/null 2>&1 || sshd

echo
echo "Готово."
echo "  Пользователь Termux:  $(whoami)"
echo "  sshd слушает порт:   8022"
echo "  Дальше: добавьте ВАШ публичный ключ в ~/.ssh/authorized_keys"
echo "  (или задайте пароль командой passwd) и подключайтесь:"
echo "    ssh -p 8022 <termux-user>@<TABLET_IP>"
echo "  Рекомендуется вход только по ключам: PasswordAuthentication no в"
echo "  $PREFIX/etc/ssh/sshd_config."
