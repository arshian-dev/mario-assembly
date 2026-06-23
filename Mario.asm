INCLUDE Irvine32.inc
EXTERN GetAsyncKeyState@4 : PROC
EXTERN SetConsoleCursorInfo@8 : PROC
GetStdHandle PROTO stdcall :DWORD
STD_OUTPUT_HANDLE EQU -11


; *** SOUND SYSTEM SETUP ***
INCLUDELIB winmm.lib
mciSendStringA PROTO :DWORD, :DWORD, :DWORD, :DWORD
PlaySoundA PROTO :DWORD, :DWORD, :DWORD

; PlaySound flags
SND_FILENAME EQU 00020000h      ; Play from filename
SND_ASYNC    EQU 00000001h      ; Play asynchronously (non-blocking)
SND_LOOP     EQU 00000008h      ; Loop the sound forever
SND_NOSTOP   EQU 00000010h      ; Don't stop currently playing sound
SND_SYNC     EQU 00000000h      ; Play synchronously (blocking)
SND_PURGE    EQU 00000040h      ; Stop all sounds



.data
  ; ---------------------------
  ; File Handling & Customization
  ; ---------------------------
  filename        BYTE "playerdata.txt", 0
  ; High Scores System
  highScoresFile  BYTE "highscores.txt", 0
  hsDebugMsg      BYTE "Saving high scores...", 0
  highScoreNames  BYTE 5 DUP(50 DUP(0))  ; 5 names, 50 chars each
  highScoreValues DWORD 5 DUP(0)          ; 5 scores
  highScoreCount  BYTE 0
  hsPrompt        BYTE "=== HIGH SCORES ===", 0
  hsEntry         BYTE ". ", 0
  hsPoints        BYTE " - ", 0
  hsPts           BYTE " pts", 0
  hsNoScores      BYTE "No high scores yet!", 0
  hsCongrats      BYTE "NEW HIGH SCORE!", 0
  hsPosition      BYTE 0
  fileHandle      HANDLE ?
  buffer          BYTE 500 DUP(?)
  playerName      BYTE 50 DUP(0)
  rollNumber      BYTE 20 DUP(0)
  promptName      BYTE "Enter Player Name: ", 0
  promptRoll      BYTE "Enter Last Digit of Roll No: ", 0
  customMsg BYTE "=== CUSTOMIZATION APPLIED ===", 00
  saveMsg         BYTE "Data Saved to playerdata.txt", 0
; ---------------------------
; Console / Cursor
; ---------------------------
hConsole        HANDLE ?
cursorInfo      CONSOLE_CURSOR_INFO <>
SCREEN_WIDTH EQU 120
SCREEN_HEIGHT EQU 26

debugLabel BYTE "DEBUG - X: ", 0
debugLabelY BYTE " Y: ", 0

marioColor BYTE 12  ; Default: lightRed

scoreLabel BYTE "Score: ", 0
livesLabel BYTE "Lives: ", 0

box BYTE "========================================================================================================================"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                      |"
    BYTE "|                                                                                                                     *|"
    BYTE "|======================================================================================================================|"
    BYTE "========================================================================================================================"

; Level storage
level1_1 BYTE "========================================================================================================================"
         BYTE "|                                                                                                                      |"
         BYTE "|                                                                                                                      |"
         BYTE "|                                                                                                                      |"
         BYTE "|   '''''               $$$                                                                        $$$$$$       ]      |"
         BYTE "|  '''''''             $$$$$                                                                       ======       ]      |"
         BYTE "|  '''''''                                                                                 M                    ]      |"
         BYTE "|   '''''      ========================             ======================                ===                   ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                                                                                         ''''  ]      |"
         BYTE "|                    $$$                               $$$                        ===           '''''   ''''''  ]      |"
         BYTE "|                   $$$$$                             $$$$$                                    '''''''  ''''''  ]      |"
         BYTE "|                                                                                               ''''''''''''''  ]      |"
         BYTE "|============                           ============================                               ''''''''     ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                    ====         $$$                                                                           ]      |"
         BYTE "|                               $$$$$                                                                           ]      |"
         BYTE "|                               =====                                  ===    $$$                               ]      |"
         BYTE "|        =============                                                        $$$                               ]      |"
         BYTE "|                                      $$$     =======     $$$                ===                               ]      |"
         BYTE "|                                     $$$$$               $$$$$                                                 ]      |"
         BYTE "|                        ==                                         ===                               ==        ]      |"
         BYTE "|                        ==                                         ===                               ==        ][]    |"
         BYTE "|                        ==   M                                                                                       *|"
         BYTE "|=====================================   ==================   =========================================================|"
         BYTE "======================================   ==================   =========================================================="

level1_2 BYTE "========================================================================================================================"
         BYTE "|                                                                                                                      |"
         BYTE "|                                                                                                                      |"
         BYTE "|                                                                                                                      |"
         BYTE "|   $$$                                                                           $$$                           ]      |"
         BYTE "|  =====        $$$                                                              =====                          ]      |"
         BYTE "|              $$$$$                                                                                            ]      |"
         BYTE "|                                                              $$$                                              ]      |"
         BYTE "|        =================              =========             =====              =========                      ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                                                           $                       $$$         ]      |"
         BYTE "|                                 $$$                                      $$$                     =====        ]      |"
         BYTE "|                            $$$  ===  $$$                                                                      ]      |"
         BYTE "|                  =========  =========  =========                ======================                        ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|      M       $$$                                   $$$                                   $$$                  ]      |"
         BYTE "|   =========  ===                        =========  ===                        =========  ===                  ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                          ===                                 ===                                              ]      |"
         BYTE "|                      ===     ===                         ===     ===                     ===                  ]      |"
         BYTE "|                  ===             ===                 ===             ===             ===     ===              ]      |"
         BYTE "|              ===                     ===         ===                     ===     ===             ===          ][]    |"
         BYTE "|          ===                             ===  ===                           ===                  F  ===             *|"
         BYTE "|=====================+++++++++++=========================++++++++++++++===============++++++++++======================|"
         BYTE "========================================================================================================================"


level1_3 BYTE "========================================================================================================================"
         BYTE "|                                                                                                                      |"
         BYTE "|         $$$                                                                                           F              |"
         BYTE "|                                                   '''''                '''''                         $$$             |"
         BYTE "|        =====                                     ''''''''            '''''''                    '''''===''''''       |"
         BYTE "|  '''==========='''                                '''''''''            ''''                    '''==========='''     |"
         BYTE "|     ==============                                ''''''''''''                                    ===========        |"
         BYTE "|         |||           ===                        '''''''''               $$$          =====           |||            |"
         BYTE "|         |||                        $$$                                                                |||            |"
         BYTE "|         |||                                                              ===                          |||            |"
         BYTE "|         |||                    =============                       '''==========='''                  |||            |"
         BYTE "|         |||                    =============                          ===========             ===     |||      ]     |"
         BYTE "|         |||                         |||                                   |||                         |||      ]     |"
         BYTE "|         |||                         |||                                   |||                         |||      ]     |"
         BYTE "|    M    |||    $$$                  |||      ====             ===         |||        $$$              |||      ]     |"
         BYTE "|   ===   |||   =====                 |||                                   |||       =====             |||      ]     |"
         BYTE "|         |||                =====    |||                                   |||                         |||      ]     |"
         BYTE "|         |||                         |||                                   |||                         |||      ]     |"
         BYTE "|         |||                         |||            ====                   |||                         |||      ]     |"
         BYTE "|         |||                         |||                                   |||                         |||      ]     |"
         BYTE "|    ===========                 ===========                           ===========                 ===========   ]     |"
         BYTE "|    ===========                 ===========                           ===========                 ===========   ]     |"
         BYTE "|                                                                                                                ][]   |"
         BYTE "|                            ''''''''                                        ''''''                                   *|"
         BYTE "|====================     ''''''''''''''          =============          ''''''''''''''                 ===============|"
         BYTE "========================''''''''''''''''''============================='''''''''''''''''''====          ================"

level1_4 BYTE "========================================================================================================================"
         BYTE "|||-----                                                 +=+                                                           |"
         BYTE "|||-----                                             ++++===++++                                            ========   |"
         BYTE "|||-----                                             +=========+                                                       |"
         BYTE "|||-FM--                                            +++       +++                                    ===               |"
         BYTE "|========                                           +++       +++                                               =====  |"
         BYTE "|                                                   +++       +++                                               ]      |"
         BYTE "|           ===                                     +++       +++                              ===              ]      |"
         BYTE "|                                                   +++       +++                                               ]      |"
         BYTE "|                     ===                           +++       +++                        ===                    ]      |"
         BYTE "|                                                   +++       +++                                               ]      |"
         BYTE "|                           ===                     +++       +++                  ===                          ]      |"
         BYTE "|                                                   +++       +++                                               ]      |"
         BYTE "|                                 ===                                        ===                                ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                       ===                            ===                                      ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                             ===                ===                                            ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                                   ===    ===                                                  ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                                                                                               ]      |"
         BYTE "|                                                                                                               ][]    |"
         BYTE "|                                                                                                                     *|"
         BYTE "|===================+++++++++============+++++=========================================================================|"
         BYTE "================================++++==================++++=============================================================="

; Level intro text
levelIntro1_1 BYTE "WORLD 1-1: GRASSLAND ADVENTURE", 0
levelIntro1_2 BYTE "WORLD 1-2: UNDERGROUND CHALLENGE", 0
levelIntro1_3 BYTE "WORLD 1-3: SKY HIGH PLATFORMS", 0
levelIntro1_4 BYTE "WORLD 1-4: CASTLE FORTRESS", 0


secretBonusCollected BYTE 0
secretBonusMsg BYTE "SECRET BONUS! +100", 0

; Current level tracking
currentLevel DWORD OFFSET level1_1
levelNumber  BYTE 1

; ---------------------------
; Game variables
; ---------------------------
JUMP_SIZE EQU 6
levelDrawn    BYTE 0
score         BYTE 0
lives         BYTE 3

xPos          BYTE 20
yPos          BYTE 20
spawnX        BYTE 20
spawnY        BYTE 20


pauseMsg1 db "Press any key to continue.."

; Pause menu variables
isPaused BYTE 0  ; 0 = not paused, 1 = paused

; Pause menu text
pauseTitle BYTE "=== GAME PAUSED ===", 0
pauseOption1 BYTE "Press R to Resume", 0
pauseOption2 BYTE "Press M to Return to Main Menu", 0
pauseOption3 BYTE "Press X to Exit Game", 0

; Enemy system
MAX_ENEMIES EQU 10
enemyCount BYTE 0

; Enemy structure with patrol boundaries
enemyX BYTE MAX_ENEMIES DUP(0)
enemyY BYTE MAX_ENEMIES DUP(0)
enemyDir BYTE MAX_ENEMIES DUP(0)      ; 0 = moving left, 1 = moving right
enemyActive BYTE MAX_ENEMIES DUP(0)   ; 0 = inactive, 1 = active
enemyType BYTE MAX_ENEMIES DUP(0)     ; 0 = walking, 1 = flying

