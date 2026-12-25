
obj/__user_priority.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	146000ef          	jal	800166 <umain>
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
  800034:	6f850513          	addi	a0,a0,1784 # 800728 <main+0x1b2>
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
  80005c:	6f050513          	addi	a0,a0,1776 # 800748 <main+0x1d2>
  800060:	044000ef          	jal	8000a4 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800064:	5559                	li	a0,-10
  800066:	0da000ef          	jal	800140 <exit>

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
  800072:	0bc000ef          	jal	80012e <sys_putc>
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
  800098:	148000ef          	jal	8001e0 <vprintfmt>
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
  8000cc:	114000ef          	jal	8001e0 <vprintfmt>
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

0000000000800124 <sys_kill>:
sys_yield(void) {
    return syscall(SYS_yield);
}

int
sys_kill(int64_t pid) {
  800124:	85aa                	mv	a1,a0
    return syscall(SYS_kill, pid);
  800126:	4531                	li	a0,12
  800128:	bf45                	j	8000d8 <syscall>

000000000080012a <sys_getpid>:
}

int
sys_getpid(void) {
    return syscall(SYS_getpid);
  80012a:	4549                	li	a0,18
  80012c:	b775                	j	8000d8 <syscall>

000000000080012e <sys_putc>:
}

int
sys_putc(int64_t c) {
  80012e:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  800130:	4579                	li	a0,30
  800132:	b75d                	j	8000d8 <syscall>

0000000000800134 <sys_gettime>:
    return syscall(SYS_pgdir);
}

int
sys_gettime(void) {
    return syscall(SYS_gettime);
  800134:	4545                	li	a0,17
  800136:	b74d                	j	8000d8 <syscall>

0000000000800138 <sys_lab6_set_priority>:
}

void
sys_lab6_set_priority(uint64_t priority)
{
  800138:	85aa                	mv	a1,a0
    syscall(SYS_lab6_set_priority, priority);
  80013a:	0ff00513          	li	a0,255
  80013e:	bf69                	j	8000d8 <syscall>

0000000000800140 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800140:	1141                	addi	sp,sp,-16
  800142:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  800144:	fcfff0ef          	jal	800112 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800148:	00000517          	auipc	a0,0x0
  80014c:	60850513          	addi	a0,a0,1544 # 800750 <main+0x1da>
  800150:	f55ff0ef          	jal	8000a4 <cprintf>
    while (1);
  800154:	a001                	j	800154 <exit+0x14>

0000000000800156 <fork>:
}

int
fork(void) {
    return sys_fork();
  800156:	b7c9                	j	800118 <sys_fork>

0000000000800158 <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  800158:	b7d1                	j	80011c <sys_wait>

000000000080015a <kill>:
    sys_yield();
}

int
kill(int pid) {
    return sys_kill(pid);
  80015a:	b7e9                	j	800124 <sys_kill>

000000000080015c <getpid>:
}

int
getpid(void) {
    return sys_getpid();
  80015c:	b7f9                	j	80012a <sys_getpid>

000000000080015e <gettime_msec>:
    sys_pgdir();
}

unsigned int
gettime_msec(void) {
    return (unsigned int)sys_gettime();
  80015e:	bfd9                	j	800134 <sys_gettime>

0000000000800160 <lab6_setpriority>:
}

