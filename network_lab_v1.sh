#!/bin/bash
# ==============================================================
#  Amir Eltantawy – Network Lab V1 Practical Ultimate
#  Full Layer 1 → 4 Network Lab + Multi-host + ASCII Map + Reports
# ==============================================================
LOGFILE="Amir_log.txt"
HTMLREPORT="Amir_report.html"
CSVREPORT="Amir_report.csv"
> $LOGFILE
> $HTMLREPORT
> $CSVREPORT

RED="\033[0;31m"
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
BLUE="\033[0;34m"
NC="\033[0m"

pause(){
    read -p "Press Enter to continue..."
}

log(){
    echo "$1" | tee -a $LOGFILE
    echo "$1" >> $CSVREPORT
    echo "<p>$1</p>" >> $HTMLREPORT
}

# -------------------------------
# 1️⃣ Network Info
# -------------------------------
network_info(){
    log "=== Network Info ==="
    ifconfig 2>/dev/null | tee -a $LOGFILE
    ip a 2>/dev/null | tee -a $LOGFILE
    ip route 2>/dev/null | tee -a $LOGFILE
    pause
}

# -------------------------------
# 2️⃣ Ping & Traceroute
# -------------------------------
ping_traceroute(){
    read -p "IP/Domain: " target
    log "Ping $target"
    ping -c 4 $target | tee -a $LOGFILE
    log "Traceroute $target"
    traceroute $target | tee -a $LOGFILE
    pause
}

# -------------------------------
# 3️⃣ DNS Analysis
# -------------------------------
dns_analysis(){
    read -p "Domain: " domain
    for server in "" "8.8.8.8" "1.1.1.1"; do
        if [ "$server" = "" ]; then
            log "Default DNS Lookup: $domain"
            nslookup $domain | tee -a $LOGFILE
        else
            log "DNS Lookup $domain via $server"
            nslookup $domain $server | tee -a $LOGFILE
        fi
    done
    pause
}

# -------------------------------
# 4️⃣ HTTP / HTTPS Analysis
# -------------------------------
http_analysis(){
    read -p "Domain: " web
    log "HTTP Headers $web"
    curl -I http://$web 2>/dev/null | tee -a $LOGFILE
    log "HTTPS Headers $web"
    curl -I https://$web 2>/dev/null | tee -a $LOGFILE
    pause
}

# -------------------------------
# 5️⃣ Port Scan
# -------------------------------
port_scan(){
    read -p "IP/Domain: " scan
    log "TCP Scan $scan"
    nmap -sT $scan | tee -a $LOGFILE
    log "UDP Scan $scan"
    nmap -sU $scan | tee -a $LOGFILE
    pause
}

# -------------------------------
# 6️⃣ Subnet Calculator
# -------------------------------
subnet_calc(){
    read -p "IP: " ip
    read -p "CIDR: " cidr
    network=$(echo $ip | cut -d. -f1-3).0
    broadcast=$(echo $ip | cut -d. -f1-3).255
    hosts=$((2**(32-$cidr)-2))
    log "Network: $network"
    log "Broadcast: $broadcast"
    log "Hosts: $hosts"
    pause
}

# -------------------------------
# 7️⃣ Packet Capture + TCP Stream
# -------------------------------
packet_sniff(){
    log "Capturing 5 packets"
    tcpdump -c 5 2>/dev/null | tee -a $LOGFILE
    pause
}

# -------------------------------
# 8️⃣ Routing Analysis
# -------------------------------
routing_analysis(){
    log "Routing Table"
    ip route | tee -a $LOGFILE
    pause
}

# -------------------------------
# 9️⃣ Firewall / NAT Detection
# -------------------------------
firewall_nat(){
    read -p "External IP: " extip
    ping -c 2 $extip >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        log "Ping successful"
    else
        log "Ping failed – possible Firewall/NAT"
    fi
    pause
}

# -------------------------------
# 🔟 Multi-host LAN Scan
# -------------------------------
multi_host_scan(){
    read -p "Enter LAN range (e.g., 192.168.1.0/24): " lan
    log "Scanning LAN $lan"
    nmap -sn $lan | tee -a $LOGFILE
    pause
}

# -------------------------------
# ASCII Network Map
# -------------------------------
ascii_map(){
    echo -e "${BLUE}=== Network Map (ASCII) ===${NC}"
    ip -br a | tee -a $LOGFILE
    echo -e "${BLUE}Use ping/traceroute to map devices${NC}"
    pause
}

# -------------------------------
# Service Test (SSH/FTP/HTTP)
# -------------------------------
service_test(){
    read -p "Target IP/Domain: " target
    read -p "Port: " port
    nc -vz $target $port 2>&1 | tee -a $LOGFILE
    pause
}

# -------------------------------
# Main Menu
# -------------------------------
while true; do
    clear
    echo -e "${BLUE}=== Amir Eltantawy Network Lab V1 Practical Ultimate ===${NC}"
    echo "1) Network Info"
    echo "2) Ping & Traceroute"
    echo "3) DNS Analysis"
    echo "4) HTTP / HTTPS Analysis"
    echo "5) Port Scan"
    echo "6) Subnet Calculator"
    echo "7) Packet Capture + TCP Stream"
    echo "8) Routing Analysis"
    echo "9) Firewall / NAT Detection"
    echo "10) Multi-host LAN Scan"
    echo "11) ASCII Network Map"
    echo "12) Service Test (SSH/FTP/HTTP)"
    echo "13) Exit"
    read -p "Option: " choice
    case $choice in
        1) network_info ;;
        2) ping_traceroute ;;
        3) dns_analysis ;;
        4) http_analysis ;;
        5) port_scan ;;
        6) subnet_calc ;;
        7) packet_sniff ;;
        8) routing_analysis ;;
        9) firewall_nat ;;
        10) multi_host_scan ;;
        11) ascii_map ;;
        12) service_test ;;
        13) break ;;
        *) echo "Invalid Option"; pause ;;
    esac
done

echo "All results saved in $LOGFILE, $HTMLREPORT, $CSVREPORT"
