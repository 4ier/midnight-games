#!/bin/bash

# ASCII World Explorer v2 - Enhanced compatibility version
# Optimized for Termux and various terminal environments

# Terminal setup and detection
get_terminal_size() {
    # Try multiple methods to get terminal size
    if command -v tput >/dev/null 2>&1; then
        COLS=$(tput cols)
        LINES=$(tput lines)
    elif [[ -n "$COLUMNS" && -n "$LINES" ]]; then
        COLS=$COLUMNS
        LINES=$LINES
    else
        # Fallback to stty
        read LINES COLS < <(stty size 2>/dev/null || echo "24 80")
    fi
    
    # Ensure minimum size
    COLS=${COLS:-80}
    LINES=${LINES:-24}
    
    # Cap maximum size for performance
    [[ $COLS -gt 200 ]] && COLS=200
    [[ $LINES -gt 60 ]] && LINES=60
}

# Color support detection
init_colors() {
    # Check if terminal supports colors
    if [[ -t 1 ]] && [[ $(tput colors 2>/dev/null || echo 0) -ge 8 ]]; then
        COLOR_SUPPORT=1
        # Define colors
        BLACK='\033[30m'
        RED='\033[31m'
        GREEN='\033[32m'
        YELLOW='\033[33m'
        BLUE='\033[34m'
        MAGENTA='\033[35m'
        CYAN='\033[36m'
        WHITE='\033[37m'
        BRIGHT_GREEN='\033[92m'
        BRIGHT_BLUE='\033[94m'
        BRIGHT_YELLOW='\033[93m'
        BRIGHT_CYAN='\033[96m'
        RESET='\033[0m'
        BOLD='\033[1m'
        DIM='\033[2m'
    else
        COLOR_SUPPORT=0
        # No colors
        BLACK=''
        RED=''
        GREEN=''
        YELLOW=''
        BLUE=''
        MAGENTA=''
        CYAN=''
        WHITE=''
        BRIGHT_GREEN=''
        BRIGHT_BLUE=''
        BRIGHT_YELLOW=''
        BRIGHT_CYAN=''
        RESET=''
        BOLD=''
        DIM=''
    fi
}

# Initialize terminal
init_terminal() {
    get_terminal_size
    init_colors
    
    # Clear screen
    clear
    
    # Hide cursor if possible
    if command -v tput >/dev/null 2>&1; then
        tput civis 2>/dev/null || true
    else
        echo -e "\033[?25l"
    fi
    
    # Set up signal handlers
    trap cleanup EXIT INT TERM
}

# Cleanup function
cleanup() {
    # Show cursor
    if command -v tput >/dev/null 2>&1; then
        tput cnorm 2>/dev/null || true
    else
        echo -e "\033[?25h"
    fi
    
    # Reset colors
    echo -e "\033[0m"
    
    # Clear screen
    clear
    
    echo "Thanks for exploring!"
    exit 0
}

# Player position
player_x=50
player_y=50
view_angle=0

# World generation using deterministic hash
get_terrain() {
    local x=$1
    local y=$2
    
    # Simple hash function for terrain generation
    local hash=$(( (x * 73856093 ^ y * 19349663) % 100 ))
    
    # Biome determination
    local biome_hash=$(( (x / 10 * 123 + y / 10 * 456) % 5 ))
    
    case $biome_hash in
        0) # Forest
            if [[ $hash -lt 70 ]]; then
                echo "tree"
            elif [[ $hash -lt 85 ]]; then
                echo "bush"
            else
                echo "grass"
            fi
            ;;
        1) # Desert
            if [[ $hash -lt 5 ]]; then
                echo "cactus"
            elif [[ $hash -lt 15 ]]; then
                echo "rock"
            else
                echo "sand"
            fi
            ;;
        2) # Mountains
            if [[ $hash -lt 40 ]]; then
                echo "mountain"
            elif [[ $hash -lt 60 ]]; then
                echo "rock"
            else
                echo "grass"
            fi
            ;;
        3) # Lake
            if [[ $hash -lt 80 ]]; then
                echo "water"
            else
                echo "grass"
            fi
            ;;
        4) # Plains
            if [[ $hash -lt 10 ]]; then
                echo "flower"
            elif [[ $hash -lt 20 ]]; then
                echo "bush"
            else
                echo "grass"
            fi
            ;;
    esac
}