; NEW: Patrol range boundaries
enemyMinX BYTE MAX_ENEMIES DUP(0)     ; Left boundary
enemyMaxX BYTE MAX_ENEMIES DUP(0)     ; Right boundary

enemyMoveCounter DWORD 0
ENEMY_MOVE_RATE EQU 3                 ; Move enemy every 3 cycles

invincibleTimer BYTE 0                ; Invincibility frames after hit
INVINCIBLE_TIME EQU 20                ; Duration of invincibility


flagY BYTE 23      ; starting row of the flag brackets []
flagRaised BYTE 0  ; 0 = not finished, 1 = fully raised

ascendCounter BYTE 0
groundY       BYTE 24

; ---------------------------
; Menu ASCII Art & Text
; ---------------------------
menuArt1 BYTE "+-----------------------------------COAL PROJECT 2025-------------------------------------+",0
menuArt2 BYTE "| ____  _   _ ____  _____ ____    __  __    _    ____  ___ ___    ____  ____   ___  ____  |",0
menuArt3 BYTE "|/ ___|| | | |  _ \| ____|  _ \  |  \/  |  / \  |  _ \|_ _/ _ \  | __ )|  _ \ / _ \/ ___| |",0
menuArt4 BYTE "|\___ \| | | | |_) |  _| | |_) | | |\/| | / _ \ | |_) || | | | | |  _ \| |_) | | | \___ \ |",0
menuArt5 BYTE "| ___) | |_| |  __/| |___|  _ <  | |  | |/ ___ \|  _ < | | |_| | | |_) |  _ <| |_| |___) ||",0
menuArt6 BYTE "||____/ \___/|_|   |_____|_| \_\ |_|  |_/_/   \_|_| \_|___\___/  |____/|_| \_\\___/|____/ |",0
menuArt7 BYTE "+-----------------------------------COAL PROJECT------------------------------------------+",0

menuStr2 BYTE "Press S to Start Game",0
menuStr3 BYTE "Press I for Instructions",0
menuStr4 BYTE "Press H for High Scores",0  ; Changed
menuStr5 BYTE "Press X to Exit",0          ; Add this

instr1 BYTE "USE W TO JUMP, A/D TO MOVE LEFT/RIGHT",0
instr2 BYTE "COLLECT THE $ COINS TO INCREASE YOUR SCORE!",0
instr3 BYTE "PRESS ESC KEY TO RETURN TO MENU...",0
gameOverMsg BYTE "GAME OVER! RETURNING TO MAIN MENU...",0
winMsg BYTE "CONGRATULATIONS! YOU COMPLETED ALL LEVELS!",0


;MUSIC
level1Music BYTE "level1.wav", 0
level2Music BYTE "level2.wav", 0
level3Music BYTE "level3.wav", 0
level4Music BYTE "level4.wav", 0

coinSound   BYTE "play coin.wav", 0
jumpSound   BYTE "play jump.wav", 0
deathSound  BYTE "death.wav", 0

currentMusicLevel BYTE 0

; TIMER SYSTEM
timeLeft DWORD 99        ; default time per level (300 ticks = ~10 seconds)
timerCounter DWORD 0      ; used for pacing the countdown speed
TIME_TICK_RATE EQU 30      ; decrease timer every 8 game loop cycles

timerLabel BYTE "Time: ",0


; Mushroom powerup system
hasMushroom BYTE 0             ; 0 = small Mario, 1 = big Mario
hasFireFlower BYTE 0           ; 0 = no fire, 1 = fire Mario
mushroomLabel BYTE "POWER: ", 0
mushroomStatus BYTE "BIG!", 0
fireStatus BYTE "FIRE!", 0
normalStatus BYTE "Small", 0

; Boss system
bossX BYTE 0
bossY BYTE 0
bossActive BYTE 0
bossHealth BYTE 3              ; Bowser takes 3 stomps to defeat
bossDir BYTE 0                 ; 0 = left, 1 = right
bossMoveCounter DWORD 0
BOSS_MOVE_RATE EQU 5          ; Slower than regular enemies
bossMinX BYTE 70               ; Patrol boundaries
bossMaxX BYTE 100

; Princess
princessX BYTE 0
princessY BYTE 0
princessFound BYTE 0

; Messages
bossDefeatedMsg BYTE "BOWSER DEFEATED! RESCUE THE PRINCESS!", 0
princessRescuedMsg BYTE "PRINCESS RESCUED! YOU WIN!", 0
bossHitMsg BYTE "HIT! ", 0
bossHealthLabel BYTE "BOWSER HP: ", 0



.code

; ============================================================
; Entry point
; ============================================================
main PROC
    call InitConsole
    call InputPlayerInfo
    call ApplyCustomization
    call LoadGameData
    call LoadHighScores    ; Only call once
    call ShowMenu          ; This will loop internally, never returns
    ; Should never reach here
    
main ENDP

; ============================================================
; Initialize console (hide cursor + clear)
; ============================================================
InitConsole PROC
    push STD_OUTPUT_HANDLE
    call GetStdHandle
    mov hConsole, eax

    mov cursorInfo.bVisible, 0
    mov cursorInfo.dwSize, 1
    lea eax, cursorInfo
    push eax
    push hConsole
    call SetConsoleCursorInfo@8

    call Clrscr
    ret
InitConsole ENDP


; ============================================================
; FIXED ShowMenu - Add menuStr5 display
; ============================================================
ShowMenu PROC
menuPrint:
    call Clrscr

    ; ASCII Art (light red)
    mov eax, lightRed + (black * 16)
    call SetTextColor

    mov dl,9
    mov dh,1
    call Gotoxy
    mov edx, OFFSET menuArt1
    call WriteString

    mov dl,9
    mov dh,2
    call Gotoxy
    mov edx, OFFSET menuArt2
    call WriteString

    mov dl,9
    mov dh,3
    call Gotoxy
    mov edx, OFFSET menuArt3
    call WriteString

    mov dl,9
    mov dh,4
    call Gotoxy
    mov edx, OFFSET menuArt4
    call WriteString

    mov dl,9
    mov dh,5
    call Gotoxy
    mov edx, OFFSET menuArt5
    call WriteString

    mov dl,9
    mov dh,6
    call Gotoxy
    mov edx, OFFSET menuArt6
    call WriteString

    mov dl,9
    mov dh,7
    call Gotoxy
    mov edx, OFFSET menuArt7
    call WriteString

    ; Menu Options (yellow)
    mov eax, yellow + (black * 16)
    call SetTextColor

    mov dl,30
    mov dh,10
    call Gotoxy
    mov edx, OFFSET menuStr2
    call WriteString

    mov dl,30
    mov dh,11
    call Gotoxy
    mov edx, OFFSET menuStr3
    call WriteString

    mov dl,30
    mov dh,12
    call Gotoxy
    mov edx, OFFSET menuStr4
    call WriteString

    mov dl,30
    mov dh,13
    call Gotoxy
    mov edx, OFFSET menuStr5
    call WriteString

inputMenuLoop:
    call MenuInput
    jmp inputMenuLoop
ShowMenu ENDP

; ============================================================
; FIXED MenuInput - Handles all menu navigation properly
; ============================================================
MenuInput PROC
    ; S = Start
    push 53h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipStart
    call StartGame
skipStart:

    ; I = Instructions
    push 49h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipInstr
    call ShowInstructions
skipInstr:

    ; H = High Scores
    push 48h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipHS
    
    call DisplayHighScores
    
skipHS:
    ; X = Exit
    push 58h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipExit
    jmp exitGame
skipExit:
    ret
MenuInput ENDP

; ============================================================
; Show Instructions
; ============================================================
ShowInstructions PROC
    call Clrscr

    ; Set color for instructions
    mov eax, lightCyan + (black * 16)
    call SetTextColor

    mov dl, 5
    mov dh, 5
    call Gotoxy
    mov edx, OFFSET instr1
    call WriteString

    mov dl, 5
    mov dh, 7
    call Gotoxy
    mov edx, OFFSET instr2
    call WriteString

    mov dl, 5
    mov dh, 9
    call Gotoxy
    mov edx, OFFSET instr3
    call WriteString

    ; Clear keyboard buffer first
    mov eax, 300
    call Delay

waitInstrKey:
    ; ESC key
    push 1Bh
    call GetAsyncKeyState@4
    test ax, 8000h
    jnz returnToMenu

    ; Small delay
    mov eax, 50
    call Delay

    jmp waitInstrKey

returnToMenu:
    ; Delay to clear key state
    mov eax, 300
    call Delay
    
    ; Return to main menu
    call ShowMenu
    ret
ShowInstructions ENDP

; ============================================================
; Show Level Intro Screen - FIXED
; Input: AL = level number (1-4)
; ============================================================
ShowLevelIntro PROC
    push eax
    push edx
    
    call Clrscr
    
    ; Set color
    mov eax, lightCyan + (black * 16)
    call SetTextColor
    
    ; Position cursor
    mov dl, 45
    mov dh, 12
    call Gotoxy
    
    ; Get level number from stack (without popping twice)
    mov eax, [esp + 4]  ; Get the saved eax value
    
    cmp al, 1
    je showIntro1
    cmp al, 2
    je showIntro2
    cmp al, 3
    je showIntro3
    cmp al, 4
    je showIntro4
    jmp endIntro

showIntro1:
    mov edx, OFFSET levelIntro1_1
    jmp displayIntro
showIntro2:
    mov edx, OFFSET levelIntro1_2
    jmp displayIntro
showIntro3:
    mov edx, OFFSET levelIntro1_3
    jmp displayIntro
showIntro4:
    mov edx, OFFSET levelIntro1_4

displayIntro:
    call WriteString
    
    
waitKey:
    mov eax, 2000
    Call Delay
    jz waitKey

endIntro:
    pop edx
    pop eax
    ret
ShowLevelIntro ENDP

; ============================================================
; Start Game
; ============================================================
StartGame PROC
    call Clrscr

    ; reset state
    mov levelDrawn, 0
    mov score, 0

    mov ascendCounter, 0
    mov levelNumber, 1
    mov hasMushroom, 0
    mov hasFireFlower, 0
    Call InitEnemies

    ; Show level intro
    mov al, levelNumber
    call ShowLevelIntro

    ; ADD THIS: Start level 1 music
    mov al, 1
    call PlayLevelMusic

    ; Load level1_1 into box
    mov esi, OFFSET level1_1
    call LoadLevel

    ; Draw screen
    call DrawScreenBox
    call DisplayScore
    call DisplayLives
    mov levelDrawn, 1

    mov xPos, 20
    mov yPos, 20
    mov spawnX, 20
    mov spawnY, 20
    call DrawPlayer

    call GameLoop
    ret
StartGame ENDP

; ============================================================
; Display Score on top row
; ============================================================
DisplayScore PROC
    push eax
    push edx
    
    mov dl, 100
    mov dh, 0
    call Gotoxy
    
    mov eax, yellow
    call SetTextColor
    
    mov edx, OFFSET scoreLabel
    call WriteString
    
    movzx eax, score
    call WriteDec
    
    pop edx
    pop eax
    ret
DisplayScore ENDP

