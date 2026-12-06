	.file	"threshold_branchy.c"
	.text
	.p2align 4
	.globl	sum_if
	.type	sum_if, @function
sum_if:
.LFB0:
	.cfi_startproc
	movl	%edx, %ecx
	testq	%rsi, %rsi
	je	.L5
	leaq	(%rdi,%rsi,4), %rsi
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.L4:
	movslq	(%rdi), %rax
	cmpl	%ecx, %eax
	jge	.L3
	addq	%rax, %rdx
.L3:
	addq	$4, %rdi
	cmpq	%rsi, %rdi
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
	.size	sum_if, .-sum_if
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