# Render terrain with ASCII and colors
render_terrain() {
    local terrain=$1
    local distance=$2
    
    # Apply distance-based dimming
    local dim=""
    if [[ $distance -gt 15 ]]; then
        dim=$DIM
    fi
    
    case $terrain in
        tree)
            echo -e "${dim}${GREEN}♣${RESET}"
            ;;
        bush)
            echo -e "${dim}${GREEN}*${RESET}"
            ;;
        grass)
            echo -e "${dim}${GREEN}.${RESET}"
            ;;
        cactus)
            echo -e "${dim}${BRIGHT_GREEN}†${RESET}"
            ;;
        rock)
            echo -e "${dim}${WHITE}○${RESET}"
            ;;
        sand)
            echo -e "${dim}${YELLOW}·${RESET}"
            ;;
        mountain)
            echo -e "${dim}${WHITE}▲${RESET}"
            ;;
        water)
            echo -e "${dim}${BRIGHT_BLUE}≈${RESET}"
            ;;
        flower)
            echo -e "${dim}${BRIGHT_YELLOW}✿${RESET}"
            ;;
        *)
            echo " "
            ;;
    esac
}

# Draw the world view
draw_world() {
    local view_distance=20
    local view_width=$((COLS - 2))
    local view_height=$((LINES - 4))
    
    # Clear screen buffer
    local output=""
    
    # Draw top border
    output+="\033[1;1H"
    output+="${CYAN}╔"
    for ((i=0; i<view_width; i++)); do
        output+="═"
    done
    output+="╗${RESET}\n"
    
    # Draw world view
    for ((row=0; row<view_height; row++)); do
        output+="${CYAN}║${RESET}"
        
        for ((col=0; col<view_width; col++)); do
            # Calculate world position based on view
            local rel_x=$((col - view_width / 2))
            local rel_y=$((view_distance - row))
            
            # Apply simple perspective
            local world_x=$((player_x + rel_x * (row + 5) / 10))
            local world_y=$((player_y + rel_y))
            
            # Get and render terrain
            local terrain=$(get_terrain $world_x $world_y)
            local rendered=$(render_terrain "$terrain" $rel_y)
            
            # Place player in center
            if [[ $row -eq $((view_height * 2 / 3)) && $col -eq $((view_width / 2)) ]]; then
                output+="${BOLD}${BRIGHT_YELLOW}@${RESET}"
            else
                output+="$rendered"
            fi
        done
        
        output+="${CYAN}║${RESET}\n"
    done
    
    # Draw bottom border
    output+="${CYAN}╚"
    for ((i=0; i<view_width; i++)); do
        output+="═"
    done
    output+="╝${RESET}\n"
    
    # Draw status line
    output+="${BOLD}Position: ($player_x, $player_y) | Controls: WASD/Arrows to move, Q to quit${RESET}"
    
    # Output everything at once
    echo -en "$output"
}

# Non-blocking input reading
read_input() {
    local key
    
    # Set terminal to raw mode temporarily
    if read -rsn1 -t 0.1 key 2>/dev/null; then
        case "$key" in
            w|W) player_y=$((player_y - 1)) ;;
            s|S) player_y=$((player_y + 1)) ;;
            a|A) player_x=$((player_x - 1)) ;;
            d|D) player_x=$((player_x + 1)) ;;
            q|Q) cleanup ;;
            $'\033')  # Handle arrow keys
                read -rsn2 -t 0.1 key 2>/dev/null
                case "$key" in
                    '[A') player_y=$((player_y - 1)) ;;  # Up
                    '[B') player_y=$((player_y + 1)) ;;  # Down
                    '[D') player_x=$((player_x - 1)) ;;  # Left
                    '[C') player_x=$((player_x + 1)) ;;  # Right
                esac
                ;;
        esac
    fi
}

# Main game loop
main() {
    init_terminal
    
    echo -e "${BOLD}${BRIGHT_CYAN}Welcome to ASCII World Explorer v2!${RESET}"
    echo -e "${GREEN}Terminal: ${COLS}x${LINES} | Color support: $([[ $COLOR_SUPPORT -eq 1 ]] && echo 'Yes' || echo 'No')${RESET}"
    echo -e "${YELLOW}Press any key to start...${RESET}"
    read -rsn1
    
    while true; do
        # Check if terminal was resized
        local old_cols=$COLS
        local old_lines=$LINES
        get_terminal_size
        
        # Redraw if terminal size changed
        if [[ $old_cols -ne $COLS || $old_lines -ne $LINES ]]; then
            clear
        fi
        
        # Draw world
        draw_world
        
        # Handle input
        read_input
        
        # Small delay for smooth rendering
        sleep 0.05
    done
}

# Start the game
main