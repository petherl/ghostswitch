#!/bin/bash

G="\033[1;32m"
R="\033[1;31m"
Y="\033[1;33m"
N="\033[0m"

TORRC_PATH="/etc/tor/torrc"
TORRC_BACKUP="/etc/tor/torrc.backup_ghost"

ask() {
  echo -e "${Y}[+] Choose an option:${N}"
  echo "  [I] Install"
  echo "  [U] Uninstall"
  read -p "[+] Your choice (I/U): " choice
}

install() {
  echo -e "${G}[+] Installing GhostSwitch...${N}"
  sudo mkdir -p /usr/share/ghostswitch
  sudo cp ghostswitch.sh /usr/share/ghostswitch/
  sudo chmod +x /usr/share/ghostswitch/ghostswitch.sh

  # Global launcher
  echo '#!/bin/bash' | sudo tee /usr/bin/ghostswitch > /dev/null
  echo 'bash /usr/share/ghostswitch/ghostswitch.sh "$@"' | sudo tee -a /usr/bin/ghostswitch > /dev/null
  sudo chmod +x /usr/bin/ghostswitch

  # Backup torrc and update it
  if [[ -f "$TORRC_PATH" && ! -f "$TORRC_BACKUP" ]]; then
    echo -e "${Y}[+] Backing up torrc to ${TORRC_BACKUP}${N}"
    sudo cp "$TORRC_PATH" "$TORRC_BACKUP"
  fi

  echo -e "${G}[+] Configuring torrc for control port...${N}"
  sudo bash -c "cat > $TORRC_PATH <<EOF
SocksPort 9050
Log notice file /var/log/tor/notices.log
EOF"

  echo -e "${G}[✓] Installed successfully. Now you run with: ghostswitch${N}"
}

uninstall() {
  echo -e "${R}[!] Uninstalling GhostSwitch...${N}"
  sudo rm -rf /usr/share/ghostswitch
  sudo rm -f /usr/bin/ghostswitch

  # Restore torrc
  if [[ -f "$TORRC_BACKUP" ]]; then
    echo -e "${Y}[+] Restoring original torrc...${N}"
    sudo cp "$TORRC_BACKUP" "$TORRC_PATH"
    sudo rm "$TORRC_BACKUP"
  fi

  echo -e "${G}[✓] GhostSwitch removed successfully.${N}"
}

ask
case "$choice" in
  I|i) install ;;
  U|u) uninstall ;;
  *) echo -e "${R}[-] Invalid choice. Exiting.${N}" ;;
esac