; ============================================================
; Display Power Status
; ============================================================
DisplayMushroomStatus PROC
    push eax
    push edx
    
    mov dl, 15
    mov dh, 0
    call Gotoxy
    
    ; Check for fire flower first (highest priority)
    cmp hasFireFlower, 1
    je showFire
    
    ; Check if has mushroom
    cmp hasMushroom, 1
    je showBig
    
    ; Show "Small"
    mov eax, white + (black * 16)
    call SetTextColor
    mov edx, OFFSET mushroomLabel
    call WriteString
    mov edx, OFFSET normalStatus
    call WriteString
    jmp doneDisplay
    
showBig:
    ; Show "BIG!"
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov edx, OFFSET mushroomLabel
    call WriteString
    mov edx, OFFSET mushroomStatus
    call WriteString
    jmp doneDisplay
    
showFire:
    ; Show "FIRE!"
    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov edx, OFFSET mushroomLabel
    call WriteString
    mov edx, OFFSET fireStatus
    call WriteString
    
doneDisplay:
    pop edx
    pop eax
    ret
DisplayMushroomStatus ENDP

; ============================================================
; Display Lives on top row
; ============================================================
DisplayLives PROC
    push eax
    push edx
    
    mov dl, 5
    mov dh, 0
    call Gotoxy
    
    mov eax, lightRed
    call SetTextColor
    
    mov edx, OFFSET livesLabel
    call WriteString
    
    movzx eax, lives
    call WriteDec
    
    pop edx
    pop eax
    ret
DisplayLives ENDP

; ============================================================
; Main Game Loop
; ============================================================
GameLoop PROC
gameLoopStart:
    cmp isPaused, 1
    jne notPaused
    
    call HandlePauseInput
    mov eax, 50
    call Delay
    jmp gameLoopStart
    
notPaused:
    call HandleInput
    call ApplyPhysics
    call UpdateEnemies
    call UpdateBoss
    call CheckEnemyCollision
    call CheckBossCollision
    call UpdateInvincibility
    call CheckCoin
    call CheckMushroom
    call CheckFireFlower 
    call CheckSecretBonus          ; ADD THIS LINE
    call CheckPrincessRescue
    call CheckDeath
    call CheckLevelScroll
    call CheckLavaCollision
    call UpdateTimer
    call DisplayTimer
    call DisplayBossHealth
    call CheckWinCondition
    call DrawAll
    mov eax,30
    call Delay
    mov al, xPos
    cmp al, 110
    jle noFlag
    call RaiseFlag
    noFlag:
    jmp gameLoopStart
GameLoop ENDP
;============
; FLAG
;============

RaiseFlag PROC
    ; If already raised, exit
    cmp flagRaised, 1
    je endRaise

    ; Stop at y = 4
    cmp flagY, 4
    jle doneRaising

    ; -------- ERASE OLD POSITION --------
    mov dl, 113
    mov dh, flagY
    call Gotoxy
    mov al, ' '         ; erase '['
    call WriteChar
    mov al, ' '         ; erase ']'
    call WriteChar

    ; -------- MOVE UPWARD --------
    dec flagY

    ; -------- DRAW NEW FLAG "[]" --------
    mov dl, 113
    mov dh, flagY
    call Gotoxy

    mov al, '['
    call WriteChar
    mov al, ']'
    call WriteChar

    jmp endRaise

; Finished rising
doneRaising:
    mov flagRaised, 1

endRaise:
    ret
RaiseFlag ENDP


DisplayTimer PROC
    push eax
    push edx
    
    mov dl, 50       ; X position on HUD
    mov dh, 0        ; Y = top row
    call Gotoxy

    mov eax, yellow
    call SetTextColor

    mov edx, OFFSET timerLabel
    call WriteString

    mov eax, timeLeft
    call WriteDec

    pop edx
    pop eax
    ret
DisplayTimer ENDP

UpdateTimer PROC
    ; Increase pacing counter
    inc timerCounter

    ; Only decrement every TIME_TICK_RATE cycles
    mov eax, timerCounter
    cmp eax, TIME_TICK_RATE
    jl doneTiming

    ; Reset pacing counter
    mov timerCounter, 0

    ; Decrement time if still above zero
    cmp timeLeft, 0
    jle timeUp
    dec timeLeft

    jmp doneTiming

timeUp:
    ; TIME HAS RUN OUT kill player
    mov lives, 0
    call CheckDeath

doneTiming:
    ret
UpdateTimer ENDP


; ============================================================
; Check fire flower pickup
; ============================================================
CheckFireFlower PROC
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    cmp al, 'F'
    jne noFireFlower
    
    ; Must have mushroom first (be big Mario)
    cmp hasMushroom, 0
    je cantCollect
    
    ; Collected fire flower!
    mov hasFireFlower, 1
    
    ; Play coin sound
    call PlayCoinSound
    
    ; Remove fire flower from level
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    mov BYTE PTR box[eax], ' '
    
    ; Add bonus score
    add score, 20
    call DisplayScore
    
    ; Display power status
    call DisplayMushroomStatus
    jmp noFireFlower
    
cantCollect:
    ; Can't collect fire flower without mushroom
    ; Do nothing - flower stays there
    
noFireFlower:
    ret
CheckFireFlower ENDP

; ============================================================
; Check mushroom pickup
; ============================================================
CheckMushroom PROC
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    cmp al, 'M'
    jne noMushroom
    
    ; Collected mushroom!
    mov hasMushroom, 1
    
    ; Play coin sound (or create mushroom sound)
    call PlayCoinSound
    
    ; Remove mushroom from level
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    mov BYTE PTR box[eax], ' '
    
    ; Add bonus score
    add score, 10
    call DisplayScore
    
    ; Display power status
    call DisplayMushroomStatus
    
noMushroom:
    ret
CheckMushroom ENDP

; ============================================================
; CheckLavaCollision - Check if player is touching lava
; Add this procedure after CheckCoin
; ============================================================
CheckLavaCollision PROC
    ; Check current position for lava
    movzx eax, yPos
    inc eax
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    cmp al, '+'
    jne noLava
    
    
    dec lives
    
    mov al, lives
    cmp al, 0
    je lavaGameOver
    
    ; Respawn if still has lives
    call RespawnPlayer
    jmp noLava

lavaGameOver:
    mov eax, lightRed
    call SetTextColor
    call Clrscr
    mov dl, 38
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET gameOverMsg
    call PlayDeathSound
    call WriteString
    
    mov eax, 3000
    call Delay
    
    call StopMusic
      call CheckHighScore
    call ShowMenu

noLava:
    ret
CheckLavaCollision ENDP

CheckWinCondition PROC
    ; Check if on level 4
    mov al, levelNumber
    cmp al, 4
    jne notWon
    
    ; Check if princess rescued (not just reaching *)
    cmp princessFound, 1
    jne notWon
    
    ; Player won!
    call ShowWinScreen
    
notWon:
    ret
CheckWinCondition ENDP

; ============================================================
; Show Win Screen
; ============================================================
ShowWinScreen PROC
    call Clrscr
    mov dl, 39
    mov dh, 12
    call Gotoxy
    mov eax, lightGreen
    call SetTextColor
    mov edx, OFFSET winMsg
    call WriteString
    
    mov eax, 3000
    call Delay
    
    ; Check for high score before returning
    call CheckHighScore
    
    ; Stop music
    call StopMusic
    
    ; Return to menu
    call ShowMenu
    ret
ShowWinScreen ENDP


; ============================================================
; LoadLevel - Copy a level into box array
; ============================================================
LoadLevel PROC
    push esi
    push edi
    push ecx
    
    mov edi, OFFSET box
    mov ecx, SCREEN_WIDTH * SCREEN_HEIGHT
    
    rep movsb
    
    pop ecx
    pop edi
    pop esi
    ret
LoadLevel ENDP

; ============================================================
; Handle Input (W/A/D/X)
; ============================================================
HandleInput PROC
    ; P = Pause/Unpause
    push 50h
    call GetAsyncKeyState@4
    test ax, 8000h
    jz skipPause
    
    ; Toggle pause
    xor isPaused, 1
    
    ; If pausing, show pause menu
    cmp isPaused, 1
    jne skipPause
    call ShowPauseMenu
    
skipPause:

    ; If paused, don't process other inputs
    cmp isPaused, 1
    je skipAllInput

    ; W = Jump
    push 57h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipJump
    mov al, ascendCounter
    cmp al,0
    jne skipJump

    movzx eax, yPos
    inc eax
    cmp eax, 26
    jge skipJump
    
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    cmp al, '='
    je canJump
    cmp al, '|'
    je canJump
    cmp al, '+'
    je canJump
    jmp skipJump

canJump:
    call PlayJumpSound
    call UpdatePlayer
    mov ascendCounter,JUMP_SIZE
skipJump:

    ; A = Left
    push 41h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipLeft
    mov al,xPos
    cmp al,1
    jle skipLeft
    
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    dec ebx
    add eax, ebx
    mov al, BYTE PTR box[eax]
    cmp al, '='
    je skipLeft
    cmp al, '|'
    je skipLeft
    cmp al, '+'
    je skipLeft
    
    call UpdatePlayer
    dec xPos
skipLeft:

    ; D = Right
    push 44h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipRight
    mov al,xPos
    cmp al,118
    jge skipRight
    
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    inc ebx
    add eax, ebx
    mov al, BYTE PTR box[eax]
    cmp al, '='
    je skipRight
    cmp al, '|'
    je skipRight
    cmp al, '+'
    je skipRight
    
    call UpdatePlayer
    inc xPos
skipRight:

skipAllInput:
    ; X = Exit (works even when paused)
    push 58h
    call GetAsyncKeyState@4
    test ax,8000h
    jz skipExit
    call StopMusic
    jmp exitGame
skipExit:
    ret
HandleInput ENDP

ShowPauseMenu PROC
    push eax
    push edx
    
    ; Draw semi-transparent overlay effect (draw a box in the center)
    mov eax, white + (black * 16)
    call SetTextColor
    
    ; Draw pause menu box
    mov dl, 45
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET pauseTitle
    call WriteString
    
    mov dl, 45
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET pauseOption1
    call WriteString
    
    mov dl, 45
    mov dh, 13
    call Gotoxy
    mov edx, OFFSET pauseOption2
    call WriteString
    
    mov dl, 45
    mov dh, 14
    call Gotoxy
    mov edx, OFFSET pauseOption3
    call WriteString
    
    pop edx
    pop eax
    ret
ShowPauseMenu ENDP

; ============================================================
; HandlePauseInput - Process input while paused
; ============================================================
HandlePauseInput PROC
    ; R = Resume
    push 52h
    call GetAsyncKeyState@4
    test ax, 8000h
    jz skipResume
    
    mov isPaused, 0
    ; Redraw the screen
    call Clrscr
    call DrawScreenBox
    call DrawAll
    
skipResume:

    ; M = Main Menu
    push 4Dh
    call GetAsyncKeyState@4
    test ax, 8000h
    jz skipMenu
    
    mov isPaused, 0
    call StopMusic
      call CheckHighScore
    call ShowMenu
    
