	.file	"ilp.c"
	.text
	.p2align 4
	.type	sum_k1, @function
sum_k1:
.LFB23:
	.cfi_startproc
	testq	%rsi, %rsi
	je	.L4
	leaq	(%rdi,%rsi,4), %rax
	andl	$1, %esi
	vxorps	%xmm0, %xmm0, %xmm0
	je	.L3
	vaddss	(%rdi), %xmm0, %xmm0
	addq	$4, %rdi
	cmpq	%rax, %rdi
	je	.L12
	.p2align 5
	.p2align 4
	.p2align 3
.L3:
	vaddss	(%rdi), %xmm0, %xmm0
	addq	$8, %rdi
	vaddss	-4(%rdi), %xmm0, %xmm0
	cmpq	%rax, %rdi
	jne	.L3
	ret
	.p2align 4
	.p2align 3
.L4:
	vxorps	%xmm0, %xmm0, %xmm0
	ret
.L12:
	ret
	.cfi_endproc
.LFE23:
	.size	sum_k1, .-sum_k1
	.p2align 4
	.type	sum_k2, @function
sum_k2:
.LFB24:
	.cfi_startproc
	cmpq	$1, %rsi
	jbe	.L17
	leaq	-2(%rsi), %rcx
	vxorps	%xmm0, %xmm0, %xmm0
	movq	%rdi, %rax
	movq	%rcx, %rdx
	vmovaps	%xmm0, %xmm1
	shrq	%rdx
	leaq	8(%rdi,%rdx,8), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L15:
	vaddss	(%rax), %xmm1, %xmm1
	vaddss	4(%rax), %xmm0, %xmm0
	addq	$8, %rax
	cmpq	%rdx, %rax
	jne	.L15
	andq	$-2, %rcx
	addq	$2, %rcx
.L14:
	cmpq	%rsi, %rcx
	jnb	.L16
	vaddss	(%rdi,%rcx,4), %xmm1, %xmm1
.L16:
	vaddss	%xmm1, %xmm0, %xmm0
	ret
	.p2align 4
	.p2align 3
.L17:
	vxorps	%xmm0, %xmm0, %xmm0
	xorl	%ecx, %ecx
	vmovaps	%xmm0, %xmm1
	jmp	.L14
	.cfi_endproc
.LFE24:
	.size	sum_k2, .-sum_k2
	.p2align 4
	.type	sum_k4, @function
sum_k4:
.LFB25:
	.cfi_startproc
	cmpq	$3, %rsi
	jbe	.L24
	leaq	-4(%rsi), %rcx
	vxorps	%xmm2, %xmm2, %xmm2
	movq	%rdi, %rax
	movq	%rcx, %rdx
	vmovaps	%xmm2, %xmm1
	vmovaps	%xmm2, %xmm3
	vmovaps	%xmm2, %xmm0
	shrq	$2, %rdx
	salq	$4, %rdx
	leaq	16(%rdi,%rdx), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L21:
	vaddss	(%rax), %xmm0, %xmm0
	vaddss	4(%rax), %xmm3, %xmm3
	addq	$16, %rax
	vaddss	-8(%rax), %xmm1, %xmm1
	vaddss	-4(%rax), %xmm2, %xmm2
	cmpq	%rax, %rdx
	jne	.L21
	andq	$-4, %rcx
	leaq	4(%rcx), %rax
.L20:
	cmpq	%rsi, %rax
	jnb	.L22
	leaq	(%rdi,%rax,4), %rax
	leaq	(%rdi,%rsi,4), %rdx
.L23:
	vaddss	(%rax), %xmm0, %xmm0
	addq	$4, %rax
	cmpq	%rax, %rdx
	jne	.L23
.L22:
	vaddss	%xmm3, %xmm0, %xmm0
	vaddss	%xmm2, %xmm1, %xmm1
	vaddss	%xmm1, %xmm0, %xmm0
	ret
	.p2align 4
	.p2align 3
.L24:
	vxorps	%xmm2, %xmm2, %xmm2
	xorl	%eax, %eax
	vmovaps	%xmm2, %xmm1
	vmovaps	%xmm2, %xmm3
	vmovaps	%xmm2, %xmm0
	jmp	.L20
	.cfi_endproc
