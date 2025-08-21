#!/usr/bin/env python3
import time
import random
import os
import sys

def clear_screen():
    os.system('clear' if os.name == 'posix' else 'cls')

def get_terminal_size():
    try:
        rows, cols = os.popen('stty size', 'r').read().split()
        return int(rows), int(cols)
    except:
        return 24, 80  # Default size

def bouncing_ball():
    height, width = get_terminal_size()
    height -= 3  # Leave some margin
    width -= 10
    
    # Ball properties
    ball = "⚪"
    trail = ["🔵", "🟢", "🟡", "🟠", "🔴", "🟣"]
    x, y = width // 2, height // 2
    vx, vy = random.choice([-1, 1]), random.choice([-1, 1])
    
    positions = []
    max_trail = 5
    
    try:
        while True:
            clear_screen()
            
            # Draw trail
            for i, (tx, ty) in enumerate(positions[-max_trail:]):
                sys.stdout.write(f"\033[{ty};{tx}H{trail[i % len(trail)]}")
            
            # Draw ball
            sys.stdout.write(f"\033[{y};{x}H{ball}")
            
            # Add position to trail
            positions.append((x, y))
            if len(positions) > max_trail:
                positions.pop(0)
            
            # Update position
            x += vx
            y += vy
            
            # Bounce off walls
            if x <= 1 or x >= width:
                vx = -vx
                x = max(1, min(width, x))
            if y <= 1 or y >= height:
                vy = -vy
                y = max(1, min(height, y))
            
            # Random direction change occasionally
            if random.random() < 0.05:
                if random.random() < 0.5:
                    vx = -vx
                else:
                    vy = -vy
            
            sys.stdout.write(f"\033[{height+2};1H Press Ctrl+C to exit")
            sys.stdout.flush()
            time.sleep(0.05)
            
    except KeyboardInterrupt:
        clear_screen()
        print("\n🎉 Thanks for playing! 🎉")

if __name__ == "__main__":
    print("🏐 Starting Bouncing Ball Animation! 🏐")
    time.sleep(1)
    bouncing_ball()