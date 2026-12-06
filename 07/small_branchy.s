	.file	"small_branchy.c"
	.text
	.p2align 4
	.globl	absdiff_if
	.type	absdiff_if, @function
absdiff_if:
.LFB0:
	.cfi_startproc
	cmpl	%esi, %edi
	jl	.L5
	movl	%edi, %eax
	subl	%esi, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L5:
	movl	%esi, %eax
	subl	%edi, %eax
	ret
	.cfi_endproc
.LFE0:
	.size	absdiff_if, .-absdiff_if
	.p2align 4
	.globl	relu_if
	.type	relu_if, @function
relu_if:
.LFB1:
	.cfi_startproc
	xorl	%eax, %eax
	testl	%edi, %edi
	cmovns	%edi, %eax
	ret
	.cfi_endproc
.LFE1:
	.size	relu_if, .-relu_if
	.p2align 4
	.globl	max_if
	.type	max_if, @function
max_if:
.LFB2:
	.cfi_startproc
	cmpl	%esi, %edi
	movl	%esi, %eax
	cmovge	%edi, %eax
	ret
	.cfi_endproc
.LFE2:
	.size	max_if, .-max_if
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
