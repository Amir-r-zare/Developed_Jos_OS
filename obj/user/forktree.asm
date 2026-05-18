
obj/user/forktree:     file format elf64-x86-64


Disassembly of section .text:

0000000000800020 <_start>:
// starts us running when we are initially loaded into a new environment.
.text
.globl _start
_start:
	// See if we were started with arguments on the stack
	movabs $USTACKTOP, %rax
  800020:	48 b8 00 e0 7f ef 00 	movabs $0xef7fe000,%rax
  800027:	00 00 00 
	cmpq %rax,%rsp
  80002a:	48 39 c4             	cmp    %rax,%rsp
	jne args_exist
  80002d:	75 04                	jne    800033 <args_exist>

	// If not, push dummy argc/argv arguments.
	// This happens when we are loaded by the kernel,
	// because the kernel does not know about passing arguments.
	pushq $0
  80002f:	6a 00                	pushq  $0x0
	pushq $0
  800031:	6a 00                	pushq  $0x0

0000000000800033 <args_exist>:

args_exist:
	movq 8(%rsp), %rsi
  800033:	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
	movq (%rsp), %rdi
  800038:	48 8b 3c 24          	mov    (%rsp),%rdi
	call libmain
  80003c:	e8 24 01 00 00       	callq  800165 <libmain>
1:	jmp 1b
  800041:	eb fe                	jmp    800041 <args_exist+0xe>

0000000000800043 <forkchild>:

void forktree(const char *cur);

void
forkchild(const char *cur, char branch)
{
  800043:	55                   	push   %rbp
  800044:	48 89 e5             	mov    %rsp,%rbp
  800047:	48 83 ec 20          	sub    $0x20,%rsp
  80004b:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80004f:	89 f0                	mov    %esi,%eax
  800051:	88 45 e4             	mov    %al,-0x1c(%rbp)
	char nxt[DEPTH+1];

	if (strlen(cur) >= DEPTH)
  800054:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800058:	48 89 c7             	mov    %rax,%rdi
  80005b:	48 b8 8e 0e 80 00 00 	movabs $0x800e8e,%rax
  800062:	00 00 00 
  800065:	ff d0                	callq  *%rax
  800067:	83 f8 02             	cmp    $0x2,%eax
  80006a:	7f 65                	jg     8000d1 <forkchild+0x8e>
		return;

	snprintf(nxt, DEPTH+1, "%s%c", cur, branch);
  80006c:	0f be 4d e4          	movsbl -0x1c(%rbp),%ecx
  800070:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800074:	48 8d 45 f0          	lea    -0x10(%rbp),%rax
  800078:	41 89 c8             	mov    %ecx,%r8d
  80007b:	48 89 d1             	mov    %rdx,%rcx
  80007e:	48 ba a0 22 80 00 00 	movabs $0x8022a0,%rdx
  800085:	00 00 00 
  800088:	be 04 00 00 00       	mov    $0x4,%esi
  80008d:	48 89 c7             	mov    %rax,%rdi
  800090:	b8 00 00 00 00       	mov    $0x0,%eax
  800095:	49 b9 ad 0d 80 00 00 	movabs $0x800dad,%r9
  80009c:	00 00 00 
  80009f:	41 ff d1             	callq  *%r9
	if (fork() == 0) {
  8000a2:	48 b8 8a 1d 80 00 00 	movabs $0x801d8a,%rax
  8000a9:	00 00 00 
  8000ac:	ff d0                	callq  *%rax
  8000ae:	85 c0                	test   %eax,%eax
  8000b0:	75 1f                	jne    8000d1 <forkchild+0x8e>
		forktree(nxt);
  8000b2:	48 8d 45 f0          	lea    -0x10(%rbp),%rax
  8000b6:	48 89 c7             	mov    %rax,%rdi
  8000b9:	48 b8 d3 00 80 00 00 	movabs $0x8000d3,%rax
  8000c0:	00 00 00 
  8000c3:	ff d0                	callq  *%rax
		exit();
  8000c5:	48 b8 09 02 80 00 00 	movabs $0x800209,%rax
  8000cc:	00 00 00 
  8000cf:	ff d0                	callq  *%rax
	}
}
  8000d1:	c9                   	leaveq 
  8000d2:	c3                   	retq   

00000000008000d3 <forktree>:

void
forktree(const char *cur)
{
  8000d3:	55                   	push   %rbp
  8000d4:	48 89 e5             	mov    %rsp,%rbp
  8000d7:	48 83 ec 10          	sub    $0x10,%rsp
  8000db:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	cprintf("%04x: I am '%s'\n", sys_getenvid(), cur);
  8000df:	48 b8 ad 17 80 00 00 	movabs $0x8017ad,%rax
  8000e6:	00 00 00 
  8000e9:	ff d0                	callq  *%rax
  8000eb:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8000ef:	89 c6                	mov    %eax,%esi
  8000f1:	48 bf a5 22 80 00 00 	movabs $0x8022a5,%rdi
  8000f8:	00 00 00 
  8000fb:	b8 00 00 00 00       	mov    $0x0,%eax
  800100:	48 b9 45 03 80 00 00 	movabs $0x800345,%rcx
  800107:	00 00 00 
  80010a:	ff d1                	callq  *%rcx

	forkchild(cur, '0');
  80010c:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800110:	be 30 00 00 00       	mov    $0x30,%esi
  800115:	48 89 c7             	mov    %rax,%rdi
  800118:	48 b8 43 00 80 00 00 	movabs $0x800043,%rax
  80011f:	00 00 00 
  800122:	ff d0                	callq  *%rax
	forkchild(cur, '1');
  800124:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800128:	be 31 00 00 00       	mov    $0x31,%esi
  80012d:	48 89 c7             	mov    %rax,%rdi
  800130:	48 b8 43 00 80 00 00 	movabs $0x800043,%rax
  800137:	00 00 00 
  80013a:	ff d0                	callq  *%rax
}
  80013c:	c9                   	leaveq 
  80013d:	c3                   	retq   

000000000080013e <umain>:

void
umain(int argc, char **argv)
{
  80013e:	55                   	push   %rbp
  80013f:	48 89 e5             	mov    %rsp,%rbp
  800142:	48 83 ec 10          	sub    $0x10,%rsp
  800146:	89 7d fc             	mov    %edi,-0x4(%rbp)
  800149:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	forktree("");
  80014d:	48 bf b6 22 80 00 00 	movabs $0x8022b6,%rdi
  800154:	00 00 00 
  800157:	48 b8 d3 00 80 00 00 	movabs $0x8000d3,%rax
  80015e:	00 00 00 
  800161:	ff d0                	callq  *%rax
}
  800163:	c9                   	leaveq 
  800164:	c3                   	retq   

0000000000800165 <libmain>:
const volatile struct Env *thisenv;
const char *binaryname = "<unknown>";

void
libmain(int argc, char **argv)
{
  800165:	55                   	push   %rbp
  800166:	48 89 e5             	mov    %rsp,%rbp
  800169:	48 83 ec 20          	sub    $0x20,%rsp
  80016d:	89 7d ec             	mov    %edi,-0x14(%rbp)
  800170:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	// set thisenv to point at our Env structure in envs[].
	// LAB 3: Your code here.
	thisenv = 0;
  800174:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  80017b:	00 00 00 
  80017e:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
	envid_t id = sys_getenvid();
  800185:	48 b8 ad 17 80 00 00 	movabs $0x8017ad,%rax
  80018c:	00 00 00 
  80018f:	ff d0                	callq  *%rax
  800191:	89 45 fc             	mov    %eax,-0x4(%rbp)
        id = ENVX(id);
  800194:	81 65 fc ff 03 00 00 	andl   $0x3ff,-0x4(%rbp)
	thisenv = &envs[id];
  80019b:	8b 45 fc             	mov    -0x4(%rbp),%eax
  80019e:	48 63 d0             	movslq %eax,%rdx
  8001a1:	48 89 d0             	mov    %rdx,%rax
  8001a4:	48 c1 e0 03          	shl    $0x3,%rax
  8001a8:	48 01 d0             	add    %rdx,%rax
  8001ab:	48 c1 e0 05          	shl    $0x5,%rax
  8001af:	48 ba 00 00 80 00 80 	movabs $0x8000800000,%rdx
  8001b6:	00 00 00 
  8001b9:	48 01 c2             	add    %rax,%rdx
  8001bc:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  8001c3:	00 00 00 
  8001c6:	48 89 10             	mov    %rdx,(%rax)
	// save the name of the program so that panic() can use it
	if (argc > 0)
  8001c9:	83 7d ec 00          	cmpl   $0x0,-0x14(%rbp)
  8001cd:	7e 14                	jle    8001e3 <libmain+0x7e>
		binaryname = argv[0];
  8001cf:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8001d3:	48 8b 10             	mov    (%rax),%rdx
  8001d6:	48 b8 00 30 80 00 00 	movabs $0x803000,%rax
  8001dd:	00 00 00 
  8001e0:	48 89 10             	mov    %rdx,(%rax)

	// call user main routine
	umain(argc, argv);
  8001e3:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8001e7:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8001ea:	48 89 d6             	mov    %rdx,%rsi
  8001ed:	89 c7                	mov    %eax,%edi
  8001ef:	48 b8 3e 01 80 00 00 	movabs $0x80013e,%rax
  8001f6:	00 00 00 
  8001f9:	ff d0                	callq  *%rax
	
	//cprintf("\noutside\n");
	// exit gracefully
	exit();
  8001fb:	48 b8 09 02 80 00 00 	movabs $0x800209,%rax
  800202:	00 00 00 
  800205:	ff d0                	callq  *%rax
}
  800207:	c9                   	leaveq 
  800208:	c3                   	retq   

0000000000800209 <exit>:

#include <inc/lib.h>

void
exit(void)
{
  800209:	55                   	push   %rbp
  80020a:	48 89 e5             	mov    %rsp,%rbp
	sys_env_destroy(0);
  80020d:	bf 00 00 00 00       	mov    $0x0,%edi
  800212:	48 b8 69 17 80 00 00 	movabs $0x801769,%rax
  800219:	00 00 00 
  80021c:	ff d0                	callq  *%rax
}
  80021e:	5d                   	pop    %rbp
  80021f:	c3                   	retq   

0000000000800220 <putch>:
};


static void
putch(int ch, struct printbuf *b)
{
  800220:	55                   	push   %rbp
  800221:	48 89 e5             	mov    %rsp,%rbp
  800224:	48 83 ec 10          	sub    $0x10,%rsp
  800228:	89 7d fc             	mov    %edi,-0x4(%rbp)
  80022b:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	b->buf[b->idx++] = ch;
  80022f:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800233:	8b 00                	mov    (%rax),%eax
  800235:	8d 48 01             	lea    0x1(%rax),%ecx
  800238:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  80023c:	89 0a                	mov    %ecx,(%rdx)
  80023e:	8b 55 fc             	mov    -0x4(%rbp),%edx
  800241:	89 d1                	mov    %edx,%ecx
  800243:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800247:	48 98                	cltq   
  800249:	88 4c 02 08          	mov    %cl,0x8(%rdx,%rax,1)
	if (b->idx == 256-1) {
  80024d:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800251:	8b 00                	mov    (%rax),%eax
  800253:	3d ff 00 00 00       	cmp    $0xff,%eax
  800258:	75 2c                	jne    800286 <putch+0x66>
		sys_cputs(b->buf, b->idx);
  80025a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80025e:	8b 00                	mov    (%rax),%eax
  800260:	48 98                	cltq   
  800262:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800266:	48 83 c2 08          	add    $0x8,%rdx
  80026a:	48 89 c6             	mov    %rax,%rsi
  80026d:	48 89 d7             	mov    %rdx,%rdi
  800270:	48 b8 e1 16 80 00 00 	movabs $0x8016e1,%rax
  800277:	00 00 00 
  80027a:	ff d0                	callq  *%rax
		b->idx = 0;
  80027c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800280:	c7 00 00 00 00 00    	movl   $0x0,(%rax)
	}
	b->cnt++;
  800286:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80028a:	8b 40 04             	mov    0x4(%rax),%eax
  80028d:	8d 50 01             	lea    0x1(%rax),%edx
  800290:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800294:	89 50 04             	mov    %edx,0x4(%rax)
}
  800297:	c9                   	leaveq 
  800298:	c3                   	retq   

0000000000800299 <vcprintf>:

int
vcprintf(const char *fmt, va_list ap)
{
  800299:	55                   	push   %rbp
  80029a:	48 89 e5             	mov    %rsp,%rbp
  80029d:	48 81 ec 40 01 00 00 	sub    $0x140,%rsp
  8002a4:	48 89 bd c8 fe ff ff 	mov    %rdi,-0x138(%rbp)
  8002ab:	48 89 b5 c0 fe ff ff 	mov    %rsi,-0x140(%rbp)
	struct printbuf b;
	va_list aq;
	va_copy(aq,ap);
  8002b2:	48 8d 85 d8 fe ff ff 	lea    -0x128(%rbp),%rax
  8002b9:	48 8b 95 c0 fe ff ff 	mov    -0x140(%rbp),%rdx
  8002c0:	48 8b 0a             	mov    (%rdx),%rcx
  8002c3:	48 89 08             	mov    %rcx,(%rax)
  8002c6:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  8002ca:	48 89 48 08          	mov    %rcx,0x8(%rax)
  8002ce:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  8002d2:	48 89 50 10          	mov    %rdx,0x10(%rax)
	b.idx = 0;
  8002d6:	c7 85 f0 fe ff ff 00 	movl   $0x0,-0x110(%rbp)
  8002dd:	00 00 00 
	b.cnt = 0;
  8002e0:	c7 85 f4 fe ff ff 00 	movl   $0x0,-0x10c(%rbp)
  8002e7:	00 00 00 
	vprintfmt((void*)putch, &b, fmt, aq);
  8002ea:	48 8d 8d d8 fe ff ff 	lea    -0x128(%rbp),%rcx
  8002f1:	48 8b 95 c8 fe ff ff 	mov    -0x138(%rbp),%rdx
  8002f8:	48 8d 85 f0 fe ff ff 	lea    -0x110(%rbp),%rax
  8002ff:	48 89 c6             	mov    %rax,%rsi
  800302:	48 bf 20 02 80 00 00 	movabs $0x800220,%rdi
  800309:	00 00 00 
  80030c:	48 b8 f8 06 80 00 00 	movabs $0x8006f8,%rax
  800313:	00 00 00 
  800316:	ff d0                	callq  *%rax
	sys_cputs(b.buf, b.idx);
  800318:	8b 85 f0 fe ff ff    	mov    -0x110(%rbp),%eax
  80031e:	48 98                	cltq   
  800320:	48 8d 95 f0 fe ff ff 	lea    -0x110(%rbp),%rdx
  800327:	48 83 c2 08          	add    $0x8,%rdx
  80032b:	48 89 c6             	mov    %rax,%rsi
  80032e:	48 89 d7             	mov    %rdx,%rdi
  800331:	48 b8 e1 16 80 00 00 	movabs $0x8016e1,%rax
  800338:	00 00 00 
  80033b:	ff d0                	callq  *%rax
	va_end(aq);

	return b.cnt;
  80033d:	8b 85 f4 fe ff ff    	mov    -0x10c(%rbp),%eax
}
  800343:	c9                   	leaveq 
  800344:	c3                   	retq   

0000000000800345 <cprintf>:

int
cprintf(const char *fmt, ...)
{
  800345:	55                   	push   %rbp
  800346:	48 89 e5             	mov    %rsp,%rbp
  800349:	48 81 ec 00 01 00 00 	sub    $0x100,%rsp
  800350:	48 89 b5 58 ff ff ff 	mov    %rsi,-0xa8(%rbp)
  800357:	48 89 95 60 ff ff ff 	mov    %rdx,-0xa0(%rbp)
  80035e:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  800365:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  80036c:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  800373:	84 c0                	test   %al,%al
  800375:	74 20                	je     800397 <cprintf+0x52>
  800377:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  80037b:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  80037f:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  800383:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  800387:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  80038b:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  80038f:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  800393:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  800397:	48 89 bd 08 ff ff ff 	mov    %rdi,-0xf8(%rbp)
	va_list ap;
	int cnt;
	va_list aq;
	va_start(ap, fmt);
  80039e:	c7 85 30 ff ff ff 08 	movl   $0x8,-0xd0(%rbp)
  8003a5:	00 00 00 
  8003a8:	c7 85 34 ff ff ff 30 	movl   $0x30,-0xcc(%rbp)
  8003af:	00 00 00 
  8003b2:	48 8d 45 10          	lea    0x10(%rbp),%rax
  8003b6:	48 89 85 38 ff ff ff 	mov    %rax,-0xc8(%rbp)
  8003bd:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  8003c4:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
	va_copy(aq,ap);
  8003cb:	48 8d 85 18 ff ff ff 	lea    -0xe8(%rbp),%rax
  8003d2:	48 8d 95 30 ff ff ff 	lea    -0xd0(%rbp),%rdx
  8003d9:	48 8b 0a             	mov    (%rdx),%rcx
  8003dc:	48 89 08             	mov    %rcx,(%rax)
  8003df:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  8003e3:	48 89 48 08          	mov    %rcx,0x8(%rax)
  8003e7:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  8003eb:	48 89 50 10          	mov    %rdx,0x10(%rax)
	cnt = vcprintf(fmt, aq);
  8003ef:	48 8d 95 18 ff ff ff 	lea    -0xe8(%rbp),%rdx
  8003f6:	48 8b 85 08 ff ff ff 	mov    -0xf8(%rbp),%rax
  8003fd:	48 89 d6             	mov    %rdx,%rsi
  800400:	48 89 c7             	mov    %rax,%rdi
  800403:	48 b8 99 02 80 00 00 	movabs $0x800299,%rax
  80040a:	00 00 00 
  80040d:	ff d0                	callq  *%rax
  80040f:	89 85 4c ff ff ff    	mov    %eax,-0xb4(%rbp)
	va_end(aq);

	return cnt;
  800415:	8b 85 4c ff ff ff    	mov    -0xb4(%rbp),%eax
}
  80041b:	c9                   	leaveq 
  80041c:	c3                   	retq   

000000000080041d <printnum>:
 * using specified putch function and associated pointer putdat.
 */