.LFE25:
	.size	sum_k4, .-sum_k4
	.p2align 4
	.type	sum_k8, @function
sum_k8:
.LFB26:
	.cfi_startproc
	cmpq	$7, %rsi
	jbe	.L32
	leaq	-8(%rsi), %rcx
	vxorps	%xmm7, %xmm7, %xmm7
	movq	%rdi, %rax
	movq	%rcx, %rdx
	vmovaps	%xmm7, %xmm3
	vmovaps	%xmm7, %xmm6
	vmovaps	%xmm7, %xmm1
	shrq	$3, %rdx
	vmovaps	%xmm7, %xmm5
	vmovaps	%xmm7, %xmm2
	vmovaps	%xmm7, %xmm4
	vmovaps	%xmm7, %xmm0
	salq	$5, %rdx
	leaq	32(%rdi,%rdx), %rdx
	.p2align 6
	.p2align 4
	.p2align 3
.L29:
	vaddss	(%rax), %xmm0, %xmm0
	vaddss	4(%rax), %xmm4, %xmm4
	addq	$32, %rax
	vaddss	-24(%rax), %xmm2, %xmm2
	vaddss	-20(%rax), %xmm5, %xmm5
	vaddss	-16(%rax), %xmm1, %xmm1
	vaddss	-12(%rax), %xmm6, %xmm6
	vaddss	-8(%rax), %xmm3, %xmm3
	vaddss	-4(%rax), %xmm7, %xmm7
	cmpq	%rax, %rdx
	jne	.L29
	andq	$-8, %rcx
	leaq	8(%rcx), %rax
.L28:
	cmpq	%rsi, %rax
	jnb	.L30
	leaq	(%rdi,%rsi,4), %rdx
	leaq	(%rdi,%rax,4), %rax
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$4, %ecx
	je	.L31
	vaddss	(%rax), %xmm0, %xmm0
	addq	$4, %rax
	cmpq	%rax, %rdx
	je	.L30
	.p2align 5
	.p2align 4
	.p2align 3
.L31:
	vaddss	(%rax), %xmm0, %xmm0
	addq	$8, %rax
	vaddss	-4(%rax), %xmm0, %xmm0
	cmpq	%rax, %rdx
	jne	.L31
.L30:
	vaddss	%xmm4, %xmm0, %xmm0
	vaddss	%xmm5, %xmm2, %xmm2
	vaddss	%xmm6, %xmm1, %xmm1
	vaddss	%xmm7, %xmm3, %xmm3
	vaddss	%xmm2, %xmm0, %xmm0
	vaddss	%xmm3, %xmm1, %xmm1
	vaddss	%xmm1, %xmm0, %xmm0
	ret
	.p2align 4
	.p2align 3
.L32:
	vxorps	%xmm7, %xmm7, %xmm7
	xorl	%eax, %eax
	vmovaps	%xmm7, %xmm3
	vmovaps	%xmm7, %xmm6
	vmovaps	%xmm7, %xmm1
	vmovaps	%xmm7, %xmm5
	vmovaps	%xmm7, %xmm2
	vmovaps	%xmm7, %xmm4
	vmovaps	%xmm7, %xmm0
	jmp	.L28
	.cfi_endproc
.LFE26:
	.size	sum_k8, .-sum_k8
	.p2align 4
	.type	poly_horner, @function
poly_horner:
.LFB28:
	.cfi_startproc
	movq	%rdi, %r10
	movq	%rsi, %r11
	movq	%rdx, %r9
	movq	%rcx, %r8
	testq	%rdx, %rdx
	je	.L55
	xorl	%ecx, %ecx
	leaq	60(%r8), %rsi
	leaq	-4(%r8), %rdx
	.p2align 4
	.p2align 3
.L43:
	movq	%rsi, %rdi
	vmovss	64(%r8), %xmm0
	vmovss	(%r10,%rcx,4), %xmm1
	movq	%rsi, %rax
	subq	%rdx, %rdi
	andl	$4, %edi
	je	.L42
	leaq	-4(%rsi), %rax
	vfmadd213ss	(%rsi), %xmm1, %xmm0
	cmpq	%rax, %rdx
	je	.L54
	.p2align 5
	.p2align 4
	.p2align 3
