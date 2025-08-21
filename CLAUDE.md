# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a collection of ASCII-based terminal games and animations written in Bash and Python. Each script is a standalone, interactive terminal application that creates visual animations or simple games using ASCII characters and ANSI escape codes.

## Running the Games

Each script is executable and can be run directly:

```bash
# Bash scripts
./ascii_world.sh     # 3D world explorer with procedural generation
./dancing_robot.sh   # Animated dancing robot
./fireworks.sh       # Fireworks display animation
./matrix_rain.sh     # Matrix-style digital rain effect

# Python script
python3 bouncing_ball.py  # Bouncing ball with trail effect
```

## Code Architecture

### Common Patterns

1. **Terminal Control**: All scripts use ANSI escape sequences for:
   - Cursor positioning: `\033[y;xH` or `tput cup`
   - Colors: `\033[3Xm` for foreground, `\033[4Xm` for background
   - Clearing screen: `clear` command
   - Hiding/showing cursor: `tput civis`/`tput cnorm`

2. **Cleanup Handling**: Scripts implement proper cleanup on exit using:
   - `trap` command in Bash scripts
   - `try/except KeyboardInterrupt` in Python

3. **Animation Loops**: Main game loops typically:
   - Clear or update screen
   - Render current frame
   - Handle user input (if interactive)
   - Sleep for frame timing
   - Update state for next frame

4. **Terminal Size Detection**:
   - Bash: `tput cols` and `tput lines`
   - Python: `stty size` command parsing

## Key Implementation Details

- **ascii_world.sh**: Uses deterministic hash-based terrain generation with biomes, implements pseudo-3D perspective rendering
- **bouncing_ball.py**: Maintains position history for trail effect, uses emoji characters
- **dancing_robot.sh**: Cycles through 4 pre-defined ASCII art frames with color changes
- **fireworks.sh**: Implements particle effects with launch animation and multiple burst patterns
- **matrix_rain.sh**: Manages individual column states with varying speeds and fade effects