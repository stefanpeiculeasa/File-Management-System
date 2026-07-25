.data
    memory: .space 1030
    read_fmt: .asciz "%ld"
    newline: .asciz "\n"
    newline_enabled: .long 0
    delete_found: .long 0
    add_output_format: .asciz "%d: (%d, %d)\n"
    get_output_format: .asciz "(%d, %d)\n"
    read_buffer: .space 4
    nr_op: .space 4
    nr_add: .space 4
    id: .space 4
    start: .space 4
    end: .space 4
    def_flag: .long 0
    def_flag2: .long 0
    current_folders: .long 0
    current_folders_copy: .long 0
    current_folders_array: .space 8000

.text

add_newline:
    cmpl $0, newline_enabled
    je return
    pushl $newline
    call printf
    addl $4, %esp
    pushl $0
    call fflush
    addl $4, %esp
    ret

main_loop:
    cmpl $0, nr_op
    je exit
    call read
    cmp $1, %eax
    je handle_add
    cmp $2, %eax
    je handle_get_with_read
    cmp $3, %eax
    je handle_delete
    cmp $4, %eax
    je handle_defrag
    jmp main_loop

modify_current_folders:
    lea current_folders_array, %edi
    mov $8000, %ecx
    call zero_loop

    lea memory, %edi
    lea current_folders_array, %esi
    mov current_folders, %ecx
    mov $-1, %eax  
    jmp modify_loop

modify_loop:
    cmp $0, %ecx
    jle return
    cmpb $0, (%edi)
    je modify_zero
    cmp %al, (%edi)
    jne not_equal
    inc %edi
    jmp modify_loop

not_equal:
    pushl %ecx
    pushl %edi
    movb (%edi), %al
    movzx %al, %eax
    mov %eax, (%esi)

    movb (%edi), %cl
    mov $-1, %eax
    xor %ebx, %ebx
    mov $1024, %edx
    call find_sequence
    subl %eax, %ebx
    inc %ebx
    mov %ebx, 4(%esi)

    popl %edi
    movb (%edi), %al
    addl $8, %esi
    inc %edi
    popl %ecx
    dec %ecx
    jmp modify_loop

modify_zero:
    inc %edi
    jmp modify_loop

return:
    ret

read:
    pushl $read_buffer
    pushl $read_fmt
    call scanf
    addl $8, %esp
    movl read_buffer, %eax
    ret

zero_loop:
    movb $0, (%edi)
    inc %edi
    dec %ecx
    cmp $0, %ecx
    jne zero_loop
    ret

find_space:
    movl $0, %eax
    movl $0, %ebx
    lea memory, %edi
    movl $memory, %esi
    addl $1024, %esi
    call search_loop
    ret

search_loop:
    cmpl %esi, %edi
    je not_found
    cmpb $0, (%edi)
    jne not_zero
    inc %ebx
    cmp %ecx, %ebx
    je found
    inc %edi
    jmp search_loop

not_zero:
    movl $0, %ebx
    inc %edi
    jmp search_loop

found:
    sub %ecx, %edi
    inc %edi
    ret

not_found:
    movl $0, %edi
    ret

fill_loop:
    movb %bl, (%edi)
    inc %edi
    dec %eax
    jnz fill_loop
    ret

print_add:
    mov %ebx, id
    lea memory, %ecx
    sub %ecx, %edi
    mov %edi, start
    add %eax, %edi
    mov %edi, end
    decl end
    pushl end
    pushl start
    pushl id
    pushl $add_output_format
    call printf
    addl $16, %esp
    pushl $0
    call fflush
    popl %ebx
    ret

add_loop:
    call read
    mov %eax, %ebx
    call read
    xor %edx, %edx
    movl $8, %ecx
    div %ecx

    cmp $0, %edx
    je no_increment

    inc %eax
    pushl %eax
    pushl %ebx
    mov %eax, %ecx
    call find_space
    cmpl $0, %edi
    je invalid_space
    pop %ebx
    pop %eax

    pushl %eax
    pushl %ebx
    pushl %edi

    call print_add

    popl %edi
    popl %ebx
    popl %eax

    incl current_folders
    call fill_loop
    decl nr_add
    jz return
    jmp add_loop

invalid_space:
    mov (%esp), %ebx
    movzx %bl, %ebx
    addl $8, %esp
    pushl $0
    pushl $0
    pushl %ebx
    pushl $add_output_format
    call printf
    addl $16, %esp
    pushl $0
    call fflush
    addl $4, %esp
    decl nr_add
    jz return
    jmp add_loop

no_increment:
    pushl %eax
    pushl %ebx
    mov %eax, %ecx
    call find_space
    cmp $0, %edi
    je invalid_space
    pop %ebx
    pop %eax

    pushl %eax
    pushl %ebx
    pushl %edi

    call print_add

    popl %edi
    popl %ebx
    popl %eax

    incl current_folders
    call fill_loop
    decl nr_add
    jz return
    jmp add_loop

handle_add:
    call read
    mov %eax, nr_add
    call add_loop

    call modify_current_folders

    call add_newline
    decl nr_op
    jmp main_loop

