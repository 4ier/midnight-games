#!/bin/bash

# Matrix-style digital rain animation
clear

# Get terminal dimensions
cols=$(tput cols)
rows=$(tput lines)

# Arrays to track each column
declare -a columns
declare -a speeds
declare -a chars

# Initialize columns
for ((i=0; i<$cols; i++)); do
    columns[$i]=$((RANDOM % rows))
    speeds[$i]=$((RANDOM % 3 + 1))
    chars[$i]=$((RANDOM % 2))
done

# Colors
green='\033[0;32m'
bright_green='\033[1;32m'
reset='\033[0m'

echo -e "${green}Starting Matrix Rain... Press Ctrl+C to exit${reset}"
sleep 2
clear

# Hide cursor
tput civis

# Trap to restore cursor on exit
trap 'tput cnorm; clear; echo "Thanks for watching the Matrix!"; exit' INT

while true; do
    for ((i=0; i<$cols; i++)); do
        if [ $((RANDOM % 10)) -lt ${speeds[$i]} ]; then
            # Move to column position
            row=${columns[$i]}
            
            if [ $row -lt $rows ]; then
                # Print character
                tput cup $row $i
                
                if [ ${chars[$i]} -eq 0 ]; then
                    echo -e "${bright_green}$((RANDOM % 2))${reset}"
                else
                    # Random ASCII character
                    char=$(printf "\x$(printf %x $((RANDOM % 26 + 65)))")
                    echo -e "${green}${char}${reset}"
                fi
                
                # Fade effect - print dimmer character above
                if [ $row -gt 0 ]; then
                    tput cup $((row - 1)) $i
                    echo -e "\033[2;32m$((RANDOM % 2))\033[0m"
                fi
                
                columns[$i]=$((row + 1))
            else
                # Reset column
                columns[$i]=$((RANDOM % 5 - 5))
                speeds[$i]=$((RANDOM % 3 + 1))
                chars[$i]=$((RANDOM % 2))
            fi
        fi
    done
    
    sleep 0.05
done