	.file	"ub3.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"h"
	.type	"h", @function
"h":
.LFB3:
	.cfi_startproc
	xor	eax, eax
	ret
	.cfi_endproc
.LFE3:
	.size	"h", .-"h"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"%zu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB4:
	.cfi_startproc
	sub	rsp, 8
	.cfi_def_cfa_offset 16
	xor	esi, esi
	lea	rdi, .LC0[rip]
	xor	eax, eax
	call	"printf"@PLT
	xor	eax, eax
	add	rsp, 8
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE4:
	.size	"main", .-"main"
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