.L42:
	vfmadd213ss	(%rax), %xmm1, %xmm0
	subq	$8, %rax
	vfmadd213ss	4(%rax), %xmm1, %xmm0
	cmpq	%rax, %rdx
	jne	.L42
.L54:
	vmovss	%xmm0, (%r11,%rcx,4)
	incq	%rcx
	cmpq	%rcx, %r9
	jne	.L43
.L55:
	ret
	.cfi_endproc
.LFE28:
	.size	poly_horner, .-poly_horner
	.p2align 4
	.type	poly_estrin, @function
poly_estrin:
.LFB29:
	.cfi_startproc
	testq	%rdx, %rdx
	je	.L63
	xorl	%eax, %eax
	.p2align 4
	.p2align 3
.L58:
	vmovss	(%rdi,%rax,4), %xmm0
	vmovss	4(%rcx), %xmm11
	vmovss	12(%rcx), %xmm7
	vfmadd213ss	(%rcx), %xmm0, %xmm11
	vfmadd213ss	8(%rcx), %xmm0, %xmm7
	vmovss	20(%rcx), %xmm10
	vmovss	28(%rcx), %xmm4
	vmovss	36(%rcx), %xmm9
	vfmadd213ss	16(%rcx), %xmm0, %xmm10
	vfmadd213ss	24(%rcx), %xmm0, %xmm4
	vmovss	44(%rcx), %xmm6
	vmovss	52(%rcx), %xmm8
	vmovss	56(%rcx), %xmm12
	vfmadd213ss	32(%rcx), %xmm0, %xmm9
	vfmadd213ss	40(%rcx), %xmm0, %xmm6
	vfmadd213ss	48(%rcx), %xmm0, %xmm8
	vmulss	%xmm0, %xmm0, %xmm1
	vfmadd132ss	60(%rcx), %xmm12, %xmm0
	vmulss	%xmm1, %xmm1, %xmm2
	vfmadd132ss	%xmm1, %xmm11, %xmm7
	vfmadd132ss	%xmm1, %xmm10, %xmm4
	vmulss	%xmm2, %xmm2, %xmm3
	vfmadd132ss	%xmm1, %xmm9, %xmm6
	vfmadd132ss	%xmm2, %xmm7, %xmm4
	vmulss	%xmm3, %xmm3, %xmm5
	vfmadd132ss	%xmm0, %xmm8, %xmm1
	vfmadd132ss	%xmm1, %xmm6, %xmm2
	vfmadd132ss	%xmm2, %xmm4, %xmm3
	vfmadd231ss	64(%rcx), %xmm5, %xmm3
	vmovss	%xmm3, (%rsi,%rax,4)
	incq	%rax
	cmpq	%rax, %rdx
	jne	.L58
.L63:
	ret
	.cfi_endproc
.LFE29:
	.size	poly_estrin, .-poly_estrin
	.p2align 4
	.type	poly_horner4, @function
poly_horner4:
.LFB30:
	.cfi_startproc
	subq	$16, %rsp
	.cfi_def_cfa_offset 24
	movq	%rdi, %r10
	movq	%rsi, %r11
	movq	%rcx, %r9
	movq	%rbx, (%rsp)
	.cfi_offset 3, -24
	movq	%rdx, %rbx
	cmpq	$3, %rdx
	jbe	.L71
	movq	%rdi, %rcx
	leaq	-4(%rdx), %rdi
	movq	%rbp, 8(%rsp)
	.cfi_offset 6, -16
	leaq	60(%r9), %r8
	movq	%rdi, %rax
	leaq	-4(%r9), %rdx
	shrq	$2, %rax
	salq	$4, %rax
	leaq	16(%r10,%rax), %rbp
	.p2align 4
	.p2align 3
.L67:
	vmovss	64(%r9), %xmm1
	vmovss	(%rcx), %xmm8
	vmovss	4(%rcx), %xmm7
	movq	%r8, %rax
	vmovss	8(%rcx), %xmm6
	vmovss	12(%rcx), %xmm5
	vmovaps	%xmm1, %xmm2
	vmovaps	%xmm1, %xmm3
	vmovaps	%xmm1, %xmm4
	.p2align 6
	.p2align 4
	.p2align 3
