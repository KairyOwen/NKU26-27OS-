
obj/__user_waitkill.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	138000ef          	jal	800158 <umain>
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
  800034:	66850513          	addi	a0,a0,1640 # 800698 <main+0xba>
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
  80005c:	77850513          	addi	a0,a0,1912 # 8007d0 <main+0x1f2>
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
  800098:	13a000ef          	jal	8001d2 <vprintfmt>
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
  8000cc:	106000ef          	jal	8001d2 <vprintfmt>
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
  800144:	57850513          	addi	a0,a0,1400 # 8006b8 <main+0xda>
  800148:	f5dff0ef          	jal	8000a4 <cprintf>
    while (1);
  80014c:	a001                	j	80014c <exit+0x14>

000000000080014e <fork>:
}

int
fork(void) {
    return sys_fork();
  80014e:	b7e9                	j	800118 <sys_fork>

0000000000800150 <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  800150:	b7f1                	j	80011c <sys_wait>

0000000000800152 <yield>:
}

void
yield(void) {
    sys_yield();
  800152:	bfc9                	j	800124 <sys_yield>

0000000000800154 <kill>:
}

int
kill(int pid) {
    return sys_kill(pid);
  800154:	bfd1                	j	800128 <sys_kill>

0000000000800156 <getpid>:
}

int
getpid(void) {
    return sys_getpid();
  800156:	bfe1                	j	80012e <sys_getpid>

0000000000800158 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800158:	1141                	addi	sp,sp,-16
  80015a:	e406                	sd	ra,8(sp)
    int ret = main();
  80015c:	482000ef          	jal	8005de <main>
    exit(ret);
  800160:	fd9ff0ef          	jal	800138 <exit>

0000000000800164 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800164:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800168:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  80016a:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80016e:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800170:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800174:	f022                	sd	s0,32(sp)
  800176:	ec26                	sd	s1,24(sp)
  800178:	e84a                	sd	s2,16(sp)
  80017a:	f406                	sd	ra,40(sp)
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80017c:	fff7041b          	addiw	s0,a4,-1
        unsigned long long num, unsigned base, int width, int padc) {
  800180:	84aa                	mv	s1,a0
  800182:	892e                	mv	s2,a1
    unsigned mod = do_div(result, base);
  800184:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800186:	05067063          	bgeu	a2,a6,8001c6 <printnum+0x62>
  80018a:	e44e                	sd	s3,8(sp)
  80018c:	89be                	mv	s3,a5
        while (-- width > 0)
  80018e:	4785                	li	a5,1
  800190:	00e7d763          	bge	a5,a4,80019e <printnum+0x3a>
            putch(padc, putdat);
  800194:	85ca                	mv	a1,s2
  800196:	854e                	mv	a0,s3
        while (-- width > 0)
  800198:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80019a:	9482                	jalr	s1
        while (-- width > 0)
  80019c:	fc65                	bnez	s0,800194 <printnum+0x30>
  80019e:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001a0:	1a02                	slli	s4,s4,0x20
  8001a2:	020a5a13          	srli	s4,s4,0x20
  8001a6:	00000797          	auipc	a5,0x0
  8001aa:	52a78793          	addi	a5,a5,1322 # 8006d0 <main+0xf2>
  8001ae:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001b0:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001b2:	0007c503          	lbu	a0,0(a5)
}
  8001b6:	70a2                	ld	ra,40(sp)
  8001b8:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001ba:	85ca                	mv	a1,s2
  8001bc:	87a6                	mv	a5,s1
}
  8001be:	6942                	ld	s2,16(sp)
  8001c0:	64e2                	ld	s1,24(sp)
  8001c2:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001c4:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001c6:	03065633          	divu	a2,a2,a6
  8001ca:	8722                	mv	a4,s0
  8001cc:	f99ff0ef          	jal	800164 <printnum>
  8001d0:	bfc1                	j	8001a0 <printnum+0x3c>