static void
printnum(void (*putch)(int, void*), void *putdat,
	 unsigned long long num, unsigned base, int width, int padc)
{
  80041d:	55                   	push   %rbp
  80041e:	48 89 e5             	mov    %rsp,%rbp
  800421:	53                   	push   %rbx
  800422:	48 83 ec 38          	sub    $0x38,%rsp
  800426:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80042a:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  80042e:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  800432:	89 4d d4             	mov    %ecx,-0x2c(%rbp)
  800435:	44 89 45 d0          	mov    %r8d,-0x30(%rbp)
  800439:	44 89 4d cc          	mov    %r9d,-0x34(%rbp)
	// first recursively print all preceding (more significant) digits
	if (num >= base) {
  80043d:	8b 45 d4             	mov    -0x2c(%rbp),%eax
  800440:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  800444:	77 3b                	ja     800481 <printnum+0x64>
		printnum(putch, putdat, num / base, base, width - 1, padc);
  800446:	8b 45 d0             	mov    -0x30(%rbp),%eax
  800449:	44 8d 40 ff          	lea    -0x1(%rax),%r8d
  80044d:	8b 5d d4             	mov    -0x2c(%rbp),%ebx
  800450:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800454:	ba 00 00 00 00       	mov    $0x0,%edx
  800459:	48 f7 f3             	div    %rbx
  80045c:	48 89 c2             	mov    %rax,%rdx
  80045f:	8b 7d cc             	mov    -0x34(%rbp),%edi
  800462:	8b 4d d4             	mov    -0x2c(%rbp),%ecx
  800465:	48 8b 75 e0          	mov    -0x20(%rbp),%rsi
  800469:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80046d:	41 89 f9             	mov    %edi,%r9d
  800470:	48 89 c7             	mov    %rax,%rdi
  800473:	48 b8 1d 04 80 00 00 	movabs $0x80041d,%rax
  80047a:	00 00 00 
  80047d:	ff d0                	callq  *%rax
  80047f:	eb 1e                	jmp    80049f <printnum+0x82>
	} else {
		// print any needed pad characters before first digit
		while (--width > 0)
  800481:	eb 12                	jmp    800495 <printnum+0x78>
			putch(padc, putdat);
  800483:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  800487:	8b 55 cc             	mov    -0x34(%rbp),%edx
  80048a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80048e:	48 89 ce             	mov    %rcx,%rsi
  800491:	89 d7                	mov    %edx,%edi
  800493:	ff d0                	callq  *%rax
	// first recursively print all preceding (more significant) digits
	if (num >= base) {
		printnum(putch, putdat, num / base, base, width - 1, padc);
	} else {
		// print any needed pad characters before first digit
		while (--width > 0)
  800495:	83 6d d0 01          	subl   $0x1,-0x30(%rbp)
  800499:	83 7d d0 00          	cmpl   $0x0,-0x30(%rbp)
  80049d:	7f e4                	jg     800483 <printnum+0x66>
			putch(padc, putdat);
	}

	// then print this (the least significant) digit
	putch("0123456789abcdef"[num % base], putdat);
  80049f:	8b 4d d4             	mov    -0x2c(%rbp),%ecx
  8004a2:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004a6:	ba 00 00 00 00       	mov    $0x0,%edx
  8004ab:	48 f7 f1             	div    %rcx
  8004ae:	48 89 d0             	mov    %rdx,%rax
  8004b1:	48 ba d0 23 80 00 00 	movabs $0x8023d0,%rdx
  8004b8:	00 00 00 
  8004bb:	0f b6 04 02          	movzbl (%rdx,%rax,1),%eax
  8004bf:	0f be d0             	movsbl %al,%edx
  8004c2:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  8004c6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004ca:	48 89 ce             	mov    %rcx,%rsi
  8004cd:	89 d7                	mov    %edx,%edi
  8004cf:	ff d0                	callq  *%rax
}
  8004d1:	48 83 c4 38          	add    $0x38,%rsp
  8004d5:	5b                   	pop    %rbx
  8004d6:	5d                   	pop    %rbp
  8004d7:	c3                   	retq   

00000000008004d8 <getuint>:

// Get an unsigned int of various possible sizes from a varargs list,
// depending on the lflag parameter.
static unsigned long long
getuint(va_list *ap, int lflag)
{
  8004d8:	55                   	push   %rbp
  8004d9:	48 89 e5             	mov    %rsp,%rbp
  8004dc:	48 83 ec 1c          	sub    $0x1c,%rsp
  8004e0:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004e4:	89 75 e4             	mov    %esi,-0x1c(%rbp)
	unsigned long long x;    
	if (lflag >= 2)
  8004e7:	83 7d e4 01          	cmpl   $0x1,-0x1c(%rbp)
  8004eb:	7e 52                	jle    80053f <getuint+0x67>
		x= va_arg(*ap, unsigned long long);
  8004ed:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004f1:	8b 00                	mov    (%rax),%eax
  8004f3:	83 f8 30             	cmp    $0x30,%eax
  8004f6:	73 24                	jae    80051c <getuint+0x44>
  8004f8:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004fc:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800500:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800504:	8b 00                	mov    (%rax),%eax
  800506:	89 c0                	mov    %eax,%eax
  800508:	48 01 d0             	add    %rdx,%rax
  80050b:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80050f:	8b 12                	mov    (%rdx),%edx
  800511:	8d 4a 08             	lea    0x8(%rdx),%ecx
  800514:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800518:	89 0a                	mov    %ecx,(%rdx)
  80051a:	eb 17                	jmp    800533 <getuint+0x5b>
  80051c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800520:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800524:	48 89 d0             	mov    %rdx,%rax
  800527:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  80052b:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80052f:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  800533:	48 8b 00             	mov    (%rax),%rax
  800536:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  80053a:	e9 a3 00 00 00       	jmpq   8005e2 <getuint+0x10a>
	else if (lflag)
  80053f:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  800543:	74 4f                	je     800594 <getuint+0xbc>
		x= va_arg(*ap, unsigned long);
  800545:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800549:	8b 00                	mov    (%rax),%eax
  80054b:	83 f8 30             	cmp    $0x30,%eax
  80054e:	73 24                	jae    800574 <getuint+0x9c>
  800550:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800554:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800558:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80055c:	8b 00                	mov    (%rax),%eax
  80055e:	89 c0                	mov    %eax,%eax
  800560:	48 01 d0             	add    %rdx,%rax
  800563:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800567:	8b 12                	mov    (%rdx),%edx
  800569:	8d 4a 08             	lea    0x8(%rdx),%ecx
  80056c:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800570:	89 0a                	mov    %ecx,(%rdx)
  800572:	eb 17                	jmp    80058b <getuint+0xb3>
  800574:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800578:	48 8b 50 08          	mov    0x8(%rax),%rdx
  80057c:	48 89 d0             	mov    %rdx,%rax
  80057f:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  800583:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800587:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  80058b:	48 8b 00             	mov    (%rax),%rax
  80058e:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800592:	eb 4e                	jmp    8005e2 <getuint+0x10a>
	else
		x= va_arg(*ap, unsigned int);
  800594:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800598:	8b 00                	mov    (%rax),%eax
  80059a:	83 f8 30             	cmp    $0x30,%eax
  80059d:	73 24                	jae    8005c3 <getuint+0xeb>
  80059f:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8005a3:	48 8b 50 10          	mov    0x10(%rax),%rdx
  8005a7:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8005ab:	8b 00                	mov    (%rax),%eax
  8005ad:	89 c0                	mov    %eax,%eax
  8005af:	48 01 d0             	add    %rdx,%rax
  8005b2:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8005b6:	8b 12                	mov    (%rdx),%edx
  8005b8:	8d 4a 08             	lea    0x8(%rdx),%ecx
  8005bb:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8005bf:	89 0a                	mov    %ecx,(%rdx)
  8005c1:	eb 17                	jmp    8005da <getuint+0x102>
  8005c3:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8005c7:	48 8b 50 08          	mov    0x8(%rax),%rdx
  8005cb:	48 89 d0             	mov    %rdx,%rax
  8005ce:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  8005d2:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8005d6:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  8005da:	8b 00                	mov    (%rax),%eax
  8005dc:	89 c0                	mov    %eax,%eax
  8005de:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	return x;
  8005e2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8005e6:	c9                   	leaveq 
  8005e7:	c3                   	retq   

00000000008005e8 <getint>:

// Same as getuint but signed - can't use getuint
// because of sign extension
static long long
getint(va_list *ap, int lflag)
{
  8005e8:	55                   	push   %rbp
  8005e9:	48 89 e5             	mov    %rsp,%rbp
  8005ec:	48 83 ec 1c          	sub    $0x1c,%rsp
  8005f0:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8005f4:	89 75 e4             	mov    %esi,-0x1c(%rbp)
	long long x;
	if (lflag >= 2)
  8005f7:	83 7d e4 01          	cmpl   $0x1,-0x1c(%rbp)
  8005fb:	7e 52                	jle    80064f <getint+0x67>
		x=va_arg(*ap, long long);
  8005fd:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800601:	8b 00                	mov    (%rax),%eax
  800603:	83 f8 30             	cmp    $0x30,%eax
  800606:	73 24                	jae    80062c <getint+0x44>
  800608:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80060c:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800610:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800614:	8b 00                	mov    (%rax),%eax
  800616:	89 c0                	mov    %eax,%eax
  800618:	48 01 d0             	add    %rdx,%rax
  80061b:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80061f:	8b 12                	mov    (%rdx),%edx
  800621:	8d 4a 08             	lea    0x8(%rdx),%ecx
  800624:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800628:	89 0a                	mov    %ecx,(%rdx)
  80062a:	eb 17                	jmp    800643 <getint+0x5b>
  80062c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800630:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800634:	48 89 d0             	mov    %rdx,%rax
  800637:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  80063b:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80063f:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  800643:	48 8b 00             	mov    (%rax),%rax
  800646:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  80064a:	e9 a3 00 00 00       	jmpq   8006f2 <getint+0x10a>
	else if (lflag)
  80064f:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  800653:	74 4f                	je     8006a4 <getint+0xbc>
		x=va_arg(*ap, long);
  800655:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800659:	8b 00                	mov    (%rax),%eax
  80065b:	83 f8 30             	cmp    $0x30,%eax
  80065e:	73 24                	jae    800684 <getint+0x9c>
  800660:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800664:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800668:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80066c:	8b 00                	mov    (%rax),%eax
  80066e:	89 c0                	mov    %eax,%eax
  800670:	48 01 d0             	add    %rdx,%rax
  800673:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800677:	8b 12                	mov    (%rdx),%edx
  800679:	8d 4a 08             	lea    0x8(%rdx),%ecx
  80067c:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800680:	89 0a                	mov    %ecx,(%rdx)
  800682:	eb 17                	jmp    80069b <getint+0xb3>
  800684:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800688:	48 8b 50 08          	mov    0x8(%rax),%rdx
  80068c:	48 89 d0             	mov    %rdx,%rax
  80068f:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  800693:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800697:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  80069b:	48 8b 00             	mov    (%rax),%rax
  80069e:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8006a2:	eb 4e                	jmp    8006f2 <getint+0x10a>
	else
		x=va_arg(*ap, int);
  8006a4:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8006a8:	8b 00                	mov    (%rax),%eax
  8006aa:	83 f8 30             	cmp    $0x30,%eax
  8006ad:	73 24                	jae    8006d3 <getint+0xeb>
  8006af:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8006b3:	48 8b 50 10          	mov    0x10(%rax),%rdx
  8006b7:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8006bb:	8b 00                	mov    (%rax),%eax
  8006bd:	89 c0                	mov    %eax,%eax
  8006bf:	48 01 d0             	add    %rdx,%rax
  8006c2:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8006c6:	8b 12                	mov    (%rdx),%edx
  8006c8:	8d 4a 08             	lea    0x8(%rdx),%ecx
  8006cb:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8006cf:	89 0a                	mov    %ecx,(%rdx)
  8006d1:	eb 17                	jmp    8006ea <getint+0x102>
  8006d3:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8006d7:	48 8b 50 08          	mov    0x8(%rax),%rdx
  8006db:	48 89 d0             	mov    %rdx,%rax
  8006de:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  8006e2:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8006e6:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  8006ea:	8b 00                	mov    (%rax),%eax
  8006ec:	48 98                	cltq   
  8006ee:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	return x;
  8006f2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8006f6:	c9                   	leaveq 
  8006f7:	c3                   	retq   

00000000008006f8 <vprintfmt>:
// Main function to format and print a string.
void printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...);

void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap)
{
  8006f8:	55                   	push   %rbp
  8006f9:	48 89 e5             	mov    %rsp,%rbp
  8006fc:	41 54                	push   %r12
  8006fe:	53                   	push   %rbx
  8006ff:	48 83 ec 60          	sub    $0x60,%rsp
  800703:	48 89 7d a8          	mov    %rdi,-0x58(%rbp)
  800707:	48 89 75 a0          	mov    %rsi,-0x60(%rbp)
  80070b:	48 89 55 98          	mov    %rdx,-0x68(%rbp)
  80070f:	48 89 4d 90          	mov    %rcx,-0x70(%rbp)
	register int ch, err;
	unsigned long long num;
	int base, lflag, width, precision, altflag;
	char padc;
	va_list aq;
	va_copy(aq,ap);
  800713:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  800717:	48 8b 55 90          	mov    -0x70(%rbp),%rdx
  80071b:	48 8b 0a             	mov    (%rdx),%rcx
  80071e:	48 89 08             	mov    %rcx,(%rax)
  800721:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800725:	48 89 48 08          	mov    %rcx,0x8(%rax)
  800729:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  80072d:	48 89 50 10          	mov    %rdx,0x10(%rax)
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
   
		while ((ch = *(unsigned char *) fmt++) != '%') {
  800731:	eb 17                	jmp    80074a <vprintfmt+0x52>
			if (ch == '\0')
  800733:	85 db                	test   %ebx,%ebx
  800735:	0f 84 cc 04 00 00    	je     800c07 <vprintfmt+0x50f>
                }
#endif

			  return;
			}
			putch(ch, putdat);
  80073b:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80073f:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800743:	48 89 d6             	mov    %rdx,%rsi
  800746:	89 df                	mov    %ebx,%edi
  800748:	ff d0                	callq  *%rax
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
   
		while ((ch = *(unsigned char *) fmt++) != '%') {
  80074a:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  80074e:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800752:	48 89 55 98          	mov    %rdx,-0x68(%rbp)
  800756:	0f b6 00             	movzbl (%rax),%eax
  800759:	0f b6 d8             	movzbl %al,%ebx
  80075c:	83 fb 25             	cmp    $0x25,%ebx
  80075f:	75 d2                	jne    800733 <vprintfmt+0x3b>
			  return;
			}
			putch(ch, putdat);
		}
		// Process a %-escape sequence
		padc = ' ';
  800761:	c6 45 d3 20          	movb   $0x20,-0x2d(%rbp)
		width = -1;
  800765:	c7 45 dc ff ff ff ff 	movl   $0xffffffff,-0x24(%rbp)
		precision = -1;
  80076c:	c7 45 d8 ff ff ff ff 	movl   $0xffffffff,-0x28(%rbp)
		lflag = 0;
  800773:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%rbp)
		altflag = 0;
  80077a:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%rbp)
	reswitch:
		switch (ch = *(unsigned char *) fmt++) {
  800781:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800785:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800789:	48 89 55 98          	mov    %rdx,-0x68(%rbp)
  80078d:	0f b6 00             	movzbl (%rax),%eax
  800790:	0f b6 d8             	movzbl %al,%ebx
  800793:	8d 43 dd             	lea    -0x23(%rbx),%eax
  800796:	83 f8 55             	cmp    $0x55,%eax
  800799:	0f 87 34 04 00 00    	ja     800bd3 <vprintfmt+0x4db>
  80079f:	89 c0                	mov    %eax,%eax
  8007a1:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8007a8:	00 
  8007a9:	48 b8 f8 23 80 00 00 	movabs $0x8023f8,%rax
  8007b0:	00 00 00 
  8007b3:	48 01 d0             	add    %rdx,%rax
  8007b6:	48 8b 00             	mov    (%rax),%rax
  8007b9:	ff e0                	jmpq   *%rax

		// flag to pad on the right
		case '-':
			padc = '-';
  8007bb:	c6 45 d3 2d          	movb   $0x2d,-0x2d(%rbp)
			goto reswitch;
  8007bf:	eb c0                	jmp    800781 <vprintfmt+0x89>

		// flag to pad with 0's instead of spaces
		case '0':
			padc = '0';
  8007c1:	c6 45 d3 30          	movb   $0x30,-0x2d(%rbp)
			goto reswitch;
  8007c5:	eb ba                	jmp    800781 <vprintfmt+0x89>
		case '5':
		case '6':
		case '7':
		case '8':
		case '9':
			for (precision = 0; ; ++fmt) {
  8007c7:	c7 45 d8 00 00 00 00 	movl   $0x0,-0x28(%rbp)
				precision = precision * 10 + ch - '0';
  8007ce:	8b 55 d8             	mov    -0x28(%rbp),%edx
  8007d1:	89 d0                	mov    %edx,%eax
  8007d3:	c1 e0 02             	shl    $0x2,%eax
  8007d6:	01 d0                	add    %edx,%eax
  8007d8:	01 c0                	add    %eax,%eax
  8007da:	01 d8                	add    %ebx,%eax
  8007dc:	83 e8 30             	sub    $0x30,%eax
  8007df:	89 45 d8             	mov    %eax,-0x28(%rbp)
				ch = *fmt;
  8007e2:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8007e6:	0f b6 00             	movzbl (%rax),%eax
  8007e9:	0f be d8             	movsbl %al,%ebx
				if (ch < '0' || ch > '9')
  8007ec:	83 fb 2f             	cmp    $0x2f,%ebx
  8007ef:	7e 0c                	jle    8007fd <vprintfmt+0x105>
  8007f1:	83 fb 39             	cmp    $0x39,%ebx
  8007f4:	7f 07                	jg     8007fd <vprintfmt+0x105>
		case '5':
		case '6':
		case '7':
		case '8':
		case '9':
			for (precision = 0; ; ++fmt) {
  8007f6:	48 83 45 98 01       	addq   $0x1,-0x68(%rbp)
				precision = precision * 10 + ch - '0';
				ch = *fmt;
				if (ch < '0' || ch > '9')
					break;
			}
  8007fb:	eb d1                	jmp    8007ce <vprintfmt+0xd6>
			goto process_precision;
  8007fd:	eb 58                	jmp    800857 <vprintfmt+0x15f>

		case '*':
			precision = va_arg(aq, int);
  8007ff:	8b 45 b8             	mov    -0x48(%rbp),%eax
  800802:	83 f8 30             	cmp    $0x30,%eax
  800805:	73 17                	jae    80081e <vprintfmt+0x126>
  800807:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  80080b:	8b 45 b8             	mov    -0x48(%rbp),%eax
  80080e:	89 c0                	mov    %eax,%eax
  800810:	48 01 d0             	add    %rdx,%rax
  800813:	8b 55 b8             	mov    -0x48(%rbp),%edx
  800816:	83 c2 08             	add    $0x8,%edx
  800819:	89 55 b8             	mov    %edx,-0x48(%rbp)
  80081c:	eb 0f                	jmp    80082d <vprintfmt+0x135>
  80081e:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800822:	48 89 d0             	mov    %rdx,%rax
  800825:	48 83 c2 08          	add    $0x8,%rdx
  800829:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  80082d:	8b 00                	mov    (%rax),%eax
  80082f:	89 45 d8             	mov    %eax,-0x28(%rbp)
			goto process_precision;
  800832:	eb 23                	jmp    800857 <vprintfmt+0x15f>

		case '.':
			if (width < 0)
  800834:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800838:	79 0c                	jns    800846 <vprintfmt+0x14e>
				width = 0;
  80083a:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%rbp)
			goto reswitch;
  800841:	e9 3b ff ff ff       	jmpq   800781 <vprintfmt+0x89>
  800846:	e9 36 ff ff ff       	jmpq   800781 <vprintfmt+0x89>

		case '#':
			altflag = 1;
  80084b:	c7 45 d4 01 00 00 00 	movl   $0x1,-0x2c(%rbp)
			goto reswitch;
  800852:	e9 2a ff ff ff       	jmpq   800781 <vprintfmt+0x89>

		process_precision:
			if (width < 0)
  800857:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  80085b:	79 12                	jns    80086f <vprintfmt+0x177>
				width = precision, precision = -1;
  80085d:	8b 45 d8             	mov    -0x28(%rbp),%eax
  800860:	89 45 dc             	mov    %eax,-0x24(%rbp)
  800863:	c7 45 d8 ff ff ff ff 	movl   $0xffffffff,-0x28(%rbp)
			goto reswitch;
  80086a:	e9 12 ff ff ff       	jmpq   800781 <vprintfmt+0x89>
  80086f:	e9 0d ff ff ff       	jmpq   800781 <vprintfmt+0x89>

		// long flag (doubled for long long)
		case 'l':
			lflag++;
  800874:	83 45 e0 01          	addl   $0x1,-0x20(%rbp)
			goto reswitch;
  800878:	e9 04 ff ff ff       	jmpq   800781 <vprintfmt+0x89>
	          putch(ch, putdat);
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
			putch(va_arg(aq, int), putdat);
  80087d:	8b 45 b8             	mov    -0x48(%rbp),%eax
  800880:	83 f8 30             	cmp    $0x30,%eax
  800883:	73 17                	jae    80089c <vprintfmt+0x1a4>
  800885:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800889:	8b 45 b8             	mov    -0x48(%rbp),%eax
  80088c:	89 c0                	mov    %eax,%eax
  80088e:	48 01 d0             	add    %rdx,%rax
  800891:	8b 55 b8             	mov    -0x48(%rbp),%edx
  800894:	83 c2 08             	add    $0x8,%edx
  800897:	89 55 b8             	mov    %edx,-0x48(%rbp)
  80089a:	eb 0f                	jmp    8008ab <vprintfmt+0x1b3>
  80089c:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  8008a0:	48 89 d0             	mov    %rdx,%rax
  8008a3:	48 83 c2 08          	add    $0x8,%rdx
  8008a7:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  8008ab:	8b 10                	mov    (%rax),%edx
  8008ad:	48 8b 4d a0          	mov    -0x60(%rbp),%rcx
  8008b1:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8008b5:	48 89 ce             	mov    %rcx,%rsi
  8008b8:	89 d7                	mov    %edx,%edi
  8008ba:	ff d0                	callq  *%rax
	          putch(ch, putdat);
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
			break;
  8008bc:	e9 40 03 00 00       	jmpq   800c01 <vprintfmt+0x509>

		// error message
		case 'e':
			err = va_arg(aq, int);
  8008c1:	8b 45 b8             	mov    -0x48(%rbp),%eax
  8008c4:	83 f8 30             	cmp    $0x30,%eax
  8008c7:	73 17                	jae    8008e0 <vprintfmt+0x1e8>
  8008c9:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  8008cd:	8b 45 b8             	mov    -0x48(%rbp),%eax
  8008d0:	89 c0                	mov    %eax,%eax
  8008d2:	48 01 d0             	add    %rdx,%rax
  8008d5:	8b 55 b8             	mov    -0x48(%rbp),%edx
  8008d8:	83 c2 08             	add    $0x8,%edx
  8008db:	89 55 b8             	mov    %edx,-0x48(%rbp)
  8008de:	eb 0f                	jmp    8008ef <vprintfmt+0x1f7>
  8008e0:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  8008e4:	48 89 d0             	mov    %rdx,%rax
  8008e7:	48 83 c2 08          	add    $0x8,%rdx
  8008eb:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  8008ef:	8b 18                	mov    (%rax),%ebx
			if (err < 0)
  8008f1:	85 db                	test   %ebx,%ebx
  8008f3:	79 02                	jns    8008f7 <vprintfmt+0x1ff>
				err = -err;
  8008f5:	f7 db                	neg    %ebx
			if (err >= MAXERROR || (p = error_string[err]) == NULL)
  8008f7:	83 fb 09             	cmp    $0x9,%ebx
  8008fa:	7f 16                	jg     800912 <vprintfmt+0x21a>
  8008fc:	48 b8 80 23 80 00 00 	movabs $0x802380,%rax
  800903:	00 00 00 
  800906:	48 63 d3             	movslq %ebx,%rdx
  800909:	4c 8b 24 d0          	mov    (%rax,%rdx,8),%r12
  80090d:	4d 85 e4             	test   %r12,%r12
  800910:	75 2e                	jne    800940 <vprintfmt+0x248>
				printfmt(putch, putdat, "error %d", err);
  800912:	48 8b 75 a0          	mov    -0x60(%rbp),%rsi
  800916:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80091a:	89 d9                	mov    %ebx,%ecx
  80091c:	48 ba e1 23 80 00 00 	movabs $0x8023e1,%rdx
  800923:	00 00 00 
  800926:	48 89 c7             	mov    %rax,%rdi
  800929:	b8 00 00 00 00       	mov    $0x0,%eax
  80092e:	49 b8 10 0c 80 00 00 	movabs $0x800c10,%r8
  800935:	00 00 00 
  800938:	41 ff d0             	callq  *%r8
			else
				printfmt(putch, putdat, "%s", p);
			break;
  80093b:	e9 c1 02 00 00       	jmpq   800c01 <vprintfmt+0x509>
			if (err < 0)
				err = -err;
			if (err >= MAXERROR || (p = error_string[err]) == NULL)
				printfmt(putch, putdat, "error %d", err);
			else
				printfmt(putch, putdat, "%s", p);
  800940:	48 8b 75 a0          	mov    -0x60(%rbp),%rsi
  800944:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800948:	4c 89 e1             	mov    %r12,%rcx
  80094b:	48 ba ea 23 80 00 00 	movabs $0x8023ea,%rdx
  800952:	00 00 00 
  800955:	48 89 c7             	mov    %rax,%rdi
  800958:	b8 00 00 00 00       	mov    $0x0,%eax
  80095d:	49 b8 10 0c 80 00 00 	movabs $0x800c10,%r8
  800964:	00 00 00 
  800967:	41 ff d0             	callq  *%r8
			break;
  80096a:	e9 92 02 00 00       	jmpq   800c01 <vprintfmt+0x509>
	          putch(ch, putdat);
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
			if ((p = va_arg(aq, char *)) == NULL)
  80096f:	8b 45 b8             	mov    -0x48(%rbp),%eax
  800972:	83 f8 30             	cmp    $0x30,%eax
  800975:	73 17                	jae    80098e <vprintfmt+0x296>
  800977:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  80097b:	8b 45 b8             	mov    -0x48(%rbp),%eax
  80097e:	89 c0                	mov    %eax,%eax
  800980:	48 01 d0             	add    %rdx,%rax
  800983:	8b 55 b8             	mov    -0x48(%rbp),%edx
  800986:	83 c2 08             	add    $0x8,%edx
  800989:	89 55 b8             	mov    %edx,-0x48(%rbp)
  80098c:	eb 0f                	jmp    80099d <vprintfmt+0x2a5>
  80098e:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800992:	48 89 d0             	mov    %rdx,%rax
  800995:	48 83 c2 08          	add    $0x8,%rdx
  800999:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  80099d:	4c 8b 20             	mov    (%rax),%r12
  8009a0:	4d 85 e4             	test   %r12,%r12
  8009a3:	75 0a                	jne    8009af <vprintfmt+0x2b7>
				p = "(null)";
  8009a5:	49 bc ed 23 80 00 00 	movabs $0x8023ed,%r12
  8009ac:	00 00 00 
			if (width > 0 && padc != '-')
  8009af:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  8009b3:	7e 3f                	jle    8009f4 <vprintfmt+0x2fc>
  8009b5:	80 7d d3 2d          	cmpb   $0x2d,-0x2d(%rbp)
  8009b9:	74 39                	je     8009f4 <vprintfmt+0x2fc>
				for (width -= strnlen(p, precision); width > 0; width--)
  8009bb:	8b 45 d8             	mov    -0x28(%rbp),%eax
  8009be:	48 98                	cltq   
  8009c0:	48 89 c6             	mov    %rax,%rsi
  8009c3:	4c 89 e7             	mov    %r12,%rdi
  8009c6:	48 b8 bc 0e 80 00 00 	movabs $0x800ebc,%rax
  8009cd:	00 00 00 
  8009d0:	ff d0                	callq  *%rax
  8009d2:	29 45 dc             	sub    %eax,-0x24(%rbp)
  8009d5:	eb 17                	jmp    8009ee <vprintfmt+0x2f6>
					putch(padc, putdat);
  8009d7:	0f be 55 d3          	movsbl -0x2d(%rbp),%edx
  8009db:	48 8b 4d a0          	mov    -0x60(%rbp),%rcx
  8009df:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8009e3:	48 89 ce             	mov    %rcx,%rsi
  8009e6:	89 d7                	mov    %edx,%edi
  8009e8:	ff d0                	callq  *%rax
                }
