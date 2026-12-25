
obj/__user_hello.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	0b6000ef          	jal	8000d6 <umain>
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
  80002e:	08a000ef          	jal	8000b8 <sys_putc>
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
  800068:	0e8000ef          	jal	800150 <vprintfmt>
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

00000000008000b4 <sys_getpid>:
    return syscall(SYS_kill, pid);
}

int
sys_getpid(void) {
    return syscall(SYS_getpid);
  8000b4:	4549                	li	a0,18
  8000b6:	bf7d                	j	800074 <syscall>

00000000008000b8 <sys_putc>:
}

int
sys_putc(int64_t c) {
  8000b8:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  8000ba:	4579                	li	a0,30
  8000bc:	bf65                	j	800074 <syscall>

00000000008000be <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000be:	1141                	addi	sp,sp,-16
  8000c0:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000c2:	fedff0ef          	jal	8000ae <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000c6:	00000517          	auipc	a0,0x0
  8000ca:	44a50513          	addi	a0,a0,1098 # 800510 <main+0x3c>
  8000ce:	f73ff0ef          	jal	800040 <cprintf>
    while (1);
  8000d2:	a001                	j	8000d2 <exit+0x14>

00000000008000d4 <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000d4:	b7c5                	j	8000b4 <sys_getpid>

00000000008000d6 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000d6:	1141                	addi	sp,sp,-16
  8000d8:	e406                	sd	ra,8(sp)
    int ret = main();
  8000da:	3fa000ef          	jal	8004d4 <main>
    exit(ret);
  8000de:	fe1ff0ef          	jal	8000be <exit>

00000000008000e2 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000e2:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000e6:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000e8:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000ec:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000ee:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000f2:	f022                	sd	s0,32(sp)
  8000f4:	ec26                	sd	s1,24(sp)
  8000f6:	e84a                	sd	s2,16(sp)
  8000f8:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8000fa:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  8000fe:	84aa                	mv	s1,a0
  800100:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  800102:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800104:	05067063          	bgeu	a2,a6,800144 <printnum+0x62>
  800108:	e44e                	sd	s3,8(sp)
  80010a:	89be                	mv	s3,a5
        while (-- width > 0)
  80010c:	4785                	li	a5,1
  80010e:	00e7d763          	bge	a5,a4,80011c <printnum+0x3a>
            putch(padc, putdat);
  800112:	85ca                	mv	a1,s2
  800114:	854e                	mv	a0,s3
        while (-- width > 0)
  800116:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800118:	9482                	jalr	s1
        while (-- width > 0)
  80011a:	fc65                	bnez	s0,800112 <printnum+0x30>
  80011c:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80011e:	1a02                	slli	s4,s4,0x20
  800120:	020a5a13          	srli	s4,s4,0x20
  800124:	00000797          	auipc	a5,0x0
  800128:	40478793          	addi	a5,a5,1028 # 800528 <main+0x54>
  80012c:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80012e:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800130:	0007c503          	lbu	a0,0(a5)
}
  800134:	70a2                	ld	ra,40(sp)
  800136:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800138:	85ca                	mv	a1,s2
  80013a:	87a6                	mv	a5,s1
}
  80013c:	6942                	ld	s2,16(sp)
  80013e:	64e2                	ld	s1,24(sp)
  800140:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800142:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800144:	03065633          	divu	a2,a2,a6
  800148:	8722                	mv	a4,s0
  80014a:	f99ff0ef          	jal	8000e2 <printnum>
  80014e:	bfc1                	j	80011e <printnum+0x3c>