skipMenu:

    ; X = Exit
    push 58h
    call GetAsyncKeyState@4
    test ax, 8000h
    jz skipPauseExit
    
    call StopMusic
    jmp exitGame
    
skipPauseExit:
    ret
HandlePauseInput ENDP



; ============================================================
; Check if player reached edge for scrolling
; ============================================================
CheckLevelScroll PROC
    mov al, xPos
    cmp al, 118
    jge scrollRight
    
    cmp al, 1
    jle scrollLeft
    
    ret

scrollRight:
    mov al, levelNumber
    cmp al, 1
    je loadLevel2
    cmp al, 2
    je loadLevel3
    cmp al, 3
    je loadLevel4
    ret

loadLevel2:
    mov levelNumber, 2
    mov al, levelNumber
    call ShowLevelIntro
    mov al, 2              
    call PlayLevelMusic    
    mov esi, OFFSET level1_2
    call LoadLevel
    call clrscr
    call DrawScreenBox
    call InitEnemies
    mov xPos, 2
    mov spawnX, 2
    mov spawnY, 20
    mov flagY, 23
    mov flagRaised, 0
    mov timeLeft, 99
    mov timerCounter, 0


    ret

loadLevel3:
    mov levelNumber, 3
    mov al, levelNumber
    call ShowLevelIntro
    mov al, 3              
    call PlayLevelMusic
    mov esi, OFFSET level1_3
    call LoadLevel
    call clrscr
    call DrawScreenBox
    call InitEnemies
    mov xPos, 2
    mov spawnX, 2
    mov spawnY, 20
    mov flagY, 23
    mov flagRaised, 0
    mov timeLeft, 90
    mov timerCounter, 0
    ret

loadLevel4:
    mov levelNumber, 4
    mov al, levelNumber
    call ShowLevelIntro
    mov al, 4              
    call PlayLevelMusic
    mov esi, OFFSET level1_4
    call LoadLevel
    call clrscr
    call DrawScreenBox
    call InitEnemies
    mov xPos, 2
    mov spawnX, 2
    mov spawnY, 20
    mov flagY, 23
    mov flagRaised, 0
    mov timeLeft, 80
    mov timerCounter, 0
    mov secretBonusCollected, 0    ; ADD THIS LINE - Reset bonus flag
    ret

scrollLeft:
    mov al, levelNumber
    cmp al, 2
    je loadLevel1
    cmp al, 3
    je loadLevel2Back
    cmp al, 4
    je loadLevel3Back
    ret

loadLevel1:
    mov levelNumber, 1
    mov al, levelNumber
    call ShowLevelIntro
    mov al, 1              
    call PlayLevelMusic
    mov esi, OFFSET level1_1
    call LoadLevel
    call clrscr
    call DrawScreenBox
    mov xPos, 117
    mov spawnX, 117
    mov spawnY, 20
    ret

loadLevel2Back:
    mov levelNumber, 2
    mov al, levelNumber
    call ShowLevelIntro
    mov al, 2              
    call PlayLevelMusic
    mov esi, OFFSET level1_2
    call LoadLevel
    call clrscr
    call DrawScreenBox
    mov xPos, 117
    mov spawnX, 117
    mov spawnY, 20
    ret

loadLevel3Back:
    mov levelNumber, 3
    mov al, levelNumber
    call ShowLevelIntro
    mov al, 3              
    call PlayLevelMusic
    mov esi, OFFSET level1_3
    call LoadLevel
    call clrscr
    call DrawScreenBox
    mov xPos, 117
    mov spawnX, 117
    mov spawnY, 20
    ret
CheckLevelScroll ENDP

; ============================================================
; Apply Physics (jump ascend / gravity)
; ============================================================
ApplyPhysics PROC
    mov al, ascendCounter
    cmp al,0
    jne doAscend

    movzx eax, yPos
    inc eax
    cmp eax, 26
    jge doFall
    
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    cmp al, '='
    je afterVert
    cmp al, '|'
    je afterVert
    cmp al, '+'
    je afterVert
    
    jmp doFall

doAscend:
    cmp yPos, 0
    je skipAscend
    
    movzx eax, yPos
    dec eax
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    mov al, BYTE PTR box[eax]
    cmp al, '='
    je skipAscend
    cmp al, '+'
    je skipAscend
    
    call UpdatePlayer
    dec yPos
skipAscend:
    dec ascendCounter
    jmp afterVert

doFall:
    call UpdatePlayer
    inc yPos
afterVert:
    ret
ApplyPhysics ENDP

; ============================================================
; Check if player has fallen into a pit (died)
; ============================================================
CheckDeath PROC
    mov al, yPos
    cmp al, 26
    jge playerDied
    ret

playerDied: 
    dec lives
    
    mov al, lives
    cmp al, 0
    je gameOver
    
    call RespawnPlayer
    ret

gameOver:
    call PlayDeathSound
    mov eax, lightRed
    call SetTextColor
    call Clrscr
    mov dl, 38
    mov dh, 12
    call Gotoxy
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET gameOverMsg
    call WriteString
    
    mov eax, 3000
    call Delay

    call StopMusic
      call CheckHighScore
    call ShowMenu
    ret
CheckDeath ENDP

; ============================================================
; Respawn player at spawn point
; ============================================================
RespawnPlayer PROC
    mov al, spawnX
    mov xPos, al
    mov al, spawnY
    mov yPos, al
    
    mov ascendCounter, 0
    
    call DisplayLives
    call DisplayMushroomStatus    ; ADD THIS LINE to refresh power display
    
    mov eax, 500
    call Delay
    
    ret
RespawnPlayer ENDP

; ============================================================
; Check coin pickup
; ============================================================
CheckCoin PROC
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    cmp al, '$'
    jne noCoin
    
    call PlayCoinSound      ;sound

    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    mov BYTE PTR box[eax], ' '
    inc score
    call DisplayScore
    
noCoin:
    ret
CheckCoin ENDP

; ============================================================
; CheckPrincessRescue - Check if player reached Princess
; ============================================================
CheckPrincessRescue PROC
    push eax
    push edx
    
    ; Only on level 4
    mov al, levelNumber
    cmp al, 4
    jne noPrincess
    
    ; Already rescued?
    cmp princessFound, 1
    je noPrincess
    
    ; Boss must be defeated first
    cmp bossActive, 1
    je noPrincess
    
    ; Check position
    mov al, princessX
    mov dl, xPos
    cmp al, dl
    jne noPrincess
    
    mov al, princessY
    mov dl, yPos
    cmp al, dl
    jne noPrincess
    
    ; Princess rescued!
    mov princessFound, 1
    
    call Clrscr
    mov dl, 38
    mov dh, 12
    call Gotoxy
    mov eax, lightMagenta
    call SetTextColor
    mov edx, OFFSET princessRescuedMsg
    call WriteString
    
    mov eax, 3000
    call Delay
    
    ; This triggers the win condition
    call ShowWinScreen
    
noPrincess:
    pop edx
    pop eax
    ret
CheckPrincessRescue ENDP

; ============================================================
; DrawScreenBox - Rewritten without loops using jumps
; ============================================================
DrawScreenBox PROC
    ; Reset cursor to top-left before drawing
    mov dl, 0
    mov dh, 0
    call Gotoxy
    
    mov esi, OFFSET box
    mov ecx, 26              ; Row counter
    
start_row:
    push ecx
    mov ecx, 120             ; Column counter
    
start_col:
    mov al, BYTE PTR [esi]
    
    ; ----- SPECIAL TILE CHECKS -----
    cmp al, '$'
    je draw_coin

    cmp al, '+'
    je draw_lava

    cmp al, "'"
    je draw_cloud

    cmp al, 'M'
    je draw_mushroom

    cmp al, 'F'              ; ADD THIS - Fire Flower check
    je draw_fireflower

    ; ----- DEFAULT TERRAIN COLOR BY LEVEL -----
    push eax
    movzx ebx, levelNumber
    cmp bl, 1
    je level1_color
    cmp bl, 2
    je level2_color
    cmp bl, 3
    je level3_color
    cmp bl, 4
    je level4_color
    jmp default_color

level1_color:
    mov eax, lightGreen + (blue * 16)
    jmp set_color

level2_color:
    mov eax, lightCyan + (black * 16)
    jmp set_color

level3_color:
    mov eax, lightMagenta + (blue* 16)
    jmp set_color

level4_color:
    mov eax, yellow + (gray * 16)
    jmp set_color

default_color:
    mov eax, lightGreen + (blue * 16)
    jmp set_color

; ----- COIN -----
draw_coin:
    push eax
    mov eax, yellow
    jmp set_color

; ----- LAVA -----
draw_lava:
    push eax
    mov eax, lightRed + (red * 16)
    jmp set_color

; ----- CLOUDS -----
draw_cloud:
    mov al, 176
    push eax
    mov eax, black + (white * 16)
    jmp set_color

; ----- MUSHROOM -----
draw_mushroom:
    push eax
    mov eax, lightRed + (lightGreen * 16)
    jmp set_color

; ----- FIRE FLOWER ----- ADD THIS
draw_fireflower:
    push eax
    mov eax, white + (lightRed * 16)    ; White on red background
    jmp set_color

; ----- APPLY COLOR AND DRAW -----
set_color:
    call SetTextColor
    pop eax
    call WriteChar
    inc esi
    
    ; Continue column
    dec ecx
    cmp ecx, 0
    jne start_col
    
    ; End of row
    pop ecx
    dec ecx
    cmp ecx, 0
    je done_drawing
    
    ; New line
    call Crlf
    jmp start_row

done_drawing:
    ret
DrawScreenBox ENDP

UpdatePlayer PROC
    mov dl, xPos
    mov dh, yPos
    call Gotoxy
    
    push eax
    mov al, levelNumber
    cmp al, 1
    je restore_level1_color
    cmp al, 2
    je restore_level2_color
    cmp al, 3
    je restore_level3_color
    cmp al, 4
    je restore_level4_color
    jmp restore_default_color

restore_level1_color:
    mov eax, lightGreen + (blue*16)
    jmp apply_restore_color
restore_level2_color:
    mov eax, lightCyan + (black*16)
    jmp apply_restore_color
restore_level3_color:
    mov eax, lightMagenta + (blue*16)
    jmp apply_restore_color
restore_level4_color:
    mov eax, yellow + (gray * 16)
    jmp apply_restore_color
restore_default_color:
    mov eax, lightGreen + (blue*16)
    
apply_restore_color:
    call SetTextColor
    pop eax
    
    movzx eax, yPos
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    
    cmp al, '$'
    jne check_lava_restore
    push eax
    mov eax, yellow
    call SetTextColor
    pop eax
    jmp not_special_restore
    
check_lava_restore:
    cmp al, '+'
    jne not_special_restore
    push eax
    mov eax, lightRed + (red*16)
    call SetTextColor
    pop eax
    


not_special_restore:
    call WriteChar
    ret
UpdatePlayer ENDP


