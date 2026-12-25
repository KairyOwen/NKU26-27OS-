
obj/__user_softint.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	0b0000ef          	jal	8000d0 <umain>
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
  80002e:	086000ef          	jal	8000b4 <sys_putc>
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
  800068:	0e2000ef          	jal	80014a <vprintfmt>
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

00000000008000b4 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  8000b4:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  8000b6:	4579                	li	a0,30
  8000b8:	bf75                	j	800074 <syscall>

00000000008000ba <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000ba:	1141                	addi	sp,sp,-16
  8000bc:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000be:	ff1ff0ef          	jal	8000ae <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000c2:	00000517          	auipc	a0,0x0
  8000c6:	41650513          	addi	a0,a0,1046 # 8004d8 <main+0xa>
  8000ca:	f77ff0ef          	jal	800040 <cprintf>
    while (1);
  8000ce:	a001                	j	8000ce <exit+0x14>

00000000008000d0 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000d0:	1141                	addi	sp,sp,-16
  8000d2:	e406                	sd	ra,8(sp)
    int ret = main();
  8000d4:	3fa000ef          	jal	8004ce <main>
    exit(ret);
  8000d8:	fe3ff0ef          	jal	8000ba <exit>

00000000008000dc <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000dc:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000e0:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000e2:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000e6:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000e8:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000ec:	f022                	sd	s0,32(sp)
  8000ee:	ec26                	sd	s1,24(sp)
  8000f0:	e84a                	sd	s2,16(sp)
  8000f2:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8000f4:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  8000f8:	84aa                	mv	s1,a0
  8000fa:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  8000fc:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8000fe:	05067063          	bgeu	a2,a6,80013e <printnum+0x62>
  800102:	e44e                	sd	s3,8(sp)
  800104:	89be                	mv	s3,a5
        while (-- width > 0)
  800106:	4785                	li	a5,1
  800108:	00e7d763          	bge	a5,a4,800116 <printnum+0x3a>
            putch(padc, putdat);
  80010c:	85ca                	mv	a1,s2
  80010e:	854e                	mv	a0,s3
        while (-- width > 0)
  800110:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800112:	9482                	jalr	s1
        while (-- width > 0)
  800114:	fc65                	bnez	s0,80010c <printnum+0x30>
  800116:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800118:	1a02                	slli	s4,s4,0x20
  80011a:	020a5a13          	srli	s4,s4,0x20
  80011e:	00000797          	auipc	a5,0x0
  800122:	3d278793          	addi	a5,a5,978 # 8004f0 <main+0x22>
  800126:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800128:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80012a:	0007c503          	lbu	a0,0(a5)
}
  80012e:	70a2                	ld	ra,40(sp)
  800130:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800132:	85ca                	mv	a1,s2
  800134:	87a6                	mv	a5,s1
}
  800136:	6942                	ld	s2,16(sp)
  800138:	64e2                	ld	s1,24(sp)
  80013a:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80013c:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  80013e:	03065633          	divu	a2,a2,a6
  800142:	8722                	mv	a4,s0
  800144:	f99ff0ef          	jal	8000dc <printnum>
  800148:	bfc1                	j	800118 <printnum+0x3c>

