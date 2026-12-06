	.file	"small_other.c"
	.text
	.p2align 4
	.globl	absdiff_ternary
	.type	absdiff_ternary, @function
absdiff_ternary:
.LFB0:
	.cfi_startproc
	movl	%esi, %edx
	movl	%edi, %eax
	subl	%edi, %edx
	subl	%esi, %eax
	cmpl	%esi, %edi
	cmovl	%edx, %eax
	ret
	.cfi_endproc
.LFE0:
	.size	absdiff_ternary, .-absdiff_ternary
	.p2align 4
	.globl	absdiff_mask
	.type	absdiff_mask, @function
absdiff_mask:
.LFB1:
	.cfi_startproc
	subl	%esi, %edi
	movl	%edi, %eax
	movl	%edi, %edx
	sarl	$31, %eax
	shrl	$31, %edx
	xorl	%edi, %eax
	addl	%edx, %eax
	ret
	.cfi_endproc
.LFE1:
	.size	absdiff_mask, .-absdiff_mask
	.p2align 4
	.globl	relu_ternary
	.type	relu_ternary, @function
relu_ternary:
.LFB2:
	.cfi_startproc
	xorl	%eax, %eax
	testl	%edi, %edi
	cmovns	%edi, %eax
	ret
	.cfi_endproc
.LFE2:
	.size	relu_ternary, .-relu_ternary
	.p2align 4
	.globl	relu_mask
	.type	relu_mask, @function
relu_mask:
.LFB3:
	.cfi_startproc
	xorl	%eax, %eax
	testl	%edi, %edi
	cmovns	%edi, %eax
	ret
	.cfi_endproc
.LFE3:
	.size	relu_mask, .-relu_mask
	.p2align 4
	.globl	max_ternary
	.type	max_ternary, @function
max_ternary:
.LFB4:
	.cfi_startproc
	cmpl	%edi, %esi
	movl	%edi, %eax
	cmovge	%esi, %eax
	ret
	.cfi_endproc
.LFE4:
	.size	max_ternary, .-max_ternary
	.p2align 4
	.globl	max_mask
	.type	max_mask, @function
max_mask:
.LFB5:
	.cfi_startproc
	cmpl	%esi, %edi
	movl	%esi, %eax
	cmovge	%edi, %eax
	ret
	.cfi_endproc
.LFE5:
	.size	max_mask, .-max_mask
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