breakp:
    ret

handle_get_with_read:
    call read
    jmp handle_get

handle_get:
    lea memory, %edi
    mov %eax, %ecx
    mov $-1, %eax
    xor %ebx, %ebx
    mov $1024, %edx
    call find_sequence
    dec %eax
    dec %ebx
    call end_zero
    pushl %ebx
    pushl %eax
    pushl $get_output_format
    call printf
    popl %ebx
    popl %eax
    popl %ebx
    pushl $0
    call fflush
    popl %ebx
    
    call add_newline
    decl nr_op
    jmp main_loop

end_zero:
    cmp $-1, %ebx
    je inc_end
    ret

inc_end:
    inc %ebx
    inc %eax
    ret

find_sequence:
    pushl %eax
    mov (%edi), %al
    cmp %cl, %al
    popl %eax
    jne not_match

    cmp $-1, %eax
    jne check_end
    mov %edi, %eax

check_end:
    mov %edi, %ebx
    jmp advance

not_match:
    cmp $-1, %eax
    je advance
    jmp end_sequence

advance:
    inc %edi
    dec %edx
    cmp $0, %edx
    jz end_sequence
    jnz find_sequence

end_sequence:
    cmp $-1, %eax
    jne adjust_indices
    xor %eax, %eax
    xor %ebx, %ebx
    jmp return

adjust_indices:
    movl $memory, %edx
    sub %edx, %eax
    sub %edx, %ebx
    inc %eax
    inc %ebx
    ret


# DELETE

delete_get:
    pushl %edi
    pushl %eax
    pushl %ecx
    pushl %ebx
    lea memory, %edi
    mov %eax, %ecx
    mov $-1, %eax
    xor %ebx, %ebx
    mov $1024, %edx
    call find_sequence
    dec %eax
    dec %ebx
    call converter
    pushl %ebx
    pushl %eax
    pushl %ecx
    pushl $add_output_format
    call printf
    addl $16, %esp
    pushl $0
    call fflush
    addl $8, %esp
    popl %ecx
    popl %eax
    popl %edi
    ret

converter:
    cmpl $-1, %eax
    je apply_convert
    ret

apply_convert:
    xor %eax, %eax
    xor %ebx, %ebx
    ret

handle_delete:
    call read
    movl $1024, %ecx
    lea memory, %edi
    movl $0, delete_found
    call delete_loop

    call decide_found

    call modify_current_folders

    mov $current_folders_array, %edi
    mov current_folders, %esi
    call delete_print_loop
    
    call add_newline
    decl nr_op
    jmp main_loop

decide_found:
    cmp $0, delete_found
    jne inc_current_delete
    ret

inc_current_delete:
    dec current_folders
    ret

delete_loop:
    cmp $0, %ecx
    je return
    cmp %al, (%edi)
    je apply_delete
    inc %edi
    dec %ecx
    jmp delete_loop

apply_delete:
    movl $1, delete_found
    movb $0, (%edi)
    inc %edi
    dec %ecx
    jmp delete_loop

delete_print_loop:
    mov (%edi), %eax
    cmp $0, %eax
    je skip_element

    call delete_get

skip_element:
    dec %esi
    addl $8, %edi
    cmp $-1, %esi
    jnz delete_print_loop

    ret

# DEFRAG
handle_defrag:
    lea memory, %edi
    movl $1024, %ecx
    xor %edx, %edx
    movl $0, def_flag
    call defrag_loop
    cmpl $1, def_flag
    je handle_defrag

    call modify_current_folders

    lea current_folders_array, %edi
    mov $8000, %ecx
    mov current_folders, %esi

    call delete_print_loop

    call add_newline
    decl nr_op
    jmp main_loop

check_if_zero:
    movl $0, def_flag2
    lea memory, %edi
    movl $1024, %ecx
    jmp check_if_zero_loop

check_if_zero_loop:
    movb (%edi), %al
    cmpb $0, %al
    jnz not_zero_defrag
    
    movb 1(%edi), %bl
    cmpb $0, %bl
    jz not_zero_defrag
    
    movl %edi, def_flag2
    ret

not_zero_defrag:
    inc %edi
    dec %ecx
    jnz check_if_zero_loop
    ret

defrag_loop:
    call check_if_zero
    cmpl $0, def_flag2
    je return
    mov $memory ,%ecx
    addl $1024, %ecx
    subl def_flag2, %ecx

    call swap_elements
    
    jmp defrag_loop

swap_elements:
    mov def_flag2, %edi
    jmp swap_loop

swap_loop:
    movb (%edi), %al
    movb 1(%edi), %bl
    movb %bl, (%edi)
    movb %al, 1(%edi)
    inc %edi
    dec %ecx
    jnz swap_loop
    ret

exit:
    pushl $0
    call fflush
    popl %eax

    mov $1, %eax
    xor %ebx, %ebx
    int $0x80

.global main

main:
    mov $memory, %edi
    mov $1024, %ecx
    call zero_loop
    call read
    movl %eax, nr_op
    call main_loop
    call exit