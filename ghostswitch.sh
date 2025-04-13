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

        GhostSwitch v1.0.1 - Auto Tor IP Changer
        Author: HErl
        Repo: https://github.com/petherl/ghostswitch.git
${N}"
}

check_tor() {
  if ! command -v tor >/dev/null 2>&1; then
    echo -e "${R}[-] Tor is not installed. Please install Tor manually using your package manager.${N}"
    exit 1
  fi
}

get_ip() {
  curl --socks5-hostname 127.0.0.1:9050 -s http://checkip.amazonaws.com
}

change_ip() {
  echo -e "${C}[#] Reloading Tor service...${N}"
  sudo service tor reload
  sleep 2
  new_ip=$(get_ip)
  echo -e "${G}[+] New IP: $new_ip${N}"
}

banner
check_tor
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