000000000080014a <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  80014a:	7119                	addi	sp,sp,-128
  80014c:	f4a6                	sd	s1,104(sp)
  80014e:	f0ca                	sd	s2,96(sp)
  800150:	ecce                	sd	s3,88(sp)
  800152:	e8d2                	sd	s4,80(sp)
  800154:	e4d6                	sd	s5,72(sp)
  800156:	e0da                	sd	s6,64(sp)
  800158:	f862                	sd	s8,48(sp)
  80015a:	fc86                	sd	ra,120(sp)
  80015c:	f8a2                	sd	s0,112(sp)
  80015e:	fc5e                	sd	s7,56(sp)
  800160:	f466                	sd	s9,40(sp)
  800162:	f06a                	sd	s10,32(sp)
  800164:	ec6e                	sd	s11,24(sp)
  800166:	892a                	mv	s2,a0
  800168:	84ae                	mv	s1,a1
  80016a:	8c32                	mv	s8,a2
  80016c:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80016e:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  800172:	05500b13          	li	s6,85
  800176:	00000a97          	auipc	s5,0x0
  80017a:	47aa8a93          	addi	s5,s5,1146 # 8005f0 <main+0x122>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80017e:	000c4503          	lbu	a0,0(s8)
  800182:	001c0413          	addi	s0,s8,1
  800186:	01350a63          	beq	a0,s3,80019a <vprintfmt+0x50>
            if (ch == '\0') {
  80018a:	cd0d                	beqz	a0,8001c4 <vprintfmt+0x7a>
            putch(ch, putdat);
  80018c:	85a6                	mv	a1,s1
  80018e:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800190:	00044503          	lbu	a0,0(s0)
  800194:	0405                	addi	s0,s0,1
  800196:	ff351ae3          	bne	a0,s3,80018a <vprintfmt+0x40>
        width = precision = -1;
  80019a:	5cfd                	li	s9,-1
  80019c:	8d66                	mv	s10,s9
        char padc = ' ';
  80019e:	02000d93          	li	s11,32
        lflag = altflag = 0;
  8001a2:	4b81                	li	s7,0
  8001a4:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  8001a6:	00044683          	lbu	a3,0(s0)
  8001aa:	00140c13          	addi	s8,s0,1
  8001ae:	fdd6859b          	addiw	a1,a3,-35
  8001b2:	0ff5f593          	zext.b	a1,a1
  8001b6:	02bb6663          	bltu	s6,a1,8001e2 <vprintfmt+0x98>
  8001ba:	058a                	slli	a1,a1,0x2
  8001bc:	95d6                	add	a1,a1,s5
  8001be:	4198                	lw	a4,0(a1)
  8001c0:	9756                	add	a4,a4,s5
  8001c2:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001c4:	70e6                	ld	ra,120(sp)
  8001c6:	7446                	ld	s0,112(sp)
  8001c8:	74a6                	ld	s1,104(sp)
  8001ca:	7906                	ld	s2,96(sp)
  8001cc:	69e6                	ld	s3,88(sp)
  8001ce:	6a46                	ld	s4,80(sp)
  8001d0:	6aa6                	ld	s5,72(sp)
  8001d2:	6b06                	ld	s6,64(sp)
  8001d4:	7be2                	ld	s7,56(sp)
  8001d6:	7c42                	ld	s8,48(sp)
  8001d8:	7ca2                	ld	s9,40(sp)
  8001da:	7d02                	ld	s10,32(sp)
  8001dc:	6de2                	ld	s11,24(sp)
  8001de:	6109                	addi	sp,sp,128
  8001e0:	8082                	ret
            putch('%', putdat);
  8001e2:	85a6                	mv	a1,s1
  8001e4:	02500513          	li	a0,37
  8001e8:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8001ea:	fff44783          	lbu	a5,-1(s0)
  8001ee:	02500713          	li	a4,37
  8001f2:	8c22                	mv	s8,s0
  8001f4:	f8e785e3          	beq	a5,a4,80017e <vprintfmt+0x34>
  8001f8:	ffec4783          	lbu	a5,-2(s8)
  8001fc:	1c7d                	addi	s8,s8,-1
  8001fe:	fee79de3          	bne	a5,a4,8001f8 <vprintfmt+0xae>
  800202:	bfb5                	j	80017e <vprintfmt+0x34>
                ch = *fmt;
  800204:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800208:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  80020a:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  80020e:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  800212:	8462                	mv	s0,s8
                ch = *fmt;
  800214:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  800216:	02e56463          	bltu	a0,a4,80023e <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  80021a:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  80021e:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  800222:	0197073b          	addw	a4,a4,s9
  800226:	0017171b          	slliw	a4,a4,0x1
  80022a:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  80022c:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  800230:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800232:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  800236:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  80023a:	feb570e3          	bgeu	a0,a1,80021a <vprintfmt+0xd0>
            if (width < 0)
  80023e:	f60d54e3          	bgez	s10,8001a6 <vprintfmt+0x5c>
                width = precision, precision = -1;
  800242:	8d66                	mv	s10,s9
  800244:	5cfd                	li	s9,-1
  800246:	b785                	j	8001a6 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  800248:	8db6                	mv	s11,a3
  80024a:	8462                	mv	s0,s8
  80024c:	bfa9                	j	8001a6 <vprintfmt+0x5c>
  80024e:	8462                	mv	s0,s8
            altflag = 1;
  800250:	4b85                	li	s7,1
            goto reswitch;
  800252:	bf91                	j	8001a6 <vprintfmt+0x5c>
    if (lflag >= 2) {
  800254:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800256:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80025a:	00c7c463          	blt	a5,a2,800262 <vprintfmt+0x118>
    else if (lflag) {
  80025e:	18060763          	beqz	a2,8003ec <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  800262:	000a3603          	ld	a2,0(s4)
  800266:	46c1                	li	a3,16
  800268:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  80026a:	000d879b          	sext.w	a5,s11
  80026e:	876a                	mv	a4,s10
  800270:	85a6                	mv	a1,s1
  800272:	854a                	mv	a0,s2
  800274:	e69ff0ef          	jal	8000dc <printnum>
            break;
  800278:	b719                	j	80017e <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  80027a:	000a2503          	lw	a0,0(s4)
  80027e:	85a6                	mv	a1,s1
  800280:	0a21                	addi	s4,s4,8
  800282:	9902                	jalr	s2
            break;
  800284:	bded                	j	80017e <vprintfmt+0x34>
    if (lflag >= 2) {
  800286:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800288:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80028c:	00c7c463          	blt	a5,a2,800294 <vprintfmt+0x14a>
    else if (lflag) {
  800290:	14060963          	beqz	a2,8003e2 <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  800294:	000a3603          	ld	a2,0(s4)
  800298:	46a9                	li	a3,10
  80029a:	8a3a                	mv	s4,a4
  80029c:	b7f9                	j	80026a <vprintfmt+0x120>
            putch('0', putdat);
  80029e:	85a6                	mv	a1,s1
  8002a0:	03000513          	li	a0,48
  8002a4:	9902                	jalr	s2
            putch('x', putdat);
  8002a6:	85a6                	mv	a1,s1
  8002a8:	07800513          	li	a0,120
  8002ac:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002ae:	000a3603          	ld	a2,0(s4)
            goto number;
  8002b2:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002b4:	0a21                	addi	s4,s4,8
            goto number;
  8002b6:	bf55                	j	80026a <vprintfmt+0x120>
            putch(ch, putdat);
  8002b8:	85a6                	mv	a1,s1
  8002ba:	02500513          	li	a0,37
  8002be:	9902                	jalr	s2
            break;
  8002c0:	bd7d                	j	80017e <vprintfmt+0x34>
            precision = va_arg(ap, int);
  8002c2:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002c6:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  8002c8:	0a21                	addi	s4,s4,8
            goto process_precision;
  8002ca:	bf95                	j	80023e <vprintfmt+0xf4>
    if (lflag >= 2) {
  8002cc:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002ce:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002d2:	00c7c463          	blt	a5,a2,8002da <vprintfmt+0x190>
    else if (lflag) {
  8002d6:	10060163          	beqz	a2,8003d8 <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  8002da:	000a3603          	ld	a2,0(s4)
  8002de:	46a1                	li	a3,8
  8002e0:	8a3a                	mv	s4,a4
  8002e2:	b761                	j	80026a <vprintfmt+0x120>
            if (width < 0)
  8002e4:	87ea                	mv	a5,s10
  8002e6:	000d5363          	bgez	s10,8002ec <vprintfmt+0x1a2>
  8002ea:	4781                	li	a5,0
  8002ec:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002f0:	8462                	mv	s0,s8
            goto reswitch;
  8002f2:	bd55                	j	8001a6 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  8002f4:	000a3703          	ld	a4,0(s4)
  8002f8:	12070b63          	beqz	a4,80042e <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  8002fc:	0da05563          	blez	s10,8003c6 <vprintfmt+0x27c>
  800300:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800304:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  800308:	14fd9a63          	bne	s11,a5,80045c <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80030c:	00074783          	lbu	a5,0(a4)
  800310:	0007851b          	sext.w	a0,a5
  800314:	c785                	beqz	a5,80033c <vprintfmt+0x1f2>
  800316:	5dfd                	li	s11,-1
  800318:	000cc563          	bltz	s9,800322 <vprintfmt+0x1d8>
  80031c:	3cfd                	addiw	s9,s9,-1
  80031e:	01bc8d63          	beq	s9,s11,800338 <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  800322:	0c0b9a63          	bnez	s7,8003f6 <vprintfmt+0x2ac>
                    putch(ch, putdat);
  800326:	85a6                	mv	a1,s1
  800328:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80032a:	00044783          	lbu	a5,0(s0)
  80032e:	0405                	addi	s0,s0,1
  800330:	3d7d                	addiw	s10,s10,-1
  800332:	0007851b          	sext.w	a0,a5
  800336:	f3ed                	bnez	a5,800318 <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  800338:	01a05963          	blez	s10,80034a <vprintfmt+0x200>
                putch(' ', putdat);
  80033c:	85a6                	mv	a1,s1
  80033e:	02000513          	li	a0,32
            for (; width > 0; width --) {
  800342:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  800344:	9902                	jalr	s2
            for (; width > 0; width --) {
  800346:	fe0d1be3          	bnez	s10,80033c <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  80034a:	0a21                	addi	s4,s4,8
  80034c:	bd0d                	j	80017e <vprintfmt+0x34>
    if (lflag >= 2) {
  80034e:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800350:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  800354:	00c7c363          	blt	a5,a2,80035a <vprintfmt+0x210>
    else if (lflag) {
  800358:	c625                	beqz	a2,8003c0 <vprintfmt+0x276>
        return va_arg(*ap, long);
  80035a:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80035e:	0a044f63          	bltz	s0,80041c <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  800362:	8622                	mv	a2,s0
  800364:	8a5e                	mv	s4,s7
  800366:	46a9                	li	a3,10
  800368:	b709                	j	80026a <vprintfmt+0x120>
            if (err < 0) {
  80036a:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80036e:	4661                	li	a2,24
            if (err < 0) {
  800370:	41f7d71b          	sraiw	a4,a5,0x1f
  800374:	8fb9                	xor	a5,a5,a4
  800376:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80037a:	02d64663          	blt	a2,a3,8003a6 <vprintfmt+0x25c>
  80037e:	00000797          	auipc	a5,0x0
  800382:	3ca78793          	addi	a5,a5,970 # 800748 <error_string>
  800386:	00369713          	slli	a4,a3,0x3
  80038a:	97ba                	add	a5,a5,a4
  80038c:	639c                	ld	a5,0(a5)
  80038e:	cf81                	beqz	a5,8003a6 <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  800390:	86be                	mv	a3,a5
  800392:	00000617          	auipc	a2,0x0
  800396:	19660613          	addi	a2,a2,406 # 800528 <main+0x5a>
  80039a:	85a6                	mv	a1,s1
  80039c:	854a                	mv	a0,s2
  80039e:	0f4000ef          	jal	800492 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003a2:	0a21                	addi	s4,s4,8
  8003a4:	bbe9                	j	80017e <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  8003a6:	00000617          	auipc	a2,0x0
  8003aa:	17260613          	addi	a2,a2,370 # 800518 <main+0x4a>
  8003ae:	85a6                	mv	a1,s1
  8003b0:	854a                	mv	a0,s2
  8003b2:	0e0000ef          	jal	800492 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003b6:	0a21                	addi	s4,s4,8
  8003b8:	b3d9                	j	80017e <vprintfmt+0x34>
            lflag ++;
  8003ba:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003bc:	8462                	mv	s0,s8
            goto reswitch;
  8003be:	b3e5                	j	8001a6 <vprintfmt+0x5c>
        return va_arg(*ap, int);
  8003c0:	000a2403          	lw	s0,0(s4)
  8003c4:	bf69                	j	80035e <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003c6:	00074783          	lbu	a5,0(a4)
  8003ca:	0007851b          	sext.w	a0,a5
  8003ce:	dfb5                	beqz	a5,80034a <vprintfmt+0x200>
  8003d0:	00170413          	addi	s0,a4,1
  8003d4:	5dfd                	li	s11,-1
  8003d6:	b789                	j	800318 <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  8003d8:	000a6603          	lwu	a2,0(s4)
  8003dc:	46a1                	li	a3,8
  8003de:	8a3a                	mv	s4,a4
  8003e0:	b569                	j	80026a <vprintfmt+0x120>
  8003e2:	000a6603          	lwu	a2,0(s4)
  8003e6:	46a9                	li	a3,10
  8003e8:	8a3a                	mv	s4,a4
  8003ea:	b541                	j	80026a <vprintfmt+0x120>
  8003ec:	000a6603          	lwu	a2,0(s4)
  8003f0:	46c1                	li	a3,16
  8003f2:	8a3a                	mv	s4,a4
  8003f4:	bd9d                	j	80026a <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  8003f6:	3781                	addiw	a5,a5,-32
  8003f8:	05e00713          	li	a4,94
  8003fc:	f2f775e3          	bgeu	a4,a5,800326 <vprintfmt+0x1dc>
                    putch('?', putdat);
  800400:	03f00513          	li	a0,63
  800404:	85a6                	mv	a1,s1
  800406:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800408:	00044783          	lbu	a5,0(s0)
  80040c:	0405                	addi	s0,s0,1
  80040e:	3d7d                	addiw	s10,s10,-1
  800410:	0007851b          	sext.w	a0,a5
  800414:	d395                	beqz	a5,800338 <vprintfmt+0x1ee>
  800416:	f00cd3e3          	bgez	s9,80031c <vprintfmt+0x1d2>
  80041a:	bff1                	j	8003f6 <vprintfmt+0x2ac>
                putch('-', putdat);
  80041c:	85a6                	mv	a1,s1
  80041e:	02d00513          	li	a0,45
  800422:	9902                	jalr	s2
                num = -(long long)num;
  800424:	40800633          	neg	a2,s0
  800428:	8a5e                	mv	s4,s7
  80042a:	46a9                	li	a3,10
  80042c:	bd3d                	j	80026a <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  80042e:	01a05663          	blez	s10,80043a <vprintfmt+0x2f0>
  800432:	02d00793          	li	a5,45
  800436:	00fd9b63          	bne	s11,a5,80044c <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80043a:	02800793          	li	a5,40
  80043e:	853e                	mv	a0,a5
  800440:	00000417          	auipc	s0,0x0
  800444:	0c940413          	addi	s0,s0,201 # 800509 <main+0x3b>
  800448:	5dfd                	li	s11,-1
  80044a:	b5f9                	j	800318 <vprintfmt+0x1ce>
  80044c:	00000417          	auipc	s0,0x0
  800450:	0bd40413          	addi	s0,s0,189 # 800509 <main+0x3b>
                p = "(null)";
  800454:	00000717          	auipc	a4,0x0
  800458:	0b470713          	addi	a4,a4,180 # 800508 <main+0x3a>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80045c:	853a                	mv	a0,a4
  80045e:	85e6                	mv	a1,s9
  800460:	e43a                	sd	a4,8(sp)
  800462:	050000ef          	jal	8004b2 <strnlen>
  800466:	40ad0d3b          	subw	s10,s10,a0
  80046a:	6722                	ld	a4,8(sp)
  80046c:	01a05b63          	blez	s10,800482 <vprintfmt+0x338>
                    putch(padc, putdat);
  800470:	2d81                	sext.w	s11,s11
  800472:	85a6                	mv	a1,s1
  800474:	856e                	mv	a0,s11
  800476:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  800478:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  80047a:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80047c:	6722                	ld	a4,8(sp)
  80047e:	fe0d1ae3          	bnez	s10,800472 <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800482:	00074783          	lbu	a5,0(a4)
  800486:	0007851b          	sext.w	a0,a5
  80048a:	ec0780e3          	beqz	a5,80034a <vprintfmt+0x200>
  80048e:	5dfd                	li	s11,-1
  800490:	b561                	j	800318 <vprintfmt+0x1ce>

0000000000800492 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800492:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800494:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800498:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80049a:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80049c:	ec06                	sd	ra,24(sp)
  80049e:	f83a                	sd	a4,48(sp)
  8004a0:	fc3e                	sd	a5,56(sp)
  8004a2:	e0c2                	sd	a6,64(sp)
  8004a4:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004a6:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004a8:	ca3ff0ef          	jal	80014a <vprintfmt>
}
  8004ac:	60e2                	ld	ra,24(sp)
  8004ae:	6161                	addi	sp,sp,80
  8004b0:	8082                	ret

00000000008004b2 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004b2:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004b4:	e589                	bnez	a1,8004be <strnlen+0xc>
  8004b6:	a811                	j	8004ca <strnlen+0x18>
        cnt ++;
  8004b8:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004ba:	00f58863          	beq	a1,a5,8004ca <strnlen+0x18>
  8004be:	00f50733          	add	a4,a0,a5
  8004c2:	00074703          	lbu	a4,0(a4)
  8004c6:	fb6d                	bnez	a4,8004b8 <strnlen+0x6>
  8004c8:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004ca:	852e                	mv	a0,a1
  8004cc:	8082                	ret

00000000008004ce <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  8004ce:	1141                	addi	sp,sp,-16
    // asm volatile("int $14");
    exit(0);
  8004d0:	4501                	li	a0,0
main(void) {
  8004d2:	e406                	sd	ra,8(sp)
    exit(0);
  8004d4:	be7ff0ef          	jal	8000ba <exit>
