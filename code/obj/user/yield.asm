
obj/__user_yield.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	0bc000ef          	jal	8000dc <umain>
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
  80002e:	08e000ef          	jal	8000bc <sys_putc>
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
  800068:	0ee000ef          	jal	800156 <vprintfmt>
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

00000000008000b4 <sys_yield>:
    return syscall(SYS_wait, pid, store);
}

int
sys_yield(void) {
    return syscall(SYS_yield);
  8000b4:	4529                	li	a0,10
  8000b6:	bf7d                	j	800074 <syscall>

00000000008000b8 <sys_getpid>:
    return syscall(SYS_kill, pid);
}

int
sys_getpid(void) {
    return syscall(SYS_getpid);
  8000b8:	4549                	li	a0,18
  8000ba:	bf6d                	j	800074 <syscall>

00000000008000bc <sys_putc>:
}

int
sys_putc(int64_t c) {
  8000bc:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  8000be:	4579                	li	a0,30
  8000c0:	bf55                	j	800074 <syscall>

00000000008000c2 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000c2:	1141                	addi	sp,sp,-16
  8000c4:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000c6:	fe9ff0ef          	jal	8000ae <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000ca:	00000517          	auipc	a0,0x0
  8000ce:	47650513          	addi	a0,a0,1142 # 800540 <main+0x66>
  8000d2:	f6fff0ef          	jal	800040 <cprintf>
    while (1);
  8000d6:	a001                	j	8000d6 <exit+0x14>

00000000008000d8 <yield>:
    return sys_wait(pid, store);
}

void
yield(void) {
    sys_yield();
  8000d8:	bff1                	j	8000b4 <sys_yield>

00000000008000da <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000da:	bff9                	j	8000b8 <sys_getpid>

00000000008000dc <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000dc:	1141                	addi	sp,sp,-16
  8000de:	e406                	sd	ra,8(sp)
    int ret = main();
  8000e0:	3fa000ef          	jal	8004da <main>
    exit(ret);
  8000e4:	fdfff0ef          	jal	8000c2 <exit>

00000000008000e8 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000e8:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000ec:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000ee:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000f2:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000f4:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000f8:	f022                	sd	s0,32(sp)
  8000fa:	ec26                	sd	s1,24(sp)
  8000fc:	e84a                	sd	s2,16(sp)
  8000fe:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800100:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  800104:	84aa                	mv	s1,a0
  800106:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  800108:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80010a:	05067063          	bgeu	a2,a6,80014a <printnum+0x62>
  80010e:	e44e                	sd	s3,8(sp)
  800110:	89be                	mv	s3,a5
        while (-- width > 0)
  800112:	4785                	li	a5,1
  800114:	00e7d763          	bge	a5,a4,800122 <printnum+0x3a>
            putch(padc, putdat);
  800118:	85ca                	mv	a1,s2
  80011a:	854e                	mv	a0,s3
        while (-- width > 0)
  80011c:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80011e:	9482                	jalr	s1
        while (-- width > 0)
  800120:	fc65                	bnez	s0,800118 <printnum+0x30>
  800122:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800124:	1a02                	slli	s4,s4,0x20
  800126:	020a5a13          	srli	s4,s4,0x20
  80012a:	00000797          	auipc	a5,0x0
  80012e:	42e78793          	addi	a5,a5,1070 # 800558 <main+0x7e>
  800132:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800134:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800136:	0007c503          	lbu	a0,0(a5)
}
  80013a:	70a2                	ld	ra,40(sp)
  80013c:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  80013e:	85ca                	mv	a1,s2
  800140:	87a6                	mv	a5,s1
}
  800142:	6942                	ld	s2,16(sp)
  800144:	64e2                	ld	s1,24(sp)
  800146:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800148:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  80014a:	03065633          	divu	a2,a2,a6
  80014e:	8722                	mv	a4,s0
  800150:	f99ff0ef          	jal	8000e8 <printnum>
  800154:	bfc1                	j	800124 <printnum+0x3c>