.L66:
	vmovss	(%rax), %xmm0
	subq	$4, %rax
	vfmadd132ss	%xmm8, %xmm0, %xmm1
	vfmadd132ss	%xmm7, %xmm0, %xmm4
	vfmadd132ss	%xmm6, %xmm0, %xmm3
	vfmadd132ss	%xmm5, %xmm0, %xmm2
	cmpq	%rax, %rdx
	jne	.L66
	addq	$16, %rcx
	vmovss	%xmm1, (%rsi)
	addq	$16, %rsi
	vmovss	%xmm4, -12(%rsi)
	vmovss	%xmm3, -8(%rsi)
	vmovss	%xmm2, -4(%rsi)
	cmpq	%rcx, %rbp
	jne	.L67
	movq	8(%rsp), %rbp
	.cfi_restore 6
	andq	$-4, %rdi
	leaq	4(%rdi), %rcx
.L65:
	cmpq	%rbx, %rcx
	jnb	.L82
	leaq	60(%r9), %r8
	leaq	-4(%r9), %rdx
.L70:
	movq	%r8, %rsi
	vmovss	64(%r9), %xmm0
	vmovss	(%r10,%rcx,4), %xmm1
	movq	%r8, %rax
	subq	%rdx, %rsi
	andl	$4, %esi
	je	.L69
	leaq	-4(%r8), %rax
	vfmadd213ss	(%r8), %xmm1, %xmm0
	cmpq	%rax, %rdx
	je	.L81
	.p2align 5
	.p2align 4
	.p2align 3
.L69:
	vfmadd213ss	(%rax), %xmm1, %xmm0
	subq	$8, %rax
	vfmadd213ss	4(%rax), %xmm1, %xmm0
	cmpq	%rax, %rdx
	jne	.L69
.L81:
	vmovss	%xmm0, (%r11,%rcx,4)
	incq	%rcx
	cmpq	%rcx, %rbx
	jne	.L70
.L82:
	movq	(%rsp), %rbx
	addq	$16, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L71:
	.cfi_restore_state
	xorl	%ecx, %ecx
	jmp	.L65
	.cfi_endproc
.LFE30:
	.size	poly_horner4, .-poly_horner4
	.p2align 4
	.type	median5, @function
median5:
.LFB31:
	.cfi_startproc
	xorl	%esi, %esi
	movq	%rdi, %rdx
	cmpq	$4, %rsi
	je	.L85
.L92:
	movl	$3, %eax
	subl	%esi, %eax
	addq	%rsi, %rax
	leaq	8(%rdi,%rax,8), %rcx
	movq	%rdx, %rax
.L88:
	vmovsd	8(%rax), %xmm1
	vmovsd	(%rdx), %xmm0
	vcomisd	%xmm1, %xmm0
	jbe	.L86
	vmovsd	%xmm1, (%rdx)
	vmovsd	%xmm0, 8(%rax)
.L86:
	addq	$8, %rax
	cmpq	%rcx, %rax
	jne	.L88
	incq	%rsi
	addq	$8, %rdx
	cmpq	$4, %rsi
	jne	.L92
.L85:
	vmovsd	16(%rdi), %xmm0
	ret
	.cfi_endproc
.LFE31:
	.size	median5, .-median5
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC4:
	.string	"sum  %-4s %8.3f ns/el\n"
	.text
	.p2align 4
	.type	bench_sum, @function
bench_sum:
.LFB32:
	.cfi_startproc
	pushq	%r13
	.cfi_def_cfa_offset 16
	.cfi_offset 13, -16
	pushq	%r12
	.cfi_def_cfa_offset 24
	.cfi_offset 12, -24
	pushq	%rbp
	.cfi_def_cfa_offset 32
	.cfi_offset 6, -32
	movq	%rdi, %r13
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	leaq	a(%rip), %rdi
	subq	$88, %rsp
	.cfi_def_cfa_offset 128
	movq	%fs:40, %rbp
	movq	%rbp, 72(%rsp)
	movq	%rsi, %rbp
	movl	$1000000, %esi
	call	*%rbp
	leaq	32(%rsp), %rbx
	leaq	72(%rsp), %r12
	vmovss	%xmm0, sink(%rip)
