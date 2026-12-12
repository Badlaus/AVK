	.file	"ub2.c"
	.intel_syntax noprefix
	.text
	.globl	"g"
	.type	"g", @function
"g":
.LFB0:
	.cfi_startproc
	push	rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	mov	rbp, rsp
	.cfi_def_cfa_register 6
	mov	DWORD PTR -4[rbp], edi
	mov	eax, DWORD PTR -4[rbp]
	sal	eax, 8
	pop	rbp
	.cfi_def_cfa 7, 8
	ret
	.cfi_endproc
.LFE0:
	.size	"g", .-"g"
	.section	.rodata
.LC0:
	.string	"%d\n"
	.text
	.globl	"main"
	.type	"main", @function
"main":
.LFB1:
	.cfi_startproc
	push	rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	mov	rbp, rsp
	.cfi_def_cfa_register 6
	mov	edi, -1
	call	"g"
	mov	edx, eax
	lea	rax, .LC0[rip]
	mov	esi, edx
	mov	rdi, rax
	mov	eax, 0
	call	"printf"@PLT
	mov	eax, 0
	pop	rbp
	.cfi_def_cfa 7, 8
	ret
	.cfi_endproc
.LFE1:
	.size	"main", .-"main"
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