#endif
			if ((p = va_arg(aq, char *)) == NULL)
				p = "(null)";
			if (width > 0 && padc != '-')
				for (width -= strnlen(p, precision); width > 0; width--)
  8009ea:	83 6d dc 01          	subl   $0x1,-0x24(%rbp)
  8009ee:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  8009f2:	7f e3                	jg     8009d7 <vprintfmt+0x2df>
					putch(padc, putdat);
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
  8009f4:	eb 37                	jmp    800a2d <vprintfmt+0x335>
				if (altflag && (ch < ' ' || ch > '~'))
  8009f6:	83 7d d4 00          	cmpl   $0x0,-0x2c(%rbp)
  8009fa:	74 1e                	je     800a1a <vprintfmt+0x322>
  8009fc:	83 fb 1f             	cmp    $0x1f,%ebx
  8009ff:	7e 05                	jle    800a06 <vprintfmt+0x30e>
  800a01:	83 fb 7e             	cmp    $0x7e,%ebx
  800a04:	7e 14                	jle    800a1a <vprintfmt+0x322>
					putch('?', putdat);
  800a06:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800a0a:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800a0e:	48 89 d6             	mov    %rdx,%rsi
  800a11:	bf 3f 00 00 00       	mov    $0x3f,%edi
  800a16:	ff d0                	callq  *%rax
  800a18:	eb 0f                	jmp    800a29 <vprintfmt+0x331>
				else
					putch(ch, putdat);
  800a1a:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800a1e:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800a22:	48 89 d6             	mov    %rdx,%rsi
  800a25:	89 df                	mov    %ebx,%edi
  800a27:	ff d0                	callq  *%rax
			if ((p = va_arg(aq, char *)) == NULL)
				p = "(null)";
			if (width > 0 && padc != '-')
				for (width -= strnlen(p, precision); width > 0; width--)
					putch(padc, putdat);
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
  800a29:	83 6d dc 01          	subl   $0x1,-0x24(%rbp)
  800a2d:	4c 89 e0             	mov    %r12,%rax
  800a30:	4c 8d 60 01          	lea    0x1(%rax),%r12
  800a34:	0f b6 00             	movzbl (%rax),%eax
  800a37:	0f be d8             	movsbl %al,%ebx
  800a3a:	85 db                	test   %ebx,%ebx
  800a3c:	74 10                	je     800a4e <vprintfmt+0x356>
  800a3e:	83 7d d8 00          	cmpl   $0x0,-0x28(%rbp)
  800a42:	78 b2                	js     8009f6 <vprintfmt+0x2fe>
  800a44:	83 6d d8 01          	subl   $0x1,-0x28(%rbp)
  800a48:	83 7d d8 00          	cmpl   $0x0,-0x28(%rbp)
  800a4c:	79 a8                	jns    8009f6 <vprintfmt+0x2fe>
				if (altflag && (ch < ' ' || ch > '~'))
					putch('?', putdat);
				else
					putch(ch, putdat);
			for (; width > 0; width--)
  800a4e:	eb 16                	jmp    800a66 <vprintfmt+0x36e>
				putch(' ', putdat);
  800a50:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800a54:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800a58:	48 89 d6             	mov    %rdx,%rsi
  800a5b:	bf 20 00 00 00       	mov    $0x20,%edi
  800a60:	ff d0                	callq  *%rax
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
				if (altflag && (ch < ' ' || ch > '~'))
					putch('?', putdat);
				else
					putch(ch, putdat);
			for (; width > 0; width--)
  800a62:	83 6d dc 01          	subl   $0x1,-0x24(%rbp)
  800a66:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800a6a:	7f e4                	jg     800a50 <vprintfmt+0x358>
	          putch(ch, putdat);
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
			break;
  800a6c:	e9 90 01 00 00       	jmpq   800c01 <vprintfmt+0x509>
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif

			num = getint(&aq, 3);
  800a71:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  800a75:	be 03 00 00 00       	mov    $0x3,%esi
  800a7a:	48 89 c7             	mov    %rax,%rdi
  800a7d:	48 b8 e8 05 80 00 00 	movabs $0x8005e8,%rax
  800a84:	00 00 00 
  800a87:	ff d0                	callq  *%rax
  800a89:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			if ((long long) num < 0) {
  800a8d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800a91:	48 85 c0             	test   %rax,%rax
  800a94:	79 1d                	jns    800ab3 <vprintfmt+0x3bb>
				putch('-', putdat);
  800a96:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800a9a:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800a9e:	48 89 d6             	mov    %rdx,%rsi
  800aa1:	bf 2d 00 00 00       	mov    $0x2d,%edi
  800aa6:	ff d0                	callq  *%rax
				num = -(long long) num;
  800aa8:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800aac:	48 f7 d8             	neg    %rax
  800aaf:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			}
			base = 10;
  800ab3:	c7 45 e4 0a 00 00 00 	movl   $0xa,-0x1c(%rbp)
			goto number;
  800aba:	e9 d5 00 00 00       	jmpq   800b94 <vprintfmt+0x49c>
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
			
			num = getuint(&aq, 3);
  800abf:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  800ac3:	be 03 00 00 00       	mov    $0x3,%esi
  800ac8:	48 89 c7             	mov    %rax,%rdi
  800acb:	48 b8 d8 04 80 00 00 	movabs $0x8004d8,%rax
  800ad2:	00 00 00 
  800ad5:	ff d0                	callq  *%rax
  800ad7:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			base = 10;
  800adb:	c7 45 e4 0a 00 00 00 	movl   $0xa,-0x1c(%rbp)
			goto number;
  800ae2:	e9 ad 00 00 00       	jmpq   800b94 <vprintfmt+0x49c>
                  ch = *(unsigned char *) color;
                }
#endif

			// Replace this with your code.
		        num = getuint(&aq, 3);
  800ae7:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  800aeb:	be 03 00 00 00       	mov    $0x3,%esi
  800af0:	48 89 c7             	mov    %rax,%rdi
  800af3:	48 b8 d8 04 80 00 00 	movabs $0x8004d8,%rax
  800afa:	00 00 00 
  800afd:	ff d0                	callq  *%rax
  800aff:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			base = 8;
  800b03:	c7 45 e4 08 00 00 00 	movl   $0x8,-0x1c(%rbp)
			goto number;
  800b0a:	e9 85 00 00 00       	jmpq   800b94 <vprintfmt+0x49c>
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif

			putch('0', putdat);
  800b0f:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800b13:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800b17:	48 89 d6             	mov    %rdx,%rsi
  800b1a:	bf 30 00 00 00       	mov    $0x30,%edi
  800b1f:	ff d0                	callq  *%rax
			putch('x', putdat);
  800b21:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800b25:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800b29:	48 89 d6             	mov    %rdx,%rsi
  800b2c:	bf 78 00 00 00       	mov    $0x78,%edi
  800b31:	ff d0                	callq  *%rax
			num = (unsigned long long)
				(uintptr_t) va_arg(aq, void *);
  800b33:	8b 45 b8             	mov    -0x48(%rbp),%eax
  800b36:	83 f8 30             	cmp    $0x30,%eax
  800b39:	73 17                	jae    800b52 <vprintfmt+0x45a>
  800b3b:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800b3f:	8b 45 b8             	mov    -0x48(%rbp),%eax
  800b42:	89 c0                	mov    %eax,%eax
  800b44:	48 01 d0             	add    %rdx,%rax
  800b47:	8b 55 b8             	mov    -0x48(%rbp),%edx
  800b4a:	83 c2 08             	add    $0x8,%edx
  800b4d:	89 55 b8             	mov    %edx,-0x48(%rbp)
                }
#endif

			putch('0', putdat);
			putch('x', putdat);
			num = (unsigned long long)
  800b50:	eb 0f                	jmp    800b61 <vprintfmt+0x469>
				(uintptr_t) va_arg(aq, void *);
  800b52:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800b56:	48 89 d0             	mov    %rdx,%rax
  800b59:	48 83 c2 08          	add    $0x8,%rdx
  800b5d:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  800b61:	48 8b 00             	mov    (%rax),%rax
                }
#endif

			putch('0', putdat);
			putch('x', putdat);
			num = (unsigned long long)
  800b64:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
				(uintptr_t) va_arg(aq, void *);
			base = 16;
  800b68:	c7 45 e4 10 00 00 00 	movl   $0x10,-0x1c(%rbp)
			goto number;
  800b6f:	eb 23                	jmp    800b94 <vprintfmt+0x49c>
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif

			num = getuint(&aq, 3);
  800b71:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  800b75:	be 03 00 00 00       	mov    $0x3,%esi
  800b7a:	48 89 c7             	mov    %rax,%rdi
  800b7d:	48 b8 d8 04 80 00 00 	movabs $0x8004d8,%rax
  800b84:	00 00 00 
  800b87:	ff d0                	callq  *%rax
  800b89:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			base = 16;
  800b8d:	c7 45 e4 10 00 00 00 	movl   $0x10,-0x1c(%rbp)
		number:

			printnum(putch, putdat, num, base, width, padc);
  800b94:	44 0f be 45 d3       	movsbl -0x2d(%rbp),%r8d
  800b99:	8b 4d e4             	mov    -0x1c(%rbp),%ecx
  800b9c:	8b 7d dc             	mov    -0x24(%rbp),%edi
  800b9f:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800ba3:	48 8b 75 a0          	mov    -0x60(%rbp),%rsi
  800ba7:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800bab:	45 89 c1             	mov    %r8d,%r9d
  800bae:	41 89 f8             	mov    %edi,%r8d
  800bb1:	48 89 c7             	mov    %rax,%rdi
  800bb4:	48 b8 1d 04 80 00 00 	movabs $0x80041d,%rax
  800bbb:	00 00 00 
  800bbe:	ff d0                	callq  *%rax
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif

			break;
  800bc0:	eb 3f                	jmp    800c01 <vprintfmt+0x509>

		// escaped '%' character
		case '%':
			putch(ch, putdat);
  800bc2:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800bc6:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800bca:	48 89 d6             	mov    %rdx,%rsi
  800bcd:	89 df                	mov    %ebx,%edi
  800bcf:	ff d0                	callq  *%rax
			break;
  800bd1:	eb 2e                	jmp    800c01 <vprintfmt+0x509>

		// unrecognized escape sequence - just print it literally
		default:
			putch('%', putdat);
  800bd3:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800bd7:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800bdb:	48 89 d6             	mov    %rdx,%rsi
  800bde:	bf 25 00 00 00       	mov    $0x25,%edi
  800be3:	ff d0                	callq  *%rax

			for (fmt--; fmt[-1] != '%'; fmt--)
  800be5:	48 83 6d 98 01       	subq   $0x1,-0x68(%rbp)
  800bea:	eb 05                	jmp    800bf1 <vprintfmt+0x4f9>
  800bec:	48 83 6d 98 01       	subq   $0x1,-0x68(%rbp)
  800bf1:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800bf5:	48 83 e8 01          	sub    $0x1,%rax
  800bf9:	0f b6 00             	movzbl (%rax),%eax
  800bfc:	3c 25                	cmp    $0x25,%al
  800bfe:	75 ec                	jne    800bec <vprintfmt+0x4f4>
				/* do nothing */;
			break;
  800c00:	90                   	nop
		}
	}
  800c01:	90                   	nop
                  color++;
                  ch = *(unsigned char *) color;
                }
#endif
   
		while ((ch = *(unsigned char *) fmt++) != '%') {
  800c02:	e9 43 fb ff ff       	jmpq   80074a <vprintfmt+0x52>
			break;
		}
	}
    
va_end(aq);
}
  800c07:	48 83 c4 60          	add    $0x60,%rsp
  800c0b:	5b                   	pop    %rbx
  800c0c:	41 5c                	pop    %r12
  800c0e:	5d                   	pop    %rbp
  800c0f:	c3                   	retq   

0000000000800c10 <printfmt>:

void
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...)
{
  800c10:	55                   	push   %rbp
  800c11:	48 89 e5             	mov    %rsp,%rbp
  800c14:	48 81 ec f0 00 00 00 	sub    $0xf0,%rsp
  800c1b:	48 89 bd 28 ff ff ff 	mov    %rdi,-0xd8(%rbp)
  800c22:	48 89 b5 20 ff ff ff 	mov    %rsi,-0xe0(%rbp)
  800c29:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  800c30:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  800c37:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  800c3e:	84 c0                	test   %al,%al
  800c40:	74 20                	je     800c62 <printfmt+0x52>
  800c42:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  800c46:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  800c4a:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  800c4e:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  800c52:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  800c56:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  800c5a:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  800c5e:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  800c62:	48 89 95 18 ff ff ff 	mov    %rdx,-0xe8(%rbp)
	va_list ap;

	va_start(ap, fmt);
  800c69:	c7 85 38 ff ff ff 18 	movl   $0x18,-0xc8(%rbp)
  800c70:	00 00 00 
  800c73:	c7 85 3c ff ff ff 30 	movl   $0x30,-0xc4(%rbp)
  800c7a:	00 00 00 
  800c7d:	48 8d 45 10          	lea    0x10(%rbp),%rax
  800c81:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
  800c88:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  800c8f:	48 89 85 48 ff ff ff 	mov    %rax,-0xb8(%rbp)
	vprintfmt(putch, putdat, fmt, ap);
  800c96:	48 8d 8d 38 ff ff ff 	lea    -0xc8(%rbp),%rcx
  800c9d:	48 8b 95 18 ff ff ff 	mov    -0xe8(%rbp),%rdx
  800ca4:	48 8b b5 20 ff ff ff 	mov    -0xe0(%rbp),%rsi
  800cab:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800cb2:	48 89 c7             	mov    %rax,%rdi
  800cb5:	48 b8 f8 06 80 00 00 	movabs $0x8006f8,%rax
  800cbc:	00 00 00 
  800cbf:	ff d0                	callq  *%rax
	va_end(ap);
}
  800cc1:	c9                   	leaveq 
  800cc2:	c3                   	retq   

0000000000800cc3 <sprintputch>:
	int cnt;
};

