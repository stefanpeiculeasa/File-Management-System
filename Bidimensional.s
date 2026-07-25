.data
    memory: .space 1048576
    read_fmt: .asciz "%ld"
    add_output_format: .asciz "%d: ((%d, %d), (%d, %d))\n"
    get_output_format: .asciz "((%d, %d), (%d, %d))\n"
    read_buffer: .space 4
    concrete_fd: .space 128
    concrete_size: .long 1024
    concrete_buffer: .space 1024
    concrete_path_size: .space 4
    filestat: .space 96
    defrag_last: .space 4
    defrag_last2: .space 4
    nr_op: .space 4
    nr_add: .space 4
    id: .space 4
    start: .space 4
    end: .space 4
    def_flag: .long 0
    def_flag2: .long 0
    newline: .asciz "\n"
    size: .space 4
    blocks: .space 4
    id_defrag: .space 4
    defrag_begin: .space 4
    newline_enabled: .long 0
    asha: .long 0
    counter: .long 0
    delete_found: .long 0
    current_folders: .long 0
    current_folders_array: .space 8000

.text

zero_loop:
    movb $0, (%edi)
    inc %edi
    dec %ecx
    cmp $0, %ecx
    jne zero_loop
    ret

breakp:
    ret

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

return:
    ret

read:
    pushl $read_buffer
    pushl $read_fmt
    call scanf
    addl $8, %esp
    movl read_buffer, %eax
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

# ###### ADD ####### #

print_add:
    push %eax
    mov %ebx, id
    sub $memory, %edi
    mov %edi, %eax
    xor %edx, %edx
    mov $1024, %ecx
    div %ecx
    mov %eax, start
    popl %eax
    add %eax, %edx
    mov %edx, end
    decl end
    pushl end
    pushl start
    subl %eax, %edx
    pushl %edx
    pushl start
    pushl id
    pushl $add_output_format
    call printf
    addl $24, %esp

    pushl $0
    call fflush
    popl %ebx
    ret

handle_add:
    call read
    mov %eax, nr_add
    mov $current_folders_array, %esi
    mov %esi, defrag_begin
    call add_loop
    call modify_current_folders
    call add_newline
    decl nr_op
    jmp main_loop

fill_loop:
    movb %bl, (%edi)
    inc %edi
    dec %eax
    jnz fill_loop
    ret

add_loop:
    call read
    mov %eax, %ebx
    call read

    cmp $8192, %eax
    jg invalid_space

    xor %edx, %edx
    movl $8, %ecx
    div %ecx

    cmp $0, %edx
    je no_increment

    inc %eax
    pushl %eax
    pushl %ebx
    mov %eax, %ecx
    mov %ebx, id
    call find_space
    pop %ebx
    pop %eax
    cmpl $-1, %edi
    je invalid_space
    call inc_edi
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

inc_edi:
    cmpb $0, (%edi)
    jne inc_ret
    ret

inc_ret:
    inc %edi
    ret

no_increment:
    pushl %eax
    pushl %ebx
    mov %eax, %ecx
    mov %ebx, id
    call find_space
    pop %ebx
    pop %eax
    cmpl $-1, %edi
    je invalid_space
    call inc_edi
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

find_space:
    movl $0, %eax
    movl $0, %ebx
    lea memory, %edi
    lea memory, %esi
    addl $1048576, %esi
    movl $0, %edx
    call search_loop
    ret

search_loop:
    cmp %esi, %edi
    je not_found
    pushl %esi
    pushl %edx
    movl %edi, %esi         
    subl $memory, %esi
    movl %esi, %eax
    xor %edx, %edx

    pushl %ecx
    movl $1024, %ecx
    div %ecx
    popl %ecx

    cmp $1024 ,%ecx
    je zero_start

    popl %edx 
    popl %esi
    cmp %eax, %edx
    jne reset_counter

    cmpb $0, (%edi)
    jne not_zero
    inc %ebx
    cmp %ebx, %ecx
    je found
    inc %edi
    jmp search_loop

zero_start:
    cmp $0, %edx
    je zero_start2
    addl $8, %esp
    jmp not_zero

zero_start2:
    addl $8, %esp
    cmpb $0, (%edi)
    je return
    jmp not_zero

reset_counter:
    movl $0, %ebx
    movl %eax, %edx
    jmp not_zero

not_zero:
    movl $0, %ebx
    inc %edi
    jmp search_loop

found:
    subl %ecx, %edi
    ret

not_found:
    xor %edi, %edi
    dec %edi
    ret

invalid_space:
    pushl $0
    pushl $0
    pushl $0
    pushl $0
    pushl %ebx
    pushl $add_output_format
    call printf
    addl $24, %esp
    pushl $0
    call fflush
    addl $4, %esp
    decl nr_add
    jz return
    jmp add_loop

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
    je return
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
    mov $1048576, %edx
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

handle_get_with_read:
    call read
    jmp handle_get

handle_get:
    lea memory, %edi
    mov %eax, %ecx
    mov $-1, %eax
    xor %ebx, %ebx
    mov $1048576, %edx
    call find_sequence
    
    mov %ebx, size
    sub %eax, size

    mov $1024, %ecx
    xor %edx, %edx
    div %ecx

    mov %eax, start
    addl size, %edx
    mov %edx, end
    call end_zero

    call decide_end_2

    pushl end
    pushl start
    movl size, %eax
    subl %eax, end
    pushl end
    pushl start
    pushl $get_output_format
    call printf
    addl $24, %esp

    pushl $0
    call fflush
    popl %ebx
    
    call add_newline
    decl nr_op
    jmp main_loop

