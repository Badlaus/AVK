	.file	"tsc_volatile.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"diff_plain"
	.type	"diff_plain", @function
"diff_plain":
.LFB3:
	.cfi_startproc
#APP
# 7 "tsc_volatile.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	esi, eax
	mov	ecx, edx
#APP
# 7 "tsc_volatile.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	sal	rcx, 32
	or	rdx, rax
	or	rcx, rsi
	mov	rax, rdx
	sub	rax, rcx
	ret
	.cfi_endproc
.LFE3:
	.size	"diff_plain", .-"diff_plain"
	.p2align 4
	.globl	"diff_volatile"
	.type	"diff_volatile", @function
"diff_volatile":
.LFB4:
	.cfi_startproc
#APP
# 16 "tsc_volatile.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	ecx, edx
	mov	esi, eax
#APP
# 16 "tsc_volatile.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	sal	rcx, 32
	or	rdx, rax
	or	rcx, rsi
	mov	rax, rdx
	sub	rax, rcx
	ret
	.cfi_endproc
.LFE4:
	.size	"diff_volatile", .-"diff_volatile"
	.p2align 4
	.globl	"diff_memory"
	.type	"diff_memory", @function
"diff_memory":
.LFB5:
	.cfi_startproc
#APP
# 26 "tsc_volatile.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	ecx, edx
	mov	esi, eax
#APP
# 26 "tsc_volatile.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	sal	rcx, 32
	or	rdx, rax
	or	rcx, rsi
	mov	rax, rdx
	sub	rax, rcx
	ret
	.cfi_endproc
.LFE5:
	.size	"diff_memory", .-"diff_memory"
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
