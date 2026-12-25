
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	0000c297          	auipc	t0,0xc
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc020c000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	0000c297          	auipc	t0,0xc
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc020c008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)

    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c020b2b7          	lui	t0,0xc020b
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c020b137          	lui	sp,0xc020b

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 跳转到 kern_init
    lui t0, %hi(kern_init)
ffffffffc0200040:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc0200044:	04a28293          	addi	t0,t0,74 # ffffffffc020004a <kern_init>
    jr t0
ffffffffc0200048:	8282                	jr	t0

ffffffffc020004a <kern_init>:
void grade_backtrace(void);

int kern_init(void)
{
    extern char edata[], end[];
    memset(edata, 0, end - edata);
ffffffffc020004a:	000ab517          	auipc	a0,0xab
ffffffffc020004e:	f3650513          	addi	a0,a0,-202 # ffffffffc02aaf80 <buf>
ffffffffc0200052:	000af617          	auipc	a2,0xaf
ffffffffc0200056:	40e60613          	addi	a2,a2,1038 # ffffffffc02af460 <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16 # ffffffffc020aff0 <bootstack+0x1ff0>
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	40b050ef          	jal	ffffffffc0205c6c <memset>
    cons_init(); // init the console
ffffffffc0200066:	4cc000ef          	jal	ffffffffc0200532 <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006a:	00006597          	auipc	a1,0x6
ffffffffc020006e:	c2e58593          	addi	a1,a1,-978 # ffffffffc0205c98 <etext+0x2>
ffffffffc0200072:	00006517          	auipc	a0,0x6
ffffffffc0200076:	c4650513          	addi	a0,a0,-954 # ffffffffc0205cb8 <etext+0x22>
ffffffffc020007a:	12e000ef          	jal	ffffffffc02001a8 <cprintf>

    print_kerninfo();
ffffffffc020007e:	170000ef          	jal	ffffffffc02001ee <print_kerninfo>

    // grade_backtrace();

    dtb_init(); // init dtb
ffffffffc0200082:	522000ef          	jal	ffffffffc02005a4 <dtb_init>

    pmm_init(); // init physical memory management
ffffffffc0200086:	5c6020ef          	jal	ffffffffc020264c <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0ab000ef          	jal	ffffffffc0200934 <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0a9000ef          	jal	ffffffffc0200936 <idt_init>

    vmm_init(); // init virtual memory management
ffffffffc0200092:	10b030ef          	jal	ffffffffc020399c <vmm_init>
    sched_init();
ffffffffc0200096:	3c8050ef          	jal	ffffffffc020545e <sched_init>
    proc_init(); // init process table
ffffffffc020009a:	2d8040ef          	jal	ffffffffc0204372 <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009e:	44c000ef          	jal	ffffffffc02004ea <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc02000a2:	087000ef          	jal	ffffffffc0200928 <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a6:	64d030ef          	jal	ffffffffc0203ef2 <cpu_idle>

ffffffffc02000aa <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000aa:	715d                	addi	sp,sp,-80
ffffffffc02000ac:	e486                	sd	ra,72(sp)
ffffffffc02000ae:	e0a2                	sd	s0,64(sp)
ffffffffc02000b0:	fc26                	sd	s1,56(sp)
ffffffffc02000b2:	f84a                	sd	s2,48(sp)
ffffffffc02000b4:	f44e                	sd	s3,40(sp)
ffffffffc02000b6:	f052                	sd	s4,32(sp)
ffffffffc02000b8:	ec56                	sd	s5,24(sp)
ffffffffc02000ba:	e85a                	sd	s6,16(sp)
    if (prompt != NULL) {
ffffffffc02000bc:	c901                	beqz	a0,ffffffffc02000cc <readline+0x22>
ffffffffc02000be:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000c0:	00006517          	auipc	a0,0x6
ffffffffc02000c4:	c0050513          	addi	a0,a0,-1024 # ffffffffc0205cc0 <etext+0x2a>
ffffffffc02000c8:	0e0000ef          	jal	ffffffffc02001a8 <cprintf>
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
            cputchar(c);
            buf[i ++] = c;
ffffffffc02000cc:	4401                	li	s0,0
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ce:	44fd                	li	s1,31
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000d0:	4921                	li	s2,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000d2:	4a29                	li	s4,10
ffffffffc02000d4:	4ab5                	li	s5,13
            buf[i ++] = c;
ffffffffc02000d6:	000abb17          	auipc	s6,0xab
ffffffffc02000da:	eaab0b13          	addi	s6,s6,-342 # ffffffffc02aaf80 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000de:	3fe00993          	li	s3,1022
        c = getchar();
ffffffffc02000e2:	0fc000ef          	jal	ffffffffc02001de <getchar>
        if (c < 0) {
ffffffffc02000e6:	02054363          	bltz	a0,ffffffffc020010c <readline+0x62>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ea:	02a4d363          	bge	s1,a0,ffffffffc0200110 <readline+0x66>
ffffffffc02000ee:	fe89cae3          	blt	s3,s0,ffffffffc02000e2 <readline+0x38>
            cputchar(c);
ffffffffc02000f2:	e42a                	sd	a0,8(sp)
ffffffffc02000f4:	0e8000ef          	jal	ffffffffc02001dc <cputchar>
            buf[i ++] = c;
ffffffffc02000f8:	6522                	ld	a0,8(sp)
ffffffffc02000fa:	008b07b3          	add	a5,s6,s0
ffffffffc02000fe:	2405                	addiw	s0,s0,1
ffffffffc0200100:	00a78023          	sb	a0,0(a5)
        c = getchar();
ffffffffc0200104:	0da000ef          	jal	ffffffffc02001de <getchar>
        if (c < 0) {
ffffffffc0200108:	fe0551e3          	bgez	a0,ffffffffc02000ea <readline+0x40>
            return NULL;
ffffffffc020010c:	4501                	li	a0,0
ffffffffc020010e:	a089                	j	ffffffffc0200150 <readline+0xa6>
        else if (c == '\b' && i > 0) {
ffffffffc0200110:	03251363          	bne	a0,s2,ffffffffc0200136 <readline+0x8c>
ffffffffc0200114:	e821                	bnez	s0,ffffffffc0200164 <readline+0xba>
        c = getchar();
ffffffffc0200116:	0c8000ef          	jal	ffffffffc02001de <getchar>
        if (c < 0) {
ffffffffc020011a:	fe0549e3          	bltz	a0,ffffffffc020010c <readline+0x62>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc020011e:	fea4d9e3          	bge	s1,a0,ffffffffc0200110 <readline+0x66>
            cputchar(c);
ffffffffc0200122:	e42a                	sd	a0,8(sp)
ffffffffc0200124:	0b8000ef          	jal	ffffffffc02001dc <cputchar>
            buf[i ++] = c;
ffffffffc0200128:	6522                	ld	a0,8(sp)
ffffffffc020012a:	008b07b3          	add	a5,s6,s0
ffffffffc020012e:	2405                	addiw	s0,s0,1
ffffffffc0200130:	00a78023          	sb	a0,0(a5)
ffffffffc0200134:	bfc1                	j	ffffffffc0200104 <readline+0x5a>
        else if (c == '\n' || c == '\r') {
ffffffffc0200136:	01450463          	beq	a0,s4,ffffffffc020013e <readline+0x94>
ffffffffc020013a:	fb5514e3          	bne	a0,s5,ffffffffc02000e2 <readline+0x38>
            cputchar(c);
ffffffffc020013e:	09e000ef          	jal	ffffffffc02001dc <cputchar>
            buf[i] = '\0';
ffffffffc0200142:	000ab517          	auipc	a0,0xab
ffffffffc0200146:	e3e50513          	addi	a0,a0,-450 # ffffffffc02aaf80 <buf>
ffffffffc020014a:	942a                	add	s0,s0,a0
ffffffffc020014c:	00040023          	sb	zero,0(s0)
            return buf;
        }
    }
}
ffffffffc0200150:	60a6                	ld	ra,72(sp)
ffffffffc0200152:	6406                	ld	s0,64(sp)
ffffffffc0200154:	74e2                	ld	s1,56(sp)
ffffffffc0200156:	7942                	ld	s2,48(sp)
ffffffffc0200158:	79a2                	ld	s3,40(sp)
ffffffffc020015a:	7a02                	ld	s4,32(sp)
ffffffffc020015c:	6ae2                	ld	s5,24(sp)
ffffffffc020015e:	6b42                	ld	s6,16(sp)
ffffffffc0200160:	6161                	addi	sp,sp,80
ffffffffc0200162:	8082                	ret
            cputchar(c);
ffffffffc0200164:	854a                	mv	a0,s2
ffffffffc0200166:	076000ef          	jal	ffffffffc02001dc <cputchar>
            i --;
ffffffffc020016a:	347d                	addiw	s0,s0,-1
ffffffffc020016c:	bf9d                	j	ffffffffc02000e2 <readline+0x38>

ffffffffc020016e <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020016e:	1141                	addi	sp,sp,-16
ffffffffc0200170:	e022                	sd	s0,0(sp)
ffffffffc0200172:	e406                	sd	ra,8(sp)
ffffffffc0200174:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200176:	3be000ef          	jal	ffffffffc0200534 <cons_putc>
    (*cnt)++;
ffffffffc020017a:	401c                	lw	a5,0(s0)
}
ffffffffc020017c:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020017e:	2785                	addiw	a5,a5,1
ffffffffc0200180:	c01c                	sw	a5,0(s0)
}
ffffffffc0200182:	6402                	ld	s0,0(sp)
ffffffffc0200184:	0141                	addi	sp,sp,16
ffffffffc0200186:	8082                	ret

ffffffffc0200188 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200188:	1101                	addi	sp,sp,-32
ffffffffc020018a:	862a                	mv	a2,a0
ffffffffc020018c:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020018e:	00000517          	auipc	a0,0x0
ffffffffc0200192:	fe050513          	addi	a0,a0,-32 # ffffffffc020016e <cputch>
ffffffffc0200196:	006c                	addi	a1,sp,12
{
ffffffffc0200198:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc020019a:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020019c:	6ae050ef          	jal	ffffffffc020584a <vprintfmt>
    return cnt;
}
ffffffffc02001a0:	60e2                	ld	ra,24(sp)
ffffffffc02001a2:	4532                	lw	a0,12(sp)
ffffffffc02001a4:	6105                	addi	sp,sp,32
ffffffffc02001a6:	8082                	ret

ffffffffc02001a8 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc02001a8:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc02001aa:	02810313          	addi	t1,sp,40
{
ffffffffc02001ae:	f42e                	sd	a1,40(sp)
ffffffffc02001b0:	f832                	sd	a2,48(sp)
ffffffffc02001b2:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001b4:	862a                	mv	a2,a0
ffffffffc02001b6:	004c                	addi	a1,sp,4
ffffffffc02001b8:	00000517          	auipc	a0,0x0
ffffffffc02001bc:	fb650513          	addi	a0,a0,-74 # ffffffffc020016e <cputch>
ffffffffc02001c0:	869a                	mv	a3,t1
{
ffffffffc02001c2:	ec06                	sd	ra,24(sp)
ffffffffc02001c4:	e0ba                	sd	a4,64(sp)
ffffffffc02001c6:	e4be                	sd	a5,72(sp)
ffffffffc02001c8:	e8c2                	sd	a6,80(sp)
ffffffffc02001ca:	ecc6                	sd	a7,88(sp)
    int cnt = 0;
ffffffffc02001cc:	c202                	sw	zero,4(sp)
    va_start(ap, fmt);
ffffffffc02001ce:	e41a                	sd	t1,8(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001d0:	67a050ef          	jal	ffffffffc020584a <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001d4:	60e2                	ld	ra,24(sp)
ffffffffc02001d6:	4512                	lw	a0,4(sp)
ffffffffc02001d8:	6125                	addi	sp,sp,96
ffffffffc02001da:	8082                	ret

ffffffffc02001dc <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001dc:	aea1                	j	ffffffffc0200534 <cons_putc>

ffffffffc02001de <getchar>:
    return cnt;
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001de:	1141                	addi	sp,sp,-16
ffffffffc02001e0:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc02001e2:	386000ef          	jal	ffffffffc0200568 <cons_getc>
ffffffffc02001e6:	dd75                	beqz	a0,ffffffffc02001e2 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001e8:	60a2                	ld	ra,8(sp)
ffffffffc02001ea:	0141                	addi	sp,sp,16
ffffffffc02001ec:	8082                	ret

ffffffffc02001ee <print_kerninfo>:
/* *
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void) {
ffffffffc02001ee:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001f0:	00006517          	auipc	a0,0x6
ffffffffc02001f4:	ad850513          	addi	a0,a0,-1320 # ffffffffc0205cc8 <etext+0x32>
void print_kerninfo(void) {
ffffffffc02001f8:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001fa:	fafff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001fe:	00000597          	auipc	a1,0x0
ffffffffc0200202:	e4c58593          	addi	a1,a1,-436 # ffffffffc020004a <kern_init>
ffffffffc0200206:	00006517          	auipc	a0,0x6
ffffffffc020020a:	ae250513          	addi	a0,a0,-1310 # ffffffffc0205ce8 <etext+0x52>
ffffffffc020020e:	f9bff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200212:	00006597          	auipc	a1,0x6
ffffffffc0200216:	a8458593          	addi	a1,a1,-1404 # ffffffffc0205c96 <etext>
ffffffffc020021a:	00006517          	auipc	a0,0x6
ffffffffc020021e:	aee50513          	addi	a0,a0,-1298 # ffffffffc0205d08 <etext+0x72>
ffffffffc0200222:	f87ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200226:	000ab597          	auipc	a1,0xab
ffffffffc020022a:	d5a58593          	addi	a1,a1,-678 # ffffffffc02aaf80 <buf>
ffffffffc020022e:	00006517          	auipc	a0,0x6
ffffffffc0200232:	afa50513          	addi	a0,a0,-1286 # ffffffffc0205d28 <etext+0x92>
ffffffffc0200236:	f73ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc020023a:	000af597          	auipc	a1,0xaf
ffffffffc020023e:	22658593          	addi	a1,a1,550 # ffffffffc02af460 <end>
ffffffffc0200242:	00006517          	auipc	a0,0x6
ffffffffc0200246:	b0650513          	addi	a0,a0,-1274 # ffffffffc0205d48 <etext+0xb2>
ffffffffc020024a:	f5fff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020024e:	00000717          	auipc	a4,0x0
ffffffffc0200252:	dfc70713          	addi	a4,a4,-516 # ffffffffc020004a <kern_init>
ffffffffc0200256:	000af797          	auipc	a5,0xaf
ffffffffc020025a:	60978793          	addi	a5,a5,1545 # ffffffffc02af85f <end+0x3ff>
ffffffffc020025e:	8f99                	sub	a5,a5,a4
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200260:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc0200264:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200266:	3ff5f593          	andi	a1,a1,1023
ffffffffc020026a:	95be                	add	a1,a1,a5
ffffffffc020026c:	85a9                	srai	a1,a1,0xa
ffffffffc020026e:	00006517          	auipc	a0,0x6
ffffffffc0200272:	afa50513          	addi	a0,a0,-1286 # ffffffffc0205d68 <etext+0xd2>
}
ffffffffc0200276:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200278:	bf05                	j	ffffffffc02001a8 <cprintf>

ffffffffc020027a <print_stackframe>:
 * Note that, the length of ebp-chain is limited. In boot/bootasm.S, before
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void) {
ffffffffc020027a:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc020027c:	00006617          	auipc	a2,0x6
ffffffffc0200280:	b1c60613          	addi	a2,a2,-1252 # ffffffffc0205d98 <etext+0x102>
ffffffffc0200284:	04d00593          	li	a1,77
ffffffffc0200288:	00006517          	auipc	a0,0x6
ffffffffc020028c:	b2850513          	addi	a0,a0,-1240 # ffffffffc0205db0 <etext+0x11a>
void print_stackframe(void) {
ffffffffc0200290:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc0200292:	1a8000ef          	jal	ffffffffc020043a <__panic>

ffffffffc0200296 <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc0200296:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i ++) {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200298:	00006617          	auipc	a2,0x6
ffffffffc020029c:	b3060613          	addi	a2,a2,-1232 # ffffffffc0205dc8 <etext+0x132>
ffffffffc02002a0:	00006597          	auipc	a1,0x6
ffffffffc02002a4:	b4858593          	addi	a1,a1,-1208 # ffffffffc0205de8 <etext+0x152>
ffffffffc02002a8:	00006517          	auipc	a0,0x6
ffffffffc02002ac:	b4850513          	addi	a0,a0,-1208 # ffffffffc0205df0 <etext+0x15a>
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002b0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002b2:	ef7ff0ef          	jal	ffffffffc02001a8 <cprintf>
ffffffffc02002b6:	00006617          	auipc	a2,0x6
ffffffffc02002ba:	b4a60613          	addi	a2,a2,-1206 # ffffffffc0205e00 <etext+0x16a>
ffffffffc02002be:	00006597          	auipc	a1,0x6
ffffffffc02002c2:	b6a58593          	addi	a1,a1,-1174 # ffffffffc0205e28 <etext+0x192>
ffffffffc02002c6:	00006517          	auipc	a0,0x6
ffffffffc02002ca:	b2a50513          	addi	a0,a0,-1238 # ffffffffc0205df0 <etext+0x15a>
ffffffffc02002ce:	edbff0ef          	jal	ffffffffc02001a8 <cprintf>
ffffffffc02002d2:	00006617          	auipc	a2,0x6
ffffffffc02002d6:	b6660613          	addi	a2,a2,-1178 # ffffffffc0205e38 <etext+0x1a2>
ffffffffc02002da:	00006597          	auipc	a1,0x6
ffffffffc02002de:	b7e58593          	addi	a1,a1,-1154 # ffffffffc0205e58 <etext+0x1c2>
ffffffffc02002e2:	00006517          	auipc	a0,0x6
ffffffffc02002e6:	b0e50513          	addi	a0,a0,-1266 # ffffffffc0205df0 <etext+0x15a>
ffffffffc02002ea:	ebfff0ef          	jal	ffffffffc02001a8 <cprintf>
    }
    return 0;
}
ffffffffc02002ee:	60a2                	ld	ra,8(sp)
ffffffffc02002f0:	4501                	li	a0,0
ffffffffc02002f2:	0141                	addi	sp,sp,16
ffffffffc02002f4:	8082                	ret

ffffffffc02002f6 <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int
mon_kerninfo(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002f6:	1141                	addi	sp,sp,-16
ffffffffc02002f8:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002fa:	ef5ff0ef          	jal	ffffffffc02001ee <print_kerninfo>
    return 0;
}
ffffffffc02002fe:	60a2                	ld	ra,8(sp)
ffffffffc0200300:	4501                	li	a0,0
ffffffffc0200302:	0141                	addi	sp,sp,16
ffffffffc0200304:	8082                	ret

ffffffffc0200306 <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int
mon_backtrace(int argc, char **argv, struct trapframe *tf) {
ffffffffc0200306:	1141                	addi	sp,sp,-16
ffffffffc0200308:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc020030a:	f71ff0ef          	jal	ffffffffc020027a <print_stackframe>
    return 0;
}
ffffffffc020030e:	60a2                	ld	ra,8(sp)
ffffffffc0200310:	4501                	li	a0,0
ffffffffc0200312:	0141                	addi	sp,sp,16
ffffffffc0200314:	8082                	ret

ffffffffc0200316 <kmonitor>:
kmonitor(struct trapframe *tf) {
ffffffffc0200316:	7131                	addi	sp,sp,-192
ffffffffc0200318:	e952                	sd	s4,144(sp)
ffffffffc020031a:	8a2a                	mv	s4,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020031c:	00006517          	auipc	a0,0x6
ffffffffc0200320:	b4c50513          	addi	a0,a0,-1204 # ffffffffc0205e68 <etext+0x1d2>
kmonitor(struct trapframe *tf) {
ffffffffc0200324:	fd06                	sd	ra,184(sp)
ffffffffc0200326:	f922                	sd	s0,176(sp)
ffffffffc0200328:	f526                	sd	s1,168(sp)
ffffffffc020032a:	f14a                	sd	s2,160(sp)
ffffffffc020032c:	ed4e                	sd	s3,152(sp)
ffffffffc020032e:	e556                	sd	s5,136(sp)
ffffffffc0200330:	e15a                	sd	s6,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc0200332:	e77ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc0200336:	00006517          	auipc	a0,0x6
ffffffffc020033a:	b5a50513          	addi	a0,a0,-1190 # ffffffffc0205e90 <etext+0x1fa>
ffffffffc020033e:	e6bff0ef          	jal	ffffffffc02001a8 <cprintf>
    if (tf != NULL) {
ffffffffc0200342:	000a0563          	beqz	s4,ffffffffc020034c <kmonitor+0x36>
        print_trapframe(tf);
ffffffffc0200346:	8552                	mv	a0,s4
ffffffffc0200348:	7d6000ef          	jal	ffffffffc0200b1e <print_trapframe>
ffffffffc020034c:	00007a97          	auipc	s5,0x7
ffffffffc0200350:	38ca8a93          	addi	s5,s5,908 # ffffffffc02076d8 <commands>
        if (argc == MAXARGS - 1) {
ffffffffc0200354:	49bd                	li	s3,15
        argv[argc ++] = buf;
ffffffffc0200356:	890a                	mv	s2,sp
        if ((buf = readline("K> ")) != NULL) {
ffffffffc0200358:	00006517          	auipc	a0,0x6
ffffffffc020035c:	b6050513          	addi	a0,a0,-1184 # ffffffffc0205eb8 <etext+0x222>
ffffffffc0200360:	d4bff0ef          	jal	ffffffffc02000aa <readline>
ffffffffc0200364:	842a                	mv	s0,a0
ffffffffc0200366:	d96d                	beqz	a0,ffffffffc0200358 <kmonitor+0x42>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200368:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc020036c:	4481                	li	s1,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc020036e:	e99d                	bnez	a1,ffffffffc02003a4 <kmonitor+0x8e>
    int argc = 0;
ffffffffc0200370:	8b26                	mv	s6,s1
    if (argc == 0) {
ffffffffc0200372:	fe0b03e3          	beqz	s6,ffffffffc0200358 <kmonitor+0x42>
ffffffffc0200376:	00007497          	auipc	s1,0x7
ffffffffc020037a:	36248493          	addi	s1,s1,866 # ffffffffc02076d8 <commands>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc020037e:	4401                	li	s0,0
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc0200380:	6582                	ld	a1,0(sp)
ffffffffc0200382:	6088                	ld	a0,0(s1)
ffffffffc0200384:	077050ef          	jal	ffffffffc0205bfa <strcmp>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc0200388:	478d                	li	a5,3
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc020038a:	c149                	beqz	a0,ffffffffc020040c <kmonitor+0xf6>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc020038c:	2405                	addiw	s0,s0,1
ffffffffc020038e:	04e1                	addi	s1,s1,24
ffffffffc0200390:	fef418e3          	bne	s0,a5,ffffffffc0200380 <kmonitor+0x6a>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc0200394:	6582                	ld	a1,0(sp)
ffffffffc0200396:	00006517          	auipc	a0,0x6
ffffffffc020039a:	b5250513          	addi	a0,a0,-1198 # ffffffffc0205ee8 <etext+0x252>
ffffffffc020039e:	e0bff0ef          	jal	ffffffffc02001a8 <cprintf>
    return 0;
ffffffffc02003a2:	bf5d                	j	ffffffffc0200358 <kmonitor+0x42>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02003a4:	00006517          	auipc	a0,0x6
ffffffffc02003a8:	b1c50513          	addi	a0,a0,-1252 # ffffffffc0205ec0 <etext+0x22a>
ffffffffc02003ac:	0af050ef          	jal	ffffffffc0205c5a <strchr>
ffffffffc02003b0:	c901                	beqz	a0,ffffffffc02003c0 <kmonitor+0xaa>
ffffffffc02003b2:	00144583          	lbu	a1,1(s0)
            *buf ++ = '\0';
ffffffffc02003b6:	00040023          	sb	zero,0(s0)
ffffffffc02003ba:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02003bc:	d9d5                	beqz	a1,ffffffffc0200370 <kmonitor+0x5a>
ffffffffc02003be:	b7dd                	j	ffffffffc02003a4 <kmonitor+0x8e>
        if (*buf == '\0') {
ffffffffc02003c0:	00044783          	lbu	a5,0(s0)
ffffffffc02003c4:	d7d5                	beqz	a5,ffffffffc0200370 <kmonitor+0x5a>
        if (argc == MAXARGS - 1) {
ffffffffc02003c6:	03348b63          	beq	s1,s3,ffffffffc02003fc <kmonitor+0xe6>
        argv[argc ++] = buf;
ffffffffc02003ca:	00349793          	slli	a5,s1,0x3
ffffffffc02003ce:	97ca                	add	a5,a5,s2
ffffffffc02003d0:	e380                	sd	s0,0(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc02003d2:	00044583          	lbu	a1,0(s0)
        argv[argc ++] = buf;
ffffffffc02003d6:	2485                	addiw	s1,s1,1
ffffffffc02003d8:	8b26                	mv	s6,s1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc02003da:	e591                	bnez	a1,ffffffffc02003e6 <kmonitor+0xd0>
ffffffffc02003dc:	bf59                	j	ffffffffc0200372 <kmonitor+0x5c>
ffffffffc02003de:	00144583          	lbu	a1,1(s0)
            buf ++;
ffffffffc02003e2:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc02003e4:	d5d1                	beqz	a1,ffffffffc0200370 <kmonitor+0x5a>
ffffffffc02003e6:	00006517          	auipc	a0,0x6
ffffffffc02003ea:	ada50513          	addi	a0,a0,-1318 # ffffffffc0205ec0 <etext+0x22a>
ffffffffc02003ee:	06d050ef          	jal	ffffffffc0205c5a <strchr>
ffffffffc02003f2:	d575                	beqz	a0,ffffffffc02003de <kmonitor+0xc8>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02003f4:	00044583          	lbu	a1,0(s0)
ffffffffc02003f8:	dda5                	beqz	a1,ffffffffc0200370 <kmonitor+0x5a>
ffffffffc02003fa:	b76d                	j	ffffffffc02003a4 <kmonitor+0x8e>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc02003fc:	45c1                	li	a1,16
ffffffffc02003fe:	00006517          	auipc	a0,0x6
ffffffffc0200402:	aca50513          	addi	a0,a0,-1334 # ffffffffc0205ec8 <etext+0x232>
ffffffffc0200406:	da3ff0ef          	jal	ffffffffc02001a8 <cprintf>
ffffffffc020040a:	b7c1                	j	ffffffffc02003ca <kmonitor+0xb4>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc020040c:	00141793          	slli	a5,s0,0x1
ffffffffc0200410:	97a2                	add	a5,a5,s0
ffffffffc0200412:	078e                	slli	a5,a5,0x3
ffffffffc0200414:	97d6                	add	a5,a5,s5
ffffffffc0200416:	6b9c                	ld	a5,16(a5)
ffffffffc0200418:	fffb051b          	addiw	a0,s6,-1
ffffffffc020041c:	8652                	mv	a2,s4
ffffffffc020041e:	002c                	addi	a1,sp,8
ffffffffc0200420:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0) {
ffffffffc0200422:	f2055be3          	bgez	a0,ffffffffc0200358 <kmonitor+0x42>
}
ffffffffc0200426:	70ea                	ld	ra,184(sp)
ffffffffc0200428:	744a                	ld	s0,176(sp)
ffffffffc020042a:	74aa                	ld	s1,168(sp)
ffffffffc020042c:	790a                	ld	s2,160(sp)
ffffffffc020042e:	69ea                	ld	s3,152(sp)
ffffffffc0200430:	6a4a                	ld	s4,144(sp)
ffffffffc0200432:	6aaa                	ld	s5,136(sp)
ffffffffc0200434:	6b0a                	ld	s6,128(sp)
ffffffffc0200436:	6129                	addi	sp,sp,192
ffffffffc0200438:	8082                	ret

ffffffffc020043a <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void
__panic(const char *file, int line, const char *fmt, ...) {
    if (is_panic) {
ffffffffc020043a:	000af317          	auipc	t1,0xaf
ffffffffc020043e:	f9e30313          	addi	t1,t1,-98 # ffffffffc02af3d8 <is_panic>
ffffffffc0200442:	00033e03          	ld	t3,0(t1)
__panic(const char *file, int line, const char *fmt, ...) {
ffffffffc0200446:	715d                	addi	sp,sp,-80
ffffffffc0200448:	ec06                	sd	ra,24(sp)
ffffffffc020044a:	f436                	sd	a3,40(sp)
ffffffffc020044c:	f83a                	sd	a4,48(sp)
ffffffffc020044e:	fc3e                	sd	a5,56(sp)
ffffffffc0200450:	e0c2                	sd	a6,64(sp)
ffffffffc0200452:	e4c6                	sd	a7,72(sp)
    if (is_panic) {
ffffffffc0200454:	020e1c63          	bnez	t3,ffffffffc020048c <__panic+0x52>
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc0200458:	4705                	li	a4,1

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc020045a:	103c                	addi	a5,sp,40
ffffffffc020045c:	e822                	sd	s0,16(sp)
ffffffffc020045e:	8432                	mv	s0,a2
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200460:	862e                	mv	a2,a1
ffffffffc0200462:	85aa                	mv	a1,a0
ffffffffc0200464:	00006517          	auipc	a0,0x6
ffffffffc0200468:	a9c50513          	addi	a0,a0,-1380 # ffffffffc0205f00 <etext+0x26a>
    is_panic = 1;
ffffffffc020046c:	00e33023          	sd	a4,0(t1)
    va_start(ap, fmt);
ffffffffc0200470:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200472:	d37ff0ef          	jal	ffffffffc02001a8 <cprintf>
    vcprintf(fmt, ap);
ffffffffc0200476:	65a2                	ld	a1,8(sp)
ffffffffc0200478:	8522                	mv	a0,s0
ffffffffc020047a:	d0fff0ef          	jal	ffffffffc0200188 <vcprintf>
    cprintf("\n");
ffffffffc020047e:	00006517          	auipc	a0,0x6
ffffffffc0200482:	aa250513          	addi	a0,a0,-1374 # ffffffffc0205f20 <etext+0x28a>
ffffffffc0200486:	d23ff0ef          	jal	ffffffffc02001a8 <cprintf>
ffffffffc020048a:	6442                	ld	s0,16(sp)
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc020048c:	4501                	li	a0,0
ffffffffc020048e:	4581                	li	a1,0
ffffffffc0200490:	4601                	li	a2,0
ffffffffc0200492:	48a1                	li	a7,8
ffffffffc0200494:	00000073          	ecall
    va_end(ap);

panic_dead:
    // No debug monitor here
    sbi_shutdown();
    intr_disable();
ffffffffc0200498:	496000ef          	jal	ffffffffc020092e <intr_disable>
    while (1) {
        kmonitor(NULL);
ffffffffc020049c:	4501                	li	a0,0
ffffffffc020049e:	e79ff0ef          	jal	ffffffffc0200316 <kmonitor>
    while (1) {
ffffffffc02004a2:	bfed                	j	ffffffffc020049c <__panic+0x62>

ffffffffc02004a4 <__warn>:
    }
}

/* __warn - like panic, but don't */
void
__warn(const char *file, int line, const char *fmt, ...) {
ffffffffc02004a4:	715d                	addi	sp,sp,-80
ffffffffc02004a6:	832e                	mv	t1,a1
ffffffffc02004a8:	e822                	sd	s0,16(sp)
    va_list ap;
    va_start(ap, fmt);
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004aa:	85aa                	mv	a1,a0
__warn(const char *file, int line, const char *fmt, ...) {
ffffffffc02004ac:	8432                	mv	s0,a2
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004ae:	00006517          	auipc	a0,0x6
ffffffffc02004b2:	a7a50513          	addi	a0,a0,-1414 # ffffffffc0205f28 <etext+0x292>
ffffffffc02004b6:	861a                	mv	a2,t1
    va_start(ap, fmt);
ffffffffc02004b8:	02810313          	addi	t1,sp,40
__warn(const char *file, int line, const char *fmt, ...) {
ffffffffc02004bc:	ec06                	sd	ra,24(sp)
ffffffffc02004be:	f436                	sd	a3,40(sp)
ffffffffc02004c0:	f83a                	sd	a4,48(sp)
ffffffffc02004c2:	fc3e                	sd	a5,56(sp)
ffffffffc02004c4:	e0c2                	sd	a6,64(sp)
ffffffffc02004c6:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc02004c8:	e41a                	sd	t1,8(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004ca:	cdfff0ef          	jal	ffffffffc02001a8 <cprintf>
    vcprintf(fmt, ap);
ffffffffc02004ce:	65a2                	ld	a1,8(sp)
ffffffffc02004d0:	8522                	mv	a0,s0
ffffffffc02004d2:	cb7ff0ef          	jal	ffffffffc0200188 <vcprintf>
    cprintf("\n");
ffffffffc02004d6:	00006517          	auipc	a0,0x6
ffffffffc02004da:	a4a50513          	addi	a0,a0,-1462 # ffffffffc0205f20 <etext+0x28a>
ffffffffc02004de:	ccbff0ef          	jal	ffffffffc02001a8 <cprintf>
    va_end(ap);
}
ffffffffc02004e2:	60e2                	ld	ra,24(sp)
ffffffffc02004e4:	6442                	ld	s0,16(sp)
ffffffffc02004e6:	6161                	addi	sp,sp,80
ffffffffc02004e8:	8082                	ret

ffffffffc02004ea <clock_init>:
 * clock_init - initialize 8253 clock to interrupt 100 times per second,
 * and then enable IRQ_TIMER.
 * */
void clock_init(void)
{
    set_csr(sie, MIP_STIP);
ffffffffc02004ea:	02000793          	li	a5,32
ffffffffc02004ee:	1047a7f3          	csrrs	a5,sie,a5
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc02004f2:	c0102573          	rdtime	a0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc02004f6:	67e1                	lui	a5,0x18
ffffffffc02004f8:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_matrix_out_size+0xd7e8>
ffffffffc02004fc:	953e                	add	a0,a0,a5
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc02004fe:	4581                	li	a1,0
ffffffffc0200500:	4601                	li	a2,0
ffffffffc0200502:	4881                	li	a7,0
ffffffffc0200504:	00000073          	ecall
    cprintf("++ setup timer interrupts\n");
ffffffffc0200508:	00006517          	auipc	a0,0x6
ffffffffc020050c:	a4050513          	addi	a0,a0,-1472 # ffffffffc0205f48 <etext+0x2b2>
    ticks = 0;
ffffffffc0200510:	000af797          	auipc	a5,0xaf
ffffffffc0200514:	ec07b823          	sd	zero,-304(a5) # ffffffffc02af3e0 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200518:	b941                	j	ffffffffc02001a8 <cprintf>

ffffffffc020051a <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc020051a:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc020051e:	67e1                	lui	a5,0x18
ffffffffc0200520:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_matrix_out_size+0xd7e8>
ffffffffc0200524:	953e                	add	a0,a0,a5
ffffffffc0200526:	4581                	li	a1,0
ffffffffc0200528:	4601                	li	a2,0
ffffffffc020052a:	4881                	li	a7,0
ffffffffc020052c:	00000073          	ecall
ffffffffc0200530:	8082                	ret

ffffffffc0200532 <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc0200532:	8082                	ret

ffffffffc0200534 <cons_putc>:
#include <assert.h>
#include <atomic.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0200534:	100027f3          	csrr	a5,sstatus
ffffffffc0200538:	8b89                	andi	a5,a5,2
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc020053a:	0ff57513          	zext.b	a0,a0
ffffffffc020053e:	e799                	bnez	a5,ffffffffc020054c <cons_putc+0x18>
ffffffffc0200540:	4581                	li	a1,0
ffffffffc0200542:	4601                	li	a2,0
ffffffffc0200544:	4885                	li	a7,1
ffffffffc0200546:	00000073          	ecall
    return 0;
}

static inline void __intr_restore(bool flag)
{
    if (flag)
ffffffffc020054a:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc020054c:	1101                	addi	sp,sp,-32
ffffffffc020054e:	ec06                	sd	ra,24(sp)
ffffffffc0200550:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0200552:	3dc000ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0200556:	6522                	ld	a0,8(sp)
ffffffffc0200558:	4581                	li	a1,0
ffffffffc020055a:	4601                	li	a2,0
ffffffffc020055c:	4885                	li	a7,1
ffffffffc020055e:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc0200562:	60e2                	ld	ra,24(sp)
ffffffffc0200564:	6105                	addi	sp,sp,32
    {
        intr_enable();
ffffffffc0200566:	a6c9                	j	ffffffffc0200928 <intr_enable>

ffffffffc0200568 <cons_getc>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0200568:	100027f3          	csrr	a5,sstatus
ffffffffc020056c:	8b89                	andi	a5,a5,2
ffffffffc020056e:	eb89                	bnez	a5,ffffffffc0200580 <cons_getc+0x18>
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc0200570:	4501                	li	a0,0
ffffffffc0200572:	4581                	li	a1,0
ffffffffc0200574:	4601                	li	a2,0
ffffffffc0200576:	4889                	li	a7,2
ffffffffc0200578:	00000073          	ecall
ffffffffc020057c:	2501                	sext.w	a0,a0
    {
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    return c;
}
ffffffffc020057e:	8082                	ret
int cons_getc(void) {
ffffffffc0200580:	1101                	addi	sp,sp,-32
ffffffffc0200582:	ec06                	sd	ra,24(sp)
        intr_disable();
ffffffffc0200584:	3aa000ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0200588:	4501                	li	a0,0
ffffffffc020058a:	4581                	li	a1,0
ffffffffc020058c:	4601                	li	a2,0
ffffffffc020058e:	4889                	li	a7,2
ffffffffc0200590:	00000073          	ecall
ffffffffc0200594:	2501                	sext.w	a0,a0
ffffffffc0200596:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc0200598:	390000ef          	jal	ffffffffc0200928 <intr_enable>
}
ffffffffc020059c:	60e2                	ld	ra,24(sp)
ffffffffc020059e:	6522                	ld	a0,8(sp)
ffffffffc02005a0:	6105                	addi	sp,sp,32
ffffffffc02005a2:	8082                	ret

ffffffffc02005a4 <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc02005a4:	711d                	addi	sp,sp,-96
    cprintf("DTB Init\n");
ffffffffc02005a6:	00006517          	auipc	a0,0x6
ffffffffc02005aa:	9c250513          	addi	a0,a0,-1598 # ffffffffc0205f68 <etext+0x2d2>
void dtb_init(void) {
ffffffffc02005ae:	ec86                	sd	ra,88(sp)
ffffffffc02005b0:	e8a2                	sd	s0,80(sp)
    cprintf("DTB Init\n");
ffffffffc02005b2:	bf7ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005b6:	0000c597          	auipc	a1,0xc
ffffffffc02005ba:	a4a5b583          	ld	a1,-1462(a1) # ffffffffc020c000 <boot_hartid>
ffffffffc02005be:	00006517          	auipc	a0,0x6
ffffffffc02005c2:	9ba50513          	addi	a0,a0,-1606 # ffffffffc0205f78 <etext+0x2e2>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005c6:	0000c417          	auipc	s0,0xc
ffffffffc02005ca:	a4240413          	addi	s0,s0,-1470 # ffffffffc020c008 <boot_dtb>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005ce:	bdbff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005d2:	600c                	ld	a1,0(s0)
ffffffffc02005d4:	00006517          	auipc	a0,0x6
ffffffffc02005d8:	9b450513          	addi	a0,a0,-1612 # ffffffffc0205f88 <etext+0x2f2>
ffffffffc02005dc:	bcdff0ef          	jal	ffffffffc02001a8 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc02005e0:	601c                	ld	a5,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc02005e2:	00006517          	auipc	a0,0x6
ffffffffc02005e6:	9be50513          	addi	a0,a0,-1602 # ffffffffc0205fa0 <etext+0x30a>
    if (boot_dtb == 0) {
ffffffffc02005ea:	12078463          	beqz	a5,ffffffffc0200712 <dtb_init+0x16e>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc02005ee:	5775                	li	a4,-3
ffffffffc02005f0:	077a                	slli	a4,a4,0x1e
ffffffffc02005f2:	97ba                	add	a5,a5,a4
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc02005f4:	4398                	lw	a4,0(a5)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005f6:	f456                	sd	s5,40(sp)
ffffffffc02005f8:	00ff0ab7          	lui	s5,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02005fc:	0107569b          	srliw	a3,a4,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200600:	0087559b          	srliw	a1,a4,0x8
ffffffffc0200604:	0187151b          	slliw	a0,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200608:	0086969b          	slliw	a3,a3,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020060c:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200610:	0187571b          	srliw	a4,a4,0x18
ffffffffc0200614:	8f49                	or	a4,a4,a0
ffffffffc0200616:	16c2                	slli	a3,a3,0x30
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200618:	0155f5b3          	and	a1,a1,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020061c:	8dd9                	or	a1,a1,a4
    if (magic != 0xd00dfeed) {
ffffffffc020061e:	d00e0637          	lui	a2,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200622:	92c1                	srli	a3,a3,0x30
ffffffffc0200624:	8dd5                	or	a1,a1,a3
    if (magic != 0xd00dfeed) {
ffffffffc0200626:	eed60713          	addi	a4,a2,-275 # ffffffffd00dfeed <end+0xfe30a8d>
ffffffffc020062a:	0ee59863          	bne	a1,a4,ffffffffc020071a <dtb_init+0x176>
ffffffffc020062e:	4794                	lw	a3,8(a5)
ffffffffc0200630:	47d8                	lw	a4,12(a5)
ffffffffc0200632:	e4a6                	sd	s1,72(sp)
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200634:	0106d59b          	srliw	a1,a3,0x10
ffffffffc0200638:	0107561b          	srliw	a2,a4,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020063c:	0086d41b          	srliw	s0,a3,0x8
ffffffffc0200640:	0087549b          	srliw	s1,a4,0x8
ffffffffc0200644:	0186981b          	slliw	a6,a3,0x18
ffffffffc0200648:	0187151b          	slliw	a0,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020064c:	0085959b          	slliw	a1,a1,0x8
ffffffffc0200650:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200654:	0104141b          	slliw	s0,s0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200658:	0186d69b          	srliw	a3,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020065c:	0104949b          	slliw	s1,s1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200660:	0187571b          	srliw	a4,a4,0x18
ffffffffc0200664:	15c2                	slli	a1,a1,0x30
ffffffffc0200666:	1642                	slli	a2,a2,0x30
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200668:	01547433          	and	s0,s0,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020066c:	00d866b3          	or	a3,a6,a3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200670:	0154f4b3          	and	s1,s1,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200674:	8f49                	or	a4,a4,a0
ffffffffc0200676:	91c1                	srli	a1,a1,0x30
ffffffffc0200678:	9241                	srli	a2,a2,0x30
ffffffffc020067a:	8c55                	or	s0,s0,a3
ffffffffc020067c:	8cd9                	or	s1,s1,a4
ffffffffc020067e:	8c4d                	or	s0,s0,a1
ffffffffc0200680:	8cd1                	or	s1,s1,a2
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200682:	1402                	slli	s0,s0,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200684:	1482                	slli	s1,s1,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200686:	9001                	srli	s0,s0,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200688:	9081                	srli	s1,s1,0x20
ffffffffc020068a:	e0ca                	sd	s2,64(sp)
ffffffffc020068c:	fc4e                	sd	s3,56(sp)
ffffffffc020068e:	f05a                	sd	s6,32(sp)
ffffffffc0200690:	ec5e                	sd	s7,24(sp)
ffffffffc0200692:	e862                	sd	s8,16(sp)
ffffffffc0200694:	f852                	sd	s4,48(sp)
ffffffffc0200696:	e466                	sd	s9,8(sp)
    int in_memory_node = 0;
ffffffffc0200698:	4b81                	li	s7,0
        switch (token) {
ffffffffc020069a:	4b0d                	li	s6,3
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc020069c:	943e                	add	s0,s0,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc020069e:	94be                	add	s1,s1,a5
        switch (token) {
ffffffffc02006a0:	4991                	li	s3,4
ffffffffc02006a2:	4c05                	li	s8,1
ffffffffc02006a4:	4909                	li	s2,2
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006a6:	4018                	lw	a4,0(s0)
ffffffffc02006a8:	00440a13          	addi	s4,s0,4
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006ac:	0107569b          	srliw	a3,a4,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006b0:	0087579b          	srliw	a5,a4,0x8
ffffffffc02006b4:	0187161b          	slliw	a2,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006b8:	0086969b          	slliw	a3,a3,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006bc:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006c0:	0187571b          	srliw	a4,a4,0x18
ffffffffc02006c4:	16c2                	slli	a3,a3,0x30
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006c6:	0157f7b3          	and	a5,a5,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006ca:	8f51                	or	a4,a4,a2
ffffffffc02006cc:	92c1                	srli	a3,a3,0x30
ffffffffc02006ce:	8fd9                	or	a5,a5,a4
ffffffffc02006d0:	8fd5                	or	a5,a5,a3
        switch (token) {
ffffffffc02006d2:	09678763          	beq	a5,s6,ffffffffc0200760 <dtb_init+0x1bc>
ffffffffc02006d6:	00fb6963          	bltu	s6,a5,ffffffffc02006e8 <dtb_init+0x144>
ffffffffc02006da:	05878963          	beq	a5,s8,ffffffffc020072c <dtb_init+0x188>
ffffffffc02006de:	01279763          	bne	a5,s2,ffffffffc02006ec <dtb_init+0x148>
ffffffffc02006e2:	4b81                	li	s7,0
ffffffffc02006e4:	8452                	mv	s0,s4
ffffffffc02006e6:	b7c1                	j	ffffffffc02006a6 <dtb_init+0x102>
ffffffffc02006e8:	ff378ee3          	beq	a5,s3,ffffffffc02006e4 <dtb_init+0x140>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc02006ec:	00006517          	auipc	a0,0x6
ffffffffc02006f0:	97c50513          	addi	a0,a0,-1668 # ffffffffc0206068 <etext+0x3d2>
ffffffffc02006f4:	ab5ff0ef          	jal	ffffffffc02001a8 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc02006f8:	64a6                	ld	s1,72(sp)
ffffffffc02006fa:	6906                	ld	s2,64(sp)
ffffffffc02006fc:	79e2                	ld	s3,56(sp)
ffffffffc02006fe:	7a42                	ld	s4,48(sp)
ffffffffc0200700:	7aa2                	ld	s5,40(sp)
ffffffffc0200702:	7b02                	ld	s6,32(sp)
ffffffffc0200704:	6be2                	ld	s7,24(sp)
ffffffffc0200706:	6c42                	ld	s8,16(sp)
ffffffffc0200708:	6ca2                	ld	s9,8(sp)
ffffffffc020070a:	00006517          	auipc	a0,0x6
ffffffffc020070e:	99650513          	addi	a0,a0,-1642 # ffffffffc02060a0 <etext+0x40a>
}
ffffffffc0200712:	6446                	ld	s0,80(sp)
ffffffffc0200714:	60e6                	ld	ra,88(sp)
ffffffffc0200716:	6125                	addi	sp,sp,96
    cprintf("DTB init completed\n");
ffffffffc0200718:	bc41                	j	ffffffffc02001a8 <cprintf>
}
ffffffffc020071a:	6446                	ld	s0,80(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc020071c:	7aa2                	ld	s5,40(sp)
}
ffffffffc020071e:	60e6                	ld	ra,88(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200720:	00006517          	auipc	a0,0x6
ffffffffc0200724:	8a050513          	addi	a0,a0,-1888 # ffffffffc0205fc0 <etext+0x32a>
}
ffffffffc0200728:	6125                	addi	sp,sp,96
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc020072a:	bcbd                	j	ffffffffc02001a8 <cprintf>
                int name_len = strlen(name);
ffffffffc020072c:	8552                	mv	a0,s4
ffffffffc020072e:	484050ef          	jal	ffffffffc0205bb2 <strlen>
ffffffffc0200732:	8caa                	mv	s9,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200734:	4619                	li	a2,6
ffffffffc0200736:	8552                	mv	a0,s4
ffffffffc0200738:	00006597          	auipc	a1,0x6
ffffffffc020073c:	8b058593          	addi	a1,a1,-1872 # ffffffffc0205fe8 <etext+0x352>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc0200740:	00840a13          	addi	s4,s0,8
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200744:	4ee050ef          	jal	ffffffffc0205c32 <strncmp>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc0200748:	2c81                	sext.w	s9,s9
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc020074a:	00153513          	seqz	a0,a0
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc020074e:	9a66                	add	s4,s4,s9
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200750:	00abe533          	or	a0,s7,a0
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc0200754:	ffca7a13          	andi	s4,s4,-4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200758:	00050b9b          	sext.w	s7,a0
        switch (token) {
ffffffffc020075c:	8452                	mv	s0,s4
ffffffffc020075e:	b7a1                	j	ffffffffc02006a6 <dtb_init+0x102>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc0200760:	405c                	lw	a5,4(s0)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc0200762:	00c40a13          	addi	s4,s0,12
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200766:	0107d71b          	srliw	a4,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020076a:	0087d69b          	srliw	a3,a5,0x8
ffffffffc020076e:	01879c9b          	slliw	s9,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200772:	0087171b          	slliw	a4,a4,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200776:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020077a:	0187d79b          	srliw	a5,a5,0x18
ffffffffc020077e:	1742                	slli	a4,a4,0x30
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200780:	0156f6b3          	and	a3,a3,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200784:	00fcecb3          	or	s9,s9,a5
ffffffffc0200788:	9341                	srli	a4,a4,0x30
ffffffffc020078a:	00dcecb3          	or	s9,s9,a3
ffffffffc020078e:	00ececb3          	or	s9,s9,a4
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc0200792:	000b9b63          	bnez	s7,ffffffffc02007a8 <dtb_init+0x204>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc0200796:	1c82                	slli	s9,s9,0x20
ffffffffc0200798:	020cdc93          	srli	s9,s9,0x20
ffffffffc020079c:	0a0d                	addi	s4,s4,3
ffffffffc020079e:	9a66                	add	s4,s4,s9
ffffffffc02007a0:	ffca7a13          	andi	s4,s4,-4
        switch (token) {
ffffffffc02007a4:	8452                	mv	s0,s4
ffffffffc02007a6:	b701                	j	ffffffffc02006a6 <dtb_init+0x102>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007a8:	441c                	lw	a5,8(s0)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007aa:	00006597          	auipc	a1,0x6
ffffffffc02007ae:	84658593          	addi	a1,a1,-1978 # ffffffffc0205ff0 <etext+0x35a>
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007b2:	0087d69b          	srliw	a3,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007b6:	0107d71b          	srliw	a4,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007ba:	0187951b          	slliw	a0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007be:	0087171b          	slliw	a4,a4,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007c2:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007c6:	0187d79b          	srliw	a5,a5,0x18
ffffffffc02007ca:	1742                	slli	a4,a4,0x30
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007cc:	0156f6b3          	and	a3,a3,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007d0:	8d5d                	or	a0,a0,a5
ffffffffc02007d2:	9341                	srli	a4,a4,0x30
ffffffffc02007d4:	8d55                	or	a0,a0,a3
ffffffffc02007d6:	8d59                	or	a0,a0,a4
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc02007d8:	1502                	slli	a0,a0,0x20
ffffffffc02007da:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007dc:	9526                	add	a0,a0,s1
ffffffffc02007de:	41c050ef          	jal	ffffffffc0205bfa <strcmp>
ffffffffc02007e2:	f955                	bnez	a0,ffffffffc0200796 <dtb_init+0x1f2>
ffffffffc02007e4:	47bd                	li	a5,15
ffffffffc02007e6:	fb97f8e3          	bgeu	a5,s9,ffffffffc0200796 <dtb_init+0x1f2>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc02007ea:	00c43703          	ld	a4,12(s0)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc02007ee:	01443783          	ld	a5,20(s0)
        cprintf("Physical Memory from DTB:\n");
ffffffffc02007f2:	00006517          	auipc	a0,0x6
ffffffffc02007f6:	80650513          	addi	a0,a0,-2042 # ffffffffc0205ff8 <etext+0x362>
           fdt32_to_cpu(x >> 32);
ffffffffc02007fa:	42075813          	srai	a6,a4,0x20
ffffffffc02007fe:	4207d593          	srai	a1,a5,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200802:	01085e9b          	srliw	t4,a6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200806:	02875613          	srli	a2,a4,0x28
ffffffffc020080a:	0287d693          	srli	a3,a5,0x28
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc020080e:	00070e1b          	sext.w	t3,a4
ffffffffc0200812:	0007889b          	sext.w	a7,a5
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200816:	01859f9b          	slliw	t6,a1,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020081a:	0105d31b          	srliw	t1,a1,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020081e:	0188139b          	slliw	t2,a6,0x18
ffffffffc0200822:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200826:	0188581b          	srliw	a6,a6,0x18
ffffffffc020082a:	0185df1b          	srliw	t5,a1,0x18
ffffffffc020082e:	008e9e9b          	slliw	t4,t4,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200832:	0106161b          	slliw	a2,a2,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200836:	010e529b          	srliw	t0,t3,0x10
ffffffffc020083a:	0103e3b3          	or	t2,t2,a6
ffffffffc020083e:	01efef33          	or	t5,t6,t5
ffffffffc0200842:	0108d59b          	srliw	a1,a7,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200846:	01567633          	and	a2,a2,s5
ffffffffc020084a:	0087549b          	srliw	s1,a4,0x8
ffffffffc020084e:	0087d41b          	srliw	s0,a5,0x8
ffffffffc0200852:	0156f733          	and	a4,a3,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200856:	0083131b          	slliw	t1,t1,0x8
ffffffffc020085a:	1ec2                	slli	t4,t4,0x30
ffffffffc020085c:	007666b3          	or	a3,a2,t2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200860:	018e1f9b          	slliw	t6,t3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200864:	030ede93          	srli	t4,t4,0x30
ffffffffc0200868:	0082981b          	slliw	a6,t0,0x8
ffffffffc020086c:	018e5e1b          	srliw	t3,t3,0x18
ffffffffc0200870:	01e767b3          	or	a5,a4,t5
ffffffffc0200874:	0085959b          	slliw	a1,a1,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200878:	01889f1b          	slliw	t5,a7,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020087c:	1342                	slli	t1,t1,0x30
ffffffffc020087e:	0188d89b          	srliw	a7,a7,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200882:	0104949b          	slliw	s1,s1,0x10
ffffffffc0200886:	0104141b          	slliw	s0,s0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020088a:	01d6e733          	or	a4,a3,t4
ffffffffc020088e:	03035313          	srli	t1,t1,0x30
ffffffffc0200892:	011f66b3          	or	a3,t5,a7
ffffffffc0200896:	03059613          	slli	a2,a1,0x30
ffffffffc020089a:	1842                	slli	a6,a6,0x30
ffffffffc020089c:	01cfe5b3          	or	a1,t6,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008a0:	0154f4b3          	and	s1,s1,s5
ffffffffc02008a4:	01547433          	and	s0,s0,s5
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008a8:	03085813          	srli	a6,a6,0x30
ffffffffc02008ac:	0067e7b3          	or	a5,a5,t1
ffffffffc02008b0:	8c55                	or	s0,s0,a3
ffffffffc02008b2:	9241                	srli	a2,a2,0x30
ffffffffc02008b4:	8ccd                	or	s1,s1,a1
ffffffffc02008b6:	0104e4b3          	or	s1,s1,a6
ffffffffc02008ba:	8c51                	or	s0,s0,a2
           fdt32_to_cpu(x >> 32);
ffffffffc02008bc:	1702                	slli	a4,a4,0x20
ffffffffc02008be:	1782                	slli	a5,a5,0x20
ffffffffc02008c0:	9381                	srli	a5,a5,0x20
ffffffffc02008c2:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008c4:	1482                	slli	s1,s1,0x20
ffffffffc02008c6:	1402                	slli	s0,s0,0x20
ffffffffc02008c8:	8c5d                	or	s0,s0,a5
ffffffffc02008ca:	8cd9                	or	s1,s1,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc02008cc:	8ddff0ef          	jal	ffffffffc02001a8 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc02008d0:	85a6                	mv	a1,s1
ffffffffc02008d2:	00005517          	auipc	a0,0x5
ffffffffc02008d6:	74650513          	addi	a0,a0,1862 # ffffffffc0206018 <etext+0x382>
ffffffffc02008da:	8cfff0ef          	jal	ffffffffc02001a8 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc02008de:	01445613          	srli	a2,s0,0x14
ffffffffc02008e2:	85a2                	mv	a1,s0
ffffffffc02008e4:	00005517          	auipc	a0,0x5
ffffffffc02008e8:	74c50513          	addi	a0,a0,1868 # ffffffffc0206030 <etext+0x39a>
ffffffffc02008ec:	8bdff0ef          	jal	ffffffffc02001a8 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc02008f0:	009405b3          	add	a1,s0,s1
ffffffffc02008f4:	15fd                	addi	a1,a1,-1
ffffffffc02008f6:	00005517          	auipc	a0,0x5
ffffffffc02008fa:	75a50513          	addi	a0,a0,1882 # ffffffffc0206050 <etext+0x3ba>
ffffffffc02008fe:	8abff0ef          	jal	ffffffffc02001a8 <cprintf>
        memory_base = mem_base;
ffffffffc0200902:	000af797          	auipc	a5,0xaf
ffffffffc0200906:	ae97b723          	sd	s1,-1298(a5) # ffffffffc02af3f0 <memory_base>
        memory_size = mem_size;
ffffffffc020090a:	000af797          	auipc	a5,0xaf
ffffffffc020090e:	ac87bf23          	sd	s0,-1314(a5) # ffffffffc02af3e8 <memory_size>
ffffffffc0200912:	b3dd                	j	ffffffffc02006f8 <dtb_init+0x154>

ffffffffc0200914 <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc0200914:	000af517          	auipc	a0,0xaf
ffffffffc0200918:	adc53503          	ld	a0,-1316(a0) # ffffffffc02af3f0 <memory_base>
ffffffffc020091c:	8082                	ret

ffffffffc020091e <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc020091e:	000af517          	auipc	a0,0xaf
ffffffffc0200922:	aca53503          	ld	a0,-1334(a0) # ffffffffc02af3e8 <memory_size>
ffffffffc0200926:	8082                	ret

ffffffffc0200928 <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200928:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc020092c:	8082                	ret

ffffffffc020092e <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc020092e:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200932:	8082                	ret

ffffffffc0200934 <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc0200934:	8082                	ret

ffffffffc0200936 <idt_init>:
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc0200936:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc020093a:	00000797          	auipc	a5,0x0
ffffffffc020093e:	3de78793          	addi	a5,a5,990 # ffffffffc0200d18 <__alltraps>
ffffffffc0200942:	10579073          	csrw	stvec,a5
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
ffffffffc0200946:	000407b7          	lui	a5,0x40
ffffffffc020094a:	1007a7f3          	csrrs	a5,sstatus,a5
}
ffffffffc020094e:	8082                	ret

ffffffffc0200950 <print_regs>:
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200950:	610c                	ld	a1,0(a0)
{
ffffffffc0200952:	1141                	addi	sp,sp,-16
ffffffffc0200954:	e022                	sd	s0,0(sp)
ffffffffc0200956:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200958:	00005517          	auipc	a0,0x5
ffffffffc020095c:	76050513          	addi	a0,a0,1888 # ffffffffc02060b8 <etext+0x422>
{
ffffffffc0200960:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200962:	847ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc0200966:	640c                	ld	a1,8(s0)
ffffffffc0200968:	00005517          	auipc	a0,0x5
ffffffffc020096c:	76850513          	addi	a0,a0,1896 # ffffffffc02060d0 <etext+0x43a>
ffffffffc0200970:	839ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc0200974:	680c                	ld	a1,16(s0)
ffffffffc0200976:	00005517          	auipc	a0,0x5
ffffffffc020097a:	77250513          	addi	a0,a0,1906 # ffffffffc02060e8 <etext+0x452>
ffffffffc020097e:	82bff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc0200982:	6c0c                	ld	a1,24(s0)
ffffffffc0200984:	00005517          	auipc	a0,0x5
ffffffffc0200988:	77c50513          	addi	a0,a0,1916 # ffffffffc0206100 <etext+0x46a>
ffffffffc020098c:	81dff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc0200990:	700c                	ld	a1,32(s0)
ffffffffc0200992:	00005517          	auipc	a0,0x5
ffffffffc0200996:	78650513          	addi	a0,a0,1926 # ffffffffc0206118 <etext+0x482>
ffffffffc020099a:	80fff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc020099e:	740c                	ld	a1,40(s0)
ffffffffc02009a0:	00005517          	auipc	a0,0x5
ffffffffc02009a4:	79050513          	addi	a0,a0,1936 # ffffffffc0206130 <etext+0x49a>
ffffffffc02009a8:	801ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009ac:	780c                	ld	a1,48(s0)
ffffffffc02009ae:	00005517          	auipc	a0,0x5
ffffffffc02009b2:	79a50513          	addi	a0,a0,1946 # ffffffffc0206148 <etext+0x4b2>
ffffffffc02009b6:	ff2ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc02009ba:	7c0c                	ld	a1,56(s0)
ffffffffc02009bc:	00005517          	auipc	a0,0x5
ffffffffc02009c0:	7a450513          	addi	a0,a0,1956 # ffffffffc0206160 <etext+0x4ca>
ffffffffc02009c4:	fe4ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc02009c8:	602c                	ld	a1,64(s0)
ffffffffc02009ca:	00005517          	auipc	a0,0x5
ffffffffc02009ce:	7ae50513          	addi	a0,a0,1966 # ffffffffc0206178 <etext+0x4e2>
ffffffffc02009d2:	fd6ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc02009d6:	642c                	ld	a1,72(s0)
ffffffffc02009d8:	00005517          	auipc	a0,0x5
ffffffffc02009dc:	7b850513          	addi	a0,a0,1976 # ffffffffc0206190 <etext+0x4fa>
ffffffffc02009e0:	fc8ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc02009e4:	682c                	ld	a1,80(s0)
ffffffffc02009e6:	00005517          	auipc	a0,0x5
ffffffffc02009ea:	7c250513          	addi	a0,a0,1986 # ffffffffc02061a8 <etext+0x512>
ffffffffc02009ee:	fbaff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc02009f2:	6c2c                	ld	a1,88(s0)
ffffffffc02009f4:	00005517          	auipc	a0,0x5
ffffffffc02009f8:	7cc50513          	addi	a0,a0,1996 # ffffffffc02061c0 <etext+0x52a>
ffffffffc02009fc:	facff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a00:	702c                	ld	a1,96(s0)
ffffffffc0200a02:	00005517          	auipc	a0,0x5
ffffffffc0200a06:	7d650513          	addi	a0,a0,2006 # ffffffffc02061d8 <etext+0x542>
ffffffffc0200a0a:	f9eff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a0e:	742c                	ld	a1,104(s0)
ffffffffc0200a10:	00005517          	auipc	a0,0x5
ffffffffc0200a14:	7e050513          	addi	a0,a0,2016 # ffffffffc02061f0 <etext+0x55a>
ffffffffc0200a18:	f90ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a1c:	782c                	ld	a1,112(s0)
ffffffffc0200a1e:	00005517          	auipc	a0,0x5
ffffffffc0200a22:	7ea50513          	addi	a0,a0,2026 # ffffffffc0206208 <etext+0x572>
ffffffffc0200a26:	f82ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a2a:	7c2c                	ld	a1,120(s0)
ffffffffc0200a2c:	00005517          	auipc	a0,0x5
ffffffffc0200a30:	7f450513          	addi	a0,a0,2036 # ffffffffc0206220 <etext+0x58a>
ffffffffc0200a34:	f74ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a38:	604c                	ld	a1,128(s0)
ffffffffc0200a3a:	00005517          	auipc	a0,0x5
ffffffffc0200a3e:	7fe50513          	addi	a0,a0,2046 # ffffffffc0206238 <etext+0x5a2>
ffffffffc0200a42:	f66ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a46:	644c                	ld	a1,136(s0)
ffffffffc0200a48:	00006517          	auipc	a0,0x6
ffffffffc0200a4c:	80850513          	addi	a0,a0,-2040 # ffffffffc0206250 <etext+0x5ba>
ffffffffc0200a50:	f58ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a54:	684c                	ld	a1,144(s0)
ffffffffc0200a56:	00006517          	auipc	a0,0x6
ffffffffc0200a5a:	81250513          	addi	a0,a0,-2030 # ffffffffc0206268 <etext+0x5d2>
ffffffffc0200a5e:	f4aff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200a62:	6c4c                	ld	a1,152(s0)
ffffffffc0200a64:	00006517          	auipc	a0,0x6
ffffffffc0200a68:	81c50513          	addi	a0,a0,-2020 # ffffffffc0206280 <etext+0x5ea>
ffffffffc0200a6c:	f3cff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200a70:	704c                	ld	a1,160(s0)
ffffffffc0200a72:	00006517          	auipc	a0,0x6
ffffffffc0200a76:	82650513          	addi	a0,a0,-2010 # ffffffffc0206298 <etext+0x602>
ffffffffc0200a7a:	f2eff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200a7e:	744c                	ld	a1,168(s0)
ffffffffc0200a80:	00006517          	auipc	a0,0x6
ffffffffc0200a84:	83050513          	addi	a0,a0,-2000 # ffffffffc02062b0 <etext+0x61a>
ffffffffc0200a88:	f20ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200a8c:	784c                	ld	a1,176(s0)
ffffffffc0200a8e:	00006517          	auipc	a0,0x6
ffffffffc0200a92:	83a50513          	addi	a0,a0,-1990 # ffffffffc02062c8 <etext+0x632>
ffffffffc0200a96:	f12ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200a9a:	7c4c                	ld	a1,184(s0)
ffffffffc0200a9c:	00006517          	auipc	a0,0x6
ffffffffc0200aa0:	84450513          	addi	a0,a0,-1980 # ffffffffc02062e0 <etext+0x64a>
ffffffffc0200aa4:	f04ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aa8:	606c                	ld	a1,192(s0)
ffffffffc0200aaa:	00006517          	auipc	a0,0x6
ffffffffc0200aae:	84e50513          	addi	a0,a0,-1970 # ffffffffc02062f8 <etext+0x662>
ffffffffc0200ab2:	ef6ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200ab6:	646c                	ld	a1,200(s0)
ffffffffc0200ab8:	00006517          	auipc	a0,0x6
ffffffffc0200abc:	85850513          	addi	a0,a0,-1960 # ffffffffc0206310 <etext+0x67a>
ffffffffc0200ac0:	ee8ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200ac4:	686c                	ld	a1,208(s0)
ffffffffc0200ac6:	00006517          	auipc	a0,0x6
ffffffffc0200aca:	86250513          	addi	a0,a0,-1950 # ffffffffc0206328 <etext+0x692>
ffffffffc0200ace:	edaff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200ad2:	6c6c                	ld	a1,216(s0)
ffffffffc0200ad4:	00006517          	auipc	a0,0x6
ffffffffc0200ad8:	86c50513          	addi	a0,a0,-1940 # ffffffffc0206340 <etext+0x6aa>
ffffffffc0200adc:	eccff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200ae0:	706c                	ld	a1,224(s0)
ffffffffc0200ae2:	00006517          	auipc	a0,0x6
ffffffffc0200ae6:	87650513          	addi	a0,a0,-1930 # ffffffffc0206358 <etext+0x6c2>
ffffffffc0200aea:	ebeff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200aee:	746c                	ld	a1,232(s0)
ffffffffc0200af0:	00006517          	auipc	a0,0x6
ffffffffc0200af4:	88050513          	addi	a0,a0,-1920 # ffffffffc0206370 <etext+0x6da>
ffffffffc0200af8:	eb0ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200afc:	786c                	ld	a1,240(s0)
ffffffffc0200afe:	00006517          	auipc	a0,0x6
ffffffffc0200b02:	88a50513          	addi	a0,a0,-1910 # ffffffffc0206388 <etext+0x6f2>
ffffffffc0200b06:	ea2ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b0a:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b0c:	6402                	ld	s0,0(sp)
ffffffffc0200b0e:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b10:	00006517          	auipc	a0,0x6
ffffffffc0200b14:	89050513          	addi	a0,a0,-1904 # ffffffffc02063a0 <etext+0x70a>
}
ffffffffc0200b18:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b1a:	e8eff06f          	j	ffffffffc02001a8 <cprintf>

ffffffffc0200b1e <print_trapframe>:
{
ffffffffc0200b1e:	1141                	addi	sp,sp,-16
ffffffffc0200b20:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b22:	85aa                	mv	a1,a0
{
ffffffffc0200b24:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b26:	00006517          	auipc	a0,0x6
ffffffffc0200b2a:	89250513          	addi	a0,a0,-1902 # ffffffffc02063b8 <etext+0x722>
{
ffffffffc0200b2e:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b30:	e78ff0ef          	jal	ffffffffc02001a8 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b34:	8522                	mv	a0,s0
ffffffffc0200b36:	e1bff0ef          	jal	ffffffffc0200950 <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b3a:	10043583          	ld	a1,256(s0)
ffffffffc0200b3e:	00006517          	auipc	a0,0x6
ffffffffc0200b42:	89250513          	addi	a0,a0,-1902 # ffffffffc02063d0 <etext+0x73a>
ffffffffc0200b46:	e62ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b4a:	10843583          	ld	a1,264(s0)
ffffffffc0200b4e:	00006517          	auipc	a0,0x6
ffffffffc0200b52:	89a50513          	addi	a0,a0,-1894 # ffffffffc02063e8 <etext+0x752>
ffffffffc0200b56:	e52ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200b5a:	11043583          	ld	a1,272(s0)
ffffffffc0200b5e:	00006517          	auipc	a0,0x6
ffffffffc0200b62:	8a250513          	addi	a0,a0,-1886 # ffffffffc0206400 <etext+0x76a>
ffffffffc0200b66:	e42ff0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b6a:	11843583          	ld	a1,280(s0)
}
ffffffffc0200b6e:	6402                	ld	s0,0(sp)
ffffffffc0200b70:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b72:	00006517          	auipc	a0,0x6
ffffffffc0200b76:	89e50513          	addi	a0,a0,-1890 # ffffffffc0206410 <etext+0x77a>
}
ffffffffc0200b7a:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b7c:	e2cff06f          	j	ffffffffc02001a8 <cprintf>

ffffffffc0200b80 <exception_handler>:
    }
}

//lab5 function1 2412101
void exception_handler(struct trapframe *tf) {
    if (tf->cause == CAUSE_USER_ECALL) {
ffffffffc0200b80:	11853583          	ld	a1,280(a0)
ffffffffc0200b84:	47a1                	li	a5,8
ffffffffc0200b86:	08f58363          	beq	a1,a5,ffffffffc0200c0c <exception_handler+0x8c>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200b8a:	10053783          	ld	a5,256(a0)
void exception_handler(struct trapframe *tf) {
ffffffffc0200b8e:	1141                	addi	sp,sp,-16
ffffffffc0200b90:	e406                	sd	ra,8(sp)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200b92:	1007f793          	andi	a5,a5,256
        tf->epc += 4;
        syscall();
        return;
    }
    if (!trap_in_kernel(tf) && current != NULL && current->mm != NULL) {
ffffffffc0200b96:	e7a1                	bnez	a5,ffffffffc0200bde <exception_handler+0x5e>
ffffffffc0200b98:	000af797          	auipc	a5,0xaf
ffffffffc0200b9c:	8a07b783          	ld	a5,-1888(a5) # ffffffffc02af438 <current>
ffffffffc0200ba0:	cf9d                	beqz	a5,ffffffffc0200bde <exception_handler+0x5e>
ffffffffc0200ba2:	779c                	ld	a5,40(a5)
ffffffffc0200ba4:	cf8d                	beqz	a5,ffffffffc0200bde <exception_handler+0x5e>
        switch (tf->cause) {
ffffffffc0200ba6:	4735                	li	a4,13
ffffffffc0200ba8:	04b77e63          	bgeu	a4,a1,ffffffffc0200c04 <exception_handler+0x84>
ffffffffc0200bac:	473d                	li	a4,15
ffffffffc0200bae:	00e59963          	bne	a1,a4,ffffffffc0200bc0 <exception_handler+0x40>
        case CAUSE_FETCH_PAGE_FAULT:
        case CAUSE_LOAD_PAGE_FAULT:
        case CAUSE_STORE_PAGE_FAULT:
            if (do_pgfault(current->mm, tf->cause, tf->tval) == 0) {
ffffffffc0200bb2:	11053603          	ld	a2,272(a0)
ffffffffc0200bb6:	2581                	sext.w	a1,a1
ffffffffc0200bb8:	853e                	mv	a0,a5
ffffffffc0200bba:	2f7020ef          	jal	ffffffffc02036b0 <do_pgfault>
ffffffffc0200bbe:	cd15                	beqz	a0,ffffffffc0200bfa <exception_handler+0x7a>
                return;
            }
            break;
        }
        do_exit(-E_KILLED);
ffffffffc0200bc0:	555d                	li	a0,-9
ffffffffc0200bc2:	12d030ef          	jal	ffffffffc02044ee <do_exit>
        panic("do_exit returned from user exception");
ffffffffc0200bc6:	00006617          	auipc	a2,0x6
ffffffffc0200bca:	86260613          	addi	a2,a2,-1950 # ffffffffc0206428 <etext+0x792>
ffffffffc0200bce:	08400593          	li	a1,132
ffffffffc0200bd2:	00006517          	auipc	a0,0x6
ffffffffc0200bd6:	87e50513          	addi	a0,a0,-1922 # ffffffffc0206450 <etext+0x7ba>
ffffffffc0200bda:	861ff0ef          	jal	ffffffffc020043a <__panic>
    }
    if (tf->cause == CAUSE_BREAKPOINT) {
ffffffffc0200bde:	478d                	li	a5,3
ffffffffc0200be0:	02f59d63          	bne	a1,a5,ffffffffc0200c1a <exception_handler+0x9a>
        uint16_t instruction = *(const volatile uint16_t *)tf->epc;
ffffffffc0200be4:	10853783          	ld	a5,264(a0)
        tf->epc += (instruction & 3) == 3 ? 4 : 2;
ffffffffc0200be8:	4689                	li	a3,2
        uint16_t instruction = *(const volatile uint16_t *)tf->epc;
ffffffffc0200bea:	0007d703          	lhu	a4,0(a5)
        tf->epc += (instruction & 3) == 3 ? 4 : 2;
ffffffffc0200bee:	8b0d                	andi	a4,a4,3
ffffffffc0200bf0:	00b70863          	beq	a4,a1,ffffffffc0200c00 <exception_handler+0x80>
ffffffffc0200bf4:	97b6                	add	a5,a5,a3
ffffffffc0200bf6:	10f53423          	sd	a5,264(a0)
        return;
    }
    print_trapframe(tf);
    panic("unhandled kernel exception");
}
ffffffffc0200bfa:	60a2                	ld	ra,8(sp)
ffffffffc0200bfc:	0141                	addi	sp,sp,16
ffffffffc0200bfe:	8082                	ret
        tf->epc += (instruction & 3) == 3 ? 4 : 2;
ffffffffc0200c00:	4691                	li	a3,4
ffffffffc0200c02:	bfcd                	j	ffffffffc0200bf4 <exception_handler+0x74>
        switch (tf->cause) {
ffffffffc0200c04:	472d                	li	a4,11
ffffffffc0200c06:	fab766e3          	bltu	a4,a1,ffffffffc0200bb2 <exception_handler+0x32>
ffffffffc0200c0a:	bf5d                	j	ffffffffc0200bc0 <exception_handler+0x40>
        tf->epc += 4;
ffffffffc0200c0c:	10853783          	ld	a5,264(a0)
ffffffffc0200c10:	0791                	addi	a5,a5,4
ffffffffc0200c12:	10f53423          	sd	a5,264(a0)
        syscall();
ffffffffc0200c16:	35f0406f          	j	ffffffffc0205774 <syscall>
    print_trapframe(tf);
ffffffffc0200c1a:	f05ff0ef          	jal	ffffffffc0200b1e <print_trapframe>
    panic("unhandled kernel exception");
ffffffffc0200c1e:	00006617          	auipc	a2,0x6
ffffffffc0200c22:	84a60613          	addi	a2,a2,-1974 # ffffffffc0206468 <etext+0x7d2>
ffffffffc0200c26:	08c00593          	li	a1,140
ffffffffc0200c2a:	00006517          	auipc	a0,0x6
ffffffffc0200c2e:	82650513          	addi	a0,a0,-2010 # ffffffffc0206450 <etext+0x7ba>
ffffffffc0200c32:	809ff0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0200c36 <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200c36:	1101                	addi	sp,sp,-32
ffffffffc0200c38:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200c3a:	000ae417          	auipc	s0,0xae
ffffffffc0200c3e:	7fe40413          	addi	s0,s0,2046 # ffffffffc02af438 <current>
ffffffffc0200c42:	6014                	ld	a3,0(s0)
{
ffffffffc0200c44:	ec06                	sd	ra,24(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200c46:	11853703          	ld	a4,280(a0)
    if (current == NULL)
ffffffffc0200c4a:	ceb9                	beqz	a3,ffffffffc0200ca8 <trap+0x72>
ffffffffc0200c4c:	e426                	sd	s1,8(sp)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200c4e:	10053483          	ld	s1,256(a0)
ffffffffc0200c52:	e04a                	sd	s2,0(sp)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200c54:	0a06b903          	ld	s2,160(a3)
        current->tf = tf;
ffffffffc0200c58:	f2c8                	sd	a0,160(a3)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200c5a:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200c5e:	02074463          	bltz	a4,ffffffffc0200c86 <trap+0x50>
        exception_handler(tf);
ffffffffc0200c62:	f1fff0ef          	jal	ffffffffc0200b80 <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200c66:	6008                	ld	a0,0(s0)
ffffffffc0200c68:	0b253023          	sd	s2,160(a0)
        if (!in_kernel)
ffffffffc0200c6c:	e885                	bnez	s1,ffffffffc0200c9c <trap+0x66>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200c6e:	0b052783          	lw	a5,176(a0)
ffffffffc0200c72:	8b85                	andi	a5,a5,1
ffffffffc0200c74:	efad                	bnez	a5,ffffffffc0200cee <trap+0xb8>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200c76:	6d1c                	ld	a5,24(a0)
            {
                schedule();
ffffffffc0200c78:	64a2                	ld	s1,8(sp)
ffffffffc0200c7a:	6902                	ld	s2,0(sp)
            if (current->need_resched)
ffffffffc0200c7c:	e7a5                	bnez	a5,ffffffffc0200ce4 <trap+0xae>
            }
        }
    }
}
ffffffffc0200c7e:	60e2                	ld	ra,24(sp)
ffffffffc0200c80:	6442                	ld	s0,16(sp)
ffffffffc0200c82:	6105                	addi	sp,sp,32
ffffffffc0200c84:	8082                	ret
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (__riscv_xlen - 1));
ffffffffc0200c86:	0706                	slli	a4,a4,0x1
ffffffffc0200c88:	8305                	srli	a4,a4,0x1
    if (cause == IRQ_S_TIMER) {
ffffffffc0200c8a:	4795                	li	a5,5
ffffffffc0200c8c:	02f70d63          	beq	a4,a5,ffffffffc0200cc6 <trap+0x90>
        print_trapframe(tf);
ffffffffc0200c90:	e8fff0ef          	jal	ffffffffc0200b1e <print_trapframe>
        current->tf = otf;
ffffffffc0200c94:	6008                	ld	a0,0(s0)
ffffffffc0200c96:	0b253023          	sd	s2,160(a0)
        if (!in_kernel)
ffffffffc0200c9a:	d8f1                	beqz	s1,ffffffffc0200c6e <trap+0x38>
}
ffffffffc0200c9c:	60e2                	ld	ra,24(sp)
ffffffffc0200c9e:	6442                	ld	s0,16(sp)
ffffffffc0200ca0:	64a2                	ld	s1,8(sp)
ffffffffc0200ca2:	6902                	ld	s2,0(sp)
ffffffffc0200ca4:	6105                	addi	sp,sp,32
ffffffffc0200ca6:	8082                	ret
    if ((intptr_t)tf->cause < 0)
ffffffffc0200ca8:	00074663          	bltz	a4,ffffffffc0200cb4 <trap+0x7e>
}
ffffffffc0200cac:	6442                	ld	s0,16(sp)
ffffffffc0200cae:	60e2                	ld	ra,24(sp)
ffffffffc0200cb0:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200cb2:	b5f9                	j	ffffffffc0200b80 <exception_handler>
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (__riscv_xlen - 1));
ffffffffc0200cb4:	0706                	slli	a4,a4,0x1
ffffffffc0200cb6:	8305                	srli	a4,a4,0x1
    if (cause == IRQ_S_TIMER) {
ffffffffc0200cb8:	4795                	li	a5,5
ffffffffc0200cba:	02f70f63          	beq	a4,a5,ffffffffc0200cf8 <trap+0xc2>
}
ffffffffc0200cbe:	6442                	ld	s0,16(sp)
ffffffffc0200cc0:	60e2                	ld	ra,24(sp)
ffffffffc0200cc2:	6105                	addi	sp,sp,32
        print_trapframe(tf);
ffffffffc0200cc4:	bda9                	j	ffffffffc0200b1e <print_trapframe>
        clock_set_next_event();
ffffffffc0200cc6:	855ff0ef          	jal	ffffffffc020051a <clock_set_next_event>
        ticks++;
ffffffffc0200cca:	000ae717          	auipc	a4,0xae
ffffffffc0200cce:	71670713          	addi	a4,a4,1814 # ffffffffc02af3e0 <ticks>
ffffffffc0200cd2:	631c                	ld	a5,0(a4)
        if (current != NULL) {
ffffffffc0200cd4:	6008                	ld	a0,0(s0)
        ticks++;
ffffffffc0200cd6:	0785                	addi	a5,a5,1
ffffffffc0200cd8:	e31c                	sd	a5,0(a4)
        if (current != NULL) {
ffffffffc0200cda:	d559                	beqz	a0,ffffffffc0200c68 <trap+0x32>
            sched_class_proc_tick(current);
ffffffffc0200cdc:	75a040ef          	jal	ffffffffc0205436 <sched_class_proc_tick>
        current->tf = otf;
ffffffffc0200ce0:	6008                	ld	a0,0(s0)
ffffffffc0200ce2:	b759                	j	ffffffffc0200c68 <trap+0x32>
}
ffffffffc0200ce4:	6442                	ld	s0,16(sp)
ffffffffc0200ce6:	60e2                	ld	ra,24(sp)
ffffffffc0200ce8:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200cea:	0cb0406f          	j	ffffffffc02055b4 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200cee:	555d                	li	a0,-9
ffffffffc0200cf0:	7fe030ef          	jal	ffffffffc02044ee <do_exit>
            if (current->need_resched)
ffffffffc0200cf4:	6008                	ld	a0,0(s0)
ffffffffc0200cf6:	b741                	j	ffffffffc0200c76 <trap+0x40>
        clock_set_next_event();
ffffffffc0200cf8:	823ff0ef          	jal	ffffffffc020051a <clock_set_next_event>
        ticks++;
ffffffffc0200cfc:	000ae717          	auipc	a4,0xae
ffffffffc0200d00:	6e470713          	addi	a4,a4,1764 # ffffffffc02af3e0 <ticks>
ffffffffc0200d04:	631c                	ld	a5,0(a4)
        if (current != NULL) {
ffffffffc0200d06:	6008                	ld	a0,0(s0)
        ticks++;
ffffffffc0200d08:	0785                	addi	a5,a5,1
ffffffffc0200d0a:	e31c                	sd	a5,0(a4)
        if (current != NULL) {
ffffffffc0200d0c:	d92d                	beqz	a0,ffffffffc0200c7e <trap+0x48>
}
ffffffffc0200d0e:	6442                	ld	s0,16(sp)
ffffffffc0200d10:	60e2                	ld	ra,24(sp)
ffffffffc0200d12:	6105                	addi	sp,sp,32
            sched_class_proc_tick(current);
ffffffffc0200d14:	7220406f          	j	ffffffffc0205436 <sched_class_proc_tick>

ffffffffc0200d18 <__alltraps>:
    .endm

    .globl __alltraps
    .align 2
__alltraps:
    SAVE_ALL
ffffffffc0200d18:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200d1c:	00011463          	bnez	sp,ffffffffc0200d24 <__alltraps+0xc>
ffffffffc0200d20:	14002173          	csrr	sp,sscratch
ffffffffc0200d24:	712d                	addi	sp,sp,-288
ffffffffc0200d26:	e002                	sd	zero,0(sp)
ffffffffc0200d28:	e406                	sd	ra,8(sp)
ffffffffc0200d2a:	ec0e                	sd	gp,24(sp)
ffffffffc0200d2c:	f012                	sd	tp,32(sp)
ffffffffc0200d2e:	f416                	sd	t0,40(sp)
ffffffffc0200d30:	f81a                	sd	t1,48(sp)
ffffffffc0200d32:	fc1e                	sd	t2,56(sp)
ffffffffc0200d34:	e0a2                	sd	s0,64(sp)
ffffffffc0200d36:	e4a6                	sd	s1,72(sp)
ffffffffc0200d38:	e8aa                	sd	a0,80(sp)
ffffffffc0200d3a:	ecae                	sd	a1,88(sp)
ffffffffc0200d3c:	f0b2                	sd	a2,96(sp)
ffffffffc0200d3e:	f4b6                	sd	a3,104(sp)
ffffffffc0200d40:	f8ba                	sd	a4,112(sp)
ffffffffc0200d42:	fcbe                	sd	a5,120(sp)
ffffffffc0200d44:	e142                	sd	a6,128(sp)
ffffffffc0200d46:	e546                	sd	a7,136(sp)
ffffffffc0200d48:	e94a                	sd	s2,144(sp)
ffffffffc0200d4a:	ed4e                	sd	s3,152(sp)
ffffffffc0200d4c:	f152                	sd	s4,160(sp)
ffffffffc0200d4e:	f556                	sd	s5,168(sp)
ffffffffc0200d50:	f95a                	sd	s6,176(sp)
ffffffffc0200d52:	fd5e                	sd	s7,184(sp)
ffffffffc0200d54:	e1e2                	sd	s8,192(sp)
ffffffffc0200d56:	e5e6                	sd	s9,200(sp)
ffffffffc0200d58:	e9ea                	sd	s10,208(sp)
ffffffffc0200d5a:	edee                	sd	s11,216(sp)
ffffffffc0200d5c:	f1f2                	sd	t3,224(sp)
ffffffffc0200d5e:	f5f6                	sd	t4,232(sp)
ffffffffc0200d60:	f9fa                	sd	t5,240(sp)
ffffffffc0200d62:	fdfe                	sd	t6,248(sp)
ffffffffc0200d64:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200d68:	100024f3          	csrr	s1,sstatus
ffffffffc0200d6c:	14102973          	csrr	s2,sepc
ffffffffc0200d70:	143029f3          	csrr	s3,stval
ffffffffc0200d74:	14202a73          	csrr	s4,scause
ffffffffc0200d78:	e822                	sd	s0,16(sp)
ffffffffc0200d7a:	e226                	sd	s1,256(sp)
ffffffffc0200d7c:	e64a                	sd	s2,264(sp)
ffffffffc0200d7e:	ea4e                	sd	s3,272(sp)
ffffffffc0200d80:	ee52                	sd	s4,280(sp)

    #lab3 2412101
    mv a0, sp
ffffffffc0200d82:	850a                	mv	a0,sp
    call trap
ffffffffc0200d84:	eb3ff0ef          	jal	ffffffffc0200c36 <trap>

ffffffffc0200d88 <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200d88:	6292                	ld	t0,256(sp)
ffffffffc0200d8a:	6332                	ld	t1,264(sp)
ffffffffc0200d8c:	10029073          	csrw	sstatus,t0
ffffffffc0200d90:	14131073          	csrw	sepc,t1
ffffffffc0200d94:	1002f293          	andi	t0,t0,256
ffffffffc0200d98:	00029763          	bnez	t0,ffffffffc0200da6 <__trapret+0x1e>
ffffffffc0200d9c:	12010293          	addi	t0,sp,288
ffffffffc0200da0:	14029073          	csrw	sscratch,t0
ffffffffc0200da4:	a019                	j	ffffffffc0200daa <__trapret+0x22>
ffffffffc0200da6:	14001073          	csrw	sscratch,zero
ffffffffc0200daa:	60a2                	ld	ra,8(sp)
ffffffffc0200dac:	61e2                	ld	gp,24(sp)
ffffffffc0200dae:	7202                	ld	tp,32(sp)
ffffffffc0200db0:	72a2                	ld	t0,40(sp)
ffffffffc0200db2:	7342                	ld	t1,48(sp)
ffffffffc0200db4:	73e2                	ld	t2,56(sp)
ffffffffc0200db6:	6406                	ld	s0,64(sp)
ffffffffc0200db8:	64a6                	ld	s1,72(sp)
ffffffffc0200dba:	6546                	ld	a0,80(sp)
ffffffffc0200dbc:	65e6                	ld	a1,88(sp)
ffffffffc0200dbe:	7606                	ld	a2,96(sp)
ffffffffc0200dc0:	76a6                	ld	a3,104(sp)
ffffffffc0200dc2:	7746                	ld	a4,112(sp)
ffffffffc0200dc4:	77e6                	ld	a5,120(sp)
ffffffffc0200dc6:	680a                	ld	a6,128(sp)
ffffffffc0200dc8:	68aa                	ld	a7,136(sp)
ffffffffc0200dca:	694a                	ld	s2,144(sp)
ffffffffc0200dcc:	69ea                	ld	s3,152(sp)
ffffffffc0200dce:	7a0a                	ld	s4,160(sp)
ffffffffc0200dd0:	7aaa                	ld	s5,168(sp)
ffffffffc0200dd2:	7b4a                	ld	s6,176(sp)
ffffffffc0200dd4:	7bea                	ld	s7,184(sp)
ffffffffc0200dd6:	6c0e                	ld	s8,192(sp)
ffffffffc0200dd8:	6cae                	ld	s9,200(sp)
ffffffffc0200dda:	6d4e                	ld	s10,208(sp)
ffffffffc0200ddc:	6dee                	ld	s11,216(sp)
ffffffffc0200dde:	7e0e                	ld	t3,224(sp)
ffffffffc0200de0:	7eae                	ld	t4,232(sp)
ffffffffc0200de2:	7f4e                	ld	t5,240(sp)
ffffffffc0200de4:	7fee                	ld	t6,248(sp)
ffffffffc0200de6:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200de8:	10200073          	sret

ffffffffc0200dec <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200dec:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200dee:	bf69                	j	ffffffffc0200d88 <__trapret>

ffffffffc0200df0 <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200df0:	000aa797          	auipc	a5,0xaa
ffffffffc0200df4:	59078793          	addi	a5,a5,1424 # ffffffffc02ab380 <free_area>
ffffffffc0200df8:	e79c                	sd	a5,8(a5)
ffffffffc0200dfa:	e39c                	sd	a5,0(a5)
#define nr_free (free_area.nr_free)
static void default_check(void);

static void default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200dfc:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200e00:	8082                	ret

ffffffffc0200e02 <insert_block>:
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200e02:	000aa697          	auipc	a3,0xaa
ffffffffc0200e06:	57e68693          	addi	a3,a3,1406 # ffffffffc02ab380 <free_area>
ffffffffc0200e0a:	669c                	ld	a5,8(a3)

static void insert_block(struct Page *base) {
    list_entry_t *le = list_next(&free_list);
    while (le != &free_list && le2page(le, page_link) < base) {
ffffffffc0200e0c:	00d79663          	bne	a5,a3,ffffffffc0200e18 <insert_block+0x16>
ffffffffc0200e10:	a879                	j	ffffffffc0200eae <insert_block+0xac>
ffffffffc0200e12:	679c                	ld	a5,8(a5)
ffffffffc0200e14:	00d78663          	beq	a5,a3,ffffffffc0200e20 <insert_block+0x1e>
ffffffffc0200e18:	fe878713          	addi	a4,a5,-24
ffffffffc0200e1c:	fea76be3          	bltu	a4,a0,ffffffffc0200e12 <insert_block+0x10>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0200e20:	6398                	ld	a4,0(a5)
        le = list_next(le);
    }
    list_add_before(le, &base->page_link);
ffffffffc0200e22:	01850613          	addi	a2,a0,24
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc0200e26:	e390                	sd	a2,0(a5)
ffffffffc0200e28:	e710                	sd	a2,8(a4)
    elm->next = next;
    elm->prev = prev;
ffffffffc0200e2a:	ed18                	sd	a4,24(a0)
    elm->next = next;
ffffffffc0200e2c:	f11c                	sd	a5,32(a0)
    le = list_prev(&base->page_link);
    if (le != &free_list) {
ffffffffc0200e2e:	00d70d63          	beq	a4,a3,ffffffffc0200e48 <insert_block+0x46>
        struct Page *prev = le2page(le, page_link);
        if (prev + prev->property == base) {
ffffffffc0200e32:	ff872803          	lw	a6,-8(a4)
        struct Page *prev = le2page(le, page_link);
ffffffffc0200e36:	fe870593          	addi	a1,a4,-24
        if (prev + prev->property == base) {
ffffffffc0200e3a:	02081893          	slli	a7,a6,0x20
ffffffffc0200e3e:	01a8d613          	srli	a2,a7,0x1a
ffffffffc0200e42:	962e                	add	a2,a2,a1
ffffffffc0200e44:	02c50f63          	beq	a0,a2,ffffffffc0200e82 <insert_block+0x80>
            list_del(&base->page_link);
            base = prev;
        }
    }
    le = list_next(&base->page_link);
    if (le != &free_list) {
ffffffffc0200e48:	00d78c63          	beq	a5,a3,ffffffffc0200e60 <insert_block+0x5e>
        struct Page *next = le2page(le, page_link);
        if (base + base->property == next) {
ffffffffc0200e4c:	4910                	lw	a2,16(a0)
        struct Page *next = le2page(le, page_link);
ffffffffc0200e4e:	fe878713          	addi	a4,a5,-24
        if (base + base->property == next) {
ffffffffc0200e52:	02061593          	slli	a1,a2,0x20
ffffffffc0200e56:	01a5d693          	srli	a3,a1,0x1a
ffffffffc0200e5a:	96aa                	add	a3,a3,a0
ffffffffc0200e5c:	00e68363          	beq	a3,a4,ffffffffc0200e62 <insert_block+0x60>
            ClearPageProperty(next);
            next->property = 0;
            list_del(&next->page_link);
        }
    }
}
ffffffffc0200e60:	8082                	ret
            base->property += next->property;
ffffffffc0200e62:	ff87a703          	lw	a4,-8(a5)
 * clear_bit - Atomically clears a bit in memory
 * @nr:     the bit to clear
 * @addr:   the address to start counting from
 * */
static inline void clear_bit(int nr, volatile void *addr) {
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0200e66:	56f5                	li	a3,-3
ffffffffc0200e68:	9f31                	addw	a4,a4,a2
ffffffffc0200e6a:	c918                	sw	a4,16(a0)
ffffffffc0200e6c:	ff078713          	addi	a4,a5,-16
ffffffffc0200e70:	60d7302f          	amoand.d	zero,a3,(a4)
    __list_del(listelm->prev, listelm->next);
ffffffffc0200e74:	6394                	ld	a3,0(a5)
ffffffffc0200e76:	6798                	ld	a4,8(a5)
            next->property = 0;
ffffffffc0200e78:	fe07ac23          	sw	zero,-8(a5)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc0200e7c:	e698                	sd	a4,8(a3)
    next->prev = prev;
ffffffffc0200e7e:	e314                	sd	a3,0(a4)
}
ffffffffc0200e80:	8082                	ret
            prev->property += base->property;
ffffffffc0200e82:	491c                	lw	a5,16(a0)
ffffffffc0200e84:	5675                	li	a2,-3
ffffffffc0200e86:	010787bb          	addw	a5,a5,a6
ffffffffc0200e8a:	fef72c23          	sw	a5,-8(a4)
ffffffffc0200e8e:	00850793          	addi	a5,a0,8
ffffffffc0200e92:	60c7b02f          	amoand.d	zero,a2,(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc0200e96:	01853803          	ld	a6,24(a0)
ffffffffc0200e9a:	7110                	ld	a2,32(a0)
            base->property = 0;
ffffffffc0200e9c:	00052823          	sw	zero,16(a0)
            base = prev;
ffffffffc0200ea0:	852e                	mv	a0,a1
    prev->next = next;
ffffffffc0200ea2:	00c83423          	sd	a2,8(a6)
    return listelm->next;
ffffffffc0200ea6:	671c                	ld	a5,8(a4)
    next->prev = prev;
ffffffffc0200ea8:	01063023          	sd	a6,0(a2)
ffffffffc0200eac:	bf71                	j	ffffffffc0200e48 <insert_block+0x46>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0200eae:	6398                	ld	a4,0(a5)
    list_add_before(le, &base->page_link);
ffffffffc0200eb0:	01850613          	addi	a2,a0,24
    prev->next = next->prev = elm;
ffffffffc0200eb4:	e390                	sd	a2,0(a5)
ffffffffc0200eb6:	e710                	sd	a2,8(a4)
    elm->prev = prev;
ffffffffc0200eb8:	ed18                	sd	a4,24(a0)
    elm->next = next;
ffffffffc0200eba:	f11c                	sd	a5,32(a0)
    if (le != &free_list) {
ffffffffc0200ebc:	f6f71be3          	bne	a4,a5,ffffffffc0200e32 <insert_block+0x30>
}
ffffffffc0200ec0:	8082                	ret

ffffffffc0200ec2 <default_nr_free_pages>:
    SetPageProperty(base);
    nr_free += n;
    insert_block(base);
}

static size_t default_nr_free_pages(void) { return nr_free; }
ffffffffc0200ec2:	000aa517          	auipc	a0,0xaa
ffffffffc0200ec6:	4ce56503          	lwu	a0,1230(a0) # ffffffffc02ab390 <free_area+0x10>
ffffffffc0200eca:	8082                	ret

ffffffffc0200ecc <default_alloc_pages>:
    assert(n > 0);
ffffffffc0200ecc:	c541                	beqz	a0,ffffffffc0200f54 <default_alloc_pages+0x88>
    if (n > nr_free) return NULL;
ffffffffc0200ece:	000aa797          	auipc	a5,0xaa
ffffffffc0200ed2:	4c27e783          	lwu	a5,1218(a5) # ffffffffc02ab390 <free_area+0x10>
ffffffffc0200ed6:	86aa                	mv	a3,a0
ffffffffc0200ed8:	000aa617          	auipc	a2,0xaa
ffffffffc0200edc:	4a860613          	addi	a2,a2,1192 # ffffffffc02ab380 <free_area>
ffffffffc0200ee0:	06a7e863          	bltu	a5,a0,ffffffffc0200f50 <default_alloc_pages+0x84>
    return listelm->next;
ffffffffc0200ee4:	661c                	ld	a5,8(a2)
    for (list_entry_t *le = list_next(&free_list); le != &free_list;
ffffffffc0200ee6:	00c79663          	bne	a5,a2,ffffffffc0200ef2 <default_alloc_pages+0x26>
ffffffffc0200eea:	a09d                	j	ffffffffc0200f50 <default_alloc_pages+0x84>
ffffffffc0200eec:	679c                	ld	a5,8(a5)
ffffffffc0200eee:	06c78163          	beq	a5,a2,ffffffffc0200f50 <default_alloc_pages+0x84>
        if (p->property >= n) {
ffffffffc0200ef2:	ff87e703          	lwu	a4,-8(a5)
ffffffffc0200ef6:	fed76be3          	bltu	a4,a3,ffffffffc0200eec <default_alloc_pages+0x20>
    __list_del(listelm->prev, listelm->next);
ffffffffc0200efa:	0087b803          	ld	a6,8(a5)
    return listelm->prev;
ffffffffc0200efe:	638c                	ld	a1,0(a5)
        size_t remaining = best->property - n;
ffffffffc0200f00:	8f15                	sub	a4,a4,a3
        struct Page *p = le2page(le, page_link);
ffffffffc0200f02:	fe878513          	addi	a0,a5,-24
    prev->next = next;
ffffffffc0200f06:	0105b423          	sd	a6,8(a1)
    next->prev = prev;
ffffffffc0200f0a:	00b83023          	sd	a1,0(a6)
ffffffffc0200f0e:	ff078893          	addi	a7,a5,-16
ffffffffc0200f12:	5875                	li	a6,-3
ffffffffc0200f14:	6108b02f          	amoand.d	zero,a6,(a7)
        best->property = 0;
ffffffffc0200f18:	fe07ac23          	sw	zero,-8(a5)
        if (remaining) {
ffffffffc0200f1c:	c31d                	beqz	a4,ffffffffc0200f42 <default_alloc_pages+0x76>
            struct Page *tail = best + n;
ffffffffc0200f1e:	00669793          	slli	a5,a3,0x6
ffffffffc0200f22:	97aa                	add	a5,a5,a0
            tail->property = remaining;
ffffffffc0200f24:	cb98                	sw	a4,16(a5)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0200f26:	00878813          	addi	a6,a5,8
ffffffffc0200f2a:	4709                	li	a4,2
ffffffffc0200f2c:	40e8302f          	amoor.d	zero,a4,(a6)
    __list_add(elm, listelm, listelm->next);
ffffffffc0200f30:	6598                	ld	a4,8(a1)
            list_add(prev, &tail->page_link);
ffffffffc0200f32:	01878813          	addi	a6,a5,24
    prev->next = next->prev = elm;
ffffffffc0200f36:	01073023          	sd	a6,0(a4)
ffffffffc0200f3a:	0105b423          	sd	a6,8(a1)
    elm->next = next;
ffffffffc0200f3e:	f398                	sd	a4,32(a5)
    elm->prev = prev;
ffffffffc0200f40:	ef8c                	sd	a1,24(a5)
        nr_free -= n;
ffffffffc0200f42:	000aa797          	auipc	a5,0xaa
ffffffffc0200f46:	44e7a783          	lw	a5,1102(a5) # ffffffffc02ab390 <free_area+0x10>
ffffffffc0200f4a:	9f95                	subw	a5,a5,a3
ffffffffc0200f4c:	ca1c                	sw	a5,16(a2)
ffffffffc0200f4e:	8082                	ret
    return best;
ffffffffc0200f50:	4501                	li	a0,0
}
ffffffffc0200f52:	8082                	ret
static struct Page *default_alloc_pages(size_t n) {
ffffffffc0200f54:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc0200f56:	00005697          	auipc	a3,0x5
ffffffffc0200f5a:	53268693          	addi	a3,a3,1330 # ffffffffc0206488 <etext+0x7f2>
ffffffffc0200f5e:	00005617          	auipc	a2,0x5
ffffffffc0200f62:	53260613          	addi	a2,a2,1330 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0200f66:	03c00593          	li	a1,60
ffffffffc0200f6a:	00005517          	auipc	a0,0x5
ffffffffc0200f6e:	53e50513          	addi	a0,a0,1342 # ffffffffc02064a8 <etext+0x812>
static struct Page *default_alloc_pages(size_t n) {
ffffffffc0200f72:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0200f74:	cc6ff0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0200f78 <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0200f78:	711d                	addi	sp,sp,-96
ffffffffc0200f7a:	e0ca                	sd	s2,64(sp)
    return listelm->next;
ffffffffc0200f7c:	000aa917          	auipc	s2,0xaa
ffffffffc0200f80:	40490913          	addi	s2,s2,1028 # ffffffffc02ab380 <free_area>
ffffffffc0200f84:	00893783          	ld	a5,8(s2)
ffffffffc0200f88:	ec86                	sd	ra,88(sp)
ffffffffc0200f8a:	e8a2                	sd	s0,80(sp)
ffffffffc0200f8c:	e4a6                	sd	s1,72(sp)
ffffffffc0200f8e:	fc4e                	sd	s3,56(sp)
ffffffffc0200f90:	f852                	sd	s4,48(sp)
ffffffffc0200f92:	f456                	sd	s5,40(sp)
ffffffffc0200f94:	f05a                	sd	s6,32(sp)
ffffffffc0200f96:	ec5e                	sd	s7,24(sp)
ffffffffc0200f98:	e862                	sd	s8,16(sp)
ffffffffc0200f9a:	e466                	sd	s9,8(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f9c:	2d278c63          	beq	a5,s2,ffffffffc0201274 <default_check+0x2fc>
    int count = 0, total = 0;
ffffffffc0200fa0:	4401                	li	s0,0
ffffffffc0200fa2:	4481                	li	s1,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200fa4:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200fa8:	8b09                	andi	a4,a4,2
ffffffffc0200faa:	2c070963          	beqz	a4,ffffffffc020127c <default_check+0x304>
        count++, total += p->property;
ffffffffc0200fae:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200fb2:	679c                	ld	a5,8(a5)
ffffffffc0200fb4:	2485                	addiw	s1,s1,1
ffffffffc0200fb6:	9c39                	addw	s0,s0,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0200fb8:	ff2796e3          	bne	a5,s2,ffffffffc0200fa4 <default_check+0x2c>
    }
    assert(total == nr_free_pages());
ffffffffc0200fbc:	89a2                	mv	s3,s0
ffffffffc0200fbe:	643000ef          	jal	ffffffffc0201e00 <nr_free_pages>
ffffffffc0200fc2:	71351d63          	bne	a0,s3,ffffffffc02016dc <default_check+0x764>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200fc6:	4505                	li	a0,1
ffffffffc0200fc8:	5bb000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0200fcc:	8aaa                	mv	s5,a0
ffffffffc0200fce:	44050763          	beqz	a0,ffffffffc020141c <default_check+0x4a4>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200fd2:	4505                	li	a0,1
ffffffffc0200fd4:	5af000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0200fd8:	89aa                	mv	s3,a0
ffffffffc0200fda:	72050163          	beqz	a0,ffffffffc02016fc <default_check+0x784>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200fde:	4505                	li	a0,1
ffffffffc0200fe0:	5a3000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0200fe4:	8a2a                	mv	s4,a0
ffffffffc0200fe6:	4a050b63          	beqz	a0,ffffffffc020149c <default_check+0x524>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200fea:	2b3a8963          	beq	s5,s3,ffffffffc020129c <default_check+0x324>
ffffffffc0200fee:	2aaa8763          	beq	s5,a0,ffffffffc020129c <default_check+0x324>
ffffffffc0200ff2:	2aa98563          	beq	s3,a0,ffffffffc020129c <default_check+0x324>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200ff6:	000aa783          	lw	a5,0(s5) # ff0000 <_binary_obj___user_matrix_out_size+0xfe5148>
ffffffffc0200ffa:	2c079163          	bnez	a5,ffffffffc02012bc <default_check+0x344>
ffffffffc0200ffe:	0009a783          	lw	a5,0(s3)
ffffffffc0201002:	2a079d63          	bnez	a5,ffffffffc02012bc <default_check+0x344>
ffffffffc0201006:	411c                	lw	a5,0(a0)
ffffffffc0201008:	2a079a63          	bnez	a5,ffffffffc02012bc <default_check+0x344>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc020100c:	000ae797          	auipc	a5,0xae
ffffffffc0201010:	41c7b783          	ld	a5,1052(a5) # ffffffffc02af428 <pages>
ffffffffc0201014:	00007617          	auipc	a2,0x7
ffffffffc0201018:	16463603          	ld	a2,356(a2) # ffffffffc0208178 <nbase>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc020101c:	000ae697          	auipc	a3,0xae
ffffffffc0201020:	4046b683          	ld	a3,1028(a3) # ffffffffc02af420 <npage>
ffffffffc0201024:	40fa8733          	sub	a4,s5,a5
ffffffffc0201028:	8719                	srai	a4,a4,0x6
ffffffffc020102a:	9732                	add	a4,a4,a2
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc020102c:	0732                	slli	a4,a4,0xc
ffffffffc020102e:	06b2                	slli	a3,a3,0xc
ffffffffc0201030:	2ad77663          	bgeu	a4,a3,ffffffffc02012dc <default_check+0x364>
    return page - pages + nbase;
ffffffffc0201034:	40f98733          	sub	a4,s3,a5
ffffffffc0201038:	8719                	srai	a4,a4,0x6
ffffffffc020103a:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc020103c:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc020103e:	4cd77f63          	bgeu	a4,a3,ffffffffc020151c <default_check+0x5a4>
    return page - pages + nbase;
ffffffffc0201042:	40f507b3          	sub	a5,a0,a5
ffffffffc0201046:	8799                	srai	a5,a5,0x6
ffffffffc0201048:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc020104a:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc020104c:	32d7f863          	bgeu	a5,a3,ffffffffc020137c <default_check+0x404>
    assert(alloc_page() == NULL);
ffffffffc0201050:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0201052:	00093c03          	ld	s8,0(s2)
ffffffffc0201056:	00893b83          	ld	s7,8(s2)
    unsigned int nr_free_store = nr_free;
ffffffffc020105a:	000aab17          	auipc	s6,0xaa
ffffffffc020105e:	336b2b03          	lw	s6,822(s6) # ffffffffc02ab390 <free_area+0x10>
    elm->prev = elm->next = elm;
ffffffffc0201062:	01293023          	sd	s2,0(s2)
ffffffffc0201066:	01293423          	sd	s2,8(s2)
    nr_free = 0;
ffffffffc020106a:	000aa797          	auipc	a5,0xaa
ffffffffc020106e:	3207a323          	sw	zero,806(a5) # ffffffffc02ab390 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0201072:	511000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0201076:	2e051363          	bnez	a0,ffffffffc020135c <default_check+0x3e4>
    free_page(p0);
ffffffffc020107a:	8556                	mv	a0,s5
ffffffffc020107c:	4585                	li	a1,1
ffffffffc020107e:	543000ef          	jal	ffffffffc0201dc0 <free_pages>
    free_page(p1);
ffffffffc0201082:	854e                	mv	a0,s3
ffffffffc0201084:	4585                	li	a1,1
ffffffffc0201086:	53b000ef          	jal	ffffffffc0201dc0 <free_pages>
    free_page(p2);
ffffffffc020108a:	8552                	mv	a0,s4
ffffffffc020108c:	4585                	li	a1,1
ffffffffc020108e:	533000ef          	jal	ffffffffc0201dc0 <free_pages>
    assert(nr_free == 3);
ffffffffc0201092:	000aa717          	auipc	a4,0xaa
ffffffffc0201096:	2fe72703          	lw	a4,766(a4) # ffffffffc02ab390 <free_area+0x10>
ffffffffc020109a:	478d                	li	a5,3
ffffffffc020109c:	2af71063          	bne	a4,a5,ffffffffc020133c <default_check+0x3c4>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02010a0:	4505                	li	a0,1
ffffffffc02010a2:	4e1000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02010a6:	89aa                	mv	s3,a0
ffffffffc02010a8:	26050a63          	beqz	a0,ffffffffc020131c <default_check+0x3a4>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02010ac:	4505                	li	a0,1
ffffffffc02010ae:	4d5000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02010b2:	8aaa                	mv	s5,a0
ffffffffc02010b4:	3c050463          	beqz	a0,ffffffffc020147c <default_check+0x504>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02010b8:	4505                	li	a0,1
ffffffffc02010ba:	4c9000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02010be:	8a2a                	mv	s4,a0
ffffffffc02010c0:	38050e63          	beqz	a0,ffffffffc020145c <default_check+0x4e4>
    assert(alloc_page() == NULL);
ffffffffc02010c4:	4505                	li	a0,1
ffffffffc02010c6:	4bd000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02010ca:	36051963          	bnez	a0,ffffffffc020143c <default_check+0x4c4>
    free_page(p0);
ffffffffc02010ce:	4585                	li	a1,1
ffffffffc02010d0:	854e                	mv	a0,s3
ffffffffc02010d2:	4ef000ef          	jal	ffffffffc0201dc0 <free_pages>
    assert(!list_empty(&free_list));
ffffffffc02010d6:	00893783          	ld	a5,8(s2)
ffffffffc02010da:	23278163          	beq	a5,s2,ffffffffc02012fc <default_check+0x384>
    assert((p = alloc_page()) == p0);
ffffffffc02010de:	4505                	li	a0,1
ffffffffc02010e0:	4a3000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02010e4:	30a99c63          	bne	s3,a0,ffffffffc02013fc <default_check+0x484>
    assert(alloc_page() == NULL);
ffffffffc02010e8:	4505                	li	a0,1
ffffffffc02010ea:	499000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02010ee:	2e051763          	bnez	a0,ffffffffc02013dc <default_check+0x464>
    assert(nr_free == 0);
ffffffffc02010f2:	000aa797          	auipc	a5,0xaa
ffffffffc02010f6:	29e7a783          	lw	a5,670(a5) # ffffffffc02ab390 <free_area+0x10>
ffffffffc02010fa:	2c079163          	bnez	a5,ffffffffc02013bc <default_check+0x444>
    free_page(p);
ffffffffc02010fe:	854e                	mv	a0,s3
ffffffffc0201100:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc0201102:	01893023          	sd	s8,0(s2)
ffffffffc0201106:	01793423          	sd	s7,8(s2)
    nr_free = nr_free_store;
ffffffffc020110a:	01692823          	sw	s6,16(s2)
    free_page(p);
ffffffffc020110e:	4b3000ef          	jal	ffffffffc0201dc0 <free_pages>
    free_page(p1);
ffffffffc0201112:	8556                	mv	a0,s5
ffffffffc0201114:	4585                	li	a1,1
ffffffffc0201116:	4ab000ef          	jal	ffffffffc0201dc0 <free_pages>
    free_page(p2);
ffffffffc020111a:	8552                	mv	a0,s4
ffffffffc020111c:	4585                	li	a1,1
ffffffffc020111e:	4a3000ef          	jal	ffffffffc0201dc0 <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc0201122:	4515                	li	a0,5
ffffffffc0201124:	45f000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0201128:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc020112a:	26050963          	beqz	a0,ffffffffc020139c <default_check+0x424>
ffffffffc020112e:	651c                	ld	a5,8(a0)
    assert(!PageProperty(p0));
ffffffffc0201130:	8b89                	andi	a5,a5,2
ffffffffc0201132:	54079563          	bnez	a5,ffffffffc020167c <default_check+0x704>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc0201136:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0201138:	00093b83          	ld	s7,0(s2)
ffffffffc020113c:	00893b03          	ld	s6,8(s2)
ffffffffc0201140:	01293023          	sd	s2,0(s2)
ffffffffc0201144:	01293423          	sd	s2,8(s2)
    assert(alloc_page() == NULL);
ffffffffc0201148:	43b000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc020114c:	50051863          	bnez	a0,ffffffffc020165c <default_check+0x6e4>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc0201150:	08098a13          	addi	s4,s3,128
ffffffffc0201154:	8552                	mv	a0,s4
ffffffffc0201156:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc0201158:	000aac17          	auipc	s8,0xaa
ffffffffc020115c:	238c2c03          	lw	s8,568(s8) # ffffffffc02ab390 <free_area+0x10>
    nr_free = 0;
ffffffffc0201160:	000aa797          	auipc	a5,0xaa
ffffffffc0201164:	2207a823          	sw	zero,560(a5) # ffffffffc02ab390 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc0201168:	459000ef          	jal	ffffffffc0201dc0 <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc020116c:	4511                	li	a0,4
ffffffffc020116e:	415000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0201172:	4c051563          	bnez	a0,ffffffffc020163c <default_check+0x6c4>
ffffffffc0201176:	0889b783          	ld	a5,136(s3)
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc020117a:	8b89                	andi	a5,a5,2
ffffffffc020117c:	4a078063          	beqz	a5,ffffffffc020161c <default_check+0x6a4>
ffffffffc0201180:	0909a503          	lw	a0,144(s3)
ffffffffc0201184:	478d                	li	a5,3
ffffffffc0201186:	48f51b63          	bne	a0,a5,ffffffffc020161c <default_check+0x6a4>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc020118a:	3f9000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc020118e:	8aaa                	mv	s5,a0
ffffffffc0201190:	46050663          	beqz	a0,ffffffffc02015fc <default_check+0x684>
    assert(alloc_page() == NULL);
ffffffffc0201194:	4505                	li	a0,1
ffffffffc0201196:	3ed000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc020119a:	44051163          	bnez	a0,ffffffffc02015dc <default_check+0x664>
    assert(p0 + 2 == p1);
ffffffffc020119e:	415a1f63          	bne	s4,s5,ffffffffc02015bc <default_check+0x644>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc02011a2:	4585                	li	a1,1
ffffffffc02011a4:	854e                	mv	a0,s3
ffffffffc02011a6:	41b000ef          	jal	ffffffffc0201dc0 <free_pages>
    free_pages(p1, 3);
ffffffffc02011aa:	8552                	mv	a0,s4
ffffffffc02011ac:	458d                	li	a1,3
ffffffffc02011ae:	413000ef          	jal	ffffffffc0201dc0 <free_pages>
ffffffffc02011b2:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc02011b6:	04098c93          	addi	s9,s3,64
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc02011ba:	8b89                	andi	a5,a5,2
ffffffffc02011bc:	3e078063          	beqz	a5,ffffffffc020159c <default_check+0x624>
ffffffffc02011c0:	0109aa83          	lw	s5,16(s3)
ffffffffc02011c4:	4785                	li	a5,1
ffffffffc02011c6:	3cfa9b63          	bne	s5,a5,ffffffffc020159c <default_check+0x624>
ffffffffc02011ca:	008a3783          	ld	a5,8(s4)
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc02011ce:	8b89                	andi	a5,a5,2
ffffffffc02011d0:	3a078663          	beqz	a5,ffffffffc020157c <default_check+0x604>
ffffffffc02011d4:	010a2703          	lw	a4,16(s4)
ffffffffc02011d8:	478d                	li	a5,3
ffffffffc02011da:	3af71163          	bne	a4,a5,ffffffffc020157c <default_check+0x604>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc02011de:	8556                	mv	a0,s5
ffffffffc02011e0:	3a3000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02011e4:	36a99c63          	bne	s3,a0,ffffffffc020155c <default_check+0x5e4>
    free_page(p0);
ffffffffc02011e8:	85d6                	mv	a1,s5
ffffffffc02011ea:	3d7000ef          	jal	ffffffffc0201dc0 <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc02011ee:	4509                	li	a0,2
ffffffffc02011f0:	393000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02011f4:	34aa1463          	bne	s4,a0,ffffffffc020153c <default_check+0x5c4>

    free_pages(p0, 2);
ffffffffc02011f8:	4589                	li	a1,2
ffffffffc02011fa:	3c7000ef          	jal	ffffffffc0201dc0 <free_pages>
    free_page(p2);
ffffffffc02011fe:	85d6                	mv	a1,s5
ffffffffc0201200:	8566                	mv	a0,s9
ffffffffc0201202:	3bf000ef          	jal	ffffffffc0201dc0 <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201206:	4515                	li	a0,5
ffffffffc0201208:	37b000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc020120c:	89aa                	mv	s3,a0
ffffffffc020120e:	48050763          	beqz	a0,ffffffffc020169c <default_check+0x724>
    assert(alloc_page() == NULL);
ffffffffc0201212:	8556                	mv	a0,s5
ffffffffc0201214:	36f000ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0201218:	2e051263          	bnez	a0,ffffffffc02014fc <default_check+0x584>

    assert(nr_free == 0);
ffffffffc020121c:	000aa797          	auipc	a5,0xaa
ffffffffc0201220:	1747a783          	lw	a5,372(a5) # ffffffffc02ab390 <free_area+0x10>
ffffffffc0201224:	2a079c63          	bnez	a5,ffffffffc02014dc <default_check+0x564>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc0201228:	854e                	mv	a0,s3
ffffffffc020122a:	4595                	li	a1,5
    nr_free = nr_free_store;
ffffffffc020122c:	01892823          	sw	s8,16(s2)
    free_list = free_list_store;
ffffffffc0201230:	01793023          	sd	s7,0(s2)
ffffffffc0201234:	01693423          	sd	s6,8(s2)
    free_pages(p0, 5);
ffffffffc0201238:	389000ef          	jal	ffffffffc0201dc0 <free_pages>
    return listelm->next;
ffffffffc020123c:	00893783          	ld	a5,8(s2)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0201240:	01278963          	beq	a5,s2,ffffffffc0201252 <default_check+0x2da>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc0201244:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201248:	679c                	ld	a5,8(a5)
ffffffffc020124a:	34fd                	addiw	s1,s1,-1
ffffffffc020124c:	9c19                	subw	s0,s0,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc020124e:	ff279be3          	bne	a5,s2,ffffffffc0201244 <default_check+0x2cc>
    }
    assert(count == 0);
ffffffffc0201252:	26049563          	bnez	s1,ffffffffc02014bc <default_check+0x544>
    assert(total == 0);
ffffffffc0201256:	46041363          	bnez	s0,ffffffffc02016bc <default_check+0x744>
}
ffffffffc020125a:	60e6                	ld	ra,88(sp)
ffffffffc020125c:	6446                	ld	s0,80(sp)
ffffffffc020125e:	64a6                	ld	s1,72(sp)
ffffffffc0201260:	6906                	ld	s2,64(sp)
ffffffffc0201262:	79e2                	ld	s3,56(sp)
ffffffffc0201264:	7a42                	ld	s4,48(sp)
ffffffffc0201266:	7aa2                	ld	s5,40(sp)
ffffffffc0201268:	7b02                	ld	s6,32(sp)
ffffffffc020126a:	6be2                	ld	s7,24(sp)
ffffffffc020126c:	6c42                	ld	s8,16(sp)
ffffffffc020126e:	6ca2                	ld	s9,8(sp)
ffffffffc0201270:	6125                	addi	sp,sp,96
ffffffffc0201272:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc0201274:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc0201276:	4401                	li	s0,0
ffffffffc0201278:	4481                	li	s1,0
ffffffffc020127a:	b391                	j	ffffffffc0200fbe <default_check+0x46>
        assert(PageProperty(p));
ffffffffc020127c:	00005697          	auipc	a3,0x5
ffffffffc0201280:	24468693          	addi	a3,a3,580 # ffffffffc02064c0 <etext+0x82a>
ffffffffc0201284:	00005617          	auipc	a2,0x5
ffffffffc0201288:	20c60613          	addi	a2,a2,524 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020128c:	0af00593          	li	a1,175
ffffffffc0201290:	00005517          	auipc	a0,0x5
ffffffffc0201294:	21850513          	addi	a0,a0,536 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201298:	9a2ff0ef          	jal	ffffffffc020043a <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc020129c:	00005697          	auipc	a3,0x5
ffffffffc02012a0:	2b468693          	addi	a3,a3,692 # ffffffffc0206550 <etext+0x8ba>
ffffffffc02012a4:	00005617          	auipc	a2,0x5
ffffffffc02012a8:	1ec60613          	addi	a2,a2,492 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02012ac:	07a00593          	li	a1,122
ffffffffc02012b0:	00005517          	auipc	a0,0x5
ffffffffc02012b4:	1f850513          	addi	a0,a0,504 # ffffffffc02064a8 <etext+0x812>
ffffffffc02012b8:	982ff0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc02012bc:	00005697          	auipc	a3,0x5
ffffffffc02012c0:	2bc68693          	addi	a3,a3,700 # ffffffffc0206578 <etext+0x8e2>
ffffffffc02012c4:	00005617          	auipc	a2,0x5
ffffffffc02012c8:	1cc60613          	addi	a2,a2,460 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02012cc:	07b00593          	li	a1,123
ffffffffc02012d0:	00005517          	auipc	a0,0x5
ffffffffc02012d4:	1d850513          	addi	a0,a0,472 # ffffffffc02064a8 <etext+0x812>
ffffffffc02012d8:	962ff0ef          	jal	ffffffffc020043a <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc02012dc:	00005697          	auipc	a3,0x5
ffffffffc02012e0:	2dc68693          	addi	a3,a3,732 # ffffffffc02065b8 <etext+0x922>
ffffffffc02012e4:	00005617          	auipc	a2,0x5
ffffffffc02012e8:	1ac60613          	addi	a2,a2,428 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02012ec:	07d00593          	li	a1,125
ffffffffc02012f0:	00005517          	auipc	a0,0x5
ffffffffc02012f4:	1b850513          	addi	a0,a0,440 # ffffffffc02064a8 <etext+0x812>
ffffffffc02012f8:	942ff0ef          	jal	ffffffffc020043a <__panic>
    assert(!list_empty(&free_list));
ffffffffc02012fc:	00005697          	auipc	a3,0x5
ffffffffc0201300:	34468693          	addi	a3,a3,836 # ffffffffc0206640 <etext+0x9aa>
ffffffffc0201304:	00005617          	auipc	a2,0x5
ffffffffc0201308:	18c60613          	addi	a2,a2,396 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020130c:	09600593          	li	a1,150
ffffffffc0201310:	00005517          	auipc	a0,0x5
ffffffffc0201314:	19850513          	addi	a0,a0,408 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201318:	922ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc020131c:	00005697          	auipc	a3,0x5
ffffffffc0201320:	1d468693          	addi	a3,a3,468 # ffffffffc02064f0 <etext+0x85a>
ffffffffc0201324:	00005617          	auipc	a2,0x5
ffffffffc0201328:	16c60613          	addi	a2,a2,364 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020132c:	08f00593          	li	a1,143
ffffffffc0201330:	00005517          	auipc	a0,0x5
ffffffffc0201334:	17850513          	addi	a0,a0,376 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201338:	902ff0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free == 3);
ffffffffc020133c:	00005697          	auipc	a3,0x5
ffffffffc0201340:	2f468693          	addi	a3,a3,756 # ffffffffc0206630 <etext+0x99a>
ffffffffc0201344:	00005617          	auipc	a2,0x5
ffffffffc0201348:	14c60613          	addi	a2,a2,332 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020134c:	08d00593          	li	a1,141
ffffffffc0201350:	00005517          	auipc	a0,0x5
ffffffffc0201354:	15850513          	addi	a0,a0,344 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201358:	8e2ff0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc020135c:	00005697          	auipc	a3,0x5
ffffffffc0201360:	2bc68693          	addi	a3,a3,700 # ffffffffc0206618 <etext+0x982>
ffffffffc0201364:	00005617          	auipc	a2,0x5
ffffffffc0201368:	12c60613          	addi	a2,a2,300 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020136c:	08800593          	li	a1,136
ffffffffc0201370:	00005517          	auipc	a0,0x5
ffffffffc0201374:	13850513          	addi	a0,a0,312 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201378:	8c2ff0ef          	jal	ffffffffc020043a <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc020137c:	00005697          	auipc	a3,0x5
ffffffffc0201380:	27c68693          	addi	a3,a3,636 # ffffffffc02065f8 <etext+0x962>
ffffffffc0201384:	00005617          	auipc	a2,0x5
ffffffffc0201388:	10c60613          	addi	a2,a2,268 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020138c:	07f00593          	li	a1,127
ffffffffc0201390:	00005517          	auipc	a0,0x5
ffffffffc0201394:	11850513          	addi	a0,a0,280 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201398:	8a2ff0ef          	jal	ffffffffc020043a <__panic>
    assert(p0 != NULL);
ffffffffc020139c:	00005697          	auipc	a3,0x5
ffffffffc02013a0:	2ec68693          	addi	a3,a3,748 # ffffffffc0206688 <etext+0x9f2>
ffffffffc02013a4:	00005617          	auipc	a2,0x5
ffffffffc02013a8:	0ec60613          	addi	a2,a2,236 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02013ac:	0b700593          	li	a1,183
ffffffffc02013b0:	00005517          	auipc	a0,0x5
ffffffffc02013b4:	0f850513          	addi	a0,a0,248 # ffffffffc02064a8 <etext+0x812>
ffffffffc02013b8:	882ff0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free == 0);
ffffffffc02013bc:	00005697          	auipc	a3,0x5
ffffffffc02013c0:	2bc68693          	addi	a3,a3,700 # ffffffffc0206678 <etext+0x9e2>
ffffffffc02013c4:	00005617          	auipc	a2,0x5
ffffffffc02013c8:	0cc60613          	addi	a2,a2,204 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02013cc:	09c00593          	li	a1,156
ffffffffc02013d0:	00005517          	auipc	a0,0x5
ffffffffc02013d4:	0d850513          	addi	a0,a0,216 # ffffffffc02064a8 <etext+0x812>
ffffffffc02013d8:	862ff0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc02013dc:	00005697          	auipc	a3,0x5
ffffffffc02013e0:	23c68693          	addi	a3,a3,572 # ffffffffc0206618 <etext+0x982>
ffffffffc02013e4:	00005617          	auipc	a2,0x5
ffffffffc02013e8:	0ac60613          	addi	a2,a2,172 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02013ec:	09a00593          	li	a1,154
ffffffffc02013f0:	00005517          	auipc	a0,0x5
ffffffffc02013f4:	0b850513          	addi	a0,a0,184 # ffffffffc02064a8 <etext+0x812>
ffffffffc02013f8:	842ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc02013fc:	00005697          	auipc	a3,0x5
ffffffffc0201400:	25c68693          	addi	a3,a3,604 # ffffffffc0206658 <etext+0x9c2>
ffffffffc0201404:	00005617          	auipc	a2,0x5
ffffffffc0201408:	08c60613          	addi	a2,a2,140 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020140c:	09900593          	li	a1,153
ffffffffc0201410:	00005517          	auipc	a0,0x5
ffffffffc0201414:	09850513          	addi	a0,a0,152 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201418:	822ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc020141c:	00005697          	auipc	a3,0x5
ffffffffc0201420:	0d468693          	addi	a3,a3,212 # ffffffffc02064f0 <etext+0x85a>
ffffffffc0201424:	00005617          	auipc	a2,0x5
ffffffffc0201428:	06c60613          	addi	a2,a2,108 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020142c:	07600593          	li	a1,118
ffffffffc0201430:	00005517          	auipc	a0,0x5
ffffffffc0201434:	07850513          	addi	a0,a0,120 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201438:	802ff0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc020143c:	00005697          	auipc	a3,0x5
ffffffffc0201440:	1dc68693          	addi	a3,a3,476 # ffffffffc0206618 <etext+0x982>
ffffffffc0201444:	00005617          	auipc	a2,0x5
ffffffffc0201448:	04c60613          	addi	a2,a2,76 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020144c:	09300593          	li	a1,147
ffffffffc0201450:	00005517          	auipc	a0,0x5
ffffffffc0201454:	05850513          	addi	a0,a0,88 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201458:	fe3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc020145c:	00005697          	auipc	a3,0x5
ffffffffc0201460:	0d468693          	addi	a3,a3,212 # ffffffffc0206530 <etext+0x89a>
ffffffffc0201464:	00005617          	auipc	a2,0x5
ffffffffc0201468:	02c60613          	addi	a2,a2,44 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020146c:	09100593          	li	a1,145
ffffffffc0201470:	00005517          	auipc	a0,0x5
ffffffffc0201474:	03850513          	addi	a0,a0,56 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201478:	fc3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc020147c:	00005697          	auipc	a3,0x5
ffffffffc0201480:	09468693          	addi	a3,a3,148 # ffffffffc0206510 <etext+0x87a>
ffffffffc0201484:	00005617          	auipc	a2,0x5
ffffffffc0201488:	00c60613          	addi	a2,a2,12 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020148c:	09000593          	li	a1,144
ffffffffc0201490:	00005517          	auipc	a0,0x5
ffffffffc0201494:	01850513          	addi	a0,a0,24 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201498:	fa3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc020149c:	00005697          	auipc	a3,0x5
ffffffffc02014a0:	09468693          	addi	a3,a3,148 # ffffffffc0206530 <etext+0x89a>
ffffffffc02014a4:	00005617          	auipc	a2,0x5
ffffffffc02014a8:	fec60613          	addi	a2,a2,-20 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02014ac:	07800593          	li	a1,120
ffffffffc02014b0:	00005517          	auipc	a0,0x5
ffffffffc02014b4:	ff850513          	addi	a0,a0,-8 # ffffffffc02064a8 <etext+0x812>
ffffffffc02014b8:	f83fe0ef          	jal	ffffffffc020043a <__panic>
    assert(count == 0);
ffffffffc02014bc:	00005697          	auipc	a3,0x5
ffffffffc02014c0:	31c68693          	addi	a3,a3,796 # ffffffffc02067d8 <etext+0xb42>
ffffffffc02014c4:	00005617          	auipc	a2,0x5
ffffffffc02014c8:	fcc60613          	addi	a2,a2,-52 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02014cc:	0e500593          	li	a1,229
ffffffffc02014d0:	00005517          	auipc	a0,0x5
ffffffffc02014d4:	fd850513          	addi	a0,a0,-40 # ffffffffc02064a8 <etext+0x812>
ffffffffc02014d8:	f63fe0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free == 0);
ffffffffc02014dc:	00005697          	auipc	a3,0x5
ffffffffc02014e0:	19c68693          	addi	a3,a3,412 # ffffffffc0206678 <etext+0x9e2>
ffffffffc02014e4:	00005617          	auipc	a2,0x5
ffffffffc02014e8:	fac60613          	addi	a2,a2,-84 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02014ec:	0d900593          	li	a1,217
ffffffffc02014f0:	00005517          	auipc	a0,0x5
ffffffffc02014f4:	fb850513          	addi	a0,a0,-72 # ffffffffc02064a8 <etext+0x812>
ffffffffc02014f8:	f43fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc02014fc:	00005697          	auipc	a3,0x5
ffffffffc0201500:	11c68693          	addi	a3,a3,284 # ffffffffc0206618 <etext+0x982>
ffffffffc0201504:	00005617          	auipc	a2,0x5
ffffffffc0201508:	f8c60613          	addi	a2,a2,-116 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020150c:	0d700593          	li	a1,215
ffffffffc0201510:	00005517          	auipc	a0,0x5
ffffffffc0201514:	f9850513          	addi	a0,a0,-104 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201518:	f23fe0ef          	jal	ffffffffc020043a <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc020151c:	00005697          	auipc	a3,0x5
ffffffffc0201520:	0bc68693          	addi	a3,a3,188 # ffffffffc02065d8 <etext+0x942>
ffffffffc0201524:	00005617          	auipc	a2,0x5
ffffffffc0201528:	f6c60613          	addi	a2,a2,-148 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020152c:	07e00593          	li	a1,126
ffffffffc0201530:	00005517          	auipc	a0,0x5
ffffffffc0201534:	f7850513          	addi	a0,a0,-136 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201538:	f03fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc020153c:	00005697          	auipc	a3,0x5
ffffffffc0201540:	25c68693          	addi	a3,a3,604 # ffffffffc0206798 <etext+0xb02>
ffffffffc0201544:	00005617          	auipc	a2,0x5
ffffffffc0201548:	f4c60613          	addi	a2,a2,-180 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020154c:	0d100593          	li	a1,209
ffffffffc0201550:	00005517          	auipc	a0,0x5
ffffffffc0201554:	f5850513          	addi	a0,a0,-168 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201558:	ee3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc020155c:	00005697          	auipc	a3,0x5
ffffffffc0201560:	21c68693          	addi	a3,a3,540 # ffffffffc0206778 <etext+0xae2>
ffffffffc0201564:	00005617          	auipc	a2,0x5
ffffffffc0201568:	f2c60613          	addi	a2,a2,-212 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020156c:	0cf00593          	li	a1,207
ffffffffc0201570:	00005517          	auipc	a0,0x5
ffffffffc0201574:	f3850513          	addi	a0,a0,-200 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201578:	ec3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc020157c:	00005697          	auipc	a3,0x5
ffffffffc0201580:	1d468693          	addi	a3,a3,468 # ffffffffc0206750 <etext+0xaba>
ffffffffc0201584:	00005617          	auipc	a2,0x5
ffffffffc0201588:	f0c60613          	addi	a2,a2,-244 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020158c:	0cd00593          	li	a1,205
ffffffffc0201590:	00005517          	auipc	a0,0x5
ffffffffc0201594:	f1850513          	addi	a0,a0,-232 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201598:	ea3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc020159c:	00005697          	auipc	a3,0x5
ffffffffc02015a0:	18c68693          	addi	a3,a3,396 # ffffffffc0206728 <etext+0xa92>
ffffffffc02015a4:	00005617          	auipc	a2,0x5
ffffffffc02015a8:	eec60613          	addi	a2,a2,-276 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02015ac:	0cc00593          	li	a1,204
ffffffffc02015b0:	00005517          	auipc	a0,0x5
ffffffffc02015b4:	ef850513          	addi	a0,a0,-264 # ffffffffc02064a8 <etext+0x812>
ffffffffc02015b8:	e83fe0ef          	jal	ffffffffc020043a <__panic>
    assert(p0 + 2 == p1);
ffffffffc02015bc:	00005697          	auipc	a3,0x5
ffffffffc02015c0:	15c68693          	addi	a3,a3,348 # ffffffffc0206718 <etext+0xa82>
ffffffffc02015c4:	00005617          	auipc	a2,0x5
ffffffffc02015c8:	ecc60613          	addi	a2,a2,-308 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02015cc:	0c700593          	li	a1,199
ffffffffc02015d0:	00005517          	auipc	a0,0x5
ffffffffc02015d4:	ed850513          	addi	a0,a0,-296 # ffffffffc02064a8 <etext+0x812>
ffffffffc02015d8:	e63fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc02015dc:	00005697          	auipc	a3,0x5
ffffffffc02015e0:	03c68693          	addi	a3,a3,60 # ffffffffc0206618 <etext+0x982>
ffffffffc02015e4:	00005617          	auipc	a2,0x5
ffffffffc02015e8:	eac60613          	addi	a2,a2,-340 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02015ec:	0c600593          	li	a1,198
ffffffffc02015f0:	00005517          	auipc	a0,0x5
ffffffffc02015f4:	eb850513          	addi	a0,a0,-328 # ffffffffc02064a8 <etext+0x812>
ffffffffc02015f8:	e43fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc02015fc:	00005697          	auipc	a3,0x5
ffffffffc0201600:	0fc68693          	addi	a3,a3,252 # ffffffffc02066f8 <etext+0xa62>
ffffffffc0201604:	00005617          	auipc	a2,0x5
ffffffffc0201608:	e8c60613          	addi	a2,a2,-372 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020160c:	0c500593          	li	a1,197
ffffffffc0201610:	00005517          	auipc	a0,0x5
ffffffffc0201614:	e9850513          	addi	a0,a0,-360 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201618:	e23fe0ef          	jal	ffffffffc020043a <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc020161c:	00005697          	auipc	a3,0x5
ffffffffc0201620:	0ac68693          	addi	a3,a3,172 # ffffffffc02066c8 <etext+0xa32>
ffffffffc0201624:	00005617          	auipc	a2,0x5
ffffffffc0201628:	e6c60613          	addi	a2,a2,-404 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020162c:	0c400593          	li	a1,196
ffffffffc0201630:	00005517          	auipc	a0,0x5
ffffffffc0201634:	e7850513          	addi	a0,a0,-392 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201638:	e03fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc020163c:	00005697          	auipc	a3,0x5
ffffffffc0201640:	07468693          	addi	a3,a3,116 # ffffffffc02066b0 <etext+0xa1a>
ffffffffc0201644:	00005617          	auipc	a2,0x5
ffffffffc0201648:	e4c60613          	addi	a2,a2,-436 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020164c:	0c300593          	li	a1,195
ffffffffc0201650:	00005517          	auipc	a0,0x5
ffffffffc0201654:	e5850513          	addi	a0,a0,-424 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201658:	de3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc020165c:	00005697          	auipc	a3,0x5
ffffffffc0201660:	fbc68693          	addi	a3,a3,-68 # ffffffffc0206618 <etext+0x982>
ffffffffc0201664:	00005617          	auipc	a2,0x5
ffffffffc0201668:	e2c60613          	addi	a2,a2,-468 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020166c:	0bd00593          	li	a1,189
ffffffffc0201670:	00005517          	auipc	a0,0x5
ffffffffc0201674:	e3850513          	addi	a0,a0,-456 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201678:	dc3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(!PageProperty(p0));
ffffffffc020167c:	00005697          	auipc	a3,0x5
ffffffffc0201680:	01c68693          	addi	a3,a3,28 # ffffffffc0206698 <etext+0xa02>
ffffffffc0201684:	00005617          	auipc	a2,0x5
ffffffffc0201688:	e0c60613          	addi	a2,a2,-500 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020168c:	0b800593          	li	a1,184
ffffffffc0201690:	00005517          	auipc	a0,0x5
ffffffffc0201694:	e1850513          	addi	a0,a0,-488 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201698:	da3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc020169c:	00005697          	auipc	a3,0x5
ffffffffc02016a0:	11c68693          	addi	a3,a3,284 # ffffffffc02067b8 <etext+0xb22>
ffffffffc02016a4:	00005617          	auipc	a2,0x5
ffffffffc02016a8:	dec60613          	addi	a2,a2,-532 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02016ac:	0d600593          	li	a1,214
ffffffffc02016b0:	00005517          	auipc	a0,0x5
ffffffffc02016b4:	df850513          	addi	a0,a0,-520 # ffffffffc02064a8 <etext+0x812>
ffffffffc02016b8:	d83fe0ef          	jal	ffffffffc020043a <__panic>
    assert(total == 0);
ffffffffc02016bc:	00005697          	auipc	a3,0x5
ffffffffc02016c0:	12c68693          	addi	a3,a3,300 # ffffffffc02067e8 <etext+0xb52>
ffffffffc02016c4:	00005617          	auipc	a2,0x5
ffffffffc02016c8:	dcc60613          	addi	a2,a2,-564 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02016cc:	0e600593          	li	a1,230
ffffffffc02016d0:	00005517          	auipc	a0,0x5
ffffffffc02016d4:	dd850513          	addi	a0,a0,-552 # ffffffffc02064a8 <etext+0x812>
ffffffffc02016d8:	d63fe0ef          	jal	ffffffffc020043a <__panic>
    assert(total == nr_free_pages());
ffffffffc02016dc:	00005697          	auipc	a3,0x5
ffffffffc02016e0:	df468693          	addi	a3,a3,-524 # ffffffffc02064d0 <etext+0x83a>
ffffffffc02016e4:	00005617          	auipc	a2,0x5
ffffffffc02016e8:	dac60613          	addi	a2,a2,-596 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02016ec:	0b200593          	li	a1,178
ffffffffc02016f0:	00005517          	auipc	a0,0x5
ffffffffc02016f4:	db850513          	addi	a0,a0,-584 # ffffffffc02064a8 <etext+0x812>
ffffffffc02016f8:	d43fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02016fc:	00005697          	auipc	a3,0x5
ffffffffc0201700:	e1468693          	addi	a3,a3,-492 # ffffffffc0206510 <etext+0x87a>
ffffffffc0201704:	00005617          	auipc	a2,0x5
ffffffffc0201708:	d8c60613          	addi	a2,a2,-628 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020170c:	07700593          	li	a1,119
ffffffffc0201710:	00005517          	auipc	a0,0x5
ffffffffc0201714:	d9850513          	addi	a0,a0,-616 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201718:	d23fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020171c <default_free_pages>:
static void default_free_pages(struct Page *base, size_t n) {
ffffffffc020171c:	1141                	addi	sp,sp,-16
ffffffffc020171e:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201720:	c9bd                	beqz	a1,ffffffffc0201796 <default_free_pages+0x7a>
    for (struct Page *p = base; p < base + n; p++) {
ffffffffc0201722:	00659693          	slli	a3,a1,0x6
ffffffffc0201726:	96aa                	add	a3,a3,a0
ffffffffc0201728:	87aa                	mv	a5,a0
ffffffffc020172a:	02d57263          	bgeu	a0,a3,ffffffffc020174e <default_free_pages+0x32>
ffffffffc020172e:	6798                	ld	a4,8(a5)
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201730:	8b05                	andi	a4,a4,1
ffffffffc0201732:	e331                	bnez	a4,ffffffffc0201776 <default_free_pages+0x5a>
ffffffffc0201734:	6798                	ld	a4,8(a5)
ffffffffc0201736:	8b09                	andi	a4,a4,2
ffffffffc0201738:	ef1d                	bnez	a4,ffffffffc0201776 <default_free_pages+0x5a>
        p->flags = p->property = 0;
ffffffffc020173a:	0007a823          	sw	zero,16(a5)
ffffffffc020173e:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc0201742:	0007a023          	sw	zero,0(a5)
    for (struct Page *p = base; p < base + n; p++) {
ffffffffc0201746:	04078793          	addi	a5,a5,64
ffffffffc020174a:	fed7e2e3          	bltu	a5,a3,ffffffffc020172e <default_free_pages+0x12>
    base->property = n;
ffffffffc020174e:	2581                	sext.w	a1,a1
ffffffffc0201750:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201752:	4789                	li	a5,2
ffffffffc0201754:	00850713          	addi	a4,a0,8
ffffffffc0201758:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc020175c:	000aa797          	auipc	a5,0xaa
ffffffffc0201760:	c347a783          	lw	a5,-972(a5) # ffffffffc02ab390 <free_area+0x10>
}
ffffffffc0201764:	60a2                	ld	ra,8(sp)
    nr_free += n;
ffffffffc0201766:	9fad                	addw	a5,a5,a1
ffffffffc0201768:	000aa717          	auipc	a4,0xaa
ffffffffc020176c:	c2f72423          	sw	a5,-984(a4) # ffffffffc02ab390 <free_area+0x10>
}
ffffffffc0201770:	0141                	addi	sp,sp,16
    insert_block(base);
ffffffffc0201772:	e90ff06f          	j	ffffffffc0200e02 <insert_block>
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201776:	00005697          	auipc	a3,0x5
ffffffffc020177a:	08268693          	addi	a3,a3,130 # ffffffffc02067f8 <etext+0xb62>
ffffffffc020177e:	00005617          	auipc	a2,0x5
ffffffffc0201782:	d1260613          	addi	a2,a2,-750 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0201786:	05b00593          	li	a1,91
ffffffffc020178a:	00005517          	auipc	a0,0x5
ffffffffc020178e:	d1e50513          	addi	a0,a0,-738 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201792:	ca9fe0ef          	jal	ffffffffc020043a <__panic>
    assert(n > 0);
ffffffffc0201796:	00005697          	auipc	a3,0x5
ffffffffc020179a:	cf268693          	addi	a3,a3,-782 # ffffffffc0206488 <etext+0x7f2>
ffffffffc020179e:	00005617          	auipc	a2,0x5
ffffffffc02017a2:	cf260613          	addi	a2,a2,-782 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02017a6:	05900593          	li	a1,89
ffffffffc02017aa:	00005517          	auipc	a0,0x5
ffffffffc02017ae:	cfe50513          	addi	a0,a0,-770 # ffffffffc02064a8 <etext+0x812>
ffffffffc02017b2:	c89fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02017b6 <default_init_memmap>:
static void default_init_memmap(struct Page *base, size_t n) {
ffffffffc02017b6:	1141                	addi	sp,sp,-16
ffffffffc02017b8:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02017ba:	c9a5                	beqz	a1,ffffffffc020182a <default_init_memmap+0x74>
    for (struct Page *p = base; p < base + n; p++) {
ffffffffc02017bc:	00659693          	slli	a3,a1,0x6
ffffffffc02017c0:	96aa                	add	a3,a3,a0
ffffffffc02017c2:	87aa                	mv	a5,a0
ffffffffc02017c4:	00d57f63          	bgeu	a0,a3,ffffffffc02017e2 <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc02017c8:	6798                	ld	a4,8(a5)
        assert(PageReserved(p));
ffffffffc02017ca:	8b05                	andi	a4,a4,1
ffffffffc02017cc:	cf1d                	beqz	a4,ffffffffc020180a <default_init_memmap+0x54>
        p->flags = p->property = 0;
ffffffffc02017ce:	0007a823          	sw	zero,16(a5)
ffffffffc02017d2:	0007b423          	sd	zero,8(a5)
ffffffffc02017d6:	0007a023          	sw	zero,0(a5)
    for (struct Page *p = base; p < base + n; p++) {
ffffffffc02017da:	04078793          	addi	a5,a5,64
ffffffffc02017de:	fed7e5e3          	bltu	a5,a3,ffffffffc02017c8 <default_init_memmap+0x12>
    base->property = n;
ffffffffc02017e2:	2581                	sext.w	a1,a1
ffffffffc02017e4:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02017e6:	4789                	li	a5,2
ffffffffc02017e8:	00850713          	addi	a4,a0,8
ffffffffc02017ec:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc02017f0:	000aa797          	auipc	a5,0xaa
ffffffffc02017f4:	ba07a783          	lw	a5,-1120(a5) # ffffffffc02ab390 <free_area+0x10>
}
ffffffffc02017f8:	60a2                	ld	ra,8(sp)
    nr_free += n;
ffffffffc02017fa:	9fad                	addw	a5,a5,a1
ffffffffc02017fc:	000aa717          	auipc	a4,0xaa
ffffffffc0201800:	b8f72a23          	sw	a5,-1132(a4) # ffffffffc02ab390 <free_area+0x10>
}
ffffffffc0201804:	0141                	addi	sp,sp,16
    insert_block(base);
ffffffffc0201806:	dfcff06f          	j	ffffffffc0200e02 <insert_block>
        assert(PageReserved(p));
ffffffffc020180a:	00005697          	auipc	a3,0x5
ffffffffc020180e:	01668693          	addi	a3,a3,22 # ffffffffc0206820 <etext+0xb8a>
ffffffffc0201812:	00005617          	auipc	a2,0x5
ffffffffc0201816:	c7e60613          	addi	a2,a2,-898 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020181a:	03100593          	li	a1,49
ffffffffc020181e:	00005517          	auipc	a0,0x5
ffffffffc0201822:	c8a50513          	addi	a0,a0,-886 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201826:	c15fe0ef          	jal	ffffffffc020043a <__panic>
    assert(n > 0);
ffffffffc020182a:	00005697          	auipc	a3,0x5
ffffffffc020182e:	c5e68693          	addi	a3,a3,-930 # ffffffffc0206488 <etext+0x7f2>
ffffffffc0201832:	00005617          	auipc	a2,0x5
ffffffffc0201836:	c5e60613          	addi	a2,a2,-930 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020183a:	02f00593          	li	a1,47
ffffffffc020183e:	00005517          	auipc	a0,0x5
ffffffffc0201842:	c6a50513          	addi	a0,a0,-918 # ffffffffc02064a8 <etext+0x812>
ffffffffc0201846:	bf5fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020184a <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc020184a:	c955                	beqz	a0,ffffffffc02018fe <slob_free+0xb4>
{
ffffffffc020184c:	1141                	addi	sp,sp,-16
ffffffffc020184e:	e022                	sd	s0,0(sp)
ffffffffc0201850:	e406                	sd	ra,8(sp)
ffffffffc0201852:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc0201854:	e9c9                	bnez	a1,ffffffffc02018e6 <slob_free+0x9c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201856:	100027f3          	csrr	a5,sstatus
ffffffffc020185a:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020185c:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020185e:	efc1                	bnez	a5,ffffffffc02018f6 <slob_free+0xac>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201860:	000a9617          	auipc	a2,0xa9
ffffffffc0201864:	71060613          	addi	a2,a2,1808 # ffffffffc02aaf70 <slobfree>
ffffffffc0201868:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc020186a:	873e                	mv	a4,a5
ffffffffc020186c:	679c                	ld	a5,8(a5)
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc020186e:	02877a63          	bgeu	a4,s0,ffffffffc02018a2 <slob_free+0x58>
ffffffffc0201872:	00f46463          	bltu	s0,a5,ffffffffc020187a <slob_free+0x30>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201876:	fef76ae3          	bltu	a4,a5,ffffffffc020186a <slob_free+0x20>
			break;

	if (b + b->units == cur->next)
ffffffffc020187a:	400c                	lw	a1,0(s0)
ffffffffc020187c:	00459693          	slli	a3,a1,0x4
ffffffffc0201880:	96a2                	add	a3,a3,s0
ffffffffc0201882:	02d78a63          	beq	a5,a3,ffffffffc02018b6 <slob_free+0x6c>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc0201886:	430c                	lw	a1,0(a4)
ffffffffc0201888:	e41c                	sd	a5,8(s0)
ffffffffc020188a:	00459693          	slli	a3,a1,0x4
ffffffffc020188e:	96ba                	add	a3,a3,a4
ffffffffc0201890:	02d40e63          	beq	s0,a3,ffffffffc02018cc <slob_free+0x82>
ffffffffc0201894:	e700                	sd	s0,8(a4)
		cur->next = b->next;
	}
	else
		cur->next = b;

	slobfree = cur;
ffffffffc0201896:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc0201898:	e131                	bnez	a0,ffffffffc02018dc <slob_free+0x92>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc020189a:	60a2                	ld	ra,8(sp)
ffffffffc020189c:	6402                	ld	s0,0(sp)
ffffffffc020189e:	0141                	addi	sp,sp,16
ffffffffc02018a0:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc02018a2:	fcf764e3          	bltu	a4,a5,ffffffffc020186a <slob_free+0x20>
ffffffffc02018a6:	fcf472e3          	bgeu	s0,a5,ffffffffc020186a <slob_free+0x20>
	if (b + b->units == cur->next)
ffffffffc02018aa:	400c                	lw	a1,0(s0)
ffffffffc02018ac:	00459693          	slli	a3,a1,0x4
ffffffffc02018b0:	96a2                	add	a3,a3,s0
ffffffffc02018b2:	fcd79ae3          	bne	a5,a3,ffffffffc0201886 <slob_free+0x3c>
		b->units += cur->next->units;
ffffffffc02018b6:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc02018b8:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc02018ba:	9ead                	addw	a3,a3,a1
ffffffffc02018bc:	c014                	sw	a3,0(s0)
	if (cur + cur->units == b)
ffffffffc02018be:	430c                	lw	a1,0(a4)
ffffffffc02018c0:	e41c                	sd	a5,8(s0)
ffffffffc02018c2:	00459693          	slli	a3,a1,0x4
ffffffffc02018c6:	96ba                	add	a3,a3,a4
ffffffffc02018c8:	fcd416e3          	bne	s0,a3,ffffffffc0201894 <slob_free+0x4a>
		cur->units += b->units;
ffffffffc02018cc:	4014                	lw	a3,0(s0)
		cur->next = b->next;
ffffffffc02018ce:	843e                	mv	s0,a5
ffffffffc02018d0:	e700                	sd	s0,8(a4)
		cur->units += b->units;
ffffffffc02018d2:	00b687bb          	addw	a5,a3,a1
ffffffffc02018d6:	c31c                	sw	a5,0(a4)
	slobfree = cur;
ffffffffc02018d8:	e218                	sd	a4,0(a2)
ffffffffc02018da:	d161                	beqz	a0,ffffffffc020189a <slob_free+0x50>
}
ffffffffc02018dc:	6402                	ld	s0,0(sp)
ffffffffc02018de:	60a2                	ld	ra,8(sp)
ffffffffc02018e0:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc02018e2:	846ff06f          	j	ffffffffc0200928 <intr_enable>
		b->units = SLOB_UNITS(size);
ffffffffc02018e6:	25bd                	addiw	a1,a1,15
ffffffffc02018e8:	8191                	srli	a1,a1,0x4
ffffffffc02018ea:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02018ec:	100027f3          	csrr	a5,sstatus
ffffffffc02018f0:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02018f2:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02018f4:	d7b5                	beqz	a5,ffffffffc0201860 <slob_free+0x16>
        intr_disable();
ffffffffc02018f6:	838ff0ef          	jal	ffffffffc020092e <intr_disable>
        return 1;
ffffffffc02018fa:	4505                	li	a0,1
ffffffffc02018fc:	b795                	j	ffffffffc0201860 <slob_free+0x16>
ffffffffc02018fe:	8082                	ret

ffffffffc0201900 <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201900:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201902:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201904:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201908:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc020190a:	478000ef          	jal	ffffffffc0201d82 <alloc_pages>
	if (!page)
ffffffffc020190e:	c91d                	beqz	a0,ffffffffc0201944 <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc0201910:	000ae697          	auipc	a3,0xae
ffffffffc0201914:	b186b683          	ld	a3,-1256(a3) # ffffffffc02af428 <pages>
ffffffffc0201918:	00007797          	auipc	a5,0x7
ffffffffc020191c:	8607b783          	ld	a5,-1952(a5) # ffffffffc0208178 <nbase>
    return KADDR(page2pa(page));
ffffffffc0201920:	000ae717          	auipc	a4,0xae
ffffffffc0201924:	b0073703          	ld	a4,-1280(a4) # ffffffffc02af420 <npage>
    return page - pages + nbase;
ffffffffc0201928:	8d15                	sub	a0,a0,a3
ffffffffc020192a:	8519                	srai	a0,a0,0x6
ffffffffc020192c:	953e                	add	a0,a0,a5
    return KADDR(page2pa(page));
ffffffffc020192e:	00c51793          	slli	a5,a0,0xc
ffffffffc0201932:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201934:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0201936:	00e7fa63          	bgeu	a5,a4,ffffffffc020194a <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc020193a:	000ae797          	auipc	a5,0xae
ffffffffc020193e:	ade7b783          	ld	a5,-1314(a5) # ffffffffc02af418 <va_pa_offset>
ffffffffc0201942:	953e                	add	a0,a0,a5
}
ffffffffc0201944:	60a2                	ld	ra,8(sp)
ffffffffc0201946:	0141                	addi	sp,sp,16
ffffffffc0201948:	8082                	ret
ffffffffc020194a:	86aa                	mv	a3,a0
ffffffffc020194c:	00005617          	auipc	a2,0x5
ffffffffc0201950:	f0460613          	addi	a2,a2,-252 # ffffffffc0206850 <etext+0xbba>
ffffffffc0201954:	07100593          	li	a1,113
ffffffffc0201958:	00005517          	auipc	a0,0x5
ffffffffc020195c:	f2050513          	addi	a0,a0,-224 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0201960:	adbfe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201964 <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201964:	1101                	addi	sp,sp,-32
ffffffffc0201966:	ec06                	sd	ra,24(sp)
ffffffffc0201968:	e822                	sd	s0,16(sp)
ffffffffc020196a:	e426                	sd	s1,8(sp)
ffffffffc020196c:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc020196e:	01050713          	addi	a4,a0,16
ffffffffc0201972:	6785                	lui	a5,0x1
ffffffffc0201974:	0cf77363          	bgeu	a4,a5,ffffffffc0201a3a <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201978:	00f50493          	addi	s1,a0,15
ffffffffc020197c:	8091                	srli	s1,s1,0x4
ffffffffc020197e:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201980:	10002673          	csrr	a2,sstatus
ffffffffc0201984:	8a09                	andi	a2,a2,2
ffffffffc0201986:	e25d                	bnez	a2,ffffffffc0201a2c <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201988:	000a9917          	auipc	s2,0xa9
ffffffffc020198c:	5e890913          	addi	s2,s2,1512 # ffffffffc02aaf70 <slobfree>
ffffffffc0201990:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201994:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201996:	4398                	lw	a4,0(a5)
ffffffffc0201998:	08975e63          	bge	a4,s1,ffffffffc0201a34 <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc020199c:	00f68b63          	beq	a3,a5,ffffffffc02019b2 <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc02019a0:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc02019a2:	4018                	lw	a4,0(s0)
ffffffffc02019a4:	02975a63          	bge	a4,s1,ffffffffc02019d8 <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc02019a8:	00093683          	ld	a3,0(s2)
ffffffffc02019ac:	87a2                	mv	a5,s0
ffffffffc02019ae:	fef699e3          	bne	a3,a5,ffffffffc02019a0 <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc02019b2:	ee31                	bnez	a2,ffffffffc0201a0e <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc02019b4:	4501                	li	a0,0
ffffffffc02019b6:	f4bff0ef          	jal	ffffffffc0201900 <__slob_get_free_pages.constprop.0>
ffffffffc02019ba:	842a                	mv	s0,a0
			if (!cur)
ffffffffc02019bc:	cd05                	beqz	a0,ffffffffc02019f4 <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc02019be:	6585                	lui	a1,0x1
ffffffffc02019c0:	e8bff0ef          	jal	ffffffffc020184a <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02019c4:	10002673          	csrr	a2,sstatus
ffffffffc02019c8:	8a09                	andi	a2,a2,2
ffffffffc02019ca:	ee05                	bnez	a2,ffffffffc0201a02 <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc02019cc:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc02019d0:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc02019d2:	4018                	lw	a4,0(s0)
ffffffffc02019d4:	fc974ae3          	blt	a4,s1,ffffffffc02019a8 <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc02019d8:	04e48763          	beq	s1,a4,ffffffffc0201a26 <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc02019dc:	00449693          	slli	a3,s1,0x4
ffffffffc02019e0:	96a2                	add	a3,a3,s0
ffffffffc02019e2:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc02019e4:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc02019e6:	9f05                	subw	a4,a4,s1
ffffffffc02019e8:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc02019ea:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc02019ec:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc02019ee:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc02019f2:	e20d                	bnez	a2,ffffffffc0201a14 <slob_alloc.constprop.0+0xb0>
}
ffffffffc02019f4:	60e2                	ld	ra,24(sp)
ffffffffc02019f6:	8522                	mv	a0,s0
ffffffffc02019f8:	6442                	ld	s0,16(sp)
ffffffffc02019fa:	64a2                	ld	s1,8(sp)
ffffffffc02019fc:	6902                	ld	s2,0(sp)
ffffffffc02019fe:	6105                	addi	sp,sp,32
ffffffffc0201a00:	8082                	ret
        intr_disable();
ffffffffc0201a02:	f2dfe0ef          	jal	ffffffffc020092e <intr_disable>
			cur = slobfree;
ffffffffc0201a06:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201a0a:	4605                	li	a2,1
ffffffffc0201a0c:	b7d1                	j	ffffffffc02019d0 <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201a0e:	f1bfe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0201a12:	b74d                	j	ffffffffc02019b4 <slob_alloc.constprop.0+0x50>
ffffffffc0201a14:	f15fe0ef          	jal	ffffffffc0200928 <intr_enable>
}
ffffffffc0201a18:	60e2                	ld	ra,24(sp)
ffffffffc0201a1a:	8522                	mv	a0,s0
ffffffffc0201a1c:	6442                	ld	s0,16(sp)
ffffffffc0201a1e:	64a2                	ld	s1,8(sp)
ffffffffc0201a20:	6902                	ld	s2,0(sp)
ffffffffc0201a22:	6105                	addi	sp,sp,32
ffffffffc0201a24:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201a26:	6418                	ld	a4,8(s0)
ffffffffc0201a28:	e798                	sd	a4,8(a5)
ffffffffc0201a2a:	b7d1                	j	ffffffffc02019ee <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201a2c:	f03fe0ef          	jal	ffffffffc020092e <intr_disable>
        return 1;
ffffffffc0201a30:	4605                	li	a2,1
ffffffffc0201a32:	bf99                	j	ffffffffc0201988 <slob_alloc.constprop.0+0x24>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201a34:	843e                	mv	s0,a5
	prev = slobfree;
ffffffffc0201a36:	87b6                	mv	a5,a3
ffffffffc0201a38:	b745                	j	ffffffffc02019d8 <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201a3a:	00005697          	auipc	a3,0x5
ffffffffc0201a3e:	e4e68693          	addi	a3,a3,-434 # ffffffffc0206888 <etext+0xbf2>
ffffffffc0201a42:	00005617          	auipc	a2,0x5
ffffffffc0201a46:	a4e60613          	addi	a2,a2,-1458 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0201a4a:	06300593          	li	a1,99
ffffffffc0201a4e:	00005517          	auipc	a0,0x5
ffffffffc0201a52:	e5a50513          	addi	a0,a0,-422 # ffffffffc02068a8 <etext+0xc12>
ffffffffc0201a56:	9e5fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201a5a <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201a5a:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201a5c:	00005517          	auipc	a0,0x5
ffffffffc0201a60:	e6450513          	addi	a0,a0,-412 # ffffffffc02068c0 <etext+0xc2a>
{
ffffffffc0201a64:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201a66:	f42fe0ef          	jal	ffffffffc02001a8 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201a6a:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201a6c:	00005517          	auipc	a0,0x5
ffffffffc0201a70:	e6c50513          	addi	a0,a0,-404 # ffffffffc02068d8 <etext+0xc42>
}
ffffffffc0201a74:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201a76:	f32fe06f          	j	ffffffffc02001a8 <cprintf>

ffffffffc0201a7a <kallocated>:

size_t
kallocated(void)
{
	return slob_allocated();
}
ffffffffc0201a7a:	4501                	li	a0,0
ffffffffc0201a7c:	8082                	ret

ffffffffc0201a7e <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201a7e:	1101                	addi	sp,sp,-32
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201a80:	6785                	lui	a5,0x1
{
ffffffffc0201a82:	e822                	sd	s0,16(sp)
ffffffffc0201a84:	ec06                	sd	ra,24(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201a86:	17bd                	addi	a5,a5,-17 # fef <_binary_obj___user_softint_out_size-0x79a9>
{
ffffffffc0201a88:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201a8a:	04a7ff63          	bgeu	a5,a0,ffffffffc0201ae8 <kmalloc+0x6a>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201a8e:	4561                	li	a0,24
ffffffffc0201a90:	e04a                	sd	s2,0(sp)
ffffffffc0201a92:	ed3ff0ef          	jal	ffffffffc0201964 <slob_alloc.constprop.0>
ffffffffc0201a96:	892a                	mv	s2,a0
	if (!bb)
ffffffffc0201a98:	c155                	beqz	a0,ffffffffc0201b3c <kmalloc+0xbe>
ffffffffc0201a9a:	e426                	sd	s1,8(sp)
	bb->order = find_order(size);
ffffffffc0201a9c:	0004079b          	sext.w	a5,s0
ffffffffc0201aa0:	6485                	lui	s1,0x1
	for (; size > 4096; size >>= 1)
ffffffffc0201aa2:	08f4db63          	bge	s1,a5,ffffffffc0201b38 <kmalloc+0xba>
ffffffffc0201aa6:	8726                	mv	a4,s1
	int order = 0;
ffffffffc0201aa8:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201aaa:	4017d79b          	sraiw	a5,a5,0x1
		order++;
ffffffffc0201aae:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201ab0:	fef74de3          	blt	a4,a5,ffffffffc0201aaa <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201ab4:	00a92023          	sw	a0,0(s2)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201ab8:	e49ff0ef          	jal	ffffffffc0201900 <__slob_get_free_pages.constprop.0>
ffffffffc0201abc:	00a93423          	sd	a0,8(s2)
	if (bb->pages)
ffffffffc0201ac0:	c525                	beqz	a0,ffffffffc0201b28 <kmalloc+0xaa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ac2:	100027f3          	csrr	a5,sstatus
ffffffffc0201ac6:	8b89                	andi	a5,a5,2
ffffffffc0201ac8:	eb9d                	bnez	a5,ffffffffc0201afe <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201aca:	000ae797          	auipc	a5,0xae
ffffffffc0201ace:	92e78793          	addi	a5,a5,-1746 # ffffffffc02af3f8 <bigblocks>
ffffffffc0201ad2:	6398                	ld	a4,0(a5)
ffffffffc0201ad4:	64a2                	ld	s1,8(sp)
		bigblocks = bb;
ffffffffc0201ad6:	0127b023          	sd	s2,0(a5)
		bb->next = bigblocks;
ffffffffc0201ada:	00e93823          	sd	a4,16(s2)
    if (flag)
ffffffffc0201ade:	6902                	ld	s2,0(sp)
	return __kmalloc(size, 0);
}
ffffffffc0201ae0:	60e2                	ld	ra,24(sp)
ffffffffc0201ae2:	6442                	ld	s0,16(sp)
ffffffffc0201ae4:	6105                	addi	sp,sp,32
ffffffffc0201ae6:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201ae8:	0541                	addi	a0,a0,16
ffffffffc0201aea:	e7bff0ef          	jal	ffffffffc0201964 <slob_alloc.constprop.0>
ffffffffc0201aee:	87aa                	mv	a5,a0
		return m ? (void *)(m + 1) : 0;
ffffffffc0201af0:	0541                	addi	a0,a0,16
ffffffffc0201af2:	f7fd                	bnez	a5,ffffffffc0201ae0 <kmalloc+0x62>
		return 0;
ffffffffc0201af4:	4501                	li	a0,0
}
ffffffffc0201af6:	60e2                	ld	ra,24(sp)
ffffffffc0201af8:	6442                	ld	s0,16(sp)
ffffffffc0201afa:	6105                	addi	sp,sp,32
ffffffffc0201afc:	8082                	ret
        intr_disable();
ffffffffc0201afe:	e31fe0ef          	jal	ffffffffc020092e <intr_disable>
		bb->next = bigblocks;
ffffffffc0201b02:	000ae797          	auipc	a5,0xae
ffffffffc0201b06:	8f678793          	addi	a5,a5,-1802 # ffffffffc02af3f8 <bigblocks>
ffffffffc0201b0a:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201b0c:	0127b023          	sd	s2,0(a5)
		bb->next = bigblocks;
ffffffffc0201b10:	00e93823          	sd	a4,16(s2)
        intr_enable();
ffffffffc0201b14:	e15fe0ef          	jal	ffffffffc0200928 <intr_enable>
}
ffffffffc0201b18:	60e2                	ld	ra,24(sp)
ffffffffc0201b1a:	6442                	ld	s0,16(sp)
		return bb->pages;
ffffffffc0201b1c:	00893503          	ld	a0,8(s2)
ffffffffc0201b20:	64a2                	ld	s1,8(sp)
ffffffffc0201b22:	6902                	ld	s2,0(sp)
}
ffffffffc0201b24:	6105                	addi	sp,sp,32
ffffffffc0201b26:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201b28:	854a                	mv	a0,s2
ffffffffc0201b2a:	45e1                	li	a1,24
ffffffffc0201b2c:	d1fff0ef          	jal	ffffffffc020184a <slob_free>
		return 0;
ffffffffc0201b30:	4501                	li	a0,0
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201b32:	64a2                	ld	s1,8(sp)
ffffffffc0201b34:	6902                	ld	s2,0(sp)
ffffffffc0201b36:	b7c1                	j	ffffffffc0201af6 <kmalloc+0x78>
	int order = 0;
ffffffffc0201b38:	4501                	li	a0,0
ffffffffc0201b3a:	bfad                	j	ffffffffc0201ab4 <kmalloc+0x36>
ffffffffc0201b3c:	6902                	ld	s2,0(sp)
		return 0;
ffffffffc0201b3e:	4501                	li	a0,0
ffffffffc0201b40:	bf5d                	j	ffffffffc0201af6 <kmalloc+0x78>

ffffffffc0201b42 <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201b42:	c169                	beqz	a0,ffffffffc0201c04 <kfree+0xc2>
{
ffffffffc0201b44:	1101                	addi	sp,sp,-32
ffffffffc0201b46:	e822                	sd	s0,16(sp)
ffffffffc0201b48:	ec06                	sd	ra,24(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201b4a:	03451793          	slli	a5,a0,0x34
ffffffffc0201b4e:	842a                	mv	s0,a0
ffffffffc0201b50:	e7c9                	bnez	a5,ffffffffc0201bda <kfree+0x98>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201b52:	100027f3          	csrr	a5,sstatus
ffffffffc0201b56:	8b89                	andi	a5,a5,2
ffffffffc0201b58:	ebc1                	bnez	a5,ffffffffc0201be8 <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201b5a:	000ae797          	auipc	a5,0xae
ffffffffc0201b5e:	89e7b783          	ld	a5,-1890(a5) # ffffffffc02af3f8 <bigblocks>
    return 0;
ffffffffc0201b62:	4601                	li	a2,0
ffffffffc0201b64:	cbbd                	beqz	a5,ffffffffc0201bda <kfree+0x98>
ffffffffc0201b66:	e426                	sd	s1,8(sp)
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201b68:	000ae697          	auipc	a3,0xae
ffffffffc0201b6c:	89068693          	addi	a3,a3,-1904 # ffffffffc02af3f8 <bigblocks>
ffffffffc0201b70:	a021                	j	ffffffffc0201b78 <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201b72:	01048693          	addi	a3,s1,16 # 1010 <_binary_obj___user_softint_out_size-0x7988>
ffffffffc0201b76:	c3a5                	beqz	a5,ffffffffc0201bd6 <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc0201b78:	6798                	ld	a4,8(a5)
ffffffffc0201b7a:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201b7c:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201b7e:	fe871ae3          	bne	a4,s0,ffffffffc0201b72 <kfree+0x30>
				*last = bb->next;
ffffffffc0201b82:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0201b84:	ee2d                	bnez	a2,ffffffffc0201bfe <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc0201b86:	c0200737          	lui	a4,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc0201b8a:	409c                	lw	a5,0(s1)
ffffffffc0201b8c:	08e46963          	bltu	s0,a4,ffffffffc0201c1e <kfree+0xdc>
ffffffffc0201b90:	000ae697          	auipc	a3,0xae
ffffffffc0201b94:	8886b683          	ld	a3,-1912(a3) # ffffffffc02af418 <va_pa_offset>
    if (PPN(pa) >= npage)
ffffffffc0201b98:	000ae717          	auipc	a4,0xae
ffffffffc0201b9c:	88873703          	ld	a4,-1912(a4) # ffffffffc02af420 <npage>
    return pa2page(PADDR(kva));
ffffffffc0201ba0:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0201ba2:	8031                	srli	s0,s0,0xc
ffffffffc0201ba4:	06e47163          	bgeu	s0,a4,ffffffffc0201c06 <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc0201ba8:	00006717          	auipc	a4,0x6
ffffffffc0201bac:	5d073703          	ld	a4,1488(a4) # ffffffffc0208178 <nbase>
ffffffffc0201bb0:	000ae517          	auipc	a0,0xae
ffffffffc0201bb4:	87853503          	ld	a0,-1928(a0) # ffffffffc02af428 <pages>
	free_pages(kva2page((void *)kva), 1 << order);
ffffffffc0201bb8:	4585                	li	a1,1
ffffffffc0201bba:	8c19                	sub	s0,s0,a4
ffffffffc0201bbc:	041a                	slli	s0,s0,0x6
ffffffffc0201bbe:	9522                	add	a0,a0,s0
ffffffffc0201bc0:	00f595bb          	sllw	a1,a1,a5
ffffffffc0201bc4:	1fc000ef          	jal	ffffffffc0201dc0 <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201bc8:	6442                	ld	s0,16(sp)
ffffffffc0201bca:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201bcc:	8526                	mv	a0,s1
ffffffffc0201bce:	64a2                	ld	s1,8(sp)
ffffffffc0201bd0:	45e1                	li	a1,24
}
ffffffffc0201bd2:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201bd4:	b99d                	j	ffffffffc020184a <slob_free>
ffffffffc0201bd6:	64a2                	ld	s1,8(sp)
ffffffffc0201bd8:	e205                	bnez	a2,ffffffffc0201bf8 <kfree+0xb6>
ffffffffc0201bda:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201bde:	6442                	ld	s0,16(sp)
ffffffffc0201be0:	60e2                	ld	ra,24(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201be2:	4581                	li	a1,0
}
ffffffffc0201be4:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201be6:	b195                	j	ffffffffc020184a <slob_free>
        intr_disable();
ffffffffc0201be8:	d47fe0ef          	jal	ffffffffc020092e <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201bec:	000ae797          	auipc	a5,0xae
ffffffffc0201bf0:	80c7b783          	ld	a5,-2036(a5) # ffffffffc02af3f8 <bigblocks>
        return 1;
ffffffffc0201bf4:	4605                	li	a2,1
ffffffffc0201bf6:	fba5                	bnez	a5,ffffffffc0201b66 <kfree+0x24>
        intr_enable();
ffffffffc0201bf8:	d31fe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0201bfc:	bff9                	j	ffffffffc0201bda <kfree+0x98>
ffffffffc0201bfe:	d2bfe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0201c02:	b751                	j	ffffffffc0201b86 <kfree+0x44>
ffffffffc0201c04:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201c06:	00005617          	auipc	a2,0x5
ffffffffc0201c0a:	d1a60613          	addi	a2,a2,-742 # ffffffffc0206920 <etext+0xc8a>
ffffffffc0201c0e:	06900593          	li	a1,105
ffffffffc0201c12:	00005517          	auipc	a0,0x5
ffffffffc0201c16:	c6650513          	addi	a0,a0,-922 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0201c1a:	821fe0ef          	jal	ffffffffc020043a <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201c1e:	86a2                	mv	a3,s0
ffffffffc0201c20:	00005617          	auipc	a2,0x5
ffffffffc0201c24:	cd860613          	addi	a2,a2,-808 # ffffffffc02068f8 <etext+0xc62>
ffffffffc0201c28:	07700593          	li	a1,119
ffffffffc0201c2c:	00005517          	auipc	a0,0x5
ffffffffc0201c30:	c4c50513          	addi	a0,a0,-948 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0201c34:	807fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201c38 <print_sv39>:

    cprintf("check_boot_pgdir() succeeded!\n");
}

//lab5 function1 2412101: sys_pgdir requires a real Sv39 walker.
static void print_sv39(pte_t *table, int level, uintptr_t prefix) {
ffffffffc0201c38:	7159                	addi	sp,sp,-112
ffffffffc0201c3a:	ec66                	sd	s9,24(sp)
    for (size_t i = 0; i < NPTEENTRY; i++) {
        pte_t pte = table[i];
        if (!(pte & PTE_V)) continue;
        uintptr_t va = prefix | ((uintptr_t)i << (PGSHIFT + level * 9));
ffffffffc0201c3c:	00359c9b          	slliw	s9,a1,0x3
ffffffffc0201c40:	00bc8cbb          	addw	s9,s9,a1
static void print_sv39(pte_t *table, int level, uintptr_t prefix) {
ffffffffc0201c44:	fc56                	sd	s5,56(sp)
ffffffffc0201c46:	f45e                	sd	s7,40(sp)
        uintptr_t va = prefix | ((uintptr_t)i << (PGSHIFT + level * 9));
ffffffffc0201c48:	2cb1                	addiw	s9,s9,12
        if (level == 2 && (i & 256)) va |= ~(((uintptr_t)1 << 39) - 1);
        if (pte & (PTE_R | PTE_W | PTE_X)) {
            cprintf("  L%d VA 0x%016lx -> PA 0x%016lx size 0x%lx %c%c%c%c\n",
ffffffffc0201c4a:	4a85                	li	s5,1
        if (level == 2 && (i & 256)) va |= ~(((uintptr_t)1 << 39) - 1);
ffffffffc0201c4c:	5bfd                	li	s7,-1
static void print_sv39(pte_t *table, int level, uintptr_t prefix) {
ffffffffc0201c4e:	f0a2                	sd	s0,96(sp)
ffffffffc0201c50:	eca6                	sd	s1,88(sp)
ffffffffc0201c52:	e8ca                	sd	s2,80(sp)
ffffffffc0201c54:	e4ce                	sd	s3,72(sp)
ffffffffc0201c56:	e0d2                	sd	s4,64(sp)
ffffffffc0201c58:	f85a                	sd	s6,48(sp)
ffffffffc0201c5a:	f062                	sd	s8,32(sp)
ffffffffc0201c5c:	f486                	sd	ra,104(sp)
ffffffffc0201c5e:	8c2e                	mv	s8,a1
ffffffffc0201c60:	84aa                	mv	s1,a0
ffffffffc0201c62:	8932                	mv	s2,a2
            cprintf("  L%d VA 0x%016lx -> PA 0x%016lx size 0x%lx %c%c%c%c\n",
ffffffffc0201c64:	019a9ab3          	sll	s5,s5,s9
        if (level == 2 && (i & 256)) va |= ~(((uintptr_t)1 << 39) - 1);
ffffffffc0201c68:	1b9e                	slli	s7,s7,0x27
    for (size_t i = 0; i < NPTEENTRY; i++) {
ffffffffc0201c6a:	4401                	li	s0,0
        if (level == 2 && (i & 256)) va |= ~(((uintptr_t)1 << 39) - 1);
ffffffffc0201c6c:	4989                	li	s3,2
                    level, va, PTE_ADDR(pte), (uintptr_t)1 << (PGSHIFT + level * 9),
                    pte & PTE_U ? 'u' : 's', pte & PTE_R ? 'r' : '-',
                    pte & PTE_W ? 'w' : '-', pte & PTE_X ? 'x' : '-');
        } else if (level > 0) {
            print_sv39(KADDR(PTE_ADDR(pte)), level - 1, va);
ffffffffc0201c6e:	7a7d                	lui	s4,0xfffff
ffffffffc0201c70:	000adb17          	auipc	s6,0xad
ffffffffc0201c74:	7b0b0b13          	addi	s6,s6,1968 # ffffffffc02af420 <npage>
ffffffffc0201c78:	a811                	j	ffffffffc0201c8c <print_sv39+0x54>
        if (pte & (PTE_R | PTE_W | PTE_X)) {
ffffffffc0201c7a:	e3c1                	bnez	a5,ffffffffc0201cfa <print_sv39+0xc2>
        } else if (level > 0) {
ffffffffc0201c7c:	020c1a63          	bnez	s8,ffffffffc0201cb0 <print_sv39+0x78>
    for (size_t i = 0; i < NPTEENTRY; i++) {
ffffffffc0201c80:	0405                	addi	s0,s0,1
ffffffffc0201c82:	20000793          	li	a5,512
ffffffffc0201c86:	04a1                	addi	s1,s1,8
ffffffffc0201c88:	04f40c63          	beq	s0,a5,ffffffffc0201ce0 <print_sv39+0xa8>
        pte_t pte = table[i];
ffffffffc0201c8c:	6098                	ld	a4,0(s1)
        if (!(pte & PTE_V)) continue;
ffffffffc0201c8e:	00177793          	andi	a5,a4,1
ffffffffc0201c92:	d7fd                	beqz	a5,ffffffffc0201c80 <print_sv39+0x48>
        uintptr_t va = prefix | ((uintptr_t)i << (PGSHIFT + level * 9));
ffffffffc0201c94:	01941633          	sll	a2,s0,s9
ffffffffc0201c98:	01266633          	or	a2,a2,s2
        if (pte & (PTE_R | PTE_W | PTE_X)) {
ffffffffc0201c9c:	00e77793          	andi	a5,a4,14
        if (level == 2 && (i & 256)) va |= ~(((uintptr_t)1 << 39) - 1);
ffffffffc0201ca0:	fd3c1de3          	bne	s8,s3,ffffffffc0201c7a <print_sv39+0x42>
ffffffffc0201ca4:	10047693          	andi	a3,s0,256
ffffffffc0201ca8:	c299                	beqz	a3,ffffffffc0201cae <print_sv39+0x76>
ffffffffc0201caa:	01766633          	or	a2,a2,s7
        if (pte & (PTE_R | PTE_W | PTE_X)) {
ffffffffc0201cae:	e7b1                	bnez	a5,ffffffffc0201cfa <print_sv39+0xc2>
            print_sv39(KADDR(PTE_ADDR(pte)), level - 1, va);
ffffffffc0201cb0:	070a                	slli	a4,a4,0x2
ffffffffc0201cb2:	000b3683          	ld	a3,0(s6)
ffffffffc0201cb6:	01477733          	and	a4,a4,s4
ffffffffc0201cba:	00c75793          	srli	a5,a4,0xc
ffffffffc0201cbe:	08d7f763          	bgeu	a5,a3,ffffffffc0201d4c <print_sv39+0x114>
ffffffffc0201cc2:	000ad517          	auipc	a0,0xad
ffffffffc0201cc6:	75653503          	ld	a0,1878(a0) # ffffffffc02af418 <va_pa_offset>
ffffffffc0201cca:	fffc059b          	addiw	a1,s8,-1
    for (size_t i = 0; i < NPTEENTRY; i++) {
ffffffffc0201cce:	0405                	addi	s0,s0,1
            print_sv39(KADDR(PTE_ADDR(pte)), level - 1, va);
ffffffffc0201cd0:	953a                	add	a0,a0,a4
ffffffffc0201cd2:	f67ff0ef          	jal	ffffffffc0201c38 <print_sv39>
    for (size_t i = 0; i < NPTEENTRY; i++) {
ffffffffc0201cd6:	20000793          	li	a5,512
ffffffffc0201cda:	04a1                	addi	s1,s1,8
ffffffffc0201cdc:	faf418e3          	bne	s0,a5,ffffffffc0201c8c <print_sv39+0x54>
        }
    }
}
ffffffffc0201ce0:	70a6                	ld	ra,104(sp)
ffffffffc0201ce2:	7406                	ld	s0,96(sp)
ffffffffc0201ce4:	64e6                	ld	s1,88(sp)
ffffffffc0201ce6:	6946                	ld	s2,80(sp)
ffffffffc0201ce8:	69a6                	ld	s3,72(sp)
ffffffffc0201cea:	6a06                	ld	s4,64(sp)
ffffffffc0201cec:	7ae2                	ld	s5,56(sp)
ffffffffc0201cee:	7b42                	ld	s6,48(sp)
ffffffffc0201cf0:	7ba2                	ld	s7,40(sp)
ffffffffc0201cf2:	7c02                	ld	s8,32(sp)
ffffffffc0201cf4:	6ce2                	ld	s9,24(sp)
ffffffffc0201cf6:	6165                	addi	sp,sp,112
ffffffffc0201cf8:	8082                	ret
                    level, va, PTE_ADDR(pte), (uintptr_t)1 << (PGSHIFT + level * 9),
ffffffffc0201cfa:	00271693          	slli	a3,a4,0x2
                    pte & PTE_U ? 'u' : 's', pte & PTE_R ? 'r' : '-',
ffffffffc0201cfe:	01077593          	andi	a1,a4,16
            cprintf("  L%d VA 0x%016lx -> PA 0x%016lx size 0x%lx %c%c%c%c\n",
ffffffffc0201d02:	0146f6b3          	and	a3,a3,s4
ffffffffc0201d06:	07300793          	li	a5,115
ffffffffc0201d0a:	c199                	beqz	a1,ffffffffc0201d10 <print_sv39+0xd8>
ffffffffc0201d0c:	07500793          	li	a5,117
                    pte & PTE_U ? 'u' : 's', pte & PTE_R ? 'r' : '-',
ffffffffc0201d10:	00277593          	andi	a1,a4,2
            cprintf("  L%d VA 0x%016lx -> PA 0x%016lx size 0x%lx %c%c%c%c\n",
ffffffffc0201d14:	02d00813          	li	a6,45
ffffffffc0201d18:	c199                	beqz	a1,ffffffffc0201d1e <print_sv39+0xe6>
ffffffffc0201d1a:	07200813          	li	a6,114
                    pte & PTE_W ? 'w' : '-', pte & PTE_X ? 'x' : '-');
ffffffffc0201d1e:	00477593          	andi	a1,a4,4
            cprintf("  L%d VA 0x%016lx -> PA 0x%016lx size 0x%lx %c%c%c%c\n",
ffffffffc0201d22:	02d00893          	li	a7,45
ffffffffc0201d26:	c199                	beqz	a1,ffffffffc0201d2c <print_sv39+0xf4>
ffffffffc0201d28:	07700893          	li	a7,119
                    pte & PTE_W ? 'w' : '-', pte & PTE_X ? 'x' : '-');
ffffffffc0201d2c:	8b21                	andi	a4,a4,8
            cprintf("  L%d VA 0x%016lx -> PA 0x%016lx size 0x%lx %c%c%c%c\n",
ffffffffc0201d2e:	02d00593          	li	a1,45
ffffffffc0201d32:	c319                	beqz	a4,ffffffffc0201d38 <print_sv39+0x100>
ffffffffc0201d34:	07800593          	li	a1,120
ffffffffc0201d38:	e02e                	sd	a1,0(sp)
ffffffffc0201d3a:	8756                	mv	a4,s5
ffffffffc0201d3c:	85e2                	mv	a1,s8
ffffffffc0201d3e:	00005517          	auipc	a0,0x5
ffffffffc0201d42:	c0250513          	addi	a0,a0,-1022 # ffffffffc0206940 <etext+0xcaa>
ffffffffc0201d46:	c62fe0ef          	jal	ffffffffc02001a8 <cprintf>
ffffffffc0201d4a:	bf1d                	j	ffffffffc0201c80 <print_sv39+0x48>
            print_sv39(KADDR(PTE_ADDR(pte)), level - 1, va);
ffffffffc0201d4c:	86ba                	mv	a3,a4
ffffffffc0201d4e:	00005617          	auipc	a2,0x5
ffffffffc0201d52:	b0260613          	addi	a2,a2,-1278 # ffffffffc0206850 <etext+0xbba>
ffffffffc0201d56:	21e00593          	li	a1,542
ffffffffc0201d5a:	00005517          	auipc	a0,0x5
ffffffffc0201d5e:	c1e50513          	addi	a0,a0,-994 # ffffffffc0206978 <etext+0xce2>
ffffffffc0201d62:	ed8fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201d66 <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201d66:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201d68:	00005617          	auipc	a2,0x5
ffffffffc0201d6c:	bb860613          	addi	a2,a2,-1096 # ffffffffc0206920 <etext+0xc8a>
ffffffffc0201d70:	06900593          	li	a1,105
ffffffffc0201d74:	00005517          	auipc	a0,0x5
ffffffffc0201d78:	b0450513          	addi	a0,a0,-1276 # ffffffffc0206878 <etext+0xbe2>
pa2page(uintptr_t pa)
ffffffffc0201d7c:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201d7e:	ebcfe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201d82 <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d82:	100027f3          	csrr	a5,sstatus
ffffffffc0201d86:	8b89                	andi	a5,a5,2
ffffffffc0201d88:	e799                	bnez	a5,ffffffffc0201d96 <alloc_pages+0x14>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201d8a:	000ad797          	auipc	a5,0xad
ffffffffc0201d8e:	6767b783          	ld	a5,1654(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201d92:	6f9c                	ld	a5,24(a5)
ffffffffc0201d94:	8782                	jr	a5
{
ffffffffc0201d96:	1141                	addi	sp,sp,-16
ffffffffc0201d98:	e406                	sd	ra,8(sp)
ffffffffc0201d9a:	e022                	sd	s0,0(sp)
ffffffffc0201d9c:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201d9e:	b91fe0ef          	jal	ffffffffc020092e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201da2:	000ad797          	auipc	a5,0xad
ffffffffc0201da6:	65e7b783          	ld	a5,1630(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201daa:	8522                	mv	a0,s0
ffffffffc0201dac:	6f9c                	ld	a5,24(a5)
ffffffffc0201dae:	9782                	jalr	a5
ffffffffc0201db0:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201db2:	b77fe0ef          	jal	ffffffffc0200928 <intr_enable>
}
ffffffffc0201db6:	60a2                	ld	ra,8(sp)
ffffffffc0201db8:	8522                	mv	a0,s0
ffffffffc0201dba:	6402                	ld	s0,0(sp)
ffffffffc0201dbc:	0141                	addi	sp,sp,16
ffffffffc0201dbe:	8082                	ret

ffffffffc0201dc0 <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201dc0:	100027f3          	csrr	a5,sstatus
ffffffffc0201dc4:	8b89                	andi	a5,a5,2
ffffffffc0201dc6:	e799                	bnez	a5,ffffffffc0201dd4 <free_pages+0x14>
        pmm_manager->free_pages(base, n);
ffffffffc0201dc8:	000ad797          	auipc	a5,0xad
ffffffffc0201dcc:	6387b783          	ld	a5,1592(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201dd0:	739c                	ld	a5,32(a5)
ffffffffc0201dd2:	8782                	jr	a5
{
ffffffffc0201dd4:	1101                	addi	sp,sp,-32
ffffffffc0201dd6:	ec06                	sd	ra,24(sp)
ffffffffc0201dd8:	e822                	sd	s0,16(sp)
ffffffffc0201dda:	e426                	sd	s1,8(sp)
ffffffffc0201ddc:	842a                	mv	s0,a0
ffffffffc0201dde:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201de0:	b4ffe0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201de4:	000ad797          	auipc	a5,0xad
ffffffffc0201de8:	61c7b783          	ld	a5,1564(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201dec:	85a6                	mv	a1,s1
ffffffffc0201dee:	8522                	mv	a0,s0
ffffffffc0201df0:	739c                	ld	a5,32(a5)
ffffffffc0201df2:	9782                	jalr	a5
}
ffffffffc0201df4:	6442                	ld	s0,16(sp)
ffffffffc0201df6:	60e2                	ld	ra,24(sp)
ffffffffc0201df8:	64a2                	ld	s1,8(sp)
ffffffffc0201dfa:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201dfc:	b2dfe06f          	j	ffffffffc0200928 <intr_enable>

ffffffffc0201e00 <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e00:	100027f3          	csrr	a5,sstatus
ffffffffc0201e04:	8b89                	andi	a5,a5,2
ffffffffc0201e06:	e799                	bnez	a5,ffffffffc0201e14 <nr_free_pages+0x14>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201e08:	000ad797          	auipc	a5,0xad
ffffffffc0201e0c:	5f87b783          	ld	a5,1528(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201e10:	779c                	ld	a5,40(a5)
ffffffffc0201e12:	8782                	jr	a5
{
ffffffffc0201e14:	1141                	addi	sp,sp,-16
ffffffffc0201e16:	e406                	sd	ra,8(sp)
ffffffffc0201e18:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201e1a:	b15fe0ef          	jal	ffffffffc020092e <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201e1e:	000ad797          	auipc	a5,0xad
ffffffffc0201e22:	5e27b783          	ld	a5,1506(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201e26:	779c                	ld	a5,40(a5)
ffffffffc0201e28:	9782                	jalr	a5
ffffffffc0201e2a:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201e2c:	afdfe0ef          	jal	ffffffffc0200928 <intr_enable>
}
ffffffffc0201e30:	60a2                	ld	ra,8(sp)
ffffffffc0201e32:	8522                	mv	a0,s0
ffffffffc0201e34:	6402                	ld	s0,0(sp)
ffffffffc0201e36:	0141                	addi	sp,sp,16
ffffffffc0201e38:	8082                	ret

ffffffffc0201e3a <get_pte>:
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201e3a:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201e3e:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201e42:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201e44:	078e                	slli	a5,a5,0x3
{
ffffffffc0201e46:	ec4e                	sd	s3,24(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201e48:	00f509b3          	add	s3,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201e4c:	0009b683          	ld	a3,0(s3)
{
ffffffffc0201e50:	f822                	sd	s0,48(sp)
ffffffffc0201e52:	f04a                	sd	s2,32(sp)
ffffffffc0201e54:	fc06                	sd	ra,56(sp)
ffffffffc0201e56:	f426                	sd	s1,40(sp)
ffffffffc0201e58:	e852                	sd	s4,16(sp)
ffffffffc0201e5a:	e456                	sd	s5,8(sp)
ffffffffc0201e5c:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201e5e:	0016f793          	andi	a5,a3,1
{
ffffffffc0201e62:	892e                	mv	s2,a1
ffffffffc0201e64:	8432                	mv	s0,a2
    if (!(*pdep1 & PTE_V))
ffffffffc0201e66:	e3d1                	bnez	a5,ffffffffc0201eea <get_pte+0xb0>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201e68:	18060763          	beqz	a2,ffffffffc0201ff6 <get_pte+0x1bc>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e6c:	100027f3          	csrr	a5,sstatus
ffffffffc0201e70:	8b89                	andi	a5,a5,2
ffffffffc0201e72:	18079463          	bnez	a5,ffffffffc0201ffa <get_pte+0x1c0>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201e76:	000ad797          	auipc	a5,0xad
ffffffffc0201e7a:	58a7b783          	ld	a5,1418(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201e7e:	4505                	li	a0,1
ffffffffc0201e80:	6f9c                	ld	a5,24(a5)
ffffffffc0201e82:	9782                	jalr	a5
ffffffffc0201e84:	8aaa                	mv	s5,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201e86:	160a8863          	beqz	s5,ffffffffc0201ff6 <get_pte+0x1bc>
    return page - pages + nbase;
ffffffffc0201e8a:	000adb17          	auipc	s6,0xad
ffffffffc0201e8e:	59eb0b13          	addi	s6,s6,1438 # ffffffffc02af428 <pages>
ffffffffc0201e92:	000b3683          	ld	a3,0(s6)
ffffffffc0201e96:	000804b7          	lui	s1,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201e9a:	000ada17          	auipc	s4,0xad
ffffffffc0201e9e:	586a0a13          	addi	s4,s4,1414 # ffffffffc02af420 <npage>
ffffffffc0201ea2:	40da86b3          	sub	a3,s5,a3
ffffffffc0201ea6:	8699                	srai	a3,a3,0x6
ffffffffc0201ea8:	96a6                	add	a3,a3,s1
ffffffffc0201eaa:	000a3703          	ld	a4,0(s4)
ffffffffc0201eae:	00c69793          	slli	a5,a3,0xc
    page->ref = val;
ffffffffc0201eb2:	4605                	li	a2,1
ffffffffc0201eb4:	83b1                	srli	a5,a5,0xc
ffffffffc0201eb6:	00caa023          	sw	a2,0(s5)
    return page2ppn(page) << PGSHIFT;
ffffffffc0201eba:	06b2                	slli	a3,a3,0xc
ffffffffc0201ebc:	1ae7ff63          	bgeu	a5,a4,ffffffffc020207a <get_pte+0x240>
ffffffffc0201ec0:	000ad517          	auipc	a0,0xad
ffffffffc0201ec4:	55853503          	ld	a0,1368(a0) # ffffffffc02af418 <va_pa_offset>
ffffffffc0201ec8:	6605                	lui	a2,0x1
ffffffffc0201eca:	4581                	li	a1,0
ffffffffc0201ecc:	9536                	add	a0,a0,a3
ffffffffc0201ece:	59f030ef          	jal	ffffffffc0205c6c <memset>
    return page - pages + nbase;
ffffffffc0201ed2:	000b3683          	ld	a3,0(s6)
ffffffffc0201ed6:	40da86b3          	sub	a3,s5,a3
ffffffffc0201eda:	8699                	srai	a3,a3,0x6
ffffffffc0201edc:	96a6                	add	a3,a3,s1
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201ede:	06aa                	slli	a3,a3,0xa
ffffffffc0201ee0:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201ee4:	00d9b023          	sd	a3,0(s3)
        new_middle = page;
ffffffffc0201ee8:	a031                	j	ffffffffc0201ef4 <get_pte+0xba>
    struct Page *new_middle = NULL;
ffffffffc0201eea:	4a81                	li	s5,0
ffffffffc0201eec:	000ada17          	auipc	s4,0xad
ffffffffc0201ef0:	534a0a13          	addi	s4,s4,1332 # ffffffffc02af420 <npage>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201ef4:	77fd                	lui	a5,0xfffff
ffffffffc0201ef6:	068a                	slli	a3,a3,0x2
ffffffffc0201ef8:	000a3703          	ld	a4,0(s4)
ffffffffc0201efc:	8efd                	and	a3,a3,a5
ffffffffc0201efe:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201f02:	14e7f463          	bgeu	a5,a4,ffffffffc020204a <get_pte+0x210>
ffffffffc0201f06:	000adb17          	auipc	s6,0xad
ffffffffc0201f0a:	512b0b13          	addi	s6,s6,1298 # ffffffffc02af418 <va_pa_offset>
ffffffffc0201f0e:	000b3603          	ld	a2,0(s6)
ffffffffc0201f12:	01595793          	srli	a5,s2,0x15
ffffffffc0201f16:	1ff7f793          	andi	a5,a5,511
ffffffffc0201f1a:	96b2                	add	a3,a3,a2
ffffffffc0201f1c:	078e                	slli	a5,a5,0x3
ffffffffc0201f1e:	00f684b3          	add	s1,a3,a5
    if (!(*pdep0 & PTE_V))
ffffffffc0201f22:	6094                	ld	a3,0(s1)
ffffffffc0201f24:	0016f793          	andi	a5,a3,1
ffffffffc0201f28:	eba5                	bnez	a5,ffffffffc0201f98 <get_pte+0x15e>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f2a:	c055                	beqz	s0,ffffffffc0201fce <get_pte+0x194>
ffffffffc0201f2c:	100027f3          	csrr	a5,sstatus
ffffffffc0201f30:	8b89                	andi	a5,a5,2
ffffffffc0201f32:	e3ed                	bnez	a5,ffffffffc0202014 <get_pte+0x1da>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201f34:	000ad797          	auipc	a5,0xad
ffffffffc0201f38:	4cc7b783          	ld	a5,1228(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201f3c:	4505                	li	a0,1
ffffffffc0201f3e:	6f9c                	ld	a5,24(a5)
ffffffffc0201f40:	9782                	jalr	a5
ffffffffc0201f42:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f44:	c449                	beqz	s0,ffffffffc0201fce <get_pte+0x194>
    return page - pages + nbase;
ffffffffc0201f46:	000ada97          	auipc	s5,0xad
ffffffffc0201f4a:	4e2a8a93          	addi	s5,s5,1250 # ffffffffc02af428 <pages>
ffffffffc0201f4e:	000ab683          	ld	a3,0(s5)
ffffffffc0201f52:	000809b7          	lui	s3,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201f56:	000a3703          	ld	a4,0(s4)
ffffffffc0201f5a:	40d406b3          	sub	a3,s0,a3
ffffffffc0201f5e:	8699                	srai	a3,a3,0x6
ffffffffc0201f60:	96ce                	add	a3,a3,s3
ffffffffc0201f62:	00c69793          	slli	a5,a3,0xc
    page->ref = val;
ffffffffc0201f66:	4605                	li	a2,1
ffffffffc0201f68:	83b1                	srli	a5,a5,0xc
ffffffffc0201f6a:	c010                	sw	a2,0(s0)
    return page2ppn(page) << PGSHIFT;
ffffffffc0201f6c:	06b2                	slli	a3,a3,0xc
ffffffffc0201f6e:	12e7f263          	bgeu	a5,a4,ffffffffc0202092 <get_pte+0x258>
ffffffffc0201f72:	000b3503          	ld	a0,0(s6)
ffffffffc0201f76:	6605                	lui	a2,0x1
ffffffffc0201f78:	4581                	li	a1,0
ffffffffc0201f7a:	9536                	add	a0,a0,a3
ffffffffc0201f7c:	4f1030ef          	jal	ffffffffc0205c6c <memset>
    return page - pages + nbase;
ffffffffc0201f80:	000ab783          	ld	a5,0(s5)
ffffffffc0201f84:	40f406b3          	sub	a3,s0,a5
ffffffffc0201f88:	8699                	srai	a3,a3,0x6
ffffffffc0201f8a:	96ce                	add	a3,a3,s3
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201f8c:	06aa                	slli	a3,a3,0xa
ffffffffc0201f8e:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201f92:	e094                	sd	a3,0(s1)
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0201f94:	000a3703          	ld	a4,0(s4)
ffffffffc0201f98:	77fd                	lui	a5,0xfffff
ffffffffc0201f9a:	068a                	slli	a3,a3,0x2
ffffffffc0201f9c:	8efd                	and	a3,a3,a5
ffffffffc0201f9e:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201fa2:	0ce7f063          	bgeu	a5,a4,ffffffffc0202062 <get_pte+0x228>
ffffffffc0201fa6:	000b3783          	ld	a5,0(s6)
ffffffffc0201faa:	00c95913          	srli	s2,s2,0xc
ffffffffc0201fae:	1ff97913          	andi	s2,s2,511
ffffffffc0201fb2:	090e                	slli	s2,s2,0x3
ffffffffc0201fb4:	96be                	add	a3,a3,a5
ffffffffc0201fb6:	01268533          	add	a0,a3,s2
}
ffffffffc0201fba:	70e2                	ld	ra,56(sp)
ffffffffc0201fbc:	7442                	ld	s0,48(sp)
ffffffffc0201fbe:	74a2                	ld	s1,40(sp)
ffffffffc0201fc0:	7902                	ld	s2,32(sp)
ffffffffc0201fc2:	69e2                	ld	s3,24(sp)
ffffffffc0201fc4:	6a42                	ld	s4,16(sp)
ffffffffc0201fc6:	6aa2                	ld	s5,8(sp)
ffffffffc0201fc8:	6b02                	ld	s6,0(sp)
ffffffffc0201fca:	6121                	addi	sp,sp,64
ffffffffc0201fcc:	8082                	ret
            if (new_middle != NULL) {
ffffffffc0201fce:	020a8463          	beqz	s5,ffffffffc0201ff6 <get_pte+0x1bc>
                *pdep1 = 0;
ffffffffc0201fd2:	0009b023          	sd	zero,0(s3) # 80000 <_binary_obj___user_matrix_out_size+0x75148>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0201fd6:	12090073          	sfence.vma	s2
    page->ref = val;
ffffffffc0201fda:	000aa023          	sw	zero,0(s5)
ffffffffc0201fde:	100027f3          	csrr	a5,sstatus
ffffffffc0201fe2:	8b89                	andi	a5,a5,2
ffffffffc0201fe4:	e7a9                	bnez	a5,ffffffffc020202e <get_pte+0x1f4>
        pmm_manager->free_pages(base, n);
ffffffffc0201fe6:	000ad797          	auipc	a5,0xad
ffffffffc0201fea:	41a7b783          	ld	a5,1050(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0201fee:	8556                	mv	a0,s5
ffffffffc0201ff0:	4585                	li	a1,1
ffffffffc0201ff2:	739c                	ld	a5,32(a5)
ffffffffc0201ff4:	9782                	jalr	a5
            return NULL;
ffffffffc0201ff6:	4501                	li	a0,0
ffffffffc0201ff8:	b7c9                	j	ffffffffc0201fba <get_pte+0x180>
        intr_disable();
ffffffffc0201ffa:	935fe0ef          	jal	ffffffffc020092e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201ffe:	000ad797          	auipc	a5,0xad
ffffffffc0202002:	4027b783          	ld	a5,1026(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0202006:	4505                	li	a0,1
ffffffffc0202008:	6f9c                	ld	a5,24(a5)
ffffffffc020200a:	9782                	jalr	a5
ffffffffc020200c:	8aaa                	mv	s5,a0
        intr_enable();
ffffffffc020200e:	91bfe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202012:	bd95                	j	ffffffffc0201e86 <get_pte+0x4c>
        intr_disable();
ffffffffc0202014:	91bfe0ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0202018:	000ad797          	auipc	a5,0xad
ffffffffc020201c:	3e87b783          	ld	a5,1000(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0202020:	4505                	li	a0,1
ffffffffc0202022:	6f9c                	ld	a5,24(a5)
ffffffffc0202024:	9782                	jalr	a5
ffffffffc0202026:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202028:	901fe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc020202c:	bf21                	j	ffffffffc0201f44 <get_pte+0x10a>
        intr_disable();
ffffffffc020202e:	901fe0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202032:	000ad797          	auipc	a5,0xad
ffffffffc0202036:	3ce7b783          	ld	a5,974(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc020203a:	8556                	mv	a0,s5
ffffffffc020203c:	4585                	li	a1,1
ffffffffc020203e:	739c                	ld	a5,32(a5)
ffffffffc0202040:	9782                	jalr	a5
        intr_enable();
ffffffffc0202042:	8e7fe0ef          	jal	ffffffffc0200928 <intr_enable>
            return NULL;
ffffffffc0202046:	4501                	li	a0,0
ffffffffc0202048:	bf8d                	j	ffffffffc0201fba <get_pte+0x180>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc020204a:	00005617          	auipc	a2,0x5
ffffffffc020204e:	80660613          	addi	a2,a2,-2042 # ffffffffc0206850 <etext+0xbba>
ffffffffc0202052:	0e000593          	li	a1,224
ffffffffc0202056:	00005517          	auipc	a0,0x5
ffffffffc020205a:	92250513          	addi	a0,a0,-1758 # ffffffffc0206978 <etext+0xce2>
ffffffffc020205e:	bdcfe0ef          	jal	ffffffffc020043a <__panic>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202062:	00004617          	auipc	a2,0x4
ffffffffc0202066:	7ee60613          	addi	a2,a2,2030 # ffffffffc0206850 <etext+0xbba>
ffffffffc020206a:	0f300593          	li	a1,243
ffffffffc020206e:	00005517          	auipc	a0,0x5
ffffffffc0202072:	90a50513          	addi	a0,a0,-1782 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202076:	bc4fe0ef          	jal	ffffffffc020043a <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc020207a:	00004617          	auipc	a2,0x4
ffffffffc020207e:	7d660613          	addi	a2,a2,2006 # ffffffffc0206850 <etext+0xbba>
ffffffffc0202082:	0db00593          	li	a1,219
ffffffffc0202086:	00005517          	auipc	a0,0x5
ffffffffc020208a:	8f250513          	addi	a0,a0,-1806 # ffffffffc0206978 <etext+0xce2>
ffffffffc020208e:	bacfe0ef          	jal	ffffffffc020043a <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202092:	00004617          	auipc	a2,0x4
ffffffffc0202096:	7be60613          	addi	a2,a2,1982 # ffffffffc0206850 <etext+0xbba>
ffffffffc020209a:	0f000593          	li	a1,240
ffffffffc020209e:	00005517          	auipc	a0,0x5
ffffffffc02020a2:	8da50513          	addi	a0,a0,-1830 # ffffffffc0206978 <etext+0xce2>
ffffffffc02020a6:	b94fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02020aa <get_page>:
{
ffffffffc02020aa:	1141                	addi	sp,sp,-16
ffffffffc02020ac:	e022                	sd	s0,0(sp)
ffffffffc02020ae:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02020b0:	4601                	li	a2,0
{
ffffffffc02020b2:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02020b4:	d87ff0ef          	jal	ffffffffc0201e3a <get_pte>
    if (ptep_store != NULL)
ffffffffc02020b8:	c011                	beqz	s0,ffffffffc02020bc <get_page+0x12>
        *ptep_store = ptep;
ffffffffc02020ba:	e008                	sd	a0,0(s0)
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02020bc:	c511                	beqz	a0,ffffffffc02020c8 <get_page+0x1e>
ffffffffc02020be:	611c                	ld	a5,0(a0)
    return NULL;
ffffffffc02020c0:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02020c2:	0017f713          	andi	a4,a5,1
ffffffffc02020c6:	e709                	bnez	a4,ffffffffc02020d0 <get_page+0x26>
}
ffffffffc02020c8:	60a2                	ld	ra,8(sp)
ffffffffc02020ca:	6402                	ld	s0,0(sp)
ffffffffc02020cc:	0141                	addi	sp,sp,16
ffffffffc02020ce:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc02020d0:	000ad717          	auipc	a4,0xad
ffffffffc02020d4:	35073703          	ld	a4,848(a4) # ffffffffc02af420 <npage>
    return pa2page(PTE_ADDR(pte));
ffffffffc02020d8:	078a                	slli	a5,a5,0x2
ffffffffc02020da:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02020dc:	00e7ff63          	bgeu	a5,a4,ffffffffc02020fa <get_page+0x50>
    return &pages[PPN(pa) - nbase];
ffffffffc02020e0:	000ad517          	auipc	a0,0xad
ffffffffc02020e4:	34853503          	ld	a0,840(a0) # ffffffffc02af428 <pages>
ffffffffc02020e8:	60a2                	ld	ra,8(sp)
ffffffffc02020ea:	6402                	ld	s0,0(sp)
ffffffffc02020ec:	fff80737          	lui	a4,0xfff80
ffffffffc02020f0:	97ba                	add	a5,a5,a4
ffffffffc02020f2:	079a                	slli	a5,a5,0x6
ffffffffc02020f4:	953e                	add	a0,a0,a5
ffffffffc02020f6:	0141                	addi	sp,sp,16
ffffffffc02020f8:	8082                	ret
ffffffffc02020fa:	c6dff0ef          	jal	ffffffffc0201d66 <pa2page.part.0>

ffffffffc02020fe <unmap_range>:
{
ffffffffc02020fe:	715d                	addi	sp,sp,-80
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202100:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202104:	e486                	sd	ra,72(sp)
ffffffffc0202106:	e0a2                	sd	s0,64(sp)
ffffffffc0202108:	fc26                	sd	s1,56(sp)
ffffffffc020210a:	f84a                	sd	s2,48(sp)
ffffffffc020210c:	f44e                	sd	s3,40(sp)
ffffffffc020210e:	f052                	sd	s4,32(sp)
ffffffffc0202110:	ec56                	sd	s5,24(sp)
ffffffffc0202112:	e85a                	sd	s6,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202114:	03479713          	slli	a4,a5,0x34
ffffffffc0202118:	e761                	bnez	a4,ffffffffc02021e0 <unmap_range+0xe2>
    assert(USER_ACCESS(start, end));
ffffffffc020211a:	00200ab7          	lui	s5,0x200
ffffffffc020211e:	842e                	mv	s0,a1
ffffffffc0202120:	0f55e063          	bltu	a1,s5,ffffffffc0202200 <unmap_range+0x102>
ffffffffc0202124:	8932                	mv	s2,a2
ffffffffc0202126:	0cc5fd63          	bgeu	a1,a2,ffffffffc0202200 <unmap_range+0x102>
ffffffffc020212a:	4785                	li	a5,1
ffffffffc020212c:	07fe                	slli	a5,a5,0x1f
ffffffffc020212e:	89aa                	mv	s3,a0
ffffffffc0202130:	6a05                	lui	s4,0x1
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202132:	ffe00b37          	lui	s6,0xffe00
    assert(USER_ACCESS(start, end));
ffffffffc0202136:	0cc7e563          	bltu	a5,a2,ffffffffc0202200 <unmap_range+0x102>
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc020213a:	4601                	li	a2,0
ffffffffc020213c:	85a2                	mv	a1,s0
ffffffffc020213e:	854e                	mv	a0,s3
ffffffffc0202140:	cfbff0ef          	jal	ffffffffc0201e3a <get_pte>
ffffffffc0202144:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc0202146:	cd39                	beqz	a0,ffffffffc02021a4 <unmap_range+0xa6>
        if (*ptep != 0)
ffffffffc0202148:	611c                	ld	a5,0(a0)
ffffffffc020214a:	ef99                	bnez	a5,ffffffffc0202168 <unmap_range+0x6a>
        start += PGSIZE;
ffffffffc020214c:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc020214e:	c019                	beqz	s0,ffffffffc0202154 <unmap_range+0x56>
ffffffffc0202150:	ff2465e3          	bltu	s0,s2,ffffffffc020213a <unmap_range+0x3c>
}
ffffffffc0202154:	60a6                	ld	ra,72(sp)
ffffffffc0202156:	6406                	ld	s0,64(sp)
ffffffffc0202158:	74e2                	ld	s1,56(sp)
ffffffffc020215a:	7942                	ld	s2,48(sp)
ffffffffc020215c:	79a2                	ld	s3,40(sp)
ffffffffc020215e:	7a02                	ld	s4,32(sp)
ffffffffc0202160:	6ae2                	ld	s5,24(sp)
ffffffffc0202162:	6b42                	ld	s6,16(sp)
ffffffffc0202164:	6161                	addi	sp,sp,80
ffffffffc0202166:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc0202168:	0017f713          	andi	a4,a5,1
ffffffffc020216c:	d365                	beqz	a4,ffffffffc020214c <unmap_range+0x4e>
    if (PPN(pa) >= npage)
ffffffffc020216e:	000ad717          	auipc	a4,0xad
ffffffffc0202172:	2b273703          	ld	a4,690(a4) # ffffffffc02af420 <npage>
    return pa2page(PTE_ADDR(pte));
ffffffffc0202176:	078a                	slli	a5,a5,0x2
ffffffffc0202178:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020217a:	0ae7f363          	bgeu	a5,a4,ffffffffc0202220 <unmap_range+0x122>
    return &pages[PPN(pa) - nbase];
ffffffffc020217e:	000ad517          	auipc	a0,0xad
ffffffffc0202182:	2aa53503          	ld	a0,682(a0) # ffffffffc02af428 <pages>
ffffffffc0202186:	fff80737          	lui	a4,0xfff80
ffffffffc020218a:	97ba                	add	a5,a5,a4
ffffffffc020218c:	079a                	slli	a5,a5,0x6
ffffffffc020218e:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc0202190:	411c                	lw	a5,0(a0)
ffffffffc0202192:	37fd                	addiw	a5,a5,-1
ffffffffc0202194:	c11c                	sw	a5,0(a0)
        if (page_ref(page) == 0)
ffffffffc0202196:	cb99                	beqz	a5,ffffffffc02021ac <unmap_range+0xae>
        *ptep = 0;
ffffffffc0202198:	0004b023          	sd	zero,0(s1) # 80000 <_binary_obj___user_matrix_out_size+0x75148>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020219c:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc02021a0:	9452                	add	s0,s0,s4
ffffffffc02021a2:	b775                	j	ffffffffc020214e <unmap_range+0x50>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02021a4:	9456                	add	s0,s0,s5
ffffffffc02021a6:	01647433          	and	s0,s0,s6
            continue;
ffffffffc02021aa:	b755                	j	ffffffffc020214e <unmap_range+0x50>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02021ac:	100027f3          	csrr	a5,sstatus
ffffffffc02021b0:	8b89                	andi	a5,a5,2
ffffffffc02021b2:	eb89                	bnez	a5,ffffffffc02021c4 <unmap_range+0xc6>
        pmm_manager->free_pages(base, n);
ffffffffc02021b4:	000ad797          	auipc	a5,0xad
ffffffffc02021b8:	24c7b783          	ld	a5,588(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc02021bc:	4585                	li	a1,1
ffffffffc02021be:	739c                	ld	a5,32(a5)
ffffffffc02021c0:	9782                	jalr	a5
    if (flag)
ffffffffc02021c2:	bfd9                	j	ffffffffc0202198 <unmap_range+0x9a>
        intr_disable();
ffffffffc02021c4:	e42a                	sd	a0,8(sp)
ffffffffc02021c6:	f68fe0ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc02021ca:	000ad797          	auipc	a5,0xad
ffffffffc02021ce:	2367b783          	ld	a5,566(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc02021d2:	6522                	ld	a0,8(sp)
ffffffffc02021d4:	4585                	li	a1,1
ffffffffc02021d6:	739c                	ld	a5,32(a5)
ffffffffc02021d8:	9782                	jalr	a5
        intr_enable();
ffffffffc02021da:	f4efe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc02021de:	bf6d                	j	ffffffffc0202198 <unmap_range+0x9a>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021e0:	00004697          	auipc	a3,0x4
ffffffffc02021e4:	7a868693          	addi	a3,a3,1960 # ffffffffc0206988 <etext+0xcf2>
ffffffffc02021e8:	00004617          	auipc	a2,0x4
ffffffffc02021ec:	2a860613          	addi	a2,a2,680 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02021f0:	11900593          	li	a1,281
ffffffffc02021f4:	00004517          	auipc	a0,0x4
ffffffffc02021f8:	78450513          	addi	a0,a0,1924 # ffffffffc0206978 <etext+0xce2>
ffffffffc02021fc:	a3efe0ef          	jal	ffffffffc020043a <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0202200:	00004697          	auipc	a3,0x4
ffffffffc0202204:	7b868693          	addi	a3,a3,1976 # ffffffffc02069b8 <etext+0xd22>
ffffffffc0202208:	00004617          	auipc	a2,0x4
ffffffffc020220c:	28860613          	addi	a2,a2,648 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202210:	11a00593          	li	a1,282
ffffffffc0202214:	00004517          	auipc	a0,0x4
ffffffffc0202218:	76450513          	addi	a0,a0,1892 # ffffffffc0206978 <etext+0xce2>
ffffffffc020221c:	a1efe0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0202220:	b47ff0ef          	jal	ffffffffc0201d66 <pa2page.part.0>

ffffffffc0202224 <exit_range>:
{
ffffffffc0202224:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202226:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc020222a:	fc86                	sd	ra,120(sp)
ffffffffc020222c:	f8a2                	sd	s0,112(sp)
ffffffffc020222e:	f4a6                	sd	s1,104(sp)
ffffffffc0202230:	f0ca                	sd	s2,96(sp)
ffffffffc0202232:	ecce                	sd	s3,88(sp)
ffffffffc0202234:	e8d2                	sd	s4,80(sp)
ffffffffc0202236:	e4d6                	sd	s5,72(sp)
ffffffffc0202238:	e0da                	sd	s6,64(sp)
ffffffffc020223a:	fc5e                	sd	s7,56(sp)
ffffffffc020223c:	f862                	sd	s8,48(sp)
ffffffffc020223e:	f466                	sd	s9,40(sp)
ffffffffc0202240:	f06a                	sd	s10,32(sp)
ffffffffc0202242:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202244:	17d2                	slli	a5,a5,0x34
ffffffffc0202246:	22079263          	bnez	a5,ffffffffc020246a <exit_range+0x246>
    assert(USER_ACCESS(start, end));
ffffffffc020224a:	00200c37          	lui	s8,0x200
ffffffffc020224e:	84ae                	mv	s1,a1
ffffffffc0202250:	1f85ed63          	bltu	a1,s8,ffffffffc020244a <exit_range+0x226>
ffffffffc0202254:	8b32                	mv	s6,a2
ffffffffc0202256:	1ec5fa63          	bgeu	a1,a2,ffffffffc020244a <exit_range+0x226>
ffffffffc020225a:	4785                	li	a5,1
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc020225c:	c0000a37          	lui	s4,0xc0000
    assert(USER_ACCESS(start, end));
ffffffffc0202260:	07fe                	slli	a5,a5,0x1f
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc0202262:	0145fa33          	and	s4,a1,s4
    assert(USER_ACCESS(start, end));
ffffffffc0202266:	1ec7e263          	bltu	a5,a2,ffffffffc020244a <exit_range+0x226>
ffffffffc020226a:	8caa                	mv	s9,a0
        d1start += PDSIZE;
ffffffffc020226c:	40000d37          	lui	s10,0x40000
    if (PPN(pa) >= npage)
ffffffffc0202270:	000ad717          	auipc	a4,0xad
ffffffffc0202274:	1b070713          	addi	a4,a4,432 # ffffffffc02af420 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0202278:	fff80837          	lui	a6,0xfff80
ffffffffc020227c:	a811                	j	ffffffffc0202290 <exit_range+0x6c>
ffffffffc020227e:	01aa09b3          	add	s3,s4,s10
    } while (d1start != 0 && d1start < end);
ffffffffc0202282:	0e098b63          	beqz	s3,ffffffffc0202378 <exit_range+0x154>
        d1start += PDSIZE;
ffffffffc0202286:	40000a37          	lui	s4,0x40000
        d0start = d1start;
ffffffffc020228a:	84d2                	mv	s1,s4
    } while (d1start != 0 && d1start < end);
ffffffffc020228c:	0f69f663          	bgeu	s3,s6,ffffffffc0202378 <exit_range+0x154>
        pde1 = pgdir[PDX1(d1start)];
ffffffffc0202290:	01ea5913          	srli	s2,s4,0x1e
ffffffffc0202294:	1ff97913          	andi	s2,s2,511
ffffffffc0202298:	090e                	slli	s2,s2,0x3
ffffffffc020229a:	9966                	add	s2,s2,s9
ffffffffc020229c:	00093a83          	ld	s5,0(s2)
        if (pde1 & PTE_V)
ffffffffc02022a0:	001af793          	andi	a5,s5,1
ffffffffc02022a4:	dfe9                	beqz	a5,ffffffffc020227e <exit_range+0x5a>
    if (PPN(pa) >= npage)
ffffffffc02022a6:	631c                	ld	a5,0(a4)
    return pa2page(PDE_ADDR(pde));
ffffffffc02022a8:	0a8a                	slli	s5,s5,0x2
ffffffffc02022aa:	00cada93          	srli	s5,s5,0xc
    if (PPN(pa) >= npage)
ffffffffc02022ae:	20faf763          	bgeu	s5,a5,ffffffffc02024bc <exit_range+0x298>
    return &pages[PPN(pa) - nbase];
ffffffffc02022b2:	010a8db3          	add	s11,s5,a6
    return page - pages + nbase;
ffffffffc02022b6:	000808b7          	lui	a7,0x80
ffffffffc02022ba:	011d86b3          	add	a3,s11,a7
    return page2ppn(page) << PGSHIFT;
ffffffffc02022be:	00c69b93          	slli	s7,a3,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc02022c2:	0d9a                	slli	s11,s11,0x6
    return KADDR(page2pa(page));
ffffffffc02022c4:	1cf6ff63          	bgeu	a3,a5,ffffffffc02024a2 <exit_range+0x27e>
ffffffffc02022c8:	000ad617          	auipc	a2,0xad
ffffffffc02022cc:	15060613          	addi	a2,a2,336 # ffffffffc02af418 <va_pa_offset>
ffffffffc02022d0:	621c                	ld	a5,0(a2)
            free_pd0 = 1;
ffffffffc02022d2:	4305                	li	t1,1
ffffffffc02022d4:	6e05                	lui	t3,0x1
ffffffffc02022d6:	9bbe                	add	s7,s7,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02022d8:	01aa09b3          	add	s3,s4,s10
ffffffffc02022dc:	a039                	j	ffffffffc02022ea <exit_range+0xc6>
                d0start += PTSIZE;
ffffffffc02022de:	94e2                	add	s1,s1,s8
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02022e0:	c8b9                	beqz	s1,ffffffffc0202336 <exit_range+0x112>
ffffffffc02022e2:	0534fa63          	bgeu	s1,s3,ffffffffc0202336 <exit_range+0x112>
ffffffffc02022e6:	0f64fa63          	bgeu	s1,s6,ffffffffc02023da <exit_range+0x1b6>
                pde0 = pd0[PDX0(d0start)];
ffffffffc02022ea:	0154d413          	srli	s0,s1,0x15
ffffffffc02022ee:	1ff47413          	andi	s0,s0,511
ffffffffc02022f2:	040e                	slli	s0,s0,0x3
ffffffffc02022f4:	945e                	add	s0,s0,s7
ffffffffc02022f6:	601c                	ld	a5,0(s0)
                if (pde0 & PTE_V)
ffffffffc02022f8:	0017f693          	andi	a3,a5,1
ffffffffc02022fc:	d2ed                	beqz	a3,ffffffffc02022de <exit_range+0xba>
    if (PPN(pa) >= npage)
ffffffffc02022fe:	6308                	ld	a0,0(a4)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202300:	078a                	slli	a5,a5,0x2
ffffffffc0202302:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202304:	1aa7fc63          	bgeu	a5,a0,ffffffffc02024bc <exit_range+0x298>
    return &pages[PPN(pa) - nbase];
ffffffffc0202308:	97c2                	add	a5,a5,a6
    return page - pages + nbase;
ffffffffc020230a:	01178eb3          	add	t4,a5,a7
    return &pages[PPN(pa) - nbase];
ffffffffc020230e:	00679593          	slli	a1,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202312:	00ce9693          	slli	a3,t4,0xc
    return KADDR(page2pa(page));
ffffffffc0202316:	16aefa63          	bgeu	t4,a0,ffffffffc020248a <exit_range+0x266>
ffffffffc020231a:	621c                	ld	a5,0(a2)
ffffffffc020231c:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc020231e:	01c68533          	add	a0,a3,t3
ffffffffc0202322:	a021                	j	ffffffffc020232a <exit_range+0x106>
ffffffffc0202324:	06a1                	addi	a3,a3,8
ffffffffc0202326:	06a68863          	beq	a3,a0,ffffffffc0202396 <exit_range+0x172>
                        if (pt[i] & PTE_V)
ffffffffc020232a:	629c                	ld	a5,0(a3)
ffffffffc020232c:	8b85                	andi	a5,a5,1
ffffffffc020232e:	dbfd                	beqz	a5,ffffffffc0202324 <exit_range+0x100>
                d0start += PTSIZE;
ffffffffc0202330:	94e2                	add	s1,s1,s8
                        free_pd0 = 0;
ffffffffc0202332:	4301                	li	t1,0
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc0202334:	f4dd                	bnez	s1,ffffffffc02022e2 <exit_range+0xbe>
            if (free_pd0)
ffffffffc0202336:	f40304e3          	beqz	t1,ffffffffc020227e <exit_range+0x5a>
    if (PPN(pa) >= npage)
ffffffffc020233a:	631c                	ld	a5,0(a4)
ffffffffc020233c:	18faf063          	bgeu	s5,a5,ffffffffc02024bc <exit_range+0x298>
    return &pages[PPN(pa) - nbase];
ffffffffc0202340:	000ad517          	auipc	a0,0xad
ffffffffc0202344:	0e853503          	ld	a0,232(a0) # ffffffffc02af428 <pages>
ffffffffc0202348:	956e                	add	a0,a0,s11
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020234a:	100027f3          	csrr	a5,sstatus
ffffffffc020234e:	8b89                	andi	a5,a5,2
ffffffffc0202350:	e7f9                	bnez	a5,ffffffffc020241e <exit_range+0x1fa>
        pmm_manager->free_pages(base, n);
ffffffffc0202352:	000ad797          	auipc	a5,0xad
ffffffffc0202356:	0ae7b783          	ld	a5,174(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc020235a:	4585                	li	a1,1
ffffffffc020235c:	739c                	ld	a5,32(a5)
ffffffffc020235e:	9782                	jalr	a5
ffffffffc0202360:	fff80837          	lui	a6,0xfff80
ffffffffc0202364:	000ad717          	auipc	a4,0xad
ffffffffc0202368:	0bc70713          	addi	a4,a4,188 # ffffffffc02af420 <npage>
                pgdir[PDX1(d1start)] = 0;
ffffffffc020236c:	00093023          	sd	zero,0(s2)
        d1start += PDSIZE;
ffffffffc0202370:	01aa09b3          	add	s3,s4,s10
    } while (d1start != 0 && d1start < end);
ffffffffc0202374:	f00999e3          	bnez	s3,ffffffffc0202286 <exit_range+0x62>
}
ffffffffc0202378:	70e6                	ld	ra,120(sp)
ffffffffc020237a:	7446                	ld	s0,112(sp)
ffffffffc020237c:	74a6                	ld	s1,104(sp)
ffffffffc020237e:	7906                	ld	s2,96(sp)
ffffffffc0202380:	69e6                	ld	s3,88(sp)
ffffffffc0202382:	6a46                	ld	s4,80(sp)
ffffffffc0202384:	6aa6                	ld	s5,72(sp)
ffffffffc0202386:	6b06                	ld	s6,64(sp)
ffffffffc0202388:	7be2                	ld	s7,56(sp)
ffffffffc020238a:	7c42                	ld	s8,48(sp)
ffffffffc020238c:	7ca2                	ld	s9,40(sp)
ffffffffc020238e:	7d02                	ld	s10,32(sp)
ffffffffc0202390:	6de2                	ld	s11,24(sp)
ffffffffc0202392:	6109                	addi	sp,sp,128
ffffffffc0202394:	8082                	ret
ffffffffc0202396:	000ad517          	auipc	a0,0xad
ffffffffc020239a:	09253503          	ld	a0,146(a0) # ffffffffc02af428 <pages>
ffffffffc020239e:	952e                	add	a0,a0,a1
ffffffffc02023a0:	100027f3          	csrr	a5,sstatus
ffffffffc02023a4:	8b89                	andi	a5,a5,2
ffffffffc02023a6:	ef8d                	bnez	a5,ffffffffc02023e0 <exit_range+0x1bc>
        pmm_manager->free_pages(base, n);
ffffffffc02023a8:	000ad797          	auipc	a5,0xad
ffffffffc02023ac:	0587b783          	ld	a5,88(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc02023b0:	4585                	li	a1,1
ffffffffc02023b2:	e01a                	sd	t1,0(sp)
ffffffffc02023b4:	739c                	ld	a5,32(a5)
ffffffffc02023b6:	9782                	jalr	a5
    if (flag)
ffffffffc02023b8:	6302                	ld	t1,0(sp)
ffffffffc02023ba:	000808b7          	lui	a7,0x80
ffffffffc02023be:	000ad617          	auipc	a2,0xad
ffffffffc02023c2:	05a60613          	addi	a2,a2,90 # ffffffffc02af418 <va_pa_offset>
ffffffffc02023c6:	6e05                	lui	t3,0x1
ffffffffc02023c8:	000ad717          	auipc	a4,0xad
ffffffffc02023cc:	05870713          	addi	a4,a4,88 # ffffffffc02af420 <npage>
ffffffffc02023d0:	fff80837          	lui	a6,0xfff80
                        pd0[PDX0(d0start)] = 0;
ffffffffc02023d4:	00043023          	sd	zero,0(s0)
ffffffffc02023d8:	b719                	j	ffffffffc02022de <exit_range+0xba>
            if (free_pd0)
ffffffffc02023da:	ea0306e3          	beqz	t1,ffffffffc0202286 <exit_range+0x62>
ffffffffc02023de:	bfb1                	j	ffffffffc020233a <exit_range+0x116>
        intr_disable();
ffffffffc02023e0:	e01a                	sd	t1,0(sp)
ffffffffc02023e2:	e42a                	sd	a0,8(sp)
ffffffffc02023e4:	d4afe0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02023e8:	000ad797          	auipc	a5,0xad
ffffffffc02023ec:	0187b783          	ld	a5,24(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc02023f0:	6522                	ld	a0,8(sp)
ffffffffc02023f2:	4585                	li	a1,1
ffffffffc02023f4:	739c                	ld	a5,32(a5)
ffffffffc02023f6:	9782                	jalr	a5
        intr_enable();
ffffffffc02023f8:	d30fe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc02023fc:	6302                	ld	t1,0(sp)
ffffffffc02023fe:	fff80837          	lui	a6,0xfff80
ffffffffc0202402:	000ad717          	auipc	a4,0xad
ffffffffc0202406:	01e70713          	addi	a4,a4,30 # ffffffffc02af420 <npage>
ffffffffc020240a:	6e05                	lui	t3,0x1
ffffffffc020240c:	000ad617          	auipc	a2,0xad
ffffffffc0202410:	00c60613          	addi	a2,a2,12 # ffffffffc02af418 <va_pa_offset>
ffffffffc0202414:	000808b7          	lui	a7,0x80
                        pd0[PDX0(d0start)] = 0;
ffffffffc0202418:	00043023          	sd	zero,0(s0)
ffffffffc020241c:	b5c9                	j	ffffffffc02022de <exit_range+0xba>
        intr_disable();
ffffffffc020241e:	e02a                	sd	a0,0(sp)
ffffffffc0202420:	d0efe0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202424:	000ad797          	auipc	a5,0xad
ffffffffc0202428:	fdc7b783          	ld	a5,-36(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc020242c:	6502                	ld	a0,0(sp)
ffffffffc020242e:	4585                	li	a1,1
ffffffffc0202430:	739c                	ld	a5,32(a5)
ffffffffc0202432:	9782                	jalr	a5
        intr_enable();
ffffffffc0202434:	cf4fe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202438:	000ad717          	auipc	a4,0xad
ffffffffc020243c:	fe870713          	addi	a4,a4,-24 # ffffffffc02af420 <npage>
ffffffffc0202440:	fff80837          	lui	a6,0xfff80
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202444:	00093023          	sd	zero,0(s2)
ffffffffc0202448:	b725                	j	ffffffffc0202370 <exit_range+0x14c>
    assert(USER_ACCESS(start, end));
ffffffffc020244a:	00004697          	auipc	a3,0x4
ffffffffc020244e:	56e68693          	addi	a3,a3,1390 # ffffffffc02069b8 <etext+0xd22>
ffffffffc0202452:	00004617          	auipc	a2,0x4
ffffffffc0202456:	03e60613          	addi	a2,a2,62 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020245a:	12f00593          	li	a1,303
ffffffffc020245e:	00004517          	auipc	a0,0x4
ffffffffc0202462:	51a50513          	addi	a0,a0,1306 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202466:	fd5fd0ef          	jal	ffffffffc020043a <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020246a:	00004697          	auipc	a3,0x4
ffffffffc020246e:	51e68693          	addi	a3,a3,1310 # ffffffffc0206988 <etext+0xcf2>
ffffffffc0202472:	00004617          	auipc	a2,0x4
ffffffffc0202476:	01e60613          	addi	a2,a2,30 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020247a:	12e00593          	li	a1,302
ffffffffc020247e:	00004517          	auipc	a0,0x4
ffffffffc0202482:	4fa50513          	addi	a0,a0,1274 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202486:	fb5fd0ef          	jal	ffffffffc020043a <__panic>
    return KADDR(page2pa(page));
ffffffffc020248a:	00004617          	auipc	a2,0x4
ffffffffc020248e:	3c660613          	addi	a2,a2,966 # ffffffffc0206850 <etext+0xbba>
ffffffffc0202492:	07100593          	li	a1,113
ffffffffc0202496:	00004517          	auipc	a0,0x4
ffffffffc020249a:	3e250513          	addi	a0,a0,994 # ffffffffc0206878 <etext+0xbe2>
ffffffffc020249e:	f9dfd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc02024a2:	86de                	mv	a3,s7
ffffffffc02024a4:	00004617          	auipc	a2,0x4
ffffffffc02024a8:	3ac60613          	addi	a2,a2,940 # ffffffffc0206850 <etext+0xbba>
ffffffffc02024ac:	07100593          	li	a1,113
ffffffffc02024b0:	00004517          	auipc	a0,0x4
ffffffffc02024b4:	3c850513          	addi	a0,a0,968 # ffffffffc0206878 <etext+0xbe2>
ffffffffc02024b8:	f83fd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc02024bc:	8abff0ef          	jal	ffffffffc0201d66 <pa2page.part.0>

ffffffffc02024c0 <page_insert>:
int page_insert(pde_t *pgdir, struct Page *page, uintptr_t la, uint32_t perm) {
ffffffffc02024c0:	7139                	addi	sp,sp,-64
ffffffffc02024c2:	f822                	sd	s0,48(sp)
ffffffffc02024c4:	e852                	sd	s4,16(sp)
ffffffffc02024c6:	842e                	mv	s0,a1
ffffffffc02024c8:	8a32                	mv	s4,a2
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02024ca:	85b2                	mv	a1,a2
ffffffffc02024cc:	4605                	li	a2,1
int page_insert(pde_t *pgdir, struct Page *page, uintptr_t la, uint32_t perm) {
ffffffffc02024ce:	f04a                	sd	s2,32(sp)
ffffffffc02024d0:	fc06                	sd	ra,56(sp)
ffffffffc02024d2:	8936                	mv	s2,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02024d4:	967ff0ef          	jal	ffffffffc0201e3a <get_pte>
    if (ptep == NULL) return -E_NO_MEM;
ffffffffc02024d8:	c969                	beqz	a0,ffffffffc02025aa <page_insert+0xea>
    page->ref += 1;
ffffffffc02024da:	4014                	lw	a3,0(s0)
    if (*ptep & PTE_V) {
ffffffffc02024dc:	611c                	ld	a5,0(a0)
ffffffffc02024de:	ec4e                	sd	s3,24(sp)
ffffffffc02024e0:	0016871b          	addiw	a4,a3,1
ffffffffc02024e4:	c018                	sw	a4,0(s0)
ffffffffc02024e6:	0017f713          	andi	a4,a5,1
ffffffffc02024ea:	89aa                	mv	s3,a0
ffffffffc02024ec:	ef05                	bnez	a4,ffffffffc0202524 <page_insert+0x64>
    return &pages[PPN(pa) - nbase];
ffffffffc02024ee:	000ad717          	auipc	a4,0xad
ffffffffc02024f2:	f3a73703          	ld	a4,-198(a4) # ffffffffc02af428 <pages>
    return page - pages + nbase;
ffffffffc02024f6:	8c19                	sub	s0,s0,a4
ffffffffc02024f8:	40645693          	srai	a3,s0,0x6
ffffffffc02024fc:	000807b7          	lui	a5,0x80
ffffffffc0202500:	96be                	add	a3,a3,a5
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202502:	06aa                	slli	a3,a3,0xa
ffffffffc0202504:	0126e6b3          	or	a3,a3,s2
ffffffffc0202508:	0016e693          	ori	a3,a3,1
    *ptep = pte_create(page2ppn(page), perm);
ffffffffc020250c:	00d9b023          	sd	a3,0(s3)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202510:	120a0073          	sfence.vma	s4
    return 0;
ffffffffc0202514:	69e2                	ld	s3,24(sp)
ffffffffc0202516:	4501                	li	a0,0
}
ffffffffc0202518:	70e2                	ld	ra,56(sp)
ffffffffc020251a:	7442                	ld	s0,48(sp)
ffffffffc020251c:	7902                	ld	s2,32(sp)
ffffffffc020251e:	6a42                	ld	s4,16(sp)
ffffffffc0202520:	6121                	addi	sp,sp,64
ffffffffc0202522:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc0202524:	000ad717          	auipc	a4,0xad
ffffffffc0202528:	efc73703          	ld	a4,-260(a4) # ffffffffc02af420 <npage>
    return pa2page(PTE_ADDR(pte));
ffffffffc020252c:	078a                	slli	a5,a5,0x2
ffffffffc020252e:	f426                	sd	s1,40(sp)
ffffffffc0202530:	e456                	sd	s5,8(sp)
ffffffffc0202532:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202534:	06e7fd63          	bgeu	a5,a4,ffffffffc02025ae <page_insert+0xee>
    return &pages[PPN(pa) - nbase];
ffffffffc0202538:	000ada97          	auipc	s5,0xad
ffffffffc020253c:	ef0a8a93          	addi	s5,s5,-272 # ffffffffc02af428 <pages>
ffffffffc0202540:	000ab703          	ld	a4,0(s5)
ffffffffc0202544:	fff80637          	lui	a2,0xfff80
ffffffffc0202548:	00c784b3          	add	s1,a5,a2
ffffffffc020254c:	049a                	slli	s1,s1,0x6
ffffffffc020254e:	94ba                	add	s1,s1,a4
        if (pte2page(*ptep) == page) page_ref_dec(page);
ffffffffc0202550:	00940b63          	beq	s0,s1,ffffffffc0202566 <page_insert+0xa6>
    page->ref -= 1;
ffffffffc0202554:	409c                	lw	a5,0(s1)
ffffffffc0202556:	37fd                	addiw	a5,a5,-1 # 7ffff <_binary_obj___user_matrix_out_size+0x75147>
ffffffffc0202558:	c09c                	sw	a5,0(s1)
        if (page_ref(page) == 0)
ffffffffc020255a:	cb91                	beqz	a5,ffffffffc020256e <page_insert+0xae>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020255c:	120a0073          	sfence.vma	s4
ffffffffc0202560:	74a2                	ld	s1,40(sp)
ffffffffc0202562:	6aa2                	ld	s5,8(sp)
}
ffffffffc0202564:	bf49                	j	ffffffffc02024f6 <page_insert+0x36>
    return page->ref;
ffffffffc0202566:	74a2                	ld	s1,40(sp)
ffffffffc0202568:	6aa2                	ld	s5,8(sp)
    page->ref -= 1;
ffffffffc020256a:	c014                	sw	a3,0(s0)
    return page->ref;
ffffffffc020256c:	b769                	j	ffffffffc02024f6 <page_insert+0x36>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020256e:	100027f3          	csrr	a5,sstatus
ffffffffc0202572:	8b89                	andi	a5,a5,2
ffffffffc0202574:	ef81                	bnez	a5,ffffffffc020258c <page_insert+0xcc>
        pmm_manager->free_pages(base, n);
ffffffffc0202576:	000ad797          	auipc	a5,0xad
ffffffffc020257a:	e8a7b783          	ld	a5,-374(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc020257e:	8526                	mv	a0,s1
ffffffffc0202580:	4585                	li	a1,1
ffffffffc0202582:	739c                	ld	a5,32(a5)
ffffffffc0202584:	9782                	jalr	a5
    return page - pages + nbase;
ffffffffc0202586:	000ab703          	ld	a4,0(s5)
ffffffffc020258a:	bfc9                	j	ffffffffc020255c <page_insert+0x9c>
        intr_disable();
ffffffffc020258c:	ba2fe0ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0202590:	000ad797          	auipc	a5,0xad
ffffffffc0202594:	e707b783          	ld	a5,-400(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0202598:	8526                	mv	a0,s1
ffffffffc020259a:	4585                	li	a1,1
ffffffffc020259c:	739c                	ld	a5,32(a5)
ffffffffc020259e:	9782                	jalr	a5
        intr_enable();
ffffffffc02025a0:	b88fe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc02025a4:	000ab703          	ld	a4,0(s5)
ffffffffc02025a8:	bf55                	j	ffffffffc020255c <page_insert+0x9c>
    if (ptep == NULL) return -E_NO_MEM;
ffffffffc02025aa:	5571                	li	a0,-4
ffffffffc02025ac:	b7b5                	j	ffffffffc0202518 <page_insert+0x58>
ffffffffc02025ae:	fb8ff0ef          	jal	ffffffffc0201d66 <pa2page.part.0>

ffffffffc02025b2 <page_remove>:
void page_remove(pde_t *pgdir, uintptr_t la) {
ffffffffc02025b2:	7179                	addi	sp,sp,-48
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02025b4:	4601                	li	a2,0
void page_remove(pde_t *pgdir, uintptr_t la) {
ffffffffc02025b6:	ec26                	sd	s1,24(sp)
ffffffffc02025b8:	f406                	sd	ra,40(sp)
ffffffffc02025ba:	84ae                	mv	s1,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02025bc:	87fff0ef          	jal	ffffffffc0201e3a <get_pte>
    if (ptep != NULL) page_remove_pte(pgdir, la, ptep);
ffffffffc02025c0:	c901                	beqz	a0,ffffffffc02025d0 <page_remove+0x1e>
    if (*ptep & PTE_V)
ffffffffc02025c2:	611c                	ld	a5,0(a0)
ffffffffc02025c4:	f022                	sd	s0,32(sp)
ffffffffc02025c6:	842a                	mv	s0,a0
ffffffffc02025c8:	0017f713          	andi	a4,a5,1
ffffffffc02025cc:	e711                	bnez	a4,ffffffffc02025d8 <page_remove+0x26>
ffffffffc02025ce:	7402                	ld	s0,32(sp)
}
ffffffffc02025d0:	70a2                	ld	ra,40(sp)
ffffffffc02025d2:	64e2                	ld	s1,24(sp)
ffffffffc02025d4:	6145                	addi	sp,sp,48
ffffffffc02025d6:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc02025d8:	000ad717          	auipc	a4,0xad
ffffffffc02025dc:	e4873703          	ld	a4,-440(a4) # ffffffffc02af420 <npage>
    return pa2page(PTE_ADDR(pte));
ffffffffc02025e0:	078a                	slli	a5,a5,0x2
ffffffffc02025e2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02025e4:	06e7f263          	bgeu	a5,a4,ffffffffc0202648 <page_remove+0x96>
    return &pages[PPN(pa) - nbase];
ffffffffc02025e8:	000ad517          	auipc	a0,0xad
ffffffffc02025ec:	e4053503          	ld	a0,-448(a0) # ffffffffc02af428 <pages>
ffffffffc02025f0:	fff80737          	lui	a4,0xfff80
ffffffffc02025f4:	97ba                	add	a5,a5,a4
ffffffffc02025f6:	079a                	slli	a5,a5,0x6
ffffffffc02025f8:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc02025fa:	411c                	lw	a5,0(a0)
ffffffffc02025fc:	37fd                	addiw	a5,a5,-1
ffffffffc02025fe:	c11c                	sw	a5,0(a0)
        if (page_ref(page) == 0)
ffffffffc0202600:	cb91                	beqz	a5,ffffffffc0202614 <page_remove+0x62>
        *ptep = 0;
ffffffffc0202602:	00043023          	sd	zero,0(s0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202606:	12048073          	sfence.vma	s1
ffffffffc020260a:	7402                	ld	s0,32(sp)
}
ffffffffc020260c:	70a2                	ld	ra,40(sp)
ffffffffc020260e:	64e2                	ld	s1,24(sp)
ffffffffc0202610:	6145                	addi	sp,sp,48
ffffffffc0202612:	8082                	ret
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202614:	100027f3          	csrr	a5,sstatus
ffffffffc0202618:	8b89                	andi	a5,a5,2
ffffffffc020261a:	eb89                	bnez	a5,ffffffffc020262c <page_remove+0x7a>
        pmm_manager->free_pages(base, n);
ffffffffc020261c:	000ad797          	auipc	a5,0xad
ffffffffc0202620:	de47b783          	ld	a5,-540(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc0202624:	4585                	li	a1,1
ffffffffc0202626:	739c                	ld	a5,32(a5)
ffffffffc0202628:	9782                	jalr	a5
    if (flag)
ffffffffc020262a:	bfe1                	j	ffffffffc0202602 <page_remove+0x50>
        intr_disable();
ffffffffc020262c:	e42a                	sd	a0,8(sp)
ffffffffc020262e:	b00fe0ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0202632:	000ad797          	auipc	a5,0xad
ffffffffc0202636:	dce7b783          	ld	a5,-562(a5) # ffffffffc02af400 <pmm_manager>
ffffffffc020263a:	6522                	ld	a0,8(sp)
ffffffffc020263c:	4585                	li	a1,1
ffffffffc020263e:	739c                	ld	a5,32(a5)
ffffffffc0202640:	9782                	jalr	a5
        intr_enable();
ffffffffc0202642:	ae6fe0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202646:	bf75                	j	ffffffffc0202602 <page_remove+0x50>
ffffffffc0202648:	f1eff0ef          	jal	ffffffffc0201d66 <pa2page.part.0>

ffffffffc020264c <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc020264c:	00005797          	auipc	a5,0x5
ffffffffc0202650:	0d478793          	addi	a5,a5,212 # ffffffffc0207720 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202654:	638c                	ld	a1,0(a5)
{
ffffffffc0202656:	7159                	addi	sp,sp,-112
ffffffffc0202658:	f486                	sd	ra,104(sp)
ffffffffc020265a:	eca6                	sd	s1,88(sp)
ffffffffc020265c:	f45e                	sd	s7,40(sp)
ffffffffc020265e:	f0a2                	sd	s0,96(sp)
ffffffffc0202660:	e8ca                	sd	s2,80(sp)
ffffffffc0202662:	e4ce                	sd	s3,72(sp)
ffffffffc0202664:	e0d2                	sd	s4,64(sp)
ffffffffc0202666:	fc56                	sd	s5,56(sp)
ffffffffc0202668:	f85a                	sd	s6,48(sp)
ffffffffc020266a:	f062                	sd	s8,32(sp)
ffffffffc020266c:	ec66                	sd	s9,24(sp)
ffffffffc020266e:	e86a                	sd	s10,16(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc0202670:	000adb97          	auipc	s7,0xad
ffffffffc0202674:	d90b8b93          	addi	s7,s7,-624 # ffffffffc02af400 <pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202678:	00004517          	auipc	a0,0x4
ffffffffc020267c:	35850513          	addi	a0,a0,856 # ffffffffc02069d0 <etext+0xd3a>
    pmm_manager = &default_pmm_manager;
ffffffffc0202680:	00fbb023          	sd	a5,0(s7)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202684:	b25fd0ef          	jal	ffffffffc02001a8 <cprintf>
    pmm_manager->init();
ffffffffc0202688:	000bb783          	ld	a5,0(s7)
ffffffffc020268c:	679c                	ld	a5,8(a5)
ffffffffc020268e:	9782                	jalr	a5
    uint64_t base = get_memory_base(), size = get_memory_size();
ffffffffc0202690:	a84fe0ef          	jal	ffffffffc0200914 <get_memory_base>
ffffffffc0202694:	84aa                	mv	s1,a0
ffffffffc0202696:	a88fe0ef          	jal	ffffffffc020091e <get_memory_size>
    if (base != DRAM_BASE || size == 0 || size > ~(uint64_t)0 - base) {
ffffffffc020269a:	4785                	li	a5,1
ffffffffc020269c:	07fe                	slli	a5,a5,0x1f
ffffffffc020269e:	78f49c63          	bne	s1,a5,ffffffffc0202e36 <pmm_init+0x7ea>
ffffffffc02026a2:	800007b7          	lui	a5,0x80000
ffffffffc02026a6:	17f9                	addi	a5,a5,-2 # ffffffff7ffffffe <_binary_obj___user_matrix_out_size+0xffffffff7fff5146>
ffffffffc02026a8:	fff50713          	addi	a4,a0,-1
ffffffffc02026ac:	8d2a                	mv	s10,a0
ffffffffc02026ae:	78e7e463          	bltu	a5,a4,ffffffffc0202e36 <pmm_init+0x7ea>
    uintptr_t top = base + size < limit ? base + size : limit;
ffffffffc02026b2:	47c5                	li	a5,17
ffffffffc02026b4:	94aa                	add	s1,s1,a0
ffffffffc02026b6:	07ee                	slli	a5,a5,0x1b
ffffffffc02026b8:	5897ed63          	bltu	a5,s1,ffffffffc0202c52 <pmm_init+0x606>
    top = ROUNDDOWN(top, PGSIZE);
ffffffffc02026bc:	777d                	lui	a4,0xfffff
    if (top <= KERNBASE - PHYSICAL_MEMORY_OFFSET) {
ffffffffc02026be:	40100793          	li	a5,1025
    top = ROUNDDOWN(top, PGSIZE);
ffffffffc02026c2:	8cf9                	and	s1,s1,a4
    if (top <= KERNBASE - PHYSICAL_MEMORY_OFFSET) {
ffffffffc02026c4:	07d6                	slli	a5,a5,0x15
ffffffffc02026c6:	2a97f6e3          	bgeu	a5,s1,ffffffffc0203172 <pmm_init+0xb26>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02026ca:	57f5                	li	a5,-3
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02026cc:	000aec17          	auipc	s8,0xae
ffffffffc02026d0:	d93c0c13          	addi	s8,s8,-621 # ffffffffc02b045f <end+0xfff>
ffffffffc02026d4:	00ec7c33          	and	s8,s8,a4
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02026d8:	07fa                	slli	a5,a5,0x1e
ffffffffc02026da:	000ad997          	auipc	s3,0xad
ffffffffc02026de:	d3e98993          	addi	s3,s3,-706 # ffffffffc02af418 <va_pa_offset>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02026e2:	000adb17          	auipc	s6,0xad
ffffffffc02026e6:	d46b0b13          	addi	s6,s6,-698 # ffffffffc02af428 <pages>
    npage = PPN(top);
ffffffffc02026ea:	00c4da13          	srli	s4,s1,0xc
ffffffffc02026ee:	000ad917          	auipc	s2,0xad
ffffffffc02026f2:	d3290913          	addi	s2,s2,-718 # ffffffffc02af420 <npage>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02026f6:	00f9b023          	sd	a5,0(s3)
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02026fa:	018b3023          	sd	s8,0(s6)
    npage = PPN(top);
ffffffffc02026fe:	01493023          	sd	s4,0(s2)
    uintptr_t metadata = PADDR(pages);
ffffffffc0202702:	c0200737          	lui	a4,0xc0200
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202706:	8562                	mv	a0,s8
    uintptr_t metadata = PADDR(pages);
ffffffffc0202708:	24ec68e3          	bltu	s8,a4,ffffffffc0203158 <pmm_init+0xb0c>
ffffffffc020270c:	470d                	li	a4,3
ffffffffc020270e:	077a                	slli	a4,a4,0x1e
    size_t count = npage - nbase;
ffffffffc0202710:	fff80ab7          	lui	s5,0xfff80
    uintptr_t metadata = PADDR(pages);
ffffffffc0202714:	9762                	add	a4,a4,s8
    size_t count = npage - nbase;
ffffffffc0202716:	9ad2                	add	s5,s5,s4
    if (metadata > top || count > (top - metadata) / sizeof(struct Page)) {
ffffffffc0202718:	20e4e4e3          	bltu	s1,a4,ffffffffc0203120 <pmm_init+0xad4>
ffffffffc020271c:	418787b3          	sub	a5,a5,s8
ffffffffc0202720:	97a6                	add	a5,a5,s1
ffffffffc0202722:	8399                	srli	a5,a5,0x6
ffffffffc0202724:	1f57eee3          	bltu	a5,s5,ffffffffc0203120 <pmm_init+0xad4>
ffffffffc0202728:	0a1a                	slli	s4,s4,0x6
ffffffffc020272a:	fe0007b7          	lui	a5,0xfe000
ffffffffc020272e:	9a3e                	add	s4,s4,a5
ffffffffc0202730:	4401                	li	s0,0
ffffffffc0202732:	4c85                	li	s9,1
        memset(pages + i, 0, sizeof(struct Page));
ffffffffc0202734:	9522                	add	a0,a0,s0
ffffffffc0202736:	04000613          	li	a2,64
ffffffffc020273a:	4581                	li	a1,0
ffffffffc020273c:	530030ef          	jal	ffffffffc0205c6c <memset>
        SetPageReserved(pages + i);
ffffffffc0202740:	000b3783          	ld	a5,0(s6)
ffffffffc0202744:	97a2                	add	a5,a5,s0
ffffffffc0202746:	07a1                	addi	a5,a5,8 # fffffffffe000008 <end+0x3dd50ba8>
ffffffffc0202748:	4197b02f          	amoor.d	zero,s9,(a5)
        list_init(&pages[i].page_link);
ffffffffc020274c:	000b3503          	ld	a0,0(s6)
ffffffffc0202750:	008507b3          	add	a5,a0,s0
ffffffffc0202754:	01878713          	addi	a4,a5,24
    for (size_t i = 0; i < count; i++) {
ffffffffc0202758:	04040413          	addi	s0,s0,64
    elm->prev = elm->next = elm;
ffffffffc020275c:	f398                	sd	a4,32(a5)
ffffffffc020275e:	ef98                	sd	a4,24(a5)
ffffffffc0202760:	fd441ae3          	bne	s0,s4,ffffffffc0202734 <pmm_init+0xe8>
    uintptr_t first = ROUNDUP(metadata + count * sizeof(struct Page), PGSIZE);
ffffffffc0202764:	000c07b7          	lui	a5,0xc0
ffffffffc0202768:	0785                	addi	a5,a5,1 # c0001 <_binary_obj___user_matrix_out_size+0xb5149>
ffffffffc020276a:	07b2                	slli	a5,a5,0xc
ffffffffc020276c:	17fd                	addi	a5,a5,-1
ffffffffc020276e:	9c3e                	add	s8,s8,a5
ffffffffc0202770:	006a9413          	slli	s0,s5,0x6
    cprintf("physical memory: base=0x%016lx size=0x%016lx\n", base, size);
ffffffffc0202774:	4585                	li	a1,1
ffffffffc0202776:	866a                	mv	a2,s10
ffffffffc0202778:	77fd                	lui	a5,0xfffff
ffffffffc020277a:	05fe                	slli	a1,a1,0x1f
    uintptr_t first = ROUNDUP(metadata + count * sizeof(struct Page), PGSIZE);
ffffffffc020277c:	9462                	add	s0,s0,s8
    cprintf("physical memory: base=0x%016lx size=0x%016lx\n", base, size);
ffffffffc020277e:	00004517          	auipc	a0,0x4
ffffffffc0202782:	2da50513          	addi	a0,a0,730 # ffffffffc0206a58 <etext+0xdc2>
ffffffffc0202786:	8c7d                	and	s0,s0,a5
ffffffffc0202788:	a21fd0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("managed end=0x%016lx free begin=0x%016lx\n", top, first);
ffffffffc020278c:	8622                	mv	a2,s0
ffffffffc020278e:	85a6                	mv	a1,s1
ffffffffc0202790:	00004517          	auipc	a0,0x4
ffffffffc0202794:	2f850513          	addi	a0,a0,760 # ffffffffc0206a88 <etext+0xdf2>
ffffffffc0202798:	a11fd0ef          	jal	ffffffffc02001a8 <cprintf>
    if (first < top) {
ffffffffc020279c:	4e946263          	bltu	s0,s1,ffffffffc0202c80 <pmm_init+0x634>
    pmm_manager->check();
ffffffffc02027a0:	000bb783          	ld	a5,0(s7)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc02027a4:	000ad497          	auipc	s1,0xad
ffffffffc02027a8:	c6c48493          	addi	s1,s1,-916 # ffffffffc02af410 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc02027ac:	7b9c                	ld	a5,48(a5)
ffffffffc02027ae:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc02027b0:	00004517          	auipc	a0,0x4
ffffffffc02027b4:	30850513          	addi	a0,a0,776 # ffffffffc0206ab8 <etext+0xe22>
ffffffffc02027b8:	9f1fd0ef          	jal	ffffffffc02001a8 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc02027bc:	00009697          	auipc	a3,0x9
ffffffffc02027c0:	84468693          	addi	a3,a3,-1980 # ffffffffc020b000 <boot_page_table_sv39>
ffffffffc02027c4:	e094                	sd	a3,0(s1)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc02027c6:	c02007b7          	lui	a5,0xc0200
ffffffffc02027ca:	1ef6e0e3          	bltu	a3,a5,ffffffffc02031aa <pmm_init+0xb5e>
ffffffffc02027ce:	0009b783          	ld	a5,0(s3)
ffffffffc02027d2:	8e9d                	sub	a3,a3,a5
ffffffffc02027d4:	000ad797          	auipc	a5,0xad
ffffffffc02027d8:	c2d7ba23          	sd	a3,-972(a5) # ffffffffc02af408 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02027dc:	100027f3          	csrr	a5,sstatus
ffffffffc02027e0:	8b89                	andi	a5,a5,2
ffffffffc02027e2:	48079563          	bnez	a5,ffffffffc0202c6c <pmm_init+0x620>
        ret = pmm_manager->nr_free_pages();
ffffffffc02027e6:	000bb783          	ld	a5,0(s7)
ffffffffc02027ea:	779c                	ld	a5,40(a5)
ffffffffc02027ec:	9782                	jalr	a5
ffffffffc02027ee:	842a                	mv	s0,a0
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02027f0:	00093703          	ld	a4,0(s2)
ffffffffc02027f4:	c80007b7          	lui	a5,0xc8000
ffffffffc02027f8:	83b1                	srli	a5,a5,0xc
ffffffffc02027fa:	1ee7e4e3          	bltu	a5,a4,ffffffffc02031e2 <pmm_init+0xb96>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc02027fe:	6088                	ld	a0,0(s1)
ffffffffc0202800:	1c0501e3          	beqz	a0,ffffffffc02031c2 <pmm_init+0xb76>
ffffffffc0202804:	03451793          	slli	a5,a0,0x34
ffffffffc0202808:	1a079de3          	bnez	a5,ffffffffc02031c2 <pmm_init+0xb76>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc020280c:	4601                	li	a2,0
ffffffffc020280e:	4581                	li	a1,0
ffffffffc0202810:	89bff0ef          	jal	ffffffffc02020aa <get_page>
ffffffffc0202814:	16051be3          	bnez	a0,ffffffffc020318a <pmm_init+0xb3e>
ffffffffc0202818:	100027f3          	csrr	a5,sstatus
ffffffffc020281c:	8b89                	andi	a5,a5,2
ffffffffc020281e:	42079c63          	bnez	a5,ffffffffc0202c56 <pmm_init+0x60a>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202822:	000bb783          	ld	a5,0(s7)
ffffffffc0202826:	4505                	li	a0,1
ffffffffc0202828:	6f9c                	ld	a5,24(a5)
ffffffffc020282a:	9782                	jalr	a5
ffffffffc020282c:	8a2a                	mv	s4,a0
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc020282e:	6088                	ld	a0,0(s1)
ffffffffc0202830:	4681                	li	a3,0
ffffffffc0202832:	4601                	li	a2,0
ffffffffc0202834:	85d2                	mv	a1,s4
ffffffffc0202836:	c8bff0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc020283a:	260514e3          	bnez	a0,ffffffffc02032a2 <pmm_init+0xc56>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc020283e:	6088                	ld	a0,0(s1)
ffffffffc0202840:	4601                	li	a2,0
ffffffffc0202842:	4581                	li	a1,0
ffffffffc0202844:	df6ff0ef          	jal	ffffffffc0201e3a <get_pte>
ffffffffc0202848:	22050de3          	beqz	a0,ffffffffc0203282 <pmm_init+0xc36>
    assert(pte2page(*ptep) == p1);
ffffffffc020284c:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc020284e:	0017f713          	andi	a4,a5,1
ffffffffc0202852:	58070a63          	beqz	a4,ffffffffc0202de6 <pmm_init+0x79a>
    if (PPN(pa) >= npage)
ffffffffc0202856:	00093703          	ld	a4,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc020285a:	078a                	slli	a5,a5,0x2
ffffffffc020285c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020285e:	58e7f263          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    return &pages[PPN(pa) - nbase];
ffffffffc0202862:	000b3683          	ld	a3,0(s6)
ffffffffc0202866:	fff80637          	lui	a2,0xfff80
ffffffffc020286a:	97b2                	add	a5,a5,a2
ffffffffc020286c:	079a                	slli	a5,a5,0x6
ffffffffc020286e:	97b6                	add	a5,a5,a3
ffffffffc0202870:	1efa19e3          	bne	s4,a5,ffffffffc0203262 <pmm_init+0xc16>
    assert(page_ref(p1) == 1);
ffffffffc0202874:	000a2683          	lw	a3,0(s4) # 40000000 <_binary_obj___user_matrix_out_size+0x3fff5148>
ffffffffc0202878:	4785                	li	a5,1
ffffffffc020287a:	1cf694e3          	bne	a3,a5,ffffffffc0203242 <pmm_init+0xbf6>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc020287e:	6088                	ld	a0,0(s1)
ffffffffc0202880:	77fd                	lui	a5,0xfffff
ffffffffc0202882:	6114                	ld	a3,0(a0)
ffffffffc0202884:	068a                	slli	a3,a3,0x2
ffffffffc0202886:	8efd                	and	a3,a3,a5
ffffffffc0202888:	00c6d613          	srli	a2,a3,0xc
ffffffffc020288c:	7ee67e63          	bgeu	a2,a4,ffffffffc0203088 <pmm_init+0xa3c>
ffffffffc0202890:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202894:	96e2                	add	a3,a3,s8
ffffffffc0202896:	0006ba83          	ld	s5,0(a3)
ffffffffc020289a:	0a8a                	slli	s5,s5,0x2
ffffffffc020289c:	00fafab3          	and	s5,s5,a5
ffffffffc02028a0:	00cad793          	srli	a5,s5,0xc
ffffffffc02028a4:	7ce7f563          	bgeu	a5,a4,ffffffffc020306e <pmm_init+0xa22>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02028a8:	4601                	li	a2,0
ffffffffc02028aa:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02028ac:	9c56                	add	s8,s8,s5
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02028ae:	d8cff0ef          	jal	ffffffffc0201e3a <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02028b2:	0c21                	addi	s8,s8,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02028b4:	098512e3          	bne	a0,s8,ffffffffc0203138 <pmm_init+0xaec>
ffffffffc02028b8:	100027f3          	csrr	a5,sstatus
ffffffffc02028bc:	8b89                	andi	a5,a5,2
ffffffffc02028be:	3e079663          	bnez	a5,ffffffffc0202caa <pmm_init+0x65e>
        page = pmm_manager->alloc_pages(n);
ffffffffc02028c2:	000bb783          	ld	a5,0(s7)
ffffffffc02028c6:	4505                	li	a0,1
ffffffffc02028c8:	6f9c                	ld	a5,24(a5)
ffffffffc02028ca:	9782                	jalr	a5
ffffffffc02028cc:	8c2a                	mv	s8,a0
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc02028ce:	6088                	ld	a0,0(s1)
ffffffffc02028d0:	46d1                	li	a3,20
ffffffffc02028d2:	6605                	lui	a2,0x1
ffffffffc02028d4:	85e2                	mv	a1,s8
ffffffffc02028d6:	bebff0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc02028da:	020513e3          	bnez	a0,ffffffffc0203100 <pmm_init+0xab4>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02028de:	6088                	ld	a0,0(s1)
ffffffffc02028e0:	4601                	li	a2,0
ffffffffc02028e2:	6585                	lui	a1,0x1
ffffffffc02028e4:	d56ff0ef          	jal	ffffffffc0201e3a <get_pte>
ffffffffc02028e8:	7e050c63          	beqz	a0,ffffffffc02030e0 <pmm_init+0xa94>
    assert(*ptep & PTE_U);
ffffffffc02028ec:	611c                	ld	a5,0(a0)
ffffffffc02028ee:	0107f713          	andi	a4,a5,16
ffffffffc02028f2:	7c070763          	beqz	a4,ffffffffc02030c0 <pmm_init+0xa74>
    assert(*ptep & PTE_W);
ffffffffc02028f6:	8b91                	andi	a5,a5,4
ffffffffc02028f8:	7a078463          	beqz	a5,ffffffffc02030a0 <pmm_init+0xa54>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc02028fc:	6088                	ld	a0,0(s1)
ffffffffc02028fe:	611c                	ld	a5,0(a0)
ffffffffc0202900:	8bc1                	andi	a5,a5,16
ffffffffc0202902:	70078663          	beqz	a5,ffffffffc020300e <pmm_init+0x9c2>
    assert(page_ref(p2) == 1);
ffffffffc0202906:	000c2703          	lw	a4,0(s8)
ffffffffc020290a:	4785                	li	a5,1
ffffffffc020290c:	6ef71163          	bne	a4,a5,ffffffffc0202fee <pmm_init+0x9a2>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202910:	4681                	li	a3,0
ffffffffc0202912:	6605                	lui	a2,0x1
ffffffffc0202914:	85d2                	mv	a1,s4
ffffffffc0202916:	babff0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc020291a:	72051a63          	bnez	a0,ffffffffc020304e <pmm_init+0xa02>
    assert(page_ref(p1) == 2);
ffffffffc020291e:	000a2703          	lw	a4,0(s4)
ffffffffc0202922:	4789                	li	a5,2
ffffffffc0202924:	70f71563          	bne	a4,a5,ffffffffc020302e <pmm_init+0x9e2>
    assert(page_ref(p2) == 0);
ffffffffc0202928:	000c2783          	lw	a5,0(s8)
ffffffffc020292c:	1a079be3          	bnez	a5,ffffffffc02032e2 <pmm_init+0xc96>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202930:	6088                	ld	a0,0(s1)
ffffffffc0202932:	4601                	li	a2,0
ffffffffc0202934:	6585                	lui	a1,0x1
ffffffffc0202936:	d04ff0ef          	jal	ffffffffc0201e3a <get_pte>
ffffffffc020293a:	180504e3          	beqz	a0,ffffffffc02032c2 <pmm_init+0xc76>
    assert(pte2page(*ptep) == p1);
ffffffffc020293e:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202940:	00177793          	andi	a5,a4,1
ffffffffc0202944:	4a078163          	beqz	a5,ffffffffc0202de6 <pmm_init+0x79a>
    if (PPN(pa) >= npage)
ffffffffc0202948:	00093683          	ld	a3,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc020294c:	00271793          	slli	a5,a4,0x2
ffffffffc0202950:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202952:	48d7f863          	bgeu	a5,a3,ffffffffc0202de2 <pmm_init+0x796>
    return &pages[PPN(pa) - nbase];
ffffffffc0202956:	000b3683          	ld	a3,0(s6)
ffffffffc020295a:	fff80ab7          	lui	s5,0xfff80
ffffffffc020295e:	97d6                	add	a5,a5,s5
ffffffffc0202960:	079a                	slli	a5,a5,0x6
ffffffffc0202962:	97b6                	add	a5,a5,a3
ffffffffc0202964:	66fa1563          	bne	s4,a5,ffffffffc0202fce <pmm_init+0x982>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202968:	8b41                	andi	a4,a4,16
ffffffffc020296a:	64071263          	bnez	a4,ffffffffc0202fae <pmm_init+0x962>
    page_remove(boot_pgdir_va, 0x0);
ffffffffc020296e:	6088                	ld	a0,0(s1)
ffffffffc0202970:	4581                	li	a1,0
ffffffffc0202972:	c41ff0ef          	jal	ffffffffc02025b2 <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc0202976:	000a2c83          	lw	s9,0(s4)
ffffffffc020297a:	4785                	li	a5,1
ffffffffc020297c:	60fc9963          	bne	s9,a5,ffffffffc0202f8e <pmm_init+0x942>
    assert(page_ref(p2) == 0);
ffffffffc0202980:	000c2783          	lw	a5,0(s8)
ffffffffc0202984:	5e079563          	bnez	a5,ffffffffc0202f6e <pmm_init+0x922>
    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0202988:	6088                	ld	a0,0(s1)
ffffffffc020298a:	6585                	lui	a1,0x1
ffffffffc020298c:	c27ff0ef          	jal	ffffffffc02025b2 <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc0202990:	000a2783          	lw	a5,0(s4)
ffffffffc0202994:	5a079d63          	bnez	a5,ffffffffc0202f4e <pmm_init+0x902>
    assert(page_ref(p2) == 0);
ffffffffc0202998:	000c2783          	lw	a5,0(s8)
ffffffffc020299c:	58079963          	bnez	a5,ffffffffc0202f2e <pmm_init+0x8e2>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc02029a0:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc02029a4:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc02029a8:	000a3783          	ld	a5,0(s4)
ffffffffc02029ac:	078a                	slli	a5,a5,0x2
ffffffffc02029ae:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02029b0:	42e7f963          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    return &pages[PPN(pa) - nbase];
ffffffffc02029b4:	000b3503          	ld	a0,0(s6)
ffffffffc02029b8:	97d6                	add	a5,a5,s5
ffffffffc02029ba:	079a                	slli	a5,a5,0x6
    return page->ref;
ffffffffc02029bc:	00f506b3          	add	a3,a0,a5
ffffffffc02029c0:	4294                	lw	a3,0(a3)
ffffffffc02029c2:	45969a63          	bne	a3,s9,ffffffffc0202e16 <pmm_init+0x7ca>
    return page - pages + nbase;
ffffffffc02029c6:	8799                	srai	a5,a5,0x6
ffffffffc02029c8:	00080637          	lui	a2,0x80
ffffffffc02029cc:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc02029ce:	00c79693          	slli	a3,a5,0xc
    return KADDR(page2pa(page));
ffffffffc02029d2:	42e7f663          	bgeu	a5,a4,ffffffffc0202dfe <pmm_init+0x7b2>
    free_page(pde2page(pd0[0]));
ffffffffc02029d6:	0009b783          	ld	a5,0(s3)
ffffffffc02029da:	97b6                	add	a5,a5,a3
    return pa2page(PDE_ADDR(pde));
ffffffffc02029dc:	639c                	ld	a5,0(a5)
ffffffffc02029de:	078a                	slli	a5,a5,0x2
ffffffffc02029e0:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02029e2:	40e7f063          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    return &pages[PPN(pa) - nbase];
ffffffffc02029e6:	8f91                	sub	a5,a5,a2
ffffffffc02029e8:	079a                	slli	a5,a5,0x6
ffffffffc02029ea:	953e                	add	a0,a0,a5
ffffffffc02029ec:	100027f3          	csrr	a5,sstatus
ffffffffc02029f0:	8b89                	andi	a5,a5,2
ffffffffc02029f2:	30079763          	bnez	a5,ffffffffc0202d00 <pmm_init+0x6b4>
        pmm_manager->free_pages(base, n);
ffffffffc02029f6:	000bb783          	ld	a5,0(s7)
ffffffffc02029fa:	4585                	li	a1,1
ffffffffc02029fc:	739c                	ld	a5,32(a5)
ffffffffc02029fe:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202a00:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202a04:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202a08:	078a                	slli	a5,a5,0x2
ffffffffc0202a0a:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202a0c:	3ce7fb63          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    return &pages[PPN(pa) - nbase];
ffffffffc0202a10:	000b3503          	ld	a0,0(s6)
ffffffffc0202a14:	fff80737          	lui	a4,0xfff80
ffffffffc0202a18:	97ba                	add	a5,a5,a4
ffffffffc0202a1a:	079a                	slli	a5,a5,0x6
ffffffffc0202a1c:	953e                	add	a0,a0,a5
ffffffffc0202a1e:	100027f3          	csrr	a5,sstatus
ffffffffc0202a22:	8b89                	andi	a5,a5,2
ffffffffc0202a24:	2c079263          	bnez	a5,ffffffffc0202ce8 <pmm_init+0x69c>
ffffffffc0202a28:	000bb783          	ld	a5,0(s7)
ffffffffc0202a2c:	4585                	li	a1,1
ffffffffc0202a2e:	739c                	ld	a5,32(a5)
ffffffffc0202a30:	9782                	jalr	a5
    boot_pgdir_va[0] = 0;
ffffffffc0202a32:	609c                	ld	a5,0(s1)
ffffffffc0202a34:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd4fba0>
    asm volatile("sfence.vma");
ffffffffc0202a38:	12000073          	sfence.vma
ffffffffc0202a3c:	100027f3          	csrr	a5,sstatus
ffffffffc0202a40:	8b89                	andi	a5,a5,2
ffffffffc0202a42:	28079963          	bnez	a5,ffffffffc0202cd4 <pmm_init+0x688>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202a46:	000bb783          	ld	a5,0(s7)
ffffffffc0202a4a:	779c                	ld	a5,40(a5)
ffffffffc0202a4c:	9782                	jalr	a5
ffffffffc0202a4e:	8a2a                	mv	s4,a0
    assert(nr_free_store == nr_free_pages());
ffffffffc0202a50:	7d441963          	bne	s0,s4,ffffffffc0203222 <pmm_init+0xbd6>
    cprintf("check_pgdir() succeeded!\n");
ffffffffc0202a54:	00004517          	auipc	a0,0x4
ffffffffc0202a58:	3b450513          	addi	a0,a0,948 # ffffffffc0206e08 <etext+0x1172>
ffffffffc0202a5c:	f4cfd0ef          	jal	ffffffffc02001a8 <cprintf>
ffffffffc0202a60:	100027f3          	csrr	a5,sstatus
ffffffffc0202a64:	8b89                	andi	a5,a5,2
ffffffffc0202a66:	24079d63          	bnez	a5,ffffffffc0202cc0 <pmm_init+0x674>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202a6a:	000bb783          	ld	a5,0(s7)
ffffffffc0202a6e:	779c                	ld	a5,40(a5)
ffffffffc0202a70:	9782                	jalr	a5
ffffffffc0202a72:	8c2a                	mv	s8,a0
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202a74:	00093703          	ld	a4,0(s2)
ffffffffc0202a78:	c0200437          	lui	s0,0xc0200
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202a7c:	7a7d                	lui	s4,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202a7e:	00c71793          	slli	a5,a4,0xc
ffffffffc0202a82:	6a85                	lui	s5,0x1
ffffffffc0202a84:	02f47c63          	bgeu	s0,a5,ffffffffc0202abc <pmm_init+0x470>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202a88:	00c45793          	srli	a5,s0,0xc
ffffffffc0202a8c:	6088                	ld	a0,0(s1)
ffffffffc0202a8e:	32e7fd63          	bgeu	a5,a4,ffffffffc0202dc8 <pmm_init+0x77c>
ffffffffc0202a92:	0009b583          	ld	a1,0(s3)
ffffffffc0202a96:	4601                	li	a2,0
ffffffffc0202a98:	95a2                	add	a1,a1,s0
ffffffffc0202a9a:	ba0ff0ef          	jal	ffffffffc0201e3a <get_pte>
ffffffffc0202a9e:	30050563          	beqz	a0,ffffffffc0202da8 <pmm_init+0x75c>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202aa2:	611c                	ld	a5,0(a0)
ffffffffc0202aa4:	078a                	slli	a5,a5,0x2
ffffffffc0202aa6:	0147f7b3          	and	a5,a5,s4
ffffffffc0202aaa:	2c879f63          	bne	a5,s0,ffffffffc0202d88 <pmm_init+0x73c>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202aae:	00093703          	ld	a4,0(s2)
ffffffffc0202ab2:	9456                	add	s0,s0,s5
ffffffffc0202ab4:	00c71793          	slli	a5,a4,0xc
ffffffffc0202ab8:	fcf468e3          	bltu	s0,a5,ffffffffc0202a88 <pmm_init+0x43c>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0202abc:	609c                	ld	a5,0(s1)
ffffffffc0202abe:	639c                	ld	a5,0(a5)
ffffffffc0202ac0:	74079163          	bnez	a5,ffffffffc0203202 <pmm_init+0xbb6>
ffffffffc0202ac4:	100027f3          	csrr	a5,sstatus
ffffffffc0202ac8:	8b89                	andi	a5,a5,2
ffffffffc0202aca:	24079763          	bnez	a5,ffffffffc0202d18 <pmm_init+0x6cc>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202ace:	000bb783          	ld	a5,0(s7)
ffffffffc0202ad2:	4505                	li	a0,1
ffffffffc0202ad4:	6f9c                	ld	a5,24(a5)
ffffffffc0202ad6:	9782                	jalr	a5
ffffffffc0202ad8:	842a                	mv	s0,a0
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202ada:	6088                	ld	a0,0(s1)
ffffffffc0202adc:	4699                	li	a3,6
ffffffffc0202ade:	10000613          	li	a2,256
ffffffffc0202ae2:	85a2                	mv	a1,s0
ffffffffc0202ae4:	9ddff0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc0202ae8:	42051363          	bnez	a0,ffffffffc0202f0e <pmm_init+0x8c2>
    assert(page_ref(p) == 1);
ffffffffc0202aec:	4018                	lw	a4,0(s0)
ffffffffc0202aee:	4785                	li	a5,1
ffffffffc0202af0:	3ef71f63          	bne	a4,a5,ffffffffc0202eee <pmm_init+0x8a2>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202af4:	6088                	ld	a0,0(s1)
ffffffffc0202af6:	6605                	lui	a2,0x1
ffffffffc0202af8:	10060613          	addi	a2,a2,256 # 1100 <_binary_obj___user_softint_out_size-0x7898>
ffffffffc0202afc:	4699                	li	a3,6
ffffffffc0202afe:	85a2                	mv	a1,s0
ffffffffc0202b00:	9c1ff0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc0202b04:	3c051563          	bnez	a0,ffffffffc0202ece <pmm_init+0x882>
    assert(page_ref(p) == 2);
ffffffffc0202b08:	4018                	lw	a4,0(s0)
ffffffffc0202b0a:	4789                	li	a5,2
ffffffffc0202b0c:	3af71163          	bne	a4,a5,ffffffffc0202eae <pmm_init+0x862>
    strcpy((void *)0x100, str);
ffffffffc0202b10:	00004597          	auipc	a1,0x4
ffffffffc0202b14:	44058593          	addi	a1,a1,1088 # ffffffffc0206f50 <etext+0x12ba>
ffffffffc0202b18:	10000513          	li	a0,256
ffffffffc0202b1c:	0cc030ef          	jal	ffffffffc0205be8 <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202b20:	6585                	lui	a1,0x1
ffffffffc0202b22:	10058593          	addi	a1,a1,256 # 1100 <_binary_obj___user_softint_out_size-0x7898>
ffffffffc0202b26:	10000513          	li	a0,256
ffffffffc0202b2a:	0d0030ef          	jal	ffffffffc0205bfa <strcmp>
ffffffffc0202b2e:	36051063          	bnez	a0,ffffffffc0202e8e <pmm_init+0x842>
    return page - pages + nbase;
ffffffffc0202b32:	000b3683          	ld	a3,0(s6)
ffffffffc0202b36:	000807b7          	lui	a5,0x80
    return KADDR(page2pa(page));
ffffffffc0202b3a:	00093703          	ld	a4,0(s2)
    return page - pages + nbase;
ffffffffc0202b3e:	40d406b3          	sub	a3,s0,a3
ffffffffc0202b42:	8699                	srai	a3,a3,0x6
ffffffffc0202b44:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc0202b46:	00c69793          	slli	a5,a3,0xc
ffffffffc0202b4a:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202b4c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202b4e:	2ae7f863          	bgeu	a5,a4,ffffffffc0202dfe <pmm_init+0x7b2>
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202b52:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202b56:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202b5a:	97b6                	add	a5,a5,a3
ffffffffc0202b5c:	10078023          	sb	zero,256(a5) # 80100 <_binary_obj___user_matrix_out_size+0x75248>
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202b60:	052030ef          	jal	ffffffffc0205bb2 <strlen>
ffffffffc0202b64:	30051563          	bnez	a0,ffffffffc0202e6e <pmm_init+0x822>
    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202b68:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202b6c:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202b70:	000a3783          	ld	a5,0(s4) # fffffffffffff000 <end+0x3fd4fba0>
ffffffffc0202b74:	078a                	slli	a5,a5,0x2
ffffffffc0202b76:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202b78:	26e7f563          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    return page2ppn(page) << PGSHIFT;
ffffffffc0202b7c:	00c79693          	slli	a3,a5,0xc
    return KADDR(page2pa(page));
ffffffffc0202b80:	26e7ff63          	bgeu	a5,a4,ffffffffc0202dfe <pmm_init+0x7b2>
ffffffffc0202b84:	0009b783          	ld	a5,0(s3)
ffffffffc0202b88:	00f689b3          	add	s3,a3,a5
ffffffffc0202b8c:	100027f3          	csrr	a5,sstatus
ffffffffc0202b90:	8b89                	andi	a5,a5,2
ffffffffc0202b92:	1a079a63          	bnez	a5,ffffffffc0202d46 <pmm_init+0x6fa>
        pmm_manager->free_pages(base, n);
ffffffffc0202b96:	000bb783          	ld	a5,0(s7)
ffffffffc0202b9a:	8522                	mv	a0,s0
ffffffffc0202b9c:	4585                	li	a1,1
ffffffffc0202b9e:	739c                	ld	a5,32(a5)
ffffffffc0202ba0:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202ba2:	0009b783          	ld	a5,0(s3)
    if (PPN(pa) >= npage)
ffffffffc0202ba6:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202baa:	078a                	slli	a5,a5,0x2
ffffffffc0202bac:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202bae:	22e7fa63          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    return &pages[PPN(pa) - nbase];
ffffffffc0202bb2:	000b3503          	ld	a0,0(s6)
ffffffffc0202bb6:	fff80737          	lui	a4,0xfff80
ffffffffc0202bba:	97ba                	add	a5,a5,a4
ffffffffc0202bbc:	079a                	slli	a5,a5,0x6
ffffffffc0202bbe:	953e                	add	a0,a0,a5
ffffffffc0202bc0:	100027f3          	csrr	a5,sstatus
ffffffffc0202bc4:	8b89                	andi	a5,a5,2
ffffffffc0202bc6:	16079463          	bnez	a5,ffffffffc0202d2e <pmm_init+0x6e2>
ffffffffc0202bca:	000bb783          	ld	a5,0(s7)
ffffffffc0202bce:	4585                	li	a1,1
ffffffffc0202bd0:	739c                	ld	a5,32(a5)
ffffffffc0202bd2:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bd4:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202bd8:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bdc:	078a                	slli	a5,a5,0x2
ffffffffc0202bde:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202be0:	20e7f163          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    return &pages[PPN(pa) - nbase];
ffffffffc0202be4:	000b3503          	ld	a0,0(s6)
ffffffffc0202be8:	fff80737          	lui	a4,0xfff80
ffffffffc0202bec:	97ba                	add	a5,a5,a4
ffffffffc0202bee:	079a                	slli	a5,a5,0x6
ffffffffc0202bf0:	953e                	add	a0,a0,a5
ffffffffc0202bf2:	100027f3          	csrr	a5,sstatus
ffffffffc0202bf6:	8b89                	andi	a5,a5,2
ffffffffc0202bf8:	16079c63          	bnez	a5,ffffffffc0202d70 <pmm_init+0x724>
ffffffffc0202bfc:	000bb783          	ld	a5,0(s7)
ffffffffc0202c00:	4585                	li	a1,1
ffffffffc0202c02:	739c                	ld	a5,32(a5)
ffffffffc0202c04:	9782                	jalr	a5
    boot_pgdir_va[0] = 0;
ffffffffc0202c06:	609c                	ld	a5,0(s1)
ffffffffc0202c08:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0202c0c:	12000073          	sfence.vma
ffffffffc0202c10:	100027f3          	csrr	a5,sstatus
ffffffffc0202c14:	8b89                	andi	a5,a5,2
ffffffffc0202c16:	14079363          	bnez	a5,ffffffffc0202d5c <pmm_init+0x710>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202c1a:	000bb783          	ld	a5,0(s7)
ffffffffc0202c1e:	779c                	ld	a5,40(a5)
ffffffffc0202c20:	9782                	jalr	a5
ffffffffc0202c22:	842a                	mv	s0,a0
    assert(nr_free_store == nr_free_pages());
ffffffffc0202c24:	228c1563          	bne	s8,s0,ffffffffc0202e4e <pmm_init+0x802>
    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc0202c28:	00004517          	auipc	a0,0x4
ffffffffc0202c2c:	3a050513          	addi	a0,a0,928 # ffffffffc0206fc8 <etext+0x1332>
ffffffffc0202c30:	d78fd0ef          	jal	ffffffffc02001a8 <cprintf>
}
ffffffffc0202c34:	7406                	ld	s0,96(sp)
ffffffffc0202c36:	70a6                	ld	ra,104(sp)
ffffffffc0202c38:	64e6                	ld	s1,88(sp)
ffffffffc0202c3a:	6946                	ld	s2,80(sp)
ffffffffc0202c3c:	69a6                	ld	s3,72(sp)
ffffffffc0202c3e:	6a06                	ld	s4,64(sp)
ffffffffc0202c40:	7ae2                	ld	s5,56(sp)
ffffffffc0202c42:	7b42                	ld	s6,48(sp)
ffffffffc0202c44:	7ba2                	ld	s7,40(sp)
ffffffffc0202c46:	7c02                	ld	s8,32(sp)
ffffffffc0202c48:	6ce2                	ld	s9,24(sp)
ffffffffc0202c4a:	6d42                	ld	s10,16(sp)
ffffffffc0202c4c:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc0202c4e:	e0dfe06f          	j	ffffffffc0201a5a <kmalloc_init>
    uintptr_t top = base + size < limit ? base + size : limit;
ffffffffc0202c52:	84be                	mv	s1,a5
ffffffffc0202c54:	b4a5                	j	ffffffffc02026bc <pmm_init+0x70>
        intr_disable();
ffffffffc0202c56:	cd9fd0ef          	jal	ffffffffc020092e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202c5a:	000bb783          	ld	a5,0(s7)
ffffffffc0202c5e:	4505                	li	a0,1
ffffffffc0202c60:	6f9c                	ld	a5,24(a5)
ffffffffc0202c62:	9782                	jalr	a5
ffffffffc0202c64:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202c66:	cc3fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202c6a:	b6d1                	j	ffffffffc020282e <pmm_init+0x1e2>
        intr_disable();
ffffffffc0202c6c:	cc3fd0ef          	jal	ffffffffc020092e <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202c70:	000bb783          	ld	a5,0(s7)
ffffffffc0202c74:	779c                	ld	a5,40(a5)
ffffffffc0202c76:	9782                	jalr	a5
ffffffffc0202c78:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202c7a:	caffd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202c7e:	be8d                	j	ffffffffc02027f0 <pmm_init+0x1a4>
    if (PPN(pa) >= npage)
ffffffffc0202c80:	00093703          	ld	a4,0(s2)
ffffffffc0202c84:	00c45793          	srli	a5,s0,0xc
ffffffffc0202c88:	14e7fd63          	bgeu	a5,a4,ffffffffc0202de2 <pmm_init+0x796>
    pmm_manager->init_memmap(base, n);
ffffffffc0202c8c:	000bb703          	ld	a4,0(s7)
    return &pages[PPN(pa) - nbase];
ffffffffc0202c90:	000b3503          	ld	a0,0(s6)
ffffffffc0202c94:	fff806b7          	lui	a3,0xfff80
ffffffffc0202c98:	97b6                	add	a5,a5,a3
ffffffffc0202c9a:	6b18                	ld	a4,16(a4)
        init_memmap(pa2page(first), (top - first) / PGSIZE);
ffffffffc0202c9c:	408485b3          	sub	a1,s1,s0
ffffffffc0202ca0:	079a                	slli	a5,a5,0x6
    pmm_manager->init_memmap(base, n);
ffffffffc0202ca2:	81b1                	srli	a1,a1,0xc
ffffffffc0202ca4:	953e                	add	a0,a0,a5
ffffffffc0202ca6:	9702                	jalr	a4
}
ffffffffc0202ca8:	bce5                	j	ffffffffc02027a0 <pmm_init+0x154>
        intr_disable();
ffffffffc0202caa:	c85fd0ef          	jal	ffffffffc020092e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202cae:	000bb783          	ld	a5,0(s7)
ffffffffc0202cb2:	4505                	li	a0,1
ffffffffc0202cb4:	6f9c                	ld	a5,24(a5)
ffffffffc0202cb6:	9782                	jalr	a5
ffffffffc0202cb8:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202cba:	c6ffd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202cbe:	b901                	j	ffffffffc02028ce <pmm_init+0x282>
        intr_disable();
ffffffffc0202cc0:	c6ffd0ef          	jal	ffffffffc020092e <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202cc4:	000bb783          	ld	a5,0(s7)
ffffffffc0202cc8:	779c                	ld	a5,40(a5)
ffffffffc0202cca:	9782                	jalr	a5
ffffffffc0202ccc:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202cce:	c5bfd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202cd2:	b34d                	j	ffffffffc0202a74 <pmm_init+0x428>
        intr_disable();
ffffffffc0202cd4:	c5bfd0ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0202cd8:	000bb783          	ld	a5,0(s7)
ffffffffc0202cdc:	779c                	ld	a5,40(a5)
ffffffffc0202cde:	9782                	jalr	a5
ffffffffc0202ce0:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202ce2:	c47fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202ce6:	b3ad                	j	ffffffffc0202a50 <pmm_init+0x404>
ffffffffc0202ce8:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202cea:	c45fd0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202cee:	000bb783          	ld	a5,0(s7)
ffffffffc0202cf2:	6522                	ld	a0,8(sp)
ffffffffc0202cf4:	4585                	li	a1,1
ffffffffc0202cf6:	739c                	ld	a5,32(a5)
ffffffffc0202cf8:	9782                	jalr	a5
        intr_enable();
ffffffffc0202cfa:	c2ffd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202cfe:	bb15                	j	ffffffffc0202a32 <pmm_init+0x3e6>
ffffffffc0202d00:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202d02:	c2dfd0ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0202d06:	000bb783          	ld	a5,0(s7)
ffffffffc0202d0a:	6522                	ld	a0,8(sp)
ffffffffc0202d0c:	4585                	li	a1,1
ffffffffc0202d0e:	739c                	ld	a5,32(a5)
ffffffffc0202d10:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d12:	c17fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202d16:	b1ed                	j	ffffffffc0202a00 <pmm_init+0x3b4>
        intr_disable();
ffffffffc0202d18:	c17fd0ef          	jal	ffffffffc020092e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202d1c:	000bb783          	ld	a5,0(s7)
ffffffffc0202d20:	4505                	li	a0,1
ffffffffc0202d22:	6f9c                	ld	a5,24(a5)
ffffffffc0202d24:	9782                	jalr	a5
ffffffffc0202d26:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202d28:	c01fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202d2c:	b37d                	j	ffffffffc0202ada <pmm_init+0x48e>
ffffffffc0202d2e:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202d30:	bfffd0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202d34:	000bb783          	ld	a5,0(s7)
ffffffffc0202d38:	6522                	ld	a0,8(sp)
ffffffffc0202d3a:	4585                	li	a1,1
ffffffffc0202d3c:	739c                	ld	a5,32(a5)
ffffffffc0202d3e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d40:	be9fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202d44:	bd41                	j	ffffffffc0202bd4 <pmm_init+0x588>
        intr_disable();
ffffffffc0202d46:	be9fd0ef          	jal	ffffffffc020092e <intr_disable>
ffffffffc0202d4a:	000bb783          	ld	a5,0(s7)
ffffffffc0202d4e:	8522                	mv	a0,s0
ffffffffc0202d50:	4585                	li	a1,1
ffffffffc0202d52:	739c                	ld	a5,32(a5)
ffffffffc0202d54:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d56:	bd3fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202d5a:	b5a1                	j	ffffffffc0202ba2 <pmm_init+0x556>
        intr_disable();
ffffffffc0202d5c:	bd3fd0ef          	jal	ffffffffc020092e <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202d60:	000bb783          	ld	a5,0(s7)
ffffffffc0202d64:	779c                	ld	a5,40(a5)
ffffffffc0202d66:	9782                	jalr	a5
ffffffffc0202d68:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202d6a:	bbffd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202d6e:	bd5d                	j	ffffffffc0202c24 <pmm_init+0x5d8>
ffffffffc0202d70:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202d72:	bbdfd0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202d76:	000bb783          	ld	a5,0(s7)
ffffffffc0202d7a:	6522                	ld	a0,8(sp)
ffffffffc0202d7c:	4585                	li	a1,1
ffffffffc0202d7e:	739c                	ld	a5,32(a5)
ffffffffc0202d80:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d82:	ba7fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0202d86:	b541                	j	ffffffffc0202c06 <pmm_init+0x5ba>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202d88:	00004697          	auipc	a3,0x4
ffffffffc0202d8c:	0e068693          	addi	a3,a3,224 # ffffffffc0206e68 <etext+0x11d2>
ffffffffc0202d90:	00003617          	auipc	a2,0x3
ffffffffc0202d94:	70060613          	addi	a2,a2,1792 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202d98:	1f200593          	li	a1,498
ffffffffc0202d9c:	00004517          	auipc	a0,0x4
ffffffffc0202da0:	bdc50513          	addi	a0,a0,-1060 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202da4:	e96fd0ef          	jal	ffffffffc020043a <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202da8:	00004697          	auipc	a3,0x4
ffffffffc0202dac:	08068693          	addi	a3,a3,128 # ffffffffc0206e28 <etext+0x1192>
ffffffffc0202db0:	00003617          	auipc	a2,0x3
ffffffffc0202db4:	6e060613          	addi	a2,a2,1760 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202db8:	1f100593          	li	a1,497
ffffffffc0202dbc:	00004517          	auipc	a0,0x4
ffffffffc0202dc0:	bbc50513          	addi	a0,a0,-1092 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202dc4:	e76fd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0202dc8:	86a2                	mv	a3,s0
ffffffffc0202dca:	00004617          	auipc	a2,0x4
ffffffffc0202dce:	a8660613          	addi	a2,a2,-1402 # ffffffffc0206850 <etext+0xbba>
ffffffffc0202dd2:	1f100593          	li	a1,497
ffffffffc0202dd6:	00004517          	auipc	a0,0x4
ffffffffc0202dda:	ba250513          	addi	a0,a0,-1118 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202dde:	e5cfd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0202de2:	f85fe0ef          	jal	ffffffffc0201d66 <pa2page.part.0>
        panic("pte2page called with invalid pte");
ffffffffc0202de6:	00004617          	auipc	a2,0x4
ffffffffc0202dea:	de260613          	addi	a2,a2,-542 # ffffffffc0206bc8 <etext+0xf32>
ffffffffc0202dee:	07f00593          	li	a1,127
ffffffffc0202df2:	00004517          	auipc	a0,0x4
ffffffffc0202df6:	a8650513          	addi	a0,a0,-1402 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0202dfa:	e40fd0ef          	jal	ffffffffc020043a <__panic>
    return KADDR(page2pa(page));
ffffffffc0202dfe:	00004617          	auipc	a2,0x4
ffffffffc0202e02:	a5260613          	addi	a2,a2,-1454 # ffffffffc0206850 <etext+0xbba>
ffffffffc0202e06:	07100593          	li	a1,113
ffffffffc0202e0a:	00004517          	auipc	a0,0x4
ffffffffc0202e0e:	a6e50513          	addi	a0,a0,-1426 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0202e12:	e28fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202e16:	00004697          	auipc	a3,0x4
ffffffffc0202e1a:	f9a68693          	addi	a3,a3,-102 # ffffffffc0206db0 <etext+0x111a>
ffffffffc0202e1e:	00003617          	auipc	a2,0x3
ffffffffc0202e22:	67260613          	addi	a2,a2,1650 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202e26:	1da00593          	li	a1,474
ffffffffc0202e2a:	00004517          	auipc	a0,0x4
ffffffffc0202e2e:	b4e50513          	addi	a0,a0,-1202 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202e32:	e08fd0ef          	jal	ffffffffc020043a <__panic>
        panic("invalid DTB memory range");
ffffffffc0202e36:	00004617          	auipc	a2,0x4
ffffffffc0202e3a:	bb260613          	addi	a2,a2,-1102 # ffffffffc02069e8 <etext+0xd52>
ffffffffc0202e3e:	05f00593          	li	a1,95
ffffffffc0202e42:	00004517          	auipc	a0,0x4
ffffffffc0202e46:	b3650513          	addi	a0,a0,-1226 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202e4a:	df0fd0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0202e4e:	00004697          	auipc	a3,0x4
ffffffffc0202e52:	f9268693          	addi	a3,a3,-110 # ffffffffc0206de0 <etext+0x114a>
ffffffffc0202e56:	00003617          	auipc	a2,0x3
ffffffffc0202e5a:	63a60613          	addi	a2,a2,1594 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202e5e:	20c00593          	li	a1,524
ffffffffc0202e62:	00004517          	auipc	a0,0x4
ffffffffc0202e66:	b1650513          	addi	a0,a0,-1258 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202e6a:	dd0fd0ef          	jal	ffffffffc020043a <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202e6e:	00004697          	auipc	a3,0x4
ffffffffc0202e72:	13268693          	addi	a3,a3,306 # ffffffffc0206fa0 <etext+0x130a>
ffffffffc0202e76:	00003617          	auipc	a2,0x3
ffffffffc0202e7a:	61a60613          	addi	a2,a2,1562 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202e7e:	20300593          	li	a1,515
ffffffffc0202e82:	00004517          	auipc	a0,0x4
ffffffffc0202e86:	af650513          	addi	a0,a0,-1290 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202e8a:	db0fd0ef          	jal	ffffffffc020043a <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202e8e:	00004697          	auipc	a3,0x4
ffffffffc0202e92:	0da68693          	addi	a3,a3,218 # ffffffffc0206f68 <etext+0x12d2>
ffffffffc0202e96:	00003617          	auipc	a2,0x3
ffffffffc0202e9a:	5fa60613          	addi	a2,a2,1530 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202e9e:	20000593          	li	a1,512
ffffffffc0202ea2:	00004517          	auipc	a0,0x4
ffffffffc0202ea6:	ad650513          	addi	a0,a0,-1322 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202eaa:	d90fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p) == 2);
ffffffffc0202eae:	00004697          	auipc	a3,0x4
ffffffffc0202eb2:	08a68693          	addi	a3,a3,138 # ffffffffc0206f38 <etext+0x12a2>
ffffffffc0202eb6:	00003617          	auipc	a2,0x3
ffffffffc0202eba:	5da60613          	addi	a2,a2,1498 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202ebe:	1fc00593          	li	a1,508
ffffffffc0202ec2:	00004517          	auipc	a0,0x4
ffffffffc0202ec6:	ab650513          	addi	a0,a0,-1354 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202eca:	d70fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202ece:	00004697          	auipc	a3,0x4
ffffffffc0202ed2:	02268693          	addi	a3,a3,34 # ffffffffc0206ef0 <etext+0x125a>
ffffffffc0202ed6:	00003617          	auipc	a2,0x3
ffffffffc0202eda:	5ba60613          	addi	a2,a2,1466 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202ede:	1fb00593          	li	a1,507
ffffffffc0202ee2:	00004517          	auipc	a0,0x4
ffffffffc0202ee6:	a9650513          	addi	a0,a0,-1386 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202eea:	d50fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p) == 1);
ffffffffc0202eee:	00004697          	auipc	a3,0x4
ffffffffc0202ef2:	fea68693          	addi	a3,a3,-22 # ffffffffc0206ed8 <etext+0x1242>
ffffffffc0202ef6:	00003617          	auipc	a2,0x3
ffffffffc0202efa:	59a60613          	addi	a2,a2,1434 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202efe:	1fa00593          	li	a1,506
ffffffffc0202f02:	00004517          	auipc	a0,0x4
ffffffffc0202f06:	a7650513          	addi	a0,a0,-1418 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202f0a:	d30fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202f0e:	00004697          	auipc	a3,0x4
ffffffffc0202f12:	f8a68693          	addi	a3,a3,-118 # ffffffffc0206e98 <etext+0x1202>
ffffffffc0202f16:	00003617          	auipc	a2,0x3
ffffffffc0202f1a:	57a60613          	addi	a2,a2,1402 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202f1e:	1f900593          	li	a1,505
ffffffffc0202f22:	00004517          	auipc	a0,0x4
ffffffffc0202f26:	a5650513          	addi	a0,a0,-1450 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202f2a:	d10fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0202f2e:	00004697          	auipc	a3,0x4
ffffffffc0202f32:	e3a68693          	addi	a3,a3,-454 # ffffffffc0206d68 <etext+0x10d2>
ffffffffc0202f36:	00003617          	auipc	a2,0x3
ffffffffc0202f3a:	55a60613          	addi	a2,a2,1370 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202f3e:	1d800593          	li	a1,472
ffffffffc0202f42:	00004517          	auipc	a0,0x4
ffffffffc0202f46:	a3650513          	addi	a0,a0,-1482 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202f4a:	cf0fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 0);
ffffffffc0202f4e:	00004697          	auipc	a3,0x4
ffffffffc0202f52:	e4a68693          	addi	a3,a3,-438 # ffffffffc0206d98 <etext+0x1102>
ffffffffc0202f56:	00003617          	auipc	a2,0x3
ffffffffc0202f5a:	53a60613          	addi	a2,a2,1338 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202f5e:	1d700593          	li	a1,471
ffffffffc0202f62:	00004517          	auipc	a0,0x4
ffffffffc0202f66:	a1650513          	addi	a0,a0,-1514 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202f6a:	cd0fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0202f6e:	00004697          	auipc	a3,0x4
ffffffffc0202f72:	dfa68693          	addi	a3,a3,-518 # ffffffffc0206d68 <etext+0x10d2>
ffffffffc0202f76:	00003617          	auipc	a2,0x3
ffffffffc0202f7a:	51a60613          	addi	a2,a2,1306 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202f7e:	1d400593          	li	a1,468
ffffffffc0202f82:	00004517          	auipc	a0,0x4
ffffffffc0202f86:	9f650513          	addi	a0,a0,-1546 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202f8a:	cb0fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0202f8e:	00004697          	auipc	a3,0x4
ffffffffc0202f92:	c7a68693          	addi	a3,a3,-902 # ffffffffc0206c08 <etext+0xf72>
ffffffffc0202f96:	00003617          	auipc	a2,0x3
ffffffffc0202f9a:	4fa60613          	addi	a2,a2,1274 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202f9e:	1d300593          	li	a1,467
ffffffffc0202fa2:	00004517          	auipc	a0,0x4
ffffffffc0202fa6:	9d650513          	addi	a0,a0,-1578 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202faa:	c90fd0ef          	jal	ffffffffc020043a <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202fae:	00004697          	auipc	a3,0x4
ffffffffc0202fb2:	dd268693          	addi	a3,a3,-558 # ffffffffc0206d80 <etext+0x10ea>
ffffffffc0202fb6:	00003617          	auipc	a2,0x3
ffffffffc0202fba:	4da60613          	addi	a2,a2,1242 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202fbe:	1d000593          	li	a1,464
ffffffffc0202fc2:	00004517          	auipc	a0,0x4
ffffffffc0202fc6:	9b650513          	addi	a0,a0,-1610 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202fca:	c70fd0ef          	jal	ffffffffc020043a <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0202fce:	00004697          	auipc	a3,0x4
ffffffffc0202fd2:	c2268693          	addi	a3,a3,-990 # ffffffffc0206bf0 <etext+0xf5a>
ffffffffc0202fd6:	00003617          	auipc	a2,0x3
ffffffffc0202fda:	4ba60613          	addi	a2,a2,1210 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202fde:	1cf00593          	li	a1,463
ffffffffc0202fe2:	00004517          	auipc	a0,0x4
ffffffffc0202fe6:	99650513          	addi	a0,a0,-1642 # ffffffffc0206978 <etext+0xce2>
ffffffffc0202fea:	c50fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 1);
ffffffffc0202fee:	00004697          	auipc	a3,0x4
ffffffffc0202ff2:	d1a68693          	addi	a3,a3,-742 # ffffffffc0206d08 <etext+0x1072>
ffffffffc0202ff6:	00003617          	auipc	a2,0x3
ffffffffc0202ffa:	49a60613          	addi	a2,a2,1178 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0202ffe:	1c900593          	li	a1,457
ffffffffc0203002:	00004517          	auipc	a0,0x4
ffffffffc0203006:	97650513          	addi	a0,a0,-1674 # ffffffffc0206978 <etext+0xce2>
ffffffffc020300a:	c30fd0ef          	jal	ffffffffc020043a <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc020300e:	00004697          	auipc	a3,0x4
ffffffffc0203012:	cda68693          	addi	a3,a3,-806 # ffffffffc0206ce8 <etext+0x1052>
ffffffffc0203016:	00003617          	auipc	a2,0x3
ffffffffc020301a:	47a60613          	addi	a2,a2,1146 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020301e:	1c800593          	li	a1,456
ffffffffc0203022:	00004517          	auipc	a0,0x4
ffffffffc0203026:	95650513          	addi	a0,a0,-1706 # ffffffffc0206978 <etext+0xce2>
ffffffffc020302a:	c10fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 2);
ffffffffc020302e:	00004697          	auipc	a3,0x4
ffffffffc0203032:	d2268693          	addi	a3,a3,-734 # ffffffffc0206d50 <etext+0x10ba>
ffffffffc0203036:	00003617          	auipc	a2,0x3
ffffffffc020303a:	45a60613          	addi	a2,a2,1114 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020303e:	1cc00593          	li	a1,460
ffffffffc0203042:	00004517          	auipc	a0,0x4
ffffffffc0203046:	93650513          	addi	a0,a0,-1738 # ffffffffc0206978 <etext+0xce2>
ffffffffc020304a:	bf0fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc020304e:	00004697          	auipc	a3,0x4
ffffffffc0203052:	cd268693          	addi	a3,a3,-814 # ffffffffc0206d20 <etext+0x108a>
ffffffffc0203056:	00003617          	auipc	a2,0x3
ffffffffc020305a:	43a60613          	addi	a2,a2,1082 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020305e:	1cb00593          	li	a1,459
ffffffffc0203062:	00004517          	auipc	a0,0x4
ffffffffc0203066:	91650513          	addi	a0,a0,-1770 # ffffffffc0206978 <etext+0xce2>
ffffffffc020306a:	bd0fd0ef          	jal	ffffffffc020043a <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc020306e:	86d6                	mv	a3,s5
ffffffffc0203070:	00003617          	auipc	a2,0x3
ffffffffc0203074:	7e060613          	addi	a2,a2,2016 # ffffffffc0206850 <etext+0xbba>
ffffffffc0203078:	1c000593          	li	a1,448
ffffffffc020307c:	00004517          	auipc	a0,0x4
ffffffffc0203080:	8fc50513          	addi	a0,a0,-1796 # ffffffffc0206978 <etext+0xce2>
ffffffffc0203084:	bb6fd0ef          	jal	ffffffffc020043a <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0203088:	00003617          	auipc	a2,0x3
ffffffffc020308c:	7c860613          	addi	a2,a2,1992 # ffffffffc0206850 <etext+0xbba>
ffffffffc0203090:	1bf00593          	li	a1,447
ffffffffc0203094:	00004517          	auipc	a0,0x4
ffffffffc0203098:	8e450513          	addi	a0,a0,-1820 # ffffffffc0206978 <etext+0xce2>
ffffffffc020309c:	b9efd0ef          	jal	ffffffffc020043a <__panic>
    assert(*ptep & PTE_W);
ffffffffc02030a0:	00004697          	auipc	a3,0x4
ffffffffc02030a4:	c3868693          	addi	a3,a3,-968 # ffffffffc0206cd8 <etext+0x1042>
ffffffffc02030a8:	00003617          	auipc	a2,0x3
ffffffffc02030ac:	3e860613          	addi	a2,a2,1000 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02030b0:	1c700593          	li	a1,455
ffffffffc02030b4:	00004517          	auipc	a0,0x4
ffffffffc02030b8:	8c450513          	addi	a0,a0,-1852 # ffffffffc0206978 <etext+0xce2>
ffffffffc02030bc:	b7efd0ef          	jal	ffffffffc020043a <__panic>
    assert(*ptep & PTE_U);
ffffffffc02030c0:	00004697          	auipc	a3,0x4
ffffffffc02030c4:	c0868693          	addi	a3,a3,-1016 # ffffffffc0206cc8 <etext+0x1032>
ffffffffc02030c8:	00003617          	auipc	a2,0x3
ffffffffc02030cc:	3c860613          	addi	a2,a2,968 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02030d0:	1c600593          	li	a1,454
ffffffffc02030d4:	00004517          	auipc	a0,0x4
ffffffffc02030d8:	8a450513          	addi	a0,a0,-1884 # ffffffffc0206978 <etext+0xce2>
ffffffffc02030dc:	b5efd0ef          	jal	ffffffffc020043a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02030e0:	00004697          	auipc	a3,0x4
ffffffffc02030e4:	bb068693          	addi	a3,a3,-1104 # ffffffffc0206c90 <etext+0xffa>
ffffffffc02030e8:	00003617          	auipc	a2,0x3
ffffffffc02030ec:	3a860613          	addi	a2,a2,936 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02030f0:	1c500593          	li	a1,453
ffffffffc02030f4:	00004517          	auipc	a0,0x4
ffffffffc02030f8:	88450513          	addi	a0,a0,-1916 # ffffffffc0206978 <etext+0xce2>
ffffffffc02030fc:	b3efd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0203100:	00004697          	auipc	a3,0x4
ffffffffc0203104:	b5068693          	addi	a3,a3,-1200 # ffffffffc0206c50 <etext+0xfba>
ffffffffc0203108:	00003617          	auipc	a2,0x3
ffffffffc020310c:	38860613          	addi	a2,a2,904 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203110:	1c400593          	li	a1,452
ffffffffc0203114:	00004517          	auipc	a0,0x4
ffffffffc0203118:	86450513          	addi	a0,a0,-1948 # ffffffffc0206978 <etext+0xce2>
ffffffffc020311c:	b1efd0ef          	jal	ffffffffc020043a <__panic>
        panic("insufficient memory for Page descriptors");
ffffffffc0203120:	00004617          	auipc	a2,0x4
ffffffffc0203124:	90860613          	addi	a2,a2,-1784 # ffffffffc0206a28 <etext+0xd92>
ffffffffc0203128:	06d00593          	li	a1,109
ffffffffc020312c:	00004517          	auipc	a0,0x4
ffffffffc0203130:	84c50513          	addi	a0,a0,-1972 # ffffffffc0206978 <etext+0xce2>
ffffffffc0203134:	b06fd0ef          	jal	ffffffffc020043a <__panic>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0203138:	00004697          	auipc	a3,0x4
ffffffffc020313c:	ae868693          	addi	a3,a3,-1304 # ffffffffc0206c20 <etext+0xf8a>
ffffffffc0203140:	00003617          	auipc	a2,0x3
ffffffffc0203144:	35060613          	addi	a2,a2,848 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203148:	1c100593          	li	a1,449
ffffffffc020314c:	00004517          	auipc	a0,0x4
ffffffffc0203150:	82c50513          	addi	a0,a0,-2004 # ffffffffc0206978 <etext+0xce2>
ffffffffc0203154:	ae6fd0ef          	jal	ffffffffc020043a <__panic>
    uintptr_t metadata = PADDR(pages);
ffffffffc0203158:	86e2                	mv	a3,s8
ffffffffc020315a:	00003617          	auipc	a2,0x3
ffffffffc020315e:	79e60613          	addi	a2,a2,1950 # ffffffffc02068f8 <etext+0xc62>
ffffffffc0203162:	06a00593          	li	a1,106
ffffffffc0203166:	00004517          	auipc	a0,0x4
ffffffffc020316a:	81250513          	addi	a0,a0,-2030 # ffffffffc0206978 <etext+0xce2>
ffffffffc020316e:	accfd0ef          	jal	ffffffffc020043a <__panic>
        panic("memory does not cover kernel");
ffffffffc0203172:	00004617          	auipc	a2,0x4
ffffffffc0203176:	89660613          	addi	a2,a2,-1898 # ffffffffc0206a08 <etext+0xd72>
ffffffffc020317a:	06500593          	li	a1,101
ffffffffc020317e:	00003517          	auipc	a0,0x3
ffffffffc0203182:	7fa50513          	addi	a0,a0,2042 # ffffffffc0206978 <etext+0xce2>
ffffffffc0203186:	ab4fd0ef          	jal	ffffffffc020043a <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc020318a:	00004697          	auipc	a3,0x4
ffffffffc020318e:	9ae68693          	addi	a3,a3,-1618 # ffffffffc0206b38 <etext+0xea2>
ffffffffc0203192:	00003617          	auipc	a2,0x3
ffffffffc0203196:	2fe60613          	addi	a2,a2,766 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020319a:	1b400593          	li	a1,436
ffffffffc020319e:	00003517          	auipc	a0,0x3
ffffffffc02031a2:	7da50513          	addi	a0,a0,2010 # ffffffffc0206978 <etext+0xce2>
ffffffffc02031a6:	a94fd0ef          	jal	ffffffffc020043a <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc02031aa:	00003617          	auipc	a2,0x3
ffffffffc02031ae:	74e60613          	addi	a2,a2,1870 # ffffffffc02068f8 <etext+0xc62>
ffffffffc02031b2:	0b900593          	li	a1,185
ffffffffc02031b6:	00003517          	auipc	a0,0x3
ffffffffc02031ba:	7c250513          	addi	a0,a0,1986 # ffffffffc0206978 <etext+0xce2>
ffffffffc02031be:	a7cfd0ef          	jal	ffffffffc020043a <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc02031c2:	00004697          	auipc	a3,0x4
ffffffffc02031c6:	93668693          	addi	a3,a3,-1738 # ffffffffc0206af8 <etext+0xe62>
ffffffffc02031ca:	00003617          	auipc	a2,0x3
ffffffffc02031ce:	2c660613          	addi	a2,a2,710 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02031d2:	1b300593          	li	a1,435
ffffffffc02031d6:	00003517          	auipc	a0,0x3
ffffffffc02031da:	7a250513          	addi	a0,a0,1954 # ffffffffc0206978 <etext+0xce2>
ffffffffc02031de:	a5cfd0ef          	jal	ffffffffc020043a <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02031e2:	00004697          	auipc	a3,0x4
ffffffffc02031e6:	8f668693          	addi	a3,a3,-1802 # ffffffffc0206ad8 <etext+0xe42>
ffffffffc02031ea:	00003617          	auipc	a2,0x3
ffffffffc02031ee:	2a660613          	addi	a2,a2,678 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02031f2:	1b200593          	li	a1,434
ffffffffc02031f6:	00003517          	auipc	a0,0x3
ffffffffc02031fa:	78250513          	addi	a0,a0,1922 # ffffffffc0206978 <etext+0xce2>
ffffffffc02031fe:	a3cfd0ef          	jal	ffffffffc020043a <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0203202:	00004697          	auipc	a3,0x4
ffffffffc0203206:	c7e68693          	addi	a3,a3,-898 # ffffffffc0206e80 <etext+0x11ea>
ffffffffc020320a:	00003617          	auipc	a2,0x3
ffffffffc020320e:	28660613          	addi	a2,a2,646 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203212:	1f500593          	li	a1,501
ffffffffc0203216:	00003517          	auipc	a0,0x3
ffffffffc020321a:	76250513          	addi	a0,a0,1890 # ffffffffc0206978 <etext+0xce2>
ffffffffc020321e:	a1cfd0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203222:	00004697          	auipc	a3,0x4
ffffffffc0203226:	bbe68693          	addi	a3,a3,-1090 # ffffffffc0206de0 <etext+0x114a>
ffffffffc020322a:	00003617          	auipc	a2,0x3
ffffffffc020322e:	26660613          	addi	a2,a2,614 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203232:	1e200593          	li	a1,482
ffffffffc0203236:	00003517          	auipc	a0,0x3
ffffffffc020323a:	74250513          	addi	a0,a0,1858 # ffffffffc0206978 <etext+0xce2>
ffffffffc020323e:	9fcfd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0203242:	00004697          	auipc	a3,0x4
ffffffffc0203246:	9c668693          	addi	a3,a3,-1594 # ffffffffc0206c08 <etext+0xf72>
ffffffffc020324a:	00003617          	auipc	a2,0x3
ffffffffc020324e:	24660613          	addi	a2,a2,582 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203252:	1bd00593          	li	a1,445
ffffffffc0203256:	00003517          	auipc	a0,0x3
ffffffffc020325a:	72250513          	addi	a0,a0,1826 # ffffffffc0206978 <etext+0xce2>
ffffffffc020325e:	9dcfd0ef          	jal	ffffffffc020043a <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0203262:	00004697          	auipc	a3,0x4
ffffffffc0203266:	98e68693          	addi	a3,a3,-1650 # ffffffffc0206bf0 <etext+0xf5a>
ffffffffc020326a:	00003617          	auipc	a2,0x3
ffffffffc020326e:	22660613          	addi	a2,a2,550 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203272:	1bc00593          	li	a1,444
ffffffffc0203276:	00003517          	auipc	a0,0x3
ffffffffc020327a:	70250513          	addi	a0,a0,1794 # ffffffffc0206978 <etext+0xce2>
ffffffffc020327e:	9bcfd0ef          	jal	ffffffffc020043a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0203282:	00004697          	auipc	a3,0x4
ffffffffc0203286:	91668693          	addi	a3,a3,-1770 # ffffffffc0206b98 <etext+0xf02>
ffffffffc020328a:	00003617          	auipc	a2,0x3
ffffffffc020328e:	20660613          	addi	a2,a2,518 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203292:	1bb00593          	li	a1,443
ffffffffc0203296:	00003517          	auipc	a0,0x3
ffffffffc020329a:	6e250513          	addi	a0,a0,1762 # ffffffffc0206978 <etext+0xce2>
ffffffffc020329e:	99cfd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc02032a2:	00004697          	auipc	a3,0x4
ffffffffc02032a6:	8c668693          	addi	a3,a3,-1850 # ffffffffc0206b68 <etext+0xed2>
ffffffffc02032aa:	00003617          	auipc	a2,0x3
ffffffffc02032ae:	1e660613          	addi	a2,a2,486 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02032b2:	1b800593          	li	a1,440
ffffffffc02032b6:	00003517          	auipc	a0,0x3
ffffffffc02032ba:	6c250513          	addi	a0,a0,1730 # ffffffffc0206978 <etext+0xce2>
ffffffffc02032be:	97cfd0ef          	jal	ffffffffc020043a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02032c2:	00004697          	auipc	a3,0x4
ffffffffc02032c6:	9ce68693          	addi	a3,a3,-1586 # ffffffffc0206c90 <etext+0xffa>
ffffffffc02032ca:	00003617          	auipc	a2,0x3
ffffffffc02032ce:	1c660613          	addi	a2,a2,454 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02032d2:	1ce00593          	li	a1,462
ffffffffc02032d6:	00003517          	auipc	a0,0x3
ffffffffc02032da:	6a250513          	addi	a0,a0,1698 # ffffffffc0206978 <etext+0xce2>
ffffffffc02032de:	95cfd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02032e2:	00004697          	auipc	a3,0x4
ffffffffc02032e6:	a8668693          	addi	a3,a3,-1402 # ffffffffc0206d68 <etext+0x10d2>
ffffffffc02032ea:	00003617          	auipc	a2,0x3
ffffffffc02032ee:	1a660613          	addi	a2,a2,422 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02032f2:	1cd00593          	li	a1,461
ffffffffc02032f6:	00003517          	auipc	a0,0x3
ffffffffc02032fa:	68250513          	addi	a0,a0,1666 # ffffffffc0206978 <etext+0xce2>
ffffffffc02032fe:	93cfd0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203302 <pgdir_alloc_page>:
{
ffffffffc0203302:	7179                	addi	sp,sp,-48
ffffffffc0203304:	ec26                	sd	s1,24(sp)
ffffffffc0203306:	e44e                	sd	s3,8(sp)
ffffffffc0203308:	e052                	sd	s4,0(sp)
ffffffffc020330a:	f406                	sd	ra,40(sp)
ffffffffc020330c:	f022                	sd	s0,32(sp)
ffffffffc020330e:	e84a                	sd	s2,16(sp)
ffffffffc0203310:	8a2a                	mv	s4,a0
ffffffffc0203312:	84ae                	mv	s1,a1
ffffffffc0203314:	89b2                	mv	s3,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203316:	100027f3          	csrr	a5,sstatus
ffffffffc020331a:	8b89                	andi	a5,a5,2
ffffffffc020331c:	efa5                	bnez	a5,ffffffffc0203394 <pgdir_alloc_page+0x92>
        page = pmm_manager->alloc_pages(n);
ffffffffc020331e:	000ac917          	auipc	s2,0xac
ffffffffc0203322:	0e290913          	addi	s2,s2,226 # ffffffffc02af400 <pmm_manager>
ffffffffc0203326:	00093783          	ld	a5,0(s2)
ffffffffc020332a:	4505                	li	a0,1
ffffffffc020332c:	6f9c                	ld	a5,24(a5)
ffffffffc020332e:	9782                	jalr	a5
ffffffffc0203330:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc0203332:	c439                	beqz	s0,ffffffffc0203380 <pgdir_alloc_page+0x7e>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc0203334:	86ce                	mv	a3,s3
ffffffffc0203336:	8552                	mv	a0,s4
ffffffffc0203338:	8626                	mv	a2,s1
ffffffffc020333a:	85a2                	mv	a1,s0
ffffffffc020333c:	984ff0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc0203340:	e515                	bnez	a0,ffffffffc020336c <pgdir_alloc_page+0x6a>
        assert(page_ref(page) == 1);
ffffffffc0203342:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc0203344:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc0203346:	4785                	li	a5,1
ffffffffc0203348:	02f70d63          	beq	a4,a5,ffffffffc0203382 <pgdir_alloc_page+0x80>
ffffffffc020334c:	00004697          	auipc	a3,0x4
ffffffffc0203350:	c9c68693          	addi	a3,a3,-868 # ffffffffc0206fe8 <etext+0x1352>
ffffffffc0203354:	00003617          	auipc	a2,0x3
ffffffffc0203358:	13c60613          	addi	a2,a2,316 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020335c:	19900593          	li	a1,409
ffffffffc0203360:	00003517          	auipc	a0,0x3
ffffffffc0203364:	61850513          	addi	a0,a0,1560 # ffffffffc0206978 <etext+0xce2>
ffffffffc0203368:	8d2fd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc020336c:	100027f3          	csrr	a5,sstatus
ffffffffc0203370:	8b89                	andi	a5,a5,2
ffffffffc0203372:	e3a1                	bnez	a5,ffffffffc02033b2 <pgdir_alloc_page+0xb0>
        pmm_manager->free_pages(base, n);
ffffffffc0203374:	00093783          	ld	a5,0(s2)
ffffffffc0203378:	8522                	mv	a0,s0
ffffffffc020337a:	4585                	li	a1,1
ffffffffc020337c:	739c                	ld	a5,32(a5)
ffffffffc020337e:	9782                	jalr	a5
            return NULL;
ffffffffc0203380:	4401                	li	s0,0
}
ffffffffc0203382:	70a2                	ld	ra,40(sp)
ffffffffc0203384:	8522                	mv	a0,s0
ffffffffc0203386:	7402                	ld	s0,32(sp)
ffffffffc0203388:	64e2                	ld	s1,24(sp)
ffffffffc020338a:	6942                	ld	s2,16(sp)
ffffffffc020338c:	69a2                	ld	s3,8(sp)
ffffffffc020338e:	6a02                	ld	s4,0(sp)
ffffffffc0203390:	6145                	addi	sp,sp,48
ffffffffc0203392:	8082                	ret
        intr_disable();
ffffffffc0203394:	d9afd0ef          	jal	ffffffffc020092e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203398:	000ac917          	auipc	s2,0xac
ffffffffc020339c:	06890913          	addi	s2,s2,104 # ffffffffc02af400 <pmm_manager>
ffffffffc02033a0:	00093783          	ld	a5,0(s2)
ffffffffc02033a4:	4505                	li	a0,1
ffffffffc02033a6:	6f9c                	ld	a5,24(a5)
ffffffffc02033a8:	9782                	jalr	a5
ffffffffc02033aa:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02033ac:	d7cfd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc02033b0:	b749                	j	ffffffffc0203332 <pgdir_alloc_page+0x30>
        intr_disable();
ffffffffc02033b2:	d7cfd0ef          	jal	ffffffffc020092e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02033b6:	00093783          	ld	a5,0(s2)
ffffffffc02033ba:	8522                	mv	a0,s0
ffffffffc02033bc:	4585                	li	a1,1
ffffffffc02033be:	739c                	ld	a5,32(a5)
ffffffffc02033c0:	9782                	jalr	a5
        intr_enable();
ffffffffc02033c2:	d66fd0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc02033c6:	bf6d                	j	ffffffffc0203380 <pgdir_alloc_page+0x7e>

ffffffffc02033c8 <print_pgdir>:

void print_pgdir(void) {
ffffffffc02033c8:	1141                	addi	sp,sp,-16
ffffffffc02033ca:	e406                	sd	ra,8(sp)
ffffffffc02033cc:	e022                	sd	s0,0(sp)
    uintptr_t satp = read_csr(satp);
ffffffffc02033ce:	180025f3          	csrr	a1,satp
    uintptr_t pa = (satp & (((uintptr_t)1 << 44) - 1)) << PGSHIFT;
ffffffffc02033d2:	fff007b7          	lui	a5,0xfff00
ffffffffc02033d6:	83a1                	srli	a5,a5,0x8
ffffffffc02033d8:	00c59413          	slli	s0,a1,0xc
    cprintf("Sv39 page table: satp=0x%016lx\n", satp);
ffffffffc02033dc:	00004517          	auipc	a0,0x4
ffffffffc02033e0:	c2450513          	addi	a0,a0,-988 # ffffffffc0207000 <etext+0x136a>
    uintptr_t pa = (satp & (((uintptr_t)1 << 44) - 1)) << PGSHIFT;
ffffffffc02033e4:	8c7d                	and	s0,s0,a5
    cprintf("Sv39 page table: satp=0x%016lx\n", satp);
ffffffffc02033e6:	dc3fc0ef          	jal	ffffffffc02001a8 <cprintf>
    print_sv39(KADDR(pa), 2, 0);
ffffffffc02033ea:	000ac717          	auipc	a4,0xac
ffffffffc02033ee:	03673703          	ld	a4,54(a4) # ffffffffc02af420 <npage>
ffffffffc02033f2:	00c45793          	srli	a5,s0,0xc
ffffffffc02033f6:	00e7fe63          	bgeu	a5,a4,ffffffffc0203412 <print_pgdir+0x4a>
ffffffffc02033fa:	000ac517          	auipc	a0,0xac
ffffffffc02033fe:	01e53503          	ld	a0,30(a0) # ffffffffc02af418 <va_pa_offset>
}
ffffffffc0203402:	60a2                	ld	ra,8(sp)
    print_sv39(KADDR(pa), 2, 0);
ffffffffc0203404:	4601                	li	a2,0
ffffffffc0203406:	9522                	add	a0,a0,s0
}
ffffffffc0203408:	6402                	ld	s0,0(sp)
    print_sv39(KADDR(pa), 2, 0);
ffffffffc020340a:	4589                	li	a1,2
}
ffffffffc020340c:	0141                	addi	sp,sp,16
    print_sv39(KADDR(pa), 2, 0);
ffffffffc020340e:	82bfe06f          	j	ffffffffc0201c38 <print_sv39>
ffffffffc0203412:	86a2                	mv	a3,s0
ffffffffc0203414:	00003617          	auipc	a2,0x3
ffffffffc0203418:	43c60613          	addi	a2,a2,1084 # ffffffffc0206850 <etext+0xbba>
ffffffffc020341c:	22700593          	li	a1,551
ffffffffc0203420:	00003517          	auipc	a0,0x3
ffffffffc0203424:	55850513          	addi	a0,a0,1368 # ffffffffc0206978 <etext+0xce2>
ffffffffc0203428:	812fd0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020342c <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc020342c:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc020342e:	00004697          	auipc	a3,0x4
ffffffffc0203432:	bf268693          	addi	a3,a3,-1038 # ffffffffc0207020 <etext+0x138a>
ffffffffc0203436:	00003617          	auipc	a2,0x3
ffffffffc020343a:	05a60613          	addi	a2,a2,90 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020343e:	07400593          	li	a1,116
ffffffffc0203442:	00004517          	auipc	a0,0x4
ffffffffc0203446:	bfe50513          	addi	a0,a0,-1026 # ffffffffc0207040 <etext+0x13aa>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc020344a:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc020344c:	feffc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203450 <mm_create>:
{
ffffffffc0203450:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203452:	04000513          	li	a0,64
{
ffffffffc0203456:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203458:	e26fe0ef          	jal	ffffffffc0201a7e <kmalloc>
    if (mm != NULL)
ffffffffc020345c:	cd19                	beqz	a0,ffffffffc020347a <mm_create+0x2a>
ffffffffc020345e:	e508                	sd	a0,8(a0)
ffffffffc0203460:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203462:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203466:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc020346a:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc020346e:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc0203472:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc0203476:	02053c23          	sd	zero,56(a0)
}
ffffffffc020347a:	60a2                	ld	ra,8(sp)
ffffffffc020347c:	0141                	addi	sp,sp,16
ffffffffc020347e:	8082                	ret

ffffffffc0203480 <find_vma>:
{
ffffffffc0203480:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc0203482:	c505                	beqz	a0,ffffffffc02034aa <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc0203484:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203486:	c501                	beqz	a0,ffffffffc020348e <find_vma+0xe>
ffffffffc0203488:	651c                	ld	a5,8(a0)
ffffffffc020348a:	02f5f263          	bgeu	a1,a5,ffffffffc02034ae <find_vma+0x2e>
    return listelm->next;
ffffffffc020348e:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc0203490:	00f68d63          	beq	a3,a5,ffffffffc02034aa <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0203494:	fe87b703          	ld	a4,-24(a5) # ffffffffffefffe8 <end+0x3fc50b88>
ffffffffc0203498:	00e5e663          	bltu	a1,a4,ffffffffc02034a4 <find_vma+0x24>
ffffffffc020349c:	ff07b703          	ld	a4,-16(a5)
ffffffffc02034a0:	00e5ec63          	bltu	a1,a4,ffffffffc02034b8 <find_vma+0x38>
ffffffffc02034a4:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc02034a6:	fef697e3          	bne	a3,a5,ffffffffc0203494 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc02034aa:	4501                	li	a0,0
}
ffffffffc02034ac:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc02034ae:	691c                	ld	a5,16(a0)
ffffffffc02034b0:	fcf5ffe3          	bgeu	a1,a5,ffffffffc020348e <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc02034b4:	ea88                	sd	a0,16(a3)
ffffffffc02034b6:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc02034b8:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc02034bc:	ea88                	sd	a0,16(a3)
ffffffffc02034be:	8082                	ret

ffffffffc02034c0 <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc02034c0:	6590                	ld	a2,8(a1)
ffffffffc02034c2:	0105b803          	ld	a6,16(a1)
{
ffffffffc02034c6:	1141                	addi	sp,sp,-16
ffffffffc02034c8:	e406                	sd	ra,8(sp)
ffffffffc02034ca:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc02034cc:	01066763          	bltu	a2,a6,ffffffffc02034da <insert_vma_struct+0x1a>
ffffffffc02034d0:	a085                	j	ffffffffc0203530 <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc02034d2:	fe87b703          	ld	a4,-24(a5)
ffffffffc02034d6:	04e66863          	bltu	a2,a4,ffffffffc0203526 <insert_vma_struct+0x66>
ffffffffc02034da:	86be                	mv	a3,a5
ffffffffc02034dc:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc02034de:	fef51ae3          	bne	a0,a5,ffffffffc02034d2 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc02034e2:	02a68463          	beq	a3,a0,ffffffffc020350a <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc02034e6:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc02034ea:	fe86b883          	ld	a7,-24(a3)
ffffffffc02034ee:	08e8f163          	bgeu	a7,a4,ffffffffc0203570 <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc02034f2:	04e66f63          	bltu	a2,a4,ffffffffc0203550 <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc02034f6:	00f50a63          	beq	a0,a5,ffffffffc020350a <insert_vma_struct+0x4a>
ffffffffc02034fa:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc02034fe:	05076963          	bltu	a4,a6,ffffffffc0203550 <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc0203502:	ff07b603          	ld	a2,-16(a5)
ffffffffc0203506:	02c77363          	bgeu	a4,a2,ffffffffc020352c <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc020350a:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc020350c:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc020350e:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc0203512:	e390                	sd	a2,0(a5)
ffffffffc0203514:	e690                	sd	a2,8(a3)
}
ffffffffc0203516:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc0203518:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc020351a:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc020351c:	0017079b          	addiw	a5,a4,1
ffffffffc0203520:	d11c                	sw	a5,32(a0)
}
ffffffffc0203522:	0141                	addi	sp,sp,16
ffffffffc0203524:	8082                	ret
    if (le_prev != list)
ffffffffc0203526:	fca690e3          	bne	a3,a0,ffffffffc02034e6 <insert_vma_struct+0x26>
ffffffffc020352a:	bfd1                	j	ffffffffc02034fe <insert_vma_struct+0x3e>
ffffffffc020352c:	f01ff0ef          	jal	ffffffffc020342c <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203530:	00004697          	auipc	a3,0x4
ffffffffc0203534:	b2068693          	addi	a3,a3,-1248 # ffffffffc0207050 <etext+0x13ba>
ffffffffc0203538:	00003617          	auipc	a2,0x3
ffffffffc020353c:	f5860613          	addi	a2,a2,-168 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203540:	07a00593          	li	a1,122
ffffffffc0203544:	00004517          	auipc	a0,0x4
ffffffffc0203548:	afc50513          	addi	a0,a0,-1284 # ffffffffc0207040 <etext+0x13aa>
ffffffffc020354c:	eeffc0ef          	jal	ffffffffc020043a <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203550:	00004697          	auipc	a3,0x4
ffffffffc0203554:	b4068693          	addi	a3,a3,-1216 # ffffffffc0207090 <etext+0x13fa>
ffffffffc0203558:	00003617          	auipc	a2,0x3
ffffffffc020355c:	f3860613          	addi	a2,a2,-200 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203560:	07300593          	li	a1,115
ffffffffc0203564:	00004517          	auipc	a0,0x4
ffffffffc0203568:	adc50513          	addi	a0,a0,-1316 # ffffffffc0207040 <etext+0x13aa>
ffffffffc020356c:	ecffc0ef          	jal	ffffffffc020043a <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203570:	00004697          	auipc	a3,0x4
ffffffffc0203574:	b0068693          	addi	a3,a3,-1280 # ffffffffc0207070 <etext+0x13da>
ffffffffc0203578:	00003617          	auipc	a2,0x3
ffffffffc020357c:	f1860613          	addi	a2,a2,-232 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203580:	07200593          	li	a1,114
ffffffffc0203584:	00004517          	auipc	a0,0x4
ffffffffc0203588:	abc50513          	addi	a0,a0,-1348 # ffffffffc0207040 <etext+0x13aa>
ffffffffc020358c:	eaffc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203590 <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc0203590:	591c                	lw	a5,48(a0)
{
ffffffffc0203592:	1141                	addi	sp,sp,-16
ffffffffc0203594:	e406                	sd	ra,8(sp)
ffffffffc0203596:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc0203598:	e78d                	bnez	a5,ffffffffc02035c2 <mm_destroy+0x32>
ffffffffc020359a:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc020359c:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc020359e:	00a40c63          	beq	s0,a0,ffffffffc02035b6 <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc02035a2:	6118                	ld	a4,0(a0)
ffffffffc02035a4:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc02035a6:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc02035a8:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc02035aa:	e398                	sd	a4,0(a5)
ffffffffc02035ac:	d96fe0ef          	jal	ffffffffc0201b42 <kfree>
    return listelm->next;
ffffffffc02035b0:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc02035b2:	fea418e3          	bne	s0,a0,ffffffffc02035a2 <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc02035b6:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc02035b8:	6402                	ld	s0,0(sp)
ffffffffc02035ba:	60a2                	ld	ra,8(sp)
ffffffffc02035bc:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc02035be:	d84fe06f          	j	ffffffffc0201b42 <kfree>
    assert(mm_count(mm) == 0);
ffffffffc02035c2:	00004697          	auipc	a3,0x4
ffffffffc02035c6:	aee68693          	addi	a3,a3,-1298 # ffffffffc02070b0 <etext+0x141a>
ffffffffc02035ca:	00003617          	auipc	a2,0x3
ffffffffc02035ce:	ec660613          	addi	a2,a2,-314 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02035d2:	09e00593          	li	a1,158
ffffffffc02035d6:	00004517          	auipc	a0,0x4
ffffffffc02035da:	a6a50513          	addi	a0,a0,-1430 # ffffffffc0207040 <etext+0x13aa>
ffffffffc02035de:	e5dfc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02035e2 <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02035e2:	6785                	lui	a5,0x1
ffffffffc02035e4:	17fd                	addi	a5,a5,-1 # fff <_binary_obj___user_softint_out_size-0x7999>
{
ffffffffc02035e6:	7139                	addi	sp,sp,-64
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02035e8:	963e                	add	a2,a2,a5
ffffffffc02035ea:	77fd                	lui	a5,0xfffff
ffffffffc02035ec:	962e                	add	a2,a2,a1
{
ffffffffc02035ee:	f822                	sd	s0,48(sp)
ffffffffc02035f0:	f426                	sd	s1,40(sp)
ffffffffc02035f2:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02035f4:	00f5f4b3          	and	s1,a1,a5
    if (!USER_ACCESS(start, end))
ffffffffc02035f8:	002005b7          	lui	a1,0x200
ffffffffc02035fc:	00f67433          	and	s0,a2,a5
ffffffffc0203600:	08b4e363          	bltu	s1,a1,ffffffffc0203686 <mm_map+0xa4>
ffffffffc0203604:	0884f163          	bgeu	s1,s0,ffffffffc0203686 <mm_map+0xa4>
ffffffffc0203608:	4785                	li	a5,1
ffffffffc020360a:	07fe                	slli	a5,a5,0x1f
ffffffffc020360c:	0687ed63          	bltu	a5,s0,ffffffffc0203686 <mm_map+0xa4>
ffffffffc0203610:	ec4e                	sd	s3,24(sp)
ffffffffc0203612:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc0203614:	c93d                	beqz	a0,ffffffffc020368a <mm_map+0xa8>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc0203616:	85a6                	mv	a1,s1
ffffffffc0203618:	e852                	sd	s4,16(sp)
ffffffffc020361a:	e456                	sd	s5,8(sp)
ffffffffc020361c:	8a3a                	mv	s4,a4
ffffffffc020361e:	8ab6                	mv	s5,a3
ffffffffc0203620:	e61ff0ef          	jal	ffffffffc0203480 <find_vma>
ffffffffc0203624:	c501                	beqz	a0,ffffffffc020362c <mm_map+0x4a>
ffffffffc0203626:	651c                	ld	a5,8(a0)
ffffffffc0203628:	0487ec63          	bltu	a5,s0,ffffffffc0203680 <mm_map+0x9e>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020362c:	03000513          	li	a0,48
ffffffffc0203630:	f04a                	sd	s2,32(sp)
ffffffffc0203632:	c4cfe0ef          	jal	ffffffffc0201a7e <kmalloc>
ffffffffc0203636:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc0203638:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc020363a:	02090a63          	beqz	s2,ffffffffc020366e <mm_map+0x8c>
        vma->vm_start = vm_start;
ffffffffc020363e:	00993423          	sd	s1,8(s2)
        vma->vm_end = vm_end;
ffffffffc0203642:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc0203646:	01592c23          	sw	s5,24(s2)

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc020364a:	854e                	mv	a0,s3
ffffffffc020364c:	85ca                	mv	a1,s2
ffffffffc020364e:	e73ff0ef          	jal	ffffffffc02034c0 <insert_vma_struct>
    if (vma_store != NULL)
ffffffffc0203652:	000a0463          	beqz	s4,ffffffffc020365a <mm_map+0x78>
    {
        *vma_store = vma;
ffffffffc0203656:	012a3023          	sd	s2,0(s4)
ffffffffc020365a:	7902                	ld	s2,32(sp)
ffffffffc020365c:	69e2                	ld	s3,24(sp)
ffffffffc020365e:	6a42                	ld	s4,16(sp)
ffffffffc0203660:	6aa2                	ld	s5,8(sp)
    }
    ret = 0;
ffffffffc0203662:	4501                	li	a0,0

out:
    return ret;
}
ffffffffc0203664:	70e2                	ld	ra,56(sp)
ffffffffc0203666:	7442                	ld	s0,48(sp)
ffffffffc0203668:	74a2                	ld	s1,40(sp)
ffffffffc020366a:	6121                	addi	sp,sp,64
ffffffffc020366c:	8082                	ret
ffffffffc020366e:	70e2                	ld	ra,56(sp)
ffffffffc0203670:	7442                	ld	s0,48(sp)
ffffffffc0203672:	7902                	ld	s2,32(sp)
ffffffffc0203674:	69e2                	ld	s3,24(sp)
ffffffffc0203676:	6a42                	ld	s4,16(sp)
ffffffffc0203678:	6aa2                	ld	s5,8(sp)
ffffffffc020367a:	74a2                	ld	s1,40(sp)
ffffffffc020367c:	6121                	addi	sp,sp,64
ffffffffc020367e:	8082                	ret
ffffffffc0203680:	69e2                	ld	s3,24(sp)
ffffffffc0203682:	6a42                	ld	s4,16(sp)
ffffffffc0203684:	6aa2                	ld	s5,8(sp)
        return -E_INVAL;
ffffffffc0203686:	5575                	li	a0,-3
ffffffffc0203688:	bff1                	j	ffffffffc0203664 <mm_map+0x82>
    assert(mm != NULL);
ffffffffc020368a:	00004697          	auipc	a3,0x4
ffffffffc020368e:	a3e68693          	addi	a3,a3,-1474 # ffffffffc02070c8 <etext+0x1432>
ffffffffc0203692:	00003617          	auipc	a2,0x3
ffffffffc0203696:	dfe60613          	addi	a2,a2,-514 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020369a:	0b300593          	li	a1,179
ffffffffc020369e:	00004517          	auipc	a0,0x4
ffffffffc02036a2:	9a250513          	addi	a0,a0,-1630 # ffffffffc0207040 <etext+0x13aa>
ffffffffc02036a6:	f04a                	sd	s2,32(sp)
ffffffffc02036a8:	e852                	sd	s4,16(sp)
ffffffffc02036aa:	e456                	sd	s5,8(sp)
ffffffffc02036ac:	d8ffc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02036b0 <do_pgfault>:

//lab5 function3 2412101
int do_pgfault(struct mm_struct *mm, uint32_t error_code, uintptr_t addr)
{
ffffffffc02036b0:	7179                	addi	sp,sp,-48
    int ret = -E_INVAL;
    struct vma_struct *vma = find_vma(mm, addr);
ffffffffc02036b2:	85b2                	mv	a1,a2
{
ffffffffc02036b4:	f022                	sd	s0,32(sp)
ffffffffc02036b6:	ec26                	sd	s1,24(sp)
ffffffffc02036b8:	f406                	sd	ra,40(sp)
ffffffffc02036ba:	8432                	mv	s0,a2
ffffffffc02036bc:	84aa                	mv	s1,a0
    struct vma_struct *vma = find_vma(mm, addr);
ffffffffc02036be:	dc3ff0ef          	jal	ffffffffc0203480 <find_vma>
    if (vma == NULL || vma->vm_start > addr) {
ffffffffc02036c2:	c135                	beqz	a0,ffffffffc0203726 <do_pgfault+0x76>
ffffffffc02036c4:	651c                	ld	a5,8(a0)
ffffffffc02036c6:	06f46063          	bltu	s0,a5,ffffffffc0203726 <do_pgfault+0x76>
        goto failed;
    }
    uint32_t perm = PTE_U | PTE_R;
    if (vma->vm_flags & VM_WRITE) {
ffffffffc02036ca:	4d1c                	lw	a5,24(a0)
ffffffffc02036cc:	e44e                	sd	s3,8(sp)
        perm |= PTE_W;
ffffffffc02036ce:	49d9                	li	s3,22
    if (vma->vm_flags & VM_WRITE) {
ffffffffc02036d0:	0027f713          	andi	a4,a5,2
ffffffffc02036d4:	c729                	beqz	a4,ffffffffc020371e <do_pgfault+0x6e>
    }
    if (vma->vm_flags & VM_EXEC) {
ffffffffc02036d6:	8b91                	andi	a5,a5,4
ffffffffc02036d8:	e3a1                	bnez	a5,ffffffffc0203718 <do_pgfault+0x68>
        perm |= PTE_X;
    }
    addr = ROUNDDOWN(addr, PGSIZE);
ffffffffc02036da:	77fd                	lui	a5,0xfffff
    ret = -E_NO_MEM;
    pte_t *ptep = get_pte(mm->pgdir, addr, 1);
ffffffffc02036dc:	6c88                	ld	a0,24(s1)
    addr = ROUNDDOWN(addr, PGSIZE);
ffffffffc02036de:	8c7d                	and	s0,s0,a5
    pte_t *ptep = get_pte(mm->pgdir, addr, 1);
ffffffffc02036e0:	85a2                	mv	a1,s0
ffffffffc02036e2:	4605                	li	a2,1
ffffffffc02036e4:	f56fe0ef          	jal	ffffffffc0201e3a <get_pte>
    if (ptep == NULL) {
ffffffffc02036e8:	c131                	beqz	a0,ffffffffc020372c <do_pgfault+0x7c>
        goto failed;
    }
    if (*ptep & PTE_V) {
ffffffffc02036ea:	611c                	ld	a5,0(a0)
ffffffffc02036ec:	8b85                	andi	a5,a5,1
ffffffffc02036ee:	ef9d                	bnez	a5,ffffffffc020372c <do_pgfault+0x7c>
        goto failed;
    }
    struct Page *page = alloc_page();
ffffffffc02036f0:	4505                	li	a0,1
ffffffffc02036f2:	e84a                	sd	s2,16(sp)
ffffffffc02036f4:	e8efe0ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc02036f8:	892a                	mv	s2,a0
    if (page == NULL) {
ffffffffc02036fa:	c905                	beqz	a0,ffffffffc020372a <do_pgfault+0x7a>
        goto failed;
    }
    if (page_insert(mm->pgdir, page, addr, perm) != 0) {
ffffffffc02036fc:	6c88                	ld	a0,24(s1)
ffffffffc02036fe:	86ce                	mv	a3,s3
ffffffffc0203700:	8622                	mv	a2,s0
ffffffffc0203702:	85ca                	mv	a1,s2
ffffffffc0203704:	dbdfe0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc0203708:	e50d                	bnez	a0,ffffffffc0203732 <do_pgfault+0x82>
ffffffffc020370a:	6942                	ld	s2,16(sp)
ffffffffc020370c:	69a2                	ld	s3,8(sp)
        goto failed;
    }
    ret = 0;
failed:
    return ret;
}
ffffffffc020370e:	70a2                	ld	ra,40(sp)
ffffffffc0203710:	7402                	ld	s0,32(sp)
ffffffffc0203712:	64e2                	ld	s1,24(sp)
ffffffffc0203714:	6145                	addi	sp,sp,48
ffffffffc0203716:	8082                	ret
        perm |= PTE_X;
ffffffffc0203718:	0089e993          	ori	s3,s3,8
ffffffffc020371c:	bf7d                	j	ffffffffc02036da <do_pgfault+0x2a>
    if (vma->vm_flags & VM_EXEC) {
ffffffffc020371e:	8b91                	andi	a5,a5,4
    uint32_t perm = PTE_U | PTE_R;
ffffffffc0203720:	49c9                	li	s3,18
    if (vma->vm_flags & VM_EXEC) {
ffffffffc0203722:	dfc5                	beqz	a5,ffffffffc02036da <do_pgfault+0x2a>
ffffffffc0203724:	bfd5                	j	ffffffffc0203718 <do_pgfault+0x68>
    int ret = -E_INVAL;
ffffffffc0203726:	5575                	li	a0,-3
ffffffffc0203728:	b7dd                	j	ffffffffc020370e <do_pgfault+0x5e>
ffffffffc020372a:	6942                	ld	s2,16(sp)
ffffffffc020372c:	69a2                	ld	s3,8(sp)
    ret = -E_NO_MEM;
ffffffffc020372e:	5571                	li	a0,-4
ffffffffc0203730:	bff9                	j	ffffffffc020370e <do_pgfault+0x5e>
        free_page(page);
ffffffffc0203732:	854a                	mv	a0,s2
ffffffffc0203734:	4585                	li	a1,1
ffffffffc0203736:	e8afe0ef          	jal	ffffffffc0201dc0 <free_pages>
        goto failed;
ffffffffc020373a:	6942                	ld	s2,16(sp)
ffffffffc020373c:	bfc5                	j	ffffffffc020372c <do_pgfault+0x7c>

ffffffffc020373e <dup_mmap>:
    }
    return ret;
}

int dup_mmap(struct mm_struct *to, struct mm_struct *from)
{
ffffffffc020373e:	7159                	addi	sp,sp,-112
ffffffffc0203740:	f486                	sd	ra,104(sp)
ffffffffc0203742:	e4ce                	sd	s3,72(sp)
    assert(to != NULL && from != NULL);
ffffffffc0203744:	1a050663          	beqz	a0,ffffffffc02038f0 <dup_mmap+0x1b2>
ffffffffc0203748:	89ae                	mv	s3,a1
ffffffffc020374a:	1a058363          	beqz	a1,ffffffffc02038f0 <dup_mmap+0x1b2>
ffffffffc020374e:	f85a                	sd	s6,48(sp)
ffffffffc0203750:	0085bb03          	ld	s6,8(a1) # 200008 <_binary_obj___user_matrix_out_size+0x1f5150>
    list_entry_t *list = &(from->mmap_list), *le = list;
    while ((le = list_next(le)) != list) {
ffffffffc0203754:	15658763          	beq	a1,s6,ffffffffc02038a2 <dup_mmap+0x164>
ffffffffc0203758:	fc56                	sd	s5,56(sp)
ffffffffc020375a:	5afd                	li	s5,-1
ffffffffc020375c:	f062                	sd	s8,32(sp)
ffffffffc020375e:	ec66                	sd	s9,24(sp)
ffffffffc0203760:	f0a2                	sd	s0,96(sp)
ffffffffc0203762:	eca6                	sd	s1,88(sp)
ffffffffc0203764:	e8ca                	sd	s2,80(sp)
ffffffffc0203766:	e0d2                	sd	s4,64(sp)
ffffffffc0203768:	f45e                	sd	s7,40(sp)
ffffffffc020376a:	e86a                	sd	s10,16(sp)
ffffffffc020376c:	e46e                	sd	s11,8(sp)
ffffffffc020376e:	8caa                	mv	s9,a0
ffffffffc0203770:	00cada93          	srli	s5,s5,0xc
    if (PPN(pa) >= npage)
ffffffffc0203774:	000acc17          	auipc	s8,0xac
ffffffffc0203778:	cacc0c13          	addi	s8,s8,-852 # ffffffffc02af420 <npage>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020377c:	03000513          	li	a0,48
        struct vma_struct *vma = le2vma(le, list_link);
        struct vma_struct *nvma = vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
ffffffffc0203780:	fe8b3903          	ld	s2,-24(s6)
ffffffffc0203784:	ff0b3483          	ld	s1,-16(s6)
ffffffffc0203788:	ff8b2403          	lw	s0,-8(s6)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020378c:	af2fe0ef          	jal	ffffffffc0201a7e <kmalloc>
ffffffffc0203790:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0203792:	c971                	beqz	a0,ffffffffc0203866 <dup_mmap+0x128>
        vma->vm_start = vm_start;
ffffffffc0203794:	01253423          	sd	s2,8(a0)
ffffffffc0203798:	e904                	sd	s1,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc020379a:	cd00                	sw	s0,24(a0)
        if (nvma == NULL) {
            return -E_NO_MEM;
        }
        insert_vma_struct(to, nvma);
ffffffffc020379c:	8566                	mv	a0,s9
ffffffffc020379e:	d23ff0ef          	jal	ffffffffc02034c0 <insert_vma_struct>
        uintptr_t start = vma->vm_start, end = vma->vm_end;
ffffffffc02037a2:	fe8b3d83          	ld	s11,-24(s6)
ffffffffc02037a6:	ff0b3a03          	ld	s4,-16(s6)
        while (start < end) {
ffffffffc02037aa:	0d4dfe63          	bgeu	s11,s4,ffffffffc0203886 <dup_mmap+0x148>
    return &pages[PPN(pa) - nbase];
ffffffffc02037ae:	000acb97          	auipc	s7,0xac
ffffffffc02037b2:	c7ab8b93          	addi	s7,s7,-902 # ffffffffc02af428 <pages>
ffffffffc02037b6:	a029                	j	ffffffffc02037c0 <dup_mmap+0x82>
                if (page_insert(to->pgdir, npage, start, perm) != 0) {
                    free_page(npage);
                    return -E_NO_MEM;
                }
            }
            start += PGSIZE;
ffffffffc02037b8:	6705                	lui	a4,0x1
ffffffffc02037ba:	9dba                	add	s11,s11,a4
        while (start < end) {
ffffffffc02037bc:	0d4df563          	bgeu	s11,s4,ffffffffc0203886 <dup_mmap+0x148>
            pte_t *ptep = get_pte(from->pgdir, start, 0);
ffffffffc02037c0:	0189b503          	ld	a0,24(s3)
ffffffffc02037c4:	4601                	li	a2,0
ffffffffc02037c6:	85ee                	mv	a1,s11
ffffffffc02037c8:	e72fe0ef          	jal	ffffffffc0201e3a <get_pte>
ffffffffc02037cc:	842a                	mv	s0,a0
            if (ptep != NULL && (*ptep & PTE_V)) {
ffffffffc02037ce:	d56d                	beqz	a0,ffffffffc02037b8 <dup_mmap+0x7a>
ffffffffc02037d0:	6118                	ld	a4,0(a0)
ffffffffc02037d2:	00177693          	andi	a3,a4,1
ffffffffc02037d6:	d2ed                	beqz	a3,ffffffffc02037b8 <dup_mmap+0x7a>
    if (PPN(pa) >= npage)
ffffffffc02037d8:	000c3683          	ld	a3,0(s8)
    return pa2page(PTE_ADDR(pte));
ffffffffc02037dc:	070a                	slli	a4,a4,0x2
ffffffffc02037de:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc02037e0:	0cd77363          	bgeu	a4,a3,ffffffffc02038a6 <dup_mmap+0x168>
    return &pages[PPN(pa) - nbase];
ffffffffc02037e4:	00005797          	auipc	a5,0x5
ffffffffc02037e8:	99478793          	addi	a5,a5,-1644 # ffffffffc0208178 <nbase>
ffffffffc02037ec:	0007bd03          	ld	s10,0(a5)
ffffffffc02037f0:	000bb483          	ld	s1,0(s7)
                struct Page *npage = alloc_page();
ffffffffc02037f4:	4505                	li	a0,1
ffffffffc02037f6:	41a70733          	sub	a4,a4,s10
ffffffffc02037fa:	071a                	slli	a4,a4,0x6
ffffffffc02037fc:	94ba                	add	s1,s1,a4
ffffffffc02037fe:	d84fe0ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0203802:	892a                	mv	s2,a0
                if (npage == NULL) {
ffffffffc0203804:	c12d                	beqz	a0,ffffffffc0203866 <dup_mmap+0x128>
    return page - pages + nbase;
ffffffffc0203806:	000bb583          	ld	a1,0(s7)
    return KADDR(page2pa(page));
ffffffffc020380a:	000c3703          	ld	a4,0(s8)
    return page - pages + nbase;
ffffffffc020380e:	40b506b3          	sub	a3,a0,a1
ffffffffc0203812:	8699                	srai	a3,a3,0x6
ffffffffc0203814:	96ea                	add	a3,a3,s10
    return KADDR(page2pa(page));
ffffffffc0203816:	0156f833          	and	a6,a3,s5
    return page2ppn(page) << PGSHIFT;
ffffffffc020381a:	00c69513          	slli	a0,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020381e:	0ae87c63          	bgeu	a6,a4,ffffffffc02038d6 <dup_mmap+0x198>
    return page - pages + nbase;
ffffffffc0203822:	40b486b3          	sub	a3,s1,a1
    return KADDR(page2pa(page));
ffffffffc0203826:	000ac797          	auipc	a5,0xac
ffffffffc020382a:	bf278793          	addi	a5,a5,-1038 # ffffffffc02af418 <va_pa_offset>
ffffffffc020382e:	638c                	ld	a1,0(a5)
    return page - pages + nbase;
ffffffffc0203830:	8699                	srai	a3,a3,0x6
ffffffffc0203832:	96ea                	add	a3,a3,s10
    return KADDR(page2pa(page));
ffffffffc0203834:	0156f633          	and	a2,a3,s5
ffffffffc0203838:	952e                	add	a0,a0,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc020383a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020383c:	08e67163          	bgeu	a2,a4,ffffffffc02038be <dup_mmap+0x180>
                memcpy(page2kva(npage), page2kva(page), PGSIZE);
ffffffffc0203840:	95b6                	add	a1,a1,a3
ffffffffc0203842:	6605                	lui	a2,0x1
ffffffffc0203844:	43a020ef          	jal	ffffffffc0205c7e <memcpy>
                uint32_t perm = (*ptep & PTE_USER) | PTE_V;
ffffffffc0203848:	6014                	ld	a3,0(s0)
                if (page_insert(to->pgdir, npage, start, perm) != 0) {
ffffffffc020384a:	018cb503          	ld	a0,24(s9)
ffffffffc020384e:	866e                	mv	a2,s11
                uint32_t perm = (*ptep & PTE_USER) | PTE_V;
ffffffffc0203850:	8af9                	andi	a3,a3,30
                if (page_insert(to->pgdir, npage, start, perm) != 0) {
ffffffffc0203852:	0016e693          	ori	a3,a3,1
ffffffffc0203856:	85ca                	mv	a1,s2
ffffffffc0203858:	c69fe0ef          	jal	ffffffffc02024c0 <page_insert>
ffffffffc020385c:	dd31                	beqz	a0,ffffffffc02037b8 <dup_mmap+0x7a>
                    free_page(npage);
ffffffffc020385e:	854a                	mv	a0,s2
ffffffffc0203860:	4585                	li	a1,1
ffffffffc0203862:	d5efe0ef          	jal	ffffffffc0201dc0 <free_pages>
                    return -E_NO_MEM;
ffffffffc0203866:	7406                	ld	s0,96(sp)
ffffffffc0203868:	64e6                	ld	s1,88(sp)
ffffffffc020386a:	6946                	ld	s2,80(sp)
ffffffffc020386c:	6a06                	ld	s4,64(sp)
ffffffffc020386e:	7ae2                	ld	s5,56(sp)
ffffffffc0203870:	7ba2                	ld	s7,40(sp)
ffffffffc0203872:	7c02                	ld	s8,32(sp)
ffffffffc0203874:	6ce2                	ld	s9,24(sp)
ffffffffc0203876:	6d42                	ld	s10,16(sp)
ffffffffc0203878:	6da2                	ld	s11,8(sp)
            return -E_NO_MEM;
ffffffffc020387a:	5571                	li	a0,-4
        }
    }
    return 0;
}
ffffffffc020387c:	70a6                	ld	ra,104(sp)
ffffffffc020387e:	69a6                	ld	s3,72(sp)
ffffffffc0203880:	7b42                	ld	s6,48(sp)
ffffffffc0203882:	6165                	addi	sp,sp,112
ffffffffc0203884:	8082                	ret
ffffffffc0203886:	008b3b03          	ld	s6,8(s6)
    while ((le = list_next(le)) != list) {
ffffffffc020388a:	ef6999e3          	bne	s3,s6,ffffffffc020377c <dup_mmap+0x3e>
ffffffffc020388e:	7406                	ld	s0,96(sp)
ffffffffc0203890:	64e6                	ld	s1,88(sp)
ffffffffc0203892:	6946                	ld	s2,80(sp)
ffffffffc0203894:	6a06                	ld	s4,64(sp)
ffffffffc0203896:	7ae2                	ld	s5,56(sp)
ffffffffc0203898:	7ba2                	ld	s7,40(sp)
ffffffffc020389a:	7c02                	ld	s8,32(sp)
ffffffffc020389c:	6ce2                	ld	s9,24(sp)
ffffffffc020389e:	6d42                	ld	s10,16(sp)
ffffffffc02038a0:	6da2                	ld	s11,8(sp)
    return 0;
ffffffffc02038a2:	4501                	li	a0,0
ffffffffc02038a4:	bfe1                	j	ffffffffc020387c <dup_mmap+0x13e>
        panic("pa2page called with invalid pa");
ffffffffc02038a6:	00003617          	auipc	a2,0x3
ffffffffc02038aa:	07a60613          	addi	a2,a2,122 # ffffffffc0206920 <etext+0xc8a>
ffffffffc02038ae:	06900593          	li	a1,105
ffffffffc02038b2:	00003517          	auipc	a0,0x3
ffffffffc02038b6:	fc650513          	addi	a0,a0,-58 # ffffffffc0206878 <etext+0xbe2>
ffffffffc02038ba:	b81fc0ef          	jal	ffffffffc020043a <__panic>
    return KADDR(page2pa(page));
ffffffffc02038be:	00003617          	auipc	a2,0x3
ffffffffc02038c2:	f9260613          	addi	a2,a2,-110 # ffffffffc0206850 <etext+0xbba>
ffffffffc02038c6:	07100593          	li	a1,113
ffffffffc02038ca:	00003517          	auipc	a0,0x3
ffffffffc02038ce:	fae50513          	addi	a0,a0,-82 # ffffffffc0206878 <etext+0xbe2>
ffffffffc02038d2:	b69fc0ef          	jal	ffffffffc020043a <__panic>
ffffffffc02038d6:	86aa                	mv	a3,a0
ffffffffc02038d8:	00003617          	auipc	a2,0x3
ffffffffc02038dc:	f7860613          	addi	a2,a2,-136 # ffffffffc0206850 <etext+0xbba>
ffffffffc02038e0:	07100593          	li	a1,113
ffffffffc02038e4:	00003517          	auipc	a0,0x3
ffffffffc02038e8:	f9450513          	addi	a0,a0,-108 # ffffffffc0206878 <etext+0xbe2>
ffffffffc02038ec:	b4ffc0ef          	jal	ffffffffc020043a <__panic>
    assert(to != NULL && from != NULL);
ffffffffc02038f0:	00003697          	auipc	a3,0x3
ffffffffc02038f4:	7e868693          	addi	a3,a3,2024 # ffffffffc02070d8 <etext+0x1442>
ffffffffc02038f8:	00003617          	auipc	a2,0x3
ffffffffc02038fc:	b9860613          	addi	a2,a2,-1128 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203900:	11000593          	li	a1,272
ffffffffc0203904:	00003517          	auipc	a0,0x3
ffffffffc0203908:	73c50513          	addi	a0,a0,1852 # ffffffffc0207040 <etext+0x13aa>
ffffffffc020390c:	f0a2                	sd	s0,96(sp)
ffffffffc020390e:	eca6                	sd	s1,88(sp)
ffffffffc0203910:	e8ca                	sd	s2,80(sp)
ffffffffc0203912:	e0d2                	sd	s4,64(sp)
ffffffffc0203914:	fc56                	sd	s5,56(sp)
ffffffffc0203916:	f85a                	sd	s6,48(sp)
ffffffffc0203918:	f45e                	sd	s7,40(sp)
ffffffffc020391a:	f062                	sd	s8,32(sp)
ffffffffc020391c:	ec66                	sd	s9,24(sp)
ffffffffc020391e:	e86a                	sd	s10,16(sp)
ffffffffc0203920:	e46e                	sd	s11,8(sp)
ffffffffc0203922:	b19fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203926 <exit_mmap>:
    insert_vma_struct(mm, vma);
    return 0;
}

void exit_mmap(struct mm_struct *mm)
{
ffffffffc0203926:	1101                	addi	sp,sp,-32
ffffffffc0203928:	ec06                	sd	ra,24(sp)
ffffffffc020392a:	e822                	sd	s0,16(sp)
ffffffffc020392c:	e426                	sd	s1,8(sp)
ffffffffc020392e:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203930:	c531                	beqz	a0,ffffffffc020397c <exit_mmap+0x56>
ffffffffc0203932:	591c                	lw	a5,48(a0)
ffffffffc0203934:	84aa                	mv	s1,a0
ffffffffc0203936:	e3b9                	bnez	a5,ffffffffc020397c <exit_mmap+0x56>
ffffffffc0203938:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc020393a:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc020393e:	02850663          	beq	a0,s0,ffffffffc020396a <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203942:	ff043603          	ld	a2,-16(s0) # ffffffffc01ffff0 <_binary_obj___user_matrix_out_size+0xffffffffc01f5138>
ffffffffc0203946:	fe843583          	ld	a1,-24(s0)
ffffffffc020394a:	854a                	mv	a0,s2
ffffffffc020394c:	fb2fe0ef          	jal	ffffffffc02020fe <unmap_range>
ffffffffc0203950:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203952:	fe8498e3          	bne	s1,s0,ffffffffc0203942 <exit_mmap+0x1c>
ffffffffc0203956:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc0203958:	00848c63          	beq	s1,s0,ffffffffc0203970 <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc020395c:	ff043603          	ld	a2,-16(s0)
ffffffffc0203960:	fe843583          	ld	a1,-24(s0)
ffffffffc0203964:	854a                	mv	a0,s2
ffffffffc0203966:	8bffe0ef          	jal	ffffffffc0202224 <exit_range>
ffffffffc020396a:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc020396c:	fe8498e3          	bne	s1,s0,ffffffffc020395c <exit_mmap+0x36>
    }
}
ffffffffc0203970:	60e2                	ld	ra,24(sp)
ffffffffc0203972:	6442                	ld	s0,16(sp)
ffffffffc0203974:	64a2                	ld	s1,8(sp)
ffffffffc0203976:	6902                	ld	s2,0(sp)
ffffffffc0203978:	6105                	addi	sp,sp,32
ffffffffc020397a:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc020397c:	00003697          	auipc	a3,0x3
ffffffffc0203980:	77c68693          	addi	a3,a3,1916 # ffffffffc02070f8 <etext+0x1462>
ffffffffc0203984:	00003617          	auipc	a2,0x3
ffffffffc0203988:	b0c60613          	addi	a2,a2,-1268 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020398c:	15600593          	li	a1,342
ffffffffc0203990:	00003517          	auipc	a0,0x3
ffffffffc0203994:	6b050513          	addi	a0,a0,1712 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203998:	aa3fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020399c <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc020399c:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc020399e:	04000513          	li	a0,64
{
ffffffffc02039a2:	fc06                	sd	ra,56(sp)
ffffffffc02039a4:	f822                	sd	s0,48(sp)
ffffffffc02039a6:	f426                	sd	s1,40(sp)
ffffffffc02039a8:	f04a                	sd	s2,32(sp)
ffffffffc02039aa:	ec4e                	sd	s3,24(sp)
ffffffffc02039ac:	e852                	sd	s4,16(sp)
ffffffffc02039ae:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02039b0:	8cefe0ef          	jal	ffffffffc0201a7e <kmalloc>
    if (mm != NULL)
ffffffffc02039b4:	16050e63          	beqz	a0,ffffffffc0203b30 <vmm_init+0x194>
ffffffffc02039b8:	842a                	mv	s0,a0
    elm->prev = elm->next = elm;
ffffffffc02039ba:	e508                	sd	a0,8(a0)
ffffffffc02039bc:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc02039be:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc02039c2:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc02039c6:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc02039ca:	02053423          	sd	zero,40(a0)
ffffffffc02039ce:	02052823          	sw	zero,48(a0)
ffffffffc02039d2:	02053c23          	sd	zero,56(a0)
ffffffffc02039d6:	03200493          	li	s1,50
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc02039da:	03000513          	li	a0,48
ffffffffc02039de:	8a0fe0ef          	jal	ffffffffc0201a7e <kmalloc>
ffffffffc02039e2:	00248913          	addi	s2,s1,2
ffffffffc02039e6:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc02039e8:	12050463          	beqz	a0,ffffffffc0203b10 <vmm_init+0x174>
        vma->vm_start = vm_start;
ffffffffc02039ec:	e504                	sd	s1,8(a0)
        vma->vm_end = vm_end;
ffffffffc02039ee:	01253823          	sd	s2,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc02039f2:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc02039f6:	14ed                	addi	s1,s1,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc02039f8:	8522                	mv	a0,s0
ffffffffc02039fa:	ac7ff0ef          	jal	ffffffffc02034c0 <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc02039fe:	fcf1                	bnez	s1,ffffffffc02039da <vmm_init+0x3e>
ffffffffc0203a00:	03700493          	li	s1,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203a04:	1f900913          	li	s2,505
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203a08:	03000513          	li	a0,48
ffffffffc0203a0c:	872fe0ef          	jal	ffffffffc0201a7e <kmalloc>
ffffffffc0203a10:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0203a12:	12050f63          	beqz	a0,ffffffffc0203b50 <vmm_init+0x1b4>
        vma->vm_end = vm_end;
ffffffffc0203a16:	00248793          	addi	a5,s1,2
        vma->vm_start = vm_start;
ffffffffc0203a1a:	e504                	sd	s1,8(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203a1c:	00052c23          	sw	zero,24(a0)
        vma->vm_end = vm_end;
ffffffffc0203a20:	e91c                	sd	a5,16(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203a22:	0495                	addi	s1,s1,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203a24:	8522                	mv	a0,s0
ffffffffc0203a26:	a9bff0ef          	jal	ffffffffc02034c0 <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203a2a:	fd249fe3          	bne	s1,s2,ffffffffc0203a08 <vmm_init+0x6c>
    return listelm->next;
ffffffffc0203a2e:	641c                	ld	a5,8(s0)
ffffffffc0203a30:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0203a32:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203a36:	1ef40d63          	beq	s0,a5,ffffffffc0203c30 <vmm_init+0x294>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203a3a:	fe87b603          	ld	a2,-24(a5)
ffffffffc0203a3e:	ffe70693          	addi	a3,a4,-2 # ffe <_binary_obj___user_softint_out_size-0x799a>
ffffffffc0203a42:	12d61763          	bne	a2,a3,ffffffffc0203b70 <vmm_init+0x1d4>
ffffffffc0203a46:	ff07b683          	ld	a3,-16(a5)
ffffffffc0203a4a:	12e69363          	bne	a3,a4,ffffffffc0203b70 <vmm_init+0x1d4>
    for (i = 1; i <= step2; i++)
ffffffffc0203a4e:	0715                	addi	a4,a4,5
ffffffffc0203a50:	679c                	ld	a5,8(a5)
ffffffffc0203a52:	feb712e3          	bne	a4,a1,ffffffffc0203a36 <vmm_init+0x9a>
ffffffffc0203a56:	4a1d                	li	s4,7
ffffffffc0203a58:	4495                	li	s1,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203a5a:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203a5e:	85a6                	mv	a1,s1
ffffffffc0203a60:	8522                	mv	a0,s0
ffffffffc0203a62:	a1fff0ef          	jal	ffffffffc0203480 <find_vma>
ffffffffc0203a66:	89aa                	mv	s3,a0
        assert(vma1 != NULL);
ffffffffc0203a68:	20050463          	beqz	a0,ffffffffc0203c70 <vmm_init+0x2d4>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203a6c:	00148593          	addi	a1,s1,1
ffffffffc0203a70:	8522                	mv	a0,s0
ffffffffc0203a72:	a0fff0ef          	jal	ffffffffc0203480 <find_vma>
ffffffffc0203a76:	892a                	mv	s2,a0
        assert(vma2 != NULL);
ffffffffc0203a78:	1c050c63          	beqz	a0,ffffffffc0203c50 <vmm_init+0x2b4>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203a7c:	85d2                	mv	a1,s4
ffffffffc0203a7e:	8522                	mv	a0,s0
ffffffffc0203a80:	a01ff0ef          	jal	ffffffffc0203480 <find_vma>
        assert(vma3 == NULL);
ffffffffc0203a84:	18051663          	bnez	a0,ffffffffc0203c10 <vmm_init+0x274>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203a88:	00348593          	addi	a1,s1,3
ffffffffc0203a8c:	8522                	mv	a0,s0
ffffffffc0203a8e:	9f3ff0ef          	jal	ffffffffc0203480 <find_vma>
        assert(vma4 == NULL);
ffffffffc0203a92:	14051f63          	bnez	a0,ffffffffc0203bf0 <vmm_init+0x254>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203a96:	00448593          	addi	a1,s1,4
ffffffffc0203a9a:	8522                	mv	a0,s0
ffffffffc0203a9c:	9e5ff0ef          	jal	ffffffffc0203480 <find_vma>
        assert(vma5 == NULL);
ffffffffc0203aa0:	12051863          	bnez	a0,ffffffffc0203bd0 <vmm_init+0x234>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203aa4:	0089b783          	ld	a5,8(s3)
ffffffffc0203aa8:	10979463          	bne	a5,s1,ffffffffc0203bb0 <vmm_init+0x214>
ffffffffc0203aac:	0109b783          	ld	a5,16(s3)
ffffffffc0203ab0:	11479063          	bne	a5,s4,ffffffffc0203bb0 <vmm_init+0x214>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203ab4:	00893783          	ld	a5,8(s2)
ffffffffc0203ab8:	0c979c63          	bne	a5,s1,ffffffffc0203b90 <vmm_init+0x1f4>
ffffffffc0203abc:	01093783          	ld	a5,16(s2)
ffffffffc0203ac0:	0d479863          	bne	a5,s4,ffffffffc0203b90 <vmm_init+0x1f4>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203ac4:	0495                	addi	s1,s1,5
ffffffffc0203ac6:	0a15                	addi	s4,s4,5
ffffffffc0203ac8:	f9549be3          	bne	s1,s5,ffffffffc0203a5e <vmm_init+0xc2>
ffffffffc0203acc:	4491                	li	s1,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203ace:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203ad0:	85a6                	mv	a1,s1
ffffffffc0203ad2:	8522                	mv	a0,s0
ffffffffc0203ad4:	9adff0ef          	jal	ffffffffc0203480 <find_vma>
        if (vma_below_5 != NULL)
ffffffffc0203ad8:	1a051c63          	bnez	a0,ffffffffc0203c90 <vmm_init+0x2f4>
    for (i = 4; i >= 0; i--)
ffffffffc0203adc:	14fd                	addi	s1,s1,-1
ffffffffc0203ade:	ff2499e3          	bne	s1,s2,ffffffffc0203ad0 <vmm_init+0x134>
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
        }
        assert(vma_below_5 == NULL);
    }

    mm_destroy(mm);
ffffffffc0203ae2:	8522                	mv	a0,s0
ffffffffc0203ae4:	aadff0ef          	jal	ffffffffc0203590 <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203ae8:	00003517          	auipc	a0,0x3
ffffffffc0203aec:	78050513          	addi	a0,a0,1920 # ffffffffc0207268 <etext+0x15d2>
ffffffffc0203af0:	eb8fc0ef          	jal	ffffffffc02001a8 <cprintf>
}
ffffffffc0203af4:	7442                	ld	s0,48(sp)
ffffffffc0203af6:	70e2                	ld	ra,56(sp)
ffffffffc0203af8:	74a2                	ld	s1,40(sp)
ffffffffc0203afa:	7902                	ld	s2,32(sp)
ffffffffc0203afc:	69e2                	ld	s3,24(sp)
ffffffffc0203afe:	6a42                	ld	s4,16(sp)
ffffffffc0203b00:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203b02:	00003517          	auipc	a0,0x3
ffffffffc0203b06:	78650513          	addi	a0,a0,1926 # ffffffffc0207288 <etext+0x15f2>
}
ffffffffc0203b0a:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203b0c:	e9cfc06f          	j	ffffffffc02001a8 <cprintf>
        assert(vma != NULL);
ffffffffc0203b10:	00003697          	auipc	a3,0x3
ffffffffc0203b14:	60868693          	addi	a3,a3,1544 # ffffffffc0207118 <etext+0x1482>
ffffffffc0203b18:	00003617          	auipc	a2,0x3
ffffffffc0203b1c:	97860613          	addi	a2,a2,-1672 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203b20:	1a000593          	li	a1,416
ffffffffc0203b24:	00003517          	auipc	a0,0x3
ffffffffc0203b28:	51c50513          	addi	a0,a0,1308 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203b2c:	90ffc0ef          	jal	ffffffffc020043a <__panic>
    assert(mm != NULL);
ffffffffc0203b30:	00003697          	auipc	a3,0x3
ffffffffc0203b34:	59868693          	addi	a3,a3,1432 # ffffffffc02070c8 <etext+0x1432>
ffffffffc0203b38:	00003617          	auipc	a2,0x3
ffffffffc0203b3c:	95860613          	addi	a2,a2,-1704 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203b40:	19800593          	li	a1,408
ffffffffc0203b44:	00003517          	auipc	a0,0x3
ffffffffc0203b48:	4fc50513          	addi	a0,a0,1276 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203b4c:	8effc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma != NULL);
ffffffffc0203b50:	00003697          	auipc	a3,0x3
ffffffffc0203b54:	5c868693          	addi	a3,a3,1480 # ffffffffc0207118 <etext+0x1482>
ffffffffc0203b58:	00003617          	auipc	a2,0x3
ffffffffc0203b5c:	93860613          	addi	a2,a2,-1736 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203b60:	1a700593          	li	a1,423
ffffffffc0203b64:	00003517          	auipc	a0,0x3
ffffffffc0203b68:	4dc50513          	addi	a0,a0,1244 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203b6c:	8cffc0ef          	jal	ffffffffc020043a <__panic>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203b70:	00003697          	auipc	a3,0x3
ffffffffc0203b74:	5d068693          	addi	a3,a3,1488 # ffffffffc0207140 <etext+0x14aa>
ffffffffc0203b78:	00003617          	auipc	a2,0x3
ffffffffc0203b7c:	91860613          	addi	a2,a2,-1768 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203b80:	1b100593          	li	a1,433
ffffffffc0203b84:	00003517          	auipc	a0,0x3
ffffffffc0203b88:	4bc50513          	addi	a0,a0,1212 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203b8c:	8affc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203b90:	00003697          	auipc	a3,0x3
ffffffffc0203b94:	66868693          	addi	a3,a3,1640 # ffffffffc02071f8 <etext+0x1562>
ffffffffc0203b98:	00003617          	auipc	a2,0x3
ffffffffc0203b9c:	8f860613          	addi	a2,a2,-1800 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203ba0:	1c300593          	li	a1,451
ffffffffc0203ba4:	00003517          	auipc	a0,0x3
ffffffffc0203ba8:	49c50513          	addi	a0,a0,1180 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203bac:	88ffc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203bb0:	00003697          	auipc	a3,0x3
ffffffffc0203bb4:	61868693          	addi	a3,a3,1560 # ffffffffc02071c8 <etext+0x1532>
ffffffffc0203bb8:	00003617          	auipc	a2,0x3
ffffffffc0203bbc:	8d860613          	addi	a2,a2,-1832 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203bc0:	1c200593          	li	a1,450
ffffffffc0203bc4:	00003517          	auipc	a0,0x3
ffffffffc0203bc8:	47c50513          	addi	a0,a0,1148 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203bcc:	86ffc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma5 == NULL);
ffffffffc0203bd0:	00003697          	auipc	a3,0x3
ffffffffc0203bd4:	5e868693          	addi	a3,a3,1512 # ffffffffc02071b8 <etext+0x1522>
ffffffffc0203bd8:	00003617          	auipc	a2,0x3
ffffffffc0203bdc:	8b860613          	addi	a2,a2,-1864 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203be0:	1c000593          	li	a1,448
ffffffffc0203be4:	00003517          	auipc	a0,0x3
ffffffffc0203be8:	45c50513          	addi	a0,a0,1116 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203bec:	84ffc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma4 == NULL);
ffffffffc0203bf0:	00003697          	auipc	a3,0x3
ffffffffc0203bf4:	5b868693          	addi	a3,a3,1464 # ffffffffc02071a8 <etext+0x1512>
ffffffffc0203bf8:	00003617          	auipc	a2,0x3
ffffffffc0203bfc:	89860613          	addi	a2,a2,-1896 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203c00:	1be00593          	li	a1,446
ffffffffc0203c04:	00003517          	auipc	a0,0x3
ffffffffc0203c08:	43c50513          	addi	a0,a0,1084 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203c0c:	82ffc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma3 == NULL);
ffffffffc0203c10:	00003697          	auipc	a3,0x3
ffffffffc0203c14:	58868693          	addi	a3,a3,1416 # ffffffffc0207198 <etext+0x1502>
ffffffffc0203c18:	00003617          	auipc	a2,0x3
ffffffffc0203c1c:	87860613          	addi	a2,a2,-1928 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203c20:	1bc00593          	li	a1,444
ffffffffc0203c24:	00003517          	auipc	a0,0x3
ffffffffc0203c28:	41c50513          	addi	a0,a0,1052 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203c2c:	80ffc0ef          	jal	ffffffffc020043a <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0203c30:	00003697          	auipc	a3,0x3
ffffffffc0203c34:	4f868693          	addi	a3,a3,1272 # ffffffffc0207128 <etext+0x1492>
ffffffffc0203c38:	00003617          	auipc	a2,0x3
ffffffffc0203c3c:	85860613          	addi	a2,a2,-1960 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203c40:	1af00593          	li	a1,431
ffffffffc0203c44:	00003517          	auipc	a0,0x3
ffffffffc0203c48:	3fc50513          	addi	a0,a0,1020 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203c4c:	feefc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma2 != NULL);
ffffffffc0203c50:	00003697          	auipc	a3,0x3
ffffffffc0203c54:	53868693          	addi	a3,a3,1336 # ffffffffc0207188 <etext+0x14f2>
ffffffffc0203c58:	00003617          	auipc	a2,0x3
ffffffffc0203c5c:	83860613          	addi	a2,a2,-1992 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203c60:	1ba00593          	li	a1,442
ffffffffc0203c64:	00003517          	auipc	a0,0x3
ffffffffc0203c68:	3dc50513          	addi	a0,a0,988 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203c6c:	fcefc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma1 != NULL);
ffffffffc0203c70:	00003697          	auipc	a3,0x3
ffffffffc0203c74:	50868693          	addi	a3,a3,1288 # ffffffffc0207178 <etext+0x14e2>
ffffffffc0203c78:	00003617          	auipc	a2,0x3
ffffffffc0203c7c:	81860613          	addi	a2,a2,-2024 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203c80:	1b800593          	li	a1,440
ffffffffc0203c84:	00003517          	auipc	a0,0x3
ffffffffc0203c88:	3bc50513          	addi	a0,a0,956 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203c8c:	faefc0ef          	jal	ffffffffc020043a <__panic>
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203c90:	6914                	ld	a3,16(a0)
ffffffffc0203c92:	6510                	ld	a2,8(a0)
ffffffffc0203c94:	0004859b          	sext.w	a1,s1
ffffffffc0203c98:	00003517          	auipc	a0,0x3
ffffffffc0203c9c:	59050513          	addi	a0,a0,1424 # ffffffffc0207228 <etext+0x1592>
ffffffffc0203ca0:	d08fc0ef          	jal	ffffffffc02001a8 <cprintf>
        assert(vma_below_5 == NULL);
ffffffffc0203ca4:	00003697          	auipc	a3,0x3
ffffffffc0203ca8:	5ac68693          	addi	a3,a3,1452 # ffffffffc0207250 <etext+0x15ba>
ffffffffc0203cac:	00002617          	auipc	a2,0x2
ffffffffc0203cb0:	7e460613          	addi	a2,a2,2020 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0203cb4:	1cd00593          	li	a1,461
ffffffffc0203cb8:	00003517          	auipc	a0,0x3
ffffffffc0203cbc:	38850513          	addi	a0,a0,904 # ffffffffc0207040 <etext+0x13aa>
ffffffffc0203cc0:	f7afc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203cc4 <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc0203cc4:	7179                	addi	sp,sp,-48
ffffffffc0203cc6:	f022                	sd	s0,32(sp)
ffffffffc0203cc8:	f406                	sd	ra,40(sp)
ffffffffc0203cca:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc0203ccc:	c535                	beqz	a0,ffffffffc0203d38 <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc0203cce:	002007b7          	lui	a5,0x200
ffffffffc0203cd2:	04f5ee63          	bltu	a1,a5,ffffffffc0203d2e <user_mem_check+0x6a>
ffffffffc0203cd6:	ec26                	sd	s1,24(sp)
ffffffffc0203cd8:	00c584b3          	add	s1,a1,a2
ffffffffc0203cdc:	0695fc63          	bgeu	a1,s1,ffffffffc0203d54 <user_mem_check+0x90>
ffffffffc0203ce0:	4785                	li	a5,1
ffffffffc0203ce2:	07fe                	slli	a5,a5,0x1f
ffffffffc0203ce4:	0697e863          	bltu	a5,s1,ffffffffc0203d54 <user_mem_check+0x90>
ffffffffc0203ce8:	e84a                	sd	s2,16(sp)
ffffffffc0203cea:	e44e                	sd	s3,8(sp)
ffffffffc0203cec:	e052                	sd	s4,0(sp)
ffffffffc0203cee:	892a                	mv	s2,a0
ffffffffc0203cf0:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203cf2:	6a05                	lui	s4,0x1
ffffffffc0203cf4:	a821                	j	ffffffffc0203d0c <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203cf6:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203cfa:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203cfc:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203cfe:	c685                	beqz	a3,ffffffffc0203d26 <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203d00:	c399                	beqz	a5,ffffffffc0203d06 <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203d02:	02e46263          	bltu	s0,a4,ffffffffc0203d26 <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0203d06:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0203d08:	04947863          	bgeu	s0,s1,ffffffffc0203d58 <user_mem_check+0x94>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0203d0c:	85a2                	mv	a1,s0
ffffffffc0203d0e:	854a                	mv	a0,s2
ffffffffc0203d10:	f70ff0ef          	jal	ffffffffc0203480 <find_vma>
ffffffffc0203d14:	c909                	beqz	a0,ffffffffc0203d26 <user_mem_check+0x62>
ffffffffc0203d16:	6518                	ld	a4,8(a0)
ffffffffc0203d18:	00e46763          	bltu	s0,a4,ffffffffc0203d26 <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203d1c:	4d1c                	lw	a5,24(a0)
ffffffffc0203d1e:	fc099ce3          	bnez	s3,ffffffffc0203cf6 <user_mem_check+0x32>
ffffffffc0203d22:	8b85                	andi	a5,a5,1
ffffffffc0203d24:	f3ed                	bnez	a5,ffffffffc0203d06 <user_mem_check+0x42>
ffffffffc0203d26:	64e2                	ld	s1,24(sp)
ffffffffc0203d28:	6942                	ld	s2,16(sp)
ffffffffc0203d2a:	69a2                	ld	s3,8(sp)
ffffffffc0203d2c:	6a02                	ld	s4,0(sp)
            return 0;
ffffffffc0203d2e:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203d30:	70a2                	ld	ra,40(sp)
ffffffffc0203d32:	7402                	ld	s0,32(sp)
ffffffffc0203d34:	6145                	addi	sp,sp,48
ffffffffc0203d36:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203d38:	c02007b7          	lui	a5,0xc0200
ffffffffc0203d3c:	4501                	li	a0,0
ffffffffc0203d3e:	fef5e9e3          	bltu	a1,a5,ffffffffc0203d30 <user_mem_check+0x6c>
ffffffffc0203d42:	962e                	add	a2,a2,a1
ffffffffc0203d44:	fec5f6e3          	bgeu	a1,a2,ffffffffc0203d30 <user_mem_check+0x6c>
ffffffffc0203d48:	c8000537          	lui	a0,0xc8000
ffffffffc0203d4c:	0505                	addi	a0,a0,1 # ffffffffc8000001 <end+0x7d50ba1>
ffffffffc0203d4e:	00a63533          	sltu	a0,a2,a0
ffffffffc0203d52:	bff9                	j	ffffffffc0203d30 <user_mem_check+0x6c>
ffffffffc0203d54:	64e2                	ld	s1,24(sp)
ffffffffc0203d56:	bfe1                	j	ffffffffc0203d2e <user_mem_check+0x6a>
ffffffffc0203d58:	64e2                	ld	s1,24(sp)
ffffffffc0203d5a:	6942                	ld	s2,16(sp)
ffffffffc0203d5c:	69a2                	ld	s3,8(sp)
ffffffffc0203d5e:	6a02                	ld	s4,0(sp)
        return 1;
ffffffffc0203d60:	4505                	li	a0,1
ffffffffc0203d62:	b7f9                	j	ffffffffc0203d30 <user_mem_check+0x6c>

ffffffffc0203d64 <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc0203d64:	8526                	mv	a0,s1
	jalr s0
ffffffffc0203d66:	9402                	jalr	s0

	jal do_exit
ffffffffc0203d68:	786000ef          	jal	ffffffffc02044ee <do_exit>

ffffffffc0203d6c <alloc_proc>:

//lab5 function2 2412101 update alloc_proc
//lab6 function1-1 2412101 update alloc_proc
static struct proc_struct *
alloc_proc(void)
{
ffffffffc0203d6c:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203d6e:	14800513          	li	a0,328
{
ffffffffc0203d72:	e022                	sd	s0,0(sp)
ffffffffc0203d74:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203d76:	d09fd0ef          	jal	ffffffffc0201a7e <kmalloc>
ffffffffc0203d7a:	842a                	mv	s0,a0
    if (proc != NULL) {
ffffffffc0203d7c:	c141                	beqz	a0,ffffffffc0203dfc <alloc_proc+0x90>
        proc->state = PROC_UNINIT;
ffffffffc0203d7e:	57fd                	li	a5,-1
ffffffffc0203d80:	1782                	slli	a5,a5,0x20
ffffffffc0203d82:	e11c                	sd	a5,0(a0)
        proc->pid = -1;
        proc->runs = 0;
ffffffffc0203d84:	00052423          	sw	zero,8(a0)
        proc->kstack = 0;
ffffffffc0203d88:	00053823          	sd	zero,16(a0)
        proc->need_resched = 0;
ffffffffc0203d8c:	00053c23          	sd	zero,24(a0)
        proc->parent = NULL;
ffffffffc0203d90:	02053023          	sd	zero,32(a0)
        proc->mm = NULL;
ffffffffc0203d94:	02053423          	sd	zero,40(a0)
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc0203d98:	07000613          	li	a2,112
ffffffffc0203d9c:	4581                	li	a1,0
ffffffffc0203d9e:	03050513          	addi	a0,a0,48
ffffffffc0203da2:	6cb010ef          	jal	ffffffffc0205c6c <memset>
        proc->tf = NULL;
        proc->pgdir = boot_pgdir_pa;
ffffffffc0203da6:	000ab797          	auipc	a5,0xab
ffffffffc0203daa:	6627b783          	ld	a5,1634(a5) # ffffffffc02af408 <boot_pgdir_pa>
        proc->tf = NULL;
ffffffffc0203dae:	0a043023          	sd	zero,160(s0)
        proc->flags = 0;
ffffffffc0203db2:	0a042823          	sw	zero,176(s0)
        proc->pgdir = boot_pgdir_pa;
ffffffffc0203db6:	f45c                	sd	a5,168(s0)
        memset(proc->name, 0, sizeof(proc->name));
ffffffffc0203db8:	0b440513          	addi	a0,s0,180
ffffffffc0203dbc:	4641                	li	a2,16
ffffffffc0203dbe:	4581                	li	a1,0
ffffffffc0203dc0:	6ad010ef          	jal	ffffffffc0205c6c <memset>
        proc->cptr = proc->yptr = proc->optr = NULL;
        proc->rq = NULL;
        list_init(&proc->run_link);
        proc->time_slice = 0;
        skew_heap_init(&proc->lab6_run_pool);
        proc->lab6_stride = 0;
ffffffffc0203dc4:	4785                	li	a5,1
        list_init(&proc->run_link);
ffffffffc0203dc6:	11040713          	addi	a4,s0,272
        proc->lab6_stride = 0;
ffffffffc0203dca:	1782                	slli	a5,a5,0x20
        proc->exit_code = 0;
ffffffffc0203dcc:	0e043423          	sd	zero,232(s0)
        proc->cptr = proc->yptr = proc->optr = NULL;
ffffffffc0203dd0:	0e043823          	sd	zero,240(s0)
ffffffffc0203dd4:	0e043c23          	sd	zero,248(s0)
ffffffffc0203dd8:	10043023          	sd	zero,256(s0)
        proc->rq = NULL;
ffffffffc0203ddc:	10043423          	sd	zero,264(s0)
        proc->time_slice = 0;
ffffffffc0203de0:	12042023          	sw	zero,288(s0)
     compare_f comp) __attribute__((always_inline));

static inline void
skew_heap_init(skew_heap_entry_t *a)
{
     a->left = a->right = a->parent = NULL;
ffffffffc0203de4:	12043423          	sd	zero,296(s0)
ffffffffc0203de8:	12043c23          	sd	zero,312(s0)
ffffffffc0203dec:	12043823          	sd	zero,304(s0)
        proc->lab6_stride = 0;
ffffffffc0203df0:	14f43023          	sd	a5,320(s0)
    elm->prev = elm->next = elm;
ffffffffc0203df4:	10e43c23          	sd	a4,280(s0)
ffffffffc0203df8:	10e43823          	sd	a4,272(s0)
        proc->lab6_priority = 1;
    }
    return proc;
}
ffffffffc0203dfc:	60a2                	ld	ra,8(sp)
ffffffffc0203dfe:	8522                	mv	a0,s0
ffffffffc0203e00:	6402                	ld	s0,0(sp)
ffffffffc0203e02:	0141                	addi	sp,sp,16
ffffffffc0203e04:	8082                	ret

ffffffffc0203e06 <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0203e06:	000ab797          	auipc	a5,0xab
ffffffffc0203e0a:	6327b783          	ld	a5,1586(a5) # ffffffffc02af438 <current>
ffffffffc0203e0e:	73c8                	ld	a0,160(a5)
ffffffffc0203e10:	fddfc06f          	j	ffffffffc0200dec <forkrets>

ffffffffc0203e14 <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc0203e14:	6d14                	ld	a3,24(a0)
}

// put_pgdir - free the memory space of PDT
static void
put_pgdir(struct mm_struct *mm)
{
ffffffffc0203e16:	1141                	addi	sp,sp,-16
ffffffffc0203e18:	e406                	sd	ra,8(sp)
ffffffffc0203e1a:	c02007b7          	lui	a5,0xc0200
ffffffffc0203e1e:	02f6ee63          	bltu	a3,a5,ffffffffc0203e5a <put_pgdir+0x46>
ffffffffc0203e22:	000ab717          	auipc	a4,0xab
ffffffffc0203e26:	5f673703          	ld	a4,1526(a4) # ffffffffc02af418 <va_pa_offset>
    if (PPN(pa) >= npage)
ffffffffc0203e2a:	000ab797          	auipc	a5,0xab
ffffffffc0203e2e:	5f67b783          	ld	a5,1526(a5) # ffffffffc02af420 <npage>
    return pa2page(PADDR(kva));
ffffffffc0203e32:	8e99                	sub	a3,a3,a4
    if (PPN(pa) >= npage)
ffffffffc0203e34:	82b1                	srli	a3,a3,0xc
ffffffffc0203e36:	02f6fe63          	bgeu	a3,a5,ffffffffc0203e72 <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0203e3a:	00004797          	auipc	a5,0x4
ffffffffc0203e3e:	33e7b783          	ld	a5,830(a5) # ffffffffc0208178 <nbase>
ffffffffc0203e42:	000ab517          	auipc	a0,0xab
ffffffffc0203e46:	5e653503          	ld	a0,1510(a0) # ffffffffc02af428 <pages>
    free_page(kva2page(mm->pgdir));
}
ffffffffc0203e4a:	60a2                	ld	ra,8(sp)
ffffffffc0203e4c:	8e9d                	sub	a3,a3,a5
ffffffffc0203e4e:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0203e50:	4585                	li	a1,1
ffffffffc0203e52:	9536                	add	a0,a0,a3
}
ffffffffc0203e54:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc0203e56:	f6bfd06f          	j	ffffffffc0201dc0 <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0203e5a:	00003617          	auipc	a2,0x3
ffffffffc0203e5e:	a9e60613          	addi	a2,a2,-1378 # ffffffffc02068f8 <etext+0xc62>
ffffffffc0203e62:	07700593          	li	a1,119
ffffffffc0203e66:	00003517          	auipc	a0,0x3
ffffffffc0203e6a:	a1250513          	addi	a0,a0,-1518 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0203e6e:	dccfc0ef          	jal	ffffffffc020043a <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0203e72:	00003617          	auipc	a2,0x3
ffffffffc0203e76:	aae60613          	addi	a2,a2,-1362 # ffffffffc0206920 <etext+0xc8a>
ffffffffc0203e7a:	06900593          	li	a1,105
ffffffffc0203e7e:	00003517          	auipc	a0,0x3
ffffffffc0203e82:	9fa50513          	addi	a0,a0,-1542 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0203e86:	db4fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203e8a <proc_run>:
void proc_run(struct proc_struct *proc) {
ffffffffc0203e8a:	7179                	addi	sp,sp,-48
ffffffffc0203e8c:	f026                	sd	s1,32(sp)
    if (proc == current) return;
ffffffffc0203e8e:	000ab497          	auipc	s1,0xab
ffffffffc0203e92:	5aa48493          	addi	s1,s1,1450 # ffffffffc02af438 <current>
ffffffffc0203e96:	6094                	ld	a3,0(s1)
void proc_run(struct proc_struct *proc) {
ffffffffc0203e98:	f406                	sd	ra,40(sp)
    if (proc == current) return;
ffffffffc0203e9a:	02a68b63          	beq	a3,a0,ffffffffc0203ed0 <proc_run+0x46>
ffffffffc0203e9e:	ec4a                	sd	s2,24(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203ea0:	100027f3          	csrr	a5,sstatus
ffffffffc0203ea4:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0203ea6:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203ea8:	ef95                	bnez	a5,ffffffffc0203ee4 <proc_run+0x5a>
    write_csr(satp, ((uintptr_t)8 << 60) | (proc->pgdir >> PGSHIFT));
ffffffffc0203eaa:	755c                	ld	a5,168(a0)
ffffffffc0203eac:	577d                	li	a4,-1
ffffffffc0203eae:	177e                	slli	a4,a4,0x3f
ffffffffc0203eb0:	83b1                	srli	a5,a5,0xc
    current = proc;
ffffffffc0203eb2:	e088                	sd	a0,0(s1)
    write_csr(satp, ((uintptr_t)8 << 60) | (proc->pgdir >> PGSHIFT));
ffffffffc0203eb4:	8fd9                	or	a5,a5,a4
ffffffffc0203eb6:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0203eba:	12000073          	sfence.vma
    switch_to(&prev->context, &proc->context);
ffffffffc0203ebe:	03050593          	addi	a1,a0,48
ffffffffc0203ec2:	03068513          	addi	a0,a3,48
ffffffffc0203ec6:	7fb000ef          	jal	ffffffffc0204ec0 <switch_to>
    if (flag)
ffffffffc0203eca:	00091763          	bnez	s2,ffffffffc0203ed8 <proc_run+0x4e>
ffffffffc0203ece:	6962                	ld	s2,24(sp)
}
ffffffffc0203ed0:	70a2                	ld	ra,40(sp)
ffffffffc0203ed2:	7482                	ld	s1,32(sp)
ffffffffc0203ed4:	6145                	addi	sp,sp,48
ffffffffc0203ed6:	8082                	ret
        intr_enable();
ffffffffc0203ed8:	6962                	ld	s2,24(sp)
ffffffffc0203eda:	70a2                	ld	ra,40(sp)
ffffffffc0203edc:	7482                	ld	s1,32(sp)
ffffffffc0203ede:	6145                	addi	sp,sp,48
ffffffffc0203ee0:	a49fc06f          	j	ffffffffc0200928 <intr_enable>
ffffffffc0203ee4:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203ee6:	a49fc0ef          	jal	ffffffffc020092e <intr_disable>
    struct proc_struct *prev = current;
ffffffffc0203eea:	6094                	ld	a3,0(s1)
        return 1;
ffffffffc0203eec:	6522                	ld	a0,8(sp)
ffffffffc0203eee:	4905                	li	s2,1
ffffffffc0203ef0:	bf6d                	j	ffffffffc0203eaa <proc_run+0x20>

ffffffffc0203ef2 <cpu_idle>:
void cpu_idle(void) {
ffffffffc0203ef2:	1141                	addi	sp,sp,-16
ffffffffc0203ef4:	e022                	sd	s0,0(sp)
ffffffffc0203ef6:	e406                	sd	ra,8(sp)
ffffffffc0203ef8:	000ab417          	auipc	s0,0xab
ffffffffc0203efc:	54040413          	addi	s0,s0,1344 # ffffffffc02af438 <current>
        if (current->need_resched) schedule();
ffffffffc0203f00:	6018                	ld	a4,0(s0)
ffffffffc0203f02:	6f1c                	ld	a5,24(a4)
ffffffffc0203f04:	dffd                	beqz	a5,ffffffffc0203f02 <cpu_idle+0x10>
ffffffffc0203f06:	6ae010ef          	jal	ffffffffc02055b4 <schedule>
ffffffffc0203f0a:	bfdd                	j	ffffffffc0203f00 <cpu_idle+0xe>

ffffffffc0203f0c <do_fork>:
//lab5 function2 2412101
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf)
{
    int ret = -E_NO_FREE_PROC;
    struct proc_struct *proc;
    if (nr_process >= MAX_PROCESS) {
ffffffffc0203f0c:	000ab797          	auipc	a5,0xab
ffffffffc0203f10:	5247a783          	lw	a5,1316(a5) # ffffffffc02af430 <nr_process>
{
ffffffffc0203f14:	7119                	addi	sp,sp,-128
ffffffffc0203f16:	e8d2                	sd	s4,80(sp)
ffffffffc0203f18:	fc86                	sd	ra,120(sp)
    if (nr_process >= MAX_PROCESS) {
ffffffffc0203f1a:	6a05                	lui	s4,0x1
ffffffffc0203f1c:	3747d663          	bge	a5,s4,ffffffffc0204288 <do_fork+0x37c>
ffffffffc0203f20:	f8a2                	sd	s0,112(sp)
ffffffffc0203f22:	f4a6                	sd	s1,104(sp)
ffffffffc0203f24:	f0ca                	sd	s2,96(sp)
ffffffffc0203f26:	ecce                	sd	s3,88(sp)
ffffffffc0203f28:	892a                	mv	s2,a0
ffffffffc0203f2a:	89ae                	mv	s3,a1
ffffffffc0203f2c:	84b2                	mv	s1,a2
        goto fork_out;
    }
    ret = -E_NO_MEM;
    if ((proc = alloc_proc()) == NULL) {
ffffffffc0203f2e:	e3fff0ef          	jal	ffffffffc0203d6c <alloc_proc>
ffffffffc0203f32:	842a                	mv	s0,a0
ffffffffc0203f34:	32050b63          	beqz	a0,ffffffffc020426a <do_fork+0x35e>
ffffffffc0203f38:	f862                	sd	s8,48(sp)
        goto fork_out;
    }
    proc->parent = current;
ffffffffc0203f3a:	000abc17          	auipc	s8,0xab
ffffffffc0203f3e:	4fec0c13          	addi	s8,s8,1278 # ffffffffc02af438 <current>
ffffffffc0203f42:	000c3783          	ld	a5,0(s8)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0203f46:	4509                	li	a0,2
    proc->parent = current;
ffffffffc0203f48:	f01c                	sd	a5,32(s0)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0203f4a:	e39fd0ef          	jal	ffffffffc0201d82 <alloc_pages>
    if (page != NULL)
ffffffffc0203f4e:	30050a63          	beqz	a0,ffffffffc0204262 <do_fork+0x356>
ffffffffc0203f52:	e4d6                	sd	s5,72(sp)
    return page - pages + nbase;
ffffffffc0203f54:	000aba97          	auipc	s5,0xab
ffffffffc0203f58:	4d4a8a93          	addi	s5,s5,1236 # ffffffffc02af428 <pages>
ffffffffc0203f5c:	000ab703          	ld	a4,0(s5)
ffffffffc0203f60:	e0da                	sd	s6,64(sp)
ffffffffc0203f62:	00004b17          	auipc	s6,0x4
ffffffffc0203f66:	216b0b13          	addi	s6,s6,534 # ffffffffc0208178 <nbase>
ffffffffc0203f6a:	000b3783          	ld	a5,0(s6)
ffffffffc0203f6e:	40e506b3          	sub	a3,a0,a4
ffffffffc0203f72:	fc5e                	sd	s7,56(sp)
    return KADDR(page2pa(page));
ffffffffc0203f74:	000abb97          	auipc	s7,0xab
ffffffffc0203f78:	4acb8b93          	addi	s7,s7,1196 # ffffffffc02af420 <npage>
ffffffffc0203f7c:	ec6e                	sd	s11,24(sp)
    return page - pages + nbase;
ffffffffc0203f7e:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0203f80:	5dfd                	li	s11,-1
ffffffffc0203f82:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0203f86:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc0203f88:	00cddd93          	srli	s11,s11,0xc
ffffffffc0203f8c:	01b6f633          	and	a2,a3,s11
ffffffffc0203f90:	f06a                	sd	s10,32(sp)
    return page2ppn(page) << PGSHIFT;
ffffffffc0203f92:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0203f94:	34e67063          	bgeu	a2,a4,ffffffffc02042d4 <do_fork+0x3c8>
    struct mm_struct *mm, *oldmm = current->mm;
ffffffffc0203f98:	000c3603          	ld	a2,0(s8)
ffffffffc0203f9c:	000abc17          	auipc	s8,0xab
ffffffffc0203fa0:	47cc0c13          	addi	s8,s8,1148 # ffffffffc02af418 <va_pa_offset>
ffffffffc0203fa4:	000c3703          	ld	a4,0(s8)
ffffffffc0203fa8:	02863d03          	ld	s10,40(a2)
ffffffffc0203fac:	96ba                	add	a3,a3,a4
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc0203fae:	e814                	sd	a3,16(s0)
    if (oldmm == NULL) {
ffffffffc0203fb0:	2c0d0963          	beqz	s10,ffffffffc0204282 <do_fork+0x376>
    if (clone_flags & CLONE_VM) {
ffffffffc0203fb4:	e43e                	sd	a5,8(sp)
ffffffffc0203fb6:	10097913          	andi	s2,s2,256
ffffffffc0203fba:	18090863          	beqz	s2,ffffffffc020414a <do_fork+0x23e>
}

static inline int
mm_count_inc(struct mm_struct *mm)
{
    mm->mm_count += 1;
ffffffffc0203fbe:	030d2703          	lw	a4,48(s10) # 40000030 <_binary_obj___user_matrix_out_size+0x3fff5178>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0203fc2:	018d3783          	ld	a5,24(s10)
ffffffffc0203fc6:	c02006b7          	lui	a3,0xc0200
ffffffffc0203fca:	2705                	addiw	a4,a4,1
ffffffffc0203fcc:	02ed2823          	sw	a4,48(s10)
    proc->mm = mm;
ffffffffc0203fd0:	03a43423          	sd	s10,40(s0)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0203fd4:	32d7e963          	bltu	a5,a3,ffffffffc0204306 <do_fork+0x3fa>
ffffffffc0203fd8:	000c3703          	ld	a4,0(s8)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE) - 1;
ffffffffc0203fdc:	6814                	ld	a3,16(s0)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0203fde:	8f99                	sub	a5,a5,a4
ffffffffc0203fe0:	f45c                	sd	a5,168(s0)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE) - 1;
ffffffffc0203fe2:	6789                	lui	a5,0x2
ffffffffc0203fe4:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_softint_out_size-0x6ab8>
ffffffffc0203fe8:	96be                	add	a3,a3,a5
ffffffffc0203fea:	f054                	sd	a3,160(s0)
    *proc->tf = *tf;
ffffffffc0203fec:	87b6                	mv	a5,a3
ffffffffc0203fee:	12048713          	addi	a4,s1,288
ffffffffc0203ff2:	0004b803          	ld	a6,0(s1)
ffffffffc0203ff6:	6488                	ld	a0,8(s1)
ffffffffc0203ff8:	688c                	ld	a1,16(s1)
ffffffffc0203ffa:	6c90                	ld	a2,24(s1)
ffffffffc0203ffc:	0107b023          	sd	a6,0(a5)
ffffffffc0204000:	e788                	sd	a0,8(a5)
ffffffffc0204002:	eb8c                	sd	a1,16(a5)
ffffffffc0204004:	ef90                	sd	a2,24(a5)
ffffffffc0204006:	02048493          	addi	s1,s1,32
ffffffffc020400a:	02078793          	addi	a5,a5,32
ffffffffc020400e:	fee492e3          	bne	s1,a4,ffffffffc0203ff2 <do_fork+0xe6>
    proc->tf->gpr.a0 = 0;
ffffffffc0204012:	0406b823          	sd	zero,80(a3) # ffffffffc0200050 <kern_init+0x6>
    proc->tf->gpr.sp = esp != 0 ? esp : (uintptr_t)proc->tf;
ffffffffc0204016:	1a098b63          	beqz	s3,ffffffffc02041cc <do_fork+0x2c0>
ffffffffc020401a:	0136b823          	sd	s3,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc020401e:	00000797          	auipc	a5,0x0
ffffffffc0204022:	de878793          	addi	a5,a5,-536 # ffffffffc0203e06 <forkret>
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc0204026:	fc14                	sd	a3,56(s0)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc0204028:	f81c                	sd	a5,48(s0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020402a:	100027f3          	csrr	a5,sstatus
ffffffffc020402e:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204030:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204032:	1a079c63          	bnez	a5,ffffffffc02041ea <do_fork+0x2de>
    if (++last_pid >= MAX_PID)
ffffffffc0204036:	000a7517          	auipc	a0,0xa7
ffffffffc020403a:	f4652503          	lw	a0,-186(a0) # ffffffffc02aaf7c <last_pid.1>
ffffffffc020403e:	000a7897          	auipc	a7,0xa7
ffffffffc0204042:	f3e88893          	addi	a7,a7,-194 # ffffffffc02aaf7c <last_pid.1>
ffffffffc0204046:	6789                	lui	a5,0x2
ffffffffc0204048:	2505                	addiw	a0,a0,1
ffffffffc020404a:	00a8a023          	sw	a0,0(a7)
ffffffffc020404e:	1af55f63          	bge	a0,a5,ffffffffc020420c <do_fork+0x300>
    if (last_pid >= next_safe)
ffffffffc0204052:	000a7797          	auipc	a5,0xa7
ffffffffc0204056:	f267a783          	lw	a5,-218(a5) # ffffffffc02aaf78 <next_safe.0>
ffffffffc020405a:	000ab497          	auipc	s1,0xab
ffffffffc020405e:	33e48493          	addi	s1,s1,830 # ffffffffc02af398 <proc_list>
ffffffffc0204062:	06f54363          	blt	a0,a5,ffffffffc02040c8 <do_fork+0x1bc>
    return listelm->next;
ffffffffc0204066:	000ab497          	auipc	s1,0xab
ffffffffc020406a:	33248493          	addi	s1,s1,818 # ffffffffc02af398 <proc_list>
ffffffffc020406e:	0084b303          	ld	t1,8(s1)
        next_safe = MAX_PID;
ffffffffc0204072:	000a7e17          	auipc	t3,0xa7
ffffffffc0204076:	f06e0e13          	addi	t3,t3,-250 # ffffffffc02aaf78 <next_safe.0>
ffffffffc020407a:	6789                	lui	a5,0x2
ffffffffc020407c:	00fe2023          	sw	a5,0(t3)
ffffffffc0204080:	86aa                	mv	a3,a0
ffffffffc0204082:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc0204084:	02930e63          	beq	t1,s1,ffffffffc02040c0 <do_fork+0x1b4>
ffffffffc0204088:	882e                	mv	a6,a1
ffffffffc020408a:	879a                	mv	a5,t1
ffffffffc020408c:	6609                	lui	a2,0x2
ffffffffc020408e:	a811                	j	ffffffffc02040a2 <do_fork+0x196>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc0204090:	00e6d663          	bge	a3,a4,ffffffffc020409c <do_fork+0x190>
ffffffffc0204094:	00c75463          	bge	a4,a2,ffffffffc020409c <do_fork+0x190>
                next_safe = proc->pid;
ffffffffc0204098:	863a                	mv	a2,a4
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc020409a:	4805                	li	a6,1
ffffffffc020409c:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc020409e:	00978d63          	beq	a5,s1,ffffffffc02040b8 <do_fork+0x1ac>
            if (proc->pid == last_pid)
ffffffffc02040a2:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_softint_out_size-0x6a5c>
ffffffffc02040a6:	fed715e3          	bne	a4,a3,ffffffffc0204090 <do_fork+0x184>
                if (++last_pid >= next_safe)
ffffffffc02040aa:	2685                	addiw	a3,a3,1
ffffffffc02040ac:	1cc6d563          	bge	a3,a2,ffffffffc0204276 <do_fork+0x36a>
ffffffffc02040b0:	679c                	ld	a5,8(a5)
ffffffffc02040b2:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc02040b4:	fe9797e3          	bne	a5,s1,ffffffffc02040a2 <do_fork+0x196>
ffffffffc02040b8:	00080463          	beqz	a6,ffffffffc02040c0 <do_fork+0x1b4>
ffffffffc02040bc:	00ce2023          	sw	a2,0(t3)
ffffffffc02040c0:	c581                	beqz	a1,ffffffffc02040c8 <do_fork+0x1bc>
ffffffffc02040c2:	00d8a023          	sw	a3,0(a7)
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc02040c6:	8536                	mv	a0,a3
    }
    copy_thread(proc, stack, tf);
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        proc->pid = get_pid();
ffffffffc02040c8:	c048                	sw	a0,4(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc02040ca:	45a9                	li	a1,10
ffffffffc02040cc:	6fa010ef          	jal	ffffffffc02057c6 <hash32>
ffffffffc02040d0:	02051793          	slli	a5,a0,0x20
ffffffffc02040d4:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02040d8:	000a7797          	auipc	a5,0xa7
ffffffffc02040dc:	2c078793          	addi	a5,a5,704 # ffffffffc02ab398 <hash_list>
ffffffffc02040e0:	953e                	add	a0,a0,a5
    __list_add(elm, listelm, listelm->next);
ffffffffc02040e2:	6510                	ld	a2,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc02040e4:	7018                	ld	a4,32(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc02040e6:	0d840793          	addi	a5,s0,216
    prev->next = next->prev = elm;
ffffffffc02040ea:	e21c                	sd	a5,0(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc02040ec:	6494                	ld	a3,8(s1)
    prev->next = next->prev = elm;
ffffffffc02040ee:	e51c                	sd	a5,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc02040f0:	7b7c                	ld	a5,240(a4)
    elm->next = next;
ffffffffc02040f2:	f070                	sd	a2,224(s0)
    elm->prev = prev;
ffffffffc02040f4:	ec68                	sd	a0,216(s0)
    list_add(&proc_list, &(proc->list_link));
ffffffffc02040f6:	0c840613          	addi	a2,s0,200
    prev->next = next->prev = elm;
ffffffffc02040fa:	e290                	sd	a2,0(a3)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc02040fc:	10f43023          	sd	a5,256(s0)
ffffffffc0204100:	e490                	sd	a2,8(s1)
    elm->next = next;
ffffffffc0204102:	e874                	sd	a3,208(s0)
    elm->prev = prev;
ffffffffc0204104:	e464                	sd	s1,200(s0)
    proc->yptr = NULL;
ffffffffc0204106:	0e043c23          	sd	zero,248(s0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020410a:	c391                	beqz	a5,ffffffffc020410e <do_fork+0x202>
        proc->optr->yptr = proc;
ffffffffc020410c:	ffe0                	sd	s0,248(a5)
    nr_process++;
ffffffffc020410e:	000ab797          	auipc	a5,0xab
ffffffffc0204112:	3227a783          	lw	a5,802(a5) # ffffffffc02af430 <nr_process>
    proc->parent->cptr = proc;
ffffffffc0204116:	fb60                	sd	s0,240(a4)
    nr_process++;
ffffffffc0204118:	2785                	addiw	a5,a5,1
ffffffffc020411a:	000ab717          	auipc	a4,0xab
ffffffffc020411e:	30f72b23          	sw	a5,790(a4) # ffffffffc02af430 <nr_process>
    if (flag)
ffffffffc0204122:	0e091963          	bnez	s2,ffffffffc0204214 <do_fork+0x308>
        hash_proc(proc);
        set_links(proc);
    }
    local_intr_restore(intr_flag);
    wakeup_proc(proc);
ffffffffc0204126:	8522                	mv	a0,s0
ffffffffc0204128:	38a010ef          	jal	ffffffffc02054b2 <wakeup_proc>
    ret = proc->pid;
ffffffffc020412c:	4048                	lw	a0,4(s0)
ffffffffc020412e:	74a6                	ld	s1,104(sp)
ffffffffc0204130:	7446                	ld	s0,112(sp)
ffffffffc0204132:	7906                	ld	s2,96(sp)
ffffffffc0204134:	69e6                	ld	s3,88(sp)
ffffffffc0204136:	6aa6                	ld	s5,72(sp)
ffffffffc0204138:	6b06                	ld	s6,64(sp)
ffffffffc020413a:	7be2                	ld	s7,56(sp)
ffffffffc020413c:	7c42                	ld	s8,48(sp)
ffffffffc020413e:	7d02                	ld	s10,32(sp)
ffffffffc0204140:	6de2                	ld	s11,24(sp)
bad_fork_cleanup_kstack:
    put_kstack(proc);
bad_fork_cleanup_proc:
    kfree(proc);
    goto fork_out;
}
ffffffffc0204142:	70e6                	ld	ra,120(sp)
ffffffffc0204144:	6a46                	ld	s4,80(sp)
ffffffffc0204146:	6109                	addi	sp,sp,128
ffffffffc0204148:	8082                	ret
ffffffffc020414a:	f466                	sd	s9,40(sp)
    if ((mm = mm_create()) == NULL) {
ffffffffc020414c:	b04ff0ef          	jal	ffffffffc0203450 <mm_create>
ffffffffc0204150:	8caa                	mv	s9,a0
ffffffffc0204152:	c971                	beqz	a0,ffffffffc0204226 <do_fork+0x31a>
    if ((page = alloc_page()) == NULL)
ffffffffc0204154:	4505                	li	a0,1
ffffffffc0204156:	c2dfd0ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc020415a:	c179                	beqz	a0,ffffffffc0204220 <do_fork+0x314>
    return page - pages + nbase;
ffffffffc020415c:	000ab683          	ld	a3,0(s5)
ffffffffc0204160:	67a2                	ld	a5,8(sp)
    return KADDR(page2pa(page));
ffffffffc0204162:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0204166:	40d506b3          	sub	a3,a0,a3
ffffffffc020416a:	8699                	srai	a3,a3,0x6
ffffffffc020416c:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc020416e:	01b6fdb3          	and	s11,a3,s11
    return page2ppn(page) << PGSHIFT;
ffffffffc0204172:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204174:	16edfd63          	bgeu	s11,a4,ffffffffc02042ee <do_fork+0x3e2>
ffffffffc0204178:	000c3783          	ld	a5,0(s8)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc020417c:	000ab597          	auipc	a1,0xab
ffffffffc0204180:	2945b583          	ld	a1,660(a1) # ffffffffc02af410 <boot_pgdir_va>
ffffffffc0204184:	8652                	mv	a2,s4
ffffffffc0204186:	00f68933          	add	s2,a3,a5
ffffffffc020418a:	854a                	mv	a0,s2
ffffffffc020418c:	2f3010ef          	jal	ffffffffc0205c7e <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc0204190:	038d0a13          	addi	s4,s10,56
    mm->pgdir = pgdir;
ffffffffc0204194:	012cbc23          	sd	s2,24(s9)
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0204198:	4785                	li	a5,1
ffffffffc020419a:	40fa37af          	amoor.d	a5,a5,(s4)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc020419e:	8b85                	andi	a5,a5,1
ffffffffc02041a0:	4905                	li	s2,1
ffffffffc02041a2:	c799                	beqz	a5,ffffffffc02041b0 <do_fork+0x2a4>
    {
        schedule();
ffffffffc02041a4:	410010ef          	jal	ffffffffc02055b4 <schedule>
ffffffffc02041a8:	412a37af          	amoor.d	a5,s2,(s4)
    while (!try_lock(lock))
ffffffffc02041ac:	8b85                	andi	a5,a5,1
ffffffffc02041ae:	fbfd                	bnez	a5,ffffffffc02041a4 <do_fork+0x298>
        ret = dup_mmap(mm, oldmm);
ffffffffc02041b0:	85ea                	mv	a1,s10
ffffffffc02041b2:	8566                	mv	a0,s9
ffffffffc02041b4:	d8aff0ef          	jal	ffffffffc020373e <dup_mmap>
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02041b8:	57f9                	li	a5,-2
ffffffffc02041ba:	60fa37af          	amoand.d	a5,a5,(s4)
ffffffffc02041be:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc02041c0:	0e078e63          	beqz	a5,ffffffffc02042bc <do_fork+0x3b0>
    if ((mm = mm_create()) == NULL) {
ffffffffc02041c4:	8d66                	mv	s10,s9
    if (ret != 0) {
ffffffffc02041c6:	e931                	bnez	a0,ffffffffc020421a <do_fork+0x30e>
ffffffffc02041c8:	7ca2                	ld	s9,40(sp)
ffffffffc02041ca:	bbd5                	j	ffffffffc0203fbe <do_fork+0xb2>
    proc->tf->gpr.sp = esp != 0 ? esp : (uintptr_t)proc->tf;
ffffffffc02041cc:	89b6                	mv	s3,a3
ffffffffc02041ce:	0136b823          	sd	s3,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc02041d2:	00000797          	auipc	a5,0x0
ffffffffc02041d6:	c3478793          	addi	a5,a5,-972 # ffffffffc0203e06 <forkret>
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc02041da:	fc14                	sd	a3,56(s0)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc02041dc:	f81c                	sd	a5,48(s0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02041de:	100027f3          	csrr	a5,sstatus
ffffffffc02041e2:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02041e4:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02041e6:	e40788e3          	beqz	a5,ffffffffc0204036 <do_fork+0x12a>
        intr_disable();
ffffffffc02041ea:	f44fc0ef          	jal	ffffffffc020092e <intr_disable>
    if (++last_pid >= MAX_PID)
ffffffffc02041ee:	000a7517          	auipc	a0,0xa7
ffffffffc02041f2:	d8e52503          	lw	a0,-626(a0) # ffffffffc02aaf7c <last_pid.1>
ffffffffc02041f6:	000a7897          	auipc	a7,0xa7
ffffffffc02041fa:	d8688893          	addi	a7,a7,-634 # ffffffffc02aaf7c <last_pid.1>
ffffffffc02041fe:	6789                	lui	a5,0x2
ffffffffc0204200:	2505                	addiw	a0,a0,1
ffffffffc0204202:	00a8a023          	sw	a0,0(a7)
        return 1;
ffffffffc0204206:	4905                	li	s2,1
ffffffffc0204208:	e4f545e3          	blt	a0,a5,ffffffffc0204052 <do_fork+0x146>
        last_pid = 1;
ffffffffc020420c:	4505                	li	a0,1
ffffffffc020420e:	00a8a023          	sw	a0,0(a7)
        goto inside;
ffffffffc0204212:	bd91                	j	ffffffffc0204066 <do_fork+0x15a>
        intr_enable();
ffffffffc0204214:	f14fc0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc0204218:	b739                	j	ffffffffc0204126 <do_fork+0x21a>
    put_pgdir(mm);
ffffffffc020421a:	8566                	mv	a0,s9
ffffffffc020421c:	bf9ff0ef          	jal	ffffffffc0203e14 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204220:	8566                	mv	a0,s9
ffffffffc0204222:	b6eff0ef          	jal	ffffffffc0203590 <mm_destroy>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc0204226:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc0204228:	c02007b7          	lui	a5,0xc0200
ffffffffc020422c:	06f6e063          	bltu	a3,a5,ffffffffc020428c <do_fork+0x380>
ffffffffc0204230:	000c3783          	ld	a5,0(s8)
    if (PPN(pa) >= npage)
ffffffffc0204234:	000bb703          	ld	a4,0(s7)
    return pa2page(PADDR(kva));
ffffffffc0204238:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc020423c:	83b1                	srli	a5,a5,0xc
ffffffffc020423e:	06e7f363          	bgeu	a5,a4,ffffffffc02042a4 <do_fork+0x398>
    return &pages[PPN(pa) - nbase];
ffffffffc0204242:	000b3703          	ld	a4,0(s6)
ffffffffc0204246:	000ab503          	ld	a0,0(s5)
ffffffffc020424a:	4589                	li	a1,2
ffffffffc020424c:	8f99                	sub	a5,a5,a4
ffffffffc020424e:	079a                	slli	a5,a5,0x6
ffffffffc0204250:	953e                	add	a0,a0,a5
ffffffffc0204252:	b6ffd0ef          	jal	ffffffffc0201dc0 <free_pages>
}
ffffffffc0204256:	6aa6                	ld	s5,72(sp)
ffffffffc0204258:	6b06                	ld	s6,64(sp)
ffffffffc020425a:	7be2                	ld	s7,56(sp)
ffffffffc020425c:	7ca2                	ld	s9,40(sp)
ffffffffc020425e:	7d02                	ld	s10,32(sp)
ffffffffc0204260:	6de2                	ld	s11,24(sp)
    kfree(proc);
ffffffffc0204262:	8522                	mv	a0,s0
ffffffffc0204264:	8dffd0ef          	jal	ffffffffc0201b42 <kfree>
ffffffffc0204268:	7c42                	ld	s8,48(sp)
ffffffffc020426a:	7446                	ld	s0,112(sp)
ffffffffc020426c:	74a6                	ld	s1,104(sp)
ffffffffc020426e:	7906                	ld	s2,96(sp)
ffffffffc0204270:	69e6                	ld	s3,88(sp)
    ret = -E_NO_MEM;
ffffffffc0204272:	5571                	li	a0,-4
    return ret;
ffffffffc0204274:	b5f9                	j	ffffffffc0204142 <do_fork+0x236>
                    if (last_pid >= MAX_PID)
ffffffffc0204276:	6789                	lui	a5,0x2
ffffffffc0204278:	00f6c363          	blt	a3,a5,ffffffffc020427e <do_fork+0x372>
                        last_pid = 1;
ffffffffc020427c:	4685                	li	a3,1
                    goto repeat;
ffffffffc020427e:	4585                	li	a1,1
ffffffffc0204280:	b511                	j	ffffffffc0204084 <do_fork+0x178>
        proc->mm = NULL;
ffffffffc0204282:	02043423          	sd	zero,40(s0)
        return 0;
ffffffffc0204286:	bbb1                	j	ffffffffc0203fe2 <do_fork+0xd6>
    int ret = -E_NO_FREE_PROC;
ffffffffc0204288:	556d                	li	a0,-5
ffffffffc020428a:	bd65                	j	ffffffffc0204142 <do_fork+0x236>
    return pa2page(PADDR(kva));
ffffffffc020428c:	00002617          	auipc	a2,0x2
ffffffffc0204290:	66c60613          	addi	a2,a2,1644 # ffffffffc02068f8 <etext+0xc62>
ffffffffc0204294:	07700593          	li	a1,119
ffffffffc0204298:	00002517          	auipc	a0,0x2
ffffffffc020429c:	5e050513          	addi	a0,a0,1504 # ffffffffc0206878 <etext+0xbe2>
ffffffffc02042a0:	99afc0ef          	jal	ffffffffc020043a <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02042a4:	00002617          	auipc	a2,0x2
ffffffffc02042a8:	67c60613          	addi	a2,a2,1660 # ffffffffc0206920 <etext+0xc8a>
ffffffffc02042ac:	06900593          	li	a1,105
ffffffffc02042b0:	00002517          	auipc	a0,0x2
ffffffffc02042b4:	5c850513          	addi	a0,a0,1480 # ffffffffc0206878 <etext+0xbe2>
ffffffffc02042b8:	982fc0ef          	jal	ffffffffc020043a <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc02042bc:	00003617          	auipc	a2,0x3
ffffffffc02042c0:	fe460613          	addi	a2,a2,-28 # ffffffffc02072a0 <etext+0x160a>
ffffffffc02042c4:	04000593          	li	a1,64
ffffffffc02042c8:	00003517          	auipc	a0,0x3
ffffffffc02042cc:	fe850513          	addi	a0,a0,-24 # ffffffffc02072b0 <etext+0x161a>
ffffffffc02042d0:	96afc0ef          	jal	ffffffffc020043a <__panic>
    return KADDR(page2pa(page));
ffffffffc02042d4:	00002617          	auipc	a2,0x2
ffffffffc02042d8:	57c60613          	addi	a2,a2,1404 # ffffffffc0206850 <etext+0xbba>
ffffffffc02042dc:	07100593          	li	a1,113
ffffffffc02042e0:	00002517          	auipc	a0,0x2
ffffffffc02042e4:	59850513          	addi	a0,a0,1432 # ffffffffc0206878 <etext+0xbe2>
ffffffffc02042e8:	f466                	sd	s9,40(sp)
ffffffffc02042ea:	950fc0ef          	jal	ffffffffc020043a <__panic>
ffffffffc02042ee:	00002617          	auipc	a2,0x2
ffffffffc02042f2:	56260613          	addi	a2,a2,1378 # ffffffffc0206850 <etext+0xbba>
ffffffffc02042f6:	07100593          	li	a1,113
ffffffffc02042fa:	00002517          	auipc	a0,0x2
ffffffffc02042fe:	57e50513          	addi	a0,a0,1406 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0204302:	938fc0ef          	jal	ffffffffc020043a <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204306:	86be                	mv	a3,a5
ffffffffc0204308:	00002617          	auipc	a2,0x2
ffffffffc020430c:	5f060613          	addi	a2,a2,1520 # ffffffffc02068f8 <etext+0xc62>
ffffffffc0204310:	19500593          	li	a1,405
ffffffffc0204314:	00003517          	auipc	a0,0x3
ffffffffc0204318:	fb450513          	addi	a0,a0,-76 # ffffffffc02072c8 <etext+0x1632>
ffffffffc020431c:	f466                	sd	s9,40(sp)
ffffffffc020431e:	91cfc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204322 <kernel_thread>:
{
ffffffffc0204322:	7129                	addi	sp,sp,-320
ffffffffc0204324:	fa22                	sd	s0,304(sp)
ffffffffc0204326:	f626                	sd	s1,296(sp)
ffffffffc0204328:	f24a                	sd	s2,288(sp)
ffffffffc020432a:	84ae                	mv	s1,a1
ffffffffc020432c:	892a                	mv	s2,a0
ffffffffc020432e:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc0204330:	850a                	mv	a0,sp
ffffffffc0204332:	12000613          	li	a2,288
ffffffffc0204336:	4581                	li	a1,0
{
ffffffffc0204338:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc020433a:	133010ef          	jal	ffffffffc0205c6c <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc020433e:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc0204340:	e4a6                	sd	s1,72(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc0204342:	100027f3          	csrr	a5,sstatus
ffffffffc0204346:	edd7f793          	andi	a5,a5,-291
ffffffffc020434a:	1207e793          	ori	a5,a5,288
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc020434e:	860a                	mv	a2,sp
ffffffffc0204350:	10046513          	ori	a0,s0,256
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204354:	00000717          	auipc	a4,0x0
ffffffffc0204358:	a1070713          	addi	a4,a4,-1520 # ffffffffc0203d64 <kernel_thread_entry>
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc020435c:	4581                	li	a1,0
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc020435e:	e23e                	sd	a5,256(sp)
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204360:	e63a                	sd	a4,264(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204362:	babff0ef          	jal	ffffffffc0203f0c <do_fork>
}
ffffffffc0204366:	70f2                	ld	ra,312(sp)
ffffffffc0204368:	7452                	ld	s0,304(sp)
ffffffffc020436a:	74b2                	ld	s1,296(sp)
ffffffffc020436c:	7912                	ld	s2,288(sp)
ffffffffc020436e:	6131                	addi	sp,sp,320
ffffffffc0204370:	8082                	ret

ffffffffc0204372 <proc_init>:
void proc_init(void) {
ffffffffc0204372:	1101                	addi	sp,sp,-32
ffffffffc0204374:	e426                	sd	s1,8(sp)
    elm->prev = elm->next = elm;
ffffffffc0204376:	000ab797          	auipc	a5,0xab
ffffffffc020437a:	02278793          	addi	a5,a5,34 # ffffffffc02af398 <proc_list>
ffffffffc020437e:	ec06                	sd	ra,24(sp)
ffffffffc0204380:	e822                	sd	s0,16(sp)
ffffffffc0204382:	e04a                	sd	s2,0(sp)
ffffffffc0204384:	000a7497          	auipc	s1,0xa7
ffffffffc0204388:	01448493          	addi	s1,s1,20 # ffffffffc02ab398 <hash_list>
ffffffffc020438c:	e79c                	sd	a5,8(a5)
ffffffffc020438e:	e39c                	sd	a5,0(a5)
    for (int i = 0; i < HASH_LIST_SIZE; i++) list_init(hash_list + i);
ffffffffc0204390:	000ab717          	auipc	a4,0xab
ffffffffc0204394:	00870713          	addi	a4,a4,8 # ffffffffc02af398 <proc_list>
ffffffffc0204398:	87a6                	mv	a5,s1
ffffffffc020439a:	e79c                	sd	a5,8(a5)
ffffffffc020439c:	e39c                	sd	a5,0(a5)
ffffffffc020439e:	07c1                	addi	a5,a5,16
ffffffffc02043a0:	fee79de3          	bne	a5,a4,ffffffffc020439a <proc_init+0x28>
    idleproc = alloc_proc();
ffffffffc02043a4:	9c9ff0ef          	jal	ffffffffc0203d6c <alloc_proc>
ffffffffc02043a8:	000ab417          	auipc	s0,0xab
ffffffffc02043ac:	0a040413          	addi	s0,s0,160 # ffffffffc02af448 <idleproc>
ffffffffc02043b0:	e008                	sd	a0,0(s0)
    assert(idleproc != NULL);
ffffffffc02043b2:	10050e63          	beqz	a0,ffffffffc02044ce <proc_init+0x15c>
    idleproc->state = PROC_RUNNABLE;
ffffffffc02043b6:	4789                	li	a5,2
ffffffffc02043b8:	e11c                	sd	a5,0(a0)
    idleproc->pgdir = boot_pgdir_pa;
ffffffffc02043ba:	000ab697          	auipc	a3,0xab
ffffffffc02043be:	04e6b683          	ld	a3,78(a3) # ffffffffc02af408 <boot_pgdir_pa>
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc02043c2:	00005717          	auipc	a4,0x5
ffffffffc02043c6:	c3e70713          	addi	a4,a4,-962 # ffffffffc0209000 <bootstack>
    idleproc->need_resched = 1;
ffffffffc02043ca:	4785                	li	a5,1
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02043cc:	0b450913          	addi	s2,a0,180
    idleproc->pgdir = boot_pgdir_pa;
ffffffffc02043d0:	f554                	sd	a3,168(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc02043d2:	e918                	sd	a4,16(a0)
    idleproc->need_resched = 1;
ffffffffc02043d4:	ed1c                	sd	a5,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02043d6:	4641                	li	a2,16
ffffffffc02043d8:	4581                	li	a1,0
ffffffffc02043da:	854a                	mv	a0,s2
ffffffffc02043dc:	091010ef          	jal	ffffffffc0205c6c <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc02043e0:	463d                	li	a2,15
ffffffffc02043e2:	00003597          	auipc	a1,0x3
ffffffffc02043e6:	f1658593          	addi	a1,a1,-234 # ffffffffc02072f8 <etext+0x1662>
ffffffffc02043ea:	854a                	mv	a0,s2
ffffffffc02043ec:	093010ef          	jal	ffffffffc0205c7e <memcpy>
    nr_process++;
ffffffffc02043f0:	000ab797          	auipc	a5,0xab
ffffffffc02043f4:	0407a783          	lw	a5,64(a5) # ffffffffc02af430 <nr_process>
    current = idleproc;
ffffffffc02043f8:	6018                	ld	a4,0(s0)
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02043fa:	4601                	li	a2,0
    nr_process++;
ffffffffc02043fc:	2785                	addiw	a5,a5,1
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02043fe:	4581                	li	a1,0
ffffffffc0204400:	00000517          	auipc	a0,0x0
ffffffffc0204404:	44e50513          	addi	a0,a0,1102 # ffffffffc020484e <init_main>
    current = idleproc;
ffffffffc0204408:	000ab697          	auipc	a3,0xab
ffffffffc020440c:	02e6b823          	sd	a4,48(a3) # ffffffffc02af438 <current>
    nr_process++;
ffffffffc0204410:	000ab717          	auipc	a4,0xab
ffffffffc0204414:	02f72023          	sw	a5,32(a4) # ffffffffc02af430 <nr_process>
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc0204418:	f0bff0ef          	jal	ffffffffc0204322 <kernel_thread>
ffffffffc020441c:	842a                	mv	s0,a0
    assert(pid > 0);
ffffffffc020441e:	08a05863          	blez	a0,ffffffffc02044ae <proc_init+0x13c>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204422:	6789                	lui	a5,0x2
ffffffffc0204424:	17f9                	addi	a5,a5,-2 # 1ffe <_binary_obj___user_softint_out_size-0x699a>
ffffffffc0204426:	fff5071b          	addiw	a4,a0,-1
ffffffffc020442a:	02e7e463          	bltu	a5,a4,ffffffffc0204452 <proc_init+0xe0>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc020442e:	45a9                	li	a1,10
ffffffffc0204430:	396010ef          	jal	ffffffffc02057c6 <hash32>
ffffffffc0204434:	02051713          	slli	a4,a0,0x20
ffffffffc0204438:	01c75793          	srli	a5,a4,0x1c
ffffffffc020443c:	00f486b3          	add	a3,s1,a5
ffffffffc0204440:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc0204442:	a029                	j	ffffffffc020444c <proc_init+0xda>
            if (proc->pid == pid)
ffffffffc0204444:	f2c7a703          	lw	a4,-212(a5)
ffffffffc0204448:	02870963          	beq	a4,s0,ffffffffc020447a <proc_init+0x108>
    return listelm->next;
ffffffffc020444c:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc020444e:	fef69be3          	bne	a3,a5,ffffffffc0204444 <proc_init+0xd2>
    assert(initproc != NULL);
ffffffffc0204452:	00003697          	auipc	a3,0x3
ffffffffc0204456:	ebe68693          	addi	a3,a3,-322 # ffffffffc0207310 <etext+0x167a>
ffffffffc020445a:	00002617          	auipc	a2,0x2
ffffffffc020445e:	03660613          	addi	a2,a2,54 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0204462:	08d00593          	li	a1,141
ffffffffc0204466:	00003517          	auipc	a0,0x3
ffffffffc020446a:	e6250513          	addi	a0,a0,-414 # ffffffffc02072c8 <etext+0x1632>
    initproc = find_proc(pid);
ffffffffc020446e:	000ab797          	auipc	a5,0xab
ffffffffc0204472:	fc07b923          	sd	zero,-46(a5) # ffffffffc02af440 <initproc>
    assert(initproc != NULL);
ffffffffc0204476:	fc5fb0ef          	jal	ffffffffc020043a <__panic>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020447a:	fdc78413          	addi	s0,a5,-36
ffffffffc020447e:	8522                	mv	a0,s0
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204480:	f2878793          	addi	a5,a5,-216
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204484:	4641                	li	a2,16
ffffffffc0204486:	4581                	li	a1,0
    initproc = find_proc(pid);
ffffffffc0204488:	000ab717          	auipc	a4,0xab
ffffffffc020448c:	faf73c23          	sd	a5,-72(a4) # ffffffffc02af440 <initproc>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204490:	7dc010ef          	jal	ffffffffc0205c6c <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204494:	8522                	mv	a0,s0
}
ffffffffc0204496:	6442                	ld	s0,16(sp)
ffffffffc0204498:	60e2                	ld	ra,24(sp)
ffffffffc020449a:	64a2                	ld	s1,8(sp)
ffffffffc020449c:	6902                	ld	s2,0(sp)
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc020449e:	463d                	li	a2,15
ffffffffc02044a0:	00003597          	auipc	a1,0x3
ffffffffc02044a4:	e6858593          	addi	a1,a1,-408 # ffffffffc0207308 <etext+0x1672>
}
ffffffffc02044a8:	6105                	addi	sp,sp,32
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc02044aa:	7d40106f          	j	ffffffffc0205c7e <memcpy>
    assert(pid > 0);
ffffffffc02044ae:	00003697          	auipc	a3,0x3
ffffffffc02044b2:	e5268693          	addi	a3,a3,-430 # ffffffffc0207300 <etext+0x166a>
ffffffffc02044b6:	00002617          	auipc	a2,0x2
ffffffffc02044ba:	fda60613          	addi	a2,a2,-38 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02044be:	08b00593          	li	a1,139
ffffffffc02044c2:	00003517          	auipc	a0,0x3
ffffffffc02044c6:	e0650513          	addi	a0,a0,-506 # ffffffffc02072c8 <etext+0x1632>
ffffffffc02044ca:	f71fb0ef          	jal	ffffffffc020043a <__panic>
    assert(idleproc != NULL);
ffffffffc02044ce:	00003697          	auipc	a3,0x3
ffffffffc02044d2:	e1268693          	addi	a3,a3,-494 # ffffffffc02072e0 <etext+0x164a>
ffffffffc02044d6:	00002617          	auipc	a2,0x2
ffffffffc02044da:	fba60613          	addi	a2,a2,-70 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02044de:	08100593          	li	a1,129
ffffffffc02044e2:	00003517          	auipc	a0,0x3
ffffffffc02044e6:	de650513          	addi	a0,a0,-538 # ffffffffc02072c8 <etext+0x1632>
ffffffffc02044ea:	f51fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02044ee <do_exit>:

//lab5 function3 2412101
int do_exit(int error_code)
{
ffffffffc02044ee:	7179                	addi	sp,sp,-48
ffffffffc02044f0:	f022                	sd	s0,32(sp)
    if (current == idleproc) {
ffffffffc02044f2:	000ab417          	auipc	s0,0xab
ffffffffc02044f6:	f4640413          	addi	s0,s0,-186 # ffffffffc02af438 <current>
ffffffffc02044fa:	601c                	ld	a5,0(s0)
ffffffffc02044fc:	000ab717          	auipc	a4,0xab
ffffffffc0204500:	f4c73703          	ld	a4,-180(a4) # ffffffffc02af448 <idleproc>
{
ffffffffc0204504:	f406                	sd	ra,40(sp)
ffffffffc0204506:	ec26                	sd	s1,24(sp)
    if (current == idleproc) {
ffffffffc0204508:	0ce78d63          	beq	a5,a4,ffffffffc02045e2 <do_exit+0xf4>
        panic("idleproc exit.\n");
    }
    if (current == initproc) {
ffffffffc020450c:	000ab497          	auipc	s1,0xab
ffffffffc0204510:	f3448493          	addi	s1,s1,-204 # ffffffffc02af440 <initproc>
ffffffffc0204514:	6098                	ld	a4,0(s1)
ffffffffc0204516:	e84a                	sd	s2,16(sp)
ffffffffc0204518:	e44e                	sd	s3,8(sp)
ffffffffc020451a:	e052                	sd	s4,0(sp)
ffffffffc020451c:	0ee78c63          	beq	a5,a4,ffffffffc0204614 <do_exit+0x126>
        panic("initproc exit.\n");
    }
    struct mm_struct *mm = current->mm;
ffffffffc0204520:	0287b983          	ld	s3,40(a5)
ffffffffc0204524:	892a                	mv	s2,a0
    if (mm != NULL) {
ffffffffc0204526:	02098563          	beqz	s3,ffffffffc0204550 <do_exit+0x62>
    write_csr(satp, ((uintptr_t)8 << 60) | (pgdir >> PGSHIFT));
ffffffffc020452a:	000ab797          	auipc	a5,0xab
ffffffffc020452e:	ede7b783          	ld	a5,-290(a5) # ffffffffc02af408 <boot_pgdir_pa>
ffffffffc0204532:	577d                	li	a4,-1
ffffffffc0204534:	177e                	slli	a4,a4,0x3f
ffffffffc0204536:	83b1                	srli	a5,a5,0xc
ffffffffc0204538:	8fd9                	or	a5,a5,a4
ffffffffc020453a:	18079073          	csrw	satp,a5
    mm->mm_count -= 1;
ffffffffc020453e:	0309a783          	lw	a5,48(s3)
ffffffffc0204542:	37fd                	addiw	a5,a5,-1
ffffffffc0204544:	02f9a823          	sw	a5,48(s3)
        lcr3(boot_pgdir_pa);
        if (mm_count_dec(mm) == 0) {
ffffffffc0204548:	cfc5                	beqz	a5,ffffffffc0204600 <do_exit+0x112>
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
        }
        current->mm = NULL;
ffffffffc020454a:	601c                	ld	a5,0(s0)
ffffffffc020454c:	0207b423          	sd	zero,40(a5)
    }
    current->state = PROC_ZOMBIE;
ffffffffc0204550:	470d                	li	a4,3
    current->exit_code = error_code;
ffffffffc0204552:	0f27a423          	sw	s2,232(a5)
    current->state = PROC_ZOMBIE;
ffffffffc0204556:	c398                	sw	a4,0(a5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204558:	100027f3          	csrr	a5,sstatus
ffffffffc020455c:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020455e:	4a01                	li	s4,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204560:	e7f1                	bnez	a5,ffffffffc020462c <do_exit+0x13e>
    bool intr_flag;
    struct proc_struct *proc;
    local_intr_save(intr_flag);
    {
        proc = current->parent;
ffffffffc0204562:	6018                	ld	a4,0(s0)
        if (proc->wait_state == WT_CHILD) {
ffffffffc0204564:	800007b7          	lui	a5,0x80000
ffffffffc0204568:	0785                	addi	a5,a5,1 # ffffffff80000001 <_binary_obj___user_matrix_out_size+0xffffffff7fff5149>
        proc = current->parent;
ffffffffc020456a:	7308                	ld	a0,32(a4)
        if (proc->wait_state == WT_CHILD) {
ffffffffc020456c:	0ec52703          	lw	a4,236(a0)
ffffffffc0204570:	0cf70263          	beq	a4,a5,ffffffffc0204634 <do_exit+0x146>
            wakeup_proc(proc);
        }
        while (current->cptr != NULL) {
ffffffffc0204574:	6018                	ld	a4,0(s0)
                initproc->cptr->yptr = proc;
            }
            proc->optr = initproc->cptr;
            initproc->cptr = proc;
            if (proc->state == PROC_ZOMBIE) {
                if (initproc->wait_state == WT_CHILD) {
ffffffffc0204576:	800009b7          	lui	s3,0x80000
ffffffffc020457a:	0985                	addi	s3,s3,1 # ffffffff80000001 <_binary_obj___user_matrix_out_size+0xffffffff7fff5149>
        while (current->cptr != NULL) {
ffffffffc020457c:	7b7c                	ld	a5,240(a4)
            if (proc->state == PROC_ZOMBIE) {
ffffffffc020457e:	490d                	li	s2,3
        while (current->cptr != NULL) {
ffffffffc0204580:	e789                	bnez	a5,ffffffffc020458a <do_exit+0x9c>
ffffffffc0204582:	a81d                	j	ffffffffc02045b8 <do_exit+0xca>
ffffffffc0204584:	6018                	ld	a4,0(s0)
ffffffffc0204586:	7b7c                	ld	a5,240(a4)
ffffffffc0204588:	cb85                	beqz	a5,ffffffffc02045b8 <do_exit+0xca>
            current->cptr = proc->optr;
ffffffffc020458a:	1007b683          	ld	a3,256(a5)
            proc->parent = initproc;
ffffffffc020458e:	6088                	ld	a0,0(s1)
            current->cptr = proc->optr;
ffffffffc0204590:	fb74                	sd	a3,240(a4)
            if (initproc->cptr != NULL) {
ffffffffc0204592:	7978                	ld	a4,240(a0)
            proc->yptr = NULL;
ffffffffc0204594:	0e07bc23          	sd	zero,248(a5)
            proc->parent = initproc;
ffffffffc0204598:	f388                	sd	a0,32(a5)
            if (initproc->cptr != NULL) {
ffffffffc020459a:	c311                	beqz	a4,ffffffffc020459e <do_exit+0xb0>
                initproc->cptr->yptr = proc;
ffffffffc020459c:	ff7c                	sd	a5,248(a4)
            if (proc->state == PROC_ZOMBIE) {
ffffffffc020459e:	4394                	lw	a3,0(a5)
            proc->optr = initproc->cptr;
ffffffffc02045a0:	10e7b023          	sd	a4,256(a5)
            initproc->cptr = proc;
ffffffffc02045a4:	f97c                	sd	a5,240(a0)
            if (proc->state == PROC_ZOMBIE) {
ffffffffc02045a6:	fd269fe3          	bne	a3,s2,ffffffffc0204584 <do_exit+0x96>
                if (initproc->wait_state == WT_CHILD) {
ffffffffc02045aa:	0ec52783          	lw	a5,236(a0)
ffffffffc02045ae:	fd379be3          	bne	a5,s3,ffffffffc0204584 <do_exit+0x96>
                    wakeup_proc(initproc);
ffffffffc02045b2:	701000ef          	jal	ffffffffc02054b2 <wakeup_proc>
ffffffffc02045b6:	b7f9                	j	ffffffffc0204584 <do_exit+0x96>
    if (flag)
ffffffffc02045b8:	020a1263          	bnez	s4,ffffffffc02045dc <do_exit+0xee>
                }
            }
        }
    }
    local_intr_restore(intr_flag);
    schedule();
ffffffffc02045bc:	7f9000ef          	jal	ffffffffc02055b4 <schedule>
    panic("do_exit will not return!! %d.\n", current->pid);
ffffffffc02045c0:	601c                	ld	a5,0(s0)
ffffffffc02045c2:	00003617          	auipc	a2,0x3
ffffffffc02045c6:	d8660613          	addi	a2,a2,-634 # ffffffffc0207348 <etext+0x16b2>
ffffffffc02045ca:	1f600593          	li	a1,502
ffffffffc02045ce:	43d4                	lw	a3,4(a5)
ffffffffc02045d0:	00003517          	auipc	a0,0x3
ffffffffc02045d4:	cf850513          	addi	a0,a0,-776 # ffffffffc02072c8 <etext+0x1632>
ffffffffc02045d8:	e63fb0ef          	jal	ffffffffc020043a <__panic>
        intr_enable();
ffffffffc02045dc:	b4cfc0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc02045e0:	bff1                	j	ffffffffc02045bc <do_exit+0xce>
        panic("idleproc exit.\n");
ffffffffc02045e2:	00003617          	auipc	a2,0x3
ffffffffc02045e6:	d4660613          	addi	a2,a2,-698 # ffffffffc0207328 <etext+0x1692>
ffffffffc02045ea:	1ca00593          	li	a1,458
ffffffffc02045ee:	00003517          	auipc	a0,0x3
ffffffffc02045f2:	cda50513          	addi	a0,a0,-806 # ffffffffc02072c8 <etext+0x1632>
ffffffffc02045f6:	e84a                	sd	s2,16(sp)
ffffffffc02045f8:	e44e                	sd	s3,8(sp)
ffffffffc02045fa:	e052                	sd	s4,0(sp)
ffffffffc02045fc:	e3ffb0ef          	jal	ffffffffc020043a <__panic>
            exit_mmap(mm);
ffffffffc0204600:	854e                	mv	a0,s3
ffffffffc0204602:	b24ff0ef          	jal	ffffffffc0203926 <exit_mmap>
            put_pgdir(mm);
ffffffffc0204606:	854e                	mv	a0,s3
ffffffffc0204608:	80dff0ef          	jal	ffffffffc0203e14 <put_pgdir>
            mm_destroy(mm);
ffffffffc020460c:	854e                	mv	a0,s3
ffffffffc020460e:	f83fe0ef          	jal	ffffffffc0203590 <mm_destroy>
ffffffffc0204612:	bf25                	j	ffffffffc020454a <do_exit+0x5c>
        panic("initproc exit.\n");
ffffffffc0204614:	00003617          	auipc	a2,0x3
ffffffffc0204618:	d2460613          	addi	a2,a2,-732 # ffffffffc0207338 <etext+0x16a2>
ffffffffc020461c:	1cd00593          	li	a1,461
ffffffffc0204620:	00003517          	auipc	a0,0x3
ffffffffc0204624:	ca850513          	addi	a0,a0,-856 # ffffffffc02072c8 <etext+0x1632>
ffffffffc0204628:	e13fb0ef          	jal	ffffffffc020043a <__panic>
        intr_disable();
ffffffffc020462c:	b02fc0ef          	jal	ffffffffc020092e <intr_disable>
        return 1;
ffffffffc0204630:	4a05                	li	s4,1
ffffffffc0204632:	bf05                	j	ffffffffc0204562 <do_exit+0x74>
            wakeup_proc(proc);
ffffffffc0204634:	67f000ef          	jal	ffffffffc02054b2 <wakeup_proc>
ffffffffc0204638:	bf35                	j	ffffffffc0204574 <do_exit+0x86>

ffffffffc020463a <do_yield>:
}

//lab5 function4 2412101
int do_yield(void)
{
    current->need_resched = 1;
ffffffffc020463a:	000ab797          	auipc	a5,0xab
ffffffffc020463e:	dfe7b783          	ld	a5,-514(a5) # ffffffffc02af438 <current>
ffffffffc0204642:	4705                	li	a4,1
    return 0;
}
ffffffffc0204644:	4501                	li	a0,0
    current->need_resched = 1;
ffffffffc0204646:	ef98                	sd	a4,24(a5)
}
ffffffffc0204648:	8082                	ret

ffffffffc020464a <do_kill>:

int do_kill(int pid)
{
    if (pid <= 0) {
ffffffffc020464a:	08a05463          	blez	a0,ffffffffc02046d2 <do_kill+0x88>
{
ffffffffc020464e:	1141                	addi	sp,sp,-16
    if (0 < pid && pid < MAX_PID)
ffffffffc0204650:	6789                	lui	a5,0x2
{
ffffffffc0204652:	e022                	sd	s0,0(sp)
ffffffffc0204654:	e406                	sd	ra,8(sp)
    if (0 < pid && pid < MAX_PID)
ffffffffc0204656:	17f9                	addi	a5,a5,-2 # 1ffe <_binary_obj___user_softint_out_size-0x699a>
ffffffffc0204658:	fff5071b          	addiw	a4,a0,-1
ffffffffc020465c:	842a                	mv	s0,a0
ffffffffc020465e:	02e7e763          	bltu	a5,a4,ffffffffc020468c <do_kill+0x42>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204662:	45a9                	li	a1,10
ffffffffc0204664:	162010ef          	jal	ffffffffc02057c6 <hash32>
ffffffffc0204668:	02051793          	slli	a5,a0,0x20
ffffffffc020466c:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204670:	000a7797          	auipc	a5,0xa7
ffffffffc0204674:	d2878793          	addi	a5,a5,-728 # ffffffffc02ab398 <hash_list>
ffffffffc0204678:	953e                	add	a0,a0,a5
ffffffffc020467a:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc020467c:	a029                	j	ffffffffc0204686 <do_kill+0x3c>
            if (proc->pid == pid)
ffffffffc020467e:	f2c7a703          	lw	a4,-212(a5)
ffffffffc0204682:	00870a63          	beq	a4,s0,ffffffffc0204696 <do_kill+0x4c>
ffffffffc0204686:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204688:	fef51be3          	bne	a0,a5,ffffffffc020467e <do_kill+0x34>
        return -E_INVAL;
    }
    struct proc_struct *proc;
    if ((proc = find_proc(pid)) == NULL) {
        return -E_BAD_PROC;
ffffffffc020468c:	5579                	li	a0,-2
    proc->flags |= PF_EXITING;
    if (proc->wait_state == WT_INTERRUPTED) {
        wakeup_proc(proc);
    }
    return 0;
}
ffffffffc020468e:	60a2                	ld	ra,8(sp)
ffffffffc0204690:	6402                	ld	s0,0(sp)
ffffffffc0204692:	0141                	addi	sp,sp,16
ffffffffc0204694:	8082                	ret
    if (proc == current) {
ffffffffc0204696:	000ab717          	auipc	a4,0xab
ffffffffc020469a:	da273703          	ld	a4,-606(a4) # ffffffffc02af438 <current>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc020469e:	f2878513          	addi	a0,a5,-216
    if (proc == current) {
ffffffffc02046a2:	02a70663          	beq	a4,a0,ffffffffc02046ce <do_kill+0x84>
    proc->flags |= PF_EXITING;
ffffffffc02046a6:	fd87a703          	lw	a4,-40(a5)
    if (proc->wait_state == WT_INTERRUPTED) {
ffffffffc02046aa:	4bd0                	lw	a2,20(a5)
ffffffffc02046ac:	800006b7          	lui	a3,0x80000
    proc->flags |= PF_EXITING;
ffffffffc02046b0:	00176713          	ori	a4,a4,1
ffffffffc02046b4:	fce7ac23          	sw	a4,-40(a5)
    if (proc->wait_state == WT_INTERRUPTED) {
ffffffffc02046b8:	00d60763          	beq	a2,a3,ffffffffc02046c6 <do_kill+0x7c>
    return 0;
ffffffffc02046bc:	4501                	li	a0,0
}
ffffffffc02046be:	60a2                	ld	ra,8(sp)
ffffffffc02046c0:	6402                	ld	s0,0(sp)
ffffffffc02046c2:	0141                	addi	sp,sp,16
ffffffffc02046c4:	8082                	ret
        wakeup_proc(proc);
ffffffffc02046c6:	5ed000ef          	jal	ffffffffc02054b2 <wakeup_proc>
    return 0;
ffffffffc02046ca:	4501                	li	a0,0
ffffffffc02046cc:	bfcd                	j	ffffffffc02046be <do_kill+0x74>
        return -E_INVAL;
ffffffffc02046ce:	5575                	li	a0,-3
ffffffffc02046d0:	bf7d                	j	ffffffffc020468e <do_kill+0x44>
ffffffffc02046d2:	5575                	li	a0,-3
}
ffffffffc02046d4:	8082                	ret

ffffffffc02046d6 <do_wait>:

int do_wait(int pid, int *code_store)
{
ffffffffc02046d6:	7139                	addi	sp,sp,-64
ffffffffc02046d8:	e852                	sd	s4,16(sp)
    struct proc_struct *proc;
    bool intr_flag, haskid;
repeat:
    haskid = 0;
    if (pid != 0) {
        proc = current->cptr;
ffffffffc02046da:	000aba17          	auipc	s4,0xab
ffffffffc02046de:	d5ea0a13          	addi	s4,s4,-674 # ffffffffc02af438 <current>
ffffffffc02046e2:	000a3703          	ld	a4,0(s4)
{
ffffffffc02046e6:	ec4e                	sd	s3,24(sp)
            }
        }
    }
    if (haskid) {
        current->state = PROC_SLEEPING;
        current->wait_state = WT_CHILD;
ffffffffc02046e8:	800009b7          	lui	s3,0x80000
{
ffffffffc02046ec:	f426                	sd	s1,40(sp)
ffffffffc02046ee:	f04a                	sd	s2,32(sp)
ffffffffc02046f0:	e456                	sd	s5,8(sp)
ffffffffc02046f2:	e05a                	sd	s6,0(sp)
ffffffffc02046f4:	fc06                	sd	ra,56(sp)
ffffffffc02046f6:	f822                	sd	s0,48(sp)
ffffffffc02046f8:	84aa                	mv	s1,a0
ffffffffc02046fa:	8aae                	mv	s5,a1
        current->wait_state = WT_CHILD;
ffffffffc02046fc:	0985                	addi	s3,s3,1 # ffffffff80000001 <_binary_obj___user_matrix_out_size+0xffffffff7fff5149>
            if (proc->state == PROC_ZOMBIE) {
ffffffffc02046fe:	490d                	li	s2,3
        current->state = PROC_SLEEPING;
ffffffffc0204700:	4b05                	li	s6,1
        proc = current->cptr;
ffffffffc0204702:	7b60                	ld	s0,240(a4)
    if (pid != 0) {
ffffffffc0204704:	cc8d                	beqz	s1,ffffffffc020473e <do_wait+0x68>
        for (; proc != NULL; proc = proc->optr) {
ffffffffc0204706:	e411                	bnez	s0,ffffffffc0204712 <do_wait+0x3c>
ffffffffc0204708:	a8fd                	j	ffffffffc0204806 <do_wait+0x130>
ffffffffc020470a:	10043403          	ld	s0,256(s0)
ffffffffc020470e:	0e040c63          	beqz	s0,ffffffffc0204806 <do_wait+0x130>
            if (proc->pid == pid) {
ffffffffc0204712:	405c                	lw	a5,4(s0)
ffffffffc0204714:	fe979be3          	bne	a5,s1,ffffffffc020470a <do_wait+0x34>
                if (proc->state == PROC_ZOMBIE) {
ffffffffc0204718:	4014                	lw	a3,0(s0)
ffffffffc020471a:	478d                	li	a5,3
ffffffffc020471c:	02f68963          	beq	a3,a5,ffffffffc020474e <do_wait+0x78>
        current->state = PROC_SLEEPING;
ffffffffc0204720:	01672023          	sw	s6,0(a4)
        current->wait_state = WT_CHILD;
ffffffffc0204724:	0f372623          	sw	s3,236(a4)
        schedule();
ffffffffc0204728:	68d000ef          	jal	ffffffffc02055b4 <schedule>
        if (current->flags & PF_EXITING) {
ffffffffc020472c:	000a3703          	ld	a4,0(s4)
ffffffffc0204730:	0b072783          	lw	a5,176(a4)
ffffffffc0204734:	8b85                	andi	a5,a5,1
ffffffffc0204736:	d7f1                	beqz	a5,ffffffffc0204702 <do_wait+0x2c>
            do_exit(-E_KILLED);
ffffffffc0204738:	555d                	li	a0,-9
ffffffffc020473a:	db5ff0ef          	jal	ffffffffc02044ee <do_exit>
        for (; proc != NULL; proc = proc->optr) {
ffffffffc020473e:	e409                	bnez	s0,ffffffffc0204748 <do_wait+0x72>
ffffffffc0204740:	a0d9                	j	ffffffffc0204806 <do_wait+0x130>
ffffffffc0204742:	10043403          	ld	s0,256(s0)
ffffffffc0204746:	dc69                	beqz	s0,ffffffffc0204720 <do_wait+0x4a>
            if (proc->state == PROC_ZOMBIE) {
ffffffffc0204748:	401c                	lw	a5,0(s0)
ffffffffc020474a:	ff279ce3          	bne	a5,s2,ffffffffc0204742 <do_wait+0x6c>
        }
        goto repeat;
    }
    return -E_BAD_PROC;
found:
    if (code_store != NULL) {
ffffffffc020474e:	000a8f63          	beqz	s5,ffffffffc020476c <do_wait+0x96>
        uintptr_t sstatus = read_csr(sstatus);
ffffffffc0204752:	10002773          	csrr	a4,sstatus
        write_csr(sstatus, sstatus | SSTATUS_SUM);
ffffffffc0204756:	000407b7          	lui	a5,0x40
ffffffffc020475a:	8fd9                	or	a5,a5,a4
ffffffffc020475c:	10079073          	csrw	sstatus,a5
        *code_store = proc->exit_code;
ffffffffc0204760:	0e842783          	lw	a5,232(s0)
ffffffffc0204764:	00faa023          	sw	a5,0(s5)
        write_csr(sstatus, sstatus);
ffffffffc0204768:	10071073          	csrw	sstatus,a4
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020476c:	100027f3          	csrr	a5,sstatus
ffffffffc0204770:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204772:	4601                	li	a2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204774:	e3cd                	bnez	a5,ffffffffc0204816 <do_wait+0x140>
    __list_del(listelm->prev, listelm->next);
ffffffffc0204776:	6c74                	ld	a3,216(s0)
ffffffffc0204778:	7078                	ld	a4,224(s0)
    if (proc->optr != NULL)
ffffffffc020477a:	10043783          	ld	a5,256(s0)
    prev->next = next;
ffffffffc020477e:	e698                	sd	a4,8(a3)
    next->prev = prev;
ffffffffc0204780:	e314                	sd	a3,0(a4)
    __list_del(listelm->prev, listelm->next);
ffffffffc0204782:	6474                	ld	a3,200(s0)
ffffffffc0204784:	6878                	ld	a4,208(s0)
    prev->next = next;
ffffffffc0204786:	e698                	sd	a4,8(a3)
    next->prev = prev;
ffffffffc0204788:	e314                	sd	a3,0(a4)
ffffffffc020478a:	c399                	beqz	a5,ffffffffc0204790 <do_wait+0xba>
        proc->optr->yptr = proc->yptr;
ffffffffc020478c:	7c78                	ld	a4,248(s0)
ffffffffc020478e:	fff8                	sd	a4,248(a5)
    if (proc->yptr != NULL)
ffffffffc0204790:	7c78                	ld	a4,248(s0)
ffffffffc0204792:	cf3d                	beqz	a4,ffffffffc0204810 <do_wait+0x13a>
        proc->yptr->optr = proc->optr;
ffffffffc0204794:	10f73023          	sd	a5,256(a4)
    nr_process--;
ffffffffc0204798:	000ab797          	auipc	a5,0xab
ffffffffc020479c:	c987a783          	lw	a5,-872(a5) # ffffffffc02af430 <nr_process>
ffffffffc02047a0:	37fd                	addiw	a5,a5,-1
ffffffffc02047a2:	000ab717          	auipc	a4,0xab
ffffffffc02047a6:	c8f72723          	sw	a5,-882(a4) # ffffffffc02af430 <nr_process>
    if (flag)
ffffffffc02047aa:	e225                	bnez	a2,ffffffffc020480a <do_wait+0x134>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02047ac:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc02047ae:	c02007b7          	lui	a5,0xc0200
ffffffffc02047b2:	08f6e263          	bltu	a3,a5,ffffffffc0204836 <do_wait+0x160>
ffffffffc02047b6:	000ab717          	auipc	a4,0xab
ffffffffc02047ba:	c6273703          	ld	a4,-926(a4) # ffffffffc02af418 <va_pa_offset>
    if (PPN(pa) >= npage)
ffffffffc02047be:	000ab797          	auipc	a5,0xab
ffffffffc02047c2:	c627b783          	ld	a5,-926(a5) # ffffffffc02af420 <npage>
    return pa2page(PADDR(kva));
ffffffffc02047c6:	8e99                	sub	a3,a3,a4
    if (PPN(pa) >= npage)
ffffffffc02047c8:	82b1                	srli	a3,a3,0xc
ffffffffc02047ca:	04f6fa63          	bgeu	a3,a5,ffffffffc020481e <do_wait+0x148>
    return &pages[PPN(pa) - nbase];
ffffffffc02047ce:	00004797          	auipc	a5,0x4
ffffffffc02047d2:	9aa7b783          	ld	a5,-1622(a5) # ffffffffc0208178 <nbase>
ffffffffc02047d6:	000ab517          	auipc	a0,0xab
ffffffffc02047da:	c5253503          	ld	a0,-942(a0) # ffffffffc02af428 <pages>
ffffffffc02047de:	4589                	li	a1,2
ffffffffc02047e0:	8e9d                	sub	a3,a3,a5
ffffffffc02047e2:	069a                	slli	a3,a3,0x6
ffffffffc02047e4:	9536                	add	a0,a0,a3
ffffffffc02047e6:	ddafd0ef          	jal	ffffffffc0201dc0 <free_pages>
        unhash_proc(proc);
        remove_links(proc);
    }
    local_intr_restore(intr_flag);
    put_kstack(proc);
    kfree(proc);
ffffffffc02047ea:	8522                	mv	a0,s0
ffffffffc02047ec:	b56fd0ef          	jal	ffffffffc0201b42 <kfree>
    return 0;
ffffffffc02047f0:	4501                	li	a0,0
}
ffffffffc02047f2:	70e2                	ld	ra,56(sp)
ffffffffc02047f4:	7442                	ld	s0,48(sp)
ffffffffc02047f6:	74a2                	ld	s1,40(sp)
ffffffffc02047f8:	7902                	ld	s2,32(sp)
ffffffffc02047fa:	69e2                	ld	s3,24(sp)
ffffffffc02047fc:	6a42                	ld	s4,16(sp)
ffffffffc02047fe:	6aa2                	ld	s5,8(sp)
ffffffffc0204800:	6b02                	ld	s6,0(sp)
ffffffffc0204802:	6121                	addi	sp,sp,64
ffffffffc0204804:	8082                	ret
    return -E_BAD_PROC;
ffffffffc0204806:	5579                	li	a0,-2
ffffffffc0204808:	b7ed                	j	ffffffffc02047f2 <do_wait+0x11c>
        intr_enable();
ffffffffc020480a:	91efc0ef          	jal	ffffffffc0200928 <intr_enable>
ffffffffc020480e:	bf79                	j	ffffffffc02047ac <do_wait+0xd6>
        proc->parent->cptr = proc->optr;
ffffffffc0204810:	7018                	ld	a4,32(s0)
ffffffffc0204812:	fb7c                	sd	a5,240(a4)
ffffffffc0204814:	b751                	j	ffffffffc0204798 <do_wait+0xc2>
        intr_disable();
ffffffffc0204816:	918fc0ef          	jal	ffffffffc020092e <intr_disable>
        return 1;
ffffffffc020481a:	4605                	li	a2,1
ffffffffc020481c:	bfa9                	j	ffffffffc0204776 <do_wait+0xa0>
        panic("pa2page called with invalid pa");
ffffffffc020481e:	00002617          	auipc	a2,0x2
ffffffffc0204822:	10260613          	addi	a2,a2,258 # ffffffffc0206920 <etext+0xc8a>
ffffffffc0204826:	06900593          	li	a1,105
ffffffffc020482a:	00002517          	auipc	a0,0x2
ffffffffc020482e:	04e50513          	addi	a0,a0,78 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0204832:	c09fb0ef          	jal	ffffffffc020043a <__panic>
    return pa2page(PADDR(kva));
ffffffffc0204836:	00002617          	auipc	a2,0x2
ffffffffc020483a:	0c260613          	addi	a2,a2,194 # ffffffffc02068f8 <etext+0xc62>
ffffffffc020483e:	07700593          	li	a1,119
ffffffffc0204842:	00002517          	auipc	a0,0x2
ffffffffc0204846:	03650513          	addi	a0,a0,54 # ffffffffc0206878 <etext+0xbe2>
ffffffffc020484a:	bf1fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020484e <init_main>:
#define KERNEL_EXECVE2(x, xstart, xsize) __KERNEL_EXECVE2(x, xstart, xsize)


//lab5 function2 2412101
static int init_main(void *arg)
{
ffffffffc020484e:	1101                	addi	sp,sp,-32
ffffffffc0204850:	ec06                	sd	ra,24(sp)
ffffffffc0204852:	e822                	sd	s0,16(sp)
ffffffffc0204854:	e04a                	sd	s2,0(sp)
ffffffffc0204856:	e426                	sd	s1,8(sp)
    size_t nr_free_pages_store = nr_free_pages();
ffffffffc0204858:	da8fd0ef          	jal	ffffffffc0201e00 <nr_free_pages>
ffffffffc020485c:	892a                	mv	s2,a0
    size_t kernel_allocated_store = kallocated();
ffffffffc020485e:	a1cfd0ef          	jal	ffffffffc0201a7a <kallocated>
ffffffffc0204862:	842a                	mv	s0,a0

    int pid = kernel_thread(user_main, NULL, 0);
ffffffffc0204864:	4601                	li	a2,0
ffffffffc0204866:	4581                	li	a1,0
ffffffffc0204868:	00000517          	auipc	a0,0x0
ffffffffc020486c:	5d250513          	addi	a0,a0,1490 # ffffffffc0204e3a <user_main>
ffffffffc0204870:	ab3ff0ef          	jal	ffffffffc0204322 <kernel_thread>
    if (pid <= 0) {
ffffffffc0204874:	00a04563          	bgtz	a0,ffffffffc020487e <init_main+0x30>
ffffffffc0204878:	a04d                	j	ffffffffc020491a <init_main+0xcc>
        panic("create user_main failed.\n");
    }

    while (do_wait(0, NULL) == 0) {
        schedule();
ffffffffc020487a:	53b000ef          	jal	ffffffffc02055b4 <schedule>
    while (do_wait(0, NULL) == 0) {
ffffffffc020487e:	4581                	li	a1,0
ffffffffc0204880:	4501                	li	a0,0
ffffffffc0204882:	e55ff0ef          	jal	ffffffffc02046d6 <do_wait>
ffffffffc0204886:	d975                	beqz	a0,ffffffffc020487a <init_main+0x2c>
    }

    cprintf("all user-mode processes have quit.\n");
ffffffffc0204888:	00003517          	auipc	a0,0x3
ffffffffc020488c:	b0050513          	addi	a0,a0,-1280 # ffffffffc0207388 <etext+0x16f2>
ffffffffc0204890:	919fb0ef          	jal	ffffffffc02001a8 <cprintf>
    cprintf("init_main: final nr_free=%d (expected %d), kallocated=%d (expected %d)\n", nr_free_pages(), nr_free_pages_store, kallocated(), kernel_allocated_store);
ffffffffc0204894:	d6cfd0ef          	jal	ffffffffc0201e00 <nr_free_pages>
ffffffffc0204898:	84aa                	mv	s1,a0
ffffffffc020489a:	9e0fd0ef          	jal	ffffffffc0201a7a <kallocated>
ffffffffc020489e:	86aa                	mv	a3,a0
ffffffffc02048a0:	8722                	mv	a4,s0
ffffffffc02048a2:	864a                	mv	a2,s2
ffffffffc02048a4:	85a6                	mv	a1,s1
ffffffffc02048a6:	00003517          	auipc	a0,0x3
ffffffffc02048aa:	b0a50513          	addi	a0,a0,-1270 # ffffffffc02073b0 <etext+0x171a>
ffffffffc02048ae:	8fbfb0ef          	jal	ffffffffc02001a8 <cprintf>
    assert(initproc->cptr == NULL && initproc->yptr == NULL);
ffffffffc02048b2:	000ab797          	auipc	a5,0xab
ffffffffc02048b6:	b8e7b783          	ld	a5,-1138(a5) # ffffffffc02af440 <initproc>
ffffffffc02048ba:	7bf8                	ld	a4,240(a5)
ffffffffc02048bc:	ef1d                	bnez	a4,ffffffffc02048fa <init_main+0xac>
ffffffffc02048be:	7ffc                	ld	a5,248(a5)
ffffffffc02048c0:	ef8d                	bnez	a5,ffffffffc02048fa <init_main+0xac>
    assert(nr_process == 2);
ffffffffc02048c2:	000ab717          	auipc	a4,0xab
ffffffffc02048c6:	b6e72703          	lw	a4,-1170(a4) # ffffffffc02af430 <nr_process>
ffffffffc02048ca:	4789                	li	a5,2
ffffffffc02048cc:	0af71363          	bne	a4,a5,ffffffffc0204972 <init_main+0x124>
    assert(nr_free_pages_store == nr_free_pages());
ffffffffc02048d0:	d30fd0ef          	jal	ffffffffc0201e00 <nr_free_pages>
ffffffffc02048d4:	07251f63          	bne	a0,s2,ffffffffc0204952 <init_main+0x104>
    assert(kernel_allocated_store == kallocated());
ffffffffc02048d8:	9a2fd0ef          	jal	ffffffffc0201a7a <kallocated>
ffffffffc02048dc:	04851b63          	bne	a0,s0,ffffffffc0204932 <init_main+0xe4>
    cprintf("init check memory pass.\n");
ffffffffc02048e0:	00003517          	auipc	a0,0x3
ffffffffc02048e4:	bb050513          	addi	a0,a0,-1104 # ffffffffc0207490 <etext+0x17fa>
ffffffffc02048e8:	8c1fb0ef          	jal	ffffffffc02001a8 <cprintf>
    return 0;
}
ffffffffc02048ec:	60e2                	ld	ra,24(sp)
ffffffffc02048ee:	6442                	ld	s0,16(sp)
ffffffffc02048f0:	64a2                	ld	s1,8(sp)
ffffffffc02048f2:	6902                	ld	s2,0(sp)
ffffffffc02048f4:	4501                	li	a0,0
ffffffffc02048f6:	6105                	addi	sp,sp,32
ffffffffc02048f8:	8082                	ret
    assert(initproc->cptr == NULL && initproc->yptr == NULL);
ffffffffc02048fa:	00003697          	auipc	a3,0x3
ffffffffc02048fe:	afe68693          	addi	a3,a3,-1282 # ffffffffc02073f8 <etext+0x1762>
ffffffffc0204902:	00002617          	auipc	a2,0x2
ffffffffc0204906:	b8e60613          	addi	a2,a2,-1138 # ffffffffc0206490 <etext+0x7fa>
ffffffffc020490a:	27000593          	li	a1,624
ffffffffc020490e:	00003517          	auipc	a0,0x3
ffffffffc0204912:	9ba50513          	addi	a0,a0,-1606 # ffffffffc02072c8 <etext+0x1632>
ffffffffc0204916:	b25fb0ef          	jal	ffffffffc020043a <__panic>
        panic("create user_main failed.\n");
ffffffffc020491a:	00003617          	auipc	a2,0x3
ffffffffc020491e:	a4e60613          	addi	a2,a2,-1458 # ffffffffc0207368 <etext+0x16d2>
ffffffffc0204922:	26700593          	li	a1,615
ffffffffc0204926:	00003517          	auipc	a0,0x3
ffffffffc020492a:	9a250513          	addi	a0,a0,-1630 # ffffffffc02072c8 <etext+0x1632>
ffffffffc020492e:	b0dfb0ef          	jal	ffffffffc020043a <__panic>
    assert(kernel_allocated_store == kallocated());
ffffffffc0204932:	00003697          	auipc	a3,0x3
ffffffffc0204936:	b3668693          	addi	a3,a3,-1226 # ffffffffc0207468 <etext+0x17d2>
ffffffffc020493a:	00002617          	auipc	a2,0x2
ffffffffc020493e:	b5660613          	addi	a2,a2,-1194 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0204942:	27300593          	li	a1,627
ffffffffc0204946:	00003517          	auipc	a0,0x3
ffffffffc020494a:	98250513          	addi	a0,a0,-1662 # ffffffffc02072c8 <etext+0x1632>
ffffffffc020494e:	aedfb0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free_pages_store == nr_free_pages());
ffffffffc0204952:	00003697          	auipc	a3,0x3
ffffffffc0204956:	aee68693          	addi	a3,a3,-1298 # ffffffffc0207440 <etext+0x17aa>
ffffffffc020495a:	00002617          	auipc	a2,0x2
ffffffffc020495e:	b3660613          	addi	a2,a2,-1226 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0204962:	27200593          	li	a1,626
ffffffffc0204966:	00003517          	auipc	a0,0x3
ffffffffc020496a:	96250513          	addi	a0,a0,-1694 # ffffffffc02072c8 <etext+0x1632>
ffffffffc020496e:	acdfb0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_process == 2);
ffffffffc0204972:	00003697          	auipc	a3,0x3
ffffffffc0204976:	abe68693          	addi	a3,a3,-1346 # ffffffffc0207430 <etext+0x179a>
ffffffffc020497a:	00002617          	auipc	a2,0x2
ffffffffc020497e:	b1660613          	addi	a2,a2,-1258 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0204982:	27100593          	li	a1,625
ffffffffc0204986:	00003517          	auipc	a0,0x3
ffffffffc020498a:	94250513          	addi	a0,a0,-1726 # ffffffffc02072c8 <etext+0x1632>
ffffffffc020498e:	aadfb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204992 <load_icode>:
    panic("already exit: %e.\n", -E_KILLED);
    return 0;
}

int load_icode(struct mm_struct *mm, unsigned char *binary, size_t size)
{
ffffffffc0204992:	7135                	addi	sp,sp,-160
ffffffffc0204994:	ed06                	sd	ra,152(sp)
ffffffffc0204996:	e922                	sd	s0,144(sp)
    if (size < sizeof(struct elfhdr)) {
ffffffffc0204998:	03f00793          	li	a5,63
{
ffffffffc020499c:	ec2a                	sd	a0,24(sp)
ffffffffc020499e:	f42e                	sd	a1,40(sp)
    if (size < sizeof(struct elfhdr)) {
ffffffffc02049a0:	26c7f863          	bgeu	a5,a2,ffffffffc0204c10 <load_icode+0x27e>
        return -E_INVAL;
    }
    struct elfhdr *elf = (struct elfhdr *)binary;
    if (elf->e_magic != ELF_MAGIC) {
ffffffffc02049a4:	4198                	lw	a4,0(a1)
ffffffffc02049a6:	464c47b7          	lui	a5,0x464c4
ffffffffc02049aa:	57f78793          	addi	a5,a5,1407 # 464c457f <_binary_obj___user_matrix_out_size+0x464b96c7>
ffffffffc02049ae:	24f71b63          	bne	a4,a5,ffffffffc0204c04 <load_icode+0x272>
        return -E_INVAL_ELF;
    }
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049b2:	7722                	ld	a4,40(sp)
ffffffffc02049b4:	f0da                	sd	s6,96(sp)
ffffffffc02049b6:	ecde                	sd	s7,88(sp)
ffffffffc02049b8:	03875783          	lhu	a5,56(a4)
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc02049bc:	02073803          	ld	a6,32(a4)
ffffffffc02049c0:	e526                	sd	s1,136(sp)
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049c2:	86be                	mv	a3,a5
ffffffffc02049c4:	4b01                	li	s6,0
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc02049c6:	01070bb3          	add	s7,a4,a6
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049ca:	18078363          	beqz	a5,ffffffffc0204b50 <load_icode+0x1be>
    return KADDR(page2pa(page));
ffffffffc02049ce:	57fd                	li	a5,-1
ffffffffc02049d0:	83b1                	srli	a5,a5,0xc
ffffffffc02049d2:	f8d2                	sd	s4,112(sp)
ffffffffc02049d4:	fc6e                	sd	s11,56(sp)
ffffffffc02049d6:	e14a                	sd	s2,128(sp)
ffffffffc02049d8:	fcce                	sd	s3,120(sp)
ffffffffc02049da:	f4d6                	sd	s5,104(sp)
ffffffffc02049dc:	e8e2                	sd	s8,80(sp)
ffffffffc02049de:	e4e6                	sd	s9,72(sp)
ffffffffc02049e0:	e0ea                	sd	s10,64(sp)
        uint32_t vm_flags = 0;
        if (ph->p_flags & ELF_PF_X) vm_flags |= VM_EXEC;
        if (ph->p_flags & ELF_PF_W) vm_flags |= VM_WRITE;
        if (ph->p_flags & ELF_PF_R) vm_flags |= VM_READ;
        uintptr_t start = ROUNDDOWN(ph->p_va, PGSIZE);
        uintptr_t end = ROUNDUP(ph->p_va + ph->p_memsz, PGSIZE);
ffffffffc02049e2:	6a05                	lui	s4,0x1
ffffffffc02049e4:	f03e                	sd	a5,32(sp)
    return page - pages + nbase;
ffffffffc02049e6:	000abd97          	auipc	s11,0xab
ffffffffc02049ea:	a42d8d93          	addi	s11,s11,-1470 # ffffffffc02af428 <pages>
ffffffffc02049ee:	a801                	j	ffffffffc02049fe <load_icode+0x6c>
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049f0:	2b05                	addiw	s6,s6,1
ffffffffc02049f2:	0006879b          	sext.w	a5,a3
ffffffffc02049f6:	038b8b93          	addi	s7,s7,56
ffffffffc02049fa:	14fb5363          	bge	s6,a5,ffffffffc0204b40 <load_icode+0x1ae>
        if (ph->p_type != ELF_PT_LOAD) {
ffffffffc02049fe:	000ba703          	lw	a4,0(s7)
ffffffffc0204a02:	4785                	li	a5,1
ffffffffc0204a04:	fef716e3          	bne	a4,a5,ffffffffc02049f0 <load_icode+0x5e>
        if (ph->p_filesz > ph->p_memsz) {
ffffffffc0204a08:	028bb483          	ld	s1,40(s7)
ffffffffc0204a0c:	020bb783          	ld	a5,32(s7)
ffffffffc0204a10:	1cf4ef63          	bltu	s1,a5,ffffffffc0204bee <load_icode+0x25c>
        if (ph->p_memsz == 0) {
ffffffffc0204a14:	dcf1                	beqz	s1,ffffffffc02049f0 <load_icode+0x5e>
        if (ph->p_flags & ELF_PF_X) vm_flags |= VM_EXEC;
ffffffffc0204a16:	004ba783          	lw	a5,4(s7)
ffffffffc0204a1a:	0027941b          	slliw	s0,a5,0x2
        if (ph->p_flags & ELF_PF_W) vm_flags |= VM_WRITE;
ffffffffc0204a1e:	0027f713          	andi	a4,a5,2
        if (ph->p_flags & ELF_PF_X) vm_flags |= VM_EXEC;
ffffffffc0204a22:	8811                	andi	s0,s0,4
        if (ph->p_flags & ELF_PF_W) vm_flags |= VM_WRITE;
ffffffffc0204a24:	c319                	beqz	a4,ffffffffc0204a2a <load_icode+0x98>
ffffffffc0204a26:	00246413          	ori	s0,s0,2
        uintptr_t start = ROUNDDOWN(ph->p_va, PGSIZE);
ffffffffc0204a2a:	010bb983          	ld	s3,16(s7)
        uintptr_t end = ROUNDUP(ph->p_va + ph->p_memsz, PGSIZE);
ffffffffc0204a2e:	6685                	lui	a3,0x1
ffffffffc0204a30:	16fd                	addi	a3,a3,-1 # fff <_binary_obj___user_softint_out_size-0x7999>
ffffffffc0204a32:	94ce                	add	s1,s1,s3
ffffffffc0204a34:	777d                	lui	a4,0xfffff
ffffffffc0204a36:	94b6                	add	s1,s1,a3
ffffffffc0204a38:	8cf9                	and	s1,s1,a4
        uintptr_t start = ROUNDDOWN(ph->p_va, PGSIZE);
ffffffffc0204a3a:	00e9f9b3          	and	s3,s3,a4
        if (ph->p_flags & ELF_PF_R) vm_flags |= VM_READ;
ffffffffc0204a3e:	8b91                	andi	a5,a5,4
        if (mm_map(mm, start, end - start, vm_flags, NULL) != 0) {
ffffffffc0204a40:	41348633          	sub	a2,s1,s3
        if (ph->p_flags & ELF_PF_R) vm_flags |= VM_READ;
ffffffffc0204a44:	18078b63          	beqz	a5,ffffffffc0204bda <load_icode+0x248>
        if (mm_map(mm, start, end - start, vm_flags, NULL) != 0) {
ffffffffc0204a48:	6562                	ld	a0,24(sp)
        if (ph->p_flags & ELF_PF_R) vm_flags |= VM_READ;
ffffffffc0204a4a:	00146413          	ori	s0,s0,1
        if (mm_map(mm, start, end - start, vm_flags, NULL) != 0) {
ffffffffc0204a4e:	86a2                	mv	a3,s0
ffffffffc0204a50:	4701                	li	a4,0
ffffffffc0204a52:	85ce                	mv	a1,s3
ffffffffc0204a54:	b8ffe0ef          	jal	ffffffffc02035e2 <mm_map>
ffffffffc0204a58:	16051063          	bnez	a0,ffffffffc0204bb8 <load_icode+0x226>
            return -E_NO_MEM;
        }
        uintptr_t la = start;
        uint32_t perm = PTE_U | PTE_V;
        if (vm_flags & VM_READ) perm |= PTE_R;
ffffffffc0204a5c:	47cd                	li	a5,19
ffffffffc0204a5e:	e43e                	sd	a5,8(sp)
        if (vm_flags & VM_WRITE) perm |= PTE_W;
ffffffffc0204a60:	00247793          	andi	a5,s0,2
ffffffffc0204a64:	c789                	beqz	a5,ffffffffc0204a6e <load_icode+0xdc>
ffffffffc0204a66:	67a2                	ld	a5,8(sp)
ffffffffc0204a68:	0047e793          	ori	a5,a5,4
ffffffffc0204a6c:	e43e                	sd	a5,8(sp)
        if (vm_flags & VM_EXEC) perm |= PTE_X;
ffffffffc0204a6e:	8811                	andi	s0,s0,4
ffffffffc0204a70:	c409                	beqz	s0,ffffffffc0204a7a <load_icode+0xe8>
ffffffffc0204a72:	67a2                	ld	a5,8(sp)
ffffffffc0204a74:	0087e793          	ori	a5,a5,8
ffffffffc0204a78:	e43e                	sd	a5,8(sp)
        while (la < end) {
ffffffffc0204a7a:	8ace                	mv	s5,s3
ffffffffc0204a7c:	4901                	li	s2,0
ffffffffc0204a7e:	00003d17          	auipc	s10,0x3
ffffffffc0204a82:	6fad0d13          	addi	s10,s10,1786 # ffffffffc0208178 <nbase>
    return KADDR(page2pa(page));
ffffffffc0204a86:	000abc97          	auipc	s9,0xab
ffffffffc0204a8a:	99ac8c93          	addi	s9,s9,-1638 # ffffffffc02af420 <npage>
ffffffffc0204a8e:	000abc17          	auipc	s8,0xab
ffffffffc0204a92:	98ac0c13          	addi	s8,s8,-1654 # ffffffffc02af418 <va_pa_offset>
ffffffffc0204a96:	0099e763          	bltu	s3,s1,ffffffffc0204aa4 <load_icode+0x112>
ffffffffc0204a9a:	a849                	j	ffffffffc0204b2c <load_icode+0x19a>
                if (copy_len > file_rem) {
                    copy_len = file_rem;
                }
                memcpy((void *)(dst + off), (void *)src, copy_len);
            }
            la += PGSIZE;
ffffffffc0204a9c:	9ad2                	add	s5,s5,s4
        while (la < end) {
ffffffffc0204a9e:	9952                	add	s2,s2,s4
ffffffffc0204aa0:	089af663          	bgeu	s5,s1,ffffffffc0204b2c <load_icode+0x19a>
            struct Page *page = pgdir_alloc_page(mm->pgdir, la, perm);
ffffffffc0204aa4:	67e2                	ld	a5,24(sp)
ffffffffc0204aa6:	6622                	ld	a2,8(sp)
ffffffffc0204aa8:	85d6                	mv	a1,s5
ffffffffc0204aaa:	6f88                	ld	a0,24(a5)
ffffffffc0204aac:	857fe0ef          	jal	ffffffffc0203302 <pgdir_alloc_page>
            if (page == NULL) {
ffffffffc0204ab0:	10050463          	beqz	a0,ffffffffc0204bb8 <load_icode+0x226>
    return page - pages + nbase;
ffffffffc0204ab4:	000db683          	ld	a3,0(s11)
ffffffffc0204ab8:	000d3603          	ld	a2,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204abc:	7782                	ld	a5,32(sp)
    return page - pages + nbase;
ffffffffc0204abe:	40d506b3          	sub	a3,a0,a3
ffffffffc0204ac2:	8699                	srai	a3,a3,0x6
ffffffffc0204ac4:	96b2                	add	a3,a3,a2
    return KADDR(page2pa(page));
ffffffffc0204ac6:	00f6f633          	and	a2,a3,a5
            uintptr_t src = (uintptr_t)binary + ph->p_offset + (la - start);
ffffffffc0204aca:	008bb783          	ld	a5,8(s7)
ffffffffc0204ace:	000cb703          	ld	a4,0(s9)
    return page2ppn(page) << PGSHIFT;
ffffffffc0204ad2:	06b2                	slli	a3,a3,0xc
ffffffffc0204ad4:	e83e                	sd	a5,16(sp)
    return KADDR(page2pa(page));
ffffffffc0204ad6:	12e67f63          	bgeu	a2,a4,ffffffffc0204c14 <load_icode+0x282>
ffffffffc0204ada:	000c3703          	ld	a4,0(s8)
            memset((void *)dst, 0, PGSIZE);
ffffffffc0204ade:	6605                	lui	a2,0x1
ffffffffc0204ae0:	4581                	li	a1,0
ffffffffc0204ae2:	00e68433          	add	s0,a3,a4
ffffffffc0204ae6:	8522                	mv	a0,s0
ffffffffc0204ae8:	184010ef          	jal	ffffffffc0205c6c <memset>
            size_t off = (la == start) ? (ph->p_va - start) : 0;
ffffffffc0204aec:	6705                	lui	a4,0x1
ffffffffc0204aee:	4501                	li	a0,0
ffffffffc0204af0:	0b598c63          	beq	s3,s5,ffffffffc0204ba8 <load_icode+0x216>
            if (la + copy_len > end) {
ffffffffc0204af4:	015706b3          	add	a3,a4,s5
ffffffffc0204af8:	00d4f463          	bgeu	s1,a3,ffffffffc0204b00 <load_icode+0x16e>
                copy_len = end - la;
ffffffffc0204afc:	41548733          	sub	a4,s1,s5
            if (file_off < ph->p_filesz) {
ffffffffc0204b00:	020bb603          	ld	a2,32(s7)
ffffffffc0204b04:	f8c97ce3          	bgeu	s2,a2,ffffffffc0204a9c <load_icode+0x10a>
                size_t file_rem = ph->p_filesz - file_off;
ffffffffc0204b08:	964e                	add	a2,a2,s3
ffffffffc0204b0a:	41560633          	sub	a2,a2,s5
                if (copy_len > file_rem) {
ffffffffc0204b0e:	00c77363          	bgeu	a4,a2,ffffffffc0204b14 <load_icode+0x182>
ffffffffc0204b12:	863a                	mv	a2,a4
            uintptr_t src = (uintptr_t)binary + ph->p_offset + (la - start);
ffffffffc0204b14:	77a2                	ld	a5,40(sp)
ffffffffc0204b16:	6742                	ld	a4,16(sp)
                memcpy((void *)(dst + off), (void *)src, copy_len);
ffffffffc0204b18:	9522                	add	a0,a0,s0
            la += PGSIZE;
ffffffffc0204b1a:	9ad2                	add	s5,s5,s4
            uintptr_t src = (uintptr_t)binary + ph->p_offset + (la - start);
ffffffffc0204b1c:	00e785b3          	add	a1,a5,a4
                memcpy((void *)(dst + off), (void *)src, copy_len);
ffffffffc0204b20:	95ca                	add	a1,a1,s2
ffffffffc0204b22:	15c010ef          	jal	ffffffffc0205c7e <memcpy>
        while (la < end) {
ffffffffc0204b26:	9952                	add	s2,s2,s4
ffffffffc0204b28:	f69aeee3          	bltu	s5,s1,ffffffffc0204aa4 <load_icode+0x112>
ffffffffc0204b2c:	77a2                	ld	a5,40(sp)
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc0204b2e:	2b05                	addiw	s6,s6,1
ffffffffc0204b30:	038b8b93          	addi	s7,s7,56
ffffffffc0204b34:	0387d683          	lhu	a3,56(a5)
ffffffffc0204b38:	0006879b          	sext.w	a5,a3
ffffffffc0204b3c:	ecfb41e3          	blt	s6,a5,ffffffffc02049fe <load_icode+0x6c>
ffffffffc0204b40:	690a                	ld	s2,128(sp)
ffffffffc0204b42:	79e6                	ld	s3,120(sp)
ffffffffc0204b44:	7a46                	ld	s4,112(sp)
ffffffffc0204b46:	7aa6                	ld	s5,104(sp)
ffffffffc0204b48:	6c46                	ld	s8,80(sp)
ffffffffc0204b4a:	6ca6                	ld	s9,72(sp)
ffffffffc0204b4c:	6d06                	ld	s10,64(sp)
ffffffffc0204b4e:	7de2                	ld	s11,56(sp)
        }
    }
    mm->mmap_cache = NULL;
ffffffffc0204b50:	67e2                	ld	a5,24(sp)
    if (mm_map(mm, USTACKTOP - USTACKSIZE, USTACKSIZE, VM_READ | VM_WRITE | VM_STACK, NULL) != 0) {
ffffffffc0204b52:	4701                	li	a4,0
ffffffffc0204b54:	46ad                	li	a3,11
    mm->mmap_cache = NULL;
ffffffffc0204b56:	0007b823          	sd	zero,16(a5)
    if (mm_map(mm, USTACKTOP - USTACKSIZE, USTACKSIZE, VM_READ | VM_WRITE | VM_STACK, NULL) != 0) {
ffffffffc0204b5a:	853e                	mv	a0,a5
ffffffffc0204b5c:	00100637          	lui	a2,0x100
ffffffffc0204b60:	7ff005b7          	lui	a1,0x7ff00
ffffffffc0204b64:	a7ffe0ef          	jal	ffffffffc02035e2 <mm_map>
ffffffffc0204b68:	842a                	mv	s0,a0
ffffffffc0204b6a:	ed39                	bnez	a0,ffffffffc0204bc8 <load_icode+0x236>
        return -E_NO_MEM;
    }
    struct trapframe *tf = current->tf;
ffffffffc0204b6c:	000ab797          	auipc	a5,0xab
ffffffffc0204b70:	8cc7b783          	ld	a5,-1844(a5) # ffffffffc02af438 <current>
    memset(tf, 0, sizeof(struct trapframe));
ffffffffc0204b74:	12000613          	li	a2,288
ffffffffc0204b78:	4581                	li	a1,0
    struct trapframe *tf = current->tf;
ffffffffc0204b7a:	73c4                	ld	s1,160(a5)
    memset(tf, 0, sizeof(struct trapframe));
ffffffffc0204b7c:	8526                	mv	a0,s1
ffffffffc0204b7e:	0ee010ef          	jal	ffffffffc0205c6c <memset>
    tf->gpr.sp = USTACKTOP;
    tf->epc = elf->e_entry;
ffffffffc0204b82:	77a2                	ld	a5,40(sp)
    tf->status = SSTATUS_SPIE;
    tf->status &= ~(SSTATUS_SIE | SSTATUS_SPP);
    return 0;
}
ffffffffc0204b84:	60ea                	ld	ra,152(sp)
ffffffffc0204b86:	8522                	mv	a0,s0
    tf->epc = elf->e_entry;
ffffffffc0204b88:	6f94                	ld	a3,24(a5)
}
ffffffffc0204b8a:	644a                	ld	s0,144(sp)
    tf->gpr.sp = USTACKTOP;
ffffffffc0204b8c:	4785                	li	a5,1
ffffffffc0204b8e:	07fe                	slli	a5,a5,0x1f
    tf->status = SSTATUS_SPIE;
ffffffffc0204b90:	02000713          	li	a4,32
    tf->epc = elf->e_entry;
ffffffffc0204b94:	10d4b423          	sd	a3,264(s1)
    tf->gpr.sp = USTACKTOP;
ffffffffc0204b98:	e89c                	sd	a5,16(s1)
    tf->status = SSTATUS_SPIE;
ffffffffc0204b9a:	10e4b023          	sd	a4,256(s1)
    return 0;
ffffffffc0204b9e:	7b06                	ld	s6,96(sp)
ffffffffc0204ba0:	64aa                	ld	s1,136(sp)
ffffffffc0204ba2:	6be6                	ld	s7,88(sp)
}
ffffffffc0204ba4:	610d                	addi	sp,sp,160
ffffffffc0204ba6:	8082                	ret
            size_t off = (la == start) ? (ph->p_va - start) : 0;
ffffffffc0204ba8:	010bb503          	ld	a0,16(s7)
            size_t copy_len = PGSIZE - off;
ffffffffc0204bac:	40a98733          	sub	a4,s3,a0
ffffffffc0204bb0:	9752                	add	a4,a4,s4
            size_t off = (la == start) ? (ph->p_va - start) : 0;
ffffffffc0204bb2:	41350533          	sub	a0,a0,s3
ffffffffc0204bb6:	bf3d                	j	ffffffffc0204af4 <load_icode+0x162>
ffffffffc0204bb8:	690a                	ld	s2,128(sp)
ffffffffc0204bba:	79e6                	ld	s3,120(sp)
ffffffffc0204bbc:	7a46                	ld	s4,112(sp)
ffffffffc0204bbe:	7aa6                	ld	s5,104(sp)
ffffffffc0204bc0:	6c46                	ld	s8,80(sp)
ffffffffc0204bc2:	6ca6                	ld	s9,72(sp)
ffffffffc0204bc4:	6d06                	ld	s10,64(sp)
ffffffffc0204bc6:	7de2                	ld	s11,56(sp)
ffffffffc0204bc8:	64aa                	ld	s1,136(sp)
ffffffffc0204bca:	7b06                	ld	s6,96(sp)
ffffffffc0204bcc:	6be6                	ld	s7,88(sp)
            return -E_NO_MEM;
ffffffffc0204bce:	5471                	li	s0,-4
}
ffffffffc0204bd0:	60ea                	ld	ra,152(sp)
ffffffffc0204bd2:	8522                	mv	a0,s0
ffffffffc0204bd4:	644a                	ld	s0,144(sp)
ffffffffc0204bd6:	610d                	addi	sp,sp,160
ffffffffc0204bd8:	8082                	ret
        if (mm_map(mm, start, end - start, vm_flags, NULL) != 0) {
ffffffffc0204bda:	6562                	ld	a0,24(sp)
ffffffffc0204bdc:	4701                	li	a4,0
ffffffffc0204bde:	86a2                	mv	a3,s0
ffffffffc0204be0:	85ce                	mv	a1,s3
ffffffffc0204be2:	a01fe0ef          	jal	ffffffffc02035e2 <mm_map>
ffffffffc0204be6:	f969                	bnez	a0,ffffffffc0204bb8 <load_icode+0x226>
        uint32_t perm = PTE_U | PTE_V;
ffffffffc0204be8:	47c5                	li	a5,17
ffffffffc0204bea:	e43e                	sd	a5,8(sp)
ffffffffc0204bec:	bd95                	j	ffffffffc0204a60 <load_icode+0xce>
ffffffffc0204bee:	64aa                	ld	s1,136(sp)
ffffffffc0204bf0:	690a                	ld	s2,128(sp)
ffffffffc0204bf2:	79e6                	ld	s3,120(sp)
ffffffffc0204bf4:	7a46                	ld	s4,112(sp)
ffffffffc0204bf6:	7aa6                	ld	s5,104(sp)
ffffffffc0204bf8:	7b06                	ld	s6,96(sp)
ffffffffc0204bfa:	6be6                	ld	s7,88(sp)
ffffffffc0204bfc:	6c46                	ld	s8,80(sp)
ffffffffc0204bfe:	6ca6                	ld	s9,72(sp)
ffffffffc0204c00:	6d06                	ld	s10,64(sp)
ffffffffc0204c02:	7de2                	ld	s11,56(sp)
        return -E_INVAL_ELF;
ffffffffc0204c04:	5461                	li	s0,-8
}
ffffffffc0204c06:	60ea                	ld	ra,152(sp)
ffffffffc0204c08:	8522                	mv	a0,s0
ffffffffc0204c0a:	644a                	ld	s0,144(sp)
ffffffffc0204c0c:	610d                	addi	sp,sp,160
ffffffffc0204c0e:	8082                	ret
        return -E_INVAL;
ffffffffc0204c10:	5475                	li	s0,-3
ffffffffc0204c12:	bf7d                	j	ffffffffc0204bd0 <load_icode+0x23e>
ffffffffc0204c14:	00002617          	auipc	a2,0x2
ffffffffc0204c18:	c3c60613          	addi	a2,a2,-964 # ffffffffc0206850 <etext+0xbba>
ffffffffc0204c1c:	07100593          	li	a1,113
ffffffffc0204c20:	00002517          	auipc	a0,0x2
ffffffffc0204c24:	c5850513          	addi	a0,a0,-936 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0204c28:	813fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204c2c <do_execve>:
{
ffffffffc0204c2c:	7139                	addi	sp,sp,-64
ffffffffc0204c2e:	f426                	sd	s1,40(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0204c30:	000ab497          	auipc	s1,0xab
ffffffffc0204c34:	80848493          	addi	s1,s1,-2040 # ffffffffc02af438 <current>
{
ffffffffc0204c38:	f04a                	sd	s2,32(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0204c3a:	0004b903          	ld	s2,0(s1)
{
ffffffffc0204c3e:	f822                	sd	s0,48(sp)
ffffffffc0204c40:	ec4e                	sd	s3,24(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0204c42:	02893403          	ld	s0,40(s2)
{
ffffffffc0204c46:	e852                	sd	s4,16(sp)
ffffffffc0204c48:	e456                	sd	s5,8(sp)
ffffffffc0204c4a:	fc06                	sd	ra,56(sp)
ffffffffc0204c4c:	e05a                	sd	s6,0(sp)
ffffffffc0204c4e:	89aa                	mv	s3,a0
ffffffffc0204c50:	8a32                	mv	s4,a2
ffffffffc0204c52:	8ab6                	mv	s5,a3
    if (mm != NULL) {
ffffffffc0204c54:	c00d                	beqz	s0,ffffffffc0204c76 <do_execve+0x4a>
    write_csr(satp, ((uintptr_t)8 << 60) | (pgdir >> PGSHIFT));
ffffffffc0204c56:	000aa797          	auipc	a5,0xaa
ffffffffc0204c5a:	7b27b783          	ld	a5,1970(a5) # ffffffffc02af408 <boot_pgdir_pa>
ffffffffc0204c5e:	577d                	li	a4,-1
ffffffffc0204c60:	177e                	slli	a4,a4,0x3f
ffffffffc0204c62:	83b1                	srli	a5,a5,0xc
ffffffffc0204c64:	8fd9                	or	a5,a5,a4
ffffffffc0204c66:	18079073          	csrw	satp,a5
ffffffffc0204c6a:	581c                	lw	a5,48(s0)
ffffffffc0204c6c:	37fd                	addiw	a5,a5,-1
ffffffffc0204c6e:	d81c                	sw	a5,48(s0)
        if (mm_count_dec(mm) == 0) {
ffffffffc0204c70:	c7e9                	beqz	a5,ffffffffc0204d3a <do_execve+0x10e>
        current->mm = NULL;
ffffffffc0204c72:	02093423          	sd	zero,40(s2)
    current->mm = mm_create();
ffffffffc0204c76:	fdafe0ef          	jal	ffffffffc0203450 <mm_create>
    if (current->mm == NULL) {
ffffffffc0204c7a:	609c                	ld	a5,0(s1)
    current->mm = mm_create();
ffffffffc0204c7c:	02a93423          	sd	a0,40(s2)
    if (current->mm == NULL) {
ffffffffc0204c80:	0287b903          	ld	s2,40(a5)
ffffffffc0204c84:	0c090763          	beqz	s2,ffffffffc0204d52 <do_execve+0x126>
    mm->mm_count += 1;
ffffffffc0204c88:	03092783          	lw	a5,48(s2)
    if ((page = alloc_page()) == NULL)
ffffffffc0204c8c:	4505                	li	a0,1
ffffffffc0204c8e:	2785                	addiw	a5,a5,1
ffffffffc0204c90:	02f92823          	sw	a5,48(s2)
ffffffffc0204c94:	8eefd0ef          	jal	ffffffffc0201d82 <alloc_pages>
ffffffffc0204c98:	cd4d                	beqz	a0,ffffffffc0204d52 <do_execve+0x126>
    return page - pages + nbase;
ffffffffc0204c9a:	000aa697          	auipc	a3,0xaa
ffffffffc0204c9e:	78e6b683          	ld	a3,1934(a3) # ffffffffc02af428 <pages>
ffffffffc0204ca2:	00003797          	auipc	a5,0x3
ffffffffc0204ca6:	4d67b783          	ld	a5,1238(a5) # ffffffffc0208178 <nbase>
    return KADDR(page2pa(page));
ffffffffc0204caa:	000aa717          	auipc	a4,0xaa
ffffffffc0204cae:	77673703          	ld	a4,1910(a4) # ffffffffc02af420 <npage>
    return page - pages + nbase;
ffffffffc0204cb2:	40d50433          	sub	s0,a0,a3
ffffffffc0204cb6:	8419                	srai	s0,s0,0x6
ffffffffc0204cb8:	943e                	add	s0,s0,a5
    return KADDR(page2pa(page));
ffffffffc0204cba:	00c41793          	slli	a5,s0,0xc
ffffffffc0204cbe:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0204cc0:	0432                	slli	s0,s0,0xc
    return KADDR(page2pa(page));
ffffffffc0204cc2:	0ae7f763          	bgeu	a5,a4,ffffffffc0204d70 <do_execve+0x144>
ffffffffc0204cc6:	000aab17          	auipc	s6,0xaa
ffffffffc0204cca:	752b0b13          	addi	s6,s6,1874 # ffffffffc02af418 <va_pa_offset>
ffffffffc0204cce:	000b3783          	ld	a5,0(s6)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204cd2:	000aa597          	auipc	a1,0xaa
ffffffffc0204cd6:	73e5b583          	ld	a1,1854(a1) # ffffffffc02af410 <boot_pgdir_va>
ffffffffc0204cda:	6605                	lui	a2,0x1
ffffffffc0204cdc:	943e                	add	s0,s0,a5
ffffffffc0204cde:	8522                	mv	a0,s0
ffffffffc0204ce0:	79f000ef          	jal	ffffffffc0205c7e <memcpy>
    if (load_icode(current->mm, binary, size) != 0) {
ffffffffc0204ce4:	609c                	ld	a5,0(s1)
    mm->pgdir = pgdir;
ffffffffc0204ce6:	00893c23          	sd	s0,24(s2)
    if (load_icode(current->mm, binary, size) != 0) {
ffffffffc0204cea:	8656                	mv	a2,s5
ffffffffc0204cec:	7788                	ld	a0,40(a5)
ffffffffc0204cee:	85d2                	mv	a1,s4
ffffffffc0204cf0:	ca3ff0ef          	jal	ffffffffc0204992 <load_icode>
ffffffffc0204cf4:	ed39                	bnez	a0,ffffffffc0204d52 <do_execve+0x126>
    current->pgdir = PADDR(current->mm->pgdir);
ffffffffc0204cf6:	609c                	ld	a5,0(s1)
ffffffffc0204cf8:	c0200737          	lui	a4,0xc0200
ffffffffc0204cfc:	7794                	ld	a3,40(a5)
ffffffffc0204cfe:	6e94                	ld	a3,24(a3)
ffffffffc0204d00:	04e6ec63          	bltu	a3,a4,ffffffffc0204d58 <do_execve+0x12c>
ffffffffc0204d04:	000b3703          	ld	a4,0(s6)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204d08:	0b478413          	addi	s0,a5,180
ffffffffc0204d0c:	8522                	mv	a0,s0
    current->pgdir = PADDR(current->mm->pgdir);
ffffffffc0204d0e:	8e99                	sub	a3,a3,a4
ffffffffc0204d10:	f7d4                	sd	a3,168(a5)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204d12:	4641                	li	a2,16
ffffffffc0204d14:	4581                	li	a1,0
ffffffffc0204d16:	757000ef          	jal	ffffffffc0205c6c <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204d1a:	85ce                	mv	a1,s3
ffffffffc0204d1c:	8522                	mv	a0,s0
ffffffffc0204d1e:	463d                	li	a2,15
ffffffffc0204d20:	75f000ef          	jal	ffffffffc0205c7e <memcpy>
}
ffffffffc0204d24:	70e2                	ld	ra,56(sp)
ffffffffc0204d26:	7442                	ld	s0,48(sp)
ffffffffc0204d28:	74a2                	ld	s1,40(sp)
ffffffffc0204d2a:	7902                	ld	s2,32(sp)
ffffffffc0204d2c:	69e2                	ld	s3,24(sp)
ffffffffc0204d2e:	6a42                	ld	s4,16(sp)
ffffffffc0204d30:	6aa2                	ld	s5,8(sp)
ffffffffc0204d32:	6b02                	ld	s6,0(sp)
ffffffffc0204d34:	4501                	li	a0,0
ffffffffc0204d36:	6121                	addi	sp,sp,64
ffffffffc0204d38:	8082                	ret
            exit_mmap(mm);
ffffffffc0204d3a:	8522                	mv	a0,s0
ffffffffc0204d3c:	bebfe0ef          	jal	ffffffffc0203926 <exit_mmap>
            put_pgdir(mm);
ffffffffc0204d40:	8522                	mv	a0,s0
ffffffffc0204d42:	8d2ff0ef          	jal	ffffffffc0203e14 <put_pgdir>
            mm_destroy(mm);
ffffffffc0204d46:	8522                	mv	a0,s0
ffffffffc0204d48:	849fe0ef          	jal	ffffffffc0203590 <mm_destroy>
        current->mm = NULL;
ffffffffc0204d4c:	0004b903          	ld	s2,0(s1)
ffffffffc0204d50:	b70d                	j	ffffffffc0204c72 <do_execve+0x46>
    do_exit(-E_KILLED);
ffffffffc0204d52:	555d                	li	a0,-9
ffffffffc0204d54:	f9aff0ef          	jal	ffffffffc02044ee <do_exit>
    current->pgdir = PADDR(current->mm->pgdir);
ffffffffc0204d58:	00002617          	auipc	a2,0x2
ffffffffc0204d5c:	ba060613          	addi	a2,a2,-1120 # ffffffffc02068f8 <etext+0xc62>
ffffffffc0204d60:	28f00593          	li	a1,655
ffffffffc0204d64:	00002517          	auipc	a0,0x2
ffffffffc0204d68:	56450513          	addi	a0,a0,1380 # ffffffffc02072c8 <etext+0x1632>
ffffffffc0204d6c:	ecefb0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0204d70:	86a2                	mv	a3,s0
ffffffffc0204d72:	00002617          	auipc	a2,0x2
ffffffffc0204d76:	ade60613          	addi	a2,a2,-1314 # ffffffffc0206850 <etext+0xbba>
ffffffffc0204d7a:	07100593          	li	a1,113
ffffffffc0204d7e:	00002517          	auipc	a0,0x2
ffffffffc0204d82:	afa50513          	addi	a0,a0,-1286 # ffffffffc0206878 <etext+0xbe2>
ffffffffc0204d86:	eb4fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204d8a <kernel_execve>:

int kernel_execve(const char *name, unsigned char *binary, size_t size)
{
ffffffffc0204d8a:	1101                	addi	sp,sp,-32
ffffffffc0204d8c:	ec06                	sd	ra,24(sp)
ffffffffc0204d8e:	e822                	sd	s0,16(sp)
ffffffffc0204d90:	e426                	sd	s1,8(sp)
ffffffffc0204d92:	e04a                	sd	s2,0(sp)
ffffffffc0204d94:	84ae                	mv	s1,a1
ffffffffc0204d96:	8932                	mv	s2,a2
ffffffffc0204d98:	842a                	mv	s0,a0
    int ret = do_execve(name, strlen(name) + 1, binary, size);
ffffffffc0204d9a:	619000ef          	jal	ffffffffc0205bb2 <strlen>
ffffffffc0204d9e:	86ca                	mv	a3,s2
ffffffffc0204da0:	00150593          	addi	a1,a0,1
ffffffffc0204da4:	8626                	mv	a2,s1
ffffffffc0204da6:	8522                	mv	a0,s0
ffffffffc0204da8:	e85ff0ef          	jal	ffffffffc0204c2c <do_execve>
    if (ret == 0) {
        lcr3(current->pgdir);
ffffffffc0204dac:	000aa697          	auipc	a3,0xaa
ffffffffc0204db0:	68c6b683          	ld	a3,1676(a3) # ffffffffc02af438 <current>
    write_csr(satp, ((uintptr_t)8 << 60) | (pgdir >> PGSHIFT));
ffffffffc0204db4:	577d                	li	a4,-1
ffffffffc0204db6:	177e                	slli	a4,a4,0x3f
ffffffffc0204db8:	76dc                	ld	a5,168(a3)
ffffffffc0204dba:	83b1                	srli	a5,a5,0xc
ffffffffc0204dbc:	8fd9                	or	a5,a5,a4
ffffffffc0204dbe:	18079073          	csrw	satp,a5
        struct trapframe *tf = current->tf;
ffffffffc0204dc2:	72c8                	ld	a0,160(a3)
        tf->gpr.a0 = 0;
ffffffffc0204dc4:	04053823          	sd	zero,80(a0)
        tf->gpr.ra = 0;
ffffffffc0204dc8:	00053423          	sd	zero,8(a0)
        tf->gpr.gp = 0;
ffffffffc0204dcc:	00053c23          	sd	zero,24(a0)
        tf->gpr.tp = 0;
ffffffffc0204dd0:	02053023          	sd	zero,32(a0)
        tf->gpr.t0 = 0;
ffffffffc0204dd4:	02053423          	sd	zero,40(a0)
        tf->gpr.t1 = 0;
ffffffffc0204dd8:	02053823          	sd	zero,48(a0)
        tf->gpr.t2 = 0;
ffffffffc0204ddc:	02053c23          	sd	zero,56(a0)
        tf->gpr.s0 = 0;
ffffffffc0204de0:	04053023          	sd	zero,64(a0)
        tf->gpr.s1 = 0;
ffffffffc0204de4:	04053423          	sd	zero,72(a0)
        tf->gpr.s2 = 0;
ffffffffc0204de8:	08053823          	sd	zero,144(a0)
        tf->gpr.s3 = 0;
ffffffffc0204dec:	08053c23          	sd	zero,152(a0)
        tf->gpr.s4 = 0;
ffffffffc0204df0:	0a053023          	sd	zero,160(a0)
        tf->gpr.s5 = 0;
ffffffffc0204df4:	0a053423          	sd	zero,168(a0)
        tf->gpr.s6 = 0;
ffffffffc0204df8:	0a053823          	sd	zero,176(a0)
        tf->gpr.s7 = 0;
ffffffffc0204dfc:	0a053c23          	sd	zero,184(a0)
        tf->gpr.s8 = 0;
ffffffffc0204e00:	0c053023          	sd	zero,192(a0)
        tf->gpr.s9 = 0;
ffffffffc0204e04:	0c053423          	sd	zero,200(a0)
        tf->gpr.s10 = 0;
ffffffffc0204e08:	0c053823          	sd	zero,208(a0)
        tf->gpr.s11 = 0;
ffffffffc0204e0c:	0c053c23          	sd	zero,216(a0)
        tf->gpr.t3 = 0;
ffffffffc0204e10:	0e053023          	sd	zero,224(a0)
        tf->gpr.t4 = 0;
ffffffffc0204e14:	0e053423          	sd	zero,232(a0)
        tf->gpr.t5 = 0;
ffffffffc0204e18:	0e053823          	sd	zero,240(a0)
        tf->gpr.t6 = 0;
ffffffffc0204e1c:	0e053c23          	sd	zero,248(a0)
        write_csr(sscratch, (uintptr_t)tf + sizeof(struct trapframe));
ffffffffc0204e20:	12050793          	addi	a5,a0,288
ffffffffc0204e24:	14079073          	csrw	sscratch,a5
        forkrets(tf);
ffffffffc0204e28:	fc5fb0ef          	jal	ffffffffc0200dec <forkrets>
    }
    return ret;
}
ffffffffc0204e2c:	60e2                	ld	ra,24(sp)
ffffffffc0204e2e:	6442                	ld	s0,16(sp)
ffffffffc0204e30:	64a2                	ld	s1,8(sp)
ffffffffc0204e32:	6902                	ld	s2,0(sp)
ffffffffc0204e34:	4501                	li	a0,0
ffffffffc0204e36:	6105                	addi	sp,sp,32
ffffffffc0204e38:	8082                	ret

ffffffffc0204e3a <user_main>:
{
#ifdef TEST
    extern unsigned char TESTSTART[], TESTSIZE[];
    KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
#else
    KERNEL_EXECVE(priority);
ffffffffc0204e3a:	000aa797          	auipc	a5,0xaa
ffffffffc0204e3e:	5fe7b783          	ld	a5,1534(a5) # ffffffffc02af438 <current>
{
ffffffffc0204e42:	1141                	addi	sp,sp,-16
    KERNEL_EXECVE(priority);
ffffffffc0204e44:	00002617          	auipc	a2,0x2
ffffffffc0204e48:	66c60613          	addi	a2,a2,1644 # ffffffffc02074b0 <etext+0x181a>
ffffffffc0204e4c:	43cc                	lw	a1,4(a5)
ffffffffc0204e4e:	00002517          	auipc	a0,0x2
ffffffffc0204e52:	67250513          	addi	a0,a0,1650 # ffffffffc02074c0 <etext+0x182a>
{
ffffffffc0204e56:	e406                	sd	ra,8(sp)
    KERNEL_EXECVE(priority);
ffffffffc0204e58:	b50fb0ef          	jal	ffffffffc02001a8 <cprintf>
ffffffffc0204e5c:	3fe05617          	auipc	a2,0x3fe05
ffffffffc0204e60:	30460613          	addi	a2,a2,772 # a160 <_binary_obj___user_priority_out_size>
ffffffffc0204e64:	0006e597          	auipc	a1,0x6e
ffffffffc0204e68:	aec58593          	addi	a1,a1,-1300 # ffffffffc0272950 <_binary_obj___user_priority_out_start>
ffffffffc0204e6c:	00002517          	auipc	a0,0x2
ffffffffc0204e70:	64450513          	addi	a0,a0,1604 # ffffffffc02074b0 <etext+0x181a>
ffffffffc0204e74:	f17ff0ef          	jal	ffffffffc0204d8a <kernel_execve>
#endif
    panic("user_main execve failed.\n");
ffffffffc0204e78:	00002617          	auipc	a2,0x2
ffffffffc0204e7c:	67060613          	addi	a2,a2,1648 # ffffffffc02074e8 <etext+0x1852>
ffffffffc0204e80:	30a00593          	li	a1,778
ffffffffc0204e84:	00002517          	auipc	a0,0x2
ffffffffc0204e88:	44450513          	addi	a0,a0,1092 # ffffffffc02072c8 <etext+0x1632>
ffffffffc0204e8c:	daefb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204e90 <lab6_set_priority>:
    return 0;
}

// For lab6, set the process's priority (bigger value will get more CPU time)
void lab6_set_priority(uint32_t priority)
{
ffffffffc0204e90:	1141                	addi	sp,sp,-16
ffffffffc0204e92:	e022                	sd	s0,0(sp)
    cprintf("set priority to %d\n", priority);
ffffffffc0204e94:	85aa                	mv	a1,a0
{
ffffffffc0204e96:	842a                	mv	s0,a0
    cprintf("set priority to %d\n", priority);
ffffffffc0204e98:	00002517          	auipc	a0,0x2
ffffffffc0204e9c:	67050513          	addi	a0,a0,1648 # ffffffffc0207508 <etext+0x1872>
{
ffffffffc0204ea0:	e406                	sd	ra,8(sp)
    cprintf("set priority to %d\n", priority);
ffffffffc0204ea2:	b06fb0ef          	jal	ffffffffc02001a8 <cprintf>
    if (priority == 0)
        current->lab6_priority = 1;
ffffffffc0204ea6:	000aa717          	auipc	a4,0xaa
ffffffffc0204eaa:	59273703          	ld	a4,1426(a4) # ffffffffc02af438 <current>
    if (priority == 0)
ffffffffc0204eae:	4785                	li	a5,1
ffffffffc0204eb0:	c011                	beqz	s0,ffffffffc0204eb4 <lab6_set_priority+0x24>
ffffffffc0204eb2:	87a2                	mv	a5,s0
    else
        current->lab6_priority = priority;
}
ffffffffc0204eb4:	60a2                	ld	ra,8(sp)
ffffffffc0204eb6:	6402                	ld	s0,0(sp)
        current->lab6_priority = 1;
ffffffffc0204eb8:	14f72223          	sw	a5,324(a4)
}
ffffffffc0204ebc:	0141                	addi	sp,sp,16
ffffffffc0204ebe:	8082                	ret

ffffffffc0204ec0 <switch_to>:

//lab4 2412101
    .text
    .globl switch_to
switch_to:
    STORE ra, 0*REGBYTES(a0)
ffffffffc0204ec0:	00153023          	sd	ra,0(a0)
    STORE sp, 1*REGBYTES(a0)
ffffffffc0204ec4:	00253423          	sd	sp,8(a0)
    STORE s0, 2*REGBYTES(a0)
ffffffffc0204ec8:	e900                	sd	s0,16(a0)
    STORE s1, 3*REGBYTES(a0)
ffffffffc0204eca:	ed04                	sd	s1,24(a0)
    STORE s2, 4*REGBYTES(a0)
ffffffffc0204ecc:	03253023          	sd	s2,32(a0)
    STORE s3, 5*REGBYTES(a0)
ffffffffc0204ed0:	03353423          	sd	s3,40(a0)
    STORE s4, 6*REGBYTES(a0)
ffffffffc0204ed4:	03453823          	sd	s4,48(a0)
    STORE s5, 7*REGBYTES(a0)
ffffffffc0204ed8:	03553c23          	sd	s5,56(a0)
    STORE s6, 8*REGBYTES(a0)
ffffffffc0204edc:	05653023          	sd	s6,64(a0)
    STORE s7, 9*REGBYTES(a0)
ffffffffc0204ee0:	05753423          	sd	s7,72(a0)
    STORE s8, 10*REGBYTES(a0)
ffffffffc0204ee4:	05853823          	sd	s8,80(a0)
    STORE s9, 11*REGBYTES(a0)
ffffffffc0204ee8:	05953c23          	sd	s9,88(a0)
    STORE s10, 12*REGBYTES(a0)
ffffffffc0204eec:	07a53023          	sd	s10,96(a0)
    STORE s11, 13*REGBYTES(a0)
ffffffffc0204ef0:	07b53423          	sd	s11,104(a0)
    LOAD ra, 0*REGBYTES(a1)
ffffffffc0204ef4:	0005b083          	ld	ra,0(a1)
    LOAD sp, 1*REGBYTES(a1)
ffffffffc0204ef8:	0085b103          	ld	sp,8(a1)
    LOAD s0, 2*REGBYTES(a1)
ffffffffc0204efc:	6980                	ld	s0,16(a1)
    LOAD s1, 3*REGBYTES(a1)
ffffffffc0204efe:	6d84                	ld	s1,24(a1)
    LOAD s2, 4*REGBYTES(a1)
ffffffffc0204f00:	0205b903          	ld	s2,32(a1)
    LOAD s3, 5*REGBYTES(a1)
ffffffffc0204f04:	0285b983          	ld	s3,40(a1)
    LOAD s4, 6*REGBYTES(a1)
ffffffffc0204f08:	0305ba03          	ld	s4,48(a1)
    LOAD s5, 7*REGBYTES(a1)
ffffffffc0204f0c:	0385ba83          	ld	s5,56(a1)
    LOAD s6, 8*REGBYTES(a1)
ffffffffc0204f10:	0405bb03          	ld	s6,64(a1)
    LOAD s7, 9*REGBYTES(a1)
ffffffffc0204f14:	0485bb83          	ld	s7,72(a1)
    LOAD s8, 10*REGBYTES(a1)
ffffffffc0204f18:	0505bc03          	ld	s8,80(a1)
    LOAD s9, 11*REGBYTES(a1)
ffffffffc0204f1c:	0585bc83          	ld	s9,88(a1)
    LOAD s10, 12*REGBYTES(a1)
ffffffffc0204f20:	0605bd03          	ld	s10,96(a1)
    LOAD s11, 13*REGBYTES(a1)
ffffffffc0204f24:	0685bd83          	ld	s11,104(a1)
    ret
ffffffffc0204f28:	8082                	ret

ffffffffc0204f2a <stride_init>:
    }
}

static void stride_init(struct run_queue *rq)
{
    rq->lab6_run_pool = NULL;
ffffffffc0204f2a:	00053c23          	sd	zero,24(a0)
    rq->proc_num = 0;
ffffffffc0204f2e:	00052823          	sw	zero,16(a0)
}
ffffffffc0204f32:	8082                	ret

ffffffffc0204f34 <stride_pick_next>:
    rq->proc_num--;
}

static struct proc_struct *stride_pick_next(struct run_queue *rq)
{
    if (rq->lab6_run_pool == NULL) {
ffffffffc0204f34:	6d1c                	ld	a5,24(a0)
ffffffffc0204f36:	cb8d                	beqz	a5,ffffffffc0204f68 <stride_pick_next+0x34>
        return NULL;
    }
    struct proc_struct *p = le2proc(rq->lab6_run_pool, lab6_run_pool);
    uint32_t priority = p->lab6_priority;
    if (priority == 0) {
ffffffffc0204f38:	4fd8                	lw	a4,28(a5)
    struct proc_struct *p = le2proc(rq->lab6_run_pool, lab6_run_pool);
ffffffffc0204f3a:	ed878513          	addi	a0,a5,-296
    if (priority == 0) {
ffffffffc0204f3e:	86ba                	mv	a3,a4
ffffffffc0204f40:	cb11                	beqz	a4,ffffffffc0204f54 <stride_pick_next+0x20>
        priority = 1;
    }
    p->lab6_stride += BIG_STRIDE / priority;
ffffffffc0204f42:	80000737          	lui	a4,0x80000
ffffffffc0204f46:	377d                	addiw	a4,a4,-1 # 7fffffff <_binary_obj___user_matrix_out_size+0x7fff5147>
ffffffffc0204f48:	02d7573b          	divuw	a4,a4,a3
ffffffffc0204f4c:	4f94                	lw	a3,24(a5)
ffffffffc0204f4e:	9f35                	addw	a4,a4,a3
ffffffffc0204f50:	cf98                	sw	a4,24(a5)
    return p;
ffffffffc0204f52:	8082                	ret
    p->lab6_stride += BIG_STRIDE / priority;
ffffffffc0204f54:	80000737          	lui	a4,0x80000
    if (priority == 0) {
ffffffffc0204f58:	4685                	li	a3,1
    p->lab6_stride += BIG_STRIDE / priority;
ffffffffc0204f5a:	377d                	addiw	a4,a4,-1 # 7fffffff <_binary_obj___user_matrix_out_size+0x7fff5147>
ffffffffc0204f5c:	02d7573b          	divuw	a4,a4,a3
ffffffffc0204f60:	4f94                	lw	a3,24(a5)
ffffffffc0204f62:	9f35                	addw	a4,a4,a3
ffffffffc0204f64:	cf98                	sw	a4,24(a5)
    return p;
ffffffffc0204f66:	8082                	ret
        return NULL;
ffffffffc0204f68:	4501                	li	a0,0
}
ffffffffc0204f6a:	8082                	ret

ffffffffc0204f6c <stride_proc_tick>:

static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc)
{
    if (proc->time_slice > 0) {
ffffffffc0204f6c:	1205a783          	lw	a5,288(a1)
ffffffffc0204f70:	00f05563          	blez	a5,ffffffffc0204f7a <stride_proc_tick+0xe>
        proc->time_slice--;
ffffffffc0204f74:	37fd                	addiw	a5,a5,-1
ffffffffc0204f76:	12f5a023          	sw	a5,288(a1)
    }
    if (proc->time_slice == 0) {
ffffffffc0204f7a:	e399                	bnez	a5,ffffffffc0204f80 <stride_proc_tick+0x14>
        proc->need_resched = 1;
ffffffffc0204f7c:	4785                	li	a5,1
ffffffffc0204f7e:	ed9c                	sd	a5,24(a1)
    }
}
ffffffffc0204f80:	8082                	ret

ffffffffc0204f82 <skew_heap_merge.constprop.0>:
}

static inline skew_heap_entry_t *
skew_heap_merge(skew_heap_entry_t *a, skew_heap_entry_t *b,
ffffffffc0204f82:	7139                	addi	sp,sp,-64
ffffffffc0204f84:	f822                	sd	s0,48(sp)
ffffffffc0204f86:	fc06                	sd	ra,56(sp)
ffffffffc0204f88:	842e                	mv	s0,a1
                compare_f comp)
{
     if (a == NULL) return b;
ffffffffc0204f8a:	c93d                	beqz	a0,ffffffffc0205000 <skew_heap_merge.constprop.0+0x7e>
ffffffffc0204f8c:	f04a                	sd	s2,32(sp)
ffffffffc0204f8e:	892a                	mv	s2,a0
     else if (b == NULL) return a;
ffffffffc0204f90:	cde9                	beqz	a1,ffffffffc020506a <skew_heap_merge.constprop.0+0xe8>
    if (p->lab6_stride < q->lab6_stride) {
ffffffffc0204f92:	4d1c                	lw	a5,24(a0)
ffffffffc0204f94:	4d98                	lw	a4,24(a1)
ffffffffc0204f96:	f426                	sd	s1,40(sp)
ffffffffc0204f98:	e852                	sd	s4,16(sp)
ffffffffc0204f9a:	06e7e863          	bltu	a5,a4,ffffffffc020500a <skew_heap_merge.constprop.0+0x88>
          return a;
     }
     else
     {
          r = b->left;
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0204f9e:	6984                	ld	s1,16(a1)
          r = b->left;
ffffffffc0204fa0:	0085ba03          	ld	s4,8(a1)
     else if (b == NULL) return a;
ffffffffc0204fa4:	10048663          	beqz	s1,ffffffffc02050b0 <skew_heap_merge.constprop.0+0x12e>
ffffffffc0204fa8:	4c98                	lw	a4,24(s1)
ffffffffc0204faa:	ec4e                	sd	s3,24(sp)
ffffffffc0204fac:	e456                	sd	s5,8(sp)
ffffffffc0204fae:	0ce7e463          	bltu	a5,a4,ffffffffc0205076 <skew_heap_merge.constprop.0+0xf4>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0204fb2:	0104b983          	ld	s3,16(s1)
          r = b->left;
ffffffffc0204fb6:	0084ba83          	ld	s5,8(s1)
     else if (b == NULL) return a;
ffffffffc0204fba:	02098463          	beqz	s3,ffffffffc0204fe2 <skew_heap_merge.constprop.0+0x60>
ffffffffc0204fbe:	0189a703          	lw	a4,24(s3)
ffffffffc0204fc2:	12e7ef63          	bltu	a5,a4,ffffffffc0205100 <skew_heap_merge.constprop.0+0x17e>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0204fc6:	0109b583          	ld	a1,16(s3)
          r = b->left;
ffffffffc0204fca:	0089b903          	ld	s2,8(s3)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0204fce:	fb5ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          
          b->left = l;
ffffffffc0204fd2:	00a9b423          	sd	a0,8(s3)
          b->right = r;
ffffffffc0204fd6:	0129b823          	sd	s2,16(s3)
          if (l) l->parent = b;
ffffffffc0204fda:	c119                	beqz	a0,ffffffffc0204fe0 <skew_heap_merge.constprop.0+0x5e>
ffffffffc0204fdc:	01353023          	sd	s3,0(a0)
     if (a == NULL) return b;
ffffffffc0204fe0:	894e                	mv	s2,s3
          b->right = r;
ffffffffc0204fe2:	0154b823          	sd	s5,16(s1)
          if (l) l->parent = b;
ffffffffc0204fe6:	69e2                	ld	s3,24(sp)
ffffffffc0204fe8:	6aa2                	ld	s5,8(sp)
          b->left = l;
ffffffffc0204fea:	0124b423          	sd	s2,8(s1)
          if (l) l->parent = b;
ffffffffc0204fee:	00993023          	sd	s1,0(s2)
          b->left = l;
ffffffffc0204ff2:	e404                	sd	s1,8(s0)
          b->right = r;
ffffffffc0204ff4:	01443823          	sd	s4,16(s0)
          if (l) l->parent = b;
ffffffffc0204ff8:	e080                	sd	s0,0(s1)
ffffffffc0204ffa:	7902                	ld	s2,32(sp)
ffffffffc0204ffc:	74a2                	ld	s1,40(sp)
ffffffffc0204ffe:	6a42                	ld	s4,16(sp)

          return b;
     }
}
ffffffffc0205000:	70e2                	ld	ra,56(sp)
     if (a == NULL) return b;
ffffffffc0205002:	8522                	mv	a0,s0
}
ffffffffc0205004:	7442                	ld	s0,48(sp)
ffffffffc0205006:	6121                	addi	sp,sp,64
ffffffffc0205008:	8082                	ret
          l = skew_heap_merge(a->right, b, comp);
ffffffffc020500a:	6904                	ld	s1,16(a0)
          r = a->left;
ffffffffc020500c:	00853a03          	ld	s4,8(a0)
     if (a == NULL) return b;
ffffffffc0205010:	c4a9                	beqz	s1,ffffffffc020505a <skew_heap_merge.constprop.0+0xd8>
ffffffffc0205012:	4c9c                	lw	a5,24(s1)
ffffffffc0205014:	0ae7e063          	bltu	a5,a4,ffffffffc02050b4 <skew_heap_merge.constprop.0+0x132>
ffffffffc0205018:	ec4e                	sd	s3,24(sp)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc020501a:	0105b983          	ld	s3,16(a1)
ffffffffc020501e:	e456                	sd	s5,8(sp)
          r = b->left;
ffffffffc0205020:	0085ba83          	ld	s5,8(a1)
     else if (b == NULL) return a;
ffffffffc0205024:	02098563          	beqz	s3,ffffffffc020504e <skew_heap_merge.constprop.0+0xcc>
ffffffffc0205028:	0189a703          	lw	a4,24(s3)
ffffffffc020502c:	08e7ee63          	bltu	a5,a4,ffffffffc02050c8 <skew_heap_merge.constprop.0+0x146>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0205030:	0109b583          	ld	a1,16(s3)
ffffffffc0205034:	8526                	mv	a0,s1
          r = b->left;
ffffffffc0205036:	0089b483          	ld	s1,8(s3)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc020503a:	f49ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          b->left = l;
ffffffffc020503e:	00a9b423          	sd	a0,8(s3)
          b->right = r;
ffffffffc0205042:	0099b823          	sd	s1,16(s3)
          if (l) l->parent = b;
ffffffffc0205046:	c119                	beqz	a0,ffffffffc020504c <skew_heap_merge.constprop.0+0xca>
ffffffffc0205048:	01353023          	sd	s3,0(a0)
     if (a == NULL) return b;
ffffffffc020504c:	84ce                	mv	s1,s3
          b->right = r;
ffffffffc020504e:	01543823          	sd	s5,16(s0)
          if (l) l->parent = b;
ffffffffc0205052:	69e2                	ld	s3,24(sp)
ffffffffc0205054:	6aa2                	ld	s5,8(sp)
          b->left = l;
ffffffffc0205056:	e404                	sd	s1,8(s0)
          if (l) l->parent = b;
ffffffffc0205058:	e080                	sd	s0,0(s1)
          a->right = r;
ffffffffc020505a:	01493823          	sd	s4,16(s2)
          if (l) l->parent = a;
ffffffffc020505e:	74a2                	ld	s1,40(sp)
ffffffffc0205060:	6a42                	ld	s4,16(sp)
          a->left = l;
ffffffffc0205062:	00893423          	sd	s0,8(s2)
          if (l) l->parent = a;
ffffffffc0205066:	01243023          	sd	s2,0(s0)
}
ffffffffc020506a:	70e2                	ld	ra,56(sp)
ffffffffc020506c:	7442                	ld	s0,48(sp)
     else if (b == NULL) return a;
ffffffffc020506e:	854a                	mv	a0,s2
ffffffffc0205070:	7902                	ld	s2,32(sp)
}
ffffffffc0205072:	6121                	addi	sp,sp,64
ffffffffc0205074:	8082                	ret
          l = skew_heap_merge(a->right, b, comp);
ffffffffc0205076:	01053983          	ld	s3,16(a0)
          r = a->left;
ffffffffc020507a:	00853a83          	ld	s5,8(a0)
     if (a == NULL) return b;
ffffffffc020507e:	02098163          	beqz	s3,ffffffffc02050a0 <skew_heap_merge.constprop.0+0x11e>
ffffffffc0205082:	0189a783          	lw	a5,24(s3)
ffffffffc0205086:	04e7ed63          	bltu	a5,a4,ffffffffc02050e0 <skew_heap_merge.constprop.0+0x15e>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc020508a:	688c                	ld	a1,16(s1)
ffffffffc020508c:	854e                	mv	a0,s3
          r = b->left;
ffffffffc020508e:	0084b983          	ld	s3,8(s1)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0205092:	ef1ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          b->left = l;
ffffffffc0205096:	e488                	sd	a0,8(s1)
          b->right = r;
ffffffffc0205098:	0134b823          	sd	s3,16(s1)
          if (l) l->parent = b;
ffffffffc020509c:	c111                	beqz	a0,ffffffffc02050a0 <skew_heap_merge.constprop.0+0x11e>
ffffffffc020509e:	e104                	sd	s1,0(a0)
          a->right = r;
ffffffffc02050a0:	01593823          	sd	s5,16(s2)
          if (l) l->parent = a;
ffffffffc02050a4:	69e2                	ld	s3,24(sp)
ffffffffc02050a6:	6aa2                	ld	s5,8(sp)
          a->left = l;
ffffffffc02050a8:	00993423          	sd	s1,8(s2)
          if (l) l->parent = a;
ffffffffc02050ac:	0124b023          	sd	s2,0(s1)
     else if (b == NULL) return a;
ffffffffc02050b0:	84ca                	mv	s1,s2
ffffffffc02050b2:	b781                	j	ffffffffc0204ff2 <skew_heap_merge.constprop.0+0x70>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02050b4:	6888                	ld	a0,16(s1)
          r = a->left;
ffffffffc02050b6:	6480                	ld	s0,8(s1)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02050b8:	ecbff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc02050bc:	e488                	sd	a0,8(s1)
          a->right = r;
ffffffffc02050be:	e880                	sd	s0,16(s1)
          if (l) l->parent = a;
ffffffffc02050c0:	c111                	beqz	a0,ffffffffc02050c4 <skew_heap_merge.constprop.0+0x142>
ffffffffc02050c2:	e104                	sd	s1,0(a0)
     else if (b == NULL) return a;
ffffffffc02050c4:	8426                	mv	s0,s1
ffffffffc02050c6:	bf51                	j	ffffffffc020505a <skew_heap_merge.constprop.0+0xd8>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02050c8:	6888                	ld	a0,16(s1)
ffffffffc02050ca:	85ce                	mv	a1,s3
          r = a->left;
ffffffffc02050cc:	0084b983          	ld	s3,8(s1)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02050d0:	eb3ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc02050d4:	e488                	sd	a0,8(s1)
          a->right = r;
ffffffffc02050d6:	0134b823          	sd	s3,16(s1)
          if (l) l->parent = a;
ffffffffc02050da:	d935                	beqz	a0,ffffffffc020504e <skew_heap_merge.constprop.0+0xcc>
ffffffffc02050dc:	e104                	sd	s1,0(a0)
          if (l) l->parent = b;
ffffffffc02050de:	bf85                	j	ffffffffc020504e <skew_heap_merge.constprop.0+0xcc>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02050e0:	0109b503          	ld	a0,16(s3)
ffffffffc02050e4:	85a6                	mv	a1,s1
          r = a->left;
ffffffffc02050e6:	0089b483          	ld	s1,8(s3)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02050ea:	e99ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc02050ee:	00a9b423          	sd	a0,8(s3)
          a->right = r;
ffffffffc02050f2:	0099b823          	sd	s1,16(s3)
          if (l) l->parent = a;
ffffffffc02050f6:	c119                	beqz	a0,ffffffffc02050fc <skew_heap_merge.constprop.0+0x17a>
ffffffffc02050f8:	01353023          	sd	s3,0(a0)
     else if (b == NULL) return a;
ffffffffc02050fc:	84ce                	mv	s1,s3
ffffffffc02050fe:	b74d                	j	ffffffffc02050a0 <skew_heap_merge.constprop.0+0x11e>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc0205100:	6908                	ld	a0,16(a0)
ffffffffc0205102:	85ce                	mv	a1,s3
          r = a->left;
ffffffffc0205104:	00893983          	ld	s3,8(s2)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc0205108:	e7bff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc020510c:	00a93423          	sd	a0,8(s2)
          a->right = r;
ffffffffc0205110:	01393823          	sd	s3,16(s2)
          if (l) l->parent = a;
ffffffffc0205114:	ec0507e3          	beqz	a0,ffffffffc0204fe2 <skew_heap_merge.constprop.0+0x60>
ffffffffc0205118:	01253023          	sd	s2,0(a0)
          if (l) l->parent = b;
ffffffffc020511c:	b5d9                	j	ffffffffc0204fe2 <skew_heap_merge.constprop.0+0x60>

ffffffffc020511e <stride_enqueue>:
    if (proc->time_slice <= 0 || proc->time_slice > rq->max_time_slice) {
ffffffffc020511e:	1205a783          	lw	a5,288(a1)
{
ffffffffc0205122:	7139                	addi	sp,sp,-64
ffffffffc0205124:	f822                	sd	s0,48(sp)
ffffffffc0205126:	f426                	sd	s1,40(sp)
ffffffffc0205128:	fc06                	sd	ra,56(sp)
ffffffffc020512a:	f04a                	sd	s2,32(sp)
    if (proc->time_slice <= 0 || proc->time_slice > rq->max_time_slice) {
ffffffffc020512c:	4958                	lw	a4,20(a0)
{
ffffffffc020512e:	842e                	mv	s0,a1
ffffffffc0205130:	84aa                	mv	s1,a0
    if (proc->time_slice <= 0 || proc->time_slice > rq->max_time_slice) {
ffffffffc0205132:	04f05663          	blez	a5,ffffffffc020517e <stride_enqueue+0x60>
ffffffffc0205136:	04f74463          	blt	a4,a5,ffffffffc020517e <stride_enqueue+0x60>
    rq->lab6_run_pool = skew_heap_insert(rq->lab6_run_pool, &proc->lab6_run_pool, proc_stride_comp);
ffffffffc020513a:	0184b903          	ld	s2,24(s1)
     a->left = a->right = a->parent = NULL;
ffffffffc020513e:	12043423          	sd	zero,296(s0)
ffffffffc0205142:	12043c23          	sd	zero,312(s0)
ffffffffc0205146:	12043823          	sd	zero,304(s0)
ffffffffc020514a:	12840593          	addi	a1,s0,296
     if (a == NULL) return b;
ffffffffc020514e:	00090c63          	beqz	s2,ffffffffc0205166 <stride_enqueue+0x48>
    if (p->lab6_stride < q->lab6_stride) {
ffffffffc0205152:	14042783          	lw	a5,320(s0)
ffffffffc0205156:	01892703          	lw	a4,24(s2)
ffffffffc020515a:	02f76563          	bltu	a4,a5,ffffffffc0205184 <stride_enqueue+0x66>
          b->left = l;
ffffffffc020515e:	13243823          	sd	s2,304(s0)
          if (l) l->parent = b;
ffffffffc0205162:	00b93023          	sd	a1,0(s2)
    rq->proc_num++;
ffffffffc0205166:	489c                	lw	a5,16(s1)
    rq->lab6_run_pool = skew_heap_insert(rq->lab6_run_pool, &proc->lab6_run_pool, proc_stride_comp);
ffffffffc0205168:	ec8c                	sd	a1,24(s1)
    proc->rq = rq;
ffffffffc020516a:	10943423          	sd	s1,264(s0)
}
ffffffffc020516e:	70e2                	ld	ra,56(sp)
ffffffffc0205170:	7442                	ld	s0,48(sp)
    rq->proc_num++;
ffffffffc0205172:	2785                	addiw	a5,a5,1
ffffffffc0205174:	c89c                	sw	a5,16(s1)
}
ffffffffc0205176:	7902                	ld	s2,32(sp)
ffffffffc0205178:	74a2                	ld	s1,40(sp)
ffffffffc020517a:	6121                	addi	sp,sp,64
ffffffffc020517c:	8082                	ret
        proc->time_slice = rq->max_time_slice;
ffffffffc020517e:	12e42023          	sw	a4,288(s0)
ffffffffc0205182:	bf65                	j	ffffffffc020513a <stride_enqueue+0x1c>
ffffffffc0205184:	ec4e                	sd	s3,24(sp)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc0205186:	01093983          	ld	s3,16(s2)
ffffffffc020518a:	e852                	sd	s4,16(sp)
          r = a->left;
ffffffffc020518c:	00893a03          	ld	s4,8(s2)
     if (a == NULL) return b;
ffffffffc0205190:	00098a63          	beqz	s3,ffffffffc02051a4 <stride_enqueue+0x86>
    if (p->lab6_stride < q->lab6_stride) {
ffffffffc0205194:	0189a703          	lw	a4,24(s3)
ffffffffc0205198:	02f76063          	bltu	a4,a5,ffffffffc02051b8 <stride_enqueue+0x9a>
          b->left = l;
ffffffffc020519c:	13343823          	sd	s3,304(s0)
          if (l) l->parent = b;
ffffffffc02051a0:	00b9b023          	sd	a1,0(s3)
          a->left = l;
ffffffffc02051a4:	00b93423          	sd	a1,8(s2)
          a->right = r;
ffffffffc02051a8:	01493823          	sd	s4,16(s2)
          if (l) l->parent = a;
ffffffffc02051ac:	0125b023          	sd	s2,0(a1)
ffffffffc02051b0:	69e2                	ld	s3,24(sp)
ffffffffc02051b2:	6a42                	ld	s4,16(sp)
     else if (b == NULL) return a;
ffffffffc02051b4:	85ca                	mv	a1,s2
ffffffffc02051b6:	bf45                	j	ffffffffc0205166 <stride_enqueue+0x48>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02051b8:	0109b503          	ld	a0,16(s3)
ffffffffc02051bc:	e456                	sd	s5,8(sp)
          r = a->left;
ffffffffc02051be:	0089ba83          	ld	s5,8(s3)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02051c2:	dc1ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc02051c6:	00a9b423          	sd	a0,8(s3)
          a->right = r;
ffffffffc02051ca:	0159b823          	sd	s5,16(s3)
          if (l) l->parent = a;
ffffffffc02051ce:	c119                	beqz	a0,ffffffffc02051d4 <stride_enqueue+0xb6>
ffffffffc02051d0:	01353023          	sd	s3,0(a0)
ffffffffc02051d4:	6aa2                	ld	s5,8(sp)
     else if (b == NULL) return a;
ffffffffc02051d6:	85ce                	mv	a1,s3
ffffffffc02051d8:	b7f1                	j	ffffffffc02051a4 <stride_enqueue+0x86>

ffffffffc02051da <stride_dequeue>:
{
ffffffffc02051da:	711d                	addi	sp,sp,-96
ffffffffc02051dc:	f456                	sd	s5,40(sp)
    assert(rq->proc_num > 0);
ffffffffc02051de:	01052a83          	lw	s5,16(a0)
{
ffffffffc02051e2:	ec86                	sd	ra,88(sp)
ffffffffc02051e4:	e8a2                	sd	s0,80(sp)
ffffffffc02051e6:	e4a6                	sd	s1,72(sp)
ffffffffc02051e8:	e0ca                	sd	s2,64(sp)
    assert(rq->proc_num > 0);
ffffffffc02051ea:	200a8f63          	beqz	s5,ffffffffc0205408 <stride_dequeue+0x22e>
static inline skew_heap_entry_t *
skew_heap_remove(skew_heap_entry_t *a, skew_heap_entry_t *b,
                 compare_f comp)
{
     skew_heap_entry_t *p   = b->parent;
     skew_heap_entry_t *rep = skew_heap_merge(b->left, b->right, comp);
ffffffffc02051ee:	1305b903          	ld	s2,304(a1)
ffffffffc02051f2:	f852                	sd	s4,48(sp)
ffffffffc02051f4:	f05a                	sd	s6,32(sp)
ffffffffc02051f6:	ec5e                	sd	s7,24(sp)
     skew_heap_entry_t *p   = b->parent;
ffffffffc02051f8:	1285bb03          	ld	s6,296(a1)
    rq->lab6_run_pool = skew_heap_remove(rq->lab6_run_pool, &proc->lab6_run_pool, proc_stride_comp);
ffffffffc02051fc:	01853b83          	ld	s7,24(a0)
     skew_heap_entry_t *rep = skew_heap_merge(b->left, b->right, comp);
ffffffffc0205200:	1385b403          	ld	s0,312(a1)
ffffffffc0205204:	8a2a                	mv	s4,a0
ffffffffc0205206:	84ae                	mv	s1,a1
     if (a == NULL) return b;
ffffffffc0205208:	16090d63          	beqz	s2,ffffffffc0205382 <stride_dequeue+0x1a8>
     else if (b == NULL) return a;
ffffffffc020520c:	12040263          	beqz	s0,ffffffffc0205330 <stride_dequeue+0x156>
    if (p->lab6_stride < q->lab6_stride) {
ffffffffc0205210:	01892783          	lw	a5,24(s2)
ffffffffc0205214:	4c18                	lw	a4,24(s0)
ffffffffc0205216:	fc4e                	sd	s3,56(sp)
ffffffffc0205218:	e466                	sd	s9,8(sp)
ffffffffc020521a:	0ae7e663          	bltu	a5,a4,ffffffffc02052c6 <stride_dequeue+0xec>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc020521e:	01043983          	ld	s3,16(s0)
          r = b->left;
ffffffffc0205222:	00843c83          	ld	s9,8(s0)
     else if (b == NULL) return a;
ffffffffc0205226:	14098963          	beqz	s3,ffffffffc0205378 <stride_dequeue+0x19e>
ffffffffc020522a:	0189a703          	lw	a4,24(s3)
ffffffffc020522e:	e862                	sd	s8,16(sp)
ffffffffc0205230:	e06a                	sd	s10,0(sp)
ffffffffc0205232:	10e7e363          	bltu	a5,a4,ffffffffc0205338 <stride_dequeue+0x15e>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0205236:	0109bc03          	ld	s8,16(s3)
          r = b->left;
ffffffffc020523a:	0089bd03          	ld	s10,8(s3)
     else if (b == NULL) return a;
ffffffffc020523e:	020c0563          	beqz	s8,ffffffffc0205268 <stride_dequeue+0x8e>
ffffffffc0205242:	018c2703          	lw	a4,24(s8)
ffffffffc0205246:	1ae7e163          	bltu	a5,a4,ffffffffc02053e8 <stride_dequeue+0x20e>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc020524a:	010c3583          	ld	a1,16(s8)
ffffffffc020524e:	854a                	mv	a0,s2
          r = b->left;
ffffffffc0205250:	008c3903          	ld	s2,8(s8)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0205254:	d2fff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          b->left = l;
ffffffffc0205258:	00ac3423          	sd	a0,8(s8)
          b->right = r;
ffffffffc020525c:	012c3823          	sd	s2,16(s8)
          if (l) l->parent = b;
ffffffffc0205260:	c119                	beqz	a0,ffffffffc0205266 <stride_dequeue+0x8c>
ffffffffc0205262:	01853023          	sd	s8,0(a0)
     if (a == NULL) return b;
ffffffffc0205266:	8962                	mv	s2,s8
          b->right = r;
ffffffffc0205268:	01a9b823          	sd	s10,16(s3)
          if (l) l->parent = b;
ffffffffc020526c:	6c42                	ld	s8,16(sp)
ffffffffc020526e:	6d02                	ld	s10,0(sp)
          b->left = l;
ffffffffc0205270:	0129b423          	sd	s2,8(s3)
          if (l) l->parent = b;
ffffffffc0205274:	01393023          	sd	s3,0(s2)
          b->left = l;
ffffffffc0205278:	01343423          	sd	s3,8(s0)
          b->right = r;
ffffffffc020527c:	01943823          	sd	s9,16(s0)
          if (l) l->parent = b;
ffffffffc0205280:	0089b023          	sd	s0,0(s3)
     if (rep) rep->parent = p;
ffffffffc0205284:	6ca2                	ld	s9,8(sp)
ffffffffc0205286:	79e2                	ld	s3,56(sp)
ffffffffc0205288:	01643023          	sd	s6,0(s0)
     
     if (p)
ffffffffc020528c:	000b0b63          	beqz	s6,ffffffffc02052a2 <stride_dequeue+0xc8>
     {
          if (p->left == b)
ffffffffc0205290:	008b3703          	ld	a4,8(s6)
    rq->lab6_run_pool = skew_heap_remove(rq->lab6_run_pool, &proc->lab6_run_pool, proc_stride_comp);
ffffffffc0205294:	12848793          	addi	a5,s1,296
ffffffffc0205298:	0ef70263          	beq	a4,a5,ffffffffc020537c <stride_dequeue+0x1a2>
               p->left = rep;
          else p->right = rep;
ffffffffc020529c:	008b3823          	sd	s0,16(s6)
          return a;
ffffffffc02052a0:	845e                	mv	s0,s7
ffffffffc02052a2:	008a3c23          	sd	s0,24(s4) # 1018 <_binary_obj___user_softint_out_size-0x7980>
}
ffffffffc02052a6:	60e6                	ld	ra,88(sp)
    rq->proc_num--;
ffffffffc02052a8:	6446                	ld	s0,80(sp)
    proc->rq = NULL;
ffffffffc02052aa:	1004b423          	sd	zero,264(s1)
    rq->proc_num--;
ffffffffc02052ae:	fffa879b          	addiw	a5,s5,-1
ffffffffc02052b2:	00fa2823          	sw	a5,16(s4)
ffffffffc02052b6:	64a6                	ld	s1,72(sp)
ffffffffc02052b8:	6906                	ld	s2,64(sp)
ffffffffc02052ba:	7a42                	ld	s4,48(sp)
ffffffffc02052bc:	7b02                	ld	s6,32(sp)
ffffffffc02052be:	6be2                	ld	s7,24(sp)
}
ffffffffc02052c0:	7aa2                	ld	s5,40(sp)
ffffffffc02052c2:	6125                	addi	sp,sp,96
ffffffffc02052c4:	8082                	ret
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02052c6:	01093983          	ld	s3,16(s2)
          r = a->left;
ffffffffc02052ca:	00893c83          	ld	s9,8(s2)
     if (a == NULL) return b;
ffffffffc02052ce:	04098963          	beqz	s3,ffffffffc0205320 <stride_dequeue+0x146>
    if (p->lab6_stride < q->lab6_stride) {
ffffffffc02052d2:	0189a783          	lw	a5,24(s3)
ffffffffc02052d6:	0ae7ea63          	bltu	a5,a4,ffffffffc020538a <stride_dequeue+0x1b0>
ffffffffc02052da:	e862                	sd	s8,16(sp)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc02052dc:	01043c03          	ld	s8,16(s0)
ffffffffc02052e0:	e06a                	sd	s10,0(sp)
          r = b->left;
ffffffffc02052e2:	00843d03          	ld	s10,8(s0)
     else if (b == NULL) return a;
ffffffffc02052e6:	020c0563          	beqz	s8,ffffffffc0205310 <stride_dequeue+0x136>
ffffffffc02052ea:	018c2703          	lw	a4,24(s8)
ffffffffc02052ee:	0ce7ee63          	bltu	a5,a4,ffffffffc02053ca <stride_dequeue+0x1f0>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc02052f2:	010c3583          	ld	a1,16(s8)
ffffffffc02052f6:	854e                	mv	a0,s3
          r = b->left;
ffffffffc02052f8:	008c3983          	ld	s3,8(s8)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc02052fc:	c87ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          b->left = l;
ffffffffc0205300:	00ac3423          	sd	a0,8(s8)
          b->right = r;
ffffffffc0205304:	013c3823          	sd	s3,16(s8)
          if (l) l->parent = b;
ffffffffc0205308:	c119                	beqz	a0,ffffffffc020530e <stride_dequeue+0x134>
ffffffffc020530a:	01853023          	sd	s8,0(a0)
     if (a == NULL) return b;
ffffffffc020530e:	89e2                	mv	s3,s8
          b->right = r;
ffffffffc0205310:	01a43823          	sd	s10,16(s0)
          if (l) l->parent = b;
ffffffffc0205314:	6c42                	ld	s8,16(sp)
ffffffffc0205316:	6d02                	ld	s10,0(sp)
          b->left = l;
ffffffffc0205318:	01343423          	sd	s3,8(s0)
          if (l) l->parent = b;
ffffffffc020531c:	0089b023          	sd	s0,0(s3)
          a->right = r;
ffffffffc0205320:	01993823          	sd	s9,16(s2)
          if (l) l->parent = a;
ffffffffc0205324:	79e2                	ld	s3,56(sp)
ffffffffc0205326:	6ca2                	ld	s9,8(sp)
          a->left = l;
ffffffffc0205328:	00893423          	sd	s0,8(s2)
          if (l) l->parent = a;
ffffffffc020532c:	01243023          	sd	s2,0(s0)
     else if (b == NULL) return a;
ffffffffc0205330:	844a                	mv	s0,s2
     if (rep) rep->parent = p;
ffffffffc0205332:	01643023          	sd	s6,0(s0)
ffffffffc0205336:	bf99                	j	ffffffffc020528c <stride_dequeue+0xb2>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc0205338:	01093c03          	ld	s8,16(s2)
          r = a->left;
ffffffffc020533c:	00893d03          	ld	s10,8(s2)
     if (a == NULL) return b;
ffffffffc0205340:	020c0463          	beqz	s8,ffffffffc0205368 <stride_dequeue+0x18e>
ffffffffc0205344:	018c2783          	lw	a5,24(s8)
ffffffffc0205348:	06e7e163          	bltu	a5,a4,ffffffffc02053aa <stride_dequeue+0x1d0>
          l = skew_heap_merge(a, b->right, comp);
ffffffffc020534c:	0109b583          	ld	a1,16(s3)
ffffffffc0205350:	8562                	mv	a0,s8
          r = b->left;
ffffffffc0205352:	0089bc03          	ld	s8,8(s3)
          l = skew_heap_merge(a, b->right, comp);
ffffffffc0205356:	c2dff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          b->left = l;
ffffffffc020535a:	00a9b423          	sd	a0,8(s3)
          b->right = r;
ffffffffc020535e:	0189b823          	sd	s8,16(s3)
          if (l) l->parent = b;
ffffffffc0205362:	c119                	beqz	a0,ffffffffc0205368 <stride_dequeue+0x18e>
ffffffffc0205364:	01353023          	sd	s3,0(a0)
          a->right = r;
ffffffffc0205368:	01a93823          	sd	s10,16(s2)
          if (l) l->parent = a;
ffffffffc020536c:	6c42                	ld	s8,16(sp)
ffffffffc020536e:	6d02                	ld	s10,0(sp)
          a->left = l;
ffffffffc0205370:	01393423          	sd	s3,8(s2)
          if (l) l->parent = a;
ffffffffc0205374:	0129b023          	sd	s2,0(s3)
     else if (b == NULL) return a;
ffffffffc0205378:	89ca                	mv	s3,s2
ffffffffc020537a:	bdfd                	j	ffffffffc0205278 <stride_dequeue+0x9e>
               p->left = rep;
ffffffffc020537c:	008b3423          	sd	s0,8(s6)
ffffffffc0205380:	b705                	j	ffffffffc02052a0 <stride_dequeue+0xc6>
     if (rep) rep->parent = p;
ffffffffc0205382:	d409                	beqz	s0,ffffffffc020528c <stride_dequeue+0xb2>
ffffffffc0205384:	01643023          	sd	s6,0(s0)
ffffffffc0205388:	b711                	j	ffffffffc020528c <stride_dequeue+0xb2>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc020538a:	0109b503          	ld	a0,16(s3)
ffffffffc020538e:	85a2                	mv	a1,s0
          r = a->left;
ffffffffc0205390:	0089b403          	ld	s0,8(s3)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc0205394:	befff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc0205398:	00a9b423          	sd	a0,8(s3)
          a->right = r;
ffffffffc020539c:	0089b823          	sd	s0,16(s3)
          if (l) l->parent = a;
ffffffffc02053a0:	c119                	beqz	a0,ffffffffc02053a6 <stride_dequeue+0x1cc>
ffffffffc02053a2:	01353023          	sd	s3,0(a0)
     else if (b == NULL) return a;
ffffffffc02053a6:	844e                	mv	s0,s3
ffffffffc02053a8:	bfa5                	j	ffffffffc0205320 <stride_dequeue+0x146>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02053aa:	010c3503          	ld	a0,16(s8)
ffffffffc02053ae:	85ce                	mv	a1,s3
          r = a->left;
ffffffffc02053b0:	008c3983          	ld	s3,8(s8)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02053b4:	bcfff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc02053b8:	00ac3423          	sd	a0,8(s8)
          a->right = r;
ffffffffc02053bc:	013c3823          	sd	s3,16(s8)
          if (l) l->parent = a;
ffffffffc02053c0:	c119                	beqz	a0,ffffffffc02053c6 <stride_dequeue+0x1ec>
ffffffffc02053c2:	01853023          	sd	s8,0(a0)
     else if (b == NULL) return a;
ffffffffc02053c6:	89e2                	mv	s3,s8
ffffffffc02053c8:	b745                	j	ffffffffc0205368 <stride_dequeue+0x18e>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02053ca:	0109b503          	ld	a0,16(s3)
ffffffffc02053ce:	85e2                	mv	a1,s8
          r = a->left;
ffffffffc02053d0:	0089bc03          	ld	s8,8(s3)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02053d4:	bafff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc02053d8:	00a9b423          	sd	a0,8(s3)
          a->right = r;
ffffffffc02053dc:	0189b823          	sd	s8,16(s3)
          if (l) l->parent = a;
ffffffffc02053e0:	d905                	beqz	a0,ffffffffc0205310 <stride_dequeue+0x136>
ffffffffc02053e2:	01353023          	sd	s3,0(a0)
          if (l) l->parent = b;
ffffffffc02053e6:	b72d                	j	ffffffffc0205310 <stride_dequeue+0x136>
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02053e8:	01093503          	ld	a0,16(s2)
ffffffffc02053ec:	85e2                	mv	a1,s8
          r = a->left;
ffffffffc02053ee:	00893c03          	ld	s8,8(s2)
          l = skew_heap_merge(a->right, b, comp);
ffffffffc02053f2:	b91ff0ef          	jal	ffffffffc0204f82 <skew_heap_merge.constprop.0>
          a->left = l;
ffffffffc02053f6:	00a93423          	sd	a0,8(s2)
          a->right = r;
ffffffffc02053fa:	01893823          	sd	s8,16(s2)
          if (l) l->parent = a;
ffffffffc02053fe:	e60505e3          	beqz	a0,ffffffffc0205268 <stride_dequeue+0x8e>
ffffffffc0205402:	01253023          	sd	s2,0(a0)
          if (l) l->parent = b;
ffffffffc0205406:	b58d                	j	ffffffffc0205268 <stride_dequeue+0x8e>
    assert(rq->proc_num > 0);
ffffffffc0205408:	00002697          	auipc	a3,0x2
ffffffffc020540c:	11868693          	addi	a3,a3,280 # ffffffffc0207520 <etext+0x188a>
ffffffffc0205410:	00001617          	auipc	a2,0x1
ffffffffc0205414:	08060613          	addi	a2,a2,128 # ffffffffc0206490 <etext+0x7fa>
ffffffffc0205418:	02900593          	li	a1,41
ffffffffc020541c:	00002517          	auipc	a0,0x2
ffffffffc0205420:	11c50513          	addi	a0,a0,284 # ffffffffc0207538 <etext+0x18a2>
ffffffffc0205424:	fc4e                	sd	s3,56(sp)
ffffffffc0205426:	f852                	sd	s4,48(sp)
ffffffffc0205428:	f05a                	sd	s6,32(sp)
ffffffffc020542a:	ec5e                	sd	s7,24(sp)
ffffffffc020542c:	e862                	sd	s8,16(sp)
ffffffffc020542e:	e466                	sd	s9,8(sp)
ffffffffc0205430:	e06a                	sd	s10,0(sp)
ffffffffc0205432:	808fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0205436 <sched_class_proc_tick>:
    return sched_class->pick_next(rq);
}

void sched_class_proc_tick(struct proc_struct *proc)
{
    if (proc != idleproc)
ffffffffc0205436:	000aa797          	auipc	a5,0xaa
ffffffffc020543a:	0127b783          	ld	a5,18(a5) # ffffffffc02af448 <idleproc>
{
ffffffffc020543e:	85aa                	mv	a1,a0
    if (proc != idleproc)
ffffffffc0205440:	00a78c63          	beq	a5,a0,ffffffffc0205458 <sched_class_proc_tick+0x22>
    {
        sched_class->proc_tick(rq, proc);
ffffffffc0205444:	000aa797          	auipc	a5,0xaa
ffffffffc0205448:	0147b783          	ld	a5,20(a5) # ffffffffc02af458 <sched_class>
ffffffffc020544c:	000aa517          	auipc	a0,0xaa
ffffffffc0205450:	00453503          	ld	a0,4(a0) # ffffffffc02af450 <rq>
ffffffffc0205454:	779c                	ld	a5,40(a5)
ffffffffc0205456:	8782                	jr	a5
    }
    else
    {
        proc->need_resched = 1;
ffffffffc0205458:	4705                	li	a4,1
ffffffffc020545a:	ef98                	sd	a4,24(a5)
    }
}
ffffffffc020545c:	8082                	ret

ffffffffc020545e <sched_init>:

void sched_init(void)
{
    list_init(&timer_list);

    sched_class = &stride_sched_class;
ffffffffc020545e:	000a6697          	auipc	a3,0xa6
ffffffffc0205462:	ae268693          	addi	a3,a3,-1310 # ffffffffc02aaf40 <stride_sched_class>
{
ffffffffc0205466:	1141                	addi	sp,sp,-16

    rq = &__rq;
    rq->max_time_slice = MAX_TIME_SLICE;
    sched_class->init(rq);
ffffffffc0205468:	6690                	ld	a2,8(a3)
{
ffffffffc020546a:	e022                	sd	s0,0(sp)
ffffffffc020546c:	e406                	sd	ra,8(sp)
    elm->prev = elm->next = elm;
ffffffffc020546e:	000aa797          	auipc	a5,0xaa
ffffffffc0205472:	f5a78793          	addi	a5,a5,-166 # ffffffffc02af3c8 <timer_list>
    rq = &__rq;
ffffffffc0205476:	000aa717          	auipc	a4,0xaa
ffffffffc020547a:	f3270713          	addi	a4,a4,-206 # ffffffffc02af3a8 <__rq>
    rq->max_time_slice = MAX_TIME_SLICE;
ffffffffc020547e:	4595                	li	a1,5
    sched_class = &stride_sched_class;
ffffffffc0205480:	000aa417          	auipc	s0,0xaa
ffffffffc0205484:	fd840413          	addi	s0,s0,-40 # ffffffffc02af458 <sched_class>
ffffffffc0205488:	e79c                	sd	a5,8(a5)
ffffffffc020548a:	e39c                	sd	a5,0(a5)
    rq->max_time_slice = MAX_TIME_SLICE;
ffffffffc020548c:	cb4c                	sw	a1,20(a4)
    sched_class->init(rq);
ffffffffc020548e:	853a                	mv	a0,a4
    sched_class = &stride_sched_class;
ffffffffc0205490:	e014                	sd	a3,0(s0)
    rq = &__rq;
ffffffffc0205492:	000aa797          	auipc	a5,0xaa
ffffffffc0205496:	fae7bf23          	sd	a4,-66(a5) # ffffffffc02af450 <rq>
    sched_class->init(rq);
ffffffffc020549a:	9602                	jalr	a2

    cprintf("sched class: %s\n", sched_class->name);
ffffffffc020549c:	601c                	ld	a5,0(s0)
}
ffffffffc020549e:	6402                	ld	s0,0(sp)
ffffffffc02054a0:	60a2                	ld	ra,8(sp)
    cprintf("sched class: %s\n", sched_class->name);
ffffffffc02054a2:	638c                	ld	a1,0(a5)
ffffffffc02054a4:	00002517          	auipc	a0,0x2
ffffffffc02054a8:	0d450513          	addi	a0,a0,212 # ffffffffc0207578 <etext+0x18e2>
}
ffffffffc02054ac:	0141                	addi	sp,sp,16
    cprintf("sched class: %s\n", sched_class->name);
ffffffffc02054ae:	cfbfa06f          	j	ffffffffc02001a8 <cprintf>

ffffffffc02054b2 <wakeup_proc>:

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02054b2:	4118                	lw	a4,0(a0)
{
ffffffffc02054b4:	1141                	addi	sp,sp,-16
ffffffffc02054b6:	e406                	sd	ra,8(sp)
ffffffffc02054b8:	e022                	sd	s0,0(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02054ba:	478d                	li	a5,3
ffffffffc02054bc:	0cf70c63          	beq	a4,a5,ffffffffc0205594 <wakeup_proc+0xe2>
ffffffffc02054c0:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02054c2:	100027f3          	csrr	a5,sstatus
ffffffffc02054c6:	8b89                	andi	a5,a5,2
ffffffffc02054c8:	e7a9                	bnez	a5,ffffffffc0205512 <wakeup_proc+0x60>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc02054ca:	4789                	li	a5,2
ffffffffc02054cc:	08f70863          	beq	a4,a5,ffffffffc020555c <wakeup_proc+0xaa>
        {
            proc->state = PROC_RUNNABLE;
            proc->wait_state = 0;
            if (proc != current)
ffffffffc02054d0:	000aa717          	auipc	a4,0xaa
ffffffffc02054d4:	f6873703          	ld	a4,-152(a4) # ffffffffc02af438 <current>
            proc->wait_state = 0;
ffffffffc02054d8:	0e052623          	sw	zero,236(a0)
            proc->state = PROC_RUNNABLE;
ffffffffc02054dc:	c11c                	sw	a5,0(a0)
            if (proc != current)
ffffffffc02054de:	02e50663          	beq	a0,a4,ffffffffc020550a <wakeup_proc+0x58>
    if (proc != idleproc)
ffffffffc02054e2:	000aa797          	auipc	a5,0xaa
ffffffffc02054e6:	f667b783          	ld	a5,-154(a5) # ffffffffc02af448 <idleproc>
ffffffffc02054ea:	02f50063          	beq	a0,a5,ffffffffc020550a <wakeup_proc+0x58>
        sched_class->enqueue(rq, proc);
ffffffffc02054ee:	000aa797          	auipc	a5,0xaa
ffffffffc02054f2:	f6a7b783          	ld	a5,-150(a5) # ffffffffc02af458 <sched_class>
ffffffffc02054f6:	85a2                	mv	a1,s0
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc02054f8:	6402                	ld	s0,0(sp)
ffffffffc02054fa:	60a2                	ld	ra,8(sp)
        sched_class->enqueue(rq, proc);
ffffffffc02054fc:	000aa517          	auipc	a0,0xaa
ffffffffc0205500:	f5453503          	ld	a0,-172(a0) # ffffffffc02af450 <rq>
ffffffffc0205504:	6b9c                	ld	a5,16(a5)
}
ffffffffc0205506:	0141                	addi	sp,sp,16
        sched_class->enqueue(rq, proc);
ffffffffc0205508:	8782                	jr	a5
}
ffffffffc020550a:	60a2                	ld	ra,8(sp)
ffffffffc020550c:	6402                	ld	s0,0(sp)
ffffffffc020550e:	0141                	addi	sp,sp,16
ffffffffc0205510:	8082                	ret
        intr_disable();
ffffffffc0205512:	c1cfb0ef          	jal	ffffffffc020092e <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc0205516:	4018                	lw	a4,0(s0)
ffffffffc0205518:	4789                	li	a5,2
ffffffffc020551a:	06f70063          	beq	a4,a5,ffffffffc020557a <wakeup_proc+0xc8>
            if (proc != current)
ffffffffc020551e:	000aa717          	auipc	a4,0xaa
ffffffffc0205522:	f1a73703          	ld	a4,-230(a4) # ffffffffc02af438 <current>
            proc->wait_state = 0;
ffffffffc0205526:	0e042623          	sw	zero,236(s0)
            proc->state = PROC_RUNNABLE;
ffffffffc020552a:	c01c                	sw	a5,0(s0)
            if (proc != current)
ffffffffc020552c:	02e40363          	beq	s0,a4,ffffffffc0205552 <wakeup_proc+0xa0>
    if (proc != idleproc)
ffffffffc0205530:	000aa797          	auipc	a5,0xaa
ffffffffc0205534:	f187b783          	ld	a5,-232(a5) # ffffffffc02af448 <idleproc>
ffffffffc0205538:	00f40d63          	beq	s0,a5,ffffffffc0205552 <wakeup_proc+0xa0>
        sched_class->enqueue(rq, proc);
ffffffffc020553c:	000aa797          	auipc	a5,0xaa
ffffffffc0205540:	f1c7b783          	ld	a5,-228(a5) # ffffffffc02af458 <sched_class>
ffffffffc0205544:	000aa517          	auipc	a0,0xaa
ffffffffc0205548:	f0c53503          	ld	a0,-244(a0) # ffffffffc02af450 <rq>
ffffffffc020554c:	85a2                	mv	a1,s0
ffffffffc020554e:	6b9c                	ld	a5,16(a5)
ffffffffc0205550:	9782                	jalr	a5
}
ffffffffc0205552:	6402                	ld	s0,0(sp)
ffffffffc0205554:	60a2                	ld	ra,8(sp)
ffffffffc0205556:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0205558:	bd0fb06f          	j	ffffffffc0200928 <intr_enable>
ffffffffc020555c:	6402                	ld	s0,0(sp)
ffffffffc020555e:	60a2                	ld	ra,8(sp)
            warn("wakeup runnable process.\n");
ffffffffc0205560:	00002617          	auipc	a2,0x2
ffffffffc0205564:	06860613          	addi	a2,a2,104 # ffffffffc02075c8 <etext+0x1932>
ffffffffc0205568:	05100593          	li	a1,81
ffffffffc020556c:	00002517          	auipc	a0,0x2
ffffffffc0205570:	04450513          	addi	a0,a0,68 # ffffffffc02075b0 <etext+0x191a>
}
ffffffffc0205574:	0141                	addi	sp,sp,16
            warn("wakeup runnable process.\n");
ffffffffc0205576:	f2ffa06f          	j	ffffffffc02004a4 <__warn>
ffffffffc020557a:	00002617          	auipc	a2,0x2
ffffffffc020557e:	04e60613          	addi	a2,a2,78 # ffffffffc02075c8 <etext+0x1932>
ffffffffc0205582:	05100593          	li	a1,81
ffffffffc0205586:	00002517          	auipc	a0,0x2
ffffffffc020558a:	02a50513          	addi	a0,a0,42 # ffffffffc02075b0 <etext+0x191a>
ffffffffc020558e:	f17fa0ef          	jal	ffffffffc02004a4 <__warn>
    if (flag)
ffffffffc0205592:	b7c1                	j	ffffffffc0205552 <wakeup_proc+0xa0>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205594:	00002697          	auipc	a3,0x2
ffffffffc0205598:	ffc68693          	addi	a3,a3,-4 # ffffffffc0207590 <etext+0x18fa>
ffffffffc020559c:	00001617          	auipc	a2,0x1
ffffffffc02055a0:	ef460613          	addi	a2,a2,-268 # ffffffffc0206490 <etext+0x7fa>
ffffffffc02055a4:	04200593          	li	a1,66
ffffffffc02055a8:	00002517          	auipc	a0,0x2
ffffffffc02055ac:	00850513          	addi	a0,a0,8 # ffffffffc02075b0 <etext+0x191a>
ffffffffc02055b0:	e8bfa0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02055b4 <schedule>:

//lab4 2412101: schedule through the active Lab6 class.
void schedule(void)
{
ffffffffc02055b4:	7179                	addi	sp,sp,-48
ffffffffc02055b6:	f406                	sd	ra,40(sp)
ffffffffc02055b8:	f022                	sd	s0,32(sp)
ffffffffc02055ba:	ec26                	sd	s1,24(sp)
ffffffffc02055bc:	e84a                	sd	s2,16(sp)
ffffffffc02055be:	e44e                	sd	s3,8(sp)
ffffffffc02055c0:	e052                	sd	s4,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02055c2:	100027f3          	csrr	a5,sstatus
ffffffffc02055c6:	8b89                	andi	a5,a5,2
ffffffffc02055c8:	4a01                	li	s4,0
ffffffffc02055ca:	e3cd                	bnez	a5,ffffffffc020566c <schedule+0xb8>
    bool intr_flag;
    local_intr_save(intr_flag);
    current->need_resched = 0;
ffffffffc02055cc:	000aa497          	auipc	s1,0xaa
ffffffffc02055d0:	e6c48493          	addi	s1,s1,-404 # ffffffffc02af438 <current>
ffffffffc02055d4:	608c                	ld	a1,0(s1)
    if (current->state == PROC_RUNNABLE) {
ffffffffc02055d6:	4789                	li	a5,2
ffffffffc02055d8:	000aa917          	auipc	s2,0xaa
ffffffffc02055dc:	e7890913          	addi	s2,s2,-392 # ffffffffc02af450 <rq>
ffffffffc02055e0:	4198                	lw	a4,0(a1)
    current->need_resched = 0;
ffffffffc02055e2:	0005bc23          	sd	zero,24(a1)
    if (current->state == PROC_RUNNABLE) {
ffffffffc02055e6:	000aa997          	auipc	s3,0xaa
ffffffffc02055ea:	e7298993          	addi	s3,s3,-398 # ffffffffc02af458 <sched_class>
ffffffffc02055ee:	06f70263          	beq	a4,a5,ffffffffc0205652 <schedule+0x9e>
    return sched_class->pick_next(rq);
ffffffffc02055f2:	0009b783          	ld	a5,0(s3)
ffffffffc02055f6:	00093503          	ld	a0,0(s2)
ffffffffc02055fa:	739c                	ld	a5,32(a5)
ffffffffc02055fc:	9782                	jalr	a5
ffffffffc02055fe:	842a                	mv	s0,a0
        sched_class_enqueue(current); // wrapper skips idle
    }
    struct proc_struct *next = sched_class_pick_next();
    if (next != NULL) {
ffffffffc0205600:	c521                	beqz	a0,ffffffffc0205648 <schedule+0x94>
    sched_class->dequeue(rq, proc);
ffffffffc0205602:	0009b783          	ld	a5,0(s3)
ffffffffc0205606:	00093503          	ld	a0,0(s2)
ffffffffc020560a:	85a2                	mv	a1,s0
ffffffffc020560c:	6f9c                	ld	a5,24(a5)
ffffffffc020560e:	9782                	jalr	a5
        sched_class_dequeue(next);
    } else {
        next = idleproc;
    }
    next->runs++;
ffffffffc0205610:	441c                	lw	a5,8(s0)
    if (next != current) {
ffffffffc0205612:	6098                	ld	a4,0(s1)
    next->runs++;
ffffffffc0205614:	2785                	addiw	a5,a5,1
ffffffffc0205616:	c41c                	sw	a5,8(s0)
    if (next != current) {
ffffffffc0205618:	00870563          	beq	a4,s0,ffffffffc0205622 <schedule+0x6e>
        proc_run(next);
ffffffffc020561c:	8522                	mv	a0,s0
ffffffffc020561e:	86dfe0ef          	jal	ffffffffc0203e8a <proc_run>
    if (flag)
ffffffffc0205622:	000a1a63          	bnez	s4,ffffffffc0205636 <schedule+0x82>
    }
    local_intr_restore(intr_flag);
}
ffffffffc0205626:	70a2                	ld	ra,40(sp)
ffffffffc0205628:	7402                	ld	s0,32(sp)
ffffffffc020562a:	64e2                	ld	s1,24(sp)
ffffffffc020562c:	6942                	ld	s2,16(sp)
ffffffffc020562e:	69a2                	ld	s3,8(sp)
ffffffffc0205630:	6a02                	ld	s4,0(sp)
ffffffffc0205632:	6145                	addi	sp,sp,48
ffffffffc0205634:	8082                	ret
ffffffffc0205636:	7402                	ld	s0,32(sp)
ffffffffc0205638:	70a2                	ld	ra,40(sp)
ffffffffc020563a:	64e2                	ld	s1,24(sp)
ffffffffc020563c:	6942                	ld	s2,16(sp)
ffffffffc020563e:	69a2                	ld	s3,8(sp)
ffffffffc0205640:	6a02                	ld	s4,0(sp)
ffffffffc0205642:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0205644:	ae4fb06f          	j	ffffffffc0200928 <intr_enable>
        next = idleproc;
ffffffffc0205648:	000aa417          	auipc	s0,0xaa
ffffffffc020564c:	e0043403          	ld	s0,-512(s0) # ffffffffc02af448 <idleproc>
ffffffffc0205650:	b7c1                	j	ffffffffc0205610 <schedule+0x5c>
    if (proc != idleproc)
ffffffffc0205652:	000aa797          	auipc	a5,0xaa
ffffffffc0205656:	df67b783          	ld	a5,-522(a5) # ffffffffc02af448 <idleproc>
ffffffffc020565a:	f8f58ce3          	beq	a1,a5,ffffffffc02055f2 <schedule+0x3e>
        sched_class->enqueue(rq, proc);
ffffffffc020565e:	0009b783          	ld	a5,0(s3)
ffffffffc0205662:	00093503          	ld	a0,0(s2)
ffffffffc0205666:	6b9c                	ld	a5,16(a5)
ffffffffc0205668:	9782                	jalr	a5
ffffffffc020566a:	b761                	j	ffffffffc02055f2 <schedule+0x3e>
        intr_disable();
ffffffffc020566c:	ac2fb0ef          	jal	ffffffffc020092e <intr_disable>
        return 1;
ffffffffc0205670:	4a05                	li	s4,1
ffffffffc0205672:	bfa9                	j	ffffffffc02055cc <schedule+0x18>

ffffffffc0205674 <sys_gettime>:
static int sys_putc(uint64_t arg[]);
static int sys_pgdir(uint64_t arg[]);


static int sys_gettime(uint64_t arg[]){
    return (int)ticks*10;
ffffffffc0205674:	000aa797          	auipc	a5,0xaa
ffffffffc0205678:	d6c7b783          	ld	a5,-660(a5) # ffffffffc02af3e0 <ticks>
ffffffffc020567c:	0027951b          	slliw	a0,a5,0x2
ffffffffc0205680:	9d3d                	addw	a0,a0,a5
ffffffffc0205682:	0015151b          	slliw	a0,a0,0x1
}
ffffffffc0205686:	8082                	ret

ffffffffc0205688 <sys_getpid>:
    return do_execve((const char *)(uintptr_t)arg[0], (size_t)arg[1],
                     (unsigned char *)(uintptr_t)arg[2], (size_t)arg[3]);
}
static int sys_yield(uint64_t arg[]) { return do_yield(); }
static int sys_kill(uint64_t arg[]) { return do_kill((int)arg[0]); }
static int sys_getpid(uint64_t arg[]) { return current->pid; }
ffffffffc0205688:	000aa797          	auipc	a5,0xaa
ffffffffc020568c:	db07b783          	ld	a5,-592(a5) # ffffffffc02af438 <current>
ffffffffc0205690:	43c8                	lw	a0,4(a5)
ffffffffc0205692:	8082                	ret

ffffffffc0205694 <sys_lab6_set_priority>:
    lab6_set_priority(priority);
ffffffffc0205694:	4108                	lw	a0,0(a0)
static int sys_lab6_set_priority(uint64_t arg[]){
ffffffffc0205696:	1141                	addi	sp,sp,-16
ffffffffc0205698:	e406                	sd	ra,8(sp)
    lab6_set_priority(priority);
ffffffffc020569a:	ff6ff0ef          	jal	ffffffffc0204e90 <lab6_set_priority>
}
ffffffffc020569e:	60a2                	ld	ra,8(sp)
ffffffffc02056a0:	4501                	li	a0,0
ffffffffc02056a2:	0141                	addi	sp,sp,16
ffffffffc02056a4:	8082                	ret

ffffffffc02056a6 <sys_pgdir>:
static int sys_putc(uint64_t arg[]) { cputchar((int)arg[0]); return 0; }
static int sys_pgdir(uint64_t arg[]) { print_pgdir(); return 0; }
ffffffffc02056a6:	1141                	addi	sp,sp,-16
ffffffffc02056a8:	e406                	sd	ra,8(sp)
ffffffffc02056aa:	d1ffd0ef          	jal	ffffffffc02033c8 <print_pgdir>
ffffffffc02056ae:	60a2                	ld	ra,8(sp)
ffffffffc02056b0:	4501                	li	a0,0
ffffffffc02056b2:	0141                	addi	sp,sp,16
ffffffffc02056b4:	8082                	ret

ffffffffc02056b6 <sys_putc>:
static int sys_putc(uint64_t arg[]) { cputchar((int)arg[0]); return 0; }
ffffffffc02056b6:	4108                	lw	a0,0(a0)
ffffffffc02056b8:	1141                	addi	sp,sp,-16
ffffffffc02056ba:	e406                	sd	ra,8(sp)
ffffffffc02056bc:	b21fa0ef          	jal	ffffffffc02001dc <cputchar>
ffffffffc02056c0:	60a2                	ld	ra,8(sp)
ffffffffc02056c2:	4501                	li	a0,0
ffffffffc02056c4:	0141                	addi	sp,sp,16
ffffffffc02056c6:	8082                	ret

ffffffffc02056c8 <sys_kill>:
static int sys_kill(uint64_t arg[]) { return do_kill((int)arg[0]); }
ffffffffc02056c8:	4108                	lw	a0,0(a0)
ffffffffc02056ca:	f81fe06f          	j	ffffffffc020464a <do_kill>

ffffffffc02056ce <sys_yield>:
static int sys_yield(uint64_t arg[]) { return do_yield(); }
ffffffffc02056ce:	f6dfe06f          	j	ffffffffc020463a <do_yield>

ffffffffc02056d2 <sys_exec>:
static int sys_exec(uint64_t arg[]) {
ffffffffc02056d2:	1101                	addi	sp,sp,-32
ffffffffc02056d4:	e426                	sd	s1,8(sp)
    if (!user_mem_check(current->mm, arg[0], arg[1], 0) ||
ffffffffc02056d6:	000aa497          	auipc	s1,0xaa
ffffffffc02056da:	d6248493          	addi	s1,s1,-670 # ffffffffc02af438 <current>
ffffffffc02056de:	609c                	ld	a5,0(s1)
static int sys_exec(uint64_t arg[]) {
ffffffffc02056e0:	e822                	sd	s0,16(sp)
    if (!user_mem_check(current->mm, arg[0], arg[1], 0) ||
ffffffffc02056e2:	6510                	ld	a2,8(a0)
ffffffffc02056e4:	610c                	ld	a1,0(a0)
static int sys_exec(uint64_t arg[]) {
ffffffffc02056e6:	842a                	mv	s0,a0
    if (!user_mem_check(current->mm, arg[0], arg[1], 0) ||
ffffffffc02056e8:	7788                	ld	a0,40(a5)
ffffffffc02056ea:	4681                	li	a3,0
static int sys_exec(uint64_t arg[]) {
ffffffffc02056ec:	ec06                	sd	ra,24(sp)
    if (!user_mem_check(current->mm, arg[0], arg[1], 0) ||
ffffffffc02056ee:	dd6fe0ef          	jal	ffffffffc0203cc4 <user_mem_check>
ffffffffc02056f2:	c11d                	beqz	a0,ffffffffc0205718 <sys_exec+0x46>
        !user_mem_check(current->mm, arg[2], arg[3], 0)) {
ffffffffc02056f4:	609c                	ld	a5,0(s1)
ffffffffc02056f6:	6c10                	ld	a2,24(s0)
ffffffffc02056f8:	680c                	ld	a1,16(s0)
ffffffffc02056fa:	7788                	ld	a0,40(a5)
ffffffffc02056fc:	4681                	li	a3,0
ffffffffc02056fe:	dc6fe0ef          	jal	ffffffffc0203cc4 <user_mem_check>
    if (!user_mem_check(current->mm, arg[0], arg[1], 0) ||
ffffffffc0205702:	c919                	beqz	a0,ffffffffc0205718 <sys_exec+0x46>
    return do_execve((const char *)(uintptr_t)arg[0], (size_t)arg[1],
ffffffffc0205704:	6c14                	ld	a3,24(s0)
ffffffffc0205706:	6810                	ld	a2,16(s0)
ffffffffc0205708:	640c                	ld	a1,8(s0)
ffffffffc020570a:	6008                	ld	a0,0(s0)
}
ffffffffc020570c:	6442                	ld	s0,16(sp)
ffffffffc020570e:	60e2                	ld	ra,24(sp)
ffffffffc0205710:	64a2                	ld	s1,8(sp)
ffffffffc0205712:	6105                	addi	sp,sp,32
    return do_execve((const char *)(uintptr_t)arg[0], (size_t)arg[1],
ffffffffc0205714:	d18ff06f          	j	ffffffffc0204c2c <do_execve>
}
ffffffffc0205718:	60e2                	ld	ra,24(sp)
ffffffffc020571a:	6442                	ld	s0,16(sp)
ffffffffc020571c:	64a2                	ld	s1,8(sp)
ffffffffc020571e:	5575                	li	a0,-3
ffffffffc0205720:	6105                	addi	sp,sp,32
ffffffffc0205722:	8082                	ret

ffffffffc0205724 <sys_wait>:
    if (arg[1] != 0 && !user_mem_check(current->mm, arg[1], sizeof(int), 1)) {
ffffffffc0205724:	650c                	ld	a1,8(a0)
static int sys_wait(uint64_t arg[]) {
ffffffffc0205726:	1141                	addi	sp,sp,-16
ffffffffc0205728:	e022                	sd	s0,0(sp)
ffffffffc020572a:	e406                	sd	ra,8(sp)
ffffffffc020572c:	842a                	mv	s0,a0
    if (arg[1] != 0 && !user_mem_check(current->mm, arg[1], sizeof(int), 1)) {
ffffffffc020572e:	cd81                	beqz	a1,ffffffffc0205746 <sys_wait+0x22>
ffffffffc0205730:	000aa797          	auipc	a5,0xaa
ffffffffc0205734:	d087b783          	ld	a5,-760(a5) # ffffffffc02af438 <current>
ffffffffc0205738:	4685                	li	a3,1
ffffffffc020573a:	4611                	li	a2,4
ffffffffc020573c:	7788                	ld	a0,40(a5)
ffffffffc020573e:	d86fe0ef          	jal	ffffffffc0203cc4 <user_mem_check>
ffffffffc0205742:	c901                	beqz	a0,ffffffffc0205752 <sys_wait+0x2e>
    return do_wait((int)arg[0], (int *)(uintptr_t)arg[1]);
ffffffffc0205744:	640c                	ld	a1,8(s0)
ffffffffc0205746:	4008                	lw	a0,0(s0)
}
ffffffffc0205748:	6402                	ld	s0,0(sp)
ffffffffc020574a:	60a2                	ld	ra,8(sp)
ffffffffc020574c:	0141                	addi	sp,sp,16
    return do_wait((int)arg[0], (int *)(uintptr_t)arg[1]);
ffffffffc020574e:	f89fe06f          	j	ffffffffc02046d6 <do_wait>
}
ffffffffc0205752:	60a2                	ld	ra,8(sp)
ffffffffc0205754:	6402                	ld	s0,0(sp)
ffffffffc0205756:	5575                	li	a0,-3
ffffffffc0205758:	0141                	addi	sp,sp,16
ffffffffc020575a:	8082                	ret

ffffffffc020575c <sys_fork>:
    return do_fork(0, current->tf->gpr.sp, current->tf);
ffffffffc020575c:	000aa797          	auipc	a5,0xaa
ffffffffc0205760:	cdc7b783          	ld	a5,-804(a5) # ffffffffc02af438 <current>
ffffffffc0205764:	4501                	li	a0,0
ffffffffc0205766:	73d0                	ld	a2,160(a5)
ffffffffc0205768:	6a0c                	ld	a1,16(a2)
ffffffffc020576a:	fa2fe06f          	j	ffffffffc0203f0c <do_fork>

ffffffffc020576e <sys_exit>:
static int sys_exit(uint64_t arg[]) { return do_exit((int)arg[0]); }
ffffffffc020576e:	4108                	lw	a0,0(a0)
ffffffffc0205770:	d7ffe06f          	j	ffffffffc02044ee <do_exit>

ffffffffc0205774 <syscall>:

void syscall(void) {
    struct trapframe *tf = current->tf;
ffffffffc0205774:	000aa797          	auipc	a5,0xaa
ffffffffc0205778:	cc47b783          	ld	a5,-828(a5) # ffffffffc02af438 <current>
void syscall(void) {
ffffffffc020577c:	7139                	addi	sp,sp,-64
ffffffffc020577e:	f822                	sd	s0,48(sp)
    struct trapframe *tf = current->tf;
ffffffffc0205780:	73c0                	ld	s0,160(a5)
void syscall(void) {
ffffffffc0205782:	fc06                	sd	ra,56(sp)
    uintptr_t num = tf->gpr.a0;
    uint64_t args[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
                        tf->gpr.a4, tf->gpr.a5};
    int result = -E_INVAL;
    if (num < NUM_SYSCALLS && syscalls[num] != NULL) {
ffffffffc0205784:	0ff00713          	li	a4,255
    uint64_t args[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
ffffffffc0205788:	06043883          	ld	a7,96(s0)
ffffffffc020578c:	06843803          	ld	a6,104(s0)
ffffffffc0205790:	782c                	ld	a1,112(s0)
ffffffffc0205792:	7c30                	ld	a2,120(s0)
ffffffffc0205794:	6c34                	ld	a3,88(s0)
    uintptr_t num = tf->gpr.a0;
ffffffffc0205796:	683c                	ld	a5,80(s0)
    uint64_t args[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
ffffffffc0205798:	e846                	sd	a7,16(sp)
ffffffffc020579a:	ec42                	sd	a6,24(sp)
ffffffffc020579c:	f02e                	sd	a1,32(sp)
ffffffffc020579e:	f432                	sd	a2,40(sp)
ffffffffc02057a0:	e436                	sd	a3,8(sp)
ffffffffc02057a2:	5575                	li	a0,-3
    if (num < NUM_SYSCALLS && syscalls[num] != NULL) {
ffffffffc02057a4:	00f76c63          	bltu	a4,a5,ffffffffc02057bc <syscall+0x48>
ffffffffc02057a8:	078e                	slli	a5,a5,0x3
ffffffffc02057aa:	00002717          	auipc	a4,0x2
ffffffffc02057ae:	fae70713          	addi	a4,a4,-82 # ffffffffc0207758 <syscalls>
ffffffffc02057b2:	97ba                	add	a5,a5,a4
ffffffffc02057b4:	639c                	ld	a5,0(a5)
ffffffffc02057b6:	c399                	beqz	a5,ffffffffc02057bc <syscall+0x48>
        result = syscalls[num](args);
ffffffffc02057b8:	0028                	addi	a0,sp,8
ffffffffc02057ba:	9782                	jalr	a5
    }
    tf->gpr.a0 = (intptr_t)result;
}
ffffffffc02057bc:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = (intptr_t)result;
ffffffffc02057be:	e828                	sd	a0,80(s0)
}
ffffffffc02057c0:	7442                	ld	s0,48(sp)
ffffffffc02057c2:	6121                	addi	sp,sp,64
ffffffffc02057c4:	8082                	ret

ffffffffc02057c6 <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc02057c6:	9e3707b7          	lui	a5,0x9e370
ffffffffc02057ca:	2785                	addiw	a5,a5,1 # ffffffff9e370001 <_binary_obj___user_matrix_out_size+0xffffffff9e365149>
ffffffffc02057cc:	02a787bb          	mulw	a5,a5,a0
    return (hash >> (32 - bits));
ffffffffc02057d0:	02000513          	li	a0,32
ffffffffc02057d4:	9d0d                	subw	a0,a0,a1
}
ffffffffc02057d6:	00a7d53b          	srlw	a0,a5,a0
ffffffffc02057da:	8082                	ret

ffffffffc02057dc <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc02057dc:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02057e0:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc02057e2:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02057e6:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc02057e8:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02057ec:	f022                	sd	s0,32(sp)
ffffffffc02057ee:	ec26                	sd	s1,24(sp)
ffffffffc02057f0:	e84a                	sd	s2,16(sp)
ffffffffc02057f2:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc02057f4:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02057f8:	84aa                	mv	s1,a0
ffffffffc02057fa:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
ffffffffc02057fc:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc02057fe:	05067063          	bgeu	a2,a6,ffffffffc020583e <printnum+0x62>
ffffffffc0205802:	e44e                	sd	s3,8(sp)
ffffffffc0205804:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc0205806:	4785                	li	a5,1
ffffffffc0205808:	00e7d763          	bge	a5,a4,ffffffffc0205816 <printnum+0x3a>
            putch(padc, putdat);
ffffffffc020580c:	85ca                	mv	a1,s2
ffffffffc020580e:	854e                	mv	a0,s3
        while (-- width > 0)
ffffffffc0205810:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc0205812:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc0205814:	fc65                	bnez	s0,ffffffffc020580c <printnum+0x30>
ffffffffc0205816:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205818:	1a02                	slli	s4,s4,0x20
ffffffffc020581a:	020a5a13          	srli	s4,s4,0x20
ffffffffc020581e:	00002797          	auipc	a5,0x2
ffffffffc0205822:	dca78793          	addi	a5,a5,-566 # ffffffffc02075e8 <etext+0x1952>
ffffffffc0205826:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc0205828:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc020582a:	0007c503          	lbu	a0,0(a5)
}
ffffffffc020582e:	70a2                	ld	ra,40(sp)
ffffffffc0205830:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205832:	85ca                	mv	a1,s2
ffffffffc0205834:	87a6                	mv	a5,s1
}
ffffffffc0205836:	6942                	ld	s2,16(sp)
ffffffffc0205838:	64e2                	ld	s1,24(sp)
ffffffffc020583a:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc020583c:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc020583e:	03065633          	divu	a2,a2,a6
ffffffffc0205842:	8722                	mv	a4,s0
ffffffffc0205844:	f99ff0ef          	jal	ffffffffc02057dc <printnum>
ffffffffc0205848:	bfc1                	j	ffffffffc0205818 <printnum+0x3c>

ffffffffc020584a <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc020584a:	7119                	addi	sp,sp,-128
ffffffffc020584c:	f4a6                	sd	s1,104(sp)
ffffffffc020584e:	f0ca                	sd	s2,96(sp)
ffffffffc0205850:	ecce                	sd	s3,88(sp)
ffffffffc0205852:	e8d2                	sd	s4,80(sp)
ffffffffc0205854:	e4d6                	sd	s5,72(sp)
ffffffffc0205856:	e0da                	sd	s6,64(sp)
ffffffffc0205858:	f862                	sd	s8,48(sp)
ffffffffc020585a:	fc86                	sd	ra,120(sp)
ffffffffc020585c:	f8a2                	sd	s0,112(sp)
ffffffffc020585e:	fc5e                	sd	s7,56(sp)
ffffffffc0205860:	f466                	sd	s9,40(sp)
ffffffffc0205862:	f06a                	sd	s10,32(sp)
ffffffffc0205864:	ec6e                	sd	s11,24(sp)
ffffffffc0205866:	892a                	mv	s2,a0
ffffffffc0205868:	84ae                	mv	s1,a1
ffffffffc020586a:	8c32                	mv	s8,a2
ffffffffc020586c:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc020586e:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205872:	05500b13          	li	s6,85
ffffffffc0205876:	00002a97          	auipc	s5,0x2
ffffffffc020587a:	6e2a8a93          	addi	s5,s5,1762 # ffffffffc0207f58 <syscalls+0x800>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc020587e:	000c4503          	lbu	a0,0(s8)
ffffffffc0205882:	001c0413          	addi	s0,s8,1
ffffffffc0205886:	01350a63          	beq	a0,s3,ffffffffc020589a <vprintfmt+0x50>
            if (ch == '\0') {
ffffffffc020588a:	cd0d                	beqz	a0,ffffffffc02058c4 <vprintfmt+0x7a>
            putch(ch, putdat);
ffffffffc020588c:	85a6                	mv	a1,s1
ffffffffc020588e:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205890:	00044503          	lbu	a0,0(s0)
ffffffffc0205894:	0405                	addi	s0,s0,1
ffffffffc0205896:	ff351ae3          	bne	a0,s3,ffffffffc020588a <vprintfmt+0x40>
        width = precision = -1;
ffffffffc020589a:	5cfd                	li	s9,-1
ffffffffc020589c:	8d66                	mv	s10,s9
        char padc = ' ';
ffffffffc020589e:	02000d93          	li	s11,32
        lflag = altflag = 0;
ffffffffc02058a2:	4b81                	li	s7,0
ffffffffc02058a4:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02058a6:	00044683          	lbu	a3,0(s0)
ffffffffc02058aa:	00140c13          	addi	s8,s0,1
ffffffffc02058ae:	fdd6859b          	addiw	a1,a3,-35
ffffffffc02058b2:	0ff5f593          	zext.b	a1,a1
ffffffffc02058b6:	02bb6663          	bltu	s6,a1,ffffffffc02058e2 <vprintfmt+0x98>
ffffffffc02058ba:	058a                	slli	a1,a1,0x2
ffffffffc02058bc:	95d6                	add	a1,a1,s5
ffffffffc02058be:	4198                	lw	a4,0(a1)
ffffffffc02058c0:	9756                	add	a4,a4,s5
ffffffffc02058c2:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc02058c4:	70e6                	ld	ra,120(sp)
ffffffffc02058c6:	7446                	ld	s0,112(sp)
ffffffffc02058c8:	74a6                	ld	s1,104(sp)
ffffffffc02058ca:	7906                	ld	s2,96(sp)
ffffffffc02058cc:	69e6                	ld	s3,88(sp)
ffffffffc02058ce:	6a46                	ld	s4,80(sp)
ffffffffc02058d0:	6aa6                	ld	s5,72(sp)
ffffffffc02058d2:	6b06                	ld	s6,64(sp)
ffffffffc02058d4:	7be2                	ld	s7,56(sp)
ffffffffc02058d6:	7c42                	ld	s8,48(sp)
ffffffffc02058d8:	7ca2                	ld	s9,40(sp)
ffffffffc02058da:	7d02                	ld	s10,32(sp)
ffffffffc02058dc:	6de2                	ld	s11,24(sp)
ffffffffc02058de:	6109                	addi	sp,sp,128
ffffffffc02058e0:	8082                	ret
            putch('%', putdat);
ffffffffc02058e2:	85a6                	mv	a1,s1
ffffffffc02058e4:	02500513          	li	a0,37
ffffffffc02058e8:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc02058ea:	fff44783          	lbu	a5,-1(s0)
ffffffffc02058ee:	02500713          	li	a4,37
ffffffffc02058f2:	8c22                	mv	s8,s0
ffffffffc02058f4:	f8e785e3          	beq	a5,a4,ffffffffc020587e <vprintfmt+0x34>
ffffffffc02058f8:	ffec4783          	lbu	a5,-2(s8)
ffffffffc02058fc:	1c7d                	addi	s8,s8,-1
ffffffffc02058fe:	fee79de3          	bne	a5,a4,ffffffffc02058f8 <vprintfmt+0xae>
ffffffffc0205902:	bfb5                	j	ffffffffc020587e <vprintfmt+0x34>
                ch = *fmt;
ffffffffc0205904:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
ffffffffc0205908:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
ffffffffc020590a:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
ffffffffc020590e:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205912:	8462                	mv	s0,s8
                ch = *fmt;
ffffffffc0205914:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
ffffffffc0205916:	02e56463          	bltu	a0,a4,ffffffffc020593e <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
ffffffffc020591a:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
ffffffffc020591e:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc0205922:	0197073b          	addw	a4,a4,s9
ffffffffc0205926:	0017171b          	slliw	a4,a4,0x1
ffffffffc020592a:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
ffffffffc020592c:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc0205930:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc0205932:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
ffffffffc0205936:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
ffffffffc020593a:	feb570e3          	bgeu	a0,a1,ffffffffc020591a <vprintfmt+0xd0>
            if (width < 0)
ffffffffc020593e:	f60d54e3          	bgez	s10,ffffffffc02058a6 <vprintfmt+0x5c>
                width = precision, precision = -1;
ffffffffc0205942:	8d66                	mv	s10,s9
ffffffffc0205944:	5cfd                	li	s9,-1
ffffffffc0205946:	b785                	j	ffffffffc02058a6 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205948:	8db6                	mv	s11,a3
ffffffffc020594a:	8462                	mv	s0,s8
ffffffffc020594c:	bfa9                	j	ffffffffc02058a6 <vprintfmt+0x5c>
ffffffffc020594e:	8462                	mv	s0,s8
            altflag = 1;
ffffffffc0205950:	4b85                	li	s7,1
            goto reswitch;
ffffffffc0205952:	bf91                	j	ffffffffc02058a6 <vprintfmt+0x5c>
    if (lflag >= 2) {
ffffffffc0205954:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc0205956:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
ffffffffc020595a:	00c7c463          	blt	a5,a2,ffffffffc0205962 <vprintfmt+0x118>
    else if (lflag) {
ffffffffc020595e:	18060763          	beqz	a2,ffffffffc0205aec <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
ffffffffc0205962:	000a3603          	ld	a2,0(s4)
ffffffffc0205966:	46c1                	li	a3,16
ffffffffc0205968:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
ffffffffc020596a:	000d879b          	sext.w	a5,s11
ffffffffc020596e:	876a                	mv	a4,s10
ffffffffc0205970:	85a6                	mv	a1,s1
ffffffffc0205972:	854a                	mv	a0,s2
ffffffffc0205974:	e69ff0ef          	jal	ffffffffc02057dc <printnum>
            break;
ffffffffc0205978:	b719                	j	ffffffffc020587e <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
ffffffffc020597a:	000a2503          	lw	a0,0(s4)
ffffffffc020597e:	85a6                	mv	a1,s1
ffffffffc0205980:	0a21                	addi	s4,s4,8
ffffffffc0205982:	9902                	jalr	s2
            break;
ffffffffc0205984:	bded                	j	ffffffffc020587e <vprintfmt+0x34>
    if (lflag >= 2) {
ffffffffc0205986:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc0205988:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
ffffffffc020598c:	00c7c463          	blt	a5,a2,ffffffffc0205994 <vprintfmt+0x14a>
    else if (lflag) {
ffffffffc0205990:	14060963          	beqz	a2,ffffffffc0205ae2 <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
ffffffffc0205994:	000a3603          	ld	a2,0(s4)
ffffffffc0205998:	46a9                	li	a3,10
ffffffffc020599a:	8a3a                	mv	s4,a4
ffffffffc020599c:	b7f9                	j	ffffffffc020596a <vprintfmt+0x120>
            putch('0', putdat);
ffffffffc020599e:	85a6                	mv	a1,s1
ffffffffc02059a0:	03000513          	li	a0,48
ffffffffc02059a4:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc02059a6:	85a6                	mv	a1,s1
ffffffffc02059a8:	07800513          	li	a0,120
ffffffffc02059ac:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02059ae:	000a3603          	ld	a2,0(s4)
            goto number;
ffffffffc02059b2:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02059b4:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc02059b6:	bf55                	j	ffffffffc020596a <vprintfmt+0x120>
            putch(ch, putdat);
ffffffffc02059b8:	85a6                	mv	a1,s1
ffffffffc02059ba:	02500513          	li	a0,37
ffffffffc02059be:	9902                	jalr	s2
            break;
ffffffffc02059c0:	bd7d                	j	ffffffffc020587e <vprintfmt+0x34>
            precision = va_arg(ap, int);
ffffffffc02059c2:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02059c6:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
ffffffffc02059c8:	0a21                	addi	s4,s4,8
            goto process_precision;
ffffffffc02059ca:	bf95                	j	ffffffffc020593e <vprintfmt+0xf4>
    if (lflag >= 2) {
ffffffffc02059cc:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc02059ce:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
ffffffffc02059d2:	00c7c463          	blt	a5,a2,ffffffffc02059da <vprintfmt+0x190>
    else if (lflag) {
ffffffffc02059d6:	10060163          	beqz	a2,ffffffffc0205ad8 <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
ffffffffc02059da:	000a3603          	ld	a2,0(s4)
ffffffffc02059de:	46a1                	li	a3,8
ffffffffc02059e0:	8a3a                	mv	s4,a4
ffffffffc02059e2:	b761                	j	ffffffffc020596a <vprintfmt+0x120>
            if (width < 0)
ffffffffc02059e4:	87ea                	mv	a5,s10
ffffffffc02059e6:	000d5363          	bgez	s10,ffffffffc02059ec <vprintfmt+0x1a2>
ffffffffc02059ea:	4781                	li	a5,0
ffffffffc02059ec:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02059f0:	8462                	mv	s0,s8
            goto reswitch;
ffffffffc02059f2:	bd55                	j	ffffffffc02058a6 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc02059f4:	000a3703          	ld	a4,0(s4)
ffffffffc02059f8:	12070b63          	beqz	a4,ffffffffc0205b2e <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
ffffffffc02059fc:	0da05563          	blez	s10,ffffffffc0205ac6 <vprintfmt+0x27c>
ffffffffc0205a00:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205a04:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
ffffffffc0205a08:	14fd9a63          	bne	s11,a5,ffffffffc0205b5c <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205a0c:	00074783          	lbu	a5,0(a4)
ffffffffc0205a10:	0007851b          	sext.w	a0,a5
ffffffffc0205a14:	c785                	beqz	a5,ffffffffc0205a3c <vprintfmt+0x1f2>
ffffffffc0205a16:	5dfd                	li	s11,-1
ffffffffc0205a18:	000cc563          	bltz	s9,ffffffffc0205a22 <vprintfmt+0x1d8>
ffffffffc0205a1c:	3cfd                	addiw	s9,s9,-1
ffffffffc0205a1e:	01bc8d63          	beq	s9,s11,ffffffffc0205a38 <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205a22:	0c0b9a63          	bnez	s7,ffffffffc0205af6 <vprintfmt+0x2ac>
                    putch(ch, putdat);
ffffffffc0205a26:	85a6                	mv	a1,s1
ffffffffc0205a28:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205a2a:	00044783          	lbu	a5,0(s0)
ffffffffc0205a2e:	0405                	addi	s0,s0,1
ffffffffc0205a30:	3d7d                	addiw	s10,s10,-1
ffffffffc0205a32:	0007851b          	sext.w	a0,a5
ffffffffc0205a36:	f3ed                	bnez	a5,ffffffffc0205a18 <vprintfmt+0x1ce>
            for (; width > 0; width --) {
ffffffffc0205a38:	01a05963          	blez	s10,ffffffffc0205a4a <vprintfmt+0x200>
                putch(' ', putdat);
ffffffffc0205a3c:	85a6                	mv	a1,s1
ffffffffc0205a3e:	02000513          	li	a0,32
            for (; width > 0; width --) {
ffffffffc0205a42:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
ffffffffc0205a44:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0205a46:	fe0d1be3          	bnez	s10,ffffffffc0205a3c <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205a4a:	0a21                	addi	s4,s4,8
ffffffffc0205a4c:	bd0d                	j	ffffffffc020587e <vprintfmt+0x34>
    if (lflag >= 2) {
ffffffffc0205a4e:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc0205a50:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
ffffffffc0205a54:	00c7c363          	blt	a5,a2,ffffffffc0205a5a <vprintfmt+0x210>
    else if (lflag) {
ffffffffc0205a58:	c625                	beqz	a2,ffffffffc0205ac0 <vprintfmt+0x276>
        return va_arg(*ap, long);
ffffffffc0205a5a:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0205a5e:	0a044f63          	bltz	s0,ffffffffc0205b1c <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
ffffffffc0205a62:	8622                	mv	a2,s0
ffffffffc0205a64:	8a5e                	mv	s4,s7
ffffffffc0205a66:	46a9                	li	a3,10
ffffffffc0205a68:	b709                	j	ffffffffc020596a <vprintfmt+0x120>
            if (err < 0) {
ffffffffc0205a6a:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205a6e:	4661                	li	a2,24
            if (err < 0) {
ffffffffc0205a70:	41f7d71b          	sraiw	a4,a5,0x1f
ffffffffc0205a74:	8fb9                	xor	a5,a5,a4
ffffffffc0205a76:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205a7a:	02d64663          	blt	a2,a3,ffffffffc0205aa6 <vprintfmt+0x25c>
ffffffffc0205a7e:	00002797          	auipc	a5,0x2
ffffffffc0205a82:	63278793          	addi	a5,a5,1586 # ffffffffc02080b0 <error_string>
ffffffffc0205a86:	00369713          	slli	a4,a3,0x3
ffffffffc0205a8a:	97ba                	add	a5,a5,a4
ffffffffc0205a8c:	639c                	ld	a5,0(a5)
ffffffffc0205a8e:	cf81                	beqz	a5,ffffffffc0205aa6 <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
ffffffffc0205a90:	86be                	mv	a3,a5
ffffffffc0205a92:	00000617          	auipc	a2,0x0
ffffffffc0205a96:	22e60613          	addi	a2,a2,558 # ffffffffc0205cc0 <etext+0x2a>
ffffffffc0205a9a:	85a6                	mv	a1,s1
ffffffffc0205a9c:	854a                	mv	a0,s2
ffffffffc0205a9e:	0f4000ef          	jal	ffffffffc0205b92 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205aa2:	0a21                	addi	s4,s4,8
ffffffffc0205aa4:	bbe9                	j	ffffffffc020587e <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0205aa6:	00002617          	auipc	a2,0x2
ffffffffc0205aaa:	b6260613          	addi	a2,a2,-1182 # ffffffffc0207608 <etext+0x1972>
ffffffffc0205aae:	85a6                	mv	a1,s1
ffffffffc0205ab0:	854a                	mv	a0,s2
ffffffffc0205ab2:	0e0000ef          	jal	ffffffffc0205b92 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205ab6:	0a21                	addi	s4,s4,8
ffffffffc0205ab8:	b3d9                	j	ffffffffc020587e <vprintfmt+0x34>
            lflag ++;
ffffffffc0205aba:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205abc:	8462                	mv	s0,s8
            goto reswitch;
ffffffffc0205abe:	b3e5                	j	ffffffffc02058a6 <vprintfmt+0x5c>
        return va_arg(*ap, int);
ffffffffc0205ac0:	000a2403          	lw	s0,0(s4)
ffffffffc0205ac4:	bf69                	j	ffffffffc0205a5e <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205ac6:	00074783          	lbu	a5,0(a4)
ffffffffc0205aca:	0007851b          	sext.w	a0,a5
ffffffffc0205ace:	dfb5                	beqz	a5,ffffffffc0205a4a <vprintfmt+0x200>
ffffffffc0205ad0:	00170413          	addi	s0,a4,1
ffffffffc0205ad4:	5dfd                	li	s11,-1
ffffffffc0205ad6:	b789                	j	ffffffffc0205a18 <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
ffffffffc0205ad8:	000a6603          	lwu	a2,0(s4)
ffffffffc0205adc:	46a1                	li	a3,8
ffffffffc0205ade:	8a3a                	mv	s4,a4
ffffffffc0205ae0:	b569                	j	ffffffffc020596a <vprintfmt+0x120>
ffffffffc0205ae2:	000a6603          	lwu	a2,0(s4)
ffffffffc0205ae6:	46a9                	li	a3,10
ffffffffc0205ae8:	8a3a                	mv	s4,a4
ffffffffc0205aea:	b541                	j	ffffffffc020596a <vprintfmt+0x120>
ffffffffc0205aec:	000a6603          	lwu	a2,0(s4)
ffffffffc0205af0:	46c1                	li	a3,16
ffffffffc0205af2:	8a3a                	mv	s4,a4
ffffffffc0205af4:	bd9d                	j	ffffffffc020596a <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205af6:	3781                	addiw	a5,a5,-32
ffffffffc0205af8:	05e00713          	li	a4,94
ffffffffc0205afc:	f2f775e3          	bgeu	a4,a5,ffffffffc0205a26 <vprintfmt+0x1dc>
                    putch('?', putdat);
ffffffffc0205b00:	03f00513          	li	a0,63
ffffffffc0205b04:	85a6                	mv	a1,s1
ffffffffc0205b06:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205b08:	00044783          	lbu	a5,0(s0)
ffffffffc0205b0c:	0405                	addi	s0,s0,1
ffffffffc0205b0e:	3d7d                	addiw	s10,s10,-1
ffffffffc0205b10:	0007851b          	sext.w	a0,a5
ffffffffc0205b14:	d395                	beqz	a5,ffffffffc0205a38 <vprintfmt+0x1ee>
ffffffffc0205b16:	f00cd3e3          	bgez	s9,ffffffffc0205a1c <vprintfmt+0x1d2>
ffffffffc0205b1a:	bff1                	j	ffffffffc0205af6 <vprintfmt+0x2ac>
                putch('-', putdat);
ffffffffc0205b1c:	85a6                	mv	a1,s1
ffffffffc0205b1e:	02d00513          	li	a0,45
ffffffffc0205b22:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc0205b24:	40800633          	neg	a2,s0
ffffffffc0205b28:	8a5e                	mv	s4,s7
ffffffffc0205b2a:	46a9                	li	a3,10
ffffffffc0205b2c:	bd3d                	j	ffffffffc020596a <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
ffffffffc0205b2e:	01a05663          	blez	s10,ffffffffc0205b3a <vprintfmt+0x2f0>
ffffffffc0205b32:	02d00793          	li	a5,45
ffffffffc0205b36:	00fd9b63          	bne	s11,a5,ffffffffc0205b4c <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205b3a:	02800793          	li	a5,40
ffffffffc0205b3e:	853e                	mv	a0,a5
ffffffffc0205b40:	00002417          	auipc	s0,0x2
ffffffffc0205b44:	ac140413          	addi	s0,s0,-1343 # ffffffffc0207601 <etext+0x196b>
ffffffffc0205b48:	5dfd                	li	s11,-1
ffffffffc0205b4a:	b5f9                	j	ffffffffc0205a18 <vprintfmt+0x1ce>
ffffffffc0205b4c:	00002417          	auipc	s0,0x2
ffffffffc0205b50:	ab540413          	addi	s0,s0,-1355 # ffffffffc0207601 <etext+0x196b>
                p = "(null)";
ffffffffc0205b54:	00002717          	auipc	a4,0x2
ffffffffc0205b58:	aac70713          	addi	a4,a4,-1364 # ffffffffc0207600 <etext+0x196a>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205b5c:	853a                	mv	a0,a4
ffffffffc0205b5e:	85e6                	mv	a1,s9
ffffffffc0205b60:	e43a                	sd	a4,8(sp)
ffffffffc0205b62:	06a000ef          	jal	ffffffffc0205bcc <strnlen>
ffffffffc0205b66:	40ad0d3b          	subw	s10,s10,a0
ffffffffc0205b6a:	6722                	ld	a4,8(sp)
ffffffffc0205b6c:	01a05b63          	blez	s10,ffffffffc0205b82 <vprintfmt+0x338>
                    putch(padc, putdat);
ffffffffc0205b70:	2d81                	sext.w	s11,s11
ffffffffc0205b72:	85a6                	mv	a1,s1
ffffffffc0205b74:	856e                	mv	a0,s11
ffffffffc0205b76:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205b78:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
ffffffffc0205b7a:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205b7c:	6722                	ld	a4,8(sp)
ffffffffc0205b7e:	fe0d1ae3          	bnez	s10,ffffffffc0205b72 <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205b82:	00074783          	lbu	a5,0(a4)
ffffffffc0205b86:	0007851b          	sext.w	a0,a5
ffffffffc0205b8a:	ec0780e3          	beqz	a5,ffffffffc0205a4a <vprintfmt+0x200>
ffffffffc0205b8e:	5dfd                	li	s11,-1
ffffffffc0205b90:	b561                	j	ffffffffc0205a18 <vprintfmt+0x1ce>

ffffffffc0205b92 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205b92:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0205b94:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205b98:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205b9a:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205b9c:	ec06                	sd	ra,24(sp)
ffffffffc0205b9e:	f83a                	sd	a4,48(sp)
ffffffffc0205ba0:	fc3e                	sd	a5,56(sp)
ffffffffc0205ba2:	e0c2                	sd	a6,64(sp)
ffffffffc0205ba4:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0205ba6:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205ba8:	ca3ff0ef          	jal	ffffffffc020584a <vprintfmt>
}
ffffffffc0205bac:	60e2                	ld	ra,24(sp)
ffffffffc0205bae:	6161                	addi	sp,sp,80
ffffffffc0205bb0:	8082                	ret

ffffffffc0205bb2 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0205bb2:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0205bb6:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc0205bb8:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0205bba:	cb81                	beqz	a5,ffffffffc0205bca <strlen+0x18>
        cnt ++;
ffffffffc0205bbc:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0205bbe:	00a707b3          	add	a5,a4,a0
ffffffffc0205bc2:	0007c783          	lbu	a5,0(a5)
ffffffffc0205bc6:	fbfd                	bnez	a5,ffffffffc0205bbc <strlen+0xa>
ffffffffc0205bc8:	8082                	ret
    }
    return cnt;
}
ffffffffc0205bca:	8082                	ret

ffffffffc0205bcc <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc0205bcc:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205bce:	e589                	bnez	a1,ffffffffc0205bd8 <strnlen+0xc>
ffffffffc0205bd0:	a811                	j	ffffffffc0205be4 <strnlen+0x18>
        cnt ++;
ffffffffc0205bd2:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205bd4:	00f58863          	beq	a1,a5,ffffffffc0205be4 <strnlen+0x18>
ffffffffc0205bd8:	00f50733          	add	a4,a0,a5
ffffffffc0205bdc:	00074703          	lbu	a4,0(a4)
ffffffffc0205be0:	fb6d                	bnez	a4,ffffffffc0205bd2 <strnlen+0x6>
ffffffffc0205be2:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0205be4:	852e                	mv	a0,a1
ffffffffc0205be6:	8082                	ret

ffffffffc0205be8 <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc0205be8:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc0205bea:	0005c703          	lbu	a4,0(a1)
ffffffffc0205bee:	0585                	addi	a1,a1,1
ffffffffc0205bf0:	0785                	addi	a5,a5,1
ffffffffc0205bf2:	fee78fa3          	sb	a4,-1(a5)
ffffffffc0205bf6:	fb75                	bnez	a4,ffffffffc0205bea <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc0205bf8:	8082                	ret

ffffffffc0205bfa <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205bfa:	00054783          	lbu	a5,0(a0)
ffffffffc0205bfe:	e791                	bnez	a5,ffffffffc0205c0a <strcmp+0x10>
ffffffffc0205c00:	a02d                	j	ffffffffc0205c2a <strcmp+0x30>
ffffffffc0205c02:	00054783          	lbu	a5,0(a0)
ffffffffc0205c06:	cf89                	beqz	a5,ffffffffc0205c20 <strcmp+0x26>
ffffffffc0205c08:	85b6                	mv	a1,a3
ffffffffc0205c0a:	0005c703          	lbu	a4,0(a1)
        s1 ++, s2 ++;
ffffffffc0205c0e:	0505                	addi	a0,a0,1
ffffffffc0205c10:	00158693          	addi	a3,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205c14:	fef707e3          	beq	a4,a5,ffffffffc0205c02 <strcmp+0x8>
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205c18:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc0205c1c:	9d19                	subw	a0,a0,a4
ffffffffc0205c1e:	8082                	ret
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205c20:	0015c703          	lbu	a4,1(a1)
ffffffffc0205c24:	4501                	li	a0,0
}
ffffffffc0205c26:	9d19                	subw	a0,a0,a4
ffffffffc0205c28:	8082                	ret
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205c2a:	0005c703          	lbu	a4,0(a1)
ffffffffc0205c2e:	4501                	li	a0,0
ffffffffc0205c30:	b7f5                	j	ffffffffc0205c1c <strcmp+0x22>

ffffffffc0205c32 <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205c32:	ce01                	beqz	a2,ffffffffc0205c4a <strncmp+0x18>
ffffffffc0205c34:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc0205c38:	167d                	addi	a2,a2,-1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205c3a:	cb91                	beqz	a5,ffffffffc0205c4e <strncmp+0x1c>
ffffffffc0205c3c:	0005c703          	lbu	a4,0(a1)
ffffffffc0205c40:	00f71763          	bne	a4,a5,ffffffffc0205c4e <strncmp+0x1c>
        n --, s1 ++, s2 ++;
ffffffffc0205c44:	0505                	addi	a0,a0,1
ffffffffc0205c46:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205c48:	f675                	bnez	a2,ffffffffc0205c34 <strncmp+0x2>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205c4a:	4501                	li	a0,0
ffffffffc0205c4c:	8082                	ret
ffffffffc0205c4e:	00054503          	lbu	a0,0(a0)
ffffffffc0205c52:	0005c783          	lbu	a5,0(a1)
ffffffffc0205c56:	9d1d                	subw	a0,a0,a5
}
ffffffffc0205c58:	8082                	ret

ffffffffc0205c5a <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc0205c5a:	a021                	j	ffffffffc0205c62 <strchr+0x8>
        if (*s == c) {
ffffffffc0205c5c:	00f58763          	beq	a1,a5,ffffffffc0205c6a <strchr+0x10>
            return (char *)s;
        }
        s ++;
ffffffffc0205c60:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc0205c62:	00054783          	lbu	a5,0(a0)
ffffffffc0205c66:	fbfd                	bnez	a5,ffffffffc0205c5c <strchr+0x2>
    }
    return NULL;
ffffffffc0205c68:	4501                	li	a0,0
}
ffffffffc0205c6a:	8082                	ret

ffffffffc0205c6c <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc0205c6c:	ca01                	beqz	a2,ffffffffc0205c7c <memset+0x10>
ffffffffc0205c6e:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc0205c70:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0205c72:	0785                	addi	a5,a5,1
ffffffffc0205c74:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0205c78:	fef61de3          	bne	a2,a5,ffffffffc0205c72 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0205c7c:	8082                	ret

ffffffffc0205c7e <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc0205c7e:	ca19                	beqz	a2,ffffffffc0205c94 <memcpy+0x16>
ffffffffc0205c80:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc0205c82:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc0205c84:	0005c703          	lbu	a4,0(a1)
ffffffffc0205c88:	0585                	addi	a1,a1,1
ffffffffc0205c8a:	0785                	addi	a5,a5,1
ffffffffc0205c8c:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc0205c90:	feb61ae3          	bne	a2,a1,ffffffffc0205c84 <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc0205c94:	8082                	ret
