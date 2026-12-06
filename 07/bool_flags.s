	.file	"bool_flags.c"
	.text
	.p2align 4
	.globl	inc_if
	.type	inc_if, @function
inc_if:
.LFB13:
	.cfi_startproc
	testq	%rdx, %rdx
	je	.L5
	leaq	(%rsi,%rdx,4), %rdx
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L4:
	cmpl	$1, (%rsi)
	sbbq	$-1, %rax
	addq	$4, %rsi
	cmpq	%rdx, %rsi
	jne	.L4
	ret
	.p2align 4,,10
	.p2align 3
.L5:
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE13:
	.size	inc_if, .-inc_if
	.p2align 4
	.globl	inc_arithmetic
	.type	inc_arithmetic, @function
inc_arithmetic:
.LFB14:
	.cfi_startproc
	testq	%rdx, %rdx
	je	.L11
	leaq	(%rsi,%rdx,4), %rcx
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L10:
	movslq	(%rsi), %rdx
	addq	$4, %rsi
	addq	%rdx, %rax
	cmpq	%rcx, %rsi
	jne	.L10
	ret
	.p2align 4,,10
	.p2align 3
.L11:
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE14:
	.size	inc_arithmetic, .-inc_arithmetic
	.p2align 4
	.globl	zero_if
	.type	zero_if, @function
zero_if:
.LFB15:
	.cfi_startproc
	movq	%rdi, %r8
	testq	%rdx, %rdx
	je	.L17
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L16:
	movl	(%rsi,%rax,4), %edi
	testl	%edi, %edi
	jne	.L15
	movslq	(%r8,%rax,4), %rdi
	addq	%rdi, %rcx
.L15:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L16
	movq	%rcx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L17:
	xorl	%ecx, %ecx
	movq	%rcx, %rax
	ret
	.cfi_endproc
.LFE15:
	.size	zero_if, .-zero_if
	.p2align 4
	.globl	zero_arithmetic
	.type	zero_arithmetic, @function
zero_arithmetic:
.LFB16:
	.cfi_startproc
	movq	%rsi, %r8
	movq	%rdx, %rsi
	testq	%rdx, %rdx
	je	.L22
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L21:
	movl	$1, %eax
	subl	(%r8,%rdx,4), %eax
	imull	(%rdi,%rdx,4), %eax
	addq	$1, %rdx
	cltq
	addq	%rax, %rcx
	cmpq	%rdx, %rsi
	jne	.L21
	movq	%rcx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L22:
	xorl	%ecx, %ecx
	movq	%rcx, %rax
	ret
	.cfi_endproc
.LFE16:
	.size	zero_arithmetic, .-zero_arithmetic
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"inc_if"
.LC1:
	.string	"inc_arithmetic"
.LC2:
	.string	"zero_if"
.LC3:
	.string	"zero_arithmetic"
.LC4:
	.string	"bool_flags.c"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"inc_arithmetic(values, flags, N) == expected[0]"
	.align 8
.LC6:
	.string	"zero_arithmetic(values, flags, N) == expected[1]"
	.align 8
.LC7:
	.string	"version,run,ns_per_element,checksum"
	.section	.rodata.str1.1
.LC9:
	.string	"sink == expected[index / 2]"
.LC12:
	.string	"%s,%d,%.9f,%llu\n"
	.section	.text.unlikely,"ax",@progbits
.LCOLDB13:
	.section	.text.startup,"ax",@progbits
.LHOTB13:
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB17:
	.cfi_startproc
	subq	$200, %rsp
	.cfi_def_cfa_offset 208
	movq	%rbp, 160(%rsp)
	movq	%r12, 168(%rsp)
	movq	%fs:40, %rdi
	movq	%rdi, 136(%rsp)
	movl	$4000000, %edi
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	malloc@PLT
	movl	$4000000, %edi
	movq	%rax, %r12
	call	malloc@PLT
	movq	%rax, %rbp
	testq	%r12, %r12
	je	.L39
	testq	%rax, %rax
	je	.L39
	movl	$12345, %edi
	movq	%rbx, 152(%rsp)
	.cfi_offset 3, -56
	xorl	%ebx, %ebx
	movq	%r13, 176(%rsp)
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	srand@PLT
	.p2align 4
	.p2align 3
.L28:
	call	rand@PLT
	movslq	%eax, %rdx
	movl	%eax, %ecx
	imulq	$274877907, %rdx, %rdx
	sarl	$31, %ecx
	sarq	$38, %rdx
	subl	%ecx, %edx
	imull	$1000, %edx, %edx
	subl	%edx, %eax
	movl	%eax, (%r12,%rbx,4)
	call	rand@PLT
	movl	%eax, %edx
	shrl	$31, %edx
	addl	%edx, %eax
	andl	$1, %eax
	subl	%edx, %eax
	movl	%eax, 0(%rbp,%rbx,4)
	addq	$1, %rbx
	cmpq	$1000000, %rbx
	jne	.L28
	leaq	inc_if(%rip), %rax
	movl	$1000000, %edx
	movq	%rbp, %rsi
	movq	%r12, %rdi
	movq	%rax, 64(%rsp)
	leaq	inc_arithmetic(%rip), %rax
	movq	%rax, 72(%rsp)
	leaq	zero_if(%rip), %rax
	movq	%rax, 80(%rsp)
	leaq	zero_arithmetic(%rip), %rax
	movq	%rax, 88(%rsp)
	leaq	.LC0(%rip), %rax
	movq	%rax, 96(%rsp)
	leaq	.LC1(%rip), %rax
	movq	%rax, 104(%rsp)
	leaq	.LC2(%rip), %rax
	movq	%rax, 112(%rsp)
	leaq	.LC3(%rip), %rax
	movq	%rax, 120(%rsp)
	call	inc_if
	movl	$1000000, %edx
	movq	%rbp, %rsi
	movq	%r12, %rdi
	movq	%rax, %r13
	movq	%rax, 48(%rsp)
	call	zero_if
	movl	$1000000, %edx
	movq	%rbp, %rsi
	movq	%r12, %rdi
	movq	%rax, 56(%rsp)
	movq	%rax, %rbx
	call	inc_arithmetic
	cmpq	%rax, %r13
	jne	.L43
	movl	$1000000, %edx
	movq	%rbp, %rsi
	movq	%r12, %rdi
	call	zero_arithmetic
	cmpq	%rax, %rbx
	jne	.L44
	leaq	.LC7(%rip), %rdi
	call	puts@PLT
	movl	$0, 24(%rsp)
