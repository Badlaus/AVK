	.file	"order_split.c"
	.text
	.p2align 4
	.globl	process_branchy
	.type	process_branchy, @function
process_branchy:
.LFB13:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.L6
	leaq	(%rdi,%rsi,8), %rcx
	xorl	%eax, %eax
	xorl	%esi, %esi
	jmp	.L5
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L9:
	addq	$8, %rdi
	addq	%rdx, %rsi
	cmpq	%rcx, %rdi
	je	.L2
.L5:
	movl	(%rdi), %r8d
	movslq	4(%rdi), %rdx
	testl	%r8d, %r8d
	jne	.L9
	addq	$8, %rdi
	addq	%rdx, %rax
	cmpq	%rcx, %rdi
	jne	.L5
.L2:
	movq	%rax, %rdx
	movq	%rsi, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L6:
	xorl	%eax, %eax
	movq	%rax, %rdx
	movq	%rsi, %rax
	ret
	.cfi_endproc
.LFE13:
	.size	process_branchy, .-process_branchy
	.p2align 4
	.globl	process_split
	.type	process_split, @function
process_split:
.LFB14:
	.cfi_startproc
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.L18
	leaq	(%rdi,%rsi,8), %r9
	xorl	%eax, %eax
	xorl	%esi, %esi
	jmp	.L14
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L29:
	addq	$8, %rdi
	movl	%r8d, (%rdx,%rsi,4)
	addq	$1, %rsi
	cmpq	%r9, %rdi
	je	.L28
.L14:
	movl	(%rdi), %r10d
	movl	4(%rdi), %r8d
	testl	%r10d, %r10d
	jne	.L29
	addq	$8, %rdi
	movl	%r8d, (%rcx,%rax,4)
	addq	$1, %rax
	cmpq	%r9, %rdi
	jne	.L14
.L28:
	testq	%rsi, %rsi
	je	.L15
	leaq	(%rdx,%rsi,4), %r8
	xorl	%esi, %esi
	.p2align 4
	.p2align 4
	.p2align 3
.L16:
	movslq	(%rdx), %rdi
	addq	$4, %rdx
	addq	%rdi, %rsi
	cmpq	%r8, %rdx
	jne	.L16
.L15:
	testq	%rax, %rax
	je	.L11
	leaq	(%rcx,%rax,4), %rdi
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L17:
	movslq	(%rcx), %rdx
	addq	$4, %rcx
	addq	%rdx, %rax
	cmpq	%rcx, %rdi
	jne	.L17
.L11:
	movq	%rax, %rdx
	movq	%rsi, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L18:
	xorl	%esi, %esi
	movq	%rax, %rdx
	movq	%rsi, %rax
	ret
	.cfi_endproc
.LFE14:
	.size	process_split, .-process_split
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"branchy"
.LC1:
	.string	"split"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC2:
	.string	"version,run,ns_per_order,buy_total,sell_total"
	.section	.rodata.str1.1
.LC4:
	.string	"order_split.c"
.LC5:
	.string	"sink.buy == expected.buy"
.LC6:
	.string	"sink.sell == expected.sell"
.LC9:
	.string	"%s,%d,%.9f,%llu,%llu\n"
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
	subq	$168, %rsp
	.cfi_def_cfa_offset 176
	movq	%r12, 136(%rsp)
	movq	%r14, 152(%rsp)
	movq	%r15, 160(%rsp)
	movq	%fs:40, %rdi
	movq	%rdi, 104(%rsp)
	movl	$8000000, %edi
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	malloc@PLT
	movl	$4000000, %edi
	movq	%rax, %r12
	call	malloc@PLT
	movl	$4000000, %edi
	movq	%rax, %r14
	call	malloc@PLT
	testq	%r12, %r12
	movq	%rax, %r15
	sete	%al
	testq	%r14, %r14
	sete	%dl
	orb	%dl, %al
	jne	.L43
	testq	%r15, %r15
	je	.L43
	movl	$12345, %edi
	movq	%rbx, 120(%rsp)
	.cfi_offset 3, -56
	leaq	8000000(%r12), %rbx
	movq	%rbp, 128(%rsp)
	.cfi_offset 6, -48
	movq	%r12, %rbp
	movq	%r13, 144(%rsp)
	.cfi_offset 13, -32
	call	srand@PLT
	.p2align 4
	.p2align 3
.L34:
	call	rand@PLT
	addq	$8, %rbp
	movl	%eax, %edx
	shrl	$31, %edx
	addl	%edx, %eax
	andl	$1, %eax
	subl	%edx, %eax
	movl	%eax, -8(%rbp)
	call	rand@PLT
	movslq	%eax, %rdx
	movl	%eax, %ecx
	imulq	$274877907, %rdx, %rdx
	sarl	$31, %ecx
	sarq	$38, %rdx
	subl	%ecx, %edx
	imull	$1000, %edx, %edx
	subl	%edx, %eax
	addl	$1, %eax
	movl	%eax, -4(%rbp)
	cmpq	%rbx, %rbp
	jne	.L34
	movq	%r15, %rcx
	movl	$1000000, %esi
	movq	%r12, %rdi
	movq	%r14, %rdx
	call	process_branchy
	leaq	.LC2(%rip), %rdi
	leaq	process_branchy(%rip), %rbp
	movq	%rax, 24(%rsp)
	leaq	process_branchy(%rip), %rax
	leaq	sink(%rip), %r13
	movq	%rax, 64(%rsp)
	leaq	process_split(%rip), %rax
	movq	%rax, 72(%rsp)
	leaq	.LC0(%rip), %rax
	movq	%rax, 80(%rsp)
	leaq	.LC1(%rip), %rax
	movq	%rdx, 32(%rsp)
	movq	%rax, 88(%rsp)
	call	puts@PLT
	movl	$1, %ecx
	.p2align 4
	.p2align 3
