
obj/fs/fs:     file format elf32-i386


Disassembly of section .text:

00800020 <_start>:
// starts us running when we are initially loaded into a new environment.
.text
.globl _start
_start:
	// See if we were started with arguments on the stack
	cmpl $USTACKTOP, %esp
  800020:	81 fc 00 e0 bf ee    	cmp    $0xeebfe000,%esp
	jne args_exist
  800026:	75 04                	jne    80002c <args_exist>

	// If not, push dummy argc/argv arguments.
	// This happens when we are loaded by the kernel,
	// because the kernel does not know about passing arguments.
	pushl $0
  800028:	6a 00                	push   $0x0
	pushl $0
  80002a:	6a 00                	push   $0x0

0080002c <args_exist>:

args_exist:
	call libmain
  80002c:	e8 0b 1a 00 00       	call   801a3c <libmain>
1:	jmp 1b
  800031:	eb fe                	jmp    800031 <args_exist+0x5>
	...

00800034 <ide_wait_ready>:

static int diskno = 1;

static int
ide_wait_ready(bool check_error)
{
  800034:	55                   	push   %ebp
  800035:	89 e5                	mov    %esp,%ebp
  800037:	53                   	push   %ebx
  800038:	88 c3                	mov    %al,%bl
  80003a:	b9 f7 01 00 00       	mov    $0x1f7,%ecx

static inline uint8_t
inb(int port)
{
	uint8_t data;
	asm volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  80003f:	89 ca                	mov    %ecx,%edx
  800041:	ec                   	in     (%dx),%al
	int r;

	while (((r = inb(0x1F7)) & (IDE_BSY|IDE_DRDY)) != IDE_DRDY)
  800042:	0f b6 d0             	movzbl %al,%edx
  800045:	89 d0                	mov    %edx,%eax
  800047:	25 c0 00 00 00       	and    $0xc0,%eax
  80004c:	83 f8 40             	cmp    $0x40,%eax
  80004f:	75 ee                	jne    80003f <ide_wait_ready+0xb>
		/* do nothing */;

	if (check_error && (r & (IDE_DF|IDE_ERR)) != 0)
  800051:	84 db                	test   %bl,%bl
  800053:	74 0c                	je     800061 <ide_wait_ready+0x2d>
  800055:	f6 c2 21             	test   $0x21,%dl
  800058:	74 07                	je     800061 <ide_wait_ready+0x2d>
  80005a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  80005f:	eb 05                	jmp    800066 <ide_wait_ready+0x32>
  800061:	b8 00 00 00 00       	mov    $0x0,%eax
		return -1;
	return 0;
}
  800066:	5b                   	pop    %ebx
  800067:	c9                   	leave  
  800068:	c3                   	ret    

00800069 <ide_set_disk>:
	return (x < 1000);
}

void
ide_set_disk(int d)
{
  800069:	55                   	push   %ebp
  80006a:	89 e5                	mov    %esp,%ebp
  80006c:	83 ec 08             	sub    $0x8,%esp
  80006f:	8b 45 08             	mov    0x8(%ebp),%eax
	if (d != 0 && d != 1)
  800072:	83 f8 01             	cmp    $0x1,%eax
  800075:	76 14                	jbe    80008b <ide_set_disk+0x22>
		panic("bad disk number");
  800077:	83 ec 04             	sub    $0x4,%esp
  80007a:	68 00 38 80 00       	push   $0x803800
  80007f:	6a 3a                	push   $0x3a
  800081:	68 10 38 80 00       	push   $0x803810
  800086:	e8 15 1a 00 00       	call   801aa0 <_panic>
	diskno = d;
  80008b:	a3 00 50 80 00       	mov    %eax,0x805000
}
  800090:	c9                   	leave  
  800091:	c3                   	ret    

00800092 <ide_probe_disk1>:
	return 0;
}

bool
ide_probe_disk1(void)
{
  800092:	55                   	push   %ebp
  800093:	89 e5                	mov    %esp,%ebp
  800095:	53                   	push   %ebx
  800096:	83 ec 04             	sub    $0x4,%esp
	int r, x;

	// wait for Device 0 to be ready
	ide_wait_ready(0);
  800099:	b8 00 00 00 00       	mov    $0x0,%eax
  80009e:	e8 91 ff ff ff       	call   800034 <ide_wait_ready>
}

static inline void
outb(int port, uint8_t data)
{
	asm volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8000a3:	b0 f0                	mov    $0xf0,%al
  8000a5:	ba f6 01 00 00       	mov    $0x1f6,%edx
  8000aa:	ee                   	out    %al,(%dx)
  8000ab:	b9 00 00 00 00       	mov    $0x0,%ecx
  8000b0:	b2 f7                	mov    $0xf7,%dl
  8000b2:	eb 09                	jmp    8000bd <ide_probe_disk1+0x2b>
	outb(0x1F6, 0xE0 | (1<<4));

	// check for Device 1 to be ready for a while
	for (x = 0;
	     x < 1000 && ((r = inb(0x1F7)) & (IDE_BSY|IDE_DF|IDE_ERR)) != 0;
	     x++)
  8000b4:	41                   	inc    %ecx
	// switch to Device 1
	outb(0x1F6, 0xE0 | (1<<4));

	// check for Device 1 to be ready for a while
	for (x = 0;
	     x < 1000 && ((r = inb(0x1F7)) & (IDE_BSY|IDE_DF|IDE_ERR)) != 0;
  8000b5:	81 f9 e8 03 00 00    	cmp    $0x3e8,%ecx
  8000bb:	74 05                	je     8000c2 <ide_probe_disk1+0x30>

static inline uint8_t
inb(int port)
{
	uint8_t data;
	asm volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  8000bd:	ec                   	in     (%dx),%al
  8000be:	a8 a1                	test   $0xa1,%al
  8000c0:	75 f2                	jne    8000b4 <ide_probe_disk1+0x22>
}

static inline void
outb(int port, uint8_t data)
{
	asm volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8000c2:	b0 e0                	mov    $0xe0,%al
  8000c4:	ba f6 01 00 00       	mov    $0x1f6,%edx
  8000c9:	ee                   	out    %al,(%dx)
		/* do nothing */;

	// switch back to Device 0
	outb(0x1F6, 0xE0 | (0<<4));

	cprintf("Device 1 presence: %d\n", (x < 1000));
  8000ca:	81 f9 e7 03 00 00    	cmp    $0x3e7,%ecx
  8000d0:	0f 9e c0             	setle  %al
  8000d3:	0f b6 d8             	movzbl %al,%ebx
  8000d6:	83 ec 08             	sub    $0x8,%esp
  8000d9:	53                   	push   %ebx
  8000da:	68 19 38 80 00       	push   $0x803819
  8000df:	e8 5d 1a 00 00       	call   801b41 <cprintf>
	return (x < 1000);
}
  8000e4:	89 d8                	mov    %ebx,%eax
  8000e6:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  8000e9:	c9                   	leave  
  8000ea:	c3                   	ret    

008000eb <ide_write>:
	return 0;
}

int
ide_write(uint32_t secno, const void *src, size_t nsecs)
{
  8000eb:	55                   	push   %ebp
  8000ec:	89 e5                	mov    %esp,%ebp
  8000ee:	57                   	push   %edi
  8000ef:	56                   	push   %esi
  8000f0:	53                   	push   %ebx
  8000f1:	83 ec 0c             	sub    $0xc,%esp
  8000f4:	8b 5d 08             	mov    0x8(%ebp),%ebx
	int r;

	assert(nsecs <= 256);
  8000f7:	81 7d 10 00 01 00 00 	cmpl   $0x100,0x10(%ebp)
  8000fe:	76 16                	jbe    800116 <ide_write+0x2b>
  800100:	68 30 38 80 00       	push   $0x803830
  800105:	68 3d 38 80 00       	push   $0x80383d
  80010a:	6a 5d                	push   $0x5d
  80010c:	68 10 38 80 00       	push   $0x803810
  800111:	e8 8a 19 00 00       	call   801aa0 <_panic>

	ide_wait_ready(0);
  800116:	b8 00 00 00 00       	mov    $0x0,%eax
  80011b:	e8 14 ff ff ff       	call   800034 <ide_wait_ready>
  800120:	ba f2 01 00 00       	mov    $0x1f2,%edx
  800125:	8a 45 10             	mov    0x10(%ebp),%al
  800128:	ee                   	out    %al,(%dx)
  800129:	b2 f3                	mov    $0xf3,%dl
  80012b:	88 d8                	mov    %bl,%al
  80012d:	ee                   	out    %al,(%dx)
  80012e:	0f b6 c7             	movzbl %bh,%eax
  800131:	b2 f4                	mov    $0xf4,%dl
  800133:	ee                   	out    %al,(%dx)
  800134:	89 d8                	mov    %ebx,%eax
  800136:	c1 e8 10             	shr    $0x10,%eax
  800139:	b2 f5                	mov    $0xf5,%dl
  80013b:	ee                   	out    %al,(%dx)
  80013c:	89 d8                	mov    %ebx,%eax
  80013e:	c1 e8 18             	shr    $0x18,%eax
  800141:	88 c2                	mov    %al,%dl
  800143:	83 e2 0f             	and    $0xf,%edx
  800146:	a0 00 50 80 00       	mov    0x805000,%al
  80014b:	83 e0 01             	and    $0x1,%eax
  80014e:	c1 e0 04             	shl    $0x4,%eax
  800151:	83 c8 e0             	or     $0xffffffe0,%eax
  800154:	09 d0                	or     %edx,%eax
  800156:	ba f6 01 00 00       	mov    $0x1f6,%edx
  80015b:	ee                   	out    %al,(%dx)
  80015c:	b0 30                	mov    $0x30,%al
  80015e:	b2 f7                	mov    $0xf7,%dl
  800160:	ee                   	out    %al,(%dx)
  800161:	bf f0 01 00 00       	mov    $0x1f0,%edi
  800166:	bb 80 00 00 00       	mov    $0x80,%ebx
  80016b:	eb 22                	jmp    80018f <ide_write+0xa4>
	outb(0x1F5, (secno >> 16) & 0xFF);
	outb(0x1F6, 0xE0 | ((diskno&1)<<4) | ((secno>>24)&0x0F));
	outb(0x1F7, 0x30);	// CMD 0x30 means write sector

	for (; nsecs > 0; nsecs--, src += SECTSIZE) {
		if ((r = ide_wait_ready(1)) < 0)
  80016d:	b8 01 00 00 00       	mov    $0x1,%eax
  800172:	e8 bd fe ff ff       	call   800034 <ide_wait_ready>
  800177:	85 c0                	test   %eax,%eax
  800179:	78 1f                	js     80019a <ide_write+0xaf>
}

static inline void
outsl(int port, const void *addr, int cnt)
{
	asm volatile("cld\n\trepne\n\toutsl"
  80017b:	8b 75 0c             	mov    0xc(%ebp),%esi
  80017e:	89 d9                	mov    %ebx,%ecx
  800180:	89 fa                	mov    %edi,%edx
  800182:	fc                   	cld    
  800183:	f2 6f                	repnz outsl %ds:(%esi),(%dx)
	outb(0x1F4, (secno >> 8) & 0xFF);
	outb(0x1F5, (secno >> 16) & 0xFF);
	outb(0x1F6, 0xE0 | ((diskno&1)<<4) | ((secno>>24)&0x0F));
	outb(0x1F7, 0x30);	// CMD 0x30 means write sector

	for (; nsecs > 0; nsecs--, src += SECTSIZE) {
  800185:	ff 4d 10             	decl   0x10(%ebp)
  800188:	81 45 0c 00 02 00 00 	addl   $0x200,0xc(%ebp)
  80018f:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
  800193:	75 d8                	jne    80016d <ide_write+0x82>
  800195:	b8 00 00 00 00       	mov    $0x0,%eax
			return r;
		outsl(0x1F0, src, SECTSIZE/4);
	}

	return 0;
}
  80019a:	8d 65 f4             	lea    -0xc(%ebp),%esp
  80019d:	5b                   	pop    %ebx
  80019e:	5e                   	pop    %esi
  80019f:	5f                   	pop    %edi
  8001a0:	c9                   	leave  
  8001a1:	c3                   	ret    

008001a2 <ide_read>:
}


int
ide_read(uint32_t secno, void *dst, size_t nsecs)
{
  8001a2:	55                   	push   %ebp
  8001a3:	89 e5                	mov    %esp,%ebp
  8001a5:	57                   	push   %edi
  8001a6:	56                   	push   %esi
  8001a7:	53                   	push   %ebx
  8001a8:	83 ec 0c             	sub    $0xc,%esp
  8001ab:	8b 5d 08             	mov    0x8(%ebp),%ebx
	int r;

	assert(nsecs <= 256);
  8001ae:	81 7d 10 00 01 00 00 	cmpl   $0x100,0x10(%ebp)
  8001b5:	76 16                	jbe    8001cd <ide_read+0x2b>
  8001b7:	68 30 38 80 00       	push   $0x803830
  8001bc:	68 3d 38 80 00       	push   $0x80383d
  8001c1:	6a 44                	push   $0x44
  8001c3:	68 10 38 80 00       	push   $0x803810
  8001c8:	e8 d3 18 00 00       	call   801aa0 <_panic>

	ide_wait_ready(0);
  8001cd:	b8 00 00 00 00       	mov    $0x0,%eax
  8001d2:	e8 5d fe ff ff       	call   800034 <ide_wait_ready>
}

static inline void
outb(int port, uint8_t data)
{
	asm volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8001d7:	ba f2 01 00 00       	mov    $0x1f2,%edx
  8001dc:	8a 45 10             	mov    0x10(%ebp),%al
  8001df:	ee                   	out    %al,(%dx)
  8001e0:	b2 f3                	mov    $0xf3,%dl
  8001e2:	88 d8                	mov    %bl,%al
  8001e4:	ee                   	out    %al,(%dx)
  8001e5:	0f b6 c7             	movzbl %bh,%eax
  8001e8:	b2 f4                	mov    $0xf4,%dl
  8001ea:	ee                   	out    %al,(%dx)
  8001eb:	89 d8                	mov    %ebx,%eax
  8001ed:	c1 e8 10             	shr    $0x10,%eax
  8001f0:	b2 f5                	mov    $0xf5,%dl
  8001f2:	ee                   	out    %al,(%dx)
  8001f3:	89 d8                	mov    %ebx,%eax
  8001f5:	c1 e8 18             	shr    $0x18,%eax
  8001f8:	88 c2                	mov    %al,%dl
  8001fa:	83 e2 0f             	and    $0xf,%edx
  8001fd:	a0 00 50 80 00       	mov    0x805000,%al
  800202:	83 e0 01             	and    $0x1,%eax
  800205:	c1 e0 04             	shl    $0x4,%eax
  800208:	83 c8 e0             	or     $0xffffffe0,%eax
  80020b:	09 d0                	or     %edx,%eax
  80020d:	ba f6 01 00 00       	mov    $0x1f6,%edx
  800212:	ee                   	out    %al,(%dx)
  800213:	b0 20                	mov    $0x20,%al
  800215:	b2 f7                	mov    $0xf7,%dl
  800217:	ee                   	out    %al,(%dx)
  800218:	be f0 01 00 00       	mov    $0x1f0,%esi
  80021d:	bb 80 00 00 00       	mov    $0x80,%ebx
  800222:	eb 22                	jmp    800246 <ide_read+0xa4>
	outb(0x1F5, (secno >> 16) & 0xFF);
	outb(0x1F6, 0xE0 | ((diskno&1)<<4) | ((secno>>24)&0x0F));
	outb(0x1F7, 0x20);	// CMD 0x20 means read sector

	for (; nsecs > 0; nsecs--, dst += SECTSIZE) {
		if ((r = ide_wait_ready(1)) < 0)
  800224:	b8 01 00 00 00       	mov    $0x1,%eax
  800229:	e8 06 fe ff ff       	call   800034 <ide_wait_ready>
  80022e:	85 c0                	test   %eax,%eax
  800230:	78 1f                	js     800251 <ide_read+0xaf>
}

static inline void
insl(int port, void *addr, int cnt)
{
	asm volatile("cld\n\trepne\n\tinsl"
  800232:	8b 7d 0c             	mov    0xc(%ebp),%edi
  800235:	89 d9                	mov    %ebx,%ecx
  800237:	89 f2                	mov    %esi,%edx
  800239:	fc                   	cld    
  80023a:	f2 6d                	repnz insl (%dx),%es:(%edi)
	outb(0x1F4, (secno >> 8) & 0xFF);
	outb(0x1F5, (secno >> 16) & 0xFF);
	outb(0x1F6, 0xE0 | ((diskno&1)<<4) | ((secno>>24)&0x0F));
	outb(0x1F7, 0x20);	// CMD 0x20 means read sector

	for (; nsecs > 0; nsecs--, dst += SECTSIZE) {
  80023c:	ff 4d 10             	decl   0x10(%ebp)
  80023f:	81 45 0c 00 02 00 00 	addl   $0x200,0xc(%ebp)
  800246:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
  80024a:	75 d8                	jne    800224 <ide_read+0x82>
  80024c:	b8 00 00 00 00       	mov    $0x0,%eax
			return r;
		insl(0x1F0, dst, SECTSIZE/4);
	}

	return 0;
}
  800251:	8d 65 f4             	lea    -0xc(%ebp),%esp
  800254:	5b                   	pop    %ebx
  800255:	5e                   	pop    %esi
  800256:	5f                   	pop    %edi
  800257:	c9                   	leave  
  800258:	c3                   	ret    
  800259:	00 00                	add    %al,(%eax)
	...

0080025c <va_is_mapped>:
}

// Is this virtual address mapped?
bool
va_is_mapped(void *va)
{
  80025c:	55                   	push   %ebp
  80025d:	89 e5                	mov    %esp,%ebp
	return (uvpd[PDX(va)] & PTE_P) && (uvpt[PGNUM(va)] & PTE_P);
  80025f:	8b 55 08             	mov    0x8(%ebp),%edx
  800262:	89 d0                	mov    %edx,%eax
  800264:	c1 e8 16             	shr    $0x16,%eax
  800267:	8b 04 85 00 d0 7b ef 	mov    -0x10843000(,%eax,4),%eax
  80026e:	a8 01                	test   $0x1,%al
  800270:	75 07                	jne    800279 <va_is_mapped+0x1d>
  800272:	b8 00 00 00 00       	mov    $0x0,%eax
  800277:	eb 0f                	jmp    800288 <va_is_mapped+0x2c>
  800279:	89 d0                	mov    %edx,%eax
  80027b:	c1 e8 0c             	shr    $0xc,%eax
  80027e:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  800285:	83 e0 01             	and    $0x1,%eax
  800288:	0f b6 c0             	movzbl %al,%eax
}
  80028b:	c9                   	leave  
  80028c:	c3                   	ret    

0080028d <va_is_dirty>:

// Is this virtual address dirty?
bool
va_is_dirty(void *va)
{
  80028d:	55                   	push   %ebp
  80028e:	89 e5                	mov    %esp,%ebp
	return (uvpt[PGNUM(va)] & PTE_D) != 0;
  800290:	8b 45 08             	mov    0x8(%ebp),%eax
  800293:	c1 e8 0c             	shr    $0xc,%eax
  800296:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  80029d:	c1 e8 06             	shr    $0x6,%eax
  8002a0:	83 e0 01             	and    $0x1,%eax
}
  8002a3:	c9                   	leave  
  8002a4:	c3                   	ret    

008002a5 <diskaddr>:
#include "fs.h"

// Return the virtual address of this disk block.
void*
diskaddr(uint32_t blockno)
{
  8002a5:	55                   	push   %ebp
  8002a6:	89 e5                	mov    %esp,%ebp
  8002a8:	83 ec 08             	sub    $0x8,%esp
  8002ab:	8b 45 08             	mov    0x8(%ebp),%eax
	if (blockno == 0 || (super && blockno >= super->s_nblocks))
  8002ae:	85 c0                	test   %eax,%eax
  8002b0:	74 0f                	je     8002c1 <diskaddr+0x1c>
  8002b2:	8b 15 08 a0 80 00    	mov    0x80a008,%edx
  8002b8:	85 d2                	test   %edx,%edx
  8002ba:	74 17                	je     8002d3 <diskaddr+0x2e>
  8002bc:	3b 42 04             	cmp    0x4(%edx),%eax
  8002bf:	72 12                	jb     8002d3 <diskaddr+0x2e>
		panic("bad block number %08x in diskaddr", blockno);
  8002c1:	50                   	push   %eax
  8002c2:	68 54 38 80 00       	push   $0x803854
  8002c7:	6a 09                	push   $0x9
  8002c9:	68 5c 39 80 00       	push   $0x80395c
  8002ce:	e8 cd 17 00 00       	call   801aa0 <_panic>
  8002d3:	c1 e0 0c             	shl    $0xc,%eax
  8002d6:	05 00 00 00 10       	add    $0x10000000,%eax
	return (char*) (DISKMAP + blockno * BLKSIZE);
}
  8002db:	c9                   	leave  
  8002dc:	c3                   	ret    

008002dd <bc_pgfault>:
}

// Fault any disk block that is read in to memory by
// loading it from disk.

static void bc_pgfault(struct UTrapframe *utf) {
  8002dd:	55                   	push   %ebp
  8002de:	89 e5                	mov    %esp,%ebp
  8002e0:	56                   	push   %esi
  8002e1:	53                   	push   %ebx
  8002e2:	8b 4d 08             	mov    0x8(%ebp),%ecx
	void *addr = (void *) utf->utf_fault_va;
  8002e5:	8b 11                	mov    (%ecx),%edx
	uint32_t blockno = ((uint32_t)addr - DISKMAP) / BLKSIZE;
	

	// Check that the fault was within the block cache region
	if (addr < (void*)DISKMAP || addr >= (void*)(DISKMAP + DISKSIZE))
  8002e7:	8d 82 00 00 00 f0    	lea    -0x10000000(%edx),%eax
  8002ed:	3d ff ff ff bf       	cmp    $0xbfffffff,%eax
  8002f2:	76 1b                	jbe    80030f <bc_pgfault+0x32>
		panic("page fault in FS: eip %08x, va %08x, err %04x",
  8002f4:	83 ec 08             	sub    $0x8,%esp
  8002f7:	ff 71 04             	pushl  0x4(%ecx)
  8002fa:	52                   	push   %edx
  8002fb:	ff 71 28             	pushl  0x28(%ecx)
  8002fe:	68 78 38 80 00       	push   $0x803878
  800303:	6a 26                	push   $0x26
  800305:	68 5c 39 80 00       	push   $0x80395c
  80030a:	e8 91 17 00 00       	call   801aa0 <_panic>
// Fault any disk block that is read in to memory by
// loading it from disk.

static void bc_pgfault(struct UTrapframe *utf) {
	void *addr = (void *) utf->utf_fault_va;
	uint32_t blockno = ((uint32_t)addr - DISKMAP) / BLKSIZE;
  80030f:	8d 82 00 00 00 f0    	lea    -0x10000000(%edx),%eax
  800315:	89 c6                	mov    %eax,%esi
  800317:	c1 ee 0c             	shr    $0xc,%esi
	if (addr < (void*)DISKMAP || addr >= (void*)(DISKMAP + DISKSIZE))
		panic("page fault in FS: eip %08x, va %08x, err %04x",
		      utf->utf_eip, addr, utf->utf_err);

	// Sanity check the block number.
	if (super && blockno >= super->s_nblocks)
  80031a:	a1 08 a0 80 00       	mov    0x80a008,%eax
  80031f:	85 c0                	test   %eax,%eax
  800321:	74 17                	je     80033a <bc_pgfault+0x5d>
  800323:	3b 70 04             	cmp    0x4(%eax),%esi
  800326:	72 12                	jb     80033a <bc_pgfault+0x5d>
		panic("reading non-existent block %08x\n", blockno);
  800328:	56                   	push   %esi
  800329:	68 a8 38 80 00       	push   $0x8038a8
  80032e:	6a 2a                	push   $0x2a
  800330:	68 5c 39 80 00       	push   $0x80395c
  800335:	e8 66 17 00 00       	call   801aa0 <_panic>
	//
	// -----------------------------------------------------------------------
	// LAB 5: you code here:

	int temp;
	addr = ROUNDDOWN(addr, PGSIZE);
  80033a:	89 d3                	mov    %edx,%ebx
  80033c:	81 e3 00 f0 ff ff    	and    $0xfffff000,%ebx
	sys_page_alloc(0, addr, PTE_W|PTE_U|PTE_P);
  800342:	83 ec 04             	sub    $0x4,%esp
  800345:	6a 07                	push   $0x7
  800347:	53                   	push   %ebx
  800348:	6a 00                	push   $0x0
  80034a:	e8 5a 22 00 00       	call   8025a9 <sys_page_alloc>
	temp = ide_read(blockno * BLKSECTS, addr, BLKSECTS);
  80034f:	83 c4 0c             	add    $0xc,%esp
  800352:	6a 08                	push   $0x8
  800354:	53                   	push   %ebx
  800355:	8d 04 f5 00 00 00 00 	lea    0x0(,%esi,8),%eax
  80035c:	50                   	push   %eax
  80035d:	e8 40 fe ff ff       	call   8001a2 <ide_read>
	if(temp<0){
  800362:	83 c4 10             	add    $0x10,%esp
  800365:	85 c0                	test   %eax,%eax
  800367:	79 12                	jns    80037b <bc_pgfault+0x9e>
		panic("ide_read: %e", temp);
  800369:	50                   	push   %eax
  80036a:	68 64 39 80 00       	push   $0x803964
  80036f:	6a 39                	push   $0x39
  800371:	68 5c 39 80 00       	push   $0x80395c
  800376:	e8 25 17 00 00       	call   801aa0 <_panic>
	}

	// Clear the dirty bit for the disk block page since we just read the
	// block from disk
	temp = sys_page_map(0, addr, 0, addr, uvpt[PGNUM(addr)] & PTE_SYSCALL);
  80037b:	89 d8                	mov    %ebx,%eax
  80037d:	c1 e8 0c             	shr    $0xc,%eax
  800380:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  800387:	83 ec 0c             	sub    $0xc,%esp
  80038a:	25 07 0e 00 00       	and    $0xe07,%eax
  80038f:	50                   	push   %eax
  800390:	53                   	push   %ebx
  800391:	6a 00                	push   $0x0
  800393:	53                   	push   %ebx
  800394:	6a 00                	push   $0x0
  800396:	e8 cc 21 00 00       	call   802567 <sys_page_map>
	if (temp<0){
  80039b:	83 c4 20             	add    $0x20,%esp
  80039e:	85 c0                	test   %eax,%eax
  8003a0:	79 12                	jns    8003b4 <bc_pgfault+0xd7>
		panic("in bc_pgfault, sys_page_map: %e", temp);
  8003a2:	50                   	push   %eax
  8003a3:	68 cc 38 80 00       	push   $0x8038cc
  8003a8:	6a 40                	push   $0x40
  8003aa:	68 5c 39 80 00       	push   $0x80395c
  8003af:	e8 ec 16 00 00       	call   801aa0 <_panic>
	// ---------------------------------------------------------------

	// Check that the block we read was allocated. (exercise for
	// the reader: why do we do this *after* reading the block
	// in?)
	if (bitmap && block_is_free(blockno))
  8003b4:	83 3d 04 a0 80 00 00 	cmpl   $0x0,0x80a004
  8003bb:	74 22                	je     8003df <bc_pgfault+0x102>
  8003bd:	83 ec 0c             	sub    $0xc,%esp
  8003c0:	56                   	push   %esi
  8003c1:	e8 b2 03 00 00       	call   800778 <block_is_free>
  8003c6:	83 c4 10             	add    $0x10,%esp
  8003c9:	84 c0                	test   %al,%al
  8003cb:	74 12                	je     8003df <bc_pgfault+0x102>
		panic("reading free block %08x\n", blockno);
  8003cd:	56                   	push   %esi
  8003ce:	68 71 39 80 00       	push   $0x803971
  8003d3:	6a 4a                	push   $0x4a
  8003d5:	68 5c 39 80 00       	push   $0x80395c
  8003da:	e8 c1 16 00 00       	call   801aa0 <_panic>
}
  8003df:	8d 65 f8             	lea    -0x8(%ebp),%esp
  8003e2:	5b                   	pop    %ebx
  8003e3:	5e                   	pop    %esi
  8003e4:	c9                   	leave  
  8003e5:	c3                   	ret    

008003e6 <flush_block>:
// nothing.
// Hint: Use va_is_mapped, va_is_dirty, and ide_write.
// Hint: Use the PTE_SYSCALL constant when calling sys_page_map.
// Hint: Don't forget to round addr down.

void flush_block(void *addr) {
  8003e6:	55                   	push   %ebp
  8003e7:	89 e5                	mov    %esp,%ebp
  8003e9:	56                   	push   %esi
  8003ea:	53                   	push   %ebx
  8003eb:	8b 75 08             	mov    0x8(%ebp),%esi
	uint32_t blockno = ((uint32_t)addr - DISKMAP) / BLKSIZE;

	if (addr < (void*)DISKMAP || addr >= (void*)(DISKMAP + DISKSIZE))
  8003ee:	8d 86 00 00 00 f0    	lea    -0x10000000(%esi),%eax
  8003f4:	3d ff ff ff bf       	cmp    $0xbfffffff,%eax
  8003f9:	76 12                	jbe    80040d <flush_block+0x27>
		panic("flush_block of bad va %08x", addr);
  8003fb:	56                   	push   %esi
  8003fc:	68 8a 39 80 00       	push   $0x80398a
  800401:	6a 59                	push   $0x59
  800403:	68 5c 39 80 00       	push   $0x80395c
  800408:	e8 93 16 00 00       	call   801aa0 <_panic>

	
// ---------------------------------------------------------------------
	// LAB 5: Your code here.
	int temp;
	addr = ROUNDDOWN(addr, PGSIZE);//hint
  80040d:	89 f3                	mov    %esi,%ebx
  80040f:	81 e3 00 f0 ff ff    	and    $0xfffff000,%ebx
	if(!va_is_mapped(addr) || !va_is_dirty(addr))return;
  800415:	53                   	push   %ebx
  800416:	e8 41 fe ff ff       	call   80025c <va_is_mapped>
  80041b:	83 c4 04             	add    $0x4,%esp
  80041e:	84 c0                	test   %al,%al
  800420:	74 77                	je     800499 <flush_block+0xb3>
  800422:	53                   	push   %ebx
  800423:	e8 65 fe ff ff       	call   80028d <va_is_dirty>
  800428:	83 c4 04             	add    $0x4,%esp
  80042b:	84 c0                	test   %al,%al
  80042d:	74 6a                	je     800499 <flush_block+0xb3>
	if((temp = ide_write(blockno * BLKSECTS, addr, BLKSECTS)) < 0){
  80042f:	83 ec 04             	sub    $0x4,%esp
  800432:	6a 08                	push   $0x8
  800434:	53                   	push   %ebx
  800435:	8d 86 00 00 00 f0    	lea    -0x10000000(%esi),%eax
  80043b:	c1 e8 0c             	shr    $0xc,%eax
  80043e:	c1 e0 03             	shl    $0x3,%eax
  800441:	50                   	push   %eax
  800442:	e8 a4 fc ff ff       	call   8000eb <ide_write>
  800447:	83 c4 10             	add    $0x10,%esp
  80044a:	85 c0                	test   %eax,%eax
  80044c:	79 12                	jns    800460 <flush_block+0x7a>
		panic("flush_block: ide_write failed! %e\n", temp);
  80044e:	50                   	push   %eax
  80044f:	68 ec 38 80 00       	push   $0x8038ec
  800454:	6a 62                	push   $0x62
  800456:	68 5c 39 80 00       	push   $0x80395c
  80045b:	e8 40 16 00 00       	call   801aa0 <_panic>
		}
	if((temp = sys_page_map(0,addr,0,addr, uvpt[PGNUM(addr)] & PTE_SYSCALL)) < 0){
  800460:	89 d8                	mov    %ebx,%eax
  800462:	c1 e8 0c             	shr    $0xc,%eax
  800465:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  80046c:	83 ec 0c             	sub    $0xc,%esp
  80046f:	25 07 0e 00 00       	and    $0xe07,%eax
  800474:	50                   	push   %eax
  800475:	53                   	push   %ebx
  800476:	6a 00                	push   $0x0
  800478:	53                   	push   %ebx
  800479:	6a 00                	push   $0x0
  80047b:	e8 e7 20 00 00       	call   802567 <sys_page_map>
  800480:	83 c4 20             	add    $0x20,%esp
  800483:	85 c0                	test   %eax,%eax
  800485:	79 12                	jns    800499 <flush_block+0xb3>
		panic("flush_block: sys_page_map failed! %e\n",temp);
  800487:	50                   	push   %eax
  800488:	68 10 39 80 00       	push   $0x803910
  80048d:	6a 65                	push   $0x65
  80048f:	68 5c 39 80 00       	push   $0x80395c
  800494:	e8 07 16 00 00       	call   801aa0 <_panic>
		}

}
  800499:	8d 65 f8             	lea    -0x8(%ebp),%esp
  80049c:	5b                   	pop    %ebx
  80049d:	5e                   	pop    %esi
  80049e:	c9                   	leave  
  80049f:	c3                   	ret    

008004a0 <bc_init>:
	cprintf("block cache is good\n");
}

void
bc_init(void)
{
  8004a0:	55                   	push   %ebp
  8004a1:	89 e5                	mov    %esp,%ebp
  8004a3:	53                   	push   %ebx
  8004a4:	81 ec 20 02 00 00    	sub    $0x220,%esp
	struct Super super;
	set_pgfault_handler(bc_pgfault);
  8004aa:	68 dd 02 80 00       	push   $0x8002dd
  8004af:	e8 b8 21 00 00       	call   80266c <set_pgfault_handler>
check_bc(void)
{
	struct Super backup;

	// back up super block
	memmove(&backup, diskaddr(1), sizeof backup);
  8004b4:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  8004bb:	e8 e5 fd ff ff       	call   8002a5 <diskaddr>
  8004c0:	83 c4 0c             	add    $0xc,%esp
  8004c3:	68 08 01 00 00       	push   $0x108
  8004c8:	50                   	push   %eax
  8004c9:	8d 85 ec fd ff ff    	lea    -0x214(%ebp),%eax
  8004cf:	50                   	push   %eax
  8004d0:	e8 2b 1d 00 00       	call   802200 <memmove>

	// smash it
	strcpy(diskaddr(1), "OOPS!\n");
  8004d5:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  8004dc:	e8 c4 fd ff ff       	call   8002a5 <diskaddr>
  8004e1:	83 c4 08             	add    $0x8,%esp
  8004e4:	68 a5 39 80 00       	push   $0x8039a5
  8004e9:	50                   	push   %eax
  8004ea:	e8 a4 1b 00 00       	call   802093 <strcpy>
	flush_block(diskaddr(1));
  8004ef:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  8004f6:	e8 aa fd ff ff       	call   8002a5 <diskaddr>
  8004fb:	89 04 24             	mov    %eax,(%esp)
  8004fe:	e8 e3 fe ff ff       	call   8003e6 <flush_block>
	assert(va_is_mapped(diskaddr(1)));
  800503:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  80050a:	e8 96 fd ff ff       	call   8002a5 <diskaddr>
  80050f:	50                   	push   %eax
  800510:	e8 47 fd ff ff       	call   80025c <va_is_mapped>
  800515:	83 c4 14             	add    $0x14,%esp
  800518:	84 c0                	test   %al,%al
  80051a:	75 16                	jne    800532 <bc_init+0x92>
  80051c:	68 c7 39 80 00       	push   $0x8039c7
  800521:	68 3d 38 80 00       	push   $0x80383d
  800526:	6a 7b                	push   $0x7b
  800528:	68 5c 39 80 00       	push   $0x80395c
  80052d:	e8 6e 15 00 00       	call   801aa0 <_panic>
	assert(!va_is_dirty(diskaddr(1)));
  800532:	83 ec 0c             	sub    $0xc,%esp
  800535:	6a 01                	push   $0x1
  800537:	e8 69 fd ff ff       	call   8002a5 <diskaddr>
  80053c:	50                   	push   %eax
  80053d:	e8 4b fd ff ff       	call   80028d <va_is_dirty>
  800542:	83 c4 14             	add    $0x14,%esp
  800545:	84 c0                	test   %al,%al
  800547:	74 16                	je     80055f <bc_init+0xbf>
  800549:	68 ac 39 80 00       	push   $0x8039ac
  80054e:	68 3d 38 80 00       	push   $0x80383d
  800553:	6a 7c                	push   $0x7c
  800555:	68 5c 39 80 00       	push   $0x80395c
  80055a:	e8 41 15 00 00       	call   801aa0 <_panic>

	// clear it out
	sys_page_unmap(0, diskaddr(1));
  80055f:	83 ec 0c             	sub    $0xc,%esp
  800562:	6a 01                	push   $0x1
  800564:	e8 3c fd ff ff       	call   8002a5 <diskaddr>
  800569:	83 c4 08             	add    $0x8,%esp
  80056c:	50                   	push   %eax
  80056d:	6a 00                	push   $0x0
  80056f:	e8 b1 1f 00 00       	call   802525 <sys_page_unmap>
	assert(!va_is_mapped(diskaddr(1)));
  800574:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  80057b:	e8 25 fd ff ff       	call   8002a5 <diskaddr>
  800580:	50                   	push   %eax
  800581:	e8 d6 fc ff ff       	call   80025c <va_is_mapped>
  800586:	83 c4 14             	add    $0x14,%esp
  800589:	84 c0                	test   %al,%al
  80058b:	74 19                	je     8005a6 <bc_init+0x106>
  80058d:	68 c6 39 80 00       	push   $0x8039c6
  800592:	68 3d 38 80 00       	push   $0x80383d
  800597:	68 80 00 00 00       	push   $0x80
  80059c:	68 5c 39 80 00       	push   $0x80395c
  8005a1:	e8 fa 14 00 00       	call   801aa0 <_panic>

	// read it back in
	assert(strcmp(diskaddr(1), "OOPS!\n") == 0);
  8005a6:	83 ec 0c             	sub    $0xc,%esp
  8005a9:	6a 01                	push   $0x1
  8005ab:	e8 f5 fc ff ff       	call   8002a5 <diskaddr>
  8005b0:	83 c4 08             	add    $0x8,%esp
  8005b3:	68 a5 39 80 00       	push   $0x8039a5
  8005b8:	50                   	push   %eax
  8005b9:	e8 68 1b 00 00       	call   802126 <strcmp>
  8005be:	83 c4 10             	add    $0x10,%esp
  8005c1:	85 c0                	test   %eax,%eax
  8005c3:	74 19                	je     8005de <bc_init+0x13e>
  8005c5:	68 38 39 80 00       	push   $0x803938
  8005ca:	68 3d 38 80 00       	push   $0x80383d
  8005cf:	68 83 00 00 00       	push   $0x83
  8005d4:	68 5c 39 80 00       	push   $0x80395c
  8005d9:	e8 c2 14 00 00       	call   801aa0 <_panic>

	// fix it
	memmove(diskaddr(1), &backup, sizeof backup);
  8005de:	83 ec 0c             	sub    $0xc,%esp
  8005e1:	6a 01                	push   $0x1
  8005e3:	e8 bd fc ff ff       	call   8002a5 <diskaddr>
  8005e8:	83 c4 0c             	add    $0xc,%esp
  8005eb:	68 08 01 00 00       	push   $0x108
  8005f0:	8d 9d ec fd ff ff    	lea    -0x214(%ebp),%ebx
  8005f6:	53                   	push   %ebx
  8005f7:	50                   	push   %eax
  8005f8:	e8 03 1c 00 00       	call   802200 <memmove>
	flush_block(diskaddr(1));
  8005fd:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  800604:	e8 9c fc ff ff       	call   8002a5 <diskaddr>
  800609:	89 04 24             	mov    %eax,(%esp)
  80060c:	e8 d5 fd ff ff       	call   8003e6 <flush_block>

	// Now repeat the same experiment, but pass an unaligned address to
	// flush_block.

	// back up super block
	memmove(&backup, diskaddr(1), sizeof backup);
  800611:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  800618:	e8 88 fc ff ff       	call   8002a5 <diskaddr>
  80061d:	83 c4 0c             	add    $0xc,%esp
  800620:	68 08 01 00 00       	push   $0x108
  800625:	50                   	push   %eax
  800626:	53                   	push   %ebx
  800627:	e8 d4 1b 00 00       	call   802200 <memmove>

	// smash it
	strcpy(diskaddr(1), "OOPS!\n");
  80062c:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  800633:	e8 6d fc ff ff       	call   8002a5 <diskaddr>
  800638:	83 c4 08             	add    $0x8,%esp
  80063b:	68 a5 39 80 00       	push   $0x8039a5
  800640:	50                   	push   %eax
  800641:	e8 4d 1a 00 00       	call   802093 <strcpy>

	// Pass an unaligned address to flush_block.
	flush_block(diskaddr(1) + 20);
  800646:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  80064d:	e8 53 fc ff ff       	call   8002a5 <diskaddr>
  800652:	83 c0 14             	add    $0x14,%eax
  800655:	89 04 24             	mov    %eax,(%esp)
  800658:	e8 89 fd ff ff       	call   8003e6 <flush_block>
	assert(va_is_mapped(diskaddr(1)));
  80065d:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  800664:	e8 3c fc ff ff       	call   8002a5 <diskaddr>
  800669:	50                   	push   %eax
  80066a:	e8 ed fb ff ff       	call   80025c <va_is_mapped>
  80066f:	83 c4 14             	add    $0x14,%esp
  800672:	84 c0                	test   %al,%al
  800674:	75 19                	jne    80068f <bc_init+0x1ef>
  800676:	68 c7 39 80 00       	push   $0x8039c7
  80067b:	68 3d 38 80 00       	push   $0x80383d
  800680:	68 94 00 00 00       	push   $0x94
  800685:	68 5c 39 80 00       	push   $0x80395c
  80068a:	e8 11 14 00 00       	call   801aa0 <_panic>
	// Skip the !va_is_dirty() check because it makes the bug somewhat
	// obscure and hence harder to debug.
	//assert(!va_is_dirty(diskaddr(1)));

	// clear it out
	sys_page_unmap(0, diskaddr(1));
  80068f:	83 ec 0c             	sub    $0xc,%esp
  800692:	6a 01                	push   $0x1
  800694:	e8 0c fc ff ff       	call   8002a5 <diskaddr>
  800699:	83 c4 08             	add    $0x8,%esp
  80069c:	50                   	push   %eax
  80069d:	6a 00                	push   $0x0
  80069f:	e8 81 1e 00 00       	call   802525 <sys_page_unmap>
	assert(!va_is_mapped(diskaddr(1)));
  8006a4:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  8006ab:	e8 f5 fb ff ff       	call   8002a5 <diskaddr>
  8006b0:	50                   	push   %eax
  8006b1:	e8 a6 fb ff ff       	call   80025c <va_is_mapped>
  8006b6:	83 c4 14             	add    $0x14,%esp
  8006b9:	84 c0                	test   %al,%al
  8006bb:	74 19                	je     8006d6 <bc_init+0x236>
  8006bd:	68 c6 39 80 00       	push   $0x8039c6
  8006c2:	68 3d 38 80 00       	push   $0x80383d
  8006c7:	68 9c 00 00 00       	push   $0x9c
  8006cc:	68 5c 39 80 00       	push   $0x80395c
  8006d1:	e8 ca 13 00 00       	call   801aa0 <_panic>

	// read it back in
	assert(strcmp(diskaddr(1), "OOPS!\n") == 0);
  8006d6:	83 ec 0c             	sub    $0xc,%esp
  8006d9:	6a 01                	push   $0x1
  8006db:	e8 c5 fb ff ff       	call   8002a5 <diskaddr>
  8006e0:	83 c4 08             	add    $0x8,%esp
  8006e3:	68 a5 39 80 00       	push   $0x8039a5
  8006e8:	50                   	push   %eax
  8006e9:	e8 38 1a 00 00       	call   802126 <strcmp>
  8006ee:	83 c4 10             	add    $0x10,%esp
  8006f1:	85 c0                	test   %eax,%eax
  8006f3:	74 19                	je     80070e <bc_init+0x26e>
  8006f5:	68 38 39 80 00       	push   $0x803938
  8006fa:	68 3d 38 80 00       	push   $0x80383d
  8006ff:	68 9f 00 00 00       	push   $0x9f
  800704:	68 5c 39 80 00       	push   $0x80395c
  800709:	e8 92 13 00 00       	call   801aa0 <_panic>

	// fix it
	memmove(diskaddr(1), &backup, sizeof backup);
  80070e:	83 ec 0c             	sub    $0xc,%esp
  800711:	6a 01                	push   $0x1
  800713:	e8 8d fb ff ff       	call   8002a5 <diskaddr>
  800718:	83 c4 0c             	add    $0xc,%esp
  80071b:	68 08 01 00 00       	push   $0x108
  800720:	8d 95 ec fd ff ff    	lea    -0x214(%ebp),%edx
  800726:	52                   	push   %edx
  800727:	50                   	push   %eax
  800728:	e8 d3 1a 00 00       	call   802200 <memmove>
	flush_block(diskaddr(1));
  80072d:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  800734:	e8 6c fb ff ff       	call   8002a5 <diskaddr>
  800739:	89 04 24             	mov    %eax,(%esp)
  80073c:	e8 a5 fc ff ff       	call   8003e6 <flush_block>

	cprintf("block cache is good\n");
  800741:	c7 04 24 e1 39 80 00 	movl   $0x8039e1,(%esp)
  800748:	e8 f4 13 00 00       	call   801b41 <cprintf>
	struct Super super;
	set_pgfault_handler(bc_pgfault);
	check_bc();

	// cache the super block by reading it once
	memmove(&super, diskaddr(1), sizeof super);
  80074d:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
  800754:	e8 4c fb ff ff       	call   8002a5 <diskaddr>
  800759:	83 c4 0c             	add    $0xc,%esp
  80075c:	68 08 01 00 00       	push   $0x108
  800761:	50                   	push   %eax
  800762:	8d 85 f4 fe ff ff    	lea    -0x10c(%ebp),%eax
  800768:	50                   	push   %eax
  800769:	e8 92 1a 00 00       	call   802200 <memmove>
  80076e:	83 c4 10             	add    $0x10,%esp
}
  800771:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  800774:	c9                   	leave  
  800775:	c3                   	ret    
	...

00800778 <block_is_free>:

// Check to see if the block bitmap indicates that block 'blockno' is free.
// Return 1 if the block is free, 0 if not.
bool
block_is_free(uint32_t blockno)
{
  800778:	55                   	push   %ebp
  800779:	89 e5                	mov    %esp,%ebp
  80077b:	53                   	push   %ebx
  80077c:	8b 55 08             	mov    0x8(%ebp),%edx
	if (super == 0 || blockno >= super->s_nblocks)
  80077f:	a1 08 a0 80 00       	mov    0x80a008,%eax
  800784:	85 c0                	test   %eax,%eax
  800786:	74 27                	je     8007af <block_is_free+0x37>
  800788:	39 50 04             	cmp    %edx,0x4(%eax)
  80078b:	76 22                	jbe    8007af <block_is_free+0x37>
  80078d:	89 d3                	mov    %edx,%ebx
  80078f:	c1 eb 05             	shr    $0x5,%ebx
  800792:	89 d1                	mov    %edx,%ecx
  800794:	83 e1 1f             	and    $0x1f,%ecx
  800797:	b8 01 00 00 00       	mov    $0x1,%eax
  80079c:	d3 e0                	shl    %cl,%eax
  80079e:	8b 15 04 a0 80 00    	mov    0x80a004,%edx
  8007a4:	85 04 9a             	test   %eax,(%edx,%ebx,4)
  8007a7:	0f 95 c0             	setne  %al
  8007aa:	0f b6 c0             	movzbl %al,%eax
  8007ad:	eb 05                	jmp    8007b4 <block_is_free+0x3c>
  8007af:	b8 00 00 00 00       	mov    $0x0,%eax
		return 0;
	if (bitmap[blockno / 32] & (1 << (blockno % 32)))
		return 1;
	return 0;
}
  8007b4:	5b                   	pop    %ebx
  8007b5:	c9                   	leave  
  8007b6:	c3                   	ret    

008007b7 <skip_slash>:
}

// Skip over slashes.
static const char*
skip_slash(const char *p)
{
  8007b7:	55                   	push   %ebp
  8007b8:	89 e5                	mov    %esp,%ebp
  8007ba:	eb 01                	jmp    8007bd <skip_slash+0x6>
	while (*p == '/')
		p++;
  8007bc:	40                   	inc    %eax

// Skip over slashes.
static const char*
skip_slash(const char *p)
{
	while (*p == '/')
  8007bd:	80 38 2f             	cmpb   $0x2f,(%eax)
  8007c0:	74 fa                	je     8007bc <skip_slash+0x5>
		p++;
	return p;
}
  8007c2:	c9                   	leave  
  8007c3:	c3                   	ret    

008007c4 <fs_sync>:


// Sync the entire file system.  A big hammer.
void
fs_sync(void)
{
  8007c4:	55                   	push   %ebp
  8007c5:	89 e5                	mov    %esp,%ebp
  8007c7:	53                   	push   %ebx
  8007c8:	83 ec 04             	sub    $0x4,%esp
  8007cb:	bb 01 00 00 00       	mov    $0x1,%ebx
  8007d0:	eb 15                	jmp    8007e7 <fs_sync+0x23>
	int i;
	for (i = 1; i < super->s_nblocks; i++)
		flush_block(diskaddr(i));
  8007d2:	83 ec 0c             	sub    $0xc,%esp
  8007d5:	52                   	push   %edx
  8007d6:	e8 ca fa ff ff       	call   8002a5 <diskaddr>
  8007db:	89 04 24             	mov    %eax,(%esp)
  8007de:	e8 03 fc ff ff       	call   8003e6 <flush_block>
// Sync the entire file system.  A big hammer.
void
fs_sync(void)
{
	int i;
	for (i = 1; i < super->s_nblocks; i++)
  8007e3:	43                   	inc    %ebx
  8007e4:	83 c4 10             	add    $0x10,%esp
  8007e7:	89 da                	mov    %ebx,%edx
  8007e9:	a1 08 a0 80 00       	mov    0x80a008,%eax
  8007ee:	39 58 04             	cmp    %ebx,0x4(%eax)
  8007f1:	77 df                	ja     8007d2 <fs_sync+0xe>
		flush_block(diskaddr(i));
}
  8007f3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  8007f6:	c9                   	leave  
  8007f7:	c3                   	ret    

008007f8 <alloc_block>:
// Return block number allocated on success,
// -E_NO_DISK if we are out of blocks.
//
// Hint: use free_block as an example for manipulating the bitmap.

int alloc_block(void) {
  8007f8:	55                   	push   %ebp
  8007f9:	89 e5                	mov    %esp,%ebp
  8007fb:	56                   	push   %esi
  8007fc:	53                   	push   %ebx
	// LAB 5: Your code here.
	//search bitmap
	uint32_t temp;
	int temp_mod;
	int temp_div;
	for(temp = 3; temp < super->s_nblocks; temp=temp+1){
  8007fd:	a1 08 a0 80 00       	mov    0x80a008,%eax
  800802:	8b 70 04             	mov    0x4(%eax),%esi
  800805:	bb 03 00 00 00       	mov    $0x3,%ebx
  80080a:	eb 42                	jmp    80084e <alloc_block+0x56>
		if(block_is_free(temp) ==1 ){
  80080c:	53                   	push   %ebx
  80080d:	e8 66 ff ff ff       	call   800778 <block_is_free>
  800812:	83 c4 04             	add    $0x4,%esp
  800815:	84 c0                	test   %al,%al
  800817:	74 34                	je     80084d <alloc_block+0x55>
			temp_mod = temp%32;
  800819:	89 de                	mov    %ebx,%esi
			temp_div = temp/32;

			bitmap[temp_div] &= ~(1 << (temp_mod));
  80081b:	89 da                	mov    %ebx,%edx
  80081d:	c1 ea 05             	shr    $0x5,%edx
  800820:	c1 e2 02             	shl    $0x2,%edx
  800823:	89 d3                	mov    %edx,%ebx
  800825:	03 1d 04 a0 80 00    	add    0x80a004,%ebx
  80082b:	89 f1                	mov    %esi,%ecx
  80082d:	83 e1 1f             	and    $0x1f,%ecx
  800830:	b8 fe ff ff ff       	mov    $0xfffffffe,%eax
  800835:	d3 c0                	rol    %cl,%eax
  800837:	21 03                	and    %eax,(%ebx)
			flush_block(&bitmap[temp_div]);
  800839:	83 ec 0c             	sub    $0xc,%esp
  80083c:	03 15 04 a0 80 00    	add    0x80a004,%edx
  800842:	52                   	push   %edx
  800843:	e8 9e fb ff ff       	call   8003e6 <flush_block>
			return temp;
  800848:	83 c4 10             	add    $0x10,%esp
  80084b:	eb 0a                	jmp    800857 <alloc_block+0x5f>
	// LAB 5: Your code here.
	//search bitmap
	uint32_t temp;
	int temp_mod;
	int temp_div;
	for(temp = 3; temp < super->s_nblocks; temp=temp+1){
  80084d:	43                   	inc    %ebx
  80084e:	39 f3                	cmp    %esi,%ebx
  800850:	72 ba                	jb     80080c <alloc_block+0x14>
  800852:	be f7 ff ff ff       	mov    $0xfffffff7,%esi
			flush_block(&bitmap[temp_div]);
			return temp;
		}
	}
	return -E_NO_DISK;
}
  800857:	89 f0                	mov    %esi,%eax
  800859:	8d 65 f8             	lea    -0x8(%ebp),%esp
  80085c:	5b                   	pop    %ebx
  80085d:	5e                   	pop    %esi
  80085e:	c9                   	leave  
  80085f:	c3                   	ret    

00800860 <file_block_walk>:
//
// Analogy: This is like pgdir_walk for files.
// Hint: Don't forget to clear any block you allocate.


static int file_block_walk(struct File *f, uint32_t filebno, uint32_t **ppdiskbno, bool alloc) {
  800860:	55                   	push   %ebp
  800861:	89 e5                	mov    %esp,%ebp
  800863:	57                   	push   %edi
  800864:	56                   	push   %esi
  800865:	53                   	push   %ebx
  800866:	83 ec 0c             	sub    $0xc,%esp
  800869:	89 c7                	mov    %eax,%edi
  80086b:	89 d3                	mov    %edx,%ebx
  80086d:	89 4d f0             	mov    %ecx,-0x10(%ebp)
  800870:	8a 45 08             	mov    0x8(%ebp),%al
//-------------------------------------------------------------------------------------------------------
	// LAB 5: Your code here.
	//3 bad walk

	if(filebno >= NDIRECT + NINDIRECT){
  800873:	81 fa 09 04 00 00    	cmp    $0x409,%edx
  800879:	76 0a                	jbe    800885 <file_block_walk+0x25>
  80087b:	be fd ff ff ff       	mov    $0xfffffffd,%esi
  800880:	e9 83 00 00 00       	jmp    800908 <file_block_walk+0xa8>
		return -E_INVAL;	
	}
	if(filebno < NDIRECT){
  800885:	83 fa 09             	cmp    $0x9,%edx
  800888:	77 13                	ja     80089d <file_block_walk+0x3d>
		*ppdiskbno = f->f_direct + filebno;
  80088a:	8d 84 97 88 00 00 00 	lea    0x88(%edi,%edx,4),%eax
  800891:	8b 55 f0             	mov    -0x10(%ebp),%edx
  800894:	89 02                	mov    %eax,(%edx)
  800896:	be 00 00 00 00       	mov    $0x0,%esi
  80089b:	eb 6b                	jmp    800908 <file_block_walk+0xa8>
	}else{
		if(alloc && (f->f_indirect == 0)){
  80089d:	84 c0                	test   %al,%al
  80089f:	74 38                	je     8008d9 <file_block_walk+0x79>
  8008a1:	83 bf b0 00 00 00 00 	cmpl   $0x0,0xb0(%edi)
  8008a8:	75 3f                	jne    8008e9 <file_block_walk+0x89>
			int temp;			
			temp = alloc_block();
  8008aa:	e8 49 ff ff ff       	call   8007f8 <alloc_block>
  8008af:	89 c6                	mov    %eax,%esi
			if(temp < 0){
  8008b1:	85 c0                	test   %eax,%eax
  8008b3:	78 53                	js     800908 <file_block_walk+0xa8>
				return temp;
			}
			memset(diskaddr(temp), 0, BLKSIZE);
  8008b5:	83 ec 0c             	sub    $0xc,%esp
  8008b8:	50                   	push   %eax
  8008b9:	e8 e7 f9 ff ff       	call   8002a5 <diskaddr>
  8008be:	83 c4 0c             	add    $0xc,%esp
  8008c1:	68 00 10 00 00       	push   $0x1000
  8008c6:	6a 00                	push   $0x0
  8008c8:	50                   	push   %eax
  8008c9:	e8 e2 18 00 00       	call   8021b0 <memset>
			f->f_indirect = temp;
  8008ce:	89 b7 b0 00 00 00    	mov    %esi,0xb0(%edi)
		return -E_INVAL;	
	}
	if(filebno < NDIRECT){
		*ppdiskbno = f->f_direct + filebno;
	}else{
		if(alloc && (f->f_indirect == 0)){
  8008d4:	83 c4 10             	add    $0x10,%esp
  8008d7:	eb 10                	jmp    8008e9 <file_block_walk+0x89>
			if(temp < 0){
				return temp;
			}
			memset(diskaddr(temp), 0, BLKSIZE);
			f->f_indirect = temp;
		}else if(f->f_indirect == 0){
  8008d9:	83 bf b0 00 00 00 00 	cmpl   $0x0,0xb0(%edi)
  8008e0:	75 07                	jne    8008e9 <file_block_walk+0x89>
  8008e2:	be f5 ff ff ff       	mov    $0xfffffff5,%esi
  8008e7:	eb 1f                	jmp    800908 <file_block_walk+0xa8>
			return -E_NOT_FOUND;
		}
		//set *ppdiskbno
		*ppdiskbno = ((uint32_t*)diskaddr(f->f_indirect)) + filebno - NDIRECT;//diskaddr return char*
  8008e9:	83 ec 0c             	sub    $0xc,%esp
  8008ec:	ff b7 b0 00 00 00    	pushl  0xb0(%edi)
  8008f2:	e8 ae f9 ff ff       	call   8002a5 <diskaddr>
  8008f7:	8d 44 98 d8          	lea    -0x28(%eax,%ebx,4),%eax
  8008fb:	8b 55 f0             	mov    -0x10(%ebp),%edx
  8008fe:	89 02                	mov    %eax,(%edx)
  800900:	be 00 00 00 00       	mov    $0x0,%esi
  800905:	83 c4 10             	add    $0x10,%esp
	
		//return 0 success
	return 0;


}
  800908:	89 f0                	mov    %esi,%eax
  80090a:	8d 65 f4             	lea    -0xc(%ebp),%esp
  80090d:	5b                   	pop    %ebx
  80090e:	5e                   	pop    %esi
  80090f:	5f                   	pop    %edi
  800910:	c9                   	leave  
  800911:	c3                   	ret    

00800912 <file_flush>:
// Loop over all the blocks in file.
// Translate the file block number into a disk block number
// and then check whether that disk block is dirty.  If so, write it out.
void
file_flush(struct File *f)
{
  800912:	55                   	push   %ebp
  800913:	89 e5                	mov    %esp,%ebp
  800915:	56                   	push   %esi
  800916:	53                   	push   %ebx
  800917:	83 ec 10             	sub    $0x10,%esp
  80091a:	8b 5d 08             	mov    0x8(%ebp),%ebx
  80091d:	be 00 00 00 00       	mov    $0x0,%esi
  800922:	eb 3a                	jmp    80095e <file_flush+0x4c>
	int i;
	uint32_t *pdiskbno;

	for (i = 0; i < (f->f_size + BLKSIZE - 1) / BLKSIZE; i++) {
		if (file_block_walk(f, i, &pdiskbno, 0) < 0 ||
  800924:	83 ec 0c             	sub    $0xc,%esp
  800927:	8d 4d f4             	lea    -0xc(%ebp),%ecx
  80092a:	6a 00                	push   $0x0
  80092c:	89 f2                	mov    %esi,%edx
  80092e:	89 d8                	mov    %ebx,%eax
  800930:	e8 2b ff ff ff       	call   800860 <file_block_walk>
  800935:	83 c4 10             	add    $0x10,%esp
  800938:	85 c0                	test   %eax,%eax
  80093a:	78 21                	js     80095d <file_flush+0x4b>
  80093c:	8b 45 f4             	mov    -0xc(%ebp),%eax
  80093f:	85 c0                	test   %eax,%eax
  800941:	74 1a                	je     80095d <file_flush+0x4b>
  800943:	8b 00                	mov    (%eax),%eax
  800945:	85 c0                	test   %eax,%eax
  800947:	74 14                	je     80095d <file_flush+0x4b>
		    pdiskbno == NULL || *pdiskbno == 0)
			continue;
		flush_block(diskaddr(*pdiskbno));
  800949:	83 ec 0c             	sub    $0xc,%esp
  80094c:	50                   	push   %eax
  80094d:	e8 53 f9 ff ff       	call   8002a5 <diskaddr>
  800952:	89 04 24             	mov    %eax,(%esp)
  800955:	e8 8c fa ff ff       	call   8003e6 <flush_block>
  80095a:	83 c4 10             	add    $0x10,%esp
file_flush(struct File *f)
{
	int i;
	uint32_t *pdiskbno;

	for (i = 0; i < (f->f_size + BLKSIZE - 1) / BLKSIZE; i++) {
  80095d:	46                   	inc    %esi
  80095e:	8b 83 80 00 00 00    	mov    0x80(%ebx),%eax
  800964:	05 ff 0f 00 00       	add    $0xfff,%eax
  800969:	79 05                	jns    800970 <file_flush+0x5e>
  80096b:	05 ff 0f 00 00       	add    $0xfff,%eax
  800970:	c1 f8 0c             	sar    $0xc,%eax
  800973:	39 c6                	cmp    %eax,%esi
  800975:	7c ad                	jl     800924 <file_flush+0x12>
		if (file_block_walk(f, i, &pdiskbno, 0) < 0 ||
		    pdiskbno == NULL || *pdiskbno == 0)
			continue;
		flush_block(diskaddr(*pdiskbno));
	}
	flush_block(f);
  800977:	83 ec 0c             	sub    $0xc,%esp
  80097a:	53                   	push   %ebx
  80097b:	e8 66 fa ff ff       	call   8003e6 <flush_block>
	if (f->f_indirect)
  800980:	8b 83 b0 00 00 00    	mov    0xb0(%ebx),%eax
  800986:	83 c4 10             	add    $0x10,%esp
  800989:	85 c0                	test   %eax,%eax
  80098b:	74 14                	je     8009a1 <file_flush+0x8f>
		flush_block(diskaddr(f->f_indirect));
  80098d:	83 ec 0c             	sub    $0xc,%esp
  800990:	50                   	push   %eax
  800991:	e8 0f f9 ff ff       	call   8002a5 <diskaddr>
  800996:	89 04 24             	mov    %eax,(%esp)
  800999:	e8 48 fa ff ff       	call   8003e6 <flush_block>
  80099e:	83 c4 10             	add    $0x10,%esp
}
  8009a1:	8d 65 f8             	lea    -0x8(%ebp),%esp
  8009a4:	5b                   	pop    %ebx
  8009a5:	5e                   	pop    %esi
  8009a6:	c9                   	leave  
  8009a7:	c3                   	ret    

008009a8 <file_get_block>:
//	-E_NO_DISK if a block needed to be allocated but the disk is full.
//	-E_INVAL if filebno is out of range.
//
// Hint: Use file_block_walk and alloc_block.

int file_get_block(struct File *f, uint32_t filebno, char **blk) {
  8009a8:	55                   	push   %ebp
  8009a9:	89 e5                	mov    %esp,%ebp
  8009ab:	83 ec 24             	sub    $0x24,%esp
       
//---------------------------------------------------------------------------------------------
	// LAB 5: Your code here.
	uint32_t *pdiskbno;
	int temp;
	temp = file_block_walk(f, filebno, &pdiskbno, 1);
  8009ae:	8d 4d fc             	lea    -0x4(%ebp),%ecx
  8009b1:	6a 01                	push   $0x1
  8009b3:	8b 55 0c             	mov    0xc(%ebp),%edx
  8009b6:	8b 45 08             	mov    0x8(%ebp),%eax
  8009b9:	e8 a2 fe ff ff       	call   800860 <file_block_walk>
  8009be:	89 c2                	mov    %eax,%edx
	if(temp<0){
  8009c0:	83 c4 10             	add    $0x10,%esp
  8009c3:	85 c0                	test   %eax,%eax
  8009c5:	78 3a                	js     800a01 <file_get_block+0x59>
		return temp;
	}

	if(*pdiskbno == 0){
  8009c7:	8b 45 fc             	mov    -0x4(%ebp),%eax
  8009ca:	83 38 00             	cmpl   $0x0,(%eax)
  8009cd:	75 10                	jne    8009df <file_get_block+0x37>
		
		temp = alloc_block();
  8009cf:	e8 24 fe ff ff       	call   8007f8 <alloc_block>
  8009d4:	89 c2                	mov    %eax,%edx
		if(temp<0){
  8009d6:	85 c0                	test   %eax,%eax
  8009d8:	78 27                	js     800a01 <file_get_block+0x59>
			return temp;
		}

		*pdiskbno = temp;
  8009da:	8b 45 fc             	mov    -0x4(%ebp),%eax
  8009dd:	89 10                	mov    %edx,(%eax)
	}

	*blk = (char*)diskaddr(*pdiskbno);
  8009df:	83 ec 0c             	sub    $0xc,%esp
  8009e2:	8b 45 fc             	mov    -0x4(%ebp),%eax
  8009e5:	ff 30                	pushl  (%eax)
  8009e7:	e8 b9 f8 ff ff       	call   8002a5 <diskaddr>
  8009ec:	8b 55 10             	mov    0x10(%ebp),%edx
  8009ef:	89 02                	mov    %eax,(%edx)
	flush_block(*blk);
  8009f1:	89 04 24             	mov    %eax,(%esp)
  8009f4:	e8 ed f9 ff ff       	call   8003e6 <flush_block>
  8009f9:	ba 00 00 00 00       	mov    $0x0,%edx
  8009fe:	83 c4 10             	add    $0x10,%esp
	return 0;
}
  800a01:	89 d0                	mov    %edx,%eax
  800a03:	c9                   	leave  
  800a04:	c3                   	ret    

00800a05 <file_read>:
// Read count bytes from f into buf, starting from seek position
// offset.  This meant to mimic the standard pread function.
// Returns the number of bytes read, < 0 on error.
ssize_t
file_read(struct File *f, void *buf, size_t count, off_t offset)
{
  800a05:	55                   	push   %ebp
  800a06:	89 e5                	mov    %esp,%ebp
  800a08:	57                   	push   %edi
  800a09:	56                   	push   %esi
  800a0a:	53                   	push   %ebx
  800a0b:	83 ec 1c             	sub    $0x1c,%esp
  800a0e:	8b 7d 0c             	mov    0xc(%ebp),%edi
  800a11:	8b 55 14             	mov    0x14(%ebp),%edx
	int r, bn;
	off_t pos;
	char *blk;

	if (offset >= f->f_size)
  800a14:	8b 4d 08             	mov    0x8(%ebp),%ecx
  800a17:	8b 81 80 00 00 00    	mov    0x80(%ecx),%eax
  800a1d:	39 d0                	cmp    %edx,%eax
  800a1f:	7f 0a                	jg     800a2b <file_read+0x26>
  800a21:	b8 00 00 00 00       	mov    $0x0,%eax
  800a26:	e9 86 00 00 00       	jmp    800ab1 <file_read+0xac>
		return 0;

	count = MIN(count, f->f_size - offset);
  800a2b:	29 d0                	sub    %edx,%eax
  800a2d:	8b 4d 10             	mov    0x10(%ebp),%ecx
  800a30:	89 4d e0             	mov    %ecx,-0x20(%ebp)
  800a33:	39 c1                	cmp    %eax,%ecx
  800a35:	76 03                	jbe    800a3a <file_read+0x35>
  800a37:	89 45 e0             	mov    %eax,-0x20(%ebp)
  800a3a:	89 d6                	mov    %edx,%esi
  800a3c:	03 55 e0             	add    -0x20(%ebp),%edx
  800a3f:	89 55 dc             	mov    %edx,-0x24(%ebp)
  800a42:	eb 63                	jmp    800aa7 <file_read+0xa2>

	for (pos = offset; pos < offset + count; ) {
		if ((r = file_get_block(f, pos / BLKSIZE, &blk)) < 0)
  800a44:	83 ec 04             	sub    $0x4,%esp
  800a47:	8d 45 f0             	lea    -0x10(%ebp),%eax
  800a4a:	50                   	push   %eax
  800a4b:	89 f0                	mov    %esi,%eax
  800a4d:	85 f6                	test   %esi,%esi
  800a4f:	79 06                	jns    800a57 <file_read+0x52>
  800a51:	8d 86 ff 0f 00 00    	lea    0xfff(%esi),%eax
  800a57:	c1 f8 0c             	sar    $0xc,%eax
  800a5a:	50                   	push   %eax
  800a5b:	ff 75 08             	pushl  0x8(%ebp)
  800a5e:	e8 45 ff ff ff       	call   8009a8 <file_get_block>
  800a63:	83 c4 10             	add    $0x10,%esp
  800a66:	85 c0                	test   %eax,%eax
  800a68:	78 47                	js     800ab1 <file_read+0xac>
			return r;
		bn = MIN(BLKSIZE - pos % BLKSIZE, offset + count - pos);
  800a6a:	89 f0                	mov    %esi,%eax
  800a6c:	25 ff 0f 00 80       	and    $0x80000fff,%eax
  800a71:	79 07                	jns    800a7a <file_read+0x75>
  800a73:	48                   	dec    %eax
  800a74:	0d 00 f0 ff ff       	or     $0xfffff000,%eax
  800a79:	40                   	inc    %eax
  800a7a:	89 c2                	mov    %eax,%edx
  800a7c:	8b 45 dc             	mov    -0x24(%ebp),%eax
  800a7f:	29 d8                	sub    %ebx,%eax
  800a81:	89 c3                	mov    %eax,%ebx
  800a83:	b8 00 10 00 00       	mov    $0x1000,%eax
  800a88:	29 d0                	sub    %edx,%eax
  800a8a:	39 c3                	cmp    %eax,%ebx
  800a8c:	76 02                	jbe    800a90 <file_read+0x8b>
  800a8e:	89 c3                	mov    %eax,%ebx
		memmove(buf, blk + pos % BLKSIZE, bn);
  800a90:	83 ec 04             	sub    $0x4,%esp
  800a93:	53                   	push   %ebx
  800a94:	89 d0                	mov    %edx,%eax
  800a96:	03 45 f0             	add    -0x10(%ebp),%eax
  800a99:	50                   	push   %eax
  800a9a:	57                   	push   %edi
  800a9b:	e8 60 17 00 00       	call   802200 <memmove>
		pos += bn;
  800aa0:	01 de                	add    %ebx,%esi
		buf += bn;
  800aa2:	01 df                	add    %ebx,%edi
  800aa4:	83 c4 10             	add    $0x10,%esp
	if (offset >= f->f_size)
		return 0;

	count = MIN(count, f->f_size - offset);

	for (pos = offset; pos < offset + count; ) {
  800aa7:	89 f3                	mov    %esi,%ebx
  800aa9:	3b 75 dc             	cmp    -0x24(%ebp),%esi
  800aac:	72 96                	jb     800a44 <file_read+0x3f>
		memmove(buf, blk + pos % BLKSIZE, bn);
		pos += bn;
		buf += bn;
	}

	return count;
  800aae:	8b 45 e0             	mov    -0x20(%ebp),%eax
}
  800ab1:	8d 65 f4             	lea    -0xc(%ebp),%esp
  800ab4:	5b                   	pop    %ebx
  800ab5:	5e                   	pop    %esi
  800ab6:	5f                   	pop    %edi
  800ab7:	c9                   	leave  
  800ab8:	c3                   	ret    

00800ab9 <check_bitmap>:
//
// Check that all reserved blocks -- 0, 1, and the bitmap blocks themselves --
// are all marked as in-use.
void
check_bitmap(void)
{
  800ab9:	55                   	push   %ebp
  800aba:	89 e5                	mov    %esp,%ebp
  800abc:	57                   	push   %edi
  800abd:	56                   	push   %esi
  800abe:	53                   	push   %ebx
  800abf:	83 ec 0c             	sub    $0xc,%esp
	uint32_t i;

	// Make sure all bitmap blocks are marked in-use
	for (i = 0; i * BLKBITSIZE < super->s_nblocks; i++)
  800ac2:	a1 08 a0 80 00       	mov    0x80a008,%eax
  800ac7:	8b 78 04             	mov    0x4(%eax),%edi
  800aca:	be 00 00 00 00       	mov    $0x0,%esi
  800acf:	bb 02 00 00 00       	mov    $0x2,%ebx
  800ad4:	eb 2a                	jmp    800b00 <check_bitmap+0x47>
		assert(!block_is_free(2+i));
  800ad6:	53                   	push   %ebx
  800ad7:	e8 9c fc ff ff       	call   800778 <block_is_free>
  800adc:	83 c4 04             	add    $0x4,%esp
  800adf:	81 c6 00 80 00 00    	add    $0x8000,%esi
  800ae5:	43                   	inc    %ebx
  800ae6:	84 c0                	test   %al,%al
  800ae8:	74 16                	je     800b00 <check_bitmap+0x47>
  800aea:	68 f6 39 80 00       	push   $0x8039f6
  800aef:	68 3d 38 80 00       	push   $0x80383d
  800af4:	6a 5e                	push   $0x5e
  800af6:	68 0a 3a 80 00       	push   $0x803a0a
  800afb:	e8 a0 0f 00 00       	call   801aa0 <_panic>
check_bitmap(void)
{
	uint32_t i;

	// Make sure all bitmap blocks are marked in-use
	for (i = 0; i * BLKBITSIZE < super->s_nblocks; i++)
  800b00:	39 fe                	cmp    %edi,%esi
  800b02:	72 d2                	jb     800ad6 <check_bitmap+0x1d>
		assert(!block_is_free(2+i));

	// Make sure the reserved and root blocks are marked in-use.
	assert(!block_is_free(0));
  800b04:	6a 00                	push   $0x0
  800b06:	e8 6d fc ff ff       	call   800778 <block_is_free>
  800b0b:	83 c4 04             	add    $0x4,%esp
  800b0e:	84 c0                	test   %al,%al
  800b10:	74 16                	je     800b28 <check_bitmap+0x6f>
  800b12:	68 12 3a 80 00       	push   $0x803a12
  800b17:	68 3d 38 80 00       	push   $0x80383d
  800b1c:	6a 61                	push   $0x61
  800b1e:	68 0a 3a 80 00       	push   $0x803a0a
  800b23:	e8 78 0f 00 00       	call   801aa0 <_panic>
	assert(!block_is_free(1));
  800b28:	6a 01                	push   $0x1
  800b2a:	e8 49 fc ff ff       	call   800778 <block_is_free>
  800b2f:	83 c4 04             	add    $0x4,%esp
  800b32:	84 c0                	test   %al,%al
  800b34:	74 16                	je     800b4c <check_bitmap+0x93>
  800b36:	68 24 3a 80 00       	push   $0x803a24
  800b3b:	68 3d 38 80 00       	push   $0x80383d
  800b40:	6a 62                	push   $0x62
  800b42:	68 0a 3a 80 00       	push   $0x803a0a
  800b47:	e8 54 0f 00 00       	call   801aa0 <_panic>

	cprintf("bitmap is good\n");
  800b4c:	83 ec 0c             	sub    $0xc,%esp
  800b4f:	68 36 3a 80 00       	push   $0x803a36
  800b54:	e8 e8 0f 00 00       	call   801b41 <cprintf>
  800b59:	83 c4 10             	add    $0x10,%esp
}
  800b5c:	8d 65 f4             	lea    -0xc(%ebp),%esp
  800b5f:	5b                   	pop    %ebx
  800b60:	5e                   	pop    %esi
  800b61:	5f                   	pop    %edi
  800b62:	c9                   	leave  
  800b63:	c3                   	ret    

00800b64 <free_block>:
}

// Mark a block free in the bitmap
void
free_block(uint32_t blockno)
{
  800b64:	55                   	push   %ebp
  800b65:	89 e5                	mov    %esp,%ebp
  800b67:	83 ec 08             	sub    $0x8,%esp
  800b6a:	8b 55 08             	mov    0x8(%ebp),%edx
	// Blockno zero is the null pointer of block numbers.
	if (blockno == 0)
  800b6d:	85 d2                	test   %edx,%edx
  800b6f:	75 14                	jne    800b85 <free_block+0x21>
		panic("attempt to free zero block");
  800b71:	83 ec 04             	sub    $0x4,%esp
  800b74:	68 46 3a 80 00       	push   $0x803a46
  800b79:	6a 2d                	push   $0x2d
  800b7b:	68 0a 3a 80 00       	push   $0x803a0a
  800b80:	e8 1b 0f 00 00       	call   801aa0 <_panic>
	bitmap[blockno/32] |= 1<<(blockno%32);
  800b85:	89 d0                	mov    %edx,%eax
  800b87:	c1 e8 05             	shr    $0x5,%eax
  800b8a:	c1 e0 02             	shl    $0x2,%eax
  800b8d:	03 05 04 a0 80 00    	add    0x80a004,%eax
  800b93:	89 d1                	mov    %edx,%ecx
  800b95:	83 e1 1f             	and    $0x1f,%ecx
  800b98:	ba 01 00 00 00       	mov    $0x1,%edx
  800b9d:	d3 e2                	shl    %cl,%edx
  800b9f:	09 10                	or     %edx,(%eax)
}
  800ba1:	c9                   	leave  
  800ba2:	c3                   	ret    

00800ba3 <file_set_size>:
}

// Set the size of file f, truncating or extending as necessary.
int
file_set_size(struct File *f, off_t newsize)
{
  800ba3:	55                   	push   %ebp
  800ba4:	89 e5                	mov    %esp,%ebp
  800ba6:	57                   	push   %edi
  800ba7:	56                   	push   %esi
  800ba8:	53                   	push   %ebx
  800ba9:	83 ec 1c             	sub    $0x1c,%esp
  800bac:	8b 7d 08             	mov    0x8(%ebp),%edi
	if (f->f_size > newsize)
  800baf:	8b 87 80 00 00 00    	mov    0x80(%edi),%eax
  800bb5:	3b 45 0c             	cmp    0xc(%ebp),%eax
  800bb8:	0f 8e a5 00 00 00    	jle    800c63 <file_set_size+0xc0>
file_truncate_blocks(struct File *f, off_t newsize)
{
	int r;
	uint32_t bno, old_nblocks, new_nblocks;

	old_nblocks = (f->f_size + BLKSIZE - 1) / BLKSIZE;
  800bbe:	89 c2                	mov    %eax,%edx
  800bc0:	81 c2 ff 0f 00 00    	add    $0xfff,%edx
  800bc6:	79 06                	jns    800bce <file_set_size+0x2b>
  800bc8:	8d 90 fe 1f 00 00    	lea    0x1ffe(%eax),%edx
  800bce:	89 d6                	mov    %edx,%esi
  800bd0:	c1 fe 0c             	sar    $0xc,%esi
	new_nblocks = (newsize + BLKSIZE - 1) / BLKSIZE;
  800bd3:	8b 45 0c             	mov    0xc(%ebp),%eax
  800bd6:	05 ff 0f 00 00       	add    $0xfff,%eax
  800bdb:	79 08                	jns    800be5 <file_set_size+0x42>
  800bdd:	8b 45 0c             	mov    0xc(%ebp),%eax
  800be0:	05 fe 1f 00 00       	add    $0x1ffe,%eax
  800be5:	c1 f8 0c             	sar    $0xc,%eax
  800be8:	89 45 e0             	mov    %eax,-0x20(%ebp)
  800beb:	89 c3                	mov    %eax,%ebx
  800bed:	eb 4a                	jmp    800c39 <file_set_size+0x96>
file_free_block(struct File *f, uint32_t filebno)
{
	int r;
	uint32_t *ptr;

	if ((r = file_block_walk(f, filebno, &ptr, 0)) < 0)
  800bef:	83 ec 0c             	sub    $0xc,%esp
  800bf2:	6a 00                	push   $0x0
  800bf4:	8d 4d f0             	lea    -0x10(%ebp),%ecx
  800bf7:	89 da                	mov    %ebx,%edx
  800bf9:	89 f8                	mov    %edi,%eax
  800bfb:	e8 60 fc ff ff       	call   800860 <file_block_walk>
  800c00:	83 c4 10             	add    $0x10,%esp
  800c03:	85 c0                	test   %eax,%eax
  800c05:	78 20                	js     800c27 <file_set_size+0x84>
		return r;
	if (*ptr) {
  800c07:	8b 45 f0             	mov    -0x10(%ebp),%eax
  800c0a:	8b 00                	mov    (%eax),%eax
  800c0c:	85 c0                	test   %eax,%eax
  800c0e:	74 28                	je     800c38 <file_set_size+0x95>
		free_block(*ptr);
  800c10:	83 ec 0c             	sub    $0xc,%esp
  800c13:	50                   	push   %eax
  800c14:	e8 4b ff ff ff       	call   800b64 <free_block>
		*ptr = 0;
  800c19:	8b 45 f0             	mov    -0x10(%ebp),%eax
  800c1c:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  800c22:	83 c4 10             	add    $0x10,%esp
  800c25:	eb 11                	jmp    800c38 <file_set_size+0x95>

	old_nblocks = (f->f_size + BLKSIZE - 1) / BLKSIZE;
	new_nblocks = (newsize + BLKSIZE - 1) / BLKSIZE;
	for (bno = new_nblocks; bno < old_nblocks; bno++)
		if ((r = file_free_block(f, bno)) < 0)
			cprintf("warning: file_free_block: %e", r);
  800c27:	83 ec 08             	sub    $0x8,%esp
  800c2a:	50                   	push   %eax
  800c2b:	68 61 3a 80 00       	push   $0x803a61
  800c30:	e8 0c 0f 00 00       	call   801b41 <cprintf>
  800c35:	83 c4 10             	add    $0x10,%esp
	int r;
	uint32_t bno, old_nblocks, new_nblocks;

	old_nblocks = (f->f_size + BLKSIZE - 1) / BLKSIZE;
	new_nblocks = (newsize + BLKSIZE - 1) / BLKSIZE;
	for (bno = new_nblocks; bno < old_nblocks; bno++)
  800c38:	43                   	inc    %ebx
  800c39:	39 f3                	cmp    %esi,%ebx
  800c3b:	72 b2                	jb     800bef <file_set_size+0x4c>
		if ((r = file_free_block(f, bno)) < 0)
			cprintf("warning: file_free_block: %e", r);

	if (new_nblocks <= NDIRECT && f->f_indirect) {
  800c3d:	83 7d e0 0a          	cmpl   $0xa,-0x20(%ebp)
  800c41:	77 20                	ja     800c63 <file_set_size+0xc0>
  800c43:	8b 87 b0 00 00 00    	mov    0xb0(%edi),%eax
  800c49:	85 c0                	test   %eax,%eax
  800c4b:	74 16                	je     800c63 <file_set_size+0xc0>
		free_block(f->f_indirect);
  800c4d:	83 ec 0c             	sub    $0xc,%esp
  800c50:	50                   	push   %eax
  800c51:	e8 0e ff ff ff       	call   800b64 <free_block>
		f->f_indirect = 0;
  800c56:	c7 87 b0 00 00 00 00 	movl   $0x0,0xb0(%edi)
  800c5d:	00 00 00 
  800c60:	83 c4 10             	add    $0x10,%esp
int
file_set_size(struct File *f, off_t newsize)
{
	if (f->f_size > newsize)
		file_truncate_blocks(f, newsize);
	f->f_size = newsize;
  800c63:	8b 45 0c             	mov    0xc(%ebp),%eax
  800c66:	89 87 80 00 00 00    	mov    %eax,0x80(%edi)
	flush_block(f);
  800c6c:	83 ec 0c             	sub    $0xc,%esp
  800c6f:	57                   	push   %edi
  800c70:	e8 71 f7 ff ff       	call   8003e6 <flush_block>
	return 0;
}
  800c75:	b8 00 00 00 00       	mov    $0x0,%eax
  800c7a:	8d 65 f4             	lea    -0xc(%ebp),%esp
  800c7d:	5b                   	pop    %ebx
  800c7e:	5e                   	pop    %esi
  800c7f:	5f                   	pop    %edi
  800c80:	c9                   	leave  
  800c81:	c3                   	ret    

00800c82 <file_write>:
// offset.  This is meant to mimic the standard pwrite function.
// Extends the file if necessary.
// Returns the number of bytes written, < 0 on error.
int
file_write(struct File *f, const void *buf, size_t count, off_t offset)
{
  800c82:	55                   	push   %ebp
  800c83:	89 e5                	mov    %esp,%ebp
  800c85:	57                   	push   %edi
  800c86:	56                   	push   %esi
  800c87:	53                   	push   %ebx
  800c88:	83 ec 1c             	sub    $0x1c,%esp
  800c8b:	8b 7d 0c             	mov    0xc(%ebp),%edi
  800c8e:	8b 5d 14             	mov    0x14(%ebp),%ebx
	int r, bn;
	off_t pos;
	char *blk;

	// Extend file if necessary
	if (offset + count > f->f_size)
  800c91:	8b 45 10             	mov    0x10(%ebp),%eax
  800c94:	01 d8                	add    %ebx,%eax
  800c96:	89 45 e0             	mov    %eax,-0x20(%ebp)
  800c99:	8b 55 08             	mov    0x8(%ebp),%edx
  800c9c:	3b 82 80 00 00 00    	cmp    0x80(%edx),%eax
  800ca2:	76 11                	jbe    800cb5 <file_write+0x33>
		if ((r = file_set_size(f, offset + count)) < 0)
  800ca4:	83 ec 08             	sub    $0x8,%esp
  800ca7:	50                   	push   %eax
  800ca8:	52                   	push   %edx
  800ca9:	e8 f5 fe ff ff       	call   800ba3 <file_set_size>
  800cae:	83 c4 10             	add    $0x10,%esp
  800cb1:	85 c0                	test   %eax,%eax
  800cb3:	78 71                	js     800d26 <file_write+0xa4>
  800cb5:	89 de                	mov    %ebx,%esi
  800cb7:	eb 63                	jmp    800d1c <file_write+0x9a>
			return r;

	for (pos = offset; pos < offset + count; ) {
		if ((r = file_get_block(f, pos / BLKSIZE, &blk)) < 0)
  800cb9:	83 ec 04             	sub    $0x4,%esp
  800cbc:	8d 45 f0             	lea    -0x10(%ebp),%eax
  800cbf:	50                   	push   %eax
  800cc0:	89 f0                	mov    %esi,%eax
  800cc2:	85 f6                	test   %esi,%esi
  800cc4:	79 06                	jns    800ccc <file_write+0x4a>
  800cc6:	8d 86 ff 0f 00 00    	lea    0xfff(%esi),%eax
  800ccc:	c1 f8 0c             	sar    $0xc,%eax
  800ccf:	50                   	push   %eax
  800cd0:	ff 75 08             	pushl  0x8(%ebp)
  800cd3:	e8 d0 fc ff ff       	call   8009a8 <file_get_block>
  800cd8:	83 c4 10             	add    $0x10,%esp
  800cdb:	85 c0                	test   %eax,%eax
  800cdd:	78 47                	js     800d26 <file_write+0xa4>
			return r;
		bn = MIN(BLKSIZE - pos % BLKSIZE, offset + count - pos);
  800cdf:	89 f0                	mov    %esi,%eax
  800ce1:	25 ff 0f 00 80       	and    $0x80000fff,%eax
  800ce6:	79 07                	jns    800cef <file_write+0x6d>
  800ce8:	48                   	dec    %eax
  800ce9:	0d 00 f0 ff ff       	or     $0xfffff000,%eax
  800cee:	40                   	inc    %eax
  800cef:	89 c2                	mov    %eax,%edx
  800cf1:	8b 45 e0             	mov    -0x20(%ebp),%eax
  800cf4:	29 d8                	sub    %ebx,%eax
  800cf6:	89 c3                	mov    %eax,%ebx
  800cf8:	b8 00 10 00 00       	mov    $0x1000,%eax
  800cfd:	29 d0                	sub    %edx,%eax
  800cff:	39 c3                	cmp    %eax,%ebx
  800d01:	76 02                	jbe    800d05 <file_write+0x83>
  800d03:	89 c3                	mov    %eax,%ebx
		memmove(blk + pos % BLKSIZE, buf, bn);
  800d05:	83 ec 04             	sub    $0x4,%esp
  800d08:	53                   	push   %ebx
  800d09:	57                   	push   %edi
  800d0a:	89 d0                	mov    %edx,%eax
  800d0c:	03 45 f0             	add    -0x10(%ebp),%eax
  800d0f:	50                   	push   %eax
  800d10:	e8 eb 14 00 00       	call   802200 <memmove>
		pos += bn;
  800d15:	01 de                	add    %ebx,%esi
		buf += bn;
  800d17:	01 df                	add    %ebx,%edi
  800d19:	83 c4 10             	add    $0x10,%esp
	// Extend file if necessary
	if (offset + count > f->f_size)
		if ((r = file_set_size(f, offset + count)) < 0)
			return r;

	for (pos = offset; pos < offset + count; ) {
  800d1c:	89 f3                	mov    %esi,%ebx
  800d1e:	39 75 e0             	cmp    %esi,-0x20(%ebp)
  800d21:	77 96                	ja     800cb9 <file_write+0x37>
		memmove(blk + pos % BLKSIZE, buf, bn);
		pos += bn;
		buf += bn;
	}

	return count;
  800d23:	8b 45 10             	mov    0x10(%ebp),%eax
}
  800d26:	8d 65 f4             	lea    -0xc(%ebp),%esp
  800d29:	5b                   	pop    %ebx
  800d2a:	5e                   	pop    %esi
  800d2b:	5f                   	pop    %edi
  800d2c:	c9                   	leave  
  800d2d:	c3                   	ret    

00800d2e <check_super>:
// --------------------------------------------------------------

// Validate the file system super-block.
void
check_super(void)
{
  800d2e:	55                   	push   %ebp
  800d2f:	89 e5                	mov    %esp,%ebp
  800d31:	83 ec 08             	sub    $0x8,%esp
	if (super->s_magic != FS_MAGIC)
  800d34:	a1 08 a0 80 00       	mov    0x80a008,%eax
  800d39:	81 38 ae 30 05 4a    	cmpl   $0x4a0530ae,(%eax)
  800d3f:	74 14                	je     800d55 <check_super+0x27>
		panic("bad file system magic number");
  800d41:	83 ec 04             	sub    $0x4,%esp
  800d44:	68 7e 3a 80 00       	push   $0x803a7e
  800d49:	6a 0f                	push   $0xf
  800d4b:	68 0a 3a 80 00       	push   $0x803a0a
  800d50:	e8 4b 0d 00 00       	call   801aa0 <_panic>

	if (super->s_nblocks > DISKSIZE/BLKSIZE)
  800d55:	81 78 04 00 00 0c 00 	cmpl   $0xc0000,0x4(%eax)
  800d5c:	76 14                	jbe    800d72 <check_super+0x44>
		panic("file system is too large");
  800d5e:	83 ec 04             	sub    $0x4,%esp
  800d61:	68 9b 3a 80 00       	push   $0x803a9b
  800d66:	6a 12                	push   $0x12
  800d68:	68 0a 3a 80 00       	push   $0x803a0a
  800d6d:	e8 2e 0d 00 00       	call   801aa0 <_panic>

	cprintf("superblock is good\n");
  800d72:	83 ec 0c             	sub    $0xc,%esp
  800d75:	68 b4 3a 80 00       	push   $0x803ab4
  800d7a:	e8 c2 0d 00 00       	call   801b41 <cprintf>
  800d7f:	83 c4 10             	add    $0x10,%esp
}
  800d82:	c9                   	leave  
  800d83:	c3                   	ret    

00800d84 <walk_path>:
// If we cannot find the file but find the directory
// it should be in, set *pdir and copy the final path
// element into lastelem.
static int
walk_path(const char *path, struct File **pdir, struct File **pf, char *lastelem)
{
  800d84:	55                   	push   %ebp
  800d85:	89 e5                	mov    %esp,%ebp
  800d87:	57                   	push   %edi
  800d88:	56                   	push   %esi
  800d89:	53                   	push   %ebx
  800d8a:	81 ec ac 00 00 00    	sub    $0xac,%esp
  800d90:	89 95 4c ff ff ff    	mov    %edx,-0xb4(%ebp)
  800d96:	89 8d 48 ff ff ff    	mov    %ecx,-0xb8(%ebp)
	struct File *dir, *f;
	int r;

	// if (*path != '/')
	//	return -E_BAD_PATH;
	path = skip_slash(path);
  800d9c:	e8 16 fa ff ff       	call   8007b7 <skip_slash>
  800da1:	89 85 60 ff ff ff    	mov    %eax,-0xa0(%ebp)
	f = &super->s_root;
  800da7:	a1 08 a0 80 00       	mov    0x80a008,%eax
	dir = 0;
	name[0] = 0;
  800dac:	c6 85 74 ff ff ff 00 	movb   $0x0,-0x8c(%ebp)

	if (pdir)
  800db3:	83 bd 4c ff ff ff 00 	cmpl   $0x0,-0xb4(%ebp)
  800dba:	74 0c                	je     800dc8 <walk_path+0x44>
		*pdir = 0;
  800dbc:	8b 95 4c ff ff ff    	mov    -0xb4(%ebp),%edx
  800dc2:	c7 02 00 00 00 00    	movl   $0x0,(%edx)
	int r;

	// if (*path != '/')
	//	return -E_BAD_PATH;
	path = skip_slash(path);
	f = &super->s_root;
  800dc8:	83 c0 08             	add    $0x8,%eax
  800dcb:	89 85 5c ff ff ff    	mov    %eax,-0xa4(%ebp)
	dir = 0;
	name[0] = 0;

	if (pdir)
		*pdir = 0;
	*pf = 0;
  800dd1:	8b 85 48 ff ff ff    	mov    -0xb8(%ebp),%eax
  800dd7:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  800ddd:	b8 00 00 00 00       	mov    $0x0,%eax
  800de2:	e9 8b 01 00 00       	jmp    800f72 <walk_path+0x1ee>
	while (*path != '\0') {
		dir = f;
		p = path;
		while (*path != '/' && *path != '\0')
			path++;
  800de7:	43                   	inc    %ebx
		*pdir = 0;
	*pf = 0;
	while (*path != '\0') {
		dir = f;
		p = path;
		while (*path != '/' && *path != '\0')
  800de8:	8a 03                	mov    (%ebx),%al
  800dea:	3c 2f                	cmp    $0x2f,%al
  800dec:	74 04                	je     800df2 <walk_path+0x6e>
  800dee:	84 c0                	test   %al,%al
  800df0:	75 f5                	jne    800de7 <walk_path+0x63>
			path++;
		if (path - p >= MAXNAMELEN)
  800df2:	89 de                	mov    %ebx,%esi
  800df4:	2b b5 60 ff ff ff    	sub    -0xa0(%ebp),%esi
  800dfa:	83 fe 7f             	cmp    $0x7f,%esi
  800dfd:	7e 0a                	jle    800e09 <walk_path+0x85>
  800dff:	b8 f4 ff ff ff       	mov    $0xfffffff4,%eax
  800e04:	e9 a6 01 00 00       	jmp    800faf <walk_path+0x22b>
			return -E_BAD_PATH;
		memmove(name, p, path - p);
  800e09:	83 ec 04             	sub    $0x4,%esp
  800e0c:	56                   	push   %esi
  800e0d:	ff b5 60 ff ff ff    	pushl  -0xa0(%ebp)
  800e13:	8d 85 74 ff ff ff    	lea    -0x8c(%ebp),%eax
  800e19:	50                   	push   %eax
  800e1a:	e8 e1 13 00 00       	call   802200 <memmove>
		name[path - p] = '\0';
  800e1f:	c6 84 35 74 ff ff ff 	movb   $0x0,-0x8c(%ebp,%esi,1)
  800e26:	00 
		path = skip_slash(path);
  800e27:	89 d8                	mov    %ebx,%eax
  800e29:	e8 89 f9 ff ff       	call   8007b7 <skip_slash>
  800e2e:	89 85 60 ff ff ff    	mov    %eax,-0xa0(%ebp)

		if (dir->f_type != FTYPE_DIR)
  800e34:	83 c4 10             	add    $0x10,%esp
  800e37:	8b 95 5c ff ff ff    	mov    -0xa4(%ebp),%edx
  800e3d:	83 ba 84 00 00 00 01 	cmpl   $0x1,0x84(%edx)
  800e44:	0f 85 60 01 00 00    	jne    800faa <walk_path+0x226>
	struct File *f;

	// Search dir for name.
	// We maintain the invariant that the size of a directory-file
	// is always a multiple of the file system's block size.
	assert((dir->f_size % BLKSIZE) == 0);
  800e4a:	8b 82 80 00 00 00    	mov    0x80(%edx),%eax
  800e50:	a9 ff 0f 00 00       	test   $0xfff,%eax
  800e55:	74 19                	je     800e70 <walk_path+0xec>
  800e57:	68 c8 3a 80 00       	push   $0x803ac8
  800e5c:	68 3d 38 80 00       	push   $0x80383d
  800e61:	68 ec 00 00 00       	push   $0xec
  800e66:	68 0a 3a 80 00       	push   $0x803a0a
  800e6b:	e8 30 0c 00 00       	call   801aa0 <_panic>
	nblock = dir->f_size / BLKSIZE;
  800e70:	85 c0                	test   %eax,%eax
  800e72:	79 05                	jns    800e79 <walk_path+0xf5>
  800e74:	05 ff 0f 00 00       	add    $0xfff,%eax
  800e79:	c1 f8 0c             	sar    $0xc,%eax
  800e7c:	89 85 54 ff ff ff    	mov    %eax,-0xac(%ebp)
  800e82:	c7 85 58 ff ff ff 00 	movl   $0x0,-0xa8(%ebp)
  800e89:	00 00 00 
  800e8c:	eb 6b                	jmp    800ef9 <walk_path+0x175>
	for (i = 0; i < nblock; i++) {
		if ((r = file_get_block(dir, i, &blk)) < 0)
  800e8e:	83 ec 04             	sub    $0x4,%esp
  800e91:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
  800e97:	50                   	push   %eax
  800e98:	ff b5 58 ff ff ff    	pushl  -0xa8(%ebp)
  800e9e:	ff b5 5c ff ff ff    	pushl  -0xa4(%ebp)
  800ea4:	e8 ff fa ff ff       	call   8009a8 <file_get_block>
  800ea9:	83 c4 10             	add    $0x10,%esp
  800eac:	85 c0                	test   %eax,%eax
  800eae:	78 59                	js     800f09 <walk_path+0x185>
			return r;
		f = (struct File*) blk;
  800eb0:	8b 85 70 ff ff ff    	mov    -0x90(%ebp),%eax
  800eb6:	89 85 50 ff ff ff    	mov    %eax,-0xb0(%ebp)
  800ebc:	bb 00 00 00 00       	mov    $0x0,%ebx
  800ec1:	8d bd 74 ff ff ff    	lea    -0x8c(%ebp),%edi
  800ec7:	8b 95 50 ff ff ff    	mov    -0xb0(%ebp),%edx
  800ecd:	8d 34 13             	lea    (%ebx,%edx,1),%esi
		for (j = 0; j < BLKFILES; j++)
			if (strcmp(f[j].f_name, name) == 0) {
  800ed0:	83 ec 08             	sub    $0x8,%esp
  800ed3:	57                   	push   %edi
  800ed4:	56                   	push   %esi
  800ed5:	e8 4c 12 00 00       	call   802126 <strcmp>
  800eda:	83 c4 10             	add    $0x10,%esp
  800edd:	85 c0                	test   %eax,%eax
  800edf:	0f 84 81 00 00 00    	je     800f66 <walk_path+0x1e2>
  800ee5:	81 c3 00 01 00 00    	add    $0x100,%ebx
	nblock = dir->f_size / BLKSIZE;
	for (i = 0; i < nblock; i++) {
		if ((r = file_get_block(dir, i, &blk)) < 0)
			return r;
		f = (struct File*) blk;
		for (j = 0; j < BLKFILES; j++)
  800eeb:	81 fb 00 10 00 00    	cmp    $0x1000,%ebx
  800ef1:	75 d4                	jne    800ec7 <walk_path+0x143>
	// Search dir for name.
	// We maintain the invariant that the size of a directory-file
	// is always a multiple of the file system's block size.
	assert((dir->f_size % BLKSIZE) == 0);
	nblock = dir->f_size / BLKSIZE;
	for (i = 0; i < nblock; i++) {
  800ef3:	ff 85 58 ff ff ff    	incl   -0xa8(%ebp)
  800ef9:	8b 85 54 ff ff ff    	mov    -0xac(%ebp),%eax
  800eff:	39 85 58 ff ff ff    	cmp    %eax,-0xa8(%ebp)
  800f05:	75 87                	jne    800e8e <walk_path+0x10a>
  800f07:	eb 09                	jmp    800f12 <walk_path+0x18e>

		if (dir->f_type != FTYPE_DIR)
			return -E_NOT_FOUND;

		if ((r = dir_lookup(dir, name, &f)) < 0) {
			if (r == -E_NOT_FOUND && *path == '\0') {
  800f09:	83 f8 f5             	cmp    $0xfffffff5,%eax
  800f0c:	0f 85 9d 00 00 00    	jne    800faf <walk_path+0x22b>
  800f12:	8b 95 60 ff ff ff    	mov    -0xa0(%ebp),%edx
  800f18:	80 3a 00             	cmpb   $0x0,(%edx)
  800f1b:	0f 85 89 00 00 00    	jne    800faa <walk_path+0x226>
				if (pdir)
  800f21:	83 bd 4c ff ff ff 00 	cmpl   $0x0,-0xb4(%ebp)
  800f28:	74 0e                	je     800f38 <walk_path+0x1b4>
					*pdir = dir;
  800f2a:	8b 95 5c ff ff ff    	mov    -0xa4(%ebp),%edx
  800f30:	8b 85 4c ff ff ff    	mov    -0xb4(%ebp),%eax
  800f36:	89 10                	mov    %edx,(%eax)
				if (lastelem)
  800f38:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
  800f3c:	74 15                	je     800f53 <walk_path+0x1cf>
					strcpy(lastelem, name);
  800f3e:	83 ec 08             	sub    $0x8,%esp
  800f41:	8d 85 74 ff ff ff    	lea    -0x8c(%ebp),%eax
  800f47:	50                   	push   %eax
  800f48:	ff 75 08             	pushl  0x8(%ebp)
  800f4b:	e8 43 11 00 00       	call   802093 <strcpy>
  800f50:	83 c4 10             	add    $0x10,%esp
				*pf = 0;
  800f53:	8b 85 48 ff ff ff    	mov    -0xb8(%ebp),%eax
  800f59:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  800f5f:	b8 f5 ff ff ff       	mov    $0xfffffff5,%eax
  800f64:	eb 49                	jmp    800faf <walk_path+0x22b>
  800f66:	8b 85 5c ff ff ff    	mov    -0xa4(%ebp),%eax
  800f6c:	89 b5 5c ff ff ff    	mov    %esi,-0xa4(%ebp)
	name[0] = 0;

	if (pdir)
		*pdir = 0;
	*pf = 0;
	while (*path != '\0') {
  800f72:	8b 95 60 ff ff ff    	mov    -0xa0(%ebp),%edx
  800f78:	80 3a 00             	cmpb   $0x0,(%edx)
  800f7b:	74 07                	je     800f84 <walk_path+0x200>
  800f7d:	89 d3                	mov    %edx,%ebx
  800f7f:	e9 64 fe ff ff       	jmp    800de8 <walk_path+0x64>
			}
			return r;
		}
	}

	if (pdir)
  800f84:	83 bd 4c ff ff ff 00 	cmpl   $0x0,-0xb4(%ebp)
  800f8b:	74 08                	je     800f95 <walk_path+0x211>
		*pdir = dir;
  800f8d:	8b 95 4c ff ff ff    	mov    -0xb4(%ebp),%edx
  800f93:	89 02                	mov    %eax,(%edx)
	*pf = f;
  800f95:	8b 95 5c ff ff ff    	mov    -0xa4(%ebp),%edx
  800f9b:	8b 85 48 ff ff ff    	mov    -0xb8(%ebp),%eax
  800fa1:	89 10                	mov    %edx,(%eax)
  800fa3:	b8 00 00 00 00       	mov    $0x0,%eax
  800fa8:	eb 05                	jmp    800faf <walk_path+0x22b>
	return 0;
  800faa:	b8 f5 ff ff ff       	mov    $0xfffffff5,%eax
}
  800faf:	8d 65 f4             	lea    -0xc(%ebp),%esp
  800fb2:	5b                   	pop    %ebx
  800fb3:	5e                   	pop    %esi
  800fb4:	5f                   	pop    %edi
  800fb5:	c9                   	leave  
  800fb6:	c3                   	ret    

00800fb7 <file_open>:

// Open "path".  On success set *pf to point at the file and return 0.
// On error return < 0.
int
file_open(const char *path, struct File **pf)
{
  800fb7:	55                   	push   %ebp
  800fb8:	89 e5                	mov    %esp,%ebp
  800fba:	83 ec 14             	sub    $0x14,%esp
	return walk_path(path, 0, pf, 0);
  800fbd:	6a 00                	push   $0x0
  800fbf:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  800fc2:	ba 00 00 00 00       	mov    $0x0,%edx
  800fc7:	8b 45 08             	mov    0x8(%ebp),%eax
  800fca:	e8 b5 fd ff ff       	call   800d84 <walk_path>
}
  800fcf:	c9                   	leave  
  800fd0:	c3                   	ret    

00800fd1 <file_create>:

// Create "path".  On success set *pf to point at the file and return 0.
// On error return < 0.
int
file_create(const char *path, struct File **pf)
{
  800fd1:	55                   	push   %ebp
  800fd2:	89 e5                	mov    %esp,%ebp
  800fd4:	57                   	push   %edi
  800fd5:	56                   	push   %esi
  800fd6:	53                   	push   %ebx
  800fd7:	81 ec a8 00 00 00    	sub    $0xa8,%esp
	char name[MAXNAMELEN];
	int r;
	struct File *dir, *f;

	if ((r = walk_path(path, &dir, &f, name)) == 0)
  800fdd:	8d 8d 6c ff ff ff    	lea    -0x94(%ebp),%ecx
  800fe3:	8d 95 70 ff ff ff    	lea    -0x90(%ebp),%edx
  800fe9:	8d 85 74 ff ff ff    	lea    -0x8c(%ebp),%eax
  800fef:	50                   	push   %eax
  800ff0:	8b 45 08             	mov    0x8(%ebp),%eax
  800ff3:	e8 8c fd ff ff       	call   800d84 <walk_path>
  800ff8:	83 c4 10             	add    $0x10,%esp
  800ffb:	85 c0                	test   %eax,%eax
  800ffd:	75 0a                	jne    801009 <file_create+0x38>
  800fff:	b8 f3 ff ff ff       	mov    $0xfffffff3,%eax
  801004:	e9 f9 00 00 00       	jmp    801102 <file_create+0x131>
		return -E_FILE_EXISTS;
	if (r != -E_NOT_FOUND || dir == 0)
  801009:	83 f8 f5             	cmp    $0xfffffff5,%eax
  80100c:	0f 85 f0 00 00 00    	jne    801102 <file_create+0x131>
  801012:	8b 9d 70 ff ff ff    	mov    -0x90(%ebp),%ebx
  801018:	85 db                	test   %ebx,%ebx
  80101a:	0f 84 e2 00 00 00    	je     801102 <file_create+0x131>
	int r;
	uint32_t nblock, i, j;
	char *blk;
	struct File *f;

	assert((dir->f_size % BLKSIZE) == 0);
  801020:	8b 83 80 00 00 00    	mov    0x80(%ebx),%eax
  801026:	a9 ff 0f 00 00       	test   $0xfff,%eax
  80102b:	74 21                	je     80104e <file_create+0x7d>
  80102d:	68 c8 3a 80 00       	push   $0x803ac8
  801032:	68 3d 38 80 00       	push   $0x80383d
  801037:	68 05 01 00 00       	push   $0x105
  80103c:	68 0a 3a 80 00       	push   $0x803a0a
  801041:	e8 5a 0a 00 00       	call   801aa0 <_panic>
		if ((r = file_get_block(dir, i, &blk)) < 0)
			return r;
		f = (struct File*) blk;
		for (j = 0; j < BLKFILES; j++)
			if (f[j].f_name[0] == '\0') {
				*file = &f[j];
  801046:	89 85 6c ff ff ff    	mov    %eax,-0x94(%ebp)
  80104c:	eb 7e                	jmp    8010cc <file_create+0xfb>
	uint32_t nblock, i, j;
	char *blk;
	struct File *f;

	assert((dir->f_size % BLKSIZE) == 0);
	nblock = dir->f_size / BLKSIZE;
  80104e:	85 c0                	test   %eax,%eax
  801050:	79 05                	jns    801057 <file_create+0x86>
  801052:	05 ff 0f 00 00       	add    $0xfff,%eax
  801057:	89 c7                	mov    %eax,%edi
  801059:	c1 ff 0c             	sar    $0xc,%edi
  80105c:	be 00 00 00 00       	mov    $0x0,%esi
  801061:	eb 37                	jmp    80109a <file_create+0xc9>
	for (i = 0; i < nblock; i++) {
		if ((r = file_get_block(dir, i, &blk)) < 0)
  801063:	83 ec 04             	sub    $0x4,%esp
  801066:	8d 85 68 ff ff ff    	lea    -0x98(%ebp),%eax
  80106c:	50                   	push   %eax
  80106d:	56                   	push   %esi
  80106e:	53                   	push   %ebx
  80106f:	e8 34 f9 ff ff       	call   8009a8 <file_get_block>
  801074:	83 c4 10             	add    $0x10,%esp
  801077:	85 c0                	test   %eax,%eax
  801079:	0f 88 83 00 00 00    	js     801102 <file_create+0x131>
			return r;
		f = (struct File*) blk;
  80107f:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
  801085:	8d 90 00 10 00 00    	lea    0x1000(%eax),%edx
		for (j = 0; j < BLKFILES; j++)
			if (f[j].f_name[0] == '\0') {
  80108b:	80 38 00             	cmpb   $0x0,(%eax)
  80108e:	74 b6                	je     801046 <file_create+0x75>
				*file = &f[j];
  801090:	05 00 01 00 00       	add    $0x100,%eax
	nblock = dir->f_size / BLKSIZE;
	for (i = 0; i < nblock; i++) {
		if ((r = file_get_block(dir, i, &blk)) < 0)
			return r;
		f = (struct File*) blk;
		for (j = 0; j < BLKFILES; j++)
  801095:	39 c2                	cmp    %eax,%edx
  801097:	75 f2                	jne    80108b <file_create+0xba>
	char *blk;
	struct File *f;

	assert((dir->f_size % BLKSIZE) == 0);
	nblock = dir->f_size / BLKSIZE;
	for (i = 0; i < nblock; i++) {
  801099:	46                   	inc    %esi
  80109a:	39 fe                	cmp    %edi,%esi
  80109c:	75 c5                	jne    801063 <file_create+0x92>
			if (f[j].f_name[0] == '\0') {
				*file = &f[j];
				return 0;
			}
	}
	dir->f_size += BLKSIZE;
  80109e:	81 83 80 00 00 00 00 	addl   $0x1000,0x80(%ebx)
  8010a5:	10 00 00 
	if ((r = file_get_block(dir, i, &blk)) < 0)
  8010a8:	83 ec 04             	sub    $0x4,%esp
  8010ab:	8d 85 68 ff ff ff    	lea    -0x98(%ebp),%eax
  8010b1:	50                   	push   %eax
  8010b2:	56                   	push   %esi
  8010b3:	53                   	push   %ebx
  8010b4:	e8 ef f8 ff ff       	call   8009a8 <file_get_block>
  8010b9:	83 c4 10             	add    $0x10,%esp
  8010bc:	85 c0                	test   %eax,%eax
  8010be:	78 42                	js     801102 <file_create+0x131>
		return r;
	f = (struct File*) blk;
	*file = &f[0];
  8010c0:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
  8010c6:	89 85 6c ff ff ff    	mov    %eax,-0x94(%ebp)
	if (r != -E_NOT_FOUND || dir == 0)
		return r;
	if ((r = dir_alloc_file(dir, &f)) < 0)
		return r;

	strcpy(f->f_name, name);
  8010cc:	83 ec 08             	sub    $0x8,%esp
  8010cf:	8d 85 74 ff ff ff    	lea    -0x8c(%ebp),%eax
  8010d5:	50                   	push   %eax
  8010d6:	ff b5 6c ff ff ff    	pushl  -0x94(%ebp)
  8010dc:	e8 b2 0f 00 00       	call   802093 <strcpy>
	*pf = f;
  8010e1:	8b 95 6c ff ff ff    	mov    -0x94(%ebp),%edx
  8010e7:	8b 45 0c             	mov    0xc(%ebp),%eax
  8010ea:	89 10                	mov    %edx,(%eax)
	file_flush(dir);
  8010ec:	83 c4 04             	add    $0x4,%esp
  8010ef:	ff b5 70 ff ff ff    	pushl  -0x90(%ebp)
  8010f5:	e8 18 f8 ff ff       	call   800912 <file_flush>
  8010fa:	b8 00 00 00 00       	mov    $0x0,%eax
	return 0;
  8010ff:	83 c4 10             	add    $0x10,%esp
}
  801102:	8d 65 f4             	lea    -0xc(%ebp),%esp
  801105:	5b                   	pop    %ebx
  801106:	5e                   	pop    %esi
  801107:	5f                   	pop    %edi
  801108:	c9                   	leave  
  801109:	c3                   	ret    

0080110a <fs_init>:


// Initialize the file system
void
fs_init(void)
{
  80110a:	55                   	push   %ebp
  80110b:	89 e5                	mov    %esp,%ebp
  80110d:	83 ec 08             	sub    $0x8,%esp
	static_assert(sizeof(struct File) == 256);

	// Find a JOS disk.  Use the second IDE disk (number 1) if available
	if (ide_probe_disk1())
  801110:	e8 7d ef ff ff       	call   800092 <ide_probe_disk1>
  801115:	84 c0                	test   %al,%al
  801117:	74 0f                	je     801128 <fs_init+0x1e>
		ide_set_disk(1);
  801119:	83 ec 0c             	sub    $0xc,%esp
  80111c:	6a 01                	push   $0x1
  80111e:	e8 46 ef ff ff       	call   800069 <ide_set_disk>
  801123:	83 c4 10             	add    $0x10,%esp
  801126:	eb 0d                	jmp    801135 <fs_init+0x2b>
	else
		ide_set_disk(0);
  801128:	83 ec 0c             	sub    $0xc,%esp
  80112b:	6a 00                	push   $0x0
  80112d:	e8 37 ef ff ff       	call   800069 <ide_set_disk>
  801132:	83 c4 10             	add    $0x10,%esp
	bc_init();
  801135:	e8 66 f3 ff ff       	call   8004a0 <bc_init>

	// Set "super" to point to the super block.
	super = diskaddr(1);
  80113a:	83 ec 0c             	sub    $0xc,%esp
  80113d:	6a 01                	push   $0x1
  80113f:	e8 61 f1 ff ff       	call   8002a5 <diskaddr>
  801144:	a3 08 a0 80 00       	mov    %eax,0x80a008
	check_super();
  801149:	e8 e0 fb ff ff       	call   800d2e <check_super>

	// Set "bitmap" to the beginning of the first bitmap block.
	bitmap = diskaddr(2);
  80114e:	c7 04 24 02 00 00 00 	movl   $0x2,(%esp)
  801155:	e8 4b f1 ff ff       	call   8002a5 <diskaddr>
  80115a:	a3 04 a0 80 00       	mov    %eax,0x80a004
	check_bitmap();
  80115f:	e8 55 f9 ff ff       	call   800ab9 <check_bitmap>
  801164:	83 c4 10             	add    $0x10,%esp
	
}
  801167:	c9                   	leave  
  801168:	c3                   	ret    
  801169:	00 00                	add    %al,(%eax)
	...

0080116c <serve_init>:
// Virtual address at which to receive page mappings containing client requests.
union Fsipc *fsreq = (union Fsipc *)0x0ffff000;

void
serve_init(void)
{
  80116c:	55                   	push   %ebp
  80116d:	89 e5                	mov    %esp,%ebp
  80116f:	ba 00 00 00 00       	mov    $0x0,%edx
  801174:	b9 00 00 00 d0       	mov    $0xd0000000,%ecx
  801179:	b8 00 00 00 00       	mov    $0x0,%eax
	int i;
	uintptr_t va = FILEVA;
	for (i = 0; i < MAXOPEN; i++) {
		opentab[i].o_fileid = i;
  80117e:	89 90 20 50 80 00    	mov    %edx,0x805020(%eax)
		opentab[i].o_fd = (struct Fd*) va;
  801184:	89 88 2c 50 80 00    	mov    %ecx,0x80502c(%eax)
		va += PGSIZE;
  80118a:	81 c1 00 10 00 00    	add    $0x1000,%ecx
void
serve_init(void)
{
	int i;
	uintptr_t va = FILEVA;
	for (i = 0; i < MAXOPEN; i++) {
  801190:	42                   	inc    %edx
  801191:	83 c0 10             	add    $0x10,%eax
  801194:	81 fa 00 04 00 00    	cmp    $0x400,%edx
  80119a:	75 e2                	jne    80117e <serve_init+0x12>
		opentab[i].o_fileid = i;
		opentab[i].o_fd = (struct Fd*) va;
		va += PGSIZE;
	}
}
  80119c:	c9                   	leave  
  80119d:	c3                   	ret    

0080119e <serve_sync>:
}


int
serve_sync(envid_t envid, union Fsipc *req)
{
  80119e:	55                   	push   %ebp
  80119f:	89 e5                	mov    %esp,%ebp
  8011a1:	83 ec 08             	sub    $0x8,%esp
	fs_sync();
  8011a4:	e8 1b f6 ff ff       	call   8007c4 <fs_sync>
	return 0;
}
  8011a9:	b8 00 00 00 00       	mov    $0x0,%eax
  8011ae:	c9                   	leave  
  8011af:	c3                   	ret    

008011b0 <openfile_lookup>:
}

// Look up an open file for envid.
int 
openfile_lookup(envid_t envid, uint32_t fileid, struct OpenFile **po)
{
  8011b0:	55                   	push   %ebp
  8011b1:	89 e5                	mov    %esp,%ebp
  8011b3:	57                   	push   %edi
  8011b4:	56                   	push   %esi
  8011b5:	53                   	push   %ebx
  8011b6:	83 ec 18             	sub    $0x18,%esp
  8011b9:	8b 7d 0c             	mov    0xc(%ebp),%edi
	struct OpenFile *o;

	o = &opentab[fileid % MAXOPEN];
  8011bc:	89 f8                	mov    %edi,%eax
  8011be:	25 ff 03 00 00       	and    $0x3ff,%eax
  8011c3:	89 c3                	mov    %eax,%ebx
  8011c5:	c1 e3 04             	shl    $0x4,%ebx
  8011c8:	8d b3 20 50 80 00    	lea    0x805020(%ebx),%esi
	if (pageref(o->o_fd) <= 1 || o->o_fileid != fileid)
  8011ce:	ff 76 0c             	pushl  0xc(%esi)
  8011d1:	e8 de 18 00 00       	call   802ab4 <pageref>
  8011d6:	83 c4 10             	add    $0x10,%esp
  8011d9:	83 f8 01             	cmp    $0x1,%eax
  8011dc:	7e 14                	jle    8011f2 <openfile_lookup+0x42>
  8011de:	3b bb 20 50 80 00    	cmp    0x805020(%ebx),%edi
  8011e4:	75 0c                	jne    8011f2 <openfile_lookup+0x42>
		return -E_INVAL;
	*po = o;
  8011e6:	8b 45 10             	mov    0x10(%ebp),%eax
  8011e9:	89 30                	mov    %esi,(%eax)
  8011eb:	b8 00 00 00 00       	mov    $0x0,%eax
  8011f0:	eb 05                	jmp    8011f7 <openfile_lookup+0x47>
	return 0;
  8011f2:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
}
  8011f7:	8d 65 f4             	lea    -0xc(%ebp),%esp
  8011fa:	5b                   	pop    %ebx
  8011fb:	5e                   	pop    %esi
  8011fc:	5f                   	pop    %edi
  8011fd:	c9                   	leave  
  8011fe:	c3                   	ret    

008011ff <serve_flush>:
}

// Flush all data and metadata of req->req_fileid to disk.
int
serve_flush(envid_t envid, struct Fsreq_flush *req)
{
  8011ff:	55                   	push   %ebp
  801200:	89 e5                	mov    %esp,%ebp
  801202:	83 ec 1c             	sub    $0x1c,%esp
	int r;

	if (debug)
		cprintf("serve_flush %08x %08x\n", envid, req->req_fileid);

	if ((r = openfile_lookup(envid, req->req_fileid, &o)) < 0)
  801205:	8d 45 fc             	lea    -0x4(%ebp),%eax
  801208:	50                   	push   %eax
  801209:	8b 45 0c             	mov    0xc(%ebp),%eax
  80120c:	ff 30                	pushl  (%eax)
  80120e:	ff 75 08             	pushl  0x8(%ebp)
  801211:	e8 9a ff ff ff       	call   8011b0 <openfile_lookup>
  801216:	83 c4 10             	add    $0x10,%esp
  801219:	85 c0                	test   %eax,%eax
  80121b:	78 16                	js     801233 <serve_flush+0x34>
		return r;
	file_flush(o->o_file);
  80121d:	83 ec 0c             	sub    $0xc,%esp
  801220:	8b 45 fc             	mov    -0x4(%ebp),%eax
  801223:	ff 70 04             	pushl  0x4(%eax)
  801226:	e8 e7 f6 ff ff       	call   800912 <file_flush>
  80122b:	b8 00 00 00 00       	mov    $0x0,%eax
  801230:	83 c4 10             	add    $0x10,%esp
	return 0;
}
  801233:	c9                   	leave  
  801234:	c3                   	ret    

00801235 <serve_stat>:

// Stat ipc->stat.req_fileid.  Return the file's struct Stat to the
// caller in ipc->statRet.
int
serve_stat(envid_t envid, union Fsipc *ipc)
{
  801235:	55                   	push   %ebp
  801236:	89 e5                	mov    %esp,%ebp
  801238:	53                   	push   %ebx
  801239:	83 ec 18             	sub    $0x18,%esp
  80123c:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	int r;

	if (debug)
		cprintf("serve_stat %08x %08x\n", envid, req->req_fileid);

	if ((r = openfile_lookup(envid, req->req_fileid, &o)) < 0)
  80123f:	8d 45 f8             	lea    -0x8(%ebp),%eax
  801242:	50                   	push   %eax
  801243:	ff 33                	pushl  (%ebx)
  801245:	ff 75 08             	pushl  0x8(%ebp)
  801248:	e8 63 ff ff ff       	call   8011b0 <openfile_lookup>
  80124d:	83 c4 10             	add    $0x10,%esp
  801250:	85 c0                	test   %eax,%eax
  801252:	78 3f                	js     801293 <serve_stat+0x5e>
		return r;

	strcpy(ret->ret_name, o->o_file->f_name);
  801254:	83 ec 08             	sub    $0x8,%esp
  801257:	8b 45 f8             	mov    -0x8(%ebp),%eax
  80125a:	ff 70 04             	pushl  0x4(%eax)
  80125d:	53                   	push   %ebx
  80125e:	e8 30 0e 00 00       	call   802093 <strcpy>
	ret->ret_size = o->o_file->f_size;
  801263:	8b 55 f8             	mov    -0x8(%ebp),%edx
  801266:	8b 42 04             	mov    0x4(%edx),%eax
  801269:	8b 80 80 00 00 00    	mov    0x80(%eax),%eax
  80126f:	89 83 80 00 00 00    	mov    %eax,0x80(%ebx)
	ret->ret_isdir = (o->o_file->f_type == FTYPE_DIR);
  801275:	8b 42 04             	mov    0x4(%edx),%eax
  801278:	83 c4 10             	add    $0x10,%esp
  80127b:	83 b8 84 00 00 00 01 	cmpl   $0x1,0x84(%eax)
  801282:	0f 94 c0             	sete   %al
  801285:	0f b6 c0             	movzbl %al,%eax
  801288:	89 83 84 00 00 00    	mov    %eax,0x84(%ebx)
  80128e:	b8 00 00 00 00       	mov    $0x0,%eax
	return 0;
}
  801293:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  801296:	c9                   	leave  
  801297:	c3                   	ret    

00801298 <serve_write>:
// Write req->req_n bytes from req->req_buf to req_fileid, starting at
// the current seek position, and update the seek position
// accordingly.  Extend the file if necessary.  Returns the number of
// bytes written, or < 0 on error.

int serve_write(envid_t envid, struct Fsreq_write *req) {
  801298:	55                   	push   %ebp
  801299:	89 e5                	mov    %esp,%ebp
  80129b:	53                   	push   %ebx
  80129c:	83 ec 18             	sub    $0x18,%esp
  80129f:	8b 5d 0c             	mov    0xc(%ebp),%ebx
		cprintf("serve_write %08x %08x %08x\n", envid, req->req_fileid, req->req_n);
//-------------------------------------------------------------------------------------------------
	// LAB 5: Your code here.
	struct OpenFile *o;
	int temp;
	temp = openfile_lookup(envid, req->req_fileid, &o);
  8012a2:	8d 45 f8             	lea    -0x8(%ebp),%eax
  8012a5:	50                   	push   %eax
  8012a6:	ff 33                	pushl  (%ebx)
  8012a8:	ff 75 08             	pushl  0x8(%ebp)
  8012ab:	e8 00 ff ff ff       	call   8011b0 <openfile_lookup>
  8012b0:	89 c2                	mov    %eax,%edx
	if(temp<0){
  8012b2:	83 c4 10             	add    $0x10,%esp
  8012b5:	85 c0                	test   %eax,%eax
  8012b7:	78 2a                	js     8012e3 <serve_write+0x4b>
		return temp;
	}
	temp = file_write(o->o_file, req->req_buf, req->req_n, o->o_fd->fd_offset);
  8012b9:	8b 45 f8             	mov    -0x8(%ebp),%eax
  8012bc:	8b 50 0c             	mov    0xc(%eax),%edx
  8012bf:	ff 72 04             	pushl  0x4(%edx)
  8012c2:	ff 73 04             	pushl  0x4(%ebx)
  8012c5:	8d 53 08             	lea    0x8(%ebx),%edx
  8012c8:	52                   	push   %edx
  8012c9:	ff 70 04             	pushl  0x4(%eax)
  8012cc:	e8 b1 f9 ff ff       	call   800c82 <file_write>
  8012d1:	89 c2                	mov    %eax,%edx
	if(temp<0){
  8012d3:	83 c4 10             	add    $0x10,%esp
  8012d6:	85 c0                	test   %eax,%eax
  8012d8:	78 09                	js     8012e3 <serve_write+0x4b>
		return temp;
	}
	o->o_fd->fd_offset = temp + o->o_fd->fd_offset;
  8012da:	8b 45 f8             	mov    -0x8(%ebp),%eax
  8012dd:	8b 40 0c             	mov    0xc(%eax),%eax
  8012e0:	01 50 04             	add    %edx,0x4(%eax)
	return temp;
}
  8012e3:	89 d0                	mov    %edx,%eax
  8012e5:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  8012e8:	c9                   	leave  
  8012e9:	c3                   	ret    

008012ea <serve_read>:

// Read at most ipc->read.req_n bytes from the current seek position
// in ipc->read.req_fileid.  Return the bytes read from the file to
// the caller in ipc->readRet, then update the seek position.  Returns
// the number of bytes successfully read, or < 0 on error.
int serve_read(envid_t envid, union Fsipc *ipc) {
  8012ea:	55                   	push   %ebp
  8012eb:	89 e5                	mov    %esp,%ebp
  8012ed:	53                   	push   %ebx
  8012ee:	83 ec 18             	sub    $0x18,%esp
  8012f1:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	
//---------------------------------------------------------------------------------------------
	// Lab 5: Your code here:
	struct OpenFile * o;
	int temp;
	temp = openfile_lookup(envid, req->req_fileid, &o);
  8012f4:	8d 45 f8             	lea    -0x8(%ebp),%eax
  8012f7:	50                   	push   %eax
  8012f8:	ff 33                	pushl  (%ebx)
  8012fa:	ff 75 08             	pushl  0x8(%ebp)
  8012fd:	e8 ae fe ff ff       	call   8011b0 <openfile_lookup>
  801302:	89 c2                	mov    %eax,%edx
	if(temp<0){
  801304:	83 c4 10             	add    $0x10,%esp
  801307:	85 c0                	test   %eax,%eax
  801309:	78 27                	js     801332 <serve_read+0x48>
		return temp;
	}
	
	temp = file_read(o->o_file, ret->ret_buf, req->req_n, o->o_fd->fd_offset);	
  80130b:	8b 55 f8             	mov    -0x8(%ebp),%edx
  80130e:	8b 42 0c             	mov    0xc(%edx),%eax
  801311:	ff 70 04             	pushl  0x4(%eax)
  801314:	ff 73 04             	pushl  0x4(%ebx)
  801317:	53                   	push   %ebx
  801318:	ff 72 04             	pushl  0x4(%edx)
  80131b:	e8 e5 f6 ff ff       	call   800a05 <file_read>
  801320:	89 c2                	mov    %eax,%edx
	if(temp<0){
  801322:	83 c4 10             	add    $0x10,%esp
  801325:	85 c0                	test   %eax,%eax
  801327:	78 09                	js     801332 <serve_read+0x48>
		return temp;
	}

	o->o_fd->fd_offset = temp + o->o_fd->fd_offset;
  801329:	8b 45 f8             	mov    -0x8(%ebp),%eax
  80132c:	8b 40 0c             	mov    0xc(%eax),%eax
  80132f:	01 50 04             	add    %edx,0x4(%eax)
	return temp;
}
  801332:	89 d0                	mov    %edx,%eax
  801334:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  801337:	c9                   	leave  
  801338:	c3                   	ret    

00801339 <serve_set_size>:

// Set the size of req->req_fileid to req->req_size bytes, truncating
// or extending the file as necessary.
int
serve_set_size(envid_t envid, struct Fsreq_set_size *req)
{
  801339:	55                   	push   %ebp
  80133a:	89 e5                	mov    %esp,%ebp
  80133c:	53                   	push   %ebx
  80133d:	83 ec 18             	sub    $0x18,%esp
  801340:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	// Every file system IPC call has the same general structure.
	// Here's how it goes.

	// First, use openfile_lookup to find the relevant open file.
	// On failure, return the error code to the client with ipc_send.
	if ((r = openfile_lookup(envid, req->req_fileid, &o)) < 0)
  801343:	8d 45 f8             	lea    -0x8(%ebp),%eax
  801346:	50                   	push   %eax
  801347:	ff 33                	pushl  (%ebx)
  801349:	ff 75 08             	pushl  0x8(%ebp)
  80134c:	e8 5f fe ff ff       	call   8011b0 <openfile_lookup>
  801351:	83 c4 10             	add    $0x10,%esp
  801354:	85 c0                	test   %eax,%eax
  801356:	78 14                	js     80136c <serve_set_size+0x33>
		return r;

	// Second, call the relevant file system function (from fs/fs.c).
	// On failure, return the error code to the client.
	return file_set_size(o->o_file, req->req_size);
  801358:	83 ec 08             	sub    $0x8,%esp
  80135b:	ff 73 04             	pushl  0x4(%ebx)
  80135e:	8b 45 f8             	mov    -0x8(%ebp),%eax
  801361:	ff 70 04             	pushl  0x4(%eax)
  801364:	e8 3a f8 ff ff       	call   800ba3 <file_set_size>
  801369:	83 c4 10             	add    $0x10,%esp
}
  80136c:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  80136f:	c9                   	leave  
  801370:	c3                   	ret    

00801371 <openfile_alloc>:
}

// Allocate an open file.
int
openfile_alloc(struct OpenFile **o)
{
  801371:	55                   	push   %ebp
  801372:	89 e5                	mov    %esp,%ebp
  801374:	56                   	push   %esi
  801375:	53                   	push   %ebx
  801376:	8b 75 08             	mov    0x8(%ebp),%esi
  801379:	bb 00 00 00 00       	mov    $0x0,%ebx
	int i, r;

	// Find an available open-file table entry
	for (i = 0; i < MAXOPEN; i++) {
		switch (pageref(opentab[i].o_fd)) {
  80137e:	83 ec 0c             	sub    $0xc,%esp
  801381:	89 d8                	mov    %ebx,%eax
  801383:	c1 e0 04             	shl    $0x4,%eax
  801386:	ff b0 2c 50 80 00    	pushl  0x80502c(%eax)
  80138c:	e8 23 17 00 00       	call   802ab4 <pageref>
  801391:	83 c4 10             	add    $0x10,%esp
  801394:	85 c0                	test   %eax,%eax
  801396:	74 07                	je     80139f <openfile_alloc+0x2e>
  801398:	83 f8 01             	cmp    $0x1,%eax
  80139b:	75 55                	jne    8013f2 <openfile_alloc+0x81>
  80139d:	eb 1e                	jmp    8013bd <openfile_alloc+0x4c>
		case 0:
			if ((r = sys_page_alloc(0, opentab[i].o_fd, PTE_P|PTE_U|PTE_W)) < 0)
  80139f:	83 ec 04             	sub    $0x4,%esp
  8013a2:	6a 07                	push   $0x7
  8013a4:	89 d8                	mov    %ebx,%eax
  8013a6:	c1 e0 04             	shl    $0x4,%eax
  8013a9:	ff b0 2c 50 80 00    	pushl  0x80502c(%eax)
  8013af:	6a 00                	push   $0x0
  8013b1:	e8 f3 11 00 00       	call   8025a9 <sys_page_alloc>
  8013b6:	83 c4 10             	add    $0x10,%esp
  8013b9:	85 c0                	test   %eax,%eax
  8013bb:	78 43                	js     801400 <openfile_alloc+0x8f>
				return r;
			/* fall through */
		case 1:
			opentab[i].o_fileid += MAXOPEN;
  8013bd:	89 d8                	mov    %ebx,%eax
  8013bf:	c1 e0 04             	shl    $0x4,%eax
  8013c2:	81 80 20 50 80 00 00 	addl   $0x400,0x805020(%eax)
  8013c9:	04 00 00 
			*o = &opentab[i];
  8013cc:	8d 90 20 50 80 00    	lea    0x805020(%eax),%edx
  8013d2:	89 16                	mov    %edx,(%esi)
			memset(opentab[i].o_fd, 0, PGSIZE);
  8013d4:	83 ec 04             	sub    $0x4,%esp
  8013d7:	68 00 10 00 00       	push   $0x1000
  8013dc:	6a 00                	push   $0x0
  8013de:	ff b0 2c 50 80 00    	pushl  0x80502c(%eax)
  8013e4:	e8 c7 0d 00 00       	call   8021b0 <memset>
			return (*o)->o_fileid;
  8013e9:	8b 06                	mov    (%esi),%eax
  8013eb:	8b 00                	mov    (%eax),%eax
  8013ed:	83 c4 10             	add    $0x10,%esp
  8013f0:	eb 0e                	jmp    801400 <openfile_alloc+0x8f>
openfile_alloc(struct OpenFile **o)
{
	int i, r;

	// Find an available open-file table entry
	for (i = 0; i < MAXOPEN; i++) {
  8013f2:	43                   	inc    %ebx
  8013f3:	81 fb 00 04 00 00    	cmp    $0x400,%ebx
  8013f9:	75 83                	jne    80137e <openfile_alloc+0xd>
  8013fb:	b8 f6 ff ff ff       	mov    $0xfffffff6,%eax
			memset(opentab[i].o_fd, 0, PGSIZE);
			return (*o)->o_fileid;
		}
	}
	return -E_MAX_OPEN;
}
  801400:	8d 65 f8             	lea    -0x8(%ebp),%esp
  801403:	5b                   	pop    %ebx
  801404:	5e                   	pop    %esi
  801405:	c9                   	leave  
  801406:	c3                   	ret    

00801407 <serve_open>:
// permissions to return to the calling environment in *pg_store and
// *perm_store respectively.
int
serve_open(envid_t envid, struct Fsreq_open *req,
	   void **pg_store, int *perm_store)
{
  801407:	55                   	push   %ebp
  801408:	89 e5                	mov    %esp,%ebp
  80140a:	56                   	push   %esi
  80140b:	53                   	push   %ebx
  80140c:	81 ec 14 04 00 00    	sub    $0x414,%esp
  801412:	8b 75 0c             	mov    0xc(%ebp),%esi

	if (debug)
		cprintf("serve_open %08x %s 0x%x\n", envid, req->req_path, req->req_omode);

	// Copy in the path, making sure it's null-terminated
	memmove(path, req->req_path, MAXPATHLEN);
  801415:	68 00 04 00 00       	push   $0x400
  80141a:	56                   	push   %esi
  80141b:	8d 9d f8 fb ff ff    	lea    -0x408(%ebp),%ebx
  801421:	53                   	push   %ebx
  801422:	e8 d9 0d 00 00       	call   802200 <memmove>
	path[MAXPATHLEN-1] = 0;
  801427:	c6 45 f7 00          	movb   $0x0,-0x9(%ebp)

	// Find an open file ID
	if ((r = openfile_alloc(&o)) < 0) {
  80142b:	8d 85 f0 fb ff ff    	lea    -0x410(%ebp),%eax
  801431:	89 04 24             	mov    %eax,(%esp)
  801434:	e8 38 ff ff ff       	call   801371 <openfile_alloc>
  801439:	83 c4 10             	add    $0x10,%esp
  80143c:	85 c0                	test   %eax,%eax
  80143e:	0f 88 05 01 00 00    	js     801549 <serve_open+0x142>
		return r;
	}
	fileid = r;

	// Open the file
	if (req->req_omode & O_CREAT) {
  801444:	f6 86 01 04 00 00 01 	testb  $0x1,0x401(%esi)
  80144b:	74 2d                	je     80147a <serve_open+0x73>
		if ((r = file_create(path, &f)) < 0) {
  80144d:	83 ec 08             	sub    $0x8,%esp
  801450:	8d 85 f4 fb ff ff    	lea    -0x40c(%ebp),%eax
  801456:	50                   	push   %eax
  801457:	53                   	push   %ebx
  801458:	e8 74 fb ff ff       	call   800fd1 <file_create>
  80145d:	83 c4 10             	add    $0x10,%esp
  801460:	85 c0                	test   %eax,%eax
  801462:	79 37                	jns    80149b <serve_open+0x94>
			if (!(req->req_omode & O_EXCL) && r == -E_FILE_EXISTS)
  801464:	f6 86 01 04 00 00 04 	testb  $0x4,0x401(%esi)
  80146b:	0f 85 d8 00 00 00    	jne    801549 <serve_open+0x142>
  801471:	83 f8 f3             	cmp    $0xfffffff3,%eax
  801474:	0f 85 cf 00 00 00    	jne    801549 <serve_open+0x142>
				cprintf("file_create failed: %e", r);
			return r;
		}
	} else {
try_open:
		if ((r = file_open(path, &f)) < 0) {
  80147a:	83 ec 08             	sub    $0x8,%esp
  80147d:	8d 85 f4 fb ff ff    	lea    -0x40c(%ebp),%eax
  801483:	50                   	push   %eax
  801484:	8d 85 f8 fb ff ff    	lea    -0x408(%ebp),%eax
  80148a:	50                   	push   %eax
  80148b:	e8 27 fb ff ff       	call   800fb7 <file_open>
  801490:	83 c4 10             	add    $0x10,%esp
  801493:	85 c0                	test   %eax,%eax
  801495:	0f 88 ae 00 00 00    	js     801549 <serve_open+0x142>
			return r;
		}
	}

	// Truncate
	if (req->req_omode & O_TRUNC) {
  80149b:	f6 86 01 04 00 00 02 	testb  $0x2,0x401(%esi)
  8014a2:	74 1b                	je     8014bf <serve_open+0xb8>
		if ((r = file_set_size(f, 0)) < 0) {
  8014a4:	83 ec 08             	sub    $0x8,%esp
  8014a7:	6a 00                	push   $0x0
  8014a9:	ff b5 f4 fb ff ff    	pushl  -0x40c(%ebp)
  8014af:	e8 ef f6 ff ff       	call   800ba3 <file_set_size>
  8014b4:	83 c4 10             	add    $0x10,%esp
  8014b7:	85 c0                	test   %eax,%eax
  8014b9:	0f 88 8a 00 00 00    	js     801549 <serve_open+0x142>
			if (debug)
				cprintf("file_set_size failed: %e", r);
			return r;
		}
	}
	if ((r = file_open(path, &f)) < 0) {
  8014bf:	83 ec 08             	sub    $0x8,%esp
  8014c2:	8d 85 f4 fb ff ff    	lea    -0x40c(%ebp),%eax
  8014c8:	50                   	push   %eax
  8014c9:	8d 85 f8 fb ff ff    	lea    -0x408(%ebp),%eax
  8014cf:	50                   	push   %eax
  8014d0:	e8 e2 fa ff ff       	call   800fb7 <file_open>
  8014d5:	83 c4 10             	add    $0x10,%esp
  8014d8:	85 c0                	test   %eax,%eax
  8014da:	78 6d                	js     801549 <serve_open+0x142>
			cprintf("file_open failed: %e", r);
		return r;
	}

	// Save the file pointer
	o->o_file = f;
  8014dc:	8b 95 f4 fb ff ff    	mov    -0x40c(%ebp),%edx
  8014e2:	8b 85 f0 fb ff ff    	mov    -0x410(%ebp),%eax
  8014e8:	89 50 04             	mov    %edx,0x4(%eax)

	// Fill out the Fd structure
	o->o_fd->fd_file.id = o->o_fileid;
  8014eb:	8b 85 f0 fb ff ff    	mov    -0x410(%ebp),%eax
  8014f1:	8b 50 0c             	mov    0xc(%eax),%edx
  8014f4:	8b 00                	mov    (%eax),%eax
  8014f6:	89 42 0c             	mov    %eax,0xc(%edx)
	o->o_fd->fd_omode = req->req_omode & O_ACCMODE;
  8014f9:	8b 85 f0 fb ff ff    	mov    -0x410(%ebp),%eax
  8014ff:	8b 50 0c             	mov    0xc(%eax),%edx
  801502:	8b 86 00 04 00 00    	mov    0x400(%esi),%eax
  801508:	83 e0 03             	and    $0x3,%eax
  80150b:	89 42 08             	mov    %eax,0x8(%edx)
	o->o_fd->fd_dev_id = devfile.dev_id;
  80150e:	8b 85 f0 fb ff ff    	mov    -0x410(%ebp),%eax
  801514:	8b 50 0c             	mov    0xc(%eax),%edx
  801517:	a1 68 90 80 00       	mov    0x809068,%eax
  80151c:	89 02                	mov    %eax,(%edx)
	o->o_mode = req->req_omode;
  80151e:	8b 96 00 04 00 00    	mov    0x400(%esi),%edx
  801524:	8b 85 f0 fb ff ff    	mov    -0x410(%ebp),%eax
  80152a:	89 50 08             	mov    %edx,0x8(%eax)
	if (debug)
		cprintf("sending success, page %08x\n", (uintptr_t) o->o_fd);

	// Share the FD page with the caller by setting *pg_store,
	// store its permission in *perm_store
	*pg_store = o->o_fd;
  80152d:	8b 85 f0 fb ff ff    	mov    -0x410(%ebp),%eax
  801533:	8b 50 0c             	mov    0xc(%eax),%edx
  801536:	8b 45 10             	mov    0x10(%ebp),%eax
  801539:	89 10                	mov    %edx,(%eax)
	*perm_store = PTE_P|PTE_U|PTE_W|PTE_SHARE;
  80153b:	8b 45 14             	mov    0x14(%ebp),%eax
  80153e:	c7 00 07 04 00 00    	movl   $0x407,(%eax)
  801544:	b8 00 00 00 00       	mov    $0x0,%eax

	return 0;
}
  801549:	8d 65 f8             	lea    -0x8(%ebp),%esp
  80154c:	5b                   	pop    %ebx
  80154d:	5e                   	pop    %esi
  80154e:	c9                   	leave  
  80154f:	c3                   	ret    

00801550 <serve>:
	[FSREQ_SYNC] =		serve_sync
};

void
serve(void)
{
  801550:	55                   	push   %ebp
  801551:	89 e5                	mov    %esp,%ebp
  801553:	53                   	push   %ebx
  801554:	83 ec 14             	sub    $0x14,%esp
  801557:	8d 5d f8             	lea    -0x8(%ebp),%ebx
	uint32_t req, whom;
	int perm, r;
	void *pg;

	while (1) {
		perm = 0;
  80155a:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
		req = ipc_recv((int32_t *) &whom, fsreq, &perm);
  801561:	83 ec 04             	sub    $0x4,%esp
  801564:	8d 45 f4             	lea    -0xc(%ebp),%eax
  801567:	50                   	push   %eax
  801568:	ff 35 20 90 80 00    	pushl  0x809020
  80156e:	53                   	push   %ebx
  80156f:	e8 3a 12 00 00       	call   8027ae <ipc_recv>
		if (debug)
			cprintf("fs req %d from %08x [page %08x: %s]\n",
				req, whom, uvpt[PGNUM(fsreq)], fsreq);

		// All requests must contain an argument page
		if (!(perm & PTE_P)) {
  801574:	83 c4 10             	add    $0x10,%esp
  801577:	f6 45 f4 01          	testb  $0x1,-0xc(%ebp)
  80157b:	75 15                	jne    801592 <serve+0x42>
			cprintf("Invalid request from %08x: no argument page\n",
  80157d:	83 ec 08             	sub    $0x8,%esp
  801580:	ff 75 f8             	pushl  -0x8(%ebp)
  801583:	68 e8 3a 80 00       	push   $0x803ae8
  801588:	e8 b4 05 00 00       	call   801b41 <cprintf>
				whom);
			continue; // just leave it hanging...
  80158d:	83 c4 10             	add    $0x10,%esp
  801590:	eb c8                	jmp    80155a <serve+0xa>
		}

		pg = NULL;
  801592:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
		if (req == FSREQ_OPEN) {
  801599:	83 f8 01             	cmp    $0x1,%eax
  80159c:	75 1b                	jne    8015b9 <serve+0x69>
			r = serve_open(whom, (struct Fsreq_open*)fsreq, &pg, &perm);
  80159e:	8d 45 f4             	lea    -0xc(%ebp),%eax
  8015a1:	50                   	push   %eax
  8015a2:	8d 45 f0             	lea    -0x10(%ebp),%eax
  8015a5:	50                   	push   %eax
  8015a6:	ff 35 20 90 80 00    	pushl  0x809020
  8015ac:	ff 75 f8             	pushl  -0x8(%ebp)
  8015af:	e8 53 fe ff ff       	call   801407 <serve_open>
  8015b4:	83 c4 10             	add    $0x10,%esp
  8015b7:	eb 3c                	jmp    8015f5 <serve+0xa5>
		} else if (req < ARRAY_SIZE(handlers) && handlers[req]) {
  8015b9:	83 f8 08             	cmp    $0x8,%eax
  8015bc:	77 1e                	ja     8015dc <serve+0x8c>
  8015be:	8b 14 85 40 90 80 00 	mov    0x809040(,%eax,4),%edx
  8015c5:	85 d2                	test   %edx,%edx
  8015c7:	74 13                	je     8015dc <serve+0x8c>
			r = handlers[req](whom, fsreq);
  8015c9:	83 ec 08             	sub    $0x8,%esp
  8015cc:	ff 35 20 90 80 00    	pushl  0x809020
  8015d2:	ff 75 f8             	pushl  -0x8(%ebp)
  8015d5:	ff d2                	call   *%edx
		}

		pg = NULL;
		if (req == FSREQ_OPEN) {
			r = serve_open(whom, (struct Fsreq_open*)fsreq, &pg, &perm);
		} else if (req < ARRAY_SIZE(handlers) && handlers[req]) {
  8015d7:	83 c4 10             	add    $0x10,%esp
  8015da:	eb 19                	jmp    8015f5 <serve+0xa5>
			r = handlers[req](whom, fsreq);
		} else {
			cprintf("Invalid request code %d from %08x\n", req, whom);
  8015dc:	83 ec 04             	sub    $0x4,%esp
  8015df:	ff 75 f8             	pushl  -0x8(%ebp)
  8015e2:	50                   	push   %eax
  8015e3:	68 18 3b 80 00       	push   $0x803b18
  8015e8:	e8 54 05 00 00       	call   801b41 <cprintf>
  8015ed:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  8015f2:	83 c4 10             	add    $0x10,%esp
			r = -E_INVAL;
		}
		ipc_send(whom, r, pg, perm);
  8015f5:	ff 75 f4             	pushl  -0xc(%ebp)
  8015f8:	ff 75 f0             	pushl  -0x10(%ebp)
  8015fb:	50                   	push   %eax
  8015fc:	ff 75 f8             	pushl  -0x8(%ebp)
  8015ff:	e8 55 11 00 00       	call   802759 <ipc_send>
		sys_page_unmap(0, fsreq);
  801604:	83 c4 08             	add    $0x8,%esp
  801607:	ff 35 20 90 80 00    	pushl  0x809020
  80160d:	6a 00                	push   $0x0
  80160f:	e8 11 0f 00 00       	call   802525 <sys_page_unmap>
  801614:	83 c4 10             	add    $0x10,%esp
  801617:	e9 3e ff ff ff       	jmp    80155a <serve+0xa>

0080161c <umain>:
	}
}

void
umain(int argc, char **argv)
{
  80161c:	55                   	push   %ebp
  80161d:	89 e5                	mov    %esp,%ebp
  80161f:	83 ec 14             	sub    $0x14,%esp
	static_assert(sizeof(struct File) == 256);
	binaryname = "fs";
  801622:	c7 05 64 90 80 00 3b 	movl   $0x803b3b,0x809064
  801629:	3b 80 00 
	cprintf("FS is running\n");
  80162c:	68 3e 3b 80 00       	push   $0x803b3e
  801631:	e8 0b 05 00 00       	call   801b41 <cprintf>
}

static inline void
outw(int port, uint16_t data)
{
	asm volatile("outw %0,%w1" : : "a" (data), "d" (port));
  801636:	b8 00 8a ff ff       	mov    $0xffff8a00,%eax
  80163b:	ba 00 8a 00 00       	mov    $0x8a00,%edx
  801640:	66 ef                	out    %ax,(%dx)

	// Check that we are able to do I/O
	outw(0x8A00, 0x8A00);
	cprintf("FS can do I/O\n");
  801642:	c7 04 24 4d 3b 80 00 	movl   $0x803b4d,(%esp)
  801649:	e8 f3 04 00 00       	call   801b41 <cprintf>

	serve_init();
  80164e:	e8 19 fb ff ff       	call   80116c <serve_init>
	fs_init();
  801653:	e8 b2 fa ff ff       	call   80110a <fs_init>
        fs_test();
  801658:	e8 0b 00 00 00       	call   801668 <fs_test>
	serve();
  80165d:	e8 ee fe ff ff       	call   801550 <serve>
  801662:	83 c4 10             	add    $0x10,%esp
}
  801665:	c9                   	leave  
  801666:	c3                   	ret    
	...

00801668 <fs_test>:

static char *msg = "This is the NEW message of the day!\n\n";

void
fs_test(void)
{
  801668:	55                   	push   %ebp
  801669:	89 e5                	mov    %esp,%ebp
  80166b:	56                   	push   %esi
  80166c:	53                   	push   %ebx
  80166d:	83 ec 14             	sub    $0x14,%esp
	int r;
	char *blk;
	uint32_t *bits;

	// back up bitmap
	if ((r = sys_page_alloc(0, (void*) PGSIZE, PTE_P|PTE_U|PTE_W)) < 0)
  801670:	6a 07                	push   $0x7
  801672:	68 00 10 00 00       	push   $0x1000
  801677:	6a 00                	push   $0x0
  801679:	e8 2b 0f 00 00       	call   8025a9 <sys_page_alloc>
  80167e:	83 c4 10             	add    $0x10,%esp
  801681:	85 c0                	test   %eax,%eax
  801683:	79 12                	jns    801697 <fs_test+0x2f>
		panic("sys_page_alloc: %e", r);
  801685:	50                   	push   %eax
  801686:	68 5c 3b 80 00       	push   $0x803b5c
  80168b:	6a 12                	push   $0x12
  80168d:	68 6f 3b 80 00       	push   $0x803b6f
  801692:	e8 09 04 00 00       	call   801aa0 <_panic>
	bits = (uint32_t*) PGSIZE;
	memmove(bits, bitmap, PGSIZE);
  801697:	83 ec 04             	sub    $0x4,%esp
  80169a:	68 00 10 00 00       	push   $0x1000
  80169f:	ff 35 04 a0 80 00    	pushl  0x80a004
  8016a5:	68 00 10 00 00       	push   $0x1000
  8016aa:	e8 51 0b 00 00       	call   802200 <memmove>
	// allocate block
	if ((r = alloc_block()) < 0)
  8016af:	e8 44 f1 ff ff       	call   8007f8 <alloc_block>
  8016b4:	89 c2                	mov    %eax,%edx
  8016b6:	83 c4 10             	add    $0x10,%esp
  8016b9:	85 c0                	test   %eax,%eax
  8016bb:	79 12                	jns    8016cf <fs_test+0x67>
		panic("alloc_block: %e", r);
  8016bd:	50                   	push   %eax
  8016be:	68 79 3b 80 00       	push   $0x803b79
  8016c3:	6a 17                	push   $0x17
  8016c5:	68 6f 3b 80 00       	push   $0x803b6f
  8016ca:	e8 d1 03 00 00       	call   801aa0 <_panic>
	// check that block was free
	assert(bits[r/32] & (1 << (r%32)));
  8016cf:	85 d2                	test   %edx,%edx
  8016d1:	79 03                	jns    8016d6 <fs_test+0x6e>
  8016d3:	8d 42 1f             	lea    0x1f(%edx),%eax
  8016d6:	c1 f8 05             	sar    $0x5,%eax
  8016d9:	8d 1c 85 00 00 00 00 	lea    0x0(,%eax,4),%ebx
  8016e0:	8b b3 00 10 00 00    	mov    0x1000(%ebx),%esi
  8016e6:	89 d1                	mov    %edx,%ecx
  8016e8:	81 e1 1f 00 00 80    	and    $0x8000001f,%ecx
  8016ee:	79 05                	jns    8016f5 <fs_test+0x8d>
  8016f0:	49                   	dec    %ecx
  8016f1:	83 c9 e0             	or     $0xffffffe0,%ecx
  8016f4:	41                   	inc    %ecx
  8016f5:	b8 01 00 00 00       	mov    $0x1,%eax
  8016fa:	89 c2                	mov    %eax,%edx
  8016fc:	d3 e2                	shl    %cl,%edx
  8016fe:	85 d6                	test   %edx,%esi
  801700:	75 16                	jne    801718 <fs_test+0xb0>
  801702:	68 89 3b 80 00       	push   $0x803b89
  801707:	68 3d 38 80 00       	push   $0x80383d
  80170c:	6a 19                	push   $0x19
  80170e:	68 6f 3b 80 00       	push   $0x803b6f
  801713:	e8 88 03 00 00       	call   801aa0 <_panic>
	// and is not free any more
	assert(!(bitmap[r/32] & (1 << (r%32))));
  801718:	89 d8                	mov    %ebx,%eax
  80171a:	03 05 04 a0 80 00    	add    0x80a004,%eax
  801720:	85 10                	test   %edx,(%eax)
  801722:	74 16                	je     80173a <fs_test+0xd2>
  801724:	68 04 3d 80 00       	push   $0x803d04
  801729:	68 3d 38 80 00       	push   $0x80383d
  80172e:	6a 1b                	push   $0x1b
  801730:	68 6f 3b 80 00       	push   $0x803b6f
  801735:	e8 66 03 00 00       	call   801aa0 <_panic>
	cprintf("alloc_block is good\n");
  80173a:	83 ec 0c             	sub    $0xc,%esp
  80173d:	68 a4 3b 80 00       	push   $0x803ba4
  801742:	e8 fa 03 00 00       	call   801b41 <cprintf>

	if ((r = file_open("/not-found", &f)) < 0 && r != -E_NOT_FOUND)
  801747:	83 c4 08             	add    $0x8,%esp
  80174a:	8d 45 f4             	lea    -0xc(%ebp),%eax
  80174d:	50                   	push   %eax
  80174e:	68 b9 3b 80 00       	push   $0x803bb9
  801753:	e8 5f f8 ff ff       	call   800fb7 <file_open>
  801758:	83 c4 10             	add    $0x10,%esp
  80175b:	85 c0                	test   %eax,%eax
  80175d:	79 17                	jns    801776 <fs_test+0x10e>
  80175f:	83 f8 f5             	cmp    $0xfffffff5,%eax
  801762:	74 2a                	je     80178e <fs_test+0x126>
		panic("file_open /not-found: %e", r);
  801764:	50                   	push   %eax
  801765:	68 c4 3b 80 00       	push   $0x803bc4
  80176a:	6a 1f                	push   $0x1f
  80176c:	68 6f 3b 80 00       	push   $0x803b6f
  801771:	e8 2a 03 00 00       	call   801aa0 <_panic>
	else if (r == 0)
  801776:	85 c0                	test   %eax,%eax
  801778:	75 14                	jne    80178e <fs_test+0x126>
		panic("file_open /not-found succeeded!");
  80177a:	83 ec 04             	sub    $0x4,%esp
  80177d:	68 24 3d 80 00       	push   $0x803d24
  801782:	6a 21                	push   $0x21
  801784:	68 6f 3b 80 00       	push   $0x803b6f
  801789:	e8 12 03 00 00       	call   801aa0 <_panic>
	if ((r = file_open("/newmotd", &f)) < 0)
  80178e:	83 ec 08             	sub    $0x8,%esp
  801791:	8d 45 f4             	lea    -0xc(%ebp),%eax
  801794:	50                   	push   %eax
  801795:	68 dd 3b 80 00       	push   $0x803bdd
  80179a:	e8 18 f8 ff ff       	call   800fb7 <file_open>
  80179f:	83 c4 10             	add    $0x10,%esp
  8017a2:	85 c0                	test   %eax,%eax
  8017a4:	79 12                	jns    8017b8 <fs_test+0x150>
		panic("file_open /newmotd: %e", r);
  8017a6:	50                   	push   %eax
  8017a7:	68 e6 3b 80 00       	push   $0x803be6
  8017ac:	6a 23                	push   $0x23
  8017ae:	68 6f 3b 80 00       	push   $0x803b6f
  8017b3:	e8 e8 02 00 00       	call   801aa0 <_panic>
	cprintf("file_open is good\n");
  8017b8:	83 ec 0c             	sub    $0xc,%esp
  8017bb:	68 fd 3b 80 00       	push   $0x803bfd
  8017c0:	e8 7c 03 00 00       	call   801b41 <cprintf>

	if ((r = file_get_block(f, 0, &blk)) < 0)
  8017c5:	83 c4 0c             	add    $0xc,%esp
  8017c8:	8d 45 f0             	lea    -0x10(%ebp),%eax
  8017cb:	50                   	push   %eax
  8017cc:	6a 00                	push   $0x0
  8017ce:	ff 75 f4             	pushl  -0xc(%ebp)
  8017d1:	e8 d2 f1 ff ff       	call   8009a8 <file_get_block>
  8017d6:	83 c4 10             	add    $0x10,%esp
  8017d9:	85 c0                	test   %eax,%eax
  8017db:	79 12                	jns    8017ef <fs_test+0x187>
		panic("file_get_block: %e", r);
  8017dd:	50                   	push   %eax
  8017de:	68 10 3c 80 00       	push   $0x803c10
  8017e3:	6a 27                	push   $0x27
  8017e5:	68 6f 3b 80 00       	push   $0x803b6f
  8017ea:	e8 b1 02 00 00       	call   801aa0 <_panic>
	if (strcmp(blk, msg) != 0)
  8017ef:	8b 1d 90 3d 80 00    	mov    0x803d90,%ebx
  8017f5:	83 ec 08             	sub    $0x8,%esp
  8017f8:	53                   	push   %ebx
  8017f9:	ff 75 f0             	pushl  -0x10(%ebp)
  8017fc:	e8 25 09 00 00       	call   802126 <strcmp>
  801801:	83 c4 10             	add    $0x10,%esp
  801804:	85 c0                	test   %eax,%eax
  801806:	74 14                	je     80181c <fs_test+0x1b4>
		panic("file_get_block returned wrong data");
  801808:	83 ec 04             	sub    $0x4,%esp
  80180b:	68 44 3d 80 00       	push   $0x803d44
  801810:	6a 29                	push   $0x29
  801812:	68 6f 3b 80 00       	push   $0x803b6f
  801817:	e8 84 02 00 00       	call   801aa0 <_panic>
	cprintf("file_get_block is good\n");
  80181c:	83 ec 0c             	sub    $0xc,%esp
  80181f:	68 23 3c 80 00       	push   $0x803c23
  801824:	e8 18 03 00 00       	call   801b41 <cprintf>

	*(volatile char*)blk = *(volatile char*)blk;
  801829:	8b 55 f0             	mov    -0x10(%ebp),%edx
  80182c:	8a 02                	mov    (%edx),%al
  80182e:	88 02                	mov    %al,(%edx)
	assert((uvpt[PGNUM(blk)] & PTE_D));
  801830:	8b 45 f0             	mov    -0x10(%ebp),%eax
  801833:	c1 e8 0c             	shr    $0xc,%eax
  801836:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  80183d:	83 c4 10             	add    $0x10,%esp
  801840:	a8 40                	test   $0x40,%al
  801842:	75 16                	jne    80185a <fs_test+0x1f2>
  801844:	68 3c 3c 80 00       	push   $0x803c3c
  801849:	68 3d 38 80 00       	push   $0x80383d
  80184e:	6a 2d                	push   $0x2d
  801850:	68 6f 3b 80 00       	push   $0x803b6f
  801855:	e8 46 02 00 00       	call   801aa0 <_panic>
	file_flush(f);
  80185a:	83 ec 0c             	sub    $0xc,%esp
  80185d:	ff 75 f4             	pushl  -0xc(%ebp)
  801860:	e8 ad f0 ff ff       	call   800912 <file_flush>
	assert(!(uvpt[PGNUM(blk)] & PTE_D));
  801865:	8b 45 f0             	mov    -0x10(%ebp),%eax
  801868:	c1 e8 0c             	shr    $0xc,%eax
  80186b:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  801872:	83 c4 10             	add    $0x10,%esp
  801875:	a8 40                	test   $0x40,%al
  801877:	74 16                	je     80188f <fs_test+0x227>
  801879:	68 3b 3c 80 00       	push   $0x803c3b
  80187e:	68 3d 38 80 00       	push   $0x80383d
  801883:	6a 2f                	push   $0x2f
  801885:	68 6f 3b 80 00       	push   $0x803b6f
  80188a:	e8 11 02 00 00       	call   801aa0 <_panic>
	cprintf("file_flush is good\n");
  80188f:	83 ec 0c             	sub    $0xc,%esp
  801892:	68 57 3c 80 00       	push   $0x803c57
  801897:	e8 a5 02 00 00       	call   801b41 <cprintf>

	if ((r = file_set_size(f, 0)) < 0)
  80189c:	83 c4 08             	add    $0x8,%esp
  80189f:	6a 00                	push   $0x0
  8018a1:	ff 75 f4             	pushl  -0xc(%ebp)
  8018a4:	e8 fa f2 ff ff       	call   800ba3 <file_set_size>
  8018a9:	83 c4 10             	add    $0x10,%esp
  8018ac:	85 c0                	test   %eax,%eax
  8018ae:	79 12                	jns    8018c2 <fs_test+0x25a>
		panic("file_set_size: %e", r);
  8018b0:	50                   	push   %eax
  8018b1:	68 6b 3c 80 00       	push   $0x803c6b
  8018b6:	6a 33                	push   $0x33
  8018b8:	68 6f 3b 80 00       	push   $0x803b6f
  8018bd:	e8 de 01 00 00       	call   801aa0 <_panic>
	assert(f->f_direct[0] == 0);
  8018c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
  8018c5:	83 b8 88 00 00 00 00 	cmpl   $0x0,0x88(%eax)
  8018cc:	74 16                	je     8018e4 <fs_test+0x27c>
  8018ce:	68 7d 3c 80 00       	push   $0x803c7d
  8018d3:	68 3d 38 80 00       	push   $0x80383d
  8018d8:	6a 34                	push   $0x34
  8018da:	68 6f 3b 80 00       	push   $0x803b6f
  8018df:	e8 bc 01 00 00       	call   801aa0 <_panic>
	assert(!(uvpt[PGNUM(f)] & PTE_D));
  8018e4:	c1 e8 0c             	shr    $0xc,%eax
  8018e7:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  8018ee:	a8 40                	test   $0x40,%al
  8018f0:	74 16                	je     801908 <fs_test+0x2a0>
  8018f2:	68 91 3c 80 00       	push   $0x803c91
  8018f7:	68 3d 38 80 00       	push   $0x80383d
  8018fc:	6a 35                	push   $0x35
  8018fe:	68 6f 3b 80 00       	push   $0x803b6f
  801903:	e8 98 01 00 00       	call   801aa0 <_panic>
	cprintf("file_truncate is good\n");
  801908:	83 ec 0c             	sub    $0xc,%esp
  80190b:	68 ab 3c 80 00       	push   $0x803cab
  801910:	e8 2c 02 00 00       	call   801b41 <cprintf>

	if ((r = file_set_size(f, strlen(msg))) < 0)
  801915:	89 1c 24             	mov    %ebx,(%esp)
  801918:	e8 43 07 00 00       	call   802060 <strlen>
  80191d:	83 c4 08             	add    $0x8,%esp
  801920:	50                   	push   %eax
  801921:	ff 75 f4             	pushl  -0xc(%ebp)
  801924:	e8 7a f2 ff ff       	call   800ba3 <file_set_size>
  801929:	83 c4 10             	add    $0x10,%esp
  80192c:	85 c0                	test   %eax,%eax
  80192e:	79 12                	jns    801942 <fs_test+0x2da>
		panic("file_set_size 2: %e", r);
  801930:	50                   	push   %eax
  801931:	68 c2 3c 80 00       	push   $0x803cc2
  801936:	6a 39                	push   $0x39
  801938:	68 6f 3b 80 00       	push   $0x803b6f
  80193d:	e8 5e 01 00 00       	call   801aa0 <_panic>
	assert(!(uvpt[PGNUM(f)] & PTE_D));
  801942:	8b 55 f4             	mov    -0xc(%ebp),%edx
  801945:	89 d0                	mov    %edx,%eax
  801947:	c1 e8 0c             	shr    $0xc,%eax
  80194a:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  801951:	a8 40                	test   $0x40,%al
  801953:	74 16                	je     80196b <fs_test+0x303>
  801955:	68 91 3c 80 00       	push   $0x803c91
  80195a:	68 3d 38 80 00       	push   $0x80383d
  80195f:	6a 3a                	push   $0x3a
  801961:	68 6f 3b 80 00       	push   $0x803b6f
  801966:	e8 35 01 00 00       	call   801aa0 <_panic>
	if ((r = file_get_block(f, 0, &blk)) < 0)
  80196b:	83 ec 04             	sub    $0x4,%esp
  80196e:	8d 45 f0             	lea    -0x10(%ebp),%eax
  801971:	50                   	push   %eax
  801972:	6a 00                	push   $0x0
  801974:	52                   	push   %edx
  801975:	e8 2e f0 ff ff       	call   8009a8 <file_get_block>
  80197a:	83 c4 10             	add    $0x10,%esp
  80197d:	85 c0                	test   %eax,%eax
  80197f:	79 12                	jns    801993 <fs_test+0x32b>
		panic("file_get_block 2: %e", r);
  801981:	50                   	push   %eax
  801982:	68 d6 3c 80 00       	push   $0x803cd6
  801987:	6a 3c                	push   $0x3c
  801989:	68 6f 3b 80 00       	push   $0x803b6f
  80198e:	e8 0d 01 00 00       	call   801aa0 <_panic>
	strcpy(blk, msg);
  801993:	83 ec 08             	sub    $0x8,%esp
  801996:	53                   	push   %ebx
  801997:	ff 75 f0             	pushl  -0x10(%ebp)
  80199a:	e8 f4 06 00 00       	call   802093 <strcpy>
	assert((uvpt[PGNUM(blk)] & PTE_D));
  80199f:	8b 45 f0             	mov    -0x10(%ebp),%eax
  8019a2:	c1 e8 0c             	shr    $0xc,%eax
  8019a5:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  8019ac:	83 c4 10             	add    $0x10,%esp
  8019af:	a8 40                	test   $0x40,%al
  8019b1:	75 16                	jne    8019c9 <fs_test+0x361>
  8019b3:	68 3c 3c 80 00       	push   $0x803c3c
  8019b8:	68 3d 38 80 00       	push   $0x80383d
  8019bd:	6a 3e                	push   $0x3e
  8019bf:	68 6f 3b 80 00       	push   $0x803b6f
  8019c4:	e8 d7 00 00 00       	call   801aa0 <_panic>
	file_flush(f);
  8019c9:	83 ec 0c             	sub    $0xc,%esp
  8019cc:	ff 75 f4             	pushl  -0xc(%ebp)
  8019cf:	e8 3e ef ff ff       	call   800912 <file_flush>
	assert(!(uvpt[PGNUM(blk)] & PTE_D));
  8019d4:	8b 45 f0             	mov    -0x10(%ebp),%eax
  8019d7:	c1 e8 0c             	shr    $0xc,%eax
  8019da:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  8019e1:	83 c4 10             	add    $0x10,%esp
  8019e4:	a8 40                	test   $0x40,%al
  8019e6:	74 16                	je     8019fe <fs_test+0x396>
  8019e8:	68 3b 3c 80 00       	push   $0x803c3b
  8019ed:	68 3d 38 80 00       	push   $0x80383d
  8019f2:	6a 40                	push   $0x40
  8019f4:	68 6f 3b 80 00       	push   $0x803b6f
  8019f9:	e8 a2 00 00 00       	call   801aa0 <_panic>
	assert(!(uvpt[PGNUM(f)] & PTE_D));
  8019fe:	8b 45 f4             	mov    -0xc(%ebp),%eax
  801a01:	c1 e8 0c             	shr    $0xc,%eax
  801a04:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  801a0b:	a8 40                	test   $0x40,%al
  801a0d:	74 16                	je     801a25 <fs_test+0x3bd>
  801a0f:	68 91 3c 80 00       	push   $0x803c91
  801a14:	68 3d 38 80 00       	push   $0x80383d
  801a19:	6a 41                	push   $0x41
  801a1b:	68 6f 3b 80 00       	push   $0x803b6f
  801a20:	e8 7b 00 00 00       	call   801aa0 <_panic>
	cprintf("file rewrite is good\n");
  801a25:	83 ec 0c             	sub    $0xc,%esp
  801a28:	68 eb 3c 80 00       	push   $0x803ceb
  801a2d:	e8 0f 01 00 00       	call   801b41 <cprintf>
  801a32:	83 c4 10             	add    $0x10,%esp
}
  801a35:	8d 65 f8             	lea    -0x8(%ebp),%esp
  801a38:	5b                   	pop    %ebx
  801a39:	5e                   	pop    %esi
  801a3a:	c9                   	leave  
  801a3b:	c3                   	ret    

00801a3c <libmain>:
const volatile struct Env *thisenv;
const char *binaryname = "<unknown>";

void
libmain(int argc, char **argv)
{
  801a3c:	55                   	push   %ebp
  801a3d:	89 e5                	mov    %esp,%ebp
  801a3f:	56                   	push   %esi
  801a40:	53                   	push   %ebx
  801a41:	8b 75 08             	mov    0x8(%ebp),%esi
  801a44:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	// set thisenv to point at our Env structure in envs[].
	// LAB 3: Your code here.
	envid_t envid = sys_getenvid();    
  801a47:	e8 bf 0b 00 00       	call   80260b <sys_getenvid>
	thisenv = envs + ENVX(envid);
  801a4c:	25 ff 03 00 00       	and    $0x3ff,%eax
  801a51:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
  801a58:	c1 e0 07             	shl    $0x7,%eax
  801a5b:	29 d0                	sub    %edx,%eax
  801a5d:	05 00 00 c0 ee       	add    $0xeec00000,%eax
  801a62:	a3 0c a0 80 00       	mov    %eax,0x80a00c

	// save the name of the program so that panic() can use it
	if (argc > 0)
  801a67:	85 f6                	test   %esi,%esi
  801a69:	7e 07                	jle    801a72 <libmain+0x36>
		binaryname = argv[0];
  801a6b:	8b 03                	mov    (%ebx),%eax
  801a6d:	a3 64 90 80 00       	mov    %eax,0x809064

	// call user main routine
	umain(argc, argv);
  801a72:	83 ec 08             	sub    $0x8,%esp
  801a75:	53                   	push   %ebx
  801a76:	56                   	push   %esi
  801a77:	e8 a0 fb ff ff       	call   80161c <umain>

	// exit gracefully
	exit();
  801a7c:	e8 0b 00 00 00       	call   801a8c <exit>
  801a81:	83 c4 10             	add    $0x10,%esp
}
  801a84:	8d 65 f8             	lea    -0x8(%ebp),%esp
  801a87:	5b                   	pop    %ebx
  801a88:	5e                   	pop    %esi
  801a89:	c9                   	leave  
  801a8a:	c3                   	ret    
	...

00801a8c <exit>:

#include <inc/lib.h>

void
exit(void)
{
  801a8c:	55                   	push   %ebp
  801a8d:	89 e5                	mov    %esp,%ebp
  801a8f:	83 ec 14             	sub    $0x14,%esp
//	close_all();
	sys_env_destroy(0);
  801a92:	6a 00                	push   $0x0
  801a94:	e8 91 0b 00 00       	call   80262a <sys_env_destroy>
  801a99:	83 c4 10             	add    $0x10,%esp
}
  801a9c:	c9                   	leave  
  801a9d:	c3                   	ret    
	...

00801aa0 <_panic>:
 * It prints "panic: <message>", then causes a breakpoint exception,
 * which causes JOS to enter the JOS kernel monitor.
 */
void
_panic(const char *file, int line, const char *fmt, ...)
{
  801aa0:	55                   	push   %ebp
  801aa1:	89 e5                	mov    %esp,%ebp
  801aa3:	53                   	push   %ebx
  801aa4:	83 ec 14             	sub    $0x14,%esp
	va_list ap;

	va_start(ap, fmt);
  801aa7:	8d 45 14             	lea    0x14(%ebp),%eax
  801aaa:	89 45 f8             	mov    %eax,-0x8(%ebp)

	// Print the panic message
	cprintf("[%08x] user panic in %s at %s:%d: ",
  801aad:	8b 1d 64 90 80 00    	mov    0x809064,%ebx
  801ab3:	e8 53 0b 00 00       	call   80260b <sys_getenvid>
  801ab8:	83 ec 0c             	sub    $0xc,%esp
  801abb:	ff 75 0c             	pushl  0xc(%ebp)
  801abe:	ff 75 08             	pushl  0x8(%ebp)
  801ac1:	53                   	push   %ebx
  801ac2:	50                   	push   %eax
  801ac3:	68 a0 3d 80 00       	push   $0x803da0
  801ac8:	e8 74 00 00 00       	call   801b41 <cprintf>
		sys_getenvid(), binaryname, file, line);
	vcprintf(fmt, ap);
  801acd:	83 c4 18             	add    $0x18,%esp
  801ad0:	ff 75 f8             	pushl  -0x8(%ebp)
  801ad3:	ff 75 10             	pushl  0x10(%ebp)
  801ad6:	e8 15 00 00 00       	call   801af0 <vcprintf>
	cprintf("\n");
  801adb:	c7 04 24 aa 39 80 00 	movl   $0x8039aa,(%esp)
  801ae2:	e8 5a 00 00 00       	call   801b41 <cprintf>
  801ae7:	83 c4 10             	add    $0x10,%esp

	// Cause a breakpoint exception
	while (1)
		asm volatile("int3");
  801aea:	cc                   	int3   
  801aeb:	eb fd                	jmp    801aea <_panic+0x4a>
  801aed:	00 00                	add    %al,(%eax)
	...

00801af0 <vcprintf>:
	b->cnt++;
}

int
vcprintf(const char *fmt, va_list ap)
{
  801af0:	55                   	push   %ebp
  801af1:	89 e5                	mov    %esp,%ebp
  801af3:	81 ec 18 01 00 00    	sub    $0x118,%esp
	struct printbuf b;

	b.idx = 0;
  801af9:	c7 85 f8 fe ff ff 00 	movl   $0x0,-0x108(%ebp)
  801b00:	00 00 00 
	b.cnt = 0;
  801b03:	c7 85 fc fe ff ff 00 	movl   $0x0,-0x104(%ebp)
  801b0a:	00 00 00 
	vprintfmt((void*)putch, &b, fmt, ap);
  801b0d:	ff 75 0c             	pushl  0xc(%ebp)
  801b10:	ff 75 08             	pushl  0x8(%ebp)
  801b13:	8d 85 f8 fe ff ff    	lea    -0x108(%ebp),%eax
  801b19:	50                   	push   %eax
  801b1a:	68 58 1b 80 00       	push   $0x801b58
  801b1f:	e8 70 01 00 00       	call   801c94 <vprintfmt>
	sys_cputs(b.buf, b.idx);
  801b24:	83 c4 08             	add    $0x8,%esp
  801b27:	ff b5 f8 fe ff ff    	pushl  -0x108(%ebp)
  801b2d:	8d 85 00 ff ff ff    	lea    -0x100(%ebp),%eax
  801b33:	50                   	push   %eax
  801b34:	e8 9e 08 00 00       	call   8023d7 <sys_cputs>
  801b39:	8b 85 fc fe ff ff    	mov    -0x104(%ebp),%eax

	return b.cnt;
}
  801b3f:	c9                   	leave  
  801b40:	c3                   	ret    

00801b41 <cprintf>:

int
cprintf(const char *fmt, ...)
{
  801b41:	55                   	push   %ebp
  801b42:	89 e5                	mov    %esp,%ebp
  801b44:	83 ec 20             	sub    $0x20,%esp
	va_list ap;
	int cnt;

	va_start(ap, fmt);
  801b47:	8d 45 0c             	lea    0xc(%ebp),%eax
  801b4a:	89 45 fc             	mov    %eax,-0x4(%ebp)
	cnt = vcprintf(fmt, ap);
  801b4d:	50                   	push   %eax
  801b4e:	ff 75 08             	pushl  0x8(%ebp)
  801b51:	e8 9a ff ff ff       	call   801af0 <vcprintf>
	va_end(ap);

	return cnt;
}
  801b56:	c9                   	leave  
  801b57:	c3                   	ret    

00801b58 <putch>:
};


static void
putch(int ch, struct printbuf *b)
{
  801b58:	55                   	push   %ebp
  801b59:	89 e5                	mov    %esp,%ebp
  801b5b:	53                   	push   %ebx
  801b5c:	83 ec 04             	sub    $0x4,%esp
  801b5f:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	b->buf[b->idx++] = ch;
  801b62:	8b 03                	mov    (%ebx),%eax
  801b64:	8b 55 08             	mov    0x8(%ebp),%edx
  801b67:	88 54 03 08          	mov    %dl,0x8(%ebx,%eax,1)
  801b6b:	40                   	inc    %eax
  801b6c:	89 03                	mov    %eax,(%ebx)
	if (b->idx == 256-1) {
  801b6e:	3d ff 00 00 00       	cmp    $0xff,%eax
  801b73:	75 1a                	jne    801b8f <putch+0x37>
		sys_cputs(b->buf, b->idx);
  801b75:	83 ec 08             	sub    $0x8,%esp
  801b78:	68 ff 00 00 00       	push   $0xff
  801b7d:	8d 43 08             	lea    0x8(%ebx),%eax
  801b80:	50                   	push   %eax
  801b81:	e8 51 08 00 00       	call   8023d7 <sys_cputs>
		b->idx = 0;
  801b86:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
  801b8c:	83 c4 10             	add    $0x10,%esp
	}
	b->cnt++;
  801b8f:	ff 43 04             	incl   0x4(%ebx)
}
  801b92:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  801b95:	c9                   	leave  
  801b96:	c3                   	ret    
	...

00801b98 <printnum>:
 * using specified putch function and associated pointer putdat.
 */
static void
printnum(void (*putch)(int, void*), void *putdat,
	 unsigned long long num, unsigned base, int width, int padc)
{
  801b98:	55                   	push   %ebp
  801b99:	89 e5                	mov    %esp,%ebp
  801b9b:	57                   	push   %edi
  801b9c:	56                   	push   %esi
  801b9d:	53                   	push   %ebx
  801b9e:	83 ec 1c             	sub    $0x1c,%esp
  801ba1:	89 45 ec             	mov    %eax,-0x14(%ebp)
  801ba4:	89 55 e8             	mov    %edx,-0x18(%ebp)
  801ba7:	8b 45 08             	mov    0x8(%ebp),%eax
  801baa:	8b 55 0c             	mov    0xc(%ebp),%edx
  801bad:	89 45 e0             	mov    %eax,-0x20(%ebp)
  801bb0:	89 55 e4             	mov    %edx,-0x1c(%ebp)
  801bb3:	8b 55 10             	mov    0x10(%ebp),%edx
  801bb6:	8b 5d 14             	mov    0x14(%ebp),%ebx
	// first recursively print all preceding (more significant) digits
	if (num >= base) {
  801bb9:	89 d6                	mov    %edx,%esi
  801bbb:	bf 00 00 00 00       	mov    $0x0,%edi
  801bc0:	3b 7d e4             	cmp    -0x1c(%ebp),%edi
  801bc3:	72 04                	jb     801bc9 <printnum+0x31>
  801bc5:	39 c2                	cmp    %eax,%edx
  801bc7:	77 3f                	ja     801c08 <printnum+0x70>
		printnum(putch, putdat, num / base, base, width - 1, padc);
  801bc9:	83 ec 0c             	sub    $0xc,%esp
  801bcc:	ff 75 18             	pushl  0x18(%ebp)
  801bcf:	8d 43 ff             	lea    -0x1(%ebx),%eax
  801bd2:	50                   	push   %eax
  801bd3:	52                   	push   %edx
  801bd4:	83 ec 08             	sub    $0x8,%esp
  801bd7:	57                   	push   %edi
  801bd8:	56                   	push   %esi
  801bd9:	ff 75 e4             	pushl  -0x1c(%ebp)
  801bdc:	ff 75 e0             	pushl  -0x20(%ebp)
  801bdf:	e8 64 19 00 00       	call   803548 <__udivdi3>
  801be4:	83 c4 18             	add    $0x18,%esp
  801be7:	52                   	push   %edx
  801be8:	50                   	push   %eax
  801be9:	8b 55 e8             	mov    -0x18(%ebp),%edx
  801bec:	8b 45 ec             	mov    -0x14(%ebp),%eax
  801bef:	e8 a4 ff ff ff       	call   801b98 <printnum>
  801bf4:	83 c4 20             	add    $0x20,%esp
  801bf7:	eb 14                	jmp    801c0d <printnum+0x75>
	} else {
		// print any needed pad characters before first digit
		while (--width > 0)
			putch(padc, putdat);
  801bf9:	83 ec 08             	sub    $0x8,%esp
  801bfc:	ff 75 e8             	pushl  -0x18(%ebp)
  801bff:	ff 75 18             	pushl  0x18(%ebp)
  801c02:	ff 55 ec             	call   *-0x14(%ebp)
  801c05:	83 c4 10             	add    $0x10,%esp
	// first recursively print all preceding (more significant) digits
	if (num >= base) {
		printnum(putch, putdat, num / base, base, width - 1, padc);
	} else {
		// print any needed pad characters before first digit
		while (--width > 0)
  801c08:	4b                   	dec    %ebx
  801c09:	85 db                	test   %ebx,%ebx
  801c0b:	7f ec                	jg     801bf9 <printnum+0x61>
			putch(padc, putdat);
	}

	// then print this (the least significant) digit
	putch("0123456789abcdef"[num % base], putdat);
  801c0d:	83 ec 08             	sub    $0x8,%esp
  801c10:	ff 75 e8             	pushl  -0x18(%ebp)
  801c13:	83 ec 04             	sub    $0x4,%esp
  801c16:	57                   	push   %edi
  801c17:	56                   	push   %esi
  801c18:	ff 75 e4             	pushl  -0x1c(%ebp)
  801c1b:	ff 75 e0             	pushl  -0x20(%ebp)
  801c1e:	e8 51 1a 00 00       	call   803674 <__umoddi3>
  801c23:	83 c4 14             	add    $0x14,%esp
  801c26:	0f be 80 c3 3d 80 00 	movsbl 0x803dc3(%eax),%eax
  801c2d:	50                   	push   %eax
  801c2e:	ff 55 ec             	call   *-0x14(%ebp)
  801c31:	83 c4 10             	add    $0x10,%esp
}
  801c34:	8d 65 f4             	lea    -0xc(%ebp),%esp
  801c37:	5b                   	pop    %ebx
  801c38:	5e                   	pop    %esi
  801c39:	5f                   	pop    %edi
  801c3a:	c9                   	leave  
  801c3b:	c3                   	ret    

00801c3c <getuint>:

// Get an unsigned int of various possible sizes from a varargs list,
// depending on the lflag parameter.
static unsigned long long
getuint(va_list *ap, int lflag)
{
  801c3c:	55                   	push   %ebp
  801c3d:	89 e5                	mov    %esp,%ebp
  801c3f:	89 c1                	mov    %eax,%ecx
	if (lflag >= 2)
  801c41:	83 fa 01             	cmp    $0x1,%edx
  801c44:	7e 0e                	jle    801c54 <getuint+0x18>
		return va_arg(*ap, unsigned long long);
  801c46:	8b 10                	mov    (%eax),%edx
  801c48:	8d 42 08             	lea    0x8(%edx),%eax
  801c4b:	89 01                	mov    %eax,(%ecx)
  801c4d:	8b 02                	mov    (%edx),%eax
  801c4f:	8b 52 04             	mov    0x4(%edx),%edx
  801c52:	eb 22                	jmp    801c76 <getuint+0x3a>
	else if (lflag)
  801c54:	85 d2                	test   %edx,%edx
  801c56:	74 10                	je     801c68 <getuint+0x2c>
		return va_arg(*ap, unsigned long);
  801c58:	8b 10                	mov    (%eax),%edx
  801c5a:	8d 42 04             	lea    0x4(%edx),%eax
  801c5d:	89 01                	mov    %eax,(%ecx)
  801c5f:	8b 02                	mov    (%edx),%eax
  801c61:	ba 00 00 00 00       	mov    $0x0,%edx
  801c66:	eb 0e                	jmp    801c76 <getuint+0x3a>
	else
		return va_arg(*ap, unsigned int);
  801c68:	8b 10                	mov    (%eax),%edx
  801c6a:	8d 42 04             	lea    0x4(%edx),%eax
  801c6d:	89 01                	mov    %eax,(%ecx)
  801c6f:	8b 02                	mov    (%edx),%eax
  801c71:	ba 00 00 00 00       	mov    $0x0,%edx
}
  801c76:	c9                   	leave  
  801c77:	c3                   	ret    

00801c78 <sprintputch>:
	int cnt;
};

static void
sprintputch(int ch, struct sprintbuf *b)
{
  801c78:	55                   	push   %ebp
  801c79:	89 e5                	mov    %esp,%ebp
  801c7b:	8b 4d 0c             	mov    0xc(%ebp),%ecx
	b->cnt++;
  801c7e:	ff 41 08             	incl   0x8(%ecx)
	if (b->buf < b->ebuf)
  801c81:	8b 11                	mov    (%ecx),%edx
  801c83:	3b 51 04             	cmp    0x4(%ecx),%edx
  801c86:	73 0a                	jae    801c92 <sprintputch+0x1a>
		*b->buf++ = ch;
  801c88:	8b 45 08             	mov    0x8(%ebp),%eax
  801c8b:	88 02                	mov    %al,(%edx)
  801c8d:	8d 42 01             	lea    0x1(%edx),%eax
  801c90:	89 01                	mov    %eax,(%ecx)
}
  801c92:	c9                   	leave  
  801c93:	c3                   	ret    

00801c94 <vprintfmt>:
// Main function to format and print a string.
void printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...);

void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap)
{
  801c94:	55                   	push   %ebp
  801c95:	89 e5                	mov    %esp,%ebp
  801c97:	57                   	push   %edi
  801c98:	56                   	push   %esi
  801c99:	53                   	push   %ebx
  801c9a:	83 ec 3c             	sub    $0x3c,%esp
  801c9d:	8b 75 08             	mov    0x8(%ebp),%esi
  801ca0:	8b 7d 0c             	mov    0xc(%ebp),%edi
  801ca3:	8b 5d 10             	mov    0x10(%ebp),%ebx
  801ca6:	eb 1a                	jmp    801cc2 <vprintfmt+0x2e>
  801ca8:	8b 5d ec             	mov    -0x14(%ebp),%ebx
  801cab:	eb 15                	jmp    801cc2 <vprintfmt+0x2e>
	int base, lflag, width, precision, altflag;
	char padc;

	while (1) {
		while ((ch = *(unsigned char *) fmt++) != '%') {
			if (ch == '\0')
  801cad:	84 c0                	test   %al,%al
  801caf:	0f 84 15 03 00 00    	je     801fca <vprintfmt+0x336>
				return;
			putch(ch, putdat);
  801cb5:	83 ec 08             	sub    $0x8,%esp
  801cb8:	57                   	push   %edi
  801cb9:	0f b6 c0             	movzbl %al,%eax
  801cbc:	50                   	push   %eax
  801cbd:	ff d6                	call   *%esi
  801cbf:	83 c4 10             	add    $0x10,%esp
	unsigned long long num;
	int base, lflag, width, precision, altflag;
	char padc;

	while (1) {
		while ((ch = *(unsigned char *) fmt++) != '%') {
  801cc2:	8a 03                	mov    (%ebx),%al
  801cc4:	43                   	inc    %ebx
  801cc5:	3c 25                	cmp    $0x25,%al
  801cc7:	75 e4                	jne    801cad <vprintfmt+0x19>
  801cc9:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%ebp)
  801cd0:	c7 45 d8 ff ff ff ff 	movl   $0xffffffff,-0x28(%ebp)
  801cd7:	c7 45 dc ff ff ff ff 	movl   $0xffffffff,-0x24(%ebp)
  801cde:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
  801ce5:	c6 45 e7 20          	movb   $0x20,-0x19(%ebp)
  801ce9:	eb 0a                	jmp    801cf5 <vprintfmt+0x61>
  801ceb:	c7 45 e0 01 00 00 00 	movl   $0x1,-0x20(%ebp)
		padc = ' ';
		width = -1;
		precision = -1;
		lflag = 0;
		altflag = 0;
	reswitch:
  801cf2:	8b 5d ec             	mov    -0x14(%ebp),%ebx
		switch (ch = *(unsigned char *) fmt++) {
  801cf5:	8a 03                	mov    (%ebx),%al
  801cf7:	0f b6 d0             	movzbl %al,%edx
  801cfa:	8d 4b 01             	lea    0x1(%ebx),%ecx
  801cfd:	89 4d ec             	mov    %ecx,-0x14(%ebp)
  801d00:	83 e8 23             	sub    $0x23,%eax
  801d03:	3c 55                	cmp    $0x55,%al
  801d05:	0f 87 9c 02 00 00    	ja     801fa7 <vprintfmt+0x313>
  801d0b:	0f b6 c0             	movzbl %al,%eax
  801d0e:	ff 24 85 00 3f 80 00 	jmp    *0x803f00(,%eax,4)
  801d15:	c6 45 e7 30          	movb   $0x30,-0x19(%ebp)
  801d19:	eb d7                	jmp    801cf2 <vprintfmt+0x5e>
  801d1b:	c6 45 e7 2d          	movb   $0x2d,-0x19(%ebp)
  801d1f:	eb d1                	jmp    801cf2 <vprintfmt+0x5e>

		// flag to pad on the right
		case '-':
			padc = '-';
			goto reswitch;
  801d21:	89 d9                	mov    %ebx,%ecx
  801d23:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
		case '6':
		case '7':
		case '8':
		case '9':
			for (precision = 0; ; ++fmt) {
				precision = precision * 10 + ch - '0';
  801d2a:	8b 5d dc             	mov    -0x24(%ebp),%ebx
  801d2d:	8d 04 9b             	lea    (%ebx,%ebx,4),%eax
  801d30:	8d 54 42 d0          	lea    -0x30(%edx,%eax,2),%edx
  801d34:	89 55 dc             	mov    %edx,-0x24(%ebp)
				ch = *fmt;
  801d37:	0f be 51 01          	movsbl 0x1(%ecx),%edx
  801d3b:	41                   	inc    %ecx
				if (ch < '0' || ch > '9')
  801d3c:	8d 42 d0             	lea    -0x30(%edx),%eax
  801d3f:	83 f8 09             	cmp    $0x9,%eax
  801d42:	77 21                	ja     801d65 <vprintfmt+0xd1>
  801d44:	eb e4                	jmp    801d2a <vprintfmt+0x96>
					break;
			}
			goto process_precision;

		case '*':
			precision = va_arg(ap, int);
  801d46:	8b 55 14             	mov    0x14(%ebp),%edx
  801d49:	8d 42 04             	lea    0x4(%edx),%eax
  801d4c:	89 45 14             	mov    %eax,0x14(%ebp)
  801d4f:	8b 12                	mov    (%edx),%edx
  801d51:	89 55 dc             	mov    %edx,-0x24(%ebp)
  801d54:	eb 12                	jmp    801d68 <vprintfmt+0xd4>
			goto process_precision;

		case '.':
			if (width < 0)
  801d56:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
  801d5a:	79 96                	jns    801cf2 <vprintfmt+0x5e>
  801d5c:	c7 45 d8 00 00 00 00 	movl   $0x0,-0x28(%ebp)
  801d63:	eb 8d                	jmp    801cf2 <vprintfmt+0x5e>
  801d65:	89 4d ec             	mov    %ecx,-0x14(%ebp)
		case '#':
			altflag = 1;
			goto reswitch;

		process_precision:
			if (width < 0)
  801d68:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
  801d6c:	79 84                	jns    801cf2 <vprintfmt+0x5e>
  801d6e:	8b 45 dc             	mov    -0x24(%ebp),%eax
  801d71:	89 45 d8             	mov    %eax,-0x28(%ebp)
  801d74:	c7 45 dc ff ff ff ff 	movl   $0xffffffff,-0x24(%ebp)
  801d7b:	e9 72 ff ff ff       	jmp    801cf2 <vprintfmt+0x5e>
				width = precision, precision = -1;
			goto reswitch;

		// long flag (doubled for long long)
		case 'l':
			lflag++;
  801d80:	ff 45 d4             	incl   -0x2c(%ebp)
  801d83:	e9 6a ff ff ff       	jmp    801cf2 <vprintfmt+0x5e>
			goto reswitch;

		// character
		case 'c':
			putch(va_arg(ap, int), putdat);
  801d88:	8b 55 14             	mov    0x14(%ebp),%edx
  801d8b:	8d 42 04             	lea    0x4(%edx),%eax
  801d8e:	89 45 14             	mov    %eax,0x14(%ebp)
  801d91:	83 ec 08             	sub    $0x8,%esp
  801d94:	57                   	push   %edi
  801d95:	ff 32                	pushl  (%edx)
  801d97:	ff d6                	call   *%esi
			break;
  801d99:	83 c4 10             	add    $0x10,%esp
  801d9c:	e9 07 ff ff ff       	jmp    801ca8 <vprintfmt+0x14>

		// error message
		case 'e':
			err = va_arg(ap, int);
  801da1:	8b 55 14             	mov    0x14(%ebp),%edx
  801da4:	8d 42 04             	lea    0x4(%edx),%eax
  801da7:	89 45 14             	mov    %eax,0x14(%ebp)
  801daa:	8b 02                	mov    (%edx),%eax
  801dac:	85 c0                	test   %eax,%eax
  801dae:	79 02                	jns    801db2 <vprintfmt+0x11e>
  801db0:	f7 d8                	neg    %eax
			if (err < 0)
				err = -err;
			if (err >= MAXERROR || (p = error_string[err]) == NULL)
  801db2:	83 f8 0f             	cmp    $0xf,%eax
  801db5:	7f 0b                	jg     801dc2 <vprintfmt+0x12e>
  801db7:	8b 14 85 60 40 80 00 	mov    0x804060(,%eax,4),%edx
  801dbe:	85 d2                	test   %edx,%edx
  801dc0:	75 15                	jne    801dd7 <vprintfmt+0x143>
				printfmt(putch, putdat, "error %d", err);
  801dc2:	50                   	push   %eax
  801dc3:	68 d4 3d 80 00       	push   $0x803dd4
  801dc8:	57                   	push   %edi
  801dc9:	56                   	push   %esi
  801dca:	e8 6e 02 00 00       	call   80203d <printfmt>
		// error message
		case 'e':
			err = va_arg(ap, int);
			if (err < 0)
				err = -err;
			if (err >= MAXERROR || (p = error_string[err]) == NULL)
  801dcf:	83 c4 10             	add    $0x10,%esp
  801dd2:	e9 d1 fe ff ff       	jmp    801ca8 <vprintfmt+0x14>
				printfmt(putch, putdat, "error %d", err);
			else
				printfmt(putch, putdat, "%s", p);
  801dd7:	52                   	push   %edx
  801dd8:	68 4f 38 80 00       	push   $0x80384f
  801ddd:	57                   	push   %edi
  801dde:	56                   	push   %esi
  801ddf:	e8 59 02 00 00       	call   80203d <printfmt>
  801de4:	83 c4 10             	add    $0x10,%esp
  801de7:	e9 bc fe ff ff       	jmp    801ca8 <vprintfmt+0x14>
  801dec:	8b 55 d8             	mov    -0x28(%ebp),%edx
  801def:	89 55 e8             	mov    %edx,-0x18(%ebp)
  801df2:	8b 4d dc             	mov    -0x24(%ebp),%ecx
			break;

		// string
		case 's':
			if ((p = va_arg(ap, char *)) == NULL)
  801df5:	8b 55 14             	mov    0x14(%ebp),%edx
  801df8:	8d 42 04             	lea    0x4(%edx),%eax
  801dfb:	89 45 14             	mov    %eax,0x14(%ebp)
  801dfe:	8b 1a                	mov    (%edx),%ebx
  801e00:	85 db                	test   %ebx,%ebx
  801e02:	75 05                	jne    801e09 <vprintfmt+0x175>
  801e04:	bb dd 3d 80 00       	mov    $0x803ddd,%ebx
				p = "(null)";
			if (width > 0 && padc != '-')
  801e09:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  801e0d:	7e 66                	jle    801e75 <vprintfmt+0x1e1>
  801e0f:	80 7d e7 2d          	cmpb   $0x2d,-0x19(%ebp)
  801e13:	74 60                	je     801e75 <vprintfmt+0x1e1>
				for (width -= strnlen(p, precision); width > 0; width--)
  801e15:	83 ec 08             	sub    $0x8,%esp
  801e18:	51                   	push   %ecx
  801e19:	53                   	push   %ebx
  801e1a:	e8 57 02 00 00       	call   802076 <strnlen>
  801e1f:	8b 4d e8             	mov    -0x18(%ebp),%ecx
  801e22:	29 c1                	sub    %eax,%ecx
  801e24:	89 4d d8             	mov    %ecx,-0x28(%ebp)
  801e27:	83 c4 10             	add    $0x10,%esp
  801e2a:	0f be 45 e7          	movsbl -0x19(%ebp),%eax
  801e2e:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  801e31:	eb 0f                	jmp    801e42 <vprintfmt+0x1ae>
					putch(padc, putdat);
  801e33:	83 ec 08             	sub    $0x8,%esp
  801e36:	57                   	push   %edi
  801e37:	ff 75 c4             	pushl  -0x3c(%ebp)
  801e3a:	ff d6                	call   *%esi
		// string
		case 's':
			if ((p = va_arg(ap, char *)) == NULL)
				p = "(null)";
			if (width > 0 && padc != '-')
				for (width -= strnlen(p, precision); width > 0; width--)
  801e3c:	ff 4d d8             	decl   -0x28(%ebp)
  801e3f:	83 c4 10             	add    $0x10,%esp
  801e42:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
  801e46:	7f eb                	jg     801e33 <vprintfmt+0x19f>
  801e48:	eb 2b                	jmp    801e75 <vprintfmt+0x1e1>
					putch(padc, putdat);
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
  801e4a:	0f be d0             	movsbl %al,%edx
				if (altflag && (ch < ' ' || ch > '~'))
  801e4d:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
  801e51:	74 15                	je     801e68 <vprintfmt+0x1d4>
  801e53:	8d 42 e0             	lea    -0x20(%edx),%eax
  801e56:	83 f8 5e             	cmp    $0x5e,%eax
  801e59:	76 0d                	jbe    801e68 <vprintfmt+0x1d4>
					putch('?', putdat);
  801e5b:	83 ec 08             	sub    $0x8,%esp
  801e5e:	57                   	push   %edi
  801e5f:	6a 3f                	push   $0x3f
  801e61:	ff d6                	call   *%esi
				p = "(null)";
			if (width > 0 && padc != '-')
				for (width -= strnlen(p, precision); width > 0; width--)
					putch(padc, putdat);
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
				if (altflag && (ch < ' ' || ch > '~'))
  801e63:	83 c4 10             	add    $0x10,%esp
  801e66:	eb 0a                	jmp    801e72 <vprintfmt+0x1de>
					putch('?', putdat);
				else
					putch(ch, putdat);
  801e68:	83 ec 08             	sub    $0x8,%esp
  801e6b:	57                   	push   %edi
  801e6c:	52                   	push   %edx
  801e6d:	ff d6                	call   *%esi
  801e6f:	83 c4 10             	add    $0x10,%esp
			if ((p = va_arg(ap, char *)) == NULL)
				p = "(null)";
			if (width > 0 && padc != '-')
				for (width -= strnlen(p, precision); width > 0; width--)
					putch(padc, putdat);
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
  801e72:	ff 4d d8             	decl   -0x28(%ebp)
  801e75:	8a 03                	mov    (%ebx),%al
  801e77:	43                   	inc    %ebx
  801e78:	84 c0                	test   %al,%al
  801e7a:	74 1b                	je     801e97 <vprintfmt+0x203>
  801e7c:	83 7d dc 00          	cmpl   $0x0,-0x24(%ebp)
  801e80:	78 c8                	js     801e4a <vprintfmt+0x1b6>
  801e82:	ff 4d dc             	decl   -0x24(%ebp)
  801e85:	79 c3                	jns    801e4a <vprintfmt+0x1b6>
  801e87:	eb 0e                	jmp    801e97 <vprintfmt+0x203>
				if (altflag && (ch < ' ' || ch > '~'))
					putch('?', putdat);
				else
					putch(ch, putdat);
			for (; width > 0; width--)
				putch(' ', putdat);
  801e89:	83 ec 08             	sub    $0x8,%esp
  801e8c:	57                   	push   %edi
  801e8d:	6a 20                	push   $0x20
  801e8f:	ff d6                	call   *%esi
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
				if (altflag && (ch < ' ' || ch > '~'))
					putch('?', putdat);
				else
					putch(ch, putdat);
			for (; width > 0; width--)
  801e91:	ff 4d d8             	decl   -0x28(%ebp)
  801e94:	83 c4 10             	add    $0x10,%esp
  801e97:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
  801e9b:	7f ec                	jg     801e89 <vprintfmt+0x1f5>
  801e9d:	e9 06 fe ff ff       	jmp    801ca8 <vprintfmt+0x14>
// Same as getuint but signed - can't use getuint
// because of sign extension
static long long
getint(va_list *ap, int lflag)
{
	if (lflag >= 2)
  801ea2:	83 7d d4 01          	cmpl   $0x1,-0x2c(%ebp)
  801ea6:	7e 10                	jle    801eb8 <vprintfmt+0x224>
		return va_arg(*ap, long long);
  801ea8:	8b 55 14             	mov    0x14(%ebp),%edx
  801eab:	8d 42 08             	lea    0x8(%edx),%eax
  801eae:	89 45 14             	mov    %eax,0x14(%ebp)
  801eb1:	8b 02                	mov    (%edx),%eax
  801eb3:	8b 52 04             	mov    0x4(%edx),%edx
  801eb6:	eb 20                	jmp    801ed8 <vprintfmt+0x244>
	else if (lflag)
  801eb8:	83 7d d4 00          	cmpl   $0x0,-0x2c(%ebp)
  801ebc:	74 0e                	je     801ecc <vprintfmt+0x238>
		return va_arg(*ap, long);
  801ebe:	8b 45 14             	mov    0x14(%ebp),%eax
  801ec1:	8d 50 04             	lea    0x4(%eax),%edx
  801ec4:	89 55 14             	mov    %edx,0x14(%ebp)
  801ec7:	8b 00                	mov    (%eax),%eax
  801ec9:	99                   	cltd   
  801eca:	eb 0c                	jmp    801ed8 <vprintfmt+0x244>
	else
		return va_arg(*ap, int);
  801ecc:	8b 45 14             	mov    0x14(%ebp),%eax
  801ecf:	8d 50 04             	lea    0x4(%eax),%edx
  801ed2:	89 55 14             	mov    %edx,0x14(%ebp)
  801ed5:	8b 00                	mov    (%eax),%eax
  801ed7:	99                   	cltd   
				putch(' ', putdat);
			break;

		// (signed) decimal
		case 'd':
			num = getint(&ap, lflag);
  801ed8:	89 d1                	mov    %edx,%ecx
  801eda:	89 c2                	mov    %eax,%edx
			if ((long long) num < 0) {
  801edc:	89 45 c8             	mov    %eax,-0x38(%ebp)
  801edf:	89 4d cc             	mov    %ecx,-0x34(%ebp)
  801ee2:	85 c9                	test   %ecx,%ecx
  801ee4:	78 0a                	js     801ef0 <vprintfmt+0x25c>
  801ee6:	bb 0a 00 00 00       	mov    $0xa,%ebx
  801eeb:	e9 89 00 00 00       	jmp    801f79 <vprintfmt+0x2e5>
				putch('-', putdat);
  801ef0:	83 ec 08             	sub    $0x8,%esp
  801ef3:	57                   	push   %edi
  801ef4:	6a 2d                	push   $0x2d
  801ef6:	ff d6                	call   *%esi
				num = -(long long) num;
  801ef8:	8b 55 c8             	mov    -0x38(%ebp),%edx
  801efb:	8b 4d cc             	mov    -0x34(%ebp),%ecx
  801efe:	f7 da                	neg    %edx
  801f00:	83 d1 00             	adc    $0x0,%ecx
  801f03:	f7 d9                	neg    %ecx
  801f05:	bb 0a 00 00 00       	mov    $0xa,%ebx
  801f0a:	83 c4 10             	add    $0x10,%esp
  801f0d:	eb 6a                	jmp    801f79 <vprintfmt+0x2e5>
			base = 10;
			goto number;

		// unsigned decimal
		case 'u':
			num = getuint(&ap, lflag);
  801f0f:	8d 45 14             	lea    0x14(%ebp),%eax
  801f12:	8b 55 d4             	mov    -0x2c(%ebp),%edx
  801f15:	e8 22 fd ff ff       	call   801c3c <getuint>
  801f1a:	89 d1                	mov    %edx,%ecx
  801f1c:	89 c2                	mov    %eax,%edx
  801f1e:	bb 0a 00 00 00       	mov    $0xa,%ebx
  801f23:	eb 54                	jmp    801f79 <vprintfmt+0x2e5>
			goto number;

		// (unsigned) octal
		case 'o':
			// Replace this with your code.
			num = getuint(&ap, lflag);
  801f25:	8d 45 14             	lea    0x14(%ebp),%eax
  801f28:	8b 55 d4             	mov    -0x2c(%ebp),%edx
  801f2b:	e8 0c fd ff ff       	call   801c3c <getuint>
  801f30:	89 d1                	mov    %edx,%ecx
  801f32:	89 c2                	mov    %eax,%edx
  801f34:	bb 08 00 00 00       	mov    $0x8,%ebx
  801f39:	eb 3e                	jmp    801f79 <vprintfmt+0x2e5>
			goto number;
			break;

		// pointer
		case 'p':
			putch('0', putdat);
  801f3b:	83 ec 08             	sub    $0x8,%esp
  801f3e:	57                   	push   %edi
  801f3f:	6a 30                	push   $0x30
  801f41:	ff d6                	call   *%esi
			putch('x', putdat);
  801f43:	83 c4 08             	add    $0x8,%esp
  801f46:	57                   	push   %edi
  801f47:	6a 78                	push   $0x78
  801f49:	ff d6                	call   *%esi
			num = (unsigned long long)
  801f4b:	8b 55 14             	mov    0x14(%ebp),%edx
  801f4e:	8d 42 04             	lea    0x4(%edx),%eax
  801f51:	89 45 14             	mov    %eax,0x14(%ebp)
  801f54:	8b 12                	mov    (%edx),%edx
  801f56:	b9 00 00 00 00       	mov    $0x0,%ecx
  801f5b:	bb 10 00 00 00       	mov    $0x10,%ebx
				(uintptr_t) va_arg(ap, void *);
			base = 16;
			goto number;
  801f60:	83 c4 10             	add    $0x10,%esp
  801f63:	eb 14                	jmp    801f79 <vprintfmt+0x2e5>

		// (unsigned) hexadecimal
		case 'x':
			num = getuint(&ap, lflag);
  801f65:	8d 45 14             	lea    0x14(%ebp),%eax
  801f68:	8b 55 d4             	mov    -0x2c(%ebp),%edx
  801f6b:	e8 cc fc ff ff       	call   801c3c <getuint>
  801f70:	89 d1                	mov    %edx,%ecx
  801f72:	89 c2                	mov    %eax,%edx
  801f74:	bb 10 00 00 00       	mov    $0x10,%ebx
			base = 16;
		number:
			printnum(putch, putdat, num, base, width, padc);
  801f79:	83 ec 0c             	sub    $0xc,%esp
  801f7c:	0f be 45 e7          	movsbl -0x19(%ebp),%eax
  801f80:	50                   	push   %eax
  801f81:	ff 75 d8             	pushl  -0x28(%ebp)
  801f84:	53                   	push   %ebx
  801f85:	51                   	push   %ecx
  801f86:	52                   	push   %edx
  801f87:	89 fa                	mov    %edi,%edx
  801f89:	89 f0                	mov    %esi,%eax
  801f8b:	e8 08 fc ff ff       	call   801b98 <printnum>
			break;
  801f90:	83 c4 20             	add    $0x20,%esp
  801f93:	e9 10 fd ff ff       	jmp    801ca8 <vprintfmt+0x14>

		// escaped '%' character
		case '%':
			putch(ch, putdat);
  801f98:	83 ec 08             	sub    $0x8,%esp
  801f9b:	57                   	push   %edi
  801f9c:	52                   	push   %edx
  801f9d:	ff d6                	call   *%esi
			break;
  801f9f:	83 c4 10             	add    $0x10,%esp
  801fa2:	e9 01 fd ff ff       	jmp    801ca8 <vprintfmt+0x14>

		// unrecognized escape sequence - just print it literally
		default:
			putch('%', putdat);
  801fa7:	83 ec 08             	sub    $0x8,%esp
  801faa:	57                   	push   %edi
  801fab:	6a 25                	push   $0x25
  801fad:	ff d6                	call   *%esi
  801faf:	8b 55 ec             	mov    -0x14(%ebp),%edx
  801fb2:	83 ea 02             	sub    $0x2,%edx
  801fb5:	83 c4 10             	add    $0x10,%esp
			for (fmt--; fmt[-1] != '%'; fmt--)
  801fb8:	8a 02                	mov    (%edx),%al
  801fba:	4a                   	dec    %edx
  801fbb:	3c 25                	cmp    $0x25,%al
  801fbd:	75 f9                	jne    801fb8 <vprintfmt+0x324>
  801fbf:	83 c2 02             	add    $0x2,%edx
  801fc2:	89 55 ec             	mov    %edx,-0x14(%ebp)
  801fc5:	e9 de fc ff ff       	jmp    801ca8 <vprintfmt+0x14>
				/* do nothing */;
			break;
		}
	}
}
  801fca:	8d 65 f4             	lea    -0xc(%ebp),%esp
  801fcd:	5b                   	pop    %ebx
  801fce:	5e                   	pop    %esi
  801fcf:	5f                   	pop    %edi
  801fd0:	c9                   	leave  
  801fd1:	c3                   	ret    

00801fd2 <vsnprintf>:
		*b->buf++ = ch;
}

int
vsnprintf(char *buf, int n, const char *fmt, va_list ap)
{
  801fd2:	55                   	push   %ebp
  801fd3:	89 e5                	mov    %esp,%ebp
  801fd5:	83 ec 18             	sub    $0x18,%esp
  801fd8:	8b 55 08             	mov    0x8(%ebp),%edx
  801fdb:	8b 45 0c             	mov    0xc(%ebp),%eax
	struct sprintbuf b = {buf, buf+n-1, 0};

	if (buf == NULL || n < 1)
  801fde:	85 d2                	test   %edx,%edx
  801fe0:	74 37                	je     802019 <vsnprintf+0x47>
  801fe2:	85 c0                	test   %eax,%eax
  801fe4:	7e 33                	jle    802019 <vsnprintf+0x47>
}

int
vsnprintf(char *buf, int n, const char *fmt, va_list ap)
{
	struct sprintbuf b = {buf, buf+n-1, 0};
  801fe6:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  801fed:	8d 44 10 ff          	lea    -0x1(%eax,%edx,1),%eax
  801ff1:	89 45 f8             	mov    %eax,-0x8(%ebp)
  801ff4:	89 55 f4             	mov    %edx,-0xc(%ebp)

	if (buf == NULL || n < 1)
		return -E_INVAL;

	// print the string to the buffer
	vprintfmt((void*)sprintputch, &b, fmt, ap);
  801ff7:	ff 75 14             	pushl  0x14(%ebp)
  801ffa:	ff 75 10             	pushl  0x10(%ebp)
  801ffd:	8d 45 f4             	lea    -0xc(%ebp),%eax
  802000:	50                   	push   %eax
  802001:	68 78 1c 80 00       	push   $0x801c78
  802006:	e8 89 fc ff ff       	call   801c94 <vprintfmt>

	// null terminate the buffer
	*b.buf = '\0';
  80200b:	8b 45 f4             	mov    -0xc(%ebp),%eax
  80200e:	c6 00 00             	movb   $0x0,(%eax)

	return b.cnt;
  802011:	8b 45 fc             	mov    -0x4(%ebp),%eax
  802014:	83 c4 10             	add    $0x10,%esp
  802017:	eb 05                	jmp    80201e <vsnprintf+0x4c>
  802019:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
}
  80201e:	c9                   	leave  
  80201f:	c3                   	ret    

00802020 <snprintf>:

int
snprintf(char *buf, int n, const char *fmt, ...)
{
  802020:	55                   	push   %ebp
  802021:	89 e5                	mov    %esp,%ebp
  802023:	83 ec 18             	sub    $0x18,%esp
	va_list ap;
	int rc;

	va_start(ap, fmt);
  802026:	8d 45 14             	lea    0x14(%ebp),%eax
  802029:	89 45 fc             	mov    %eax,-0x4(%ebp)
	rc = vsnprintf(buf, n, fmt, ap);
  80202c:	50                   	push   %eax
  80202d:	ff 75 10             	pushl  0x10(%ebp)
  802030:	ff 75 0c             	pushl  0xc(%ebp)
  802033:	ff 75 08             	pushl  0x8(%ebp)
  802036:	e8 97 ff ff ff       	call   801fd2 <vsnprintf>
	va_end(ap);

	return rc;
}
  80203b:	c9                   	leave  
  80203c:	c3                   	ret    

0080203d <printfmt>:
	}
}

void
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...)
{
  80203d:	55                   	push   %ebp
  80203e:	89 e5                	mov    %esp,%ebp
  802040:	83 ec 18             	sub    $0x18,%esp
	va_list ap;

	va_start(ap, fmt);
  802043:	8d 45 14             	lea    0x14(%ebp),%eax
  802046:	89 45 fc             	mov    %eax,-0x4(%ebp)
	vprintfmt(putch, putdat, fmt, ap);
  802049:	50                   	push   %eax
  80204a:	ff 75 10             	pushl  0x10(%ebp)
  80204d:	ff 75 0c             	pushl  0xc(%ebp)
  802050:	ff 75 08             	pushl  0x8(%ebp)
  802053:	e8 3c fc ff ff       	call   801c94 <vprintfmt>
	va_end(ap);
  802058:	83 c4 10             	add    $0x10,%esp
}
  80205b:	c9                   	leave  
  80205c:	c3                   	ret    
  80205d:	00 00                	add    %al,(%eax)
	...

00802060 <strlen>:
// Primespipe runs 3x faster this way.
#define ASM 1

int
strlen(const char *s)
{
  802060:	55                   	push   %ebp
  802061:	89 e5                	mov    %esp,%ebp
  802063:	8b 55 08             	mov    0x8(%ebp),%edx
  802066:	b8 00 00 00 00       	mov    $0x0,%eax
  80206b:	eb 01                	jmp    80206e <strlen+0xe>
	int n;

	for (n = 0; *s != '\0'; s++)
		n++;
  80206d:	40                   	inc    %eax
int
strlen(const char *s)
{
	int n;

	for (n = 0; *s != '\0'; s++)
  80206e:	80 3c 10 00          	cmpb   $0x0,(%eax,%edx,1)
  802072:	75 f9                	jne    80206d <strlen+0xd>
		n++;
	return n;
}
  802074:	c9                   	leave  
  802075:	c3                   	ret    

00802076 <strnlen>:

int
strnlen(const char *s, size_t size)
{
  802076:	55                   	push   %ebp
  802077:	89 e5                	mov    %esp,%ebp
  802079:	8b 4d 08             	mov    0x8(%ebp),%ecx
  80207c:	8b 55 0c             	mov    0xc(%ebp),%edx
  80207f:	b8 00 00 00 00       	mov    $0x0,%eax
  802084:	eb 01                	jmp    802087 <strnlen+0x11>
	int n;

	for (n = 0; size > 0 && *s != '\0'; s++, size--)
		n++;
  802086:	40                   	inc    %eax
int
strnlen(const char *s, size_t size)
{
	int n;

	for (n = 0; size > 0 && *s != '\0'; s++, size--)
  802087:	39 d0                	cmp    %edx,%eax
  802089:	74 06                	je     802091 <strnlen+0x1b>
  80208b:	80 3c 08 00          	cmpb   $0x0,(%eax,%ecx,1)
  80208f:	75 f5                	jne    802086 <strnlen+0x10>
		n++;
	return n;
}
  802091:	c9                   	leave  
  802092:	c3                   	ret    

00802093 <strcpy>:

char *
strcpy(char *dst, const char *src)
{
  802093:	55                   	push   %ebp
  802094:	89 e5                	mov    %esp,%ebp
  802096:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  802099:	8b 55 08             	mov    0x8(%ebp),%edx
	char *ret;

	ret = dst;
	while ((*dst++ = *src++) != '\0')
  80209c:	8a 01                	mov    (%ecx),%al
  80209e:	88 02                	mov    %al,(%edx)
  8020a0:	42                   	inc    %edx
  8020a1:	41                   	inc    %ecx
  8020a2:	84 c0                	test   %al,%al
  8020a4:	75 f6                	jne    80209c <strcpy+0x9>
		/* do nothing */;
	return ret;
}
  8020a6:	8b 45 08             	mov    0x8(%ebp),%eax
  8020a9:	c9                   	leave  
  8020aa:	c3                   	ret    

008020ab <strcat>:

char *
strcat(char *dst, const char *src)
{
  8020ab:	55                   	push   %ebp
  8020ac:	89 e5                	mov    %esp,%ebp
  8020ae:	53                   	push   %ebx
  8020af:	8b 5d 08             	mov    0x8(%ebp),%ebx
	int len = strlen(dst);
  8020b2:	53                   	push   %ebx
  8020b3:	e8 a8 ff ff ff       	call   802060 <strlen>
	strcpy(dst + len, src);
  8020b8:	ff 75 0c             	pushl  0xc(%ebp)
  8020bb:	8d 04 03             	lea    (%ebx,%eax,1),%eax
  8020be:	50                   	push   %eax
  8020bf:	e8 cf ff ff ff       	call   802093 <strcpy>
	return dst;
}
  8020c4:	89 d8                	mov    %ebx,%eax
  8020c6:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  8020c9:	c9                   	leave  
  8020ca:	c3                   	ret    

008020cb <strncpy>:

char *
strncpy(char *dst, const char *src, size_t size) {
  8020cb:	55                   	push   %ebp
  8020cc:	89 e5                	mov    %esp,%ebp
  8020ce:	56                   	push   %esi
  8020cf:	53                   	push   %ebx
  8020d0:	8b 75 08             	mov    0x8(%ebp),%esi
  8020d3:	8b 55 0c             	mov    0xc(%ebp),%edx
  8020d6:	8b 5d 10             	mov    0x10(%ebp),%ebx
  8020d9:	b9 00 00 00 00       	mov    $0x0,%ecx
  8020de:	eb 0c                	jmp    8020ec <strncpy+0x21>
	size_t i;
	char *ret;

	ret = dst;
	for (i = 0; i < size; i++) {
		*dst++ = *src;
  8020e0:	8a 02                	mov    (%edx),%al
  8020e2:	88 04 31             	mov    %al,(%ecx,%esi,1)
		// If strlen(src) < size, null-pad 'dst' out to 'size' chars
		if (*src != '\0')
			src++;
  8020e5:	80 3a 01             	cmpb   $0x1,(%edx)
  8020e8:	83 da ff             	sbb    $0xffffffff,%edx
strncpy(char *dst, const char *src, size_t size) {
	size_t i;
	char *ret;

	ret = dst;
	for (i = 0; i < size; i++) {
  8020eb:	41                   	inc    %ecx
  8020ec:	39 d9                	cmp    %ebx,%ecx
  8020ee:	75 f0                	jne    8020e0 <strncpy+0x15>
		// If strlen(src) < size, null-pad 'dst' out to 'size' chars
		if (*src != '\0')
			src++;
	}
	return ret;
}
  8020f0:	89 f0                	mov    %esi,%eax
  8020f2:	5b                   	pop    %ebx
  8020f3:	5e                   	pop    %esi
  8020f4:	c9                   	leave  
  8020f5:	c3                   	ret    

008020f6 <strlcpy>:

size_t
strlcpy(char *dst, const char *src, size_t size)
{
  8020f6:	55                   	push   %ebp
  8020f7:	89 e5                	mov    %esp,%ebp
  8020f9:	56                   	push   %esi
  8020fa:	53                   	push   %ebx
  8020fb:	8b 75 08             	mov    0x8(%ebp),%esi
  8020fe:	8b 5d 0c             	mov    0xc(%ebp),%ebx
  802101:	8b 4d 10             	mov    0x10(%ebp),%ecx
	char *dst_in;

	dst_in = dst;
	if (size > 0) {
  802104:	85 c9                	test   %ecx,%ecx
  802106:	75 04                	jne    80210c <strlcpy+0x16>
  802108:	89 f0                	mov    %esi,%eax
  80210a:	eb 14                	jmp    802120 <strlcpy+0x2a>
  80210c:	89 f0                	mov    %esi,%eax
  80210e:	eb 04                	jmp    802114 <strlcpy+0x1e>
		while (--size > 0 && *src != '\0')
			*dst++ = *src++;
  802110:	88 10                	mov    %dl,(%eax)
  802112:	40                   	inc    %eax
  802113:	43                   	inc    %ebx
{
	char *dst_in;

	dst_in = dst;
	if (size > 0) {
		while (--size > 0 && *src != '\0')
  802114:	49                   	dec    %ecx
  802115:	74 06                	je     80211d <strlcpy+0x27>
  802117:	8a 13                	mov    (%ebx),%dl
  802119:	84 d2                	test   %dl,%dl
  80211b:	75 f3                	jne    802110 <strlcpy+0x1a>
			*dst++ = *src++;
		*dst = '\0';
  80211d:	c6 00 00             	movb   $0x0,(%eax)
  802120:	29 f0                	sub    %esi,%eax
	}
	return dst - dst_in;
}
  802122:	5b                   	pop    %ebx
  802123:	5e                   	pop    %esi
  802124:	c9                   	leave  
  802125:	c3                   	ret    

00802126 <strcmp>:

int
strcmp(const char *p, const char *q)
{
  802126:	55                   	push   %ebp
  802127:	89 e5                	mov    %esp,%ebp
  802129:	8b 55 08             	mov    0x8(%ebp),%edx
  80212c:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  80212f:	eb 02                	jmp    802133 <strcmp+0xd>
	while (*p && *p == *q)
		p++, q++;
  802131:	42                   	inc    %edx
  802132:	41                   	inc    %ecx
}

int
strcmp(const char *p, const char *q)
{
	while (*p && *p == *q)
  802133:	8a 02                	mov    (%edx),%al
  802135:	84 c0                	test   %al,%al
  802137:	74 04                	je     80213d <strcmp+0x17>
  802139:	3a 01                	cmp    (%ecx),%al
  80213b:	74 f4                	je     802131 <strcmp+0xb>
  80213d:	0f b6 c0             	movzbl %al,%eax
  802140:	0f b6 11             	movzbl (%ecx),%edx
  802143:	29 d0                	sub    %edx,%eax
		p++, q++;
	return (int) ((unsigned char) *p - (unsigned char) *q);
}
  802145:	c9                   	leave  
  802146:	c3                   	ret    

00802147 <strncmp>:

int
strncmp(const char *p, const char *q, size_t n)
{
  802147:	55                   	push   %ebp
  802148:	89 e5                	mov    %esp,%ebp
  80214a:	53                   	push   %ebx
  80214b:	8b 4d 08             	mov    0x8(%ebp),%ecx
  80214e:	8b 5d 0c             	mov    0xc(%ebp),%ebx
  802151:	8b 55 10             	mov    0x10(%ebp),%edx
  802154:	eb 03                	jmp    802159 <strncmp+0x12>
	while (n > 0 && *p && *p == *q)
		n--, p++, q++;
  802156:	4a                   	dec    %edx
  802157:	41                   	inc    %ecx
  802158:	43                   	inc    %ebx
}

int
strncmp(const char *p, const char *q, size_t n)
{
	while (n > 0 && *p && *p == *q)
  802159:	85 d2                	test   %edx,%edx
  80215b:	75 07                	jne    802164 <strncmp+0x1d>
  80215d:	b8 00 00 00 00       	mov    $0x0,%eax
  802162:	eb 14                	jmp    802178 <strncmp+0x31>
  802164:	8a 01                	mov    (%ecx),%al
  802166:	84 c0                	test   %al,%al
  802168:	74 04                	je     80216e <strncmp+0x27>
  80216a:	3a 03                	cmp    (%ebx),%al
  80216c:	74 e8                	je     802156 <strncmp+0xf>
		n--, p++, q++;
	if (n == 0)
		return 0;
	else
		return (int) ((unsigned char) *p - (unsigned char) *q);
  80216e:	0f b6 d0             	movzbl %al,%edx
  802171:	0f b6 03             	movzbl (%ebx),%eax
  802174:	29 c2                	sub    %eax,%edx
  802176:	89 d0                	mov    %edx,%eax
}
  802178:	5b                   	pop    %ebx
  802179:	c9                   	leave  
  80217a:	c3                   	ret    

0080217b <strchr>:

// Return a pointer to the first occurrence of 'c' in 's',
// or a null pointer if the string has no 'c'.
char *
strchr(const char *s, char c)
{
  80217b:	55                   	push   %ebp
  80217c:	89 e5                	mov    %esp,%ebp
  80217e:	8b 45 08             	mov    0x8(%ebp),%eax
  802181:	8a 4d 0c             	mov    0xc(%ebp),%cl
  802184:	eb 05                	jmp    80218b <strchr+0x10>
	for (; *s; s++)
		if (*s == c)
  802186:	38 ca                	cmp    %cl,%dl
  802188:	74 0c                	je     802196 <strchr+0x1b>
// Return a pointer to the first occurrence of 'c' in 's',
// or a null pointer if the string has no 'c'.
char *
strchr(const char *s, char c)
{
	for (; *s; s++)
  80218a:	40                   	inc    %eax
  80218b:	8a 10                	mov    (%eax),%dl
  80218d:	84 d2                	test   %dl,%dl
  80218f:	75 f5                	jne    802186 <strchr+0xb>
  802191:	b8 00 00 00 00       	mov    $0x0,%eax
		if (*s == c)
			return (char *) s;
	return 0;
}
  802196:	c9                   	leave  
  802197:	c3                   	ret    

00802198 <strfind>:

// Return a pointer to the first occurrence of 'c' in 's',
// or a pointer to the string-ending null character if the string has no 'c'.
char *
strfind(const char *s, char c)
{
  802198:	55                   	push   %ebp
  802199:	89 e5                	mov    %esp,%ebp
  80219b:	8b 45 08             	mov    0x8(%ebp),%eax
  80219e:	8a 4d 0c             	mov    0xc(%ebp),%cl
  8021a1:	eb 05                	jmp    8021a8 <strfind+0x10>
	for (; *s; s++)
		if (*s == c)
  8021a3:	38 ca                	cmp    %cl,%dl
  8021a5:	74 07                	je     8021ae <strfind+0x16>
// Return a pointer to the first occurrence of 'c' in 's',
// or a pointer to the string-ending null character if the string has no 'c'.
char *
strfind(const char *s, char c)
{
	for (; *s; s++)
  8021a7:	40                   	inc    %eax
  8021a8:	8a 10                	mov    (%eax),%dl
  8021aa:	84 d2                	test   %dl,%dl
  8021ac:	75 f5                	jne    8021a3 <strfind+0xb>
		if (*s == c)
			break;
	return (char *) s;
}
  8021ae:	c9                   	leave  
  8021af:	c3                   	ret    

008021b0 <memset>:

#if ASM
void *
memset(void *v, int c, size_t n)
{
  8021b0:	55                   	push   %ebp
  8021b1:	89 e5                	mov    %esp,%ebp
  8021b3:	57                   	push   %edi
  8021b4:	56                   	push   %esi
  8021b5:	53                   	push   %ebx
  8021b6:	8b 7d 08             	mov    0x8(%ebp),%edi
  8021b9:	8b 45 0c             	mov    0xc(%ebp),%eax
  8021bc:	8b 5d 10             	mov    0x10(%ebp),%ebx
	char *p;

	if (n == 0)
  8021bf:	85 db                	test   %ebx,%ebx
  8021c1:	74 36                	je     8021f9 <memset+0x49>
		return v;
	if ((int)v%4 == 0 && n%4 == 0) {
  8021c3:	f7 c7 03 00 00 00    	test   $0x3,%edi
  8021c9:	75 29                	jne    8021f4 <memset+0x44>
  8021cb:	f6 c3 03             	test   $0x3,%bl
  8021ce:	75 24                	jne    8021f4 <memset+0x44>
		c &= 0xFF;
  8021d0:	0f b6 d0             	movzbl %al,%edx
		c = (c<<24)|(c<<16)|(c<<8)|c;
		asm volatile("cld; rep stosl\n"
  8021d3:	89 d6                	mov    %edx,%esi
  8021d5:	c1 e6 08             	shl    $0x8,%esi
  8021d8:	89 d0                	mov    %edx,%eax
  8021da:	c1 e0 18             	shl    $0x18,%eax
  8021dd:	89 d1                	mov    %edx,%ecx
  8021df:	c1 e1 10             	shl    $0x10,%ecx
  8021e2:	09 c8                	or     %ecx,%eax
  8021e4:	09 c2                	or     %eax,%edx
  8021e6:	89 f0                	mov    %esi,%eax
  8021e8:	09 d0                	or     %edx,%eax
  8021ea:	89 d9                	mov    %ebx,%ecx
  8021ec:	c1 e9 02             	shr    $0x2,%ecx
  8021ef:	fc                   	cld    
  8021f0:	f3 ab                	rep stos %eax,%es:(%edi)
  8021f2:	eb 05                	jmp    8021f9 <memset+0x49>
			:: "D" (v), "a" (c), "c" (n/4)
			: "cc", "memory");
	} else
		asm volatile("cld; rep stosb\n"
  8021f4:	89 d9                	mov    %ebx,%ecx
  8021f6:	fc                   	cld    
  8021f7:	f3 aa                	rep stos %al,%es:(%edi)
			:: "D" (v), "a" (c), "c" (n)
			: "cc", "memory");
	return v;
}
  8021f9:	89 f8                	mov    %edi,%eax
  8021fb:	5b                   	pop    %ebx
  8021fc:	5e                   	pop    %esi
  8021fd:	5f                   	pop    %edi
  8021fe:	c9                   	leave  
  8021ff:	c3                   	ret    

00802200 <memmove>:

void *
memmove(void *dst, const void *src, size_t n)
{
  802200:	55                   	push   %ebp
  802201:	89 e5                	mov    %esp,%ebp
  802203:	57                   	push   %edi
  802204:	56                   	push   %esi
  802205:	8b 45 08             	mov    0x8(%ebp),%eax
  802208:	8b 4d 10             	mov    0x10(%ebp),%ecx
	const char *s;
	char *d;

	s = src;
  80220b:	8b 75 0c             	mov    0xc(%ebp),%esi
	d = dst;
  80220e:	89 c7                	mov    %eax,%edi
	if (s < d && s + n > d) {
  802210:	39 c6                	cmp    %eax,%esi
  802212:	73 36                	jae    80224a <memmove+0x4a>
  802214:	8d 14 0e             	lea    (%esi,%ecx,1),%edx
  802217:	39 d0                	cmp    %edx,%eax
  802219:	73 2f                	jae    80224a <memmove+0x4a>
		s += n;
		d += n;
  80221b:	8d 34 08             	lea    (%eax,%ecx,1),%esi
		if ((int)s%4 == 0 && (int)d%4 == 0 && n%4 == 0)
  80221e:	f6 c2 03             	test   $0x3,%dl
  802221:	75 1b                	jne    80223e <memmove+0x3e>
  802223:	f7 c6 03 00 00 00    	test   $0x3,%esi
  802229:	75 13                	jne    80223e <memmove+0x3e>
  80222b:	f6 c1 03             	test   $0x3,%cl
  80222e:	75 0e                	jne    80223e <memmove+0x3e>
			asm volatile("std; rep movsl\n"
  802230:	8d 7e fc             	lea    -0x4(%esi),%edi
  802233:	8d 72 fc             	lea    -0x4(%edx),%esi
  802236:	c1 e9 02             	shr    $0x2,%ecx
  802239:	fd                   	std    
  80223a:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)
  80223c:	eb 09                	jmp    802247 <memmove+0x47>
				:: "D" (d-4), "S" (s-4), "c" (n/4) : "cc", "memory");
		else
			asm volatile("std; rep movsb\n"
  80223e:	8d 7e ff             	lea    -0x1(%esi),%edi
  802241:	8d 72 ff             	lea    -0x1(%edx),%esi
  802244:	fd                   	std    
  802245:	f3 a4                	rep movsb %ds:(%esi),%es:(%edi)
				:: "D" (d-1), "S" (s-1), "c" (n) : "cc", "memory");
		// Some versions of GCC rely on DF being clear
		asm volatile("cld" ::: "cc");
  802247:	fc                   	cld    
  802248:	eb 20                	jmp    80226a <memmove+0x6a>
	} else {
		if ((int)s%4 == 0 && (int)d%4 == 0 && n%4 == 0)
  80224a:	f7 c6 03 00 00 00    	test   $0x3,%esi
  802250:	75 15                	jne    802267 <memmove+0x67>
  802252:	f7 c7 03 00 00 00    	test   $0x3,%edi
  802258:	75 0d                	jne    802267 <memmove+0x67>
  80225a:	f6 c1 03             	test   $0x3,%cl
  80225d:	75 08                	jne    802267 <memmove+0x67>
			asm volatile("cld; rep movsl\n"
  80225f:	c1 e9 02             	shr    $0x2,%ecx
  802262:	fc                   	cld    
  802263:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)
  802265:	eb 03                	jmp    80226a <memmove+0x6a>
				:: "D" (d), "S" (s), "c" (n/4) : "cc", "memory");
		else
			asm volatile("cld; rep movsb\n"
  802267:	fc                   	cld    
  802268:	f3 a4                	rep movsb %ds:(%esi),%es:(%edi)
				:: "D" (d), "S" (s), "c" (n) : "cc", "memory");
	}
	return dst;
}
  80226a:	5e                   	pop    %esi
  80226b:	5f                   	pop    %edi
  80226c:	c9                   	leave  
  80226d:	c3                   	ret    

0080226e <memcpy>:
}
#endif

void *
memcpy(void *dst, const void *src, size_t n)
{
  80226e:	55                   	push   %ebp
  80226f:	89 e5                	mov    %esp,%ebp
	return memmove(dst, src, n);
  802271:	ff 75 10             	pushl  0x10(%ebp)
  802274:	ff 75 0c             	pushl  0xc(%ebp)
  802277:	ff 75 08             	pushl  0x8(%ebp)
  80227a:	e8 81 ff ff ff       	call   802200 <memmove>
}
  80227f:	c9                   	leave  
  802280:	c3                   	ret    

00802281 <memcmp>:

int
memcmp(const void *v1, const void *v2, size_t n)
{
  802281:	55                   	push   %ebp
  802282:	89 e5                	mov    %esp,%ebp
  802284:	53                   	push   %ebx
  802285:	83 ec 04             	sub    $0x4,%esp
  802288:	8b 45 10             	mov    0x10(%ebp),%eax
	const uint8_t *s1 = (const uint8_t *) v1;
  80228b:	8b 55 08             	mov    0x8(%ebp),%edx
	const uint8_t *s2 = (const uint8_t *) v2;
  80228e:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  802291:	eb 1b                	jmp    8022ae <memcmp+0x2d>

	while (n-- > 0) {
		if (*s1 != *s2)
  802293:	8a 1a                	mov    (%edx),%bl
  802295:	88 5d fb             	mov    %bl,-0x5(%ebp)
  802298:	8a 19                	mov    (%ecx),%bl
  80229a:	38 5d fb             	cmp    %bl,-0x5(%ebp)
  80229d:	74 0d                	je     8022ac <memcmp+0x2b>
			return (int) *s1 - (int) *s2;
  80229f:	0f b6 55 fb          	movzbl -0x5(%ebp),%edx
  8022a3:	0f b6 c3             	movzbl %bl,%eax
  8022a6:	29 c2                	sub    %eax,%edx
  8022a8:	89 d0                	mov    %edx,%eax
  8022aa:	eb 0d                	jmp    8022b9 <memcmp+0x38>
		s1++, s2++;
  8022ac:	42                   	inc    %edx
  8022ad:	41                   	inc    %ecx
memcmp(const void *v1, const void *v2, size_t n)
{
	const uint8_t *s1 = (const uint8_t *) v1;
	const uint8_t *s2 = (const uint8_t *) v2;

	while (n-- > 0) {
  8022ae:	48                   	dec    %eax
  8022af:	83 f8 ff             	cmp    $0xffffffff,%eax
  8022b2:	75 df                	jne    802293 <memcmp+0x12>
  8022b4:	b8 00 00 00 00       	mov    $0x0,%eax
			return (int) *s1 - (int) *s2;
		s1++, s2++;
	}

	return 0;
}
  8022b9:	83 c4 04             	add    $0x4,%esp
  8022bc:	5b                   	pop    %ebx
  8022bd:	c9                   	leave  
  8022be:	c3                   	ret    

008022bf <memfind>:

void *
memfind(const void *s, int c, size_t n)
{
  8022bf:	55                   	push   %ebp
  8022c0:	89 e5                	mov    %esp,%ebp
  8022c2:	8b 45 08             	mov    0x8(%ebp),%eax
  8022c5:	8b 4d 0c             	mov    0xc(%ebp),%ecx
	const void *ends = (const char *) s + n;
  8022c8:	89 c2                	mov    %eax,%edx
  8022ca:	03 55 10             	add    0x10(%ebp),%edx
  8022cd:	eb 05                	jmp    8022d4 <memfind+0x15>
	for (; s < ends; s++)
		if (*(const unsigned char *) s == (unsigned char) c)
  8022cf:	38 08                	cmp    %cl,(%eax)
  8022d1:	74 05                	je     8022d8 <memfind+0x19>

void *
memfind(const void *s, int c, size_t n)
{
	const void *ends = (const char *) s + n;
	for (; s < ends; s++)
  8022d3:	40                   	inc    %eax
  8022d4:	39 d0                	cmp    %edx,%eax
  8022d6:	72 f7                	jb     8022cf <memfind+0x10>
		if (*(const unsigned char *) s == (unsigned char) c)
			break;
	return (void *) s;
}
  8022d8:	c9                   	leave  
  8022d9:	c3                   	ret    

008022da <strtol>:

long
strtol(const char *s, char **endptr, int base)
{
  8022da:	55                   	push   %ebp
  8022db:	89 e5                	mov    %esp,%ebp
  8022dd:	57                   	push   %edi
  8022de:	56                   	push   %esi
  8022df:	53                   	push   %ebx
  8022e0:	83 ec 04             	sub    $0x4,%esp
  8022e3:	8b 4d 08             	mov    0x8(%ebp),%ecx
  8022e6:	8b 75 10             	mov    0x10(%ebp),%esi
  8022e9:	eb 01                	jmp    8022ec <strtol+0x12>
	int neg = 0;
	long val = 0;

	// gobble initial whitespace
	while (*s == ' ' || *s == '\t')
		s++;
  8022eb:	41                   	inc    %ecx
{
	int neg = 0;
	long val = 0;

	// gobble initial whitespace
	while (*s == ' ' || *s == '\t')
  8022ec:	8a 01                	mov    (%ecx),%al
  8022ee:	3c 20                	cmp    $0x20,%al
  8022f0:	74 f9                	je     8022eb <strtol+0x11>
  8022f2:	3c 09                	cmp    $0x9,%al
  8022f4:	74 f5                	je     8022eb <strtol+0x11>
		s++;

	// plus/minus sign
	if (*s == '+')
  8022f6:	3c 2b                	cmp    $0x2b,%al
  8022f8:	75 0a                	jne    802304 <strtol+0x2a>
		s++;
  8022fa:	41                   	inc    %ecx
  8022fb:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  802302:	eb 17                	jmp    80231b <strtol+0x41>
	else if (*s == '-')
  802304:	3c 2d                	cmp    $0x2d,%al
  802306:	74 09                	je     802311 <strtol+0x37>
  802308:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  80230f:	eb 0a                	jmp    80231b <strtol+0x41>
		s++, neg = 1;
  802311:	8d 49 01             	lea    0x1(%ecx),%ecx
  802314:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)

	// hex or octal base prefix
	if ((base == 0 || base == 16) && (s[0] == '0' && s[1] == 'x'))
  80231b:	85 f6                	test   %esi,%esi
  80231d:	74 05                	je     802324 <strtol+0x4a>
  80231f:	83 fe 10             	cmp    $0x10,%esi
  802322:	75 1a                	jne    80233e <strtol+0x64>
  802324:	8a 01                	mov    (%ecx),%al
  802326:	3c 30                	cmp    $0x30,%al
  802328:	75 10                	jne    80233a <strtol+0x60>
  80232a:	80 79 01 78          	cmpb   $0x78,0x1(%ecx)
  80232e:	75 0a                	jne    80233a <strtol+0x60>
		s += 2, base = 16;
  802330:	83 c1 02             	add    $0x2,%ecx
  802333:	be 10 00 00 00       	mov    $0x10,%esi
  802338:	eb 04                	jmp    80233e <strtol+0x64>
	else if (base == 0 && s[0] == '0')
  80233a:	85 f6                	test   %esi,%esi
  80233c:	74 07                	je     802345 <strtol+0x6b>
  80233e:	bf 00 00 00 00       	mov    $0x0,%edi
  802343:	eb 13                	jmp    802358 <strtol+0x7e>
  802345:	3c 30                	cmp    $0x30,%al
  802347:	74 07                	je     802350 <strtol+0x76>
  802349:	be 0a 00 00 00       	mov    $0xa,%esi
  80234e:	eb ee                	jmp    80233e <strtol+0x64>
		s++, base = 8;
  802350:	41                   	inc    %ecx
  802351:	be 08 00 00 00       	mov    $0x8,%esi
  802356:	eb e6                	jmp    80233e <strtol+0x64>

	// digits
	while (1) {
		int dig;

		if (*s >= '0' && *s <= '9')
  802358:	8a 11                	mov    (%ecx),%dl
  80235a:	88 d3                	mov    %dl,%bl
  80235c:	8d 42 d0             	lea    -0x30(%edx),%eax
  80235f:	3c 09                	cmp    $0x9,%al
  802361:	77 08                	ja     80236b <strtol+0x91>
			dig = *s - '0';
  802363:	0f be c2             	movsbl %dl,%eax
  802366:	8d 50 d0             	lea    -0x30(%eax),%edx
  802369:	eb 1c                	jmp    802387 <strtol+0xad>
		else if (*s >= 'a' && *s <= 'z')
  80236b:	8d 43 9f             	lea    -0x61(%ebx),%eax
  80236e:	3c 19                	cmp    $0x19,%al
  802370:	77 08                	ja     80237a <strtol+0xa0>
			dig = *s - 'a' + 10;
  802372:	0f be c2             	movsbl %dl,%eax
  802375:	8d 50 a9             	lea    -0x57(%eax),%edx
  802378:	eb 0d                	jmp    802387 <strtol+0xad>
		else if (*s >= 'A' && *s <= 'Z')
  80237a:	8d 43 bf             	lea    -0x41(%ebx),%eax
  80237d:	3c 19                	cmp    $0x19,%al
  80237f:	77 15                	ja     802396 <strtol+0xbc>
			dig = *s - 'A' + 10;
  802381:	0f be c2             	movsbl %dl,%eax
  802384:	8d 50 c9             	lea    -0x37(%eax),%edx
		else
			break;
		if (dig >= base)
  802387:	39 f2                	cmp    %esi,%edx
  802389:	7d 0b                	jge    802396 <strtol+0xbc>
			break;
		s++, val = (val * base) + dig;
  80238b:	41                   	inc    %ecx
  80238c:	89 f8                	mov    %edi,%eax
  80238e:	0f af c6             	imul   %esi,%eax
  802391:	8d 3c 02             	lea    (%edx,%eax,1),%edi
  802394:	eb c2                	jmp    802358 <strtol+0x7e>
		// we don't properly detect overflow!
	}
  802396:	89 f8                	mov    %edi,%eax

	if (endptr)
  802398:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
  80239c:	74 05                	je     8023a3 <strtol+0xc9>
		*endptr = (char *) s;
  80239e:	8b 55 0c             	mov    0xc(%ebp),%edx
  8023a1:	89 0a                	mov    %ecx,(%edx)
	return (neg ? -val : val);
  8023a3:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
  8023a7:	74 04                	je     8023ad <strtol+0xd3>
  8023a9:	89 c7                	mov    %eax,%edi
  8023ab:	f7 df                	neg    %edi
}
  8023ad:	89 f8                	mov    %edi,%eax
  8023af:	83 c4 04             	add    $0x4,%esp
  8023b2:	5b                   	pop    %ebx
  8023b3:	5e                   	pop    %esi
  8023b4:	5f                   	pop    %edi
  8023b5:	c9                   	leave  
  8023b6:	c3                   	ret    
	...

008023b8 <sys_cgetc>:
	syscall(SYS_cputs, 0, (uint32_t)s, len, 0, 0, 0);
}

int
sys_cgetc(void)
{
  8023b8:	55                   	push   %ebp
  8023b9:	89 e5                	mov    %esp,%ebp
  8023bb:	57                   	push   %edi
  8023bc:	56                   	push   %esi
  8023bd:	53                   	push   %ebx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  8023be:	b8 01 00 00 00       	mov    $0x1,%eax
  8023c3:	bf 00 00 00 00       	mov    $0x0,%edi
  8023c8:	89 fa                	mov    %edi,%edx
  8023ca:	89 f9                	mov    %edi,%ecx
  8023cc:	89 fb                	mov    %edi,%ebx
  8023ce:	89 fe                	mov    %edi,%esi
  8023d0:	cd 30                	int    $0x30

int
sys_cgetc(void)
{
	return syscall(SYS_cgetc, 0, 0, 0, 0, 0, 0);
}
  8023d2:	5b                   	pop    %ebx
  8023d3:	5e                   	pop    %esi
  8023d4:	5f                   	pop    %edi
  8023d5:	c9                   	leave  
  8023d6:	c3                   	ret    

008023d7 <sys_cputs>:
	return ret;
}

void
sys_cputs(const char *s, size_t len)
{
  8023d7:	55                   	push   %ebp
  8023d8:	89 e5                	mov    %esp,%ebp
  8023da:	57                   	push   %edi
  8023db:	56                   	push   %esi
  8023dc:	53                   	push   %ebx
  8023dd:	83 ec 04             	sub    $0x4,%esp
  8023e0:	8b 55 08             	mov    0x8(%ebp),%edx
  8023e3:	8b 4d 0c             	mov    0xc(%ebp),%ecx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  8023e6:	bf 00 00 00 00       	mov    $0x0,%edi
  8023eb:	89 f8                	mov    %edi,%eax
  8023ed:	89 fb                	mov    %edi,%ebx
  8023ef:	89 fe                	mov    %edi,%esi
  8023f1:	cd 30                	int    $0x30

void
sys_cputs(const char *s, size_t len)
{
	syscall(SYS_cputs, 0, (uint32_t)s, len, 0, 0, 0);
}
  8023f3:	83 c4 04             	add    $0x4,%esp
  8023f6:	5b                   	pop    %ebx
  8023f7:	5e                   	pop    %esi
  8023f8:	5f                   	pop    %edi
  8023f9:	c9                   	leave  
  8023fa:	c3                   	ret    

008023fb <sys_ipc_recv>:
	return syscall(SYS_ipc_try_send, 0, envid, value, (uint32_t) srcva, perm, 0);
}

int
sys_ipc_recv(void *dstva)
{
  8023fb:	55                   	push   %ebp
  8023fc:	89 e5                	mov    %esp,%ebp
  8023fe:	57                   	push   %edi
  8023ff:	56                   	push   %esi
  802400:	53                   	push   %ebx
  802401:	83 ec 0c             	sub    $0xc,%esp
  802404:	8b 55 08             	mov    0x8(%ebp),%edx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  802407:	b8 0d 00 00 00       	mov    $0xd,%eax
  80240c:	bf 00 00 00 00       	mov    $0x0,%edi
  802411:	89 f9                	mov    %edi,%ecx
  802413:	89 fb                	mov    %edi,%ebx
  802415:	89 fe                	mov    %edi,%esi
  802417:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  802419:	85 c0                	test   %eax,%eax
  80241b:	7e 17                	jle    802434 <sys_ipc_recv+0x39>
		panic("syscall %d returned %d (> 0)", num, ret);
  80241d:	83 ec 0c             	sub    $0xc,%esp
  802420:	50                   	push   %eax
  802421:	6a 0d                	push   $0xd
  802423:	68 bf 40 80 00       	push   $0x8040bf
  802428:	6a 23                	push   $0x23
  80242a:	68 dc 40 80 00       	push   $0x8040dc
  80242f:	e8 6c f6 ff ff       	call   801aa0 <_panic>

int
sys_ipc_recv(void *dstva)
{
	return syscall(SYS_ipc_recv, 1, (uint32_t)dstva, 0, 0, 0, 0);
}
  802434:	8d 65 f4             	lea    -0xc(%ebp),%esp
  802437:	5b                   	pop    %ebx
  802438:	5e                   	pop    %esi
  802439:	5f                   	pop    %edi
  80243a:	c9                   	leave  
  80243b:	c3                   	ret    

0080243c <sys_ipc_try_send>:
	return syscall(SYS_env_set_pgfault_upcall, 1, envid, (uint32_t) upcall, 0, 0, 0);
}

int
sys_ipc_try_send(envid_t envid, uint32_t value, void *srcva, int perm)
{
  80243c:	55                   	push   %ebp
  80243d:	89 e5                	mov    %esp,%ebp
  80243f:	57                   	push   %edi
  802440:	56                   	push   %esi
  802441:	53                   	push   %ebx
  802442:	8b 55 08             	mov    0x8(%ebp),%edx
  802445:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  802448:	8b 5d 10             	mov    0x10(%ebp),%ebx
  80244b:	8b 7d 14             	mov    0x14(%ebp),%edi
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  80244e:	b8 0c 00 00 00       	mov    $0xc,%eax
  802453:	be 00 00 00 00       	mov    $0x0,%esi
  802458:	cd 30                	int    $0x30

int
sys_ipc_try_send(envid_t envid, uint32_t value, void *srcva, int perm)
{
	return syscall(SYS_ipc_try_send, 0, envid, value, (uint32_t) srcva, perm, 0);
}
  80245a:	5b                   	pop    %ebx
  80245b:	5e                   	pop    %esi
  80245c:	5f                   	pop    %edi
  80245d:	c9                   	leave  
  80245e:	c3                   	ret    

0080245f <sys_env_set_pgfault_upcall>:
	return syscall(SYS_env_set_trapframe, 1, envid, (uint32_t) tf, 0, 0, 0);
}

int
sys_env_set_pgfault_upcall(envid_t envid, void *upcall)
{
  80245f:	55                   	push   %ebp
  802460:	89 e5                	mov    %esp,%ebp
  802462:	57                   	push   %edi
  802463:	56                   	push   %esi
  802464:	53                   	push   %ebx
  802465:	83 ec 0c             	sub    $0xc,%esp
  802468:	8b 55 08             	mov    0x8(%ebp),%edx
  80246b:	8b 4d 0c             	mov    0xc(%ebp),%ecx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  80246e:	b8 0a 00 00 00       	mov    $0xa,%eax
  802473:	bf 00 00 00 00       	mov    $0x0,%edi
  802478:	89 fb                	mov    %edi,%ebx
  80247a:	89 fe                	mov    %edi,%esi
  80247c:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  80247e:	85 c0                	test   %eax,%eax
  802480:	7e 17                	jle    802499 <sys_env_set_pgfault_upcall+0x3a>
		panic("syscall %d returned %d (> 0)", num, ret);
  802482:	83 ec 0c             	sub    $0xc,%esp
  802485:	50                   	push   %eax
  802486:	6a 0a                	push   $0xa
  802488:	68 bf 40 80 00       	push   $0x8040bf
  80248d:	6a 23                	push   $0x23
  80248f:	68 dc 40 80 00       	push   $0x8040dc
  802494:	e8 07 f6 ff ff       	call   801aa0 <_panic>

int
sys_env_set_pgfault_upcall(envid_t envid, void *upcall)
{
	return syscall(SYS_env_set_pgfault_upcall, 1, envid, (uint32_t) upcall, 0, 0, 0);
}
  802499:	8d 65 f4             	lea    -0xc(%ebp),%esp
  80249c:	5b                   	pop    %ebx
  80249d:	5e                   	pop    %esi
  80249e:	5f                   	pop    %edi
  80249f:	c9                   	leave  
  8024a0:	c3                   	ret    

008024a1 <sys_env_set_trapframe>:
	return syscall(SYS_env_set_status, 1, envid, status, 0, 0, 0);
}

int
sys_env_set_trapframe(envid_t envid, struct Trapframe *tf)
{
  8024a1:	55                   	push   %ebp
  8024a2:	89 e5                	mov    %esp,%ebp
  8024a4:	57                   	push   %edi
  8024a5:	56                   	push   %esi
  8024a6:	53                   	push   %ebx
  8024a7:	83 ec 0c             	sub    $0xc,%esp
  8024aa:	8b 55 08             	mov    0x8(%ebp),%edx
  8024ad:	8b 4d 0c             	mov    0xc(%ebp),%ecx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  8024b0:	b8 09 00 00 00       	mov    $0x9,%eax
  8024b5:	bf 00 00 00 00       	mov    $0x0,%edi
  8024ba:	89 fb                	mov    %edi,%ebx
  8024bc:	89 fe                	mov    %edi,%esi
  8024be:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  8024c0:	85 c0                	test   %eax,%eax
  8024c2:	7e 17                	jle    8024db <sys_env_set_trapframe+0x3a>
		panic("syscall %d returned %d (> 0)", num, ret);
  8024c4:	83 ec 0c             	sub    $0xc,%esp
  8024c7:	50                   	push   %eax
  8024c8:	6a 09                	push   $0x9
  8024ca:	68 bf 40 80 00       	push   $0x8040bf
  8024cf:	6a 23                	push   $0x23
  8024d1:	68 dc 40 80 00       	push   $0x8040dc
  8024d6:	e8 c5 f5 ff ff       	call   801aa0 <_panic>

int
sys_env_set_trapframe(envid_t envid, struct Trapframe *tf)
{
	return syscall(SYS_env_set_trapframe, 1, envid, (uint32_t) tf, 0, 0, 0);
}
  8024db:	8d 65 f4             	lea    -0xc(%ebp),%esp
  8024de:	5b                   	pop    %ebx
  8024df:	5e                   	pop    %esi
  8024e0:	5f                   	pop    %edi
  8024e1:	c9                   	leave  
  8024e2:	c3                   	ret    

008024e3 <sys_env_set_status>:

// sys_exofork is inlined in lib.h

int
sys_env_set_status(envid_t envid, int status)
{
  8024e3:	55                   	push   %ebp
  8024e4:	89 e5                	mov    %esp,%ebp
  8024e6:	57                   	push   %edi
  8024e7:	56                   	push   %esi
  8024e8:	53                   	push   %ebx
  8024e9:	83 ec 0c             	sub    $0xc,%esp
  8024ec:	8b 55 08             	mov    0x8(%ebp),%edx
  8024ef:	8b 4d 0c             	mov    0xc(%ebp),%ecx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  8024f2:	b8 08 00 00 00       	mov    $0x8,%eax
  8024f7:	bf 00 00 00 00       	mov    $0x0,%edi
  8024fc:	89 fb                	mov    %edi,%ebx
  8024fe:	89 fe                	mov    %edi,%esi
  802500:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  802502:	85 c0                	test   %eax,%eax
  802504:	7e 17                	jle    80251d <sys_env_set_status+0x3a>
		panic("syscall %d returned %d (> 0)", num, ret);
  802506:	83 ec 0c             	sub    $0xc,%esp
  802509:	50                   	push   %eax
  80250a:	6a 08                	push   $0x8
  80250c:	68 bf 40 80 00       	push   $0x8040bf
  802511:	6a 23                	push   $0x23
  802513:	68 dc 40 80 00       	push   $0x8040dc
  802518:	e8 83 f5 ff ff       	call   801aa0 <_panic>

int
sys_env_set_status(envid_t envid, int status)
{
	return syscall(SYS_env_set_status, 1, envid, status, 0, 0, 0);
}
  80251d:	8d 65 f4             	lea    -0xc(%ebp),%esp
  802520:	5b                   	pop    %ebx
  802521:	5e                   	pop    %esi
  802522:	5f                   	pop    %edi
  802523:	c9                   	leave  
  802524:	c3                   	ret    

00802525 <sys_page_unmap>:
	return syscall(SYS_page_map, 1, srcenv, (uint32_t) srcva, dstenv, (uint32_t) dstva, perm);
}

int
sys_page_unmap(envid_t envid, void *va)
{
  802525:	55                   	push   %ebp
  802526:	89 e5                	mov    %esp,%ebp
  802528:	57                   	push   %edi
  802529:	56                   	push   %esi
  80252a:	53                   	push   %ebx
  80252b:	83 ec 0c             	sub    $0xc,%esp
  80252e:	8b 55 08             	mov    0x8(%ebp),%edx
  802531:	8b 4d 0c             	mov    0xc(%ebp),%ecx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  802534:	b8 06 00 00 00       	mov    $0x6,%eax
  802539:	bf 00 00 00 00       	mov    $0x0,%edi
  80253e:	89 fb                	mov    %edi,%ebx
  802540:	89 fe                	mov    %edi,%esi
  802542:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  802544:	85 c0                	test   %eax,%eax
  802546:	7e 17                	jle    80255f <sys_page_unmap+0x3a>
		panic("syscall %d returned %d (> 0)", num, ret);
  802548:	83 ec 0c             	sub    $0xc,%esp
  80254b:	50                   	push   %eax
  80254c:	6a 06                	push   $0x6
  80254e:	68 bf 40 80 00       	push   $0x8040bf
  802553:	6a 23                	push   $0x23
  802555:	68 dc 40 80 00       	push   $0x8040dc
  80255a:	e8 41 f5 ff ff       	call   801aa0 <_panic>

int
sys_page_unmap(envid_t envid, void *va)
{
	return syscall(SYS_page_unmap, 1, envid, (uint32_t) va, 0, 0, 0);
}
  80255f:	8d 65 f4             	lea    -0xc(%ebp),%esp
  802562:	5b                   	pop    %ebx
  802563:	5e                   	pop    %esi
  802564:	5f                   	pop    %edi
  802565:	c9                   	leave  
  802566:	c3                   	ret    

00802567 <sys_page_map>:
	return syscall(SYS_page_alloc, 1, envid, (uint32_t) va, perm, 0, 0);
}

int
sys_page_map(envid_t srcenv, void *srcva, envid_t dstenv, void *dstva, int perm)
{
  802567:	55                   	push   %ebp
  802568:	89 e5                	mov    %esp,%ebp
  80256a:	57                   	push   %edi
  80256b:	56                   	push   %esi
  80256c:	53                   	push   %ebx
  80256d:	83 ec 0c             	sub    $0xc,%esp
  802570:	8b 55 08             	mov    0x8(%ebp),%edx
  802573:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  802576:	8b 5d 10             	mov    0x10(%ebp),%ebx
  802579:	8b 7d 14             	mov    0x14(%ebp),%edi
  80257c:	8b 75 18             	mov    0x18(%ebp),%esi
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  80257f:	b8 05 00 00 00       	mov    $0x5,%eax
  802584:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  802586:	85 c0                	test   %eax,%eax
  802588:	7e 17                	jle    8025a1 <sys_page_map+0x3a>
		panic("syscall %d returned %d (> 0)", num, ret);
  80258a:	83 ec 0c             	sub    $0xc,%esp
  80258d:	50                   	push   %eax
  80258e:	6a 05                	push   $0x5
  802590:	68 bf 40 80 00       	push   $0x8040bf
  802595:	6a 23                	push   $0x23
  802597:	68 dc 40 80 00       	push   $0x8040dc
  80259c:	e8 ff f4 ff ff       	call   801aa0 <_panic>

int
sys_page_map(envid_t srcenv, void *srcva, envid_t dstenv, void *dstva, int perm)
{
	return syscall(SYS_page_map, 1, srcenv, (uint32_t) srcva, dstenv, (uint32_t) dstva, perm);
}
  8025a1:	8d 65 f4             	lea    -0xc(%ebp),%esp
  8025a4:	5b                   	pop    %ebx
  8025a5:	5e                   	pop    %esi
  8025a6:	5f                   	pop    %edi
  8025a7:	c9                   	leave  
  8025a8:	c3                   	ret    

008025a9 <sys_page_alloc>:
	syscall(SYS_yield, 0, 0, 0, 0, 0, 0);
}

int
sys_page_alloc(envid_t envid, void *va, int perm)
{
  8025a9:	55                   	push   %ebp
  8025aa:	89 e5                	mov    %esp,%ebp
  8025ac:	57                   	push   %edi
  8025ad:	56                   	push   %esi
  8025ae:	53                   	push   %ebx
  8025af:	83 ec 0c             	sub    $0xc,%esp
  8025b2:	8b 55 08             	mov    0x8(%ebp),%edx
  8025b5:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  8025b8:	8b 5d 10             	mov    0x10(%ebp),%ebx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  8025bb:	b8 04 00 00 00       	mov    $0x4,%eax
  8025c0:	bf 00 00 00 00       	mov    $0x0,%edi
  8025c5:	89 fe                	mov    %edi,%esi
  8025c7:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  8025c9:	85 c0                	test   %eax,%eax
  8025cb:	7e 17                	jle    8025e4 <sys_page_alloc+0x3b>
		panic("syscall %d returned %d (> 0)", num, ret);
  8025cd:	83 ec 0c             	sub    $0xc,%esp
  8025d0:	50                   	push   %eax
  8025d1:	6a 04                	push   $0x4
  8025d3:	68 bf 40 80 00       	push   $0x8040bf
  8025d8:	6a 23                	push   $0x23
  8025da:	68 dc 40 80 00       	push   $0x8040dc
  8025df:	e8 bc f4 ff ff       	call   801aa0 <_panic>

int
sys_page_alloc(envid_t envid, void *va, int perm)
{
	return syscall(SYS_page_alloc, 1, envid, (uint32_t) va, perm, 0, 0);
}
  8025e4:	8d 65 f4             	lea    -0xc(%ebp),%esp
  8025e7:	5b                   	pop    %ebx
  8025e8:	5e                   	pop    %esi
  8025e9:	5f                   	pop    %edi
  8025ea:	c9                   	leave  
  8025eb:	c3                   	ret    

008025ec <sys_yield>:
	 return syscall(SYS_getenvid, 0, 0, 0, 0, 0, 0);
}

void
sys_yield(void)
{
  8025ec:	55                   	push   %ebp
  8025ed:	89 e5                	mov    %esp,%ebp
  8025ef:	57                   	push   %edi
  8025f0:	56                   	push   %esi
  8025f1:	53                   	push   %ebx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  8025f2:	b8 0b 00 00 00       	mov    $0xb,%eax
  8025f7:	bf 00 00 00 00       	mov    $0x0,%edi
  8025fc:	89 fa                	mov    %edi,%edx
  8025fe:	89 f9                	mov    %edi,%ecx
  802600:	89 fb                	mov    %edi,%ebx
  802602:	89 fe                	mov    %edi,%esi
  802604:	cd 30                	int    $0x30

void
sys_yield(void)
{
	syscall(SYS_yield, 0, 0, 0, 0, 0, 0);
}
  802606:	5b                   	pop    %ebx
  802607:	5e                   	pop    %esi
  802608:	5f                   	pop    %edi
  802609:	c9                   	leave  
  80260a:	c3                   	ret    

0080260b <sys_getenvid>:
	return syscall(SYS_env_destroy, 1, envid, 0, 0, 0, 0);
}

envid_t
sys_getenvid(void)
{
  80260b:	55                   	push   %ebp
  80260c:	89 e5                	mov    %esp,%ebp
  80260e:	57                   	push   %edi
  80260f:	56                   	push   %esi
  802610:	53                   	push   %ebx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  802611:	b8 02 00 00 00       	mov    $0x2,%eax
  802616:	bf 00 00 00 00       	mov    $0x0,%edi
  80261b:	89 fa                	mov    %edi,%edx
  80261d:	89 f9                	mov    %edi,%ecx
  80261f:	89 fb                	mov    %edi,%ebx
  802621:	89 fe                	mov    %edi,%esi
  802623:	cd 30                	int    $0x30

envid_t
sys_getenvid(void)
{
	 return syscall(SYS_getenvid, 0, 0, 0, 0, 0, 0);
}
  802625:	5b                   	pop    %ebx
  802626:	5e                   	pop    %esi
  802627:	5f                   	pop    %edi
  802628:	c9                   	leave  
  802629:	c3                   	ret    

0080262a <sys_env_destroy>:
	return syscall(SYS_cgetc, 0, 0, 0, 0, 0, 0);
}

int
sys_env_destroy(envid_t envid)
{
  80262a:	55                   	push   %ebp
  80262b:	89 e5                	mov    %esp,%ebp
  80262d:	57                   	push   %edi
  80262e:	56                   	push   %esi
  80262f:	53                   	push   %ebx
  802630:	83 ec 0c             	sub    $0xc,%esp
  802633:	8b 55 08             	mov    0x8(%ebp),%edx
	//
	// The last clause tells the assembler that this can
	// potentially change the condition codes and arbitrary
	// memory locations.

	asm volatile("int %1\n"
  802636:	b8 03 00 00 00       	mov    $0x3,%eax
  80263b:	bf 00 00 00 00       	mov    $0x0,%edi
  802640:	89 f9                	mov    %edi,%ecx
  802642:	89 fb                	mov    %edi,%ebx
  802644:	89 fe                	mov    %edi,%esi
  802646:	cd 30                	int    $0x30
		       "b" (a3),
		       "D" (a4),
		       "S" (a5)
		     : "cc", "memory");

	if(check && ret > 0)
  802648:	85 c0                	test   %eax,%eax
  80264a:	7e 17                	jle    802663 <sys_env_destroy+0x39>
		panic("syscall %d returned %d (> 0)", num, ret);
  80264c:	83 ec 0c             	sub    $0xc,%esp
  80264f:	50                   	push   %eax
  802650:	6a 03                	push   $0x3
  802652:	68 bf 40 80 00       	push   $0x8040bf
  802657:	6a 23                	push   $0x23
  802659:	68 dc 40 80 00       	push   $0x8040dc
  80265e:	e8 3d f4 ff ff       	call   801aa0 <_panic>

int
sys_env_destroy(envid_t envid)
{
	return syscall(SYS_env_destroy, 1, envid, 0, 0, 0, 0);
}
  802663:	8d 65 f4             	lea    -0xc(%ebp),%esp
  802666:	5b                   	pop    %ebx
  802667:	5e                   	pop    %esi
  802668:	5f                   	pop    %edi
  802669:	c9                   	leave  
  80266a:	c3                   	ret    
	...

0080266c <set_pgfault_handler>:
// at UXSTACKTOP), and tell the kernel to call the assembly-language
// _pgfault_upcall routine when a page fault occurs.
//
void
set_pgfault_handler(void (*handler)(struct UTrapframe *utf))
{
  80266c:	55                   	push   %ebp
  80266d:	89 e5                	mov    %esp,%ebp
  80266f:	83 ec 08             	sub    $0x8,%esp
	int r;

	if (_pgfault_handler == 0) {
  802672:	83 3d 10 a0 80 00 00 	cmpl   $0x0,0x80a010
  802679:	75 64                	jne    8026df <set_pgfault_handler+0x73>
		// First time through!
		// LAB 4: Your code here.
		r = sys_page_alloc(thisenv->env_id,
  80267b:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  802680:	8b 40 48             	mov    0x48(%eax),%eax
  802683:	83 ec 04             	sub    $0x4,%esp
  802686:	6a 07                	push   $0x7
  802688:	68 00 f0 bf ee       	push   $0xeebff000
  80268d:	50                   	push   %eax
  80268e:	e8 16 ff ff ff       	call   8025a9 <sys_page_alloc>
				(void*)(UXSTACKTOP - PGSIZE), PTE_U | PTE_P | PTE_W);
		if(r < 0)panic("set_pgfault_handler: sys_page_alloc failed!\n");
  802693:	83 c4 10             	add    $0x10,%esp
  802696:	85 c0                	test   %eax,%eax
  802698:	79 14                	jns    8026ae <set_pgfault_handler+0x42>
  80269a:	83 ec 04             	sub    $0x4,%esp
  80269d:	68 ec 40 80 00       	push   $0x8040ec
  8026a2:	6a 22                	push   $0x22
  8026a4:	68 55 41 80 00       	push   $0x804155
  8026a9:	e8 f2 f3 ff ff       	call   801aa0 <_panic>
		//from second time to pgfault upcall
		r = sys_env_set_pgfault_upcall(thisenv->env_id, (void *)_pgfault_upcall);
  8026ae:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  8026b3:	8b 40 48             	mov    0x48(%eax),%eax
  8026b6:	83 ec 08             	sub    $0x8,%esp
  8026b9:	68 ec 26 80 00       	push   $0x8026ec
  8026be:	50                   	push   %eax
  8026bf:	e8 9b fd ff ff       	call   80245f <sys_env_set_pgfault_upcall>
		if(r < 0)panic("set_pgfault_handler: sys_env_set_pgfault_upcall failed!\n");
  8026c4:	83 c4 10             	add    $0x10,%esp
  8026c7:	85 c0                	test   %eax,%eax
  8026c9:	79 14                	jns    8026df <set_pgfault_handler+0x73>
  8026cb:	83 ec 04             	sub    $0x4,%esp
  8026ce:	68 1c 41 80 00       	push   $0x80411c
  8026d3:	6a 25                	push   $0x25
  8026d5:	68 55 41 80 00       	push   $0x804155
  8026da:	e8 c1 f3 ff ff       	call   801aa0 <_panic>
		//panic("set_pgfault_handler not implemented");
	}

	// Save handler pointer for assembly to call.
	_pgfault_handler = handler;
  8026df:	8b 45 08             	mov    0x8(%ebp),%eax
  8026e2:	a3 10 a0 80 00       	mov    %eax,0x80a010
}
  8026e7:	c9                   	leave  
  8026e8:	c3                   	ret    
  8026e9:	00 00                	add    %al,(%eax)
	...

008026ec <_pgfault_upcall>:

.text
.globl _pgfault_upcall
_pgfault_upcall:
	// Call the C page fault handler.
	pushl %esp			// function argument: pointer to UTF
  8026ec:	54                   	push   %esp
	movl _pgfault_handler, %eax
  8026ed:	a1 10 a0 80 00       	mov    0x80a010,%eax
	call *%eax
  8026f2:	ff d0                	call   *%eax
	addl $4, %esp			// pop function argument
  8026f4:	83 c4 04             	add    $0x4,%esp
	// LAB 4: Your code here
	// Restore the trap-time registers.  After you do this, you
	// can no longer modify any general-purpose registers.
	// LAB 4: Your code here.
	// trap-time esp -= 4 to push trap-time eip into trap-time stack
	movl 0x30(%esp), %eax
  8026f7:	8b 44 24 30          	mov    0x30(%esp),%eax
	subl $0x4, %eax
  8026fb:	83 e8 04             	sub    $0x4,%eax
	movl %eax, 0x30(%esp)
  8026fe:	89 44 24 30          	mov    %eax,0x30(%esp)
	//push trap-time eip into trap-time stack
	movl 0x28(%esp), %ebx
  802702:	8b 5c 24 28          	mov    0x28(%esp),%ebx
	mov %ebx, (%eax)
  802706:	89 18                	mov    %ebx,(%eax)
	//restore trap-time registers
	addl $8, %esp
  802708:	83 c4 08             	add    $0x8,%esp
	popal
  80270b:	61                   	popa   
	// Restore eflags from the stack.  After you do this, you can
	// no longer use arithmetic operations or anything else that
	// modifies eflags.
	// LAB 4: Your code here.
	addl $4, %esp
  80270c:	83 c4 04             	add    $0x4,%esp
	popfl
  80270f:	9d                   	popf   
	// Switch back to the adjusted trap-time stack.
	// LAB 4: Your code here.
	popl %esp
  802710:	5c                   	pop    %esp
	// Return to re-execute the instruction that faulted.
	// LAB 4: Your code here.
	//ret: popl %eip
	ret
  802711:	c3                   	ret    
	...

00802714 <ipc_find_env>:
// Find the first environment of the given type.  We'll use this to
// find special environments.
// Returns 0 if no such environment exists.
envid_t
ipc_find_env(enum EnvType type)
{
  802714:	55                   	push   %ebp
  802715:	89 e5                	mov    %esp,%ebp
  802717:	53                   	push   %ebx
  802718:	8b 5d 08             	mov    0x8(%ebp),%ebx
  80271b:	b9 00 00 00 00       	mov    $0x0,%ecx
	int i;
	for (i = 0; i < NENV; i++)
		if (envs[i].env_type == type)
  802720:	8d 14 8d 00 00 00 00 	lea    0x0(,%ecx,4),%edx
  802727:	89 c8                	mov    %ecx,%eax
  802729:	c1 e0 07             	shl    $0x7,%eax
  80272c:	29 d0                	sub    %edx,%eax
  80272e:	89 c2                	mov    %eax,%edx
  802730:	8d 80 00 00 c0 ee    	lea    -0x11400000(%eax),%eax
  802736:	8b 40 50             	mov    0x50(%eax),%eax
  802739:	39 d8                	cmp    %ebx,%eax
  80273b:	75 0b                	jne    802748 <ipc_find_env+0x34>
			return envs[i].env_id;
  80273d:	8d 82 08 00 c0 ee    	lea    -0x113ffff8(%edx),%eax
  802743:	8b 40 40             	mov    0x40(%eax),%eax
  802746:	eb 0e                	jmp    802756 <ipc_find_env+0x42>
// Returns 0 if no such environment exists.
envid_t
ipc_find_env(enum EnvType type)
{
	int i;
	for (i = 0; i < NENV; i++)
  802748:	41                   	inc    %ecx
  802749:	81 f9 00 04 00 00    	cmp    $0x400,%ecx
  80274f:	75 cf                	jne    802720 <ipc_find_env+0xc>
  802751:	b8 00 00 00 00       	mov    $0x0,%eax
		if (envs[i].env_type == type)
			return envs[i].env_id;
	return 0;
}
  802756:	5b                   	pop    %ebx
  802757:	c9                   	leave  
  802758:	c3                   	ret    

00802759 <ipc_send>:
//   Use sys_yield() to be CPU-friendly.
//   If 'pg' is null, pass sys_ipc_try_send a value that it will understand
//   as meaning "no page".  (Zero is not the right value.)
void
ipc_send(envid_t to_env, uint32_t val, void *pg, int perm)
{
  802759:	55                   	push   %ebp
  80275a:	89 e5                	mov    %esp,%ebp
  80275c:	57                   	push   %edi
  80275d:	56                   	push   %esi
  80275e:	53                   	push   %ebx
  80275f:	83 ec 0c             	sub    $0xc,%esp
  802762:	8b 7d 0c             	mov    0xc(%ebp),%edi
  802765:	8b 5d 10             	mov    0x10(%ebp),%ebx
  802768:	8b 75 14             	mov    0x14(%ebp),%esi
	// LAB 4: Your code here.
	if (pg == NULL) {
  80276b:	85 db                	test   %ebx,%ebx
  80276d:	75 05                	jne    802774 <ipc_send+0x1b>
  80276f:	bb ff ff ff ff       	mov    $0xffffffff,%ebx
		pg = (void *)-1;
	}
	int r;
	while(1) {
		r = sys_ipc_try_send(to_env, val, pg, perm);
  802774:	56                   	push   %esi
  802775:	53                   	push   %ebx
  802776:	57                   	push   %edi
  802777:	ff 75 08             	pushl  0x8(%ebp)
  80277a:	e8 bd fc ff ff       	call   80243c <sys_ipc_try_send>
		if (r == 0) {		//success
  80277f:	83 c4 10             	add    $0x10,%esp
  802782:	85 c0                	test   %eax,%eax
  802784:	74 20                	je     8027a6 <ipc_send+0x4d>
			return;
		} else if (r == -E_IPC_NOT_RECV) {	
  802786:	83 f8 f9             	cmp    $0xfffffff9,%eax
  802789:	75 07                	jne    802792 <ipc_send+0x39>
			sys_yield();
  80278b:	e8 5c fe ff ff       	call   8025ec <sys_yield>
  802790:	eb e2                	jmp    802774 <ipc_send+0x1b>
		} else {			//other err
			panic("ipc_send: sys_ipc_try_send failed\n");
  802792:	83 ec 04             	sub    $0x4,%esp
  802795:	68 64 41 80 00       	push   $0x804164
  80279a:	6a 41                	push   $0x41
  80279c:	68 87 41 80 00       	push   $0x804187
  8027a1:	e8 fa f2 ff ff       	call   801aa0 <_panic>
		}
	}
}
  8027a6:	8d 65 f4             	lea    -0xc(%ebp),%esp
  8027a9:	5b                   	pop    %ebx
  8027aa:	5e                   	pop    %esi
  8027ab:	5f                   	pop    %edi
  8027ac:	c9                   	leave  
  8027ad:	c3                   	ret    

008027ae <ipc_recv>:
//   If 'pg' is null, pass sys_ipc_recv a value that it will understand
//   as meaning "no page".  (Zero is not the right value, since that's
//   a perfectly valid place to map a page.)
int32_t
ipc_recv(envid_t *from_env_store, void *pg, int *perm_store)
{
  8027ae:	55                   	push   %ebp
  8027af:	89 e5                	mov    %esp,%ebp
  8027b1:	56                   	push   %esi
  8027b2:	53                   	push   %ebx
  8027b3:	8b 5d 08             	mov    0x8(%ebp),%ebx
  8027b6:	8b 45 0c             	mov    0xc(%ebp),%eax
  8027b9:	8b 75 10             	mov    0x10(%ebp),%esi
	// LAB 4: Your code here.
	if (pg == NULL) {
  8027bc:	85 c0                	test   %eax,%eax
  8027be:	75 05                	jne    8027c5 <ipc_recv+0x17>
  8027c0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
		pg = (void *)-1;
	}
	int r = sys_ipc_recv(pg);
  8027c5:	83 ec 0c             	sub    $0xc,%esp
  8027c8:	50                   	push   %eax
  8027c9:	e8 2d fc ff ff       	call   8023fb <sys_ipc_recv>
	if (r < 0) {				
  8027ce:	83 c4 10             	add    $0x10,%esp
  8027d1:	85 c0                	test   %eax,%eax
  8027d3:	79 16                	jns    8027eb <ipc_recv+0x3d>
		if (from_env_store) *from_env_store = 0;
  8027d5:	85 db                	test   %ebx,%ebx
  8027d7:	74 06                	je     8027df <ipc_recv+0x31>
  8027d9:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
		if (perm_store) *perm_store = 0;
  8027df:	85 f6                	test   %esi,%esi
  8027e1:	74 2c                	je     80280f <ipc_recv+0x61>
  8027e3:	c7 06 00 00 00 00    	movl   $0x0,(%esi)
  8027e9:	eb 24                	jmp    80280f <ipc_recv+0x61>
		return r;
	}
	if (from_env_store)
  8027eb:	85 db                	test   %ebx,%ebx
  8027ed:	74 0a                	je     8027f9 <ipc_recv+0x4b>
		*from_env_store = thisenv->env_ipc_from;
  8027ef:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  8027f4:	8b 40 74             	mov    0x74(%eax),%eax
  8027f7:	89 03                	mov    %eax,(%ebx)
	if (perm_store)
  8027f9:	85 f6                	test   %esi,%esi
  8027fb:	74 0a                	je     802807 <ipc_recv+0x59>
		*perm_store = thisenv->env_ipc_perm;
  8027fd:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  802802:	8b 40 78             	mov    0x78(%eax),%eax
  802805:	89 06                	mov    %eax,(%esi)
	return thisenv->env_ipc_value;
  802807:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  80280c:	8b 40 70             	mov    0x70(%eax),%eax
}
  80280f:	8d 65 f8             	lea    -0x8(%ebp),%esp
  802812:	5b                   	pop    %ebx
  802813:	5e                   	pop    %esi
  802814:	c9                   	leave  
  802815:	c3                   	ret    
	...

00802818 <fsipc>:
// type: request code, passed as the simple integer IPC value.
// dstva: virtual address at which to receive reply page, 0 if none.
// Returns result from the file server.
static int
fsipc(unsigned type, void *dstva)
{
  802818:	55                   	push   %ebp
  802819:	89 e5                	mov    %esp,%ebp
  80281b:	56                   	push   %esi
  80281c:	53                   	push   %ebx
  80281d:	89 c3                	mov    %eax,%ebx
  80281f:	89 d6                	mov    %edx,%esi
	static envid_t fsenv;
	if (fsenv == 0)
  802821:	83 3d 00 a0 80 00 00 	cmpl   $0x0,0x80a000
  802828:	75 12                	jne    80283c <fsipc+0x24>
		fsenv = ipc_find_env(ENV_TYPE_FS);
  80282a:	83 ec 0c             	sub    $0xc,%esp
  80282d:	6a 01                	push   $0x1
  80282f:	e8 e0 fe ff ff       	call   802714 <ipc_find_env>
  802834:	a3 00 a0 80 00       	mov    %eax,0x80a000
  802839:	83 c4 10             	add    $0x10,%esp
	static_assert(sizeof(fsipcbuf) == PGSIZE);

	if (debug)
		cprintf("[%08x] fsipc %d %08x\n", thisenv->env_id, type, *(uint32_t *)&fsipcbuf);

	ipc_send(fsenv, type, &fsipcbuf, PTE_P | PTE_W | PTE_U);
  80283c:	6a 07                	push   $0x7
  80283e:	68 00 b0 80 00       	push   $0x80b000
  802843:	53                   	push   %ebx
  802844:	ff 35 00 a0 80 00    	pushl  0x80a000
  80284a:	e8 0a ff ff ff       	call   802759 <ipc_send>
	return ipc_recv(NULL, dstva, NULL);
  80284f:	83 c4 0c             	add    $0xc,%esp
  802852:	6a 00                	push   $0x0
  802854:	56                   	push   %esi
  802855:	6a 00                	push   $0x0
  802857:	e8 52 ff ff ff       	call   8027ae <ipc_recv>
}
  80285c:	8d 65 f8             	lea    -0x8(%ebp),%esp
  80285f:	5b                   	pop    %ebx
  802860:	5e                   	pop    %esi
  802861:	c9                   	leave  
  802862:	c3                   	ret    

00802863 <sync>:


// Synchronize disk with buffer cache
int
sync(void)
{
  802863:	55                   	push   %ebp
  802864:	89 e5                	mov    %esp,%ebp
  802866:	83 ec 08             	sub    $0x8,%esp
	// Ask the file server to update the disk
	// by writing any dirty blocks in the buffer cache.

	return fsipc(FSREQ_SYNC, NULL);
  802869:	ba 00 00 00 00       	mov    $0x0,%edx
  80286e:	b8 08 00 00 00       	mov    $0x8,%eax
  802873:	e8 a0 ff ff ff       	call   802818 <fsipc>
}
  802878:	c9                   	leave  
  802879:	c3                   	ret    

0080287a <devfile_trunc>:
}

// Truncate or extend an open file to 'size' bytes
static int
devfile_trunc(struct Fd *fd, off_t newsize)
{
  80287a:	55                   	push   %ebp
  80287b:	89 e5                	mov    %esp,%ebp
  80287d:	83 ec 08             	sub    $0x8,%esp
	fsipcbuf.set_size.req_fileid = fd->fd_file.id;
  802880:	8b 45 08             	mov    0x8(%ebp),%eax
  802883:	8b 40 0c             	mov    0xc(%eax),%eax
  802886:	a3 00 b0 80 00       	mov    %eax,0x80b000
	fsipcbuf.set_size.req_size = newsize;
  80288b:	8b 45 0c             	mov    0xc(%ebp),%eax
  80288e:	a3 04 b0 80 00       	mov    %eax,0x80b004
	return fsipc(FSREQ_SET_SIZE, NULL);
  802893:	ba 00 00 00 00       	mov    $0x0,%edx
  802898:	b8 02 00 00 00       	mov    $0x2,%eax
  80289d:	e8 76 ff ff ff       	call   802818 <fsipc>
}
  8028a2:	c9                   	leave  
  8028a3:	c3                   	ret    

008028a4 <devfile_flush>:
// open, unmapping it is enough to free up server-side resources.
// Other than that, we just have to make sure our changes are flushed
// to disk.
static int
devfile_flush(struct Fd *fd)
{
  8028a4:	55                   	push   %ebp
  8028a5:	89 e5                	mov    %esp,%ebp
  8028a7:	83 ec 08             	sub    $0x8,%esp
	fsipcbuf.flush.req_fileid = fd->fd_file.id;
  8028aa:	8b 45 08             	mov    0x8(%ebp),%eax
  8028ad:	8b 40 0c             	mov    0xc(%eax),%eax
  8028b0:	a3 00 b0 80 00       	mov    %eax,0x80b000
	return fsipc(FSREQ_FLUSH, NULL);
  8028b5:	ba 00 00 00 00       	mov    $0x0,%edx
  8028ba:	b8 06 00 00 00       	mov    $0x6,%eax
  8028bf:	e8 54 ff ff ff       	call   802818 <fsipc>
}
  8028c4:	c9                   	leave  
  8028c5:	c3                   	ret    

008028c6 <devfile_stat>:
}
//-------------------------------------------------------------------------

static int
devfile_stat(struct Fd *fd, struct Stat *st)
{
  8028c6:	55                   	push   %ebp
  8028c7:	89 e5                	mov    %esp,%ebp
  8028c9:	53                   	push   %ebx
  8028ca:	83 ec 04             	sub    $0x4,%esp
  8028cd:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	int r;

	fsipcbuf.stat.req_fileid = fd->fd_file.id;
  8028d0:	8b 45 08             	mov    0x8(%ebp),%eax
  8028d3:	8b 40 0c             	mov    0xc(%eax),%eax
  8028d6:	a3 00 b0 80 00       	mov    %eax,0x80b000
	if ((r = fsipc(FSREQ_STAT, NULL)) < 0)
  8028db:	ba 00 00 00 00       	mov    $0x0,%edx
  8028e0:	b8 05 00 00 00       	mov    $0x5,%eax
  8028e5:	e8 2e ff ff ff       	call   802818 <fsipc>
  8028ea:	85 c0                	test   %eax,%eax
  8028ec:	78 2c                	js     80291a <devfile_stat+0x54>
		return r;
	strcpy(st->st_name, fsipcbuf.statRet.ret_name);
  8028ee:	83 ec 08             	sub    $0x8,%esp
  8028f1:	68 00 b0 80 00       	push   $0x80b000
  8028f6:	53                   	push   %ebx
  8028f7:	e8 97 f7 ff ff       	call   802093 <strcpy>
	st->st_size = fsipcbuf.statRet.ret_size;
  8028fc:	a1 80 b0 80 00       	mov    0x80b080,%eax
  802901:	89 83 80 00 00 00    	mov    %eax,0x80(%ebx)
	st->st_isdir = fsipcbuf.statRet.ret_isdir;
  802907:	a1 84 b0 80 00       	mov    0x80b084,%eax
  80290c:	89 83 84 00 00 00    	mov    %eax,0x84(%ebx)
  802912:	b8 00 00 00 00       	mov    $0x0,%eax
  802917:	83 c4 10             	add    $0x10,%esp
	return 0;
}
  80291a:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  80291d:	c9                   	leave  
  80291e:	c3                   	ret    

0080291f <devfile_write>:
// Returns:
//	 The number of bytes successfully written.
//	 < 0 on error.

//---------------------------------------------------------------------------
static ssize_t devfile_write(struct Fd *fd, const void *buf, size_t n) {
  80291f:	55                   	push   %ebp
  802920:	89 e5                	mov    %esp,%ebp
  802922:	53                   	push   %ebx
  802923:	83 ec 08             	sub    $0x8,%esp
  802926:	8b 5d 10             	mov    0x10(%ebp),%ebx
	// remember that write is always allowed to write *fewer*
	// bytes than requested.
	// LAB 5: Your code here
	int temp;

	fsipcbuf.write.req_fileid = fd->fd_file.id;
  802929:	8b 45 08             	mov    0x8(%ebp),%eax
  80292c:	8b 40 0c             	mov    0xc(%eax),%eax
  80292f:	a3 00 b0 80 00       	mov    %eax,0x80b000
	fsipcbuf.write.req_n = n;
  802934:	89 1d 04 b0 80 00    	mov    %ebx,0x80b004
	memmove(fsipcbuf.write.req_buf, buf, n);
  80293a:	53                   	push   %ebx
  80293b:	ff 75 0c             	pushl  0xc(%ebp)
  80293e:	68 08 b0 80 00       	push   $0x80b008
  802943:	e8 b8 f8 ff ff       	call   802200 <memmove>
	if ((temp = fsipc(FSREQ_WRITE, NULL)) < 0){
  802948:	ba 00 00 00 00       	mov    $0x0,%edx
  80294d:	b8 04 00 00 00       	mov    $0x4,%eax
  802952:	e8 c1 fe ff ff       	call   802818 <fsipc>
  802957:	83 c4 10             	add    $0x10,%esp
  80295a:	85 c0                	test   %eax,%eax
  80295c:	78 3d                	js     80299b <devfile_write+0x7c>
		return temp;
	}
	assert(temp <= n);
  80295e:	39 c3                	cmp    %eax,%ebx
  802960:	73 19                	jae    80297b <devfile_write+0x5c>
  802962:	68 91 41 80 00       	push   $0x804191
  802967:	68 3d 38 80 00       	push   $0x80383d
  80296c:	68 96 00 00 00       	push   $0x96
  802971:	68 9b 41 80 00       	push   $0x80419b
  802976:	e8 25 f1 ff ff       	call   801aa0 <_panic>
	assert(temp <= PGSIZE);
  80297b:	3d 00 10 00 00       	cmp    $0x1000,%eax
  802980:	7e 19                	jle    80299b <devfile_write+0x7c>
  802982:	68 a6 41 80 00       	push   $0x8041a6
  802987:	68 3d 38 80 00       	push   $0x80383d
  80298c:	68 97 00 00 00       	push   $0x97
  802991:	68 9b 41 80 00       	push   $0x80419b
  802996:	e8 05 f1 ff ff       	call   801aa0 <_panic>
	return temp;
}
  80299b:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  80299e:	c9                   	leave  
  80299f:	c3                   	ret    

008029a0 <devfile_read>:
// Read at most 'n' bytes from 'fd' at the current position into 'buf'.
//
// Returns:
// 	The number of bytes successfully read.
// 	< 0 on error.
static ssize_t devfile_read(struct Fd *fd, void *buf, size_t n) {
  8029a0:	55                   	push   %ebp
  8029a1:	89 e5                	mov    %esp,%ebp
  8029a3:	56                   	push   %esi
  8029a4:	53                   	push   %ebx
  8029a5:	8b 75 10             	mov    0x10(%ebp),%esi
	// filling fsipcbuf.read with the request arguments.  The
	// bytes read will be written back to fsipcbuf by the file
	// system server.
	int temp;

	fsipcbuf.read.req_fileid = fd->fd_file.id;
  8029a8:	8b 45 08             	mov    0x8(%ebp),%eax
  8029ab:	8b 40 0c             	mov    0xc(%eax),%eax
  8029ae:	a3 00 b0 80 00       	mov    %eax,0x80b000
	fsipcbuf.read.req_n = n;
  8029b3:	89 35 04 b0 80 00    	mov    %esi,0x80b004
	if ((temp = fsipc(FSREQ_READ, NULL)) < 0)
  8029b9:	ba 00 00 00 00       	mov    $0x0,%edx
  8029be:	b8 03 00 00 00       	mov    $0x3,%eax
  8029c3:	e8 50 fe ff ff       	call   802818 <fsipc>
  8029c8:	89 c3                	mov    %eax,%ebx
  8029ca:	85 c0                	test   %eax,%eax
  8029cc:	78 4c                	js     802a1a <devfile_read+0x7a>
		return temp;
	assert(temp <= n);
  8029ce:	39 de                	cmp    %ebx,%esi
  8029d0:	73 16                	jae    8029e8 <devfile_read+0x48>
  8029d2:	68 91 41 80 00       	push   $0x804191
  8029d7:	68 3d 38 80 00       	push   $0x80383d
  8029dc:	6a 7a                	push   $0x7a
  8029de:	68 9b 41 80 00       	push   $0x80419b
  8029e3:	e8 b8 f0 ff ff       	call   801aa0 <_panic>
	assert(temp <= PGSIZE);
  8029e8:	81 fb 00 10 00 00    	cmp    $0x1000,%ebx
  8029ee:	7e 16                	jle    802a06 <devfile_read+0x66>
  8029f0:	68 a6 41 80 00       	push   $0x8041a6
  8029f5:	68 3d 38 80 00       	push   $0x80383d
  8029fa:	6a 7b                	push   $0x7b
  8029fc:	68 9b 41 80 00       	push   $0x80419b
  802a01:	e8 9a f0 ff ff       	call   801aa0 <_panic>
	memmove(buf, fsipcbuf.readRet.ret_buf, temp);
  802a06:	83 ec 04             	sub    $0x4,%esp
  802a09:	50                   	push   %eax
  802a0a:	68 00 b0 80 00       	push   $0x80b000
  802a0f:	ff 75 0c             	pushl  0xc(%ebp)
  802a12:	e8 e9 f7 ff ff       	call   802200 <memmove>
  802a17:	83 c4 10             	add    $0x10,%esp
	return temp;
}
  802a1a:	89 d8                	mov    %ebx,%eax
  802a1c:	8d 65 f8             	lea    -0x8(%ebp),%esp
  802a1f:	5b                   	pop    %ebx
  802a20:	5e                   	pop    %esi
  802a21:	c9                   	leave  
  802a22:	c3                   	ret    

00802a23 <open>:
// 	The file descriptor index on success
// 	-E_BAD_PATH if the path is too long (>= MAXPATHLEN)
// 	< 0 for other errors.
int
open(const char *path, int mode)
{
  802a23:	55                   	push   %ebp
  802a24:	89 e5                	mov    %esp,%ebp
  802a26:	56                   	push   %esi
  802a27:	53                   	push   %ebx
  802a28:	83 ec 1c             	sub    $0x1c,%esp
  802a2b:	8b 75 08             	mov    0x8(%ebp),%esi
	// file descriptor.

	int r;
	struct Fd *fd;

	if (strlen(path) >= MAXPATHLEN)
  802a2e:	56                   	push   %esi
  802a2f:	e8 2c f6 ff ff       	call   802060 <strlen>
  802a34:	83 c4 10             	add    $0x10,%esp
  802a37:	3d ff 03 00 00       	cmp    $0x3ff,%eax
  802a3c:	7e 07                	jle    802a45 <open+0x22>
  802a3e:	bb f4 ff ff ff       	mov    $0xfffffff4,%ebx
  802a43:	eb 63                	jmp    802aa8 <open+0x85>
		return -E_BAD_PATH;

	if ((r = fd_alloc(&fd)) < 0)
  802a45:	83 ec 0c             	sub    $0xc,%esp
  802a48:	8d 45 f4             	lea    -0xc(%ebp),%eax
  802a4b:	50                   	push   %eax
  802a4c:	e8 cb 00 00 00       	call   802b1c <fd_alloc>
  802a51:	89 c3                	mov    %eax,%ebx
  802a53:	83 c4 10             	add    $0x10,%esp
  802a56:	85 c0                	test   %eax,%eax
  802a58:	78 4e                	js     802aa8 <open+0x85>
		return r;

	strcpy(fsipcbuf.open.req_path, path);
  802a5a:	83 ec 08             	sub    $0x8,%esp
  802a5d:	56                   	push   %esi
  802a5e:	68 00 b0 80 00       	push   $0x80b000
  802a63:	e8 2b f6 ff ff       	call   802093 <strcpy>
	fsipcbuf.open.req_omode = mode;
  802a68:	8b 45 0c             	mov    0xc(%ebp),%eax
  802a6b:	a3 00 b4 80 00       	mov    %eax,0x80b400

	if ((r = fsipc(FSREQ_OPEN, fd)) < 0) {
  802a70:	8b 55 f4             	mov    -0xc(%ebp),%edx
  802a73:	b8 01 00 00 00       	mov    $0x1,%eax
  802a78:	e8 9b fd ff ff       	call   802818 <fsipc>
  802a7d:	89 c3                	mov    %eax,%ebx
  802a7f:	83 c4 10             	add    $0x10,%esp
  802a82:	85 c0                	test   %eax,%eax
  802a84:	79 12                	jns    802a98 <open+0x75>
		fd_close(fd, 0);
  802a86:	83 ec 08             	sub    $0x8,%esp
  802a89:	6a 00                	push   $0x0
  802a8b:	ff 75 f4             	pushl  -0xc(%ebp)
  802a8e:	e8 e9 03 00 00       	call   802e7c <fd_close>
		return r;
  802a93:	83 c4 10             	add    $0x10,%esp
  802a96:	eb 10                	jmp    802aa8 <open+0x85>
	}

	return fd2num(fd);
  802a98:	83 ec 0c             	sub    $0xc,%esp
  802a9b:	ff 75 f4             	pushl  -0xc(%ebp)
  802a9e:	e8 51 00 00 00       	call   802af4 <fd2num>
  802aa3:	89 c3                	mov    %eax,%ebx
  802aa5:	83 c4 10             	add    $0x10,%esp
}
  802aa8:	89 d8                	mov    %ebx,%eax
  802aaa:	8d 65 f8             	lea    -0x8(%ebp),%esp
  802aad:	5b                   	pop    %ebx
  802aae:	5e                   	pop    %esi
  802aaf:	c9                   	leave  
  802ab0:	c3                   	ret    
  802ab1:	00 00                	add    %al,(%eax)
	...

00802ab4 <pageref>:
#include <inc/lib.h>

int
pageref(void *v)
{
  802ab4:	55                   	push   %ebp
  802ab5:	89 e5                	mov    %esp,%ebp
  802ab7:	8b 55 08             	mov    0x8(%ebp),%edx
	pte_t pte;

	if (!(uvpd[PDX(v)] & PTE_P))
  802aba:	89 d0                	mov    %edx,%eax
  802abc:	c1 e8 16             	shr    $0x16,%eax
  802abf:	8b 04 85 00 d0 7b ef 	mov    -0x10843000(,%eax,4),%eax
  802ac6:	a8 01                	test   $0x1,%al
  802ac8:	74 20                	je     802aea <pageref+0x36>
		return 0;
	pte = uvpt[PGNUM(v)];
  802aca:	89 d0                	mov    %edx,%eax
  802acc:	c1 e8 0c             	shr    $0xc,%eax
  802acf:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
	if (!(pte & PTE_P))
  802ad6:	a8 01                	test   $0x1,%al
  802ad8:	74 10                	je     802aea <pageref+0x36>
		return 0;
	return pages[PGNUM(pte)].pp_ref;
  802ada:	c1 e8 0c             	shr    $0xc,%eax
  802add:	66 8b 04 c5 04 00 00 	mov    -0x10fffffc(,%eax,8),%ax
  802ae4:	ef 
  802ae5:	0f b7 c0             	movzwl %ax,%eax
  802ae8:	eb 05                	jmp    802aef <pageref+0x3b>
  802aea:	b8 00 00 00 00       	mov    $0x0,%eax
}
  802aef:	c9                   	leave  
  802af0:	c3                   	ret    
  802af1:	00 00                	add    %al,(%eax)
	...

00802af4 <fd2num>:
// File descriptor manipulators
// --------------------------------------------------------------

int
fd2num(struct Fd *fd)
{
  802af4:	55                   	push   %ebp
  802af5:	89 e5                	mov    %esp,%ebp
  802af7:	8b 45 08             	mov    0x8(%ebp),%eax
  802afa:	05 00 00 00 30       	add    $0x30000000,%eax
  802aff:	c1 e8 0c             	shr    $0xc,%eax
	return ((uintptr_t) fd - FDTABLE) / PGSIZE;
}
  802b02:	c9                   	leave  
  802b03:	c3                   	ret    

00802b04 <fd2data>:

char*
fd2data(struct Fd *fd)
{
  802b04:	55                   	push   %ebp
  802b05:	89 e5                	mov    %esp,%ebp
	return INDEX2DATA(fd2num(fd));
  802b07:	ff 75 08             	pushl  0x8(%ebp)
  802b0a:	e8 e5 ff ff ff       	call   802af4 <fd2num>
  802b0f:	83 c4 04             	add    $0x4,%esp
  802b12:	c1 e0 0c             	shl    $0xc,%eax
  802b15:	2d 00 00 fe 2f       	sub    $0x2ffe0000,%eax
}
  802b1a:	c9                   	leave  
  802b1b:	c3                   	ret    

00802b1c <fd_alloc>:
// Returns 0 on success, < 0 on error.  Errors are:
//	-E_MAX_FD: no more file descriptors
// On error, *fd_store is set to 0.

//-------------------------------------------------------------------------------------
int fd_alloc(struct Fd **fd_store) {
  802b1c:	55                   	push   %ebp
  802b1d:	89 e5                	mov    %esp,%ebp
  802b1f:	53                   	push   %ebx
  802b20:	8b 5d 08             	mov    0x8(%ebp),%ebx
  802b23:	ba 00 00 00 d0       	mov    $0xd0000000,%edx
  802b28:	89 d1                	mov    %edx,%ecx
	int temp;
	struct Fd *fd;
	for (temp = 0; temp < MAXFD; temp=temp+1) {
		fd = INDEX2FD(temp);
		if ( (uvpd[PDX(fd)] & PTE_P) == 0 || (uvpt[PGNUM(fd)] & PTE_P) == 0 ) {
  802b2a:	89 d0                	mov    %edx,%eax
  802b2c:	c1 e8 16             	shr    $0x16,%eax
  802b2f:	8b 04 85 00 d0 7b ef 	mov    -0x10843000(,%eax,4),%eax
  802b36:	a8 01                	test   $0x1,%al
  802b38:	74 10                	je     802b4a <fd_alloc+0x2e>
  802b3a:	89 d0                	mov    %edx,%eax
  802b3c:	c1 e8 0c             	shr    $0xc,%eax
  802b3f:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  802b46:	a8 01                	test   $0x1,%al
  802b48:	75 09                	jne    802b53 <fd_alloc+0x37>
			*fd_store = fd;
  802b4a:	89 0b                	mov    %ecx,(%ebx)
  802b4c:	b8 00 00 00 00       	mov    $0x0,%eax
  802b51:	eb 19                	jmp    802b6c <fd_alloc+0x50>
			return 0;
  802b53:	81 c2 00 10 00 00    	add    $0x1000,%edx

//-------------------------------------------------------------------------------------
int fd_alloc(struct Fd **fd_store) {
	int temp;
	struct Fd *fd;
	for (temp = 0; temp < MAXFD; temp=temp+1) {
  802b59:	81 fa 00 00 02 d0    	cmp    $0xd0020000,%edx
  802b5f:	75 c7                	jne    802b28 <fd_alloc+0xc>
		if ( (uvpd[PDX(fd)] & PTE_P) == 0 || (uvpt[PGNUM(fd)] & PTE_P) == 0 ) {
			*fd_store = fd;
			return 0;
		}
	}
	*fd_store = 0;
  802b61:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
  802b67:	b8 f6 ff ff ff       	mov    $0xfffffff6,%eax
	return -E_MAX_OPEN;
}
  802b6c:	5b                   	pop    %ebx
  802b6d:	c9                   	leave  
  802b6e:	c3                   	ret    

00802b6f <fd_lookup>:
// Returns 0 on success (the page is in range and mapped), < 0 on error.
// Errors are:
//	-E_INVAL: fdnum was either not in range or not mapped.
int
fd_lookup(int fdnum, struct Fd **fd_store)
{
  802b6f:	55                   	push   %ebp
  802b70:	89 e5                	mov    %esp,%ebp
  802b72:	8b 45 08             	mov    0x8(%ebp),%eax
	struct Fd *fd;

	if (fdnum < 0 || fdnum >= MAXFD) {
  802b75:	83 f8 1f             	cmp    $0x1f,%eax
  802b78:	77 35                	ja     802baf <fd_lookup+0x40>
		if (debug)
			cprintf("[%08x] bad fd %d\n", thisenv->env_id, fdnum);
		return -E_INVAL;
	}
	fd = INDEX2FD(fdnum);
  802b7a:	c1 e0 0c             	shl    $0xc,%eax
  802b7d:	8d 90 00 00 00 d0    	lea    -0x30000000(%eax),%edx
	if (!(uvpd[PDX(fd)] & PTE_P) || !(uvpt[PGNUM(fd)] & PTE_P)) {
  802b83:	89 d0                	mov    %edx,%eax
  802b85:	c1 e8 16             	shr    $0x16,%eax
  802b88:	8b 04 85 00 d0 7b ef 	mov    -0x10843000(,%eax,4),%eax
  802b8f:	a8 01                	test   $0x1,%al
  802b91:	74 1c                	je     802baf <fd_lookup+0x40>
  802b93:	89 d0                	mov    %edx,%eax
  802b95:	c1 e8 0c             	shr    $0xc,%eax
  802b98:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  802b9f:	a8 01                	test   $0x1,%al
  802ba1:	74 0c                	je     802baf <fd_lookup+0x40>
		if (debug)
			cprintf("[%08x] closed fd %d\n", thisenv->env_id, fdnum);
		return -E_INVAL;
	}
	*fd_store = fd;
  802ba3:	8b 45 0c             	mov    0xc(%ebp),%eax
  802ba6:	89 10                	mov    %edx,(%eax)
  802ba8:	b8 00 00 00 00       	mov    $0x0,%eax
  802bad:	eb 05                	jmp    802bb4 <fd_lookup+0x45>
	return 0;
  802baf:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
}
  802bb4:	c9                   	leave  
  802bb5:	c3                   	ret    

00802bb6 <seek>:
	return (*dev->dev_write)(fd, buf, n);
}

int
seek(int fdnum, off_t offset)
{
  802bb6:	55                   	push   %ebp
  802bb7:	89 e5                	mov    %esp,%ebp
  802bb9:	83 ec 10             	sub    $0x10,%esp
	int r;
	struct Fd *fd;

	if ((r = fd_lookup(fdnum, &fd)) < 0)
  802bbc:	8d 45 fc             	lea    -0x4(%ebp),%eax
  802bbf:	50                   	push   %eax
  802bc0:	ff 75 08             	pushl  0x8(%ebp)
  802bc3:	e8 a7 ff ff ff       	call   802b6f <fd_lookup>
  802bc8:	83 c4 08             	add    $0x8,%esp
  802bcb:	85 c0                	test   %eax,%eax
  802bcd:	78 0e                	js     802bdd <seek+0x27>
		return r;
	fd->fd_offset = offset;
  802bcf:	8b 55 0c             	mov    0xc(%ebp),%edx
  802bd2:	8b 45 fc             	mov    -0x4(%ebp),%eax
  802bd5:	89 50 04             	mov    %edx,0x4(%eax)
  802bd8:	b8 00 00 00 00       	mov    $0x0,%eax
	return 0;
}
  802bdd:	c9                   	leave  
  802bde:	c3                   	ret    

00802bdf <dev_lookup>:
	0
};

int
dev_lookup(int dev_id, struct Dev **dev)
{
  802bdf:	55                   	push   %ebp
  802be0:	89 e5                	mov    %esp,%ebp
  802be2:	53                   	push   %ebx
  802be3:	83 ec 04             	sub    $0x4,%esp
  802be6:	8b 4d 08             	mov    0x8(%ebp),%ecx
  802be9:	8b 5d 0c             	mov    0xc(%ebp),%ebx
  802bec:	ba 00 00 00 00       	mov    $0x0,%edx
  802bf1:	eb 0e                	jmp    802c01 <dev_lookup+0x22>
	int i;
	for (i = 0; devtab[i]; i++)
		if (devtab[i]->dev_id == dev_id) {
  802bf3:	3b 08                	cmp    (%eax),%ecx
  802bf5:	75 09                	jne    802c00 <dev_lookup+0x21>
			*dev = devtab[i];
  802bf7:	89 03                	mov    %eax,(%ebx)
  802bf9:	b8 00 00 00 00       	mov    $0x0,%eax
  802bfe:	eb 31                	jmp    802c31 <dev_lookup+0x52>

int
dev_lookup(int dev_id, struct Dev **dev)
{
	int i;
	for (i = 0; devtab[i]; i++)
  802c00:	42                   	inc    %edx
  802c01:	8b 04 95 38 42 80 00 	mov    0x804238(,%edx,4),%eax
  802c08:	85 c0                	test   %eax,%eax
  802c0a:	75 e7                	jne    802bf3 <dev_lookup+0x14>
		if (devtab[i]->dev_id == dev_id) {
			*dev = devtab[i];
			return 0;
		}
	cprintf("[%08x] unknown device type %d\n", thisenv->env_id, dev_id);
  802c0c:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  802c11:	8b 40 48             	mov    0x48(%eax),%eax
  802c14:	83 ec 04             	sub    $0x4,%esp
  802c17:	51                   	push   %ecx
  802c18:	50                   	push   %eax
  802c19:	68 b8 41 80 00       	push   $0x8041b8
  802c1e:	e8 1e ef ff ff       	call   801b41 <cprintf>
	*dev = 0;
  802c23:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
  802c29:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  802c2e:	83 c4 10             	add    $0x10,%esp
	return -E_INVAL;
}
  802c31:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  802c34:	c9                   	leave  
  802c35:	c3                   	ret    

00802c36 <fstat>:
	return (*dev->dev_trunc)(fd, newsize);
}

int
fstat(int fdnum, struct Stat *stat)
{
  802c36:	55                   	push   %ebp
  802c37:	89 e5                	mov    %esp,%ebp
  802c39:	53                   	push   %ebx
  802c3a:	83 ec 14             	sub    $0x14,%esp
  802c3d:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	int r;
	struct Dev *dev;
	struct Fd *fd;

	if ((r = fd_lookup(fdnum, &fd)) < 0
  802c40:	8d 45 f4             	lea    -0xc(%ebp),%eax
  802c43:	50                   	push   %eax
  802c44:	ff 75 08             	pushl  0x8(%ebp)
  802c47:	e8 23 ff ff ff       	call   802b6f <fd_lookup>
  802c4c:	83 c4 08             	add    $0x8,%esp
  802c4f:	85 c0                	test   %eax,%eax
  802c51:	78 55                	js     802ca8 <fstat+0x72>
  802c53:	83 ec 08             	sub    $0x8,%esp
  802c56:	8d 45 f8             	lea    -0x8(%ebp),%eax
  802c59:	50                   	push   %eax
  802c5a:	8b 45 f4             	mov    -0xc(%ebp),%eax
  802c5d:	ff 30                	pushl  (%eax)
  802c5f:	e8 7b ff ff ff       	call   802bdf <dev_lookup>
  802c64:	83 c4 10             	add    $0x10,%esp
  802c67:	85 c0                	test   %eax,%eax
  802c69:	78 3d                	js     802ca8 <fstat+0x72>
	    || (r = dev_lookup(fd->fd_dev_id, &dev)) < 0)
		return r;
	if (!dev->dev_stat)
  802c6b:	8b 45 f8             	mov    -0x8(%ebp),%eax
  802c6e:	83 78 14 00          	cmpl   $0x0,0x14(%eax)
  802c72:	75 07                	jne    802c7b <fstat+0x45>
  802c74:	b8 f1 ff ff ff       	mov    $0xfffffff1,%eax
  802c79:	eb 2d                	jmp    802ca8 <fstat+0x72>
		return -E_NOT_SUPP;
	stat->st_name[0] = 0;
  802c7b:	c6 03 00             	movb   $0x0,(%ebx)
	stat->st_size = 0;
  802c7e:	c7 83 80 00 00 00 00 	movl   $0x0,0x80(%ebx)
  802c85:	00 00 00 
	stat->st_isdir = 0;
  802c88:	c7 83 84 00 00 00 00 	movl   $0x0,0x84(%ebx)
  802c8f:	00 00 00 
	stat->st_dev = dev;
  802c92:	8b 45 f8             	mov    -0x8(%ebp),%eax
  802c95:	89 83 88 00 00 00    	mov    %eax,0x88(%ebx)
	return (*dev->dev_stat)(fd, stat);
  802c9b:	83 ec 08             	sub    $0x8,%esp
  802c9e:	53                   	push   %ebx
  802c9f:	ff 75 f4             	pushl  -0xc(%ebp)
  802ca2:	ff 50 14             	call   *0x14(%eax)
  802ca5:	83 c4 10             	add    $0x10,%esp
}
  802ca8:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  802cab:	c9                   	leave  
  802cac:	c3                   	ret    

00802cad <ftruncate>:
	return 0;
}

int
ftruncate(int fdnum, off_t newsize)
{
  802cad:	55                   	push   %ebp
  802cae:	89 e5                	mov    %esp,%ebp
  802cb0:	53                   	push   %ebx
  802cb1:	83 ec 14             	sub    $0x14,%esp
  802cb4:	8b 5d 08             	mov    0x8(%ebp),%ebx
	int r;
	struct Dev *dev;
	struct Fd *fd;
	if ((r = fd_lookup(fdnum, &fd)) < 0
  802cb7:	8d 45 f4             	lea    -0xc(%ebp),%eax
  802cba:	50                   	push   %eax
  802cbb:	53                   	push   %ebx
  802cbc:	e8 ae fe ff ff       	call   802b6f <fd_lookup>
  802cc1:	83 c4 08             	add    $0x8,%esp
  802cc4:	85 c0                	test   %eax,%eax
  802cc6:	78 5f                	js     802d27 <ftruncate+0x7a>
  802cc8:	83 ec 08             	sub    $0x8,%esp
  802ccb:	8d 45 f8             	lea    -0x8(%ebp),%eax
  802cce:	50                   	push   %eax
  802ccf:	8b 45 f4             	mov    -0xc(%ebp),%eax
  802cd2:	ff 30                	pushl  (%eax)
  802cd4:	e8 06 ff ff ff       	call   802bdf <dev_lookup>
  802cd9:	83 c4 10             	add    $0x10,%esp
  802cdc:	85 c0                	test   %eax,%eax
  802cde:	78 47                	js     802d27 <ftruncate+0x7a>
	    || (r = dev_lookup(fd->fd_dev_id, &dev)) < 0)
		return r;
	if ((fd->fd_omode & O_ACCMODE) == O_RDONLY) {
  802ce0:	8b 45 f4             	mov    -0xc(%ebp),%eax
  802ce3:	f6 40 08 03          	testb  $0x3,0x8(%eax)
  802ce7:	75 21                	jne    802d0a <ftruncate+0x5d>
		cprintf("[%08x] ftruncate %d -- bad mode\n",
  802ce9:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  802cee:	8b 40 48             	mov    0x48(%eax),%eax
  802cf1:	83 ec 04             	sub    $0x4,%esp
  802cf4:	53                   	push   %ebx
  802cf5:	50                   	push   %eax
  802cf6:	68 d8 41 80 00       	push   $0x8041d8
  802cfb:	e8 41 ee ff ff       	call   801b41 <cprintf>
  802d00:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
			thisenv->env_id, fdnum);
		return -E_INVAL;
  802d05:	83 c4 10             	add    $0x10,%esp
  802d08:	eb 1d                	jmp    802d27 <ftruncate+0x7a>
	}
	if (!dev->dev_trunc)
  802d0a:	8b 55 f8             	mov    -0x8(%ebp),%edx
  802d0d:	83 7a 18 00          	cmpl   $0x0,0x18(%edx)
  802d11:	75 07                	jne    802d1a <ftruncate+0x6d>
  802d13:	b8 f1 ff ff ff       	mov    $0xfffffff1,%eax
  802d18:	eb 0d                	jmp    802d27 <ftruncate+0x7a>
		return -E_NOT_SUPP;
	return (*dev->dev_trunc)(fd, newsize);
  802d1a:	83 ec 08             	sub    $0x8,%esp
  802d1d:	ff 75 0c             	pushl  0xc(%ebp)
  802d20:	50                   	push   %eax
  802d21:	ff 52 18             	call   *0x18(%edx)
  802d24:	83 c4 10             	add    $0x10,%esp
}
  802d27:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  802d2a:	c9                   	leave  
  802d2b:	c3                   	ret    

00802d2c <write>:
	return tot;
}

ssize_t
write(int fdnum, const void *buf, size_t n)
{
  802d2c:	55                   	push   %ebp
  802d2d:	89 e5                	mov    %esp,%ebp
  802d2f:	53                   	push   %ebx
  802d30:	83 ec 14             	sub    $0x14,%esp
  802d33:	8b 5d 08             	mov    0x8(%ebp),%ebx
	int r;
	struct Dev *dev;
	struct Fd *fd;

	if ((r = fd_lookup(fdnum, &fd)) < 0
  802d36:	8d 45 f4             	lea    -0xc(%ebp),%eax
  802d39:	50                   	push   %eax
  802d3a:	53                   	push   %ebx
  802d3b:	e8 2f fe ff ff       	call   802b6f <fd_lookup>
  802d40:	83 c4 08             	add    $0x8,%esp
  802d43:	85 c0                	test   %eax,%eax
  802d45:	78 62                	js     802da9 <write+0x7d>
  802d47:	83 ec 08             	sub    $0x8,%esp
  802d4a:	8d 45 f8             	lea    -0x8(%ebp),%eax
  802d4d:	50                   	push   %eax
  802d4e:	8b 45 f4             	mov    -0xc(%ebp),%eax
  802d51:	ff 30                	pushl  (%eax)
  802d53:	e8 87 fe ff ff       	call   802bdf <dev_lookup>
  802d58:	83 c4 10             	add    $0x10,%esp
  802d5b:	85 c0                	test   %eax,%eax
  802d5d:	78 4a                	js     802da9 <write+0x7d>
	    || (r = dev_lookup(fd->fd_dev_id, &dev)) < 0)
		return r;
	if ((fd->fd_omode & O_ACCMODE) == O_RDONLY) {
  802d5f:	8b 45 f4             	mov    -0xc(%ebp),%eax
  802d62:	f6 40 08 03          	testb  $0x3,0x8(%eax)
  802d66:	75 21                	jne    802d89 <write+0x5d>
		cprintf("[%08x] write %d -- bad mode\n", thisenv->env_id, fdnum);
  802d68:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  802d6d:	8b 40 48             	mov    0x48(%eax),%eax
  802d70:	83 ec 04             	sub    $0x4,%esp
  802d73:	53                   	push   %ebx
  802d74:	50                   	push   %eax
  802d75:	68 fc 41 80 00       	push   $0x8041fc
  802d7a:	e8 c2 ed ff ff       	call   801b41 <cprintf>
  802d7f:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
		return -E_INVAL;
  802d84:	83 c4 10             	add    $0x10,%esp
  802d87:	eb 20                	jmp    802da9 <write+0x7d>
	}
	if (debug)
		cprintf("write %d %p %d via dev %s\n",
			fdnum, buf, n, dev->dev_name);
	if (!dev->dev_write)
  802d89:	8b 55 f8             	mov    -0x8(%ebp),%edx
  802d8c:	83 7a 0c 00          	cmpl   $0x0,0xc(%edx)
  802d90:	75 07                	jne    802d99 <write+0x6d>
  802d92:	b8 f1 ff ff ff       	mov    $0xfffffff1,%eax
  802d97:	eb 10                	jmp    802da9 <write+0x7d>
		return -E_NOT_SUPP;
	return (*dev->dev_write)(fd, buf, n);
  802d99:	83 ec 04             	sub    $0x4,%esp
  802d9c:	ff 75 10             	pushl  0x10(%ebp)
  802d9f:	ff 75 0c             	pushl  0xc(%ebp)
  802da2:	50                   	push   %eax
  802da3:	ff 52 0c             	call   *0xc(%edx)
  802da6:	83 c4 10             	add    $0x10,%esp
}
  802da9:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  802dac:	c9                   	leave  
  802dad:	c3                   	ret    

00802dae <read>:
	return r;
}

ssize_t
read(int fdnum, void *buf, size_t n)
{
  802dae:	55                   	push   %ebp
  802daf:	89 e5                	mov    %esp,%ebp
  802db1:	53                   	push   %ebx
  802db2:	83 ec 14             	sub    $0x14,%esp
  802db5:	8b 5d 08             	mov    0x8(%ebp),%ebx
	int r;
	struct Dev *dev;
	struct Fd *fd;

	if ((r = fd_lookup(fdnum, &fd)) < 0
  802db8:	8d 45 f4             	lea    -0xc(%ebp),%eax
  802dbb:	50                   	push   %eax
  802dbc:	53                   	push   %ebx
  802dbd:	e8 ad fd ff ff       	call   802b6f <fd_lookup>
  802dc2:	83 c4 08             	add    $0x8,%esp
  802dc5:	85 c0                	test   %eax,%eax
  802dc7:	78 67                	js     802e30 <read+0x82>
  802dc9:	83 ec 08             	sub    $0x8,%esp
  802dcc:	8d 45 f8             	lea    -0x8(%ebp),%eax
  802dcf:	50                   	push   %eax
  802dd0:	8b 45 f4             	mov    -0xc(%ebp),%eax
  802dd3:	ff 30                	pushl  (%eax)
  802dd5:	e8 05 fe ff ff       	call   802bdf <dev_lookup>
  802dda:	83 c4 10             	add    $0x10,%esp
  802ddd:	85 c0                	test   %eax,%eax
  802ddf:	78 4f                	js     802e30 <read+0x82>
	    || (r = dev_lookup(fd->fd_dev_id, &dev)) < 0)
		return r;
	if ((fd->fd_omode & O_ACCMODE) == O_WRONLY) {
  802de1:	8b 55 f4             	mov    -0xc(%ebp),%edx
  802de4:	8b 42 08             	mov    0x8(%edx),%eax
  802de7:	83 e0 03             	and    $0x3,%eax
  802dea:	83 f8 01             	cmp    $0x1,%eax
  802ded:	75 21                	jne    802e10 <read+0x62>
		cprintf("[%08x] read %d -- bad mode\n", thisenv->env_id, fdnum);
  802def:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  802df4:	8b 40 48             	mov    0x48(%eax),%eax
  802df7:	83 ec 04             	sub    $0x4,%esp
  802dfa:	53                   	push   %ebx
  802dfb:	50                   	push   %eax
  802dfc:	68 19 42 80 00       	push   $0x804219
  802e01:	e8 3b ed ff ff       	call   801b41 <cprintf>
  802e06:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
		return -E_INVAL;
  802e0b:	83 c4 10             	add    $0x10,%esp
  802e0e:	eb 20                	jmp    802e30 <read+0x82>
	}
	if (!dev->dev_read)
  802e10:	8b 45 f8             	mov    -0x8(%ebp),%eax
  802e13:	83 78 08 00          	cmpl   $0x0,0x8(%eax)
  802e17:	75 07                	jne    802e20 <read+0x72>
  802e19:	b8 f1 ff ff ff       	mov    $0xfffffff1,%eax
  802e1e:	eb 10                	jmp    802e30 <read+0x82>
		return -E_NOT_SUPP;
	return (*dev->dev_read)(fd, buf, n);
  802e20:	83 ec 04             	sub    $0x4,%esp
  802e23:	ff 75 10             	pushl  0x10(%ebp)
  802e26:	ff 75 0c             	pushl  0xc(%ebp)
  802e29:	52                   	push   %edx
  802e2a:	ff 50 08             	call   *0x8(%eax)
  802e2d:	83 c4 10             	add    $0x10,%esp
}
  802e30:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  802e33:	c9                   	leave  
  802e34:	c3                   	ret    

00802e35 <readn>:

ssize_t
readn(int fdnum, void *buf, size_t n)
{
  802e35:	55                   	push   %ebp
  802e36:	89 e5                	mov    %esp,%ebp
  802e38:	57                   	push   %edi
  802e39:	56                   	push   %esi
  802e3a:	53                   	push   %ebx
  802e3b:	83 ec 0c             	sub    $0xc,%esp
  802e3e:	8b 7d 0c             	mov    0xc(%ebp),%edi
  802e41:	8b 75 10             	mov    0x10(%ebp),%esi
  802e44:	bb 00 00 00 00       	mov    $0x0,%ebx
  802e49:	eb 21                	jmp    802e6c <readn+0x37>
	int m, tot;

	for (tot = 0; tot < n; tot += m) {
		m = read(fdnum, (char*)buf + tot, n - tot);
  802e4b:	83 ec 04             	sub    $0x4,%esp
  802e4e:	89 f0                	mov    %esi,%eax
  802e50:	29 d0                	sub    %edx,%eax
  802e52:	50                   	push   %eax
  802e53:	8d 04 17             	lea    (%edi,%edx,1),%eax
  802e56:	50                   	push   %eax
  802e57:	ff 75 08             	pushl  0x8(%ebp)
  802e5a:	e8 4f ff ff ff       	call   802dae <read>
		if (m < 0)
  802e5f:	83 c4 10             	add    $0x10,%esp
  802e62:	85 c0                	test   %eax,%eax
  802e64:	78 0e                	js     802e74 <readn+0x3f>
			return m;
		if (m == 0)
  802e66:	85 c0                	test   %eax,%eax
  802e68:	74 08                	je     802e72 <readn+0x3d>
ssize_t
readn(int fdnum, void *buf, size_t n)
{
	int m, tot;

	for (tot = 0; tot < n; tot += m) {
  802e6a:	01 c3                	add    %eax,%ebx
  802e6c:	89 da                	mov    %ebx,%edx
  802e6e:	39 f3                	cmp    %esi,%ebx
  802e70:	72 d9                	jb     802e4b <readn+0x16>
  802e72:	89 d8                	mov    %ebx,%eax
			return m;
		if (m == 0)
			break;
	}
	return tot;
}
  802e74:	8d 65 f4             	lea    -0xc(%ebp),%esp
  802e77:	5b                   	pop    %ebx
  802e78:	5e                   	pop    %esi
  802e79:	5f                   	pop    %edi
  802e7a:	c9                   	leave  
  802e7b:	c3                   	ret    

00802e7c <fd_close>:
// If 'must_exist' is 1, then fd_close returns -E_INVAL when passed a
// closed or nonexistent file descriptor.
// Returns 0 on success, < 0 on error.
int
fd_close(struct Fd *fd, bool must_exist)
{
  802e7c:	55                   	push   %ebp
  802e7d:	89 e5                	mov    %esp,%ebp
  802e7f:	56                   	push   %esi
  802e80:	53                   	push   %ebx
  802e81:	83 ec 20             	sub    $0x20,%esp
  802e84:	8b 75 08             	mov    0x8(%ebp),%esi
  802e87:	8a 45 0c             	mov    0xc(%ebp),%al
  802e8a:	88 45 e7             	mov    %al,-0x19(%ebp)
	struct Fd *fd2;
	struct Dev *dev;
	int r;
	if ((r = fd_lookup(fd2num(fd), &fd2)) < 0
  802e8d:	8d 45 f4             	lea    -0xc(%ebp),%eax
  802e90:	50                   	push   %eax
  802e91:	56                   	push   %esi
  802e92:	e8 5d fc ff ff       	call   802af4 <fd2num>
  802e97:	89 04 24             	mov    %eax,(%esp)
  802e9a:	e8 d0 fc ff ff       	call   802b6f <fd_lookup>
  802e9f:	89 c3                	mov    %eax,%ebx
  802ea1:	83 c4 08             	add    $0x8,%esp
  802ea4:	85 c0                	test   %eax,%eax
  802ea6:	78 05                	js     802ead <fd_close+0x31>
  802ea8:	3b 75 f4             	cmp    -0xc(%ebp),%esi
  802eab:	74 0d                	je     802eba <fd_close+0x3e>
	    || fd != fd2)
		return (must_exist ? r : 0);
  802ead:	80 7d e7 00          	cmpb   $0x0,-0x19(%ebp)
  802eb1:	75 48                	jne    802efb <fd_close+0x7f>
  802eb3:	bb 00 00 00 00       	mov    $0x0,%ebx
  802eb8:	eb 41                	jmp    802efb <fd_close+0x7f>
	if ((r = dev_lookup(fd->fd_dev_id, &dev)) >= 0) {
  802eba:	83 ec 08             	sub    $0x8,%esp
  802ebd:	8d 45 f0             	lea    -0x10(%ebp),%eax
  802ec0:	50                   	push   %eax
  802ec1:	ff 36                	pushl  (%esi)
  802ec3:	e8 17 fd ff ff       	call   802bdf <dev_lookup>
  802ec8:	89 c3                	mov    %eax,%ebx
  802eca:	83 c4 10             	add    $0x10,%esp
  802ecd:	85 c0                	test   %eax,%eax
  802ecf:	78 1c                	js     802eed <fd_close+0x71>
		if (dev->dev_close)
  802ed1:	8b 45 f0             	mov    -0x10(%ebp),%eax
  802ed4:	8b 40 10             	mov    0x10(%eax),%eax
  802ed7:	85 c0                	test   %eax,%eax
  802ed9:	75 07                	jne    802ee2 <fd_close+0x66>
  802edb:	bb 00 00 00 00       	mov    $0x0,%ebx
  802ee0:	eb 0b                	jmp    802eed <fd_close+0x71>
			r = (*dev->dev_close)(fd);
  802ee2:	83 ec 0c             	sub    $0xc,%esp
  802ee5:	56                   	push   %esi
  802ee6:	ff d0                	call   *%eax
  802ee8:	89 c3                	mov    %eax,%ebx
  802eea:	83 c4 10             	add    $0x10,%esp
		else
			r = 0;
	}
	// Make sure fd is unmapped.  Might be a no-op if
	// (*dev->dev_close)(fd) already unmapped it.
	(void) sys_page_unmap(0, fd);
  802eed:	83 ec 08             	sub    $0x8,%esp
  802ef0:	56                   	push   %esi
  802ef1:	6a 00                	push   $0x0
  802ef3:	e8 2d f6 ff ff       	call   802525 <sys_page_unmap>
  802ef8:	83 c4 10             	add    $0x10,%esp
	return r;
}
  802efb:	89 d8                	mov    %ebx,%eax
  802efd:	8d 65 f8             	lea    -0x8(%ebp),%esp
  802f00:	5b                   	pop    %ebx
  802f01:	5e                   	pop    %esi
  802f02:	c9                   	leave  
  802f03:	c3                   	ret    

00802f04 <close>:
	return -E_INVAL;
}

int
close(int fdnum)
{
  802f04:	55                   	push   %ebp
  802f05:	89 e5                	mov    %esp,%ebp
  802f07:	83 ec 18             	sub    $0x18,%esp
	struct Fd *fd;
	int r;

	if ((r = fd_lookup(fdnum, &fd)) < 0)
  802f0a:	8d 45 fc             	lea    -0x4(%ebp),%eax
  802f0d:	50                   	push   %eax
  802f0e:	ff 75 08             	pushl  0x8(%ebp)
  802f11:	e8 59 fc ff ff       	call   802b6f <fd_lookup>
  802f16:	83 c4 08             	add    $0x8,%esp
  802f19:	85 c0                	test   %eax,%eax
  802f1b:	78 10                	js     802f2d <close+0x29>
		return r;
	else
		return fd_close(fd, 1);
  802f1d:	83 ec 08             	sub    $0x8,%esp
  802f20:	6a 01                	push   $0x1
  802f22:	ff 75 fc             	pushl  -0x4(%ebp)
  802f25:	e8 52 ff ff ff       	call   802e7c <fd_close>
  802f2a:	83 c4 10             	add    $0x10,%esp
}
  802f2d:	c9                   	leave  
  802f2e:	c3                   	ret    

00802f2f <stat>:
	return (*dev->dev_stat)(fd, stat);
}

int
stat(const char *path, struct Stat *stat)
{
  802f2f:	55                   	push   %ebp
  802f30:	89 e5                	mov    %esp,%ebp
  802f32:	56                   	push   %esi
  802f33:	53                   	push   %ebx
	int fd, r;

	if ((fd = open(path, O_RDONLY)) < 0)
  802f34:	83 ec 08             	sub    $0x8,%esp
  802f37:	6a 00                	push   $0x0
  802f39:	ff 75 08             	pushl  0x8(%ebp)
  802f3c:	e8 e2 fa ff ff       	call   802a23 <open>
  802f41:	89 c6                	mov    %eax,%esi
  802f43:	83 c4 10             	add    $0x10,%esp
  802f46:	85 c0                	test   %eax,%eax
  802f48:	78 1b                	js     802f65 <stat+0x36>
		return fd;
	r = fstat(fd, stat);
  802f4a:	83 ec 08             	sub    $0x8,%esp
  802f4d:	ff 75 0c             	pushl  0xc(%ebp)
  802f50:	50                   	push   %eax
  802f51:	e8 e0 fc ff ff       	call   802c36 <fstat>
  802f56:	89 c3                	mov    %eax,%ebx
	close(fd);
  802f58:	89 34 24             	mov    %esi,(%esp)
  802f5b:	e8 a4 ff ff ff       	call   802f04 <close>
  802f60:	89 de                	mov    %ebx,%esi
  802f62:	83 c4 10             	add    $0x10,%esp
	return r;
}
  802f65:	89 f0                	mov    %esi,%eax
  802f67:	8d 65 f8             	lea    -0x8(%ebp),%esp
  802f6a:	5b                   	pop    %ebx
  802f6b:	5e                   	pop    %esi
  802f6c:	c9                   	leave  
  802f6d:	c3                   	ret    

00802f6e <dup>:
// file and the file offset of the other.
// Closes any previously open file descriptor at 'newfdnum'.
// This is implemented using virtual memory tricks (of course!).
int
dup(int oldfdnum, int newfdnum)
{
  802f6e:	55                   	push   %ebp
  802f6f:	89 e5                	mov    %esp,%ebp
  802f71:	57                   	push   %edi
  802f72:	56                   	push   %esi
  802f73:	53                   	push   %ebx
  802f74:	83 ec 1c             	sub    $0x1c,%esp
  802f77:	8b 7d 0c             	mov    0xc(%ebp),%edi
	int r;
	char *ova, *nva;
	pte_t pte;
	struct Fd *oldfd, *newfd;

	if ((r = fd_lookup(oldfdnum, &oldfd)) < 0)
  802f7a:	8d 45 f0             	lea    -0x10(%ebp),%eax
  802f7d:	50                   	push   %eax
  802f7e:	ff 75 08             	pushl  0x8(%ebp)
  802f81:	e8 e9 fb ff ff       	call   802b6f <fd_lookup>
  802f86:	89 c3                	mov    %eax,%ebx
  802f88:	83 c4 08             	add    $0x8,%esp
  802f8b:	85 c0                	test   %eax,%eax
  802f8d:	0f 88 bd 00 00 00    	js     803050 <dup+0xe2>
		return r;
	close(newfdnum);
  802f93:	83 ec 0c             	sub    $0xc,%esp
  802f96:	57                   	push   %edi
  802f97:	e8 68 ff ff ff       	call   802f04 <close>

	newfd = INDEX2FD(newfdnum);
  802f9c:	89 f8                	mov    %edi,%eax
  802f9e:	c1 e0 0c             	shl    $0xc,%eax
  802fa1:	8d b0 00 00 00 d0    	lea    -0x30000000(%eax),%esi
	ova = fd2data(oldfd);
  802fa7:	ff 75 f0             	pushl  -0x10(%ebp)
  802faa:	e8 55 fb ff ff       	call   802b04 <fd2data>
  802faf:	89 c3                	mov    %eax,%ebx
	nva = fd2data(newfd);
  802fb1:	89 34 24             	mov    %esi,(%esp)
  802fb4:	e8 4b fb ff ff       	call   802b04 <fd2data>
  802fb9:	89 45 e0             	mov    %eax,-0x20(%ebp)

	if ((uvpd[PDX(ova)] & PTE_P) && (uvpt[PGNUM(ova)] & PTE_P))
  802fbc:	89 d8                	mov    %ebx,%eax
  802fbe:	c1 e8 16             	shr    $0x16,%eax
  802fc1:	8b 04 85 00 d0 7b ef 	mov    -0x10843000(,%eax,4),%eax
  802fc8:	83 c4 14             	add    $0x14,%esp
  802fcb:	a8 01                	test   $0x1,%al
  802fcd:	74 36                	je     803005 <dup+0x97>
  802fcf:	89 da                	mov    %ebx,%edx
  802fd1:	c1 ea 0c             	shr    $0xc,%edx
  802fd4:	8b 04 95 00 00 40 ef 	mov    -0x10c00000(,%edx,4),%eax
  802fdb:	a8 01                	test   $0x1,%al
  802fdd:	74 26                	je     803005 <dup+0x97>
		if ((r = sys_page_map(0, ova, 0, nva, uvpt[PGNUM(ova)] & PTE_SYSCALL)) < 0)
  802fdf:	8b 04 95 00 00 40 ef 	mov    -0x10c00000(,%edx,4),%eax
  802fe6:	83 ec 0c             	sub    $0xc,%esp
  802fe9:	25 07 0e 00 00       	and    $0xe07,%eax
  802fee:	50                   	push   %eax
  802fef:	ff 75 e0             	pushl  -0x20(%ebp)
  802ff2:	6a 00                	push   $0x0
  802ff4:	53                   	push   %ebx
  802ff5:	6a 00                	push   $0x0
  802ff7:	e8 6b f5 ff ff       	call   802567 <sys_page_map>
  802ffc:	89 c3                	mov    %eax,%ebx
  802ffe:	83 c4 20             	add    $0x20,%esp
  803001:	85 c0                	test   %eax,%eax
  803003:	78 30                	js     803035 <dup+0xc7>
			goto err;
	if ((r = sys_page_map(0, oldfd, 0, newfd, uvpt[PGNUM(oldfd)] & PTE_SYSCALL)) < 0)
  803005:	8b 55 f0             	mov    -0x10(%ebp),%edx
  803008:	89 d0                	mov    %edx,%eax
  80300a:	c1 e8 0c             	shr    $0xc,%eax
  80300d:	8b 04 85 00 00 40 ef 	mov    -0x10c00000(,%eax,4),%eax
  803014:	83 ec 0c             	sub    $0xc,%esp
  803017:	25 07 0e 00 00       	and    $0xe07,%eax
  80301c:	50                   	push   %eax
  80301d:	56                   	push   %esi
  80301e:	6a 00                	push   $0x0
  803020:	52                   	push   %edx
  803021:	6a 00                	push   $0x0
  803023:	e8 3f f5 ff ff       	call   802567 <sys_page_map>
  803028:	89 c3                	mov    %eax,%ebx
  80302a:	83 c4 20             	add    $0x20,%esp
  80302d:	85 c0                	test   %eax,%eax
  80302f:	78 04                	js     803035 <dup+0xc7>
		goto err;
  803031:	89 fb                	mov    %edi,%ebx
  803033:	eb 1b                	jmp    803050 <dup+0xe2>

	return newfdnum;

err:
	sys_page_unmap(0, newfd);
  803035:	83 ec 08             	sub    $0x8,%esp
  803038:	56                   	push   %esi
  803039:	6a 00                	push   $0x0
  80303b:	e8 e5 f4 ff ff       	call   802525 <sys_page_unmap>
	sys_page_unmap(0, nva);
  803040:	83 c4 08             	add    $0x8,%esp
  803043:	ff 75 e0             	pushl  -0x20(%ebp)
  803046:	6a 00                	push   $0x0
  803048:	e8 d8 f4 ff ff       	call   802525 <sys_page_unmap>
  80304d:	83 c4 10             	add    $0x10,%esp
	return r;
}
  803050:	89 d8                	mov    %ebx,%eax
  803052:	8d 65 f4             	lea    -0xc(%ebp),%esp
  803055:	5b                   	pop    %ebx
  803056:	5e                   	pop    %esi
  803057:	5f                   	pop    %edi
  803058:	c9                   	leave  
  803059:	c3                   	ret    

0080305a <close_all>:
		return fd_close(fd, 1);
}

void
close_all(void)
{
  80305a:	55                   	push   %ebp
  80305b:	89 e5                	mov    %esp,%ebp
  80305d:	53                   	push   %ebx
  80305e:	83 ec 04             	sub    $0x4,%esp
  803061:	bb 00 00 00 00       	mov    $0x0,%ebx
	int i;
	for (i = 0; i < MAXFD; i++)
		close(i);
  803066:	83 ec 0c             	sub    $0xc,%esp
  803069:	53                   	push   %ebx
  80306a:	e8 95 fe ff ff       	call   802f04 <close>

void
close_all(void)
{
	int i;
	for (i = 0; i < MAXFD; i++)
  80306f:	43                   	inc    %ebx
  803070:	83 c4 10             	add    $0x10,%esp
  803073:	83 fb 20             	cmp    $0x20,%ebx
  803076:	75 ee                	jne    803066 <close_all+0xc>
		close(i);
}
  803078:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  80307b:	c9                   	leave  
  80307c:	c3                   	ret    
  80307d:	00 00                	add    %al,(%eax)
	...

00803080 <devpipe_stat>:
	return i;
}

static int
devpipe_stat(struct Fd *fd, struct Stat *stat)
{
  803080:	55                   	push   %ebp
  803081:	89 e5                	mov    %esp,%ebp
  803083:	56                   	push   %esi
  803084:	53                   	push   %ebx
  803085:	8b 5d 0c             	mov    0xc(%ebp),%ebx
	struct Pipe *p = (struct Pipe*) fd2data(fd);
  803088:	83 ec 0c             	sub    $0xc,%esp
  80308b:	ff 75 08             	pushl  0x8(%ebp)
  80308e:	e8 71 fa ff ff       	call   802b04 <fd2data>
  803093:	89 c6                	mov    %eax,%esi
	strcpy(stat->st_name, "<pipe>");
  803095:	83 c4 08             	add    $0x8,%esp
  803098:	68 48 42 80 00       	push   $0x804248
  80309d:	53                   	push   %ebx
  80309e:	e8 f0 ef ff ff       	call   802093 <strcpy>
	stat->st_size = p->p_wpos - p->p_rpos;
  8030a3:	8b 46 04             	mov    0x4(%esi),%eax
  8030a6:	2b 06                	sub    (%esi),%eax
  8030a8:	89 83 80 00 00 00    	mov    %eax,0x80(%ebx)
	stat->st_isdir = 0;
  8030ae:	c7 83 84 00 00 00 00 	movl   $0x0,0x84(%ebx)
  8030b5:	00 00 00 
	stat->st_dev = &devpipe;
  8030b8:	c7 83 88 00 00 00 84 	movl   $0x809084,0x88(%ebx)
  8030bf:	90 80 00 
	return 0;
}
  8030c2:	b8 00 00 00 00       	mov    $0x0,%eax
  8030c7:	8d 65 f8             	lea    -0x8(%ebp),%esp
  8030ca:	5b                   	pop    %ebx
  8030cb:	5e                   	pop    %esi
  8030cc:	c9                   	leave  
  8030cd:	c3                   	ret    

008030ce <devpipe_close>:

static int
devpipe_close(struct Fd *fd)
{
  8030ce:	55                   	push   %ebp
  8030cf:	89 e5                	mov    %esp,%ebp
  8030d1:	53                   	push   %ebx
  8030d2:	83 ec 0c             	sub    $0xc,%esp
  8030d5:	8b 5d 08             	mov    0x8(%ebp),%ebx
	(void) sys_page_unmap(0, fd);
  8030d8:	53                   	push   %ebx
  8030d9:	6a 00                	push   $0x0
  8030db:	e8 45 f4 ff ff       	call   802525 <sys_page_unmap>
	return sys_page_unmap(0, fd2data(fd));
  8030e0:	89 1c 24             	mov    %ebx,(%esp)
  8030e3:	e8 1c fa ff ff       	call   802b04 <fd2data>
  8030e8:	83 c4 08             	add    $0x8,%esp
  8030eb:	50                   	push   %eax
  8030ec:	6a 00                	push   $0x0
  8030ee:	e8 32 f4 ff ff       	call   802525 <sys_page_unmap>
}
  8030f3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  8030f6:	c9                   	leave  
  8030f7:	c3                   	ret    

008030f8 <_pipeisclosed>:
	return r;
}

static int
_pipeisclosed(struct Fd *fd, struct Pipe *p)
{
  8030f8:	55                   	push   %ebp
  8030f9:	89 e5                	mov    %esp,%ebp
  8030fb:	57                   	push   %edi
  8030fc:	56                   	push   %esi
  8030fd:	53                   	push   %ebx
  8030fe:	83 ec 0c             	sub    $0xc,%esp
  803101:	89 45 f0             	mov    %eax,-0x10(%ebp)
  803104:	89 d7                	mov    %edx,%edi
	int n, nn, ret;

	while (1) {
		n = thisenv->env_runs;
  803106:	a1 0c a0 80 00       	mov    0x80a00c,%eax
  80310b:	8b 70 58             	mov    0x58(%eax),%esi
		ret = pageref(fd) == pageref(p);
  80310e:	83 ec 0c             	sub    $0xc,%esp
  803111:	ff 75 f0             	pushl  -0x10(%ebp)
  803114:	e8 9b f9 ff ff       	call   802ab4 <pageref>
  803119:	89 c3                	mov    %eax,%ebx
  80311b:	89 3c 24             	mov    %edi,(%esp)
  80311e:	e8 91 f9 ff ff       	call   802ab4 <pageref>
  803123:	83 c4 10             	add    $0x10,%esp
  803126:	39 c3                	cmp    %eax,%ebx
  803128:	0f 94 c0             	sete   %al
  80312b:	0f b6 c8             	movzbl %al,%ecx
		nn = thisenv->env_runs;
  80312e:	8b 15 0c a0 80 00    	mov    0x80a00c,%edx
  803134:	8b 42 58             	mov    0x58(%edx),%eax
		if (n == nn)
  803137:	39 c6                	cmp    %eax,%esi
  803139:	74 1b                	je     803156 <_pipeisclosed+0x5e>
			return ret;
		if (n != nn && ret == 1)
  80313b:	83 f9 01             	cmp    $0x1,%ecx
  80313e:	75 c6                	jne    803106 <_pipeisclosed+0xe>
			cprintf("pipe race avoided\n", n, thisenv->env_runs, ret);
  803140:	8b 42 58             	mov    0x58(%edx),%eax
  803143:	6a 01                	push   $0x1
  803145:	50                   	push   %eax
  803146:	56                   	push   %esi
  803147:	68 4f 42 80 00       	push   $0x80424f
  80314c:	e8 f0 e9 ff ff       	call   801b41 <cprintf>
  803151:	83 c4 10             	add    $0x10,%esp
  803154:	eb b0                	jmp    803106 <_pipeisclosed+0xe>
	}
}
  803156:	89 c8                	mov    %ecx,%eax
  803158:	8d 65 f4             	lea    -0xc(%ebp),%esp
  80315b:	5b                   	pop    %ebx
  80315c:	5e                   	pop    %esi
  80315d:	5f                   	pop    %edi
  80315e:	c9                   	leave  
  80315f:	c3                   	ret    

00803160 <devpipe_write>:
	return i;
}

static ssize_t
devpipe_write(struct Fd *fd, const void *vbuf, size_t n)
{
  803160:	55                   	push   %ebp
  803161:	89 e5                	mov    %esp,%ebp
  803163:	57                   	push   %edi
  803164:	56                   	push   %esi
  803165:	53                   	push   %ebx
  803166:	83 ec 18             	sub    $0x18,%esp
  803169:	8b 75 08             	mov    0x8(%ebp),%esi
	const uint8_t *buf;
	size_t i;
	struct Pipe *p;

	p = (struct Pipe*) fd2data(fd);
  80316c:	56                   	push   %esi
  80316d:	e8 92 f9 ff ff       	call   802b04 <fd2data>
  803172:	89 c3                	mov    %eax,%ebx
	if (debug)
		cprintf("[%08x] devpipe_write %08x %d rpos %d wpos %d\n",
			thisenv->env_id, uvpt[PGNUM(p)], n, p->p_rpos, p->p_wpos);

	buf = vbuf;
  803174:	8b 45 0c             	mov    0xc(%ebp),%eax
  803177:	89 45 f0             	mov    %eax,-0x10(%ebp)
  80317a:	bf 00 00 00 00       	mov    $0x0,%edi
	for (i = 0; i < n; i++) {
  80317f:	83 c4 10             	add    $0x10,%esp
  803182:	eb 40                	jmp    8031c4 <devpipe_write+0x64>
		while (p->p_wpos >= p->p_rpos + sizeof(p->p_buf)) {
			// pipe is full
			// if all the readers are gone
			// (it's only writers like us now),
			// note eof
			if (_pipeisclosed(fd, p))
  803184:	b8 00 00 00 00       	mov    $0x0,%eax
  803189:	eb 40                	jmp    8031cb <devpipe_write+0x6b>
  80318b:	89 da                	mov    %ebx,%edx
  80318d:	89 f0                	mov    %esi,%eax
  80318f:	e8 64 ff ff ff       	call   8030f8 <_pipeisclosed>
  803194:	85 c0                	test   %eax,%eax
  803196:	75 ec                	jne    803184 <devpipe_write+0x24>
				return 0;
			// yield and see what happens
			if (debug)
				cprintf("devpipe_write yield\n");
			sys_yield();
  803198:	e8 4f f4 ff ff       	call   8025ec <sys_yield>
		cprintf("[%08x] devpipe_write %08x %d rpos %d wpos %d\n",
			thisenv->env_id, uvpt[PGNUM(p)], n, p->p_rpos, p->p_wpos);

	buf = vbuf;
	for (i = 0; i < n; i++) {
		while (p->p_wpos >= p->p_rpos + sizeof(p->p_buf)) {
  80319d:	8b 53 04             	mov    0x4(%ebx),%edx
  8031a0:	8b 03                	mov    (%ebx),%eax
  8031a2:	83 c0 20             	add    $0x20,%eax
  8031a5:	39 c2                	cmp    %eax,%edx
  8031a7:	73 e2                	jae    80318b <devpipe_write+0x2b>
				cprintf("devpipe_write yield\n");
			sys_yield();
		}
		// there's room for a byte.  store it.
		// wait to increment wpos until the byte is stored!
		p->p_buf[p->p_wpos % PIPEBUFSIZ] = buf[i];
  8031a9:	81 e2 1f 00 00 80    	and    $0x8000001f,%edx
  8031af:	79 05                	jns    8031b6 <devpipe_write+0x56>
  8031b1:	4a                   	dec    %edx
  8031b2:	83 ca e0             	or     $0xffffffe0,%edx
  8031b5:	42                   	inc    %edx
  8031b6:	8b 4d f0             	mov    -0x10(%ebp),%ecx
  8031b9:	8a 04 0f             	mov    (%edi,%ecx,1),%al
  8031bc:	88 44 13 08          	mov    %al,0x8(%ebx,%edx,1)
		p->p_wpos++;
  8031c0:	ff 43 04             	incl   0x4(%ebx)
	if (debug)
		cprintf("[%08x] devpipe_write %08x %d rpos %d wpos %d\n",
			thisenv->env_id, uvpt[PGNUM(p)], n, p->p_rpos, p->p_wpos);

	buf = vbuf;
	for (i = 0; i < n; i++) {
  8031c3:	47                   	inc    %edi
  8031c4:	3b 7d 10             	cmp    0x10(%ebp),%edi
  8031c7:	75 d4                	jne    80319d <devpipe_write+0x3d>
		// wait to increment wpos until the byte is stored!
		p->p_buf[p->p_wpos % PIPEBUFSIZ] = buf[i];
		p->p_wpos++;
	}

	return i;
  8031c9:	89 f8                	mov    %edi,%eax
}
  8031cb:	8d 65 f4             	lea    -0xc(%ebp),%esp
  8031ce:	5b                   	pop    %ebx
  8031cf:	5e                   	pop    %esi
  8031d0:	5f                   	pop    %edi
  8031d1:	c9                   	leave  
  8031d2:	c3                   	ret    

008031d3 <devpipe_read>:
	return _pipeisclosed(fd, p);
}

static ssize_t
devpipe_read(struct Fd *fd, void *vbuf, size_t n)
{
  8031d3:	55                   	push   %ebp
  8031d4:	89 e5                	mov    %esp,%ebp
  8031d6:	57                   	push   %edi
  8031d7:	56                   	push   %esi
  8031d8:	53                   	push   %ebx
  8031d9:	83 ec 18             	sub    $0x18,%esp
  8031dc:	8b 7d 08             	mov    0x8(%ebp),%edi
	uint8_t *buf;
	size_t i;
	struct Pipe *p;

	p = (struct Pipe*)fd2data(fd);
  8031df:	57                   	push   %edi
  8031e0:	e8 1f f9 ff ff       	call   802b04 <fd2data>
  8031e5:	89 c3                	mov    %eax,%ebx
	if (debug)
		cprintf("[%08x] devpipe_read %08x %d rpos %d wpos %d\n",
			thisenv->env_id, uvpt[PGNUM(p)], n, p->p_rpos, p->p_wpos);

	buf = vbuf;
  8031e7:	8b 45 0c             	mov    0xc(%ebp),%eax
  8031ea:	89 45 f0             	mov    %eax,-0x10(%ebp)
  8031ed:	be 00 00 00 00       	mov    $0x0,%esi
	for (i = 0; i < n; i++) {
  8031f2:	83 c4 10             	add    $0x10,%esp
  8031f5:	eb 41                	jmp    803238 <devpipe_read+0x65>
		while (p->p_rpos == p->p_wpos) {
			// pipe is empty
			// if we got any data, return it
			if (i > 0)
				return i;
  8031f7:	89 f0                	mov    %esi,%eax
  8031f9:	eb 44                	jmp    80323f <devpipe_read+0x6c>
			// if all the writers are gone, note eof
			if (_pipeisclosed(fd, p))
  8031fb:	b8 00 00 00 00       	mov    $0x0,%eax
  803200:	eb 3d                	jmp    80323f <devpipe_read+0x6c>
	buf = vbuf;
	for (i = 0; i < n; i++) {
		while (p->p_rpos == p->p_wpos) {
			// pipe is empty
			// if we got any data, return it
			if (i > 0)
  803202:	85 f6                	test   %esi,%esi
  803204:	75 f1                	jne    8031f7 <devpipe_read+0x24>
				return i;
			// if all the writers are gone, note eof
			if (_pipeisclosed(fd, p))
  803206:	89 da                	mov    %ebx,%edx
  803208:	89 f8                	mov    %edi,%eax
  80320a:	e8 e9 fe ff ff       	call   8030f8 <_pipeisclosed>
  80320f:	85 c0                	test   %eax,%eax
  803211:	75 e8                	jne    8031fb <devpipe_read+0x28>
				return 0;
			// yield and see what happens
			if (debug)
				cprintf("devpipe_read yield\n");
			sys_yield();
  803213:	e8 d4 f3 ff ff       	call   8025ec <sys_yield>
		cprintf("[%08x] devpipe_read %08x %d rpos %d wpos %d\n",
			thisenv->env_id, uvpt[PGNUM(p)], n, p->p_rpos, p->p_wpos);

	buf = vbuf;
	for (i = 0; i < n; i++) {
		while (p->p_rpos == p->p_wpos) {
  803218:	8b 03                	mov    (%ebx),%eax
  80321a:	3b 43 04             	cmp    0x4(%ebx),%eax
  80321d:	74 e3                	je     803202 <devpipe_read+0x2f>
				cprintf("devpipe_read yield\n");
			sys_yield();
		}
		// there's a byte.  take it.
		// wait to increment rpos until the byte is taken!
		buf[i] = p->p_buf[p->p_rpos % PIPEBUFSIZ];
  80321f:	25 1f 00 00 80       	and    $0x8000001f,%eax
  803224:	79 05                	jns    80322b <devpipe_read+0x58>
  803226:	48                   	dec    %eax
  803227:	83 c8 e0             	or     $0xffffffe0,%eax
  80322a:	40                   	inc    %eax
  80322b:	8a 44 03 08          	mov    0x8(%ebx,%eax,1),%al
  80322f:	8b 55 f0             	mov    -0x10(%ebp),%edx
  803232:	88 04 16             	mov    %al,(%esi,%edx,1)
		p->p_rpos++;
  803235:	ff 03                	incl   (%ebx)
	if (debug)
		cprintf("[%08x] devpipe_read %08x %d rpos %d wpos %d\n",
			thisenv->env_id, uvpt[PGNUM(p)], n, p->p_rpos, p->p_wpos);

	buf = vbuf;
	for (i = 0; i < n; i++) {
  803237:	46                   	inc    %esi
  803238:	3b 75 10             	cmp    0x10(%ebp),%esi
  80323b:	75 db                	jne    803218 <devpipe_read+0x45>
		// there's a byte.  take it.
		// wait to increment rpos until the byte is taken!
		buf[i] = p->p_buf[p->p_rpos % PIPEBUFSIZ];
		p->p_rpos++;
	}
	return i;
  80323d:	89 f0                	mov    %esi,%eax
}
  80323f:	8d 65 f4             	lea    -0xc(%ebp),%esp
  803242:	5b                   	pop    %ebx
  803243:	5e                   	pop    %esi
  803244:	5f                   	pop    %edi
  803245:	c9                   	leave  
  803246:	c3                   	ret    

00803247 <pipeisclosed>:
	}
}

int
pipeisclosed(int fdnum)
{
  803247:	55                   	push   %ebp
  803248:	89 e5                	mov    %esp,%ebp
  80324a:	83 ec 20             	sub    $0x20,%esp
	struct Fd *fd;
	struct Pipe *p;
	int r;

	if ((r = fd_lookup(fdnum, &fd)) < 0)
  80324d:	8d 45 fc             	lea    -0x4(%ebp),%eax
  803250:	50                   	push   %eax
  803251:	ff 75 08             	pushl  0x8(%ebp)
  803254:	e8 16 f9 ff ff       	call   802b6f <fd_lookup>
  803259:	83 c4 10             	add    $0x10,%esp
  80325c:	85 c0                	test   %eax,%eax
  80325e:	78 18                	js     803278 <pipeisclosed+0x31>
		return r;
	p = (struct Pipe*) fd2data(fd);
  803260:	83 ec 0c             	sub    $0xc,%esp
  803263:	ff 75 fc             	pushl  -0x4(%ebp)
  803266:	e8 99 f8 ff ff       	call   802b04 <fd2data>
  80326b:	89 c2                	mov    %eax,%edx
	return _pipeisclosed(fd, p);
  80326d:	8b 45 fc             	mov    -0x4(%ebp),%eax
  803270:	e8 83 fe ff ff       	call   8030f8 <_pipeisclosed>
  803275:	83 c4 10             	add    $0x10,%esp
}
  803278:	c9                   	leave  
  803279:	c3                   	ret    

0080327a <pipe>:
	uint8_t p_buf[PIPEBUFSIZ];	// data buffer
};

int
pipe(int pfd[2])
{
  80327a:	55                   	push   %ebp
  80327b:	89 e5                	mov    %esp,%ebp
  80327d:	57                   	push   %edi
  80327e:	56                   	push   %esi
  80327f:	53                   	push   %ebx
  803280:	83 ec 28             	sub    $0x28,%esp
  803283:	8b 7d 08             	mov    0x8(%ebp),%edi
	int r;
	struct Fd *fd0, *fd1;
	void *va;

	// allocate the file descriptor table entries
	if ((r = fd_alloc(&fd0)) < 0
  803286:	8d 45 f0             	lea    -0x10(%ebp),%eax
  803289:	50                   	push   %eax
  80328a:	e8 8d f8 ff ff       	call   802b1c <fd_alloc>
  80328f:	89 c3                	mov    %eax,%ebx
  803291:	83 c4 10             	add    $0x10,%esp
  803294:	85 c0                	test   %eax,%eax
  803296:	0f 88 24 01 00 00    	js     8033c0 <pipe+0x146>
  80329c:	83 ec 04             	sub    $0x4,%esp
  80329f:	68 07 04 00 00       	push   $0x407
  8032a4:	ff 75 f0             	pushl  -0x10(%ebp)
  8032a7:	6a 00                	push   $0x0
  8032a9:	e8 fb f2 ff ff       	call   8025a9 <sys_page_alloc>
  8032ae:	89 c3                	mov    %eax,%ebx
  8032b0:	83 c4 10             	add    $0x10,%esp
  8032b3:	85 c0                	test   %eax,%eax
  8032b5:	0f 88 05 01 00 00    	js     8033c0 <pipe+0x146>
	    || (r = sys_page_alloc(0, fd0, PTE_P|PTE_W|PTE_U|PTE_SHARE)) < 0)
		goto err;

	if ((r = fd_alloc(&fd1)) < 0
  8032bb:	83 ec 0c             	sub    $0xc,%esp
  8032be:	8d 45 ec             	lea    -0x14(%ebp),%eax
  8032c1:	50                   	push   %eax
  8032c2:	e8 55 f8 ff ff       	call   802b1c <fd_alloc>
  8032c7:	89 c3                	mov    %eax,%ebx
  8032c9:	83 c4 10             	add    $0x10,%esp
  8032cc:	85 c0                	test   %eax,%eax
  8032ce:	0f 88 dc 00 00 00    	js     8033b0 <pipe+0x136>
  8032d4:	83 ec 04             	sub    $0x4,%esp
  8032d7:	68 07 04 00 00       	push   $0x407
  8032dc:	ff 75 ec             	pushl  -0x14(%ebp)
  8032df:	6a 00                	push   $0x0
  8032e1:	e8 c3 f2 ff ff       	call   8025a9 <sys_page_alloc>
  8032e6:	89 c3                	mov    %eax,%ebx
  8032e8:	83 c4 10             	add    $0x10,%esp
  8032eb:	85 c0                	test   %eax,%eax
  8032ed:	0f 88 bd 00 00 00    	js     8033b0 <pipe+0x136>
	    || (r = sys_page_alloc(0, fd1, PTE_P|PTE_W|PTE_U|PTE_SHARE)) < 0)
		goto err1;

	// allocate the pipe structure as first data page in both
	va = fd2data(fd0);
  8032f3:	83 ec 0c             	sub    $0xc,%esp
  8032f6:	ff 75 f0             	pushl  -0x10(%ebp)
  8032f9:	e8 06 f8 ff ff       	call   802b04 <fd2data>
  8032fe:	89 c6                	mov    %eax,%esi
	if ((r = sys_page_alloc(0, va, PTE_P|PTE_W|PTE_U|PTE_SHARE)) < 0)
  803300:	83 c4 0c             	add    $0xc,%esp
  803303:	68 07 04 00 00       	push   $0x407
  803308:	50                   	push   %eax
  803309:	6a 00                	push   $0x0
  80330b:	e8 99 f2 ff ff       	call   8025a9 <sys_page_alloc>
  803310:	89 c3                	mov    %eax,%ebx
  803312:	83 c4 10             	add    $0x10,%esp
  803315:	85 c0                	test   %eax,%eax
  803317:	0f 88 83 00 00 00    	js     8033a0 <pipe+0x126>
		goto err2;
	if ((r = sys_page_map(0, va, 0, fd2data(fd1), PTE_P|PTE_W|PTE_U|PTE_SHARE)) < 0)
  80331d:	83 ec 0c             	sub    $0xc,%esp
  803320:	ff 75 ec             	pushl  -0x14(%ebp)
  803323:	e8 dc f7 ff ff       	call   802b04 <fd2data>
  803328:	c7 04 24 07 04 00 00 	movl   $0x407,(%esp)
  80332f:	50                   	push   %eax
  803330:	6a 00                	push   $0x0
  803332:	56                   	push   %esi
  803333:	6a 00                	push   $0x0
  803335:	e8 2d f2 ff ff       	call   802567 <sys_page_map>
  80333a:	89 c3                	mov    %eax,%ebx
  80333c:	83 c4 20             	add    $0x20,%esp
  80333f:	85 c0                	test   %eax,%eax
  803341:	78 4f                	js     803392 <pipe+0x118>
		goto err3;

	// set up fd structures
	fd0->fd_dev_id = devpipe.dev_id;
  803343:	8b 15 84 90 80 00    	mov    0x809084,%edx
  803349:	8b 45 f0             	mov    -0x10(%ebp),%eax
  80334c:	89 10                	mov    %edx,(%eax)
	fd0->fd_omode = O_RDONLY;
  80334e:	8b 45 f0             	mov    -0x10(%ebp),%eax
  803351:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)

	fd1->fd_dev_id = devpipe.dev_id;
  803358:	8b 15 84 90 80 00    	mov    0x809084,%edx
  80335e:	8b 45 ec             	mov    -0x14(%ebp),%eax
  803361:	89 10                	mov    %edx,(%eax)
	fd1->fd_omode = O_WRONLY;
  803363:	8b 45 ec             	mov    -0x14(%ebp),%eax
  803366:	c7 40 08 01 00 00 00 	movl   $0x1,0x8(%eax)

	if (debug)
		cprintf("[%08x] pipecreate %08x\n", thisenv->env_id, uvpt[PGNUM(va)]);

	pfd[0] = fd2num(fd0);
  80336d:	83 ec 0c             	sub    $0xc,%esp
  803370:	ff 75 f0             	pushl  -0x10(%ebp)
  803373:	e8 7c f7 ff ff       	call   802af4 <fd2num>
  803378:	89 07                	mov    %eax,(%edi)
	pfd[1] = fd2num(fd1);
  80337a:	83 c4 04             	add    $0x4,%esp
  80337d:	ff 75 ec             	pushl  -0x14(%ebp)
  803380:	e8 6f f7 ff ff       	call   802af4 <fd2num>
  803385:	89 47 04             	mov    %eax,0x4(%edi)
  803388:	bb 00 00 00 00       	mov    $0x0,%ebx
	return 0;
  80338d:	83 c4 10             	add    $0x10,%esp
  803390:	eb 2e                	jmp    8033c0 <pipe+0x146>

    err3:
	sys_page_unmap(0, va);
  803392:	83 ec 08             	sub    $0x8,%esp
  803395:	56                   	push   %esi
  803396:	6a 00                	push   $0x0
  803398:	e8 88 f1 ff ff       	call   802525 <sys_page_unmap>
  80339d:	83 c4 10             	add    $0x10,%esp
    err2:
	sys_page_unmap(0, fd1);
  8033a0:	83 ec 08             	sub    $0x8,%esp
  8033a3:	ff 75 ec             	pushl  -0x14(%ebp)
  8033a6:	6a 00                	push   $0x0
  8033a8:	e8 78 f1 ff ff       	call   802525 <sys_page_unmap>
  8033ad:	83 c4 10             	add    $0x10,%esp
    err1:
	sys_page_unmap(0, fd0);
  8033b0:	83 ec 08             	sub    $0x8,%esp
  8033b3:	ff 75 f0             	pushl  -0x10(%ebp)
  8033b6:	6a 00                	push   $0x0
  8033b8:	e8 68 f1 ff ff       	call   802525 <sys_page_unmap>
  8033bd:	83 c4 10             	add    $0x10,%esp
    err:
	return r;
}
  8033c0:	89 d8                	mov    %ebx,%eax
  8033c2:	8d 65 f4             	lea    -0xc(%ebp),%esp
  8033c5:	5b                   	pop    %ebx
  8033c6:	5e                   	pop    %esi
  8033c7:	5f                   	pop    %edi
  8033c8:	c9                   	leave  
  8033c9:	c3                   	ret    
	...

008033cc <devcons_close>:
	return tot;
}

static int
devcons_close(struct Fd *fd)
{
  8033cc:	55                   	push   %ebp
  8033cd:	89 e5                	mov    %esp,%ebp
	USED(fd);

	return 0;
}
  8033cf:	b8 00 00 00 00       	mov    $0x0,%eax
  8033d4:	c9                   	leave  
  8033d5:	c3                   	ret    

008033d6 <devcons_stat>:

static int
devcons_stat(struct Fd *fd, struct Stat *stat)
{
  8033d6:	55                   	push   %ebp
  8033d7:	89 e5                	mov    %esp,%ebp
  8033d9:	83 ec 10             	sub    $0x10,%esp
	strcpy(stat->st_name, "<cons>");
  8033dc:	68 67 42 80 00       	push   $0x804267
  8033e1:	ff 75 0c             	pushl  0xc(%ebp)
  8033e4:	e8 aa ec ff ff       	call   802093 <strcpy>
	return 0;
}
  8033e9:	b8 00 00 00 00       	mov    $0x0,%eax
  8033ee:	c9                   	leave  
  8033ef:	c3                   	ret    

008033f0 <devcons_write>:
	return 1;
}

static ssize_t
devcons_write(struct Fd *fd, const void *vbuf, size_t n)
{
  8033f0:	55                   	push   %ebp
  8033f1:	89 e5                	mov    %esp,%ebp
  8033f3:	57                   	push   %edi
  8033f4:	56                   	push   %esi
  8033f5:	53                   	push   %ebx
  8033f6:	81 ec 8c 00 00 00    	sub    $0x8c,%esp
  8033fc:	be 00 00 00 00       	mov    $0x0,%esi
  803401:	8d bd 74 ff ff ff    	lea    -0x8c(%ebp),%edi
  803407:	eb 2c                	jmp    803435 <devcons_write+0x45>
	char buf[128];

	// mistake: have to nul-terminate arg to sys_cputs,
	// so we have to copy vbuf into buf in chunks and nul-terminate.
	for (tot = 0; tot < n; tot += m) {
		m = n - tot;
  803409:	8b 5d 10             	mov    0x10(%ebp),%ebx
  80340c:	29 c3                	sub    %eax,%ebx
		if (m > sizeof(buf) - 1)
  80340e:	83 fb 7f             	cmp    $0x7f,%ebx
  803411:	76 05                	jbe    803418 <devcons_write+0x28>
  803413:	bb 7f 00 00 00       	mov    $0x7f,%ebx
			m = sizeof(buf) - 1;
		memmove(buf, (char*)vbuf + tot, m);
  803418:	83 ec 04             	sub    $0x4,%esp
  80341b:	53                   	push   %ebx
  80341c:	03 45 0c             	add    0xc(%ebp),%eax
  80341f:	50                   	push   %eax
  803420:	57                   	push   %edi
  803421:	e8 da ed ff ff       	call   802200 <memmove>
		sys_cputs(buf, m);
  803426:	83 c4 08             	add    $0x8,%esp
  803429:	53                   	push   %ebx
  80342a:	57                   	push   %edi
  80342b:	e8 a7 ef ff ff       	call   8023d7 <sys_cputs>
	int tot, m;
	char buf[128];

	// mistake: have to nul-terminate arg to sys_cputs,
	// so we have to copy vbuf into buf in chunks and nul-terminate.
	for (tot = 0; tot < n; tot += m) {
  803430:	01 de                	add    %ebx,%esi
  803432:	83 c4 10             	add    $0x10,%esp
  803435:	89 f0                	mov    %esi,%eax
  803437:	3b 75 10             	cmp    0x10(%ebp),%esi
  80343a:	72 cd                	jb     803409 <devcons_write+0x19>
			m = sizeof(buf) - 1;
		memmove(buf, (char*)vbuf + tot, m);
		sys_cputs(buf, m);
	}
	return tot;
}
  80343c:	8d 65 f4             	lea    -0xc(%ebp),%esp
  80343f:	5b                   	pop    %ebx
  803440:	5e                   	pop    %esi
  803441:	5f                   	pop    %edi
  803442:	c9                   	leave  
  803443:	c3                   	ret    

00803444 <cputchar>:
#include <inc/string.h>
#include <inc/lib.h>

void
cputchar(int ch)
{
  803444:	55                   	push   %ebp
  803445:	89 e5                	mov    %esp,%ebp
  803447:	83 ec 20             	sub    $0x20,%esp
	char c = ch;
  80344a:	8b 45 08             	mov    0x8(%ebp),%eax
  80344d:	88 45 ff             	mov    %al,-0x1(%ebp)

	// Unlike standard Unix's putchar,
	// the cputchar function _always_ outputs to the system console.
	sys_cputs(&c, 1);
  803450:	6a 01                	push   $0x1
  803452:	8d 45 ff             	lea    -0x1(%ebp),%eax
  803455:	50                   	push   %eax
  803456:	e8 7c ef ff ff       	call   8023d7 <sys_cputs>
  80345b:	83 c4 10             	add    $0x10,%esp
}
  80345e:	c9                   	leave  
  80345f:	c3                   	ret    

00803460 <devcons_read>:
	return fd2num(fd);
}

static ssize_t
devcons_read(struct Fd *fd, void *vbuf, size_t n)
{
  803460:	55                   	push   %ebp
  803461:	89 e5                	mov    %esp,%ebp
  803463:	83 ec 08             	sub    $0x8,%esp
	int c;

	if (n == 0)
  803466:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
  80346a:	74 27                	je     803493 <devcons_read+0x33>
  80346c:	eb 05                	jmp    803473 <devcons_read+0x13>
		return 0;

	while ((c = sys_cgetc()) == 0)
		sys_yield();
  80346e:	e8 79 f1 ff ff       	call   8025ec <sys_yield>
	int c;

	if (n == 0)
		return 0;

	while ((c = sys_cgetc()) == 0)
  803473:	e8 40 ef ff ff       	call   8023b8 <sys_cgetc>
  803478:	89 c2                	mov    %eax,%edx
  80347a:	85 c0                	test   %eax,%eax
  80347c:	74 f0                	je     80346e <devcons_read+0xe>
		sys_yield();
	if (c < 0)
  80347e:	85 c0                	test   %eax,%eax
  803480:	78 16                	js     803498 <devcons_read+0x38>
		return c;
	if (c == 0x04)	// ctl-d is eof
  803482:	83 f8 04             	cmp    $0x4,%eax
  803485:	74 0c                	je     803493 <devcons_read+0x33>
		return 0;
	*(char*)vbuf = c;
  803487:	8b 45 0c             	mov    0xc(%ebp),%eax
  80348a:	88 10                	mov    %dl,(%eax)
  80348c:	ba 01 00 00 00       	mov    $0x1,%edx
  803491:	eb 05                	jmp    803498 <devcons_read+0x38>
	return 1;
  803493:	ba 00 00 00 00       	mov    $0x0,%edx
}
  803498:	89 d0                	mov    %edx,%eax
  80349a:	c9                   	leave  
  80349b:	c3                   	ret    

0080349c <opencons>:
	return fd->fd_dev_id == devcons.dev_id;
}

int
opencons(void)
{
  80349c:	55                   	push   %ebp
  80349d:	89 e5                	mov    %esp,%ebp
  80349f:	83 ec 24             	sub    $0x24,%esp
	int r;
	struct Fd* fd;

	if ((r = fd_alloc(&fd)) < 0)
  8034a2:	8d 45 fc             	lea    -0x4(%ebp),%eax
  8034a5:	50                   	push   %eax
  8034a6:	e8 71 f6 ff ff       	call   802b1c <fd_alloc>
  8034ab:	83 c4 10             	add    $0x10,%esp
  8034ae:	85 c0                	test   %eax,%eax
  8034b0:	78 3b                	js     8034ed <opencons+0x51>
		return r;
	if ((r = sys_page_alloc(0, fd, PTE_P|PTE_U|PTE_W|PTE_SHARE)) < 0)
  8034b2:	83 ec 04             	sub    $0x4,%esp
  8034b5:	68 07 04 00 00       	push   $0x407
  8034ba:	ff 75 fc             	pushl  -0x4(%ebp)
  8034bd:	6a 00                	push   $0x0
  8034bf:	e8 e5 f0 ff ff       	call   8025a9 <sys_page_alloc>
  8034c4:	83 c4 10             	add    $0x10,%esp
  8034c7:	85 c0                	test   %eax,%eax
  8034c9:	78 22                	js     8034ed <opencons+0x51>
		return r;
	fd->fd_dev_id = devcons.dev_id;
  8034cb:	a1 a0 90 80 00       	mov    0x8090a0,%eax
  8034d0:	8b 55 fc             	mov    -0x4(%ebp),%edx
  8034d3:	89 02                	mov    %eax,(%edx)
	fd->fd_omode = O_RDWR;
  8034d5:	8b 45 fc             	mov    -0x4(%ebp),%eax
  8034d8:	c7 40 08 02 00 00 00 	movl   $0x2,0x8(%eax)
	return fd2num(fd);
  8034df:	83 ec 0c             	sub    $0xc,%esp
  8034e2:	ff 75 fc             	pushl  -0x4(%ebp)
  8034e5:	e8 0a f6 ff ff       	call   802af4 <fd2num>
  8034ea:	83 c4 10             	add    $0x10,%esp
}
  8034ed:	c9                   	leave  
  8034ee:	c3                   	ret    

008034ef <iscons>:
	.dev_stat =	devcons_stat
};

int
iscons(int fdnum)
{
  8034ef:	55                   	push   %ebp
  8034f0:	89 e5                	mov    %esp,%ebp
  8034f2:	83 ec 20             	sub    $0x20,%esp
	int r;
	struct Fd *fd;

	if ((r = fd_lookup(fdnum, &fd)) < 0)
  8034f5:	8d 45 fc             	lea    -0x4(%ebp),%eax
  8034f8:	50                   	push   %eax
  8034f9:	ff 75 08             	pushl  0x8(%ebp)
  8034fc:	e8 6e f6 ff ff       	call   802b6f <fd_lookup>
  803501:	83 c4 10             	add    $0x10,%esp
  803504:	85 c0                	test   %eax,%eax
  803506:	78 11                	js     803519 <iscons+0x2a>
		return r;
	return fd->fd_dev_id == devcons.dev_id;
  803508:	8b 45 fc             	mov    -0x4(%ebp),%eax
  80350b:	8b 00                	mov    (%eax),%eax
  80350d:	3b 05 a0 90 80 00    	cmp    0x8090a0,%eax
  803513:	0f 94 c0             	sete   %al
  803516:	0f b6 c0             	movzbl %al,%eax
}
  803519:	c9                   	leave  
  80351a:	c3                   	ret    

0080351b <getchar>:
	sys_cputs(&c, 1);
}

int
getchar(void)
{
  80351b:	55                   	push   %ebp
  80351c:	89 e5                	mov    %esp,%ebp
  80351e:	83 ec 1c             	sub    $0x1c,%esp
	int r;

	// JOS does, however, support standard _input_ redirection,
	// allowing the user to redirect script files to the shell and such.
	// getchar() reads a character from file descriptor 0.
	r = read(0, &c, 1);
  803521:	6a 01                	push   $0x1
  803523:	8d 45 ff             	lea    -0x1(%ebp),%eax
  803526:	50                   	push   %eax
  803527:	6a 00                	push   $0x0
  803529:	e8 80 f8 ff ff       	call   802dae <read>
	if (r < 0)
  80352e:	83 c4 10             	add    $0x10,%esp
  803531:	85 c0                	test   %eax,%eax
  803533:	78 0f                	js     803544 <getchar+0x29>
		return r;
	if (r < 1)
  803535:	85 c0                	test   %eax,%eax
  803537:	75 07                	jne    803540 <getchar+0x25>
  803539:	b8 f8 ff ff ff       	mov    $0xfffffff8,%eax
  80353e:	eb 04                	jmp    803544 <getchar+0x29>
		return -E_EOF;
	return c;
  803540:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
  803544:	c9                   	leave  
  803545:	c3                   	ret    
	...

00803548 <__udivdi3>:
#endif

#ifdef L_udivdi3
UDWtype
__udivdi3 (UDWtype n, UDWtype d)
{
  803548:	55                   	push   %ebp
  803549:	89 e5                	mov    %esp,%ebp
  80354b:	57                   	push   %edi
  80354c:	56                   	push   %esi
  80354d:	83 ec 28             	sub    $0x28,%esp
  803550:	c7 45 d8 00 00 00 00 	movl   $0x0,-0x28(%ebp)
  803557:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
  80355e:	8b 45 10             	mov    0x10(%ebp),%eax
  803561:	8b 55 14             	mov    0x14(%ebp),%edx
  DWunion rr;
  UWtype d0, d1, n0, n1, n2;
  UWtype q0, q1;
  UWtype b, bm;

  d0 = dd.s.low;
  803564:	89 45 f4             	mov    %eax,-0xc(%ebp)
  803567:	89 c1                	mov    %eax,%ecx
  d1 = dd.s.high;
  803569:	89 d7                	mov    %edx,%edi
  n0 = nn.s.low;
  80356b:	8b 45 08             	mov    0x8(%ebp),%eax
  80356e:	89 45 ec             	mov    %eax,-0x14(%ebp)
  n1 = nn.s.high;
  803571:	8b 55 0c             	mov    0xc(%ebp),%edx
  803574:	89 55 e8             	mov    %edx,-0x18(%ebp)

#if !UDIV_NEEDS_NORMALIZATION
  if (d1 == 0)
  803577:	85 ff                	test   %edi,%edi
  803579:	75 21                	jne    80359c <__udivdi3+0x54>
    {
      if (d0 > n1)
  80357b:	39 d1                	cmp    %edx,%ecx
  80357d:	76 49                	jbe    8035c8 <__udivdi3+0x80>
	{
	  /* 0q = nn / 0D */

	  udiv_qrnnd (q0, n0, n1, n0, d0);
  80357f:	f7 f1                	div    %ecx
  803581:	89 c1                	mov    %eax,%ecx
  803583:	31 c0                	xor    %eax,%eax
  803585:	8d 76 00             	lea    0x0(%esi),%esi
		}
	    }
	}
    }

  const DWunion ww = {{.low = q0, .high = q1}};
  803588:	89 4d d8             	mov    %ecx,-0x28(%ebp)
  80358b:	89 45 dc             	mov    %eax,-0x24(%ebp)
#ifdef L_udivdi3
UDWtype
__udivdi3 (UDWtype n, UDWtype d)
{
  return __udivmoddi4 (n, d, (UDWtype *) 0);
}
  80358e:	8b 45 d8             	mov    -0x28(%ebp),%eax
  803591:	8b 55 dc             	mov    -0x24(%ebp),%edx
  803594:	83 c4 28             	add    $0x28,%esp
  803597:	5e                   	pop    %esi
  803598:	5f                   	pop    %edi
  803599:	c9                   	leave  
  80359a:	c3                   	ret    
  80359b:	90                   	nop
    }
#endif /* UDIV_NEEDS_NORMALIZATION */

  else
    {
      if (d1 > n1)
  80359c:	3b 7d e8             	cmp    -0x18(%ebp),%edi
  80359f:	0f 87 97 00 00 00    	ja     80363c <__udivdi3+0xf4>
	}
      else
	{
	  /* 0q = NN / dd */

	  count_leading_zeros (bm, d1);
  8035a5:	0f bd c7             	bsr    %edi,%eax
	  if (bm == 0)
  8035a8:	83 f0 1f             	xor    $0x1f,%eax
  8035ab:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  8035ae:	75 34                	jne    8035e4 <__udivdi3+0x9c>

		 This special case is necessary, not an optimization.  */

	      /* The condition on the next line takes advantage of that
		 n1 >= d1 (true due to program flow).  */
	      if (n1 > d1 || n0 >= d0)
  8035b0:	3b 7d e8             	cmp    -0x18(%ebp),%edi
  8035b3:	72 08                	jb     8035bd <__udivdi3+0x75>
  8035b5:	8b 55 ec             	mov    -0x14(%ebp),%edx
  8035b8:	39 55 f4             	cmp    %edx,-0xc(%ebp)
  8035bb:	77 7f                	ja     80363c <__udivdi3+0xf4>
		{
		  q0 = 1;
		  sub_ddmmss (n1, n0, n1, n0, d1, d0);
  8035bd:	b9 01 00 00 00       	mov    $0x1,%ecx
  8035c2:	31 c0                	xor    %eax,%eax
  8035c4:	eb c2                	jmp    803588 <__udivdi3+0x40>
  8035c6:	66 90                	xchg   %ax,%ax
	}
      else
	{
	  /* qq = NN / 0d */

	  if (d0 == 0)
  8035c8:	8b 45 f4             	mov    -0xc(%ebp),%eax
  8035cb:	85 c0                	test   %eax,%eax
  8035cd:	74 79                	je     803648 <__udivdi3+0x100>
	    d0 = 1 / d0;	/* Divide intentionally by zero.  */

	  udiv_qrnnd (q1, n1, 0, n1, d0);
  8035cf:	8b 45 e8             	mov    -0x18(%ebp),%eax
  8035d2:	89 fa                	mov    %edi,%edx
  8035d4:	f7 f1                	div    %ecx
  8035d6:	89 c6                	mov    %eax,%esi
	  udiv_qrnnd (q0, n0, n1, n0, d0);
  8035d8:	8b 45 ec             	mov    -0x14(%ebp),%eax
  8035db:	f7 f1                	div    %ecx
  8035dd:	89 c1                	mov    %eax,%ecx
  8035df:	89 f0                	mov    %esi,%eax
  8035e1:	eb a5                	jmp    803588 <__udivdi3+0x40>
  8035e3:	90                   	nop
	      UWtype m1, m0;
	      /* Normalize.  */

	      b = W_TYPE_SIZE - bm;

	      d1 = (d1 << bm) | (d0 >> b);
  8035e4:	b8 20 00 00 00       	mov    $0x20,%eax
  8035e9:	2b 45 e4             	sub    -0x1c(%ebp),%eax
  8035ec:	89 45 f0             	mov    %eax,-0x10(%ebp)
  8035ef:	89 fa                	mov    %edi,%edx
  8035f1:	8a 4d e4             	mov    -0x1c(%ebp),%cl
  8035f4:	d3 e2                	shl    %cl,%edx
  8035f6:	8b 45 f4             	mov    -0xc(%ebp),%eax
  8035f9:	8a 4d f0             	mov    -0x10(%ebp),%cl
  8035fc:	d3 e8                	shr    %cl,%eax
  8035fe:	89 d7                	mov    %edx,%edi
  803600:	09 c7                	or     %eax,%edi
	      d0 = d0 << bm;
  803602:	8b 75 f4             	mov    -0xc(%ebp),%esi
  803605:	8a 4d e4             	mov    -0x1c(%ebp),%cl
  803608:	d3 e6                	shl    %cl,%esi
	      n2 = n1 >> b;
	      n1 = (n1 << bm) | (n0 >> b);
  80360a:	8b 45 e8             	mov    -0x18(%ebp),%eax
  80360d:	d3 e0                	shl    %cl,%eax
  80360f:	8b 55 ec             	mov    -0x14(%ebp),%edx
  803612:	8a 4d f0             	mov    -0x10(%ebp),%cl
  803615:	d3 ea                	shr    %cl,%edx
  803617:	09 d0                	or     %edx,%eax
  803619:	89 45 d4             	mov    %eax,-0x2c(%ebp)
	      n0 = n0 << bm;

	      udiv_qrnnd (q0, n1, n2, n1, d1);
  80361c:	8b 55 e8             	mov    -0x18(%ebp),%edx
  80361f:	d3 ea                	shr    %cl,%edx
  803621:	f7 f7                	div    %edi
  803623:	89 d7                	mov    %edx,%edi
  803625:	89 45 d0             	mov    %eax,-0x30(%ebp)
	      umul_ppmm (m1, m0, q0, d0);
  803628:	f7 e6                	mul    %esi
  80362a:	89 c6                	mov    %eax,%esi

	      if (m1 > n1 || (m1 == n1 && m0 > n0))
  80362c:	39 d7                	cmp    %edx,%edi
  80362e:	72 38                	jb     803668 <__udivdi3+0x120>
  803630:	74 27                	je     803659 <__udivdi3+0x111>
  803632:	8b 4d d0             	mov    -0x30(%ebp),%ecx
  803635:	31 c0                	xor    %eax,%eax
  803637:	e9 4c ff ff ff       	jmp    803588 <__udivdi3+0x40>
		{
		  q0--;
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
  80363c:	31 c9                	xor    %ecx,%ecx
  80363e:	31 c0                	xor    %eax,%eax
  803640:	e9 43 ff ff ff       	jmp    803588 <__udivdi3+0x40>
  803645:	8d 76 00             	lea    0x0(%esi),%esi
      else
	{
	  /* qq = NN / 0d */

	  if (d0 == 0)
	    d0 = 1 / d0;	/* Divide intentionally by zero.  */
  803648:	b8 01 00 00 00       	mov    $0x1,%eax
  80364d:	31 d2                	xor    %edx,%edx
  80364f:	f7 75 f4             	divl   -0xc(%ebp)
  803652:	89 c1                	mov    %eax,%ecx
  803654:	e9 76 ff ff ff       	jmp    8035cf <__udivdi3+0x87>
	      n0 = n0 << bm;

	      udiv_qrnnd (q0, n1, n2, n1, d1);
	      umul_ppmm (m1, m0, q0, d0);

	      if (m1 > n1 || (m1 == n1 && m0 > n0))
  803659:	8b 45 ec             	mov    -0x14(%ebp),%eax
  80365c:	8a 4d e4             	mov    -0x1c(%ebp),%cl
  80365f:	d3 e0                	shl    %cl,%eax
  803661:	39 f0                	cmp    %esi,%eax
  803663:	73 cd                	jae    803632 <__udivdi3+0xea>
  803665:	8d 76 00             	lea    0x0(%esi),%esi
		{
		  q0--;
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
  803668:	8b 4d d0             	mov    -0x30(%ebp),%ecx
  80366b:	49                   	dec    %ecx
  80366c:	31 c0                	xor    %eax,%eax
  80366e:	e9 15 ff ff ff       	jmp    803588 <__udivdi3+0x40>
	...

00803674 <__umoddi3>:
#endif

#ifdef L_umoddi3
UDWtype
__umoddi3 (UDWtype u, UDWtype v)
{
  803674:	55                   	push   %ebp
  803675:	89 e5                	mov    %esp,%ebp
  803677:	57                   	push   %edi
  803678:	56                   	push   %esi
  803679:	83 ec 30             	sub    $0x30,%esp
  80367c:	c7 45 d0 00 00 00 00 	movl   $0x0,-0x30(%ebp)
  803683:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%ebp)
  80368a:	8b 75 08             	mov    0x8(%ebp),%esi
  80368d:	8b 7d 0c             	mov    0xc(%ebp),%edi
  803690:	8b 45 10             	mov    0x10(%ebp),%eax
  803693:	8b 55 14             	mov    0x14(%ebp),%edx
  DWunion rr;
  UWtype d0, d1, n0, n1, n2;
  UWtype q0, q1;
  UWtype b, bm;

  d0 = dd.s.low;
  803696:	89 45 ec             	mov    %eax,-0x14(%ebp)
  803699:	89 c1                	mov    %eax,%ecx
  d1 = dd.s.high;
  80369b:	89 55 e8             	mov    %edx,-0x18(%ebp)
  n0 = nn.s.low;
  80369e:	89 75 f4             	mov    %esi,-0xc(%ebp)
  n1 = nn.s.high;
  8036a1:	89 7d e0             	mov    %edi,-0x20(%ebp)

#if !UDIV_NEEDS_NORMALIZATION
  if (d1 == 0)
  8036a4:	85 d2                	test   %edx,%edx
  8036a6:	75 1c                	jne    8036c4 <__umoddi3+0x50>
    {
      if (d0 > n1)
  8036a8:	89 fa                	mov    %edi,%edx
  8036aa:	39 f8                	cmp    %edi,%eax
  8036ac:	0f 86 c2 00 00 00    	jbe    803774 <__umoddi3+0x100>
	{
	  /* 0q = nn / 0D */

	  udiv_qrnnd (q0, n0, n1, n0, d0);
  8036b2:	89 f0                	mov    %esi,%eax
  8036b4:	f7 f1                	div    %ecx
	  /* Remainder in n0.  */
	}

      if (rp != 0)
	{
	  rr.s.low = n0;
  8036b6:	89 55 d0             	mov    %edx,-0x30(%ebp)
	  rr.s.high = 0;
  8036b9:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%ebp)
  8036c0:	eb 12                	jmp    8036d4 <__umoddi3+0x60>
  8036c2:	66 90                	xchg   %ax,%ax
    }
#endif /* UDIV_NEEDS_NORMALIZATION */

  else
    {
      if (d1 > n1)
  8036c4:	8b 4d e0             	mov    -0x20(%ebp),%ecx
  8036c7:	39 4d e8             	cmp    %ecx,-0x18(%ebp)
  8036ca:	76 18                	jbe    8036e4 <__umoddi3+0x70>
	  q1 = 0;

	  /* Remainder in n1n0.  */
	  if (rp != 0)
	    {
	      rr.s.low = n0;
  8036cc:	89 75 d0             	mov    %esi,-0x30(%ebp)
	      rr.s.high = n1;
  8036cf:	89 7d d4             	mov    %edi,-0x2c(%ebp)
  8036d2:	66 90                	xchg   %ax,%ax
  UDWtype w;

  (void) __udivmoddi4 (u, v, &w);

  return w;
}
  8036d4:	8b 45 d0             	mov    -0x30(%ebp),%eax
  8036d7:	8b 55 d4             	mov    -0x2c(%ebp),%edx
  8036da:	83 c4 30             	add    $0x30,%esp
  8036dd:	5e                   	pop    %esi
  8036de:	5f                   	pop    %edi
  8036df:	c9                   	leave  
  8036e0:	c3                   	ret    
  8036e1:	8d 76 00             	lea    0x0(%esi),%esi
	}
      else
	{
	  /* 0q = NN / dd */

	  count_leading_zeros (bm, d1);
  8036e4:	0f bd 45 e8          	bsr    -0x18(%ebp),%eax
	  if (bm == 0)
  8036e8:	83 f0 1f             	xor    $0x1f,%eax
  8036eb:	89 45 dc             	mov    %eax,-0x24(%ebp)
  8036ee:	0f 84 ac 00 00 00    	je     8037a0 <__umoddi3+0x12c>
	      UWtype m1, m0;
	      /* Normalize.  */

	      b = W_TYPE_SIZE - bm;

	      d1 = (d1 << bm) | (d0 >> b);
  8036f4:	b8 20 00 00 00       	mov    $0x20,%eax
  8036f9:	2b 45 dc             	sub    -0x24(%ebp),%eax
  8036fc:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  8036ff:	8b 55 e8             	mov    -0x18(%ebp),%edx
  803702:	8a 4d dc             	mov    -0x24(%ebp),%cl
  803705:	d3 e2                	shl    %cl,%edx
  803707:	8b 45 ec             	mov    -0x14(%ebp),%eax
  80370a:	8a 4d e4             	mov    -0x1c(%ebp),%cl
  80370d:	d3 e8                	shr    %cl,%eax
  80370f:	89 d6                	mov    %edx,%esi
  803711:	09 c6                	or     %eax,%esi
	      d0 = d0 << bm;
  803713:	8b 45 ec             	mov    -0x14(%ebp),%eax
  803716:	8a 4d dc             	mov    -0x24(%ebp),%cl
  803719:	d3 e0                	shl    %cl,%eax
  80371b:	89 45 cc             	mov    %eax,-0x34(%ebp)
	      n2 = n1 >> b;
	      n1 = (n1 << bm) | (n0 >> b);
	      n0 = n0 << bm;
  80371e:	8b 7d f4             	mov    -0xc(%ebp),%edi
  803721:	d3 e7                	shl    %cl,%edi

	      udiv_qrnnd (q0, n1, n2, n1, d1);
  803723:	8b 45 e0             	mov    -0x20(%ebp),%eax
  803726:	d3 e0                	shl    %cl,%eax
  803728:	8b 55 f4             	mov    -0xc(%ebp),%edx
  80372b:	8a 4d e4             	mov    -0x1c(%ebp),%cl
  80372e:	d3 ea                	shr    %cl,%edx
  803730:	09 d0                	or     %edx,%eax
  803732:	8b 55 e0             	mov    -0x20(%ebp),%edx
  803735:	d3 ea                	shr    %cl,%edx
  803737:	f7 f6                	div    %esi
  803739:	89 55 f0             	mov    %edx,-0x10(%ebp)
	      umul_ppmm (m1, m0, q0, d0);
  80373c:	f7 65 cc             	mull   -0x34(%ebp)

	      if (m1 > n1 || (m1 == n1 && m0 > n0))
  80373f:	39 55 f0             	cmp    %edx,-0x10(%ebp)
  803742:	0f 82 8d 00 00 00    	jb     8037d5 <__umoddi3+0x161>
  803748:	0f 84 91 00 00 00    	je     8037df <__umoddi3+0x16b>
	      q1 = 0;

	      /* Remainder in (n1n0 - m1m0) >> bm.  */
	      if (rp != 0)
		{
		  sub_ddmmss (n1, n0, n1, n0, m1, m0);
  80374e:	8b 75 f0             	mov    -0x10(%ebp),%esi
  803751:	29 c7                	sub    %eax,%edi
  803753:	19 d6                	sbb    %edx,%esi
		  rr.s.low = (n1 << b) | (n0 >> bm);
  803755:	89 f2                	mov    %esi,%edx
  803757:	8a 4d e4             	mov    -0x1c(%ebp),%cl
  80375a:	d3 e2                	shl    %cl,%edx
  80375c:	89 f8                	mov    %edi,%eax
  80375e:	8a 4d dc             	mov    -0x24(%ebp),%cl
  803761:	d3 e8                	shr    %cl,%eax
  803763:	09 c2                	or     %eax,%edx
  803765:	89 55 d0             	mov    %edx,-0x30(%ebp)
		  rr.s.high = n1 >> bm;
  803768:	d3 ee                	shr    %cl,%esi
  80376a:	89 75 d4             	mov    %esi,-0x2c(%ebp)
  80376d:	e9 62 ff ff ff       	jmp    8036d4 <__umoddi3+0x60>
  803772:	66 90                	xchg   %ax,%ax
	}
      else
	{
	  /* qq = NN / 0d */

	  if (d0 == 0)
  803774:	8b 45 ec             	mov    -0x14(%ebp),%eax
  803777:	85 c0                	test   %eax,%eax
  803779:	74 15                	je     803790 <__umoddi3+0x11c>
	    d0 = 1 / d0;	/* Divide intentionally by zero.  */

	  udiv_qrnnd (q1, n1, 0, n1, d0);
  80377b:	8b 45 e0             	mov    -0x20(%ebp),%eax
  80377e:	8b 55 e8             	mov    -0x18(%ebp),%edx
  803781:	f7 f1                	div    %ecx
	  udiv_qrnnd (q0, n0, n1, n0, d0);
  803783:	8b 45 f4             	mov    -0xc(%ebp),%eax
  803786:	f7 f1                	div    %ecx
  803788:	e9 29 ff ff ff       	jmp    8036b6 <__umoddi3+0x42>
  80378d:	8d 76 00             	lea    0x0(%esi),%esi
      else
	{
	  /* qq = NN / 0d */

	  if (d0 == 0)
	    d0 = 1 / d0;	/* Divide intentionally by zero.  */
  803790:	b8 01 00 00 00       	mov    $0x1,%eax
  803795:	31 d2                	xor    %edx,%edx
  803797:	f7 75 ec             	divl   -0x14(%ebp)
  80379a:	89 c1                	mov    %eax,%ecx
  80379c:	eb dd                	jmp    80377b <__umoddi3+0x107>
  80379e:	66 90                	xchg   %ax,%ax

		 This special case is necessary, not an optimization.  */

	      /* The condition on the next line takes advantage of that
		 n1 >= d1 (true due to program flow).  */
	      if (n1 > d1 || n0 >= d0)
  8037a0:	8b 45 e0             	mov    -0x20(%ebp),%eax
  8037a3:	39 45 e8             	cmp    %eax,-0x18(%ebp)
  8037a6:	72 19                	jb     8037c1 <__umoddi3+0x14d>
  8037a8:	8b 55 f4             	mov    -0xc(%ebp),%edx
  8037ab:	39 55 ec             	cmp    %edx,-0x14(%ebp)
  8037ae:	76 11                	jbe    8037c1 <__umoddi3+0x14d>

	      q1 = 0;

	      if (rp != 0)
		{
		  rr.s.low = n0;
  8037b0:	8b 55 f4             	mov    -0xc(%ebp),%edx
  8037b3:	89 55 d0             	mov    %edx,-0x30(%ebp)
		  rr.s.high = n1;
  8037b6:	8b 4d e0             	mov    -0x20(%ebp),%ecx
  8037b9:	89 4d d4             	mov    %ecx,-0x2c(%ebp)
  8037bc:	e9 13 ff ff ff       	jmp    8036d4 <__umoddi3+0x60>
	      /* The condition on the next line takes advantage of that
		 n1 >= d1 (true due to program flow).  */
	      if (n1 > d1 || n0 >= d0)
		{
		  q0 = 1;
		  sub_ddmmss (n1, n0, n1, n0, d1, d0);
  8037c1:	8b 4d e0             	mov    -0x20(%ebp),%ecx
  8037c4:	8b 45 f4             	mov    -0xc(%ebp),%eax
  8037c7:	2b 45 ec             	sub    -0x14(%ebp),%eax
  8037ca:	1b 4d e8             	sbb    -0x18(%ebp),%ecx
  8037cd:	89 45 f4             	mov    %eax,-0xc(%ebp)
  8037d0:	89 4d e0             	mov    %ecx,-0x20(%ebp)
  8037d3:	eb db                	jmp    8037b0 <__umoddi3+0x13c>
	      umul_ppmm (m1, m0, q0, d0);

	      if (m1 > n1 || (m1 == n1 && m0 > n0))
		{
		  q0--;
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
  8037d5:	2b 45 cc             	sub    -0x34(%ebp),%eax
  8037d8:	19 f2                	sbb    %esi,%edx
  8037da:	e9 6f ff ff ff       	jmp    80374e <__umoddi3+0xda>
	      n0 = n0 << bm;

	      udiv_qrnnd (q0, n1, n2, n1, d1);
	      umul_ppmm (m1, m0, q0, d0);

	      if (m1 > n1 || (m1 == n1 && m0 > n0))
  8037df:	39 c7                	cmp    %eax,%edi
  8037e1:	72 f2                	jb     8037d5 <__umoddi3+0x161>
  8037e3:	8b 55 f0             	mov    -0x10(%ebp),%edx
  8037e6:	e9 63 ff ff ff       	jmp    80374e <__umoddi3+0xda>
