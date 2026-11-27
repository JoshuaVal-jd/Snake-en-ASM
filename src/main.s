# Código x86-64 para Linux, sintaxis Intel de GNU Assembler.
# .rodata: constantes; .bss: buffers y estado; .text: instrucciones.
# ABI de syscall: RAX identifica la llamada; RDI, RSI, RDX y demás registros
# transmiten argumentos. RCX y R11 pueden cambiar tras syscall.
.intel_syntax noprefix
.global _start
.equ W,20
.equ H,10
.equ CELLS,W*H
.section .rodata
intro: .ascii "\033[2J\033[?25l"
.set intro_len,.-intro
home: .ascii "\033[H"
.set home_len,.-home
help: .ascii "SNAKE ASM | WASD: mover | Q: salir | R: reiniciar\r\nPuntos: "
.set help_len,.-help
bye: .ascii "\033[?25h\r\nFin del juego.\r\n"
.set bye_len,.-bye
needtty: .ascii "Se necesita una terminal Linux interactiva.\n"
.set needtty_len,.-needtty
lost: .ascii "Colision. R: reiniciar, Q: salir.\r\n"
.set lost_len,.-lost
won: .ascii "Tablero completo. R: reiniciar, Q: salir.\r\n"
.set won_len,.-won
.section .data
.align 8
pollfd: .long 0
.short 1,0
.section .bss
.lcomm saved,64
.lcomm raw,64
.lcomm body,CELLS*4
.lcomm board,CELLS
.lcomm screen,512
.lcomm key,1
.lcomm seed,4
.lcomm score,4
.lcomm food,4
.lcomm length,4
.lcomm direction,4
.lcomm pending,4
.lcomm status,4
.section .text
# Guarda termios antes de activar entrada sin eco ni modo canónico.
_start:
    # TCGETS / TCSETS: guardar y modificar termios del kernel.
    mov eax,16
    xor edi,edi
    mov esi,0x5401
    lea rdx,[rip+saved]
    syscall
    test rax,rax
    js no_tty
    lea rsi,[rip+saved]
    lea rdi,[rip+raw]
    mov ecx,64
    rep movsb
    and dword ptr [rip+raw+12],0xfffffff4 # sin ISIG, ICANON, ECHO
    mov byte ptr [rip+raw+22],0 # VMIN
    mov byte ptr [rip+raw+23],0 # VTIME
    mov eax,16
    xor edi,edi
    mov esi,0x5402
    lea rdx,[rip+raw]
    syscall
    test rax,rax
    js no_tty
    lea rsi,[rip+intro]
    mov edx,intro_len
    call out
    call reset
    call render
loop_main:
    # Un tick cada 180 ms. Leer teclas sin bloquear el movimiento.
    # Dormir primero evita que pulsaciones rápidas aceleren la serpiente.
    sub rsp,16
    mov qword ptr [rsp],0
    mov qword ptr [rsp+8],180000000
    mov eax,35
    mov rdi,rsp
    xor esi,esi
    syscall
    add rsp,16
    mov eax,[rip+direction]
    mov [rip+pending],eax
# Consulta poll sin esperar; acepta varias teclas y conserva la dirección pendiente.
read_keys:
    mov eax,7
    lea rdi,[rip+pollfd]
    mov esi,1
    xor edx,edx
    syscall
    test eax,eax
    jle step
    test word ptr [rip+pollfd+6],0x38
    jnz quit
    xor eax,eax
    xor edi,edi
    lea rsi,[rip+key]
    mov edx,1
    syscall
    cmp eax,1
    jne step
    mov al,[rip+key]
    cmp al,3
    je quit
    or al,32
    cmp al,'q'
    je quit
    cmp al,'r'
    je restart
    cmp dword ptr [rip+status],0
    jne read_keys
    mov edx,-W
    cmp al,'w'
    je turn
    mov edx,W
    cmp al,'s'
    je turn
    mov edx,-1
    cmp al,'a'
    je turn
    mov edx,1
    cmp al,'d'
    jne read_keys
# Impide invertir la dirección actual 180 grados.
turn:
    mov eax,[rip+direction]
    neg eax
    cmp eax,edx
    je read_keys
    mov [rip+pending],edx
    jmp read_keys
restart:
    call reset
    call render
    jmp loop_main
# Calcula el índice de la próxima cabeza y valida el rango del tablero.
step:
    cmp dword ptr [rip+status],0
    jne loop_main
    mov eax,[rip+pending]
    mov [rip+direction],eax
    lea rbx,[rip+body]
    mov r12d,[rbx]
    mov r13d,r12d
    add r13d,eax
    cmp r13d,CELLS
    jae collision
    # Evitar pasar de un borde horizontal al otro.
    cmp eax,1
    je check_right
    cmp eax,-1
    jne check_body
    mov eax,r12d
    xor edx,edx
    mov ecx,W
    div ecx
    test edx,edx
    jz collision
    jmp check_body
# Comprueba la columna actual con el residuo de dividir por W.
check_right:
    mov eax,r12d
    xor edx,edx
    mov ecx,W
    div ecx
    cmp edx,W-1
    je collision
# Detecta alimento y determina si se debe excluir la cola de la prueba de colisión.
check_body:
    mov r14d,[rip+length]
    xor r15d,r15d
    cmp r13d,[rip+food]
    sete r15b
    mov ecx,r14d
    test r15d,r15d
    jnz scan
    dec ecx # la cola se mueve, puede ocuparse su casilla
scan:
    xor edx,edx
# Recorre los índices del cuerpo para detectar una casilla ocupada.
scan_loop:
    cmp edx,ecx
    jae shift
    cmp r13d,[rbx+rdx*4]
    je collision
    inc edx
    jmp scan_loop