00000000008001d2 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001d2:	7119                	addi	sp,sp,-128
  8001d4:	f4a6                	sd	s1,104(sp)
  8001d6:	f0ca                	sd	s2,96(sp)
  8001d8:	ecce                	sd	s3,88(sp)
  8001da:	e8d2                	sd	s4,80(sp)
  8001dc:	e4d6                	sd	s5,72(sp)
  8001de:	e0da                	sd	s6,64(sp)
  8001e0:	f862                	sd	s8,48(sp)
  8001e2:	fc86                	sd	ra,120(sp)
  8001e4:	f8a2                	sd	s0,112(sp)
  8001e6:	fc5e                	sd	s7,56(sp)
  8001e8:	f466                	sd	s9,40(sp)
  8001ea:	f06a                	sd	s10,32(sp)
  8001ec:	ec6e                	sd	s11,24(sp)
  8001ee:	892a                	mv	s2,a0
  8001f0:	84ae                	mv	s1,a1
  8001f2:	8c32                	mv	s8,a2
  8001f4:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001f6:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  8001fa:	05500b13          	li	s6,85
  8001fe:	00000a97          	auipc	s5,0x0
  800202:	686a8a93          	addi	s5,s5,1670 # 800884 <main+0x2a6>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800206:	000c4503          	lbu	a0,0(s8)
  80020a:	001c0413          	addi	s0,s8,1
  80020e:	01350a63          	beq	a0,s3,800222 <vprintfmt+0x50>
            if (ch == '\0') {
  800212:	cd0d                	beqz	a0,80024c <vprintfmt+0x7a>
            putch(ch, putdat);
  800214:	85a6                	mv	a1,s1
  800216:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800218:	00044503          	lbu	a0,0(s0)
  80021c:	0405                	addi	s0,s0,1
  80021e:	ff351ae3          	bne	a0,s3,800212 <vprintfmt+0x40>
        width = precision = -1;
  800222:	5cfd                	li	s9,-1
  800224:	8d66                	mv	s10,s9
        char padc = ' ';
  800226:	02000d93          	li	s11,32
        lflag = altflag = 0;
  80022a:	4b81                	li	s7,0
  80022c:	4601                	li	a2,0
        switch (ch = *(unsigned char *)fmt ++) {
  80022e:	00044683          	lbu	a3,0(s0)
  800232:	00140c13          	addi	s8,s0,1
  800236:	fdd6859b          	addiw	a1,a3,-35
  80023a:	0ff5f593          	zext.b	a1,a1
  80023e:	02bb6663          	bltu	s6,a1,80026a <vprintfmt+0x98>
  800242:	058a                	slli	a1,a1,0x2
  800244:	95d6                	add	a1,a1,s5
  800246:	4198                	lw	a4,0(a1)
  800248:	9756                	add	a4,a4,s5
  80024a:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80024c:	70e6                	ld	ra,120(sp)
  80024e:	7446                	ld	s0,112(sp)
  800250:	74a6                	ld	s1,104(sp)
  800252:	7906                	ld	s2,96(sp)
  800254:	69e6                	ld	s3,88(sp)
  800256:	6a46                	ld	s4,80(sp)
  800258:	6aa6                	ld	s5,72(sp)
  80025a:	6b06                	ld	s6,64(sp)
  80025c:	7be2                	ld	s7,56(sp)
  80025e:	7c42                	ld	s8,48(sp)
  800260:	7ca2                	ld	s9,40(sp)
  800262:	7d02                	ld	s10,32(sp)
  800264:	6de2                	ld	s11,24(sp)
  800266:	6109                	addi	sp,sp,128
  800268:	8082                	ret
            putch('%', putdat);
  80026a:	85a6                	mv	a1,s1
  80026c:	02500513          	li	a0,37
  800270:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800272:	fff44783          	lbu	a5,-1(s0)
  800276:	02500713          	li	a4,37
  80027a:	8c22                	mv	s8,s0
  80027c:	f8e785e3          	beq	a5,a4,800206 <vprintfmt+0x34>
  800280:	ffec4783          	lbu	a5,-2(s8)
  800284:	1c7d                	addi	s8,s8,-1
  800286:	fee79de3          	bne	a5,a4,800280 <vprintfmt+0xae>
  80028a:	bfb5                	j	800206 <vprintfmt+0x34>
                ch = *fmt;
  80028c:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800290:	4525                	li	a0,9
                precision = precision * 10 + ch - '0';
  800292:	fd068c9b          	addiw	s9,a3,-48
                if (ch < '0' || ch > '9') {
  800296:	fd07871b          	addiw	a4,a5,-48
        switch (ch = *(unsigned char *)fmt ++) {
  80029a:	8462                	mv	s0,s8
                ch = *fmt;
  80029c:	2781                	sext.w	a5,a5
                if (ch < '0' || ch > '9') {
  80029e:	02e56463          	bltu	a0,a4,8002c6 <vprintfmt+0xf4>
                precision = precision * 10 + ch - '0';
  8002a2:	002c971b          	slliw	a4,s9,0x2
                ch = *fmt;
  8002a6:	00144683          	lbu	a3,1(s0)
                precision = precision * 10 + ch - '0';
  8002aa:	0197073b          	addw	a4,a4,s9
  8002ae:	0017171b          	slliw	a4,a4,0x1
  8002b2:	9f3d                	addw	a4,a4,a5
                if (ch < '0' || ch > '9') {
  8002b4:	fd06859b          	addiw	a1,a3,-48
            for (precision = 0; ; ++ fmt) {
  8002b8:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002ba:	fd070c9b          	addiw	s9,a4,-48
                ch = *fmt;
  8002be:	0006879b          	sext.w	a5,a3
                if (ch < '0' || ch > '9') {
  8002c2:	feb570e3          	bgeu	a0,a1,8002a2 <vprintfmt+0xd0>
            if (width < 0)
  8002c6:	f60d54e3          	bgez	s10,80022e <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002ca:	8d66                	mv	s10,s9
  8002cc:	5cfd                	li	s9,-1
  8002ce:	b785                	j	80022e <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002d0:	8db6                	mv	s11,a3
  8002d2:	8462                	mv	s0,s8
  8002d4:	bfa9                	j	80022e <vprintfmt+0x5c>
  8002d6:	8462                	mv	s0,s8
            altflag = 1;
  8002d8:	4b85                	li	s7,1
            goto reswitch;
  8002da:	bf91                	j	80022e <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002dc:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002de:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002e2:	00c7c463          	blt	a5,a2,8002ea <vprintfmt+0x118>
    else if (lflag) {
  8002e6:	18060763          	beqz	a2,800474 <vprintfmt+0x2a2>
        return va_arg(*ap, unsigned long);
  8002ea:	000a3603          	ld	a2,0(s4)
  8002ee:	46c1                	li	a3,16
  8002f0:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002f2:	000d879b          	sext.w	a5,s11
  8002f6:	876a                	mv	a4,s10
  8002f8:	85a6                	mv	a1,s1
  8002fa:	854a                	mv	a0,s2
  8002fc:	e69ff0ef          	jal	800164 <printnum>
            break;
  800300:	b719                	j	800206 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800302:	000a2503          	lw	a0,0(s4)
  800306:	85a6                	mv	a1,s1
  800308:	0a21                	addi	s4,s4,8
  80030a:	9902                	jalr	s2
            break;
  80030c:	bded                	j	800206 <vprintfmt+0x34>
    if (lflag >= 2) {
  80030e:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800310:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800314:	00c7c463          	blt	a5,a2,80031c <vprintfmt+0x14a>
    else if (lflag) {
  800318:	14060963          	beqz	a2,80046a <vprintfmt+0x298>
        return va_arg(*ap, unsigned long);
  80031c:	000a3603          	ld	a2,0(s4)
  800320:	46a9                	li	a3,10
  800322:	8a3a                	mv	s4,a4
  800324:	b7f9                	j	8002f2 <vprintfmt+0x120>
            putch('0', putdat);
  800326:	85a6                	mv	a1,s1
  800328:	03000513          	li	a0,48
  80032c:	9902                	jalr	s2
            putch('x', putdat);
  80032e:	85a6                	mv	a1,s1
  800330:	07800513          	li	a0,120
  800334:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800336:	000a3603          	ld	a2,0(s4)
            goto number;
  80033a:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80033c:	0a21                	addi	s4,s4,8
            goto number;
  80033e:	bf55                	j	8002f2 <vprintfmt+0x120>
            putch(ch, putdat);
  800340:	85a6                	mv	a1,s1
  800342:	02500513          	li	a0,37
  800346:	9902                	jalr	s2
            break;
  800348:	bd7d                	j	800206 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  80034a:	000a2c83          	lw	s9,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80034e:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  800350:	0a21                	addi	s4,s4,8
            goto process_precision;
  800352:	bf95                	j	8002c6 <vprintfmt+0xf4>
    if (lflag >= 2) {
  800354:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800356:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80035a:	00c7c463          	blt	a5,a2,800362 <vprintfmt+0x190>
    else if (lflag) {
  80035e:	10060163          	beqz	a2,800460 <vprintfmt+0x28e>
        return va_arg(*ap, unsigned long);
  800362:	000a3603          	ld	a2,0(s4)
  800366:	46a1                	li	a3,8
  800368:	8a3a                	mv	s4,a4
  80036a:	b761                	j	8002f2 <vprintfmt+0x120>
            if (width < 0)
  80036c:	87ea                	mv	a5,s10
  80036e:	000d5363          	bgez	s10,800374 <vprintfmt+0x1a2>
  800372:	4781                	li	a5,0
  800374:	00078d1b          	sext.w	s10,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800378:	8462                	mv	s0,s8
            goto reswitch;
  80037a:	bd55                	j	80022e <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  80037c:	000a3703          	ld	a4,0(s4)
  800380:	12070b63          	beqz	a4,8004b6 <vprintfmt+0x2e4>
            if (width > 0 && padc != '-') {
  800384:	0da05563          	blez	s10,80044e <vprintfmt+0x27c>
  800388:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80038c:	00170413          	addi	s0,a4,1
            if (width > 0 && padc != '-') {
  800390:	14fd9a63          	bne	s11,a5,8004e4 <vprintfmt+0x312>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800394:	00074783          	lbu	a5,0(a4)
  800398:	0007851b          	sext.w	a0,a5
  80039c:	c785                	beqz	a5,8003c4 <vprintfmt+0x1f2>
  80039e:	5dfd                	li	s11,-1
  8003a0:	000cc563          	bltz	s9,8003aa <vprintfmt+0x1d8>
  8003a4:	3cfd                	addiw	s9,s9,-1
  8003a6:	01bc8d63          	beq	s9,s11,8003c0 <vprintfmt+0x1ee>
                if (altflag && (ch < ' ' || ch > '~')) {
  8003aa:	0c0b9a63          	bnez	s7,80047e <vprintfmt+0x2ac>
                    putch(ch, putdat);
  8003ae:	85a6                	mv	a1,s1
  8003b0:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b2:	00044783          	lbu	a5,0(s0)
  8003b6:	0405                	addi	s0,s0,1
  8003b8:	3d7d                	addiw	s10,s10,-1
  8003ba:	0007851b          	sext.w	a0,a5
  8003be:	f3ed                	bnez	a5,8003a0 <vprintfmt+0x1ce>
            for (; width > 0; width --) {
  8003c0:	01a05963          	blez	s10,8003d2 <vprintfmt+0x200>
                putch(' ', putdat);
  8003c4:	85a6                	mv	a1,s1
  8003c6:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003ca:	3d7d                	addiw	s10,s10,-1
                putch(' ', putdat);
  8003cc:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003ce:	fe0d1be3          	bnez	s10,8003c4 <vprintfmt+0x1f2>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003d2:	0a21                	addi	s4,s4,8
  8003d4:	bd0d                	j	800206 <vprintfmt+0x34>
    if (lflag >= 2) {
  8003d6:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003d8:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003dc:	00c7c363          	blt	a5,a2,8003e2 <vprintfmt+0x210>
    else if (lflag) {
  8003e0:	c625                	beqz	a2,800448 <vprintfmt+0x276>
        return va_arg(*ap, long);
  8003e2:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003e6:	0a044f63          	bltz	s0,8004a4 <vprintfmt+0x2d2>
            num = getint(&ap, lflag);
  8003ea:	8622                	mv	a2,s0
  8003ec:	8a5e                	mv	s4,s7
  8003ee:	46a9                	li	a3,10
  8003f0:	b709                	j	8002f2 <vprintfmt+0x120>
            if (err < 0) {
  8003f2:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003f6:	4661                	li	a2,24
            if (err < 0) {
  8003f8:	41f7d71b          	sraiw	a4,a5,0x1f
  8003fc:	8fb9                	xor	a5,a5,a4
  8003fe:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800402:	02d64663          	blt	a2,a3,80042e <vprintfmt+0x25c>
  800406:	00000797          	auipc	a5,0x0
  80040a:	5da78793          	addi	a5,a5,1498 # 8009e0 <error_string>
  80040e:	00369713          	slli	a4,a3,0x3
  800412:	97ba                	add	a5,a5,a4
  800414:	639c                	ld	a5,0(a5)
  800416:	cf81                	beqz	a5,80042e <vprintfmt+0x25c>
                printfmt(putch, putdat, "%s", p);
  800418:	86be                	mv	a3,a5
  80041a:	00000617          	auipc	a2,0x0
  80041e:	2e660613          	addi	a2,a2,742 # 800700 <main+0x122>
  800422:	85a6                	mv	a1,s1
  800424:	854a                	mv	a0,s2
  800426:	0f4000ef          	jal	80051a <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  80042a:	0a21                	addi	s4,s4,8
  80042c:	bbe9                	j	800206 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  80042e:	00000617          	auipc	a2,0x0
  800432:	2c260613          	addi	a2,a2,706 # 8006f0 <main+0x112>
  800436:	85a6                	mv	a1,s1
  800438:	854a                	mv	a0,s2
  80043a:	0e0000ef          	jal	80051a <printfmt>
            if ((p = va_arg(ap, char *)) == NULL) {
  80043e:	0a21                	addi	s4,s4,8
  800440:	b3d9                	j	800206 <vprintfmt+0x34>
            lflag ++;
  800442:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800444:	8462                	mv	s0,s8
            goto reswitch;
  800446:	b3e5                	j	80022e <vprintfmt+0x5c>
        return va_arg(*ap, int);
  800448:	000a2403          	lw	s0,0(s4)
  80044c:	bf69                	j	8003e6 <vprintfmt+0x214>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80044e:	00074783          	lbu	a5,0(a4)
  800452:	0007851b          	sext.w	a0,a5
  800456:	dfb5                	beqz	a5,8003d2 <vprintfmt+0x200>
  800458:	00170413          	addi	s0,a4,1
  80045c:	5dfd                	li	s11,-1
  80045e:	b789                	j	8003a0 <vprintfmt+0x1ce>
        return va_arg(*ap, unsigned int);
  800460:	000a6603          	lwu	a2,0(s4)
  800464:	46a1                	li	a3,8
  800466:	8a3a                	mv	s4,a4
  800468:	b569                	j	8002f2 <vprintfmt+0x120>
  80046a:	000a6603          	lwu	a2,0(s4)
  80046e:	46a9                	li	a3,10
  800470:	8a3a                	mv	s4,a4
  800472:	b541                	j	8002f2 <vprintfmt+0x120>
  800474:	000a6603          	lwu	a2,0(s4)
  800478:	46c1                	li	a3,16
  80047a:	8a3a                	mv	s4,a4
  80047c:	bd9d                	j	8002f2 <vprintfmt+0x120>
                if (altflag && (ch < ' ' || ch > '~')) {
  80047e:	3781                	addiw	a5,a5,-32
  800480:	05e00713          	li	a4,94
  800484:	f2f775e3          	bgeu	a4,a5,8003ae <vprintfmt+0x1dc>
                    putch('?', putdat);
  800488:	03f00513          	li	a0,63
  80048c:	85a6                	mv	a1,s1
  80048e:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800490:	00044783          	lbu	a5,0(s0)
  800494:	0405                	addi	s0,s0,1
  800496:	3d7d                	addiw	s10,s10,-1
  800498:	0007851b          	sext.w	a0,a5
  80049c:	d395                	beqz	a5,8003c0 <vprintfmt+0x1ee>
  80049e:	f00cd3e3          	bgez	s9,8003a4 <vprintfmt+0x1d2>
  8004a2:	bff1                	j	80047e <vprintfmt+0x2ac>
                putch('-', putdat);
  8004a4:	85a6                	mv	a1,s1
  8004a6:	02d00513          	li	a0,45
  8004aa:	9902                	jalr	s2
                num = -(long long)num;
  8004ac:	40800633          	neg	a2,s0
  8004b0:	8a5e                	mv	s4,s7
  8004b2:	46a9                	li	a3,10
  8004b4:	bd3d                	j	8002f2 <vprintfmt+0x120>
            if (width > 0 && padc != '-') {
  8004b6:	01a05663          	blez	s10,8004c2 <vprintfmt+0x2f0>
  8004ba:	02d00793          	li	a5,45
  8004be:	00fd9b63          	bne	s11,a5,8004d4 <vprintfmt+0x302>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004c2:	02800793          	li	a5,40
  8004c6:	853e                	mv	a0,a5
  8004c8:	00000417          	auipc	s0,0x0
  8004cc:	22140413          	addi	s0,s0,545 # 8006e9 <main+0x10b>
  8004d0:	5dfd                	li	s11,-1
  8004d2:	b5f9                	j	8003a0 <vprintfmt+0x1ce>
  8004d4:	00000417          	auipc	s0,0x0
  8004d8:	21540413          	addi	s0,s0,533 # 8006e9 <main+0x10b>
                p = "(null)";
  8004dc:	00000717          	auipc	a4,0x0
  8004e0:	20c70713          	addi	a4,a4,524 # 8006e8 <main+0x10a>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e4:	853a                	mv	a0,a4
  8004e6:	85e6                	mv	a1,s9
  8004e8:	e43a                	sd	a4,8(sp)
  8004ea:	050000ef          	jal	80053a <strnlen>
  8004ee:	40ad0d3b          	subw	s10,s10,a0
  8004f2:	6722                	ld	a4,8(sp)
  8004f4:	01a05b63          	blez	s10,80050a <vprintfmt+0x338>
                    putch(padc, putdat);
  8004f8:	2d81                	sext.w	s11,s11
  8004fa:	85a6                	mv	a1,s1
  8004fc:	856e                	mv	a0,s11
  8004fe:	e43a                	sd	a4,8(sp)
                for (width -= strnlen(p, precision); width > 0; width --) {
  800500:	3d7d                	addiw	s10,s10,-1
                    putch(padc, putdat);
  800502:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800504:	6722                	ld	a4,8(sp)
  800506:	fe0d1ae3          	bnez	s10,8004fa <vprintfmt+0x328>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80050a:	00074783          	lbu	a5,0(a4)
  80050e:	0007851b          	sext.w	a0,a5
  800512:	ec0780e3          	beqz	a5,8003d2 <vprintfmt+0x200>
  800516:	5dfd                	li	s11,-1
  800518:	b561                	j	8003a0 <vprintfmt+0x1ce>

000000000080051a <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80051a:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80051c:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800520:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800522:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800524:	ec06                	sd	ra,24(sp)
  800526:	f83a                	sd	a4,48(sp)
  800528:	fc3e                	sd	a5,56(sp)
  80052a:	e0c2                	sd	a6,64(sp)
  80052c:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80052e:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800530:	ca3ff0ef          	jal	8001d2 <vprintfmt>
}
  800534:	60e2                	ld	ra,24(sp)
  800536:	6161                	addi	sp,sp,80
  800538:	8082                	ret

000000000080053a <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80053a:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80053c:	e589                	bnez	a1,800546 <strnlen+0xc>
  80053e:	a811                	j	800552 <strnlen+0x18>
        cnt ++;
  800540:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800542:	00f58863          	beq	a1,a5,800552 <strnlen+0x18>
  800546:	00f50733          	add	a4,a0,a5
  80054a:	00074703          	lbu	a4,0(a4)
  80054e:	fb6d                	bnez	a4,800540 <strnlen+0x6>
  800550:	85be                	mv	a1,a5
    }
    return cnt;
}
  800552:	852e                	mv	a0,a1
  800554:	8082                	ret

0000000000800556 <do_yield>:
#include <ulib.h>
#include <stdio.h>

void
do_yield(void) {
  800556:	1141                	addi	sp,sp,-16
  800558:	e406                	sd	ra,8(sp)
    yield();
  80055a:	bf9ff0ef          	jal	800152 <yield>
    yield();
  80055e:	bf5ff0ef          	jal	800152 <yield>
    yield();
  800562:	bf1ff0ef          	jal	800152 <yield>
    yield();
  800566:	bedff0ef          	jal	800152 <yield>
    yield();
  80056a:	be9ff0ef          	jal	800152 <yield>
    yield();
}
  80056e:	60a2                	ld	ra,8(sp)
  800570:	0141                	addi	sp,sp,16
    yield();
  800572:	b6c5                	j	800152 <yield>

0000000000800574 <loop>:

int parent, pid1, pid2;

void
loop(void) {
  800574:	1141                	addi	sp,sp,-16
    cprintf("child 1.\n");
  800576:	00000517          	auipc	a0,0x0
  80057a:	25250513          	addi	a0,a0,594 # 8007c8 <main+0x1ea>
loop(void) {
  80057e:	e406                	sd	ra,8(sp)
    cprintf("child 1.\n");
  800580:	b25ff0ef          	jal	8000a4 <cprintf>
    while (1);
  800584:	a001                	j	800584 <loop+0x10>

0000000000800586 <work>:
}

void
work(void) {
  800586:	1141                	addi	sp,sp,-16
    cprintf("child 2.\n");
  800588:	00000517          	auipc	a0,0x0
  80058c:	25050513          	addi	a0,a0,592 # 8007d8 <main+0x1fa>
work(void) {
  800590:	e406                	sd	ra,8(sp)
    cprintf("child 2.\n");
  800592:	b13ff0ef          	jal	8000a4 <cprintf>
    do_yield();
  800596:	fc1ff0ef          	jal	800556 <do_yield>
    if (kill(parent) == 0) {
  80059a:	00001517          	auipc	a0,0x1
  80059e:	a6e52503          	lw	a0,-1426(a0) # 801008 <parent>
  8005a2:	bb3ff0ef          	jal	800154 <kill>
  8005a6:	e105                	bnez	a0,8005c6 <work+0x40>
        cprintf("kill parent ok.\n");
  8005a8:	00000517          	auipc	a0,0x0
  8005ac:	24050513          	addi	a0,a0,576 # 8007e8 <main+0x20a>
  8005b0:	af5ff0ef          	jal	8000a4 <cprintf>
        do_yield();
  8005b4:	fa3ff0ef          	jal	800556 <do_yield>
        if (kill(pid1) == 0) {
  8005b8:	00001517          	auipc	a0,0x1
  8005bc:	a4c52503          	lw	a0,-1460(a0) # 801004 <pid1>
  8005c0:	b95ff0ef          	jal	800154 <kill>
  8005c4:	c501                	beqz	a0,8005cc <work+0x46>
            cprintf("kill child1 ok.\n");
            exit(0);
        }
    }
    exit(-1);
  8005c6:	557d                	li	a0,-1
  8005c8:	b71ff0ef          	jal	800138 <exit>
            cprintf("kill child1 ok.\n");
  8005cc:	00000517          	auipc	a0,0x0
  8005d0:	23450513          	addi	a0,a0,564 # 800800 <main+0x222>
  8005d4:	ad1ff0ef          	jal	8000a4 <cprintf>
            exit(0);
  8005d8:	4501                	li	a0,0
  8005da:	b5fff0ef          	jal	800138 <exit>

00000000008005de <main>:
}

int
main(void) {
  8005de:	1141                	addi	sp,sp,-16
  8005e0:	e406                	sd	ra,8(sp)
    parent = getpid();
  8005e2:	b75ff0ef          	jal	800156 <getpid>
  8005e6:	00001797          	auipc	a5,0x1
  8005ea:	a2a7a123          	sw	a0,-1502(a5) # 801008 <parent>
    if ((pid1 = fork()) == 0) {
  8005ee:	b61ff0ef          	jal	80014e <fork>
  8005f2:	00001797          	auipc	a5,0x1
  8005f6:	a0a7a923          	sw	a0,-1518(a5) # 801004 <pid1>
  8005fa:	c92d                	beqz	a0,80066c <main+0x8e>
        loop();
    }

    assert(pid1 > 0);
  8005fc:	04a05863          	blez	a0,80064c <main+0x6e>

    if ((pid2 = fork()) == 0) {
  800600:	b4fff0ef          	jal	80014e <fork>
  800604:	00001797          	auipc	a5,0x1
  800608:	9ea7ae23          	sw	a0,-1540(a5) # 801000 <pid2>
  80060c:	c541                	beqz	a0,800694 <main+0xb6>
        work();
    }
    if (pid2 > 0) {
  80060e:	06a05163          	blez	a0,800670 <main+0x92>
        cprintf("wait child 1.\n");
  800612:	00000517          	auipc	a0,0x0
  800616:	23e50513          	addi	a0,a0,574 # 800850 <main+0x272>
  80061a:	a8bff0ef          	jal	8000a4 <cprintf>
        waitpid(pid1, NULL);
  80061e:	00001517          	auipc	a0,0x1
  800622:	9e652503          	lw	a0,-1562(a0) # 801004 <pid1>
  800626:	4581                	li	a1,0
  800628:	b29ff0ef          	jal	800150 <waitpid>
        panic("waitpid %d returns\n", pid1);
  80062c:	00001697          	auipc	a3,0x1
  800630:	9d86a683          	lw	a3,-1576(a3) # 801004 <pid1>
  800634:	00000617          	auipc	a2,0x0
  800638:	22c60613          	addi	a2,a2,556 # 800860 <main+0x282>
  80063c:	03400593          	li	a1,52
  800640:	00000517          	auipc	a0,0x0
  800644:	20050513          	addi	a0,a0,512 # 800840 <main+0x262>
  800648:	9dfff0ef          	jal	800026 <__panic>
    assert(pid1 > 0);
  80064c:	00000697          	auipc	a3,0x0
  800650:	1cc68693          	addi	a3,a3,460 # 800818 <main+0x23a>
  800654:	00000617          	auipc	a2,0x0
  800658:	1d460613          	addi	a2,a2,468 # 800828 <main+0x24a>
  80065c:	02c00593          	li	a1,44
  800660:	00000517          	auipc	a0,0x0
  800664:	1e050513          	addi	a0,a0,480 # 800840 <main+0x262>
  800668:	9bfff0ef          	jal	800026 <__panic>
        loop();
  80066c:	f09ff0ef          	jal	800574 <loop>
    }
    else {
        kill(pid1);
  800670:	00001517          	auipc	a0,0x1
  800674:	99452503          	lw	a0,-1644(a0) # 801004 <pid1>
  800678:	addff0ef          	jal	800154 <kill>
    }
    panic("FAIL: T.T\n");
  80067c:	00000617          	auipc	a2,0x0
  800680:	1fc60613          	addi	a2,a2,508 # 800878 <main+0x29a>
  800684:	03900593          	li	a1,57
  800688:	00000517          	auipc	a0,0x0
  80068c:	1b850513          	addi	a0,a0,440 # 800840 <main+0x262>
  800690:	997ff0ef          	jal	800026 <__panic>
        work();
  800694:	ef3ff0ef          	jal	800586 <work>
