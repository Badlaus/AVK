	.file	"asm_bench.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"%llu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB24:
	.cfi_startproc
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movl	$1000000, %ebp
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	xorl	%ebx, %ebx
	subq	$24, %rsp
	.cfi_def_cfa_offset 48
	cmpl	$1, %edi
	jg	.L23
.L2:
	xorl	%eax, %eax
	movl	$3, %esi
	.p2align 4
	.p2align 3
.L6:
#APP
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
# 9 "asm_bench.c" 1
	imul %rsi, %rsi
# 0 "" 2
#NO_APP
	addq	$1, %rax
	cmpq	%rax, %rbp
	jg	.L6
	subl	$1, %ebx
	je	.L8
.L10:
	xorl	%ebx, %ebx
	movl	$8, %r10d
	movl	$7, %r11d
	movl	$6, %edx
	movl	$5, %ecx
	movl	$4, %edi
	movl	$1, %eax
	movl	$3, %r8d
	movl	$2, %r9d
	.p2align 4
	.p2align 3
.L11:
#APP
# 18 "asm_bench.c" 1
	imul %rax, %rax
# 0 "" 2
# 19 "asm_bench.c" 1
	imul %r9, %r9
# 0 "" 2
# 20 "asm_bench.c" 1
	imul %r8, %r8
# 0 "" 2
# 21 "asm_bench.c" 1
	imul %rdi, %rdi
# 0 "" 2
# 22 "asm_bench.c" 1
	imul %rcx, %rcx
# 0 "" 2
# 23 "asm_bench.c" 1
	imul %rdx, %rdx
# 0 "" 2
# 24 "asm_bench.c" 1
	imul %r11, %r11
# 0 "" 2
# 25 "asm_bench.c" 1
	imul %r10, %r10
# 0 "" 2
# 26 "asm_bench.c" 1
	imul %rax, %rax
# 0 "" 2
# 27 "asm_bench.c" 1
	imul %r9, %r9
# 0 "" 2
# 28 "asm_bench.c" 1
	imul %r8, %r8
# 0 "" 2
# 29 "asm_bench.c" 1
	imul %rdi, %rdi
# 0 "" 2
# 30 "asm_bench.c" 1
	imul %rcx, %rcx
# 0 "" 2
# 31 "asm_bench.c" 1
	imul %rdx, %rdx
# 0 "" 2
# 32 "asm_bench.c" 1
	imul %r11, %r11
# 0 "" 2
# 33 "asm_bench.c" 1
	imul %r10, %r10
# 0 "" 2
#NO_APP
	addq	$1, %rbx
	cmpq	%rbx, %rbp
	jne	.L11
.L9:
	xorq	%rsi, %rax
	xorq	%r9, %rax
	xorq	%r8, %rax
	xorq	%rdi, %rax
	xorq	%rcx, %rax
	xorq	%rdx, %rax
	xorq	%r11, %rax
	xorq	%r10, %rax
	movq	%rax, %rsi
.L8:
	leaq	.LC0(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	ret
.L23:
	.cfi_restore_state
	movl	%edi, %ecx
	movq	8(%rsi), %rdi
	movq	%rsi, 8(%rsp)
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%ecx, 4(%rsp)
	call	__isoc23_strtol@PLT
	movq	%rax, %rbp
	cmpl	$2, 4(%rsp)
	jne	.L24
	testq	%rax, %rax
	jg	.L2
.L12:
	movl	$3, %esi
.L15:
	movl	$8, %r10d
	movl	$7, %r11d
	movl	$6, %edx
	movl	$5, %ecx
	movl	$4, %edi
	movl	$3, %r8d
	movl	$2, %r9d
	movl	$1, %eax
	jmp	.L9
.L24:
	movq	8(%rsp), %r8
	movl	$10, %edx
	xorl	%esi, %esi
	movq	16(%r8), %rdi
	call	__isoc23_strtol@PLT
	movl	%eax, %ebx
	cmpl	$2, %eax
	jne	.L25
	xorl	%esi, %esi
	testq	%rbp, %rbp
	jg	.L10
	jmp	.L15
.L25:
	testq	%rbp, %rbp
	jg	.L2
	subl	$1, %eax
	movl	$3, %esi
	je	.L8
	jmp	.L12
	.cfi_endproc
.LFE24:
	.size	main, .-main
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
