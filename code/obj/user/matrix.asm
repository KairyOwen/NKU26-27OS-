
obj/__user_matrix.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	13c000ef          	jal	80015c <umain>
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
  800034:	78050513          	addi	a0,a0,1920 # 8007b0 <main+0xc6>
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
  80005c:	77850513          	addi	a0,a0,1912 # 8007d0 <main+0xe6>
  800060:	044000ef          	jal	8000a4 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800064:	5559                	li	a0,-10
  800066:	0d2000ef          	jal	800138 <exit>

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
  800072:	0c0000ef          	jal	800132 <sys_putc>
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
  800098:	13e000ef          	jal	8001d6 <vprintfmt>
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
  8000cc:	10a000ef          	jal	8001d6 <vprintfmt>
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

0000000000800124 <sys_yield>:
}

int
sys_yield(void) {
    return syscall(SYS_yield);
  800124:	4529                	li	a0,10
  800126:	bf4d                	j	8000d8 <syscall>

0000000000800128 <sys_kill>:
}

int
sys_kill(int64_t pid) {
  800128:	85aa                	mv	a1,a0
    return syscall(SYS_kill, pid);
  80012a:	4531                	li	a0,12
  80012c:	b775                	j	8000d8 <syscall>

000000000080012e <sys_getpid>:
}

int
sys_getpid(void) {
    return syscall(SYS_getpid);
  80012e:	4549                	li	a0,18
  800130:	b765                	j	8000d8 <syscall>

0000000000800132 <sys_putc>:
}

int
sys_putc(int64_t c) {
  800132:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  800134:	4579                	li	a0,30
  800136:	b74d                	j	8000d8 <syscall>

0000000000800138 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800138:	1141                	addi	sp,sp,-16
  80013a:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  80013c:	fd7ff0ef          	jal	800112 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800140:	00000517          	auipc	a0,0x0
  800144:	69850513          	addi	a0,a0,1688 # 8007d8 <main+0xee>
  800148:	f5dff0ef          	jal	8000a4 <cprintf>
    while (1);
  80014c:	a001                	j	80014c <exit+0x14>

000000000080014e <fork>:
}

int
fork(void) {
    return sys_fork();
  80014e:	b7e9                	j	800118 <sys_fork>

0000000000800150 <wait>:
}

int
wait(void) {
    return sys_wait(0, NULL);
  800150:	4581                	li	a1,0
  800152:	4501                	li	a0,0
  800154:	b7e1                	j	80011c <sys_wait>

0000000000800156 <yield>:
    return sys_wait(pid, store);
}

void
yield(void) {
    sys_yield();
  800156:	b7f9                	j	800124 <sys_yield>

0000000000800158 <kill>:
}

int
kill(int pid) {
    return sys_kill(pid);
  800158:	bfc1                	j	800128 <sys_kill>

000000000080015a <getpid>:
}

int
getpid(void) {
    return sys_getpid();
  80015a:	bfd1                	j	80012e <sys_getpid>

000000000080015c <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  80015c:	1141                	addi	sp,sp,-16
  80015e:	e406                	sd	ra,8(sp)
    int ret = main();
  800160:	58a000ef          	jal	8006ea <main>
    exit(ret);
  800164:	fd5ff0ef          	jal	800138 <exit>

0000000000800168 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800168:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80016c:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  80016e:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800172:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800174:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800178:	f022                	sd	s0,32(sp)
  80017a:	ec26                	sd	s1,24(sp)
  80017c:	e84a                	sd	s2,16(sp)
  80017e:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800180:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  800184:	84aa                	mv	s1,a0
  800186:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  800188:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80018a:	05067063          	bgeu	a2,a6,8001ca <printnum+0x62>
  80018e:	e44e                	sd	s3,8(sp)
  800190:	89be                	mv	s3,a5
        while (-- width > 0)
  800192:	4785                	li	a5,1
  800194:	00e7d763          	bge	a5,a4,8001a2 <printnum+0x3a>
            putch(padc, putdat);
  800198:	85ca                	mv	a1,s2
  80019a:	854e                	mv	a0,s3
        while (-- width > 0)
  80019c:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80019e:	9482                	jalr	s1
        while (-- width > 0)
  8001a0:	fc65                	bnez	s0,800198 <printnum+0x30>
  8001a2:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001a4:	1a02                	slli	s4,s4,0x20
  8001a6:	020a5a13          	srli	s4,s4,0x20
  8001aa:	00000797          	auipc	a5,0x0
  8001ae:	64678793          	addi	a5,a5,1606 # 8007f0 <main+0x106>
  8001b2:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001b4:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001b6:	0007c503          	lbu	a0,0(a5)
}
  8001ba:	70a2                	ld	ra,40(sp)
  8001bc:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001be:	85ca                	mv	a1,s2
  8001c0:	87a6                	mv	a5,s1
}
  8001c2:	6942                	ld	s2,16(sp)
  8001c4:	64e2                	ld	s1,24(sp)
  8001c6:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001c8:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001ca:	03065633          	divu	a2,a2,a6
  8001ce:	8722                	mv	a4,s0
  8001d0:	f99ff0ef          	jal	800168 <printnum>
  8001d4:	bfc1                	j	8001a4 <printnum+0x3c>