; ============================================================
; DrawAll
; ============================================================
DrawAll PROC
    call DisplayScore
    call DisplayLives
    call DisplayMushroomStatus    ; ADD THIS LINE
    call DisplayDebugCoordinates
    call DrawPlayer
    call DrawEnemies
    call DrawBoss
    call DrawPrincess
    ret
DrawAll ENDP

; ============================================================
; Draw / Update Player
; ============================================================
DrawPlayer PROC
    ; Use the custom Mario color
    movzx eax, marioColor
    call SetTextColor
    
    mov dl, xPos
    mov dh, yPos
    call Gotoxy
    mov al, 219
    call WriteChar
    ret
DrawPlayer ENDP

; ============================================================
; Check Platform Collision
; ============================================================
CheckPlatformCollision PROC
    movzx eax, yPos
    inc eax
    cmp eax, 26
    jge no_platform
    
    imul eax, SCREEN_WIDTH
    movzx ebx, xPos
    add eax, ebx
    
    mov al, BYTE PTR box[eax]
    cmp al, '='
    je on_platform
    
no_platform:
    xor eax, eax
    ret
    
on_platform:
    cmp eax, eax
    ret
CheckPlatformCollision ENDP

;===========
;MUSIC
;===========

; ============================================================
; PlayLevelMusic - Play looping background music
; Input: AL = level number (1?4)
; ============================================================
PlayLevelMusic PROC
    push eax
    push edx

    ; Load desired music level from levelNumber variable
    mov al, levelNumber      ; AL = desired level
    mov bl, currentMusicLevel

    ; Already playing this level?
    cmp al, bl
    je done

    ; Stop old music
    push SND_PURGE
    push 0
    push 0
    call PlaySoundA          ; AL DESTROYED HERE (but we no longer rely on AL)

    ; Reload level number because PlaySoundA overwrote AL
    mov al, levelNumber

    ; Update currently playing level
    mov currentMusicLevel, al

    ; Pick filename based on levelNumber (in AL)
    cmp al, 1
    je play1
    cmp al, 2
    je play2
    cmp al, 3
    je play3
    cmp al, 4
    je play4
    jmp done

play1:
    mov edx, OFFSET level1Music
    jmp playIt
play2:
    mov edx, OFFSET level2Music
    jmp playIt
play3:
    mov edx, OFFSET level3Music
    jmp playIt
play4:
    mov edx, OFFSET level4Music

playIt:
    mov eax, SND_FILENAME or SND_ASYNC or SND_LOOP
    push eax
    push 0
    push edx
    call PlaySoundA

done:
    pop edx
    pop eax
    ret
PlayLevelMusic ENDP



; ============================================================
; StopMusic - Stop current music
; ============================================================
StopMusic PROC
    push eax

    push SND_PURGE      ; fdwSound
    push 0              ; hmod
    push 0              ; pszSound (NULL)
    call PlaySoundA

    mov currentMusicLevel, 0

    pop eax
    ret
StopMusic ENDP


; ============================================================
; PlayCoinSound
; ============================================================
PlayCoinSound PROC USES EBX ECX EDX
    ; INVOKE handles the stack for the stdcall mciSendStringA
    INVOKE mciSendStringA, \
           ADDR coinSound, \ 
           0, \ 
           0, \ 
           0

    ; Registers are automatically restored
    ret
PlayCoinSound ENDP


; ============================================================
; PlayJumpSound
; ============================================================
PlayJumpSound PROC USES EBX ECX EDX
    ; INVOKE handles the stack for the stdcall mciSendStringA
    INVOKE mciSendStringA, \
           ADDR jumpSound, \ 
           0, \ 
           0, \ 
           0

    ; Registers are automatically restored
    ret
PlayJumpSound ENDP


PlayDeathSound PROC
    push eax
    push edx

    mov edx, OFFSET deathSound
    mov eax, SND_FILENAME or SND_ASYNC     ; removed NOSTOP
    push eax
    push 0
    push edx
    call PlaySoundA

    pop edx
    pop eax
    ret
PlayDeathSound ENDP

; ============================================================
; UpdateBoss - Move Bowser and handle his behavior
; ============================================================
UpdateBoss PROC
    push eax
    push ebx
    push edx
    
    ; Check if boss is active
    cmp bossActive, 0
    je skipBossUpdate
    
    ; Check if on level 4
    mov al, levelNumber
    cmp al, 4
    jne skipBossUpdate
    
    ; Update move counter
    inc bossMoveCounter
    mov eax, bossMoveCounter
    cmp eax, BOSS_MOVE_RATE
    jl skipBossUpdate
    mov bossMoveCounter, 0
    
    ; Erase old position
    mov dl, bossX
    mov dh, bossY
    call Gotoxy
    mov eax, yellow + (gray * 16)
    call SetTextColor
    mov al, ' '
    call WriteChar
    
    ; Move based on direction
    mov al, bossDir
    cmp al, 0
    je moveBossLeft
    
moveBossRight:
    mov al, bossX
    cmp al, bossMaxX
    jge reverseBossDir
    inc bossX
    jmp skipBossUpdate
    
moveBossLeft:
    mov al, bossX
    cmp al, bossMinX
    jle reverseBossDir
    dec bossX
    jmp skipBossUpdate
    
reverseBossDir:
    xor bossDir, 1
    
skipBossUpdate:
    pop edx
    pop ebx
    pop eax
    ret
UpdateBoss ENDP

; ============================================================
; DrawBoss - Draw Bowser with special appearance
; ============================================================
DrawBoss PROC
    push eax
    push edx
    
    ; Only draw if active and on level 4
    cmp bossActive, 0
    je skipBossDraw
    
    mov al, levelNumber
    cmp al, 4
    jne skipBossDraw
    
    ; Draw Bowser
    mov dl, bossX
    mov dh, bossY
    call Gotoxy
    
    ; Special color for boss
    mov eax, yellow + (gray * 16)
    call SetTextColor
    
    ; Draw as 'B' or special character
    mov al, 'B'    ; or use 233 for Omega, 240 
    call WriteChar
    
skipBossDraw:
    pop edx
    pop eax
    ret
DrawBoss ENDP

; ============================================================
; DrawPrincess - Draw Princess Peach
; ============================================================
DrawPrincess PROC
    push eax
    push edx
    
    ; Only draw if not rescued and on level 4
    cmp princessFound, 0
    jne skipPrincessDraw
    
    mov al, levelNumber
    cmp al, 4
    jne skipPrincessDraw
    
    ; Draw Princess
    mov dl, princessX
    mov dh, princessY
    call Gotoxy
    
    ; Pink/magenta for princess
    mov eax, lightMagenta + (white * 16)
    call SetTextColor
    
    ; Draw as 'P'
    mov al, 'P'
    call WriteChar
    
skipPrincessDraw:
    pop edx
    pop eax
    ret
DrawPrincess ENDP

; ============================================================
; DisplayBossHealth - Show Bowser's remaining HP
; ============================================================
DisplayBossHealth PROC
    push eax
    push edx
    
    ; Only display on level 4 if boss active
    mov al, levelNumber
    cmp al, 4
    jne skipBossHealth
    
    cmp bossActive, 0
    je skipBossHealth
    
    mov dl, 25
    mov dh, 0
    call Gotoxy
    
    mov eax, yellow + (gray * 16)
    call SetTextColor
    
    mov edx, OFFSET bossHealthLabel
    call WriteString
    
    movzx eax, bossHealth
    call WriteDec
    
skipBossHealth:
    pop edx
    pop eax
    ret
DisplayBossHealth ENDP

; ============================================================
; CheckBossCollision - Handle collision with Bowser
; ============================================================
CheckBossCollision PROC
    push eax
    push ebx
    push edx
    
    ; Only check on level 4
    mov al, levelNumber
    cmp al, 4
    jne noBossCollision
    
    ; Check if boss active
    cmp bossActive, 0
    je noBossCollision
    
    ; Check X position
    mov al, bossX
    mov bl, xPos
    cmp al, bl
    jne noBossCollision
    
    ; Check Y position
    mov al, bossY
    mov bl, yPos
    
    ; Check if player is above boss (stomping)
    mov dl, al
    sub dl, bl
    cmp dl, 1
    je tryStompBoss
    
    ; Same Y = side collision = take damage
    cmp al, bl
    jne noBossCollision
    
    ; If invincible, skip damage
    cmp invincibleTimer, 0
    jne noBossCollision
    
    ; Player hit by boss
    call PlayerHitByEnemy
    jmp noBossCollision
    
tryStompBoss:
    ; Check if falling
    cmp ascendCounter, 0
    jne noBossCollision
    
    ; Damage boss
    dec bossHealth
    call DisplayBossHealth
    
    ; Give player bounce
    mov ascendCounter, 4
    
    ; Add score
    add score, 10
    call DisplayScore
    
    ; Check if defeated
    mov al, bossHealth
    cmp al, 0
    jg noBossCollision
    
    ; Boss defeated!
    mov bossActive, 0
    
    ; Erase boss
    mov dl, bossX
    mov dh, bossY
    call Gotoxy
    mov eax, yellow + (gray * 16)
    call SetTextColor
    mov al, ' '
    call WriteChar
    
    ; Show message
    call Clrscr
    mov dl, 35
    mov dh, 12
    call Gotoxy
    mov eax, lightGreen
    call SetTextColor
    mov edx, OFFSET bossDefeatedMsg
    call WriteString
    
    mov eax, 2000
    call Delay
    
    ; Redraw level
    call Clrscr
    call DrawScreenBox
    
noBossCollision:
    pop edx
    pop ebx
    pop eax
    ret
CheckBossCollision ENDP

; ============================================================
; InitEnemies - Call this when loading each level
; ============================================================
InitEnemies PROC
    push eax
    push ecx
    push edi
    
    ; Clear all enemies
    mov ecx, MAX_ENEMIES
    mov edi, OFFSET enemyActive
    xor al, al
    rep stosb
    
    mov enemyCount, 0
    
    ; Load enemies based on level
    mov al, levelNumber
    cmp al, 1
    je initLevel1Enemies
    cmp al, 2
    je initLevel2Enemies
    cmp al, 3
    je initLevel3Enemies
    cmp al, 4
    je initLevel4Enemies
    jmp doneInit

initLevel1Enemies:
    ; Enemy 1: Walking enemy on ground (left side)
    mov al, 50          ; Start X
    mov ah, 23          ; Y position (ground level)
    mov bl, 0           ; Walking type
    mov bh, 41          ; Min X boundary
    mov cl, 58          ; Max X boundary
    call AddEnemyWithRange
    
    
    ; Enemy 2: Walking enemy on platforms (middle section)
    mov al, 55
    mov ah, 12          ; Platform level
    mov bl, 0           ; Walking type
    mov bh, 45
    mov cl, 60
    call AddEnemyWithRange

    ;ENEMY 3 wAlker ON TOP LEFT PLATFORM
    mov al, 25
    mov ah, 6          ; Platform level
    mov bl, 0           ; Walking type
    mov bh, 15
    mov cl, 35
    call AddEnemyWithRange
    
    ; Enemy 4: Flying enemy (right side)
    mov al, 80
    mov ah, 20          ; Mid-height
    mov bl, 1           ; Flying type
    mov bh, 70
    mov cl, 90
    call AddEnemyWithRange
    jmp doneInit

