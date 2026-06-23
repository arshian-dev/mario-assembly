# Super Mario Bros - Assembly Game

This is a fully functional Super Mario Bros platformer game written in x86 Assembly language using the Irvine32 library. The game features 4 complete worlds, power-ups, enemies, boss battles, and a comprehensive scoring system with file handling for persistent data.

## Installation & Setup

### Prerequisites
To build this project, you need the Microsoft Macro Assembler (MASM) toolchain. You can get this by installing either:
- **Visual Studio** (with the "Desktop development with C++" workload)
- **MASM32 SDK**

You will also need the **Irvine32 library** installed (typically at `C:\Irvine`).

### Required Files
- `Mario.asm` (main game file)
- `Irvine32.inc`
- `Irvine32.lib`
- `kernel32.lib`
- `winmm.lib` (for sound)

### Sound Files (place in same directory)
- `level1.wav` (Grassland theme)
- `level2.wav` (Underground theme)
- `level3.wav` (Sky theme)
- `level4.wav` (Castle theme)
- `coin.wav` (coin collection sound)
- `jump.wav` (jump sound effect)
- `death.wav` (game over sound)

### Compilation & Execution

We have removed Visual Studio dependencies to keep this repository lightweight and IDE-agnostic. 

You can easily build and run the game using the provided batch scripts:
1. Double-click `build.bat` to compile and link the code.
2. Double-click `run.bat` to launch the game.

Alternatively, assemble and link manually via Developer Command Prompt:
```cmd
ml /c /Zd /coff Mario.asm
Link /SUBSYSTEM:CONSOLE Mario.obj Irvine32.lib kernel32.lib winmm.lib User32.lib
```

## Game Controls

### Menu Controls
- **S** - Start Game
- **I** - Instructions
- **H** - High Scores
- **X** - Exit Game

### Gameplay Controls
- **W** - Jump (variable height based on hold duration)
- **A** - Move Left
- **D** - Move Right
- **P** - Pause Game
- **ESC** - Return to Menu (from instructions)

### Pause Menu
- **R** - Resume Game
- **M** - Return to Main Menu
- **X** - Exit Game

## Game Features

### Core Gameplay
- **Worlds**: 4 unique worlds (Grassland, Underground, Sky, Castle)
- **Entities**: Player, Goombas (@), Flying Enemies (Ω), Boss (B)
- **Hazards**: Pits, Lava (+++)
- **Power-ups**: Mushroom (M), Fire Flower (F)
- **Scoring System**: Points for coins, enemies, power-ups, and hidden bonuses
- **File System**: Saves player data, scores, and high scores across sessions

### Customization & Polish
- Level-specific color themes
- Smooth physics with gravity and jump mechanics
- Boss battles and victory sequence
- Full background music and sound effects (MCI and PlaySoundA)
- Secret area bonuses
- Dynamic timer and difficulty settings

## Technical Details

- **Architecture**: x86 Assembly Language (32-bit)
- **Rendering**: ASCII/Extended ASCII characters directly in Windows Console
- **Libraries**: Irvine32, Windows API (GetAsyncKeyState, mciSendStringA, etc.)

## Credits
Original Super Mario Bros by Nintendo (inspiration).
Developed for Computer Organization and Assembly Language (COAL).