# Actualiza la longitud y desplaza los índices desde la cola hacia la cabeza.
shift:
    add r14d,r15d
    mov [rip+length],r14d
    mov ecx,r14d
    dec ecx
shift_loop:
    test ecx,ecx
    jz new_head
    mov eax,[rbx+rcx*4-4]
    mov [rbx+rcx*4],eax
    dec ecx
    jmp shift_loop
# Inserta la nueva cabeza; suma puntos si se consumió alimento.
new_head:
    mov [rbx],r13d
    test r15d,r15d
    jz redraw
    add dword ptr [rip+score],10
    cmp r14d,CELLS
    je victory
    call place_food
redraw:
    call render
    jmp loop_main
# Marca derrota; mantiene el bucle para permitir reiniciar o salir.
collision:
    mov dword ptr [rip+status],1
    call render
    jmp loop_main
# Marca tablero completo sin intentar colocar otro alimento.
victory:
    mov dword ptr [rip+status],2
    call render
    jmp loop_main
# Inicializa tres segmentos, dirección hacia la derecha, puntuación y estado.
reset:
    mov dword ptr [rip+body],110
    mov dword ptr [rip+body+4],109
    mov dword ptr [rip+body+8],108
    mov dword ptr [rip+length],3
    mov dword ptr [rip+direction],1
    mov dword ptr [rip+pending],1
    mov dword ptr [rip+score],0
    mov dword ptr [rip+status],0
    call place_food
    ret
place_food:
    # getrandom; recorrer desde una posición aleatoria hasta encontrar espacio.
    mov eax,318
    lea rdi,[rip+seed]
    mov esi,4
    xor edx,edx
    syscall
    mov eax,[rip+seed]
    xor edx,edx
    mov ecx,CELLS
    div ecx
    lea rbx,[rip+body]
# Busca una casilla libre, volviendo al inicio si alcanza el final.
find_free:
    xor ecx,ecx
food_scan:
    cmp ecx,[rip+length]
    jae food_found
    cmp edx,[rbx+rcx*4]
    je next_cell
    inc ecx
    jmp food_scan
next_cell:
    inc edx
    cmp edx,CELLS
    jb find_free
    xor edx,edx
    jmp find_free
food_found:
    mov [rip+food],edx
    ret
# Construye una representación de caracteres a partir de los índices del cuerpo.
render:
    lea rdi,[rip+board]
    mov al,'.'
    mov ecx,CELLS
    rep stosb
    lea rbx,[rip+board]
    cmp dword ptr [rip+status],2
    je draw_body
    mov eax,[rip+food]
    mov byte ptr [rbx+rax],'*'
draw_body:
    lea r8,[rip+body]
    xor ecx,ecx
body_loop:
    mov eax,[r8+rcx*4]
    mov byte ptr [rbx+rax],'o'
    inc ecx
    cmp ecx,[rip+length]
    jb body_loop
    mov eax,[r8]
    mov byte ptr [rbx+rax],'@'
    lea rdi,[rip+screen]
    lea rsi,[rip+home]
    mov ecx,home_len
    rep movsb
    lea rsi,[rip+help]
    mov ecx,help_len
    rep movsb
    mov eax,[rip+score]
    mov r9d,1000
    mov r10d,4
# Convierte la puntuación a cuatro dígitos decimales.
score_loop:
    xor edx,edx
    div r9d
    add al,'0'
    stosb
    mov r8d,edx
    mov eax,r9d
    xor edx,edx
    mov ecx,10
    div ecx
    mov r9d,eax
    mov eax,r8d
    dec r10d
    jnz score_loop
    call newline
    call border
    lea rsi,[rip+board]
    mov r8d,H
# Copia cada fila del tablero y agrega los bordes laterales.
row_loop:
    mov al,'|'
    stosb
    mov ecx,W
    rep movsb
    mov al,'|'
    stosb
    call newline
    dec r8d
    jnz row_loop
    call border
    # Limpiar el mensaje anterior con secuencia ANSI.
    mov al,27
    stosb
    mov al,'['
    stosb
    mov al,'K'
    stosb
    cmp dword ptr [rip+status],1
    je msg_lost
    cmp dword ptr [rip+status],2
    je msg_won
    jmp send
msg_lost:
    lea rsi,[rip+lost]
    mov ecx,lost_len
    rep movsb
    jmp send
msg_won:
    lea rsi,[rip+won]
    mov ecx,won_len
    rep movsb
# Calcula la longitud del buffer screen y lo escribe en stdout.
send:
    lea rsi,[rip+screen]
    mov rdx,rdi
    sub rdx,rsi
    call out
    ret
border:
    mov al,'+'
    stosb
    mov al,'-'
    mov ecx,W
    rep stosb
    mov al,'+'
    stosb
newline:
    mov al,13
    stosb
    mov al,10
    stosb
    ret
out:
    mov eax,1
    mov edi,1
    syscall
    ret
# Restaura termios original y vuelve a mostrar el cursor.
quit:
    mov eax,16
    xor edi,edi
    mov esi,0x5402
    lea rdx,[rip+saved]
    syscall
    lea rsi,[rip+bye]
    mov edx,bye_len
    call out
    xor edi,edi
    jmp exit
# Informa que no se pudo configurar una terminal interactiva.
no_tty:
    lea rsi,[rip+needtty]
    mov edx,needtty_len
    mov eax,1
    mov edi,2
    syscall
    mov edi,1
exit:
    mov eax,60
    syscall
.section .note.GNU-stack,"",@progbits
