#!/bin/bash

# Dancing ASCII Robot Animation
clear

# Robot frames
robot1='
     ___
    [o_o]
    <| |>
     / \ 
'

robot2='
     ___
    [^_^]
    \| |/
     | |
'

robot3='
     ___
    [o_o]
    /| |\
     \ /
'

robot4='
     ___
    [-_-]
    <| |>
     | |
'

# Colors
colors=('\033[31m' '\033[32m' '\033[33m' '\033[34m' '\033[35m' '\033[36m')
reset='\033[0m'

echo "🤖 DANCING ROBOT SHOW! 🤖"
echo "Press Ctrl+C to stop"
sleep 2
clear

i=0
while true; do
    clear
    color=${colors[$((i % 6))]}
    
    echo -e "${color}"
    echo "    ♪ ♫ ♪ ♫ ♪ ♫ ♪"
    
    case $((i % 4)) in
        0) echo "$robot1" ;;
        1) echo "$robot2" ;;
        2) echo "$robot3" ;;
        3) echo "$robot4" ;;
    esac
    
    echo "    ♪ ♫ ♪ ♫ ♪ ♫ ♪"
    echo -e "${reset}"
    
    sleep 0.3
    ((i++))
done