end_zero:
    cmpb $0, end
    je return
    jmp end_zero2

end_zero2:
    decl end
    ret

decide_end_2:
    cmpl $1024, end
    je decide_end22
    ret

decide_end22:
    decl end
    ret

find_sequence:
    pushl %eax
    movb (%edi), %al
    cmpb %cl, %al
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


# ###### DELETE ####### #
handle_delete:
    call read
    movl $1048576, %ecx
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
    cmpl $0, delete_found
    jne inc_current_delete
    ret

inc_current_delete:
    decl current_folders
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
    cmp $0, %esi
    je return
    mov (%edi), %eax
    cmp $0, %eax
    je skip_element

    call delete_get
    jmp skip_element2

skip_element:
    addl $8, %edi
    jmp delete_print_loop

skip_element2:
    addl $8, %edi
    dec %esi
    jnz delete_print_loop
    ret

delete_get:
    pushl %edi
    pushl %esi
    lea memory, %edi
    mov %eax, %ecx
    mov %ecx, id
    mov $-1, %eax
    xor %ebx, %ebx
    mov $1048576, %edx
    call find_sequence
    mov %ebx, size
    sub %eax, size

    mov $1024, %ecx
    xor %edx, %edx
    div %ecx

    mov %eax, start
    addl size, %edx
    mov %edx, end
    decl end

    pushl end
    pushl start
    movl size, %eax
    subl %eax, end
    pushl end
    pushl start
    pushl id
    pushl $add_output_format
    call printf
    addl $24, %esp

    pushl $0
    call fflush
    addl $4, %esp
    popl %esi
    popl %edi
    ret

handle_defrag:
    lea memory, %edi
    mov $1048576, %ecx
    call zero_loop

    movl $0, counter
    mov $current_folders_array, %edi
    mov current_folders, %esi
    call defrag_add_loop

    call modify_current_folders
    call add_newline
    decl nr_op
    jmp main_loop

defrag_add_loop:
    cmp $0, %esi
    je defrag_return
    pushl %edi
    cmpl $0, (%edi)
    je defrag_edi_asha
    mov (%edi), %eax
    mov %eax, id_defrag
    mov 4(%edi), %eax
    mov %eax, blocks

    mov blocks, %ecx
    pushl %esi
    call defrag_find_space
    call inc_edi
    mov %edi, defrag_begin
    popl %esi

    mov id_defrag, %ebx
    mov blocks, %eax
    call print_add

    mov id_defrag, %ebx
    mov defrag_begin, %edi
    mov blocks, %eax
    call fill_loop

    popl %edi
    addl $8, %edi
    dec %esi
    jmp defrag_add_loop

defrag_edi_asha:
    incl counter
    addl $8, %edi
    jmp defrag_add_loop

defrag_return:
    xor %edx, %edx
    mov $4, %eax
    mov counter, %ecx
    mul %ecx
    addl %eax, %esp
    ret

defrag_find_space:
    movl $0, %eax
    movl $0, %ebx
    lea memory, %edi
    movl $memory, %esi
    addl $1048576, %esi
    movl $0, %edx
    movl $0, defrag_last
    call defrag_search_loop
    ret

defrag_search_loop:
    cmp %esi, %edi
    je defrag_not_found
    pushl %esi
    pushl %edx
    movl %edi, %esi         
    subl $memory, %esi
    movl %esi, %eax
    xor %edx, %edx

    pushl %ecx
    movl $1024, %ecx
    div %ecx
    popl %ecx

    cmp $1024 ,%ecx
    je defrag_zero_start

    popl %edx
    popl %esi
    cmp %eax, %edx
    jne defrag_reset_counter

    cmpb $0, (%edi)
    jne defrag_not_zero
    inc %ebx
    cmp %ebx, %ecx
    je defrag_found
    inc %edi
    jmp defrag_search_loop

defrag_zero_start:
    cmp $0, %edx
    je defrag_zero_start2
    addl $8, %esp
    jmp defrag_not_zero

defrag_zero_start2:
    addl $8, %esp
    cmpb $0, (%edi)
    je return
    jmp defrag_not_zero

defrag_reset_counter:
    movl $0, %ebx
    movl %eax, %edx
    xor %ebx, %ebx
    inc %edi
    jmp defrag_search_loop

defrag_not_zero:
    movl (%edi), %ebx
    movl %ebx, defrag_last
    xor %ebx, %ebx
    inc %edi
    jmp defrag_search_loop

defrag_found:
    movl 12(%esp), %eax
    subl $8, %eax
    movl (%eax), %eax
    movl %eax, defrag_last2

    cmp $0, defrag_last
    jne defrag_found2
    subl %ecx, %edi
    ret

defrag_not_found:
    xor %edi, %edi
    dec %edi
    ret

defrag_found2:
    movl defrag_last, %eax
    cmp %eax, defrag_last2
    jne defrag_reset_counter

    subl %ecx, %edi
    ret

exit:
    pushl $0
    call fflush
    popl %eax

    movl $1, %eax
    movl $0, %ebx
    int $0200

.global main

main:
    call read
    mov %eax, nr_op
    call main_loop
    call exit