void
lab6_setpriority(uint32_t priority)
{
    sys_lab6_set_priority(priority);
  800160:	1502                	slli	a0,a0,0x20
  800162:	9101                	srli	a0,a0,0x20
  800164:	bfd1                	j	800138 <sys_lab6_set_priority>

0000000000800166 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800166:	1141                	addi	sp,sp,-16
  800168:	e406                	sd	ra,8(sp)
    int ret = main();
  80016a:	40c000ef          	jal	800576 <main>
    exit(ret);
  80016e:	fd3ff0ef          	jal	800140 <exit>

0000000000800172 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800172:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800176:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800178:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80017c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80017e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800182:	f022                	sd	s0,32(sp)
  800184:	ec26                	sd	s1,24(sp)
  800186:	e84a                	sd	s2,16(sp)
  800188:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80018a:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  80018e:	84aa                	mv	s1,a0
  800190:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  800192:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800194:	05067063          	bgeu	a2,a6,8001d4 <printnum+0x62>
  800198:	e44e                	sd	s3,8(sp)
  80019a:	89be                	mv	s3,a5
        while (-- width > 0)
  80019c:	4785                	li	a5,1
  80019e:	00e7d763          	bge	a5,a4,8001ac <printnum+0x3a>
            putch(padc, putdat);
  8001a2:	85ca                	mv	a1,s2
  8001a4:	854e                	mv	a0,s3
        while (-- width > 0)
  8001a6:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8001a8:	9482                	jalr	s1
        while (-- width > 0)
  8001aa:	fc65                	bnez	s0,8001a2 <printnum+0x30>
  8001ac:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001ae:	1a02                	slli	s4,s4,0x20
  8001b0:	020a5a13          	srli	s4,s4,0x20
  8001b4:	00000797          	auipc	a5,0x0
  8001b8:	5b478793          	addi	a5,a5,1460 # 800768 <main+0x1f2>
  8001bc:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001be:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001c0:	0007c503          	lbu	a0,0(a5)
}
  8001c4:	70a2                	ld	ra,40(sp)
  8001c6:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001c8:	85ca                	mv	a1,s2
  8001ca:	87a6                	mv	a5,s1
}
  8001cc:	6942                	ld	s2,16(sp)
  8001ce:	64e2                	ld	s1,24(sp)
  8001d0:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001d2:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001d4:	03065633          	divu	a2,a2,a6
  8001d8:	8722                	mv	a4,s0
  8001da:	f99ff0ef          	jal	800172 <printnum>
  8001de:	bfc1                	j	8001ae <printnum+0x3c>

