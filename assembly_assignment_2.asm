%include "io64.inc"
section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234
    numbers     dq 10, 20, 30, 40, 50
    bit_a       db 0x3C
    bit_b       db 0x0F
    
 section .bss
    first_copy      resq 1
    indirect_result resq 1
    indexed_result  resq 1
    second_element  resq 1
    third_element   resq 1
    fifth_element   resq 1
    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1   
    
  section .text
global CMAIN
CMAIN:
    mov rbp, rsp                    ; for correct debugging 

    ;1.Register assignment
    mov rax, [value_a]              ;100
    mov rbx, [value_b]              ;250
    mov rcx, [value_c]              ;500
    mov al, [byte_data]             ; replaces low byte of RAX
    mov dx, [word_data]             ; replaces low 16 bits of RDX

    ;1. Register relationships
    mov rax, 0x123456789ABCDEF0     ; EAX=9ABCDEF0 AX=DEF0 AH=DE AL=F0
    mov al, 0x55                    ; 
    mov ax, 0x1122                  ;
    mov eax, 0xAABBCCDD             ;

    ; The same register layout for RBX, RCX and RDX
    mov rbx, 0x1111222233334444
    mov bl, 0x55
    mov bh, 0x66
    mov bx, 0x7788
    mov ebx, 0x99AABBCC
    mov rcx, 0x1111222233334444
    mov cl, 0x55
    mov ch, 0x66
    mov cx, 0x7788
    mov ecx, 0x99AABBCC

    mov rdx, 0x1111222233334444
    mov dl, 0x55
    mov dh, 0x66
    mov dx, 0x7788
    mov edx, 0x99AABBCC
    mov rdx, 0x1111222233334444
    mov dl, 0x55
    mov dh, 0x66
    mov dx, 0x7788
    mov edx, 0x99AABBCC

    ;Stack pointer observation
    push rax                        ; RSP descrease by 8
    pop rax                         ; RSP increase by 8

    ;egister and immediate addressing
    mov rax, rbx                    
    mov rcx, 100                    
    mov rdx, 0x1234                 

    ;Memory addressinh
    ; Direct
    mov rax, [numbers]              ; RAX = 10
    mov [first_copy], rax

    ; Register indirect
    lea rbx, [numbers]              ; RBX = address of the array
    mov rax, [rbx]                  ; RAX = 10
    mov [indirect_result], rax

    ; base + index * 8
    mov rcx, 3
    mov rax, [rbx + rcx*8]          ; numbers3 = 40
    mov [indexed_result], rax

    ; Displacement and indexed
    mov rax, [rbx + 8]              ; numbers1 = 20
    mov [second_element], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]      ; numbers2 = 30
    mov [third_element], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 16]     ; numbers4 = 50
    mov [fifth_element], rax

    ;3. Processor flags (set a breakpoint after each operation)
    mov rax, 25
    sub rax, 25                     ; ZF=1 CF=0 SF=0 OF=0
    nop

    mov ax, 3
    sub ax, 5                       ; AX=FFFE ZF=0 CF=1 SF=1 OF=0
    nop

    mov al, 127
    add al, 1                       ; AL=80 ZF=0 CF=0 SF=1 OF=1
    nop

    ;4.Bitwise operations
    mov al, [bit_a]
    and al, [bit_b]                 ; AL=0C
    mov [and_result], al

    mov al, [bit_a]
    or al, [bit_b]                  ; AL=3F
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]                 ; AL=33
    mov [xor_result], al

    mov al, [bit_a]
    not al                          ; AL=C3, flags not changed
    mov [not_result], al

    xor eax, eax                    
    ret