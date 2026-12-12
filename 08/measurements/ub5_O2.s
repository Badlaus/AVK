	.file	"ub5.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"contains"
	.type	"contains", @function
"contains":
.LFB3:
	.cfi_startproc
	mov	eax, 1
	ret
	.cfi_endproc
.LFE3:
	.size	"contains", .-"contains"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"%d\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB4:
	.cfi_startproc
	sub	rsp, 8
	.cfi_def_cfa_offset 16
	mov	esi, 1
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
	.globl	"elements"
	.bss
	.align 32
	.type	"elements", @object
	.size	"elements", 40
"elements":
	.zero	40
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
