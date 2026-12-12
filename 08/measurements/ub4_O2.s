	.file	"ub4.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"f"
	.type	"f", @function
"f":
.LFB3:
	.cfi_startproc
	mov	eax, DWORD PTR [rdi]
	ret
	.cfi_endproc
.LFE3:
	.size	"f", .-"f"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB4:
	.cfi_startproc
	mov	eax, DWORD PTR ds:0
	ud2
	.cfi_endproc
.LFE4:
	.size	"main", .-"main"
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