00000000008001e0 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001e0:	7119                	addi	sp,sp,-128
  8001e2:	f4a6                	sd	s1,104(sp)
  8001e4:	f0ca                	sd	s2,96(sp)
  8001e6:	ecce                	sd	s3,88(sp)
  8001e8:	e8d2                	sd	s4,80(sp)
  8001ea:	e4d6                	sd	s5,72(sp)
  8001ec:	e0da                	sd	s6,64(sp)
  8001ee:	f862                	sd	s8,48(sp)
  8001f0:	fc86                	sd	ra,120(sp)
  8001f2:	f8a2                	sd	s0,112(sp)
  8001f4:	fc5e                	sd	s7,56(sp)
  8001f6:	f466                	sd	s9,40(sp)
  8001f8:	f06a                	sd	s10,32(sp)
  8001fa:	ec6e                	sd	s11,24(sp)
  8001fc:	892a                	mv	s2,a0
  8001fe:	84ae                	mv	s1,a1
  800200:	8c32                	mv	s8,a2
  800202:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800204:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  800208:	05500b13          	li	s6,85
  80020c:	00000a97          	auipc	s5,0x0
  800210:	70ca8a93          	addi	s5,s5,1804 # 800918 <main+0x3a2>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800214:	000c4503          	lbu	a0,0(s8)
  800218:	001c0413          	addi	s0,s8,1
  80021c:	01350a63          	beq	a0,s3,800230 <vprintfmt+0x50>
            if (ch == '\0') {
  800220:	cd0d                	beqz	a0,80025a <vprintfmt+0x7a>
            putch(ch, putdat);
  800222:	85a6                	mv	a1,s1
  800224:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800226:	00044503          	lbu	a0,0(s0)
  80022a:	0405                	addi	s0,s0,1
  80022c:	ff351ae3          	bne	a0,s3,800220 <vprintfmt+0x40>
        width = precision = -1;
  800230:	5cfd                	li	s9,-1
  800232:	8d66                	mv	s10,s9
        char padc = ' ';
  800234:	02000d93          	li	s11,32
        lflag = altflag = 0;
  800238:	4b81                	li	s7,0
  80023a:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  80023c:	00044683          	lbu	a3,0(s0)
  800240:	00140c13          	addi	s8,s0,1
  800244:	fdd6859b          	addiw	a1,a3,-35
  800248:	0ff5f593          	zext.b	a1,a1
  80024c:	02bb6663          	bltu	s6,a1,800278 <vprintfmt+0x98>
  800250:	058a                	slli	a1,a1,0x2
  800252:	95d6                	add	a1,a1,s5
  800254:	4198                	lw	a4,0(a1)
  800256:	9756                	add	a4,a4,s5
  800258:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80025a:	70e6                	ld	ra,120(sp)
  80025c:	7446                	ld	s0,112(sp)
  80025e:	74a6                	ld	s1,104(sp)
  800260:	7906                	ld	s2,96(sp)
  800262:	69e6                	ld	s3,88(sp)
  800264:	6a46                	ld	s4,80(sp)
  800266:	6aa6                	ld	s5,72(sp)
  800268:	6b06                	ld	s6,64(sp)
  80026a:	7be2                	ld	s7,56(sp)
  80026c:	7c42                	ld	s8,48(sp)
  80026e:	7ca2                	ld	s9,40(sp)
  800270:	7d02                	ld	s10,32(sp)
  800272:	6de2                	ld	s11,24(sp)
  800274:	6109                	addi	sp,sp,128
  800276:	8082                	ret
            putch('%', putdat);
  800278:	85a6                	mv	a1,s1
  80027a:	02500513          	li	a0,37
  80027e:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800280:	fff44783          	lbu	a5,-1(s0)
  800284:	02500713          	li	a4,37
  800288:	8c22                	mv	s8,s0
  80028a:	f8e785e3          	beq	a5,a4,800214 <vprintfmt+0x34>
  80028e:	ffec4783          	lbu	a5,-2(s8)
  800292:	1c7d                	addi	s8,s8,-1
  800294:	fee79de3          	bne	a5,a4,80028e <vprintfmt+0xae>
  800298:	bfb5                	j	800214 <vprintfmt+0x34>
                ch = *fmt;
  80029a:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  80029e:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  8002a0:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  8002a4:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  8002a8:	8462                	mv	s0,s8
                ch = *fmt;
  8002aa:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  8002ac:	02e56463          	bltu	a0,a4,8002d4 <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  8002b0:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  8002b4:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  8002b8:	0197073b          	addw	a4,a4,s9
  8002bc:	0017171b          	slliw	a4,a4,0x1
  8002c0:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  8002c2:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  8002c6:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002c8:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  8002cc:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  8002d0:	feb570e3          	bgeu	a0,a1,8002b0 <vprintfmt+0xd0>
            if (width < 0)
  8002d4:	f60d54e3          	bgez	s10,80023c <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002d8:	8d66                	mv	s10,s9
  8002da:	5cfd                	li	s9,-1
  8002dc:	b785                	j	80023c <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002de:	8db6                	mv	s11,a3
  8002e0:	8462                	mv	s0,s8
  8002e2:	bfa9                	j	80023c <vprintfmt+0x5c>
  8002e4:	8462                	mv	s0,s8
            altflag = 1;
  8002e6:	4b85                	li	s7,1
            goto reswitch;
  8002e8:	bf91                	j	80023c <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002ea:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002ec:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002f0:	00c7c463          	blt	a5,a2,8002f8 <vprintfmt+0x118>
    else if (lflag) {
  8002f4:	18060763          	beqz	a2,800482 <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  8002f8:	000a3603          	ld	a2,0(s4)
  8002fc:	46c1                	li	a3,16
  8002fe:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  800300:	000d879b          	sext.w	a5,s11
  800304:	876a                	mv	a4,s10
  800306:	85a6                	mv	a1,s1
  800308:	854a                	mv	a0,s2
  80030a:	e69ff0ef          	jal	800172 <printnum>
            break;
  80030e:	b719                	j	800214 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800310:	000a2503          	lw	a0,0(s4)
  800314:	85a6                	mv	a1,s1
  800316:	0a21                	addi	s4,s4,8
  800318:	9902                	jalr	s2
            break;
  80031a:	bded                	j	800214 <vprintfmt+0x34>
    if (lflag >= 2) {
  80031c:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80031e:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800322:	00c7c463          	blt	a5,a2,80032a <vprintfmt+0x14a>
    else if (lflag) {
  800326:	14060963          	beqz	a2,800478 <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  80032a:	000a3603          	ld	a2,0(s4)
  80032e:	46a9                	li	a3,10
  800330:	8a3a                	mv	s4,a4
  800332:	b7f9                	j	800300 <vprintfmt+0x120>
            putch('0', putdat);
  800334:	85a6                	mv	a1,s1
  800336:	03000513          	li	a0,48
  80033a:	9902                	jalr	s2
            putch('x', putdat);
  80033c:	85a6                	mv	a1,s1
  80033e:	07800513          	li	a0,120
  800342:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800344:	000a3603          	ld	a2,0(s4)
            goto number;
  800348:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80034a:	0a21                	addi	s4,s4,8
            goto number;
  80034c:	bf55                	j	800300 <vprintfmt+0x120>
            putch(ch, putdat);
  80034e:	85a6                	mv	a1,s1
  800350:	02500513          	li	a0,37
  800354:	9902                	jalr	s2
            break;
  800356:	bd7d                	j	800214 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  800358:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80035c:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  80035e:	0a21                	addi	s4,s4,8
            goto process_precision;
  800360:	bf95                	j	8002d4 <vprintfmt+0xf4>
    if (lflag >= 2) {
  800362:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800364:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800368:	00c7c463          	blt	a5,a2,800370 <vprintfmt+0x190>
    else if (lflag) {
  80036c:	10060163          	beqz	a2,80046e <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  800370:	000a3603          	ld	a2,0(s4)
  800374:	46a1                	li	a3,8
  800376:	8a3a                	mv	s4,a4
  800378:	b761                	j	800300 <vprintfmt+0x120>
            if (width < 0)
  80037a:	87ea                	mv	a5,s10
  80037c:	000d5363          	bgez	s10,800382 <vprintfmt+0x1a2>
  800380:	4781                	li	a5,0
  800382:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800386:	8462                	mv	s0,s8
            goto reswitch;
  800388:	bd55                	j	80023c <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  80038a:	000a3703          	ld	a4,0(s4)
  80038e:	12070b63          	beqz	a4,8004c4 <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  800392:	0da05563          	blez	s10,80045c <vprintfmt+0x27c>
  800396:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80039a:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  80039e:	14fd9a63          	bne	s11,a5,8004f2 <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003a2:	00074783          	lbu	a5,0(a4)
  8003a6:	0007851b          	sext.w	a0,a5
  8003aa:	c785                	beqz	a5,8003d2 <vprintfmt+0x1f2>
  8003ac:	5dfd                	li	s11,-1
  8003ae:	000cc563          	bltz	s9,8003b8 <vprintfmt+0x1d8>
  8003b2:	3cfd                	addiw	s9,s9,-1
  8003b4:	01bc8d63          	beq	s9,s11,8003ce <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  8003b8:	0c0b9a63          	bnez	s7,80048c <vprintfmt+0x2ac>
                    putch(ch, putdat);
  8003bc:	85a6                	mv	a1,s1
  8003be:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003c0:	00044783          	lbu	a5,0(s0)
  8003c4:	0405                	addi	s0,s0,1
  8003c6:	3d7d                	addiw	s10,s10,-1
  8003c8:	0007851b          	sext.w	a0,a5
  8003cc:	f3ed                	bnez	a5,8003ae <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  8003ce:	01a05963          	blez	s10,8003e0 <vprintfmt+0x200>
                putch(' ', putdat);
  8003d2:	85a6                	mv	a1,s1
  8003d4:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003d8:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  8003da:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003dc:	fe0d1be3          	bnez	s10,8003d2 <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003e0:	0a21                	addi	s4,s4,8
  8003e2:	bd0d                	j	800214 <vprintfmt+0x34>
    if (lflag >= 2) {
  8003e4:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003e6:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003ea:	00c7c363          	blt	a5,a2,8003f0 <vprintfmt+0x210>
    else if (lflag) {
  8003ee:	c625                	beqz	a2,800456 <vprintfmt+0x276>
        return va_arg(*ap, long);
  8003f0:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003f4:	0a044f63          	bltz	s0,8004b2 <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  8003f8:	8622                	mv	a2,s0
  8003fa:	8a5e                	mv	s4,s7
  8003fc:	46a9                	li	a3,10
  8003fe:	b709                	j	800300 <vprintfmt+0x120>
            if (err < 0) {
  800400:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800404:	4661                	li	a2,24
            if (err < 0) {
  800406:	41f7d71b          	sraiw	a4,a5,0x1f
  80040a:	8fb9                	xor	a5,a5,a4
  80040c:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800410:	02d64663          	blt	a2,a3,80043c <vprintfmt+0x25c>
  800414:	00000797          	auipc	a5,0x0
  800418:	65c78793          	addi	a5,a5,1628 # 800a70 <error_string>
  80041c:	00369713          	slli	a4,a3,0x3
  800420:	97ba                	add	a5,a5,a4
  800422:	639c                	ld	a5,0(a5)
  800424:	cf81                	beqz	a5,80043c <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  800426:	86be                	mv	a3,a5
  800428:	00000617          	auipc	a2,0x0
  80042c:	37060613          	addi	a2,a2,880 # 800798 <main+0x222>
  800430:	85a6                	mv	a1,s1
  800432:	854a                	mv	a0,s2
  800434:	0f4000ef          	jal	800528 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  800438:	0a21                	addi	s4,s4,8
  80043a:	bbe9                	j	800214 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  80043c:	00000617          	auipc	a2,0x0
  800440:	34c60613          	addi	a2,a2,844 # 800788 <main+0x212>
  800444:	85a6                	mv	a1,s1
  800446:	854a                	mv	a0,s2
  800448:	0e0000ef          	jal	800528 <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  80044c:	0a21                	addi	s4,s4,8
  80044e:	b3d9                	j	800214 <vprintfmt+0x34>
            lflag ++;
  800450:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800452:	8462                	mv	s0,s8
            goto reswitch;
  800454:	b3e5                	j	80023c <vprintfmt+0x5c>
        return va_arg(*ap, int);
  800456:	000a2403          	lw	s0,0(s4)
  80045a:	bf69                	j	8003f4 <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80045c:	00074783          	lbu	a5,0(a4)
  800460:	0007851b          	sext.w	a0,a5
  800464:	dfb5                	beqz	a5,8003e0 <vprintfmt+0x200>
  800466:	00170413          	addi	s0,a4,1
  80046a:	5dfd                	li	s11,-1
  80046c:	b789                	j	8003ae <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  80046e:	000a6603          	lwu	a2,0(s4)
  800472:	46a1                	li	a3,8
  800474:	8a3a                	mv	s4,a4
  800476:	b569                	j	800300 <vprintfmt+0x120>
  800478:	000a6603          	lwu	a2,0(s4)
  80047c:	46a9                	li	a3,10
  80047e:	8a3a                	mv	s4,a4
  800480:	b541                	j	800300 <vprintfmt+0x120>
  800482:	000a6603          	lwu	a2,0(s4)
  800486:	46c1                	li	a3,16
  800488:	8a3a                	mv	s4,a4
  80048a:	bd9d                	j	800300 <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  80048c:	3781                	addiw	a5,a5,-32
  80048e:	05e00713          	li	a4,94
  800492:	f2f775e3          	bgeu	a4,a5,8003bc <vprintfmt+0x1dc>
                    putch('?', putdat);
  800496:	03f00513          	li	a0,63
  80049a:	85a6                	mv	a1,s1
  80049c:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80049e:	00044783          	lbu	a5,0(s0)
  8004a2:	0405                	addi	s0,s0,1
  8004a4:	3d7d                	addiw	s10,s10,-1
  8004a6:	0007851b          	sext.w	a0,a5
  8004aa:	d395                	beqz	a5,8003ce <vprintfmt+0x1ee>
  8004ac:	f00cd3e3          	bgez	s9,8003b2 <vprintfmt+0x1d2>
  8004b0:	bff1                	j	80048c <vprintfmt+0x2ac>
                putch('-', putdat);
  8004b2:	85a6                	mv	a1,s1
  8004b4:	02d00513          	li	a0,45
  8004b8:	9902                	jalr	s2
                num = -(long long)num;
  8004ba:	40800633          	neg	a2,s0
  8004be:	8a5e                	mv	s4,s7
  8004c0:	46a9                	li	a3,10
  8004c2:	bd3d                	j	800300 <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  8004c4:	01a05663          	blez	s10,8004d0 <vprintfmt+0x2f0>
  8004c8:	02d00793          	li	a5,45
  8004cc:	00fd9b63          	bne	s11,a5,8004e2 <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004d0:	02800793          	li	a5,40
  8004d4:	853e                	mv	a0,a5
  8004d6:	00000417          	auipc	s0,0x0
  8004da:	2ab40413          	addi	s0,s0,683 # 800781 <main+0x20b>
  8004de:	5dfd                	li	s11,-1
  8004e0:	b5f9                	j	8003ae <vprintfmt+0x1ce>
  8004e2:	00000417          	auipc	s0,0x0
  8004e6:	29f40413          	addi	s0,s0,671 # 800781 <main+0x20b>
                p = "(null)";
  8004ea:	00000717          	auipc	a4,0x0
  8004ee:	29670713          	addi	a4,a4,662 # 800780 <main+0x20a>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004f2:	853a                	mv	a0,a4
  8004f4:	85e6                	mv	a1,s9
  8004f6:	e43a                	sd	a4,8(sp)
  8004f8:	050000ef          	jal	800548 <strnlen>
  8004fc:	40ad0d3b          	subw	s10,s10,a0
  800500:	6722                	ld	a4,8(sp)
  800502:	01a05b63          	blez	s10,800518 <vprintfmt+0x338>
                    putch(padc, putdat);
  800506:	2d81                	sext.w	s11,s11
  800508:	85a6                	mv	a1,s1
  80050a:	856e                	mv	a0,s11
  80050c:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  80050e:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  800510:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800512:	6722                	ld	a4,8(sp)
  800514:	fe0d1ae3          	bnez	s10,800508 <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800518:	00074783          	lbu	a5,0(a4)
  80051c:	0007851b          	sext.w	a0,a5
  800520:	ec0780e3          	beqz	a5,8003e0 <vprintfmt+0x200>
  800524:	5dfd                	li	s11,-1
  800526:	b561                	j	8003ae <vprintfmt+0x1ce>

0000000000800528 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800528:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80052a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80052e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800530:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800532:	ec06                	sd	ra,24(sp)
  800534:	f83a                	sd	a4,48(sp)
  800536:	fc3e                	sd	a5,56(sp)
  800538:	e0c2                	sd	a6,64(sp)
  80053a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80053c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80053e:	ca3ff0ef          	jal	8001e0 <vprintfmt>
}
  800542:	60e2                	ld	ra,24(sp)
  800544:	6161                	addi	sp,sp,80
  800546:	8082                	ret

0000000000800548 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800548:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80054a:	e589                	bnez	a1,800554 <strnlen+0xc>
  80054c:	a811                	j	800560 <strnlen+0x18>
        cnt ++;
  80054e:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800550:	00f58863          	beq	a1,a5,800560 <strnlen+0x18>
  800554:	00f50733          	add	a4,a0,a5
  800558:	00074703          	lbu	a4,0(a4)
  80055c:	fb6d                	bnez	a4,80054e <strnlen+0x6>
  80055e:	85be                	mv	a1,a5
    }
    return cnt;
}
  800560:	852e                	mv	a0,a1
  800562:	8082                	ret

0000000000800564 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
  800564:	ca01                	beqz	a2,800574 <memset+0x10>
  800566:	962a                	add	a2,a2,a0
    char *p = s;
  800568:	87aa                	mv	a5,a0
        *p ++ = c;
  80056a:	0785                	addi	a5,a5,1
  80056c:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
  800570:	fef61de3          	bne	a2,a5,80056a <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
  800574:	8082                	ret

0000000000800576 <main>:
          j = !j;
     }
}

int
main(void) {
  800576:	715d                	addi	sp,sp,-80
     int i,time;
     memset(pids, 0, sizeof(pids));
  800578:	4651                	li	a2,20
  80057a:	4581                	li	a1,0
  80057c:	00001517          	auipc	a0,0x1
  800580:	a8450513          	addi	a0,a0,-1404 # 801000 <pids>
main(void) {
  800584:	e486                	sd	ra,72(sp)
  800586:	e0a2                	sd	s0,64(sp)
  800588:	fc26                	sd	s1,56(sp)
  80058a:	f84a                	sd	s2,48(sp)
  80058c:	f44e                	sd	s3,40(sp)
  80058e:	f052                	sd	s4,32(sp)
  800590:	ec56                	sd	s5,24(sp)
     memset(pids, 0, sizeof(pids));
  800592:	fd3ff0ef          	jal	800564 <memset>
     lab6_setpriority(TOTAL + 1);
  800596:	4519                	li	a0,6
  800598:	00001a97          	auipc	s5,0x1
  80059c:	a98a8a93          	addi	s5,s5,-1384 # 801030 <acc>
  8005a0:	00001497          	auipc	s1,0x1
  8005a4:	a6048493          	addi	s1,s1,-1440 # 801000 <pids>
  8005a8:	bb9ff0ef          	jal	800160 <lab6_setpriority>

     for (i = 0; i < TOTAL; i ++) {
  8005ac:	89d6                	mv	s3,s5
     lab6_setpriority(TOTAL + 1);
  8005ae:	8926                	mv	s2,s1
     for (i = 0; i < TOTAL; i ++) {
  8005b0:	4401                	li	s0,0
  8005b2:	4a15                	li	s4,5
          acc[i]=0;
  8005b4:	0009a023          	sw	zero,0(s3)
          if ((pids[i] = fork()) == 0) {
  8005b8:	b9fff0ef          	jal	800156 <fork>
  8005bc:	00a92023          	sw	a0,0(s2)
  8005c0:	c561                	beqz	a0,800688 <main+0x112>
                        }
                    }
               }
               
          }
          if (pids[i] < 0) {
  8005c2:	12054963          	bltz	a0,8006f4 <main+0x17e>
     for (i = 0; i < TOTAL; i ++) {
  8005c6:	2405                	addiw	s0,s0,1
  8005c8:	0991                	addi	s3,s3,4
  8005ca:	0911                	addi	s2,s2,4
  8005cc:	ff4414e3          	bne	s0,s4,8005b4 <main+0x3e>
               goto failed;
          }
     }

     cprintf("main: fork ok,now need to wait pids.\n");
  8005d0:	00000517          	auipc	a0,0x0
  8005d4:	2b050513          	addi	a0,a0,688 # 800880 <main+0x30a>
  8005d8:	00001917          	auipc	s2,0x1
  8005dc:	a4090913          	addi	s2,s2,-1472 # 801018 <status>
  8005e0:	ac5ff0ef          	jal	8000a4 <cprintf>
  8005e4:	844a                	mv	s0,s2
  8005e6:	00001997          	auipc	s3,0x1
  8005ea:	a4698993          	addi	s3,s3,-1466 # 80102c <status+0x14>

     for (i = 0; i < TOTAL; i ++) {
         status[i]=0;
         waitpid(pids[i],&status[i]);
  8005ee:	4088                	lw	a0,0(s1)
  8005f0:	85a2                	mv	a1,s0
         status[i]=0;
  8005f2:	00042023          	sw	zero,0(s0)
         waitpid(pids[i],&status[i]);
  8005f6:	b63ff0ef          	jal	800158 <waitpid>
         cprintf("main: pid %d, acc %d, time %d\n",pids[i],status[i],gettime_msec()); 
  8005fa:	0004aa03          	lw	s4,0(s1)
  8005fe:	00042a83          	lw	s5,0(s0)
  800602:	b5dff0ef          	jal	80015e <gettime_msec>
  800606:	86aa                	mv	a3,a0
  800608:	8656                	mv	a2,s5
  80060a:	85d2                	mv	a1,s4
  80060c:	00000517          	auipc	a0,0x0
  800610:	29c50513          	addi	a0,a0,668 # 8008a8 <main+0x332>
     for (i = 0; i < TOTAL; i ++) {
  800614:	0411                	addi	s0,s0,4
         cprintf("main: pid %d, acc %d, time %d\n",pids[i],status[i],gettime_msec()); 
  800616:	a8fff0ef          	jal	8000a4 <cprintf>
     for (i = 0; i < TOTAL; i ++) {
  80061a:	0491                	addi	s1,s1,4
  80061c:	fd3419e3          	bne	s0,s3,8005ee <main+0x78>
     }
     cprintf("main: wait pids over\n");
  800620:	00000517          	auipc	a0,0x0
  800624:	2a850513          	addi	a0,a0,680 # 8008c8 <main+0x352>
  800628:	a7dff0ef          	jal	8000a4 <cprintf>
     cprintf("sched result:");
  80062c:	00000517          	auipc	a0,0x0
  800630:	2b450513          	addi	a0,a0,692 # 8008e0 <main+0x36a>
  800634:	a71ff0ef          	jal	8000a4 <cprintf>
     for (i = 0; i < TOTAL; i ++)
     {
         cprintf(" %d", (status[i] * 2 / status[0] + 1) / 2);
  800638:	00092783          	lw	a5,0(s2)
  80063c:	00001717          	auipc	a4,0x1
  800640:	9dc72703          	lw	a4,-1572(a4) # 801018 <status>
  800644:	00000517          	auipc	a0,0x0
  800648:	2ac50513          	addi	a0,a0,684 # 8008f0 <main+0x37a>
  80064c:	0017979b          	slliw	a5,a5,0x1
  800650:	02e7c7bb          	divw	a5,a5,a4
     for (i = 0; i < TOTAL; i ++)
  800654:	0911                	addi	s2,s2,4
         cprintf(" %d", (status[i] * 2 / status[0] + 1) / 2);
  800656:	2785                	addiw	a5,a5,1
  800658:	01f7d59b          	srliw	a1,a5,0x1f
  80065c:	9dbd                	addw	a1,a1,a5
  80065e:	8585                	srai	a1,a1,0x1
  800660:	a45ff0ef          	jal	8000a4 <cprintf>
     for (i = 0; i < TOTAL; i ++)
  800664:	fd391ae3          	bne	s2,s3,800638 <main+0xc2>
     }
     cprintf("\n");
  800668:	00000517          	auipc	a0,0x0
  80066c:	0e050513          	addi	a0,a0,224 # 800748 <main+0x1d2>
  800670:	a35ff0ef          	jal	8000a4 <cprintf>
          if (pids[i] > 0) {
               kill(pids[i]);
          }
     }
     panic("FAIL: T.T\n");
}
  800674:	60a6                	ld	ra,72(sp)
  800676:	6406                	ld	s0,64(sp)
  800678:	74e2                	ld	s1,56(sp)
  80067a:	7942                	ld	s2,48(sp)
  80067c:	79a2                	ld	s3,40(sp)
  80067e:	7a02                	ld	s4,32(sp)
  800680:	6ae2                	ld	s5,24(sp)
  800682:	4501                	li	a0,0
  800684:	6161                	addi	sp,sp,80
  800686:	8082                	ret
               lab6_setpriority(i + 1);
  800688:	0014051b          	addiw	a0,s0,1
               acc[i] = 0;
  80068c:	040a                	slli	s0,s0,0x2
  80068e:	9aa2                	add	s5,s5,s0
                    if(acc[i]%4000==0) {
  800690:	6405                	lui	s0,0x1
               lab6_setpriority(i + 1);
  800692:	acfff0ef          	jal	800160 <lab6_setpriority>
                    if(acc[i]%4000==0) {
  800696:	fa04041b          	addiw	s0,s0,-96 # fa0 <_start-0x7ff080>
               acc[i] = 0;
  80069a:	000aa023          	sw	zero,0(s5)
                        if((time=gettime_msec())>MAX_TIME) {
  80069e:	7d000913          	li	s2,2000
  8006a2:	000aa683          	lw	a3,0(s5)
  8006a6:	2685                	addiw	a3,a3,1
     for (i = 0; i != 200; ++ i)
  8006a8:	0c800713          	li	a4,200
          j = !j;
  8006ac:	47b2                	lw	a5,12(sp)
     for (i = 0; i != 200; ++ i)
  8006ae:	377d                	addiw	a4,a4,-1
          j = !j;
  8006b0:	0017b793          	seqz	a5,a5
  8006b4:	c63e                	sw	a5,12(sp)
     for (i = 0; i != 200; ++ i)
  8006b6:	fb7d                	bnez	a4,8006ac <main+0x136>
                    if(acc[i]%4000==0) {
  8006b8:	0286f7bb          	remuw	a5,a3,s0
  8006bc:	0016871b          	addiw	a4,a3,1
  8006c0:	c399                	beqz	a5,8006c6 <main+0x150>
  8006c2:	86ba                	mv	a3,a4
  8006c4:	b7d5                	j	8006a8 <main+0x132>
  8006c6:	00daa023          	sw	a3,0(s5)
                        if((time=gettime_msec())>MAX_TIME) {
  8006ca:	a95ff0ef          	jal	80015e <gettime_msec>
  8006ce:	84aa                	mv	s1,a0
  8006d0:	fca959e3          	bge	s2,a0,8006a2 <main+0x12c>
                            cprintf("child pid %d, acc %d, time %d\n",getpid(),acc[i],time);
  8006d4:	a89ff0ef          	jal	80015c <getpid>
  8006d8:	000aa603          	lw	a2,0(s5)
  8006dc:	85aa                	mv	a1,a0
  8006de:	86a6                	mv	a3,s1
  8006e0:	00000517          	auipc	a0,0x0
  8006e4:	18050513          	addi	a0,a0,384 # 800860 <main+0x2ea>
  8006e8:	9bdff0ef          	jal	8000a4 <cprintf>
                            exit(acc[i]);
  8006ec:	000aa503          	lw	a0,0(s5)
  8006f0:	a51ff0ef          	jal	800140 <exit>
  8006f4:	00001417          	auipc	s0,0x1
  8006f8:	92040413          	addi	s0,s0,-1760 # 801014 <pids+0x14>
          if (pids[i] > 0) {
  8006fc:	4088                	lw	a0,0(s1)
  8006fe:	00a05463          	blez	a0,800706 <main+0x190>
               kill(pids[i]);
  800702:	a59ff0ef          	jal	80015a <kill>
     for (i = 0; i < TOTAL; i ++) {
  800706:	0491                	addi	s1,s1,4
  800708:	fe849ae3          	bne	s1,s0,8006fc <main+0x186>
     panic("FAIL: T.T\n");
  80070c:	00000617          	auipc	a2,0x0
  800710:	1ec60613          	addi	a2,a2,492 # 8008f8 <main+0x382>
  800714:	04b00593          	li	a1,75
  800718:	00000517          	auipc	a0,0x0
  80071c:	1f050513          	addi	a0,a0,496 # 800908 <main+0x392>
  800720:	907ff0ef          	jal	800026 <__panic>