00000000008001d6 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001d6:	7119                	addi	sp,sp,-128
  8001d8:	f4a6                	sd	s1,104(sp)
  8001da:	f0ca                	sd	s2,96(sp)
  8001dc:	ecce                	sd	s3,88(sp)
  8001de:	e8d2                	sd	s4,80(sp)
  8001e0:	e4d6                	sd	s5,72(sp)
  8001e2:	e0da                	sd	s6,64(sp)
  8001e4:	f862                	sd	s8,48(sp)
  8001e6:	fc86                	sd	ra,120(sp)
  8001e8:	f8a2                	sd	s0,112(sp)
  8001ea:	fc5e                	sd	s7,56(sp)
  8001ec:	f466                	sd	s9,40(sp)
  8001ee:	f06a                	sd	s10,32(sp)
  8001f0:	ec6e                	sd	s11,24(sp)
  8001f2:	892a                	mv	s2,a0
  8001f4:	84ae                	mv	s1,a1
  8001f6:	8c32                	mv	s8,a2
  8001f8:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001fa:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  8001fe:	05500b13          	li	s6,85
  800202:	00000a97          	auipc	s5,0x0
  800206:	766a8a93          	addi	s5,s5,1894 # 800968 <main+0x27e>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80020a:	000c4503          	lbu	a0,0(s8)
  80020e:	001c0413          	addi	s0,s8,1
  800212:	01350a63          	beq	a0,s3,800226 <vprintfmt+0x50>
            if (ch == '\0') {
  800216:	cd0d                	beqz	a0,800250 <vprintfmt+0x7a>
            putch(ch, putdat);
  800218:	85a6                	mv	a1,s1
  80021a:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80021c:	00044503          	lbu	a0,0(s0)
  800220:	0405                	addi	s0,s0,1
  800222:	ff351ae3          	bne	a0,s3,800216 <vprintfmt+0x40>
        width = precision = -1;
  800226:	5cfd                	li	s9,-1
  800228:	8d66                	mv	s10,s9
        char padc = ' ';
  80022a:	02000d93          	li	s11,32
        lflag = altflag = 0;
  80022e:	4b81                	li	s7,0
  800230:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  800232:	00044683          	lbu	a3,0(s0)
  800236:	00140c13          	addi	s8,s0,1
  80023a:	fdd6859b          	addiw	a1,a3,-35
  80023e:	0ff5f593          	zext.b	a1,a1
  800242:	02bb6663          	bltu	s6,a1,80026e <vprintfmt+0x98>
  800246:	058a                	slli	a1,a1,0x2
  800248:	95d6                	add	a1,a1,s5
  80024a:	4198                	lw	a4,0(a1)
  80024c:	9756                	add	a4,a4,s5
  80024e:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800250:	70e6                	ld	ra,120(sp)
  800252:	7446                	ld	s0,112(sp)
  800254:	74a6                	ld	s1,104(sp)
  800256:	7906                	ld	s2,96(sp)
  800258:	69e6                	ld	s3,88(sp)
  80025a:	6a46                	ld	s4,80(sp)
  80025c:	6aa6                	ld	s5,72(sp)
  80025e:	6b06                	ld	s6,64(sp)
  800260:	7be2                	ld	s7,56(sp)
  800262:	7c42                	ld	s8,48(sp)
  800264:	7ca2                	ld	s9,40(sp)
  800266:	7d02                	ld	s10,32(sp)
  800268:	6de2                	ld	s11,24(sp)
  80026a:	6109                	addi	sp,sp,128
  80026c:	8082                	ret
            putch('%', putdat);
  80026e:	85a6                	mv	a1,s1
  800270:	02500513          	li	a0,37
  800274:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800276:	fff44783          	lbu	a5,-1(s0)
  80027a:	02500713          	li	a4,37
  80027e:	8c22                	mv	s8,s0
  800280:	f8e785e3          	beq	a5,a4,80020a <vprintfmt+0x34>
  800284:	ffec4783          	lbu	a5,-2(s8)
  800288:	1c7d                	addi	s8,s8,-1
  80028a:	fee79de3          	bne	a5,a4,800284 <vprintfmt+0xae>
  80028e:	bfb5                	j	80020a <vprintfmt+0x34>
                ch = *fmt;
  800290:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800294:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  800296:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  80029a:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  80029e:	8462                	mv	s0,s8
                ch = *fmt;
  8002a0:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  8002a2:	02e56463          	bltu	a0,a4,8002ca <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  8002a6:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  8002aa:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  8002ae:	0197073b          	addw	a4,a4,s9
  8002b2:	0017171b          	slliw	a4,a4,0x1
  8002b6:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  8002b8:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  8002bc:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002be:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  8002c2:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  8002c6:	feb570e3          	bgeu	a0,a1,8002a6 <vprintfmt+0xd0>
            if (width < 0)
  8002ca:	f60d54e3          	bgez	s10,800232 <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002ce:	8d66                	mv	s10,s9
  8002d0:	5cfd                	li	s9,-1
  8002d2:	b785                	j	800232 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002d4:	8db6                	mv	s11,a3
  8002d6:	8462                	mv	s0,s8
  8002d8:	bfa9                	j	800232 <vprintfmt+0x5c>
  8002da:	8462                	mv	s0,s8
            altflag = 1;
  8002dc:	4b85                	li	s7,1
            goto reswitch;
  8002de:	bf91                	j	800232 <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002e0:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002e2:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002e6:	00c7c463          	blt	a5,a2,8002ee <vprintfmt+0x118>
    else if (lflag) {
  8002ea:	18060763          	beqz	a2,800478 <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  8002ee:	000a3603          	ld	a2,0(s4)
  8002f2:	46c1                	li	a3,16
  8002f4:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002f6:	000d879b          	sext.w	a5,s11
  8002fa:	876a                	mv	a4,s10
  8002fc:	85a6                	mv	a1,s1
  8002fe:	854a                	mv	a0,s2
  800300:	e69ff0ef          	jal	800168 <printnum>
            break;
  800304:	b719                	j	80020a <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800306:	000a2503          	lw	a0,0(s4)
  80030a:	85a6                	mv	a1,s1
  80030c:	0a21                	addi	s4,s4,8
  80030e:	9902                	jalr	s2
            break;
  800310:	bded                	j	80020a <vprintfmt+0x34>
    if (lflag >= 2) {
  800312:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800314:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800318:	00c7c463          	blt	a5,a2,800320 <vprintfmt+0x14a>
    else if (lflag) {
  80031c:	14060963          	beqz	a2,80046e <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  800320:	000a3603          	ld	a2,0(s4)
  800324:	46a9                	li	a3,10
  800326:	8a3a                	mv	s4,a4
  800328:	b7f9                	j	8002f6 <vprintfmt+0x120>
            putch('0', putdat);
  80032a:	85a6                	mv	a1,s1
  80032c:	03000513          	li	a0,48
  800330:	9902                	jalr	s2
            putch('x', putdat);
  800332:	85a6                	mv	a1,s1
  800334:	07800513          	li	a0,120
  800338:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80033a:	000a3603          	ld	a2,0(s4)
            goto number;
  80033e:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800340:	0a21                	addi	s4,s4,8
            goto number;
  800342:	bf55                	j	8002f6 <vprintfmt+0x120>
            putch(ch, putdat);
  800344:	85a6                	mv	a1,s1
  800346:	02500513          	li	a0,37
  80034a:	9902                	jalr	s2
            break;
  80034c:	bd7d                	j	80020a <vprintfmt+0x34>
            precision = va_arg(ap, int);
  80034e:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800352:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  800354:	0a21                	addi	s4,s4,8
            goto process_precision;
  800356:	bf95                	j	8002ca <vprintfmt+0xf4>
    if (lflag >= 2) {
  800358:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80035a:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80035e:	00c7c463          	blt	a5,a2,800366 <vprintfmt+0x190>
    else if (lflag) {
  800362:	10060163          	beqz	a2,800464 <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  800366:	000a3603          	ld	a2,0(s4)
  80036a:	46a1                	li	a3,8
  80036c:	8a3a                	mv	s4,a4
  80036e:	b761                	j	8002f6 <vprintfmt+0x120>
            if (width < 0)
  800370:	87ea                	mv	a5,s10
  800372:	000d5363          	bgez	s10,800378 <vprintfmt+0x1a2>
  800376:	4781                	li	a5,0
  800378:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  80037c:	8462                	mv	s0,s8
            goto reswitch;
  80037e:	bd55                	j	800232 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  800380:	000a3703          	ld	a4,0(s4)
  800384:	12070b63          	beqz	a4,8004ba <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  800388:	0da05563          	blez	s10,800452 <vprintfmt+0x27c>
  80038c:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800390:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  800394:	14fd9a63          	bne	s11,a5,8004e8 <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800398:	00074783          	lbu	a5,0(a4)
  80039c:	0007851b          	sext.w	a0,a5
  8003a0:	c785                	beqz	a5,8003c8 <vprintfmt+0x1f2>
  8003a2:	5dfd                	li	s11,-1
  8003a4:	000cc563          	bltz	s9,8003ae <vprintfmt+0x1d8>
  8003a8:	3cfd                	addiw	s9,s9,-1
  8003aa:	01bc8d63          	beq	s9,s11,8003c4 <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  8003ae:	0c0b9a63          	bnez	s7,800482 <vprintfmt+0x2ac>
                    putch(ch, putdat);
  8003b2:	85a6                	mv	a1,s1
  8003b4:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b6:	00044783          	lbu	a5,0(s0)
  8003ba:	0405                	addi	s0,s0,1
  8003bc:	3d7d                	addiw	s10,s10,-1
  8003be:	0007851b          	sext.w	a0,a5
  8003c2:	f3ed                	bnez	a5,8003a4 <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  8003c4:	01a05963          	blez	s10,8003d6 <vprintfmt+0x200>
                putch(' ', putdat);
  8003c8:	85a6                	mv	a1,s1
  8003ca:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003ce:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  8003d0:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003d2:	fe0d1be3          	bnez	s10,8003c8 <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003d6:	0a21                	addi	s4,s4,8
  8003d8:	bd0d                	j	80020a <vprintfmt+0x34>
    if (lflag >= 2) {
  8003da:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003dc:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003e0:	00c7c363          	blt	a5,a2,8003e6 <vprintfmt+0x210>
    else if (lflag) {
  8003e4:	c625                	beqz	a2,80044c <vprintfmt+0x276>
        return va_arg(*ap, long);
  8003e6:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003ea:	0a044f63          	bltz	s0,8004a8 <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  8003ee:	8622                	mv	a2,s0
  8003f0:	8a5e                	mv	s4,s7
  8003f2:	46a9                	li	a3,10
  8003f4:	b709                	j	8002f6 <vprintfmt+0x120>
            if (err < 0) {
  8003f6:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003fa:	4661                	li	a2,24
            if (err < 0) {
  8003fc:	41f7d71b          	sraiw	a4,a5,0x1f
  800400:	8fb9                	xor	a5,a5,a4
  800402:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800406:	02d64663          	blt	a2,a3,800432 <vprintfmt+0x25c>
  80040a:	00000797          	auipc	a5,0x0
  80040e:	6b678793          	addi	a5,a5,1718 # 800ac0 <error_string>
  800412:	00369713          	slli	a4,a3,0x3
  800416:	97ba                	add	a5,a5,a4
  800418:	639c                	ld	a5,0(a5)
  80041a:	cf81                	beqz	a5,800432 <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  80041c:	86be                	mv	a3,a5
  80041e:	00000617          	auipc	a2,0x0
  800422:	40260613          	addi	a2,a2,1026 # 800820 <main+0x136>
  800426:	85a6                	mv	a1,s1
  800428:	854a                	mv	a0,s2
  80042a:	0f4000ef          	jal	80051e <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  80042e:	0a21                	addi	s4,s4,8
  800430:	bbe9                	j	80020a <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  800432:	00000617          	auipc	a2,0x0
  800436:	3de60613          	addi	a2,a2,990 # 800810 <main+0x126>
  80043a:	85a6                	mv	a1,s1
  80043c:	854a                	mv	a0,s2
  80043e:	0e0000ef          	jal	80051e <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  800442:	0a21                	addi	s4,s4,8
  800444:	b3d9                	j	80020a <vprintfmt+0x34>
            lflag ++;
  800446:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800448:	8462                	mv	s0,s8
            goto reswitch;
  80044a:	b3e5                	j	800232 <vprintfmt+0x5c>
        return va_arg(*ap, int);
  80044c:	000a2403          	lw	s0,0(s4)
  800450:	bf69                	j	8003ea <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800452:	00074783          	lbu	a5,0(a4)
  800456:	0007851b          	sext.w	a0,a5
  80045a:	dfb5                	beqz	a5,8003d6 <vprintfmt+0x200>
  80045c:	00170413          	addi	s0,a4,1
  800460:	5dfd                	li	s11,-1
  800462:	b789                	j	8003a4 <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  800464:	000a6603          	lwu	a2,0(s4)
  800468:	46a1                	li	a3,8
  80046a:	8a3a                	mv	s4,a4
  80046c:	b569                	j	8002f6 <vprintfmt+0x120>
  80046e:	000a6603          	lwu	a2,0(s4)
  800472:	46a9                	li	a3,10
  800474:	8a3a                	mv	s4,a4
  800476:	b541                	j	8002f6 <vprintfmt+0x120>
  800478:	000a6603          	lwu	a2,0(s4)
  80047c:	46c1                	li	a3,16
  80047e:	8a3a                	mv	s4,a4
  800480:	bd9d                	j	8002f6 <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  800482:	3781                	addiw	a5,a5,-32
  800484:	05e00713          	li	a4,94
  800488:	f2f775e3          	bgeu	a4,a5,8003b2 <vprintfmt+0x1dc>
                    putch('?', putdat);
  80048c:	03f00513          	li	a0,63
  800490:	85a6                	mv	a1,s1
  800492:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800494:	00044783          	lbu	a5,0(s0)
  800498:	0405                	addi	s0,s0,1
  80049a:	3d7d                	addiw	s10,s10,-1
  80049c:	0007851b          	sext.w	a0,a5
  8004a0:	d395                	beqz	a5,8003c4 <vprintfmt+0x1ee>
  8004a2:	f00cd3e3          	bgez	s9,8003a8 <vprintfmt+0x1d2>
  8004a6:	bff1                	j	800482 <vprintfmt+0x2ac>
                putch('-', putdat);
  8004a8:	85a6                	mv	a1,s1
  8004aa:	02d00513          	li	a0,45
  8004ae:	9902                	jalr	s2
                num = -(long long)num;
  8004b0:	40800633          	neg	a2,s0
  8004b4:	8a5e                	mv	s4,s7
  8004b6:	46a9                	li	a3,10
  8004b8:	bd3d                	j	8002f6 <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  8004ba:	01a05663          	blez	s10,8004c6 <vprintfmt+0x2f0>
  8004be:	02d00793          	li	a5,45
  8004c2:	00fd9b63          	bne	s11,a5,8004d8 <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004c6:	02800793          	li	a5,40
  8004ca:	853e                	mv	a0,a5
  8004cc:	00000417          	auipc	s0,0x0
  8004d0:	33d40413          	addi	s0,s0,829 # 800809 <main+0x11f>
  8004d4:	5dfd                	li	s11,-1
  8004d6:	b5f9                	j	8003a4 <vprintfmt+0x1ce>
  8004d8:	00000417          	auipc	s0,0x0
  8004dc:	33140413          	addi	s0,s0,817 # 800809 <main+0x11f>
                p = "(null)";
  8004e0:	00000717          	auipc	a4,0x0
  8004e4:	32870713          	addi	a4,a4,808 # 800808 <main+0x11e>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e8:	853a                	mv	a0,a4
  8004ea:	85e6                	mv	a1,s9
  8004ec:	e43a                	sd	a4,8(sp)
  8004ee:	0a8000ef          	jal	800596 <strnlen>
  8004f2:	40ad0d3b          	subw	s10,s10,a0
  8004f6:	6722                	ld	a4,8(sp)
  8004f8:	01a05b63          	blez	s10,80050e <vprintfmt+0x338>
                    putch(padc, putdat);
  8004fc:	2d81                	sext.w	s11,s11
  8004fe:	85a6                	mv	a1,s1
  800500:	856e                	mv	a0,s11
  800502:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  800504:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  800506:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800508:	6722                	ld	a4,8(sp)
  80050a:	fe0d1ae3          	bnez	s10,8004fe <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80050e:	00074783          	lbu	a5,0(a4)
  800512:	0007851b          	sext.w	a0,a5
  800516:	ec0780e3          	beqz	a5,8003d6 <vprintfmt+0x200>
  80051a:	5dfd                	li	s11,-1
  80051c:	b561                	j	8003a4 <vprintfmt+0x1ce>

000000000080051e <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80051e:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800520:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800524:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800526:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800528:	ec06                	sd	ra,24(sp)
  80052a:	f83a                	sd	a4,48(sp)
  80052c:	fc3e                	sd	a5,56(sp)
  80052e:	e0c2                	sd	a6,64(sp)
  800530:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800532:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800534:	ca3ff0ef          	jal	8001d6 <vprintfmt>
}
  800538:	60e2                	ld	ra,24(sp)
  80053a:	6161                	addi	sp,sp,80
  80053c:	8082                	ret

000000000080053e <rand>:
 *
 * The rand() function return a value in the range [0, RAND_MAX].
 * */
int
rand(void) {
    next = (next * 0x5DEECE66DLL + 0xBLL) & ((1LL << 48) - 1);
  80053e:	00001697          	auipc	a3,0x1
  800542:	ac268693          	addi	a3,a3,-1342 # 801000 <next>
  800546:	002ef7b7          	lui	a5,0x2ef
  80054a:	6298                	ld	a4,0(a3)
  80054c:	76778793          	addi	a5,a5,1895 # 2ef767 <_start-0x5108b9>
  800550:	07b6                	slli	a5,a5,0xd
  800552:	66d78793          	addi	a5,a5,1645
  800556:	02f70733          	mul	a4,a4,a5
    unsigned long long result = (next >> 12);
    return (int)do_div(result, RAND_MAX + 1);
  80055a:	4785                	li	a5,1
  80055c:	1786                	slli	a5,a5,0x21
  80055e:	0795                	addi	a5,a5,5
    next = (next * 0x5DEECE66DLL + 0xBLL) & ((1LL << 48) - 1);
  800560:	072d                	addi	a4,a4,11
  800562:	0742                	slli	a4,a4,0x10
  800564:	8341                	srli	a4,a4,0x10
    unsigned long long result = (next >> 12);
  800566:	00c75513          	srli	a0,a4,0xc
    return (int)do_div(result, RAND_MAX + 1);
  80056a:	02f537b3          	mulhu	a5,a0,a5
    next = (next * 0x5DEECE66DLL + 0xBLL) & ((1LL << 48) - 1);
  80056e:	e298                	sd	a4,0(a3)
    return (int)do_div(result, RAND_MAX + 1);
  800570:	40f50733          	sub	a4,a0,a5
  800574:	8305                	srli	a4,a4,0x1
  800576:	97ba                	add	a5,a5,a4
  800578:	83f9                	srli	a5,a5,0x1e
  80057a:	01f79713          	slli	a4,a5,0x1f
  80057e:	40f707b3          	sub	a5,a4,a5
  800582:	8d1d                	sub	a0,a0,a5
}
  800584:	2505                	addiw	a0,a0,1
  800586:	8082                	ret

0000000000800588 <srand>:
 * srand - seed the random number generator with the given number
 * @seed:   the required seed number
 * */
void
srand(unsigned int seed) {
    next = seed;
  800588:	1502                	slli	a0,a0,0x20
  80058a:	9101                	srli	a0,a0,0x20
  80058c:	00001797          	auipc	a5,0x1
  800590:	a6a7ba23          	sd	a0,-1420(a5) # 801000 <next>
}
  800594:	8082                	ret

0000000000800596 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800596:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800598:	e589                	bnez	a1,8005a2 <strnlen+0xc>
  80059a:	a811                	j	8005ae <strnlen+0x18>
        cnt ++;
  80059c:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  80059e:	00f58863          	beq	a1,a5,8005ae <strnlen+0x18>
  8005a2:	00f50733          	add	a4,a0,a5
  8005a6:	00074703          	lbu	a4,0(a4)
  8005aa:	fb6d                	bnez	a4,80059c <strnlen+0x6>
  8005ac:	85be                	mv	a1,a5
    }
    return cnt;
}
  8005ae:	852e                	mv	a0,a1
  8005b0:	8082                	ret

00000000008005b2 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
  8005b2:	ca01                	beqz	a2,8005c2 <memset+0x10>
  8005b4:	962a                	add	a2,a2,a0
    char *p = s;
  8005b6:	87aa                	mv	a5,a0
        *p ++ = c;
  8005b8:	0785                	addi	a5,a5,1
  8005ba:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
  8005be:	fef61de3          	bne	a2,a5,8005b8 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
  8005c2:	8082                	ret

00000000008005c4 <work>:
static int mata[MATSIZE][MATSIZE];
static int matb[MATSIZE][MATSIZE];
static int matc[MATSIZE][MATSIZE];

void
work(unsigned int times) {
  8005c4:	1101                	addi	sp,sp,-32
  8005c6:	e822                	sd	s0,16(sp)
  8005c8:	e426                	sd	s1,8(sp)
  8005ca:	ec06                	sd	ra,24(sp)
  8005cc:	84aa                	mv	s1,a0
  8005ce:	00001597          	auipc	a1,0x1
  8005d2:	bf258593          	addi	a1,a1,-1038 # 8011c0 <matb+0x28>
  8005d6:	00001417          	auipc	s0,0x1
  8005da:	d7a40413          	addi	s0,s0,-646 # 801350 <mata+0x28>
  8005de:	00001617          	auipc	a2,0x1
  8005e2:	d4a60613          	addi	a2,a2,-694 # 801328 <mata>
    int i, j, k, size = MATSIZE;
    for (i = 0; i < size; i ++) {
        for (j = 0; j < size; j ++) {
            mata[i][j] = matb[i][j] = 1;
  8005e6:	4685                	li	a3,1
        for (j = 0; j < size; j ++) {
  8005e8:	fd858793          	addi	a5,a1,-40
work(unsigned int times) {
  8005ec:	8732                	mv	a4,a2
            mata[i][j] = matb[i][j] = 1;
  8005ee:	c394                	sw	a3,0(a5)
  8005f0:	c314                	sw	a3,0(a4)
        for (j = 0; j < size; j ++) {
  8005f2:	0791                	addi	a5,a5,4
  8005f4:	0711                	addi	a4,a4,4
  8005f6:	feb79ce3          	bne	a5,a1,8005ee <work+0x2a>
    for (i = 0; i < size; i ++) {
  8005fa:	02878593          	addi	a1,a5,40
  8005fe:	02860613          	addi	a2,a2,40
  800602:	fe8593e3          	bne	a1,s0,8005e8 <work+0x24>
        }
    }

    yield();
  800606:	b51ff0ef          	jal	800156 <yield>

    cprintf("pid %d is running (%d times)!.\n", getpid(), times);
  80060a:	b51ff0ef          	jal	80015a <getpid>
  80060e:	85aa                	mv	a1,a0
  800610:	8626                	mv	a2,s1
  800612:	00000517          	auipc	a0,0x0
  800616:	2d650513          	addi	a0,a0,726 # 8008e8 <main+0x1fe>
  80061a:	a8bff0ef          	jal	8000a4 <cprintf>

    while (times -- > 0) {
  80061e:	fff48f9b          	addiw	t6,s1,-1
  800622:	00001f17          	auipc	t5,0x1
  800626:	d06f0f13          	addi	t5,t5,-762 # 801328 <mata>
  80062a:	00001e97          	auipc	t4,0x1
  80062e:	e8ee8e93          	addi	t4,t4,-370 # 8014b8 <mata+0x190>
  800632:	52fd                	li	t0,-1
  800634:	ccd9                	beqz	s1,8006d2 <work+0x10e>
        for (i = 0; i < size; i ++) {
  800636:	00001317          	auipc	t1,0x1
  80063a:	9d230313          	addi	t1,t1,-1582 # 801008 <matc>
work(unsigned int times) {
  80063e:	8e1a                	mv	t3,t1
  800640:	00001897          	auipc	a7,0x1
  800644:	ce888893          	addi	a7,a7,-792 # 801328 <mata>
  800648:	00001517          	auipc	a0,0x1
  80064c:	ce050513          	addi	a0,a0,-800 # 801328 <mata>
  800650:	8872                	mv	a6,t3
            for (j = 0; j < size; j ++) {
                matc[i][j] = 0;
                for (k = 0; k < size; k ++) {
  800652:	e7050793          	addi	a5,a0,-400
work(unsigned int times) {
  800656:	86c6                	mv	a3,a7
  800658:	4601                	li	a2,0
                    matc[i][j] += mata[i][k] * matb[k][j];
  80065a:	428c                	lw	a1,0(a3)
  80065c:	4398                	lw	a4,0(a5)
                for (k = 0; k < size; k ++) {
  80065e:	02878793          	addi	a5,a5,40
  800662:	0691                	addi	a3,a3,4
                    matc[i][j] += mata[i][k] * matb[k][j];
  800664:	02b7073b          	mulw	a4,a4,a1
  800668:	9e39                	addw	a2,a2,a4
                for (k = 0; k < size; k ++) {
  80066a:	fea798e3          	bne	a5,a0,80065a <work+0x96>
  80066e:	00c82023          	sw	a2,0(a6)
            for (j = 0; j < size; j ++) {
  800672:	00478513          	addi	a0,a5,4
  800676:	0811                	addi	a6,a6,4
  800678:	fc851de3          	bne	a0,s0,800652 <work+0x8e>
        for (i = 0; i < size; i ++) {
  80067c:	02888893          	addi	a7,a7,40
  800680:	028e0e13          	addi	t3,t3,40
  800684:	fd1e92e3          	bne	t4,a7,800648 <work+0x84>
  800688:	00001597          	auipc	a1,0x1
  80068c:	9a858593          	addi	a1,a1,-1624 # 801030 <matc+0x28>
  800690:	00001817          	auipc	a6,0x1
  800694:	c9880813          	addi	a6,a6,-872 # 801328 <mata>
  800698:	00001517          	auipc	a0,0x1
  80069c:	b0050513          	addi	a0,a0,-1280 # 801198 <matb>
work(unsigned int times) {
  8006a0:	86aa                	mv	a3,a0
  8006a2:	8742                	mv	a4,a6
  8006a4:	879a                	mv	a5,t1
                }
            }
        }
        for (i = 0; i < size; i ++) {
            for (j = 0; j < size; j ++) {
                mata[i][j] = matb[i][j] = matc[i][j];
  8006a6:	6390                	ld	a2,0(a5)
  8006a8:	07a1                	addi	a5,a5,8
  8006aa:	06a1                	addi	a3,a3,8
  8006ac:	fec6bc23          	sd	a2,-8(a3)
  8006b0:	e310                	sd	a2,0(a4)
            for (j = 0; j < size; j ++) {
  8006b2:	0721                	addi	a4,a4,8
  8006b4:	feb799e3          	bne	a5,a1,8006a6 <work+0xe2>
        for (i = 0; i < size; i ++) {
  8006b8:	02850513          	addi	a0,a0,40
  8006bc:	02830313          	addi	t1,t1,40
  8006c0:	02880813          	addi	a6,a6,40
  8006c4:	02878593          	addi	a1,a5,40
  8006c8:	fcaf1ce3          	bne	t5,a0,8006a0 <work+0xdc>
    while (times -- > 0) {
  8006cc:	3ffd                	addiw	t6,t6,-1
  8006ce:	f65f94e3          	bne	t6,t0,800636 <work+0x72>
            }
        }
    }
    cprintf("pid %d done!.\n", getpid());
  8006d2:	a89ff0ef          	jal	80015a <getpid>
  8006d6:	85aa                	mv	a1,a0
  8006d8:	00000517          	auipc	a0,0x0
  8006dc:	23050513          	addi	a0,a0,560 # 800908 <main+0x21e>
  8006e0:	9c5ff0ef          	jal	8000a4 <cprintf>
    exit(0);
  8006e4:	4501                	li	a0,0
  8006e6:	a53ff0ef          	jal	800138 <exit>

00000000008006ea <main>:
}

const int total = 21;

int
main(void) {
  8006ea:	7175                	addi	sp,sp,-144
  8006ec:	f4ce                	sd	s3,104(sp)
    int pids[total];
    memset(pids, 0, sizeof(pids));
  8006ee:	0028                	addi	a0,sp,8
  8006f0:	05400613          	li	a2,84
  8006f4:	4581                	li	a1,0
  8006f6:	00810993          	addi	s3,sp,8
main(void) {
  8006fa:	e122                	sd	s0,128(sp)
  8006fc:	fca6                	sd	s1,120(sp)
  8006fe:	f8ca                	sd	s2,112(sp)
  800700:	e506                	sd	ra,136(sp)
    memset(pids, 0, sizeof(pids));
  800702:	84ce                	mv	s1,s3
  800704:	eafff0ef          	jal	8005b2 <memset>

    int i;
    for (i = 0; i < total; i ++) {
  800708:	4401                	li	s0,0
  80070a:	4955                	li	s2,21
        if ((pids[i] = fork()) == 0) {
  80070c:	a43ff0ef          	jal	80014e <fork>
  800710:	c088                	sw	a0,0(s1)
  800712:	cd25                	beqz	a0,80078a <main+0xa0>
            srand(i * i);
            int times = (((unsigned int)rand()) % total);
            times = (times * times + 10) * 100;
            work(times);
        }
        if (pids[i] < 0) {
  800714:	04054563          	bltz	a0,80075e <main+0x74>
    for (i = 0; i < total; i ++) {
  800718:	2405                	addiw	s0,s0,1
  80071a:	0491                	addi	s1,s1,4
  80071c:	ff2418e3          	bne	s0,s2,80070c <main+0x22>
            goto failed;
        }
    }

    cprintf("fork ok.\n");
  800720:	00000517          	auipc	a0,0x0
  800724:	1f850513          	addi	a0,a0,504 # 800918 <main+0x22e>
  800728:	97dff0ef          	jal	8000a4 <cprintf>

    for (i = 0; i < total; i ++) {
        if (wait() != 0) {
  80072c:	a25ff0ef          	jal	800150 <wait>
  800730:	e10d                	bnez	a0,800752 <main+0x68>
    for (i = 0; i < total; i ++) {
  800732:	347d                	addiw	s0,s0,-1
  800734:	fc65                	bnez	s0,80072c <main+0x42>
            cprintf("wait failed.\n");
            goto failed;
        }
    }

    cprintf("matrix pass.\n");
  800736:	00000517          	auipc	a0,0x0
  80073a:	20250513          	addi	a0,a0,514 # 800938 <main+0x24e>
  80073e:	967ff0ef          	jal	8000a4 <cprintf>
        if (pids[i] > 0) {
            kill(pids[i]);
        }
    }
    panic("FAIL: T.T\n");
}
  800742:	60aa                	ld	ra,136(sp)
  800744:	640a                	ld	s0,128(sp)
  800746:	74e6                	ld	s1,120(sp)
  800748:	7946                	ld	s2,112(sp)
  80074a:	79a6                	ld	s3,104(sp)
  80074c:	4501                	li	a0,0
  80074e:	6149                	addi	sp,sp,144
  800750:	8082                	ret
            cprintf("wait failed.\n");
  800752:	00000517          	auipc	a0,0x0
  800756:	1d650513          	addi	a0,a0,470 # 800928 <main+0x23e>
  80075a:	94bff0ef          	jal	8000a4 <cprintf>
    for (i = 0; i < total; i ++) {
  80075e:	08e0                	addi	s0,sp,92
        if (pids[i] > 0) {
  800760:	0009a503          	lw	a0,0(s3)
  800764:	00a05463          	blez	a0,80076c <main+0x82>
            kill(pids[i]);
  800768:	9f1ff0ef          	jal	800158 <kill>
    for (i = 0; i < total; i ++) {
  80076c:	0991                	addi	s3,s3,4
  80076e:	fe8999e3          	bne	s3,s0,800760 <main+0x76>
    panic("FAIL: T.T\n");
  800772:	00000617          	auipc	a2,0x0
  800776:	1d660613          	addi	a2,a2,470 # 800948 <main+0x25e>
  80077a:	05200593          	li	a1,82
  80077e:	00000517          	auipc	a0,0x0
  800782:	1da50513          	addi	a0,a0,474 # 800958 <main+0x26e>
  800786:	8a1ff0ef          	jal	800026 <__panic>
            srand(i * i);
  80078a:	0284053b          	mulw	a0,s0,s0
  80078e:	dfbff0ef          	jal	800588 <srand>
            int times = (((unsigned int)rand()) % total);
  800792:	dadff0ef          	jal	80053e <rand>
  800796:	4755                	li	a4,21
  800798:	02e577bb          	remuw	a5,a0,a4
            times = (times * times + 10) * 100;
  80079c:	06400513          	li	a0,100
  8007a0:	02f787bb          	mulw	a5,a5,a5
  8007a4:	27a9                	addiw	a5,a5,10
  8007a6:	02f5053b          	mulw	a0,a0,a5
            work(times);
  8007aa:	e1bff0ef          	jal	8005c4 <work>