.L35:
	leal	-1(%rcx), %eax
	movl	$0, 4(%rsp)
	andl	$1, %eax
	movl	%ecx, 40(%rsp)
	movl	%eax, 20(%rsp)
	movl	%ecx, %eax
	andl	$1, %eax
	movl	%eax, 44(%rsp)
.L41:
	movl	20(%rsp), %eax
	xorl	4(%rsp), %eax
	movq	%r15, %rcx
	movl	$1000000, %esi
	movq	%r12, %rdi
	movl	%eax, 16(%rsp)
	movq	%r14, %rdx
	movl	$10, %ebx
	call	*%rbp
	leaq	48(%rsp), %rsi
	movl	$1, %edi
	movq	%rax, sink(%rip)
	movq	%rdx, 8+sink(%rip)
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	cvtsi2sdq	56(%rsp), %xmm0
	pxor	%xmm1, %xmm1
	mulsd	.LC3(%rip), %xmm0
	cvtsi2sdq	48(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L36:
	movq	%r15, %rcx
	movq	%r14, %rdx
	movl	$1000000, %esi
	movq	%r12, %rdi
	call	*%rbp
	movq	%rax, sink(%rip)
	movq	%rdx, 8+sink(%rip)
	subl	$1, %ebx
	jne	.L36
	leaq	48(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	56(%rsp), %xmm0
	mulsd	.LC3(%rip), %xmm0
	cvtsi2sdq	48(%rsp), %xmm1
	movq	24(%rsp), %rax
	addsd	%xmm1, %xmm0
	subsd	8(%rsp), %xmm0
	cmpq	%rax, 0(%r13)
	jne	.L46
	movq	32(%rsp), %rax
	cmpq	%rax, 8(%r13)
	jne	.L47
	movl	16(%rsp), %eax
	movl	40(%rsp), %ebx
	leaq	.LC9(%rip), %rdi
	movq	8(%r13), %r8
	movq	0(%r13), %rcx
	movq	80(%rsp,%rax,8), %rsi
	mulsd	.LC7(%rip), %xmm0
	movl	%ebx, %edx
	movl	$1, %eax
	divsd	.LC8(%rip), %xmm0
	call	printf@PLT
	cmpl	$1, 4(%rsp)
	jne	.L39
	movl	%ebx, %ecx
	leal	1(%rbx), %eax
	cmpl	$7, %ebx
	je	.L40
	andl	$1, %ecx
	movq	64(%rsp,%rcx,8), %rbp
	movl	%eax, %ecx
	jmp	.L35
	.p2align 4,,10
	.p2align 3
.L39:
	movl	44(%rsp), %eax
	movl	$1, 4(%rsp)
	movq	64(%rsp,%rax,8), %rbp
	jmp	.L41
.L40:
	movq	%r12, %rdi
	call	free@PLT
	movq	%r14, %rdi
	call	free@PLT
	movq	%r15, %rdi
	call	free@PLT
	movq	120(%rsp), %rbx
	.cfi_restore 3
	movq	128(%rsp), %rbp
	.cfi_restore 6
	xorl	%eax, %eax
	movq	144(%rsp), %r13
	.cfi_restore 13
.L33:
	movq	104(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L49
	movq	136(%rsp), %r12
	movq	152(%rsp), %r14
	movq	160(%rsp), %r15
	addq	$168, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L43:
	.cfi_restore_state
	movq	%r12, %rdi
	call	free@PLT
	movq	%r14, %rdi
	call	free@PLT
	movq	%r15, %rdi
	call	free@PLT
	movl	$1, %eax
	jmp	.L33
.L49:
	movq	%rbx, 120(%rsp)
	movq	%rbp, 128(%rsp)
	movq	%r13, 144(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 13, -32
	call	__stack_chk_fail@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	main.cold, @function
main.cold:
.LFSB15:
.L47:
	.cfi_def_cfa_offset 176
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$135, %edx
	leaq	.LC4(%rip), %rsi
	leaq	.LC6(%rip), %rdi
	call	__assert_fail@PLT
.L46:
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$134, %edx
	leaq	.LC4(%rip), %rsi
	leaq	.LC5(%rip), %rdi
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
	.comm	sink,16,16
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC3:
	.long	-400107883
	.long	1041313291
	.align 8
.LC7:
	.long	0
	.long	1104006501
	.align 8
.LC8:
	.long	0
	.long	1097011920
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