.L94:
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	addq	$8, %rbx
	call	clock_gettime@PLT
	vxorps	%xmm1, %xmm1, %xmm1
	vcvtsi2sdq	24(%rsp), %xmm1, %xmm2
	vcvtsi2sdq	16(%rsp), %xmm1, %xmm0
	vfmadd132sd	.LC1(%rip), %xmm0, %xmm2
	movl	$1000000, %esi
	leaq	a(%rip), %rdi
	vmovsd	%xmm2, 8(%rsp)
	call	*%rbp
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	vmovss	%xmm0, sink(%rip)
	call	clock_gettime@PLT
	vxorps	%xmm1, %xmm1, %xmm1
	vcvtsi2sdq	24(%rsp), %xmm1, %xmm0
	vcvtsi2sdq	16(%rsp), %xmm1, %xmm2
	vfmadd132sd	.LC1(%rip), %xmm2, %xmm0
	vsubsd	8(%rsp), %xmm0, %xmm0
	vmovsd	%xmm0, -8(%rbx)
	cmpq	%r12, %rbx
	jne	.L94
	leaq	32(%rsp), %rdi
	call	median5
	movq	72(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L99
	vmulsd	.LC2(%rip), %xmm0, %xmm0
	movq	%r13, %rsi
	leaq	.LC4(%rip), %rdi
	movl	$1, %eax
	vdivsd	.LC3(%rip), %xmm0, %xmm0
	addq	$88, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 40
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	jmp	printf@PLT
.L99:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE32:
	.size	bench_sum, .-bench_sum
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"poly %-7s %8.3f ns/el, checksum=%g\n"
	.text
	.p2align 4
	.type	bench_poly, @function
bench_poly:
.LFB33:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	leaq	c(%rip), %rcx
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	leaq	y(%rip), %rbx
	subq	$88, %rsp
	.cfi_def_cfa_offset 144
	movl	$1000000, %edx
	leaq	4000000(%rbx), %r15
	movq	%rbx, %r12
	movq	%rdi, 8(%rsp)
	leaq	32(%rsp), %r14
	leaq	x(%rip), %rdi
	leaq	72(%rsp), %r13
	movq	%fs:40, %rbp
	movq	%rbp, 72(%rsp)
	movq	%rsi, %rbp
	movq	%rbx, %rsi
	call	*%rbp
.L102:
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	vxorps	%xmm2, %xmm2, %xmm2
	vcvtsi2sdq	16(%rsp), %xmm2, %xmm0
	vcvtsi2sdq	24(%rsp), %xmm2, %xmm1
	vfmadd132sd	.LC1(%rip), %xmm0, %xmm1
	movq	%rbx, %rsi
	leaq	c(%rip), %rcx
	movl	$1000000, %edx
	leaq	x(%rip), %rdi
	movq	%r12, %rbx
	vmovsd	%xmm1, (%rsp)
	call	*%rbp
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	vxorps	%xmm2, %xmm2, %xmm2
	vcvtsi2sdq	16(%rsp), %xmm2, %xmm1
	vcvtsi2sdq	24(%rsp), %xmm2, %xmm0
	vfmadd132sd	.LC1(%rip), %xmm1, %xmm0
	leaq	y(%rip), %rax
	vxorps	%xmm1, %xmm1, %xmm1
	vsubsd	(%rsp), %xmm0, %xmm0
	vmovsd	%xmm0, (%r14)
	.p2align 5
	.p2align 4
	.p2align 3
.L101:
	vaddss	(%rax), %xmm1, %xmm1
	addq	$8, %rax
	vaddss	-4(%rax), %xmm1, %xmm1
	cmpq	%rax, %r15
	jne	.L101
	addq	$8, %r14
	cmpq	%r13, %r14
	jne	.L102
	vmovss	%xmm1, sink(%rip)
	vcvtss2sd	%xmm1, %xmm1, %xmm1
	leaq	32(%rsp), %rdi
	vmovsd	%xmm1, (%rsp)
	call	median5
	vmovsd	(%rsp), %xmm1
	movq	72(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L109
	vmulsd	.LC2(%rip), %xmm0, %xmm0
	movq	8(%rsp), %rsi
	leaq	.LC5(%rip), %rdi
	movl	$2, %eax
	vdivsd	.LC3(%rip), %xmm0, %xmm0
	addq	$88, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%rbp
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	jmp	printf@PLT
.L109:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE33:
	.size	bench_poly, .-bench_poly
	.section	.rodata.str1.1
.LC9:
	.string	"k1"
.LC10:
	.string	"k2"
.LC11:
	.string	"k4"
.LC12:
	.string	"k8"
.LC13:
	.string	"horner"
.LC14:
	.string	"estrin"
.LC15:
	.string	"horner4"
.LC17:
	.string	"maxdiff horner/estrin = %g\n"
.LC18:
	.string	"maxdiff horner/horner4 = %g\n"
.LC19:
	.string	"sum diff k1/k8 = %g\n"
.LC20:
	.string	"sink = %g\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB34:
	.cfi_startproc
	vmovss	.LC6(%rip), %xmm4
	vmovss	.LC7(%rip), %xmm3
	vmovss	.LC8(%rip), %xmm2
	vxorps	%xmm1, %xmm1, %xmm1
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	xorl	%ecx, %ecx
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	movabsq	$2361183241434822607, %rsi
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	leaq	x(%rip), %rbx
	.p2align 4
	.p2align 3
.L111:
	movq	%rcx, %rdx
	shrq	$3, %rdx
	movq	%rdx, %rax
	mulq	%rsi
	movq	%rcx, %rax
	shrq	$4, %rdx
	imulq	$1000, %rdx, %rdx
	subq	%rdx, %rax
	vcvtsi2ssq	%rax, %xmm1, %xmm0
	vdivss	%xmm4, %xmm0, %xmm0
	leaq	a(%rip), %rax
	vmovss	%xmm0, (%rax,%rcx,4)
	vcvtsi2ssq	%rcx, %xmm1, %xmm0
	vaddss	%xmm0, %xmm0, %xmm0
	vdivss	%xmm3, %xmm0, %xmm0
	vsubss	%xmm2, %xmm0, %xmm0
	vmovss	%xmm0, (%rbx,%rcx,4)
	incq	%rcx
	cmpq	$1000000, %rcx
	jne	.L111
	movl	$1, %eax
	leaq	-4+c(%rip), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L112:
	vcvtsi2ssl	%eax, %xmm1, %xmm0
	vdivss	%xmm0, %xmm2, %xmm0
	vmovss	%xmm0, (%rdx,%rax,4)
	incq	%rax
	cmpq	$18, %rax
	jne	.L112
	leaq	sum_k1(%rip), %rsi
	leaq	.LC9(%rip), %rdi
	leaq	y(%rip), %rbp
	call	bench_sum
	leaq	sum_k2(%rip), %rsi
	leaq	.LC10(%rip), %rdi
	call	bench_sum
	leaq	sum_k4(%rip), %rsi
	leaq	.LC11(%rip), %rdi
	call	bench_sum
	leaq	sum_k8(%rip), %rsi
	leaq	.LC12(%rip), %rdi
	call	bench_sum
	leaq	poly_horner(%rip), %rsi
	leaq	.LC13(%rip), %rdi
	call	bench_poly
	leaq	poly_estrin(%rip), %rsi
	leaq	.LC14(%rip), %rdi
	call	bench_poly
	leaq	poly_horner4(%rip), %rsi
	leaq	.LC15(%rip), %rdi
	call	bench_poly
	vmovss	64+c(%rip), %xmm3
	xorl	%ecx, %ecx
	leaq	-4+c(%rip), %rdx
	.p2align 4
	.p2align 3
.L114:
	leaq	60+c(%rip), %rax
	vmovss	(%rbx,%rcx,4), %xmm2
	vmovaps	%xmm3, %xmm0
	movq	%rax, %rsi
	subq	%rdx, %rsi
	andl	$4, %esi
	je	.L113
	subq	$4, %rax
	vmovaps	%xmm2, %xmm0
	vfmadd213ss	60+c(%rip), %xmm3, %xmm0
	cmpq	%rax, %rdx
	je	.L131
	.p2align 5
	.p2align 4
	.p2align 3
.L113:
	vfmadd213ss	(%rax), %xmm2, %xmm0
	subq	$8, %rax
	vfmadd213ss	4(%rax), %xmm2, %xmm0
	cmpq	%rax, %rdx
	jne	.L113
.L131:
	vmovss	%xmm0, 0(%rbp,%rcx,4)
	incq	%rcx
	cmpq	$1000000, %rcx
	jne	.L114
	leaq	y2(%rip), %r12
	leaq	c(%rip), %rcx
	movl	$1000000, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	poly_estrin
	vxorps	%xmm2, %xmm2, %xmm2
	xorl	%eax, %eax
	.p2align 6
	.p2align 4
	.p2align 3
.L115:
	vmovss	0(%rbp,%rax,4), %xmm0
	vsubss	(%r12,%rax,4), %xmm0, %xmm0
	incq	%rax
	vandps	.LC16(%rip), %xmm0, %xmm0
	vmaxss	%xmm2, %xmm0, %xmm2
	cmpq	$1000000, %rax
	jne	.L115
	vcvtss2sd	%xmm2, %xmm2, %xmm0
	leaq	.LC17(%rip), %rdi
	movl	$1, %eax
	call	printf@PLT
	leaq	c(%rip), %rcx
	movl	$1000000, %edx
	movq	%r12, %rsi
	movq	%rbx, %rdi
	call	poly_horner4
	vxorps	%xmm2, %xmm2, %xmm2
	xorl	%eax, %eax
	.p2align 6
	.p2align 4
	.p2align 3
.L116:
	vmovss	0(%rbp,%rax,4), %xmm0
	vsubss	(%r12,%rax,4), %xmm0, %xmm0
	incq	%rax
	vandps	.LC16(%rip), %xmm0, %xmm0
	vmaxss	%xmm2, %xmm0, %xmm2
	cmpq	$1000000, %rax
	jne	.L116
	vcvtss2sd	%xmm2, %xmm2, %xmm0
	leaq	.LC18(%rip), %rdi
	movl	$1, %eax
	vzeroupper
	call	printf@PLT
	leaq	a(%rip), %rax
	vxorps	%xmm8, %xmm8, %xmm8
	leaq	4000000(%rax), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L117:
	vaddss	(%rax), %xmm8, %xmm8
	addq	$8, %rax
	vaddss	-4(%rax), %xmm8, %xmm8
	cmpq	%rax, %rdx
	jne	.L117
	movl	$1000000, %esi
	leaq	a(%rip), %rdi
	call	sum_k8
	leaq	.LC19(%rip), %rdi
	movl	$1, %eax
	vsubss	%xmm0, %xmm8, %xmm0
	vandps	.LC16(%rip), %xmm0, %xmm0
	vcvtss2sd	%xmm0, %xmm0, %xmm0
	call	printf@PLT
	vxorps	%xmm1, %xmm1, %xmm1
	leaq	.LC20(%rip), %rdi
	movl	$1, %eax
	vcvtss2sd	sink(%rip), %xmm1, %xmm0
	call	printf@PLT
	popq	%rbx
	.cfi_def_cfa_offset 24
	xorl	%eax, %eax
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE34:
	.size	main, .-main
	.local	sink
	.comm	sink,4,4
	.local	c
	.comm	c,68,32
	.local	y2
	.comm	y2,4000000,32
	.local	y
	.comm	y,4000000,32
	.local	x
	.comm	x,4000000,32
	.local	a
	.comm	a,4000000,32
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC1:
	.long	-400107883
	.long	1041313291
	.align 8
.LC2:
	.long	0
	.long	1104006501
	.align 8
.LC3:
	.long	0
	.long	1093567616
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC6:
	.long	1148846080
	.align 4
.LC7:
	.long	1232348160
	.align 4
.LC8:
	.long	1065353216
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC16:
	.long	2147483647
	.long	0
	.long	0
	.long	0
	.ident	"GCC: (GNU) 16.2.1 20261122"
	.section	.note.GNU-stack,"",@progbits
