	.intel_syntax noprefix
	.file	"tsc_volatile.c"
	.text
	.globl	diff_plain                      # -- Begin function diff_plain
	.prefalign	4, .Lfunc_end0, nop
	.type	diff_plain,@function
diff_plain:                             # @diff_plain
	.cfi_startproc
# %bb.0:
	xor	eax, eax
	ret
.Lfunc_end0:
	.size	diff_plain, .Lfunc_end0-diff_plain
	.cfi_endproc
                                        # -- End function
	.globl	diff_volatile                   # -- Begin function diff_volatile
	.prefalign	4, .Lfunc_end1, nop
	.type	diff_volatile,@function
diff_volatile:                          # @diff_volatile
	.cfi_startproc
# %bb.0:
	#APP

	rdtsc

	#NO_APP
	mov	ecx, edx
	mov	esi, eax
	#APP

	rdtsc

	#NO_APP
                                        # kill: def $edx killed $edx def $rdx
	mov	eax, eax
	sub	rax, rsi
	sub	edx, ecx
	shl	rdx, 32
	add	rax, rdx
	ret
.Lfunc_end1:
	.size	diff_volatile, .Lfunc_end1-diff_volatile
	.cfi_endproc
                                        # -- End function
	.globl	diff_memory                     # -- Begin function diff_memory
	.prefalign	4, .Lfunc_end2, nop
	.type	diff_memory,@function
diff_memory:                            # @diff_memory
	.cfi_startproc
# %bb.0:
	#APP

	rdtsc

	#NO_APP
	mov	ecx, edx
	mov	esi, eax
	#APP

	rdtsc

	#NO_APP
                                        # kill: def $edx killed $edx def $rdx
	mov	eax, eax
	sub	rax, rsi
	sub	edx, ecx
	shl	rdx, 32
	add	rax, rdx
	ret
.Lfunc_end2:
	.size	diff_memory, .Lfunc_end2-diff_memory
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 23.1.5"
	.section	".note.GNU-stack","",@progbits
	.addrsig