initLevel2Enemies:
    ; Enemy 1: Walking enemy (upper platforms)
    mov al, 20
    mov ah, 7           ; Upper platform level
    mov bl, 0           ; Walking type
    mov bh, 10
    mov cl, 25
    call AddEnemyWithRange
    
    ; Enemy 2: Flying enemy (left-middle area)
    mov al, 45
    mov ah, 10          ; Mid-height
    mov bl, 1           ; Flying type
    mov bh, 35
    mov cl, 65
    call AddEnemyWithRange
    
    ; Enemy 3: Walking enemy (middle-lower platforms)
    mov al, 75
    mov ah, 12          ; upper platform level
    mov bl, 0           ; Walking type
    mov bh, 66
    mov cl, 85
    call AddEnemyWithRange
    
    ; Enemy 4: Flying enemy (right side, descending area)
    mov al, 95
    mov ah, 15          ; Mid-height
    mov bl, 1           ; Flying type
    mov bh, 90
    mov cl, 105
    call AddEnemyWithRange
    jmp doneInit

initLevel3Enemies:
    ; Enemy 1: Walking enemy (left platform structure)
    mov al, 55
    mov ah, 23          ; On lower left platforms
    mov bl, 0           ; Walking type
    mov bh, 51
    mov cl, 61
    call AddEnemyWithRange
    
    ; Enemy 2: Flying enemy (left-middle area with pillars)
    mov al, 25
    mov ah, 8           ; Between pillars
    mov bl, 1           ; Flying type
    mov bh, 20
    mov cl, 32
    call AddEnemyWithRange
    
    ; Enemy 3: Walking enemy (middle platform structure)
    mov al, 77
    mov ah, 9           ; On middle platforms
    mov bl, 0           ; Walking type
    mov bh, 72
    mov cl, 82
    call AddEnemyWithRange
    
    ; Enemy 4: Flying enemy (right side)
    mov al, 90
    mov ah, 12          ; Mid-height right area
    mov bl, 1           ; Flying type
    mov bh, 85
    mov cl, 100
    call AddEnemyWithRange
    jmp doneInit

initLevel4Enemies:
    ; Initialize Bowser boss
    mov bossActive, 1
    mov bossHealth, 3
    mov bossX, 85
    mov bossY, 23
    mov bossDir, 1
    mov bossMoveCounter, 0
    
    ; Initialize Princess
    mov princessX, 110
    mov princessY, 1
    mov princessFound, 0
    
    ; Enemy 1: Walking enemy (left stairs area)
    mov al, 25
    mov ah, 23          ; Ground level
    mov bl, 0           ; Walking type
    mov bh, 15
    mov cl, 40
    call AddEnemyWithRange
    
    ; Enemy 2: Flying enemy (castle entrance area)
    mov al, 50
    mov ah, 14          ; Mid-castle height
    mov bl, 1           ; Flying type
    mov bh, 35
    mov cl, 55
    call AddEnemyWithRange
    
    ; Enemy 3: Walking enemy (near boss area)
    mov al, 70
    mov ah, 23          ; Ground level before boss
    mov bl, 0           ; Walking type
    mov bh, 60
    mov cl, 80
    call AddEnemyWithRange
    
    ; Enemy 4: Flying enemy (upper castle area)
    mov al, 30
    mov ah, 8           ; High in castle
    mov bl, 1           ; Flying type
    mov bh, 25
    mov cl, 35
    call AddEnemyWithRange
    jmp doneInit
    
doneInit:
    pop edi
    pop ecx
    pop eax
    ret
InitEnemies ENDP


