
obj/__user_forktree.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	0c2000ef          	jal	8000e2 <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800026:	1141                	addi	sp,sp,-16
  800028:	e022                	sd	s0,0(sp)
  80002a:	e406                	sd	ra,8(sp)
  80002c:	842e                	mv	s0,a1
    sys_putc(c);
  80002e:	092000ef          	jal	8000c0 <sys_putc>
    (*cnt) ++;
  800032:	401c                	lw	a5,0(s0)
}
  800034:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
  800036:	2785                	addiw	a5,a5,1
  800038:	c01c                	sw	a5,0(s0)
}
  80003a:	6402                	ld	s0,0(sp)
  80003c:	0141                	addi	sp,sp,16
  80003e:	8082                	ret

0000000000800040 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  800040:	711d                	addi	sp,sp,-96
    va_list ap;

    va_start(ap, fmt);
  800042:	02810313          	addi	t1,sp,40
cprintf(const char *fmt, ...) {
  800046:	f42e                	sd	a1,40(sp)
  800048:	f832                	sd	a2,48(sp)
  80004a:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  80004c:	862a                	mv	a2,a0
  80004e:	004c                	addi	a1,sp,4
  800050:	00000517          	auipc	a0,0x0
  800054:	fd650513          	addi	a0,a0,-42 # 800026 <cputch>
  800058:	869a                	mv	a3,t1
cprintf(const char *fmt, ...) {
  80005a:	ec06                	sd	ra,24(sp)
  80005c:	e0ba                	sd	a4,64(sp)
  80005e:	e4be                	sd	a5,72(sp)
  800060:	e8c2                	sd	a6,80(sp)
  800062:	ecc6                	sd	a7,88(sp)
    int cnt = 0;
  800064:	c202                	sw	zero,4(sp)
    va_start(ap, fmt);
  800066:	e41a                	sd	t1,8(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800068:	10e000ef          	jal	800176 <vprintfmt>
    int cnt = vcprintf(fmt, ap);
    va_end(ap);

    return cnt;
}
  80006c:	60e2                	ld	ra,24(sp)
  80006e:	4512                	lw	a0,4(sp)
  800070:	6125                	addi	sp,sp,96
  800072:	8082                	ret

0000000000800074 <syscall>:
#include <syscall.h>

#define MAX_ARGS            5

static inline int
syscall(int64_t num, ...) {
  800074:	7175                	addi	sp,sp,-144
    va_list ap;
    va_start(ap, num);
    uint64_t a[MAX_ARGS];
    int i, ret;
    for (i = 0; i < MAX_ARGS; i ++) {
        a[i] = va_arg(ap, uint64_t);
  800076:	08010313          	addi	t1,sp,128
syscall(int64_t num, ...) {
  80007a:	e42a                	sd	a0,8(sp)
  80007c:	ecae                	sd	a1,88(sp)
        a[i] = va_arg(ap, uint64_t);
  80007e:	f42e                	sd	a1,40(sp)
syscall(int64_t num, ...) {
  800080:	f0b2                	sd	a2,96(sp)
        a[i] = va_arg(ap, uint64_t);
  800082:	f832                	sd	a2,48(sp)
syscall(int64_t num, ...) {
  800084:	f4b6                	sd	a3,104(sp)
        a[i] = va_arg(ap, uint64_t);
  800086:	fc36                	sd	a3,56(sp)
syscall(int64_t num, ...) {
  800088:	f8ba                	sd	a4,112(sp)
        a[i] = va_arg(ap, uint64_t);
  80008a:	e0ba                	sd	a4,64(sp)
syscall(int64_t num, ...) {
  80008c:	fcbe                	sd	a5,120(sp)
        a[i] = va_arg(ap, uint64_t);
  80008e:	e4be                	sd	a5,72(sp)
syscall(int64_t num, ...) {
  800090:	e142                	sd	a6,128(sp)
  800092:	e546                	sd	a7,136(sp)
        a[i] = va_arg(ap, uint64_t);
  800094:	f01a                	sd	t1,32(sp)
    }
    va_end(ap);
    asm volatile (
  800096:	4522                	lw	a0,8(sp)
  800098:	55a2                	lw	a1,40(sp)
  80009a:	5642                	lw	a2,48(sp)
  80009c:	56e2                	lw	a3,56(sp)
  80009e:	4706                	lw	a4,64(sp)
  8000a0:	47a6                	lw	a5,72(sp)
  8000a2:	00000073          	ecall
  8000a6:	ce2a                	sw	a0,28(sp)
          "m" (a[3]),
          "m" (a[4])
        : "memory"
      );
    return ret;
}
  8000a8:	4572                	lw	a0,28(sp)
  8000aa:	6149                	addi	sp,sp,144
  8000ac:	8082                	ret

00000000008000ae <sys_exit>:

int
sys_exit(int64_t error_code) {
  8000ae:	85aa                	mv	a1,a0
    return syscall(SYS_exit, error_code);
  8000b0:	4505                	li	a0,1
  8000b2:	b7c9                	j	800074 <syscall>

00000000008000b4 <sys_fork>:
}

int
sys_fork(void) {
    return syscall(SYS_fork);
  8000b4:	4509                	li	a0,2
  8000b6:	bf7d                	j	800074 <syscall>

00000000008000b8 <sys_yield>:
    return syscall(SYS_wait, pid, store);
}

int
sys_yield(void) {
    return syscall(SYS_yield);
  8000b8:	4529                	li	a0,10
  8000ba:	bf6d                	j	800074 <syscall>

00000000008000bc <sys_getpid>:
    return syscall(SYS_kill, pid);
}

int
sys_getpid(void) {
    return syscall(SYS_getpid);
  8000bc:	4549                	li	a0,18
  8000be:	bf5d                	j	800074 <syscall>

00000000008000c0 <sys_putc>:
}

int
sys_putc(int64_t c) {
  8000c0:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  8000c2:	4579                	li	a0,30
  8000c4:	bf45                	j	800074 <syscall>

00000000008000c6 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000c6:	1141                	addi	sp,sp,-16
  8000c8:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000ca:	fe5ff0ef          	jal	8000ae <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000ce:	00000517          	auipc	a0,0x0
  8000d2:	55250513          	addi	a0,a0,1362 # 800620 <main+0x1a>
  8000d6:	f6bff0ef          	jal	800040 <cprintf>
    while (1);
  8000da:	a001                	j	8000da <exit+0x14>

00000000008000dc <fork>:
}

int
fork(void) {
    return sys_fork();
  8000dc:	bfe1                	j	8000b4 <sys_fork>

00000000008000de <yield>:
    return sys_wait(pid, store);
}

void
yield(void) {
    sys_yield();
  8000de:	bfe9                	j	8000b8 <sys_yield>

00000000008000e0 <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000e0:	bff1                	j	8000bc <sys_getpid>

00000000008000e2 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000e2:	1141                	addi	sp,sp,-16
  8000e4:	e406                	sd	ra,8(sp)
    int ret = main();
  8000e6:	520000ef          	jal	800606 <main>
    exit(ret);
  8000ea:	fddff0ef          	jal	8000c6 <exit>

00000000008000ee <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000ee:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000f2:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000f4:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000f8:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000fa:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000fe:	f022                	sd	s0,32(sp)
  800100:	ec26                	sd	s1,24(sp)
  800102:	e84a                	sd	s2,16(sp)
  800104:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800106:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  80010a:	84aa                	mv	s1,a0
  80010c:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  80010e:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800110:	05067063          	bgeu	a2,a6,800150 <printnum+0x62>
  800114:	e44e                	sd	s3,8(sp)
  800116:	89be                	mv	s3,a5
        while (-- width > 0)
  800118:	4785                	li	a5,1
  80011a:	00e7d763          	bge	a5,a4,800128 <printnum+0x3a>
            putch(padc, putdat);
  80011e:	85ca                	mv	a1,s2
  800120:	854e                	mv	a0,s3
        while (-- width > 0)
  800122:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800124:	9482                	jalr	s1
        while (-- width > 0)
  800126:	fc65                	bnez	s0,80011e <printnum+0x30>
  800128:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80012a:	1a02                	slli	s4,s4,0x20
  80012c:	020a5a13          	srli	s4,s4,0x20
  800130:	00000797          	auipc	a5,0x0
  800134:	50878793          	addi	a5,a5,1288 # 800638 <main+0x32>
  800138:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80013a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80013c:	0007c503          	lbu	a0,0(a5)
}
  800140:	70a2                	ld	ra,40(sp)
  800142:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800144:	85ca                	mv	a1,s2
  800146:	87a6                	mv	a5,s1
}
  800148:	6942                	ld	s2,16(sp)
  80014a:	64e2                	ld	s1,24(sp)
  80014c:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80014e:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800150:	03065633          	divu	a2,a2,a6
  800154:	8722                	mv	a4,s0
  800156:	f99ff0ef          	jal	8000ee <printnum>
  80015a:	bfc1                	j	80012a <printnum+0x3c>

000000000080015c <sprintputch>:
 * @ch:         the character will be printed
 * @b:          the buffer to place the character @ch
 * */
static void
sprintputch(int ch, struct sprintbuf *b) {
    b->cnt ++;
  80015c:	499c                	lw	a5,16(a1)
    if (b->buf < b->ebuf) {
  80015e:	6198                	ld	a4,0(a1)
  800160:	6594                	ld	a3,8(a1)
    b->cnt ++;
  800162:	2785                	addiw	a5,a5,1
  800164:	c99c                	sw	a5,16(a1)
    if (b->buf < b->ebuf) {
  800166:	00d77763          	bgeu	a4,a3,800174 <sprintputch+0x18>
        *b->buf ++ = ch;
  80016a:	00170793          	addi	a5,a4,1
  80016e:	e19c                	sd	a5,0(a1)
  800170:	00a70023          	sb	a0,0(a4)
    }
}
  800174:	8082                	ret

0000000000800176 <vprintfmt>:
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800176:	7119                	addi	sp,sp,-128
  800178:	f4a6                	sd	s1,104(sp)
  80017a:	f0ca                	sd	s2,96(sp)
  80017c:	ecce                	sd	s3,88(sp)
  80017e:	e8d2                	sd	s4,80(sp)
  800180:	e4d6                	sd	s5,72(sp)
  800182:	e0da                	sd	s6,64(sp)
  800184:	f862                	sd	s8,48(sp)
  800186:	fc86                	sd	ra,120(sp)
  800188:	f8a2                	sd	s0,112(sp)
  80018a:	fc5e                	sd	s7,56(sp)
  80018c:	f466                	sd	s9,40(sp)
  80018e:	f06a                	sd	s10,32(sp)
  800190:	ec6e                	sd	s11,24(sp)
  800192:	892a                	mv	s2,a0
  800194:	84ae                	mv	s1,a1
  800196:	8c32                	mv	s8,a2
  800198:	8a36                	mv	s4,a3
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80019a:	02500993          	li	s3,37
        switch (ch = *(unsigned char *)fmt ++) {
  80019e:	05500b13          	li	s6,85
  8001a2:	00000a97          	auipc	s5,0x0
  8001a6:	5aea8a93          	addi	s5,s5,1454 # 800750 <main+0x14a>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001aa:	000c4503          	lbu	a0,0(s8)
  8001ae:	001c0413          	addi	s0,s8,1
  8001b2:	01350a63          	beq	a0,s3,8001c6 <vprintfmt+0x50>
            if (ch == '\0') {
  8001b6:	cd0d                	beqz	a0,8001f0 <vprintfmt+0x7a>
            putch(ch, putdat);
  8001b8:	85a6                	mv	a1,s1
  8001ba:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001bc:	00044503          	lbu	a0,0(s0)
  8001c0:	0405                	addi	s0,s0,1
  8001c2:	ff351ae3          	bne	a0,s3,8001b6 <vprintfmt+0x40>
        width = precision = -1;
  8001c6:	5cfd                	li	s9,-1
  8001c8:	8d66                	mv	s10,s9
        char padc = ' ';
  8001ca:	02000d93          	li	s11,32
        lflag = altflag = 0;
  8001ce:	4b81                	li	s7,0
  8001d0:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  8001d2:	00044683          	lbu	a3,0(s0)
  8001d6:	00140c13          	addi	s8,s0,1
  8001da:	fdd6859b          	addiw	a1,a3,-35
  8001de:	0ff5f593          	zext.b	a1,a1
  8001e2:	02bb6663          	bltu	s6,a1,80020e <vprintfmt+0x98>
  8001e6:	058a                	slli	a1,a1,0x2
  8001e8:	95d6                	add	a1,a1,s5
  8001ea:	4198                	lw	a4,0(a1)
  8001ec:	9756                	add	a4,a4,s5
  8001ee:	8702                	jr	a4
}
  8001f0:	70e6                	ld	ra,120(sp)
  8001f2:	7446                	ld	s0,112(sp)
  8001f4:	74a6                	ld	s1,104(sp)
  8001f6:	7906                	ld	s2,96(sp)
  8001f8:	69e6                	ld	s3,88(sp)
  8001fa:	6a46                	ld	s4,80(sp)
  8001fc:	6aa6                	ld	s5,72(sp)
  8001fe:	6b06                	ld	s6,64(sp)
  800200:	7be2                	ld	s7,56(sp)
  800202:	7c42                	ld	s8,48(sp)
  800204:	7ca2                	ld	s9,40(sp)
  800206:	7d02                	ld	s10,32(sp)
  800208:	6de2                	ld	s11,24(sp)
  80020a:	6109                	addi	sp,sp,128
  80020c:	8082                	ret
            putch('%', putdat);
  80020e:	85a6                	mv	a1,s1
  800210:	02500513          	li	a0,37
  800214:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800216:	fff44783          	lbu	a5,-1(s0)
  80021a:	02500713          	li	a4,37
  80021e:	8c22                	mv	s8,s0
  800220:	f8e785e3          	beq	a5,a4,8001aa <vprintfmt+0x34>
  800224:	ffec4783          	lbu	a5,-2(s8)
  800228:	1c7d                	addi	s8,s8,-1
  80022a:	fee79de3          	bne	a5,a4,800224 <vprintfmt+0xae>
  80022e:	bfb5                	j	8001aa <vprintfmt+0x34>
                ch = *fmt;
  800230:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800234:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  800236:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  80023a:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  80023e:	8462                	mv	s0,s8
                ch = *fmt;
  800240:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  800242:	02e56463          	bltu	a0,a4,80026a <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  800246:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  80024a:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  80024e:	0197073b          	addw	a4,a4,s9
  800252:	0017171b          	slliw	a4,a4,0x1
  800256:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  800258:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  80025c:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  80025e:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  800262:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  800266:	feb570e3          	bgeu	a0,a1,800246 <vprintfmt+0xd0>
            if (width < 0)
  80026a:	f60d54e3          	bgez	s10,8001d2 <vprintfmt+0x5c>
                width = precision, precision = -1;
  80026e:	8d66                	mv	s10,s9
  800270:	5cfd                	li	s9,-1
  800272:	b785                	j	8001d2 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  800274:	8db6                	mv	s11,a3
  800276:	8462                	mv	s0,s8
  800278:	bfa9                	j	8001d2 <vprintfmt+0x5c>
  80027a:	8462                	mv	s0,s8
            altflag = 1;
  80027c:	4b85                	li	s7,1
            goto reswitch;
  80027e:	bf91                	j	8001d2 <vprintfmt+0x5c>
    if (lflag >= 2) {
  800280:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800282:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800286:	00c7c463          	blt	a5,a2,80028e <vprintfmt+0x118>
    else if (lflag) {
  80028a:	18060763          	beqz	a2,800418 <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  80028e:	000a3603          	ld	a2,0(s4)
  800292:	46c1                	li	a3,16
  800294:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  800296:	000d879b          	sext.w	a5,s11
  80029a:	876a                	mv	a4,s10
  80029c:	85a6                	mv	a1,s1
  80029e:	854a                	mv	a0,s2
  8002a0:	e4fff0ef          	jal	8000ee <printnum>
            break;
  8002a4:	b719                	j	8001aa <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  8002a6:	000a2503          	lw	a0,0(s4)
  8002aa:	85a6                	mv	a1,s1
  8002ac:	0a21                	addi	s4,s4,8
  8002ae:	9902                	jalr	s2
            break;
  8002b0:	bded                	j	8001aa <vprintfmt+0x34>
    if (lflag >= 2) {
  8002b2:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002b4:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002b8:	00c7c463          	blt	a5,a2,8002c0 <vprintfmt+0x14a>
    else if (lflag) {
  8002bc:	14060963          	beqz	a2,80040e <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  8002c0:	000a3603          	ld	a2,0(s4)
  8002c4:	46a9                	li	a3,10
  8002c6:	8a3a                	mv	s4,a4
  8002c8:	b7f9                	j	800296 <vprintfmt+0x120>
            putch('0', putdat);
  8002ca:	85a6                	mv	a1,s1
  8002cc:	03000513          	li	a0,48
  8002d0:	9902                	jalr	s2
            putch('x', putdat);
  8002d2:	85a6                	mv	a1,s1
  8002d4:	07800513          	li	a0,120
  8002d8:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002da:	000a3603          	ld	a2,0(s4)
            goto number;
  8002de:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002e0:	0a21                	addi	s4,s4,8
            goto number;
  8002e2:	bf55                	j	800296 <vprintfmt+0x120>
            putch(ch, putdat);
  8002e4:	85a6                	mv	a1,s1
  8002e6:	02500513          	li	a0,37
  8002ea:	9902                	jalr	s2
            break;
  8002ec:	bd7d                	j	8001aa <vprintfmt+0x34>
            precision = va_arg(ap, int);
  8002ee:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002f2:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  8002f4:	0a21                	addi	s4,s4,8
            goto process_precision;
  8002f6:	bf95                	j	80026a <vprintfmt+0xf4>
    if (lflag >= 2) {
  8002f8:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002fa:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002fe:	00c7c463          	blt	a5,a2,800306 <vprintfmt+0x190>
    else if (lflag) {
  800302:	10060163          	beqz	a2,800404 <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  800306:	000a3603          	ld	a2,0(s4)
  80030a:	46a1                	li	a3,8
  80030c:	8a3a                	mv	s4,a4
  80030e:	b761                	j	800296 <vprintfmt+0x120>
            if (width < 0)
  800310:	87ea                	mv	a5,s10
  800312:	000d5363          	bgez	s10,800318 <vprintfmt+0x1a2>
  800316:	4781                	li	a5,0
  800318:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  80031c:	8462                	mv	s0,s8
            goto reswitch;
  80031e:	bd55                	j	8001d2 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  800320:	000a3703          	ld	a4,0(s4)
  800324:	12070b63          	beqz	a4,80045a <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  800328:	0da05563          	blez	s10,8003f2 <vprintfmt+0x27c>
  80032c:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800330:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  800334:	14fd9a63          	bne	s11,a5,800488 <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800338:	00074783          	lbu	a5,0(a4)
  80033c:	0007851b          	sext.w	a0,a5
  800340:	c785                	beqz	a5,800368 <vprintfmt+0x1f2>
  800342:	5dfd                	li	s11,-1
  800344:	000cc563          	bltz	s9,80034e <vprintfmt+0x1d8>
  800348:	3cfd                	addiw	s9,s9,-1
  80034a:	01bc8d63          	beq	s9,s11,800364 <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  80034e:	0c0b9a63          	bnez	s7,800422 <vprintfmt+0x2ac>
                    putch(ch, putdat);
  800352:	85a6                	mv	a1,s1
  800354:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800356:	00044783          	lbu	a5,0(s0)
  80035a:	0405                	addi	s0,s0,1
  80035c:	3d7d                	addiw	s10,s10,-1
  80035e:	0007851b          	sext.w	a0,a5
  800362:	f3ed                	bnez	a5,800344 <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  800364:	01a05963          	blez	s10,800376 <vprintfmt+0x200>
                putch(' ', putdat);
  800368:	85a6                	mv	a1,s1
  80036a:	02000513          	li	a0,32
            for (; width > 0; width --) {
  80036e:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  800370:	9902                	jalr	s2
            for (; width > 0; width --) {
  800372:	fe0d1be3          	bnez	s10,800368 <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  800376:	0a21                	addi	s4,s4,8
  800378:	bd0d                	j	8001aa <vprintfmt+0x34>
    if (lflag >= 2) {
  80037a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80037c:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  800380:	00c7c363          	blt	a5,a2,800386 <vprintfmt+0x210>
    else if (lflag) {
  800384:	c625                	beqz	a2,8003ec <vprintfmt+0x276>
        return va_arg(*ap, long);
  800386:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80038a:	0a044f63          	bltz	s0,800448 <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  80038e:	8622                	mv	a2,s0
  800390:	8a5e                	mv	s4,s7
  800392:	46a9                	li	a3,10
  800394:	b709                	j	800296 <vprintfmt+0x120>
            if (err < 0) {
  800396:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80039a:	4661                	li	a2,24
            if (err < 0) {
  80039c:	41f7d71b          	sraiw	a4,a5,0x1f
  8003a0:	8fb9                	xor	a5,a5,a4
  8003a2:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003a6:	02d64663          	blt	a2,a3,8003d2 <vprintfmt+0x25c>
  8003aa:	00000797          	auipc	a5,0x0
  8003ae:	4fe78793          	addi	a5,a5,1278 # 8008a8 <error_string>
  8003b2:	00369713          	slli	a4,a3,0x3
  8003b6:	97ba                	add	a5,a5,a4
  8003b8:	639c                	ld	a5,0(a5)
  8003ba:	cf81                	beqz	a5,8003d2 <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  8003bc:	86be                	mv	a3,a5
  8003be:	00000617          	auipc	a2,0x0
  8003c2:	2aa60613          	addi	a2,a2,682 # 800668 <main+0x62>
  8003c6:	85a6                	mv	a1,s1
  8003c8:	854a                	mv	a0,s2
  8003ca:	0f4000ef          	jal	8004be <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003ce:	0a21                	addi	s4,s4,8
  8003d0:	bbe9                	j	8001aa <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  8003d2:	00000617          	auipc	a2,0x0
  8003d6:	28660613          	addi	a2,a2,646 # 800658 <main+0x52>
  8003da:	85a6                	mv	a1,s1
  8003dc:	854a                	mv	a0,s2
  8003de:	0e0000ef          	jal	8004be <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003e2:	0a21                	addi	s4,s4,8
  8003e4:	b3d9                	j	8001aa <vprintfmt+0x34>
            lflag ++;
  8003e6:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003e8:	8462                	mv	s0,s8
            goto reswitch;
  8003ea:	b3e5                	j	8001d2 <vprintfmt+0x5c>
        return va_arg(*ap, int);
  8003ec:	000a2403          	lw	s0,0(s4)
  8003f0:	bf69                	j	80038a <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003f2:	00074783          	lbu	a5,0(a4)
  8003f6:	0007851b          	sext.w	a0,a5
  8003fa:	dfb5                	beqz	a5,800376 <vprintfmt+0x200>
  8003fc:	00170413          	addi	s0,a4,1
  800400:	5dfd                	li	s11,-1
  800402:	b789                	j	800344 <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  800404:	000a6603          	lwu	a2,0(s4)
  800408:	46a1                	li	a3,8
  80040a:	8a3a                	mv	s4,a4
  80040c:	b569                	j	800296 <vprintfmt+0x120>
  80040e:	000a6603          	lwu	a2,0(s4)
  800412:	46a9                	li	a3,10
  800414:	8a3a                	mv	s4,a4
  800416:	b541                	j	800296 <vprintfmt+0x120>
  800418:	000a6603          	lwu	a2,0(s4)
  80041c:	46c1                	li	a3,16
  80041e:	8a3a                	mv	s4,a4
  800420:	bd9d                	j	800296 <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  800422:	3781                	addiw	a5,a5,-32
  800424:	05e00713          	li	a4,94
  800428:	f2f775e3          	bgeu	a4,a5,800352 <vprintfmt+0x1dc>
                    putch('?', putdat);
  80042c:	03f00513          	li	a0,63
  800430:	85a6                	mv	a1,s1
  800432:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800434:	00044783          	lbu	a5,0(s0)
  800438:	0405                	addi	s0,s0,1
  80043a:	3d7d                	addiw	s10,s10,-1
  80043c:	0007851b          	sext.w	a0,a5
  800440:	d395                	beqz	a5,800364 <vprintfmt+0x1ee>
  800442:	f00cd3e3          	bgez	s9,800348 <vprintfmt+0x1d2>
  800446:	bff1                	j	800422 <vprintfmt+0x2ac>
                putch('-', putdat);
  800448:	85a6                	mv	a1,s1
  80044a:	02d00513          	li	a0,45
  80044e:	9902                	jalr	s2
                num = -(long long)num;
  800450:	40800633          	neg	a2,s0
  800454:	8a5e                	mv	s4,s7
  800456:	46a9                	li	a3,10
  800458:	bd3d                	j	800296 <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  80045a:	01a05663          	blez	s10,800466 <vprintfmt+0x2f0>
  80045e:	02d00793          	li	a5,45
  800462:	00fd9b63          	bne	s11,a5,800478 <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800466:	02800793          	li	a5,40
  80046a:	853e                	mv	a0,a5
  80046c:	00000417          	auipc	s0,0x0
  800470:	1e540413          	addi	s0,s0,485 # 800651 <main+0x4b>
  800474:	5dfd                	li	s11,-1
  800476:	b5f9                	j	800344 <vprintfmt+0x1ce>
  800478:	00000417          	auipc	s0,0x0
  80047c:	1d940413          	addi	s0,s0,473 # 800651 <main+0x4b>
                p = "(null)";
  800480:	00000717          	auipc	a4,0x0
  800484:	1d070713          	addi	a4,a4,464 # 800650 <main+0x4a>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800488:	853a                	mv	a0,a4
  80048a:	85e6                	mv	a1,s9
  80048c:	e43a                	sd	a4,8(sp)
  80048e:	0b0000ef          	jal	80053e <strnlen>
  800492:	40ad0d3b          	subw	s10,s10,a0
  800496:	6722                	ld	a4,8(sp)
  800498:	01a05b63          	blez	s10,8004ae <vprintfmt+0x338>
                    putch(padc, putdat);
  80049c:	2d81                	sext.w	s11,s11
  80049e:	85a6                	mv	a1,s1
  8004a0:	856e                	mv	a0,s11
  8004a2:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004a4:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  8004a6:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004a8:	6722                	ld	a4,8(sp)
  8004aa:	fe0d1ae3          	bnez	s10,80049e <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004ae:	00074783          	lbu	a5,0(a4)
  8004b2:	0007851b          	sext.w	a0,a5
  8004b6:	ec0780e3          	beqz	a5,800376 <vprintfmt+0x200>
  8004ba:	5dfd                	li	s11,-1
  8004bc:	b561                	j	800344 <vprintfmt+0x1ce>

00000000008004be <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004be:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004c0:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004c4:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004c6:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004c8:	ec06                	sd	ra,24(sp)
  8004ca:	f83a                	sd	a4,48(sp)
  8004cc:	fc3e                	sd	a5,56(sp)
  8004ce:	e0c2                	sd	a6,64(sp)
  8004d0:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004d2:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004d4:	ca3ff0ef          	jal	800176 <vprintfmt>
}
  8004d8:	60e2                	ld	ra,24(sp)
  8004da:	6161                	addi	sp,sp,80
  8004dc:	8082                	ret

00000000008004de <snprintf>:
 * @str:        the buffer to place the result into
 * @size:       the size of buffer, including the trailing null space
 * @fmt:        the format string to use
 * */
int
snprintf(char *str, size_t size, const char *fmt, ...) {
  8004de:	711d                	addi	sp,sp,-96
 * Call this function if you are already dealing with a va_list.
 * Or you probably want snprintf() instead.
 * */
int
vsnprintf(char *str, size_t size, const char *fmt, va_list ap) {
    struct sprintbuf b = {str, str + size - 1, 0};
  8004e0:	15fd                	addi	a1,a1,-1
  8004e2:	95aa                	add	a1,a1,a0
    va_start(ap, fmt);
  8004e4:	03810313          	addi	t1,sp,56
snprintf(char *str, size_t size, const char *fmt, ...) {
  8004e8:	f406                	sd	ra,40(sp)
    struct sprintbuf b = {str, str + size - 1, 0};
  8004ea:	e82e                	sd	a1,16(sp)
  8004ec:	e42a                	sd	a0,8(sp)
snprintf(char *str, size_t size, const char *fmt, ...) {
  8004ee:	fc36                	sd	a3,56(sp)
  8004f0:	e0ba                	sd	a4,64(sp)
  8004f2:	e4be                	sd	a5,72(sp)
  8004f4:	e8c2                	sd	a6,80(sp)
  8004f6:	ecc6                	sd	a7,88(sp)
    struct sprintbuf b = {str, str + size - 1, 0};
  8004f8:	cc02                	sw	zero,24(sp)
    va_start(ap, fmt);
  8004fa:	e01a                	sd	t1,0(sp)
    if (str == NULL || b.buf > b.ebuf) {
  8004fc:	c115                	beqz	a0,800520 <snprintf+0x42>
  8004fe:	02a5e163          	bltu	a1,a0,800520 <snprintf+0x42>
        return -E_INVAL;
    }
    // print the string to the buffer
    vprintfmt((void*)sprintputch, &b, fmt, ap);
  800502:	00000517          	auipc	a0,0x0
  800506:	c5a50513          	addi	a0,a0,-934 # 80015c <sprintputch>
  80050a:	869a                	mv	a3,t1
  80050c:	002c                	addi	a1,sp,8
  80050e:	c69ff0ef          	jal	800176 <vprintfmt>
    // null terminate the buffer
    *b.buf = '\0';
  800512:	67a2                	ld	a5,8(sp)
  800514:	00078023          	sb	zero,0(a5)
    return b.cnt;
  800518:	4562                	lw	a0,24(sp)
}
  80051a:	70a2                	ld	ra,40(sp)
  80051c:	6125                	addi	sp,sp,96
  80051e:	8082                	ret
        return -E_INVAL;
  800520:	5575                	li	a0,-3
  800522:	bfe5                	j	80051a <snprintf+0x3c>

0000000000800524 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
  800524:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
  800528:	872a                	mv	a4,a0
    size_t cnt = 0;
  80052a:	4501                	li	a0,0
    while (*s ++ != '\0') {
  80052c:	cb81                	beqz	a5,80053c <strlen+0x18>
        cnt ++;
  80052e:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
  800530:	00a707b3          	add	a5,a4,a0
  800534:	0007c783          	lbu	a5,0(a5)
  800538:	fbfd                	bnez	a5,80052e <strlen+0xa>
  80053a:	8082                	ret
    }
    return cnt;
}
  80053c:	8082                	ret

000000000080053e <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80053e:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800540:	e589                	bnez	a1,80054a <strnlen+0xc>
  800542:	a811                	j	800556 <strnlen+0x18>
        cnt ++;
  800544:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800546:	00f58863          	beq	a1,a5,800556 <strnlen+0x18>
  80054a:	00f50733          	add	a4,a0,a5
  80054e:	00074703          	lbu	a4,0(a4)
  800552:	fb6d                	bnez	a4,800544 <strnlen+0x6>
  800554:	85be                	mv	a1,a5
    }
    return cnt;
}
  800556:	852e                	mv	a0,a1
  800558:	8082                	ret

000000000080055a <forktree>:
        exit(0);
    }
}

void
forktree(const char *cur) {
  80055a:	1101                	addi	sp,sp,-32
  80055c:	ec06                	sd	ra,24(sp)
  80055e:	e822                	sd	s0,16(sp)
  800560:	842a                	mv	s0,a0
    cprintf("%04x: I am '%s'\n", getpid(), cur);
  800562:	b7fff0ef          	jal	8000e0 <getpid>
  800566:	85aa                	mv	a1,a0
  800568:	8622                	mv	a2,s0
  80056a:	00000517          	auipc	a0,0x0
  80056e:	1c650513          	addi	a0,a0,454 # 800730 <main+0x12a>
  800572:	acfff0ef          	jal	800040 <cprintf>
    if (strlen(cur) >= DEPTH)
  800576:	8522                	mv	a0,s0
  800578:	fadff0ef          	jal	800524 <strlen>
  80057c:	478d                	li	a5,3
  80057e:	00a7f963          	bgeu	a5,a0,800590 <forktree+0x36>

    forkchild(cur, '0');
    forkchild(cur, '1');
  800582:	8522                	mv	a0,s0
}
  800584:	6442                	ld	s0,16(sp)
  800586:	60e2                	ld	ra,24(sp)
    forkchild(cur, '1');
  800588:	03100593          	li	a1,49
}
  80058c:	6105                	addi	sp,sp,32
    forkchild(cur, '1');
  80058e:	a03d                	j	8005bc <forkchild>
    snprintf(nxt, DEPTH + 1, "%s%c", cur, branch);
  800590:	03000713          	li	a4,48
  800594:	86a2                	mv	a3,s0
  800596:	00000617          	auipc	a2,0x0
  80059a:	1b260613          	addi	a2,a2,434 # 800748 <main+0x142>
  80059e:	4595                	li	a1,5
  8005a0:	0028                	addi	a0,sp,8
  8005a2:	f3dff0ef          	jal	8004de <snprintf>
    if (fork() == 0) {
  8005a6:	b37ff0ef          	jal	8000dc <fork>
  8005aa:	fd61                	bnez	a0,800582 <forktree+0x28>
        forktree(nxt);
  8005ac:	0028                	addi	a0,sp,8
  8005ae:	fadff0ef          	jal	80055a <forktree>
        yield();
  8005b2:	b2dff0ef          	jal	8000de <yield>
        exit(0);
  8005b6:	4501                	li	a0,0
  8005b8:	b0fff0ef          	jal	8000c6 <exit>

00000000008005bc <forkchild>:
forkchild(const char *cur, char branch) {
  8005bc:	7179                	addi	sp,sp,-48
  8005be:	f022                	sd	s0,32(sp)
  8005c0:	ec26                	sd	s1,24(sp)
  8005c2:	f406                	sd	ra,40(sp)
  8005c4:	84ae                	mv	s1,a1
  8005c6:	842a                	mv	s0,a0
    if (strlen(cur) >= DEPTH)
  8005c8:	f5dff0ef          	jal	800524 <strlen>
  8005cc:	478d                	li	a5,3
  8005ce:	00a7f763          	bgeu	a5,a0,8005dc <forkchild+0x20>
}
  8005d2:	70a2                	ld	ra,40(sp)
  8005d4:	7402                	ld	s0,32(sp)
  8005d6:	64e2                	ld	s1,24(sp)
  8005d8:	6145                	addi	sp,sp,48
  8005da:	8082                	ret
    snprintf(nxt, DEPTH + 1, "%s%c", cur, branch);
  8005dc:	8726                	mv	a4,s1
  8005de:	86a2                	mv	a3,s0
  8005e0:	00000617          	auipc	a2,0x0
  8005e4:	16860613          	addi	a2,a2,360 # 800748 <main+0x142>
  8005e8:	4595                	li	a1,5
  8005ea:	0028                	addi	a0,sp,8
  8005ec:	ef3ff0ef          	jal	8004de <snprintf>
    if (fork() == 0) {
  8005f0:	aedff0ef          	jal	8000dc <fork>
  8005f4:	fd79                	bnez	a0,8005d2 <forkchild+0x16>
        forktree(nxt);
  8005f6:	0028                	addi	a0,sp,8
  8005f8:	f63ff0ef          	jal	80055a <forktree>
        yield();
  8005fc:	ae3ff0ef          	jal	8000de <yield>
        exit(0);
  800600:	4501                	li	a0,0
  800602:	ac5ff0ef          	jal	8000c6 <exit>

0000000000800606 <main>:

int
main(void) {
  800606:	1141                	addi	sp,sp,-16
    forktree("");
  800608:	00000517          	auipc	a0,0x0
  80060c:	13850513          	addi	a0,a0,312 # 800740 <main+0x13a>
main(void) {
  800610:	e406                	sd	ra,8(sp)
    forktree("");
  800612:	f49ff0ef          	jal	80055a <forktree>
    return 0;
}
  800616:	60a2                	ld	ra,8(sp)
  800618:	4501                	li	a0,0
  80061a:	0141                	addi	sp,sp,16
  80061c:	8082                	ret
