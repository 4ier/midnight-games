#!/bin/bash

# 3D ASCII World Explorer with Real-time Procedural Generation
# Simplified version for better terminal compatibility

# Initialize
clear

# Trap cleanup on exit
cleanup() {
    echo -e "\033[?25h"  # Show cursor
    clear
    echo "Thanks for exploring!"
    exit 0
}
trap cleanup INT TERM EXIT

# Hide cursor
echo -e "\033[?25l"

# World parameters
WORLD_SEED=$RANDOM
RENDER_WIDTH=60
RENDER_HEIGHT=20
PLAYER_X=1000
PLAYER_Y=1000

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
                color="36"  # cyan
            elif [ $height -lt 4 ]; then
                terrain="."
                color="32"  # green
            elif [ $height -lt 6 ]; then
                terrain=","
                color="92"  # bright green
            else
                terrain="^"
                color="90"  # gray
            fi
            ;;
        1) # Forest
            if [ $height -lt 3 ]; then
                terrain="."
                color="32"  # green
            elif [ $height -lt 7 ]; then
                terrain="T"
                color="92"  # bright green
            else
                terrain="A"
                color="32"  # green
            fi
            ;;
        2) # Desert
            if [ $height -lt 5 ]; then
                terrain="."
                color="33"  # yellow
            else
                terrain="^"
                color="33"  # yellow
            fi
            ;;
        3) # Mountains
            if [ $height -lt 3 ]; then
                terrain="."
                color="90"  # gray
            elif [ $height -lt 6 ]; then
                terrain="^"
                color="37"  # white
            else
                terrain="A"
                color="97"  # bright white
            fi
            ;;
        4) # Water
            if [ $height -lt 4 ]; then
                terrain="~"
                color="94"  # bright blue
            elif [ $height -lt 6 ]; then
                terrain="~"
                color="34"  # blue
            else
                terrain="."
                color="32"  # green
            fi
            ;;
    esac
    
    echo -ne "\033[${color}m${terrain}\033[0m"
}

# Render the world with perspective
render_world() {
    # Move cursor to home position
    echo -ne "\033[H"
    
    # Title
    echo -e "\033[97m=== 3D ASCII WORLD EXPLORER ===\033[0m"
    echo ""
    
    # Render from far to near (top to bottom) for depth
    for ((screen_y = 0; screen_y < RENDER_HEIGHT; screen_y++)); do
        for ((screen_x = 0; screen_x < RENDER_WIDTH; screen_x++)); do
            
            # Calculate world position with perspective
            local distance=$((RENDER_HEIGHT - screen_y))
            local perspective_scale=$((distance / 3 + 1))
            
            # Map screen coordinates to world coordinates
            local world_x=$((PLAYER_X + (screen_x - RENDER_WIDTH/2) * perspective_scale / 2))
            local world_y=$((PLAYER_Y - distance + 5))
            
            # Add perspective distortion at edges
            if [ $screen_y -lt 5 ]; then
                world_x=$((world_x + (screen_x - RENDER_WIDTH/2) / 4))
            fi
            
            # Generate and render terrain
            if [ $world_x -eq $PLAYER_X ] && [ $world_y -eq $PLAYER_Y ]; then
                # Player position
                echo -ne "\033[31m@\033[0m"
            else
                generate_terrain $world_x $world_y
            fi
        done
        echo
    done
    
    # HUD
    echo -e "\033[97m---------------------------------\033[0m"
    echo "Position: X:${PLAYER_X} Y:${PLAYER_Y} | Seed: ${WORLD_SEED}"
    echo -e "Controls: \033[92mW\033[0m=Up \033[92mS\033[0m=Down \033[92mA\033[0m=Left \033[92mD\033[0m=Right \033[31mQ\033[0m=Quit"
}

# Start screen
clear
echo -e "\033[92m"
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
echo -e "\033[0m"

# Wait for keypress to start
read -n 1 -s

# Clear for game
clear

# Main game loop
while true; do
    render_world
    
    # Read input with timeout
    IFS= read -r -t 0.1 -n 1 -s key
    
    case "$key" in
        w|W) PLAYER_Y=$((PLAYER_Y - 1)) ;;
        s|S) PLAYER_Y=$((PLAYER_Y + 1)) ;;
        a|A) PLAYER_X=$((PLAYER_X - 1)) ;;
        d|D) PLAYER_X=$((PLAYER_X + 1)) ;;
        q|Q) break ;;
    esac
done

cleanup