0000000000800156 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800156:	7119                	addi	sp,sp,-128
  800158:	f4a6                	sd	s1,104(sp)
  80015a:	f0ca                	sd	s2,96(sp)
  80015c:	ecce                	sd	s3,88(sp)
  80015e:	e8d2                	sd	s4,80(sp)
  800160:	e4d6                	sd	s5,72(sp)
  800162:	e0da                	sd	s6,64(sp)
  800164:	f862                	sd	s8,48(sp)
  800166:	fc86                	sd	ra,120(sp)
  800168:	f8a2                	sd	s0,112(sp)
  80016a:	fc5e                	sd	s7,56(sp)
  80016c:	f466                	sd	s9,40(sp)
  80016e:	f06a                	sd	s10,32(sp)
  800170:	ec6e                	sd	s11,24(sp)
  800172:	892a                	mv	s2,a0
  800174:	84ae                	mv	s1,a1
  800176:	8c32                	mv	s8,a2
  800178:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80017a:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  80017e:	05500b13          	li	s6,85
  800182:	00000a97          	auipc	s5,0x0
  800186:	54ea8a93          	addi	s5,s5,1358 # 8006d0 <main+0x1f6>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80018a:	000c4503          	lbu	a0,0(s8)
  80018e:	001c0413          	addi	s0,s8,1
  800192:	01350a63          	beq	a0,s3,8001a6 <vprintfmt+0x50>
            if (ch == '\0') {
  800196:	cd0d                	beqz	a0,8001d0 <vprintfmt+0x7a>
            putch(ch, putdat);
  800198:	85a6                	mv	a1,s1
  80019a:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80019c:	00044503          	lbu	a0,0(s0)
  8001a0:	0405                	addi	s0,s0,1
  8001a2:	ff351ae3          	bne	a0,s3,800196 <vprintfmt+0x40>
        width = precision = -1;
  8001a6:	5cfd                	li	s9,-1
  8001a8:	8d66                	mv	s10,s9
        char padc = ' ';
  8001aa:	02000d93          	li	s11,32
        lflag = altflag = 0;
  8001ae:	4b81                	li	s7,0
  8001b0:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  8001b2:	00044683          	lbu	a3,0(s0)
  8001b6:	00140c13          	addi	s8,s0,1
  8001ba:	fdd6859b          	addiw	a1,a3,-35
  8001be:	0ff5f593          	zext.b	a1,a1
  8001c2:	02bb6663          	bltu	s6,a1,8001ee <vprintfmt+0x98>
  8001c6:	058a                	slli	a1,a1,0x2
  8001c8:	95d6                	add	a1,a1,s5
  8001ca:	4198                	lw	a4,0(a1)
  8001cc:	9756                	add	a4,a4,s5
  8001ce:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001d0:	70e6                	ld	ra,120(sp)
  8001d2:	7446                	ld	s0,112(sp)
  8001d4:	74a6                	ld	s1,104(sp)
  8001d6:	7906                	ld	s2,96(sp)
  8001d8:	69e6                	ld	s3,88(sp)
  8001da:	6a46                	ld	s4,80(sp)
  8001dc:	6aa6                	ld	s5,72(sp)
  8001de:	6b06                	ld	s6,64(sp)
  8001e0:	7be2                	ld	s7,56(sp)
  8001e2:	7c42                	ld	s8,48(sp)
  8001e4:	7ca2                	ld	s9,40(sp)
  8001e6:	7d02                	ld	s10,32(sp)
  8001e8:	6de2                	ld	s11,24(sp)
  8001ea:	6109                	addi	sp,sp,128
  8001ec:	8082                	ret
            putch('%', putdat);
  8001ee:	85a6                	mv	a1,s1
  8001f0:	02500513          	li	a0,37
  8001f4:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8001f6:	fff44783          	lbu	a5,-1(s0)
  8001fa:	02500713          	li	a4,37
  8001fe:	8c22                	mv	s8,s0
  800200:	f8e785e3          	beq	a5,a4,80018a <vprintfmt+0x34>
  800204:	ffec4783          	lbu	a5,-2(s8)
  800208:	1c7d                	addi	s8,s8,-1
  80020a:	fee79de3          	bne	a5,a4,800204 <vprintfmt+0xae>
  80020e:	bfb5                	j	80018a <vprintfmt+0x34>
                ch = *fmt;
  800210:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800214:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  800216:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  80021a:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  80021e:	8462                	mv	s0,s8
                ch = *fmt;
  800220:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  800222:	02e56463          	bltu	a0,a4,80024a <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  800226:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  80022a:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  80022e:	0197073b          	addw	a4,a4,s9
  800232:	0017171b          	slliw	a4,a4,0x1
  800236:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  800238:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  80023c:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  80023e:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  800242:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  800246:	feb570e3          	bgeu	a0,a1,800226 <vprintfmt+0xd0>
            if (width < 0)
  80024a:	f60d54e3          	bgez	s10,8001b2 <vprintfmt+0x5c>
                width = precision, precision = -1;
  80024e:	8d66                	mv	s10,s9
  800250:	5cfd                	li	s9,-1
  800252:	b785                	j	8001b2 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  800254:	8db6                	mv	s11,a3
  800256:	8462                	mv	s0,s8
  800258:	bfa9                	j	8001b2 <vprintfmt+0x5c>
  80025a:	8462                	mv	s0,s8
            altflag = 1;
  80025c:	4b85                	li	s7,1
            goto reswitch;
  80025e:	bf91                	j	8001b2 <vprintfmt+0x5c>
    if (lflag >= 2) {
  800260:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800262:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800266:	00c7c463          	blt	a5,a2,80026e <vprintfmt+0x118>
    else if (lflag) {
  80026a:	18060763          	beqz	a2,8003f8 <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  80026e:	000a3603          	ld	a2,0(s4)
  800272:	46c1                	li	a3,16
  800274:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  800276:	000d879b          	sext.w	a5,s11
  80027a:	876a                	mv	a4,s10
  80027c:	85a6                	mv	a1,s1
  80027e:	854a                	mv	a0,s2
  800280:	e69ff0ef          	jal	8000e8 <printnum>
            break;
  800284:	b719                	j	80018a <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800286:	000a2503          	lw	a0,0(s4)
  80028a:	85a6                	mv	a1,s1
  80028c:	0a21                	addi	s4,s4,8
  80028e:	9902                	jalr	s2
            break;
  800290:	bded                	j	80018a <vprintfmt+0x34>
    if (lflag >= 2) {
  800292:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800294:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800298:	00c7c463          	blt	a5,a2,8002a0 <vprintfmt+0x14a>
    else if (lflag) {
  80029c:	14060963          	beqz	a2,8003ee <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  8002a0:	000a3603          	ld	a2,0(s4)
  8002a4:	46a9                	li	a3,10
  8002a6:	8a3a                	mv	s4,a4
  8002a8:	b7f9                	j	800276 <vprintfmt+0x120>
            putch('0', putdat);
  8002aa:	85a6                	mv	a1,s1
  8002ac:	03000513          	li	a0,48
  8002b0:	9902                	jalr	s2
            putch('x', putdat);
  8002b2:	85a6                	mv	a1,s1
  8002b4:	07800513          	li	a0,120
  8002b8:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002ba:	000a3603          	ld	a2,0(s4)
            goto number;
  8002be:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002c0:	0a21                	addi	s4,s4,8
            goto number;
  8002c2:	bf55                	j	800276 <vprintfmt+0x120>
            putch(ch, putdat);
  8002c4:	85a6                	mv	a1,s1
  8002c6:	02500513          	li	a0,37
  8002ca:	9902                	jalr	s2
            break;
  8002cc:	bd7d                	j	80018a <vprintfmt+0x34>
            precision = va_arg(ap, int);
  8002ce:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002d2:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  8002d4:	0a21                	addi	s4,s4,8
            goto process_precision;
  8002d6:	bf95                	j	80024a <vprintfmt+0xf4>
    if (lflag >= 2) {
  8002d8:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002da:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002de:	00c7c463          	blt	a5,a2,8002e6 <vprintfmt+0x190>
    else if (lflag) {
  8002e2:	10060163          	beqz	a2,8003e4 <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  8002e6:	000a3603          	ld	a2,0(s4)
  8002ea:	46a1                	li	a3,8
  8002ec:	8a3a                	mv	s4,a4
  8002ee:	b761                	j	800276 <vprintfmt+0x120>
            if (width < 0)
  8002f0:	87ea                	mv	a5,s10
  8002f2:	000d5363          	bgez	s10,8002f8 <vprintfmt+0x1a2>
  8002f6:	4781                	li	a5,0
  8002f8:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002fc:	8462                	mv	s0,s8
            goto reswitch;
  8002fe:	bd55                	j	8001b2 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  800300:	000a3703          	ld	a4,0(s4)
  800304:	12070b63          	beqz	a4,80043a <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  800308:	0da05563          	blez	s10,8003d2 <vprintfmt+0x27c>
  80030c:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800310:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  800314:	14fd9a63          	bne	s11,a5,800468 <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800318:	00074783          	lbu	a5,0(a4)
  80031c:	0007851b          	sext.w	a0,a5
  800320:	c785                	beqz	a5,800348 <vprintfmt+0x1f2>
  800322:	5dfd                	li	s11,-1
  800324:	000cc563          	bltz	s9,80032e <vprintfmt+0x1d8>
  800328:	3cfd                	addiw	s9,s9,-1
  80032a:	01bc8d63          	beq	s9,s11,800344 <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  80032e:	0c0b9a63          	bnez	s7,800402 <vprintfmt+0x2ac>
                    putch(ch, putdat);
  800332:	85a6                	mv	a1,s1
  800334:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800336:	00044783          	lbu	a5,0(s0)
  80033a:	0405                	addi	s0,s0,1
  80033c:	3d7d                	addiw	s10,s10,-1
  80033e:	0007851b          	sext.w	a0,a5
  800342:	f3ed                	bnez	a5,800324 <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  800344:	01a05963          	blez	s10,800356 <vprintfmt+0x200>
                putch(' ', putdat);
  800348:	85a6                	mv	a1,s1
  80034a:	02000513          	li	a0,32
            for (; width > 0; width --) {
  80034e:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  800350:	9902                	jalr	s2
            for (; width > 0; width --) {
  800352:	fe0d1be3          	bnez	s10,800348 <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  800356:	0a21                	addi	s4,s4,8
  800358:	bd0d                	j	80018a <vprintfmt+0x34>
    if (lflag >= 2) {
  80035a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80035c:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  800360:	00c7c363          	blt	a5,a2,800366 <vprintfmt+0x210>
    else if (lflag) {
  800364:	c625                	beqz	a2,8003cc <vprintfmt+0x276>
        return va_arg(*ap, long);
  800366:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80036a:	0a044f63          	bltz	s0,800428 <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  80036e:	8622                	mv	a2,s0
  800370:	8a5e                	mv	s4,s7
  800372:	46a9                	li	a3,10
  800374:	b709                	j	800276 <vprintfmt+0x120>
            if (err < 0) {
  800376:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80037a:	4661                	li	a2,24
            if (err < 0) {
  80037c:	41f7d71b          	sraiw	a4,a5,0x1f
  800380:	8fb9                	xor	a5,a5,a4
  800382:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800386:	02d64663          	blt	a2,a3,8003b2 <vprintfmt+0x25c>
  80038a:	00000797          	auipc	a5,0x0
  80038e:	49e78793          	addi	a5,a5,1182 # 800828 <error_string>
  800392:	00369713          	slli	a4,a3,0x3
  800396:	97ba                	add	a5,a5,a4
  800398:	639c                	ld	a5,0(a5)
  80039a:	cf81                	beqz	a5,8003b2 <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  80039c:	86be                	mv	a3,a5
  80039e:	00000617          	auipc	a2,0x0
  8003a2:	1f260613          	addi	a2,a2,498 # 800590 <main+0xb6>
  8003a6:	85a6                	mv	a1,s1
  8003a8:	854a                	mv	a0,s2
  8003aa:	0f4000ef          	jal	80049e <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003ae:	0a21                	addi	s4,s4,8
  8003b0:	bbe9                	j	80018a <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  8003b2:	00000617          	auipc	a2,0x0
  8003b6:	1ce60613          	addi	a2,a2,462 # 800580 <main+0xa6>
  8003ba:	85a6                	mv	a1,s1
  8003bc:	854a                	mv	a0,s2
  8003be:	0e0000ef          	jal	80049e <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003c2:	0a21                	addi	s4,s4,8
  8003c4:	b3d9                	j	80018a <vprintfmt+0x34>
            lflag ++;
  8003c6:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003c8:	8462                	mv	s0,s8
            goto reswitch;
  8003ca:	b3e5                	j	8001b2 <vprintfmt+0x5c>
        return va_arg(*ap, int);
  8003cc:	000a2403          	lw	s0,0(s4)
  8003d0:	bf69                	j	80036a <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003d2:	00074783          	lbu	a5,0(a4)
  8003d6:	0007851b          	sext.w	a0,a5
  8003da:	dfb5                	beqz	a5,800356 <vprintfmt+0x200>
  8003dc:	00170413          	addi	s0,a4,1
  8003e0:	5dfd                	li	s11,-1
  8003e2:	b789                	j	800324 <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  8003e4:	000a6603          	lwu	a2,0(s4)
  8003e8:	46a1                	li	a3,8
  8003ea:	8a3a                	mv	s4,a4
  8003ec:	b569                	j	800276 <vprintfmt+0x120>
  8003ee:	000a6603          	lwu	a2,0(s4)
  8003f2:	46a9                	li	a3,10
  8003f4:	8a3a                	mv	s4,a4
  8003f6:	b541                	j	800276 <vprintfmt+0x120>
  8003f8:	000a6603          	lwu	a2,0(s4)
  8003fc:	46c1                	li	a3,16
  8003fe:	8a3a                	mv	s4,a4
  800400:	bd9d                	j	800276 <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  800402:	3781                	addiw	a5,a5,-32
  800404:	05e00713          	li	a4,94
  800408:	f2f775e3          	bgeu	a4,a5,800332 <vprintfmt+0x1dc>
                    putch('?', putdat);
  80040c:	03f00513          	li	a0,63
  800410:	85a6                	mv	a1,s1
  800412:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800414:	00044783          	lbu	a5,0(s0)
  800418:	0405                	addi	s0,s0,1
  80041a:	3d7d                	addiw	s10,s10,-1
  80041c:	0007851b          	sext.w	a0,a5
  800420:	d395                	beqz	a5,800344 <vprintfmt+0x1ee>
  800422:	f00cd3e3          	bgez	s9,800328 <vprintfmt+0x1d2>
  800426:	bff1                	j	800402 <vprintfmt+0x2ac>
                putch('-', putdat);
  800428:	85a6                	mv	a1,s1
  80042a:	02d00513          	li	a0,45
  80042e:	9902                	jalr	s2
                num = -(long long)num;
  800430:	40800633          	neg	a2,s0
  800434:	8a5e                	mv	s4,s7
  800436:	46a9                	li	a3,10
  800438:	bd3d                	j	800276 <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  80043a:	01a05663          	blez	s10,800446 <vprintfmt+0x2f0>
  80043e:	02d00793          	li	a5,45
  800442:	00fd9b63          	bne	s11,a5,800458 <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800446:	02800793          	li	a5,40
  80044a:	853e                	mv	a0,a5
  80044c:	00000417          	auipc	s0,0x0
  800450:	12540413          	addi	s0,s0,293 # 800571 <main+0x97>
  800454:	5dfd                	li	s11,-1
  800456:	b5f9                	j	800324 <vprintfmt+0x1ce>
  800458:	00000417          	auipc	s0,0x0
  80045c:	11940413          	addi	s0,s0,281 # 800571 <main+0x97>
                p = "(null)";
  800460:	00000717          	auipc	a4,0x0
  800464:	11070713          	addi	a4,a4,272 # 800570 <main+0x96>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800468:	853a                	mv	a0,a4
  80046a:	85e6                	mv	a1,s9
  80046c:	e43a                	sd	a4,8(sp)
  80046e:	050000ef          	jal	8004be <strnlen>
  800472:	40ad0d3b          	subw	s10,s10,a0
  800476:	6722                	ld	a4,8(sp)
  800478:	01a05b63          	blez	s10,80048e <vprintfmt+0x338>
                    putch(padc, putdat);
  80047c:	2d81                	sext.w	s11,s11
  80047e:	85a6                	mv	a1,s1
  800480:	856e                	mv	a0,s11
  800482:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  800484:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  800486:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800488:	6722                	ld	a4,8(sp)
  80048a:	fe0d1ae3          	bnez	s10,80047e <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80048e:	00074783          	lbu	a5,0(a4)
  800492:	0007851b          	sext.w	a0,a5
  800496:	ec0780e3          	beqz	a5,800356 <vprintfmt+0x200>
  80049a:	5dfd                	li	s11,-1
  80049c:	b561                	j	800324 <vprintfmt+0x1ce>

000000000080049e <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80049e:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004a0:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004a4:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004a6:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004a8:	ec06                	sd	ra,24(sp)
  8004aa:	f83a                	sd	a4,48(sp)
  8004ac:	fc3e                	sd	a5,56(sp)
  8004ae:	e0c2                	sd	a6,64(sp)
  8004b0:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004b2:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004b4:	ca3ff0ef          	jal	800156 <vprintfmt>
}
  8004b8:	60e2                	ld	ra,24(sp)
  8004ba:	6161                	addi	sp,sp,80
  8004bc:	8082                	ret

00000000008004be <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004be:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004c0:	e589                	bnez	a1,8004ca <strnlen+0xc>
  8004c2:	a811                	j	8004d6 <strnlen+0x18>
        cnt ++;
  8004c4:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004c6:	00f58863          	beq	a1,a5,8004d6 <strnlen+0x18>
  8004ca:	00f50733          	add	a4,a0,a5
  8004ce:	00074703          	lbu	a4,0(a4)
  8004d2:	fb6d                	bnez	a4,8004c4 <strnlen+0x6>
  8004d4:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004d6:	852e                	mv	a0,a1
  8004d8:	8082                	ret

00000000008004da <main>:
#include <ulib.h>
#include <stdio.h>

int
main(void) {
  8004da:	1101                	addi	sp,sp,-32
  8004dc:	ec06                	sd	ra,24(sp)
  8004de:	e822                	sd	s0,16(sp)
  8004e0:	e426                	sd	s1,8(sp)
    int i;
    cprintf("Hello, I am process %d.\n", getpid());
  8004e2:	bf9ff0ef          	jal	8000da <getpid>
  8004e6:	85aa                	mv	a1,a0
  8004e8:	00000517          	auipc	a0,0x0
  8004ec:	17050513          	addi	a0,a0,368 # 800658 <main+0x17e>
  8004f0:	b51ff0ef          	jal	800040 <cprintf>
    for (i = 0; i < 5; i ++) {
  8004f4:	4401                	li	s0,0
  8004f6:	4495                	li	s1,5
        yield();
  8004f8:	be1ff0ef          	jal	8000d8 <yield>
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  8004fc:	bdfff0ef          	jal	8000da <getpid>
  800500:	85aa                	mv	a1,a0
  800502:	8622                	mv	a2,s0
  800504:	00000517          	auipc	a0,0x0
  800508:	17450513          	addi	a0,a0,372 # 800678 <main+0x19e>
    for (i = 0; i < 5; i ++) {
  80050c:	2405                	addiw	s0,s0,1
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  80050e:	b33ff0ef          	jal	800040 <cprintf>
    for (i = 0; i < 5; i ++) {
  800512:	fe9413e3          	bne	s0,s1,8004f8 <main+0x1e>
    }
    cprintf("All done in process %d.\n", getpid());
  800516:	bc5ff0ef          	jal	8000da <getpid>
  80051a:	85aa                	mv	a1,a0
  80051c:	00000517          	auipc	a0,0x0
  800520:	18450513          	addi	a0,a0,388 # 8006a0 <main+0x1c6>
  800524:	b1dff0ef          	jal	800040 <cprintf>
    cprintf("yield pass.\n");
  800528:	00000517          	auipc	a0,0x0
  80052c:	19850513          	addi	a0,a0,408 # 8006c0 <main+0x1e6>
  800530:	b11ff0ef          	jal	800040 <cprintf>
    return 0;
}
  800534:	60e2                	ld	ra,24(sp)
  800536:	6442                	ld	s0,16(sp)
  800538:	64a2                	ld	s1,8(sp)
  80053a:	4501                	li	a0,0
  80053c:	6105                	addi	sp,sp,32
  80053e:	8082                	ret
