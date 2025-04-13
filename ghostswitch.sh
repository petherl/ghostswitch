# GhostSwitch - Auto Tor IP Changer
# Author: HErl (https://github.com/petherl/ghostswitch.git)
# License: GNU GPL v3.0
#!/bin/bash

G="\033[1;32m"
R="\033[1;31m"
Y="\033[1;33m"
C="\033[1;36m"
N="\033[0m"

banner() {
  echo -e "${G}

 #####                                 #####                               
#     # #    #  ####   ####  #####    #     # #    # # #####  ####  #    # 
#       #    # #    # #        #      #       #    # #   #   #    # #    # 
#  #### ###### #    #  ####    #       #####  #    # #   #   #      ###### 
#     # #    # #    #      #   #            # # ## # #   #   #      #    # 
#     # #    # #    # #    #   #      #     # ##  ## #   #   #    # #    # 
 #####  #    #  ####   ####    #       #####  #    # #   #    ####  #    # 

        GhostSwitch v1.0 - Auto Tor IP Changer
        Author: HErl
        Repo: https://github.com/petherl/ghostswitch.git
${N}"
}

check_deps() {
  if ! command -v tor >/dev/null 2>&1; then
    echo -e "${Y}[+] Installing tor...${N}"
    sudo apt update && sudo apt install tor -y
  fi

  if ! command -v pip3 >/dev/null 2>&1; then
    echo -e "${Y}[+] Installing pip3...${N}"
    sudo apt install python3-pip -y
  fi

  python3 -c "import requests" 2>/dev/null || {
    echo -e "${Y}[+] Installing Python requests[socks]...${N}"
    pip3 install requests[socks]
  }
}

get_ip() {
  python3 - <<EOF
import requests
ip = requests.get("http://checkip.amazonaws.com", proxies={"http":"socks5h://127.0.0.1:9050","https":"socks5h://127.0.0.1:9050"}).text.strip()
print(ip)
EOF
}

change_ip() {
  echo -e "${C}[#] Reloading Tor service...${N}"
  sudo service tor reload
  sleep 2
  echo -e "${G}[+] New IP: $(get_ip)${N}"
}

# MAIN
banner
check_deps
sudo service tor start

echo -e "${Y}[!] Set SOCKS Proxy in browser: 127.0.0.1:9050${N}"

echo -e "${C}[+] Delay between IP changes (seconds):${N} "
read delay

echo -e "${C}[+] Number of times to change IP (0 = infinite):${N} "
read count

if [[ "$count" == "0" ]]; then
  echo -e "${R}[!] Infinite mode started. Press Ctrl+C to stop.${N}"
  while true; do
    sleep "$delay"
    change_ip
  done
else
  for ((i=1; i<=count; i++)); do
    sleep "$delay"
    change_ip
  done
fi
