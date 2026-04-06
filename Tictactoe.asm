INCLUDE Irvine32.inc
.data
board BYTE 9 DUP(' ')
currentPlayer BYTE 'X'
gameOver BYTE 0
winMsg BYTE " wins!",0
drawMsg BYTE "It's a draw!",0
promptMsg BYTE "'s turn. Enter position (1-9): ",0
invalidMsg BYTE "Invalid move! Try again.",0
.code
main PROC
    call Clrscr
    call DisplayBoard
gameLoop:
    cmp gameOver, 1
    je gameEnd
    call GetPlayerMove
    call DisplayBoard
    call CheckGameStatus
    jmp gameLoop
gameEnd:
    call WaitMsg
    exit
main ENDP
DisplayBoard PROC
    pushad
    call Clrscr
    mov edx, OFFSET gridHeader
    call WriteString
    call Crlf
    call Crlf
    mov esi, OFFSET board
    mov ecx, 0
    call DisplayCell
    mov al, '|'
    call WriteChar
    call DisplayCell
    mov al, '|'
    call WriteChar
    call DisplayCell
    call Crlf
    mov edx, OFFSET horizontalLine
    call WriteString
    call Crlf
    call DisplayCell
    mov al, '|'
    call WriteChar
    call DisplayCell
    mov al, '|'
    call WriteChar
    call DisplayCell
    call Crlf
    mov edx, OFFSET horizontalLine
    call WriteString
    call Crlf
    call DisplayCell
    mov al, '|'
    call WriteChar
    call DisplayCell
    mov al, '|'
    call WriteChar
    call DisplayCell
    call Crlf
    call Crlf
    popad
    ret
DisplayCell PROC
    mov al, ' '
    call WriteChar
    mov al, [esi]
    cmp al, ' '
    jne displayMarker
    mov eax, ecx
    inc eax
    add al, '0'
    call WriteChar
    jmp doneDisplay
displayMarker:
    call WriteChar
doneDisplay:
    mov al, ' '
    call WriteChar
    inc esi
    inc ecx
    ret
DisplayCell ENDP
gridHeader BYTE "TIC TAC TOE",13,10,
                "Positions:",13,10,
                " 1 | 2 | 3 ",13,10,
                "-----------",13,10,
                " 4 | 5 | 6 ",13,10,
                "-----------",13,10,
                " 7 | 8 | 9 ",13,10,0
horizontalLine BYTE "-----------",0
DisplayBoard ENDP

GetPlayerMove PROC
    pushad
inputAgain:
    mov al, currentPlayer
    call WriteChar
    mov edx, OFFSET promptMsg
    call WriteString
    call ReadInt
    call Crlf
    cmp eax, 1
    jl invalidInput
    cmp eax, 9
    jg invalidInput
    dec eax
    mov esi, OFFSET board
    add esi, eax
    mov bl, [esi]
    cmp bl, ' '
    jne invalidInput
    mov bl, currentPlayer
    mov [esi], bl
    jmp inputDone
invalidInput:
    mov edx, OFFSET invalidMsg
    call WriteString
    call Crlf
    jmp inputAgain
inputDone:
    popad
    ret
GetPlayerMove ENDP
CheckGameStatus PROC
    pushad
    mov ecx, 3
    mov ebx, 0
checkRows:
    mov esi, OFFSET board
    add esi, ebx
    mov al, [esi]
    cmp al, ' '
    je nextRow
    mov dl, [esi+1]
    cmp al, dl
    jne nextRow
    mov dl, [esi+2]
    cmp al, dl
    jne nextRow
    jmp foundWinner
nextRow:
    add ebx, 3
    loop checkRows
    mov ecx, 3
    mov ebx, 0
checkCols:
    mov esi, OFFSET board
    add esi, ebx
    mov al, [esi]
    cmp al, ' '
    je nextCol
    mov dl, [esi+3]
    cmp al, dl
    jne nextCol
    mov dl, [esi+6]
    cmp al, dl
    jne nextCol
    jmp foundWinner
nextCol:
    inc ebx
    loop checkCols
    mov esi, OFFSET board
    mov al, [esi]
    cmp al, ' '
    je checkOtherDiagonal
    mov dl, [esi+4]
    cmp al, dl
    jne checkOtherDiagonal
    mov dl, [esi+8]
    cmp al, dl
    jne checkOtherDiagonal
    jmp foundWinner
checkOtherDiagonal:
    mov esi, OFFSET board
    mov al, [esi+2]
    cmp al, ' '
    je checkDraw
    mov dl, [esi+4]
    cmp al, dl
    jne checkDraw
    mov dl, [esi+6]
    cmp al, dl
    jne checkDraw
    jmp foundWinner
checkDraw:
    mov esi, OFFSET board
    mov ecx, 9
checkFull:
    mov al, [esi]
    cmp al, ' '
    je notFull
    inc esi
    loop checkFull
    mov edx, OFFSET drawMsg
    call WriteString
    call Crlf
    mov gameOver, 1
    jmp checkDone
notFull:
    mov al, currentPlayer
    cmp al, 'X'
    jne setToX
    mov currentPlayer, 'O'
    jmp checkDone

setToX:
    mov currentPlayer, 'X'
    jmp checkDone
foundWinner:
    mov al, currentPlayer
    call WriteChar
    mov edx, OFFSET winMsg
    call WriteString
    call Crlf
    mov gameOver, 1
checkDone:
    popad
    ret
CheckGameStatus ENDP
END main