; ============================================================
; CheckSecretBonus - Check if player found secret bonus area in level 4
; Add this after CheckCoin procedure
; ============================================================
CheckSecretBonus PROC
    push eax
    push edx
    
    ; Only on level 4
    mov al, levelNumber
    cmp al, 4
    jne noBonus
    
    ; Check if player is in the secret area (top-left corner)
    mov al, yPos
    cmp al, 5
    jge noBonus      ; Y must be less than 5 (rows 0-4)
    
    mov al, xPos
    cmp al, 8
    jle noBonus      ; X must be greater than 8 (past the ||| pillars)
    
    cmp al, 20
    jge noBonus      ; X must be less than 20
    
    ; Player found the secret bonus area!
    ; Check if bonus already collected (we'll use a flag)
    cmp secretBonusCollected, 1
    je noBonus
    
    ; Award bonus
    mov secretBonusCollected, 1
    add score, 100
    call DisplayScore
    
    ; Play coin sound
    call PlayCoinSound
    
    ; Show bonus message
    push eax
    push edx
    
    mov dl, 40
    mov dh, 1
    call Gotoxy
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov edx, OFFSET secretBonusMsg
    call WriteString
    
    pop edx
    pop eax
    
noBonus:
    pop edx
    pop eax
    ret
CheckSecretBonus ENDP

; ============================================================
; AddEnemyWithRange - Add an enemy with patrol boundaries
; Input: 
;   AL = Start X position
;   AH = Y position
;   BL = Type (0=walking, 1=flying)
;   BH = Min X boundary
;   CL = Max X boundary
; ============================================================
AddEnemyWithRange PROC
    push eax
    push ebx
    push ecx
    push edi
    
    movzx edi, enemyCount
    cmp edi, MAX_ENEMIES
    jge addFull
    
    ; Set position
    mov BYTE PTR enemyX[edi], al
    mov BYTE PTR enemyY[edi], ah
    
    ; Set direction (start moving right)
    mov BYTE PTR enemyDir[edi], 1
    
    ; Set type
    mov BYTE PTR enemyType[edi], bl
    
    ; Set patrol boundaries
    mov BYTE PTR enemyMinX[edi], bh
    mov BYTE PTR enemyMaxX[edi], cl
    
    ; Activate
    mov BYTE PTR enemyActive[edi], 1
    
    inc enemyCount

addFull:
    pop edi
    pop ecx
    pop ebx
    pop eax
    ret
AddEnemyWithRange ENDP


; ============================================================
; UpdateEnemies - Move all active enemies within their ranges
; ============================================================
UpdateEnemies PROC
    push eax
    push ebx
    push ecx
    push edx
    
    ; Check movement counter
    inc enemyMoveCounter
    mov eax, enemyMoveCounter
    cmp eax, ENEMY_MOVE_RATE
    jl skipUpdate
    mov enemyMoveCounter, 0
    
    ; Loop through all enemies
    xor ecx, ecx
enemyLoop:
    cmp cl, enemyCount
    jge doneUpdate
    
    ; Check if active
    movzx ebx, cl
    cmp BYTE PTR enemyActive[ebx], 0
    je nextEnemy
    
    ; Erase old position
    mov dl, BYTE PTR enemyX[ebx]
    mov dh, BYTE PTR enemyY[ebx]
    call Gotoxy
    
    push eax
    push ecx
    mov al, levelNumber
    cmp al, 1
    je erase_level1
    cmp al, 2
    je erase_level2
    cmp al, 3
    je erase_level3
    cmp al, 4
    je erase_level4
    jmp erase_default

erase_level1:
    mov eax, lightGreen + (blue*16)
    jmp do_erase
erase_level2:
    mov eax, lightCyan + (black*16)
    jmp do_erase
erase_level3:
    mov eax, lightMagenta + (blue*16)
    jmp do_erase
erase_level4:
    mov eax, yellow + (gray * 16)
    jmp do_erase
erase_default:
    mov eax, lightGreen + (blue*16)
    
do_erase:
    call SetTextColor
    pop ecx
    pop eax
    mov al, ' '
    call WriteChar
    
    ; Move enemy based on direction
    movzx ebx, cl
    mov al, BYTE PTR enemyDir[ebx]
    cmp al, 0
    je moveLeft
    
moveRight:
    ; Check if at max boundary
    mov al, BYTE PTR enemyX[ebx]
    cmp al, BYTE PTR enemyMaxX[ebx]
    jge reverseDir
    
    ; Move right
    inc BYTE PTR enemyX[ebx]
    jmp nextEnemy

moveLeft:
    ; Check if at min boundary
    mov al, BYTE PTR enemyX[ebx]
    cmp al, BYTE PTR enemyMinX[ebx]
    jle reverseDir
    
    ; Move left
    dec BYTE PTR enemyX[ebx]
    jmp nextEnemy

reverseDir:
    xor BYTE PTR enemyDir[ebx], 1

nextEnemy:
    inc ecx
    jmp enemyLoop

doneUpdate:
skipUpdate:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
UpdateEnemies ENDP


; ============================================================
; DrawEnemies - Draw all active enemies
; ============================================================
DrawEnemies PROC
    push eax
    push ebx
    push ecx
    push edx
    
    xor ecx, ecx
drawLoop:
    cmp cl, enemyCount
    jge doneDraw
    
    movzx ebx, cl
    cmp BYTE PTR enemyActive[ebx], 0
    je skipDraw
    
    ; Set position
    mov dl, BYTE PTR enemyX[ebx]
    mov dh, BYTE PTR enemyY[ebx]
    call Gotoxy
    
    ; Set color based on type
    mov al, BYTE PTR enemyType[ebx]
    cmp al, 0
    je drawWalkingEnemy
    
    ; Flying enemy - cyan
    mov eax, lightCyan
    call SetTextColor
    mov al, 234  ; Omega symbol
    call WriteChar
    jmp skipDraw

drawWalkingEnemy:
    ; Walking enemy - red
    mov eax, lightRed
    call SetTextColor
    mov al, '@'    ; goomba
    call WriteChar

skipDraw:
    inc ecx
    jmp drawLoop

doneDraw:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DrawEnemies ENDP



; ============================================================
; CheckEnemyCollision - Check if player touched an enemy
; Now supports stomping enemies from above!
; ============================================================
CheckEnemyCollision PROC
    push eax
    push ebx
    push ecx
    push edx
    
    ; If invincible, skip damage but still allow stomping
    cmp invincibleTimer, 0
    jne checkStompOnly
    
    xor ecx, ecx
checkLoop:
    cmp cl, enemyCount
    jge noCollision
    
    movzx ebx, cl
    cmp BYTE PTR enemyActive[ebx], 0
    je nextCheck
    
    ; Check X position (must be same or adjacent)
    mov al, BYTE PTR enemyX[ebx]
    mov dl, xPos
    
    ; Check if player X is within range (same position)
    cmp al, dl
    jne nextCheck
    
    ; Check Y position
    mov al, BYTE PTR enemyY[ebx]
    mov dh, yPos
    
    ; If player is exactly one row ABOVE enemy and falling, stomp it!
    mov dl, al
    sub dl, dh          ; dl = enemyY - playerY
    cmp dl, 1           ; Is player 1 row above enemy?
    je tryStompEnemy
    
    ; Same Y position = side collision = take damage
    cmp al, dh
    jne nextCheck
    
    ; Collision detected - player takes damage!
    call PlayerHitByEnemy
    jmp skipCollision

tryStompEnemy:
    ; Player is above enemy - check if falling (not ascending)
    cmp ascendCounter, 0
    jne nextCheck       ; If ascending, can't stomp
    
    ; STOMP THE ENEMY!
    call StompEnemy
    jmp skipCollision

checkStompOnly:
    ; When invincible, only check for stomping
    xor ecx, ecx
stompCheckLoop:
    cmp cl, enemyCount
    jge noCollision
    
    movzx ebx, cl
    cmp BYTE PTR enemyActive[ebx], 0
    je nextStompCheck
    
    ; Check X position
    mov al, BYTE PTR enemyX[ebx]
    cmp al, xPos
    jne nextStompCheck
    
    ; Check if player is above
    mov al, BYTE PTR enemyY[ebx]
    mov dl, yPos
    sub al, dl
    cmp al, 1
    jne nextStompCheck
    
    ; Check if falling
    cmp ascendCounter, 0
    jne nextStompCheck
    
    ; Stomp enemy
    call StompEnemy
    jmp skipCollision

nextStompCheck:
    inc ecx
    jmp stompCheckLoop

nextCheck:
    inc ecx
    jmp checkLoop

noCollision:
skipCollision:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
CheckEnemyCollision ENDP


; ============================================================
; StompEnemy - Kill enemy and give player a bounce
; Input: EBX = enemy index
; ============================================================
StompEnemy PROC
    push eax
    push ebx
    push edx
    
    ; Deactivate the enemy
    movzx ebx, cl       ; cl still has enemy index from loop
    mov BYTE PTR enemyActive[ebx], 0
    
    ; Erase enemy from screen
    mov dl, BYTE PTR enemyX[ebx]
    mov dh, BYTE PTR enemyY[ebx]
    call Gotoxy
    
    push eax
    mov al, levelNumber
    cmp al, 1
    je stomp_level1
    cmp al, 2
    je stomp_level2
    cmp al, 3
    je stomp_level3
    cmp al, 4
    je stomp_level4
    jmp stomp_default

stomp_level1:
    mov eax, lightGreen + (blue*16)
    jmp do_stomp_erase
stomp_level2:
    mov eax, lightCyan + (black*16)
    jmp do_stomp_erase
stomp_level3:
    mov eax, lightMagenta + (blue*16)
    jmp do_stomp_erase
stomp_level4:
    mov eax, yellow + (gray * 16)
    jmp do_stomp_erase
stomp_default:
    mov eax, lightGreen + (blue*16)
    
do_stomp_erase:
    call SetTextColor
    pop eax
    mov al, ' '
    call WriteChar
    
    ; Give player a small bounce
    mov ascendCounter, 3
    
    ; Add score bonus for killing enemy
    add score, 5
    call DisplayScore
    
    ; Play jump sound for bounce effect
    call PlayJumpSound
    
    pop edx
    pop ebx
    pop eax
    ret
StompEnemy ENDP

; ============================================================
; PlayerHitByEnemy - Handle player getting hit
; ============================================================
PlayerHitByEnemy PROC
    push eax
    
    ; Check if has fire flower powerup
    cmp hasFireFlower, 1
    jne checkMushroomOn
    
    ; Has fire flower - downgrade to mushroom
    mov hasFireFlower, 0
    call DisplayMushroomStatus
    
    ; Set invincibility
    mov invincibleTimer, INVINCIBLE_TIME
    jmp hitDone
    
checkMushroomOn:
    ; Check if has mushroom powerup
    cmp hasMushroom, 1
    jne noProtection
    
    ; Has mushroom - lose powerup
    mov hasMushroom, 0
    call DisplayMushroomStatus
    
    ; Set invincibility
    mov invincibleTimer, INVINCIBLE_TIME
    jmp hitDone
    
noProtection:
    ; Lose a life
    dec lives
    
    ; Set invincibility
    mov invincibleTimer, INVINCIBLE_TIME
    
    ; Check game over
    mov al, lives
    cmp al, 0
    je hitGameOver
    
    ; Respawn
    call RespawnPlayer
    jmp hitDone

hitGameOver:
    call PlayDeathSound
    mov eax, lightRed
    call SetTextColor
    call Clrscr
    mov dl, 38
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET gameOverMsg
    call WriteString
    
    mov eax, 3000
    call Delay
    
    call StopMusic
      call CheckHighScore
    call ShowMenu

hitDone:
    pop eax
    ret
PlayerHitByEnemy ENDP

; ============================================================
; UpdateInvincibility - Countdown invincibility timer
; ============================================================
UpdateInvincibility PROC
    cmp invincibleTimer, 0
    je skipInvinc
    dec invincibleTimer
skipInvinc:
    ret
UpdateInvincibility ENDP

DisplayDebugCoordinates PROC
    push eax
    push edx
    
    ; Position for debug info (top right corner)
    mov dl, 70
    mov dh, 0
    call Gotoxy
    
    ; Set color
    mov eax, white + (black * 16)
    call SetTextColor
    
    ; Print "DEBUG - X: "
    mov edx, OFFSET debugLabel
    call WriteString
    
    ; Print X coordinate
    movzx eax, xPos
    call WriteDec
    
    ; Print " Y: "
    mov edx, OFFSET debugLabelY
    call WriteString
    
    ; Print Y coordinate
    movzx eax, yPos
    call WriteDec
    
    ; Clear any extra characters (overwrite with spaces)
    mov al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    
    pop edx
    pop eax
    ret
DisplayDebugCoordinates ENDP



; ============================================================
; InputPlayerInfo - Get Name and Roll Number
; ============================================================
InputPlayerInfo PROC
    call Clrscr
    mov edx, OFFSET promptName
    call WriteString
    mov edx, OFFSET playerName
    mov ecx, 49
    call ReadString
    call Crlf
    mov edx, OFFSET promptRoll
    call WriteString
    mov edx, OFFSET rollNumber
    mov ecx, 19
    call ReadString
    ret
InputPlayerInfo ENDP

SaveGameData PROC
    push eax
    push ecx
    push edx

    ; Create output file
    mov edx, OFFSET filename
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je saveErr
    mov fileHandle, eax

    ; Write player name
    mov edx, OFFSET playerName
    call Str_length
    mov ecx, eax
    mov eax, fileHandle
    mov edx, OFFSET playerName
    call WriteToFile

    ; Close file
    mov eax, fileHandle
    call CloseFile

    ; Show message
    call Crlf
    mov edx, OFFSET saveMsg
    call WriteString
    mov eax, 1000
    call Delay

saveErr:
    pop edx
    pop ecx
    pop eax
    ret
SaveGameData ENDP

LoadGameData PROC
    push eax
    push ecx
    push edx

    ; Try to open file
    mov edx, OFFSET filename
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je loadErr

    mov fileHandle, eax
    mov edx, OFFSET buffer
    mov ecx, SIZEOF buffer
    call ReadFromFile

    mov eax, fileHandle
    call CloseFile

loadErr:
    pop edx
    pop ecx
    pop eax
    ret
LoadGameData ENDP


ApplyCustomization PROC
    mov esi, OFFSET rollNumber
    mov al, [esi]
    sub al, 48              ; Convert ASCII to number (0-9)
    
    ; Feature 1: Lives based on odd/even
    test al, 1
    jz isEven
    mov lives, 3            ; Odd = 3 lives
    jmp checkDigit
isEven:
    mov lives, 5            ; Even = 5 lives
    
checkDigit:
    ; Feature 2: Starting score bonus based on digit
    mov bl, al              ; Save digit in BL
    
    cmp bl, 0
    je digit0
    cmp bl, 1
    je digit1
    cmp bl, 2
    je digit2
    cmp bl, 3
    je digit3
    cmp bl, 4
    je digit4
    cmp bl, 5
    je digit5
    cmp bl, 6
    je digit6
    cmp bl, 7
    je digit7
    cmp bl, 8
    je digit8
    cmp bl, 9
    je digit9
    jmp doneCustom

digit0:
    mov score, 0            ; Digit 0: No bonus
    mov timeLeft, 99        ; Standard time
    mov marioColor, 12      ; lightRed (classic Mario)
    jmp doneCustom
digit1:
    mov score, 5            ; Digit 1: 5 point bonus
    mov timeLeft, 90        ; Less time
    mov marioColor, 10      ; lightGreen (Luigi style)
    jmp doneCustom
digit2:
    mov score, 10           ; Digit 2: 10 point bonus
    mov timeLeft, 110       ; More time
    mov marioColor, 9       ; blue
    jmp doneCustom
digit3:
    mov score, 0
    mov timeLeft, 120       ; Digit 3: More time bonus
    mov marioColor, 14      ; yellow (Wario style)
    jmp doneCustom
digit4:
    mov score, 15           ; Digit 4: 15 point bonus
    mov timeLeft, 99
    mov marioColor, 13      ; lightMagenta (purple)
    jmp doneCustom
digit5:
    mov score, 20           ; Digit 5: 20 point bonus
    mov timeLeft, 85        ; Less time (harder)
    mov marioColor, 11      ; lightCyan
    jmp doneCustom
digit6:
    mov score, 0
    mov timeLeft, 99
    mov hasMushroom, 1      ; Digit 6: Start with mushroom!
    mov marioColor, 6       ; brown/orange
    jmp doneCustom
digit7:
    mov score, 25           ; Digit 7: Lucky 7! Big bonus
    mov timeLeft, 99
    mov marioColor, 15      ; white (shiny!)
    jmp doneCustom
digit8:
    mov score, 10
    mov timeLeft, 130       ; Digit 8: Lots of time
    mov marioColor, 8       ; gray
    jmp doneCustom
digit9:
    mov score, 30           ; Digit 9: Maximum score bonus
    mov timeLeft, 80        ; But less time
    mov marioColor, 4       ; red (dark red)
    jmp doneCustom

doneCustom:
    call Crlf
    mov edx, OFFSET customMsg
    call WriteString
    
    ; Show customization details
    call Crlf
    call Crlf
    
    ; Display lives
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov edx, OFFSET livesLabel
    call WriteString
    movzx eax, lives
    call WriteDec
    call Crlf
    
    ; Display starting score
    mov edx, OFFSET scoreLabel
    call WriteString
    movzx eax, score
    call WriteDec
    call Crlf
    
    ; Display time
    mov edx, OFFSET timerLabel
    call WriteString
    mov eax, timeLeft
    call WriteDec
    call Crlf
    
    ; Check if has mushroom
    cmp hasMushroom, 1
    jne noStartMushroom
    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov edx, OFFSET mushroomStatus
    call WriteString
    call Crlf
    
noStartMushroom:
    mov eax, 3000
    call Delay
    ret
ApplyCustomization ENDP

; ============================================================
; FIXED HIGH SCORES IMPLEMENTATION
; Replace the existing high scores procedures with these
; ============================================================
LoadHighScores PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov highScoreCount, 0

    mov edx, OFFSET highScoresFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je lhsNoFile

    mov fileHandle, eax
    mov edx, OFFSET buffer
    mov ecx, SIZEOF buffer
    call ReadFromFile
    mov ecx, eax
    
    push ecx
    mov eax, fileHandle
    call CloseFile
    pop ecx
    
    cmp ecx, 0
    je lhsNoFile
    
    mov esi, OFFSET buffer
    xor edi, edi
    xor ebx, ebx
    
lhsParseLoop:
    cmp ebx, ecx
    jge lhsDone
    cmp edi, 5
    jge lhsDone
    
    mov al, [esi + ebx]
    cmp al, 13
    je lhsSkipChar
    cmp al, 10
    je lhsSkipChar
    cmp al, 0
    je lhsSkipChar
    cmp al, ' '
    jne lhsStartParsing
    
lhsSkipChar:
    inc ebx
    jmp lhsParseLoop
    
lhsStartParsing:
    ; Parse name
    mov eax, edi
    imul eax, 50
    lea edx, highScoreNames[eax]
    push ecx                    ; Save total bytes
    xor ecx, ecx                ; Name char count
    
lhsNameLoop:
    mov al, [esi + ebx]
    cmp al, ':'
    je lhsNameDone
    cmp al, 13
    je lhsAbortLine
    cmp al, 10
    je lhsAbortLine
    cmp al, 0
    je lhsAbortLine
    cmp ecx, 49
    jge lhsSkipToColon
    
    mov [edx + ecx], al
    inc ecx
    inc ebx
    cmp ebx, [esp]
    jl lhsNameLoop
    jmp lhsAbortLine
    
lhsSkipToColon:
    inc ebx
    cmp ebx, [esp]
    jge lhsAbortLine
    mov al, [esi + ebx]
    cmp al, ':'
    jne lhsSkipToColon
    
lhsNameDone:
    mov BYTE PTR [edx + ecx], 0
    inc ebx
    
    ; Parse score - COMPLETELY FIXED
    xor eax, eax                ; eax = accumulated score (use eax instead of edi)
    
lhsScoreLoop:
    cmp ebx, [esp]              ; Compare with total bytes (on stack from name parsing)
    jge lhsScoreComplete
    
    push edx                    ; Save name pointer
    mov dl, [esi + ebx]
    cmp dl, '0'
    jb lhsScoreEnd
    cmp dl, '9'
    ja lhsScoreEnd
    
    sub dl, '0'
    movzx edx, dl
    imul eax, 10                ; eax = eax * 10
    add eax, edx                ; eax += digit
    pop edx                     ; Restore name pointer
    
    inc ebx
    jmp lhsScoreLoop
    
lhsScoreEnd:
    pop edx                     ; Balance stack (name pointer)
    
lhsScoreComplete:
    ; Store score (eax has the score, edi has entry index)
    push ebx
    mov ebx, edi
    shl ebx, 2
    mov highScoreValues[ebx], eax  ; Store the score from eax
    pop ebx
    
    ; Skip to next line
lhsSkipToEOL:
    cmp ebx, [esp]              ; esp points to total bytes
    jge lhsLineEnd
    mov al, [esi + ebx]
    inc ebx
    cmp al, 10
    jne lhsSkipToEOL    
lhsLineEnd:
    pop ecx                     ; Restore total bytes
    inc edi
    jmp lhsParseLoop
    
lhsAbortLine:
    pop ecx
    jmp lhsSkipToEOL
    
lhsDone:
    mov eax, edi
    cmp eax, 5
    jle lhsSetCount
    mov eax, 5
lhsSetCount:
    mov highScoreCount, al

lhsNoFile:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
LoadHighScores ENDP


SaveHighScores PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ; Create file
    mov edx, OFFSET highScoresFile
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je shsError
    mov fileHandle, eax

    ; Get count
    movzx ebx, highScoreCount
    cmp ebx, 5
    jle shsCountOk
    mov ebx, 5

shsCountOk:
    cmp ebx, 0
    je shsDone

    xor esi, esi

shsWriteLoop:
    cmp esi, ebx
    jge shsDone

    ; Clear buffer
    push edi
    push ecx
    lea edi, buffer
    mov ecx, SIZEOF buffer
    xor al, al
    rep stosb
    pop ecx
    pop edi
    
    ; Build line: NAME:SCORE\r\n
    push esi
    mov eax, esi
    imul eax, 50
    lea esi, highScoreNames[eax]
    lea edi, buffer
    
    ; Copy name
shsCopyName:
    lodsb
    test al, al
    jz shsNameDone
    stosb
    jmp shsCopyName
    
shsNameDone:
    ; Add colon
    mov al, ':'
    stosb
    
    ; Get score
    pop esi
    push esi
    mov eax, esi
    shl eax, 2
    mov eax, highScoreValues[eax]
    
    ; Convert to string
    push edi
    push ebx
    push esi
    
    ; Handle zero
    test eax, eax
    jnz shsConvert
    mov al, '0'
    stosb
    jmp shsConvDone
    
shsConvert:
    mov ebx, 10
    xor ecx, ecx
    
shsDigitLoop:
    test eax, eax
    jz shsRevLoop
    xor edx, edx
    div ebx
    push edx
    inc ecx
    jmp shsDigitLoop
    
shsRevLoop:
    jecxz shsConvDone
    pop eax
    add al, '0'
    stosb
    loop shsRevLoop
    
shsConvDone:
    pop esi
    pop ebx
    pop edi
    
    ; Add CRLF
    mov al, 13
    stosb
    mov al, 10
    stosb
    
    ; Get length
    lea eax, buffer
    mov ecx, edi
    sub ecx, eax
    
    ; Write
    push ebx
    push esi
    mov eax, fileHandle
    lea edx, buffer
    call WriteToFile
    pop esi
    pop ebx
    
    pop esi
    inc esi
    jmp shsWriteLoop

shsDone:
    mov eax, fileHandle
    call CloseFile

shsError:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
SaveHighScores ENDP

CheckHighScore PROC
    push eax
    push ebx
    push ecx
    
    movzx eax, score
    test eax, eax
    jz chsNotHS
    
    mov hsPosition, 255
    xor ecx, ecx
    
chsLoop:
    movzx ebx, highScoreCount
    
    cmp ebx, 5
    jl chsNewEntry
    
    cmp ecx, ebx
    jge chsNotHS
    
    mov ebx, ecx
    shl ebx, 2
    cmp eax, highScoreValues[ebx]
    jg chsFound
    
    inc ecx
    jmp chsLoop
    
chsFound:
    mov hsPosition, cl
    call InsertHighScore
    jmp chsDone
    
chsNewEntry:
    mov hsPosition, bl
    call InsertHighScore
    jmp chsDone
    
chsNotHS:
chsDone:
    pop ecx
    pop ebx
    pop eax
    ret
CheckHighScore ENDP

InsertHighScore PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    movzx ecx, hsPosition
    
    ; Get shift range
    movzx eax, highScoreCount
    cmp eax, 5
    jl ihsNotFull
    mov eax, 4
    jmp ihsShift
    
ihsNotFull:
    test eax, eax
    jz ihsNoShift
    dec eax
    cmp eax, ecx
    jl ihsNoShift
    
ihsShift:
    mov ebx, eax
    
ihsShiftLoop:
    cmp ebx, ecx
    jl ihsShiftDone
    
    ; Shift score
    push ebx
    mov eax, ebx
    shl eax, 2
    inc ebx
    mov edx, ebx
    shl edx, 2
    mov esi, highScoreValues[eax]
    mov highScoreValues[edx], esi
    pop ebx
    
    ; Shift name
    push ebx
    push ecx
    imul eax, ebx, 50
    inc ebx
    imul edx, ebx, 50
    lea esi, highScoreNames[eax]
    lea edi, highScoreNames[edx]
    mov ecx, 50
    rep movsb
    pop ecx
    pop ebx
    
    dec ebx
    jmp ihsShiftLoop
    
ihsShiftDone:
ihsNoShift:
    ; Insert score
    movzx ebx, hsPosition
    shl ebx, 2
    movzx eax, score
    mov highScoreValues[ebx], eax
    
    ; Insert name
    movzx ebx, hsPosition
    imul ebx, 50
    lea edi, highScoreNames[ebx]
    lea esi, playerName
    mov ecx, 50
    rep movsb
    
    ; Update count
    movzx eax, highScoreCount
    movzx ebx, hsPosition
    cmp ebx, eax
    jl ihsKeepCount
    
    inc eax
    cmp eax, 5
    jle ihsUpdCount
    mov eax, 5
    
ihsUpdCount:
    mov highScoreCount, al
    
ihsKeepCount:
    call SaveHighScores
    
    ; Show message
    movzx eax, hsPosition
    cmp al, 255
    je ihsNoMsg
    
    call Clrscr
    mov dl, 45
    mov dh, 12
    call Gotoxy
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov edx, OFFSET hsCongrats
    call WriteString
    
    mov eax, 2000
    call Delay
    
ihsNoMsg:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
InsertHighScore ENDP

DisplayHighScores PROC
    push eax
    push ebx
    push ecx
    push edx
    
    call Clrscr
    
    ; Title
    mov dl, 48
    mov dh, 5
    call Gotoxy
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov edx, OFFSET hsPrompt
    call WriteString
    
    ; Check count
    movzx ecx, highScoreCount
    test ecx, ecx
    jz dhsNoScores
    
    ; Display scores
    xor ebx, ebx
    mov dh, 8
    
dhsLoop:
    cmp ebx, ecx
    jge dhsDone
    cmp ebx, 5
    jge dhsDone
    
    mov dl, 45
    call Gotoxy
    
    ; Number
    mov eax, white + (black * 16)
    call SetTextColor
    mov eax, ebx
    inc eax
    call WriteDec
    mov edx, OFFSET hsEntry
    call WriteString
    
    ; Name
    push ebx
    imul ebx, 50
    lea edx, highScoreNames[ebx]
    call WriteString
    pop ebx
    
    ; Score
    mov edx, OFFSET hsPoints
    call WriteString
    push ebx
    shl ebx, 2
    mov eax, highScoreValues[ebx]
    pop ebx
    call WriteDec
    mov edx, OFFSET hsPts
    call WriteString
    
    ; New line
    call Crlf
    
    inc ebx
    jmp dhsLoop
    
dhsNoScores:
    mov dl, 48
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET hsNoScores
    call WriteString
    
dhsDone:
    ; Wait for key
    mov dl, 43
    mov dh, 20
    call Gotoxy
    mov eax, gray + (black * 16)
    call SetTextColor
    mov edx, OFFSET pauseMsg1
    call WriteString
    
    mov eax, 500
    call Delay
    
dhsWait:
    ; ESC
    push 1Bh
    call GetAsyncKeyState@4
    test ax, 8000h
    jnz dhsDone2
    
    ; SPACE
    push 20h
    call GetAsyncKeyState@4
    test ax, 8000h
    jnz dhsDone2
    
    ; ENTER
    push 0Dh
    call GetAsyncKeyState@4
    test ax, 8000h
    jnz dhsDone2
    
    mov eax, 50
    call Delay
    jmp dhsWait
    
dhsDone2:
    call ShowMenu
    
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DisplayHighScores ENDP

; ============================================================
; Exit
; ============================================================
exitGame:
    Call SaveGameData
    exit

END main