    .section .rodata
    .balign 8
    .global a_user_start, a_user_end
a_user_start:
    .incbin "a-user.bin"
a_user_end:
