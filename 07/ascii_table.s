	.file	"ascii_table.c"
	.text
	.p2align 4
	.globl	count_compare
	.type	count_compare, @function
count_compare:
.LFB13:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.L4
	addq	%rdi, %rsi
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.L3:
	movzbl	(%rdi), %eax
	subl	$97, %eax
	cmpb	$25, %al
	setbe	%al
	addq	$1, %rdi
	movzbl	%al, %eax
	addq	%rax, %rdx
	cmpq	%rdi, %rsi
	jne	.L3
	movq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L4:
	xorl	%edx, %edx
	movq	%rdx, %rax
	ret
	.cfi_endproc
.LFE13:
	.size	count_compare, .-count_compare
	.p2align 4
	.globl	count_table
	.type	count_table, @function
count_table:
.LFB14:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.L10
	addq	%rdi, %rsi
	xorl	%eax, %eax
	leaq	table(%rip), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L9:
	movzbl	(%rdi), %edx
	addq	$1, %rdi
	movzbl	(%rcx,%rdx), %edx
	addq	%rdx, %rax
	cmpq	%rdi, %rsi
	jne	.L9
	ret
	.p2align 4,,10
	.p2align 3
.L10:
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE14:
	.size	count_table, .-count_table
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"ascii_table.c"
.LC1:
	.string	"count_table(a, N) == expected"
.LC2:
	.string	"compare"
.LC3:
	.string	"table"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC4:
	.string	"version,run,ns_per_element,checksum"
	.section	.rodata.str1.1
.LC6:
	.string	"sink == expected"
.LC9:
	.string	"%s,%d,%.9f,%llu\n"
	.section	.text.unlikely,"ax",@progbits
.LCOLDB10:
	.section	.text.startup,"ax",@progbits
.LHOTB10:
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB15:
	.cfi_startproc
	subq	$152, %rsp
	.cfi_def_cfa_offset 160
	movq	%fs:40, %rdi
	movq	%rdi, 88(%rsp)
	movl	$1000000, %edi
	call	malloc@PLT
	testq	%rax, %rax
	je	.L24
	movq	%r12, 120(%rsp)
	movl	$12345, %edi
	.cfi_offset 12, -40
	movq	%rax, %r12
	movq	%rbx, 104(%rsp)
	.cfi_offset 3, -56
	leaq	1000000(%r12), %rbx
	movq	%rbp, 112(%rsp)
	.cfi_offset 6, -48
	movq	%r12, %rbp
	movq	%r13, 128(%rsp)
	movq	%r14, 136(%rsp)
	movq	%r15, 144(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	srand@PLT
	.p2align 4
	.p2align 3
.L14:
	call	rand@PLT
	addq	$1, %rbp
	cltd
	shrl	$24, %edx
	addl	%edx, %eax
	movzbl	%al, %eax
	subl	%edx, %eax
	movb	%al, -1(%rbp)
	cmpq	%rbx, %rbp
	jne	.L14
	leaq	256+table(%rip), %rsi
	movl	$-97, %ecx
	leaq	-256(%rsi), %rax
	subl	%eax, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L15:
	leal	(%rcx,%rax), %edx
	cmpl	$25, %edx
	setbe	(%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L15
	movl	$1000000, %esi
	movq	%r12, %rdi
	call	count_compare
	movl	$1000000, %esi
	movq	%r12, %rdi
	movq	%rax, %rbx
	movq	%rax, 24(%rsp)
	call	count_table
	cmpq	%rbx, %rax
	jne	.L28
	leaq	count_compare(%rip), %rax
	leaq	.LC4(%rip), %rdi
	xorl	%r15d, %r15d
	movq	%rax, 48(%rsp)
	leaq	count_table(%rip), %rax
	leaq	count_compare(%rip), %rbp
	movq	%rax, 56(%rsp)
	leaq	.LC2(%rip), %rax
	movq	%rax, 64(%rsp)
	leaq	.LC3(%rip), %rax
	movq	%rax, 72(%rsp)
	call	puts@PLT
.L17:
	movl	%r15d, %eax
	xorl	%r13d, %r13d
	leal	1(%r15), %r14d
	andl	$1, %eax
	movl	%eax, 20(%rsp)
.L22:
	movl	20(%rsp), %eax
	movl	$1000000, %esi
	movq	%r12, %rdi
	movl	$50, %ebx
	xorl	%r13d, %eax
	movl	%eax, 16(%rsp)
	call	*%rbp
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	movq	%rax, sink(%rip)
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	cvtsi2sdq	40(%rsp), %xmm0
	pxor	%xmm1, %xmm1
	mulsd	.LC5(%rip), %xmm0
	cvtsi2sdq	32(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L18:
	movl	$1000000, %esi
	movq	%r12, %rdi
	call	*%rbp
	movq	%rax, sink(%rip)
	subl	$1, %ebx
	jne	.L18
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	cvtsi2sdq	40(%rsp), %xmm0
	movq	24(%rsp), %rax
	mulsd	.LC5(%rip), %xmm0
	cmpq	%rax, sink(%rip)
	pxor	%xmm1, %xmm1
	cvtsi2sdq	32(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	subsd	8(%rsp), %xmm0
	jne	.L29
	movl	16(%rsp), %eax
	movq	sink(%rip), %rcx
	movl	%r14d, %edx
	leaq	.LC9(%rip), %rdi
	mulsd	.LC7(%rip), %xmm0
	movq	64(%rsp,%rax,8), %rsi
	movl	$1, %eax
	divsd	.LC8(%rip), %xmm0
	call	printf@PLT
	cmpl	$1, %r13d
	jne	.L20
	cmpl	$7, %r14d
	je	.L21
	movl	%r14d, %eax
	movl	%r14d, %r15d
	andl	$1, %eax
	movq	48(%rsp,%rax,8), %rbp
	jmp	.L17
.L20:
	movl	%r15d, %eax
	movl	$1, %r13d
	notl	%eax
	andl	$1, %eax
	movq	48(%rsp,%rax,8), %rbp
	jmp	.L22
.L21:
	movq	%r12, %rdi
	call	free@PLT
	movq	104(%rsp), %rbx
	.cfi_restore 3
	xorl	%eax, %eax
	movq	112(%rsp), %rbp
	.cfi_restore 6
	movq	120(%rsp), %r12
	.cfi_restore 12
	movq	128(%rsp), %r13
	.cfi_restore 13
	movq	136(%rsp), %r14
	.cfi_restore 14
	movq	144(%rsp), %r15
	.cfi_restore 15
.L12:
	movq	88(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L31
	addq	$152, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L24:
	.cfi_restore_state
	movl	$1, %eax
	jmp	.L12
.L31:
	movq	%rbx, 104(%rsp)
	movq	%rbp, 112(%rsp)
	movq	%r12, 120(%rsp)
	movq	%r13, 128(%rsp)
	movq	%r14, 136(%rsp)
	movq	%r15, 144(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	main.cold, @function
main.cold:
.LFSB15:
.L29:
	.cfi_def_cfa_offset 160
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$92, %edx
	leaq	.LC0(%rip), %rsi
	leaq	.LC6(%rip), %rdi
	call	__assert_fail@PLT
.L28:
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$66, %edx
	leaq	.LC0(%rip), %rsi
	leaq	.LC1(%rip), %rdi
	call	__assert_fail@PLT
	.cfi_endproc
.LFE15:
	.section	.text.startup
	.size	main, .-main
	.section	.text.unlikely
	.size	main.cold, .-main.cold
.LCOLDE10:
	.section	.text.startup
.LHOTE10:
	.section	.rodata
	.type	__PRETTY_FUNCTION__.0, @object
	.size	__PRETTY_FUNCTION__.0, 5
__PRETTY_FUNCTION__.0:
	.string	"main"
	.local	sink
	.comm	sink,8,8
	.local	table
	.comm	table,256,32
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC5:
	.long	-400107883
	.long	1041313291
	.align 8
.LC7:
	.long	0
	.long	1104006501
	.align 8
.LC8:
	.long	0
	.long	1099421572
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
