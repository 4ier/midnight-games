#!/bin/bash

# 3D ASCII World Explorer with Real-time Procedural Generation
# Fixed version with better terminal compatibility

# Initialize
clear
stty -echo  # Hide keyboard input
tput civis  # Hide cursor

# Trap cleanup on exit
cleanup() {
    stty echo
    tput cnorm
    tput clear
    echo "Thanks for exploring!"
    exit 0
}
trap cleanup INT TERM EXIT

# World parameters
WORLD_SEED=$RANDOM
VIEW_DISTANCE=15
RENDER_WIDTH=60
RENDER_HEIGHT=20  # Reduced height for better compatibility
PLAYER_X=1000
PLAYER_Y=1000
PLAYER_Z=5

# Colors - using more compatible format
GREEN=$'\033[32m'
BRIGHT_GREEN=$'\033[92m'
CYAN=$'\033[36m'
BRIGHT_BLUE=$'\033[94m'
BLUE=$'\033[34m'
YELLOW=$'\033[33m'
GRAY=$'\033[90m'
WHITE=$'\033[37m'
BRIGHT_WHITE=$'\033[97m'
RED=$'\033[31m'
RESET=$'\033[0m'

# Terrain generation using pseudo-random noise
generate_terrain() {
    local x=$1
    local y=$2
    
    # Simple hash function for deterministic terrain
    local hash=$(( (x * 73856093) ^ (y * 19349663) ^ WORLD_SEED ))
    hash=$(( (hash >> 16) ^ hash ))
    hash=$(( hash & 0xFFFF ))
    
    # Generate height (0-9)
    local height=$(( hash % 10 ))
    
    # Biome based on position
    local biome_hash=$(( ((x/20) * 12345) ^ ((y/20) * 67890) ^ WORLD_SEED ))
    local biome=$(( (biome_hash & 0xFF) % 5 ))
    
    # Terrain type based on height and biome
    local terrain=""
    local color=""
    
    case $biome in
        0) # Plains
            if [ $height -lt 2 ]; then
                terrain="~"
                color="$CYAN"
            elif [ $height -lt 4 ]; then
                terrain="."
                color="$GREEN"
            elif [ $height -lt 6 ]; then
                terrain=","
                color="$BRIGHT_GREEN"
            else
                terrain="^"
                color="$GRAY"
            fi
            ;;
        1) # Forest
            if [ $height -lt 3 ]; then
                terrain="."
                color="$GREEN"
            elif [ $height -lt 7 ]; then
                terrain="T"
                color="$BRIGHT_GREEN"
            else
                terrain="A"
                color="$GREEN"
            fi
            ;;
        2) # Desert
            if [ $height -lt 5 ]; then
                terrain="."
                color="$YELLOW"
            else
                terrain="^"
                color="$YELLOW"
            fi
            ;;
        3) # Mountains
            if [ $height -lt 3 ]; then
                terrain="."
                color="$GRAY"
            elif [ $height -lt 6 ]; then
                terrain="^"
                color="$WHITE"
            else
                terrain="A"
                color="$BRIGHT_WHITE"
            fi
            ;;
        4) # Water
            if [ $height -lt 4 ]; then
                terrain="~"
                color="$BRIGHT_BLUE"
            elif [ $height -lt 6 ]; then
                terrain="~"
                color="$BLUE"
            else
                terrain="."
                color="$GREEN"
            fi
            ;;
    esac
    
    printf "%s%s%s" "${color}" "${terrain}" "${RESET}"
}

# Render the world with perspective
render_world() {
    # Use tput to position cursor at home position instead of clear
    tput home
    
    # Title
    printf "%s=== 3D ASCII WORLD EXPLORER ===%s\n\n" "${BRIGHT_WHITE}" "${RESET}"
    
    # Build entire frame in a variable first
    local frame=""
    
    # Render from far to near (top to bottom) for depth
    for ((screen_y = 0; screen_y < RENDER_HEIGHT; screen_y++)); do
        local line=""
        for ((screen_x = 0; screen_x < RENDER_WIDTH; screen_x++)); do
            
            # Calculate world position with perspective
            # Distance from player affects FOV
            local distance=$((RENDER_HEIGHT - screen_y))
            local perspective_scale=$((distance / 3 + 1))
            
            # Map screen coordinates to world coordinates
            local world_x=$((PLAYER_X + (screen_x - RENDER_WIDTH/2) * perspective_scale / 2))
            local world_y=$((PLAYER_Y - distance + 5))
            
            # Add some perspective distortion at edges
            if [ $screen_y -lt 5 ]; then
                # Far distance - wider view
                world_x=$((world_x + (screen_x - RENDER_WIDTH/2) / 4))
            fi
            
            # Generate and render terrain
            if [ $world_x -eq $PLAYER_X ] && [ $world_y -eq $PLAYER_Y ]; then
                # Player position
                line="${line}${RED}@${RESET}"
            else
                line="${line}$(generate_terrain $world_x $world_y)"
            fi
        done
        frame="${frame}${line}\n"
    done
    
    # Print the entire frame at once
    printf "%b" "${frame}"
    
    # HUD
    printf "%s---------------------------------%s\n" "${BRIGHT_WHITE}" "${RESET}"
    printf "Position: X:%d Y:%d | Seed: %d\n" "${PLAYER_X}" "${PLAYER_Y}" "${WORLD_SEED}"
    printf "Controls: %sW%s=Up %sS%s=Down %sA%s=Left %sD%s=Right %sQ%s=Quit\n" \
        "${BRIGHT_GREEN}" "${RESET}" \
        "${BRIGHT_GREEN}" "${RESET}" \
        "${BRIGHT_GREEN}" "${RESET}" \
        "${BRIGHT_GREEN}" "${RESET}" \
        "${RED}" "${RESET}"
}

# Main game loop
main_loop() {
    # Clear screen once at start
    tput clear
    
    while true; do
        render_world
        
        # Read input (with timeout for smooth rendering)
        if read -t 0.1 -n 1 -s key 2>/dev/null; then
            case "$key" in
                w|W) PLAYER_Y=$((PLAYER_Y - 1)) ;;
                s|S) PLAYER_Y=$((PLAYER_Y + 1)) ;;
                a|A) PLAYER_X=$((PLAYER_X - 1)) ;;
                d|D) PLAYER_X=$((PLAYER_X + 1)) ;;
                q|Q) break ;;
            esac
        fi
    done
}

# Start the game
printf "%s" "${BRIGHT_GREEN}"
echo "╔════════════════════════════════════╗"
echo "║  3D ASCII WORLD EXPLORER           ║"
echo "║                                    ║"
echo "║  Explore an infinite world with    ║"
echo "║  real-time terrain generation!     ║"
echo "║                                    ║"
echo "║  Use WASD to move around           ║"
echo "║  Press Q to quit                   ║"
echo "║                                    ║"
echo "║  Press any key to begin...         ║"
echo "╚════════════════════════════════════╝"
printf "%s" "${RESET}"

read -n 1 -s

main_loop

cleanup