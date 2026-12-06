	.file	"search_branchy.c"
	.text
	.p2align 4
	.globl	lower_bound_branchy
	.type	lower_bound_branchy, @function
lower_bound_branchy:
.LFB0:
	.cfi_startproc
	movq	%rdi, %r8
	xorl	%ecx, %ecx
	movl	%edx, %edi
	jmp	.L3
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4:
	movq	%rsi, %rax
	shrq	%rax
	leaq	(%rax,%rcx), %rdx
	cmpl	%edi, (%r8,%rdx,4)
	jl	.L7
	movq	%rax, %rsi
.L3:
	testq	%rsi, %rsi
	jne	.L4
	movq	%rcx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L7:
	subq	$1, %rsi
	leaq	1(%rdx), %rcx
	subq	%rax, %rsi
	jmp	.L3
	.cfi_endproc
.LFE0:
	.size	lower_bound_branchy, .-lower_bound_branchy
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
