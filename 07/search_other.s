	.file	"search_other.c"
	.text
	.p2align 4
	.globl	lower_bound_branchless
	.type	lower_bound_branchless, @function
lower_bound_branchless:
.LFB0:
	.cfi_startproc
	movq	%rdi, %r9
	movl	%edx, %r8d
	xorl	%ecx, %ecx
	testq	%rsi, %rsi
	je	.L1
	xorl	%r10d, %r10d
	.p2align 6
	.p2align 4
	.p2align 3
.L3:
	movq	%rsi, %rax
	subq	$1, %rsi
	shrq	%rax
	leaq	(%rax,%rcx), %rdx
	subq	%rax, %rsi
	movl	(%r9,%rdx,4), %edi
	leaq	1(%rax), %rdx
	cmpl	%r8d, %edi
	cmovge	%r10, %rdx
	addq	%rdx, %rcx
	cmpl	%r8d, %edi
	cmovge	%rax, %rsi
	testq	%rsi, %rsi
	jne	.L3
.L1:
	movq	%rcx, %rax
	ret
	.cfi_endproc
.LFE0:
	.size	lower_bound_branchless, .-lower_bound_branchless
	.p2align 4
	.globl	lower_bound_prefetch
	.type	lower_bound_prefetch, @function
lower_bound_prefetch:
.LFB1:
	.cfi_startproc
	movq	%rdi, %r8
	movl	%edx, %r9d
	xorl	%edi, %edi
	testq	%rsi, %rsi
	je	.L7
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L9:
	movq	%rsi, %rcx
	leaq	-1(%rsi), %rax
	shrq	$2, %rsi
	shrq	%rcx
	addq	%rdi, %rsi
	subq	%rcx, %rax
	leaq	(%rcx,%rdi), %r11
	prefetcht2	(%r8,%rsi,4)
	movq	%rax, %rdx
	movl	(%r8,%r11,4), %esi
	shrq	%rdx
	addq	%r11, %rdx
	cmpq	$1, %rax
	sbbq	$-1, %rdx
	cmpl	%r9d, %esi
	prefetcht2	(%r8,%rdx,4)
	leaq	1(%rcx), %rdx
	cmovge	%r10, %rdx
	addq	%rdx, %rdi
	cmpl	%r9d, %esi
	cmovge	%rcx, %rax
	movq	%rax, %rsi
	testq	%rax, %rax
	jne	.L9
.L7:
	movq	%rdi, %rax
	ret
	.cfi_endproc
.LFE1:
	.size	lower_bound_prefetch, .-lower_bound_prefetch
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
