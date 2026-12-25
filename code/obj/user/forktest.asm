
obj/__user_forktest.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	128000ef          	jal	800148 <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <__panic>:
#include <stdio.h>
#include <ulib.h>
#include <error.h>

void
__panic(const char *file, int line, const char *fmt, ...) {
  800026:	715d                	addi	sp,sp,-80
  800028:	832e                	mv	t1,a1
  80002a:	e822                	sd	s0,16(sp)
    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
    cprintf("user panic at %s:%d:\n    ", file, line);
  80002c:	85aa                	mv	a1,a0
__panic(const char *file, int line, const char *fmt, ...) {
  80002e:	8432                	mv	s0,a2
    cprintf("user panic at %s:%d:\n    ", file, line);
  800030:	00000517          	auipc	a0,0x0
  800034:	5c050513          	addi	a0,a0,1472 # 8005f0 <main+0xaa>
  800038:	861a                	mv	a2,t1
    va_start(ap, fmt);
  80003a:	02810313          	addi	t1,sp,40
__panic(const char *file, int line, const char *fmt, ...) {
  80003e:	ec06                	sd	ra,24(sp)
  800040:	f436                	sd	a3,40(sp)
  800042:	f83a                	sd	a4,48(sp)
  800044:	fc3e                	sd	a5,56(sp)
  800046:	e0c2                	sd	a6,64(sp)
  800048:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80004a:	e41a                	sd	t1,8(sp)
    cprintf("user panic at %s:%d:\n    ", file, line);
  80004c:	058000ef          	jal	8000a4 <cprintf>
    vcprintf(fmt, ap);
  800050:	65a2                	ld	a1,8(sp)
  800052:	8522                	mv	a0,s0
  800054:	030000ef          	jal	800084 <vcprintf>
    cprintf("\n");
  800058:	00000517          	auipc	a0,0x0
  80005c:	5b850513          	addi	a0,a0,1464 # 800610 <main+0xca>
  800060:	044000ef          	jal	8000a4 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800064:	5559                	li	a0,-10
  800066:	0c4000ef          	jal	80012a <exit>

000000000080006a <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  80006a:	1141                	addi	sp,sp,-16
  80006c:	e022                	sd	s0,0(sp)
  80006e:	e406                	sd	ra,8(sp)
  800070:	842e                	mv	s0,a1
    sys_putc(c);
  800072:	0b2000ef          	jal	800124 <sys_putc>
    (*cnt) ++;
  800076:	401c                	lw	a5,0(s0)
}
  800078:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
  80007a:	2785                	addiw	a5,a5,1
  80007c:	c01c                	sw	a5,0(s0)
}
  80007e:	6402                	ld	s0,0(sp)
  800080:	0141                	addi	sp,sp,16
  800082:	8082                	ret

0000000000800084 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int
vcprintf(const char *fmt, va_list ap) {
  800084:	1101                	addi	sp,sp,-32
  800086:	862a                	mv	a2,a0
  800088:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  80008a:	00000517          	auipc	a0,0x0
  80008e:	fe050513          	addi	a0,a0,-32 # 80006a <cputch>
  800092:	006c                	addi	a1,sp,12
vcprintf(const char *fmt, va_list ap) {
  800094:	ec06                	sd	ra,24(sp)
    int cnt = 0;
  800096:	c602                	sw	zero,12(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800098:	12a000ef          	jal	8001c2 <vprintfmt>
    return cnt;
}
  80009c:	60e2                	ld	ra,24(sp)
  80009e:	4532                	lw	a0,12(sp)
  8000a0:	6105                	addi	sp,sp,32
  8000a2:	8082                	ret

00000000008000a4 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  8000a4:	711d                	addi	sp,sp,-96
    va_list ap;

    va_start(ap, fmt);
  8000a6:	02810313          	addi	t1,sp,40
cprintf(const char *fmt, ...) {
  8000aa:	f42e                	sd	a1,40(sp)
  8000ac:	f832                	sd	a2,48(sp)
  8000ae:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000b0:	862a                	mv	a2,a0
  8000b2:	004c                	addi	a1,sp,4
  8000b4:	00000517          	auipc	a0,0x0
  8000b8:	fb650513          	addi	a0,a0,-74 # 80006a <cputch>
  8000bc:	869a                	mv	a3,t1
cprintf(const char *fmt, ...) {
  8000be:	ec06                	sd	ra,24(sp)
  8000c0:	e0ba                	sd	a4,64(sp)
  8000c2:	e4be                	sd	a5,72(sp)
  8000c4:	e8c2                	sd	a6,80(sp)
  8000c6:	ecc6                	sd	a7,88(sp)
    int cnt = 0;
  8000c8:	c202                	sw	zero,4(sp)
    va_start(ap, fmt);
  8000ca:	e41a                	sd	t1,8(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000cc:	0f6000ef          	jal	8001c2 <vprintfmt>
    int cnt = vcprintf(fmt, ap);
    va_end(ap);

    return cnt;
}
  8000d0:	60e2                	ld	ra,24(sp)
  8000d2:	4512                	lw	a0,4(sp)
  8000d4:	6125                	addi	sp,sp,96
  8000d6:	8082                	ret

00000000008000d8 <syscall>:
#include <syscall.h>

#define MAX_ARGS            5

static inline int
syscall(int64_t num, ...) {
  8000d8:	7175                	addi	sp,sp,-144
    va_list ap;
    va_start(ap, num);
    uint64_t a[MAX_ARGS];
    int i, ret;
    for (i = 0; i < MAX_ARGS; i ++) {
        a[i] = va_arg(ap, uint64_t);
  8000da:	08010313          	addi	t1,sp,128
syscall(int64_t num, ...) {
  8000de:	e42a                	sd	a0,8(sp)
  8000e0:	ecae                	sd	a1,88(sp)
        a[i] = va_arg(ap, uint64_t);
  8000e2:	f42e                	sd	a1,40(sp)
syscall(int64_t num, ...) {
  8000e4:	f0b2                	sd	a2,96(sp)
        a[i] = va_arg(ap, uint64_t);
  8000e6:	f832                	sd	a2,48(sp)
syscall(int64_t num, ...) {
  8000e8:	f4b6                	sd	a3,104(sp)
        a[i] = va_arg(ap, uint64_t);
  8000ea:	fc36                	sd	a3,56(sp)
syscall(int64_t num, ...) {
  8000ec:	f8ba                	sd	a4,112(sp)
        a[i] = va_arg(ap, uint64_t);
  8000ee:	e0ba                	sd	a4,64(sp)
syscall(int64_t num, ...) {
  8000f0:	fcbe                	sd	a5,120(sp)
        a[i] = va_arg(ap, uint64_t);
  8000f2:	e4be                	sd	a5,72(sp)
syscall(int64_t num, ...) {
  8000f4:	e142                	sd	a6,128(sp)
  8000f6:	e546                	sd	a7,136(sp)
        a[i] = va_arg(ap, uint64_t);
  8000f8:	f01a                	sd	t1,32(sp)
    }
    va_end(ap);
    asm volatile (
  8000fa:	4522                	lw	a0,8(sp)
  8000fc:	55a2                	lw	a1,40(sp)
  8000fe:	5642                	lw	a2,48(sp)
  800100:	56e2                	lw	a3,56(sp)
  800102:	4706                	lw	a4,64(sp)
  800104:	47a6                	lw	a5,72(sp)
  800106:	00000073          	ecall
  80010a:	ce2a                	sw	a0,28(sp)
          "m" (a[3]),
          "m" (a[4])
        : "memory"
      );
    return ret;
}
  80010c:	4572                	lw	a0,28(sp)
  80010e:	6149                	addi	sp,sp,144
  800110:	8082                	ret

0000000000800112 <sys_exit>:

int
sys_exit(int64_t error_code) {
  800112:	85aa                	mv	a1,a0
    return syscall(SYS_exit, error_code);
  800114:	4505                	li	a0,1
  800116:	b7c9                	j	8000d8 <syscall>

0000000000800118 <sys_fork>:
}

int
sys_fork(void) {
    return syscall(SYS_fork);
  800118:	4509                	li	a0,2
  80011a:	bf7d                	j	8000d8 <syscall>

000000000080011c <sys_wait>:
}

int
sys_wait(int64_t pid, int *store) {
  80011c:	862e                	mv	a2,a1
    return syscall(SYS_wait, pid, store);
  80011e:	85aa                	mv	a1,a0
  800120:	450d                	li	a0,3
  800122:	bf5d                	j	8000d8 <syscall>

0000000000800124 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  800124:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  800126:	4579                	li	a0,30
  800128:	bf45                	j	8000d8 <syscall>

000000000080012a <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  80012a:	1141                	addi	sp,sp,-16
  80012c:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  80012e:	fe5ff0ef          	jal	800112 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800132:	00000517          	auipc	a0,0x0
  800136:	4e650513          	addi	a0,a0,1254 # 800618 <main+0xd2>
  80013a:	f6bff0ef          	jal	8000a4 <cprintf>
    while (1);
  80013e:	a001                	j	80013e <exit+0x14>

0000000000800140 <fork>:
}

int
fork(void) {
    return sys_fork();
  800140:	bfe1                	j	800118 <sys_fork>

0000000000800142 <wait>:
}

int
wait(void) {
    return sys_wait(0, NULL);
  800142:	4581                	li	a1,0
  800144:	4501                	li	a0,0
  800146:	bfd9                	j	80011c <sys_wait>

0000000000800148 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800148:	1141                	addi	sp,sp,-16
  80014a:	e406                	sd	ra,8(sp)
    int ret = main();
  80014c:	3fa000ef          	jal	800546 <main>
    exit(ret);
  800150:	fdbff0ef          	jal	80012a <exit>

0000000000800154 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800154:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800158:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  80015a:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80015e:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800160:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800164:	f022                	sd	s0,32(sp)
  800166:	ec26                	sd	s1,24(sp)
  800168:	e84a                	sd	s2,16(sp)
  80016a:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80016c:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  800170:	84aa                	mv	s1,a0
  800172:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  800174:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800176:	05067063          	bgeu	a2,a6,8001b6 <printnum+0x62>
  80017a:	e44e                	sd	s3,8(sp)
  80017c:	89be                	mv	s3,a5
        while (-- width > 0)
  80017e:	4785                	li	a5,1
  800180:	00e7d763          	bge	a5,a4,80018e <printnum+0x3a>
            putch(padc, putdat);
  800184:	85ca                	mv	a1,s2
  800186:	854e                	mv	a0,s3
        while (-- width > 0)
  800188:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80018a:	9482                	jalr	s1
        while (-- width > 0)
  80018c:	fc65                	bnez	s0,800184 <printnum+0x30>
  80018e:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800190:	1a02                	slli	s4,s4,0x20
  800192:	020a5a13          	srli	s4,s4,0x20
  800196:	00000797          	auipc	a5,0x0
  80019a:	49a78793          	addi	a5,a5,1178 # 800630 <main+0xea>
  80019e:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001a0:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001a2:	0007c503          	lbu	a0,0(a5)
}
  8001a6:	70a2                	ld	ra,40(sp)
  8001a8:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001aa:	85ca                	mv	a1,s2
  8001ac:	87a6                	mv	a5,s1
}
  8001ae:	6942                	ld	s2,16(sp)
  8001b0:	64e2                	ld	s1,24(sp)
  8001b2:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001b4:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001b6:	03065633          	divu	a2,a2,a6
  8001ba:	8722                	mv	a4,s0
  8001bc:	f99ff0ef          	jal	800154 <printnum>
  8001c0:	bfc1                	j	800190 <printnum+0x3c>

00000000008001c2 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001c2:	7119                	addi	sp,sp,-128
  8001c4:	f4a6                	sd	s1,104(sp)
  8001c6:	f0ca                	sd	s2,96(sp)
  8001c8:	ecce                	sd	s3,88(sp)
  8001ca:	e8d2                	sd	s4,80(sp)
  8001cc:	e4d6                	sd	s5,72(sp)
  8001ce:	e0da                	sd	s6,64(sp)
  8001d0:	f862                	sd	s8,48(sp)
  8001d2:	fc86                	sd	ra,120(sp)
  8001d4:	f8a2                	sd	s0,112(sp)
  8001d6:	fc5e                	sd	s7,56(sp)
  8001d8:	f466                	sd	s9,40(sp)
  8001da:	f06a                	sd	s10,32(sp)
  8001dc:	ec6e                	sd	s11,24(sp)
  8001de:	892a                	mv	s2,a0
  8001e0:	84ae                	mv	s1,a1
  8001e2:	8c32                	mv	s8,a2
  8001e4:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001e6:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  8001ea:	05500b13          	li	s6,85
  8001ee:	00000a97          	auipc	s5,0x0
  8001f2:	5baa8a93          	addi	s5,s5,1466 # 8007a8 <main+0x262>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001f6:	000c4503          	lbu	a0,0(s8)
  8001fa:	001c0413          	addi	s0,s8,1
  8001fe:	01350a63          	beq	a0,s3,800212 <vprintfmt+0x50>
            if (ch == '\0') {
  800202:	cd0d                	beqz	a0,80023c <vprintfmt+0x7a>
            putch(ch, putdat);
  800204:	85a6                	mv	a1,s1
  800206:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800208:	00044503          	lbu	a0,0(s0)
  80020c:	0405                	addi	s0,s0,1
  80020e:	ff351ae3          	bne	a0,s3,800202 <vprintfmt+0x40>
        width = precision = -1;
  800212:	5cfd                	li	s9,-1
  800214:	8d66                	mv	s10,s9
        char padc = ' ';
  800216:	02000d93          	li	s11,32
        lflag = altflag = 0;
  80021a:	4b81                	li	s7,0
  80021c:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  80021e:	00044683          	lbu	a3,0(s0)
  800222:	00140c13          	addi	s8,s0,1
  800226:	fdd6859b          	addiw	a1,a3,-35
  80022a:	0ff5f593          	zext.b	a1,a1
  80022e:	02bb6663          	bltu	s6,a1,80025a <vprintfmt+0x98>
  800232:	058a                	slli	a1,a1,0x2
  800234:	95d6                	add	a1,a1,s5
  800236:	4198                	lw	a4,0(a1)
  800238:	9756                	add	a4,a4,s5
  80023a:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80023c:	70e6                	ld	ra,120(sp)
  80023e:	7446                	ld	s0,112(sp)
  800240:	74a6                	ld	s1,104(sp)
  800242:	7906                	ld	s2,96(sp)
  800244:	69e6                	ld	s3,88(sp)
  800246:	6a46                	ld	s4,80(sp)
  800248:	6aa6                	ld	s5,72(sp)
  80024a:	6b06                	ld	s6,64(sp)
  80024c:	7be2                	ld	s7,56(sp)
  80024e:	7c42                	ld	s8,48(sp)
  800250:	7ca2                	ld	s9,40(sp)
  800252:	7d02                	ld	s10,32(sp)
  800254:	6de2                	ld	s11,24(sp)
  800256:	6109                	addi	sp,sp,128
  800258:	8082                	ret
            putch('%', putdat);
  80025a:	85a6                	mv	a1,s1
  80025c:	02500513          	li	a0,37
  800260:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800262:	fff44783          	lbu	a5,-1(s0)
  800266:	02500713          	li	a4,37
  80026a:	8c22                	mv	s8,s0
  80026c:	f8e785e3          	beq	a5,a4,8001f6 <vprintfmt+0x34>
  800270:	ffec4783          	lbu	a5,-2(s8)
  800274:	1c7d                	addi	s8,s8,-1
  800276:	fee79de3          	bne	a5,a4,800270 <vprintfmt+0xae>
  80027a:	bfb5                	j	8001f6 <vprintfmt+0x34>
                ch = *fmt;
  80027c:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800280:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  800282:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  800286:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  80028a:	8462                	mv	s0,s8
                ch = *fmt;
  80028c:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  80028e:	02e56463          	bltu	a0,a4,8002b6 <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  800292:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  800296:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  80029a:	0197073b          	addw	a4,a4,s9
  80029e:	0017171b          	slliw	a4,a4,0x1
  8002a2:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  8002a4:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  8002a8:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002aa:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  8002ae:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  8002b2:	feb570e3          	bgeu	a0,a1,800292 <vprintfmt+0xd0>
            if (width < 0)
  8002b6:	f60d54e3          	bgez	s10,80021e <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002ba:	8d66                	mv	s10,s9
  8002bc:	5cfd                	li	s9,-1
  8002be:	b785                	j	80021e <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002c0:	8db6                	mv	s11,a3
  8002c2:	8462                	mv	s0,s8
  8002c4:	bfa9                	j	80021e <vprintfmt+0x5c>
  8002c6:	8462                	mv	s0,s8
            altflag = 1;
  8002c8:	4b85                	li	s7,1
            goto reswitch;
  8002ca:	bf91                	j	80021e <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002cc:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002ce:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002d2:	00c7c463          	blt	a5,a2,8002da <vprintfmt+0x118>
    else if (lflag) {
  8002d6:	18060763          	beqz	a2,800464 <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  8002da:	000a3603          	ld	a2,0(s4)
  8002de:	46c1                	li	a3,16
  8002e0:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002e2:	000d879b          	sext.w	a5,s11
  8002e6:	876a                	mv	a4,s10
  8002e8:	85a6                	mv	a1,s1
  8002ea:	854a                	mv	a0,s2
  8002ec:	e69ff0ef          	jal	800154 <printnum>
            break;
  8002f0:	b719                	j	8001f6 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  8002f2:	000a2503          	lw	a0,0(s4)
  8002f6:	85a6                	mv	a1,s1
  8002f8:	0a21                	addi	s4,s4,8
  8002fa:	9902                	jalr	s2
            break;
  8002fc:	bded                	j	8001f6 <vprintfmt+0x34>
    if (lflag >= 2) {
  8002fe:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800300:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800304:	00c7c463          	blt	a5,a2,80030c <vprintfmt+0x14a>
    else if (lflag) {
  800308:	14060963          	beqz	a2,80045a <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  80030c:	000a3603          	ld	a2,0(s4)
  800310:	46a9                	li	a3,10
  800312:	8a3a                	mv	s4,a4
  800314:	b7f9                	j	8002e2 <vprintfmt+0x120>
            putch('0', putdat);
  800316:	85a6                	mv	a1,s1
  800318:	03000513          	li	a0,48
  80031c:	9902                	jalr	s2
            putch('x', putdat);
  80031e:	85a6                	mv	a1,s1
  800320:	07800513          	li	a0,120
  800324:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800326:	000a3603          	ld	a2,0(s4)
            goto number;
  80032a:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80032c:	0a21                	addi	s4,s4,8
            goto number;
  80032e:	bf55                	j	8002e2 <vprintfmt+0x120>
            putch(ch, putdat);
  800330:	85a6                	mv	a1,s1
  800332:	02500513          	li	a0,37
  800336:	9902                	jalr	s2
            break;
  800338:	bd7d                	j	8001f6 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  80033a:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80033e:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  800340:	0a21                	addi	s4,s4,8
            goto process_precision;
  800342:	bf95                	j	8002b6 <vprintfmt+0xf4>
    if (lflag >= 2) {
  800344:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800346:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80034a:	00c7c463          	blt	a5,a2,800352 <vprintfmt+0x190>
    else if (lflag) {
  80034e:	10060163          	beqz	a2,800450 <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  800352:	000a3603          	ld	a2,0(s4)
  800356:	46a1                	li	a3,8
  800358:	8a3a                	mv	s4,a4
  80035a:	b761                	j	8002e2 <vprintfmt+0x120>
            if (width < 0)
  80035c:	87ea                	mv	a5,s10
  80035e:	000d5363          	bgez	s10,800364 <vprintfmt+0x1a2>
  800362:	4781                	li	a5,0
  800364:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800368:	8462                	mv	s0,s8
            goto reswitch;
  80036a:	bd55                	j	80021e <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  80036c:	000a3703          	ld	a4,0(s4)
  800370:	12070b63          	beqz	a4,8004a6 <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  800374:	0da05563          	blez	s10,80043e <vprintfmt+0x27c>
  800378:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80037c:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  800380:	14fd9a63          	bne	s11,a5,8004d4 <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800384:	00074783          	lbu	a5,0(a4)
  800388:	0007851b          	sext.w	a0,a5
  80038c:	c785                	beqz	a5,8003b4 <vprintfmt+0x1f2>
  80038e:	5dfd                	li	s11,-1
  800390:	000cc563          	bltz	s9,80039a <vprintfmt+0x1d8>
  800394:	3cfd                	addiw	s9,s9,-1
  800396:	01bc8d63          	beq	s9,s11,8003b0 <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  80039a:	0c0b9a63          	bnez	s7,80046e <vprintfmt+0x2ac>
                    putch(ch, putdat);
  80039e:	85a6                	mv	a1,s1
  8003a0:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003a2:	00044783          	lbu	a5,0(s0)
  8003a6:	0405                	addi	s0,s0,1
  8003a8:	3d7d                	addiw	s10,s10,-1
  8003aa:	0007851b          	sext.w	a0,a5
  8003ae:	f3ed                	bnez	a5,800390 <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  8003b0:	01a05963          	blez	s10,8003c2 <vprintfmt+0x200>
                putch(' ', putdat);
  8003b4:	85a6                	mv	a1,s1
  8003b6:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003ba:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  8003bc:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003be:	fe0d1be3          	bnez	s10,8003b4 <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003c2:	0a21                	addi	s4,s4,8
  8003c4:	bd0d                	j	8001f6 <vprintfmt+0x34>
    if (lflag >= 2) {
  8003c6:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003c8:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003cc:	00c7c363          	blt	a5,a2,8003d2 <vprintfmt+0x210>
    else if (lflag) {
  8003d0:	c625                	beqz	a2,800438 <vprintfmt+0x276>
        return va_arg(*ap, long);
  8003d2:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003d6:	0a044f63          	bltz	s0,800494 <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  8003da:	8622                	mv	a2,s0
  8003dc:	8a5e                	mv	s4,s7
  8003de:	46a9                	li	a3,10
  8003e0:	b709                	j	8002e2 <vprintfmt+0x120>
            if (err < 0) {
  8003e2:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003e6:	4661                	li	a2,24
            if (err < 0) {
  8003e8:	41f7d71b          	sraiw	a4,a5,0x1f
  8003ec:	8fb9                	xor	a5,a5,a4
  8003ee:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003f2:	02d64663          	blt	a2,a3,80041e <vprintfmt+0x25c>
  8003f6:	00000797          	auipc	a5,0x0
  8003fa:	50a78793          	addi	a5,a5,1290 # 800900 <error_string>
  8003fe:	00369713          	slli	a4,a3,0x3
  800402:	97ba                	add	a5,a5,a4
  800404:	639c                	ld	a5,0(a5)
  800406:	cf81                	beqz	a5,80041e <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  800408:	86be                	mv	a3,a5
  80040a:	00000617          	auipc	a2,0x0
  80040e:	25660613          	addi	a2,a2,598 # 800660 <main+0x11a>
  800412:	85a6                	mv	a1,s1
  800414:	854a                	mv	a0,s2
  800416:	0f4000ef          	jal	80050a <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  80041a:	0a21                	addi	s4,s4,8
  80041c:	bbe9                	j	8001f6 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  80041e:	00000617          	auipc	a2,0x0
  800422:	23260613          	addi	a2,a2,562 # 800650 <main+0x10a>
  800426:	85a6                	mv	a1,s1
  800428:	854a                	mv	a0,s2
  80042a:	0e0000ef          	jal	80050a <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  80042e:	0a21                	addi	s4,s4,8
  800430:	b3d9                	j	8001f6 <vprintfmt+0x34>
            lflag ++;
  800432:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800434:	8462                	mv	s0,s8
            goto reswitch;
  800436:	b3e5                	j	80021e <vprintfmt+0x5c>
        return va_arg(*ap, int);
  800438:	000a2403          	lw	s0,0(s4)
  80043c:	bf69                	j	8003d6 <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80043e:	00074783          	lbu	a5,0(a4)
  800442:	0007851b          	sext.w	a0,a5
  800446:	dfb5                	beqz	a5,8003c2 <vprintfmt+0x200>
  800448:	00170413          	addi	s0,a4,1
  80044c:	5dfd                	li	s11,-1
  80044e:	b789                	j	800390 <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  800450:	000a6603          	lwu	a2,0(s4)
  800454:	46a1                	li	a3,8
  800456:	8a3a                	mv	s4,a4
  800458:	b569                	j	8002e2 <vprintfmt+0x120>
  80045a:	000a6603          	lwu	a2,0(s4)
  80045e:	46a9                	li	a3,10
  800460:	8a3a                	mv	s4,a4
  800462:	b541                	j	8002e2 <vprintfmt+0x120>
  800464:	000a6603          	lwu	a2,0(s4)
  800468:	46c1                	li	a3,16
  80046a:	8a3a                	mv	s4,a4
  80046c:	bd9d                	j	8002e2 <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  80046e:	3781                	addiw	a5,a5,-32
  800470:	05e00713          	li	a4,94
  800474:	f2f775e3          	bgeu	a4,a5,80039e <vprintfmt+0x1dc>
                    putch('?', putdat);
  800478:	03f00513          	li	a0,63
  80047c:	85a6                	mv	a1,s1
  80047e:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800480:	00044783          	lbu	a5,0(s0)
  800484:	0405                	addi	s0,s0,1
  800486:	3d7d                	addiw	s10,s10,-1
  800488:	0007851b          	sext.w	a0,a5
  80048c:	d395                	beqz	a5,8003b0 <vprintfmt+0x1ee>
  80048e:	f00cd3e3          	bgez	s9,800394 <vprintfmt+0x1d2>
  800492:	bff1                	j	80046e <vprintfmt+0x2ac>
                putch('-', putdat);
  800494:	85a6                	mv	a1,s1
  800496:	02d00513          	li	a0,45
  80049a:	9902                	jalr	s2
                num = -(long long)num;
  80049c:	40800633          	neg	a2,s0
  8004a0:	8a5e                	mv	s4,s7
  8004a2:	46a9                	li	a3,10
  8004a4:	bd3d                	j	8002e2 <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  8004a6:	01a05663          	blez	s10,8004b2 <vprintfmt+0x2f0>
  8004aa:	02d00793          	li	a5,45
  8004ae:	00fd9b63          	bne	s11,a5,8004c4 <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004b2:	02800793          	li	a5,40
  8004b6:	853e                	mv	a0,a5
  8004b8:	00000417          	auipc	s0,0x0
  8004bc:	19140413          	addi	s0,s0,401 # 800649 <main+0x103>
  8004c0:	5dfd                	li	s11,-1
  8004c2:	b5f9                	j	800390 <vprintfmt+0x1ce>
  8004c4:	00000417          	auipc	s0,0x0
  8004c8:	18540413          	addi	s0,s0,389 # 800649 <main+0x103>
                p = "(null)";
  8004cc:	00000717          	auipc	a4,0x0
  8004d0:	17c70713          	addi	a4,a4,380 # 800648 <main+0x102>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004d4:	853a                	mv	a0,a4
  8004d6:	85e6                	mv	a1,s9
  8004d8:	e43a                	sd	a4,8(sp)
  8004da:	050000ef          	jal	80052a <strnlen>
  8004de:	40ad0d3b          	subw	s10,s10,a0
  8004e2:	6722                	ld	a4,8(sp)
  8004e4:	01a05b63          	blez	s10,8004fa <vprintfmt+0x338>
                    putch(padc, putdat);
  8004e8:	2d81                	sext.w	s11,s11
  8004ea:	85a6                	mv	a1,s1
  8004ec:	856e                	mv	a0,s11
  8004ee:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004f0:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  8004f2:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004f4:	6722                	ld	a4,8(sp)
  8004f6:	fe0d1ae3          	bnez	s10,8004ea <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004fa:	00074783          	lbu	a5,0(a4)
  8004fe:	0007851b          	sext.w	a0,a5
  800502:	ec0780e3          	beqz	a5,8003c2 <vprintfmt+0x200>
  800506:	5dfd                	li	s11,-1
  800508:	b561                	j	800390 <vprintfmt+0x1ce>

000000000080050a <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80050a:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80050c:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800510:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800512:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800514:	ec06                	sd	ra,24(sp)
  800516:	f83a                	sd	a4,48(sp)
  800518:	fc3e                	sd	a5,56(sp)
  80051a:	e0c2                	sd	a6,64(sp)
  80051c:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80051e:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800520:	ca3ff0ef          	jal	8001c2 <vprintfmt>
}
  800524:	60e2                	ld	ra,24(sp)
  800526:	6161                	addi	sp,sp,80
  800528:	8082                	ret

000000000080052a <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80052a:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80052c:	e589                	bnez	a1,800536 <strnlen+0xc>
  80052e:	a811                	j	800542 <strnlen+0x18>
        cnt ++;
  800530:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800532:	00f58863          	beq	a1,a5,800542 <strnlen+0x18>
  800536:	00f50733          	add	a4,a0,a5
  80053a:	00074703          	lbu	a4,0(a4)
  80053e:	fb6d                	bnez	a4,800530 <strnlen+0x6>
  800540:	85be                	mv	a1,a5
    }
    return cnt;
}
  800542:	852e                	mv	a0,a1
  800544:	8082                	ret

0000000000800546 <main>:
#include <stdio.h>

const int max_child = 32;

int
main(void) {
  800546:	1101                	addi	sp,sp,-32
  800548:	e822                	sd	s0,16(sp)
  80054a:	e426                	sd	s1,8(sp)
  80054c:	ec06                	sd	ra,24(sp)
    int n, pid;
    for (n = 0; n < max_child; n ++) {
  80054e:	4401                	li	s0,0
  800550:	02000493          	li	s1,32
        if ((pid = fork()) == 0) {
  800554:	bedff0ef          	jal	800140 <fork>
  800558:	c915                	beqz	a0,80058c <main+0x46>
            cprintf("I am child %d\n", n);
            exit(0);
        }
        assert(pid > 0);
  80055a:	04a05e63          	blez	a0,8005b6 <main+0x70>
    for (n = 0; n < max_child; n ++) {
  80055e:	2405                	addiw	s0,s0,1
  800560:	fe941ae3          	bne	s0,s1,800554 <main+0xe>
    if (n > max_child) {
        panic("fork claimed to work %d times!\n", n);
    }

    for (; n > 0; n --) {
        if (wait() != 0) {
  800564:	bdfff0ef          	jal	800142 <wait>
  800568:	ed05                	bnez	a0,8005a0 <main+0x5a>
    for (; n > 0; n --) {
  80056a:	347d                	addiw	s0,s0,-1
  80056c:	fc65                	bnez	s0,800564 <main+0x1e>
            panic("wait stopped early\n");
        }
    }

    if (wait() == 0) {
  80056e:	bd5ff0ef          	jal	800142 <wait>
  800572:	c12d                	beqz	a0,8005d4 <main+0x8e>
        panic("wait got too many\n");
    }

    cprintf("forktest pass.\n");
  800574:	00000517          	auipc	a0,0x0
  800578:	22450513          	addi	a0,a0,548 # 800798 <main+0x252>
  80057c:	b29ff0ef          	jal	8000a4 <cprintf>
    return 0;
}
  800580:	60e2                	ld	ra,24(sp)
  800582:	6442                	ld	s0,16(sp)
  800584:	64a2                	ld	s1,8(sp)
  800586:	4501                	li	a0,0
  800588:	6105                	addi	sp,sp,32
  80058a:	8082                	ret
            cprintf("I am child %d\n", n);
  80058c:	85a2                	mv	a1,s0
  80058e:	00000517          	auipc	a0,0x0
  800592:	19a50513          	addi	a0,a0,410 # 800728 <main+0x1e2>
  800596:	b0fff0ef          	jal	8000a4 <cprintf>
            exit(0);
  80059a:	4501                	li	a0,0
  80059c:	b8fff0ef          	jal	80012a <exit>
            panic("wait stopped early\n");
  8005a0:	00000617          	auipc	a2,0x0
  8005a4:	1c860613          	addi	a2,a2,456 # 800768 <main+0x222>
  8005a8:	45dd                	li	a1,23
  8005aa:	00000517          	auipc	a0,0x0
  8005ae:	1ae50513          	addi	a0,a0,430 # 800758 <main+0x212>
  8005b2:	a75ff0ef          	jal	800026 <__panic>
        assert(pid > 0);
  8005b6:	00000697          	auipc	a3,0x0
  8005ba:	18268693          	addi	a3,a3,386 # 800738 <main+0x1f2>
  8005be:	00000617          	auipc	a2,0x0
  8005c2:	18260613          	addi	a2,a2,386 # 800740 <main+0x1fa>
  8005c6:	45b9                	li	a1,14
  8005c8:	00000517          	auipc	a0,0x0
  8005cc:	19050513          	addi	a0,a0,400 # 800758 <main+0x212>
  8005d0:	a57ff0ef          	jal	800026 <__panic>
        panic("wait got too many\n");
  8005d4:	00000617          	auipc	a2,0x0
  8005d8:	1ac60613          	addi	a2,a2,428 # 800780 <main+0x23a>
  8005dc:	45f1                	li	a1,28
  8005de:	00000517          	auipc	a0,0x0
  8005e2:	17a50513          	addi	a0,a0,378 # 800758 <main+0x212>
  8005e6:	a41ff0ef          	jal	800026 <__panic>
