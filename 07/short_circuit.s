	.file	"short_circuit.c"
	.text
	.p2align 4
	.globl	cond_if
	.type	cond_if, @function
cond_if:
.LFB11:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.L1
	testl	%edi, %edi
	jle	.L1
	addl	%edi, (%rsi)
.L1:
	ret
	.cfi_endproc
.LFE11:
	.size	cond_if, .-cond_if
	.p2align 4
	.globl	cond_goto
	.type	cond_goto, @function
cond_goto:
.LFB12:
	.cfi_startproc
	testl	%edi, %edi
	jle	.L10
	testq	%rsi, %rsi
	je	.L10
	addl	%edi, (%rsi)
.L11:
.L10:
	ret
	.cfi_endproc
.LFE12:
	.size	cond_goto, .-cond_goto
	.p2align 4
	.globl	cond_branchless
	.type	cond_branchless, @function
cond_branchless:
.LFB13:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.L12
	xorl	%eax, %eax
	testl	%edi, %edi
	cmovs	%eax, %edi
	addl	%edi, (%rsi)
.L12:
	ret
	.cfi_endproc
.LFE13:
	.size	cond_branchless, .-cond_branchless
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"short_circuit.c"
.LC1:
	.string	"x == 15"
.LC2:
	.string	"OK"
	.section	.text.unlikely,"ax",@progbits
.LCOLDB4:
	.section	.text.startup,"ax",@progbits
.LHOTB4:
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB14:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	subq	$48, %rsp
	.cfi_def_cfa_offset 80
	movq	.LC3(%rip), %xmm0
	movq	%fs:40, %rax
	movq	%rax, 40(%rsp)
	leaq	cond_goto(%rip), %rax
	leaq	16(%rsp), %rbp
	leaq	40(%rsp), %r12
	movq	%rax, %xmm1
	leaq	cond_branchless(%rip), %rax
	movq	%rax, 32(%rsp)
	punpcklqdq	%xmm1, %xmm0
	movaps	%xmm0, 16(%rsp)
.L21:
	movq	0(%rbp), %rbx
	leaq	12(%rsp), %rsi
	movl	$5, %edi
	movl	$10, 12(%rsp)
	call	*%rbx
	cmpl	$15, 12(%rsp)
	jne	.L24
	xorl	%edi, %edi
	leaq	12(%rsp), %rsi
	call	*%rbx
	cmpl	$15, 12(%rsp)
	jne	.L25
	leaq	12(%rsp), %rsi
	movl	$-5, %edi
	call	*%rbx
	cmpl	$15, 12(%rsp)
	jne	.L26
	addq	$8, %rbp
	xorl	%esi, %esi
	movl	$5, %edi
	call	*%rbx
	xorl	%esi, %esi
	xorl	%edi, %edi
	call	*%rbx
	xorl	%esi, %esi
	movl	$-5, %edi
	call	*%rbx
	cmpq	%r12, %rbp
	jne	.L21
	leaq	.LC2(%rip), %rdi
	call	puts@PLT
	movq	40(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L28
	addq	$48, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L28:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	main.cold, @function
main.cold:
.LFSB14:
.L26:
	.cfi_def_cfa_offset 80
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$49, %edx
	leaq	.LC0(%rip), %rsi
	leaq	.LC1(%rip), %rdi
	call	__assert_fail@PLT
.L25:
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$46, %edx
	leaq	.LC0(%rip), %rsi
	leaq	.LC1(%rip), %rdi
	call	__assert_fail@PLT
.L24:
	leaq	__PRETTY_FUNCTION__.0(%rip), %rcx
	movl	$43, %edx
	leaq	.LC0(%rip), %rsi
	leaq	.LC1(%rip), %rdi
	call	__assert_fail@PLT
	.cfi_endproc
.LFE14:
	.section	.text.startup
	.size	main, .-main
	.section	.text.unlikely
	.size	main.cold, .-main.cold
.LCOLDE4:
	.section	.text.startup
.LHOTE4:
	.section	.rodata
	.type	__PRETTY_FUNCTION__.0, @object
	.size	__PRETTY_FUNCTION__.0, 5
__PRETTY_FUNCTION__.0:
	.string	"main"
	.section	.data.rel.ro.local,"aw"
	.align 8
.LC3:
	.quad	cond_if
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