static void
sprintputch(int ch, struct sprintbuf *b)
{
  800cc3:	55                   	push   %rbp
  800cc4:	48 89 e5             	mov    %rsp,%rbp
  800cc7:	48 83 ec 10          	sub    $0x10,%rsp
  800ccb:	89 7d fc             	mov    %edi,-0x4(%rbp)
  800cce:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	b->cnt++;
  800cd2:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800cd6:	8b 40 10             	mov    0x10(%rax),%eax
  800cd9:	8d 50 01             	lea    0x1(%rax),%edx
  800cdc:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800ce0:	89 50 10             	mov    %edx,0x10(%rax)
	if (b->buf < b->ebuf)
  800ce3:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800ce7:	48 8b 10             	mov    (%rax),%rdx
  800cea:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800cee:	48 8b 40 08          	mov    0x8(%rax),%rax
  800cf2:	48 39 c2             	cmp    %rax,%rdx
  800cf5:	73 17                	jae    800d0e <sprintputch+0x4b>
		*b->buf++ = ch;
  800cf7:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800cfb:	48 8b 00             	mov    (%rax),%rax
  800cfe:	48 8d 48 01          	lea    0x1(%rax),%rcx
  800d02:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800d06:	48 89 0a             	mov    %rcx,(%rdx)
  800d09:	8b 55 fc             	mov    -0x4(%rbp),%edx
  800d0c:	88 10                	mov    %dl,(%rax)
}
  800d0e:	c9                   	leaveq 
  800d0f:	c3                   	retq   

0000000000800d10 <vsnprintf>:

int
vsnprintf(char *buf, int n, const char *fmt, va_list ap)
{
  800d10:	55                   	push   %rbp
  800d11:	48 89 e5             	mov    %rsp,%rbp
  800d14:	48 83 ec 50          	sub    $0x50,%rsp
  800d18:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  800d1c:	89 75 c4             	mov    %esi,-0x3c(%rbp)
  800d1f:	48 89 55 b8          	mov    %rdx,-0x48(%rbp)
  800d23:	48 89 4d b0          	mov    %rcx,-0x50(%rbp)
	va_list aq;
	va_copy(aq,ap);
  800d27:	48 8d 45 e8          	lea    -0x18(%rbp),%rax
  800d2b:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  800d2f:	48 8b 0a             	mov    (%rdx),%rcx
  800d32:	48 89 08             	mov    %rcx,(%rax)
  800d35:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800d39:	48 89 48 08          	mov    %rcx,0x8(%rax)
  800d3d:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  800d41:	48 89 50 10          	mov    %rdx,0x10(%rax)
	struct sprintbuf b = {buf, buf+n-1, 0};
  800d45:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800d49:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
  800d4d:	8b 45 c4             	mov    -0x3c(%rbp),%eax
  800d50:	48 98                	cltq   
  800d52:	48 8d 50 ff          	lea    -0x1(%rax),%rdx
  800d56:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800d5a:	48 01 d0             	add    %rdx,%rax
  800d5d:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
  800d61:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%rbp)

	if (buf == NULL || n < 1)
  800d68:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  800d6d:	74 06                	je     800d75 <vsnprintf+0x65>
  800d6f:	83 7d c4 00          	cmpl   $0x0,-0x3c(%rbp)
  800d73:	7f 07                	jg     800d7c <vsnprintf+0x6c>
		return -E_INVAL;
  800d75:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  800d7a:	eb 2f                	jmp    800dab <vsnprintf+0x9b>

	// print the string to the buffer
	vprintfmt((void*)sprintputch, &b, fmt, aq);
  800d7c:	48 8d 4d e8          	lea    -0x18(%rbp),%rcx
  800d80:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800d84:	48 8d 45 d0          	lea    -0x30(%rbp),%rax
  800d88:	48 89 c6             	mov    %rax,%rsi
  800d8b:	48 bf c3 0c 80 00 00 	movabs $0x800cc3,%rdi
  800d92:	00 00 00 
  800d95:	48 b8 f8 06 80 00 00 	movabs $0x8006f8,%rax
  800d9c:	00 00 00 
  800d9f:	ff d0                	callq  *%rax
	va_end(aq);
	// null terminate the buffer
	*b.buf = '\0';
  800da1:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800da5:	c6 00 00             	movb   $0x0,(%rax)

	return b.cnt;
  800da8:	8b 45 e0             	mov    -0x20(%rbp),%eax
}
  800dab:	c9                   	leaveq 
  800dac:	c3                   	retq   

0000000000800dad <snprintf>:

int
snprintf(char *buf, int n, const char *fmt, ...)
{
  800dad:	55                   	push   %rbp
  800dae:	48 89 e5             	mov    %rsp,%rbp
  800db1:	48 81 ec 10 01 00 00 	sub    $0x110,%rsp
  800db8:	48 89 bd 08 ff ff ff 	mov    %rdi,-0xf8(%rbp)
  800dbf:	89 b5 04 ff ff ff    	mov    %esi,-0xfc(%rbp)
  800dc5:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  800dcc:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  800dd3:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  800dda:	84 c0                	test   %al,%al
  800ddc:	74 20                	je     800dfe <snprintf+0x51>
  800dde:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  800de2:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  800de6:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  800dea:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  800dee:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  800df2:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  800df6:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  800dfa:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  800dfe:	48 89 95 f8 fe ff ff 	mov    %rdx,-0x108(%rbp)
	va_list ap;
	int rc;
	va_list aq;
	va_start(ap, fmt);
  800e05:	c7 85 30 ff ff ff 18 	movl   $0x18,-0xd0(%rbp)
  800e0c:	00 00 00 
  800e0f:	c7 85 34 ff ff ff 30 	movl   $0x30,-0xcc(%rbp)
  800e16:	00 00 00 
  800e19:	48 8d 45 10          	lea    0x10(%rbp),%rax
  800e1d:	48 89 85 38 ff ff ff 	mov    %rax,-0xc8(%rbp)
  800e24:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  800e2b:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
	va_copy(aq,ap);
  800e32:	48 8d 85 18 ff ff ff 	lea    -0xe8(%rbp),%rax
  800e39:	48 8d 95 30 ff ff ff 	lea    -0xd0(%rbp),%rdx
  800e40:	48 8b 0a             	mov    (%rdx),%rcx
  800e43:	48 89 08             	mov    %rcx,(%rax)
  800e46:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800e4a:	48 89 48 08          	mov    %rcx,0x8(%rax)
  800e4e:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  800e52:	48 89 50 10          	mov    %rdx,0x10(%rax)
	rc = vsnprintf(buf, n, fmt, aq);
  800e56:	48 8d 8d 18 ff ff ff 	lea    -0xe8(%rbp),%rcx
  800e5d:	48 8b 95 f8 fe ff ff 	mov    -0x108(%rbp),%rdx
  800e64:	8b b5 04 ff ff ff    	mov    -0xfc(%rbp),%esi
  800e6a:	48 8b 85 08 ff ff ff 	mov    -0xf8(%rbp),%rax
  800e71:	48 89 c7             	mov    %rax,%rdi
  800e74:	48 b8 10 0d 80 00 00 	movabs $0x800d10,%rax
  800e7b:	00 00 00 
  800e7e:	ff d0                	callq  *%rax
  800e80:	89 85 4c ff ff ff    	mov    %eax,-0xb4(%rbp)
	va_end(aq);

	return rc;
  800e86:	8b 85 4c ff ff ff    	mov    -0xb4(%rbp),%eax
}
  800e8c:	c9                   	leaveq 
  800e8d:	c3                   	retq   

0000000000800e8e <strlen>:
// Primespipe runs 3x faster this way.
#define ASM 1

