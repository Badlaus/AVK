	.file	"threshold_other.c"
	.text
	.p2align 4
	.globl	sum_ternary
	.type	sum_ternary, @function
sum_ternary:
.LFB0:
	.cfi_startproc
	movq	%rsi, %rax
	movl	%edx, %esi
	testq	%rax, %rax
	je	.L5
	leaq	(%rdi,%rax,4), %r8
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.L4:
	movslq	(%rdi), %rax
	movq	%rax, %rcx
	addq	%rdx, %rax
	cmpl	%esi, %ecx
	cmovl	%rax, %rdx
	addq	$4, %rdi
	cmpq	%r8, %rdi
	jne	.L4
	movq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L5:
	xorl	%edx, %edx
	movq	%rdx, %rax
	ret
	.cfi_endproc
.LFE0:
	.size	sum_ternary, .-sum_ternary
	.p2align 4
	.globl	sum_mul
	.type	sum_mul, @function
sum_mul:
.LFB1:
	.cfi_startproc
	movl	%edx, %ecx
	testq	%rsi, %rsi
	je	.L11
	leaq	(%rdi,%rsi,4), %r8
	xorl	%edx, %edx
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L10:
	movslq	(%rdi), %rax
	cmpl	%ecx, %eax
	cmovge	%rsi, %rax
	addq	$4, %rdi
	addq	%rax, %rdx
	cmpq	%rdi, %r8
	jne	.L10
	movq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L11:
	xorl	%edx, %edx
	movq	%rdx, %rax
	ret
	.cfi_endproc
.LFE1:
	.size	sum_mul, .-sum_mul
	.p2align 4
	.globl	sum_all
	.type	sum_all, @function
sum_all:
.LFB2:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.L16
	leaq	(%rdi,%rsi,4), %rcx
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L15:
	movslq	(%rdi), %rdx
	addq	$4, %rdi
	addq	%rdx, %rax
	cmpq	%rcx, %rdi
	jne	.L15
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE2:
	.size	sum_all, .-sum_all
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
