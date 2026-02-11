%macro io 4
    mov rax,%1   ; Assigning System Call Number to rax(1 for sys write and 0 for sys read)
    mov rdi,%2   ; assigning file descriptor to rdi (1 for stdout)
    mov rsi,%3   ; assigning rsi the address of buffer to print or input
    mov rdx,%4   ; assigning length of the buffer to rdx register
    syscall      ;System Call --> generate interrupt to kernel
%endmacro

section .data
    msg1 db " Problem Statement --> Accept five 64-bit hexadecimal timestamps , store them in an array and display the logged timestamps",10
    msg1len equ $-msg1 ; calculate the length of the variable by using equ directive
   
    msg2 db "Enter five 64-bit hexa decimal time stamp:",10 ; Corrected typo in message
    msg2len equ $-msg2
   
    error_msg db "Error: Invalid Hexadecimal Input", 10 ; error message
    error_msg_len equ $-error_msg

    newline db 10 ; a variable to print new line in the output

;<-----BSS SECTION---->
;All the uninitialized data is declared in this section
section .bss
    num resb 17     ; Array of type Byte to store 17 characters
    hexnum resq 5   ; Array of type quad word to store  5 hexadecimal numbers
    temp resb 16    ; to store the hexadecimal numbers converted back to acsii
;<---BSS SECTION ENDS HERE-->

;<---Code/Text section start here-->
section .text
global _start  ;Must be declared for linker
_start:        ;Tells linker the entry point of the program
    io 1,1,msg1,msg1len ;Calling io macro to print first message
    io 1,1,msg2,msg2len ;Calling io macro to print second message
   
    mov rsi,hexnum     ;Moving array 'hex' to rsi pointer
    mov rcx,5          ; storing rcx=5

 ;Looping for taking 16 characters as input --> Calling 'ascii_hex64' procedure -->
;converting to hexadecimal numbers --> storing in the array named hex
next1:                 ; Label for next iteration
    push rsi           ;pusing rsi in stack so that its value doesn't get lost
    push rcx            ;pushing rcx in stack so that its value does not get lost
    io 0,0,num,17       ;calling enter macro to input num
    call ascii_hex64    ;calling procedure to convert ascii value to hex
    pop rcx             ;popping rcx from stack
    pop rsi             ;popping rsi from stack
    mov [rsi],rbx       ;assigning the value of rbx register to current index
    add rsi,8           ;increment  rsi by 8
    loop next1          ;decrement value of rcx by 1 and going back to label next1

    mov rsi, hexnum    ; Reset pointer to the start of the array
    mov rcx, 5         ; Reset the counter for 5 output iterations
   
    ; loop for converting hex to ascii
   
next2:                 ;  Label for next iteration
    mov rbx,[rsi]       ; storing the value of rsi to rbx
    push rsi           ;pusing rsi in stack so that its value doesn't get lost
    push rcx           ;pushing rcx in stack so that its value does not get lost
    call hex_ascii64   ;calling procedure to convert hex to ascii
    pop rcx              ;popping rcx from stack
    pop rsi              ;popping rsi from stack
    add rsi,8           ;increment  rsi by 8
    loop next2          ;decrement value of rcx by 1 and going back to label next1
   
    mov rax,60         ; Exit system call
    mov rdi,0
    syscall
   
ascii_hex64:
    mov rdi, num        ; Moving num to rdi for traversing
    mov rax, 0          ; Clearing rax register to clear garbage value
    mov rbx, 0          ; Clearing rbx register to clear garbage value
    mov rcx, 16         ; Setting rcx register to 16 --> loop will run 16 times

next:
    ROL rbx, 4          ; Rotating rbx to left by 4-bits
    mov al, [rdi]       ; Moving character at rdi to al register for processing

    ; --- Checking for Invalid Hexadecimals ---
    cmp al, 29H         ; Compare value in al with 29H
    jbe err             ; If value <= 29H, jump to err label (error handling)
   
    cmp al, 40H         ; Compare value in al with 40H
    je err              ; If value == 40H, jump to err label (error handling)
   
    cmp al, 67H         ; Compare value at al with 67H
    jge err             ; If value >= 67H, jump to err label (error handling)
   
    cmp al, 47H         ; Compare value at al with 47H
    jge check_further   ; If value >= 47H, jump to check_further
    jmp operations      ; If no error conditions are true, jump to operations

check_further:
    cmp al, 60H         ; Compare value at al with 60H
    jbe err             ; If value <= 60H, jump to err label (error handling)

    ; --- Operation on Valid Hexadecimals ---
operations:
    cmp al, 39H         ; Compare value at al with 39H
    jbe sub30H          ; If value <= 39H (digit 0-9 entered) --> jump to sub30H
   
    cmp al, 46H         ; Compare value at al with 46H
    jbe sub7H           ; If value <= 46H (A-F entered) --> jump to sub30H
   
    sub al, 20H         ; If both conditions not true, subtract 20H from value

sub7H:
    sub al, 7H          ; Subtract 7H from the value at al

sub30H:
    sub al, 30H         ; Subtract 30H from the value at al
    jmp skip            ; Skip the error handling part

err:
    io 1,1,error_msg, error_msg_len ; Print the error message
    io 1,1,newline, 1
    mov rax, 60         ; Exit from the program
    mov rdi, 1
    syscall

skip:
    add bl, al          ; Add al to bl as final hex value is stored in rbx
    inc rdi             ; Increment rdi to point to next element of num array
    loop next           ; Jump back for next iteration if counter is not zero
    ret                 ; Return from the procedure

hex_ascii64:
    mov rdi,temp     ;move temp array to rdi pointer for transversing
    mov rcx,16      ;give counter register value 16
   
    nextnum2:
        rol rbx,4    ;rotate rbx to left by 4 bit
        mov al,bl   ;bl to al (operation performed won,t alter other bits)
        and al,0fh  ;process lower nibble only -->rest bits to 0
        cmp al,9    ;compare value at al with 9
        jbe add30h  ; if value <=9 (0<=value<=9)  jump to add 30h
        add al,7h   ;add 7h to all register
    add30h:
        add al,30h   ;add 30h to al register
    mov [rdi],al ; assign the value at al to rdi(pointer to temp)
    inc rdi   ;increment rdi
    loop nextnum2
    io 1,1,temp,16
    io 1,1,newline,1
    ret
