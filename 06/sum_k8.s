.L29:
	vaddss	(%rax), %xmm0, %xmm0
	vaddss	4(%rax), %xmm4, %xmm4
	addq	$32, %rax
	vaddss	-24(%rax), %xmm2, %xmm2
	vaddss	-20(%rax), %xmm5, %xmm5
	vaddss	-16(%rax), %xmm1, %xmm1
	vaddss	-12(%rax), %xmm6, %xmm6
	vaddss	-8(%rax), %xmm3, %xmm3
	vaddss	-4(%rax), %xmm7, %xmm7
	cmpq	%rax, %rdx
	jne	.L29