int
strlen(const char *s)
{
  800e8e:	55                   	push   %rbp
  800e8f:	48 89 e5             	mov    %rsp,%rbp
  800e92:	48 83 ec 18          	sub    $0x18,%rsp
  800e96:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	int n;

	for (n = 0; *s != '\0'; s++)
  800e9a:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  800ea1:	eb 09                	jmp    800eac <strlen+0x1e>
		n++;
  800ea3:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
int
strlen(const char *s)
{
	int n;

	for (n = 0; *s != '\0'; s++)
  800ea7:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
  800eac:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800eb0:	0f b6 00             	movzbl (%rax),%eax
  800eb3:	84 c0                	test   %al,%al
  800eb5:	75 ec                	jne    800ea3 <strlen+0x15>
		n++;
	return n;
  800eb7:	8b 45 fc             	mov    -0x4(%rbp),%eax
}
  800eba:	c9                   	leaveq 
  800ebb:	c3                   	retq   

0000000000800ebc <strnlen>:

int
strnlen(const char *s, size_t size)
{
  800ebc:	55                   	push   %rbp
  800ebd:	48 89 e5             	mov    %rsp,%rbp
  800ec0:	48 83 ec 20          	sub    $0x20,%rsp
  800ec4:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800ec8:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	int n;

	for (n = 0; size > 0 && *s != '\0'; s++, size--)
  800ecc:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  800ed3:	eb 0e                	jmp    800ee3 <strnlen+0x27>
		n++;
  800ed5:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
int
strnlen(const char *s, size_t size)
{
	int n;

	for (n = 0; size > 0 && *s != '\0'; s++, size--)
  800ed9:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
  800ede:	48 83 6d e0 01       	subq   $0x1,-0x20(%rbp)
  800ee3:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  800ee8:	74 0b                	je     800ef5 <strnlen+0x39>
  800eea:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800eee:	0f b6 00             	movzbl (%rax),%eax
  800ef1:	84 c0                	test   %al,%al
  800ef3:	75 e0                	jne    800ed5 <strnlen+0x19>
		n++;
	return n;
  800ef5:	8b 45 fc             	mov    -0x4(%rbp),%eax
}
  800ef8:	c9                   	leaveq 
  800ef9:	c3                   	retq   

0000000000800efa <strcpy>:

char *
strcpy(char *dst, const char *src)
{
  800efa:	55                   	push   %rbp
  800efb:	48 89 e5             	mov    %rsp,%rbp
  800efe:	48 83 ec 20          	sub    $0x20,%rsp
  800f02:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800f06:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	char *ret;

	ret = dst;
  800f0a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800f0e:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	while ((*dst++ = *src++) != '\0')
  800f12:	90                   	nop
  800f13:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800f17:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800f1b:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  800f1f:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800f23:	48 8d 4a 01          	lea    0x1(%rdx),%rcx
  800f27:	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
  800f2b:	0f b6 12             	movzbl (%rdx),%edx
  800f2e:	88 10                	mov    %dl,(%rax)
  800f30:	0f b6 00             	movzbl (%rax),%eax
  800f33:	84 c0                	test   %al,%al
  800f35:	75 dc                	jne    800f13 <strcpy+0x19>
		/* do nothing */;
	return ret;
  800f37:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  800f3b:	c9                   	leaveq 
  800f3c:	c3                   	retq   

0000000000800f3d <strcat>:

char *
strcat(char *dst, const char *src)
{
  800f3d:	55                   	push   %rbp
  800f3e:	48 89 e5             	mov    %rsp,%rbp
  800f41:	48 83 ec 20          	sub    $0x20,%rsp
  800f45:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800f49:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	int len = strlen(dst);
  800f4d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800f51:	48 89 c7             	mov    %rax,%rdi
  800f54:	48 b8 8e 0e 80 00 00 	movabs $0x800e8e,%rax
  800f5b:	00 00 00 
  800f5e:	ff d0                	callq  *%rax
  800f60:	89 45 fc             	mov    %eax,-0x4(%rbp)
	strcpy(dst + len, src);
  800f63:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800f66:	48 63 d0             	movslq %eax,%rdx
  800f69:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800f6d:	48 01 c2             	add    %rax,%rdx
  800f70:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800f74:	48 89 c6             	mov    %rax,%rsi
  800f77:	48 89 d7             	mov    %rdx,%rdi
  800f7a:	48 b8 fa 0e 80 00 00 	movabs $0x800efa,%rax
  800f81:	00 00 00 
  800f84:	ff d0                	callq  *%rax
	return dst;
  800f86:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  800f8a:	c9                   	leaveq 
  800f8b:	c3                   	retq   

0000000000800f8c <strncpy>:

char *
strncpy(char *dst, const char *src, size_t size) {
  800f8c:	55                   	push   %rbp
  800f8d:	48 89 e5             	mov    %rsp,%rbp
  800f90:	48 83 ec 28          	sub    $0x28,%rsp
  800f94:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800f98:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  800f9c:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	size_t i;
	char *ret;

	ret = dst;
  800fa0:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800fa4:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	for (i = 0; i < size; i++) {
  800fa8:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  800faf:	00 
  800fb0:	eb 2a                	jmp    800fdc <strncpy+0x50>
		*dst++ = *src;
  800fb2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800fb6:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800fba:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  800fbe:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800fc2:	0f b6 12             	movzbl (%rdx),%edx
  800fc5:	88 10                	mov    %dl,(%rax)
		// If strlen(src) < size, null-pad 'dst' out to 'size' chars
		if (*src != '\0')
  800fc7:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800fcb:	0f b6 00             	movzbl (%rax),%eax
  800fce:	84 c0                	test   %al,%al
  800fd0:	74 05                	je     800fd7 <strncpy+0x4b>
			src++;
  800fd2:	48 83 45 e0 01       	addq   $0x1,-0x20(%rbp)
strncpy(char *dst, const char *src, size_t size) {
	size_t i;
	char *ret;

	ret = dst;
	for (i = 0; i < size; i++) {
  800fd7:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  800fdc:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800fe0:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  800fe4:	72 cc                	jb     800fb2 <strncpy+0x26>
		*dst++ = *src;
		// If strlen(src) < size, null-pad 'dst' out to 'size' chars
		if (*src != '\0')
			src++;
	}
	return ret;
  800fe6:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
}
  800fea:	c9                   	leaveq 
  800feb:	c3                   	retq   

0000000000800fec <strlcpy>:

size_t
strlcpy(char *dst, const char *src, size_t size)
{
  800fec:	55                   	push   %rbp
  800fed:	48 89 e5             	mov    %rsp,%rbp
  800ff0:	48 83 ec 28          	sub    $0x28,%rsp
  800ff4:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800ff8:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  800ffc:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	char *dst_in;

	dst_in = dst;
  801000:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  801004:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	if (size > 0) {
  801008:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  80100d:	74 3d                	je     80104c <strlcpy+0x60>
		while (--size > 0 && *src != '\0')
  80100f:	eb 1d                	jmp    80102e <strlcpy+0x42>
			*dst++ = *src++;
  801011:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  801015:	48 8d 50 01          	lea    0x1(%rax),%rdx
  801019:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  80101d:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  801021:	48 8d 4a 01          	lea    0x1(%rdx),%rcx
  801025:	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
  801029:	0f b6 12             	movzbl (%rdx),%edx
  80102c:	88 10                	mov    %dl,(%rax)
{
	char *dst_in;

	dst_in = dst;
	if (size > 0) {
		while (--size > 0 && *src != '\0')
  80102e:	48 83 6d d8 01       	subq   $0x1,-0x28(%rbp)
  801033:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  801038:	74 0b                	je     801045 <strlcpy+0x59>
  80103a:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80103e:	0f b6 00             	movzbl (%rax),%eax
  801041:	84 c0                	test   %al,%al
  801043:	75 cc                	jne    801011 <strlcpy+0x25>
			*dst++ = *src++;
		*dst = '\0';
  801045:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  801049:	c6 00 00             	movb   $0x0,(%rax)
	}
	return dst - dst_in;
  80104c:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  801050:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801054:	48 29 c2             	sub    %rax,%rdx
  801057:	48 89 d0             	mov    %rdx,%rax
}
  80105a:	c9                   	leaveq 
  80105b:	c3                   	retq   

000000000080105c <strcmp>:

int
strcmp(const char *p, const char *q)
{
  80105c:	55                   	push   %rbp
  80105d:	48 89 e5             	mov    %rsp,%rbp
  801060:	48 83 ec 10          	sub    $0x10,%rsp
  801064:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  801068:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	while (*p && *p == *q)
  80106c:	eb 0a                	jmp    801078 <strcmp+0x1c>
		p++, q++;
  80106e:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  801073:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
}

int
strcmp(const char *p, const char *q)
{
	while (*p && *p == *q)
  801078:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80107c:	0f b6 00             	movzbl (%rax),%eax
  80107f:	84 c0                	test   %al,%al
  801081:	74 12                	je     801095 <strcmp+0x39>
  801083:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801087:	0f b6 10             	movzbl (%rax),%edx
  80108a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80108e:	0f b6 00             	movzbl (%rax),%eax
  801091:	38 c2                	cmp    %al,%dl
  801093:	74 d9                	je     80106e <strcmp+0x12>
		p++, q++;
	return (int) ((unsigned char) *p - (unsigned char) *q);
  801095:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801099:	0f b6 00             	movzbl (%rax),%eax
  80109c:	0f b6 d0             	movzbl %al,%edx
  80109f:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8010a3:	0f b6 00             	movzbl (%rax),%eax
  8010a6:	0f b6 c0             	movzbl %al,%eax
  8010a9:	29 c2                	sub    %eax,%edx
  8010ab:	89 d0                	mov    %edx,%eax
}
  8010ad:	c9                   	leaveq 
  8010ae:	c3                   	retq   

00000000008010af <strncmp>:

int
strncmp(const char *p, const char *q, size_t n)
{
  8010af:	55                   	push   %rbp
  8010b0:	48 89 e5             	mov    %rsp,%rbp
  8010b3:	48 83 ec 18          	sub    $0x18,%rsp
  8010b7:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8010bb:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  8010bf:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	while (n > 0 && *p && *p == *q)
  8010c3:	eb 0f                	jmp    8010d4 <strncmp+0x25>
		n--, p++, q++;
  8010c5:	48 83 6d e8 01       	subq   $0x1,-0x18(%rbp)
  8010ca:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  8010cf:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
}

int
strncmp(const char *p, const char *q, size_t n)
{
	while (n > 0 && *p && *p == *q)
  8010d4:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8010d9:	74 1d                	je     8010f8 <strncmp+0x49>
  8010db:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8010df:	0f b6 00             	movzbl (%rax),%eax
  8010e2:	84 c0                	test   %al,%al
  8010e4:	74 12                	je     8010f8 <strncmp+0x49>
  8010e6:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8010ea:	0f b6 10             	movzbl (%rax),%edx
  8010ed:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8010f1:	0f b6 00             	movzbl (%rax),%eax
  8010f4:	38 c2                	cmp    %al,%dl
  8010f6:	74 cd                	je     8010c5 <strncmp+0x16>
		n--, p++, q++;
	if (n == 0)
  8010f8:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8010fd:	75 07                	jne    801106 <strncmp+0x57>
		return 0;
  8010ff:	b8 00 00 00 00       	mov    $0x0,%eax
  801104:	eb 18                	jmp    80111e <strncmp+0x6f>
	else
		return (int) ((unsigned char) *p - (unsigned char) *q);
  801106:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80110a:	0f b6 00             	movzbl (%rax),%eax
  80110d:	0f b6 d0             	movzbl %al,%edx
  801110:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  801114:	0f b6 00             	movzbl (%rax),%eax
  801117:	0f b6 c0             	movzbl %al,%eax
  80111a:	29 c2                	sub    %eax,%edx
  80111c:	89 d0                	mov    %edx,%eax
}
  80111e:	c9                   	leaveq 
  80111f:	c3                   	retq   

0000000000801120 <strchr>:

// Return a pointer to the first occurrence of 'c' in 's',
// or a null pointer if the string has no 'c'.
char *
strchr(const char *s, char c)
{
  801120:	55                   	push   %rbp
  801121:	48 89 e5             	mov    %rsp,%rbp
  801124:	48 83 ec 0c          	sub    $0xc,%rsp
  801128:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  80112c:	89 f0                	mov    %esi,%eax
  80112e:	88 45 f4             	mov    %al,-0xc(%rbp)
	for (; *s; s++)
  801131:	eb 17                	jmp    80114a <strchr+0x2a>
		if (*s == c)
  801133:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801137:	0f b6 00             	movzbl (%rax),%eax
  80113a:	3a 45 f4             	cmp    -0xc(%rbp),%al
  80113d:	75 06                	jne    801145 <strchr+0x25>
			return (char *) s;
  80113f:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801143:	eb 15                	jmp    80115a <strchr+0x3a>
// Return a pointer to the first occurrence of 'c' in 's',
// or a null pointer if the string has no 'c'.
char *
strchr(const char *s, char c)
{
	for (; *s; s++)
  801145:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  80114a:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80114e:	0f b6 00             	movzbl (%rax),%eax
  801151:	84 c0                	test   %al,%al
  801153:	75 de                	jne    801133 <strchr+0x13>
		if (*s == c)
			return (char *) s;
	return 0;
  801155:	b8 00 00 00 00       	mov    $0x0,%eax
}
  80115a:	c9                   	leaveq 
  80115b:	c3                   	retq   

000000000080115c <strfind>:

// Return a pointer to the first occurrence of 'c' in 's',
// or a pointer to the string-ending null character if the string has no 'c'.
char *
strfind(const char *s, char c)
{
  80115c:	55                   	push   %rbp
  80115d:	48 89 e5             	mov    %rsp,%rbp
  801160:	48 83 ec 0c          	sub    $0xc,%rsp
  801164:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  801168:	89 f0                	mov    %esi,%eax
  80116a:	88 45 f4             	mov    %al,-0xc(%rbp)
	for (; *s; s++)
  80116d:	eb 13                	jmp    801182 <strfind+0x26>
		if (*s == c)
  80116f:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801173:	0f b6 00             	movzbl (%rax),%eax
  801176:	3a 45 f4             	cmp    -0xc(%rbp),%al
  801179:	75 02                	jne    80117d <strfind+0x21>
			break;
  80117b:	eb 10                	jmp    80118d <strfind+0x31>
// Return a pointer to the first occurrence of 'c' in 's',
// or a pointer to the string-ending null character if the string has no 'c'.
char *
strfind(const char *s, char c)
{
	for (; *s; s++)
  80117d:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  801182:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801186:	0f b6 00             	movzbl (%rax),%eax
  801189:	84 c0                	test   %al,%al
  80118b:	75 e2                	jne    80116f <strfind+0x13>
		if (*s == c)
			break;
	return (char *) s;
  80118d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  801191:	c9                   	leaveq 
  801192:	c3                   	retq   

0000000000801193 <memset>:

#if ASM
void *
memset(void *v, int c, size_t n)
{
  801193:	55                   	push   %rbp
  801194:	48 89 e5             	mov    %rsp,%rbp
  801197:	48 83 ec 18          	sub    $0x18,%rsp
  80119b:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  80119f:	89 75 f4             	mov    %esi,-0xc(%rbp)
  8011a2:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	char *p;

	if (n == 0)
  8011a6:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8011ab:	75 06                	jne    8011b3 <memset+0x20>
		return v;
  8011ad:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8011b1:	eb 69                	jmp    80121c <memset+0x89>
	if ((int64_t)v%4 == 0 && n%4 == 0) {
  8011b3:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8011b7:	83 e0 03             	and    $0x3,%eax
  8011ba:	48 85 c0             	test   %rax,%rax
  8011bd:	75 48                	jne    801207 <memset+0x74>
  8011bf:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8011c3:	83 e0 03             	and    $0x3,%eax
  8011c6:	48 85 c0             	test   %rax,%rax
  8011c9:	75 3c                	jne    801207 <memset+0x74>
		c &= 0xFF;
  8011cb:	81 65 f4 ff 00 00 00 	andl   $0xff,-0xc(%rbp)
		c = (c<<24)|(c<<16)|(c<<8)|c;
  8011d2:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8011d5:	c1 e0 18             	shl    $0x18,%eax
  8011d8:	89 c2                	mov    %eax,%edx
  8011da:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8011dd:	c1 e0 10             	shl    $0x10,%eax
  8011e0:	09 c2                	or     %eax,%edx
  8011e2:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8011e5:	c1 e0 08             	shl    $0x8,%eax
  8011e8:	09 d0                	or     %edx,%eax
  8011ea:	09 45 f4             	or     %eax,-0xc(%rbp)
		asm volatile("cld; rep stosl\n"
			:: "D" (v), "a" (c), "c" (n/4)
  8011ed:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8011f1:	48 c1 e8 02          	shr    $0x2,%rax
  8011f5:	48 89 c1             	mov    %rax,%rcx
	if (n == 0)
		return v;
	if ((int64_t)v%4 == 0 && n%4 == 0) {
		c &= 0xFF;
		c = (c<<24)|(c<<16)|(c<<8)|c;
		asm volatile("cld; rep stosl\n"
  8011f8:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8011fc:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8011ff:	48 89 d7             	mov    %rdx,%rdi
  801202:	fc                   	cld    
  801203:	f3 ab                	rep stos %eax,%es:(%rdi)
  801205:	eb 11                	jmp    801218 <memset+0x85>
			:: "D" (v), "a" (c), "c" (n/4)
			: "cc", "memory");
	} else
		asm volatile("cld; rep stosb\n"
  801207:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  80120b:	8b 45 f4             	mov    -0xc(%rbp),%eax
  80120e:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  801212:	48 89 d7             	mov    %rdx,%rdi
  801215:	fc                   	cld    
  801216:	f3 aa                	rep stos %al,%es:(%rdi)
			:: "D" (v), "a" (c), "c" (n)
			: "cc", "memory");
	return v;
  801218:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  80121c:	c9                   	leaveq 
  80121d:	c3                   	retq   

000000000080121e <memmove>:

void *
memmove(void *dst, const void *src, size_t n)
{
  80121e:	55                   	push   %rbp
  80121f:	48 89 e5             	mov    %rsp,%rbp
  801222:	48 83 ec 28          	sub    $0x28,%rsp
  801226:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80122a:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  80122e:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	const char *s;
	char *d;

	s = src;
  801232:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  801236:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	d = dst;
  80123a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80123e:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	if (s < d && s + n > d) {
  801242:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801246:	48 3b 45 f0          	cmp    -0x10(%rbp),%rax
  80124a:	0f 83 88 00 00 00    	jae    8012d8 <memmove+0xba>
  801250:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801254:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  801258:	48 01 d0             	add    %rdx,%rax
  80125b:	48 3b 45 f0          	cmp    -0x10(%rbp),%rax
  80125f:	76 77                	jbe    8012d8 <memmove+0xba>
		s += n;
  801261:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801265:	48 01 45 f8          	add    %rax,-0x8(%rbp)
		d += n;
  801269:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80126d:	48 01 45 f0          	add    %rax,-0x10(%rbp)
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
  801271:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801275:	83 e0 03             	and    $0x3,%eax
  801278:	48 85 c0             	test   %rax,%rax
  80127b:	75 3b                	jne    8012b8 <memmove+0x9a>
  80127d:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  801281:	83 e0 03             	and    $0x3,%eax
  801284:	48 85 c0             	test   %rax,%rax
  801287:	75 2f                	jne    8012b8 <memmove+0x9a>
  801289:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80128d:	83 e0 03             	and    $0x3,%eax
  801290:	48 85 c0             	test   %rax,%rax
  801293:	75 23                	jne    8012b8 <memmove+0x9a>
			asm volatile("std; rep movsl\n"
				:: "D" (d-4), "S" (s-4), "c" (n/4) : "cc", "memory");
  801295:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  801299:	48 83 e8 04          	sub    $0x4,%rax
  80129d:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8012a1:	48 83 ea 04          	sub    $0x4,%rdx
  8012a5:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  8012a9:	48 c1 e9 02          	shr    $0x2,%rcx
	d = dst;
	if (s < d && s + n > d) {
		s += n;
		d += n;
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
			asm volatile("std; rep movsl\n"
  8012ad:	48 89 c7             	mov    %rax,%rdi
  8012b0:	48 89 d6             	mov    %rdx,%rsi
  8012b3:	fd                   	std    
  8012b4:	f3 a5                	rep movsl %ds:(%rsi),%es:(%rdi)
  8012b6:	eb 1d                	jmp    8012d5 <memmove+0xb7>
				:: "D" (d-4), "S" (s-4), "c" (n/4) : "cc", "memory");
		else
			asm volatile("std; rep movsb\n"
				:: "D" (d-1), "S" (s-1), "c" (n) : "cc", "memory");
  8012b8:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8012bc:	48 8d 50 ff          	lea    -0x1(%rax),%rdx
  8012c0:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8012c4:	48 8d 70 ff          	lea    -0x1(%rax),%rsi
		d += n;
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
			asm volatile("std; rep movsl\n"
				:: "D" (d-4), "S" (s-4), "c" (n/4) : "cc", "memory");
		else
			asm volatile("std; rep movsb\n"
  8012c8:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8012cc:	48 89 d7             	mov    %rdx,%rdi
  8012cf:	48 89 c1             	mov    %rax,%rcx
  8012d2:	fd                   	std    
  8012d3:	f3 a4                	rep movsb %ds:(%rsi),%es:(%rdi)
				:: "D" (d-1), "S" (s-1), "c" (n) : "cc", "memory");
		// Some versions of GCC rely on DF being clear
		asm volatile("cld" ::: "cc");
  8012d5:	fc                   	cld    
  8012d6:	eb 57                	jmp    80132f <memmove+0x111>
	} else {
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
  8012d8:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8012dc:	83 e0 03             	and    $0x3,%eax
  8012df:	48 85 c0             	test   %rax,%rax
  8012e2:	75 36                	jne    80131a <memmove+0xfc>
  8012e4:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8012e8:	83 e0 03             	and    $0x3,%eax
  8012eb:	48 85 c0             	test   %rax,%rax
  8012ee:	75 2a                	jne    80131a <memmove+0xfc>
  8012f0:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8012f4:	83 e0 03             	and    $0x3,%eax
  8012f7:	48 85 c0             	test   %rax,%rax
  8012fa:	75 1e                	jne    80131a <memmove+0xfc>
			asm volatile("cld; rep movsl\n"
				:: "D" (d), "S" (s), "c" (n/4) : "cc", "memory");
  8012fc:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801300:	48 c1 e8 02          	shr    $0x2,%rax
  801304:	48 89 c1             	mov    %rax,%rcx
				:: "D" (d-1), "S" (s-1), "c" (n) : "cc", "memory");
		// Some versions of GCC rely on DF being clear
		asm volatile("cld" ::: "cc");
	} else {
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
			asm volatile("cld; rep movsl\n"
  801307:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80130b:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  80130f:	48 89 c7             	mov    %rax,%rdi
  801312:	48 89 d6             	mov    %rdx,%rsi
  801315:	fc                   	cld    
  801316:	f3 a5                	rep movsl %ds:(%rsi),%es:(%rdi)
  801318:	eb 15                	jmp    80132f <memmove+0x111>
				:: "D" (d), "S" (s), "c" (n/4) : "cc", "memory");
		else
			asm volatile("cld; rep movsb\n"
  80131a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80131e:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  801322:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  801326:	48 89 c7             	mov    %rax,%rdi
  801329:	48 89 d6             	mov    %rdx,%rsi
  80132c:	fc                   	cld    
  80132d:	f3 a4                	rep movsb %ds:(%rsi),%es:(%rdi)
				:: "D" (d), "S" (s), "c" (n) : "cc", "memory");
	}
	return dst;
  80132f:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  801333:	c9                   	leaveq 
  801334:	c3                   	retq   

0000000000801335 <memcpy>:
}
#endif

void *
memcpy(void *dst, const void *src, size_t n)
{
  801335:	55                   	push   %rbp
  801336:	48 89 e5             	mov    %rsp,%rbp
  801339:	48 83 ec 18          	sub    $0x18,%rsp
  80133d:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  801341:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  801345:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	return memmove(dst, src, n);
  801349:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80134d:	48 8b 4d f0          	mov    -0x10(%rbp),%rcx
  801351:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801355:	48 89 ce             	mov    %rcx,%rsi
  801358:	48 89 c7             	mov    %rax,%rdi
  80135b:	48 b8 1e 12 80 00 00 	movabs $0x80121e,%rax
  801362:	00 00 00 
  801365:	ff d0                	callq  *%rax
}
  801367:	c9                   	leaveq 
  801368:	c3                   	retq   

0000000000801369 <memcmp>:

int
memcmp(const void *v1, const void *v2, size_t n)
{
  801369:	55                   	push   %rbp
  80136a:	48 89 e5             	mov    %rsp,%rbp
  80136d:	48 83 ec 28          	sub    $0x28,%rsp
  801371:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  801375:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  801379:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	const uint8_t *s1 = (const uint8_t *) v1;
  80137d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  801381:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	const uint8_t *s2 = (const uint8_t *) v2;
  801385:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  801389:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	while (n-- > 0) {
  80138d:	eb 36                	jmp    8013c5 <memcmp+0x5c>
		if (*s1 != *s2)
  80138f:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801393:	0f b6 10             	movzbl (%rax),%edx
  801396:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80139a:	0f b6 00             	movzbl (%rax),%eax
  80139d:	38 c2                	cmp    %al,%dl
  80139f:	74 1a                	je     8013bb <memcmp+0x52>
			return (int) *s1 - (int) *s2;
  8013a1:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8013a5:	0f b6 00             	movzbl (%rax),%eax
  8013a8:	0f b6 d0             	movzbl %al,%edx
  8013ab:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8013af:	0f b6 00             	movzbl (%rax),%eax
  8013b2:	0f b6 c0             	movzbl %al,%eax
  8013b5:	29 c2                	sub    %eax,%edx
  8013b7:	89 d0                	mov    %edx,%eax
  8013b9:	eb 20                	jmp    8013db <memcmp+0x72>
		s1++, s2++;
  8013bb:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  8013c0:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
memcmp(const void *v1, const void *v2, size_t n)
{
	const uint8_t *s1 = (const uint8_t *) v1;
	const uint8_t *s2 = (const uint8_t *) v2;

	while (n-- > 0) {
  8013c5:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8013c9:	48 8d 50 ff          	lea    -0x1(%rax),%rdx
  8013cd:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  8013d1:	48 85 c0             	test   %rax,%rax
  8013d4:	75 b9                	jne    80138f <memcmp+0x26>
		if (*s1 != *s2)
			return (int) *s1 - (int) *s2;
		s1++, s2++;
	}

	return 0;
  8013d6:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8013db:	c9                   	leaveq 
  8013dc:	c3                   	retq   

00000000008013dd <memfind>:

void *
memfind(const void *s, int c, size_t n)
{
  8013dd:	55                   	push   %rbp
  8013de:	48 89 e5             	mov    %rsp,%rbp
  8013e1:	48 83 ec 28          	sub    $0x28,%rsp
  8013e5:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8013e9:	89 75 e4             	mov    %esi,-0x1c(%rbp)
  8013ec:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	const void *ends = (const char *) s + n;
  8013f0:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8013f4:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8013f8:	48 01 d0             	add    %rdx,%rax
  8013fb:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	for (; s < ends; s++)
  8013ff:	eb 15                	jmp    801416 <memfind+0x39>
		if (*(const unsigned char *) s == (unsigned char) c)
  801401:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  801405:	0f b6 10             	movzbl (%rax),%edx
  801408:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  80140b:	38 c2                	cmp    %al,%dl
  80140d:	75 02                	jne    801411 <memfind+0x34>
			break;
  80140f:	eb 0f                	jmp    801420 <memfind+0x43>

void *
memfind(const void *s, int c, size_t n)
{
	const void *ends = (const char *) s + n;
	for (; s < ends; s++)
  801411:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
  801416:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80141a:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  80141e:	72 e1                	jb     801401 <memfind+0x24>
		if (*(const unsigned char *) s == (unsigned char) c)
			break;
	return (void *) s;
  801420:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  801424:	c9                   	leaveq 
  801425:	c3                   	retq   

0000000000801426 <strtol>:

long
strtol(const char *s, char **endptr, int base)
{
  801426:	55                   	push   %rbp
  801427:	48 89 e5             	mov    %rsp,%rbp
  80142a:	48 83 ec 34          	sub    $0x34,%rsp
  80142e:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  801432:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
  801436:	89 55 cc             	mov    %edx,-0x34(%rbp)
	int neg = 0;
  801439:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
	long val = 0;
  801440:	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
  801447:	00 

	// gobble initial whitespace
	while (*s == ' ' || *s == '\t')
  801448:	eb 05                	jmp    80144f <strtol+0x29>
		s++;
  80144a:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
{
	int neg = 0;
	long val = 0;

	// gobble initial whitespace
	while (*s == ' ' || *s == '\t')
  80144f:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801453:	0f b6 00             	movzbl (%rax),%eax
  801456:	3c 20                	cmp    $0x20,%al
  801458:	74 f0                	je     80144a <strtol+0x24>
  80145a:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80145e:	0f b6 00             	movzbl (%rax),%eax
  801461:	3c 09                	cmp    $0x9,%al
  801463:	74 e5                	je     80144a <strtol+0x24>
		s++;

	// plus/minus sign
	if (*s == '+')
  801465:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801469:	0f b6 00             	movzbl (%rax),%eax
  80146c:	3c 2b                	cmp    $0x2b,%al
  80146e:	75 07                	jne    801477 <strtol+0x51>
		s++;
  801470:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  801475:	eb 17                	jmp    80148e <strtol+0x68>
	else if (*s == '-')
  801477:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80147b:	0f b6 00             	movzbl (%rax),%eax
  80147e:	3c 2d                	cmp    $0x2d,%al
  801480:	75 0c                	jne    80148e <strtol+0x68>
		s++, neg = 1;
  801482:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  801487:	c7 45 fc 01 00 00 00 	movl   $0x1,-0x4(%rbp)

	// hex or octal base prefix
	if ((base == 0 || base == 16) && (s[0] == '0' && s[1] == 'x'))
  80148e:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  801492:	74 06                	je     80149a <strtol+0x74>
  801494:	83 7d cc 10          	cmpl   $0x10,-0x34(%rbp)
  801498:	75 28                	jne    8014c2 <strtol+0x9c>
  80149a:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80149e:	0f b6 00             	movzbl (%rax),%eax
  8014a1:	3c 30                	cmp    $0x30,%al
  8014a3:	75 1d                	jne    8014c2 <strtol+0x9c>
  8014a5:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8014a9:	48 83 c0 01          	add    $0x1,%rax
  8014ad:	0f b6 00             	movzbl (%rax),%eax
  8014b0:	3c 78                	cmp    $0x78,%al
  8014b2:	75 0e                	jne    8014c2 <strtol+0x9c>
		s += 2, base = 16;
  8014b4:	48 83 45 d8 02       	addq   $0x2,-0x28(%rbp)
  8014b9:	c7 45 cc 10 00 00 00 	movl   $0x10,-0x34(%rbp)
  8014c0:	eb 2c                	jmp    8014ee <strtol+0xc8>
	else if (base == 0 && s[0] == '0')
  8014c2:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  8014c6:	75 19                	jne    8014e1 <strtol+0xbb>
  8014c8:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8014cc:	0f b6 00             	movzbl (%rax),%eax
  8014cf:	3c 30                	cmp    $0x30,%al
  8014d1:	75 0e                	jne    8014e1 <strtol+0xbb>
		s++, base = 8;
  8014d3:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  8014d8:	c7 45 cc 08 00 00 00 	movl   $0x8,-0x34(%rbp)
  8014df:	eb 0d                	jmp    8014ee <strtol+0xc8>
	else if (base == 0)
  8014e1:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  8014e5:	75 07                	jne    8014ee <strtol+0xc8>
		base = 10;
  8014e7:	c7 45 cc 0a 00 00 00 	movl   $0xa,-0x34(%rbp)

	// digits
	while (1) {
		int dig;

		if (*s >= '0' && *s <= '9')
  8014ee:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8014f2:	0f b6 00             	movzbl (%rax),%eax
  8014f5:	3c 2f                	cmp    $0x2f,%al
  8014f7:	7e 1d                	jle    801516 <strtol+0xf0>
  8014f9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8014fd:	0f b6 00             	movzbl (%rax),%eax
  801500:	3c 39                	cmp    $0x39,%al
  801502:	7f 12                	jg     801516 <strtol+0xf0>
			dig = *s - '0';
  801504:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801508:	0f b6 00             	movzbl (%rax),%eax
  80150b:	0f be c0             	movsbl %al,%eax
  80150e:	83 e8 30             	sub    $0x30,%eax
  801511:	89 45 ec             	mov    %eax,-0x14(%rbp)
  801514:	eb 4e                	jmp    801564 <strtol+0x13e>
		else if (*s >= 'a' && *s <= 'z')
  801516:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80151a:	0f b6 00             	movzbl (%rax),%eax
  80151d:	3c 60                	cmp    $0x60,%al
  80151f:	7e 1d                	jle    80153e <strtol+0x118>
  801521:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801525:	0f b6 00             	movzbl (%rax),%eax
  801528:	3c 7a                	cmp    $0x7a,%al
  80152a:	7f 12                	jg     80153e <strtol+0x118>
			dig = *s - 'a' + 10;
  80152c:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801530:	0f b6 00             	movzbl (%rax),%eax
  801533:	0f be c0             	movsbl %al,%eax
  801536:	83 e8 57             	sub    $0x57,%eax
  801539:	89 45 ec             	mov    %eax,-0x14(%rbp)
  80153c:	eb 26                	jmp    801564 <strtol+0x13e>
		else if (*s >= 'A' && *s <= 'Z')
  80153e:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801542:	0f b6 00             	movzbl (%rax),%eax
  801545:	3c 40                	cmp    $0x40,%al
  801547:	7e 48                	jle    801591 <strtol+0x16b>
  801549:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80154d:	0f b6 00             	movzbl (%rax),%eax
  801550:	3c 5a                	cmp    $0x5a,%al
  801552:	7f 3d                	jg     801591 <strtol+0x16b>
			dig = *s - 'A' + 10;
  801554:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801558:	0f b6 00             	movzbl (%rax),%eax
  80155b:	0f be c0             	movsbl %al,%eax
  80155e:	83 e8 37             	sub    $0x37,%eax
  801561:	89 45 ec             	mov    %eax,-0x14(%rbp)
		else
			break;
		if (dig >= base)
  801564:	8b 45 ec             	mov    -0x14(%rbp),%eax
  801567:	3b 45 cc             	cmp    -0x34(%rbp),%eax
  80156a:	7c 02                	jl     80156e <strtol+0x148>
			break;
  80156c:	eb 23                	jmp    801591 <strtol+0x16b>
		s++, val = (val * base) + dig;
  80156e:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  801573:	8b 45 cc             	mov    -0x34(%rbp),%eax
  801576:	48 98                	cltq   
  801578:	48 0f af 45 f0       	imul   -0x10(%rbp),%rax
  80157d:	48 89 c2             	mov    %rax,%rdx
  801580:	8b 45 ec             	mov    -0x14(%rbp),%eax
  801583:	48 98                	cltq   
  801585:	48 01 d0             	add    %rdx,%rax
  801588:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
		// we don't properly detect overflow!
	}
  80158c:	e9 5d ff ff ff       	jmpq   8014ee <strtol+0xc8>

	if (endptr)
  801591:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  801596:	74 0b                	je     8015a3 <strtol+0x17d>
		*endptr = (char *) s;
  801598:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80159c:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  8015a0:	48 89 10             	mov    %rdx,(%rax)
	return (neg ? -val : val);
  8015a3:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  8015a7:	74 09                	je     8015b2 <strtol+0x18c>
  8015a9:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8015ad:	48 f7 d8             	neg    %rax
  8015b0:	eb 04                	jmp    8015b6 <strtol+0x190>
  8015b2:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
}
  8015b6:	c9                   	leaveq 
  8015b7:	c3                   	retq   

00000000008015b8 <strstr>:

char * strstr(const char *in, const char *str)
{
  8015b8:	55                   	push   %rbp
  8015b9:	48 89 e5             	mov    %rsp,%rbp
  8015bc:	48 83 ec 30          	sub    $0x30,%rsp
  8015c0:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  8015c4:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
    char c;
    size_t len;

    c = *str++;
  8015c8:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8015cc:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8015d0:	48 89 55 d0          	mov    %rdx,-0x30(%rbp)
  8015d4:	0f b6 00             	movzbl (%rax),%eax
  8015d7:	88 45 ff             	mov    %al,-0x1(%rbp)
    if (!c)
  8015da:	80 7d ff 00          	cmpb   $0x0,-0x1(%rbp)
  8015de:	75 06                	jne    8015e6 <strstr+0x2e>
        return (char *) in;	// Trivial empty string case
  8015e0:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8015e4:	eb 6b                	jmp    801651 <strstr+0x99>

    len = strlen(str);
  8015e6:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8015ea:	48 89 c7             	mov    %rax,%rdi
  8015ed:	48 b8 8e 0e 80 00 00 	movabs $0x800e8e,%rax
  8015f4:	00 00 00 
  8015f7:	ff d0                	callq  *%rax
  8015f9:	48 98                	cltq   
  8015fb:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
    do {
        char sc;

        do {
            sc = *in++;
  8015ff:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801603:	48 8d 50 01          	lea    0x1(%rax),%rdx
  801607:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  80160b:	0f b6 00             	movzbl (%rax),%eax
  80160e:	88 45 ef             	mov    %al,-0x11(%rbp)
            if (!sc)
  801611:	80 7d ef 00          	cmpb   $0x0,-0x11(%rbp)
  801615:	75 07                	jne    80161e <strstr+0x66>
                return (char *) 0;
  801617:	b8 00 00 00 00       	mov    $0x0,%eax
  80161c:	eb 33                	jmp    801651 <strstr+0x99>
        } while (sc != c);
  80161e:	0f b6 45 ef          	movzbl -0x11(%rbp),%eax
  801622:	3a 45 ff             	cmp    -0x1(%rbp),%al
  801625:	75 d8                	jne    8015ff <strstr+0x47>
    } while (strncmp(in, str, len) != 0);
  801627:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  80162b:	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
  80162f:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  801633:	48 89 ce             	mov    %rcx,%rsi
  801636:	48 89 c7             	mov    %rax,%rdi
  801639:	48 b8 af 10 80 00 00 	movabs $0x8010af,%rax
  801640:	00 00 00 
  801643:	ff d0                	callq  *%rax
  801645:	85 c0                	test   %eax,%eax
  801647:	75 b6                	jne    8015ff <strstr+0x47>

    return (char *) (in - 1);
  801649:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80164d:	48 83 e8 01          	sub    $0x1,%rax
}
  801651:	c9                   	leaveq 
  801652:	c3                   	retq   

0000000000801653 <syscall>:
#include <inc/syscall.h>
#include <inc/lib.h>

static inline int64_t
syscall(int num, int check, uint64_t a1, uint64_t a2, uint64_t a3, uint64_t a4, uint64_t a5)
{
  801653:	55                   	push   %rbp
  801654:	48 89 e5             	mov    %rsp,%rbp
  801657:	53                   	push   %rbx
  801658:	48 83 ec 48          	sub    $0x48,%rsp
  80165c:	89 7d dc             	mov    %edi,-0x24(%rbp)
  80165f:	89 75 d8             	mov    %esi,-0x28(%rbp)
  801662:	48 89 55 d0          	mov    %rdx,-0x30(%rbp)
  801666:	48 89 4d c8          	mov    %rcx,-0x38(%rbp)
  80166a:	4c 89 45 c0          	mov    %r8,-0x40(%rbp)
  80166e:	4c 89 4d b8          	mov    %r9,-0x48(%rbp)
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  801672:	8b 45 dc             	mov    -0x24(%rbp),%eax
  801675:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  801679:	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
  80167d:	4c 8b 45 c0          	mov    -0x40(%rbp),%r8
  801681:	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
  801685:	48 8b 75 10          	mov    0x10(%rbp),%rsi
  801689:	4c 89 c3             	mov    %r8,%rbx
  80168c:	cd 30                	int    $0x30
  80168e:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
		  "b" (a3),
		  "D" (a4),
		  "S" (a5)
		: "cc", "memory");

	if(check && ret > 0)
  801692:	83 7d d8 00          	cmpl   $0x0,-0x28(%rbp)
  801696:	74 3e                	je     8016d6 <syscall+0x83>
  801698:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  80169d:	7e 37                	jle    8016d6 <syscall+0x83>
		panic("syscall %d returned %d (> 0)", num, ret);
  80169f:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8016a3:	8b 45 dc             	mov    -0x24(%rbp),%eax
  8016a6:	49 89 d0             	mov    %rdx,%r8
  8016a9:	89 c1                	mov    %eax,%ecx
  8016ab:	48 ba a8 26 80 00 00 	movabs $0x8026a8,%rdx
  8016b2:	00 00 00 
  8016b5:	be 23 00 00 00       	mov    $0x23,%esi
  8016ba:	48 bf c5 26 80 00 00 	movabs $0x8026c5,%rdi
  8016c1:	00 00 00 
  8016c4:	b8 00 00 00 00       	mov    $0x0,%eax
  8016c9:	49 b9 06 20 80 00 00 	movabs $0x802006,%r9
  8016d0:	00 00 00 
  8016d3:	41 ff d1             	callq  *%r9

	return ret;
  8016d6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  8016da:	48 83 c4 48          	add    $0x48,%rsp
  8016de:	5b                   	pop    %rbx
  8016df:	5d                   	pop    %rbp
  8016e0:	c3                   	retq   

00000000008016e1 <sys_cputs>:

void
sys_cputs(const char *s, size_t len)
{
  8016e1:	55                   	push   %rbp
  8016e2:	48 89 e5             	mov    %rsp,%rbp
  8016e5:	48 83 ec 20          	sub    $0x20,%rsp
  8016e9:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8016ed:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	syscall(SYS_cputs, 0, (uint64_t)s, len, 0, 0, 0);
  8016f1:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8016f5:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8016f9:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  801700:	00 
  801701:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  801707:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  80170d:	48 89 d1             	mov    %rdx,%rcx
  801710:	48 89 c2             	mov    %rax,%rdx
  801713:	be 00 00 00 00       	mov    $0x0,%esi
  801718:	bf 00 00 00 00       	mov    $0x0,%edi
  80171d:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801724:	00 00 00 
  801727:	ff d0                	callq  *%rax
}
  801729:	c9                   	leaveq 
  80172a:	c3                   	retq   

000000000080172b <sys_cgetc>:

int
sys_cgetc(void)
{
  80172b:	55                   	push   %rbp
  80172c:	48 89 e5             	mov    %rsp,%rbp
  80172f:	48 83 ec 10          	sub    $0x10,%rsp
	return syscall(SYS_cgetc, 0, 0, 0, 0, 0, 0);
  801733:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  80173a:	00 
  80173b:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  801741:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  801747:	b9 00 00 00 00       	mov    $0x0,%ecx
  80174c:	ba 00 00 00 00       	mov    $0x0,%edx
  801751:	be 00 00 00 00       	mov    $0x0,%esi
  801756:	bf 01 00 00 00       	mov    $0x1,%edi
  80175b:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801762:	00 00 00 
  801765:	ff d0                	callq  *%rax
}
  801767:	c9                   	leaveq 
  801768:	c3                   	retq   

0000000000801769 <sys_env_destroy>:

int
sys_env_destroy(envid_t envid)
{
  801769:	55                   	push   %rbp
  80176a:	48 89 e5             	mov    %rsp,%rbp
  80176d:	48 83 ec 10          	sub    $0x10,%rsp
  801771:	89 7d fc             	mov    %edi,-0x4(%rbp)
	return syscall(SYS_env_destroy, 1, envid, 0, 0, 0, 0);
  801774:	8b 45 fc             	mov    -0x4(%rbp),%eax
  801777:	48 98                	cltq   
  801779:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  801780:	00 
  801781:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  801787:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  80178d:	b9 00 00 00 00       	mov    $0x0,%ecx
  801792:	48 89 c2             	mov    %rax,%rdx
  801795:	be 01 00 00 00       	mov    $0x1,%esi
  80179a:	bf 03 00 00 00       	mov    $0x3,%edi
  80179f:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  8017a6:	00 00 00 
  8017a9:	ff d0                	callq  *%rax
}
  8017ab:	c9                   	leaveq 
  8017ac:	c3                   	retq   

00000000008017ad <sys_getenvid>:

envid_t
sys_getenvid(void)
{
  8017ad:	55                   	push   %rbp
  8017ae:	48 89 e5             	mov    %rsp,%rbp
  8017b1:	48 83 ec 10          	sub    $0x10,%rsp
	 return syscall(SYS_getenvid, 0, 0, 0, 0, 0, 0);
  8017b5:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  8017bc:	00 
  8017bd:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  8017c3:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  8017c9:	b9 00 00 00 00       	mov    $0x0,%ecx
  8017ce:	ba 00 00 00 00       	mov    $0x0,%edx
  8017d3:	be 00 00 00 00       	mov    $0x0,%esi
  8017d8:	bf 02 00 00 00       	mov    $0x2,%edi
  8017dd:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  8017e4:	00 00 00 
  8017e7:	ff d0                	callq  *%rax
}
  8017e9:	c9                   	leaveq 
  8017ea:	c3                   	retq   

00000000008017eb <sys_yield>:

void
sys_yield(void)
{
  8017eb:	55                   	push   %rbp
  8017ec:	48 89 e5             	mov    %rsp,%rbp
  8017ef:	48 83 ec 10          	sub    $0x10,%rsp
	syscall(SYS_yield, 0, 0, 0, 0, 0, 0);
  8017f3:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  8017fa:	00 
  8017fb:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  801801:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  801807:	b9 00 00 00 00       	mov    $0x0,%ecx
  80180c:	ba 00 00 00 00       	mov    $0x0,%edx
  801811:	be 00 00 00 00       	mov    $0x0,%esi
  801816:	bf 0a 00 00 00       	mov    $0xa,%edi
  80181b:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801822:	00 00 00 
  801825:	ff d0                	callq  *%rax
}
  801827:	c9                   	leaveq 
  801828:	c3                   	retq   

0000000000801829 <sys_page_alloc>:

int
sys_page_alloc(envid_t envid, void *va, int perm)
{
  801829:	55                   	push   %rbp
  80182a:	48 89 e5             	mov    %rsp,%rbp
  80182d:	48 83 ec 20          	sub    $0x20,%rsp
  801831:	89 7d fc             	mov    %edi,-0x4(%rbp)
  801834:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  801838:	89 55 f8             	mov    %edx,-0x8(%rbp)
	return syscall(SYS_page_alloc, 1, envid, (uint64_t) va, perm, 0, 0);
  80183b:	8b 45 f8             	mov    -0x8(%rbp),%eax
  80183e:	48 63 c8             	movslq %eax,%rcx
  801841:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  801845:	8b 45 fc             	mov    -0x4(%rbp),%eax
  801848:	48 98                	cltq   
  80184a:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  801851:	00 
  801852:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  801858:	49 89 c8             	mov    %rcx,%r8
  80185b:	48 89 d1             	mov    %rdx,%rcx
  80185e:	48 89 c2             	mov    %rax,%rdx
  801861:	be 01 00 00 00       	mov    $0x1,%esi
  801866:	bf 04 00 00 00       	mov    $0x4,%edi
  80186b:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801872:	00 00 00 
  801875:	ff d0                	callq  *%rax
}
  801877:	c9                   	leaveq 
  801878:	c3                   	retq   

0000000000801879 <sys_page_map>:

int
sys_page_map(envid_t srcenv, void *srcva, envid_t dstenv, void *dstva, int perm)
{
  801879:	55                   	push   %rbp
  80187a:	48 89 e5             	mov    %rsp,%rbp
  80187d:	48 83 ec 30          	sub    $0x30,%rsp
  801881:	89 7d fc             	mov    %edi,-0x4(%rbp)
  801884:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  801888:	89 55 f8             	mov    %edx,-0x8(%rbp)
  80188b:	48 89 4d e8          	mov    %rcx,-0x18(%rbp)
  80188f:	44 89 45 e4          	mov    %r8d,-0x1c(%rbp)
	return syscall(SYS_page_map, 1, srcenv, (uint64_t) srcva, dstenv, (uint64_t) dstva, perm);
  801893:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  801896:	48 63 c8             	movslq %eax,%rcx
  801899:	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
  80189d:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8018a0:	48 63 f0             	movslq %eax,%rsi
  8018a3:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8018a7:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8018aa:	48 98                	cltq   
  8018ac:	48 89 0c 24          	mov    %rcx,(%rsp)
  8018b0:	49 89 f9             	mov    %rdi,%r9
  8018b3:	49 89 f0             	mov    %rsi,%r8
  8018b6:	48 89 d1             	mov    %rdx,%rcx
  8018b9:	48 89 c2             	mov    %rax,%rdx
  8018bc:	be 01 00 00 00       	mov    $0x1,%esi
  8018c1:	bf 05 00 00 00       	mov    $0x5,%edi
  8018c6:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  8018cd:	00 00 00 
  8018d0:	ff d0                	callq  *%rax
}
  8018d2:	c9                   	leaveq 
  8018d3:	c3                   	retq   

00000000008018d4 <sys_page_unmap>:

int
sys_page_unmap(envid_t envid, void *va)
{
  8018d4:	55                   	push   %rbp
  8018d5:	48 89 e5             	mov    %rsp,%rbp
  8018d8:	48 83 ec 20          	sub    $0x20,%rsp
  8018dc:	89 7d fc             	mov    %edi,-0x4(%rbp)
  8018df:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	return syscall(SYS_page_unmap, 1, envid, (uint64_t) va, 0, 0, 0);
  8018e3:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8018e7:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8018ea:	48 98                	cltq   
  8018ec:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  8018f3:	00 
  8018f4:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  8018fa:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  801900:	48 89 d1             	mov    %rdx,%rcx
  801903:	48 89 c2             	mov    %rax,%rdx
  801906:	be 01 00 00 00       	mov    $0x1,%esi
  80190b:	bf 06 00 00 00       	mov    $0x6,%edi
  801910:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801917:	00 00 00 
  80191a:	ff d0                	callq  *%rax
}
  80191c:	c9                   	leaveq 
  80191d:	c3                   	retq   

000000000080191e <sys_env_set_status>:

// sys_exofork is inlined in lib.h

int
sys_env_set_status(envid_t envid, int status)
{
  80191e:	55                   	push   %rbp
  80191f:	48 89 e5             	mov    %rsp,%rbp
  801922:	48 83 ec 10          	sub    $0x10,%rsp
  801926:	89 7d fc             	mov    %edi,-0x4(%rbp)
  801929:	89 75 f8             	mov    %esi,-0x8(%rbp)
	return syscall(SYS_env_set_status, 1, envid, status, 0, 0, 0);
  80192c:	8b 45 f8             	mov    -0x8(%rbp),%eax
  80192f:	48 63 d0             	movslq %eax,%rdx
  801932:	8b 45 fc             	mov    -0x4(%rbp),%eax
  801935:	48 98                	cltq   
  801937:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  80193e:	00 
  80193f:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  801945:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  80194b:	48 89 d1             	mov    %rdx,%rcx
  80194e:	48 89 c2             	mov    %rax,%rdx
  801951:	be 01 00 00 00       	mov    $0x1,%esi
  801956:	bf 08 00 00 00       	mov    $0x8,%edi
  80195b:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801962:	00 00 00 
  801965:	ff d0                	callq  *%rax
}
  801967:	c9                   	leaveq 
  801968:	c3                   	retq   

0000000000801969 <sys_env_set_pgfault_upcall>:

int
sys_env_set_pgfault_upcall(envid_t envid, void *upcall)
{
  801969:	55                   	push   %rbp
  80196a:	48 89 e5             	mov    %rsp,%rbp
  80196d:	48 83 ec 20          	sub    $0x20,%rsp
  801971:	89 7d fc             	mov    %edi,-0x4(%rbp)
  801974:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	return syscall(SYS_env_set_pgfault_upcall, 1, envid, (uint64_t) upcall, 0, 0, 0);
  801978:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  80197c:	8b 45 fc             	mov    -0x4(%rbp),%eax
  80197f:	48 98                	cltq   
  801981:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  801988:	00 
  801989:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  80198f:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  801995:	48 89 d1             	mov    %rdx,%rcx
  801998:	48 89 c2             	mov    %rax,%rdx
  80199b:	be 01 00 00 00       	mov    $0x1,%esi
  8019a0:	bf 09 00 00 00       	mov    $0x9,%edi
  8019a5:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  8019ac:	00 00 00 
  8019af:	ff d0                	callq  *%rax
}
  8019b1:	c9                   	leaveq 
  8019b2:	c3                   	retq   

00000000008019b3 <sys_ipc_try_send>:

int
sys_ipc_try_send(envid_t envid, uint64_t value, void *srcva, int perm)
{
  8019b3:	55                   	push   %rbp
  8019b4:	48 89 e5             	mov    %rsp,%rbp
  8019b7:	48 83 ec 20          	sub    $0x20,%rsp
  8019bb:	89 7d fc             	mov    %edi,-0x4(%rbp)
  8019be:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  8019c2:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8019c6:	89 4d f8             	mov    %ecx,-0x8(%rbp)
	return syscall(SYS_ipc_try_send, 0, envid, value, (uint64_t) srcva, perm, 0);
  8019c9:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8019cc:	48 63 f0             	movslq %eax,%rsi
  8019cf:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8019d3:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8019d6:	48 98                	cltq   
  8019d8:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8019dc:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  8019e3:	00 
  8019e4:	49 89 f1             	mov    %rsi,%r9
  8019e7:	49 89 c8             	mov    %rcx,%r8
  8019ea:	48 89 d1             	mov    %rdx,%rcx
  8019ed:	48 89 c2             	mov    %rax,%rdx
  8019f0:	be 00 00 00 00       	mov    $0x0,%esi
  8019f5:	bf 0b 00 00 00       	mov    $0xb,%edi
  8019fa:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801a01:	00 00 00 
  801a04:	ff d0                	callq  *%rax
}
  801a06:	c9                   	leaveq 
  801a07:	c3                   	retq   

0000000000801a08 <sys_ipc_recv>:

int
sys_ipc_recv(void *dstva)
{
  801a08:	55                   	push   %rbp
  801a09:	48 89 e5             	mov    %rsp,%rbp
  801a0c:	48 83 ec 10          	sub    $0x10,%rsp
  801a10:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	return syscall(SYS_ipc_recv, 1, (uint64_t)dstva, 0, 0, 0, 0);
  801a14:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801a18:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  801a1f:	00 
  801a20:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  801a26:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  801a2c:	b9 00 00 00 00       	mov    $0x0,%ecx
  801a31:	48 89 c2             	mov    %rax,%rdx
  801a34:	be 01 00 00 00       	mov    $0x1,%esi
  801a39:	bf 0c 00 00 00       	mov    $0xc,%edi
  801a3e:	48 b8 53 16 80 00 00 	movabs $0x801653,%rax
  801a45:	00 00 00 
  801a48:	ff d0                	callq  *%rax
}
  801a4a:	c9                   	leaveq 
  801a4b:	c3                   	retq   

0000000000801a4c <pgfault>:
// Custom page fault handler - if faulting page is copy-on-write,
// map in our own private writable copy.
//
static void
pgfault(struct UTrapframe *utf)
{
  801a4c:	55                   	push   %rbp
  801a4d:	48 89 e5             	mov    %rsp,%rbp
  801a50:	48 83 ec 40          	sub    $0x40,%rsp
  801a54:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)

	void *addr = (void *) utf->utf_fault_va;
  801a58:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  801a5c:	48 8b 00             	mov    (%rax),%rax
  801a5f:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
        uint32_t err = utf->utf_err;
  801a63:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  801a67:	48 8b 40 08          	mov    0x8(%rax),%rax
  801a6b:	89 45 f4             	mov    %eax,-0xc(%rbp)
        //   Use the read-only page table mappings at vpt
        //   (see <inc/memlayout.h>).

        // LAB 4: Your code here.
	void *va;
	va = ROUNDDOWN(addr, PGSIZE);
  801a6e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801a72:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
  801a76:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  801a7a:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  801a80:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	int pageno = PPN(va);
  801a84:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  801a88:	48 c1 e8 0c          	shr    $0xc,%rax
  801a8c:	89 45 dc             	mov    %eax,-0x24(%rbp)
        int pte = uvpt[pageno];
  801a8f:	48 b8 00 00 00 00 00 	movabs $0x10000000000,%rax
  801a96:	01 00 00 
  801a99:	8b 55 dc             	mov    -0x24(%rbp),%edx
  801a9c:	48 63 d2             	movslq %edx,%rdx
  801a9f:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  801aa3:	89 45 d8             	mov    %eax,-0x28(%rbp)

        if (!(err & FEC_WR))
  801aa6:	8b 45 f4             	mov    -0xc(%rbp),%eax
  801aa9:	83 e0 02             	and    $0x2,%eax
  801aac:	85 c0                	test   %eax,%eax
  801aae:	75 2a                	jne    801ada <pgfault+0x8e>
             panic("Faulting access is not write ");
  801ab0:	48 ba d8 26 80 00 00 	movabs $0x8026d8,%rdx
  801ab7:	00 00 00 
  801aba:	be 24 00 00 00       	mov    $0x24,%esi
  801abf:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801ac6:	00 00 00 
  801ac9:	b8 00 00 00 00       	mov    $0x0,%eax
  801ace:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801ad5:	00 00 00 
  801ad8:	ff d1                	callq  *%rcx


	if(!(pte & PTE_COW))
  801ada:	8b 45 d8             	mov    -0x28(%rbp),%eax
  801add:	25 00 08 00 00       	and    $0x800,%eax
  801ae2:	85 c0                	test   %eax,%eax
  801ae4:	75 2a                	jne    801b10 <pgfault+0xc4>
	  panic("Page entry is not on COW page");
  801ae6:	48 ba 01 27 80 00 00 	movabs $0x802701,%rdx
  801aed:	00 00 00 
  801af0:	be 28 00 00 00       	mov    $0x28,%esi
  801af5:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801afc:	00 00 00 
  801aff:	b8 00 00 00 00       	mov    $0x0,%eax
  801b04:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801b0b:	00 00 00 
  801b0e:	ff d1                	callq  *%rcx
        // Hint:
        //   You should make three system calls.
        //   No need to explicitly delete the old page's mapping.

        // LAB 4: Your code here.
	envid_t id = sys_getenvid();
  801b10:	48 b8 ad 17 80 00 00 	movabs $0x8017ad,%rax
  801b17:	00 00 00 
  801b1a:	ff d0                	callq  *%rax
  801b1c:	89 45 d4             	mov    %eax,-0x2c(%rbp)
        if((sys_page_alloc(id, (void *)PFTEMP, PTE_P|PTE_U|PTE_W)) < 0)
  801b1f:	8b 45 d4             	mov    -0x2c(%rbp),%eax
  801b22:	ba 07 00 00 00       	mov    $0x7,%edx
  801b27:	be 00 f0 5f 00       	mov    $0x5ff000,%esi
  801b2c:	89 c7                	mov    %eax,%edi
  801b2e:	48 b8 29 18 80 00 00 	movabs $0x801829,%rax
  801b35:	00 00 00 
  801b38:	ff d0                	callq  *%rax
  801b3a:	85 c0                	test   %eax,%eax
  801b3c:	79 2a                	jns    801b68 <pgfault+0x11c>
                panic("sys_page_alloc failed lib/fork.c:50");
  801b3e:	48 ba 20 27 80 00 00 	movabs $0x802720,%rdx
  801b45:	00 00 00 
  801b48:	be 34 00 00 00       	mov    $0x34,%esi
  801b4d:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801b54:	00 00 00 
  801b57:	b8 00 00 00 00       	mov    $0x0,%eax
  801b5c:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801b63:	00 00 00 
  801b66:	ff d1                	callq  *%rcx

        memcpy(PFTEMP, va, PGSIZE);
  801b68:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  801b6c:	ba 00 10 00 00       	mov    $0x1000,%edx
  801b71:	48 89 c6             	mov    %rax,%rsi
  801b74:	bf 00 f0 5f 00       	mov    $0x5ff000,%edi
  801b79:	48 b8 35 13 80 00 00 	movabs $0x801335,%rax
  801b80:	00 00 00 
  801b83:	ff d0                	callq  *%rax

        if ((sys_page_map(id, (void *)PFTEMP, id, (void *)va, PTE_P|PTE_U|PTE_W)) < 0)
  801b85:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  801b89:	8b 55 d4             	mov    -0x2c(%rbp),%edx
  801b8c:	8b 45 d4             	mov    -0x2c(%rbp),%eax
  801b8f:	41 b8 07 00 00 00    	mov    $0x7,%r8d
  801b95:	be 00 f0 5f 00       	mov    $0x5ff000,%esi
  801b9a:	89 c7                	mov    %eax,%edi
  801b9c:	48 b8 79 18 80 00 00 	movabs $0x801879,%rax
  801ba3:	00 00 00 
  801ba6:	ff d0                	callq  *%rax
  801ba8:	85 c0                	test   %eax,%eax
  801baa:	79 2a                	jns    801bd6 <pgfault+0x18a>
              panic(" page map failed lib/fork.c");
  801bac:	48 ba 44 27 80 00 00 	movabs $0x802744,%rdx
  801bb3:	00 00 00 
  801bb6:	be 39 00 00 00       	mov    $0x39,%esi
  801bbb:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801bc2:	00 00 00 
  801bc5:	b8 00 00 00 00       	mov    $0x0,%eax
  801bca:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801bd1:	00 00 00 
  801bd4:	ff d1                	callq  *%rcx

	if (sys_page_unmap(id, (void *)PFTEMP) < 0)
  801bd6:	8b 45 d4             	mov    -0x2c(%rbp),%eax
  801bd9:	be 00 f0 5f 00       	mov    $0x5ff000,%esi
  801bde:	89 c7                	mov    %eax,%edi
  801be0:	48 b8 d4 18 80 00 00 	movabs $0x8018d4,%rax
  801be7:	00 00 00 
  801bea:	ff d0                	callq  *%rax
  801bec:	85 c0                	test   %eax,%eax
  801bee:	79 2a                	jns    801c1a <pgfault+0x1ce>
              panic("sys_page_unmap failed lib/fork.c");
  801bf0:	48 ba 60 27 80 00 00 	movabs $0x802760,%rdx
  801bf7:	00 00 00 
  801bfa:	be 3c 00 00 00       	mov    $0x3c,%esi
  801bff:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801c06:	00 00 00 
  801c09:	b8 00 00 00 00       	mov    $0x0,%eax
  801c0e:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801c15:	00 00 00 
  801c18:	ff d1                	callq  *%rcx
	

}
  801c1a:	c9                   	leaveq 
  801c1b:	c3                   	retq   

0000000000801c1c <duppage>:
// Returns: 0 on success, < 0 on error.
// It is also OK to panic on error.
//
static int
duppage(envid_t envid, unsigned pn)
{
  801c1c:	55                   	push   %rbp
  801c1d:	48 89 e5             	mov    %rsp,%rbp
  801c20:	48 83 ec 30          	sub    $0x30,%rsp
  801c24:	89 7d dc             	mov    %edi,-0x24(%rbp)
  801c27:	89 75 d8             	mov    %esi,-0x28(%rbp)
	
	uint64_t va;
        int r;
        int pte = uvpt[pn];
  801c2a:	48 b8 00 00 00 00 00 	movabs $0x10000000000,%rax
  801c31:	01 00 00 
  801c34:	8b 55 d8             	mov    -0x28(%rbp),%edx
  801c37:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  801c3b:	89 45 f8             	mov    %eax,-0x8(%rbp)
        int perm = pte & 0xfff;
  801c3e:	8b 45 f8             	mov    -0x8(%rbp),%eax
  801c41:	25 ff 0f 00 00       	and    $0xfff,%eax
  801c46:	89 45 fc             	mov    %eax,-0x4(%rbp)
        va = ROUNDDOWN(pn * PGSIZE, PGSIZE);
  801c49:	8b 45 d8             	mov    -0x28(%rbp),%eax
  801c4c:	c1 e0 0c             	shl    $0xc,%eax
  801c4f:	89 c0                	mov    %eax,%eax
  801c51:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
  801c55:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  801c59:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  801c5d:	81 e2 ff 0f 00 00    	and    $0xfff,%edx
  801c63:	29 d0                	sub    %edx,%eax
  801c65:	89 c0                	mov    %eax,%eax
  801c67:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	int err;
	int perm1 = perm;
  801c6b:	8b 45 fc             	mov    -0x4(%rbp),%eax
  801c6e:	89 45 e4             	mov    %eax,-0x1c(%rbp)
        if((perm & PTE_W) || (perm & PTE_COW)) 
  801c71:	8b 45 fc             	mov    -0x4(%rbp),%eax
  801c74:	83 e0 02             	and    $0x2,%eax
  801c77:	85 c0                	test   %eax,%eax
  801c79:	75 0c                	jne    801c87 <duppage+0x6b>
  801c7b:	8b 45 fc             	mov    -0x4(%rbp),%eax
  801c7e:	25 00 08 00 00       	and    $0x800,%eax
  801c83:	85 c0                	test   %eax,%eax
  801c85:	74 0b                	je     801c92 <duppage+0x76>
	{
	   perm = perm | PTE_COW;
  801c87:	81 4d fc 00 08 00 00 	orl    $0x800,-0x4(%rbp)
 	   perm = perm & (~PTE_W);	
  801c8e:	83 65 fc fd          	andl   $0xfffffffd,-0x4(%rbp)
	}

 	if(sys_page_map(thisenv->env_id, (void *) va, envid, (void *) va, perm) < 0)
  801c92:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  801c96:	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
  801c9a:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  801ca1:	00 00 00 
  801ca4:	48 8b 00             	mov    (%rax),%rax
  801ca7:	8b 80 c8 00 00 00    	mov    0xc8(%rax),%eax
  801cad:	8b 7d fc             	mov    -0x4(%rbp),%edi
  801cb0:	8b 55 dc             	mov    -0x24(%rbp),%edx
  801cb3:	41 89 f8             	mov    %edi,%r8d
  801cb6:	89 c7                	mov    %eax,%edi
  801cb8:	48 b8 79 18 80 00 00 	movabs $0x801879,%rax
  801cbf:	00 00 00 
  801cc2:	ff d0                	callq  *%rax
  801cc4:	85 c0                	test   %eax,%eax
  801cc6:	79 2a                	jns    801cf2 <duppage+0xd6>
           panic("page map failed in duplicate");
  801cc8:	48 ba 81 27 80 00 00 	movabs $0x802781,%rdx
  801ccf:	00 00 00 
  801cd2:	be 5e 00 00 00       	mov    $0x5e,%esi
  801cd7:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801cde:	00 00 00 
  801ce1:	b8 00 00 00 00       	mov    $0x0,%eax
  801ce6:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801ced:	00 00 00 
  801cf0:	ff d1                	callq  *%rcx
	
	if((perm1 & PTE_W) || (perm1 & PTE_COW))
  801cf2:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  801cf5:	83 e0 02             	and    $0x2,%eax
  801cf8:	85 c0                	test   %eax,%eax
  801cfa:	75 0c                	jne    801d08 <duppage+0xec>
  801cfc:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  801cff:	25 00 08 00 00       	and    $0x800,%eax
  801d04:	85 c0                	test   %eax,%eax
  801d06:	74 7b                	je     801d83 <duppage+0x167>
	{
	  err = sys_page_map(thisenv->env_id, (void *)va, thisenv->env_id, (void *)va, perm);
  801d08:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  801d0c:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  801d13:	00 00 00 
  801d16:	48 8b 00             	mov    (%rax),%rax
  801d19:	8b 90 c8 00 00 00    	mov    0xc8(%rax),%edx
  801d1f:	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
  801d23:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  801d2a:	00 00 00 
  801d2d:	48 8b 00             	mov    (%rax),%rax
  801d30:	8b 80 c8 00 00 00    	mov    0xc8(%rax),%eax
  801d36:	8b 7d fc             	mov    -0x4(%rbp),%edi
  801d39:	41 89 f8             	mov    %edi,%r8d
  801d3c:	89 c7                	mov    %eax,%edi
  801d3e:	48 b8 79 18 80 00 00 	movabs $0x801879,%rax
  801d45:	00 00 00 
  801d48:	ff d0                	callq  *%rax
  801d4a:	89 45 e0             	mov    %eax,-0x20(%rbp)
	  if(err < 0) 
  801d4d:	83 7d e0 00          	cmpl   $0x0,-0x20(%rbp)
  801d51:	79 30                	jns    801d83 <duppage+0x167>
	    panic("Own page map failed %e", err); 
  801d53:	8b 45 e0             	mov    -0x20(%rbp),%eax
  801d56:	89 c1                	mov    %eax,%ecx
  801d58:	48 ba 9e 27 80 00 00 	movabs $0x80279e,%rdx
  801d5f:	00 00 00 
  801d62:	be 64 00 00 00       	mov    $0x64,%esi
  801d67:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801d6e:	00 00 00 
  801d71:	b8 00 00 00 00       	mov    $0x0,%eax
  801d76:	49 b8 06 20 80 00 00 	movabs $0x802006,%r8
  801d7d:	00 00 00 
  801d80:	41 ff d0             	callq  *%r8
	}
	  return 0;	   	
  801d83:	b8 00 00 00 00       	mov    $0x0,%eax
	
        // if(sys_page_map(thisenv->env_id, (void *)va, envid, (void *)va, perm) < 0)
	  //  panic("mapping failed without COW");

	//return 0;
}
  801d88:	c9                   	leaveq 
  801d89:	c3                   	retq   

0000000000801d8a <fork>:
//   Neither user exception stack should ever be marked copy-on-write,
//   so you must allocate a new page for the child's user exception stack.
//
envid_t
fork(void)
{
  801d8a:	55                   	push   %rbp
  801d8b:	48 89 e5             	mov    %rsp,%rbp
  801d8e:	48 83 ec 10          	sub    $0x10,%rsp

	envid_t child_id;        
        //int r;
	uint8_t *addr;

        set_pgfault_handler(pgfault);
  801d92:	48 bf 4c 1a 80 00 00 	movabs $0x801a4c,%rdi
  801d99:	00 00 00 
  801d9c:	48 b8 1a 21 80 00 00 	movabs $0x80211a,%rax
  801da3:	00 00 00 
  801da6:	ff d0                	callq  *%rax
// This must be inlined.  Exercise for reader: why?
static __inline envid_t __attribute__((always_inline))
sys_exofork(void)
{
	envid_t ret;
	__asm __volatile("int %2"
  801da8:	b8 07 00 00 00       	mov    $0x7,%eax
  801dad:	cd 30                	int    $0x30
  801daf:	89 45 f0             	mov    %eax,-0x10(%rbp)
		: "=a" (ret)
		: "a" (SYS_exofork),
		  "i" (T_SYSCALL)
	);
	return ret;
  801db2:	8b 45 f0             	mov    -0x10(%rbp),%eax
        child_id = sys_exofork();
  801db5:	89 45 f4             	mov    %eax,-0xc(%rbp)

        if(child_id < 0)
  801db8:	83 7d f4 00          	cmpl   $0x0,-0xc(%rbp)
  801dbc:	79 2a                	jns    801de8 <fork+0x5e>
             panic("child not created lib/fork.c");
  801dbe:	48 ba b5 27 80 00 00 	movabs $0x8027b5,%rdx
  801dc5:	00 00 00 
  801dc8:	be 93 00 00 00       	mov    $0x93,%esi
  801dcd:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801dd4:	00 00 00 
  801dd7:	b8 00 00 00 00       	mov    $0x0,%eax
  801ddc:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801de3:	00 00 00 
  801de6:	ff d1                	callq  *%rcx

        if(child_id == 0)
  801de8:	83 7d f4 00          	cmpl   $0x0,-0xc(%rbp)
  801dec:	75 46                	jne    801e34 <fork+0xaa>
	 {
            thisenv = &envs[ENVX(sys_getenvid())];
  801dee:	48 b8 ad 17 80 00 00 	movabs $0x8017ad,%rax
  801df5:	00 00 00 
  801df8:	ff d0                	callq  *%rax
  801dfa:	25 ff 03 00 00       	and    $0x3ff,%eax
  801dff:	48 63 d0             	movslq %eax,%rdx
  801e02:	48 89 d0             	mov    %rdx,%rax
  801e05:	48 c1 e0 03          	shl    $0x3,%rax
  801e09:	48 01 d0             	add    %rdx,%rax
  801e0c:	48 c1 e0 05          	shl    $0x5,%rax
  801e10:	48 ba 00 00 80 00 80 	movabs $0x8000800000,%rdx
  801e17:	00 00 00 
  801e1a:	48 01 c2             	add    %rax,%rdx
  801e1d:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  801e24:	00 00 00 
  801e27:	48 89 10             	mov    %rdx,(%rax)
            return 0;
  801e2a:	b8 00 00 00 00       	mov    $0x0,%eax
  801e2f:	e9 a2 01 00 00       	jmpq   801fd6 <fork+0x24c>
         }

	extern unsigned char end[];
        for (addr = (uint8_t *)UTEXT; addr < end/*USTACKTOP-PGSIZE*/; addr += PGSIZE) 
  801e34:	48 c7 45 f8 00 00 80 	movq   $0x800000,-0x8(%rbp)
  801e3b:	00 
  801e3c:	eb 6b                	jmp    801ea9 <fork+0x11f>
		//  continue;
		
		//if(!(uvpde[VPDPE(addr)] & PTE_P))
	          // continue;
	
                if(!(uvpd[VPD(addr)] & PTE_P))
  801e3e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801e42:	48 c1 e8 15          	shr    $0x15,%rax
  801e46:	48 89 c2             	mov    %rax,%rdx
  801e49:	48 b8 00 00 00 80 00 	movabs $0x10080000000,%rax
  801e50:	01 00 00 
  801e53:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  801e57:	83 e0 01             	and    $0x1,%eax
  801e5a:	48 85 c0             	test   %rax,%rax
  801e5d:	75 02                	jne    801e61 <fork+0xd7>
		  continue;
  801e5f:	eb 40                	jmp    801ea1 <fork+0x117>
		
		if(!(uvpt[VPN(addr)] & PTE_P))
  801e61:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801e65:	48 c1 e8 0c          	shr    $0xc,%rax
  801e69:	48 89 c2             	mov    %rax,%rdx
  801e6c:	48 b8 00 00 00 00 00 	movabs $0x10000000000,%rax
  801e73:	01 00 00 
  801e76:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  801e7a:	83 e0 01             	and    $0x1,%eax
  801e7d:	48 85 c0             	test   %rax,%rax
  801e80:	75 02                	jne    801e84 <fork+0xfa>
		  continue; 
  801e82:	eb 1d                	jmp    801ea1 <fork+0x117>
                       
		duppage(child_id, PPN(addr)); 
  801e84:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  801e88:	48 c1 e8 0c          	shr    $0xc,%rax
  801e8c:	89 c2                	mov    %eax,%edx
  801e8e:	8b 45 f4             	mov    -0xc(%rbp),%eax
  801e91:	89 d6                	mov    %edx,%esi
  801e93:	89 c7                	mov    %eax,%edi
  801e95:	48 b8 1c 1c 80 00 00 	movabs $0x801c1c,%rax
  801e9c:	00 00 00 
  801e9f:	ff d0                	callq  *%rax
            thisenv = &envs[ENVX(sys_getenvid())];
            return 0;
         }

	extern unsigned char end[];
        for (addr = (uint8_t *)UTEXT; addr < end/*USTACKTOP-PGSIZE*/; addr += PGSIZE) 
  801ea1:	48 81 45 f8 00 10 00 	addq   $0x1000,-0x8(%rbp)
  801ea8:	00 
  801ea9:	48 b8 18 30 80 00 00 	movabs $0x803018,%rax
  801eb0:	00 00 00 
  801eb3:	48 39 45 f8          	cmp    %rax,-0x8(%rbp)
  801eb7:	72 85                	jb     801e3e <fork+0xb4>
		  continue; 
                       
		duppage(child_id, PPN(addr)); 
        }

	if((sys_page_alloc(child_id, (void *) (UXSTACKTOP - PGSIZE), PTE_P|PTE_U|PTE_W)) < 0)
  801eb9:	8b 45 f4             	mov    -0xc(%rbp),%eax
  801ebc:	ba 07 00 00 00       	mov    $0x7,%edx
  801ec1:	be 00 f0 7f ef       	mov    $0xef7ff000,%esi
  801ec6:	89 c7                	mov    %eax,%edi
  801ec8:	48 b8 29 18 80 00 00 	movabs $0x801829,%rax
  801ecf:	00 00 00 
  801ed2:	ff d0                	callq  *%rax
  801ed4:	85 c0                	test   %eax,%eax
  801ed6:	79 2a                	jns    801f02 <fork+0x178>
            panic("allocation in exception stack");	
  801ed8:	48 ba d2 27 80 00 00 	movabs $0x8027d2,%rdx
  801edf:	00 00 00 
  801ee2:	be ae 00 00 00       	mov    $0xae,%esi
  801ee7:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801eee:	00 00 00 
  801ef1:	b8 00 00 00 00       	mov    $0x0,%eax
  801ef6:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801efd:	00 00 00 
  801f00:	ff d1                	callq  *%rcx

        if(duppage(child_id, PPN(USTACKTOP-PGSIZE)) < 0)
  801f02:	8b 45 f4             	mov    -0xc(%rbp),%eax
  801f05:	be fd f7 0e 00       	mov    $0xef7fd,%esi
  801f0a:	89 c7                	mov    %eax,%edi
  801f0c:	48 b8 1c 1c 80 00 00 	movabs $0x801c1c,%rax
  801f13:	00 00 00 
  801f16:	ff d0                	callq  *%rax
  801f18:	85 c0                	test   %eax,%eax
  801f1a:	79 2a                	jns    801f46 <fork+0x1bc>
	  panic("not able to duplicate stack");
  801f1c:	48 ba f0 27 80 00 00 	movabs $0x8027f0,%rdx
  801f23:	00 00 00 
  801f26:	be b1 00 00 00       	mov    $0xb1,%esi
  801f2b:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801f32:	00 00 00 
  801f35:	b8 00 00 00 00       	mov    $0x0,%eax
  801f3a:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801f41:	00 00 00 
  801f44:	ff d1                	callq  *%rcx

        if (sys_env_set_pgfault_upcall(child_id, _pgfault_upcall) < 0)
  801f46:	8b 45 f4             	mov    -0xc(%rbp),%eax
  801f49:	48 be 01 22 80 00 00 	movabs $0x802201,%rsi
  801f50:	00 00 00 
  801f53:	89 c7                	mov    %eax,%edi
  801f55:	48 b8 69 19 80 00 00 	movabs $0x801969,%rax
  801f5c:	00 00 00 
  801f5f:	ff d0                	callq  *%rax
  801f61:	85 c0                	test   %eax,%eax
  801f63:	79 2a                	jns    801f8f <fork+0x205>
          panic("not able to set page fault upcall");
  801f65:	48 ba 10 28 80 00 00 	movabs $0x802810,%rdx
  801f6c:	00 00 00 
  801f6f:	be b4 00 00 00       	mov    $0xb4,%esi
  801f74:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801f7b:	00 00 00 
  801f7e:	b8 00 00 00 00       	mov    $0x0,%eax
  801f83:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801f8a:	00 00 00 
  801f8d:	ff d1                	callq  *%rcx

        if ((sys_env_set_status(child_id, ENV_RUNNABLE)) < 0)
  801f8f:	8b 45 f4             	mov    -0xc(%rbp),%eax
  801f92:	be 02 00 00 00       	mov    $0x2,%esi
  801f97:	89 c7                	mov    %eax,%edi
  801f99:	48 b8 1e 19 80 00 00 	movabs $0x80191e,%rax
  801fa0:	00 00 00 
  801fa3:	ff d0                	callq  *%rax
  801fa5:	85 c0                	test   %eax,%eax
  801fa7:	79 2a                	jns    801fd3 <fork+0x249>
          panic("Not able to make environment runnable");
  801fa9:	48 ba 38 28 80 00 00 	movabs $0x802838,%rdx
  801fb0:	00 00 00 
  801fb3:	be b7 00 00 00       	mov    $0xb7,%esi
  801fb8:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801fbf:	00 00 00 
  801fc2:	b8 00 00 00 00       	mov    $0x0,%eax
  801fc7:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  801fce:	00 00 00 
  801fd1:	ff d1                	callq  *%rcx

        return child_id;
  801fd3:	8b 45 f4             	mov    -0xc(%rbp),%eax

}
  801fd6:	c9                   	leaveq 
  801fd7:	c3                   	retq   

0000000000801fd8 <sfork>:

// Challenge!
int
sfork(void)
{
  801fd8:	55                   	push   %rbp
  801fd9:	48 89 e5             	mov    %rsp,%rbp
	panic("sfork not implemented");
  801fdc:	48 ba 5e 28 80 00 00 	movabs $0x80285e,%rdx
  801fe3:	00 00 00 
  801fe6:	be c1 00 00 00       	mov    $0xc1,%esi
  801feb:	48 bf f6 26 80 00 00 	movabs $0x8026f6,%rdi
  801ff2:	00 00 00 
  801ff5:	b8 00 00 00 00       	mov    $0x0,%eax
  801ffa:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  802001:	00 00 00 
  802004:	ff d1                	callq  *%rcx

0000000000802006 <_panic>:
 * It prints "panic: <message>", then causes a breakpoint exception,
 * which causes JOS to enter the JOS kernel monitor.
 */
void
_panic(const char *file, int line, const char *fmt, ...)
{
  802006:	55                   	push   %rbp
  802007:	48 89 e5             	mov    %rsp,%rbp
  80200a:	53                   	push   %rbx
  80200b:	48 81 ec f8 00 00 00 	sub    $0xf8,%rsp
  802012:	48 89 bd 18 ff ff ff 	mov    %rdi,-0xe8(%rbp)
  802019:	89 b5 14 ff ff ff    	mov    %esi,-0xec(%rbp)
  80201f:	48 89 8d 58 ff ff ff 	mov    %rcx,-0xa8(%rbp)
  802026:	4c 89 85 60 ff ff ff 	mov    %r8,-0xa0(%rbp)
  80202d:	4c 89 8d 68 ff ff ff 	mov    %r9,-0x98(%rbp)
  802034:	84 c0                	test   %al,%al
  802036:	74 23                	je     80205b <_panic+0x55>
  802038:	0f 29 85 70 ff ff ff 	movaps %xmm0,-0x90(%rbp)
  80203f:	0f 29 4d 80          	movaps %xmm1,-0x80(%rbp)
  802043:	0f 29 55 90          	movaps %xmm2,-0x70(%rbp)
  802047:	0f 29 5d a0          	movaps %xmm3,-0x60(%rbp)
  80204b:	0f 29 65 b0          	movaps %xmm4,-0x50(%rbp)
  80204f:	0f 29 6d c0          	movaps %xmm5,-0x40(%rbp)
  802053:	0f 29 75 d0          	movaps %xmm6,-0x30(%rbp)
  802057:	0f 29 7d e0          	movaps %xmm7,-0x20(%rbp)
  80205b:	48 89 95 08 ff ff ff 	mov    %rdx,-0xf8(%rbp)
	va_list ap;

	va_start(ap, fmt);
  802062:	c7 85 28 ff ff ff 18 	movl   $0x18,-0xd8(%rbp)
  802069:	00 00 00 
  80206c:	c7 85 2c ff ff ff 30 	movl   $0x30,-0xd4(%rbp)
  802073:	00 00 00 
  802076:	48 8d 45 10          	lea    0x10(%rbp),%rax
  80207a:	48 89 85 30 ff ff ff 	mov    %rax,-0xd0(%rbp)
  802081:	48 8d 85 40 ff ff ff 	lea    -0xc0(%rbp),%rax
  802088:	48 89 85 38 ff ff ff 	mov    %rax,-0xc8(%rbp)

	// Print the panic message
	cprintf("[%08x] user panic in %s at %s:%d: ",
  80208f:	48 b8 00 30 80 00 00 	movabs $0x803000,%rax
  802096:	00 00 00 
  802099:	48 8b 18             	mov    (%rax),%rbx
  80209c:	48 b8 ad 17 80 00 00 	movabs $0x8017ad,%rax
  8020a3:	00 00 00 
  8020a6:	ff d0                	callq  *%rax
  8020a8:	8b 8d 14 ff ff ff    	mov    -0xec(%rbp),%ecx
  8020ae:	48 8b 95 18 ff ff ff 	mov    -0xe8(%rbp),%rdx
  8020b5:	41 89 c8             	mov    %ecx,%r8d
  8020b8:	48 89 d1             	mov    %rdx,%rcx
  8020bb:	48 89 da             	mov    %rbx,%rdx
  8020be:	89 c6                	mov    %eax,%esi
  8020c0:	48 bf 78 28 80 00 00 	movabs $0x802878,%rdi
  8020c7:	00 00 00 
  8020ca:	b8 00 00 00 00       	mov    $0x0,%eax
  8020cf:	49 b9 45 03 80 00 00 	movabs $0x800345,%r9
  8020d6:	00 00 00 
  8020d9:	41 ff d1             	callq  *%r9
		sys_getenvid(), binaryname, file, line);
	vcprintf(fmt, ap);
  8020dc:	48 8d 95 28 ff ff ff 	lea    -0xd8(%rbp),%rdx
  8020e3:	48 8b 85 08 ff ff ff 	mov    -0xf8(%rbp),%rax
  8020ea:	48 89 d6             	mov    %rdx,%rsi
  8020ed:	48 89 c7             	mov    %rax,%rdi
  8020f0:	48 b8 99 02 80 00 00 	movabs $0x800299,%rax
  8020f7:	00 00 00 
  8020fa:	ff d0                	callq  *%rax
	cprintf("\n");
  8020fc:	48 bf 9b 28 80 00 00 	movabs $0x80289b,%rdi
  802103:	00 00 00 
  802106:	b8 00 00 00 00       	mov    $0x0,%eax
  80210b:	48 ba 45 03 80 00 00 	movabs $0x800345,%rdx
  802112:	00 00 00 
  802115:	ff d2                	callq  *%rdx

	// Cause a breakpoint exception
	while (1)
		asm volatile("int3");
  802117:	cc                   	int3   
  802118:	eb fd                	jmp    802117 <_panic+0x111>

000000000080211a <set_pgfault_handler>:
// at UXSTACKTOP), and tell the kernel to call the assembly-language
// _pgfault_upcall routine when a page fault occurs.
//
void
set_pgfault_handler(void (*handler)(struct UTrapframe *utf))
{
  80211a:	55                   	push   %rbp
  80211b:	48 89 e5             	mov    %rsp,%rbp
  80211e:	48 83 ec 10          	sub    $0x10,%rsp
  802122:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	int r;
	
	if (_pgfault_handler == 0) {
  802126:	48 b8 10 30 80 00 00 	movabs $0x803010,%rax
  80212d:	00 00 00 
  802130:	48 8b 00             	mov    (%rax),%rax
  802133:	48 85 c0             	test   %rax,%rax
  802136:	0f 85 b2 00 00 00    	jne    8021ee <set_pgfault_handler+0xd4>
		// First time through!
		// LAB 4: Your code here.
		
		if(sys_page_alloc(thisenv->env_id, (void *)(UXSTACKTOP-PGSIZE), PTE_P|PTE_U|PTE_W) != 0)
  80213c:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  802143:	00 00 00 
  802146:	48 8b 00             	mov    (%rax),%rax
  802149:	8b 80 c8 00 00 00    	mov    0xc8(%rax),%eax
  80214f:	ba 07 00 00 00       	mov    $0x7,%edx
  802154:	be 00 f0 7f ef       	mov    $0xef7ff000,%esi
  802159:	89 c7                	mov    %eax,%edi
  80215b:	48 b8 29 18 80 00 00 	movabs $0x801829,%rax
  802162:	00 00 00 
  802165:	ff d0                	callq  *%rax
  802167:	85 c0                	test   %eax,%eax
  802169:	74 2a                	je     802195 <set_pgfault_handler+0x7b>
		  panic("\nproblem in page allocation lib/pgfault.c\n");
  80216b:	48 ba a0 28 80 00 00 	movabs $0x8028a0,%rdx
  802172:	00 00 00 
  802175:	be 22 00 00 00       	mov    $0x22,%esi
  80217a:	48 bf cb 28 80 00 00 	movabs $0x8028cb,%rdi
  802181:	00 00 00 
  802184:	b8 00 00 00 00       	mov    $0x0,%eax
  802189:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  802190:	00 00 00 
  802193:	ff d1                	callq  *%rcx
		
	         if(sys_env_set_pgfault_upcall(thisenv->env_id, (void *)_pgfault_upcall) != 0)
  802195:	48 b8 08 30 80 00 00 	movabs $0x803008,%rax
  80219c:	00 00 00 
  80219f:	48 8b 00             	mov    (%rax),%rax
  8021a2:	8b 80 c8 00 00 00    	mov    0xc8(%rax),%eax
  8021a8:	48 be 01 22 80 00 00 	movabs $0x802201,%rsi
  8021af:	00 00 00 
  8021b2:	89 c7                	mov    %eax,%edi
  8021b4:	48 b8 69 19 80 00 00 	movabs $0x801969,%rax
  8021bb:	00 00 00 
  8021be:	ff d0                	callq  *%rax
  8021c0:	85 c0                	test   %eax,%eax
  8021c2:	74 2a                	je     8021ee <set_pgfault_handler+0xd4>
		   panic("set_pgfault_handler implemented but problems lib/pgfault.c");
  8021c4:	48 ba e0 28 80 00 00 	movabs $0x8028e0,%rdx
  8021cb:	00 00 00 
  8021ce:	be 25 00 00 00       	mov    $0x25,%esi
  8021d3:	48 bf cb 28 80 00 00 	movabs $0x8028cb,%rdi
  8021da:	00 00 00 
  8021dd:	b8 00 00 00 00       	mov    $0x0,%eax
  8021e2:	48 b9 06 20 80 00 00 	movabs $0x802006,%rcx
  8021e9:	00 00 00 
  8021ec:	ff d1                	callq  *%rcx
	}

	// Save handler pointer for assembly to call.
	_pgfault_handler = handler;
  8021ee:	48 b8 10 30 80 00 00 	movabs $0x803010,%rax
  8021f5:	00 00 00 
  8021f8:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8021fc:	48 89 10             	mov    %rdx,(%rax)
}
  8021ff:	c9                   	leaveq 
  802200:	c3                   	retq   

0000000000802201 <_pgfault_upcall>:
.globl _pgfault_upcall
_pgfault_upcall:
	// Call the C page fault handler.
	// function argument: pointer to UTF
	
	movq  %rsp,%rdi                // passing the function argument in rdi
  802201:	48 89 e7             	mov    %rsp,%rdi
	movabs _pgfault_handler, %rax
  802204:	48 a1 10 30 80 00 00 	movabs 0x803010,%rax
  80220b:	00 00 00 
	call *%rax
  80220e:	ff d0                	callq  *%rax
	// registers are available for intermediate calculations.  You
	// may find that you have to rearrange your code in non-obvious
	// ways as registers become unavailable as scratch space.
	//
	// LAB 4: Your code here.                
	movq %rsp, %rdi;	
  802210:	48 89 e7             	mov    %rsp,%rdi
	movq 136(%rsp), %rbx;
  802213:	48 8b 9c 24 88 00 00 	mov    0x88(%rsp),%rbx
  80221a:	00 
	movq 152(%rsp), %rsp;// Going to another stack for storing rip	
  80221b:	48 8b a4 24 98 00 00 	mov    0x98(%rsp),%rsp
  802222:	00 
	pushq %rbx;
  802223:	53                   	push   %rbx
	movq %rsp, %rbx;	
  802224:	48 89 e3             	mov    %rsp,%rbx
	movq %rdi, %rsp;	
  802227:	48 89 fc             	mov    %rdi,%rsp
	movq %rbx, 152(%rsp)	
  80222a:	48 89 9c 24 98 00 00 	mov    %rbx,0x98(%rsp)
  802231:	00 
   
	// Restore the trap-time registers.  After you do this, you
	// can no longer modify any general-purpose registers.
	// LAB 4: Your code here.
	addq $16, %rsp;	
  802232:	48 83 c4 10          	add    $0x10,%rsp
	POPA_;  // getting all register values back
  802236:	4c 8b 3c 24          	mov    (%rsp),%r15
  80223a:	4c 8b 74 24 08       	mov    0x8(%rsp),%r14
  80223f:	4c 8b 6c 24 10       	mov    0x10(%rsp),%r13
  802244:	4c 8b 64 24 18       	mov    0x18(%rsp),%r12
  802249:	4c 8b 5c 24 20       	mov    0x20(%rsp),%r11
  80224e:	4c 8b 54 24 28       	mov    0x28(%rsp),%r10
  802253:	4c 8b 4c 24 30       	mov    0x30(%rsp),%r9
  802258:	4c 8b 44 24 38       	mov    0x38(%rsp),%r8
  80225d:	48 8b 74 24 40       	mov    0x40(%rsp),%rsi
  802262:	48 8b 7c 24 48       	mov    0x48(%rsp),%rdi
  802267:	48 8b 6c 24 50       	mov    0x50(%rsp),%rbp
  80226c:	48 8b 54 24 58       	mov    0x58(%rsp),%rdx
  802271:	48 8b 4c 24 60       	mov    0x60(%rsp),%rcx
  802276:	48 8b 5c 24 68       	mov    0x68(%rsp),%rbx
  80227b:	48 8b 44 24 70       	mov    0x70(%rsp),%rax
  802280:	48 83 c4 78          	add    $0x78,%rsp

	// Restore eflags from the stack.  After you do this, you can
	// no longer use arithmetic operations or anything else that
	// modifies eflags.
	// LAB 4: Your code here.
	add $8, %rsp; //Jump rip field  
  802284:	48 83 c4 08          	add    $0x8,%rsp
	popfq
  802288:	9d                   	popfq  

	// Switch back to the adjusted trap-time stack.
	// LAB 4: Your code here.
	popq %rsp   //USTACK
  802289:	5c                   	pop    %rsp

	// Return to re-execute the instruction that faulted.
	// LAB 4: Your code here.
	ret   
  80228a:	c3                   	retq   
