#!/bin/bash
set -e

clear
echo "======================================="
echo "   SOCKS5 over TLS Installer / Menu    "
echo "======================================="
echo

show_menu() {
    echo "1) Install SOCKS5 over TLS"
    echo "2) Status"
    echo "3) Uninstall"
    echo "4) Exit"
    echo
}

status() {
    echo "[STATUS]"
    systemctl is-active danted stunnel4 || echo "One or both services not running"
    ss -tulpn | grep -E "1080|443" || echo "No listening ports found"
    echo
}

uninstall() {
    echo "[Uninstalling...]"
    systemctl stop danted stunnel4 || true
    systemctl disable danted stunnel4 || true
    rm -f /etc/danted.conf /etc/stunnel/stunnel.conf
    echo "Uninstall complete"
    exit 0
}

install_socks() {
    read -rp "Enter domain (e.g. example.com): " DOMAIN
    if [[ -z "$DOMAIN" ]]; then
        echo "Domain cannot be empty"
        exit 1
    fi

    read -rp "Enter port [443]: " PORT
    PORT=${PORT:-443}

    read -rp "Enter SOCKS username: " SOCKS_USER
    if [[ -z "$SOCKS_USER" ]]; then
        echo "Username cannot be empty"
        exit 1
    fi

    read -rsp "Enter SOCKS password: " SOCKS_PASS
    echo
    read -rsp "Confirm password: " SOCKS_PASS2
    echo
    if [[ "$SOCKS_PASS" != "$SOCKS_PASS2" ]]; then
        echo "Passwords do not match"
        exit 1
    fi

    echo
    echo "Summary:"
    echo " Domain   : $DOMAIN"
    echo " Port     : $PORT"
    echo " Username : $SOCKS_USER"
    read -rp "Continue installation? [y/N]: " CONFIRM
    [[ "$CONFIRM" =~ ^[Yy]$ ]] || exit 0

    echo "[1/6] Detecting network interface..."
    IFACE=$(ip route get 1 | awk '{print $5; exit}')

    echo "[2/6] Installing packages..."
    apt update
    apt install -y dante-server stunnel4 certbot

    echo "[3/6] Creating SOCKS user..."
    id "$SOCKS_USER" &>/dev/null || useradd -M -s /usr/sbin/nologin "$SOCKS_USER"
    echo "$SOCKS_USER:$SOCKS_PASS" | chpasswd

    echo "[4/6] Configuring Dante..."
    cat > /etc/danted.conf <<EOF
logoutput: syslog
internal: 127.0.0.1 port = 1080
external: $IFACE
method: username
user.notprivileged: nobody

client pass {
  from: 0.0.0.0/0 to: 0.0.0.0/0
}

pass {
  from: 0.0.0.0/0 to: 0.0.0.0/0
  protocol: tcp udp
  method: username
}
EOF

    systemctl restart danted
    systemctl enable danted

    echo "[5/6] Obtaining TLS certificate..."
    systemctl stop stunnel4 || true
    certbot certonly --standalone -d "$DOMAIN" --non-interactive --agree-tos -m admin@"$DOMAIN"

    echo "[6/6] Configuring stunnel..."
    cat > /etc/stunnel/stunnel.conf <<EOF
foreground = no
pid = /var/run/stunnel.pid

[socks-tls]
accept = $PORT
connect = 127.0.0.1:1080
cert = /etc/letsencrypt/live/$DOMAIN/fullchain.pem
key  = /etc/letsencrypt/live/$DOMAIN/privkey.pem
EOF

    sed -i 's/ENABLED=0/ENABLED=1/' /etc/default/stunnel4
    systemctl restart stunnel4
    systemctl enable stunnel4

    echo
    echo "======================================="
    echo " Installation completed successfully ✅"
    echo " Server   : $DOMAIN"
    echo " Port     : $PORT"
    echo " Type     : SOCKS5 over TLS"
    echo " Username : $SOCKS_USER"
    echo "======================================="
}

# main loop
while true; do
    show_menu
    read -rp "Choose an option [1-4]: " CHOICE
    case $CHOICE in
        1) install_socks ;;
        2) status ;;
        3) uninstall ;;
        4) exit 0 ;;
        *) echo "Invalid option";;
    esac
done
