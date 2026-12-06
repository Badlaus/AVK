	.file	"dispatch.c"
	.text
	.p2align 4
	.globl	handler0
	.type	handler0, @function
handler0:
.LFB0:
	.cfi_startproc
	leaq	1(%rdi), %rax
	ret
	.cfi_endproc
.LFE0:
	.size	handler0, .-handler0
	.p2align 4
	.globl	handler1
	.type	handler1, @function
handler1:
.LFB1:
	.cfi_startproc
	leaq	2(%rdi), %rax
	ret
	.cfi_endproc
.LFE1:
	.size	handler1, .-handler1
	.p2align 4
	.globl	handler2
	.type	handler2, @function
handler2:
.LFB2:
	.cfi_startproc
	leaq	3(%rdi), %rax
	ret
	.cfi_endproc
.LFE2:
	.size	handler2, .-handler2
	.p2align 4
	.globl	handler3
	.type	handler3, @function
handler3:
.LFB3:
	.cfi_startproc
	leaq	4(%rdi), %rax
	ret
	.cfi_endproc
.LFE3:
	.size	handler3, .-handler3
	.p2align 4
	.globl	handler4
	.type	handler4, @function
handler4:
.LFB4:
	.cfi_startproc
	leaq	5(%rdi), %rax
	ret
	.cfi_endproc
.LFE4:
	.size	handler4, .-handler4
	.p2align 4
	.globl	handler5
	.type	handler5, @function
handler5:
.LFB5:
	.cfi_startproc
	leaq	6(%rdi), %rax
	ret
	.cfi_endproc
.LFE5:
	.size	handler5, .-handler5
	.p2align 4
	.globl	handler6
	.type	handler6, @function
handler6:
.LFB6:
	.cfi_startproc
	leaq	7(%rdi), %rax
	ret
	.cfi_endproc
.LFE6:
	.size	handler6, .-handler6
	.p2align 4
	.globl	handler7
	.type	handler7, @function
handler7:
.LFB7:
	.cfi_startproc
	leaq	8(%rdi), %rax
	ret
	.cfi_endproc
.LFE7:
	.size	handler7, .-handler7
	.section	.text.unlikely,"ax",@progbits
.LCOLDB0:
	.text
.LHOTB0:
	.p2align 4
	.globl	dispatch_switch
	.type	dispatch_switch, @function
dispatch_switch:
.LFB8:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	cmpl	$7, %edi
	ja	.L22
	movl	%edi, %edi
	leaq	.L13(%rip), %rdx
	movslq	(%rdx,%rdi,4), %rax
	movq	%rsi, %rdi
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L13:
	.long	.L20-.L13
	.long	.L19-.L13
	.long	.L18-.L13
	.long	.L17-.L13
	.long	.L16-.L13
	.long	.L15-.L13
	.long	.L14-.L13
	.long	.L12-.L13
	.text
	.p2align 4,,10
	.p2align 3
.L14:
	call	handler6
	.p2align 4
	.p2align 3
.L21:
	addq	$1, %rax
.L10:
	addq	$8, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L12:
	.cfi_restore_state
	call	handler7
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L20:
	call	handler0
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L19:
	call	handler1
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L18:
	call	handler2
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L17:
	call	handler3
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L16:
	call	handler4
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L15:
	call	handler5
	jmp	.L21
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	dispatch_switch.cold, @function
dispatch_switch.cold:
.LFSB8:
.L22:
	.cfi_def_cfa_offset 16
	xorl	%eax, %eax
	jmp	.L10
	.cfi_endproc
.LFE8:
	.text
	.size	dispatch_switch, .-dispatch_switch
	.section	.text.unlikely
	.size	dispatch_switch.cold, .-dispatch_switch.cold
.LCOLDE0:
	.text
.LHOTE0:
	.p2align 4
	.globl	dispatch_indirect
	.type	dispatch_indirect, @function
dispatch_indirect:
.LFB9:
	.cfi_startproc
	cmpl	$7, %edi
	ja	.L27
	movl	%edi, %eax
	leaq	handlers(%rip), %rdx
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movq	%rsi, %rdi
	call	*(%rdx,%rax,8)
	addq	$8, %rsp
	.cfi_def_cfa_offset 8
	addq	$1, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L27:
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE9:
	.size	dispatch_indirect, .-dispatch_indirect
	.p2align 4
	.globl	dispatch_direct
	.type	dispatch_direct, @function
dispatch_direct:
.LFB10:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movq	%rsi, %rdi
	call	handler0
	addq	$8, %rsp
	.cfi_def_cfa_offset 8
	addq	$1, %rax
	ret
	.cfi_endproc
.LFE10:
	.size	dispatch_direct, .-dispatch_direct
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	handlers, @object
	.size	handlers, 64
handlers:
	.quad	handler0
	.quad	handler1
	.quad	handler2
	.quad	handler3
	.quad	handler4
	.quad	handler5
	.quad	handler6
	.quad	handler7
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
