%macro io 4
    mov rax,%1
    mov rdi,%2
    mov rsi,%3
    mov rdx,%4
    syscall
%endmacro

section .data      
    hexnum dq 123456789, 9876543210, 0xABCDEF1234567890, 0xFFFFFFFFFFFFFFFF, 0x0000000000000000, 0x1234567890ABCDEF, 0xDEADBEEFDEADBEEF

    msg_pcnt db "Positive Numbers: "
    msg_pcnt_len equ $-msg_pcnt
    msg_ncnt db "Negative Numbers: "
    msg_ncnt_len equ $-msg_ncnt
    
    newline db 10

section .bss
    num resb 17
    temp resb 16
    pcnt resb 1
    ncnt resb 1

section .text
global _start  
_start:        
      
    mov rsi,hexnum  
    mov rcx,7         

    next1:                 
      mov rax,[rsi]
      bt rax,63
      jc ncount
      inc byte[pcnt]
      jmp skip

    ncount:
      inc byte[ncnt]

    skip:
      add rsi,8
      loop next1

    io 1,1,msg_pcnt,msg_pcnt_len
    mov al, byte [pcnt]
    add al, 30h
    mov byte [temp], al
    io 1,1,temp,1
    io 1,1,newline,1
    
    io 1,1,msg_ncnt,msg_ncnt_len
    mov al, byte [ncnt]
    add al, 30h
    mov byte [temp], al
    io 1,1,temp,1
    io 1,1,newline,1
    
    mov rax, 60
    mov rdi, 0
    syscall
    

byte_ascii:
    mov rdi,temp
    mov rcx,16
   
    nextnum2:
        rol rbx,4
        mov al,bl
        and al,0fh
        cmp al,9
        jbe add30h
        add al,7h
    add30h:
        add al,30h
    mov [rdi],al
    inc rdi
    loop nextnum2
    io 1,1,temp,16
    io 1,1,newline,1
    ret
