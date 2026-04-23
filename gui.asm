[BITS 16]
[ORG 0x100]

start:
    ; 1. Видеорежим VGA
    mov ax, 0013h
    int 10h

    ; 2. Текст загрузки
    mov ah, 02h
    xor bh, bh
    mov dh, 12
    mov dl, 10
    int 10h
    mov si, loading_msg
    call print_white

    ; 3. ПАУЗА на 2 секунды
    mov ah, 86h
    mov cx, 001Eh
    mov dx, 8480h
    int 15h

    ; 4. Рисуем интерфейс
    call draw_ui

    ; 5. Показываем мышь
    mov ax, 0001h
    int 33h

main_loop:
    ; Проверка клика мыши
    mov ax, 0003h
    int 33h
    
    test bx, 1
    jz .check_keys
    
    ; Координаты (X/16, Y/8)
    shr cx, 4
    shr dx, 3
    
    ; Проверка зоны кнопки [X]
    cmp dx, 7
    jne .check_keys
    cmp cx, 29
    jl .check_keys
    
    ; Ждем отпускания кнопки
.wait_release:
    mov ax, 0003h
    int 33h
    test bx, 1
    jnz .wait_release
    
    ; Выход
    jmp exit_program

.check_keys:
    mov ah, 01h
    int 16h
    jz main_loop
    mov ah, 00h
    int 16h
    cmp al, 27
    je exit_program
    jmp main_loop

draw_ui:
    ; Фон
    mov ah, 06h
    xor al, al
    xor cx, cx
    mov dx, 18C7h
    mov bh, 01h
    int 10h

    ; Тело окна
    mov ah, 06h
    mov ch, 7
    mov cl, 10
    mov dh, 17
    mov dl, 30
    mov bh, 07h
    int 10h

    ; Заголовок
    mov ah, 06h
    mov ch, 7
    mov cl, 10
    mov dh, 8
    mov dl, 30
    mov bh, 0Fh
    int 10h

    ; Кнопка X
    mov ah, 06h
    mov ch, 7
    mov cl, 29
    mov dh, 7
    mov dl, 30
    mov bh, 4Fh
    int 10h

    ; Текст заголовка
    mov si, msg
    mov dh, 7
    mov dl, 11
    call print_header

    ; Буква X
    mov ah, 02h
    mov dh, 7
    mov dl, 29
    int 10h
    mov al, 'X'
    mov ah, 0Eh
    int 10h
    ret

print_header:
    lodsb
    or al, al
    jz .done
    push si
    mov ah, 02h
    xor bh, bh
    int 10h
    mov ah, 09h
    mov cx, 1
    mov bl, 0F0h
    int 10h
    pop si
    inc dl
    jmp print_header
.done:
    ret

print_white:
    lodsb
    or al, al
    jz .done
    mov ah, 0Eh
    int 10h
    jmp print_white
.done:
    ret

exit_program:
    mov ax, 0003h
    int 10h
    mov ax, 4C00h
    int 21h

loading_msg db 'Starting PULSE OS...', 0
msg db ' PULSE OS', 0
