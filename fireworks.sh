#!/bin/bash

# ASCII Fireworks Display
clear

# Colors
red='\033[31m'
green='\033[32m'
yellow='\033[33m'
blue='\033[34m'
magenta='\033[35m'
cyan='\033[36m'
white='\033[37m'
reset='\033[0m'

colors=($red $green $yellow $blue $magenta $cyan $white)

# Firework patterns
firework1() {
    local x=$1
    local y=$2
    local color=${colors[$RANDOM % ${#colors[@]}]}
    
    echo -e "\033[${y};${x}H${color}*${reset}"
    sleep 0.1
    
    echo -e "\033[$((y-1));$((x))H${color}|${reset}"
    echo -e "\033[$((y+1));$((x))H${color}|${reset}"
    echo -e "\033[$((y));$((x-1))H${color}-${reset}"
    echo -e "\033[$((y));$((x+1))H${color}-${reset}"
    sleep 0.1
    
    echo -e "\033[$((y-1));$((x-1))H${color}\\${reset}"
    echo -e "\033[$((y-1));$((x+1))H${color}/${reset}"
    echo -e "\033[$((y+1));$((x-1))H${color}/${reset}"
    echo -e "\033[$((y+1));$((x+1))H${color}\\${reset}"
    sleep 0.2
    
    # Sparkles
    echo -e "\033[$((y-2));$((x))H${color}.${reset}"
    echo -e "\033[$((y+2));$((x))H${color}.${reset}"
    echo -e "\033[$((y));$((x-2))H${color}.${reset}"
    echo -e "\033[$((y));$((x+2))H${color}.${reset}"
}

firework2() {
    local x=$1
    local y=$2
    local color=${colors[$RANDOM % ${#colors[@]}]}
    
    # Big burst
    for i in {1..3}; do
        echo -e "\033[$((y-i));$((x))H${color}*${reset}"
        echo -e "\033[$((y+i));$((x))H${color}*${reset}"
        echo -e "\033[$((y));$((x-i))H${color}*${reset}"
        echo -e "\033[$((y));$((x+i))H${color}*${reset}"
        echo -e "\033[$((y-i));$((x-i))H${color}*${reset}"
        echo -e "\033[$((y-i));$((x+i))H${color}*${reset}"
        echo -e "\033[$((y+i));$((x-i))H${color}*${reset}"
        echo -e "\033[$((y+i));$((x+i))H${color}*${reset}"
        sleep 0.05
    done
}

# ASCII art title
show_title() {
    echo -e "${cyan}"
    echo "    _____ _                             _         "
    echo "   |  ___(_)_ __ _____      _____  _ __| | _____  "
    echo "   | |_  | | '__/ _ \ \ /\ / / _ \| '__| |/ / __| "
    echo "   |  _| | | | |  __/\ V  V / (_) | |  |   <\__ \ "
    echo "   |_|   |_|_|  \___| \_/\_/ \___/|_|  |_|\_\___/ "
    echo -e "${reset}"
    echo ""
    echo -e "${yellow}        Press Ctrl+C to exit the show!${reset}"
    sleep 2
}

# Launch a rocket
launch_rocket() {
    local x=$1
    local start_y=24
    local end_y=$2
    
    for ((y=$start_y; y>=$end_y; y--)); do
        echo -e "\033[${y};${x}H${red}^${reset}"
        sleep 0.03
        echo -e "\033[${y};${x}H "
    done
}

# Main show
show_title
clear

echo -e "\033[25;1H${green}~~~~~~~~~~~~~~~~~ Happy Celebration! ~~~~~~~~~~~~~~~~~${reset}"

# Hide cursor
printf '\033[?25l'

# Restore cursor on exit
trap 'printf "\033[?25h"; clear; echo "Thanks for watching the fireworks show! 🎆"; exit' INT

# Fireworks loop
while true; do
    # Random position
    x=$((RANDOM % 40 + 20))
    y=$((RANDOM % 10 + 5))
    
    # Launch and explode
    launch_rocket $x $y &
    sleep 0.5
    
    # Random firework type
    if [ $((RANDOM % 2)) -eq 0 ]; then
        firework1 $x $y &
    else
        firework2 $x $y &
    fi
    
    # Random delay
    sleep $(echo "scale=2; $RANDOM/32768 * 2" | bc 2>/dev/null || echo "1")
    
    # Clear old fireworks occasionally
    if [ $((RANDOM % 10)) -eq 0 ]; then
        clear
        echo -e "\033[25;1H${green}~~~~~~~~~~~~~~~~~ Happy Celebration! ~~~~~~~~~~~~~~~~~${reset}"
    fi
done