.L31:
	movl	24(%rsp), %eax
	xorl	%r14d, %r14d
	andl	$1, %eax
	movl	%eax, 28(%rsp)
.L35:
	movl	28(%rsp), %edx
	movl	$3, %eax
	movq	%rbp, %rsi
	movq	%r12, %rdi
	subl	%r14d, %eax
	movl	$50, %ebx
	testl	%edx, %edx
	movl	$1000000, %edx
	cmove	%r14d, %eax
	movl	%eax, %r15d
	movl	%eax, 12(%rsp)
	movq	64(%rsp,%r15,8), %r13
	call	*%r13
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	movq	%rax, sink(%rip)
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	cvtsi2sdq	40(%rsp), %xmm0
	pxor	%xmm1, %xmm1
	mulsd	.LC8(%rip), %xmm0
	cvtsi2sdq	32(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 16(%rsp)
	.p2align 4
	.p2align 3
.L33:
	movl	$1000000, %edx
	movq	%rbp, %rsi
	movq	%r12, %rdi
	call	*%r13
	movq	%rax, sink(%rip)
	subl	$1, %ebx
	jne	.L33
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	movl	12(%rsp), %eax
	cvtsi2sdq	40(%rsp), %xmm0
	mulsd	.LC8(%rip), %xmm0
	pxor	%xmm1, %xmm1
	movq	sink(%rip), %rcx
	cvtsi2sdq	32(%rsp), %xmm1
	sarl	%eax
	addsd	%xmm1, %xmm0
	subsd	16(%rsp), %xmm0
	cmpq	%rcx, 48(%rsp,%rax,8)
	jne	.L45
	movl	24(%rsp), %eax
	movq	sink(%rip), %rcx
	leaq	.LC12(%rip), %rdi
	addl	$1, %r14d
	movq	96(%rsp,%r15,8), %rsi
	mulsd	.LC10(%rip), %xmm0
	leal	1(%rax), %ebx
	movl	$1, %eax
	divsd	.LC11(%rip), %xmm0
	movl	%ebx, %edx
	call	printf@PLT
	cmpl	$4, %r14d
	jne	.L35
	cmpl	$7, %ebx
	je	.L36
	movl	%ebx, 24(%rsp)
	jmp	.L31
.L36:
	movq	%r12, %rdi
	call	free@PLT
	movq	%rbp, %rdi
	call	free@PLT
	movq	152(%rsp), %rbx
	.cfi_restore 3
	xorl	%eax, %eax
	movq	176(%rsp), %r13
	.cfi_restore 13
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	192(%rsp), %r15
	.cfi_restore 15
.L24:
	movq	136(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L47
	movq	160(%rsp), %rbp
	movq	168(%rsp), %r12
	addq	$200, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L39:
	.cfi_restore_state
	movq	%r12, %rdi
	call	free@PLT
	movq	%rbp, %rdi
	call	free@PLT
	movl	$1, %eax
	jmp	.L24
.L47:
	movq	%rbx, 152(%rsp)
	movq	%r13, 176(%rsp)
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	main.cold, @function
main.cold:
.LFSB17:
.L45:
	.cfi_def_cfa_offset 208
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$132, %edx
	leaq	.LC4(%rip), %rsi
	leaq	.LC9(%rip), %rdi
	call	__assert_fail@PLT
.L44:
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$115, %edx
	leaq	.LC4(%rip), %rsi
	leaq	.LC6(%rip), %rdi
	call	__assert_fail@PLT
.L43:
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$114, %edx
	leaq	.LC4(%rip), %rsi
	leaq	.LC5(%rip), %rdi
	call	__assert_fail@PLT
	.cfi_endproc
.LFE17:
	.section	.text.startup
	.size	main, .-main
	.section	.text.unlikely
	.size	main.cold, .-main.cold
.LCOLDE13:
	.section	.text.startup
.LHOTE13:
	.section	.rodata
	.type	__PRETTY_FUNCTION__.0, @object
	.size	__PRETTY_FUNCTION__.0, 5
__PRETTY_FUNCTION__.0:
	.string	"main"
	.local	sink
	.comm	sink,8,8
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC8:
	.long	-400107883
	.long	1041313291
	.align 8
.LC10:
	.long	0
	.long	1104006501
	.align 8
.LC11:
	.long	0
	.long	1099421572
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