0000000000800150 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800150:	7119                	addi	sp,sp,-128
  800152:	f4a6                	sd	s1,104(sp)
  800154:	f0ca                	sd	s2,96(sp)
  800156:	ecce                	sd	s3,88(sp)
  800158:	e8d2                	sd	s4,80(sp)
  80015a:	e4d6                	sd	s5,72(sp)
  80015c:	e0da                	sd	s6,64(sp)
  80015e:	f862                	sd	s8,48(sp)
  800160:	fc86                	sd	ra,120(sp)
  800162:	f8a2                	sd	s0,112(sp)
  800164:	fc5e                	sd	s7,56(sp)
  800166:	f466                	sd	s9,40(sp)
  800168:	f06a                	sd	s10,32(sp)
  80016a:	ec6e                	sd	s11,24(sp)
  80016c:	892a                	mv	s2,a0
  80016e:	84ae                	mv	s1,a1
  800170:	8c32                	mv	s8,a2
  800172:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800174:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  800178:	05500b13          	li	s6,85
  80017c:	00000a97          	auipc	s5,0x0
  800180:	4e4a8a93          	addi	s5,s5,1252 # 800660 <main+0x18c>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800184:	000c4503          	lbu	a0,0(s8)
  800188:	001c0413          	addi	s0,s8,1
  80018c:	01350a63          	beq	a0,s3,8001a0 <vprintfmt+0x50>
            if (ch == '\0') {
  800190:	cd0d                	beqz	a0,8001ca <vprintfmt+0x7a>
            putch(ch, putdat);
  800192:	85a6                	mv	a1,s1
  800194:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800196:	00044503          	lbu	a0,0(s0)
  80019a:	0405                	addi	s0,s0,1
  80019c:	ff351ae3          	bne	a0,s3,800190 <vprintfmt+0x40>
        width = precision = -1;
  8001a0:	5cfd                	li	s9,-1
  8001a2:	8d66                	mv	s10,s9
        char padc = ' ';
  8001a4:	02000d93          	li	s11,32
        lflag = altflag = 0;
  8001a8:	4b81                	li	s7,0
  8001aa:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  8001ac:	00044683          	lbu	a3,0(s0)
  8001b0:	00140c13          	addi	s8,s0,1
  8001b4:	fdd6859b          	addiw	a1,a3,-35
  8001b8:	0ff5f593          	zext.b	a1,a1
  8001bc:	02bb6663          	bltu	s6,a1,8001e8 <vprintfmt+0x98>
  8001c0:	058a                	slli	a1,a1,0x2
  8001c2:	95d6                	add	a1,a1,s5
  8001c4:	4198                	lw	a4,0(a1)
  8001c6:	9756                	add	a4,a4,s5
  8001c8:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001ca:	70e6                	ld	ra,120(sp)
  8001cc:	7446                	ld	s0,112(sp)
  8001ce:	74a6                	ld	s1,104(sp)
  8001d0:	7906                	ld	s2,96(sp)
  8001d2:	69e6                	ld	s3,88(sp)
  8001d4:	6a46                	ld	s4,80(sp)
  8001d6:	6aa6                	ld	s5,72(sp)
  8001d8:	6b06                	ld	s6,64(sp)
  8001da:	7be2                	ld	s7,56(sp)
  8001dc:	7c42                	ld	s8,48(sp)
  8001de:	7ca2                	ld	s9,40(sp)
  8001e0:	7d02                	ld	s10,32(sp)
  8001e2:	6de2                	ld	s11,24(sp)
  8001e4:	6109                	addi	sp,sp,128
  8001e6:	8082                	ret
            putch('%', putdat);
  8001e8:	85a6                	mv	a1,s1
  8001ea:	02500513          	li	a0,37
  8001ee:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8001f0:	fff44783          	lbu	a5,-1(s0)
  8001f4:	02500713          	li	a4,37
  8001f8:	8c22                	mv	s8,s0
  8001fa:	f8e785e3          	beq	a5,a4,800184 <vprintfmt+0x34>
  8001fe:	ffec4783          	lbu	a5,-2(s8)
  800202:	1c7d                	addi	s8,s8,-1
  800204:	fee79de3          	bne	a5,a4,8001fe <vprintfmt+0xae>
  800208:	bfb5                	j	800184 <vprintfmt+0x34>
                ch = *fmt;
  80020a:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  80020e:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  800210:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  800214:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  800218:	8462                	mv	s0,s8
                ch = *fmt;
  80021a:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  80021c:	02e56463          	bltu	a0,a4,800244 <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  800220:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  800224:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  800228:	0197073b          	addw	a4,a4,s9
  80022c:	0017171b          	slliw	a4,a4,0x1
  800230:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  800232:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  800236:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800238:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  80023c:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  800240:	feb570e3          	bgeu	a0,a1,800220 <vprintfmt+0xd0>
            if (width < 0)
  800244:	f60d54e3          	bgez	s10,8001ac <vprintfmt+0x5c>
                width = precision, precision = -1;
  800248:	8d66                	mv	s10,s9
  80024a:	5cfd                	li	s9,-1
  80024c:	b785                	j	8001ac <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  80024e:	8db6                	mv	s11,a3
  800250:	8462                	mv	s0,s8
  800252:	bfa9                	j	8001ac <vprintfmt+0x5c>
  800254:	8462                	mv	s0,s8
            altflag = 1;
  800256:	4b85                	li	s7,1
            goto reswitch;
  800258:	bf91                	j	8001ac <vprintfmt+0x5c>
    if (lflag >= 2) {
  80025a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80025c:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800260:	00c7c463          	blt	a5,a2,800268 <vprintfmt+0x118>
    else if (lflag) {
  800264:	18060763          	beqz	a2,8003f2 <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  800268:	000a3603          	ld	a2,0(s4)
  80026c:	46c1                	li	a3,16
  80026e:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  800270:	000d879b          	sext.w	a5,s11
  800274:	876a                	mv	a4,s10
  800276:	85a6                	mv	a1,s1
  800278:	854a                	mv	a0,s2
  80027a:	e69ff0ef          	jal	8000e2 <printnum>
            break;
  80027e:	b719                	j	800184 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800280:	000a2503          	lw	a0,0(s4)
  800284:	85a6                	mv	a1,s1
  800286:	0a21                	addi	s4,s4,8
  800288:	9902                	jalr	s2
            break;
  80028a:	bded                	j	800184 <vprintfmt+0x34>
    if (lflag >= 2) {
  80028c:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80028e:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800292:	00c7c463          	blt	a5,a2,80029a <vprintfmt+0x14a>
    else if (lflag) {
  800296:	14060963          	beqz	a2,8003e8 <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  80029a:	000a3603          	ld	a2,0(s4)
  80029e:	46a9                	li	a3,10
  8002a0:	8a3a                	mv	s4,a4
  8002a2:	b7f9                	j	800270 <vprintfmt+0x120>
            putch('0', putdat);
  8002a4:	85a6                	mv	a1,s1
  8002a6:	03000513          	li	a0,48
  8002aa:	9902                	jalr	s2
            putch('x', putdat);
  8002ac:	85a6                	mv	a1,s1
  8002ae:	07800513          	li	a0,120
  8002b2:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002b4:	000a3603          	ld	a2,0(s4)
            goto number;
  8002b8:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002ba:	0a21                	addi	s4,s4,8
            goto number;
  8002bc:	bf55                	j	800270 <vprintfmt+0x120>
            putch(ch, putdat);
  8002be:	85a6                	mv	a1,s1
  8002c0:	02500513          	li	a0,37
  8002c4:	9902                	jalr	s2
            break;
  8002c6:	bd7d                	j	800184 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  8002c8:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002cc:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  8002ce:	0a21                	addi	s4,s4,8
            goto process_precision;
  8002d0:	bf95                	j	800244 <vprintfmt+0xf4>
    if (lflag >= 2) {
  8002d2:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002d4:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002d8:	00c7c463          	blt	a5,a2,8002e0 <vprintfmt+0x190>
    else if (lflag) {
  8002dc:	10060163          	beqz	a2,8003de <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  8002e0:	000a3603          	ld	a2,0(s4)
  8002e4:	46a1                	li	a3,8
  8002e6:	8a3a                	mv	s4,a4
  8002e8:	b761                	j	800270 <vprintfmt+0x120>
            if (width < 0)
  8002ea:	87ea                	mv	a5,s10
  8002ec:	000d5363          	bgez	s10,8002f2 <vprintfmt+0x1a2>
  8002f0:	4781                	li	a5,0
  8002f2:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002f6:	8462                	mv	s0,s8
            goto reswitch;
  8002f8:	bd55                	j	8001ac <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  8002fa:	000a3703          	ld	a4,0(s4)
  8002fe:	12070b63          	beqz	a4,800434 <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  800302:	0da05563          	blez	s10,8003cc <vprintfmt+0x27c>
  800306:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80030a:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  80030e:	14fd9a63          	bne	s11,a5,800462 <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800312:	00074783          	lbu	a5,0(a4)
  800316:	0007851b          	sext.w	a0,a5
  80031a:	c785                	beqz	a5,800342 <vprintfmt+0x1f2>
  80031c:	5dfd                	li	s11,-1
  80031e:	000cc563          	bltz	s9,800328 <vprintfmt+0x1d8>
  800322:	3cfd                	addiw	s9,s9,-1
  800324:	01bc8d63          	beq	s9,s11,80033e <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  800328:	0c0b9a63          	bnez	s7,8003fc <vprintfmt+0x2ac>
                    putch(ch, putdat);
  80032c:	85a6                	mv	a1,s1
  80032e:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800330:	00044783          	lbu	a5,0(s0)
  800334:	0405                	addi	s0,s0,1
  800336:	3d7d                	addiw	s10,s10,-1
  800338:	0007851b          	sext.w	a0,a5
  80033c:	f3ed                	bnez	a5,80031e <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  80033e:	01a05963          	blez	s10,800350 <vprintfmt+0x200>
                putch(' ', putdat);
  800342:	85a6                	mv	a1,s1
  800344:	02000513          	li	a0,32
            for (; width > 0; width --) {
  800348:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  80034a:	9902                	jalr	s2
            for (; width > 0; width --) {
  80034c:	fe0d1be3          	bnez	s10,800342 <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  800350:	0a21                	addi	s4,s4,8
  800352:	bd0d                	j	800184 <vprintfmt+0x34>
    if (lflag >= 2) {
  800354:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800356:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  80035a:	00c7c363          	blt	a5,a2,800360 <vprintfmt+0x210>
    else if (lflag) {
  80035e:	c625                	beqz	a2,8003c6 <vprintfmt+0x276>
        return va_arg(*ap, long);
  800360:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800364:	0a044f63          	bltz	s0,800422 <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  800368:	8622                	mv	a2,s0
  80036a:	8a5e                	mv	s4,s7
  80036c:	46a9                	li	a3,10
  80036e:	b709                	j	800270 <vprintfmt+0x120>
            if (err < 0) {
  800370:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800374:	4661                	li	a2,24
            if (err < 0) {
  800376:	41f7d71b          	sraiw	a4,a5,0x1f
  80037a:	8fb9                	xor	a5,a5,a4
  80037c:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800380:	02d64663          	blt	a2,a3,8003ac <vprintfmt+0x25c>
  800384:	00000797          	auipc	a5,0x0
  800388:	43478793          	addi	a5,a5,1076 # 8007b8 <error_string>
  80038c:	00369713          	slli	a4,a3,0x3
  800390:	97ba                	add	a5,a5,a4
  800392:	639c                	ld	a5,0(a5)
  800394:	cf81                	beqz	a5,8003ac <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  800396:	86be                	mv	a3,a5
  800398:	00000617          	auipc	a2,0x0
  80039c:	1c860613          	addi	a2,a2,456 # 800560 <main+0x8c>
  8003a0:	85a6                	mv	a1,s1
  8003a2:	854a                	mv	a0,s2
  8003a4:	0f4000ef          	jal	800498 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003a8:	0a21                	addi	s4,s4,8
  8003aa:	bbe9                	j	800184 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  8003ac:	00000617          	auipc	a2,0x0
  8003b0:	1a460613          	addi	a2,a2,420 # 800550 <main+0x7c>
  8003b4:	85a6                	mv	a1,s1
  8003b6:	854a                	mv	a0,s2
  8003b8:	0e0000ef          	jal	800498 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003bc:	0a21                	addi	s4,s4,8
  8003be:	b3d9                	j	800184 <vprintfmt+0x34>
            lflag ++;
  8003c0:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003c2:	8462                	mv	s0,s8
            goto reswitch;
  8003c4:	b3e5                	j	8001ac <vprintfmt+0x5c>
        return va_arg(*ap, int);
  8003c6:	000a2403          	lw	s0,0(s4)
  8003ca:	bf69                	j	800364 <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003cc:	00074783          	lbu	a5,0(a4)
  8003d0:	0007851b          	sext.w	a0,a5
  8003d4:	dfb5                	beqz	a5,800350 <vprintfmt+0x200>
  8003d6:	00170413          	addi	s0,a4,1
  8003da:	5dfd                	li	s11,-1
  8003dc:	b789                	j	80031e <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  8003de:	000a6603          	lwu	a2,0(s4)
  8003e2:	46a1                	li	a3,8
  8003e4:	8a3a                	mv	s4,a4
  8003e6:	b569                	j	800270 <vprintfmt+0x120>
  8003e8:	000a6603          	lwu	a2,0(s4)
  8003ec:	46a9                	li	a3,10
  8003ee:	8a3a                	mv	s4,a4
  8003f0:	b541                	j	800270 <vprintfmt+0x120>
  8003f2:	000a6603          	lwu	a2,0(s4)
  8003f6:	46c1                	li	a3,16
  8003f8:	8a3a                	mv	s4,a4
  8003fa:	bd9d                	j	800270 <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  8003fc:	3781                	addiw	a5,a5,-32
  8003fe:	05e00713          	li	a4,94
  800402:	f2f775e3          	bgeu	a4,a5,80032c <vprintfmt+0x1dc>
                    putch('?', putdat);
  800406:	03f00513          	li	a0,63
  80040a:	85a6                	mv	a1,s1
  80040c:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80040e:	00044783          	lbu	a5,0(s0)
  800412:	0405                	addi	s0,s0,1
  800414:	3d7d                	addiw	s10,s10,-1
  800416:	0007851b          	sext.w	a0,a5
  80041a:	d395                	beqz	a5,80033e <vprintfmt+0x1ee>
  80041c:	f00cd3e3          	bgez	s9,800322 <vprintfmt+0x1d2>
  800420:	bff1                	j	8003fc <vprintfmt+0x2ac>
                putch('-', putdat);
  800422:	85a6                	mv	a1,s1
  800424:	02d00513          	li	a0,45
  800428:	9902                	jalr	s2
                num = -(long long)num;
  80042a:	40800633          	neg	a2,s0
  80042e:	8a5e                	mv	s4,s7
  800430:	46a9                	li	a3,10
  800432:	bd3d                	j	800270 <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  800434:	01a05663          	blez	s10,800440 <vprintfmt+0x2f0>
  800438:	02d00793          	li	a5,45
  80043c:	00fd9b63          	bne	s11,a5,800452 <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800440:	02800793          	li	a5,40
  800444:	853e                	mv	a0,a5
  800446:	00000417          	auipc	s0,0x0
  80044a:	0fb40413          	addi	s0,s0,251 # 800541 <main+0x6d>
  80044e:	5dfd                	li	s11,-1
  800450:	b5f9                	j	80031e <vprintfmt+0x1ce>
  800452:	00000417          	auipc	s0,0x0
  800456:	0ef40413          	addi	s0,s0,239 # 800541 <main+0x6d>
                p = "(null)";
  80045a:	00000717          	auipc	a4,0x0
  80045e:	0e670713          	addi	a4,a4,230 # 800540 <main+0x6c>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800462:	853a                	mv	a0,a4
  800464:	85e6                	mv	a1,s9
  800466:	e43a                	sd	a4,8(sp)
  800468:	050000ef          	jal	8004b8 <strnlen>
  80046c:	40ad0d3b          	subw	s10,s10,a0
  800470:	6722                	ld	a4,8(sp)
  800472:	01a05b63          	blez	s10,800488 <vprintfmt+0x338>
                    putch(padc, putdat);
  800476:	2d81                	sext.w	s11,s11
  800478:	85a6                	mv	a1,s1
  80047a:	856e                	mv	a0,s11
  80047c:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  80047e:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  800480:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800482:	6722                	ld	a4,8(sp)
  800484:	fe0d1ae3          	bnez	s10,800478 <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800488:	00074783          	lbu	a5,0(a4)
  80048c:	0007851b          	sext.w	a0,a5
  800490:	ec0780e3          	beqz	a5,800350 <vprintfmt+0x200>
  800494:	5dfd                	li	s11,-1
  800496:	b561                	j	80031e <vprintfmt+0x1ce>

0000000000800498 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800498:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80049a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80049e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004a0:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004a2:	ec06                	sd	ra,24(sp)
  8004a4:	f83a                	sd	a4,48(sp)
  8004a6:	fc3e                	sd	a5,56(sp)
  8004a8:	e0c2                	sd	a6,64(sp)
  8004aa:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004ac:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004ae:	ca3ff0ef          	jal	800150 <vprintfmt>
}
  8004b2:	60e2                	ld	ra,24(sp)
  8004b4:	6161                	addi	sp,sp,80
  8004b6:	8082                	ret

00000000008004b8 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004b8:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004ba:	e589                	bnez	a1,8004c4 <strnlen+0xc>
  8004bc:	a811                	j	8004d0 <strnlen+0x18>
        cnt ++;
  8004be:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004c0:	00f58863          	beq	a1,a5,8004d0 <strnlen+0x18>
  8004c4:	00f50733          	add	a4,a0,a5
  8004c8:	00074703          	lbu	a4,0(a4)
  8004cc:	fb6d                	bnez	a4,8004be <strnlen+0x6>
  8004ce:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004d0:	852e                	mv	a0,a1
  8004d2:	8082                	ret

00000000008004d4 <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  8004d4:	1141                	addi	sp,sp,-16
    cprintf("Hello world!!.\n");
  8004d6:	00000517          	auipc	a0,0x0
  8004da:	15250513          	addi	a0,a0,338 # 800628 <main+0x154>
main(void) {
  8004de:	e406                	sd	ra,8(sp)
    cprintf("Hello world!!.\n");
  8004e0:	b61ff0ef          	jal	800040 <cprintf>
    cprintf("I am process %d.\n", getpid());
  8004e4:	bf1ff0ef          	jal	8000d4 <getpid>
  8004e8:	85aa                	mv	a1,a0
  8004ea:	00000517          	auipc	a0,0x0
  8004ee:	14e50513          	addi	a0,a0,334 # 800638 <main+0x164>
  8004f2:	b4fff0ef          	jal	800040 <cprintf>
    cprintf("hello pass.\n");
  8004f6:	00000517          	auipc	a0,0x0
  8004fa:	15a50513          	addi	a0,a0,346 # 800650 <main+0x17c>
  8004fe:	b43ff0ef          	jal	800040 <cprintf>
    return 0;
}
  800502:	60a2                	ld	ra,8(sp)
  800504:	4501                	li	a0,0
  800506:	0141                	addi	sp,sp,16
  800508:	8082                	ret
