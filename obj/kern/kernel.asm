
obj/kern/kernel:     file format elf64-x86-64


Disassembly of section .bootstrap:

0000000000100000 <_head64>:
.globl _head64
_head64:

# Save multiboot_info addr passed by bootloader
	
    movl $multiboot_info, %eax
  100000:	b8 00 70 10 00       	mov    $0x107000,%eax
    movl %ebx, (%eax)
  100005:	89 18                	mov    %ebx,(%rax)

    movw $0x1234,0x472			# warm boot	
  100007:	66 c7 05 72 04 00 00 	movw   $0x1234,0x472(%rip)        # 100482 <verify_cpu_no_longmode+0x36f>
  10000e:	34 12 
	
# Reset the stack pointer in case we didn't come from the loader
    movl $0x7c00,%esp
  100010:	bc 00 7c 00 00       	mov    $0x7c00,%esp

    call verify_cpu   #check if CPU supports long mode
  100015:	e8 cc 00 00 00       	callq  1000e6 <verify_cpu>
    movl $CR4_PAE,%eax	
  10001a:	b8 20 00 00 00       	mov    $0x20,%eax
    movl %eax,%cr4
  10001f:	0f 22 e0             	mov    %rax,%cr4

# build an early boot pml4 at physical address pml4phys 

    #initializing the page tables
    movl $pml4,%edi
  100022:	bf 00 20 10 00       	mov    $0x102000,%edi
    xorl %eax,%eax
  100027:	31 c0                	xor    %eax,%eax
    movl $((4096/4)*5),%ecx  # moving these many words to the 6 pages with 4 second level pages + 1 3rd level + 1 4th level pages 
  100029:	b9 00 14 00 00       	mov    $0x1400,%ecx
    rep stosl
  10002e:	f3 ab                	rep stos %eax,%es:(%rdi)
    # creating a 4G boot page table
    # setting the 4th level page table only the second entry needed (PML4)
    movl $pml4,%eax
  100030:	b8 00 20 10 00       	mov    $0x102000,%eax
    movl $pdpt1, %ebx
  100035:	bb 00 30 10 00       	mov    $0x103000,%ebx
    orl $PTE_P,%ebx
  10003a:	83 cb 01             	or     $0x1,%ebx
    orl $PTE_W,%ebx
  10003d:	83 cb 02             	or     $0x2,%ebx
    movl %ebx,(%eax)
  100040:	89 18                	mov    %ebx,(%rax)

    movl $pdpt2, %ebx
  100042:	bb 00 40 10 00       	mov    $0x104000,%ebx
    orl $PTE_P,%ebx
  100047:	83 cb 01             	or     $0x1,%ebx
    orl $PTE_W,%ebx
  10004a:	83 cb 02             	or     $0x2,%ebx
    movl %ebx,0x8(%eax)
  10004d:	89 58 08             	mov    %ebx,0x8(%rax)

    # setting the 3rd level page table (PDPE)
    # 4 entries (counter in ecx), point to the next four physical pages (pgdirs)
    # pgdirs in 0xa0000--0xd000
    movl $pdpt1,%edi
  100050:	bf 00 30 10 00       	mov    $0x103000,%edi
    movl $pde1,%ebx
  100055:	bb 00 50 10 00       	mov    $0x105000,%ebx
    orl $PTE_P,%ebx
  10005a:	83 cb 01             	or     $0x1,%ebx
    orl $PTE_W,%ebx
  10005d:	83 cb 02             	or     $0x2,%ebx
    movl %ebx,(%edi)
  100060:	89 1f                	mov    %ebx,(%rdi)

    movl $pdpt2,%edi
  100062:	bf 00 40 10 00       	mov    $0x104000,%edi
    movl $pde2,%ebx
  100067:	bb 00 60 10 00       	mov    $0x106000,%ebx
    orl $PTE_P,%ebx
  10006c:	83 cb 01             	or     $0x1,%ebx
    orl $PTE_W,%ebx
  10006f:	83 cb 02             	or     $0x2,%ebx
    movl %ebx,(%edi)
  100072:	89 1f                	mov    %ebx,(%rdi)
    
    # setting the pgdir so that the LA=PA
    # mapping first 1G of mem at KERNBASE
    movl $128,%ecx
  100074:	b9 80 00 00 00       	mov    $0x80,%ecx
    # Start at the end and work backwards
    #leal (pml4 + 5*0x1000 - 0x8),%edi
    movl $pde1,%edi
  100079:	bf 00 50 10 00       	mov    $0x105000,%edi
    movl $pde2,%ebx
  10007e:	bb 00 60 10 00       	mov    $0x106000,%ebx
    #64th entry - 0x8004000000
    addl $256,%ebx 
  100083:	81 c3 00 01 00 00    	add    $0x100,%ebx
    # PTE_P|PTE_W|PTE_MBZ
    movl $0x00000183,%eax
  100089:	b8 83 01 00 00       	mov    $0x183,%eax
  1:
     movl %eax,(%edi)
  10008e:	89 07                	mov    %eax,(%rdi)
     movl %eax,(%ebx)
  100090:	89 03                	mov    %eax,(%rbx)
     addl $0x8,%edi
  100092:	83 c7 08             	add    $0x8,%edi
     addl $0x8,%ebx
  100095:	83 c3 08             	add    $0x8,%ebx
     addl $0x00200000,%eax
  100098:	05 00 00 20 00       	add    $0x200000,%eax
     subl $1,%ecx
  10009d:	83 e9 01             	sub    $0x1,%ecx
     cmp $0x0,%ecx
  1000a0:	83 f9 00             	cmp    $0x0,%ecx
     jne 1b
  1000a3:	75 e9                	jne    10008e <_head64+0x8e>
 /*    subl $1,%ecx */
 /*    cmp $0x0,%ecx */
 /*    jne 1b */

    # set the cr3 register
    movl $pml4,%eax
  1000a5:	b8 00 20 10 00       	mov    $0x102000,%eax
    movl %eax, %cr3
  1000aa:	0f 22 d8             	mov    %rax,%cr3

	
    # enable the long mode in MSR
    movl $EFER_MSR,%ecx
  1000ad:	b9 80 00 00 c0       	mov    $0xc0000080,%ecx
    rdmsr
  1000b2:	0f 32                	rdmsr  
    btsl $EFER_LME,%eax
  1000b4:	0f ba e8 08          	bts    $0x8,%eax
    wrmsr
  1000b8:	0f 30                	wrmsr  
    
    # enable paging 
    movl %cr0,%eax
  1000ba:	0f 20 c0             	mov    %cr0,%rax
    orl $CR0_PE,%eax
  1000bd:	83 c8 01             	or     $0x1,%eax
    orl $CR0_PG,%eax
  1000c0:	0d 00 00 00 80       	or     $0x80000000,%eax
    orl $CR0_AM,%eax
  1000c5:	0d 00 00 04 00       	or     $0x40000,%eax
    orl $CR0_WP,%eax
  1000ca:	0d 00 00 01 00       	or     $0x10000,%eax
    orl $CR0_MP,%eax
  1000cf:	83 c8 02             	or     $0x2,%eax
    movl %eax,%cr0
  1000d2:	0f 22 c0             	mov    %rax,%cr0
    #jump to long mode with CS=0 and

    movl $gdtdesc_64,%eax
  1000d5:	b8 18 10 10 00       	mov    $0x101018,%eax
    lgdt (%eax)
  1000da:	0f 01 10             	lgdt   (%rax)
    pushl $0x8
  1000dd:	6a 08                	pushq  $0x8
    movl $_start,%eax
  1000df:	b8 0c 00 20 00       	mov    $0x20000c,%eax
    pushl %eax
  1000e4:	50                   	push   %rax

00000000001000e5 <jumpto_longmode>:
    
    .globl jumpto_longmode
    .type jumpto_longmode,@function
jumpto_longmode:
    lret
  1000e5:	cb                   	lret   

00000000001000e6 <verify_cpu>:
/*     movabs $_back_from_head64, %rax */
/*     pushq %rax */
/*     lretq */

verify_cpu:
    pushfl                   # get eflags in eax -- standardard way to check for cpuid
  1000e6:	9c                   	pushfq 
    popl %eax
  1000e7:	58                   	pop    %rax
    movl %eax,%ecx
  1000e8:	89 c1                	mov    %eax,%ecx
    xorl $0x200000, %eax
  1000ea:	35 00 00 20 00       	xor    $0x200000,%eax
    pushl %eax
  1000ef:	50                   	push   %rax
    popfl
  1000f0:	9d                   	popfq  
    pushfl
  1000f1:	9c                   	pushfq 
    popl %eax
  1000f2:	58                   	pop    %rax
    cmpl %eax,%ebx
  1000f3:	39 c3                	cmp    %eax,%ebx
    jz verify_cpu_no_longmode   # no cpuid -- no long mode
  1000f5:	74 1c                	je     100113 <verify_cpu_no_longmode>

    movl $0x0,%eax              # see if cpuid 1 is implemented
  1000f7:	b8 00 00 00 00       	mov    $0x0,%eax
    cpuid
  1000fc:	0f a2                	cpuid  
    cmpl $0x1,%eax
  1000fe:	83 f8 01             	cmp    $0x1,%eax
    jb verify_cpu_no_longmode    # cpuid 1 is not implemented
  100101:	72 10                	jb     100113 <verify_cpu_no_longmode>


    mov $0x80000001, %eax
  100103:	b8 01 00 00 80       	mov    $0x80000001,%eax
    cpuid                 
  100108:	0f a2                	cpuid  
    test $(1 << 29),%edx                 #Test if the LM-bit, is set or not.
  10010a:	f7 c2 00 00 00 20    	test   $0x20000000,%edx
    jz verify_cpu_no_longmode
  100110:	74 01                	je     100113 <verify_cpu_no_longmode>

    ret
  100112:	c3                   	retq   

0000000000100113 <verify_cpu_no_longmode>:

verify_cpu_no_longmode:
    jmp verify_cpu_no_longmode
  100113:	eb fe                	jmp    100113 <verify_cpu_no_longmode>
  100115:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10011c:	00 00 00 
  10011f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100126:	00 00 00 
  100129:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100130:	00 00 00 
  100133:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10013a:	00 00 00 
  10013d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100144:	00 00 00 
  100147:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10014e:	00 00 00 
  100151:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100158:	00 00 00 
  10015b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100162:	00 00 00 
  100165:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10016c:	00 00 00 
  10016f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100176:	00 00 00 
  100179:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100180:	00 00 00 
  100183:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10018a:	00 00 00 
  10018d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100194:	00 00 00 
  100197:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10019e:	00 00 00 
  1001a1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001a8:	00 00 00 
  1001ab:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001b2:	00 00 00 
  1001b5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001bc:	00 00 00 
  1001bf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001c6:	00 00 00 
  1001c9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001d0:	00 00 00 
  1001d3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001da:	00 00 00 
  1001dd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001e4:	00 00 00 
  1001e7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001ee:	00 00 00 
  1001f1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1001f8:	00 00 00 
  1001fb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100202:	00 00 00 
  100205:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10020c:	00 00 00 
  10020f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100216:	00 00 00 
  100219:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100220:	00 00 00 
  100223:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10022a:	00 00 00 
  10022d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100234:	00 00 00 
  100237:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10023e:	00 00 00 
  100241:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100248:	00 00 00 
  10024b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100252:	00 00 00 
  100255:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10025c:	00 00 00 
  10025f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100266:	00 00 00 
  100269:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100270:	00 00 00 
  100273:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10027a:	00 00 00 
  10027d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100284:	00 00 00 
  100287:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10028e:	00 00 00 
  100291:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100298:	00 00 00 
  10029b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002a2:	00 00 00 
  1002a5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002ac:	00 00 00 
  1002af:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002b6:	00 00 00 
  1002b9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002c0:	00 00 00 
  1002c3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002ca:	00 00 00 
  1002cd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002d4:	00 00 00 
  1002d7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002de:	00 00 00 
  1002e1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002e8:	00 00 00 
  1002eb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002f2:	00 00 00 
  1002f5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1002fc:	00 00 00 
  1002ff:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100306:	00 00 00 
  100309:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100310:	00 00 00 
  100313:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10031a:	00 00 00 
  10031d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100324:	00 00 00 
  100327:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10032e:	00 00 00 
  100331:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100338:	00 00 00 
  10033b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100342:	00 00 00 
  100345:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10034c:	00 00 00 
  10034f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100356:	00 00 00 
  100359:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100360:	00 00 00 
  100363:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10036a:	00 00 00 
  10036d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100374:	00 00 00 
  100377:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10037e:	00 00 00 
  100381:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100388:	00 00 00 
  10038b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100392:	00 00 00 
  100395:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10039c:	00 00 00 
  10039f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003a6:	00 00 00 
  1003a9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003b0:	00 00 00 
  1003b3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003ba:	00 00 00 
  1003bd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003c4:	00 00 00 
  1003c7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003ce:	00 00 00 
  1003d1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003d8:	00 00 00 
  1003db:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003e2:	00 00 00 
  1003e5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003ec:	00 00 00 
  1003ef:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1003f6:	00 00 00 
  1003f9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100400:	00 00 00 
  100403:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10040a:	00 00 00 
  10040d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100414:	00 00 00 
  100417:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10041e:	00 00 00 
  100421:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100428:	00 00 00 
  10042b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100432:	00 00 00 
  100435:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10043c:	00 00 00 
  10043f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100446:	00 00 00 
  100449:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100450:	00 00 00 
  100453:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10045a:	00 00 00 
  10045d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100464:	00 00 00 
  100467:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10046e:	00 00 00 
  100471:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100478:	00 00 00 
  10047b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100482:	00 00 00 
  100485:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10048c:	00 00 00 
  10048f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100496:	00 00 00 
  100499:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004a0:	00 00 00 
  1004a3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004aa:	00 00 00 
  1004ad:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004b4:	00 00 00 
  1004b7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004be:	00 00 00 
  1004c1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004c8:	00 00 00 
  1004cb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004d2:	00 00 00 
  1004d5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004dc:	00 00 00 
  1004df:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004e6:	00 00 00 
  1004e9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004f0:	00 00 00 
  1004f3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1004fa:	00 00 00 
  1004fd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100504:	00 00 00 
  100507:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10050e:	00 00 00 
  100511:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100518:	00 00 00 
  10051b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100522:	00 00 00 
  100525:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10052c:	00 00 00 
  10052f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100536:	00 00 00 
  100539:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100540:	00 00 00 
  100543:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10054a:	00 00 00 
  10054d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100554:	00 00 00 
  100557:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10055e:	00 00 00 
  100561:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100568:	00 00 00 
  10056b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100572:	00 00 00 
  100575:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10057c:	00 00 00 
  10057f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100586:	00 00 00 
  100589:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100590:	00 00 00 
  100593:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10059a:	00 00 00 
  10059d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005a4:	00 00 00 
  1005a7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005ae:	00 00 00 
  1005b1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005b8:	00 00 00 
  1005bb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005c2:	00 00 00 
  1005c5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005cc:	00 00 00 
  1005cf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005d6:	00 00 00 
  1005d9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005e0:	00 00 00 
  1005e3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005ea:	00 00 00 
  1005ed:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005f4:	00 00 00 
  1005f7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1005fe:	00 00 00 
  100601:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100608:	00 00 00 
  10060b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100612:	00 00 00 
  100615:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10061c:	00 00 00 
  10061f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100626:	00 00 00 
  100629:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100630:	00 00 00 
  100633:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10063a:	00 00 00 
  10063d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100644:	00 00 00 
  100647:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10064e:	00 00 00 
  100651:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100658:	00 00 00 
  10065b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100662:	00 00 00 
  100665:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10066c:	00 00 00 
  10066f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100676:	00 00 00 
  100679:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100680:	00 00 00 
  100683:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10068a:	00 00 00 
  10068d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100694:	00 00 00 
  100697:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10069e:	00 00 00 
  1006a1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006a8:	00 00 00 
  1006ab:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006b2:	00 00 00 
  1006b5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006bc:	00 00 00 
  1006bf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006c6:	00 00 00 
  1006c9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006d0:	00 00 00 
  1006d3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006da:	00 00 00 
  1006dd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006e4:	00 00 00 
  1006e7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006ee:	00 00 00 
  1006f1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1006f8:	00 00 00 
  1006fb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100702:	00 00 00 
  100705:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10070c:	00 00 00 
  10070f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100716:	00 00 00 
  100719:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100720:	00 00 00 
  100723:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10072a:	00 00 00 
  10072d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100734:	00 00 00 
  100737:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10073e:	00 00 00 
  100741:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100748:	00 00 00 
  10074b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100752:	00 00 00 
  100755:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10075c:	00 00 00 
  10075f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100766:	00 00 00 
  100769:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100770:	00 00 00 
  100773:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10077a:	00 00 00 
  10077d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100784:	00 00 00 
  100787:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10078e:	00 00 00 
  100791:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100798:	00 00 00 
  10079b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007a2:	00 00 00 
  1007a5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007ac:	00 00 00 
  1007af:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007b6:	00 00 00 
  1007b9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007c0:	00 00 00 
  1007c3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007ca:	00 00 00 
  1007cd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007d4:	00 00 00 
  1007d7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007de:	00 00 00 
  1007e1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007e8:	00 00 00 
  1007eb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007f2:	00 00 00 
  1007f5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1007fc:	00 00 00 
  1007ff:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100806:	00 00 00 
  100809:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100810:	00 00 00 
  100813:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10081a:	00 00 00 
  10081d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100824:	00 00 00 
  100827:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10082e:	00 00 00 
  100831:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100838:	00 00 00 
  10083b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100842:	00 00 00 
  100845:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10084c:	00 00 00 
  10084f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100856:	00 00 00 
  100859:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100860:	00 00 00 
  100863:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10086a:	00 00 00 
  10086d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100874:	00 00 00 
  100877:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10087e:	00 00 00 
  100881:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100888:	00 00 00 
  10088b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100892:	00 00 00 
  100895:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10089c:	00 00 00 
  10089f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008a6:	00 00 00 
  1008a9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008b0:	00 00 00 
  1008b3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008ba:	00 00 00 
  1008bd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008c4:	00 00 00 
  1008c7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008ce:	00 00 00 
  1008d1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008d8:	00 00 00 
  1008db:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008e2:	00 00 00 
  1008e5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008ec:	00 00 00 
  1008ef:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1008f6:	00 00 00 
  1008f9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100900:	00 00 00 
  100903:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10090a:	00 00 00 
  10090d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100914:	00 00 00 
  100917:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10091e:	00 00 00 
  100921:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100928:	00 00 00 
  10092b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100932:	00 00 00 
  100935:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10093c:	00 00 00 
  10093f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100946:	00 00 00 
  100949:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100950:	00 00 00 
  100953:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10095a:	00 00 00 
  10095d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100964:	00 00 00 
  100967:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10096e:	00 00 00 
  100971:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100978:	00 00 00 
  10097b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100982:	00 00 00 
  100985:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  10098c:	00 00 00 
  10098f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100996:	00 00 00 
  100999:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009a0:	00 00 00 
  1009a3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009aa:	00 00 00 
  1009ad:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009b4:	00 00 00 
  1009b7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009be:	00 00 00 
  1009c1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009c8:	00 00 00 
  1009cb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009d2:	00 00 00 
  1009d5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009dc:	00 00 00 
  1009df:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009e6:	00 00 00 
  1009e9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009f0:	00 00 00 
  1009f3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  1009fa:	00 00 00 
  1009fd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a04:	00 00 00 
  100a07:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a0e:	00 00 00 
  100a11:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a18:	00 00 00 
  100a1b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a22:	00 00 00 
  100a25:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a2c:	00 00 00 
  100a2f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a36:	00 00 00 
  100a39:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a40:	00 00 00 
  100a43:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a4a:	00 00 00 
  100a4d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a54:	00 00 00 
  100a57:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a5e:	00 00 00 
  100a61:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a68:	00 00 00 
  100a6b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a72:	00 00 00 
  100a75:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a7c:	00 00 00 
  100a7f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a86:	00 00 00 
  100a89:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a90:	00 00 00 
  100a93:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100a9a:	00 00 00 
  100a9d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100aa4:	00 00 00 
  100aa7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100aae:	00 00 00 
  100ab1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ab8:	00 00 00 
  100abb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ac2:	00 00 00 
  100ac5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100acc:	00 00 00 
  100acf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ad6:	00 00 00 
  100ad9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ae0:	00 00 00 
  100ae3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100aea:	00 00 00 
  100aed:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100af4:	00 00 00 
  100af7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100afe:	00 00 00 
  100b01:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b08:	00 00 00 
  100b0b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b12:	00 00 00 
  100b15:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b1c:	00 00 00 
  100b1f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b26:	00 00 00 
  100b29:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b30:	00 00 00 
  100b33:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b3a:	00 00 00 
  100b3d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b44:	00 00 00 
  100b47:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b4e:	00 00 00 
  100b51:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b58:	00 00 00 
  100b5b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b62:	00 00 00 
  100b65:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b6c:	00 00 00 
  100b6f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b76:	00 00 00 
  100b79:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b80:	00 00 00 
  100b83:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b8a:	00 00 00 
  100b8d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b94:	00 00 00 
  100b97:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100b9e:	00 00 00 
  100ba1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ba8:	00 00 00 
  100bab:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100bb2:	00 00 00 
  100bb5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100bbc:	00 00 00 
  100bbf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100bc6:	00 00 00 
  100bc9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100bd0:	00 00 00 
  100bd3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100bda:	00 00 00 
  100bdd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100be4:	00 00 00 
  100be7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100bee:	00 00 00 
  100bf1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100bf8:	00 00 00 
  100bfb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c02:	00 00 00 
  100c05:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c0c:	00 00 00 
  100c0f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c16:	00 00 00 
  100c19:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c20:	00 00 00 
  100c23:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c2a:	00 00 00 
  100c2d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c34:	00 00 00 
  100c37:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c3e:	00 00 00 
  100c41:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c48:	00 00 00 
  100c4b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c52:	00 00 00 
  100c55:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c5c:	00 00 00 
  100c5f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c66:	00 00 00 
  100c69:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c70:	00 00 00 
  100c73:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c7a:	00 00 00 
  100c7d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c84:	00 00 00 
  100c87:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c8e:	00 00 00 
  100c91:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100c98:	00 00 00 
  100c9b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ca2:	00 00 00 
  100ca5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cac:	00 00 00 
  100caf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cb6:	00 00 00 
  100cb9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cc0:	00 00 00 
  100cc3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cca:	00 00 00 
  100ccd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cd4:	00 00 00 
  100cd7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cde:	00 00 00 
  100ce1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ce8:	00 00 00 
  100ceb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cf2:	00 00 00 
  100cf5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100cfc:	00 00 00 
  100cff:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d06:	00 00 00 
  100d09:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d10:	00 00 00 
  100d13:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d1a:	00 00 00 
  100d1d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d24:	00 00 00 
  100d27:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d2e:	00 00 00 
  100d31:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d38:	00 00 00 
  100d3b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d42:	00 00 00 
  100d45:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d4c:	00 00 00 
  100d4f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d56:	00 00 00 
  100d59:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d60:	00 00 00 
  100d63:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d6a:	00 00 00 
  100d6d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d74:	00 00 00 
  100d77:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d7e:	00 00 00 
  100d81:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d88:	00 00 00 
  100d8b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d92:	00 00 00 
  100d95:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100d9c:	00 00 00 
  100d9f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100da6:	00 00 00 
  100da9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100db0:	00 00 00 
  100db3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100dba:	00 00 00 
  100dbd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100dc4:	00 00 00 
  100dc7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100dce:	00 00 00 
  100dd1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100dd8:	00 00 00 
  100ddb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100de2:	00 00 00 
  100de5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100dec:	00 00 00 
  100def:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100df6:	00 00 00 
  100df9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e00:	00 00 00 
  100e03:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e0a:	00 00 00 
  100e0d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e14:	00 00 00 
  100e17:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e1e:	00 00 00 
  100e21:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e28:	00 00 00 
  100e2b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e32:	00 00 00 
  100e35:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e3c:	00 00 00 
  100e3f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e46:	00 00 00 
  100e49:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e50:	00 00 00 
  100e53:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e5a:	00 00 00 
  100e5d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e64:	00 00 00 
  100e67:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e6e:	00 00 00 
  100e71:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e78:	00 00 00 
  100e7b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e82:	00 00 00 
  100e85:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e8c:	00 00 00 
  100e8f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100e96:	00 00 00 
  100e99:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ea0:	00 00 00 
  100ea3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100eaa:	00 00 00 
  100ead:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100eb4:	00 00 00 
  100eb7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ebe:	00 00 00 
  100ec1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ec8:	00 00 00 
  100ecb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ed2:	00 00 00 
  100ed5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100edc:	00 00 00 
  100edf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ee6:	00 00 00 
  100ee9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ef0:	00 00 00 
  100ef3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100efa:	00 00 00 
  100efd:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f04:	00 00 00 
  100f07:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f0e:	00 00 00 
  100f11:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f18:	00 00 00 
  100f1b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f22:	00 00 00 
  100f25:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f2c:	00 00 00 
  100f2f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f36:	00 00 00 
  100f39:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f40:	00 00 00 
  100f43:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f4a:	00 00 00 
  100f4d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f54:	00 00 00 
  100f57:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f5e:	00 00 00 
  100f61:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f68:	00 00 00 
  100f6b:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f72:	00 00 00 
  100f75:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f7c:	00 00 00 
  100f7f:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f86:	00 00 00 
  100f89:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f90:	00 00 00 
  100f93:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100f9a:	00 00 00 
  100f9d:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fa4:	00 00 00 
  100fa7:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fae:	00 00 00 
  100fb1:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fb8:	00 00 00 
  100fbb:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fc2:	00 00 00 
  100fc5:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fcc:	00 00 00 
  100fcf:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fd6:	00 00 00 
  100fd9:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fe0:	00 00 00 
  100fe3:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100fea:	00 00 00 
  100fed:	66 2e 0f 1f 84 00 00 	nopw   %cs:0x0(%rax,%rax,1)
  100ff4:	00 00 00 
  100ff7:	66 0f 1f 84 00 00 00 	nopw   0x0(%rax,%rax,1)
  100ffe:	00 00 

0000000000101000 <gdt_64>:
	...
  101008:	ff                   	(bad)  
  101009:	ff 00                	incl   (%rax)
  10100b:	00 00                	add    %al,(%rax)
  10100d:	9a                   	(bad)  
  10100e:	af                   	scas   %es:(%rdi),%eax
  10100f:	00 ff                	add    %bh,%bh
  101011:	ff 00                	incl   (%rax)
  101013:	00 00                	add    %al,(%rax)
  101015:	92                   	xchg   %eax,%edx
  101016:	cf                   	iret   
	...

0000000000101018 <gdtdesc_64>:
  101018:	17                   	(bad)  
  101019:	00 00                	add    %al,(%rax)
  10101b:	10 10                	adc    %dl,(%rax)
	...

0000000000102000 <pml4phys>:
	...

0000000000103000 <pdpt1>:
	...

0000000000104000 <pdpt2>:
	...

0000000000105000 <pde1>:
	...

0000000000106000 <pde2>:
	...

0000000000107000 <multiboot_info>:
  107000:	00 00                	add    %al,(%rax)
	...

Disassembly of section .text:

0000008004200000 <_start+0x8003fffff4>:
  8004200000:	02 b0 ad 1b 00 00    	add    0x1bad(%rax),%dh
  8004200006:	00 00                	add    %al,(%rax)
  8004200008:	fe 4f 52             	decb   0x52(%rdi)
  800420000b:	e4 48                	in     $0x48,%al

000000800420000c <entry>:
entry:

/* .globl _back_from_head64 */
/* _back_from_head64: */

    movabs   $gdtdesc_64,%rax
  800420000c:	48 b8 38 20 22 04 80 	movabs $0x8004222038,%rax
  8004200013:	00 00 00 
    lgdt     (%rax)
  8004200016:	0f 01 10             	lgdt   (%rax)
    movw    $DATA_SEL,%ax
  8004200019:	66 b8 10 00          	mov    $0x10,%ax
    movw    %ax,%ds
  800420001d:	8e d8                	mov    %eax,%ds
    movw    %ax,%ss
  800420001f:	8e d0                	mov    %eax,%ss
    movw    %ax,%fs
  8004200021:	8e e0                	mov    %eax,%fs
    movw    %ax,%gs
  8004200023:	8e e8                	mov    %eax,%gs
    movw    %ax,%es
  8004200025:	8e c0                	mov    %eax,%es
    pushq   $CODE_SEL
  8004200027:	6a 08                	pushq  $0x8
    movabs  $relocated,%rax
  8004200029:	48 b8 36 00 20 04 80 	movabs $0x8004200036,%rax
  8004200030:	00 00 00 
    pushq   %rax
  8004200033:	50                   	push   %rax
    lretq
  8004200034:	48 cb                	lretq  

0000008004200036 <relocated>:
relocated:

	# Clear the frame pointer register (RBP)
	# so that once we get into debugging C code,
	# stack backtraces will be terminated properly.
	movq	$0x0,%rbp			# nuke frame pointer
  8004200036:	48 c7 c5 00 00 00 00 	mov    $0x0,%rbp

	# Set the stack pointer
	movabs	$(bootstacktop),%rax
  800420003d:	48 b8 00 20 22 04 80 	movabs $0x8004222000,%rax
  8004200044:	00 00 00 
	movq  %rax,%rsp
  8004200047:	48 89 c4             	mov    %rax,%rsp

	# now to C code
    movabs $i386_init, %rax
  800420004a:	48 b8 58 00 20 04 80 	movabs $0x8004200058,%rax
  8004200051:	00 00 00 
	call *%rax
  8004200054:	ff d0                	callq  *%rax

0000008004200056 <spin>:

	# Should never get here, but in case we do, just spin.
spin:	jmp	spin
  8004200056:	eb fe                	jmp    8004200056 <spin>

0000008004200058 <i386_init>:



void
i386_init(void)
{
  8004200058:	55                   	push   %rbp
  8004200059:	48 89 e5             	mov    %rsp,%rbp
	extern char edata[], end[];

	// Before doing anything else, complete the ELF loading process.
	// Clear the uninitialized global data (BSS) section of our program.
	// This ensures that all static/global variables start out zero.
	memset(edata, 0, end - edata);
  800420005c:	48 ba 80 3d 22 04 80 	movabs $0x8004223d80,%rdx
  8004200063:	00 00 00 
  8004200066:	48 b8 a0 26 22 04 80 	movabs $0x80042226a0,%rax
  800420006d:	00 00 00 
  8004200070:	48 29 c2             	sub    %rax,%rdx
  8004200073:	48 89 d0             	mov    %rdx,%rax
  8004200076:	48 89 c2             	mov    %rax,%rdx
  8004200079:	be 00 00 00 00       	mov    $0x0,%esi
  800420007e:	48 bf a0 26 22 04 80 	movabs $0x80042226a0,%rdi
  8004200085:	00 00 00 
  8004200088:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420008f:	00 00 00 
  8004200092:	ff d0                	callq  *%rax

	// Initialize the console.
	// Can't call cprintf until after we do this!
	cons_init();
  8004200094:	48 b8 76 0d 20 04 80 	movabs $0x8004200d76,%rax
  800420009b:	00 00 00 
  800420009e:	ff d0                	callq  *%rax

	cprintf("6828 decimal is %o octal!\n", 6828);
  80042000a0:	be ac 1a 00 00       	mov    $0x1aac,%esi
  80042000a5:	48 bf c0 e3 20 04 80 	movabs $0x800420e3c0,%rdi
  80042000ac:	00 00 00 
  80042000af:	b8 00 00 00 00       	mov    $0x0,%eax
  80042000b4:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  80042000bb:	00 00 00 
  80042000be:	ff d2                	callq  *%rdx

	extern char end[];
	end_debug = read_section_headers((0x10000+KERNBASE), (uintptr_t)end);
  80042000c0:	48 b8 80 3d 22 04 80 	movabs $0x8004223d80,%rax
  80042000c7:	00 00 00 
  80042000ca:	48 89 c6             	mov    %rax,%rsi
  80042000cd:	48 bf 00 00 01 04 80 	movabs $0x8004010000,%rdi
  80042000d4:	00 00 00 
  80042000d7:	48 b8 e7 d9 20 04 80 	movabs $0x800420d9e7,%rax
  80042000de:	00 00 00 
  80042000e1:	ff d0                	callq  *%rax
  80042000e3:	48 ba 68 2d 22 04 80 	movabs $0x8004222d68,%rdx
  80042000ea:	00 00 00 
  80042000ed:	48 89 02             	mov    %rax,(%rdx)

	// Lab 2 memory management initialization functions
	x64_vm_init();
  80042000f0:	b8 00 00 00 00       	mov    $0x0,%eax
  80042000f5:	48 ba 9b 1f 20 04 80 	movabs $0x8004201f9b,%rdx
  80042000fc:	00 00 00 
  80042000ff:	ff d2                	callq  *%rdx



	// Drop into the kernel monitor.
	while (1)
		monitor(NULL);
  8004200101:	bf 00 00 00 00       	mov    $0x0,%edi
  8004200106:	48 b8 ef 13 20 04 80 	movabs $0x80042013ef,%rax
  800420010d:	00 00 00 
  8004200110:	ff d0                	callq  *%rax
  8004200112:	eb ed                	jmp    8004200101 <i386_init+0xa9>

0000008004200114 <_panic>:
 * Panic is called on unresolvable fatal errors.
 * It prints "panic: mesg", and then enters the kernel monitor.
 */
void
_panic(const char *file, int line, const char *fmt,...)
{
  8004200114:	55                   	push   %rbp
  8004200115:	48 89 e5             	mov    %rsp,%rbp
  8004200118:	48 81 ec f0 00 00 00 	sub    $0xf0,%rsp
  800420011f:	48 89 bd 28 ff ff ff 	mov    %rdi,-0xd8(%rbp)
  8004200126:	89 b5 24 ff ff ff    	mov    %esi,-0xdc(%rbp)
  800420012c:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  8004200133:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  800420013a:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  8004200141:	84 c0                	test   %al,%al
  8004200143:	74 20                	je     8004200165 <_panic+0x51>
  8004200145:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  8004200149:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  800420014d:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  8004200151:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  8004200155:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  8004200159:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  800420015d:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  8004200161:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  8004200165:	48 89 95 18 ff ff ff 	mov    %rdx,-0xe8(%rbp)
	va_list ap;

	if (panicstr)
  800420016c:	48 b8 70 2d 22 04 80 	movabs $0x8004222d70,%rax
  8004200173:	00 00 00 
  8004200176:	48 8b 00             	mov    (%rax),%rax
  8004200179:	48 85 c0             	test   %rax,%rax
  800420017c:	74 05                	je     8004200183 <_panic+0x6f>
		goto dead;
  800420017e:	e9 a9 00 00 00       	jmpq   800420022c <_panic+0x118>
	panicstr = fmt;
  8004200183:	48 b8 70 2d 22 04 80 	movabs $0x8004222d70,%rax
  800420018a:	00 00 00 
  800420018d:	48 8b 95 18 ff ff ff 	mov    -0xe8(%rbp),%rdx
  8004200194:	48 89 10             	mov    %rdx,(%rax)

	// Be extra sure that the machine is in as reasonable state
	__asm __volatile("cli; cld");
  8004200197:	fa                   	cli    
  8004200198:	fc                   	cld    

	va_start(ap, fmt);
  8004200199:	c7 85 38 ff ff ff 18 	movl   $0x18,-0xc8(%rbp)
  80042001a0:	00 00 00 
  80042001a3:	c7 85 3c ff ff ff 30 	movl   $0x30,-0xc4(%rbp)
  80042001aa:	00 00 00 
  80042001ad:	48 8d 45 10          	lea    0x10(%rbp),%rax
  80042001b1:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
  80042001b8:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  80042001bf:	48 89 85 48 ff ff ff 	mov    %rax,-0xb8(%rbp)
	cprintf("kernel panic at %s:%d: ", file, line);
  80042001c6:	8b 95 24 ff ff ff    	mov    -0xdc(%rbp),%edx
  80042001cc:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  80042001d3:	48 89 c6             	mov    %rax,%rsi
  80042001d6:	48 bf db e3 20 04 80 	movabs $0x800420e3db,%rdi
  80042001dd:	00 00 00 
  80042001e0:	b8 00 00 00 00       	mov    $0x0,%eax
  80042001e5:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  80042001ec:	00 00 00 
  80042001ef:	ff d1                	callq  *%rcx
	vcprintf(fmt, ap);
  80042001f1:	48 8d 95 38 ff ff ff 	lea    -0xc8(%rbp),%rdx
  80042001f8:	48 8b 85 18 ff ff ff 	mov    -0xe8(%rbp),%rax
  80042001ff:	48 89 d6             	mov    %rdx,%rsi
  8004200202:	48 89 c7             	mov    %rax,%rdi
  8004200205:	48 b8 18 64 20 04 80 	movabs $0x8004206418,%rax
  800420020c:	00 00 00 
  800420020f:	ff d0                	callq  *%rax
	cprintf("\n");
  8004200211:	48 bf f3 e3 20 04 80 	movabs $0x800420e3f3,%rdi
  8004200218:	00 00 00 
  800420021b:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200220:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004200227:	00 00 00 
  800420022a:	ff d2                	callq  *%rdx
	va_end(ap);

dead:
	/* break into the kernel monitor */
	while (1)
		monitor(NULL);
  800420022c:	bf 00 00 00 00       	mov    $0x0,%edi
  8004200231:	48 b8 ef 13 20 04 80 	movabs $0x80042013ef,%rax
  8004200238:	00 00 00 
  800420023b:	ff d0                	callq  *%rax
  800420023d:	eb ed                	jmp    800420022c <_panic+0x118>

000000800420023f <_warn>:
}

/* like panic, but don't */
void
_warn(const char *file, int line, const char *fmt,...)
{
  800420023f:	55                   	push   %rbp
  8004200240:	48 89 e5             	mov    %rsp,%rbp
  8004200243:	48 81 ec f0 00 00 00 	sub    $0xf0,%rsp
  800420024a:	48 89 bd 28 ff ff ff 	mov    %rdi,-0xd8(%rbp)
  8004200251:	89 b5 24 ff ff ff    	mov    %esi,-0xdc(%rbp)
  8004200257:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  800420025e:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  8004200265:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  800420026c:	84 c0                	test   %al,%al
  800420026e:	74 20                	je     8004200290 <_warn+0x51>
  8004200270:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  8004200274:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  8004200278:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  800420027c:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  8004200280:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  8004200284:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  8004200288:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  800420028c:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  8004200290:	48 89 95 18 ff ff ff 	mov    %rdx,-0xe8(%rbp)
	va_list ap;

	va_start(ap, fmt);
  8004200297:	c7 85 38 ff ff ff 18 	movl   $0x18,-0xc8(%rbp)
  800420029e:	00 00 00 
  80042002a1:	c7 85 3c ff ff ff 30 	movl   $0x30,-0xc4(%rbp)
  80042002a8:	00 00 00 
  80042002ab:	48 8d 45 10          	lea    0x10(%rbp),%rax
  80042002af:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
  80042002b6:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  80042002bd:	48 89 85 48 ff ff ff 	mov    %rax,-0xb8(%rbp)
	cprintf("kernel warning at %s:%d: ", file, line);
  80042002c4:	8b 95 24 ff ff ff    	mov    -0xdc(%rbp),%edx
  80042002ca:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  80042002d1:	48 89 c6             	mov    %rax,%rsi
  80042002d4:	48 bf f5 e3 20 04 80 	movabs $0x800420e3f5,%rdi
  80042002db:	00 00 00 
  80042002de:	b8 00 00 00 00       	mov    $0x0,%eax
  80042002e3:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  80042002ea:	00 00 00 
  80042002ed:	ff d1                	callq  *%rcx
	vcprintf(fmt, ap);
  80042002ef:	48 8d 95 38 ff ff ff 	lea    -0xc8(%rbp),%rdx
  80042002f6:	48 8b 85 18 ff ff ff 	mov    -0xe8(%rbp),%rax
  80042002fd:	48 89 d6             	mov    %rdx,%rsi
  8004200300:	48 89 c7             	mov    %rax,%rdi
  8004200303:	48 b8 18 64 20 04 80 	movabs $0x8004206418,%rax
  800420030a:	00 00 00 
  800420030d:	ff d0                	callq  *%rax
	cprintf("\n");
  800420030f:	48 bf f3 e3 20 04 80 	movabs $0x800420e3f3,%rdi
  8004200316:	00 00 00 
  8004200319:	b8 00 00 00 00       	mov    $0x0,%eax
  800420031e:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004200325:	00 00 00 
  8004200328:	ff d2                	callq  *%rdx
	va_end(ap);
}
  800420032a:	c9                   	leaveq 
  800420032b:	c3                   	retq   

000000800420032c <delay>:
static void cons_putc(int c);

// Stupid I/O delay routine necessitated by historical PC design flaws
static void
delay(void)
{
  800420032c:	55                   	push   %rbp
  800420032d:	48 89 e5             	mov    %rsp,%rbp
  8004200330:	48 83 ec 20          	sub    $0x20,%rsp
  8004200334:	c7 45 fc 84 00 00 00 	movl   $0x84,-0x4(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  800420033b:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800420033e:	89 c2                	mov    %eax,%edx
  8004200340:	ec                   	in     (%dx),%al
  8004200341:	88 45 fb             	mov    %al,-0x5(%rbp)
  8004200344:	c7 45 f4 84 00 00 00 	movl   $0x84,-0xc(%rbp)
  800420034b:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420034e:	89 c2                	mov    %eax,%edx
  8004200350:	ec                   	in     (%dx),%al
  8004200351:	88 45 f3             	mov    %al,-0xd(%rbp)
  8004200354:	c7 45 ec 84 00 00 00 	movl   $0x84,-0x14(%rbp)
  800420035b:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420035e:	89 c2                	mov    %eax,%edx
  8004200360:	ec                   	in     (%dx),%al
  8004200361:	88 45 eb             	mov    %al,-0x15(%rbp)
  8004200364:	c7 45 e4 84 00 00 00 	movl   $0x84,-0x1c(%rbp)
  800420036b:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  800420036e:	89 c2                	mov    %eax,%edx
  8004200370:	ec                   	in     (%dx),%al
  8004200371:	88 45 e3             	mov    %al,-0x1d(%rbp)
	inb(0x84);
	inb(0x84);
	inb(0x84);
	inb(0x84);
}
  8004200374:	c9                   	leaveq 
  8004200375:	c3                   	retq   

0000008004200376 <serial_proc_data>:

static bool serial_exists;

static int
serial_proc_data(void)
{
  8004200376:	55                   	push   %rbp
  8004200377:	48 89 e5             	mov    %rsp,%rbp
  800420037a:	48 83 ec 10          	sub    $0x10,%rsp
  800420037e:	c7 45 fc fd 03 00 00 	movl   $0x3fd,-0x4(%rbp)
  8004200385:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200388:	89 c2                	mov    %eax,%edx
  800420038a:	ec                   	in     (%dx),%al
  800420038b:	88 45 fb             	mov    %al,-0x5(%rbp)
	return data;
  800420038e:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
	if (!(inb(COM1+COM_LSR) & COM_LSR_DATA))
  8004200392:	0f b6 c0             	movzbl %al,%eax
  8004200395:	83 e0 01             	and    $0x1,%eax
  8004200398:	85 c0                	test   %eax,%eax
  800420039a:	75 07                	jne    80042003a3 <serial_proc_data+0x2d>
		return -1;
  800420039c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  80042003a1:	eb 17                	jmp    80042003ba <serial_proc_data+0x44>
  80042003a3:	c7 45 f4 f8 03 00 00 	movl   $0x3f8,-0xc(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  80042003aa:	8b 45 f4             	mov    -0xc(%rbp),%eax
  80042003ad:	89 c2                	mov    %eax,%edx
  80042003af:	ec                   	in     (%dx),%al
  80042003b0:	88 45 f3             	mov    %al,-0xd(%rbp)
	return data;
  80042003b3:	0f b6 45 f3          	movzbl -0xd(%rbp),%eax
	return inb(COM1+COM_RX);
  80042003b7:	0f b6 c0             	movzbl %al,%eax
}
  80042003ba:	c9                   	leaveq 
  80042003bb:	c3                   	retq   

00000080042003bc <serial_intr>:

void
serial_intr(void)
{
  80042003bc:	55                   	push   %rbp
  80042003bd:	48 89 e5             	mov    %rsp,%rbp
	if (serial_exists)
  80042003c0:	48 b8 a0 26 22 04 80 	movabs $0x80042226a0,%rax
  80042003c7:	00 00 00 
  80042003ca:	0f b6 00             	movzbl (%rax),%eax
  80042003cd:	84 c0                	test   %al,%al
  80042003cf:	74 16                	je     80042003e7 <serial_intr+0x2b>
		cons_intr(serial_proc_data);
  80042003d1:	48 bf 76 03 20 04 80 	movabs $0x8004200376,%rdi
  80042003d8:	00 00 00 
  80042003db:	48 b8 f9 0b 20 04 80 	movabs $0x8004200bf9,%rax
  80042003e2:	00 00 00 
  80042003e5:	ff d0                	callq  *%rax
}
  80042003e7:	5d                   	pop    %rbp
  80042003e8:	c3                   	retq   

00000080042003e9 <serial_putc>:

static void
serial_putc(int c)
{
  80042003e9:	55                   	push   %rbp
  80042003ea:	48 89 e5             	mov    %rsp,%rbp
  80042003ed:	48 83 ec 28          	sub    $0x28,%rsp
  80042003f1:	89 7d dc             	mov    %edi,-0x24(%rbp)
	int i;

	for (i = 0;
  80042003f4:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  80042003fb:	eb 10                	jmp    800420040d <serial_putc+0x24>
	     !(inb(COM1 + COM_LSR) & COM_LSR_TXRDY) && i < 12800;
	     i++)
		delay();
  80042003fd:	48 b8 2c 03 20 04 80 	movabs $0x800420032c,%rax
  8004200404:	00 00 00 
  8004200407:	ff d0                	callq  *%rax
{
	int i;

	for (i = 0;
	     !(inb(COM1 + COM_LSR) & COM_LSR_TXRDY) && i < 12800;
	     i++)
  8004200409:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
  800420040d:	c7 45 f8 fd 03 00 00 	movl   $0x3fd,-0x8(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  8004200414:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8004200417:	89 c2                	mov    %eax,%edx
  8004200419:	ec                   	in     (%dx),%al
  800420041a:	88 45 f7             	mov    %al,-0x9(%rbp)
	return data;
  800420041d:	0f b6 45 f7          	movzbl -0x9(%rbp),%eax
serial_putc(int c)
{
	int i;

	for (i = 0;
	     !(inb(COM1 + COM_LSR) & COM_LSR_TXRDY) && i < 12800;
  8004200421:	0f b6 c0             	movzbl %al,%eax
  8004200424:	83 e0 20             	and    $0x20,%eax
static void
serial_putc(int c)
{
	int i;

	for (i = 0;
  8004200427:	85 c0                	test   %eax,%eax
  8004200429:	75 09                	jne    8004200434 <serial_putc+0x4b>
	     !(inb(COM1 + COM_LSR) & COM_LSR_TXRDY) && i < 12800;
  800420042b:	81 7d fc ff 31 00 00 	cmpl   $0x31ff,-0x4(%rbp)
  8004200432:	7e c9                	jle    80042003fd <serial_putc+0x14>
	     i++)
		delay();

	outb(COM1 + COM_TX, c);
  8004200434:	8b 45 dc             	mov    -0x24(%rbp),%eax
  8004200437:	0f b6 c0             	movzbl %al,%eax
  800420043a:	c7 45 f0 f8 03 00 00 	movl   $0x3f8,-0x10(%rbp)
  8004200441:	88 45 ef             	mov    %al,-0x11(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8004200444:	0f b6 45 ef          	movzbl -0x11(%rbp),%eax
  8004200448:	8b 55 f0             	mov    -0x10(%rbp),%edx
  800420044b:	ee                   	out    %al,(%dx)
}
  800420044c:	c9                   	leaveq 
  800420044d:	c3                   	retq   

000000800420044e <serial_init>:

static void
serial_init(void)
{
  800420044e:	55                   	push   %rbp
  800420044f:	48 89 e5             	mov    %rsp,%rbp
  8004200452:	48 83 ec 50          	sub    $0x50,%rsp
  8004200456:	c7 45 fc fa 03 00 00 	movl   $0x3fa,-0x4(%rbp)
  800420045d:	c6 45 fb 00          	movb   $0x0,-0x5(%rbp)
  8004200461:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200465:	8b 55 fc             	mov    -0x4(%rbp),%edx
  8004200468:	ee                   	out    %al,(%dx)
  8004200469:	c7 45 f4 fb 03 00 00 	movl   $0x3fb,-0xc(%rbp)
  8004200470:	c6 45 f3 80          	movb   $0x80,-0xd(%rbp)
  8004200474:	0f b6 45 f3          	movzbl -0xd(%rbp),%eax
  8004200478:	8b 55 f4             	mov    -0xc(%rbp),%edx
  800420047b:	ee                   	out    %al,(%dx)
  800420047c:	c7 45 ec f8 03 00 00 	movl   $0x3f8,-0x14(%rbp)
  8004200483:	c6 45 eb 0c          	movb   $0xc,-0x15(%rbp)
  8004200487:	0f b6 45 eb          	movzbl -0x15(%rbp),%eax
  800420048b:	8b 55 ec             	mov    -0x14(%rbp),%edx
  800420048e:	ee                   	out    %al,(%dx)
  800420048f:	c7 45 e4 f9 03 00 00 	movl   $0x3f9,-0x1c(%rbp)
  8004200496:	c6 45 e3 00          	movb   $0x0,-0x1d(%rbp)
  800420049a:	0f b6 45 e3          	movzbl -0x1d(%rbp),%eax
  800420049e:	8b 55 e4             	mov    -0x1c(%rbp),%edx
  80042004a1:	ee                   	out    %al,(%dx)
  80042004a2:	c7 45 dc fb 03 00 00 	movl   $0x3fb,-0x24(%rbp)
  80042004a9:	c6 45 db 03          	movb   $0x3,-0x25(%rbp)
  80042004ad:	0f b6 45 db          	movzbl -0x25(%rbp),%eax
  80042004b1:	8b 55 dc             	mov    -0x24(%rbp),%edx
  80042004b4:	ee                   	out    %al,(%dx)
  80042004b5:	c7 45 d4 fc 03 00 00 	movl   $0x3fc,-0x2c(%rbp)
  80042004bc:	c6 45 d3 00          	movb   $0x0,-0x2d(%rbp)
  80042004c0:	0f b6 45 d3          	movzbl -0x2d(%rbp),%eax
  80042004c4:	8b 55 d4             	mov    -0x2c(%rbp),%edx
  80042004c7:	ee                   	out    %al,(%dx)
  80042004c8:	c7 45 cc f9 03 00 00 	movl   $0x3f9,-0x34(%rbp)
  80042004cf:	c6 45 cb 01          	movb   $0x1,-0x35(%rbp)
  80042004d3:	0f b6 45 cb          	movzbl -0x35(%rbp),%eax
  80042004d7:	8b 55 cc             	mov    -0x34(%rbp),%edx
  80042004da:	ee                   	out    %al,(%dx)
  80042004db:	c7 45 c4 fd 03 00 00 	movl   $0x3fd,-0x3c(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  80042004e2:	8b 45 c4             	mov    -0x3c(%rbp),%eax
  80042004e5:	89 c2                	mov    %eax,%edx
  80042004e7:	ec                   	in     (%dx),%al
  80042004e8:	88 45 c3             	mov    %al,-0x3d(%rbp)
	return data;
  80042004eb:	0f b6 45 c3          	movzbl -0x3d(%rbp),%eax
	// Enable rcv interrupts
	outb(COM1+COM_IER, COM_IER_RDI);

	// Clear any preexisting overrun indications and interrupts
	// Serial port doesn't exist if COM_LSR returns 0xFF
	serial_exists = (inb(COM1+COM_LSR) != 0xFF);
  80042004ef:	3c ff                	cmp    $0xff,%al
  80042004f1:	0f 95 c2             	setne  %dl
  80042004f4:	48 b8 a0 26 22 04 80 	movabs $0x80042226a0,%rax
  80042004fb:	00 00 00 
  80042004fe:	88 10                	mov    %dl,(%rax)
  8004200500:	c7 45 bc fa 03 00 00 	movl   $0x3fa,-0x44(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  8004200507:	8b 45 bc             	mov    -0x44(%rbp),%eax
  800420050a:	89 c2                	mov    %eax,%edx
  800420050c:	ec                   	in     (%dx),%al
  800420050d:	88 45 bb             	mov    %al,-0x45(%rbp)
  8004200510:	c7 45 b4 f8 03 00 00 	movl   $0x3f8,-0x4c(%rbp)
  8004200517:	8b 45 b4             	mov    -0x4c(%rbp),%eax
  800420051a:	89 c2                	mov    %eax,%edx
  800420051c:	ec                   	in     (%dx),%al
  800420051d:	88 45 b3             	mov    %al,-0x4d(%rbp)
	(void) inb(COM1+COM_IIR);
	(void) inb(COM1+COM_RX);

}
  8004200520:	c9                   	leaveq 
  8004200521:	c3                   	retq   

0000008004200522 <lpt_putc>:
// For information on PC parallel port programming, see the class References
// page.

static void
lpt_putc(int c)
{
  8004200522:	55                   	push   %rbp
  8004200523:	48 89 e5             	mov    %rsp,%rbp
  8004200526:	48 83 ec 38          	sub    $0x38,%rsp
  800420052a:	89 7d cc             	mov    %edi,-0x34(%rbp)
	int i;

	for (i = 0; !(inb(0x378+1) & 0x80) && i < 12800; i++)
  800420052d:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  8004200534:	eb 10                	jmp    8004200546 <lpt_putc+0x24>
		delay();
  8004200536:	48 b8 2c 03 20 04 80 	movabs $0x800420032c,%rax
  800420053d:	00 00 00 
  8004200540:	ff d0                	callq  *%rax
static void
lpt_putc(int c)
{
	int i;

	for (i = 0; !(inb(0x378+1) & 0x80) && i < 12800; i++)
  8004200542:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
  8004200546:	c7 45 f8 79 03 00 00 	movl   $0x379,-0x8(%rbp)
  800420054d:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8004200550:	89 c2                	mov    %eax,%edx
  8004200552:	ec                   	in     (%dx),%al
  8004200553:	88 45 f7             	mov    %al,-0x9(%rbp)
	return data;
  8004200556:	0f b6 45 f7          	movzbl -0x9(%rbp),%eax
  800420055a:	84 c0                	test   %al,%al
  800420055c:	78 09                	js     8004200567 <lpt_putc+0x45>
  800420055e:	81 7d fc ff 31 00 00 	cmpl   $0x31ff,-0x4(%rbp)
  8004200565:	7e cf                	jle    8004200536 <lpt_putc+0x14>
		delay();
	outb(0x378+0, c);
  8004200567:	8b 45 cc             	mov    -0x34(%rbp),%eax
  800420056a:	0f b6 c0             	movzbl %al,%eax
  800420056d:	c7 45 f0 78 03 00 00 	movl   $0x378,-0x10(%rbp)
  8004200574:	88 45 ef             	mov    %al,-0x11(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8004200577:	0f b6 45 ef          	movzbl -0x11(%rbp),%eax
  800420057b:	8b 55 f0             	mov    -0x10(%rbp),%edx
  800420057e:	ee                   	out    %al,(%dx)
  800420057f:	c7 45 e8 7a 03 00 00 	movl   $0x37a,-0x18(%rbp)
  8004200586:	c6 45 e7 0d          	movb   $0xd,-0x19(%rbp)
  800420058a:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  800420058e:	8b 55 e8             	mov    -0x18(%rbp),%edx
  8004200591:	ee                   	out    %al,(%dx)
  8004200592:	c7 45 e0 7a 03 00 00 	movl   $0x37a,-0x20(%rbp)
  8004200599:	c6 45 df 08          	movb   $0x8,-0x21(%rbp)
  800420059d:	0f b6 45 df          	movzbl -0x21(%rbp),%eax
  80042005a1:	8b 55 e0             	mov    -0x20(%rbp),%edx
  80042005a4:	ee                   	out    %al,(%dx)
	outb(0x378+2, 0x08|0x04|0x01);
	outb(0x378+2, 0x08);
}
  80042005a5:	c9                   	leaveq 
  80042005a6:	c3                   	retq   

00000080042005a7 <cga_init>:
static uint16_t *crt_buf;
static uint16_t crt_pos;

static void
cga_init(void)
{
  80042005a7:	55                   	push   %rbp
  80042005a8:	48 89 e5             	mov    %rsp,%rbp
  80042005ab:	48 83 ec 30          	sub    $0x30,%rsp
	volatile uint16_t *cp;
	uint16_t was;
	unsigned pos;

	cp = (uint16_t*) (KERNBASE + CGA_BUF);
  80042005af:	48 b8 00 80 0b 04 80 	movabs $0x80040b8000,%rax
  80042005b6:	00 00 00 
  80042005b9:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	was = *cp;
  80042005bd:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042005c1:	0f b7 00             	movzwl (%rax),%eax
  80042005c4:	66 89 45 f6          	mov    %ax,-0xa(%rbp)
	*cp = (uint16_t) 0xA55A;
  80042005c8:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042005cc:	66 c7 00 5a a5       	movw   $0xa55a,(%rax)
	if (*cp != 0xA55A) {
  80042005d1:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042005d5:	0f b7 00             	movzwl (%rax),%eax
  80042005d8:	66 3d 5a a5          	cmp    $0xa55a,%ax
  80042005dc:	74 20                	je     80042005fe <cga_init+0x57>
		cp = (uint16_t*) (KERNBASE + MONO_BUF);
  80042005de:	48 b8 00 00 0b 04 80 	movabs $0x80040b0000,%rax
  80042005e5:	00 00 00 
  80042005e8:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		addr_6845 = MONO_BASE;
  80042005ec:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  80042005f3:	00 00 00 
  80042005f6:	c7 00 b4 03 00 00    	movl   $0x3b4,(%rax)
  80042005fc:	eb 1b                	jmp    8004200619 <cga_init+0x72>
	} else {
		*cp = was;
  80042005fe:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004200602:	0f b7 55 f6          	movzwl -0xa(%rbp),%edx
  8004200606:	66 89 10             	mov    %dx,(%rax)
		addr_6845 = CGA_BASE;
  8004200609:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  8004200610:	00 00 00 
  8004200613:	c7 00 d4 03 00 00    	movl   $0x3d4,(%rax)
	}

	/* Extract cursor location */
	outb(addr_6845, 14);
  8004200619:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  8004200620:	00 00 00 
  8004200623:	8b 00                	mov    (%rax),%eax
  8004200625:	89 45 ec             	mov    %eax,-0x14(%rbp)
  8004200628:	c6 45 eb 0e          	movb   $0xe,-0x15(%rbp)
  800420062c:	0f b6 45 eb          	movzbl -0x15(%rbp),%eax
  8004200630:	8b 55 ec             	mov    -0x14(%rbp),%edx
  8004200633:	ee                   	out    %al,(%dx)
	pos = inb(addr_6845 + 1) << 8;
  8004200634:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  800420063b:	00 00 00 
  800420063e:	8b 00                	mov    (%rax),%eax
  8004200640:	83 c0 01             	add    $0x1,%eax
  8004200643:	89 45 e4             	mov    %eax,-0x1c(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  8004200646:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  8004200649:	89 c2                	mov    %eax,%edx
  800420064b:	ec                   	in     (%dx),%al
  800420064c:	88 45 e3             	mov    %al,-0x1d(%rbp)
	return data;
  800420064f:	0f b6 45 e3          	movzbl -0x1d(%rbp),%eax
  8004200653:	0f b6 c0             	movzbl %al,%eax
  8004200656:	c1 e0 08             	shl    $0x8,%eax
  8004200659:	89 45 f0             	mov    %eax,-0x10(%rbp)
	outb(addr_6845, 15);
  800420065c:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  8004200663:	00 00 00 
  8004200666:	8b 00                	mov    (%rax),%eax
  8004200668:	89 45 dc             	mov    %eax,-0x24(%rbp)
  800420066b:	c6 45 db 0f          	movb   $0xf,-0x25(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  800420066f:	0f b6 45 db          	movzbl -0x25(%rbp),%eax
  8004200673:	8b 55 dc             	mov    -0x24(%rbp),%edx
  8004200676:	ee                   	out    %al,(%dx)
	pos |= inb(addr_6845 + 1);
  8004200677:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  800420067e:	00 00 00 
  8004200681:	8b 00                	mov    (%rax),%eax
  8004200683:	83 c0 01             	add    $0x1,%eax
  8004200686:	89 45 d4             	mov    %eax,-0x2c(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  8004200689:	8b 45 d4             	mov    -0x2c(%rbp),%eax
  800420068c:	89 c2                	mov    %eax,%edx
  800420068e:	ec                   	in     (%dx),%al
  800420068f:	88 45 d3             	mov    %al,-0x2d(%rbp)
	return data;
  8004200692:	0f b6 45 d3          	movzbl -0x2d(%rbp),%eax
  8004200696:	0f b6 c0             	movzbl %al,%eax
  8004200699:	09 45 f0             	or     %eax,-0x10(%rbp)

	crt_buf = (uint16_t*) cp;
  800420069c:	48 b8 a8 26 22 04 80 	movabs $0x80042226a8,%rax
  80042006a3:	00 00 00 
  80042006a6:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  80042006aa:	48 89 10             	mov    %rdx,(%rax)
	crt_pos = pos;
  80042006ad:	8b 45 f0             	mov    -0x10(%rbp),%eax
  80042006b0:	89 c2                	mov    %eax,%edx
  80042006b2:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  80042006b9:	00 00 00 
  80042006bc:	66 89 10             	mov    %dx,(%rax)
}
  80042006bf:	c9                   	leaveq 
  80042006c0:	c3                   	retq   

00000080042006c1 <cga_putc>:



static void
cga_putc(int c)
{
  80042006c1:	55                   	push   %rbp
  80042006c2:	48 89 e5             	mov    %rsp,%rbp
  80042006c5:	48 83 ec 40          	sub    $0x40,%rsp
  80042006c9:	89 7d cc             	mov    %edi,-0x34(%rbp)
	// if no attribute given, then use black on white
	if (!(c & ~0xFF))
  80042006cc:	8b 45 cc             	mov    -0x34(%rbp),%eax
  80042006cf:	b0 00                	mov    $0x0,%al
  80042006d1:	85 c0                	test   %eax,%eax
  80042006d3:	75 07                	jne    80042006dc <cga_putc+0x1b>
		c |= 0x0700;
  80042006d5:	81 4d cc 00 07 00 00 	orl    $0x700,-0x34(%rbp)

	switch (c & 0xff) {
  80042006dc:	8b 45 cc             	mov    -0x34(%rbp),%eax
  80042006df:	0f b6 c0             	movzbl %al,%eax
  80042006e2:	83 f8 09             	cmp    $0x9,%eax
  80042006e5:	0f 84 f6 00 00 00    	je     80042007e1 <cga_putc+0x120>
  80042006eb:	83 f8 09             	cmp    $0x9,%eax
  80042006ee:	7f 0a                	jg     80042006fa <cga_putc+0x39>
  80042006f0:	83 f8 08             	cmp    $0x8,%eax
  80042006f3:	74 18                	je     800420070d <cga_putc+0x4c>
  80042006f5:	e9 3e 01 00 00       	jmpq   8004200838 <cga_putc+0x177>
  80042006fa:	83 f8 0a             	cmp    $0xa,%eax
  80042006fd:	74 75                	je     8004200774 <cga_putc+0xb3>
  80042006ff:	83 f8 0d             	cmp    $0xd,%eax
  8004200702:	0f 84 89 00 00 00    	je     8004200791 <cga_putc+0xd0>
  8004200708:	e9 2b 01 00 00       	jmpq   8004200838 <cga_putc+0x177>
	case '\b':
		if (crt_pos > 0) {
  800420070d:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  8004200714:	00 00 00 
  8004200717:	0f b7 00             	movzwl (%rax),%eax
  800420071a:	66 85 c0             	test   %ax,%ax
  800420071d:	74 50                	je     800420076f <cga_putc+0xae>
			crt_pos--;
  800420071f:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  8004200726:	00 00 00 
  8004200729:	0f b7 00             	movzwl (%rax),%eax
  800420072c:	8d 50 ff             	lea    -0x1(%rax),%edx
  800420072f:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  8004200736:	00 00 00 
  8004200739:	66 89 10             	mov    %dx,(%rax)
			crt_buf[crt_pos] = (c & ~0xff) | ' ';
  800420073c:	48 b8 a8 26 22 04 80 	movabs $0x80042226a8,%rax
  8004200743:	00 00 00 
  8004200746:	48 8b 10             	mov    (%rax),%rdx
  8004200749:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  8004200750:	00 00 00 
  8004200753:	0f b7 00             	movzwl (%rax),%eax
  8004200756:	0f b7 c0             	movzwl %ax,%eax
  8004200759:	48 01 c0             	add    %rax,%rax
  800420075c:	48 01 c2             	add    %rax,%rdx
  800420075f:	8b 45 cc             	mov    -0x34(%rbp),%eax
  8004200762:	b0 00                	mov    $0x0,%al
  8004200764:	83 c8 20             	or     $0x20,%eax
  8004200767:	66 89 02             	mov    %ax,(%rdx)
		}
		break;
  800420076a:	e9 04 01 00 00       	jmpq   8004200873 <cga_putc+0x1b2>
  800420076f:	e9 ff 00 00 00       	jmpq   8004200873 <cga_putc+0x1b2>
	case '\n':
		crt_pos += CRT_COLS;
  8004200774:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  800420077b:	00 00 00 
  800420077e:	0f b7 00             	movzwl (%rax),%eax
  8004200781:	8d 50 50             	lea    0x50(%rax),%edx
  8004200784:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  800420078b:	00 00 00 
  800420078e:	66 89 10             	mov    %dx,(%rax)
		/* fallthru */
	case '\r':
		crt_pos -= (crt_pos % CRT_COLS);
  8004200791:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  8004200798:	00 00 00 
  800420079b:	0f b7 30             	movzwl (%rax),%esi
  800420079e:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  80042007a5:	00 00 00 
  80042007a8:	0f b7 08             	movzwl (%rax),%ecx
  80042007ab:	0f b7 c1             	movzwl %cx,%eax
  80042007ae:	69 c0 cd cc 00 00    	imul   $0xcccd,%eax,%eax
  80042007b4:	c1 e8 10             	shr    $0x10,%eax
  80042007b7:	89 c2                	mov    %eax,%edx
  80042007b9:	66 c1 ea 06          	shr    $0x6,%dx
  80042007bd:	89 d0                	mov    %edx,%eax
  80042007bf:	c1 e0 02             	shl    $0x2,%eax
  80042007c2:	01 d0                	add    %edx,%eax
  80042007c4:	c1 e0 04             	shl    $0x4,%eax
  80042007c7:	29 c1                	sub    %eax,%ecx
  80042007c9:	89 ca                	mov    %ecx,%edx
  80042007cb:	29 d6                	sub    %edx,%esi
  80042007cd:	89 f2                	mov    %esi,%edx
  80042007cf:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  80042007d6:	00 00 00 
  80042007d9:	66 89 10             	mov    %dx,(%rax)
		break;
  80042007dc:	e9 92 00 00 00       	jmpq   8004200873 <cga_putc+0x1b2>
	case '\t':
		cons_putc(' ');
  80042007e1:	bf 20 00 00 00       	mov    $0x20,%edi
  80042007e6:	48 b8 36 0d 20 04 80 	movabs $0x8004200d36,%rax
  80042007ed:	00 00 00 
  80042007f0:	ff d0                	callq  *%rax
		cons_putc(' ');
  80042007f2:	bf 20 00 00 00       	mov    $0x20,%edi
  80042007f7:	48 b8 36 0d 20 04 80 	movabs $0x8004200d36,%rax
  80042007fe:	00 00 00 
  8004200801:	ff d0                	callq  *%rax
		cons_putc(' ');
  8004200803:	bf 20 00 00 00       	mov    $0x20,%edi
  8004200808:	48 b8 36 0d 20 04 80 	movabs $0x8004200d36,%rax
  800420080f:	00 00 00 
  8004200812:	ff d0                	callq  *%rax
		cons_putc(' ');
  8004200814:	bf 20 00 00 00       	mov    $0x20,%edi
  8004200819:	48 b8 36 0d 20 04 80 	movabs $0x8004200d36,%rax
  8004200820:	00 00 00 
  8004200823:	ff d0                	callq  *%rax
		cons_putc(' ');
  8004200825:	bf 20 00 00 00       	mov    $0x20,%edi
  800420082a:	48 b8 36 0d 20 04 80 	movabs $0x8004200d36,%rax
  8004200831:	00 00 00 
  8004200834:	ff d0                	callq  *%rax
		break;
  8004200836:	eb 3b                	jmp    8004200873 <cga_putc+0x1b2>
	default:
		crt_buf[crt_pos++] = c;		/* write the character */
  8004200838:	48 b8 a8 26 22 04 80 	movabs $0x80042226a8,%rax
  800420083f:	00 00 00 
  8004200842:	48 8b 30             	mov    (%rax),%rsi
  8004200845:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  800420084c:	00 00 00 
  800420084f:	0f b7 00             	movzwl (%rax),%eax
  8004200852:	8d 48 01             	lea    0x1(%rax),%ecx
  8004200855:	48 ba b0 26 22 04 80 	movabs $0x80042226b0,%rdx
  800420085c:	00 00 00 
  800420085f:	66 89 0a             	mov    %cx,(%rdx)
  8004200862:	0f b7 c0             	movzwl %ax,%eax
  8004200865:	48 01 c0             	add    %rax,%rax
  8004200868:	48 8d 14 06          	lea    (%rsi,%rax,1),%rdx
  800420086c:	8b 45 cc             	mov    -0x34(%rbp),%eax
  800420086f:	66 89 02             	mov    %ax,(%rdx)
		break;
  8004200872:	90                   	nop
	}

	// What is the purpose of this?
	if (crt_pos >= CRT_SIZE) {
  8004200873:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  800420087a:	00 00 00 
  800420087d:	0f b7 00             	movzwl (%rax),%eax
  8004200880:	66 3d cf 07          	cmp    $0x7cf,%ax
  8004200884:	0f 86 89 00 00 00    	jbe    8004200913 <cga_putc+0x252>
		int i;

		memmove(crt_buf, crt_buf + CRT_COLS, (CRT_SIZE - CRT_COLS) * sizeof(uint16_t));
  800420088a:	48 b8 a8 26 22 04 80 	movabs $0x80042226a8,%rax
  8004200891:	00 00 00 
  8004200894:	48 8b 00             	mov    (%rax),%rax
  8004200897:	48 8d 88 a0 00 00 00 	lea    0xa0(%rax),%rcx
  800420089e:	48 b8 a8 26 22 04 80 	movabs $0x80042226a8,%rax
  80042008a5:	00 00 00 
  80042008a8:	48 8b 00             	mov    (%rax),%rax
  80042008ab:	ba 00 0f 00 00       	mov    $0xf00,%edx
  80042008b0:	48 89 ce             	mov    %rcx,%rsi
  80042008b3:	48 89 c7             	mov    %rax,%rdi
  80042008b6:	48 b8 52 80 20 04 80 	movabs $0x8004208052,%rax
  80042008bd:	00 00 00 
  80042008c0:	ff d0                	callq  *%rax
		for (i = CRT_SIZE - CRT_COLS; i < CRT_SIZE; i++)
  80042008c2:	c7 45 fc 80 07 00 00 	movl   $0x780,-0x4(%rbp)
  80042008c9:	eb 22                	jmp    80042008ed <cga_putc+0x22c>
			crt_buf[i] = 0x0700 | ' ';
  80042008cb:	48 b8 a8 26 22 04 80 	movabs $0x80042226a8,%rax
  80042008d2:	00 00 00 
  80042008d5:	48 8b 00             	mov    (%rax),%rax
  80042008d8:	8b 55 fc             	mov    -0x4(%rbp),%edx
  80042008db:	48 63 d2             	movslq %edx,%rdx
  80042008de:	48 01 d2             	add    %rdx,%rdx
  80042008e1:	48 01 d0             	add    %rdx,%rax
  80042008e4:	66 c7 00 20 07       	movw   $0x720,(%rax)
	// What is the purpose of this?
	if (crt_pos >= CRT_SIZE) {
		int i;

		memmove(crt_buf, crt_buf + CRT_COLS, (CRT_SIZE - CRT_COLS) * sizeof(uint16_t));
		for (i = CRT_SIZE - CRT_COLS; i < CRT_SIZE; i++)
  80042008e9:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
  80042008ed:	81 7d fc cf 07 00 00 	cmpl   $0x7cf,-0x4(%rbp)
  80042008f4:	7e d5                	jle    80042008cb <cga_putc+0x20a>
			crt_buf[i] = 0x0700 | ' ';
		crt_pos -= CRT_COLS;
  80042008f6:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  80042008fd:	00 00 00 
  8004200900:	0f b7 00             	movzwl (%rax),%eax
  8004200903:	8d 50 b0             	lea    -0x50(%rax),%edx
  8004200906:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  800420090d:	00 00 00 
  8004200910:	66 89 10             	mov    %dx,(%rax)
	}

	/* move that little blinky thing */
	outb(addr_6845, 14);
  8004200913:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  800420091a:	00 00 00 
  800420091d:	8b 00                	mov    (%rax),%eax
  800420091f:	89 45 f8             	mov    %eax,-0x8(%rbp)
  8004200922:	c6 45 f7 0e          	movb   $0xe,-0x9(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8004200926:	0f b6 45 f7          	movzbl -0x9(%rbp),%eax
  800420092a:	8b 55 f8             	mov    -0x8(%rbp),%edx
  800420092d:	ee                   	out    %al,(%dx)
	outb(addr_6845 + 1, crt_pos >> 8);
  800420092e:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  8004200935:	00 00 00 
  8004200938:	0f b7 00             	movzwl (%rax),%eax
  800420093b:	66 c1 e8 08          	shr    $0x8,%ax
  800420093f:	0f b6 c0             	movzbl %al,%eax
  8004200942:	48 ba a4 26 22 04 80 	movabs $0x80042226a4,%rdx
  8004200949:	00 00 00 
  800420094c:	8b 12                	mov    (%rdx),%edx
  800420094e:	83 c2 01             	add    $0x1,%edx
  8004200951:	89 55 f0             	mov    %edx,-0x10(%rbp)
  8004200954:	88 45 ef             	mov    %al,-0x11(%rbp)
  8004200957:	0f b6 45 ef          	movzbl -0x11(%rbp),%eax
  800420095b:	8b 55 f0             	mov    -0x10(%rbp),%edx
  800420095e:	ee                   	out    %al,(%dx)
	outb(addr_6845, 15);
  800420095f:	48 b8 a4 26 22 04 80 	movabs $0x80042226a4,%rax
  8004200966:	00 00 00 
  8004200969:	8b 00                	mov    (%rax),%eax
  800420096b:	89 45 e8             	mov    %eax,-0x18(%rbp)
  800420096e:	c6 45 e7 0f          	movb   $0xf,-0x19(%rbp)
  8004200972:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004200976:	8b 55 e8             	mov    -0x18(%rbp),%edx
  8004200979:	ee                   	out    %al,(%dx)
	outb(addr_6845 + 1, crt_pos);
  800420097a:	48 b8 b0 26 22 04 80 	movabs $0x80042226b0,%rax
  8004200981:	00 00 00 
  8004200984:	0f b7 00             	movzwl (%rax),%eax
  8004200987:	0f b6 c0             	movzbl %al,%eax
  800420098a:	48 ba a4 26 22 04 80 	movabs $0x80042226a4,%rdx
  8004200991:	00 00 00 
  8004200994:	8b 12                	mov    (%rdx),%edx
  8004200996:	83 c2 01             	add    $0x1,%edx
  8004200999:	89 55 e0             	mov    %edx,-0x20(%rbp)
  800420099c:	88 45 df             	mov    %al,-0x21(%rbp)
  800420099f:	0f b6 45 df          	movzbl -0x21(%rbp),%eax
  80042009a3:	8b 55 e0             	mov    -0x20(%rbp),%edx
  80042009a6:	ee                   	out    %al,(%dx)
}
  80042009a7:	c9                   	leaveq 
  80042009a8:	c3                   	retq   

00000080042009a9 <kbd_proc_data>:
 * Get data from the keyboard.  If we finish a character, return it.  Else 0.
 * Return -1 if no data.
 */
static int
kbd_proc_data(void)
{
  80042009a9:	55                   	push   %rbp
  80042009aa:	48 89 e5             	mov    %rsp,%rbp
  80042009ad:	48 83 ec 20          	sub    $0x20,%rsp
  80042009b1:	c7 45 f4 64 00 00 00 	movl   $0x64,-0xc(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  80042009b8:	8b 45 f4             	mov    -0xc(%rbp),%eax
  80042009bb:	89 c2                	mov    %eax,%edx
  80042009bd:	ec                   	in     (%dx),%al
  80042009be:	88 45 f3             	mov    %al,-0xd(%rbp)
	return data;
  80042009c1:	0f b6 45 f3          	movzbl -0xd(%rbp),%eax
	int c;
	uint8_t data;
	static uint32_t shift;
	int r;
	if ((inb(KBSTATP) & KBS_DIB) == 0)
  80042009c5:	0f b6 c0             	movzbl %al,%eax
  80042009c8:	83 e0 01             	and    $0x1,%eax
  80042009cb:	85 c0                	test   %eax,%eax
  80042009cd:	75 0a                	jne    80042009d9 <kbd_proc_data+0x30>
		return -1;
  80042009cf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  80042009d4:	e9 fc 01 00 00       	jmpq   8004200bd5 <kbd_proc_data+0x22c>
  80042009d9:	c7 45 ec 60 00 00 00 	movl   $0x60,-0x14(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  80042009e0:	8b 45 ec             	mov    -0x14(%rbp),%eax
  80042009e3:	89 c2                	mov    %eax,%edx
  80042009e5:	ec                   	in     (%dx),%al
  80042009e6:	88 45 eb             	mov    %al,-0x15(%rbp)
	return data;
  80042009e9:	0f b6 45 eb          	movzbl -0x15(%rbp),%eax

	data = inb(KBDATAP);
  80042009ed:	88 45 fb             	mov    %al,-0x5(%rbp)

	if (data == 0xE0) {
  80042009f0:	80 7d fb e0          	cmpb   $0xe0,-0x5(%rbp)
  80042009f4:	75 27                	jne    8004200a1d <kbd_proc_data+0x74>
		// E0 escape character
		shift |= E0ESC;
  80042009f6:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  80042009fd:	00 00 00 
  8004200a00:	8b 00                	mov    (%rax),%eax
  8004200a02:	83 c8 40             	or     $0x40,%eax
  8004200a05:	89 c2                	mov    %eax,%edx
  8004200a07:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200a0e:	00 00 00 
  8004200a11:	89 10                	mov    %edx,(%rax)
		return 0;
  8004200a13:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200a18:	e9 b8 01 00 00       	jmpq   8004200bd5 <kbd_proc_data+0x22c>
	} else if (data & 0x80) {
  8004200a1d:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200a21:	84 c0                	test   %al,%al
  8004200a23:	79 65                	jns    8004200a8a <kbd_proc_data+0xe1>
		// Key released
		data = (shift & E0ESC ? data : data & 0x7F);
  8004200a25:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200a2c:	00 00 00 
  8004200a2f:	8b 00                	mov    (%rax),%eax
  8004200a31:	83 e0 40             	and    $0x40,%eax
  8004200a34:	85 c0                	test   %eax,%eax
  8004200a36:	75 09                	jne    8004200a41 <kbd_proc_data+0x98>
  8004200a38:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200a3c:	83 e0 7f             	and    $0x7f,%eax
  8004200a3f:	eb 04                	jmp    8004200a45 <kbd_proc_data+0x9c>
  8004200a41:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200a45:	88 45 fb             	mov    %al,-0x5(%rbp)
		shift &= ~(shiftcode[data] | E0ESC);
  8004200a48:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200a4c:	48 ba 60 20 22 04 80 	movabs $0x8004222060,%rdx
  8004200a53:	00 00 00 
  8004200a56:	48 98                	cltq   
  8004200a58:	0f b6 04 02          	movzbl (%rdx,%rax,1),%eax
  8004200a5c:	83 c8 40             	or     $0x40,%eax
  8004200a5f:	0f b6 c0             	movzbl %al,%eax
  8004200a62:	f7 d0                	not    %eax
  8004200a64:	89 c2                	mov    %eax,%edx
  8004200a66:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200a6d:	00 00 00 
  8004200a70:	8b 00                	mov    (%rax),%eax
  8004200a72:	21 c2                	and    %eax,%edx
  8004200a74:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200a7b:	00 00 00 
  8004200a7e:	89 10                	mov    %edx,(%rax)
		return 0;
  8004200a80:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200a85:	e9 4b 01 00 00       	jmpq   8004200bd5 <kbd_proc_data+0x22c>
	} else if (shift & E0ESC) {
  8004200a8a:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200a91:	00 00 00 
  8004200a94:	8b 00                	mov    (%rax),%eax
  8004200a96:	83 e0 40             	and    $0x40,%eax
  8004200a99:	85 c0                	test   %eax,%eax
  8004200a9b:	74 21                	je     8004200abe <kbd_proc_data+0x115>
		// Last character was an E0 escape; or with 0x80
		data |= 0x80;
  8004200a9d:	80 4d fb 80          	orb    $0x80,-0x5(%rbp)
		shift &= ~E0ESC;
  8004200aa1:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200aa8:	00 00 00 
  8004200aab:	8b 00                	mov    (%rax),%eax
  8004200aad:	83 e0 bf             	and    $0xffffffbf,%eax
  8004200ab0:	89 c2                	mov    %eax,%edx
  8004200ab2:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200ab9:	00 00 00 
  8004200abc:	89 10                	mov    %edx,(%rax)
	}

	shift |= shiftcode[data];
  8004200abe:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200ac2:	48 ba 60 20 22 04 80 	movabs $0x8004222060,%rdx
  8004200ac9:	00 00 00 
  8004200acc:	48 98                	cltq   
  8004200ace:	0f b6 04 02          	movzbl (%rdx,%rax,1),%eax
  8004200ad2:	0f b6 d0             	movzbl %al,%edx
  8004200ad5:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200adc:	00 00 00 
  8004200adf:	8b 00                	mov    (%rax),%eax
  8004200ae1:	09 c2                	or     %eax,%edx
  8004200ae3:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200aea:	00 00 00 
  8004200aed:	89 10                	mov    %edx,(%rax)
	shift ^= togglecode[data];
  8004200aef:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200af3:	48 ba 60 21 22 04 80 	movabs $0x8004222160,%rdx
  8004200afa:	00 00 00 
  8004200afd:	48 98                	cltq   
  8004200aff:	0f b6 04 02          	movzbl (%rdx,%rax,1),%eax
  8004200b03:	0f b6 d0             	movzbl %al,%edx
  8004200b06:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200b0d:	00 00 00 
  8004200b10:	8b 00                	mov    (%rax),%eax
  8004200b12:	31 c2                	xor    %eax,%edx
  8004200b14:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200b1b:	00 00 00 
  8004200b1e:	89 10                	mov    %edx,(%rax)

	c = charcode[shift & (CTL | SHIFT)][data];
  8004200b20:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200b27:	00 00 00 
  8004200b2a:	8b 00                	mov    (%rax),%eax
  8004200b2c:	83 e0 03             	and    $0x3,%eax
  8004200b2f:	89 c2                	mov    %eax,%edx
  8004200b31:	48 b8 60 25 22 04 80 	movabs $0x8004222560,%rax
  8004200b38:	00 00 00 
  8004200b3b:	89 d2                	mov    %edx,%edx
  8004200b3d:	48 8b 14 d0          	mov    (%rax,%rdx,8),%rdx
  8004200b41:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  8004200b45:	48 01 d0             	add    %rdx,%rax
  8004200b48:	0f b6 00             	movzbl (%rax),%eax
  8004200b4b:	0f b6 c0             	movzbl %al,%eax
  8004200b4e:	89 45 fc             	mov    %eax,-0x4(%rbp)
	if (shift & CAPSLOCK) {
  8004200b51:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200b58:	00 00 00 
  8004200b5b:	8b 00                	mov    (%rax),%eax
  8004200b5d:	83 e0 08             	and    $0x8,%eax
  8004200b60:	85 c0                	test   %eax,%eax
  8004200b62:	74 22                	je     8004200b86 <kbd_proc_data+0x1dd>
		if ('a' <= c && c <= 'z')
  8004200b64:	83 7d fc 60          	cmpl   $0x60,-0x4(%rbp)
  8004200b68:	7e 0c                	jle    8004200b76 <kbd_proc_data+0x1cd>
  8004200b6a:	83 7d fc 7a          	cmpl   $0x7a,-0x4(%rbp)
  8004200b6e:	7f 06                	jg     8004200b76 <kbd_proc_data+0x1cd>
			c += 'A' - 'a';
  8004200b70:	83 6d fc 20          	subl   $0x20,-0x4(%rbp)
  8004200b74:	eb 10                	jmp    8004200b86 <kbd_proc_data+0x1dd>
		else if ('A' <= c && c <= 'Z')
  8004200b76:	83 7d fc 40          	cmpl   $0x40,-0x4(%rbp)
  8004200b7a:	7e 0a                	jle    8004200b86 <kbd_proc_data+0x1dd>
  8004200b7c:	83 7d fc 5a          	cmpl   $0x5a,-0x4(%rbp)
  8004200b80:	7f 04                	jg     8004200b86 <kbd_proc_data+0x1dd>
			c += 'a' - 'A';
  8004200b82:	83 45 fc 20          	addl   $0x20,-0x4(%rbp)
	}

	// Process special keys
	// Ctrl-Alt-Del: reboot
	if (!(~shift & (CTL | ALT)) && c == KEY_DEL) {
  8004200b86:	48 b8 c8 28 22 04 80 	movabs $0x80042228c8,%rax
  8004200b8d:	00 00 00 
  8004200b90:	8b 00                	mov    (%rax),%eax
  8004200b92:	f7 d0                	not    %eax
  8004200b94:	83 e0 06             	and    $0x6,%eax
  8004200b97:	85 c0                	test   %eax,%eax
  8004200b99:	75 37                	jne    8004200bd2 <kbd_proc_data+0x229>
  8004200b9b:	81 7d fc e9 00 00 00 	cmpl   $0xe9,-0x4(%rbp)
  8004200ba2:	75 2e                	jne    8004200bd2 <kbd_proc_data+0x229>
		cprintf("Rebooting!\n");
  8004200ba4:	48 bf 0f e4 20 04 80 	movabs $0x800420e40f,%rdi
  8004200bab:	00 00 00 
  8004200bae:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200bb3:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004200bba:	00 00 00 
  8004200bbd:	ff d2                	callq  *%rdx
  8004200bbf:	c7 45 e4 92 00 00 00 	movl   $0x92,-0x1c(%rbp)
  8004200bc6:	c6 45 e3 03          	movb   $0x3,-0x1d(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8004200bca:	0f b6 45 e3          	movzbl -0x1d(%rbp),%eax
  8004200bce:	8b 55 e4             	mov    -0x1c(%rbp),%edx
  8004200bd1:	ee                   	out    %al,(%dx)
		outb(0x92, 0x3); // courtesy of Chris Frost
	}
	return c;
  8004200bd2:	8b 45 fc             	mov    -0x4(%rbp),%eax
}
  8004200bd5:	c9                   	leaveq 
  8004200bd6:	c3                   	retq   

0000008004200bd7 <kbd_intr>:

void
kbd_intr(void)
{
  8004200bd7:	55                   	push   %rbp
  8004200bd8:	48 89 e5             	mov    %rsp,%rbp
	cons_intr(kbd_proc_data);
  8004200bdb:	48 bf a9 09 20 04 80 	movabs $0x80042009a9,%rdi
  8004200be2:	00 00 00 
  8004200be5:	48 b8 f9 0b 20 04 80 	movabs $0x8004200bf9,%rax
  8004200bec:	00 00 00 
  8004200bef:	ff d0                	callq  *%rax
}
  8004200bf1:	5d                   	pop    %rbp
  8004200bf2:	c3                   	retq   

0000008004200bf3 <kbd_init>:

static void
kbd_init(void)
{
  8004200bf3:	55                   	push   %rbp
  8004200bf4:	48 89 e5             	mov    %rsp,%rbp
}
  8004200bf7:	5d                   	pop    %rbp
  8004200bf8:	c3                   	retq   

0000008004200bf9 <cons_intr>:

// called by device interrupt routines to feed input characters
// into the circular console input buffer.
static void
cons_intr(int (*proc)(void))
{
  8004200bf9:	55                   	push   %rbp
  8004200bfa:	48 89 e5             	mov    %rsp,%rbp
  8004200bfd:	48 83 ec 20          	sub    $0x20,%rsp
  8004200c01:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	int c;

	while ((c = (*proc)()) != -1) {
  8004200c05:	eb 6a                	jmp    8004200c71 <cons_intr+0x78>
		if (c == 0)
  8004200c07:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  8004200c0b:	75 02                	jne    8004200c0f <cons_intr+0x16>
			continue;
  8004200c0d:	eb 62                	jmp    8004200c71 <cons_intr+0x78>
		cons.buf[cons.wpos++] = c;
  8004200c0f:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200c16:	00 00 00 
  8004200c19:	8b 80 04 02 00 00    	mov    0x204(%rax),%eax
  8004200c1f:	8d 48 01             	lea    0x1(%rax),%ecx
  8004200c22:	48 ba c0 26 22 04 80 	movabs $0x80042226c0,%rdx
  8004200c29:	00 00 00 
  8004200c2c:	89 8a 04 02 00 00    	mov    %ecx,0x204(%rdx)
  8004200c32:	8b 55 fc             	mov    -0x4(%rbp),%edx
  8004200c35:	89 d1                	mov    %edx,%ecx
  8004200c37:	48 ba c0 26 22 04 80 	movabs $0x80042226c0,%rdx
  8004200c3e:	00 00 00 
  8004200c41:	89 c0                	mov    %eax,%eax
  8004200c43:	88 0c 02             	mov    %cl,(%rdx,%rax,1)
		if (cons.wpos == CONSBUFSIZE)
  8004200c46:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200c4d:	00 00 00 
  8004200c50:	8b 80 04 02 00 00    	mov    0x204(%rax),%eax
  8004200c56:	3d 00 02 00 00       	cmp    $0x200,%eax
  8004200c5b:	75 14                	jne    8004200c71 <cons_intr+0x78>
			cons.wpos = 0;
  8004200c5d:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200c64:	00 00 00 
  8004200c67:	c7 80 04 02 00 00 00 	movl   $0x0,0x204(%rax)
  8004200c6e:	00 00 00 
static void
cons_intr(int (*proc)(void))
{
	int c;

	while ((c = (*proc)()) != -1) {
  8004200c71:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004200c75:	ff d0                	callq  *%rax
  8004200c77:	89 45 fc             	mov    %eax,-0x4(%rbp)
  8004200c7a:	83 7d fc ff          	cmpl   $0xffffffff,-0x4(%rbp)
  8004200c7e:	75 87                	jne    8004200c07 <cons_intr+0xe>
			continue;
		cons.buf[cons.wpos++] = c;
		if (cons.wpos == CONSBUFSIZE)
			cons.wpos = 0;
	}
}
  8004200c80:	c9                   	leaveq 
  8004200c81:	c3                   	retq   

0000008004200c82 <cons_getc>:

// return the next input character from the console, or 0 if none waiting
int
cons_getc(void)
{
  8004200c82:	55                   	push   %rbp
  8004200c83:	48 89 e5             	mov    %rsp,%rbp
  8004200c86:	48 83 ec 10          	sub    $0x10,%rsp
	int c;

	// poll for any pending input characters,
	// so that this function works even when interrupts are disabled
	// (e.g., when called from the kernel monitor).
	serial_intr();
  8004200c8a:	48 b8 bc 03 20 04 80 	movabs $0x80042003bc,%rax
  8004200c91:	00 00 00 
  8004200c94:	ff d0                	callq  *%rax
	kbd_intr();
  8004200c96:	48 b8 d7 0b 20 04 80 	movabs $0x8004200bd7,%rax
  8004200c9d:	00 00 00 
  8004200ca0:	ff d0                	callq  *%rax

	// grab the next character from the input buffer.
	if (cons.rpos != cons.wpos) {
  8004200ca2:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200ca9:	00 00 00 
  8004200cac:	8b 90 00 02 00 00    	mov    0x200(%rax),%edx
  8004200cb2:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200cb9:	00 00 00 
  8004200cbc:	8b 80 04 02 00 00    	mov    0x204(%rax),%eax
  8004200cc2:	39 c2                	cmp    %eax,%edx
  8004200cc4:	74 69                	je     8004200d2f <cons_getc+0xad>
		c = cons.buf[cons.rpos++];
  8004200cc6:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200ccd:	00 00 00 
  8004200cd0:	8b 80 00 02 00 00    	mov    0x200(%rax),%eax
  8004200cd6:	8d 48 01             	lea    0x1(%rax),%ecx
  8004200cd9:	48 ba c0 26 22 04 80 	movabs $0x80042226c0,%rdx
  8004200ce0:	00 00 00 
  8004200ce3:	89 8a 00 02 00 00    	mov    %ecx,0x200(%rdx)
  8004200ce9:	48 ba c0 26 22 04 80 	movabs $0x80042226c0,%rdx
  8004200cf0:	00 00 00 
  8004200cf3:	89 c0                	mov    %eax,%eax
  8004200cf5:	0f b6 04 02          	movzbl (%rdx,%rax,1),%eax
  8004200cf9:	0f b6 c0             	movzbl %al,%eax
  8004200cfc:	89 45 fc             	mov    %eax,-0x4(%rbp)
		if (cons.rpos == CONSBUFSIZE)
  8004200cff:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200d06:	00 00 00 
  8004200d09:	8b 80 00 02 00 00    	mov    0x200(%rax),%eax
  8004200d0f:	3d 00 02 00 00       	cmp    $0x200,%eax
  8004200d14:	75 14                	jne    8004200d2a <cons_getc+0xa8>
			cons.rpos = 0;
  8004200d16:	48 b8 c0 26 22 04 80 	movabs $0x80042226c0,%rax
  8004200d1d:	00 00 00 
  8004200d20:	c7 80 00 02 00 00 00 	movl   $0x0,0x200(%rax)
  8004200d27:	00 00 00 
		return c;
  8004200d2a:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200d2d:	eb 05                	jmp    8004200d34 <cons_getc+0xb2>
	}
	return 0;
  8004200d2f:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004200d34:	c9                   	leaveq 
  8004200d35:	c3                   	retq   

0000008004200d36 <cons_putc>:

// output a character to the console
static void
cons_putc(int c)
{
  8004200d36:	55                   	push   %rbp
  8004200d37:	48 89 e5             	mov    %rsp,%rbp
  8004200d3a:	48 83 ec 10          	sub    $0x10,%rsp
  8004200d3e:	89 7d fc             	mov    %edi,-0x4(%rbp)
	serial_putc(c);
  8004200d41:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200d44:	89 c7                	mov    %eax,%edi
  8004200d46:	48 b8 e9 03 20 04 80 	movabs $0x80042003e9,%rax
  8004200d4d:	00 00 00 
  8004200d50:	ff d0                	callq  *%rax
	lpt_putc(c);
  8004200d52:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200d55:	89 c7                	mov    %eax,%edi
  8004200d57:	48 b8 22 05 20 04 80 	movabs $0x8004200522,%rax
  8004200d5e:	00 00 00 
  8004200d61:	ff d0                	callq  *%rax
	cga_putc(c);
  8004200d63:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200d66:	89 c7                	mov    %eax,%edi
  8004200d68:	48 b8 c1 06 20 04 80 	movabs $0x80042006c1,%rax
  8004200d6f:	00 00 00 
  8004200d72:	ff d0                	callq  *%rax
}
  8004200d74:	c9                   	leaveq 
  8004200d75:	c3                   	retq   

0000008004200d76 <cons_init>:

// initialize the console devices
void
cons_init(void)
{
  8004200d76:	55                   	push   %rbp
  8004200d77:	48 89 e5             	mov    %rsp,%rbp
	cga_init();
  8004200d7a:	48 b8 a7 05 20 04 80 	movabs $0x80042005a7,%rax
  8004200d81:	00 00 00 
  8004200d84:	ff d0                	callq  *%rax
	kbd_init();
  8004200d86:	48 b8 f3 0b 20 04 80 	movabs $0x8004200bf3,%rax
  8004200d8d:	00 00 00 
  8004200d90:	ff d0                	callq  *%rax
	serial_init();
  8004200d92:	48 b8 4e 04 20 04 80 	movabs $0x800420044e,%rax
  8004200d99:	00 00 00 
  8004200d9c:	ff d0                	callq  *%rax

	if (!serial_exists)
  8004200d9e:	48 b8 a0 26 22 04 80 	movabs $0x80042226a0,%rax
  8004200da5:	00 00 00 
  8004200da8:	0f b6 00             	movzbl (%rax),%eax
  8004200dab:	83 f0 01             	xor    $0x1,%eax
  8004200dae:	84 c0                	test   %al,%al
  8004200db0:	74 1b                	je     8004200dcd <cons_init+0x57>
		cprintf("Serial port does not exist!\n");
  8004200db2:	48 bf 1b e4 20 04 80 	movabs $0x800420e41b,%rdi
  8004200db9:	00 00 00 
  8004200dbc:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200dc1:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004200dc8:	00 00 00 
  8004200dcb:	ff d2                	callq  *%rdx
}
  8004200dcd:	5d                   	pop    %rbp
  8004200dce:	c3                   	retq   

0000008004200dcf <cputchar>:

// `High'-level console I/O.  Used by readline and cprintf.

void
cputchar(int c)
{
  8004200dcf:	55                   	push   %rbp
  8004200dd0:	48 89 e5             	mov    %rsp,%rbp
  8004200dd3:	48 83 ec 10          	sub    $0x10,%rsp
  8004200dd7:	89 7d fc             	mov    %edi,-0x4(%rbp)
	cons_putc(c);
  8004200dda:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200ddd:	89 c7                	mov    %eax,%edi
  8004200ddf:	48 b8 36 0d 20 04 80 	movabs $0x8004200d36,%rax
  8004200de6:	00 00 00 
  8004200de9:	ff d0                	callq  *%rax
}
  8004200deb:	c9                   	leaveq 
  8004200dec:	c3                   	retq   

0000008004200ded <getchar>:

int
getchar(void)
{
  8004200ded:	55                   	push   %rbp
  8004200dee:	48 89 e5             	mov    %rsp,%rbp
  8004200df1:	48 83 ec 10          	sub    $0x10,%rsp
	int c;

	while ((c = cons_getc()) == 0)
  8004200df5:	48 b8 82 0c 20 04 80 	movabs $0x8004200c82,%rax
  8004200dfc:	00 00 00 
  8004200dff:	ff d0                	callq  *%rax
  8004200e01:	89 45 fc             	mov    %eax,-0x4(%rbp)
  8004200e04:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  8004200e08:	74 eb                	je     8004200df5 <getchar+0x8>
		/* do nothing */;
	return c;
  8004200e0a:	8b 45 fc             	mov    -0x4(%rbp),%eax
}
  8004200e0d:	c9                   	leaveq 
  8004200e0e:	c3                   	retq   

0000008004200e0f <iscons>:

int
iscons(int fdnum)
{
  8004200e0f:	55                   	push   %rbp
  8004200e10:	48 89 e5             	mov    %rsp,%rbp
  8004200e13:	48 83 ec 04          	sub    $0x4,%rsp
  8004200e17:	89 7d fc             	mov    %edi,-0x4(%rbp)
	// used by readline
	return 1;
  8004200e1a:	b8 01 00 00 00       	mov    $0x1,%eax
}
  8004200e1f:	c9                   	leaveq 
  8004200e20:	c3                   	retq   

0000008004200e21 <mon_help>:

/***** Implementations of basic kernel monitor commands *****/

int
mon_help(int argc, char **argv, struct Trapframe *tf)
{
  8004200e21:	55                   	push   %rbp
  8004200e22:	48 89 e5             	mov    %rsp,%rbp
  8004200e25:	48 83 ec 30          	sub    $0x30,%rsp
  8004200e29:	89 7d ec             	mov    %edi,-0x14(%rbp)
  8004200e2c:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004200e30:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
    int i;

    for (i = 0; i < NCOMMANDS; i++)
  8004200e34:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  8004200e3b:	eb 6c                	jmp    8004200ea9 <mon_help+0x88>
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
  8004200e3d:	48 b9 80 25 22 04 80 	movabs $0x8004222580,%rcx
  8004200e44:	00 00 00 
  8004200e47:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200e4a:	48 63 d0             	movslq %eax,%rdx
  8004200e4d:	48 89 d0             	mov    %rdx,%rax
  8004200e50:	48 01 c0             	add    %rax,%rax
  8004200e53:	48 01 d0             	add    %rdx,%rax
  8004200e56:	48 c1 e0 03          	shl    $0x3,%rax
  8004200e5a:	48 01 c8             	add    %rcx,%rax
  8004200e5d:	48 8b 48 08          	mov    0x8(%rax),%rcx
  8004200e61:	48 be 80 25 22 04 80 	movabs $0x8004222580,%rsi
  8004200e68:	00 00 00 
  8004200e6b:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200e6e:	48 63 d0             	movslq %eax,%rdx
  8004200e71:	48 89 d0             	mov    %rdx,%rax
  8004200e74:	48 01 c0             	add    %rax,%rax
  8004200e77:	48 01 d0             	add    %rdx,%rax
  8004200e7a:	48 c1 e0 03          	shl    $0x3,%rax
  8004200e7e:	48 01 f0             	add    %rsi,%rax
  8004200e81:	48 8b 00             	mov    (%rax),%rax
  8004200e84:	48 89 ca             	mov    %rcx,%rdx
  8004200e87:	48 89 c6             	mov    %rax,%rsi
  8004200e8a:	48 bf a7 e4 20 04 80 	movabs $0x800420e4a7,%rdi
  8004200e91:	00 00 00 
  8004200e94:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200e99:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  8004200ea0:	00 00 00 
  8004200ea3:	ff d1                	callq  *%rcx
int
mon_help(int argc, char **argv, struct Trapframe *tf)
{
    int i;

    for (i = 0; i < NCOMMANDS; i++)
  8004200ea5:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
  8004200ea9:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004200eac:	83 f8 02             	cmp    $0x2,%eax
  8004200eaf:	76 8c                	jbe    8004200e3d <mon_help+0x1c>
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
    return 0;
  8004200eb1:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004200eb6:	c9                   	leaveq 
  8004200eb7:	c3                   	retq   

0000008004200eb8 <mon_kerninfo>:

int
mon_kerninfo(int argc, char **argv, struct Trapframe *tf)
{
  8004200eb8:	55                   	push   %rbp
  8004200eb9:	48 89 e5             	mov    %rsp,%rbp
  8004200ebc:	48 83 ec 30          	sub    $0x30,%rsp
  8004200ec0:	89 7d ec             	mov    %edi,-0x14(%rbp)
  8004200ec3:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004200ec7:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
    extern char _start[], entry[], etext[], edata[], end[];

    cprintf("Special kernel symbols:\n");
  8004200ecb:	48 bf b0 e4 20 04 80 	movabs $0x800420e4b0,%rdi
  8004200ed2:	00 00 00 
  8004200ed5:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200eda:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004200ee1:	00 00 00 
  8004200ee4:	ff d2                	callq  *%rdx
    cprintf("  _start                  %08x (phys)\n", _start);
  8004200ee6:	48 be 0c 00 20 00 00 	movabs $0x20000c,%rsi
  8004200eed:	00 00 00 
  8004200ef0:	48 bf d0 e4 20 04 80 	movabs $0x800420e4d0,%rdi
  8004200ef7:	00 00 00 
  8004200efa:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200eff:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004200f06:	00 00 00 
  8004200f09:	ff d2                	callq  *%rdx
    cprintf("  entry  %08x (virt)  %08x (phys)\n", entry, entry - KERNBASE);
  8004200f0b:	48 ba 0c 00 20 00 00 	movabs $0x20000c,%rdx
  8004200f12:	00 00 00 
  8004200f15:	48 be 0c 00 20 04 80 	movabs $0x800420000c,%rsi
  8004200f1c:	00 00 00 
  8004200f1f:	48 bf f8 e4 20 04 80 	movabs $0x800420e4f8,%rdi
  8004200f26:	00 00 00 
  8004200f29:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200f2e:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  8004200f35:	00 00 00 
  8004200f38:	ff d1                	callq  *%rcx
    cprintf("  etext  %08x (virt)  %08x (phys)\n", etext, etext - KERNBASE);
  8004200f3a:	48 ba b0 e3 20 00 00 	movabs $0x20e3b0,%rdx
  8004200f41:	00 00 00 
  8004200f44:	48 be b0 e3 20 04 80 	movabs $0x800420e3b0,%rsi
  8004200f4b:	00 00 00 
  8004200f4e:	48 bf 20 e5 20 04 80 	movabs $0x800420e520,%rdi
  8004200f55:	00 00 00 
  8004200f58:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200f5d:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  8004200f64:	00 00 00 
  8004200f67:	ff d1                	callq  *%rcx
    cprintf("  edata  %08x (virt)  %08x (phys)\n", edata, edata - KERNBASE);
  8004200f69:	48 ba a0 26 22 00 00 	movabs $0x2226a0,%rdx
  8004200f70:	00 00 00 
  8004200f73:	48 be a0 26 22 04 80 	movabs $0x80042226a0,%rsi
  8004200f7a:	00 00 00 
  8004200f7d:	48 bf 48 e5 20 04 80 	movabs $0x800420e548,%rdi
  8004200f84:	00 00 00 
  8004200f87:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200f8c:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  8004200f93:	00 00 00 
  8004200f96:	ff d1                	callq  *%rcx
    cprintf("  end    %08x (virt)  %08x (phys)\n", end, end - KERNBASE);
  8004200f98:	48 ba 80 3d 22 00 00 	movabs $0x223d80,%rdx
  8004200f9f:	00 00 00 
  8004200fa2:	48 be 80 3d 22 04 80 	movabs $0x8004223d80,%rsi
  8004200fa9:	00 00 00 
  8004200fac:	48 bf 70 e5 20 04 80 	movabs $0x800420e570,%rdi
  8004200fb3:	00 00 00 
  8004200fb6:	b8 00 00 00 00       	mov    $0x0,%eax
  8004200fbb:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  8004200fc2:	00 00 00 
  8004200fc5:	ff d1                	callq  *%rcx
    cprintf("Kernel executable memory footprint: %dKB\n",
            ROUNDUP(end - entry, 1024) / 1024);
  8004200fc7:	48 c7 45 f8 00 04 00 	movq   $0x400,-0x8(%rbp)
  8004200fce:	00 
  8004200fcf:	48 b8 0c 00 20 04 80 	movabs $0x800420000c,%rax
  8004200fd6:	00 00 00 
  8004200fd9:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004200fdd:	48 29 c2             	sub    %rax,%rdx
  8004200fe0:	48 b8 80 3d 22 04 80 	movabs $0x8004223d80,%rax
  8004200fe7:	00 00 00 
  8004200fea:	48 83 e8 01          	sub    $0x1,%rax
  8004200fee:	48 01 d0             	add    %rdx,%rax
  8004200ff1:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
  8004200ff5:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004200ff9:	ba 00 00 00 00       	mov    $0x0,%edx
  8004200ffe:	48 f7 75 f8          	divq   -0x8(%rbp)
  8004201002:	48 89 d0             	mov    %rdx,%rax
  8004201005:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004201009:	48 29 c2             	sub    %rax,%rdx
  800420100c:	48 89 d0             	mov    %rdx,%rax
    cprintf("  _start                  %08x (phys)\n", _start);
    cprintf("  entry  %08x (virt)  %08x (phys)\n", entry, entry - KERNBASE);
    cprintf("  etext  %08x (virt)  %08x (phys)\n", etext, etext - KERNBASE);
    cprintf("  edata  %08x (virt)  %08x (phys)\n", edata, edata - KERNBASE);
    cprintf("  end    %08x (virt)  %08x (phys)\n", end, end - KERNBASE);
    cprintf("Kernel executable memory footprint: %dKB\n",
  800420100f:	48 8d 90 ff 03 00 00 	lea    0x3ff(%rax),%rdx
  8004201016:	48 85 c0             	test   %rax,%rax
  8004201019:	48 0f 48 c2          	cmovs  %rdx,%rax
  800420101d:	48 c1 f8 0a          	sar    $0xa,%rax
  8004201021:	48 89 c6             	mov    %rax,%rsi
  8004201024:	48 bf 98 e5 20 04 80 	movabs $0x800420e598,%rdi
  800420102b:	00 00 00 
  800420102e:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201033:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  800420103a:	00 00 00 
  800420103d:	ff d2                	callq  *%rdx
            ROUNDUP(end - entry, 1024) / 1024);
    return 0;
  800420103f:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004201044:	c9                   	leaveq 
  8004201045:	c3                   	retq   

0000008004201046 <mon_backtrace>:

int
mon_backtrace(int argc, char **argv, struct Trapframe *tf)
{
  8004201046:	55                   	push   %rbp
  8004201047:	48 89 e5             	mov    %rsp,%rbp
  800420104a:	48 81 ec 20 05 00 00 	sub    $0x520,%rsp
  8004201051:	89 bd fc fa ff ff    	mov    %edi,-0x504(%rbp)
  8004201057:	48 89 b5 f0 fa ff ff 	mov    %rsi,-0x510(%rbp)
  800420105e:	48 89 95 e8 fa ff ff 	mov    %rdx,-0x518(%rbp)

static __inline uint64_t
read_rbp(void)
{
	uint64_t rbp;
	__asm __volatile("movq %%rbp,%0" : "=r" (rbp)::"cc","memory");
  8004201065:	48 89 e8             	mov    %rbp,%rax
  8004201068:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	return rbp;
  800420106c:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
    // Your code here.
    // read register base pointer
    uint64_t *rbp = (uint64_t *)read_rbp();
  8004201070:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    uint64_t rip;
    read_rip(rip);
  8004201074:	48 8d 05 00 00 00 00 	lea    0x0(%rip),%rax        # 420107b <_start+0x400106f>
  800420107b:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
    cprintf("Stack backtrace: \n");
  800420107f:	48 bf c2 e5 20 04 80 	movabs $0x800420e5c2,%rdi
  8004201086:	00 00 00 
  8004201089:	b8 00 00 00 00       	mov    $0x0,%eax
  800420108e:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004201095:	00 00 00 
  8004201098:	ff d2                	callq  *%rdx

    do {

        cprintf("rbp %016x   rip %016x\n", rbp, rip);
  800420109a:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800420109e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042010a2:	48 89 c6             	mov    %rax,%rsi
  80042010a5:	48 bf d5 e5 20 04 80 	movabs $0x800420e5d5,%rdi
  80042010ac:	00 00 00 
  80042010af:	b8 00 00 00 00       	mov    $0x0,%eax
  80042010b4:	48 b9 77 64 20 04 80 	movabs $0x8004206477,%rcx
  80042010bb:	00 00 00 
  80042010be:	ff d1                	callq  *%rcx
        struct Ripdebuginfo info;
        debuginfo_rip(rip, &info);
  80042010c0:	48 8d 95 00 fb ff ff 	lea    -0x500(%rbp),%rdx
  80042010c7:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042010cb:	48 89 d6             	mov    %rdx,%rsi
  80042010ce:	48 89 c7             	mov    %rax,%rdi
  80042010d1:	48 b8 ff 6c 20 04 80 	movabs $0x8004206cff,%rax
  80042010d8:	00 00 00 
  80042010db:	ff d0                	callq  *%rax
        int offset=rip-info.rip_fn_addr;
  80042010dd:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042010e1:	89 c2                	mov    %eax,%edx
  80042010e3:	48 8b 85 20 fb ff ff 	mov    -0x4e0(%rbp),%rax
  80042010ea:	29 c2                	sub    %eax,%edx
  80042010ec:	89 d0                	mov    %edx,%eax
  80042010ee:	89 45 e8             	mov    %eax,-0x18(%rbp)
        cprintf(" %s:%d: %s+%016x ",info.rip_file, info.rip_line, info.rip_fn_name,offset);
  80042010f1:	48 8b 8d 10 fb ff ff 	mov    -0x4f0(%rbp),%rcx
  80042010f8:	8b 95 08 fb ff ff    	mov    -0x4f8(%rbp),%edx
  80042010fe:	48 8b 85 00 fb ff ff 	mov    -0x500(%rbp),%rax
  8004201105:	8b 75 e8             	mov    -0x18(%rbp),%esi
  8004201108:	41 89 f0             	mov    %esi,%r8d
  800420110b:	48 89 c6             	mov    %rax,%rsi
  800420110e:	48 bf ec e5 20 04 80 	movabs $0x800420e5ec,%rdi
  8004201115:	00 00 00 
  8004201118:	b8 00 00 00 00       	mov    $0x0,%eax
  800420111d:	49 b9 77 64 20 04 80 	movabs $0x8004206477,%r9
  8004201124:	00 00 00 
  8004201127:	41 ff d1             	callq  *%r9
        cprintf("args:%x ",info.rip_fn_narg);
  800420112a:	8b 85 28 fb ff ff    	mov    -0x4d8(%rbp),%eax
  8004201130:	89 c6                	mov    %eax,%esi
  8004201132:	48 bf fe e5 20 04 80 	movabs $0x800420e5fe,%rdi
  8004201139:	00 00 00 
  800420113c:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201141:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004201148:	00 00 00 
  800420114b:	ff d2                	callq  *%rdx
        int i;
        for(i = 1; i <= info.rip_fn_narg; i++) {
  800420114d:	c7 45 ec 01 00 00 00 	movl   $0x1,-0x14(%rbp)
  8004201154:	eb 39                	jmp    800420118f <mon_backtrace+0x149>
            cprintf("%016x ", *((int *)(rbp) -i));
  8004201156:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8004201159:	48 98                	cltq   
  800420115b:	48 c1 e0 02          	shl    $0x2,%rax
  800420115f:	48 f7 d8             	neg    %rax
  8004201162:	48 89 c2             	mov    %rax,%rdx
  8004201165:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004201169:	48 01 d0             	add    %rdx,%rax
  800420116c:	8b 00                	mov    (%rax),%eax
  800420116e:	89 c6                	mov    %eax,%esi
  8004201170:	48 bf 07 e6 20 04 80 	movabs $0x800420e607,%rdi
  8004201177:	00 00 00 
  800420117a:	b8 00 00 00 00       	mov    $0x0,%eax
  800420117f:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004201186:	00 00 00 
  8004201189:	ff d2                	callq  *%rdx
        debuginfo_rip(rip, &info);
        int offset=rip-info.rip_fn_addr;
        cprintf(" %s:%d: %s+%016x ",info.rip_file, info.rip_line, info.rip_fn_name,offset);
        cprintf("args:%x ",info.rip_fn_narg);
        int i;
        for(i = 1; i <= info.rip_fn_narg; i++) {
  800420118b:	83 45 ec 01          	addl   $0x1,-0x14(%rbp)
  800420118f:	8b 85 28 fb ff ff    	mov    -0x4d8(%rbp),%eax
  8004201195:	3b 45 ec             	cmp    -0x14(%rbp),%eax
  8004201198:	7d bc                	jge    8004201156 <mon_backtrace+0x110>
            cprintf("%016x ", *((int *)(rbp) -i));
        }
        cprintf("\n");
  800420119a:	48 bf 0e e6 20 04 80 	movabs $0x800420e60e,%rdi
  80042011a1:	00 00 00 
  80042011a4:	b8 00 00 00 00       	mov    $0x0,%eax
  80042011a9:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  80042011b0:	00 00 00 
  80042011b3:	ff d2                	callq  *%rdx
        rip = (uint64_t) *(rbp+1);
  80042011b5:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042011b9:	48 8b 40 08          	mov    0x8(%rax),%rax
  80042011bd:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
        rbp = (uint64_t *)(*rbp);
  80042011c1:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042011c5:	48 8b 00             	mov    (%rax),%rax
  80042011c8:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    } while (rbp!=0);
  80042011cc:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042011d1:	0f 85 c3 fe ff ff    	jne    800420109a <mon_backtrace+0x54>

    return 0;
  80042011d7:	b8 00 00 00 00       	mov    $0x0,%eax
}
  80042011dc:	c9                   	leaveq 
  80042011dd:	c3                   	retq   

00000080042011de <runcmd>:
#define WHITESPACE "\t\r\n "
#define MAXARGS 16

static int
runcmd(char *buf, struct Trapframe *tf)
{
  80042011de:	55                   	push   %rbp
  80042011df:	48 89 e5             	mov    %rsp,%rbp
  80042011e2:	48 81 ec a0 00 00 00 	sub    $0xa0,%rsp
  80042011e9:	48 89 bd 68 ff ff ff 	mov    %rdi,-0x98(%rbp)
  80042011f0:	48 89 b5 60 ff ff ff 	mov    %rsi,-0xa0(%rbp)
    int argc;
    char *argv[MAXARGS];
    int i;

    // Parse the command buffer into whitespace-separated arguments
    argc = 0;
  80042011f7:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
    argv[argc] = 0;
  80042011fe:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004201201:	48 98                	cltq   
  8004201203:	48 c7 84 c5 70 ff ff 	movq   $0x0,-0x90(%rbp,%rax,8)
  800420120a:	ff 00 00 00 00 
    while (1) {
        // gobble whitespace
        while (*buf && strchr(WHITESPACE, *buf))
  800420120f:	eb 15                	jmp    8004201226 <runcmd+0x48>
            *buf++ = 0;
  8004201211:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004201218:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420121c:	48 89 95 68 ff ff ff 	mov    %rdx,-0x98(%rbp)
  8004201223:	c6 00 00             	movb   $0x0,(%rax)
    // Parse the command buffer into whitespace-separated arguments
    argc = 0;
    argv[argc] = 0;
    while (1) {
        // gobble whitespace
        while (*buf && strchr(WHITESPACE, *buf))
  8004201226:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420122d:	0f b6 00             	movzbl (%rax),%eax
  8004201230:	84 c0                	test   %al,%al
  8004201232:	74 2a                	je     800420125e <runcmd+0x80>
  8004201234:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420123b:	0f b6 00             	movzbl (%rax),%eax
  800420123e:	0f be c0             	movsbl %al,%eax
  8004201241:	89 c6                	mov    %eax,%esi
  8004201243:	48 bf 10 e6 20 04 80 	movabs $0x800420e610,%rdi
  800420124a:	00 00 00 
  800420124d:	48 b8 54 7f 20 04 80 	movabs $0x8004207f54,%rax
  8004201254:	00 00 00 
  8004201257:	ff d0                	callq  *%rax
  8004201259:	48 85 c0             	test   %rax,%rax
  800420125c:	75 b3                	jne    8004201211 <runcmd+0x33>
            *buf++ = 0;
        if (*buf == 0)
  800420125e:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004201265:	0f b6 00             	movzbl (%rax),%eax
  8004201268:	84 c0                	test   %al,%al
  800420126a:	75 21                	jne    800420128d <runcmd+0xaf>
            break;
  800420126c:	90                   	nop
        }
        argv[argc++] = buf;
        while (*buf && !strchr(WHITESPACE, *buf))
            buf++;
    }
    argv[argc] = 0;
  800420126d:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004201270:	48 98                	cltq   
  8004201272:	48 c7 84 c5 70 ff ff 	movq   $0x0,-0x90(%rbp,%rax,8)
  8004201279:	ff 00 00 00 00 

    // Lookup and invoke the command
    if (argc == 0)
  800420127e:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  8004201282:	0f 85 a1 00 00 00    	jne    8004201329 <runcmd+0x14b>
  8004201288:	e9 92 00 00 00       	jmpq   800420131f <runcmd+0x141>
            *buf++ = 0;
        if (*buf == 0)
            break;

        // save and scan past next arg
        if (argc == MAXARGS-1) {
  800420128d:	83 7d fc 0f          	cmpl   $0xf,-0x4(%rbp)
  8004201291:	75 2a                	jne    80042012bd <runcmd+0xdf>
            cprintf("Too many arguments (max %d)\n", MAXARGS);
  8004201293:	be 10 00 00 00       	mov    $0x10,%esi
  8004201298:	48 bf 15 e6 20 04 80 	movabs $0x800420e615,%rdi
  800420129f:	00 00 00 
  80042012a2:	b8 00 00 00 00       	mov    $0x0,%eax
  80042012a7:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  80042012ae:	00 00 00 
  80042012b1:	ff d2                	callq  *%rdx
            return 0;
  80042012b3:	b8 00 00 00 00       	mov    $0x0,%eax
  80042012b8:	e9 30 01 00 00       	jmpq   80042013ed <runcmd+0x20f>
        }
        argv[argc++] = buf;
  80042012bd:	8b 45 fc             	mov    -0x4(%rbp),%eax
  80042012c0:	8d 50 01             	lea    0x1(%rax),%edx
  80042012c3:	89 55 fc             	mov    %edx,-0x4(%rbp)
  80042012c6:	48 98                	cltq   
  80042012c8:	48 8b 95 68 ff ff ff 	mov    -0x98(%rbp),%rdx
  80042012cf:	48 89 94 c5 70 ff ff 	mov    %rdx,-0x90(%rbp,%rax,8)
  80042012d6:	ff 
        while (*buf && !strchr(WHITESPACE, *buf))
  80042012d7:	eb 08                	jmp    80042012e1 <runcmd+0x103>
            buf++;
  80042012d9:	48 83 85 68 ff ff ff 	addq   $0x1,-0x98(%rbp)
  80042012e0:	01 
        if (argc == MAXARGS-1) {
            cprintf("Too many arguments (max %d)\n", MAXARGS);
            return 0;
        }
        argv[argc++] = buf;
        while (*buf && !strchr(WHITESPACE, *buf))
  80042012e1:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042012e8:	0f b6 00             	movzbl (%rax),%eax
  80042012eb:	84 c0                	test   %al,%al
  80042012ed:	74 2a                	je     8004201319 <runcmd+0x13b>
  80042012ef:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042012f6:	0f b6 00             	movzbl (%rax),%eax
  80042012f9:	0f be c0             	movsbl %al,%eax
  80042012fc:	89 c6                	mov    %eax,%esi
  80042012fe:	48 bf 10 e6 20 04 80 	movabs $0x800420e610,%rdi
  8004201305:	00 00 00 
  8004201308:	48 b8 54 7f 20 04 80 	movabs $0x8004207f54,%rax
  800420130f:	00 00 00 
  8004201312:	ff d0                	callq  *%rax
  8004201314:	48 85 c0             	test   %rax,%rax
  8004201317:	74 c0                	je     80042012d9 <runcmd+0xfb>
            buf++;
    }
  8004201319:	90                   	nop
    // Parse the command buffer into whitespace-separated arguments
    argc = 0;
    argv[argc] = 0;
    while (1) {
        // gobble whitespace
        while (*buf && strchr(WHITESPACE, *buf))
  800420131a:	e9 07 ff ff ff       	jmpq   8004201226 <runcmd+0x48>
    }
    argv[argc] = 0;

    // Lookup and invoke the command
    if (argc == 0)
        return 0;
  800420131f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201324:	e9 c4 00 00 00       	jmpq   80042013ed <runcmd+0x20f>
    for (i = 0; i < NCOMMANDS; i++) {
  8004201329:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%rbp)
  8004201330:	e9 82 00 00 00       	jmpq   80042013b7 <runcmd+0x1d9>
        if (strcmp(argv[0], commands[i].name) == 0)
  8004201335:	48 b9 80 25 22 04 80 	movabs $0x8004222580,%rcx
  800420133c:	00 00 00 
  800420133f:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8004201342:	48 63 d0             	movslq %eax,%rdx
  8004201345:	48 89 d0             	mov    %rdx,%rax
  8004201348:	48 01 c0             	add    %rax,%rax
  800420134b:	48 01 d0             	add    %rdx,%rax
  800420134e:	48 c1 e0 03          	shl    $0x3,%rax
  8004201352:	48 01 c8             	add    %rcx,%rax
  8004201355:	48 8b 10             	mov    (%rax),%rdx
  8004201358:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  800420135f:	48 89 d6             	mov    %rdx,%rsi
  8004201362:	48 89 c7             	mov    %rax,%rdi
  8004201365:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420136c:	00 00 00 
  800420136f:	ff d0                	callq  *%rax
  8004201371:	85 c0                	test   %eax,%eax
  8004201373:	75 3e                	jne    80042013b3 <runcmd+0x1d5>
            return commands[i].func(argc, argv, tf);
  8004201375:	48 b9 80 25 22 04 80 	movabs $0x8004222580,%rcx
  800420137c:	00 00 00 
  800420137f:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8004201382:	48 63 d0             	movslq %eax,%rdx
  8004201385:	48 89 d0             	mov    %rdx,%rax
  8004201388:	48 01 c0             	add    %rax,%rax
  800420138b:	48 01 d0             	add    %rdx,%rax
  800420138e:	48 c1 e0 03          	shl    $0x3,%rax
  8004201392:	48 01 c8             	add    %rcx,%rax
  8004201395:	48 83 c0 10          	add    $0x10,%rax
  8004201399:	48 8b 00             	mov    (%rax),%rax
  800420139c:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  80042013a3:	48 8d b5 70 ff ff ff 	lea    -0x90(%rbp),%rsi
  80042013aa:	8b 4d fc             	mov    -0x4(%rbp),%ecx
  80042013ad:	89 cf                	mov    %ecx,%edi
  80042013af:	ff d0                	callq  *%rax
  80042013b1:	eb 3a                	jmp    80042013ed <runcmd+0x20f>
    argv[argc] = 0;

    // Lookup and invoke the command
    if (argc == 0)
        return 0;
    for (i = 0; i < NCOMMANDS; i++) {
  80042013b3:	83 45 f8 01          	addl   $0x1,-0x8(%rbp)
  80042013b7:	8b 45 f8             	mov    -0x8(%rbp),%eax
  80042013ba:	83 f8 02             	cmp    $0x2,%eax
  80042013bd:	0f 86 72 ff ff ff    	jbe    8004201335 <runcmd+0x157>
        if (strcmp(argv[0], commands[i].name) == 0)
            return commands[i].func(argc, argv, tf);
    }
    cprintf("Unknown command '%s'\n", argv[0]);
  80042013c3:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  80042013ca:	48 89 c6             	mov    %rax,%rsi
  80042013cd:	48 bf 32 e6 20 04 80 	movabs $0x800420e632,%rdi
  80042013d4:	00 00 00 
  80042013d7:	b8 00 00 00 00       	mov    $0x0,%eax
  80042013dc:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  80042013e3:	00 00 00 
  80042013e6:	ff d2                	callq  *%rdx
    return 0;
  80042013e8:	b8 00 00 00 00       	mov    $0x0,%eax
}
  80042013ed:	c9                   	leaveq 
  80042013ee:	c3                   	retq   

00000080042013ef <monitor>:

void
monitor(struct Trapframe *tf)
{
  80042013ef:	55                   	push   %rbp
  80042013f0:	48 89 e5             	mov    %rsp,%rbp
  80042013f3:	48 83 ec 20          	sub    $0x20,%rsp
  80042013f7:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
    char *buf;

    cprintf("Welcome to the JOS kernel monitor!\n");
  80042013fb:	48 bf 48 e6 20 04 80 	movabs $0x800420e648,%rdi
  8004201402:	00 00 00 
  8004201405:	b8 00 00 00 00       	mov    $0x0,%eax
  800420140a:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004201411:	00 00 00 
  8004201414:	ff d2                	callq  *%rdx
    cprintf("Type 'help' for a list of commands.\n");
  8004201416:	48 bf 70 e6 20 04 80 	movabs $0x800420e670,%rdi
  800420141d:	00 00 00 
  8004201420:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201425:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  800420142c:	00 00 00 
  800420142f:	ff d2                	callq  *%rdx


    while (1) {
        buf = readline("K> ");
  8004201431:	48 bf 95 e6 20 04 80 	movabs $0x800420e695,%rdi
  8004201438:	00 00 00 
  800420143b:	48 b8 73 7b 20 04 80 	movabs $0x8004207b73,%rax
  8004201442:	00 00 00 
  8004201445:	ff d0                	callq  *%rax
  8004201447:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
        if (buf != NULL)
  800420144b:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004201450:	74 20                	je     8004201472 <monitor+0x83>
            if (runcmd(buf, tf) < 0)
  8004201452:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004201456:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420145a:	48 89 d6             	mov    %rdx,%rsi
  800420145d:	48 89 c7             	mov    %rax,%rdi
  8004201460:	48 b8 de 11 20 04 80 	movabs $0x80042011de,%rax
  8004201467:	00 00 00 
  800420146a:	ff d0                	callq  *%rax
  800420146c:	85 c0                	test   %eax,%eax
  800420146e:	79 02                	jns    8004201472 <monitor+0x83>
                break;
  8004201470:	eb 02                	jmp    8004201474 <monitor+0x85>
    }
  8004201472:	eb bd                	jmp    8004201431 <monitor+0x42>
}
  8004201474:	c9                   	leaveq 
  8004201475:	c3                   	retq   

0000008004201476 <page2ppn>:

void	tlb_invalidate(pml4e_t *pml4e, void *va);

static inline ppn_t
page2ppn(struct PageInfo *pp)
{
  8004201476:	55                   	push   %rbp
  8004201477:	48 89 e5             	mov    %rsp,%rbp
  800420147a:	48 83 ec 08          	sub    $0x8,%rsp
  800420147e:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	return pp - pages;
  8004201482:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004201486:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  800420148d:	00 00 00 
  8004201490:	48 8b 00             	mov    (%rax),%rax
  8004201493:	48 29 c2             	sub    %rax,%rdx
  8004201496:	48 89 d0             	mov    %rdx,%rax
  8004201499:	48 c1 f8 04          	sar    $0x4,%rax
}
  800420149d:	c9                   	leaveq 
  800420149e:	c3                   	retq   

000000800420149f <page2pa>:

static inline physaddr_t
page2pa(struct PageInfo *pp)
{
  800420149f:	55                   	push   %rbp
  80042014a0:	48 89 e5             	mov    %rsp,%rbp
  80042014a3:	48 83 ec 08          	sub    $0x8,%rsp
  80042014a7:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	return page2ppn(pp) << PGSHIFT;
  80042014ab:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042014af:	48 89 c7             	mov    %rax,%rdi
  80042014b2:	48 b8 76 14 20 04 80 	movabs $0x8004201476,%rax
  80042014b9:	00 00 00 
  80042014bc:	ff d0                	callq  *%rax
  80042014be:	48 c1 e0 0c          	shl    $0xc,%rax
}
  80042014c2:	c9                   	leaveq 
  80042014c3:	c3                   	retq   

00000080042014c4 <pa2page>:

static inline struct PageInfo*
pa2page(physaddr_t pa)
{
  80042014c4:	55                   	push   %rbp
  80042014c5:	48 89 e5             	mov    %rsp,%rbp
  80042014c8:	48 83 ec 10          	sub    $0x10,%rsp
  80042014cc:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	if (PPN(pa) >= npages)
  80042014d0:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042014d4:	48 c1 e8 0c          	shr    $0xc,%rax
  80042014d8:	48 89 c2             	mov    %rax,%rdx
  80042014db:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  80042014e2:	00 00 00 
  80042014e5:	48 8b 00             	mov    (%rax),%rax
  80042014e8:	48 39 c2             	cmp    %rax,%rdx
  80042014eb:	72 2a                	jb     8004201517 <pa2page+0x53>
		panic("pa2page called with invalid pa");
  80042014ed:	48 ba a0 e6 20 04 80 	movabs $0x800420e6a0,%rdx
  80042014f4:	00 00 00 
  80042014f7:	be 4e 00 00 00       	mov    $0x4e,%esi
  80042014fc:	48 bf bf e6 20 04 80 	movabs $0x800420e6bf,%rdi
  8004201503:	00 00 00 
  8004201506:	b8 00 00 00 00       	mov    $0x0,%eax
  800420150b:	48 b9 14 01 20 04 80 	movabs $0x8004200114,%rcx
  8004201512:	00 00 00 
  8004201515:	ff d1                	callq  *%rcx
	return &pages[PPN(pa)];
  8004201517:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  800420151e:	00 00 00 
  8004201521:	48 8b 00             	mov    (%rax),%rax
  8004201524:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004201528:	48 c1 ea 0c          	shr    $0xc,%rdx
  800420152c:	48 c1 e2 04          	shl    $0x4,%rdx
  8004201530:	48 01 d0             	add    %rdx,%rax
}
  8004201533:	c9                   	leaveq 
  8004201534:	c3                   	retq   

0000008004201535 <page2kva>:

static inline void*
page2kva(struct PageInfo *pp)
{
  8004201535:	55                   	push   %rbp
  8004201536:	48 89 e5             	mov    %rsp,%rbp
  8004201539:	48 83 ec 20          	sub    $0x20,%rsp
  800420153d:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	return KADDR(page2pa(pp));
  8004201541:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004201545:	48 89 c7             	mov    %rax,%rdi
  8004201548:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  800420154f:	00 00 00 
  8004201552:	ff d0                	callq  *%rax
  8004201554:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004201558:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420155c:	48 c1 e8 0c          	shr    $0xc,%rax
  8004201560:	89 45 f4             	mov    %eax,-0xc(%rbp)
  8004201563:	8b 55 f4             	mov    -0xc(%rbp),%edx
  8004201566:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  800420156d:	00 00 00 
  8004201570:	48 8b 00             	mov    (%rax),%rax
  8004201573:	48 39 c2             	cmp    %rax,%rdx
  8004201576:	72 32                	jb     80042015aa <page2kva+0x75>
  8004201578:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420157c:	48 89 c1             	mov    %rax,%rcx
  800420157f:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004201586:	00 00 00 
  8004201589:	be 55 00 00 00       	mov    $0x55,%esi
  800420158e:	48 bf bf e6 20 04 80 	movabs $0x800420e6bf,%rdi
  8004201595:	00 00 00 
  8004201598:	b8 00 00 00 00       	mov    $0x0,%eax
  800420159d:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042015a4:	00 00 00 
  80042015a7:	41 ff d0             	callq  *%r8
  80042015aa:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042015b1:	00 00 00 
  80042015b4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042015b8:	48 01 d0             	add    %rdx,%rax
}
  80042015bb:	c9                   	leaveq 
  80042015bc:	c3                   	retq   

00000080042015bd <restrictive_type>:
   uint32_t length_low;
   uint32_t length_high;
   uint32_t type;
 } memory_map_t;

static __inline uint32_t restrictive_type(uint32_t t1, uint32_t t2) {
  80042015bd:	55                   	push   %rbp
  80042015be:	48 89 e5             	mov    %rsp,%rbp
  80042015c1:	48 83 ec 08          	sub    $0x8,%rsp
  80042015c5:	89 7d fc             	mov    %edi,-0x4(%rbp)
  80042015c8:	89 75 f8             	mov    %esi,-0x8(%rbp)
  if(t1==MB_TYPE_BAD || t2==MB_TYPE_BAD)
  80042015cb:	83 7d fc 05          	cmpl   $0x5,-0x4(%rbp)
  80042015cf:	74 06                	je     80042015d7 <restrictive_type+0x1a>
  80042015d1:	83 7d f8 05          	cmpl   $0x5,-0x8(%rbp)
  80042015d5:	75 07                	jne    80042015de <restrictive_type+0x21>
    return MB_TYPE_BAD;
  80042015d7:	b8 05 00 00 00       	mov    $0x5,%eax
  80042015dc:	eb 3e                	jmp    800420161c <restrictive_type+0x5f>
  else if(t1==MB_TYPE_ACPI_NVS || t2==MB_TYPE_ACPI_NVS)
  80042015de:	83 7d fc 04          	cmpl   $0x4,-0x4(%rbp)
  80042015e2:	74 06                	je     80042015ea <restrictive_type+0x2d>
  80042015e4:	83 7d f8 04          	cmpl   $0x4,-0x8(%rbp)
  80042015e8:	75 07                	jne    80042015f1 <restrictive_type+0x34>
    return MB_TYPE_ACPI_NVS;
  80042015ea:	b8 04 00 00 00       	mov    $0x4,%eax
  80042015ef:	eb 2b                	jmp    800420161c <restrictive_type+0x5f>
  else if(t1==MB_TYPE_RESERVED || t2==MB_TYPE_RESERVED)
  80042015f1:	83 7d fc 02          	cmpl   $0x2,-0x4(%rbp)
  80042015f5:	74 06                	je     80042015fd <restrictive_type+0x40>
  80042015f7:	83 7d f8 02          	cmpl   $0x2,-0x8(%rbp)
  80042015fb:	75 07                	jne    8004201604 <restrictive_type+0x47>
    return MB_TYPE_RESERVED;
  80042015fd:	b8 02 00 00 00       	mov    $0x2,%eax
  8004201602:	eb 18                	jmp    800420161c <restrictive_type+0x5f>
  else if(t1==MB_TYPE_ACPI_RECLM || t2==MB_TYPE_ACPI_RECLM)
  8004201604:	83 7d fc 03          	cmpl   $0x3,-0x4(%rbp)
  8004201608:	74 06                	je     8004201610 <restrictive_type+0x53>
  800420160a:	83 7d f8 03          	cmpl   $0x3,-0x8(%rbp)
  800420160e:	75 07                	jne    8004201617 <restrictive_type+0x5a>
    return MB_TYPE_ACPI_RECLM;
  8004201610:	b8 03 00 00 00       	mov    $0x3,%eax
  8004201615:	eb 05                	jmp    800420161c <restrictive_type+0x5f>

  return MB_TYPE_USABLE;
  8004201617:	b8 01 00 00 00       	mov    $0x1,%eax
}
  800420161c:	c9                   	leaveq 
  800420161d:	c3                   	retq   

000000800420161e <nvram_read>:
// Detect machine's physical memory setup.
// --------------------------------------------------------------

static int
nvram_read(int r)
{
  800420161e:	55                   	push   %rbp
  800420161f:	48 89 e5             	mov    %rsp,%rbp
  8004201622:	53                   	push   %rbx
  8004201623:	48 83 ec 18          	sub    $0x18,%rsp
  8004201627:	89 7d ec             	mov    %edi,-0x14(%rbp)
    return mc146818_read(r) | (mc146818_read(r + 1) << 8);
  800420162a:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420162d:	89 c7                	mov    %eax,%edi
  800420162f:	48 b8 6e 63 20 04 80 	movabs $0x800420636e,%rax
  8004201636:	00 00 00 
  8004201639:	ff d0                	callq  *%rax
  800420163b:	89 c3                	mov    %eax,%ebx
  800420163d:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8004201640:	83 c0 01             	add    $0x1,%eax
  8004201643:	89 c7                	mov    %eax,%edi
  8004201645:	48 b8 6e 63 20 04 80 	movabs $0x800420636e,%rax
  800420164c:	00 00 00 
  800420164f:	ff d0                	callq  *%rax
  8004201651:	c1 e0 08             	shl    $0x8,%eax
  8004201654:	09 d8                	or     %ebx,%eax
}
  8004201656:	48 83 c4 18          	add    $0x18,%rsp
  800420165a:	5b                   	pop    %rbx
  800420165b:	5d                   	pop    %rbp
  800420165c:	c3                   	retq   

000000800420165d <multiboot_read>:

static void
multiboot_read(multiboot_info_t* mbinfo, size_t* basemem, size_t* extmem) {
  800420165d:	55                   	push   %rbp
  800420165e:	48 89 e5             	mov    %rsp,%rbp
  8004201661:	41 54                	push   %r12
  8004201663:	53                   	push   %rbx
  8004201664:	48 81 ec b0 00 00 00 	sub    $0xb0,%rsp
  800420166b:	48 89 bd 58 ff ff ff 	mov    %rdi,-0xa8(%rbp)
  8004201672:	48 89 b5 50 ff ff ff 	mov    %rsi,-0xb0(%rbp)
  8004201679:	48 89 95 48 ff ff ff 	mov    %rdx,-0xb8(%rbp)
  8004201680:	48 89 e0             	mov    %rsp,%rax
  8004201683:	49 89 c4             	mov    %rax,%r12
    int i;

    memory_map_t* mmap_base = (memory_map_t*)(uintptr_t)mbinfo->mmap_addr;
  8004201686:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  800420168d:	8b 40 30             	mov    0x30(%rax),%eax
  8004201690:	89 c0                	mov    %eax,%eax
  8004201692:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
    memory_map_t* mmap_list[mbinfo->mmap_length/ (sizeof(memory_map_t))];
  8004201696:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  800420169d:	8b 40 2c             	mov    0x2c(%rax),%eax
  80042016a0:	ba ab aa aa aa       	mov    $0xaaaaaaab,%edx
  80042016a5:	f7 e2                	mul    %edx
  80042016a7:	89 d0                	mov    %edx,%eax
  80042016a9:	c1 e8 04             	shr    $0x4,%eax
  80042016ac:	89 c0                	mov    %eax,%eax
  80042016ae:	48 89 c2             	mov    %rax,%rdx
  80042016b1:	48 83 ea 01          	sub    $0x1,%rdx
  80042016b5:	48 89 55 d0          	mov    %rdx,-0x30(%rbp)
  80042016b9:	49 89 c0             	mov    %rax,%r8
  80042016bc:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  80042016c2:	48 89 c1             	mov    %rax,%rcx
  80042016c5:	bb 00 00 00 00       	mov    $0x0,%ebx
  80042016ca:	48 c1 e0 03          	shl    $0x3,%rax
  80042016ce:	48 8d 50 07          	lea    0x7(%rax),%rdx
  80042016d2:	b8 10 00 00 00       	mov    $0x10,%eax
  80042016d7:	48 83 e8 01          	sub    $0x1,%rax
  80042016db:	48 01 d0             	add    %rdx,%rax
  80042016de:	bb 10 00 00 00       	mov    $0x10,%ebx
  80042016e3:	ba 00 00 00 00       	mov    $0x0,%edx
  80042016e8:	48 f7 f3             	div    %rbx
  80042016eb:	48 6b c0 10          	imul   $0x10,%rax,%rax
  80042016ef:	48 29 c4             	sub    %rax,%rsp
  80042016f2:	48 89 e0             	mov    %rsp,%rax
  80042016f5:	48 83 c0 07          	add    $0x7,%rax
  80042016f9:	48 c1 e8 03          	shr    $0x3,%rax
  80042016fd:	48 c1 e0 03          	shl    $0x3,%rax
  8004201701:	48 89 45 c8          	mov    %rax,-0x38(%rbp)

    cprintf("\ne820 MEMORY MAP\n");
  8004201705:	48 bf f3 e6 20 04 80 	movabs $0x800420e6f3,%rdi
  800420170c:	00 00 00 
  800420170f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201714:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  800420171b:	00 00 00 
  800420171e:	ff d2                	callq  *%rdx
    for(i = 0; i < (mbinfo->mmap_length / (sizeof(memory_map_t))); i++) {
  8004201720:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%rbp)
  8004201727:	e9 6c 01 00 00       	jmpq   8004201898 <multiboot_read+0x23b>
        memory_map_t* mmap = &mmap_base[i];
  800420172c:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420172f:	48 63 d0             	movslq %eax,%rdx
  8004201732:	48 89 d0             	mov    %rdx,%rax
  8004201735:	48 01 c0             	add    %rax,%rax
  8004201738:	48 01 d0             	add    %rdx,%rax
  800420173b:	48 c1 e0 03          	shl    $0x3,%rax
  800420173f:	48 89 c2             	mov    %rax,%rdx
  8004201742:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004201746:	48 01 d0             	add    %rdx,%rax
  8004201749:	48 89 45 c0          	mov    %rax,-0x40(%rbp)

        uint64_t addr = APPEND_HILO(mmap->base_addr_high, mmap->base_addr_low);
  800420174d:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201751:	8b 40 08             	mov    0x8(%rax),%eax
  8004201754:	89 c0                	mov    %eax,%eax
  8004201756:	48 c1 e0 20          	shl    $0x20,%rax
  800420175a:	48 89 c2             	mov    %rax,%rdx
  800420175d:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201761:	8b 40 04             	mov    0x4(%rax),%eax
  8004201764:	89 c0                	mov    %eax,%eax
  8004201766:	48 01 d0             	add    %rdx,%rax
  8004201769:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
        uint64_t len = APPEND_HILO(mmap->length_high, mmap->length_low);
  800420176d:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201771:	8b 40 10             	mov    0x10(%rax),%eax
  8004201774:	89 c0                	mov    %eax,%eax
  8004201776:	48 c1 e0 20          	shl    $0x20,%rax
  800420177a:	48 89 c2             	mov    %rax,%rdx
  800420177d:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201781:	8b 40 0c             	mov    0xc(%rax),%eax
  8004201784:	89 c0                	mov    %eax,%eax
  8004201786:	48 01 d0             	add    %rdx,%rax
  8004201789:	48 89 45 b0          	mov    %rax,-0x50(%rbp)

        cprintf("size: %d, address: 0x%016x, length: 0x%016x, type: %x\n", mmap->size,
  800420178d:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201791:	8b 70 14             	mov    0x14(%rax),%esi
  8004201794:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201798:	8b 00                	mov    (%rax),%eax
  800420179a:	48 8b 4d b0          	mov    -0x50(%rbp),%rcx
  800420179e:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  80042017a2:	41 89 f0             	mov    %esi,%r8d
  80042017a5:	89 c6                	mov    %eax,%esi
  80042017a7:	48 bf 08 e7 20 04 80 	movabs $0x800420e708,%rdi
  80042017ae:	00 00 00 
  80042017b1:	b8 00 00 00 00       	mov    $0x0,%eax
  80042017b6:	49 b9 77 64 20 04 80 	movabs $0x8004206477,%r9
  80042017bd:	00 00 00 
  80042017c0:	41 ff d1             	callq  *%r9
                addr, len, mmap->type);

        if(mmap->type > 5 || mmap->type < 1)
  80042017c3:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042017c7:	8b 40 14             	mov    0x14(%rax),%eax
  80042017ca:	83 f8 05             	cmp    $0x5,%eax
  80042017cd:	77 0b                	ja     80042017da <multiboot_read+0x17d>
  80042017cf:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042017d3:	8b 40 14             	mov    0x14(%rax),%eax
  80042017d6:	85 c0                	test   %eax,%eax
  80042017d8:	75 0b                	jne    80042017e5 <multiboot_read+0x188>
            mmap->type = MB_TYPE_RESERVED;
  80042017da:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042017de:	c7 40 14 02 00 00 00 	movl   $0x2,0x14(%rax)

        //Insert into the sorted list
        int j = 0;
  80042017e5:	c7 45 e8 00 00 00 00 	movl   $0x0,-0x18(%rbp)
        for(;j<i;j++) {
  80042017ec:	e9 85 00 00 00       	jmpq   8004201876 <multiboot_read+0x219>
            memory_map_t* this = mmap_list[j];
  80042017f1:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042017f5:	8b 55 e8             	mov    -0x18(%rbp),%edx
  80042017f8:	48 63 d2             	movslq %edx,%rdx
  80042017fb:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  80042017ff:	48 89 45 a8          	mov    %rax,-0x58(%rbp)
            uint64_t this_addr = APPEND_HILO(this->base_addr_high, this->base_addr_low);
  8004201803:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004201807:	8b 40 08             	mov    0x8(%rax),%eax
  800420180a:	89 c0                	mov    %eax,%eax
  800420180c:	48 c1 e0 20          	shl    $0x20,%rax
  8004201810:	48 89 c2             	mov    %rax,%rdx
  8004201813:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004201817:	8b 40 04             	mov    0x4(%rax),%eax
  800420181a:	89 c0                	mov    %eax,%eax
  800420181c:	48 01 d0             	add    %rdx,%rax
  800420181f:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
            if(this_addr > addr) {
  8004201823:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  8004201827:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  800420182b:	76 45                	jbe    8004201872 <multiboot_read+0x215>
                int last = i+1;
  800420182d:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8004201830:	83 c0 01             	add    $0x1,%eax
  8004201833:	89 45 e4             	mov    %eax,-0x1c(%rbp)
                while(last != j) {
  8004201836:	eb 30                	jmp    8004201868 <multiboot_read+0x20b>
                    *(mmap_list + last) = *(mmap_list + last - 1);
  8004201838:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420183c:	8b 55 e4             	mov    -0x1c(%rbp),%edx
  800420183f:	48 63 d2             	movslq %edx,%rdx
  8004201842:	48 c1 e2 03          	shl    $0x3,%rdx
  8004201846:	48 01 c2             	add    %rax,%rdx
  8004201849:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420184d:	8b 4d e4             	mov    -0x1c(%rbp),%ecx
  8004201850:	48 63 c9             	movslq %ecx,%rcx
  8004201853:	48 c1 e1 03          	shl    $0x3,%rcx
  8004201857:	48 83 e9 08          	sub    $0x8,%rcx
  800420185b:	48 01 c8             	add    %rcx,%rax
  800420185e:	48 8b 00             	mov    (%rax),%rax
  8004201861:	48 89 02             	mov    %rax,(%rdx)
                    last--;
  8004201864:	83 6d e4 01          	subl   $0x1,-0x1c(%rbp)
        for(;j<i;j++) {
            memory_map_t* this = mmap_list[j];
            uint64_t this_addr = APPEND_HILO(this->base_addr_high, this->base_addr_low);
            if(this_addr > addr) {
                int last = i+1;
                while(last != j) {
  8004201868:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  800420186b:	3b 45 e8             	cmp    -0x18(%rbp),%eax
  800420186e:	75 c8                	jne    8004201838 <multiboot_read+0x1db>
                    *(mmap_list + last) = *(mmap_list + last - 1);
                    last--;
                }
                break;
  8004201870:	eb 10                	jmp    8004201882 <multiboot_read+0x225>
        if(mmap->type > 5 || mmap->type < 1)
            mmap->type = MB_TYPE_RESERVED;

        //Insert into the sorted list
        int j = 0;
        for(;j<i;j++) {
  8004201872:	83 45 e8 01          	addl   $0x1,-0x18(%rbp)
  8004201876:	8b 45 e8             	mov    -0x18(%rbp),%eax
  8004201879:	3b 45 ec             	cmp    -0x14(%rbp),%eax
  800420187c:	0f 8c 6f ff ff ff    	jl     80042017f1 <multiboot_read+0x194>
                    last--;
                }
                break;
            }
        }
        mmap_list[j] = mmap;
  8004201882:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004201886:	8b 55 e8             	mov    -0x18(%rbp),%edx
  8004201889:	48 63 d2             	movslq %edx,%rdx
  800420188c:	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
  8004201890:	48 89 0c d0          	mov    %rcx,(%rax,%rdx,8)

    memory_map_t* mmap_base = (memory_map_t*)(uintptr_t)mbinfo->mmap_addr;
    memory_map_t* mmap_list[mbinfo->mmap_length/ (sizeof(memory_map_t))];

    cprintf("\ne820 MEMORY MAP\n");
    for(i = 0; i < (mbinfo->mmap_length / (sizeof(memory_map_t))); i++) {
  8004201894:	83 45 ec 01          	addl   $0x1,-0x14(%rbp)
  8004201898:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420189b:	48 63 c8             	movslq %eax,%rcx
  800420189e:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  80042018a5:	8b 40 2c             	mov    0x2c(%rax),%eax
  80042018a8:	ba ab aa aa aa       	mov    $0xaaaaaaab,%edx
  80042018ad:	f7 e2                	mul    %edx
  80042018af:	89 d0                	mov    %edx,%eax
  80042018b1:	c1 e8 04             	shr    $0x4,%eax
  80042018b4:	89 c0                	mov    %eax,%eax
  80042018b6:	48 39 c1             	cmp    %rax,%rcx
  80042018b9:	0f 82 6d fe ff ff    	jb     800420172c <multiboot_read+0xcf>
                break;
            }
        }
        mmap_list[j] = mmap;
    }
    cprintf("\n");
  80042018bf:	48 bf 3f e7 20 04 80 	movabs $0x800420e73f,%rdi
  80042018c6:	00 00 00 
  80042018c9:	b8 00 00 00 00       	mov    $0x0,%eax
  80042018ce:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  80042018d5:	00 00 00 
  80042018d8:	ff d2                	callq  *%rdx

    // Sanitize the list
    for(i=1;i < (mbinfo->mmap_length / (sizeof(memory_map_t))); i++) {
  80042018da:	c7 45 ec 01 00 00 00 	movl   $0x1,-0x14(%rbp)
  80042018e1:	e9 93 01 00 00       	jmpq   8004201a79 <multiboot_read+0x41c>
        memory_map_t* prev = mmap_list[i-1];
  80042018e6:	8b 45 ec             	mov    -0x14(%rbp),%eax
  80042018e9:	8d 50 ff             	lea    -0x1(%rax),%edx
  80042018ec:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042018f0:	48 63 d2             	movslq %edx,%rdx
  80042018f3:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  80042018f7:	48 89 45 98          	mov    %rax,-0x68(%rbp)
        memory_map_t* this = mmap_list[i];
  80042018fb:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042018ff:	8b 55 ec             	mov    -0x14(%rbp),%edx
  8004201902:	48 63 d2             	movslq %edx,%rdx
  8004201905:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  8004201909:	48 89 45 90          	mov    %rax,-0x70(%rbp)

        uint64_t this_addr = APPEND_HILO(this->base_addr_high, this->base_addr_low);
  800420190d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004201911:	8b 40 08             	mov    0x8(%rax),%eax
  8004201914:	89 c0                	mov    %eax,%eax
  8004201916:	48 c1 e0 20          	shl    $0x20,%rax
  800420191a:	48 89 c2             	mov    %rax,%rdx
  800420191d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004201921:	8b 40 04             	mov    0x4(%rax),%eax
  8004201924:	89 c0                	mov    %eax,%eax
  8004201926:	48 01 d0             	add    %rdx,%rax
  8004201929:	48 89 45 88          	mov    %rax,-0x78(%rbp)
        uint64_t prev_addr = APPEND_HILO(prev->base_addr_high, prev->base_addr_low);
  800420192d:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004201931:	8b 40 08             	mov    0x8(%rax),%eax
  8004201934:	89 c0                	mov    %eax,%eax
  8004201936:	48 c1 e0 20          	shl    $0x20,%rax
  800420193a:	48 89 c2             	mov    %rax,%rdx
  800420193d:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004201941:	8b 40 04             	mov    0x4(%rax),%eax
  8004201944:	89 c0                	mov    %eax,%eax
  8004201946:	48 01 d0             	add    %rdx,%rax
  8004201949:	48 89 45 80          	mov    %rax,-0x80(%rbp)
        uint64_t prev_length = APPEND_HILO(prev->length_high, prev->length_low);
  800420194d:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004201951:	8b 40 10             	mov    0x10(%rax),%eax
  8004201954:	89 c0                	mov    %eax,%eax
  8004201956:	48 c1 e0 20          	shl    $0x20,%rax
  800420195a:	48 89 c2             	mov    %rax,%rdx
  800420195d:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004201961:	8b 40 0c             	mov    0xc(%rax),%eax
  8004201964:	89 c0                	mov    %eax,%eax
  8004201966:	48 01 d0             	add    %rdx,%rax
  8004201969:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
        uint64_t this_length = APPEND_HILO(this->length_high, this->length_low);
  8004201970:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004201974:	8b 40 10             	mov    0x10(%rax),%eax
  8004201977:	89 c0                	mov    %eax,%eax
  8004201979:	48 c1 e0 20          	shl    $0x20,%rax
  800420197d:	48 89 c2             	mov    %rax,%rdx
  8004201980:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004201984:	8b 40 0c             	mov    0xc(%rax),%eax
  8004201987:	89 c0                	mov    %eax,%eax
  8004201989:	48 01 d0             	add    %rdx,%rax
  800420198c:	48 89 85 70 ff ff ff 	mov    %rax,-0x90(%rbp)

        // Merge adjacent regions with same type
        if(prev_addr + prev_length == this_addr && prev->type == this->type) {
  8004201993:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420199a:	48 8b 55 80          	mov    -0x80(%rbp),%rdx
  800420199e:	48 01 d0             	add    %rdx,%rax
  80042019a1:	48 3b 45 88          	cmp    -0x78(%rbp),%rax
  80042019a5:	75 7c                	jne    8004201a23 <multiboot_read+0x3c6>
  80042019a7:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  80042019ab:	8b 50 14             	mov    0x14(%rax),%edx
  80042019ae:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  80042019b2:	8b 40 14             	mov    0x14(%rax),%eax
  80042019b5:	39 c2                	cmp    %eax,%edx
  80042019b7:	75 6a                	jne    8004201a23 <multiboot_read+0x3c6>
            this->length_low = (uint32_t)prev_length + this_length;
  80042019b9:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  80042019c0:	89 c2                	mov    %eax,%edx
  80042019c2:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  80042019c9:	01 c2                	add    %eax,%edx
  80042019cb:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  80042019cf:	89 50 0c             	mov    %edx,0xc(%rax)
            this->length_high = (uint32_t)((prev_length + this_length)>>32);
  80042019d2:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  80042019d9:	48 8b 95 78 ff ff ff 	mov    -0x88(%rbp),%rdx
  80042019e0:	48 01 d0             	add    %rdx,%rax
  80042019e3:	48 c1 e8 20          	shr    $0x20,%rax
  80042019e7:	89 c2                	mov    %eax,%edx
  80042019e9:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  80042019ed:	89 50 10             	mov    %edx,0x10(%rax)
            this->base_addr_low = prev->base_addr_low;
  80042019f0:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  80042019f4:	8b 50 04             	mov    0x4(%rax),%edx
  80042019f7:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  80042019fb:	89 50 04             	mov    %edx,0x4(%rax)
            this->base_addr_high = prev->base_addr_high;
  80042019fe:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004201a02:	8b 50 08             	mov    0x8(%rax),%edx
  8004201a05:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004201a09:	89 50 08             	mov    %edx,0x8(%rax)
            mmap_list[i-1] = NULL;
  8004201a0c:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8004201a0f:	8d 50 ff             	lea    -0x1(%rax),%edx
  8004201a12:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004201a16:	48 63 d2             	movslq %edx,%rdx
  8004201a19:	48 c7 04 d0 00 00 00 	movq   $0x0,(%rax,%rdx,8)
  8004201a20:	00 
  8004201a21:	eb 52                	jmp    8004201a75 <multiboot_read+0x418>
        } else if(prev_addr + prev_length > this_addr) {
  8004201a23:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  8004201a2a:	48 8b 55 80          	mov    -0x80(%rbp),%rdx
  8004201a2e:	48 01 d0             	add    %rdx,%rax
  8004201a31:	48 3b 45 88          	cmp    -0x78(%rbp),%rax
  8004201a35:	76 3e                	jbe    8004201a75 <multiboot_read+0x418>
            //Overlapping regions
            uint32_t type = restrictive_type(prev->type, this->type);
  8004201a37:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004201a3b:	8b 50 14             	mov    0x14(%rax),%edx
  8004201a3e:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004201a42:	8b 40 14             	mov    0x14(%rax),%eax
  8004201a45:	89 d6                	mov    %edx,%esi
  8004201a47:	89 c7                	mov    %eax,%edi
  8004201a49:	48 b8 bd 15 20 04 80 	movabs $0x80042015bd,%rax
  8004201a50:	00 00 00 
  8004201a53:	ff d0                	callq  *%rax
  8004201a55:	89 85 6c ff ff ff    	mov    %eax,-0x94(%rbp)
            prev->type = type;
  8004201a5b:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004201a5f:	8b 95 6c ff ff ff    	mov    -0x94(%rbp),%edx
  8004201a65:	89 50 14             	mov    %edx,0x14(%rax)
            this->type = type;
  8004201a68:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004201a6c:	8b 95 6c ff ff ff    	mov    -0x94(%rbp),%edx
  8004201a72:	89 50 14             	mov    %edx,0x14(%rax)
        mmap_list[j] = mmap;
    }
    cprintf("\n");

    // Sanitize the list
    for(i=1;i < (mbinfo->mmap_length / (sizeof(memory_map_t))); i++) {
  8004201a75:	83 45 ec 01          	addl   $0x1,-0x14(%rbp)
  8004201a79:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8004201a7c:	48 63 c8             	movslq %eax,%rcx
  8004201a7f:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  8004201a86:	8b 40 2c             	mov    0x2c(%rax),%eax
  8004201a89:	ba ab aa aa aa       	mov    $0xaaaaaaab,%edx
  8004201a8e:	f7 e2                	mul    %edx
  8004201a90:	89 d0                	mov    %edx,%eax
  8004201a92:	c1 e8 04             	shr    $0x4,%eax
  8004201a95:	89 c0                	mov    %eax,%eax
  8004201a97:	48 39 c1             	cmp    %rax,%rcx
  8004201a9a:	0f 82 46 fe ff ff    	jb     80042018e6 <multiboot_read+0x289>
            prev->type = type;
            this->type = type;
        }
    }

    for(i=0;i < (mbinfo->mmap_length / (sizeof(memory_map_t))); i++) {
  8004201aa0:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%rbp)
  8004201aa7:	e9 dc 00 00 00       	jmpq   8004201b88 <multiboot_read+0x52b>
        memory_map_t* mmap = mmap_list[i];
  8004201aac:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004201ab0:	8b 55 ec             	mov    -0x14(%rbp),%edx
  8004201ab3:	48 63 d2             	movslq %edx,%rdx
  8004201ab6:	48 8b 04 d0          	mov    (%rax,%rdx,8),%rax
  8004201aba:	48 89 85 60 ff ff ff 	mov    %rax,-0xa0(%rbp)
        if(mmap) {
  8004201ac1:	48 83 bd 60 ff ff ff 	cmpq   $0x0,-0xa0(%rbp)
  8004201ac8:	00 
  8004201ac9:	0f 84 b5 00 00 00    	je     8004201b84 <multiboot_read+0x527>
            if(mmap->type == MB_TYPE_USABLE || mmap->type == MB_TYPE_ACPI_RECLM) {
  8004201acf:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201ad6:	8b 40 14             	mov    0x14(%rax),%eax
  8004201ad9:	83 f8 01             	cmp    $0x1,%eax
  8004201adc:	74 13                	je     8004201af1 <multiboot_read+0x494>
  8004201ade:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201ae5:	8b 40 14             	mov    0x14(%rax),%eax
  8004201ae8:	83 f8 03             	cmp    $0x3,%eax
  8004201aeb:	0f 85 93 00 00 00    	jne    8004201b84 <multiboot_read+0x527>
                if(mmap->base_addr_low < 0x100000 && mmap->base_addr_high == 0)
  8004201af1:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201af8:	8b 40 04             	mov    0x4(%rax),%eax
  8004201afb:	3d ff ff 0f 00       	cmp    $0xfffff,%eax
  8004201b00:	77 49                	ja     8004201b4b <multiboot_read+0x4ee>
  8004201b02:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201b09:	8b 40 08             	mov    0x8(%rax),%eax
  8004201b0c:	85 c0                	test   %eax,%eax
  8004201b0e:	75 3b                	jne    8004201b4b <multiboot_read+0x4ee>
                    *basemem += APPEND_HILO(mmap->length_high, mmap->length_low);
  8004201b10:	48 8b 85 50 ff ff ff 	mov    -0xb0(%rbp),%rax
  8004201b17:	48 8b 10             	mov    (%rax),%rdx
  8004201b1a:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201b21:	8b 40 10             	mov    0x10(%rax),%eax
  8004201b24:	89 c0                	mov    %eax,%eax
  8004201b26:	48 c1 e0 20          	shl    $0x20,%rax
  8004201b2a:	48 89 c1             	mov    %rax,%rcx
  8004201b2d:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201b34:	8b 40 0c             	mov    0xc(%rax),%eax
  8004201b37:	89 c0                	mov    %eax,%eax
  8004201b39:	48 01 c8             	add    %rcx,%rax
  8004201b3c:	48 01 c2             	add    %rax,%rdx
  8004201b3f:	48 8b 85 50 ff ff ff 	mov    -0xb0(%rbp),%rax
  8004201b46:	48 89 10             	mov    %rdx,(%rax)
  8004201b49:	eb 39                	jmp    8004201b84 <multiboot_read+0x527>
                else
                    *extmem += APPEND_HILO(mmap->length_high, mmap->length_low);
  8004201b4b:	48 8b 85 48 ff ff ff 	mov    -0xb8(%rbp),%rax
  8004201b52:	48 8b 10             	mov    (%rax),%rdx
  8004201b55:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201b5c:	8b 40 10             	mov    0x10(%rax),%eax
  8004201b5f:	89 c0                	mov    %eax,%eax
  8004201b61:	48 c1 e0 20          	shl    $0x20,%rax
  8004201b65:	48 89 c1             	mov    %rax,%rcx
  8004201b68:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004201b6f:	8b 40 0c             	mov    0xc(%rax),%eax
  8004201b72:	89 c0                	mov    %eax,%eax
  8004201b74:	48 01 c8             	add    %rcx,%rax
  8004201b77:	48 01 c2             	add    %rax,%rdx
  8004201b7a:	48 8b 85 48 ff ff ff 	mov    -0xb8(%rbp),%rax
  8004201b81:	48 89 10             	mov    %rdx,(%rax)
            prev->type = type;
            this->type = type;
        }
    }

    for(i=0;i < (mbinfo->mmap_length / (sizeof(memory_map_t))); i++) {
  8004201b84:	83 45 ec 01          	addl   $0x1,-0x14(%rbp)
  8004201b88:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8004201b8b:	48 63 c8             	movslq %eax,%rcx
  8004201b8e:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  8004201b95:	8b 40 2c             	mov    0x2c(%rax),%eax
  8004201b98:	ba ab aa aa aa       	mov    $0xaaaaaaab,%edx
  8004201b9d:	f7 e2                	mul    %edx
  8004201b9f:	89 d0                	mov    %edx,%eax
  8004201ba1:	c1 e8 04             	shr    $0x4,%eax
  8004201ba4:	89 c0                	mov    %eax,%eax
  8004201ba6:	48 39 c1             	cmp    %rax,%rcx
  8004201ba9:	0f 82 fd fe ff ff    	jb     8004201aac <multiboot_read+0x44f>
  8004201baf:	4c 89 e4             	mov    %r12,%rsp
                else
                    *extmem += APPEND_HILO(mmap->length_high, mmap->length_low);
            }
        }
    }
}
  8004201bb2:	48 8d 65 f0          	lea    -0x10(%rbp),%rsp
  8004201bb6:	5b                   	pop    %rbx
  8004201bb7:	41 5c                	pop    %r12
  8004201bb9:	5d                   	pop    %rbp
  8004201bba:	c3                   	retq   

0000008004201bbb <i386_detect_memory>:

static void
i386_detect_memory(void)
{
  8004201bbb:	55                   	push   %rbp
  8004201bbc:	48 89 e5             	mov    %rsp,%rbp
  8004201bbf:	48 83 ec 50          	sub    $0x50,%rsp
    size_t npages_extmem;
    size_t basemem = 0;
  8004201bc3:	48 c7 45 c0 00 00 00 	movq   $0x0,-0x40(%rbp)
  8004201bca:	00 
    size_t extmem = 0;
  8004201bcb:	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
  8004201bd2:	00 

    // Check if the bootloader passed us a multiboot structure
    extern char multiboot_info[];
    uintptr_t* mbp = (uintptr_t*)multiboot_info;
  8004201bd3:	48 b8 00 70 10 00 00 	movabs $0x107000,%rax
  8004201bda:	00 00 00 
  8004201bdd:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
    multiboot_info_t * mbinfo = (multiboot_info_t*)*mbp;
  8004201be1:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004201be5:	48 8b 00             	mov    (%rax),%rax
  8004201be8:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

    if(mbinfo && (mbinfo->flags & MB_FLAG_MMAP)) {
  8004201bec:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004201bf1:	74 2d                	je     8004201c20 <i386_detect_memory+0x65>
  8004201bf3:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004201bf7:	8b 00                	mov    (%rax),%eax
  8004201bf9:	83 e0 40             	and    $0x40,%eax
  8004201bfc:	85 c0                	test   %eax,%eax
  8004201bfe:	74 20                	je     8004201c20 <i386_detect_memory+0x65>
        multiboot_read(mbinfo, &basemem, &extmem);
  8004201c00:	48 8d 55 b8          	lea    -0x48(%rbp),%rdx
  8004201c04:	48 8d 4d c0          	lea    -0x40(%rbp),%rcx
  8004201c08:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004201c0c:	48 89 ce             	mov    %rcx,%rsi
  8004201c0f:	48 89 c7             	mov    %rax,%rdi
  8004201c12:	48 b8 5d 16 20 04 80 	movabs $0x800420165d,%rax
  8004201c19:	00 00 00 
  8004201c1c:	ff d0                	callq  *%rax
  8004201c1e:	eb 34                	jmp    8004201c54 <i386_detect_memory+0x99>
    } else {
        basemem = (nvram_read(NVRAM_BASELO) * 1024);
  8004201c20:	bf 15 00 00 00       	mov    $0x15,%edi
  8004201c25:	48 b8 1e 16 20 04 80 	movabs $0x800420161e,%rax
  8004201c2c:	00 00 00 
  8004201c2f:	ff d0                	callq  *%rax
  8004201c31:	c1 e0 0a             	shl    $0xa,%eax
  8004201c34:	48 98                	cltq   
  8004201c36:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
        extmem = (nvram_read(NVRAM_EXTLO) * 1024);
  8004201c3a:	bf 17 00 00 00       	mov    $0x17,%edi
  8004201c3f:	48 b8 1e 16 20 04 80 	movabs $0x800420161e,%rax
  8004201c46:	00 00 00 
  8004201c49:	ff d0                	callq  *%rax
  8004201c4b:	c1 e0 0a             	shl    $0xa,%eax
  8004201c4e:	48 98                	cltq   
  8004201c50:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
    }

    assert(basemem);
  8004201c54:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201c58:	48 85 c0             	test   %rax,%rax
  8004201c5b:	75 35                	jne    8004201c92 <i386_detect_memory+0xd7>
  8004201c5d:	48 b9 41 e7 20 04 80 	movabs $0x800420e741,%rcx
  8004201c64:	00 00 00 
  8004201c67:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004201c6e:	00 00 00 
  8004201c71:	be 84 00 00 00       	mov    $0x84,%esi
  8004201c76:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004201c7d:	00 00 00 
  8004201c80:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201c85:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004201c8c:	00 00 00 
  8004201c8f:	41 ff d0             	callq  *%r8

    npages_basemem = basemem / PGSIZE;
  8004201c92:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004201c96:	48 c1 e8 0c          	shr    $0xc,%rax
  8004201c9a:	48 89 c2             	mov    %rax,%rdx
  8004201c9d:	48 b8 d0 28 22 04 80 	movabs $0x80042228d0,%rax
  8004201ca4:	00 00 00 
  8004201ca7:	48 89 10             	mov    %rdx,(%rax)
    npages_extmem = extmem / PGSIZE;
  8004201caa:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004201cae:	48 c1 e8 0c          	shr    $0xc,%rax
  8004201cb2:	48 89 45 f8          	mov    %rax,-0x8(%rbp)

    if(nvram_read(NVRAM_EXTLO) == 0xffff) {
  8004201cb6:	bf 17 00 00 00       	mov    $0x17,%edi
  8004201cbb:	48 b8 1e 16 20 04 80 	movabs $0x800420161e,%rax
  8004201cc2:	00 00 00 
  8004201cc5:	ff d0                	callq  *%rax
  8004201cc7:	3d ff ff 00 00       	cmp    $0xffff,%eax
  8004201ccc:	75 2c                	jne    8004201cfa <i386_detect_memory+0x13f>
        // EXTMEM > 16M in blocks of 64k
        size_t pextmem = nvram_read(NVRAM_EXTGT16LO) * (64 * 1024);
  8004201cce:	bf 34 00 00 00       	mov    $0x34,%edi
  8004201cd3:	48 b8 1e 16 20 04 80 	movabs $0x800420161e,%rax
  8004201cda:	00 00 00 
  8004201cdd:	ff d0                	callq  *%rax
  8004201cdf:	c1 e0 10             	shl    $0x10,%eax
  8004201ce2:	48 98                	cltq   
  8004201ce4:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
        npages_extmem = ((16 * 1024 * 1024) + pextmem - (1 * 1024 * 1024)) / PGSIZE;
  8004201ce8:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004201cec:	48 05 00 00 f0 00    	add    $0xf00000,%rax
  8004201cf2:	48 c1 e8 0c          	shr    $0xc,%rax
  8004201cf6:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    }

    // Calculate the number of physical pages available in both base
    // and extended memory.
    if (npages_extmem)
  8004201cfa:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004201cff:	74 1a                	je     8004201d1b <i386_detect_memory+0x160>
        npages = (EXTPHYSMEM / PGSIZE) + npages_extmem;
  8004201d01:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004201d05:	48 8d 90 00 01 00 00 	lea    0x100(%rax),%rdx
  8004201d0c:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004201d13:	00 00 00 
  8004201d16:	48 89 10             	mov    %rdx,(%rax)
  8004201d19:	eb 1a                	jmp    8004201d35 <i386_detect_memory+0x17a>
    else
        npages = npages_basemem;
  8004201d1b:	48 b8 d0 28 22 04 80 	movabs $0x80042228d0,%rax
  8004201d22:	00 00 00 
  8004201d25:	48 8b 10             	mov    (%rax),%rdx
  8004201d28:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004201d2f:	00 00 00 
  8004201d32:	48 89 10             	mov    %rdx,(%rax)

    cprintf("Physical memory: %uM available, base = %uK, extended = %uK, npages = %d\n",
  8004201d35:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004201d3c:	00 00 00 
  8004201d3f:	48 8b 30             	mov    (%rax),%rsi
            npages * PGSIZE / (1024 * 1024),
            npages_basemem * PGSIZE / 1024,
            npages_extmem * PGSIZE / 1024,
  8004201d42:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004201d46:	48 c1 e0 0c          	shl    $0xc,%rax
    if (npages_extmem)
        npages = (EXTPHYSMEM / PGSIZE) + npages_extmem;
    else
        npages = npages_basemem;

    cprintf("Physical memory: %uM available, base = %uK, extended = %uK, npages = %d\n",
  8004201d4a:	48 c1 e8 0a          	shr    $0xa,%rax
  8004201d4e:	48 89 c1             	mov    %rax,%rcx
            npages * PGSIZE / (1024 * 1024),
            npages_basemem * PGSIZE / 1024,
  8004201d51:	48 b8 d0 28 22 04 80 	movabs $0x80042228d0,%rax
  8004201d58:	00 00 00 
  8004201d5b:	48 8b 00             	mov    (%rax),%rax
  8004201d5e:	48 c1 e0 0c          	shl    $0xc,%rax
    if (npages_extmem)
        npages = (EXTPHYSMEM / PGSIZE) + npages_extmem;
    else
        npages = npages_basemem;

    cprintf("Physical memory: %uM available, base = %uK, extended = %uK, npages = %d\n",
  8004201d62:	48 c1 e8 0a          	shr    $0xa,%rax
  8004201d66:	48 89 c2             	mov    %rax,%rdx
            npages * PGSIZE / (1024 * 1024),
  8004201d69:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004201d70:	00 00 00 
  8004201d73:	48 8b 00             	mov    (%rax),%rax
  8004201d76:	48 c1 e0 0c          	shl    $0xc,%rax
    if (npages_extmem)
        npages = (EXTPHYSMEM / PGSIZE) + npages_extmem;
    else
        npages = npages_basemem;

    cprintf("Physical memory: %uM available, base = %uK, extended = %uK, npages = %d\n",
  8004201d7a:	48 c1 e8 14          	shr    $0x14,%rax
  8004201d7e:	49 89 f0             	mov    %rsi,%r8
  8004201d81:	48 89 c6             	mov    %rax,%rsi
  8004201d84:	48 bf 70 e7 20 04 80 	movabs $0x800420e770,%rdi
  8004201d8b:	00 00 00 
  8004201d8e:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201d93:	49 b9 77 64 20 04 80 	movabs $0x8004206477,%r9
  8004201d9a:	00 00 00 
  8004201d9d:	41 ff d1             	callq  *%r9
    //JOS 64 pages are limited by the size of both the UPAGES
    //  virtual address space, and the range from KERNBASE to UVPT.
    //
    // NB: qemu seems to have a bug that crashes the host system on 13.10 if you try to
    //     max out memory.
    uint64_t upages_max = (ULIM - UPAGES) / sizeof(struct PageInfo);
  8004201da0:	48 c7 45 d8 00 00 32 	movq   $0x320000,-0x28(%rbp)
  8004201da7:	00 
    uint64_t kern_mem_max = (UVPT - KERNBASE) / PGSIZE;
  8004201da8:	48 c7 45 d0 00 c0 ff 	movq   $0x7ffc000,-0x30(%rbp)
  8004201daf:	07 
    cprintf("Pages limited to %llu by upage address range (%uMB), Pages limited to %llu by remapped phys mem (%uMB)\n",
            upages_max, ((upages_max * PGSIZE) / (1024 * 1024)),
            kern_mem_max, kern_mem_max * PGSIZE / (1024 * 1024));
  8004201db0:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004201db4:	48 c1 e0 0c          	shl    $0xc,%rax
    //
    // NB: qemu seems to have a bug that crashes the host system on 13.10 if you try to
    //     max out memory.
    uint64_t upages_max = (ULIM - UPAGES) / sizeof(struct PageInfo);
    uint64_t kern_mem_max = (UVPT - KERNBASE) / PGSIZE;
    cprintf("Pages limited to %llu by upage address range (%uMB), Pages limited to %llu by remapped phys mem (%uMB)\n",
  8004201db8:	48 c1 e8 14          	shr    $0x14,%rax
  8004201dbc:	48 89 c1             	mov    %rax,%rcx
            upages_max, ((upages_max * PGSIZE) / (1024 * 1024)),
  8004201dbf:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004201dc3:	48 c1 e0 0c          	shl    $0xc,%rax
    //
    // NB: qemu seems to have a bug that crashes the host system on 13.10 if you try to
    //     max out memory.
    uint64_t upages_max = (ULIM - UPAGES) / sizeof(struct PageInfo);
    uint64_t kern_mem_max = (UVPT - KERNBASE) / PGSIZE;
    cprintf("Pages limited to %llu by upage address range (%uMB), Pages limited to %llu by remapped phys mem (%uMB)\n",
  8004201dc7:	48 c1 e8 14          	shr    $0x14,%rax
  8004201dcb:	48 89 c6             	mov    %rax,%rsi
  8004201dce:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  8004201dd2:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004201dd6:	49 89 c8             	mov    %rcx,%r8
  8004201dd9:	48 89 d1             	mov    %rdx,%rcx
  8004201ddc:	48 89 f2             	mov    %rsi,%rdx
  8004201ddf:	48 89 c6             	mov    %rax,%rsi
  8004201de2:	48 bf c0 e7 20 04 80 	movabs $0x800420e7c0,%rdi
  8004201de9:	00 00 00 
  8004201dec:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201df1:	49 b9 77 64 20 04 80 	movabs $0x8004206477,%r9
  8004201df8:	00 00 00 
  8004201dfb:	41 ff d1             	callq  *%r9
            upages_max, ((upages_max * PGSIZE) / (1024 * 1024)),
            kern_mem_max, kern_mem_max * PGSIZE / (1024 * 1024));
    uint64_t max_npages = upages_max < kern_mem_max ? upages_max : kern_mem_max;
  8004201dfe:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004201e02:	48 39 45 d0          	cmp    %rax,-0x30(%rbp)
  8004201e06:	48 0f 46 45 d0       	cmovbe -0x30(%rbp),%rax
  8004201e0b:	48 89 45 c8          	mov    %rax,-0x38(%rbp)

    if(npages > max_npages) {
  8004201e0f:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004201e16:	00 00 00 
  8004201e19:	48 8b 00             	mov    (%rax),%rax
  8004201e1c:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  8004201e20:	76 3a                	jbe    8004201e5c <i386_detect_memory+0x2a1>
        npages = max_npages - 1024;
  8004201e22:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004201e26:	48 8d 90 00 fc ff ff 	lea    -0x400(%rax),%rdx
  8004201e2d:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004201e34:	00 00 00 
  8004201e37:	48 89 10             	mov    %rdx,(%rax)
        cprintf("Using only %uK of the available memory.\n", max_npages);
  8004201e3a:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004201e3e:	48 89 c6             	mov    %rax,%rsi
  8004201e41:	48 bf 28 e8 20 04 80 	movabs $0x800420e828,%rdi
  8004201e48:	00 00 00 
  8004201e4b:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201e50:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004201e57:	00 00 00 
  8004201e5a:	ff d2                	callq  *%rdx
    }
}
  8004201e5c:	c9                   	leaveq 
  8004201e5d:	c3                   	retq   

0000008004201e5e <boot_alloc>:
// before the page_free_list list has been set up.


static void *
boot_alloc(uint32_t n)
{
  8004201e5e:	55                   	push   %rbp
  8004201e5f:	48 89 e5             	mov    %rsp,%rbp
  8004201e62:	48 83 ec 40          	sub    $0x40,%rsp
  8004201e66:	89 7d cc             	mov    %edi,-0x34(%rbp)
    // virtual address of next byte of free memory
    static char *nextfree;
	
    char *result;

    if (!nextfree) {
  8004201e69:	48 b8 e0 28 22 04 80 	movabs $0x80042228e0,%rax
  8004201e70:	00 00 00 
  8004201e73:	48 8b 00             	mov    (%rax),%rax
  8004201e76:	48 85 c0             	test   %rax,%rax
  8004201e79:	75 4b                	jne    8004201ec6 <boot_alloc+0x68>
        extern char end[];
        nextfree = ROUNDUP((char *) end, PGSIZE);
  8004201e7b:	48 c7 45 f8 00 10 00 	movq   $0x1000,-0x8(%rbp)
  8004201e82:	00 
  8004201e83:	48 b8 80 3d 22 04 80 	movabs $0x8004223d80,%rax
  8004201e8a:	00 00 00 
  8004201e8d:	48 8d 50 ff          	lea    -0x1(%rax),%rdx
  8004201e91:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004201e95:	48 01 d0             	add    %rdx,%rax
  8004201e98:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
  8004201e9c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004201ea0:	ba 00 00 00 00       	mov    $0x0,%edx
  8004201ea5:	48 f7 75 f8          	divq   -0x8(%rbp)
  8004201ea9:	48 89 d0             	mov    %rdx,%rax
  8004201eac:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004201eb0:	48 29 c2             	sub    %rax,%rdx
  8004201eb3:	48 89 d0             	mov    %rdx,%rax
  8004201eb6:	48 89 c2             	mov    %rax,%rdx
  8004201eb9:	48 b8 e0 28 22 04 80 	movabs $0x80042228e0,%rax
  8004201ec0:	00 00 00 
  8004201ec3:	48 89 10             	mov    %rdx,(%rax)
    }
    result = nextfree;
  8004201ec6:	48 b8 e0 28 22 04 80 	movabs $0x80042228e0,%rax
  8004201ecd:	00 00 00 
  8004201ed0:	48 8b 00             	mov    (%rax),%rax
  8004201ed3:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

    if (n > 0) {
  8004201ed7:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  8004201edb:	0f 84 b4 00 00 00    	je     8004201f95 <boot_alloc+0x137>
        nextfree = ROUNDUP((char *)(nextfree + n), PGSIZE);
  8004201ee1:	48 c7 45 e0 00 10 00 	movq   $0x1000,-0x20(%rbp)
  8004201ee8:	00 
  8004201ee9:	48 b8 e0 28 22 04 80 	movabs $0x80042228e0,%rax
  8004201ef0:	00 00 00 
  8004201ef3:	48 8b 10             	mov    (%rax),%rdx
  8004201ef6:	8b 45 cc             	mov    -0x34(%rbp),%eax
  8004201ef9:	48 01 d0             	add    %rdx,%rax
  8004201efc:	48 89 c2             	mov    %rax,%rdx
  8004201eff:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004201f03:	48 01 d0             	add    %rdx,%rax
  8004201f06:	48 83 e8 01          	sub    $0x1,%rax
  8004201f0a:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
  8004201f0e:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004201f12:	ba 00 00 00 00       	mov    $0x0,%edx
  8004201f17:	48 f7 75 e0          	divq   -0x20(%rbp)
  8004201f1b:	48 89 d0             	mov    %rdx,%rax
  8004201f1e:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  8004201f22:	48 29 c2             	sub    %rax,%rdx
  8004201f25:	48 89 d0             	mov    %rdx,%rax
  8004201f28:	48 89 c2             	mov    %rax,%rdx
  8004201f2b:	48 b8 e0 28 22 04 80 	movabs $0x80042228e0,%rax
  8004201f32:	00 00 00 
  8004201f35:	48 89 10             	mov    %rdx,(%rax)
        if ((uint64_t) nextfree - KERNBASE >  (npages * PGSIZE)) {
  8004201f38:	48 b8 e0 28 22 04 80 	movabs $0x80042228e0,%rax
  8004201f3f:	00 00 00 
  8004201f42:	48 8b 00             	mov    (%rax),%rax
  8004201f45:	48 89 c2             	mov    %rax,%rdx
  8004201f48:	48 b8 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rax
  8004201f4f:	ff ff ff 
  8004201f52:	48 01 c2             	add    %rax,%rdx
  8004201f55:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004201f5c:	00 00 00 
  8004201f5f:	48 8b 00             	mov    (%rax),%rax
  8004201f62:	48 c1 e0 0c          	shl    $0xc,%rax
  8004201f66:	48 39 c2             	cmp    %rax,%rdx
  8004201f69:	76 2a                	jbe    8004201f95 <boot_alloc+0x137>

	// panic stops the program execution and prints a message.
            panic("boot alloc : out of memory\n");
  8004201f6b:	48 ba 51 e8 20 04 80 	movabs $0x800420e851,%rdx
  8004201f72:	00 00 00 
  8004201f75:	be de 00 00 00       	mov    $0xde,%esi
  8004201f7a:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004201f81:	00 00 00 
  8004201f84:	b8 00 00 00 00       	mov    $0x0,%eax
  8004201f89:	48 b9 14 01 20 04 80 	movabs $0x8004200114,%rcx
  8004201f90:	00 00 00 
  8004201f93:	ff d1                	callq  *%rcx
        }
    }

    return result;
  8004201f95:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  8004201f99:	c9                   	leaveq 
  8004201f9a:	c3                   	retq   

0000008004201f9b <x64_vm_init>:
// will be setup later.
//
// From UTOP to ULIM, the user is allowed to read but not write.
// Above ULIM the user cannot read or write.

void x64_vm_init(void) {
  8004201f9b:	55                   	push   %rbp
  8004201f9c:	48 89 e5             	mov    %rsp,%rbp
  8004201f9f:	48 83 c4 80          	add    $0xffffffffffffff80,%rsp
    uint64_t n;
    uint32_t cr0;
    int r;
    pml4e_t* pml4e;
    struct Env *env;
    i386_detect_memory();
  8004201fa3:	48 b8 bb 1b 20 04 80 	movabs $0x8004201bbb,%rax
  8004201faa:	00 00 00 
  8004201fad:	ff d0                	callq  *%rax
    //////////////////////////////////////////////////////////////////////
    // create initial page directory.
   
    pml4e = boot_alloc(PGSIZE);
  8004201faf:	bf 00 10 00 00       	mov    $0x1000,%edi
  8004201fb4:	48 b8 5e 1e 20 04 80 	movabs $0x8004201e5e,%rax
  8004201fbb:	00 00 00 
  8004201fbe:	ff d0                	callq  *%rax
  8004201fc0:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    memset(pml4e, 0, PGSIZE);
  8004201fc4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004201fc8:	ba 00 10 00 00       	mov    $0x1000,%edx
  8004201fcd:	be 00 00 00 00       	mov    $0x0,%esi
  8004201fd2:	48 89 c7             	mov    %rax,%rdi
  8004201fd5:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  8004201fdc:	00 00 00 
  8004201fdf:	ff d0                	callq  *%rax
    boot_pml4e = pml4e;
  8004201fe1:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004201fe8:	00 00 00 
  8004201feb:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004201fef:	48 89 10             	mov    %rdx,(%rax)
    boot_cr3 = PADDR(pml4e);
  8004201ff2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004201ff6:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
  8004201ffa:	48 b8 ff ff ff 03 80 	movabs $0x8003ffffff,%rax
  8004202001:	00 00 00 
  8004202004:	48 39 45 f0          	cmp    %rax,-0x10(%rbp)
  8004202008:	77 32                	ja     800420203c <x64_vm_init+0xa1>
  800420200a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420200e:	48 89 c1             	mov    %rax,%rcx
  8004202011:	48 ba 70 e8 20 04 80 	movabs $0x800420e870,%rdx
  8004202018:	00 00 00 
  800420201b:	be 00 01 00 00       	mov    $0x100,%esi
  8004202020:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202027:	00 00 00 
  800420202a:	b8 00 00 00 00       	mov    $0x0,%eax
  800420202f:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004202036:	00 00 00 
  8004202039:	41 ff d0             	callq  *%r8
  800420203c:	48 ba 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rdx
  8004202043:	ff ff ff 
  8004202046:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420204a:	48 01 c2             	add    %rax,%rdx
  800420204d:	48 b8 78 2d 22 04 80 	movabs $0x8004222d78,%rax
  8004202054:	00 00 00 
  8004202057:	48 89 10             	mov    %rdx,(%rax)
    // The kernel uses this array to keep track of physical pages: for
    // each physical page, there is a corresponding struct PageInfo in this
    // array.  'npages' is the number of physical pages in memory.
    // Your code goes here:

    uint32_t page_size = ROUNDUP(sizeof(struct PageInfo) * npages,PGSIZE);
  800420205a:	48 c7 45 e8 00 10 00 	movq   $0x1000,-0x18(%rbp)
  8004202061:	00 
  8004202062:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004202069:	00 00 00 
  800420206c:	48 8b 00             	mov    (%rax),%rax
  800420206f:	48 c1 e0 04          	shl    $0x4,%rax
  8004202073:	48 89 c2             	mov    %rax,%rdx
  8004202076:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420207a:	48 01 d0             	add    %rdx,%rax
  800420207d:	48 83 e8 01          	sub    $0x1,%rax
  8004202081:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  8004202085:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004202089:	ba 00 00 00 00       	mov    $0x0,%edx
  800420208e:	48 f7 75 e8          	divq   -0x18(%rbp)
  8004202092:	48 89 d0             	mov    %rdx,%rax
  8004202095:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004202099:	48 29 c2             	sub    %rax,%rdx
  800420209c:	48 89 d0             	mov    %rdx,%rax
  800420209f:	89 45 dc             	mov    %eax,-0x24(%rbp)
    pages=boot_alloc(page_size);
  80042020a2:	8b 45 dc             	mov    -0x24(%rbp),%eax
  80042020a5:	89 c7                	mov    %eax,%edi
  80042020a7:	48 b8 5e 1e 20 04 80 	movabs $0x8004201e5e,%rax
  80042020ae:	00 00 00 
  80042020b1:	ff d0                	callq  *%rax
  80042020b3:	48 ba 90 2d 22 04 80 	movabs $0x8004222d90,%rdx
  80042020ba:	00 00 00 
  80042020bd:	48 89 02             	mov    %rax,(%rdx)
    //////////////////////////////////////////////////////////////////////
    // Now that we've allocated the initPhysical address of boot time page directoryial kernel data structures, we set
    // up the list of free physical pages. Once we've done so, all further
    // memory management will go through the page_* functions. In
    // particular, we can now map memory using boot_map_region or page_insert
    page_init();
  80042020c0:	48 b8 18 24 20 04 80 	movabs $0x8004202418,%rax
  80042020c7:	00 00 00 
  80042020ca:	ff d0                	callq  *%rax
    //    - the new image at UPAGES -- kernel R, us/er R
    //      (ie. perm = PTE_U | PTE_P)
    //    - pages itself -- kernel RW, user NONE
    // Your code goes here:

    boot_map_region(pml4e, UPAGES, page_size, PADDR(pages), PTE_U);
  80042020cc:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  80042020d3:	00 00 00 
  80042020d6:	48 8b 00             	mov    (%rax),%rax
  80042020d9:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
  80042020dd:	48 b8 ff ff ff 03 80 	movabs $0x8003ffffff,%rax
  80042020e4:	00 00 00 
  80042020e7:	48 39 45 d0          	cmp    %rax,-0x30(%rbp)
  80042020eb:	77 32                	ja     800420211f <x64_vm_init+0x184>
  80042020ed:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80042020f1:	48 89 c1             	mov    %rax,%rcx
  80042020f4:	48 ba 70 e8 20 04 80 	movabs $0x800420e870,%rdx
  80042020fb:	00 00 00 
  80042020fe:	be 1d 01 00 00       	mov    $0x11d,%esi
  8004202103:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420210a:	00 00 00 
  800420210d:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202112:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004202119:	00 00 00 
  800420211c:	41 ff d0             	callq  *%r8
  800420211f:	48 ba 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rdx
  8004202126:	ff ff ff 
  8004202129:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420212d:	48 8d 0c 02          	lea    (%rdx,%rax,1),%rcx
  8004202131:	8b 55 dc             	mov    -0x24(%rbp),%edx
  8004202134:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202138:	41 b8 04 00 00 00    	mov    $0x4,%r8d
  800420213e:	48 be 00 00 a0 00 80 	movabs $0x8000a00000,%rsi
  8004202145:	00 00 00 
  8004202148:	48 89 c7             	mov    %rax,%rdi
  800420214b:	48 b8 c7 2c 20 04 80 	movabs $0x8004202cc7,%rax
  8004202152:	00 00 00 
  8004202155:	ff d0                	callq  *%rax
    boot_map_region(pml4e, (uintptr_t) pages,PGSIZE,PADDR(pages), PTE_W);
  8004202157:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  800420215e:	00 00 00 
  8004202161:	48 8b 00             	mov    (%rax),%rax
  8004202164:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
  8004202168:	48 b8 ff ff ff 03 80 	movabs $0x8003ffffff,%rax
  800420216f:	00 00 00 
  8004202172:	48 39 45 c8          	cmp    %rax,-0x38(%rbp)
  8004202176:	77 32                	ja     80042021aa <x64_vm_init+0x20f>
  8004202178:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420217c:	48 89 c1             	mov    %rax,%rcx
  800420217f:	48 ba 70 e8 20 04 80 	movabs $0x800420e870,%rdx
  8004202186:	00 00 00 
  8004202189:	be 1e 01 00 00       	mov    $0x11e,%esi
  800420218e:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202195:	00 00 00 
  8004202198:	b8 00 00 00 00       	mov    $0x0,%eax
  800420219d:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042021a4:	00 00 00 
  80042021a7:	41 ff d0             	callq  *%r8
  80042021aa:	48 ba 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rdx
  80042021b1:	ff ff ff 
  80042021b4:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042021b8:	48 01 c2             	add    %rax,%rdx
  80042021bb:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  80042021c2:	00 00 00 
  80042021c5:	48 8b 00             	mov    (%rax),%rax
  80042021c8:	48 89 c6             	mov    %rax,%rsi
  80042021cb:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042021cf:	41 b8 02 00 00 00    	mov    $0x2,%r8d
  80042021d5:	48 89 d1             	mov    %rdx,%rcx
  80042021d8:	ba 00 10 00 00       	mov    $0x1000,%edx
  80042021dd:	48 89 c7             	mov    %rax,%rdi
  80042021e0:	48 b8 c7 2c 20 04 80 	movabs $0x8004202cc7,%rax
  80042021e7:	00 00 00 
  80042021ea:	ff d0                	callq  *%rax
    //       the kernel overflows its stack, it will fault rather than
    //       overwrite memory.  Known as a "guard page".
    //     Permissions: kernel RW, user NONE
    // Your code goes here:

    boot_map_region(pml4e,KSTACKTOP-KSTKSIZE, 16*PGSIZE, PADDR(bootstack),PTE_W);
  80042021ec:	48 b8 00 20 21 04 80 	movabs $0x8004212000,%rax
  80042021f3:	00 00 00 
  80042021f6:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
  80042021fa:	48 b8 ff ff ff 03 80 	movabs $0x8003ffffff,%rax
  8004202201:	00 00 00 
  8004202204:	48 39 45 c0          	cmp    %rax,-0x40(%rbp)
  8004202208:	77 32                	ja     800420223c <x64_vm_init+0x2a1>
  800420220a:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420220e:	48 89 c1             	mov    %rax,%rcx
  8004202211:	48 ba 70 e8 20 04 80 	movabs $0x800420e870,%rdx
  8004202218:	00 00 00 
  800420221b:	be 2c 01 00 00       	mov    $0x12c,%esi
  8004202220:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202227:	00 00 00 
  800420222a:	b8 00 00 00 00       	mov    $0x0,%eax
  800420222f:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004202236:	00 00 00 
  8004202239:	41 ff d0             	callq  *%r8
  800420223c:	48 ba 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rdx
  8004202243:	ff ff ff 
  8004202246:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420224a:	48 01 c2             	add    %rax,%rdx
  800420224d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202251:	41 b8 02 00 00 00    	mov    $0x2,%r8d
  8004202257:	48 89 d1             	mov    %rdx,%rcx
  800420225a:	ba 00 00 01 00       	mov    $0x10000,%edx
  800420225f:	48 be 00 00 ff 03 80 	movabs $0x8003ff0000,%rsi
  8004202266:	00 00 00 
  8004202269:	48 89 c7             	mov    %rax,%rdi
  800420226c:	48 b8 c7 2c 20 04 80 	movabs $0x8004202cc7,%rax
  8004202273:	00 00 00 
  8004202276:	ff d0                	callq  *%rax
    // Ie.  the VA range [KERNBASE, npages*PGSIZE) should map to
    //      the PA range [0, npages*PGSIZE)
    // Permissions: kernel RW, user NONE
    // Your code goes here:

    boot_map_region(pml4e,KERNBASE,npages * PGSIZE, (physaddr_t)0x0, PTE_W);
  8004202278:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  800420227f:	00 00 00 
  8004202282:	48 8b 00             	mov    (%rax),%rax
  8004202285:	48 c1 e0 0c          	shl    $0xc,%rax
  8004202289:	48 89 c2             	mov    %rax,%rdx
  800420228c:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202290:	41 b8 02 00 00 00    	mov    $0x2,%r8d
  8004202296:	b9 00 00 00 00       	mov    $0x0,%ecx
  800420229b:	48 be 00 00 00 04 80 	movabs $0x8004000000,%rsi
  80042022a2:	00 00 00 
  80042022a5:	48 89 c7             	mov    %rax,%rdi
  80042022a8:	48 b8 c7 2c 20 04 80 	movabs $0x8004202cc7,%rax
  80042022af:	00 00 00 
  80042022b2:	ff d0                	callq  *%rax

    // Check that the initial page directory has been set up correctly.
    check_page_free_list(1);
  80042022b4:	bf 01 00 00 00       	mov    $0x1,%edi
  80042022b9:	48 b8 59 2f 20 04 80 	movabs $0x8004202f59,%rax
  80042022c0:	00 00 00 
  80042022c3:	ff d0                	callq  *%rax
    check_page_alloc();
  80042022c5:	48 b8 36 34 20 04 80 	movabs $0x8004203436,%rax
  80042022cc:	00 00 00 
  80042022cf:	ff d0                	callq  *%rax
    page_check();
  80042022d1:	48 b8 46 46 20 04 80 	movabs $0x8004204646,%rax
  80042022d8:	00 00 00 
  80042022db:	ff d0                	callq  *%rax
    check_page_free_list(0);
  80042022dd:	bf 00 00 00 00       	mov    $0x0,%edi
  80042022e2:	48 b8 59 2f 20 04 80 	movabs $0x8004202f59,%rax
  80042022e9:	00 00 00 
  80042022ec:	ff d0                	callq  *%rax
    check_boot_pml4e(boot_pml4e);
  80042022ee:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042022f5:	00 00 00 
  80042022f8:	48 8b 00             	mov    (%rax),%rax
  80042022fb:	48 89 c7             	mov    %rax,%rdi
  80042022fe:	48 b8 22 3e 20 04 80 	movabs $0x8004203e22,%rax
  8004202305:	00 00 00 
  8004202308:	ff d0                	callq  *%rax

    //////////////////////////////////////////////////////////////////////
    // Permissions: kernel RW, user NONE
    pdpe_t *pdpe = KADDR(PTE_ADDR(pml4e[1]));
  800420230a:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420230e:	48 83 c0 08          	add    $0x8,%rax
  8004202312:	48 8b 00             	mov    (%rax),%rax
  8004202315:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  800420231b:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
  800420231f:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004202323:	48 c1 e8 0c          	shr    $0xc,%rax
  8004202327:	89 45 b4             	mov    %eax,-0x4c(%rbp)
  800420232a:	8b 55 b4             	mov    -0x4c(%rbp),%edx
  800420232d:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004202334:	00 00 00 
  8004202337:	48 8b 00             	mov    (%rax),%rax
  800420233a:	48 39 c2             	cmp    %rax,%rdx
  800420233d:	72 32                	jb     8004202371 <x64_vm_init+0x3d6>
  800420233f:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004202343:	48 89 c1             	mov    %rax,%rcx
  8004202346:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  800420234d:	00 00 00 
  8004202350:	be 41 01 00 00       	mov    $0x141,%esi
  8004202355:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420235c:	00 00 00 
  800420235f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202364:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420236b:	00 00 00 
  800420236e:	41 ff d0             	callq  *%r8
  8004202371:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004202378:	00 00 00 
  800420237b:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420237f:	48 01 d0             	add    %rdx,%rax
  8004202382:	48 89 45 a8          	mov    %rax,-0x58(%rbp)
    pde_t *pgdir = KADDR(PTE_ADDR(pdpe[0]));
  8004202386:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420238a:	48 8b 00             	mov    (%rax),%rax
  800420238d:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004202393:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
  8004202397:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420239b:	48 c1 e8 0c          	shr    $0xc,%rax
  800420239f:	89 45 9c             	mov    %eax,-0x64(%rbp)
  80042023a2:	8b 55 9c             	mov    -0x64(%rbp),%edx
  80042023a5:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  80042023ac:	00 00 00 
  80042023af:	48 8b 00             	mov    (%rax),%rax
  80042023b2:	48 39 c2             	cmp    %rax,%rdx
  80042023b5:	72 32                	jb     80042023e9 <x64_vm_init+0x44e>
  80042023b7:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  80042023bb:	48 89 c1             	mov    %rax,%rcx
  80042023be:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  80042023c5:	00 00 00 
  80042023c8:	be 42 01 00 00       	mov    $0x142,%esi
  80042023cd:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042023d4:	00 00 00 
  80042023d7:	b8 00 00 00 00       	mov    $0x0,%eax
  80042023dc:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042023e3:	00 00 00 
  80042023e6:	41 ff d0             	callq  *%r8
  80042023e9:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042023f0:	00 00 00 
  80042023f3:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  80042023f7:	48 01 d0             	add    %rdx,%rax
  80042023fa:	48 89 45 90          	mov    %rax,-0x70(%rbp)
    lcr3(boot_cr3);
  80042023fe:	48 b8 78 2d 22 04 80 	movabs $0x8004222d78,%rax
  8004202405:	00 00 00 
  8004202408:	48 8b 00             	mov    (%rax),%rax
  800420240b:	48 89 45 88          	mov    %rax,-0x78(%rbp)
}

static __inline void
lcr3(uint64_t val)
{
	__asm __volatile("movq %0,%%cr3" : : "r" (val));
  800420240f:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  8004202413:	0f 22 d8             	mov    %rax,%cr3
}
  8004202416:	c9                   	leaveq 
  8004202417:	c3                   	retq   

0000008004202418 <page_init>:
// allocator functions below to allocate and deallocate physical
// memory via the page_free_list.
//


void page_init(void) {
  8004202418:	55                   	push   %rbp
  8004202419:	48 89 e5             	mov    %rsp,%rbp
  800420241c:	48 83 ec 60          	sub    $0x60,%rsp
    // is constructed
    // NB: Remember to mark the memory used for initial boot page table i.e (va>=BOOT_PAGE_TABLE_START && va < BOOT_PAGE_TABLE_END) as in-use (not free)


    size_t i;
    struct PageInfo* last = NULL;
  8004202420:	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
  8004202427:	00 

    uint64_t io_page = IOPHYSMEM / PGSIZE;
  8004202428:	48 c7 45 e0 a0 00 00 	movq   $0xa0,-0x20(%rbp)
  800420242f:	00 
    uint64_t free_page = PADDR(boot_alloc(0)) / PGSIZE;
  8004202430:	bf 00 00 00 00       	mov    $0x0,%edi
  8004202435:	48 b8 5e 1e 20 04 80 	movabs $0x8004201e5e,%rax
  800420243c:	00 00 00 
  800420243f:	ff d0                	callq  *%rax
  8004202441:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
  8004202445:	48 b8 ff ff ff 03 80 	movabs $0x8003ffffff,%rax
  800420244c:	00 00 00 
  800420244f:	48 39 45 d8          	cmp    %rax,-0x28(%rbp)
  8004202453:	77 32                	ja     8004202487 <page_init+0x6f>
  8004202455:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004202459:	48 89 c1             	mov    %rax,%rcx
  800420245c:	48 ba 70 e8 20 04 80 	movabs $0x800420e870,%rdx
  8004202463:	00 00 00 
  8004202466:	be 72 01 00 00       	mov    $0x172,%esi
  800420246b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202472:	00 00 00 
  8004202475:	b8 00 00 00 00       	mov    $0x0,%eax
  800420247a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004202481:	00 00 00 
  8004202484:	41 ff d0             	callq  *%r8
  8004202487:	48 ba 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rdx
  800420248e:	ff ff ff 
  8004202491:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004202495:	48 01 d0             	add    %rdx,%rax
  8004202498:	48 c1 e8 0c          	shr    $0xc,%rax
  800420249c:	48 89 45 d0          	mov    %rax,-0x30(%rbp)

    pages[0].pp_ref = 1;
  80042024a0:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  80042024a7:	00 00 00 
  80042024aa:	48 8b 00             	mov    (%rax),%rax
  80042024ad:	66 c7 40 08 01 00    	movw   $0x1,0x8(%rax)
    pages[0].pp_link = NULL;
  80042024b3:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  80042024ba:	00 00 00 
  80042024bd:	48 8b 00             	mov    (%rax),%rax
  80042024c0:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)

    for (i = 1; i < npages; i++) {
  80042024c7:	48 c7 45 f8 01 00 00 	movq   $0x1,-0x8(%rbp)
  80042024ce:	00 
  80042024cf:	e9 fe 01 00 00       	jmpq   80042026d2 <page_init+0x2ba>

        bool used = false;
  80042024d4:	c6 45 ef 00          	movb   $0x0,-0x11(%rbp)

        if (i >= io_page && i < free_page)
  80042024d8:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042024dc:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  80042024e0:	72 0e                	jb     80042024f0 <page_init+0xd8>
  80042024e2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042024e6:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  80042024ea:	73 04                	jae    80042024f0 <page_init+0xd8>
            used = true;
  80042024ec:	c6 45 ef 01          	movb   $0x1,-0x11(%rbp)

        uint64_t va = KERNBASE + i * PGSIZE;
  80042024f0:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042024f4:	48 05 00 40 00 08    	add    $0x8004000,%rax
  80042024fa:	48 c1 e0 0c          	shl    $0xc,%rax
  80042024fe:	48 89 45 c8          	mov    %rax,-0x38(%rbp)

        if (va >= BOOT_PAGE_TABLE_START && va < BOOT_PAGE_TABLE_END)
  8004202502:	48 b8 00 20 10 00 00 	movabs $0x102000,%rax
  8004202509:	00 00 00 
  800420250c:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
  8004202510:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004202514:	48 c1 e8 0c          	shr    $0xc,%rax
  8004202518:	89 45 bc             	mov    %eax,-0x44(%rbp)
  800420251b:	8b 55 bc             	mov    -0x44(%rbp),%edx
  800420251e:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004202525:	00 00 00 
  8004202528:	48 8b 00             	mov    (%rax),%rax
  800420252b:	48 39 c2             	cmp    %rax,%rdx
  800420252e:	72 32                	jb     8004202562 <page_init+0x14a>
  8004202530:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004202534:	48 89 c1             	mov    %rax,%rcx
  8004202537:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  800420253e:	00 00 00 
  8004202541:	be 80 01 00 00       	mov    $0x180,%esi
  8004202546:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420254d:	00 00 00 
  8004202550:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202555:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420255c:	00 00 00 
  800420255f:	41 ff d0             	callq  *%r8
  8004202562:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004202569:	00 00 00 
  800420256c:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004202570:	48 01 d0             	add    %rdx,%rax
  8004202573:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  8004202577:	0f 87 81 00 00 00    	ja     80042025fe <page_init+0x1e6>
  800420257d:	48 b8 00 20 10 00 00 	movabs $0x102000,%rax
  8004202584:	00 00 00 
  8004202587:	48 05 00 50 00 00    	add    $0x5000,%rax
  800420258d:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
  8004202591:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  8004202595:	48 c1 e8 0c          	shr    $0xc,%rax
  8004202599:	89 45 ac             	mov    %eax,-0x54(%rbp)
  800420259c:	8b 55 ac             	mov    -0x54(%rbp),%edx
  800420259f:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  80042025a6:	00 00 00 
  80042025a9:	48 8b 00             	mov    (%rax),%rax
  80042025ac:	48 39 c2             	cmp    %rax,%rdx
  80042025af:	72 32                	jb     80042025e3 <page_init+0x1cb>
  80042025b1:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  80042025b5:	48 89 c1             	mov    %rax,%rcx
  80042025b8:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  80042025bf:	00 00 00 
  80042025c2:	be 80 01 00 00       	mov    $0x180,%esi
  80042025c7:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042025ce:	00 00 00 
  80042025d1:	b8 00 00 00 00       	mov    $0x0,%eax
  80042025d6:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042025dd:	00 00 00 
  80042025e0:	41 ff d0             	callq  *%r8
  80042025e3:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042025ea:	00 00 00 
  80042025ed:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  80042025f1:	48 01 d0             	add    %rdx,%rax
  80042025f4:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  80042025f8:	76 04                	jbe    80042025fe <page_init+0x1e6>
            used = true;
  80042025fa:	c6 45 ef 01          	movb   $0x1,-0x11(%rbp)

        if (used) {
  80042025fe:	80 7d ef 00          	cmpb   $0x0,-0x11(%rbp)
  8004202602:	74 42                	je     8004202646 <page_init+0x22e>
            pages[i].pp_ref = 1;
  8004202604:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  800420260b:	00 00 00 
  800420260e:	48 8b 00             	mov    (%rax),%rax
  8004202611:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004202615:	48 c1 e2 04          	shl    $0x4,%rdx
  8004202619:	48 01 d0             	add    %rdx,%rax
  800420261c:	66 c7 40 08 01 00    	movw   $0x1,0x8(%rax)
            pages[i].pp_link = NULL;
  8004202622:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  8004202629:	00 00 00 
  800420262c:	48 8b 00             	mov    (%rax),%rax
  800420262f:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004202633:	48 c1 e2 04          	shl    $0x4,%rdx
  8004202637:	48 01 d0             	add    %rdx,%rax
  800420263a:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
            continue;
  8004202641:	e9 87 00 00 00       	jmpq   80042026cd <page_init+0x2b5>
        }

        pages[i].pp_ref = 0;
  8004202646:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  800420264d:	00 00 00 
  8004202650:	48 8b 00             	mov    (%rax),%rax
  8004202653:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004202657:	48 c1 e2 04          	shl    $0x4,%rdx
  800420265b:	48 01 d0             	add    %rdx,%rax
  800420265e:	66 c7 40 08 00 00    	movw   $0x0,0x8(%rax)
        if(last)
  8004202664:	48 83 7d f0 00       	cmpq   $0x0,-0x10(%rbp)
  8004202669:	74 21                	je     800420268c <page_init+0x274>
            last->pp_link = &pages[i];
  800420266b:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  8004202672:	00 00 00 
  8004202675:	48 8b 00             	mov    (%rax),%rax
  8004202678:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420267c:	48 c1 e2 04          	shl    $0x4,%rdx
  8004202680:	48 01 c2             	add    %rax,%rdx
  8004202683:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202687:	48 89 10             	mov    %rdx,(%rax)
  800420268a:	eb 25                	jmp    80042026b1 <page_init+0x299>
        else
            page_free_list = &pages[i];
  800420268c:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  8004202693:	00 00 00 
  8004202696:	48 8b 00             	mov    (%rax),%rax
  8004202699:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420269d:	48 c1 e2 04          	shl    $0x4,%rdx
  80042026a1:	48 01 c2             	add    %rax,%rdx
  80042026a4:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  80042026ab:	00 00 00 
  80042026ae:	48 89 10             	mov    %rdx,(%rax)
        last = &pages[i];
  80042026b1:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  80042026b8:	00 00 00 
  80042026bb:	48 8b 00             	mov    (%rax),%rax
  80042026be:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  80042026c2:	48 c1 e2 04          	shl    $0x4,%rdx
  80042026c6:	48 01 d0             	add    %rdx,%rax
  80042026c9:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
    uint64_t free_page = PADDR(boot_alloc(0)) / PGSIZE;

    pages[0].pp_ref = 1;
    pages[0].pp_link = NULL;

    for (i = 1; i < npages; i++) {
  80042026cd:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  80042026d2:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  80042026d9:	00 00 00 
  80042026dc:	48 8b 00             	mov    (%rax),%rax
  80042026df:	48 39 45 f8          	cmp    %rax,-0x8(%rbp)
  80042026e3:	0f 82 eb fd ff ff    	jb     80042024d4 <page_init+0xbc>
            last->pp_link = &pages[i];
        else
            page_free_list = &pages[i];
        last = &pages[i];
    }
}
  80042026e9:	c9                   	leaveq 
  80042026ea:	c3                   	retq   

00000080042026eb <page_alloc>:



struct PageInfo *
page_alloc(int alloc_flags)
{
  80042026eb:	55                   	push   %rbp
  80042026ec:	48 89 e5             	mov    %rsp,%rbp
  80042026ef:	48 83 ec 20          	sub    $0x20,%rsp
  80042026f3:	89 7d ec             	mov    %edi,-0x14(%rbp)
    if (!page_free_list){
  80042026f6:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  80042026fd:	00 00 00 
  8004202700:	48 8b 00             	mov    (%rax),%rax
  8004202703:	48 85 c0             	test   %rax,%rax
  8004202706:	75 07                	jne    800420270f <page_alloc+0x24>
	return NULL;
  8004202708:	b8 00 00 00 00       	mov    $0x0,%eax
  800420270d:	eb 6a                	jmp    8004202779 <page_alloc+0x8e>
	}
        


    struct PageInfo *page = page_free_list;
  800420270f:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004202716:	00 00 00 
  8004202719:	48 8b 00             	mov    (%rax),%rax
  800420271c:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    page_free_list = page->pp_link;
  8004202720:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202724:	48 8b 10             	mov    (%rax),%rdx
  8004202727:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  800420272e:	00 00 00 
  8004202731:	48 89 10             	mov    %rdx,(%rax)

    if (alloc_flags & ALLOC_ZERO){
  8004202734:	8b 45 ec             	mov    -0x14(%rbp),%eax
  8004202737:	83 e0 01             	and    $0x1,%eax
  800420273a:	85 c0                	test   %eax,%eax
  800420273c:	74 2c                	je     800420276a <page_alloc+0x7f>

	// now we use memset with page2kva
        memset(page2kva(page), '\0', PGSIZE);
  800420273e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202742:	48 89 c7             	mov    %rax,%rdi
  8004202745:	48 b8 35 15 20 04 80 	movabs $0x8004201535,%rax
  800420274c:	00 00 00 
  800420274f:	ff d0                	callq  *%rax
  8004202751:	ba 00 10 00 00       	mov    $0x1000,%edx
  8004202756:	be 00 00 00 00       	mov    $0x0,%esi
  800420275b:	48 89 c7             	mov    %rax,%rdi
  800420275e:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  8004202765:	00 00 00 
  8004202768:	ff d0                	callq  *%rax
	}

    page->pp_link = NULL;
  800420276a:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420276e:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)

    return page;
  8004202775:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004202779:	c9                   	leaveq 
  800420277a:	c3                   	retq   

000000800420277b <page_initpp>:
// Note that the corresponding physical page is NOT initialized!
//

static void
page_initpp(struct PageInfo *pp)
{
  800420277b:	55                   	push   %rbp
  800420277c:	48 89 e5             	mov    %rsp,%rbp
  800420277f:	48 83 ec 10          	sub    $0x10,%rsp
  8004202783:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
    memset(pp, 0, sizeof(*pp));
  8004202787:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420278b:	ba 10 00 00 00       	mov    $0x10,%edx
  8004202790:	be 00 00 00 00       	mov    $0x0,%esi
  8004202795:	48 89 c7             	mov    %rax,%rdi
  8004202798:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420279f:	00 00 00 
  80042027a2:	ff d0                	callq  *%rax
}
  80042027a4:	c9                   	leaveq 
  80042027a5:	c3                   	retq   

00000080042027a6 <page_free>:
// Return a page to the free list.
// (This function should only be called when pp->pp_ref reaches 0.)
//


void page_free(struct PageInfo *pp){
  80042027a6:	55                   	push   %rbp
  80042027a7:	48 89 e5             	mov    %rsp,%rbp
  80042027aa:	48 83 ec 10          	sub    $0x10,%rsp
  80042027ae:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
    if (pp->pp_link || pp->pp_ref != 0){
  80042027b2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042027b6:	48 8b 00             	mov    (%rax),%rax
  80042027b9:	48 85 c0             	test   %rax,%rax
  80042027bc:	75 0d                	jne    80042027cb <page_free+0x25>
  80042027be:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042027c2:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042027c6:	66 85 c0             	test   %ax,%ax
  80042027c9:	74 2a                	je     80042027f5 <page_free+0x4f>
        panic("error: the page could not be freed");
  80042027cb:	48 ba 98 e8 20 04 80 	movabs $0x800420e898,%rdx
  80042027d2:	00 00 00 
  80042027d5:	be ce 01 00 00       	mov    $0x1ce,%esi
  80042027da:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042027e1:	00 00 00 
  80042027e4:	b8 00 00 00 00       	mov    $0x0,%eax
  80042027e9:	48 b9 14 01 20 04 80 	movabs $0x8004200114,%rcx
  80042027f0:	00 00 00 
  80042027f3:	ff d1                	callq  *%rcx
	}

    pp->pp_link = page_free_list;
  80042027f5:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  80042027fc:	00 00 00 
  80042027ff:	48 8b 10             	mov    (%rax),%rdx
  8004202802:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202806:	48 89 10             	mov    %rdx,(%rax)
    page_free_list = pp;
  8004202809:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004202810:	00 00 00 
  8004202813:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004202817:	48 89 10             	mov    %rdx,(%rax)
}
  800420281a:	c9                   	leaveq 
  800420281b:	c3                   	retq   

000000800420281c <page_decref>:
//
// Decrement the reference count on a page,
// freeing it if there are no more refs.
//
void page_decref(struct PageInfo* pp)
{
  800420281c:	55                   	push   %rbp
  800420281d:	48 89 e5             	mov    %rsp,%rbp
  8004202820:	48 83 ec 10          	sub    $0x10,%rsp
  8004202824:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
    if (--pp->pp_ref == 0)
  8004202828:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420282c:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004202830:	8d 50 ff             	lea    -0x1(%rax),%edx
  8004202833:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202837:	66 89 50 08          	mov    %dx,0x8(%rax)
  800420283b:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420283f:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004202843:	66 85 c0             	test   %ax,%ax
  8004202846:	75 13                	jne    800420285b <page_decref+0x3f>
        page_free(pp);
  8004202848:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420284c:	48 89 c7             	mov    %rax,%rdi
  800420284f:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004202856:	00 00 00 
  8004202859:	ff d0                	callq  *%rax
}
  800420285b:	c9                   	leaveq 
  800420285c:	c3                   	retq   

000000800420285d <pml4e_walk>:
// table, page directory,page directory pointer and pml4 entries.
//

pte_t *
pml4e_walk(pml4e_t *pml4e, const void *va, int create)
{
  800420285d:	55                   	push   %rbp
  800420285e:	48 89 e5             	mov    %rsp,%rbp
  8004202861:	48 83 ec 50          	sub    $0x50,%rsp
  8004202865:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  8004202869:	48 89 75 c0          	mov    %rsi,-0x40(%rbp)
  800420286d:	89 55 bc             	mov    %edx,-0x44(%rbp)
    pdpe_t *pdpe;
    struct PageInfo *page = NULL;
  8004202870:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  8004202877:	00 
    pml4e_t *current_pml4e = &pml4e[PML4(va)];
  8004202878:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420287c:	48 c1 e8 27          	shr    $0x27,%rax
  8004202880:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004202885:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  800420288c:	00 
  800420288d:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004202891:	48 01 d0             	add    %rdx,%rax
  8004202894:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

    if(create && !*current_pml4e) {
  8004202898:	83 7d bc 00          	cmpl   $0x0,-0x44(%rbp)
  800420289c:	74 6c                	je     800420290a <pml4e_walk+0xad>
  800420289e:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042028a2:	48 8b 00             	mov    (%rax),%rax
  80042028a5:	48 85 c0             	test   %rax,%rax
  80042028a8:	75 60                	jne    800420290a <pml4e_walk+0xad>
        page = page_alloc(ALLOC_ZERO);
  80042028aa:	bf 01 00 00 00       	mov    $0x1,%edi
  80042028af:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  80042028b6:	00 00 00 
  80042028b9:	ff d0                	callq  *%rax
  80042028bb:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
        if (!page){
  80042028bf:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042028c4:	75 0a                	jne    80042028d0 <pml4e_walk+0x73>
            return NULL;
  80042028c6:	b8 00 00 00 00       	mov    $0x0,%eax
  80042028cb:	e9 03 01 00 00       	jmpq   80042029d3 <pml4e_walk+0x176>
		}

        page->pp_ref++;
  80042028d0:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042028d4:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042028d8:	8d 50 01             	lea    0x1(%rax),%edx
  80042028db:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042028df:	66 89 50 08          	mov    %dx,0x8(%rax)
        *current_pml4e = (pml4e_t) (page2pa(page) & ~0xFFF) | PTE_P | PTE_W | PTE_U;
  80042028e3:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042028e7:	48 89 c7             	mov    %rax,%rdi
  80042028ea:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  80042028f1:	00 00 00 
  80042028f4:	ff d0                	callq  *%rax
  80042028f6:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  80042028fc:	48 83 c8 07          	or     $0x7,%rax
  8004202900:	48 89 c2             	mov    %rax,%rdx
  8004202903:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202907:	48 89 10             	mov    %rdx,(%rax)
    }

    pdpe = (pdpe_t *) KADDR(PTE_ADDR(*current_pml4e));
  800420290a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420290e:	48 8b 00             	mov    (%rax),%rax
  8004202911:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004202917:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
  800420291b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420291f:	48 c1 e8 0c          	shr    $0xc,%rax
  8004202923:	89 45 e4             	mov    %eax,-0x1c(%rbp)
  8004202926:	8b 55 e4             	mov    -0x1c(%rbp),%edx
  8004202929:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004202930:	00 00 00 
  8004202933:	48 8b 00             	mov    (%rax),%rax
  8004202936:	48 39 c2             	cmp    %rax,%rdx
  8004202939:	72 32                	jb     800420296d <pml4e_walk+0x110>
  800420293b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420293f:	48 89 c1             	mov    %rax,%rcx
  8004202942:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004202949:	00 00 00 
  800420294c:	be 09 02 00 00       	mov    $0x209,%esi
  8004202951:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202958:	00 00 00 
  800420295b:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202960:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004202967:	00 00 00 
  800420296a:	41 ff d0             	callq  *%r8
  800420296d:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004202974:	00 00 00 
  8004202977:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420297b:	48 01 d0             	add    %rdx,%rax
  800420297e:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
    pte_t *pte = pdpe_walk(pdpe, va, create);
  8004202982:	8b 55 bc             	mov    -0x44(%rbp),%edx
  8004202985:	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
  8004202989:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420298d:	48 89 ce             	mov    %rcx,%rsi
  8004202990:	48 89 c7             	mov    %rax,%rdi
  8004202993:	48 b8 d5 29 20 04 80 	movabs $0x80042029d5,%rax
  800420299a:	00 00 00 
  800420299d:	ff d0                	callq  *%rax
  800420299f:	48 89 45 d0          	mov    %rax,-0x30(%rbp)

    if (page && !pte) {
  80042029a3:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042029a8:	74 25                	je     80042029cf <pml4e_walk+0x172>
  80042029aa:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  80042029af:	75 1e                	jne    80042029cf <pml4e_walk+0x172>
        page_decref(page);
  80042029b1:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042029b5:	48 89 c7             	mov    %rax,%rdi
  80042029b8:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  80042029bf:	00 00 00 
  80042029c2:	ff d0                	callq  *%rax
        *current_pml4e = 0x0;
  80042029c4:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042029c8:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
    }

    return pte;
  80042029cf:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
}
  80042029d3:	c9                   	leaveq 
  80042029d4:	c3                   	retq   

00000080042029d5 <pdpe_walk>:
// Given a pdpe i.e page directory pointer pdpe_walk returns the pointer to page table entry
// The programming logic in this function is similar to pml4e_walk.
// It calls the pgdir_walk which returns the page_table entry pointer.
// Hints are the same as in pml4e_walk
pte_t *
pdpe_walk(pdpe_t *pdpe,const void *va,int create){
  80042029d5:	55                   	push   %rbp
  80042029d6:	48 89 e5             	mov    %rsp,%rbp
  80042029d9:	48 83 ec 50          	sub    $0x50,%rsp
  80042029dd:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  80042029e1:	48 89 75 c0          	mov    %rsi,-0x40(%rbp)
  80042029e5:	89 55 bc             	mov    %edx,-0x44(%rbp)
    pde_t *pde;
    struct PageInfo *page = NULL;
  80042029e8:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  80042029ef:	00 
    pdpe_t *current_pdpe = &pdpe[PDPE(va)];
  80042029f0:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042029f4:	48 c1 e8 1e          	shr    $0x1e,%rax
  80042029f8:	25 ff 01 00 00       	and    $0x1ff,%eax
  80042029fd:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004202a04:	00 
  8004202a05:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004202a09:	48 01 d0             	add    %rdx,%rax
  8004202a0c:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

    if(create && !*current_pdpe) {
  8004202a10:	83 7d bc 00          	cmpl   $0x0,-0x44(%rbp)
  8004202a14:	74 6c                	je     8004202a82 <pdpe_walk+0xad>
  8004202a16:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202a1a:	48 8b 00             	mov    (%rax),%rax
  8004202a1d:	48 85 c0             	test   %rax,%rax
  8004202a20:	75 60                	jne    8004202a82 <pdpe_walk+0xad>
        page = page_alloc(ALLOC_ZERO);
  8004202a22:	bf 01 00 00 00       	mov    $0x1,%edi
  8004202a27:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004202a2e:	00 00 00 
  8004202a31:	ff d0                	callq  *%rax
  8004202a33:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
        if (!page){
  8004202a37:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004202a3c:	75 0a                	jne    8004202a48 <pdpe_walk+0x73>
            return NULL;
  8004202a3e:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202a43:	e9 03 01 00 00       	jmpq   8004202b4b <pdpe_walk+0x176>
		}
        page->pp_ref++;
  8004202a48:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202a4c:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004202a50:	8d 50 01             	lea    0x1(%rax),%edx
  8004202a53:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202a57:	66 89 50 08          	mov    %dx,0x8(%rax)
        *current_pdpe = (pdpe_t) (page2pa(page) & ~0xFFF) | PTE_P | PTE_W;
  8004202a5b:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202a5f:	48 89 c7             	mov    %rax,%rdi
  8004202a62:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004202a69:	00 00 00 
  8004202a6c:	ff d0                	callq  *%rax
  8004202a6e:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004202a74:	48 83 c8 03          	or     $0x3,%rax
  8004202a78:	48 89 c2             	mov    %rax,%rdx
  8004202a7b:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202a7f:	48 89 10             	mov    %rdx,(%rax)
    }

    pde = (pde_t *) KADDR(PTE_ADDR(*current_pdpe));
  8004202a82:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202a86:	48 8b 00             	mov    (%rax),%rax
  8004202a89:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004202a8f:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
  8004202a93:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202a97:	48 c1 e8 0c          	shr    $0xc,%rax
  8004202a9b:	89 45 e4             	mov    %eax,-0x1c(%rbp)
  8004202a9e:	8b 55 e4             	mov    -0x1c(%rbp),%edx
  8004202aa1:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004202aa8:	00 00 00 
  8004202aab:	48 8b 00             	mov    (%rax),%rax
  8004202aae:	48 39 c2             	cmp    %rax,%rdx
  8004202ab1:	72 32                	jb     8004202ae5 <pdpe_walk+0x110>
  8004202ab3:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202ab7:	48 89 c1             	mov    %rax,%rcx
  8004202aba:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004202ac1:	00 00 00 
  8004202ac4:	be 27 02 00 00       	mov    $0x227,%esi
  8004202ac9:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202ad0:	00 00 00 
  8004202ad3:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202ad8:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004202adf:	00 00 00 
  8004202ae2:	41 ff d0             	callq  *%r8
  8004202ae5:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004202aec:	00 00 00 
  8004202aef:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202af3:	48 01 d0             	add    %rdx,%rax
  8004202af6:	48 89 45 d8          	mov    %rax,-0x28(%rbp)

    pte_t *pte = pgdir_walk(pde, va, create);
  8004202afa:	8b 55 bc             	mov    -0x44(%rbp),%edx
  8004202afd:	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
  8004202b01:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004202b05:	48 89 ce             	mov    %rcx,%rsi
  8004202b08:	48 89 c7             	mov    %rax,%rdi
  8004202b0b:	48 b8 4d 2b 20 04 80 	movabs $0x8004202b4d,%rax
  8004202b12:	00 00 00 
  8004202b15:	ff d0                	callq  *%rax
  8004202b17:	48 89 45 d0          	mov    %rax,-0x30(%rbp)

    if (!pte && page) {
  8004202b1b:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  8004202b20:	75 25                	jne    8004202b47 <pdpe_walk+0x172>
  8004202b22:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004202b27:	74 1e                	je     8004202b47 <pdpe_walk+0x172>
        page_decref(page);
  8004202b29:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202b2d:	48 89 c7             	mov    %rax,%rdi
  8004202b30:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  8004202b37:	00 00 00 
  8004202b3a:	ff d0                	callq  *%rax
        *current_pdpe = 0x0;
  8004202b3c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202b40:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
    }

    return pte;
  8004202b47:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
}
  8004202b4b:	c9                   	leaveq 
  8004202b4c:	c3                   	retq   

0000008004202b4d <pgdir_walk>:
// not just at the page directory, but also get the last-level page table entry.


pte_t *
pgdir_walk(pde_t *pgdir, const void *va, int create)
{
  8004202b4d:	55                   	push   %rbp
  8004202b4e:	48 89 e5             	mov    %rsp,%rbp
  8004202b51:	48 83 ec 60          	sub    $0x60,%rsp
  8004202b55:	48 89 7d b8          	mov    %rdi,-0x48(%rbp)
  8004202b59:	48 89 75 b0          	mov    %rsi,-0x50(%rbp)
  8004202b5d:	89 55 ac             	mov    %edx,-0x54(%rbp)
        uintptr_t addr = (uintptr_t) va;
  8004202b60:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  8004202b64:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
        pde_t pde = pgdir[PDX(addr)];
  8004202b68:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202b6c:	48 c1 e8 15          	shr    $0x15,%rax
  8004202b70:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004202b75:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004202b7c:	00 
  8004202b7d:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004202b81:	48 01 d0             	add    %rdx,%rax
  8004202b84:	48 8b 00             	mov    (%rax),%rax
  8004202b87:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
        if (!(pde & PTE_P) && create) {
  8004202b8b:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202b8f:	83 e0 01             	and    $0x1,%eax
  8004202b92:	48 85 c0             	test   %rax,%rax
  8004202b95:	75 7f                	jne    8004202c16 <pgdir_walk+0xc9>
  8004202b97:	83 7d ac 00          	cmpl   $0x0,-0x54(%rbp)
  8004202b9b:	74 79                	je     8004202c16 <pgdir_walk+0xc9>
                struct PageInfo* pd_page = page_alloc(ALLOC_ZERO);
  8004202b9d:	bf 01 00 00 00       	mov    $0x1,%edi
  8004202ba2:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004202ba9:	00 00 00 
  8004202bac:	ff d0                	callq  *%rax
  8004202bae:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
                if (!pd_page) {
  8004202bb2:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004202bb7:	75 0a                	jne    8004202bc3 <pgdir_walk+0x76>
                        return NULL;
  8004202bb9:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202bbe:	e9 02 01 00 00       	jmpq   8004202cc5 <pgdir_walk+0x178>
                }
                pd_page->pp_ref++;
  8004202bc3:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202bc7:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004202bcb:	8d 50 01             	lea    0x1(%rax),%edx
  8004202bce:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202bd2:	66 89 50 08          	mov    %dx,0x8(%rax)
                pde = page2pa(pd_page) | PTE_W | PTE_P | PTE_U;
  8004202bd6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202bda:	48 89 c7             	mov    %rax,%rdi
  8004202bdd:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004202be4:	00 00 00 
  8004202be7:	ff d0                	callq  *%rax
  8004202be9:	48 83 c8 07          	or     $0x7,%rax
  8004202bed:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
                pgdir[PDX(addr)] = pde;
  8004202bf1:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202bf5:	48 c1 e8 15          	shr    $0x15,%rax
  8004202bf9:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004202bfe:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004202c05:	00 
  8004202c06:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004202c0a:	48 01 c2             	add    %rax,%rdx
  8004202c0d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202c11:	48 89 02             	mov    %rax,(%rdx)
pte_t *
pgdir_walk(pde_t *pgdir, const void *va, int create)
{
        uintptr_t addr = (uintptr_t) va;
        pde_t pde = pgdir[PDX(addr)];
        if (!(pde & PTE_P) && create) {
  8004202c14:	eb 16                	jmp    8004202c2c <pgdir_walk+0xdf>
                        return NULL;
                }
                pd_page->pp_ref++;
                pde = page2pa(pd_page) | PTE_W | PTE_P | PTE_U;
                pgdir[PDX(addr)] = pde;
        } else if (!(pde & PTE_P)) {
  8004202c16:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202c1a:	83 e0 01             	and    $0x1,%eax
  8004202c1d:	48 85 c0             	test   %rax,%rax
  8004202c20:	75 0a                	jne    8004202c2c <pgdir_walk+0xdf>
                return NULL;
  8004202c22:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202c27:	e9 99 00 00 00       	jmpq   8004202cc5 <pgdir_walk+0x178>
        }
        physaddr_t pgtable_pa = PTE_ADDR(pde);
  8004202c2c:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202c30:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004202c36:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
        pde_t *pgtable_va = KADDR(pgtable_pa);
  8004202c3a:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004202c3e:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
  8004202c42:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004202c46:	48 c1 e8 0c          	shr    $0xc,%rax
  8004202c4a:	89 45 d4             	mov    %eax,-0x2c(%rbp)
  8004202c4d:	8b 55 d4             	mov    -0x2c(%rbp),%edx
  8004202c50:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004202c57:	00 00 00 
  8004202c5a:	48 8b 00             	mov    (%rax),%rax
  8004202c5d:	48 39 c2             	cmp    %rax,%rdx
  8004202c60:	72 32                	jb     8004202c94 <pgdir_walk+0x147>
  8004202c62:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004202c66:	48 89 c1             	mov    %rax,%rcx
  8004202c69:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004202c70:	00 00 00 
  8004202c73:	be 4c 02 00 00       	mov    $0x24c,%esi
  8004202c78:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202c7f:	00 00 00 
  8004202c82:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202c87:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004202c8e:	00 00 00 
  8004202c91:	41 ff d0             	callq  *%r8
  8004202c94:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004202c9b:	00 00 00 
  8004202c9e:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004202ca2:	48 01 d0             	add    %rdx,%rax
  8004202ca5:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
        return  &pgtable_va[PTX(addr)];
  8004202ca9:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202cad:	48 c1 e8 0c          	shr    $0xc,%rax
  8004202cb1:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004202cb6:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004202cbd:	00 
  8004202cbe:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004202cc2:	48 01 d0             	add    %rdx,%rax
}
  8004202cc5:	c9                   	leaveq 
  8004202cc6:	c3                   	retq   

0000008004202cc7 <boot_map_region>:
//
// Hint: the TA solution uses pml4e_walk



static void boot_map_region(pml4e_t *pml4e, uintptr_t la, size_t size, physaddr_t pa, int perm) {
  8004202cc7:	55                   	push   %rbp
  8004202cc8:	48 89 e5             	mov    %rsp,%rbp
  8004202ccb:	48 83 ec 40          	sub    $0x40,%rsp
  8004202ccf:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004202cd3:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004202cd7:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  8004202cdb:	48 89 4d d0          	mov    %rcx,-0x30(%rbp)
  8004202cdf:	44 89 45 cc          	mov    %r8d,-0x34(%rbp)
    pte_t *pte;
    int i;
    i = 0;
  8004202ce3:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)

    for( i = 0; i < size; i += PGSIZE) {
  8004202cea:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  8004202cf1:	e9 8a 00 00 00       	jmpq   8004202d80 <boot_map_region+0xb9>
        pte = pml4e_walk(pml4e, (void *)la + i, true);
  8004202cf6:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004202cf9:	48 63 d0             	movslq %eax,%rdx
  8004202cfc:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004202d00:	48 01 d0             	add    %rdx,%rax
  8004202d03:	48 89 c1             	mov    %rax,%rcx
  8004202d06:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202d0a:	ba 01 00 00 00       	mov    $0x1,%edx
  8004202d0f:	48 89 ce             	mov    %rcx,%rsi
  8004202d12:	48 89 c7             	mov    %rax,%rdi
  8004202d15:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  8004202d1c:	00 00 00 
  8004202d1f:	ff d0                	callq  *%rax
  8004202d21:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
        if (!pte){
  8004202d25:	48 83 7d f0 00       	cmpq   $0x0,-0x10(%rbp)
  8004202d2a:	75 2a                	jne    8004202d56 <boot_map_region+0x8f>
            panic("Error: failed to find the physical memory");
  8004202d2c:	48 ba c0 e8 20 04 80 	movabs $0x800420e8c0,%rdx
  8004202d33:	00 00 00 
  8004202d36:	be 67 02 00 00       	mov    $0x267,%esi
  8004202d3b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202d42:	00 00 00 
  8004202d45:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202d4a:	48 b9 14 01 20 04 80 	movabs $0x8004200114,%rcx
  8004202d51:	00 00 00 
  8004202d54:	ff d1                	callq  *%rcx
		}
        *pte = (pa + i) | perm | PTE_P;
  8004202d56:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004202d59:	48 63 d0             	movslq %eax,%rdx
  8004202d5c:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004202d60:	48 01 c2             	add    %rax,%rdx
  8004202d63:	8b 45 cc             	mov    -0x34(%rbp),%eax
  8004202d66:	48 98                	cltq   
  8004202d68:	48 09 d0             	or     %rdx,%rax
  8004202d6b:	48 83 c8 01          	or     $0x1,%rax
  8004202d6f:	48 89 c2             	mov    %rax,%rdx
  8004202d72:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202d76:	48 89 10             	mov    %rdx,(%rax)
static void boot_map_region(pml4e_t *pml4e, uintptr_t la, size_t size, physaddr_t pa, int perm) {
    pte_t *pte;
    int i;
    i = 0;

    for( i = 0; i < size; i += PGSIZE) {
  8004202d79:	81 45 fc 00 10 00 00 	addl   $0x1000,-0x4(%rbp)
  8004202d80:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004202d83:	48 98                	cltq   
  8004202d85:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  8004202d89:	0f 82 67 ff ff ff    	jb     8004202cf6 <boot_map_region+0x2f>
		}
        *pte = (pa + i) | perm | PTE_P;
    }


}
  8004202d8f:	c9                   	leaveq 
  8004202d90:	c3                   	retq   

0000008004202d91 <page_insert>:





int page_insert(pml4e_t *pml4e, struct PageInfo *pp, void *va, int perm) {
  8004202d91:	55                   	push   %rbp
  8004202d92:	48 89 e5             	mov    %rsp,%rbp
  8004202d95:	48 83 ec 30          	sub    $0x30,%rsp
  8004202d99:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004202d9d:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004202da1:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  8004202da5:	89 4d d4             	mov    %ecx,-0x2c(%rbp)

    pte_t *pte = pml4e_walk(pml4e, va, true);
  8004202da8:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  8004202dac:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202db0:	ba 01 00 00 00       	mov    $0x1,%edx
  8004202db5:	48 89 ce             	mov    %rcx,%rsi
  8004202db8:	48 89 c7             	mov    %rax,%rdi
  8004202dbb:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  8004202dc2:	00 00 00 
  8004202dc5:	ff d0                	callq  *%rax
  8004202dc7:	48 89 45 f8          	mov    %rax,-0x8(%rbp)

    if (!pte){
  8004202dcb:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004202dd0:	75 07                	jne    8004202dd9 <page_insert+0x48>
        return -E_NO_MEM;
  8004202dd2:	b8 fc ff ff ff       	mov    $0xfffffffc,%eax
  8004202dd7:	eb 73                	jmp    8004202e4c <page_insert+0xbb>
	}
    if (*pte & PTE_P){
  8004202dd9:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202ddd:	48 8b 00             	mov    (%rax),%rax
  8004202de0:	83 e0 01             	and    $0x1,%eax
  8004202de3:	48 85 c0             	test   %rax,%rax
  8004202de6:	74 1a                	je     8004202e02 <page_insert+0x71>
        page_remove(pml4e, va);
  8004202de8:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  8004202dec:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202df0:	48 89 d6             	mov    %rdx,%rsi
  8004202df3:	48 89 c7             	mov    %rax,%rdi
  8004202df6:	48 b8 c5 2e 20 04 80 	movabs $0x8004202ec5,%rax
  8004202dfd:	00 00 00 
  8004202e00:	ff d0                	callq  *%rax
	}

    pp->pp_ref++;
  8004202e02:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004202e06:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004202e0a:	8d 50 01             	lea    0x1(%rax),%edx
  8004202e0d:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004202e11:	66 89 50 08          	mov    %dx,0x8(%rax)
    *pte = (page2pa(pp) & ~0xFFF) | perm | PTE_P;
  8004202e15:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004202e19:	48 89 c7             	mov    %rax,%rdi
  8004202e1c:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004202e23:	00 00 00 
  8004202e26:	ff d0                	callq  *%rax
  8004202e28:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004202e2e:	48 89 c2             	mov    %rax,%rdx
  8004202e31:	8b 45 d4             	mov    -0x2c(%rbp),%eax
  8004202e34:	48 98                	cltq   
  8004202e36:	48 09 d0             	or     %rdx,%rax
  8004202e39:	48 83 c8 01          	or     $0x1,%rax
  8004202e3d:	48 89 c2             	mov    %rax,%rdx
  8004202e40:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202e44:	48 89 10             	mov    %rdx,(%rax)


    return 0;
  8004202e47:	b8 00 00 00 00       	mov    $0x0,%eax

}
  8004202e4c:	c9                   	leaveq 
  8004202e4d:	c3                   	retq   

0000008004202e4e <page_lookup>:



struct PageInfo *
page_lookup(pml4e_t *pml4e, void *va, pte_t **pte_store)
{
  8004202e4e:	55                   	push   %rbp
  8004202e4f:	48 89 e5             	mov    %rsp,%rbp
  8004202e52:	48 83 ec 30          	sub    $0x30,%rsp
  8004202e56:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004202e5a:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004202e5e:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)

    pte_t *pte = pml4e_walk(pml4e, va, true);
  8004202e62:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  8004202e66:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202e6a:	ba 01 00 00 00       	mov    $0x1,%edx
  8004202e6f:	48 89 ce             	mov    %rcx,%rsi
  8004202e72:	48 89 c7             	mov    %rax,%rdi
  8004202e75:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  8004202e7c:	00 00 00 
  8004202e7f:	ff d0                	callq  *%rax
  8004202e81:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    if (!pte){
  8004202e85:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004202e8a:	75 07                	jne    8004202e93 <page_lookup+0x45>
        return NULL;
  8004202e8c:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202e91:	eb 30                	jmp    8004202ec3 <page_lookup+0x75>
	}

    physaddr_t pa = (physaddr_t) *pte;
  8004202e93:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202e97:	48 8b 00             	mov    (%rax),%rax
  8004202e9a:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

    if (pte_store){
  8004202e9e:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  8004202ea3:	74 0b                	je     8004202eb0 <page_lookup+0x62>
        *pte_store = pte;
  8004202ea5:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004202ea9:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004202ead:	48 89 10             	mov    %rdx,(%rax)
	}

    return pa2page(pa);
  8004202eb0:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202eb4:	48 89 c7             	mov    %rax,%rdi
  8004202eb7:	48 b8 c4 14 20 04 80 	movabs $0x80042014c4,%rax
  8004202ebe:	00 00 00 
  8004202ec1:	ff d0                	callq  *%rax
}
  8004202ec3:	c9                   	leaveq 
  8004202ec4:	c3                   	retq   

0000008004202ec5 <page_remove>:

*/

void
page_remove(pde_t *pgdir, void *va)
{
  8004202ec5:	55                   	push   %rbp
  8004202ec6:	48 89 e5             	mov    %rsp,%rbp
  8004202ec9:	48 83 ec 20          	sub    $0x20,%rsp
  8004202ecd:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004202ed1:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
    struct PageInfo *pp;
    pte_t *pte;

    if ((pp = page_lookup(pgdir, va, &pte)) == NULL) {
  8004202ed5:	48 8d 55 f0          	lea    -0x10(%rbp),%rdx
  8004202ed9:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  8004202edd:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202ee1:	48 89 ce             	mov    %rcx,%rsi
  8004202ee4:	48 89 c7             	mov    %rax,%rdi
  8004202ee7:	48 b8 4e 2e 20 04 80 	movabs $0x8004202e4e,%rax
  8004202eee:	00 00 00 
  8004202ef1:	ff d0                	callq  *%rax
  8004202ef3:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004202ef7:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004202efc:	74 38                	je     8004202f36 <page_remove+0x71>
        return;
    }
    page_decref(pp);
  8004202efe:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202f02:	48 89 c7             	mov    %rax,%rdi
  8004202f05:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  8004202f0c:	00 00 00 
  8004202f0f:	ff d0                	callq  *%rax
    *pte = 0;
  8004202f11:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004202f15:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
    tlb_invalidate(pgdir, va);
  8004202f1c:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004202f20:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004202f24:	48 89 d6             	mov    %rdx,%rsi
  8004202f27:	48 89 c7             	mov    %rax,%rdi
  8004202f2a:	48 b8 38 2f 20 04 80 	movabs $0x8004202f38,%rax
  8004202f31:	00 00 00 
  8004202f34:	ff d0                	callq  *%rax
}
  8004202f36:	c9                   	leaveq 
  8004202f37:	c3                   	retq   

0000008004202f38 <tlb_invalidate>:
// Invalidate a TLB entry, but only if the page tables being
// edited are the ones currently in use by the processor.
//
void
tlb_invalidate(pml4e_t *pml4e, void *va)
{
  8004202f38:	55                   	push   %rbp
  8004202f39:	48 89 e5             	mov    %rsp,%rbp
  8004202f3c:	48 83 ec 20          	sub    $0x20,%rsp
  8004202f40:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004202f44:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004202f48:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004202f4c:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
}

static __inline void 
invlpg(void *addr)
{
	__asm __volatile("invlpg (%0)" : : "r" (addr) : "memory");
  8004202f50:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202f54:	0f 01 38             	invlpg (%rax)
    // Flush the entry only if we're modifying the current address space.
    // For now, there is only one address space, so always invalidate.
    invlpg(va);
}
  8004202f57:	c9                   	leaveq 
  8004202f58:	c3                   	retq   

0000008004202f59 <check_page_free_list>:
// Check that the pages on the page_free_list are reasonable.
//

static void
check_page_free_list(bool only_low_memory)
{
  8004202f59:	55                   	push   %rbp
  8004202f5a:	48 89 e5             	mov    %rsp,%rbp
  8004202f5d:	48 83 ec 60          	sub    $0x60,%rsp
  8004202f61:	89 f8                	mov    %edi,%eax
  8004202f63:	88 45 ac             	mov    %al,-0x54(%rbp)
    struct PageInfo *pp;
    unsigned pdx_limit = only_low_memory ? 1 : NPDENTRIES;
  8004202f66:	80 7d ac 00          	cmpb   $0x0,-0x54(%rbp)
  8004202f6a:	74 07                	je     8004202f73 <check_page_free_list+0x1a>
  8004202f6c:	b8 01 00 00 00       	mov    $0x1,%eax
  8004202f71:	eb 05                	jmp    8004202f78 <check_page_free_list+0x1f>
  8004202f73:	b8 00 02 00 00       	mov    $0x200,%eax
  8004202f78:	89 45 e4             	mov    %eax,-0x1c(%rbp)
    uint64_t nfree_basemem = 0, nfree_extmem = 0;
  8004202f7b:	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
  8004202f82:	00 
  8004202f83:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  8004202f8a:	00 
    void *first_free_page;

    if (!page_free_list)
  8004202f8b:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004202f92:	00 00 00 
  8004202f95:	48 8b 00             	mov    (%rax),%rax
  8004202f98:	48 85 c0             	test   %rax,%rax
  8004202f9b:	75 2a                	jne    8004202fc7 <check_page_free_list+0x6e>
        panic("'page_free_list' is a null pointer!");
  8004202f9d:	48 ba f0 e8 20 04 80 	movabs $0x800420e8f0,%rdx
  8004202fa4:	00 00 00 
  8004202fa7:	be 1f 03 00 00       	mov    $0x31f,%esi
  8004202fac:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004202fb3:	00 00 00 
  8004202fb6:	b8 00 00 00 00       	mov    $0x0,%eax
  8004202fbb:	48 b9 14 01 20 04 80 	movabs $0x8004200114,%rcx
  8004202fc2:	00 00 00 
  8004202fc5:	ff d1                	callq  *%rcx

    if (only_low_memory) {
  8004202fc7:	80 7d ac 00          	cmpb   $0x0,-0x54(%rbp)
  8004202fcb:	0f 84 a9 00 00 00    	je     800420307a <check_page_free_list+0x121>
        // Move pages with lower addresses first in the free
        // list, since entry_pgdir does not map all pages.
        struct PageInfo *pp1, *pp2;
        struct PageInfo **tp[2] = { &pp1, &pp2 };
  8004202fd1:	48 8d 45 d0          	lea    -0x30(%rbp),%rax
  8004202fd5:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
  8004202fd9:	48 8d 45 c8          	lea    -0x38(%rbp),%rax
  8004202fdd:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
        for (pp = page_free_list; pp; pp = pp->pp_link) {
  8004202fe1:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004202fe8:	00 00 00 
  8004202feb:	48 8b 00             	mov    (%rax),%rax
  8004202fee:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004202ff2:	eb 58                	jmp    800420304c <check_page_free_list+0xf3>
            int pagetype = PDX(page2pa(pp)) >= pdx_limit;
  8004202ff4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004202ff8:	48 89 c7             	mov    %rax,%rdi
  8004202ffb:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203002:	00 00 00 
  8004203005:	ff d0                	callq  *%rax
  8004203007:	48 c1 e8 15          	shr    $0x15,%rax
  800420300b:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004203010:	48 89 c2             	mov    %rax,%rdx
  8004203013:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  8004203016:	48 39 c2             	cmp    %rax,%rdx
  8004203019:	0f 93 c0             	setae  %al
  800420301c:	0f b6 c0             	movzbl %al,%eax
  800420301f:	89 45 e0             	mov    %eax,-0x20(%rbp)
            *tp[pagetype] = pp;
  8004203022:	8b 45 e0             	mov    -0x20(%rbp),%eax
  8004203025:	48 98                	cltq   
  8004203027:	48 8b 44 c5 b0       	mov    -0x50(%rbp,%rax,8),%rax
  800420302c:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004203030:	48 89 10             	mov    %rdx,(%rax)
            tp[pagetype] = &pp->pp_link;
  8004203033:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004203037:	8b 45 e0             	mov    -0x20(%rbp),%eax
  800420303a:	48 98                	cltq   
  800420303c:	48 89 54 c5 b0       	mov    %rdx,-0x50(%rbp,%rax,8)
    if (only_low_memory) {
        // Move pages with lower addresses first in the free
        // list, since entry_pgdir does not map all pages.
        struct PageInfo *pp1, *pp2;
        struct PageInfo **tp[2] = { &pp1, &pp2 };
        for (pp = page_free_list; pp; pp = pp->pp_link) {
  8004203041:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203045:	48 8b 00             	mov    (%rax),%rax
  8004203048:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420304c:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004203051:	75 a1                	jne    8004202ff4 <check_page_free_list+0x9b>
            int pagetype = PDX(page2pa(pp)) >= pdx_limit;
            *tp[pagetype] = pp;
            tp[pagetype] = &pp->pp_link;
        }
        *tp[1] = 0;
  8004203053:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004203057:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
        *tp[0] = pp2;
  800420305e:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  8004203062:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  8004203066:	48 89 10             	mov    %rdx,(%rax)
        page_free_list = pp1;
  8004203069:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420306d:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004203074:	00 00 00 
  8004203077:	48 89 10             	mov    %rdx,(%rax)
    }

    // if there's a page that shouldn't be on the free list,
    // try to make sure it eventually causes trouble.
    for (pp = page_free_list; pp; pp = pp->pp_link)
  800420307a:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004203081:	00 00 00 
  8004203084:	48 8b 00             	mov    (%rax),%rax
  8004203087:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420308b:	eb 5e                	jmp    80042030eb <check_page_free_list+0x192>
        if (PDX(page2pa(pp)) < pdx_limit)
  800420308d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203091:	48 89 c7             	mov    %rax,%rdi
  8004203094:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  800420309b:	00 00 00 
  800420309e:	ff d0                	callq  *%rax
  80042030a0:	48 c1 e8 15          	shr    $0x15,%rax
  80042030a4:	25 ff 01 00 00       	and    $0x1ff,%eax
  80042030a9:	48 89 c2             	mov    %rax,%rdx
  80042030ac:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  80042030af:	48 39 c2             	cmp    %rax,%rdx
  80042030b2:	73 2c                	jae    80042030e0 <check_page_free_list+0x187>
            memset(page2kva(pp), 0x97, 128);
  80042030b4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042030b8:	48 89 c7             	mov    %rax,%rdi
  80042030bb:	48 b8 35 15 20 04 80 	movabs $0x8004201535,%rax
  80042030c2:	00 00 00 
  80042030c5:	ff d0                	callq  *%rax
  80042030c7:	ba 80 00 00 00       	mov    $0x80,%edx
  80042030cc:	be 97 00 00 00       	mov    $0x97,%esi
  80042030d1:	48 89 c7             	mov    %rax,%rdi
  80042030d4:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  80042030db:	00 00 00 
  80042030de:	ff d0                	callq  *%rax
        page_free_list = pp1;
    }

    // if there's a page that shouldn't be on the free list,
    // try to make sure it eventually causes trouble.
    for (pp = page_free_list; pp; pp = pp->pp_link)
  80042030e0:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042030e4:	48 8b 00             	mov    (%rax),%rax
  80042030e7:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  80042030eb:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042030f0:	75 9b                	jne    800420308d <check_page_free_list+0x134>
        if (PDX(page2pa(pp)) < pdx_limit)
            memset(page2kva(pp), 0x97, 128);

    first_free_page = boot_alloc(0);
  80042030f2:	bf 00 00 00 00       	mov    $0x0,%edi
  80042030f7:	48 b8 5e 1e 20 04 80 	movabs $0x8004201e5e,%rax
  80042030fe:	00 00 00 
  8004203101:	ff d0                	callq  *%rax
  8004203103:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
    for (pp = page_free_list; pp; pp = pp->pp_link) {
  8004203107:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  800420310e:	00 00 00 
  8004203111:	48 8b 00             	mov    (%rax),%rax
  8004203114:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004203118:	e9 d0 02 00 00       	jmpq   80042033ed <check_page_free_list+0x494>
        // check that we didn't corrupt the free list itself
        assert(pp >= pages);
  800420311d:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  8004203124:	00 00 00 
  8004203127:	48 8b 00             	mov    (%rax),%rax
  800420312a:	48 39 45 f8          	cmp    %rax,-0x8(%rbp)
  800420312e:	73 35                	jae    8004203165 <check_page_free_list+0x20c>
  8004203130:	48 b9 14 e9 20 04 80 	movabs $0x800420e914,%rcx
  8004203137:	00 00 00 
  800420313a:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203141:	00 00 00 
  8004203144:	be 39 03 00 00       	mov    $0x339,%esi
  8004203149:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203150:	00 00 00 
  8004203153:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203158:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420315f:	00 00 00 
  8004203162:	41 ff d0             	callq  *%r8
        assert(pp < pages + npages);
  8004203165:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  800420316c:	00 00 00 
  800420316f:	48 8b 10             	mov    (%rax),%rdx
  8004203172:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004203179:	00 00 00 
  800420317c:	48 8b 00             	mov    (%rax),%rax
  800420317f:	48 c1 e0 04          	shl    $0x4,%rax
  8004203183:	48 01 d0             	add    %rdx,%rax
  8004203186:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  800420318a:	77 35                	ja     80042031c1 <check_page_free_list+0x268>
  800420318c:	48 b9 20 e9 20 04 80 	movabs $0x800420e920,%rcx
  8004203193:	00 00 00 
  8004203196:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420319d:	00 00 00 
  80042031a0:	be 3a 03 00 00       	mov    $0x33a,%esi
  80042031a5:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042031ac:	00 00 00 
  80042031af:	b8 00 00 00 00       	mov    $0x0,%eax
  80042031b4:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042031bb:	00 00 00 
  80042031be:	41 ff d0             	callq  *%r8
        assert(((char *) pp - (char *) pages) % sizeof(*pp) == 0);
  80042031c1:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  80042031c5:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  80042031cc:	00 00 00 
  80042031cf:	48 8b 00             	mov    (%rax),%rax
  80042031d2:	48 29 c2             	sub    %rax,%rdx
  80042031d5:	48 89 d0             	mov    %rdx,%rax
  80042031d8:	83 e0 0f             	and    $0xf,%eax
  80042031db:	48 85 c0             	test   %rax,%rax
  80042031de:	74 35                	je     8004203215 <check_page_free_list+0x2bc>
  80042031e0:	48 b9 38 e9 20 04 80 	movabs $0x800420e938,%rcx
  80042031e7:	00 00 00 
  80042031ea:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042031f1:	00 00 00 
  80042031f4:	be 3b 03 00 00       	mov    $0x33b,%esi
  80042031f9:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203200:	00 00 00 
  8004203203:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203208:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420320f:	00 00 00 
  8004203212:	41 ff d0             	callq  *%r8

        // check a few pages that shouldn't be on the free list
        assert(page2pa(pp) != 0);
  8004203215:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203219:	48 89 c7             	mov    %rax,%rdi
  800420321c:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203223:	00 00 00 
  8004203226:	ff d0                	callq  *%rax
  8004203228:	48 85 c0             	test   %rax,%rax
  800420322b:	75 35                	jne    8004203262 <check_page_free_list+0x309>
  800420322d:	48 b9 6a e9 20 04 80 	movabs $0x800420e96a,%rcx
  8004203234:	00 00 00 
  8004203237:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420323e:	00 00 00 
  8004203241:	be 3e 03 00 00       	mov    $0x33e,%esi
  8004203246:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420324d:	00 00 00 
  8004203250:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203255:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420325c:	00 00 00 
  800420325f:	41 ff d0             	callq  *%r8
        assert(page2pa(pp) != IOPHYSMEM);
  8004203262:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203266:	48 89 c7             	mov    %rax,%rdi
  8004203269:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203270:	00 00 00 
  8004203273:	ff d0                	callq  *%rax
  8004203275:	48 3d 00 00 0a 00    	cmp    $0xa0000,%rax
  800420327b:	75 35                	jne    80042032b2 <check_page_free_list+0x359>
  800420327d:	48 b9 7b e9 20 04 80 	movabs $0x800420e97b,%rcx
  8004203284:	00 00 00 
  8004203287:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420328e:	00 00 00 
  8004203291:	be 3f 03 00 00       	mov    $0x33f,%esi
  8004203296:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420329d:	00 00 00 
  80042032a0:	b8 00 00 00 00       	mov    $0x0,%eax
  80042032a5:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042032ac:	00 00 00 
  80042032af:	41 ff d0             	callq  *%r8
        assert(page2pa(pp) != EXTPHYSMEM - PGSIZE);
  80042032b2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042032b6:	48 89 c7             	mov    %rax,%rdi
  80042032b9:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  80042032c0:	00 00 00 
  80042032c3:	ff d0                	callq  *%rax
  80042032c5:	48 3d 00 f0 0f 00    	cmp    $0xff000,%rax
  80042032cb:	75 35                	jne    8004203302 <check_page_free_list+0x3a9>
  80042032cd:	48 b9 98 e9 20 04 80 	movabs $0x800420e998,%rcx
  80042032d4:	00 00 00 
  80042032d7:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042032de:	00 00 00 
  80042032e1:	be 40 03 00 00       	mov    $0x340,%esi
  80042032e6:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042032ed:	00 00 00 
  80042032f0:	b8 00 00 00 00       	mov    $0x0,%eax
  80042032f5:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042032fc:	00 00 00 
  80042032ff:	41 ff d0             	callq  *%r8
        assert(page2pa(pp) != EXTPHYSMEM);
  8004203302:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203306:	48 89 c7             	mov    %rax,%rdi
  8004203309:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203310:	00 00 00 
  8004203313:	ff d0                	callq  *%rax
  8004203315:	48 3d 00 00 10 00    	cmp    $0x100000,%rax
  800420331b:	75 35                	jne    8004203352 <check_page_free_list+0x3f9>
  800420331d:	48 b9 bb e9 20 04 80 	movabs $0x800420e9bb,%rcx
  8004203324:	00 00 00 
  8004203327:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420332e:	00 00 00 
  8004203331:	be 41 03 00 00       	mov    $0x341,%esi
  8004203336:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420333d:	00 00 00 
  8004203340:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203345:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420334c:	00 00 00 
  800420334f:	41 ff d0             	callq  *%r8
        assert(page2pa(pp) < EXTPHYSMEM || page2kva(pp) >= first_free_page);
  8004203352:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203356:	48 89 c7             	mov    %rax,%rdi
  8004203359:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203360:	00 00 00 
  8004203363:	ff d0                	callq  *%rax
  8004203365:	48 3d ff ff 0f 00    	cmp    $0xfffff,%rax
  800420336b:	76 4e                	jbe    80042033bb <check_page_free_list+0x462>
  800420336d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203371:	48 89 c7             	mov    %rax,%rdi
  8004203374:	48 b8 35 15 20 04 80 	movabs $0x8004201535,%rax
  800420337b:	00 00 00 
  800420337e:	ff d0                	callq  *%rax
  8004203380:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  8004203384:	73 35                	jae    80042033bb <check_page_free_list+0x462>
  8004203386:	48 b9 d8 e9 20 04 80 	movabs $0x800420e9d8,%rcx
  800420338d:	00 00 00 
  8004203390:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203397:	00 00 00 
  800420339a:	be 42 03 00 00       	mov    $0x342,%esi
  800420339f:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042033a6:	00 00 00 
  80042033a9:	b8 00 00 00 00       	mov    $0x0,%eax
  80042033ae:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042033b5:	00 00 00 
  80042033b8:	41 ff d0             	callq  *%r8

        if (page2pa(pp) < EXTPHYSMEM)
  80042033bb:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042033bf:	48 89 c7             	mov    %rax,%rdi
  80042033c2:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  80042033c9:	00 00 00 
  80042033cc:	ff d0                	callq  *%rax
  80042033ce:	48 3d ff ff 0f 00    	cmp    $0xfffff,%rax
  80042033d4:	77 07                	ja     80042033dd <check_page_free_list+0x484>
            ++nfree_basemem;
  80042033d6:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
  80042033db:	eb 05                	jmp    80042033e2 <check_page_free_list+0x489>
        else
            ++nfree_extmem;
  80042033dd:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
    for (pp = page_free_list; pp; pp = pp->pp_link)
        if (PDX(page2pa(pp)) < pdx_limit)
            memset(page2kva(pp), 0x97, 128);

    first_free_page = boot_alloc(0);
    for (pp = page_free_list; pp; pp = pp->pp_link) {
  80042033e2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042033e6:	48 8b 00             	mov    (%rax),%rax
  80042033e9:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  80042033ed:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042033f2:	0f 85 25 fd ff ff    	jne    800420311d <check_page_free_list+0x1c4>
            ++nfree_basemem;
        else
            ++nfree_extmem;
    }

    assert(nfree_extmem > 0);
  80042033f8:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  80042033fd:	75 35                	jne    8004203434 <check_page_free_list+0x4db>
  80042033ff:	48 b9 14 ea 20 04 80 	movabs $0x800420ea14,%rcx
  8004203406:	00 00 00 
  8004203409:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203410:	00 00 00 
  8004203413:	be 4a 03 00 00       	mov    $0x34a,%esi
  8004203418:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420341f:	00 00 00 
  8004203422:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203427:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420342e:	00 00 00 
  8004203431:	41 ff d0             	callq  *%r8
}
  8004203434:	c9                   	leaveq 
  8004203435:	c3                   	retq   

0000008004203436 <check_page_alloc>:
// Check the physical page allocator (page_alloc(), page_free(),
// and page_init()).
//
static void
check_page_alloc(void)
{
  8004203436:	55                   	push   %rbp
  8004203437:	48 89 e5             	mov    %rsp,%rbp
  800420343a:	48 83 ec 40          	sub    $0x40,%rsp
    int i;

    // if there's a page that shouldn't be on
    // the free list, try to make sure it
    // eventually causes trouble.
    for (pp0 = page_free_list, nfree = 0; pp0; pp0 = pp0->pp_link) {
  800420343e:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004203445:	00 00 00 
  8004203448:	48 8b 00             	mov    (%rax),%rax
  800420344b:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420344f:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%rbp)
  8004203456:	eb 37                	jmp    800420348f <check_page_alloc+0x59>
        memset(page2kva(pp0), 0x97, PGSIZE);
  8004203458:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420345c:	48 89 c7             	mov    %rax,%rdi
  800420345f:	48 b8 35 15 20 04 80 	movabs $0x8004201535,%rax
  8004203466:	00 00 00 
  8004203469:	ff d0                	callq  *%rax
  800420346b:	ba 00 10 00 00       	mov    $0x1000,%edx
  8004203470:	be 97 00 00 00       	mov    $0x97,%esi
  8004203475:	48 89 c7             	mov    %rax,%rdi
  8004203478:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420347f:	00 00 00 
  8004203482:	ff d0                	callq  *%rax
    int i;

    // if there's a page that shouldn't be on
    // the free list, try to make sure it
    // eventually causes trouble.
    for (pp0 = page_free_list, nfree = 0; pp0; pp0 = pp0->pp_link) {
  8004203484:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203488:	48 8b 00             	mov    (%rax),%rax
  800420348b:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420348f:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004203494:	75 c2                	jne    8004203458 <check_page_alloc+0x22>
        memset(page2kva(pp0), 0x97, PGSIZE);
    }

    for (pp0 = page_free_list, nfree = 0; pp0; pp0 = pp0->pp_link) {
  8004203496:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  800420349d:	00 00 00 
  80042034a0:	48 8b 00             	mov    (%rax),%rax
  80042034a3:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  80042034a7:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%rbp)
  80042034ae:	e9 ec 01 00 00       	jmpq   800420369f <check_page_alloc+0x269>
        // check that we didn't corrupt the free list itself
        assert(pp0 >= pages);
  80042034b3:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  80042034ba:	00 00 00 
  80042034bd:	48 8b 00             	mov    (%rax),%rax
  80042034c0:	48 39 45 f8          	cmp    %rax,-0x8(%rbp)
  80042034c4:	73 35                	jae    80042034fb <check_page_alloc+0xc5>
  80042034c6:	48 b9 25 ea 20 04 80 	movabs $0x800420ea25,%rcx
  80042034cd:	00 00 00 
  80042034d0:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042034d7:	00 00 00 
  80042034da:	be 64 03 00 00       	mov    $0x364,%esi
  80042034df:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042034e6:	00 00 00 
  80042034e9:	b8 00 00 00 00       	mov    $0x0,%eax
  80042034ee:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042034f5:	00 00 00 
  80042034f8:	41 ff d0             	callq  *%r8
        assert(pp0 < pages + npages);
  80042034fb:	48 b8 90 2d 22 04 80 	movabs $0x8004222d90,%rax
  8004203502:	00 00 00 
  8004203505:	48 8b 10             	mov    (%rax),%rdx
  8004203508:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  800420350f:	00 00 00 
  8004203512:	48 8b 00             	mov    (%rax),%rax
  8004203515:	48 c1 e0 04          	shl    $0x4,%rax
  8004203519:	48 01 d0             	add    %rdx,%rax
  800420351c:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  8004203520:	77 35                	ja     8004203557 <check_page_alloc+0x121>
  8004203522:	48 b9 32 ea 20 04 80 	movabs $0x800420ea32,%rcx
  8004203529:	00 00 00 
  800420352c:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203533:	00 00 00 
  8004203536:	be 65 03 00 00       	mov    $0x365,%esi
  800420353b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203542:	00 00 00 
  8004203545:	b8 00 00 00 00       	mov    $0x0,%eax
  800420354a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203551:	00 00 00 
  8004203554:	41 ff d0             	callq  *%r8

        // check a few pages that shouldn't be on the free list
        assert(page2pa(pp0) != 0);
  8004203557:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420355b:	48 89 c7             	mov    %rax,%rdi
  800420355e:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203565:	00 00 00 
  8004203568:	ff d0                	callq  *%rax
  800420356a:	48 85 c0             	test   %rax,%rax
  800420356d:	75 35                	jne    80042035a4 <check_page_alloc+0x16e>
  800420356f:	48 b9 47 ea 20 04 80 	movabs $0x800420ea47,%rcx
  8004203576:	00 00 00 
  8004203579:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203580:	00 00 00 
  8004203583:	be 68 03 00 00       	mov    $0x368,%esi
  8004203588:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420358f:	00 00 00 
  8004203592:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203597:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420359e:	00 00 00 
  80042035a1:	41 ff d0             	callq  *%r8
        assert(page2pa(pp0) != IOPHYSMEM);
  80042035a4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042035a8:	48 89 c7             	mov    %rax,%rdi
  80042035ab:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  80042035b2:	00 00 00 
  80042035b5:	ff d0                	callq  *%rax
  80042035b7:	48 3d 00 00 0a 00    	cmp    $0xa0000,%rax
  80042035bd:	75 35                	jne    80042035f4 <check_page_alloc+0x1be>
  80042035bf:	48 b9 59 ea 20 04 80 	movabs $0x800420ea59,%rcx
  80042035c6:	00 00 00 
  80042035c9:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042035d0:	00 00 00 
  80042035d3:	be 69 03 00 00       	mov    $0x369,%esi
  80042035d8:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042035df:	00 00 00 
  80042035e2:	b8 00 00 00 00       	mov    $0x0,%eax
  80042035e7:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042035ee:	00 00 00 
  80042035f1:	41 ff d0             	callq  *%r8
        assert(page2pa(pp0) != EXTPHYSMEM - PGSIZE);
  80042035f4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042035f8:	48 89 c7             	mov    %rax,%rdi
  80042035fb:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203602:	00 00 00 
  8004203605:	ff d0                	callq  *%rax
  8004203607:	48 3d 00 f0 0f 00    	cmp    $0xff000,%rax
  800420360d:	75 35                	jne    8004203644 <check_page_alloc+0x20e>
  800420360f:	48 b9 78 ea 20 04 80 	movabs $0x800420ea78,%rcx
  8004203616:	00 00 00 
  8004203619:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203620:	00 00 00 
  8004203623:	be 6a 03 00 00       	mov    $0x36a,%esi
  8004203628:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420362f:	00 00 00 
  8004203632:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203637:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420363e:	00 00 00 
  8004203641:	41 ff d0             	callq  *%r8
        assert(page2pa(pp0) != EXTPHYSMEM);
  8004203644:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203648:	48 89 c7             	mov    %rax,%rdi
  800420364b:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203652:	00 00 00 
  8004203655:	ff d0                	callq  *%rax
  8004203657:	48 3d 00 00 10 00    	cmp    $0x100000,%rax
  800420365d:	75 35                	jne    8004203694 <check_page_alloc+0x25e>
  800420365f:	48 b9 9c ea 20 04 80 	movabs $0x800420ea9c,%rcx
  8004203666:	00 00 00 
  8004203669:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203670:	00 00 00 
  8004203673:	be 6b 03 00 00       	mov    $0x36b,%esi
  8004203678:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420367f:	00 00 00 
  8004203682:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203687:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420368e:	00 00 00 
  8004203691:	41 ff d0             	callq  *%r8
    // eventually causes trouble.
    for (pp0 = page_free_list, nfree = 0; pp0; pp0 = pp0->pp_link) {
        memset(page2kva(pp0), 0x97, PGSIZE);
    }

    for (pp0 = page_free_list, nfree = 0; pp0; pp0 = pp0->pp_link) {
  8004203694:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203698:	48 8b 00             	mov    (%rax),%rax
  800420369b:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420369f:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042036a4:	0f 85 09 fe ff ff    	jne    80042034b3 <check_page_alloc+0x7d>
        assert(page2pa(pp0) != IOPHYSMEM);
        assert(page2pa(pp0) != EXTPHYSMEM - PGSIZE);
        assert(page2pa(pp0) != EXTPHYSMEM);
    }
    // should be able to allocate three pages
    pp0 = pp1 = pp2 = 0;
  80042036aa:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  80042036b1:	00 
  80042036b2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042036b6:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  80042036ba:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042036be:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    assert((pp0 = page_alloc(0)));
  80042036c2:	bf 00 00 00 00       	mov    $0x0,%edi
  80042036c7:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  80042036ce:	00 00 00 
  80042036d1:	ff d0                	callq  *%rax
  80042036d3:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  80042036d7:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042036dc:	75 35                	jne    8004203713 <check_page_alloc+0x2dd>
  80042036de:	48 b9 b7 ea 20 04 80 	movabs $0x800420eab7,%rcx
  80042036e5:	00 00 00 
  80042036e8:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042036ef:	00 00 00 
  80042036f2:	be 6f 03 00 00       	mov    $0x36f,%esi
  80042036f7:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042036fe:	00 00 00 
  8004203701:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203706:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420370d:	00 00 00 
  8004203710:	41 ff d0             	callq  *%r8
    assert((pp1 = page_alloc(0)));
  8004203713:	bf 00 00 00 00       	mov    $0x0,%edi
  8004203718:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  800420371f:	00 00 00 
  8004203722:	ff d0                	callq  *%rax
  8004203724:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  8004203728:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  800420372d:	75 35                	jne    8004203764 <check_page_alloc+0x32e>
  800420372f:	48 b9 cd ea 20 04 80 	movabs $0x800420eacd,%rcx
  8004203736:	00 00 00 
  8004203739:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203740:	00 00 00 
  8004203743:	be 70 03 00 00       	mov    $0x370,%esi
  8004203748:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420374f:	00 00 00 
  8004203752:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203757:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420375e:	00 00 00 
  8004203761:	41 ff d0             	callq  *%r8
    assert((pp2 = page_alloc(0)));
  8004203764:	bf 00 00 00 00       	mov    $0x0,%edi
  8004203769:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004203770:	00 00 00 
  8004203773:	ff d0                	callq  *%rax
  8004203775:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
  8004203779:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  800420377e:	75 35                	jne    80042037b5 <check_page_alloc+0x37f>
  8004203780:	48 b9 e3 ea 20 04 80 	movabs $0x800420eae3,%rcx
  8004203787:	00 00 00 
  800420378a:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203791:	00 00 00 
  8004203794:	be 71 03 00 00       	mov    $0x371,%esi
  8004203799:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042037a0:	00 00 00 
  80042037a3:	b8 00 00 00 00       	mov    $0x0,%eax
  80042037a8:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042037af:	00 00 00 
  80042037b2:	41 ff d0             	callq  *%r8
    assert(pp0);
  80042037b5:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  80042037ba:	75 35                	jne    80042037f1 <check_page_alloc+0x3bb>
  80042037bc:	48 b9 f9 ea 20 04 80 	movabs $0x800420eaf9,%rcx
  80042037c3:	00 00 00 
  80042037c6:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042037cd:	00 00 00 
  80042037d0:	be 72 03 00 00       	mov    $0x372,%esi
  80042037d5:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042037dc:	00 00 00 
  80042037df:	b8 00 00 00 00       	mov    $0x0,%eax
  80042037e4:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042037eb:	00 00 00 
  80042037ee:	41 ff d0             	callq  *%r8
    assert(pp1 && pp1 != pp0);
  80042037f1:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  80042037f6:	74 0a                	je     8004203802 <check_page_alloc+0x3cc>
  80042037f8:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042037fc:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  8004203800:	75 35                	jne    8004203837 <check_page_alloc+0x401>
  8004203802:	48 b9 fd ea 20 04 80 	movabs $0x800420eafd,%rcx
  8004203809:	00 00 00 
  800420380c:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203813:	00 00 00 
  8004203816:	be 73 03 00 00       	mov    $0x373,%esi
  800420381b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203822:	00 00 00 
  8004203825:	b8 00 00 00 00       	mov    $0x0,%eax
  800420382a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203831:	00 00 00 
  8004203834:	41 ff d0             	callq  *%r8
    assert(pp2 && pp2 != pp1 && pp2 != pp0);
  8004203837:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  800420383c:	74 14                	je     8004203852 <check_page_alloc+0x41c>
  800420383e:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203842:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  8004203846:	74 0a                	je     8004203852 <check_page_alloc+0x41c>
  8004203848:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420384c:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  8004203850:	75 35                	jne    8004203887 <check_page_alloc+0x451>
  8004203852:	48 b9 10 eb 20 04 80 	movabs $0x800420eb10,%rcx
  8004203859:	00 00 00 
  800420385c:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203863:	00 00 00 
  8004203866:	be 74 03 00 00       	mov    $0x374,%esi
  800420386b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203872:	00 00 00 
  8004203875:	b8 00 00 00 00       	mov    $0x0,%eax
  800420387a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203881:	00 00 00 
  8004203884:	41 ff d0             	callq  *%r8
    assert(page2pa(pp0) < npages*PGSIZE);
  8004203887:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420388b:	48 89 c7             	mov    %rax,%rdi
  800420388e:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203895:	00 00 00 
  8004203898:	ff d0                	callq  *%rax
  800420389a:	48 ba 88 2d 22 04 80 	movabs $0x8004222d88,%rdx
  80042038a1:	00 00 00 
  80042038a4:	48 8b 12             	mov    (%rdx),%rdx
  80042038a7:	48 c1 e2 0c          	shl    $0xc,%rdx
  80042038ab:	48 39 d0             	cmp    %rdx,%rax
  80042038ae:	72 35                	jb     80042038e5 <check_page_alloc+0x4af>
  80042038b0:	48 b9 30 eb 20 04 80 	movabs $0x800420eb30,%rcx
  80042038b7:	00 00 00 
  80042038ba:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042038c1:	00 00 00 
  80042038c4:	be 75 03 00 00       	mov    $0x375,%esi
  80042038c9:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042038d0:	00 00 00 
  80042038d3:	b8 00 00 00 00       	mov    $0x0,%eax
  80042038d8:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042038df:	00 00 00 
  80042038e2:	41 ff d0             	callq  *%r8
    assert(page2pa(pp1) < npages*PGSIZE);
  80042038e5:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042038e9:	48 89 c7             	mov    %rax,%rdi
  80042038ec:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  80042038f3:	00 00 00 
  80042038f6:	ff d0                	callq  *%rax
  80042038f8:	48 ba 88 2d 22 04 80 	movabs $0x8004222d88,%rdx
  80042038ff:	00 00 00 
  8004203902:	48 8b 12             	mov    (%rdx),%rdx
  8004203905:	48 c1 e2 0c          	shl    $0xc,%rdx
  8004203909:	48 39 d0             	cmp    %rdx,%rax
  800420390c:	72 35                	jb     8004203943 <check_page_alloc+0x50d>
  800420390e:	48 b9 4d eb 20 04 80 	movabs $0x800420eb4d,%rcx
  8004203915:	00 00 00 
  8004203918:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420391f:	00 00 00 
  8004203922:	be 76 03 00 00       	mov    $0x376,%esi
  8004203927:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420392e:	00 00 00 
  8004203931:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203936:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420393d:	00 00 00 
  8004203940:	41 ff d0             	callq  *%r8
    assert(page2pa(pp2) < npages*PGSIZE);
  8004203943:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203947:	48 89 c7             	mov    %rax,%rdi
  800420394a:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004203951:	00 00 00 
  8004203954:	ff d0                	callq  *%rax
  8004203956:	48 ba 88 2d 22 04 80 	movabs $0x8004222d88,%rdx
  800420395d:	00 00 00 
  8004203960:	48 8b 12             	mov    (%rdx),%rdx
  8004203963:	48 c1 e2 0c          	shl    $0xc,%rdx
  8004203967:	48 39 d0             	cmp    %rdx,%rax
  800420396a:	72 35                	jb     80042039a1 <check_page_alloc+0x56b>
  800420396c:	48 b9 6a eb 20 04 80 	movabs $0x800420eb6a,%rcx
  8004203973:	00 00 00 
  8004203976:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420397d:	00 00 00 
  8004203980:	be 77 03 00 00       	mov    $0x377,%esi
  8004203985:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420398c:	00 00 00 
  800420398f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203994:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420399b:	00 00 00 
  800420399e:	41 ff d0             	callq  *%r8

    // temporarily steal the rest of the free pages
    fl = page_free_list;
  80042039a1:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  80042039a8:	00 00 00 
  80042039ab:	48 8b 00             	mov    (%rax),%rax
  80042039ae:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
    page_free_list = 0;
  80042039b2:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  80042039b9:	00 00 00 
  80042039bc:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)

    // should be no free memory
    assert(!page_alloc(0));
  80042039c3:	bf 00 00 00 00       	mov    $0x0,%edi
  80042039c8:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  80042039cf:	00 00 00 
  80042039d2:	ff d0                	callq  *%rax
  80042039d4:	48 85 c0             	test   %rax,%rax
  80042039d7:	74 35                	je     8004203a0e <check_page_alloc+0x5d8>
  80042039d9:	48 b9 87 eb 20 04 80 	movabs $0x800420eb87,%rcx
  80042039e0:	00 00 00 
  80042039e3:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042039ea:	00 00 00 
  80042039ed:	be 7e 03 00 00       	mov    $0x37e,%esi
  80042039f2:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042039f9:	00 00 00 
  80042039fc:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203a01:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203a08:	00 00 00 
  8004203a0b:	41 ff d0             	callq  *%r8

    // free and re-allocate?
    page_free(pp0);
  8004203a0e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203a12:	48 89 c7             	mov    %rax,%rdi
  8004203a15:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004203a1c:	00 00 00 
  8004203a1f:	ff d0                	callq  *%rax
    page_free(pp1);
  8004203a21:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004203a25:	48 89 c7             	mov    %rax,%rdi
  8004203a28:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004203a2f:	00 00 00 
  8004203a32:	ff d0                	callq  *%rax
    page_free(pp2);
  8004203a34:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203a38:	48 89 c7             	mov    %rax,%rdi
  8004203a3b:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004203a42:	00 00 00 
  8004203a45:	ff d0                	callq  *%rax
    pp0 = pp1 = pp2 = 0;
  8004203a47:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  8004203a4e:	00 
  8004203a4f:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203a53:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  8004203a57:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004203a5b:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
    assert((pp0 = page_alloc(0)));
  8004203a5f:	bf 00 00 00 00       	mov    $0x0,%edi
  8004203a64:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004203a6b:	00 00 00 
  8004203a6e:	ff d0                	callq  *%rax
  8004203a70:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004203a74:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004203a79:	75 35                	jne    8004203ab0 <check_page_alloc+0x67a>
  8004203a7b:	48 b9 b7 ea 20 04 80 	movabs $0x800420eab7,%rcx
  8004203a82:	00 00 00 
  8004203a85:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203a8c:	00 00 00 
  8004203a8f:	be 85 03 00 00       	mov    $0x385,%esi
  8004203a94:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203a9b:	00 00 00 
  8004203a9e:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203aa3:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203aaa:	00 00 00 
  8004203aad:	41 ff d0             	callq  *%r8
    assert((pp1 = page_alloc(0)));
  8004203ab0:	bf 00 00 00 00       	mov    $0x0,%edi
  8004203ab5:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004203abc:	00 00 00 
  8004203abf:	ff d0                	callq  *%rax
  8004203ac1:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  8004203ac5:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  8004203aca:	75 35                	jne    8004203b01 <check_page_alloc+0x6cb>
  8004203acc:	48 b9 cd ea 20 04 80 	movabs $0x800420eacd,%rcx
  8004203ad3:	00 00 00 
  8004203ad6:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203add:	00 00 00 
  8004203ae0:	be 86 03 00 00       	mov    $0x386,%esi
  8004203ae5:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203aec:	00 00 00 
  8004203aef:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203af4:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203afb:	00 00 00 
  8004203afe:	41 ff d0             	callq  *%r8
    assert((pp2 = page_alloc(0)));
  8004203b01:	bf 00 00 00 00       	mov    $0x0,%edi
  8004203b06:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004203b0d:	00 00 00 
  8004203b10:	ff d0                	callq  *%rax
  8004203b12:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
  8004203b16:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004203b1b:	75 35                	jne    8004203b52 <check_page_alloc+0x71c>
  8004203b1d:	48 b9 e3 ea 20 04 80 	movabs $0x800420eae3,%rcx
  8004203b24:	00 00 00 
  8004203b27:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203b2e:	00 00 00 
  8004203b31:	be 87 03 00 00       	mov    $0x387,%esi
  8004203b36:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203b3d:	00 00 00 
  8004203b40:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203b45:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203b4c:	00 00 00 
  8004203b4f:	41 ff d0             	callq  *%r8
    assert(pp0);
  8004203b52:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004203b57:	75 35                	jne    8004203b8e <check_page_alloc+0x758>
  8004203b59:	48 b9 f9 ea 20 04 80 	movabs $0x800420eaf9,%rcx
  8004203b60:	00 00 00 
  8004203b63:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203b6a:	00 00 00 
  8004203b6d:	be 88 03 00 00       	mov    $0x388,%esi
  8004203b72:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203b79:	00 00 00 
  8004203b7c:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203b81:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203b88:	00 00 00 
  8004203b8b:	41 ff d0             	callq  *%r8
    assert(pp1 && pp1 != pp0);
  8004203b8e:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  8004203b93:	74 0a                	je     8004203b9f <check_page_alloc+0x769>
  8004203b95:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004203b99:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  8004203b9d:	75 35                	jne    8004203bd4 <check_page_alloc+0x79e>
  8004203b9f:	48 b9 fd ea 20 04 80 	movabs $0x800420eafd,%rcx
  8004203ba6:	00 00 00 
  8004203ba9:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203bb0:	00 00 00 
  8004203bb3:	be 89 03 00 00       	mov    $0x389,%esi
  8004203bb8:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203bbf:	00 00 00 
  8004203bc2:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203bc7:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203bce:	00 00 00 
  8004203bd1:	41 ff d0             	callq  *%r8
    assert(pp2 && pp2 != pp1 && pp2 != pp0);
  8004203bd4:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004203bd9:	74 14                	je     8004203bef <check_page_alloc+0x7b9>
  8004203bdb:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203bdf:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  8004203be3:	74 0a                	je     8004203bef <check_page_alloc+0x7b9>
  8004203be5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203be9:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  8004203bed:	75 35                	jne    8004203c24 <check_page_alloc+0x7ee>
  8004203bef:	48 b9 10 eb 20 04 80 	movabs $0x800420eb10,%rcx
  8004203bf6:	00 00 00 
  8004203bf9:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203c00:	00 00 00 
  8004203c03:	be 8a 03 00 00       	mov    $0x38a,%esi
  8004203c08:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203c0f:	00 00 00 
  8004203c12:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203c17:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203c1e:	00 00 00 
  8004203c21:	41 ff d0             	callq  *%r8
    assert(!page_alloc(0));
  8004203c24:	bf 00 00 00 00       	mov    $0x0,%edi
  8004203c29:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004203c30:	00 00 00 
  8004203c33:	ff d0                	callq  *%rax
  8004203c35:	48 85 c0             	test   %rax,%rax
  8004203c38:	74 35                	je     8004203c6f <check_page_alloc+0x839>
  8004203c3a:	48 b9 87 eb 20 04 80 	movabs $0x800420eb87,%rcx
  8004203c41:	00 00 00 
  8004203c44:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203c4b:	00 00 00 
  8004203c4e:	be 8b 03 00 00       	mov    $0x38b,%esi
  8004203c53:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203c5a:	00 00 00 
  8004203c5d:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203c62:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203c69:	00 00 00 
  8004203c6c:	41 ff d0             	callq  *%r8

    // test flags
    memset(page2kva(pp0), 1, PGSIZE);
  8004203c6f:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203c73:	48 89 c7             	mov    %rax,%rdi
  8004203c76:	48 b8 35 15 20 04 80 	movabs $0x8004201535,%rax
  8004203c7d:	00 00 00 
  8004203c80:	ff d0                	callq  *%rax
  8004203c82:	ba 00 10 00 00       	mov    $0x1000,%edx
  8004203c87:	be 01 00 00 00       	mov    $0x1,%esi
  8004203c8c:	48 89 c7             	mov    %rax,%rdi
  8004203c8f:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  8004203c96:	00 00 00 
  8004203c99:	ff d0                	callq  *%rax
    page_free(pp0);
  8004203c9b:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203c9f:	48 89 c7             	mov    %rax,%rdi
  8004203ca2:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004203ca9:	00 00 00 
  8004203cac:	ff d0                	callq  *%rax
    assert((pp = page_alloc(ALLOC_ZERO)));
  8004203cae:	bf 01 00 00 00       	mov    $0x1,%edi
  8004203cb3:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004203cba:	00 00 00 
  8004203cbd:	ff d0                	callq  *%rax
  8004203cbf:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
  8004203cc3:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  8004203cc8:	75 35                	jne    8004203cff <check_page_alloc+0x8c9>
  8004203cca:	48 b9 96 eb 20 04 80 	movabs $0x800420eb96,%rcx
  8004203cd1:	00 00 00 
  8004203cd4:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203cdb:	00 00 00 
  8004203cde:	be 90 03 00 00       	mov    $0x390,%esi
  8004203ce3:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203cea:	00 00 00 
  8004203ced:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203cf2:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203cf9:	00 00 00 
  8004203cfc:	41 ff d0             	callq  *%r8
    assert(pp && pp0 == pp);
  8004203cff:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  8004203d04:	74 0a                	je     8004203d10 <check_page_alloc+0x8da>
  8004203d06:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203d0a:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  8004203d0e:	74 35                	je     8004203d45 <check_page_alloc+0x90f>
  8004203d10:	48 b9 b4 eb 20 04 80 	movabs $0x800420ebb4,%rcx
  8004203d17:	00 00 00 
  8004203d1a:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203d21:	00 00 00 
  8004203d24:	be 91 03 00 00       	mov    $0x391,%esi
  8004203d29:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203d30:	00 00 00 
  8004203d33:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203d38:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203d3f:	00 00 00 
  8004203d42:	41 ff d0             	callq  *%r8
    c = page2kva(pp);
  8004203d45:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004203d49:	48 89 c7             	mov    %rax,%rdi
  8004203d4c:	48 b8 35 15 20 04 80 	movabs $0x8004201535,%rax
  8004203d53:	00 00 00 
  8004203d56:	ff d0                	callq  *%rax
  8004203d58:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
    for (i = 0; i < PGSIZE; i++)
  8004203d5c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
  8004203d63:	eb 4d                	jmp    8004203db2 <check_page_alloc+0x97c>
        assert(c[i] == 0);
  8004203d65:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004203d68:	48 63 d0             	movslq %eax,%rdx
  8004203d6b:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004203d6f:	48 01 d0             	add    %rdx,%rax
  8004203d72:	0f b6 00             	movzbl (%rax),%eax
  8004203d75:	84 c0                	test   %al,%al
  8004203d77:	74 35                	je     8004203dae <check_page_alloc+0x978>
  8004203d79:	48 b9 c4 eb 20 04 80 	movabs $0x800420ebc4,%rcx
  8004203d80:	00 00 00 
  8004203d83:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203d8a:	00 00 00 
  8004203d8d:	be 94 03 00 00       	mov    $0x394,%esi
  8004203d92:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203d99:	00 00 00 
  8004203d9c:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203da1:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203da8:	00 00 00 
  8004203dab:	41 ff d0             	callq  *%r8
    memset(page2kva(pp0), 1, PGSIZE);
    page_free(pp0);
    assert((pp = page_alloc(ALLOC_ZERO)));
    assert(pp && pp0 == pp);
    c = page2kva(pp);
    for (i = 0; i < PGSIZE; i++)
  8004203dae:	83 45 f4 01          	addl   $0x1,-0xc(%rbp)
  8004203db2:	81 7d f4 ff 0f 00 00 	cmpl   $0xfff,-0xc(%rbp)
  8004203db9:	7e aa                	jle    8004203d65 <check_page_alloc+0x92f>
        assert(c[i] == 0);

    // give free list back
    page_free_list = fl;
  8004203dbb:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004203dc2:	00 00 00 
  8004203dc5:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  8004203dc9:	48 89 10             	mov    %rdx,(%rax)

    // free the pages we took
    page_free(pp0);
  8004203dcc:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004203dd0:	48 89 c7             	mov    %rax,%rdi
  8004203dd3:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004203dda:	00 00 00 
  8004203ddd:	ff d0                	callq  *%rax
    page_free(pp1);
  8004203ddf:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004203de3:	48 89 c7             	mov    %rax,%rdi
  8004203de6:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004203ded:	00 00 00 
  8004203df0:	ff d0                	callq  *%rax
    page_free(pp2);
  8004203df2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203df6:	48 89 c7             	mov    %rax,%rdi
  8004203df9:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004203e00:	00 00 00 
  8004203e03:	ff d0                	callq  *%rax

    cprintf("check_page_alloc() succeeded!\n");
  8004203e05:	48 bf d0 eb 20 04 80 	movabs $0x800420ebd0,%rdi
  8004203e0c:	00 00 00 
  8004203e0f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203e14:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004203e1b:	00 00 00 
  8004203e1e:	ff d2                	callq  *%rdx
}
  8004203e20:	c9                   	leaveq 
  8004203e21:	c3                   	retq   

0000008004203e22 <check_boot_pml4e>:
// but it is a pretty good sanity check.
//

static void
check_boot_pml4e(pml4e_t *pml4e)
{
  8004203e22:	55                   	push   %rbp
  8004203e23:	48 89 e5             	mov    %rsp,%rbp
  8004203e26:	53                   	push   %rbx
  8004203e27:	48 81 ec 88 00 00 00 	sub    $0x88,%rsp
  8004203e2e:	48 89 bd 78 ff ff ff 	mov    %rdi,-0x88(%rbp)
    uint64_t i, n;

    pml4e = boot_pml4e;
  8004203e35:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004203e3c:	00 00 00 
  8004203e3f:	48 8b 00             	mov    (%rax),%rax
  8004203e42:	48 89 45 e0          	mov    %rax,-0x20(%rbp)

    // check pages array
    n = ROUNDUP(npages*sizeof(struct PageInfo), PGSIZE);
  8004203e46:	48 c7 45 d8 00 10 00 	movq   $0x1000,-0x28(%rbp)
  8004203e4d:	00 
  8004203e4e:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004203e55:	00 00 00 
  8004203e58:	48 8b 00             	mov    (%rax),%rax
  8004203e5b:	48 c1 e0 04          	shl    $0x4,%rax
  8004203e5f:	48 89 c2             	mov    %rax,%rdx
  8004203e62:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004203e66:	48 01 d0             	add    %rdx,%rax
  8004203e69:	48 83 e8 01          	sub    $0x1,%rax
  8004203e6d:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
  8004203e71:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004203e75:	ba 00 00 00 00       	mov    $0x0,%edx
  8004203e7a:	48 f7 75 d8          	divq   -0x28(%rbp)
  8004203e7e:	48 89 d0             	mov    %rdx,%rax
  8004203e81:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  8004203e85:	48 29 c2             	sub    %rax,%rdx
  8004203e88:	48 89 d0             	mov    %rdx,%rax
  8004203e8b:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
    for (i = 0; i < n; i += PGSIZE) {
  8004203e8f:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  8004203e96:	00 
  8004203e97:	e9 d4 00 00 00       	jmpq   8004203f70 <check_boot_pml4e+0x14e>
        // cprintf("%x %x %x\n",i,check_va2pa(pml4e, UPAGES + i), PADDR(pages) + i);
        assert(check_va2pa(pml4e, UPAGES + i) == PADDR(pages) + i);
  8004203e9c:	48 ba 00 00 a0 00 80 	movabs $0x8000a00000,%rdx
  8004203ea3:	00 00 00 
  8004203ea6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203eaa:	48 01 c2             	add    %rax,%rdx
  8004203ead:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004203eb1:	48 89 d6             	mov    %rdx,%rsi
  8004203eb4:	48 89 c7             	mov    %rax,%rdi
  8004203eb7:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004203ebe:	00 00 00 
  8004203ec1:	ff d0                	callq  *%rax
  8004203ec3:	48 ba 90 2d 22 04 80 	movabs $0x8004222d90,%rdx
  8004203eca:	00 00 00 
  8004203ecd:	48 8b 12             	mov    (%rdx),%rdx
  8004203ed0:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  8004203ed4:	48 ba ff ff ff 03 80 	movabs $0x8003ffffff,%rdx
  8004203edb:	00 00 00 
  8004203ede:	48 39 55 c0          	cmp    %rdx,-0x40(%rbp)
  8004203ee2:	77 32                	ja     8004203f16 <check_boot_pml4e+0xf4>
  8004203ee4:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004203ee8:	48 89 c1             	mov    %rax,%rcx
  8004203eeb:	48 ba 70 e8 20 04 80 	movabs $0x800420e870,%rdx
  8004203ef2:	00 00 00 
  8004203ef5:	be b4 03 00 00       	mov    $0x3b4,%esi
  8004203efa:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203f01:	00 00 00 
  8004203f04:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203f09:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203f10:	00 00 00 
  8004203f13:	41 ff d0             	callq  *%r8
  8004203f16:	48 b9 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rcx
  8004203f1d:	ff ff ff 
  8004203f20:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  8004203f24:	48 01 d1             	add    %rdx,%rcx
  8004203f27:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004203f2b:	48 01 ca             	add    %rcx,%rdx
  8004203f2e:	48 39 d0             	cmp    %rdx,%rax
  8004203f31:	74 35                	je     8004203f68 <check_boot_pml4e+0x146>
  8004203f33:	48 b9 f0 eb 20 04 80 	movabs $0x800420ebf0,%rcx
  8004203f3a:	00 00 00 
  8004203f3d:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203f44:	00 00 00 
  8004203f47:	be b4 03 00 00       	mov    $0x3b4,%esi
  8004203f4c:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203f53:	00 00 00 
  8004203f56:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203f5b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203f62:	00 00 00 
  8004203f65:	41 ff d0             	callq  *%r8

    pml4e = boot_pml4e;

    // check pages array
    n = ROUNDUP(npages*sizeof(struct PageInfo), PGSIZE);
    for (i = 0; i < n; i += PGSIZE) {
  8004203f68:	48 81 45 e8 00 10 00 	addq   $0x1000,-0x18(%rbp)
  8004203f6f:	00 
  8004203f70:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203f74:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  8004203f78:	0f 82 1e ff ff ff    	jb     8004203e9c <check_boot_pml4e+0x7a>
        assert(check_va2pa(pml4e, UPAGES + i) == PADDR(pages) + i);
    }


    // check phys mem
    for (i = 0; i < npages * PGSIZE; i += PGSIZE)
  8004203f7e:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  8004203f85:	00 
  8004203f86:	eb 6a                	jmp    8004203ff2 <check_boot_pml4e+0x1d0>
        assert(check_va2pa(pml4e, KERNBASE + i) == i);
  8004203f88:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004203f8f:	00 00 00 
  8004203f92:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004203f96:	48 01 c2             	add    %rax,%rdx
  8004203f99:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004203f9d:	48 89 d6             	mov    %rdx,%rsi
  8004203fa0:	48 89 c7             	mov    %rax,%rdi
  8004203fa3:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004203faa:	00 00 00 
  8004203fad:	ff d0                	callq  *%rax
  8004203faf:	48 3b 45 e8          	cmp    -0x18(%rbp),%rax
  8004203fb3:	74 35                	je     8004203fea <check_boot_pml4e+0x1c8>
  8004203fb5:	48 b9 28 ec 20 04 80 	movabs $0x800420ec28,%rcx
  8004203fbc:	00 00 00 
  8004203fbf:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004203fc6:	00 00 00 
  8004203fc9:	be ba 03 00 00       	mov    $0x3ba,%esi
  8004203fce:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004203fd5:	00 00 00 
  8004203fd8:	b8 00 00 00 00       	mov    $0x0,%eax
  8004203fdd:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004203fe4:	00 00 00 
  8004203fe7:	41 ff d0             	callq  *%r8
        assert(check_va2pa(pml4e, UPAGES + i) == PADDR(pages) + i);
    }


    // check phys mem
    for (i = 0; i < npages * PGSIZE; i += PGSIZE)
  8004203fea:	48 81 45 e8 00 10 00 	addq   $0x1000,-0x18(%rbp)
  8004203ff1:	00 
  8004203ff2:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004203ff9:	00 00 00 
  8004203ffc:	48 8b 00             	mov    (%rax),%rax
  8004203fff:	48 c1 e0 0c          	shl    $0xc,%rax
  8004204003:	48 3b 45 e8          	cmp    -0x18(%rbp),%rax
  8004204007:	0f 87 7b ff ff ff    	ja     8004203f88 <check_boot_pml4e+0x166>
        assert(check_va2pa(pml4e, KERNBASE + i) == i);

    // check kernel stack
    for (i = 0; i < KSTKSIZE; i += PGSIZE) {
  800420400d:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  8004204014:	00 
  8004204015:	e9 d1 00 00 00       	jmpq   80042040eb <check_boot_pml4e+0x2c9>
        assert(check_va2pa(pml4e, KSTACKTOP - KSTKSIZE + i) == PADDR(bootstack) + i);
  800420401a:	48 ba 00 00 ff 03 80 	movabs $0x8003ff0000,%rdx
  8004204021:	00 00 00 
  8004204024:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004204028:	48 01 c2             	add    %rax,%rdx
  800420402b:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420402f:	48 89 d6             	mov    %rdx,%rsi
  8004204032:	48 89 c7             	mov    %rax,%rdi
  8004204035:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  800420403c:	00 00 00 
  800420403f:	ff d0                	callq  *%rax
  8004204041:	48 bb 00 20 21 04 80 	movabs $0x8004212000,%rbx
  8004204048:	00 00 00 
  800420404b:	48 89 5d b8          	mov    %rbx,-0x48(%rbp)
  800420404f:	48 ba ff ff ff 03 80 	movabs $0x8003ffffff,%rdx
  8004204056:	00 00 00 
  8004204059:	48 39 55 b8          	cmp    %rdx,-0x48(%rbp)
  800420405d:	77 32                	ja     8004204091 <check_boot_pml4e+0x26f>
  800420405f:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004204063:	48 89 c1             	mov    %rax,%rcx
  8004204066:	48 ba 70 e8 20 04 80 	movabs $0x800420e870,%rdx
  800420406d:	00 00 00 
  8004204070:	be be 03 00 00       	mov    $0x3be,%esi
  8004204075:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420407c:	00 00 00 
  800420407f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204084:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420408b:	00 00 00 
  800420408e:	41 ff d0             	callq  *%r8
  8004204091:	48 b9 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rcx
  8004204098:	ff ff ff 
  800420409b:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800420409f:	48 01 d1             	add    %rdx,%rcx
  80042040a2:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042040a6:	48 01 ca             	add    %rcx,%rdx
  80042040a9:	48 39 d0             	cmp    %rdx,%rax
  80042040ac:	74 35                	je     80042040e3 <check_boot_pml4e+0x2c1>
  80042040ae:	48 b9 50 ec 20 04 80 	movabs $0x800420ec50,%rcx
  80042040b5:	00 00 00 
  80042040b8:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042040bf:	00 00 00 
  80042040c2:	be be 03 00 00       	mov    $0x3be,%esi
  80042040c7:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042040ce:	00 00 00 
  80042040d1:	b8 00 00 00 00       	mov    $0x0,%eax
  80042040d6:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042040dd:	00 00 00 
  80042040e0:	41 ff d0             	callq  *%r8
    // check phys mem
    for (i = 0; i < npages * PGSIZE; i += PGSIZE)
        assert(check_va2pa(pml4e, KERNBASE + i) == i);

    // check kernel stack
    for (i = 0; i < KSTKSIZE; i += PGSIZE) {
  80042040e3:	48 81 45 e8 00 10 00 	addq   $0x1000,-0x18(%rbp)
  80042040ea:	00 
  80042040eb:	48 81 7d e8 ff ff 00 	cmpq   $0xffff,-0x18(%rbp)
  80042040f2:	00 
  80042040f3:	0f 86 21 ff ff ff    	jbe    800420401a <check_boot_pml4e+0x1f8>
        assert(check_va2pa(pml4e, KSTACKTOP - KSTKSIZE + i) == PADDR(bootstack) + i);
    }
    assert(check_va2pa(pml4e, KSTACKTOP - KSTKSIZE - 1 )  == ~0);
  80042040f9:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042040fd:	48 be ff ff fe 03 80 	movabs $0x8003feffff,%rsi
  8004204104:	00 00 00 
  8004204107:	48 89 c7             	mov    %rax,%rdi
  800420410a:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004204111:	00 00 00 
  8004204114:	ff d0                	callq  *%rax
  8004204116:	48 83 f8 ff          	cmp    $0xffffffffffffffff,%rax
  800420411a:	74 35                	je     8004204151 <check_boot_pml4e+0x32f>
  800420411c:	48 b9 98 ec 20 04 80 	movabs $0x800420ec98,%rcx
  8004204123:	00 00 00 
  8004204126:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420412d:	00 00 00 
  8004204130:	be c0 03 00 00       	mov    $0x3c0,%esi
  8004204135:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420413c:	00 00 00 
  800420413f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204144:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420414b:	00 00 00 
  800420414e:	41 ff d0             	callq  *%r8

    pdpe_t *pdpe = KADDR(PTE_ADDR(boot_pml4e[1]));
  8004204151:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204158:	00 00 00 
  800420415b:	48 8b 00             	mov    (%rax),%rax
  800420415e:	48 83 c0 08          	add    $0x8,%rax
  8004204162:	48 8b 00             	mov    (%rax),%rax
  8004204165:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  800420416b:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
  800420416f:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  8004204173:	48 c1 e8 0c          	shr    $0xc,%rax
  8004204177:	89 45 ac             	mov    %eax,-0x54(%rbp)
  800420417a:	8b 55 ac             	mov    -0x54(%rbp),%edx
  800420417d:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004204184:	00 00 00 
  8004204187:	48 8b 00             	mov    (%rax),%rax
  800420418a:	48 39 c2             	cmp    %rax,%rdx
  800420418d:	72 32                	jb     80042041c1 <check_boot_pml4e+0x39f>
  800420418f:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  8004204193:	48 89 c1             	mov    %rax,%rcx
  8004204196:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  800420419d:	00 00 00 
  80042041a0:	be c2 03 00 00       	mov    $0x3c2,%esi
  80042041a5:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042041ac:	00 00 00 
  80042041af:	b8 00 00 00 00       	mov    $0x0,%eax
  80042041b4:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042041bb:	00 00 00 
  80042041be:	41 ff d0             	callq  *%r8
  80042041c1:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042041c8:	00 00 00 
  80042041cb:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  80042041cf:	48 01 d0             	add    %rdx,%rax
  80042041d2:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
    pde_t  *pgdir = KADDR(PTE_ADDR(pdpe[0]));
  80042041d6:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  80042041da:	48 8b 00             	mov    (%rax),%rax
  80042041dd:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  80042041e3:	48 89 45 98          	mov    %rax,-0x68(%rbp)
  80042041e7:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  80042041eb:	48 c1 e8 0c          	shr    $0xc,%rax
  80042041ef:	89 45 94             	mov    %eax,-0x6c(%rbp)
  80042041f2:	8b 55 94             	mov    -0x6c(%rbp),%edx
  80042041f5:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  80042041fc:	00 00 00 
  80042041ff:	48 8b 00             	mov    (%rax),%rax
  8004204202:	48 39 c2             	cmp    %rax,%rdx
  8004204205:	72 32                	jb     8004204239 <check_boot_pml4e+0x417>
  8004204207:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420420b:	48 89 c1             	mov    %rax,%rcx
  800420420e:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004204215:	00 00 00 
  8004204218:	be c3 03 00 00       	mov    $0x3c3,%esi
  800420421d:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204224:	00 00 00 
  8004204227:	b8 00 00 00 00       	mov    $0x0,%eax
  800420422c:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204233:	00 00 00 
  8004204236:	41 ff d0             	callq  *%r8
  8004204239:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004204240:	00 00 00 
  8004204243:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004204247:	48 01 d0             	add    %rdx,%rax
  800420424a:	48 89 45 88          	mov    %rax,-0x78(%rbp)
    // check PDE permissions
    for (i = 0; i < NPDENTRIES; i++) {
  800420424e:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  8004204255:	00 
  8004204256:	e9 3e 01 00 00       	jmpq   8004204399 <check_boot_pml4e+0x577>
        switch (i) {
  800420425b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420425f:	48 83 f8 05          	cmp    $0x5,%rax
  8004204263:	74 06                	je     800420426b <check_boot_pml4e+0x449>
  8004204265:	48 83 f8 1f          	cmp    $0x1f,%rax
  8004204269:	75 58                	jne    80042042c3 <check_boot_pml4e+0x4a1>
            //case PDX(UVPT):
            case PDX(KSTACKTOP - 1):
            case PDX(UPAGES):
                assert(pgdir[i] & PTE_P);
  800420426b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420426f:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004204276:	00 
  8004204277:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  800420427b:	48 01 d0             	add    %rdx,%rax
  800420427e:	48 8b 00             	mov    (%rax),%rax
  8004204281:	83 e0 01             	and    $0x1,%eax
  8004204284:	48 85 c0             	test   %rax,%rax
  8004204287:	75 35                	jne    80042042be <check_boot_pml4e+0x49c>
  8004204289:	48 b9 cc ec 20 04 80 	movabs $0x800420eccc,%rcx
  8004204290:	00 00 00 
  8004204293:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420429a:	00 00 00 
  800420429d:	be ca 03 00 00       	mov    $0x3ca,%esi
  80042042a2:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042042a9:	00 00 00 
  80042042ac:	b8 00 00 00 00       	mov    $0x0,%eax
  80042042b1:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042042b8:	00 00 00 
  80042042bb:	41 ff d0             	callq  *%r8
                break;
  80042042be:	e9 d1 00 00 00       	jmpq   8004204394 <check_boot_pml4e+0x572>
            default:
                if (i >= PDX(KERNBASE)) {
  80042042c3:	48 83 7d e8 1f       	cmpq   $0x1f,-0x18(%rbp)
  80042042c8:	0f 86 c5 00 00 00    	jbe    8004204393 <check_boot_pml4e+0x571>
                    if (pgdir[i] & PTE_P)
  80042042ce:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042042d2:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  80042042d9:	00 
  80042042da:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  80042042de:	48 01 d0             	add    %rdx,%rax
  80042042e1:	48 8b 00             	mov    (%rax),%rax
  80042042e4:	83 e0 01             	and    $0x1,%eax
  80042042e7:	48 85 c0             	test   %rax,%rax
  80042042ea:	74 57                	je     8004204343 <check_boot_pml4e+0x521>
                        assert(pgdir[i] & PTE_W);
  80042042ec:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042042f0:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  80042042f7:	00 
  80042042f8:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  80042042fc:	48 01 d0             	add    %rdx,%rax
  80042042ff:	48 8b 00             	mov    (%rax),%rax
  8004204302:	83 e0 02             	and    $0x2,%eax
  8004204305:	48 85 c0             	test   %rax,%rax
  8004204308:	0f 85 85 00 00 00    	jne    8004204393 <check_boot_pml4e+0x571>
  800420430e:	48 b9 dd ec 20 04 80 	movabs $0x800420ecdd,%rcx
  8004204315:	00 00 00 
  8004204318:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420431f:	00 00 00 
  8004204322:	be cf 03 00 00       	mov    $0x3cf,%esi
  8004204327:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420432e:	00 00 00 
  8004204331:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204336:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420433d:	00 00 00 
  8004204340:	41 ff d0             	callq  *%r8
                    else
                        assert(pgdir[i] == 0);
  8004204343:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004204347:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  800420434e:	00 
  800420434f:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  8004204353:	48 01 d0             	add    %rdx,%rax
  8004204356:	48 8b 00             	mov    (%rax),%rax
  8004204359:	48 85 c0             	test   %rax,%rax
  800420435c:	74 35                	je     8004204393 <check_boot_pml4e+0x571>
  800420435e:	48 b9 ee ec 20 04 80 	movabs $0x800420ecee,%rcx
  8004204365:	00 00 00 
  8004204368:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420436f:	00 00 00 
  8004204372:	be d1 03 00 00       	mov    $0x3d1,%esi
  8004204377:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420437e:	00 00 00 
  8004204381:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204386:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420438d:	00 00 00 
  8004204390:	41 ff d0             	callq  *%r8
                }
                break;
  8004204393:	90                   	nop
    assert(check_va2pa(pml4e, KSTACKTOP - KSTKSIZE - 1 )  == ~0);

    pdpe_t *pdpe = KADDR(PTE_ADDR(boot_pml4e[1]));
    pde_t  *pgdir = KADDR(PTE_ADDR(pdpe[0]));
    // check PDE permissions
    for (i = 0; i < NPDENTRIES; i++) {
  8004204394:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
  8004204399:	48 81 7d e8 ff 01 00 	cmpq   $0x1ff,-0x18(%rbp)
  80042043a0:	00 
  80042043a1:	0f 86 b4 fe ff ff    	jbe    800420425b <check_boot_pml4e+0x439>
                        assert(pgdir[i] == 0);
                }
                break;
        }
    }
    cprintf("check_boot_pml4e() succeeded!\n");
  80042043a7:	48 bf 00 ed 20 04 80 	movabs $0x800420ed00,%rdi
  80042043ae:	00 00 00 
  80042043b1:	b8 00 00 00 00       	mov    $0x0,%eax
  80042043b6:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  80042043bd:	00 00 00 
  80042043c0:	ff d2                	callq  *%rdx
}
  80042043c2:	48 81 c4 88 00 00 00 	add    $0x88,%rsp
  80042043c9:	5b                   	pop    %rbx
  80042043ca:	5d                   	pop    %rbp
  80042043cb:	c3                   	retq   

00000080042043cc <check_va2pa>:
// this functionality for us!  We define our own version to help check
// the check_boot_pml4e() function; it shouldn't be used elsewhere.

static physaddr_t
check_va2pa(pml4e_t *pml4e, uintptr_t va)
{
  80042043cc:	55                   	push   %rbp
  80042043cd:	48 89 e5             	mov    %rsp,%rbp
  80042043d0:	48 83 ec 60          	sub    $0x60,%rsp
  80042043d4:	48 89 7d a8          	mov    %rdi,-0x58(%rbp)
  80042043d8:	48 89 75 a0          	mov    %rsi,-0x60(%rbp)
    pte_t *pte;
    pdpe_t *pdpe;
    pde_t *pde;
    // cprintf("%x", va);
    pml4e = &pml4e[PML4(va)];
  80042043dc:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  80042043e0:	48 c1 e8 27          	shr    $0x27,%rax
  80042043e4:	25 ff 01 00 00       	and    $0x1ff,%eax
  80042043e9:	48 c1 e0 03          	shl    $0x3,%rax
  80042043ed:	48 01 45 a8          	add    %rax,-0x58(%rbp)
    // cprintf(" %x %x " , PML4(va), *pml4e);
    if(!(*pml4e & PTE_P))
  80042043f1:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042043f5:	48 8b 00             	mov    (%rax),%rax
  80042043f8:	83 e0 01             	and    $0x1,%eax
  80042043fb:	48 85 c0             	test   %rax,%rax
  80042043fe:	75 0c                	jne    800420440c <check_va2pa+0x40>
        return ~0;
  8004204400:	48 c7 c0 ff ff ff ff 	mov    $0xffffffffffffffff,%rax
  8004204407:	e9 38 02 00 00       	jmpq   8004204644 <check_va2pa+0x278>
    pdpe = (pdpe_t *) KADDR(PTE_ADDR(*pml4e));
  800420440c:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004204410:	48 8b 00             	mov    (%rax),%rax
  8004204413:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004204419:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420441d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004204421:	48 c1 e8 0c          	shr    $0xc,%rax
  8004204425:	89 45 f4             	mov    %eax,-0xc(%rbp)
  8004204428:	8b 55 f4             	mov    -0xc(%rbp),%edx
  800420442b:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004204432:	00 00 00 
  8004204435:	48 8b 00             	mov    (%rax),%rax
  8004204438:	48 39 c2             	cmp    %rax,%rdx
  800420443b:	72 32                	jb     800420446f <check_va2pa+0xa3>
  800420443d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004204441:	48 89 c1             	mov    %rax,%rcx
  8004204444:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  800420444b:	00 00 00 
  800420444e:	be e9 03 00 00       	mov    $0x3e9,%esi
  8004204453:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420445a:	00 00 00 
  800420445d:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204462:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204469:	00 00 00 
  800420446c:	41 ff d0             	callq  *%r8
  800420446f:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004204476:	00 00 00 
  8004204479:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420447d:	48 01 d0             	add    %rdx,%rax
  8004204480:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
    // cprintf(" %x %x " , pdpe, *pdpe);
    if (!(pdpe[PDPE(va)] & PTE_P))
  8004204484:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  8004204488:	48 c1 e8 1e          	shr    $0x1e,%rax
  800420448c:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004204491:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004204498:	00 
  8004204499:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420449d:	48 01 d0             	add    %rdx,%rax
  80042044a0:	48 8b 00             	mov    (%rax),%rax
  80042044a3:	83 e0 01             	and    $0x1,%eax
  80042044a6:	48 85 c0             	test   %rax,%rax
  80042044a9:	75 0c                	jne    80042044b7 <check_va2pa+0xeb>
        return ~0;
  80042044ab:	48 c7 c0 ff ff ff ff 	mov    $0xffffffffffffffff,%rax
  80042044b2:	e9 8d 01 00 00       	jmpq   8004204644 <check_va2pa+0x278>
    pde = (pde_t *) KADDR(PTE_ADDR(pdpe[PDPE(va)]));
  80042044b7:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  80042044bb:	48 c1 e8 1e          	shr    $0x1e,%rax
  80042044bf:	25 ff 01 00 00       	and    $0x1ff,%eax
  80042044c4:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  80042044cb:	00 
  80042044cc:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042044d0:	48 01 d0             	add    %rdx,%rax
  80042044d3:	48 8b 00             	mov    (%rax),%rax
  80042044d6:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  80042044dc:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  80042044e0:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042044e4:	48 c1 e8 0c          	shr    $0xc,%rax
  80042044e8:	89 45 dc             	mov    %eax,-0x24(%rbp)
  80042044eb:	8b 55 dc             	mov    -0x24(%rbp),%edx
  80042044ee:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  80042044f5:	00 00 00 
  80042044f8:	48 8b 00             	mov    (%rax),%rax
  80042044fb:	48 39 c2             	cmp    %rax,%rdx
  80042044fe:	72 32                	jb     8004204532 <check_va2pa+0x166>
  8004204500:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004204504:	48 89 c1             	mov    %rax,%rcx
  8004204507:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  800420450e:	00 00 00 
  8004204511:	be ed 03 00 00       	mov    $0x3ed,%esi
  8004204516:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420451d:	00 00 00 
  8004204520:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204525:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420452c:	00 00 00 
  800420452f:	41 ff d0             	callq  *%r8
  8004204532:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004204539:	00 00 00 
  800420453c:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004204540:	48 01 d0             	add    %rdx,%rax
  8004204543:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
    // cprintf(" %x %x " , pde, *pde);
    pde = &pde[PDX(va)];
  8004204547:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420454b:	48 c1 e8 15          	shr    $0x15,%rax
  800420454f:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004204554:	48 c1 e0 03          	shl    $0x3,%rax
  8004204558:	48 01 45 d0          	add    %rax,-0x30(%rbp)
    if (!(*pde & PTE_P))
  800420455c:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004204560:	48 8b 00             	mov    (%rax),%rax
  8004204563:	83 e0 01             	and    $0x1,%eax
  8004204566:	48 85 c0             	test   %rax,%rax
  8004204569:	75 0c                	jne    8004204577 <check_va2pa+0x1ab>
        return ~0;
  800420456b:	48 c7 c0 ff ff ff ff 	mov    $0xffffffffffffffff,%rax
  8004204572:	e9 cd 00 00 00       	jmpq   8004204644 <check_va2pa+0x278>
    pte = (pte_t*) KADDR(PTE_ADDR(*pde));
  8004204577:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420457b:	48 8b 00             	mov    (%rax),%rax
  800420457e:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004204584:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
  8004204588:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420458c:	48 c1 e8 0c          	shr    $0xc,%rax
  8004204590:	89 45 c4             	mov    %eax,-0x3c(%rbp)
  8004204593:	8b 55 c4             	mov    -0x3c(%rbp),%edx
  8004204596:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  800420459d:	00 00 00 
  80042045a0:	48 8b 00             	mov    (%rax),%rax
  80042045a3:	48 39 c2             	cmp    %rax,%rdx
  80042045a6:	72 32                	jb     80042045da <check_va2pa+0x20e>
  80042045a8:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042045ac:	48 89 c1             	mov    %rax,%rcx
  80042045af:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  80042045b6:	00 00 00 
  80042045b9:	be f2 03 00 00       	mov    $0x3f2,%esi
  80042045be:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042045c5:	00 00 00 
  80042045c8:	b8 00 00 00 00       	mov    $0x0,%eax
  80042045cd:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042045d4:	00 00 00 
  80042045d7:	41 ff d0             	callq  *%r8
  80042045da:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042045e1:	00 00 00 
  80042045e4:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042045e8:	48 01 d0             	add    %rdx,%rax
  80042045eb:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
    // cprintf(" %x %x " , pte, *pte);
    if (!(pte[PTX(va)] & PTE_P))
  80042045ef:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  80042045f3:	48 c1 e8 0c          	shr    $0xc,%rax
  80042045f7:	25 ff 01 00 00       	and    $0x1ff,%eax
  80042045fc:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004204603:	00 
  8004204604:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004204608:	48 01 d0             	add    %rdx,%rax
  800420460b:	48 8b 00             	mov    (%rax),%rax
  800420460e:	83 e0 01             	and    $0x1,%eax
  8004204611:	48 85 c0             	test   %rax,%rax
  8004204614:	75 09                	jne    800420461f <check_va2pa+0x253>
        return ~0;
  8004204616:	48 c7 c0 ff ff ff ff 	mov    $0xffffffffffffffff,%rax
  800420461d:	eb 25                	jmp    8004204644 <check_va2pa+0x278>
    // cprintf(" %x %x\n" , PTX(va),  PTE_ADDR(pte[PTX(va)]));
    return PTE_ADDR(pte[PTX(va)]);
  800420461f:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  8004204623:	48 c1 e8 0c          	shr    $0xc,%rax
  8004204627:	25 ff 01 00 00       	and    $0x1ff,%eax
  800420462c:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004204633:	00 
  8004204634:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004204638:	48 01 d0             	add    %rdx,%rax
  800420463b:	48 8b 00             	mov    (%rax),%rax
  800420463e:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
}
  8004204644:	c9                   	leaveq 
  8004204645:	c3                   	retq   

0000008004204646 <page_check>:


// check page_insert, page_remove, &c
static void
page_check(void)
{
  8004204646:	55                   	push   %rbp
  8004204647:	48 89 e5             	mov    %rsp,%rbp
  800420464a:	53                   	push   %rbx
  800420464b:	48 81 ec 08 01 00 00 	sub    $0x108,%rsp
    pte_t *ptep, *ptep1;
    pdpe_t *pdpe;
    pde_t *pde;
    void *va;
    int i;
    pp0 = pp1 = pp2 = pp3 = pp4 = pp5 =0;
  8004204652:	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
  8004204659:	00 
  800420465a:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420465e:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
  8004204662:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004204666:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
  800420466a:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420466e:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
  8004204672:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004204676:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
  800420467a:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420467e:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
    assert(pp0 = page_alloc(0));
  8004204682:	bf 00 00 00 00       	mov    $0x0,%edi
  8004204687:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  800420468e:	00 00 00 
  8004204691:	ff d0                	callq  *%rax
  8004204693:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
  8004204697:	48 83 7d b8 00       	cmpq   $0x0,-0x48(%rbp)
  800420469c:	75 35                	jne    80042046d3 <page_check+0x8d>
  800420469e:	48 b9 1f ed 20 04 80 	movabs $0x800420ed1f,%rcx
  80042046a5:	00 00 00 
  80042046a8:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042046af:	00 00 00 
  80042046b2:	be 07 04 00 00       	mov    $0x407,%esi
  80042046b7:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042046be:	00 00 00 
  80042046c1:	b8 00 00 00 00       	mov    $0x0,%eax
  80042046c6:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042046cd:	00 00 00 
  80042046d0:	41 ff d0             	callq  *%r8
    assert(pp1 = page_alloc(0));
  80042046d3:	bf 00 00 00 00       	mov    $0x0,%edi
  80042046d8:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  80042046df:	00 00 00 
  80042046e2:	ff d0                	callq  *%rax
  80042046e4:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
  80042046e8:	48 83 7d c0 00       	cmpq   $0x0,-0x40(%rbp)
  80042046ed:	75 35                	jne    8004204724 <page_check+0xde>
  80042046ef:	48 b9 33 ed 20 04 80 	movabs $0x800420ed33,%rcx
  80042046f6:	00 00 00 
  80042046f9:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204700:	00 00 00 
  8004204703:	be 08 04 00 00       	mov    $0x408,%esi
  8004204708:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420470f:	00 00 00 
  8004204712:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204717:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420471e:	00 00 00 
  8004204721:	41 ff d0             	callq  *%r8
    assert(pp2 = page_alloc(0));
  8004204724:	bf 00 00 00 00       	mov    $0x0,%edi
  8004204729:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004204730:	00 00 00 
  8004204733:	ff d0                	callq  *%rax
  8004204735:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
  8004204739:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  800420473e:	75 35                	jne    8004204775 <page_check+0x12f>
  8004204740:	48 b9 47 ed 20 04 80 	movabs $0x800420ed47,%rcx
  8004204747:	00 00 00 
  800420474a:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204751:	00 00 00 
  8004204754:	be 09 04 00 00       	mov    $0x409,%esi
  8004204759:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204760:	00 00 00 
  8004204763:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204768:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420476f:	00 00 00 
  8004204772:	41 ff d0             	callq  *%r8
    assert(pp3 = page_alloc(0));
  8004204775:	bf 00 00 00 00       	mov    $0x0,%edi
  800420477a:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004204781:	00 00 00 
  8004204784:	ff d0                	callq  *%rax
  8004204786:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
  800420478a:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  800420478f:	75 35                	jne    80042047c6 <page_check+0x180>
  8004204791:	48 b9 5b ed 20 04 80 	movabs $0x800420ed5b,%rcx
  8004204798:	00 00 00 
  800420479b:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042047a2:	00 00 00 
  80042047a5:	be 0a 04 00 00       	mov    $0x40a,%esi
  80042047aa:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042047b1:	00 00 00 
  80042047b4:	b8 00 00 00 00       	mov    $0x0,%eax
  80042047b9:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042047c0:	00 00 00 
  80042047c3:	41 ff d0             	callq  *%r8
    assert(pp4 = page_alloc(0));
  80042047c6:	bf 00 00 00 00       	mov    $0x0,%edi
  80042047cb:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  80042047d2:	00 00 00 
  80042047d5:	ff d0                	callq  *%rax
  80042047d7:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
  80042047db:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  80042047e0:	75 35                	jne    8004204817 <page_check+0x1d1>
  80042047e2:	48 b9 6f ed 20 04 80 	movabs $0x800420ed6f,%rcx
  80042047e9:	00 00 00 
  80042047ec:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042047f3:	00 00 00 
  80042047f6:	be 0b 04 00 00       	mov    $0x40b,%esi
  80042047fb:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204802:	00 00 00 
  8004204805:	b8 00 00 00 00       	mov    $0x0,%eax
  800420480a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204811:	00 00 00 
  8004204814:	41 ff d0             	callq  *%r8
    assert(pp5 = page_alloc(0));
  8004204817:	bf 00 00 00 00       	mov    $0x0,%edi
  800420481c:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004204823:	00 00 00 
  8004204826:	ff d0                	callq  *%rax
  8004204828:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  800420482c:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  8004204831:	75 35                	jne    8004204868 <page_check+0x222>
  8004204833:	48 b9 83 ed 20 04 80 	movabs $0x800420ed83,%rcx
  800420483a:	00 00 00 
  800420483d:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204844:	00 00 00 
  8004204847:	be 0c 04 00 00       	mov    $0x40c,%esi
  800420484c:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204853:	00 00 00 
  8004204856:	b8 00 00 00 00       	mov    $0x0,%eax
  800420485b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204862:	00 00 00 
  8004204865:	41 ff d0             	callq  *%r8

    assert(pp0);
  8004204868:	48 83 7d b8 00       	cmpq   $0x0,-0x48(%rbp)
  800420486d:	75 35                	jne    80042048a4 <page_check+0x25e>
  800420486f:	48 b9 f9 ea 20 04 80 	movabs $0x800420eaf9,%rcx
  8004204876:	00 00 00 
  8004204879:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204880:	00 00 00 
  8004204883:	be 0e 04 00 00       	mov    $0x40e,%esi
  8004204888:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420488f:	00 00 00 
  8004204892:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204897:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420489e:	00 00 00 
  80042048a1:	41 ff d0             	callq  *%r8
    assert(pp1 && pp1 != pp0);
  80042048a4:	48 83 7d c0 00       	cmpq   $0x0,-0x40(%rbp)
  80042048a9:	74 0a                	je     80042048b5 <page_check+0x26f>
  80042048ab:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042048af:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  80042048b3:	75 35                	jne    80042048ea <page_check+0x2a4>
  80042048b5:	48 b9 fd ea 20 04 80 	movabs $0x800420eafd,%rcx
  80042048bc:	00 00 00 
  80042048bf:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042048c6:	00 00 00 
  80042048c9:	be 0f 04 00 00       	mov    $0x40f,%esi
  80042048ce:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042048d5:	00 00 00 
  80042048d8:	b8 00 00 00 00       	mov    $0x0,%eax
  80042048dd:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042048e4:	00 00 00 
  80042048e7:	41 ff d0             	callq  *%r8
    assert(pp2 && pp2 != pp1 && pp2 != pp0);
  80042048ea:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  80042048ef:	74 14                	je     8004204905 <page_check+0x2bf>
  80042048f1:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042048f5:	48 3b 45 c0          	cmp    -0x40(%rbp),%rax
  80042048f9:	74 0a                	je     8004204905 <page_check+0x2bf>
  80042048fb:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042048ff:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  8004204903:	75 35                	jne    800420493a <page_check+0x2f4>
  8004204905:	48 b9 10 eb 20 04 80 	movabs $0x800420eb10,%rcx
  800420490c:	00 00 00 
  800420490f:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204916:	00 00 00 
  8004204919:	be 10 04 00 00       	mov    $0x410,%esi
  800420491e:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204925:	00 00 00 
  8004204928:	b8 00 00 00 00       	mov    $0x0,%eax
  800420492d:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204934:	00 00 00 
  8004204937:	41 ff d0             	callq  *%r8
    assert(pp3 && pp3 != pp2 && pp3 != pp1 && pp3 != pp0);
  800420493a:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  800420493f:	74 1e                	je     800420495f <page_check+0x319>
  8004204941:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004204945:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  8004204949:	74 14                	je     800420495f <page_check+0x319>
  800420494b:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420494f:	48 3b 45 c0          	cmp    -0x40(%rbp),%rax
  8004204953:	74 0a                	je     800420495f <page_check+0x319>
  8004204955:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004204959:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  800420495d:	75 35                	jne    8004204994 <page_check+0x34e>
  800420495f:	48 b9 98 ed 20 04 80 	movabs $0x800420ed98,%rcx
  8004204966:	00 00 00 
  8004204969:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204970:	00 00 00 
  8004204973:	be 11 04 00 00       	mov    $0x411,%esi
  8004204978:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420497f:	00 00 00 
  8004204982:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204987:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420498e:	00 00 00 
  8004204991:	41 ff d0             	callq  *%r8
    assert(pp4 && pp4 != pp3 && pp4 != pp2 && pp4 != pp1 && pp4 != pp0);
  8004204994:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  8004204999:	74 28                	je     80042049c3 <page_check+0x37d>
  800420499b:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420499f:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  80042049a3:	74 1e                	je     80042049c3 <page_check+0x37d>
  80042049a5:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042049a9:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  80042049ad:	74 14                	je     80042049c3 <page_check+0x37d>
  80042049af:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042049b3:	48 3b 45 c0          	cmp    -0x40(%rbp),%rax
  80042049b7:	74 0a                	je     80042049c3 <page_check+0x37d>
  80042049b9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042049bd:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  80042049c1:	75 35                	jne    80042049f8 <page_check+0x3b2>
  80042049c3:	48 b9 c8 ed 20 04 80 	movabs $0x800420edc8,%rcx
  80042049ca:	00 00 00 
  80042049cd:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042049d4:	00 00 00 
  80042049d7:	be 12 04 00 00       	mov    $0x412,%esi
  80042049dc:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042049e3:	00 00 00 
  80042049e6:	b8 00 00 00 00       	mov    $0x0,%eax
  80042049eb:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042049f2:	00 00 00 
  80042049f5:	41 ff d0             	callq  *%r8
    assert(pp5 && pp5 != pp4 && pp5 != pp3 && pp5 != pp2 && pp5 != pp1 && pp5 != pp0);
  80042049f8:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  80042049fd:	74 32                	je     8004204a31 <page_check+0x3eb>
  80042049ff:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004204a03:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  8004204a07:	74 28                	je     8004204a31 <page_check+0x3eb>
  8004204a09:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004204a0d:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  8004204a11:	74 1e                	je     8004204a31 <page_check+0x3eb>
  8004204a13:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004204a17:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  8004204a1b:	74 14                	je     8004204a31 <page_check+0x3eb>
  8004204a1d:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004204a21:	48 3b 45 c0          	cmp    -0x40(%rbp),%rax
  8004204a25:	74 0a                	je     8004204a31 <page_check+0x3eb>
  8004204a27:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004204a2b:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  8004204a2f:	75 35                	jne    8004204a66 <page_check+0x420>
  8004204a31:	48 b9 08 ee 20 04 80 	movabs $0x800420ee08,%rcx
  8004204a38:	00 00 00 
  8004204a3b:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204a42:	00 00 00 
  8004204a45:	be 13 04 00 00       	mov    $0x413,%esi
  8004204a4a:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204a51:	00 00 00 
  8004204a54:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204a59:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204a60:	00 00 00 
  8004204a63:	41 ff d0             	callq  *%r8

    // temporarily steal the rest of the free pages
    fl = page_free_list;
  8004204a66:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004204a6d:	00 00 00 
  8004204a70:	48 8b 00             	mov    (%rax),%rax
  8004204a73:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
    page_free_list = NULL;
  8004204a77:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  8004204a7e:	00 00 00 
  8004204a81:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)

    // should be no free memory
    assert(!page_alloc(0));
  8004204a88:	bf 00 00 00 00       	mov    $0x0,%edi
  8004204a8d:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004204a94:	00 00 00 
  8004204a97:	ff d0                	callq  *%rax
  8004204a99:	48 85 c0             	test   %rax,%rax
  8004204a9c:	74 35                	je     8004204ad3 <page_check+0x48d>
  8004204a9e:	48 b9 87 eb 20 04 80 	movabs $0x800420eb87,%rcx
  8004204aa5:	00 00 00 
  8004204aa8:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204aaf:	00 00 00 
  8004204ab2:	be 1a 04 00 00       	mov    $0x41a,%esi
  8004204ab7:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204abe:	00 00 00 
  8004204ac1:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204ac6:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204acd:	00 00 00 
  8004204ad0:	41 ff d0             	callq  *%r8

    // there is no page allocated at address 0
    assert(page_lookup(boot_pml4e, (void *) 0x0, &ptep) == NULL);
  8004204ad3:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204ada:	00 00 00 
  8004204add:	48 8b 00             	mov    (%rax),%rax
  8004204ae0:	48 8d 95 f0 fe ff ff 	lea    -0x110(%rbp),%rdx
  8004204ae7:	be 00 00 00 00       	mov    $0x0,%esi
  8004204aec:	48 89 c7             	mov    %rax,%rdi
  8004204aef:	48 b8 4e 2e 20 04 80 	movabs $0x8004202e4e,%rax
  8004204af6:	00 00 00 
  8004204af9:	ff d0                	callq  *%rax
  8004204afb:	48 85 c0             	test   %rax,%rax
  8004204afe:	74 35                	je     8004204b35 <page_check+0x4ef>
  8004204b00:	48 b9 58 ee 20 04 80 	movabs $0x800420ee58,%rcx
  8004204b07:	00 00 00 
  8004204b0a:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204b11:	00 00 00 
  8004204b14:	be 1d 04 00 00       	mov    $0x41d,%esi
  8004204b19:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204b20:	00 00 00 
  8004204b23:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204b28:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204b2f:	00 00 00 
  8004204b32:	41 ff d0             	callq  *%r8

    // there is no free memory, so we can't allocate a page table
    assert(page_insert(boot_pml4e, pp1, 0x0, 0) < 0);
  8004204b35:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204b3c:	00 00 00 
  8004204b3f:	48 8b 00             	mov    (%rax),%rax
  8004204b42:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  8004204b46:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004204b4b:	ba 00 00 00 00       	mov    $0x0,%edx
  8004204b50:	48 89 c7             	mov    %rax,%rdi
  8004204b53:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004204b5a:	00 00 00 
  8004204b5d:	ff d0                	callq  *%rax
  8004204b5f:	85 c0                	test   %eax,%eax
  8004204b61:	78 35                	js     8004204b98 <page_check+0x552>
  8004204b63:	48 b9 90 ee 20 04 80 	movabs $0x800420ee90,%rcx
  8004204b6a:	00 00 00 
  8004204b6d:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204b74:	00 00 00 
  8004204b77:	be 20 04 00 00       	mov    $0x420,%esi
  8004204b7c:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204b83:	00 00 00 
  8004204b86:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204b8b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204b92:	00 00 00 
  8004204b95:	41 ff d0             	callq  *%r8

    // free pp0 and try again: pp0 should be used for page table
    page_free(pp0);
  8004204b98:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004204b9c:	48 89 c7             	mov    %rax,%rdi
  8004204b9f:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004204ba6:	00 00 00 
  8004204ba9:	ff d0                	callq  *%rax
    assert(page_insert(boot_pml4e, pp1, 0x0, 0) < 0);
  8004204bab:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204bb2:	00 00 00 
  8004204bb5:	48 8b 00             	mov    (%rax),%rax
  8004204bb8:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  8004204bbc:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004204bc1:	ba 00 00 00 00       	mov    $0x0,%edx
  8004204bc6:	48 89 c7             	mov    %rax,%rdi
  8004204bc9:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004204bd0:	00 00 00 
  8004204bd3:	ff d0                	callq  *%rax
  8004204bd5:	85 c0                	test   %eax,%eax
  8004204bd7:	78 35                	js     8004204c0e <page_check+0x5c8>
  8004204bd9:	48 b9 90 ee 20 04 80 	movabs $0x800420ee90,%rcx
  8004204be0:	00 00 00 
  8004204be3:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204bea:	00 00 00 
  8004204bed:	be 24 04 00 00       	mov    $0x424,%esi
  8004204bf2:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204bf9:	00 00 00 
  8004204bfc:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204c01:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204c08:	00 00 00 
  8004204c0b:	41 ff d0             	callq  *%r8
    page_free(pp2);
  8004204c0e:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004204c12:	48 89 c7             	mov    %rax,%rdi
  8004204c15:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004204c1c:	00 00 00 
  8004204c1f:	ff d0                	callq  *%rax
    page_free(pp3);
  8004204c21:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004204c25:	48 89 c7             	mov    %rax,%rdi
  8004204c28:	48 b8 a6 27 20 04 80 	movabs $0x80042027a6,%rax
  8004204c2f:	00 00 00 
  8004204c32:	ff d0                	callq  *%rax
    //cprintf("pp1 ref count = %d\n",pp1->pp_ref);
    //cprintf("pp0 ref count = %d\n",pp0->pp_ref);
    //cprintf("pp2 ref count = %d\n",pp2->pp_ref);
    assert(page_insert(boot_pml4e, pp1, 0x0, 0) == 0);
  8004204c34:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204c3b:	00 00 00 
  8004204c3e:	48 8b 00             	mov    (%rax),%rax
  8004204c41:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  8004204c45:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004204c4a:	ba 00 00 00 00       	mov    $0x0,%edx
  8004204c4f:	48 89 c7             	mov    %rax,%rdi
  8004204c52:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004204c59:	00 00 00 
  8004204c5c:	ff d0                	callq  *%rax
  8004204c5e:	85 c0                	test   %eax,%eax
  8004204c60:	74 35                	je     8004204c97 <page_check+0x651>
  8004204c62:	48 b9 c0 ee 20 04 80 	movabs $0x800420eec0,%rcx
  8004204c69:	00 00 00 
  8004204c6c:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204c73:	00 00 00 
  8004204c76:	be 2a 04 00 00       	mov    $0x42a,%esi
  8004204c7b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204c82:	00 00 00 
  8004204c85:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204c8a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204c91:	00 00 00 
  8004204c94:	41 ff d0             	callq  *%r8
    assert((PTE_ADDR(boot_pml4e[0]) == page2pa(pp0) || PTE_ADDR(boot_pml4e[0]) == page2pa(pp2) || PTE_ADDR(boot_pml4e[0]) == page2pa(pp3) ));
  8004204c97:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204c9e:	00 00 00 
  8004204ca1:	48 8b 00             	mov    (%rax),%rax
  8004204ca4:	48 8b 00             	mov    (%rax),%rax
  8004204ca7:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004204cad:	48 89 c3             	mov    %rax,%rbx
  8004204cb0:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004204cb4:	48 89 c7             	mov    %rax,%rdi
  8004204cb7:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004204cbe:	00 00 00 
  8004204cc1:	ff d0                	callq  *%rax
  8004204cc3:	48 39 c3             	cmp    %rax,%rbx
  8004204cc6:	0f 84 97 00 00 00    	je     8004204d63 <page_check+0x71d>
  8004204ccc:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204cd3:	00 00 00 
  8004204cd6:	48 8b 00             	mov    (%rax),%rax
  8004204cd9:	48 8b 00             	mov    (%rax),%rax
  8004204cdc:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004204ce2:	48 89 c3             	mov    %rax,%rbx
  8004204ce5:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004204ce9:	48 89 c7             	mov    %rax,%rdi
  8004204cec:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004204cf3:	00 00 00 
  8004204cf6:	ff d0                	callq  *%rax
  8004204cf8:	48 39 c3             	cmp    %rax,%rbx
  8004204cfb:	74 66                	je     8004204d63 <page_check+0x71d>
  8004204cfd:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204d04:	00 00 00 
  8004204d07:	48 8b 00             	mov    (%rax),%rax
  8004204d0a:	48 8b 00             	mov    (%rax),%rax
  8004204d0d:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004204d13:	48 89 c3             	mov    %rax,%rbx
  8004204d16:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004204d1a:	48 89 c7             	mov    %rax,%rdi
  8004204d1d:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004204d24:	00 00 00 
  8004204d27:	ff d0                	callq  *%rax
  8004204d29:	48 39 c3             	cmp    %rax,%rbx
  8004204d2c:	74 35                	je     8004204d63 <page_check+0x71d>
  8004204d2e:	48 b9 f0 ee 20 04 80 	movabs $0x800420eef0,%rcx
  8004204d35:	00 00 00 
  8004204d38:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204d3f:	00 00 00 
  8004204d42:	be 2b 04 00 00       	mov    $0x42b,%esi
  8004204d47:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204d4e:	00 00 00 
  8004204d51:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204d56:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204d5d:	00 00 00 
  8004204d60:	41 ff d0             	callq  *%r8
    assert(check_va2pa(boot_pml4e, 0x0) == page2pa(pp1));
  8004204d63:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204d6a:	00 00 00 
  8004204d6d:	48 8b 00             	mov    (%rax),%rax
  8004204d70:	be 00 00 00 00       	mov    $0x0,%esi
  8004204d75:	48 89 c7             	mov    %rax,%rdi
  8004204d78:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004204d7f:	00 00 00 
  8004204d82:	ff d0                	callq  *%rax
  8004204d84:	48 89 c3             	mov    %rax,%rbx
  8004204d87:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004204d8b:	48 89 c7             	mov    %rax,%rdi
  8004204d8e:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004204d95:	00 00 00 
  8004204d98:	ff d0                	callq  *%rax
  8004204d9a:	48 39 c3             	cmp    %rax,%rbx
  8004204d9d:	74 35                	je     8004204dd4 <page_check+0x78e>
  8004204d9f:	48 b9 78 ef 20 04 80 	movabs $0x800420ef78,%rcx
  8004204da6:	00 00 00 
  8004204da9:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204db0:	00 00 00 
  8004204db3:	be 2c 04 00 00       	mov    $0x42c,%esi
  8004204db8:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204dbf:	00 00 00 
  8004204dc2:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204dc7:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204dce:	00 00 00 
  8004204dd1:	41 ff d0             	callq  *%r8
    assert(pp1->pp_ref == 1);
  8004204dd4:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004204dd8:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004204ddc:	66 83 f8 01          	cmp    $0x1,%ax
  8004204de0:	74 35                	je     8004204e17 <page_check+0x7d1>
  8004204de2:	48 b9 a5 ef 20 04 80 	movabs $0x800420efa5,%rcx
  8004204de9:	00 00 00 
  8004204dec:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204df3:	00 00 00 
  8004204df6:	be 2d 04 00 00       	mov    $0x42d,%esi
  8004204dfb:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204e02:	00 00 00 
  8004204e05:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204e0a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204e11:	00 00 00 
  8004204e14:	41 ff d0             	callq  *%r8
    assert(pp0->pp_ref == 1);
  8004204e17:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004204e1b:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004204e1f:	66 83 f8 01          	cmp    $0x1,%ax
  8004204e23:	74 35                	je     8004204e5a <page_check+0x814>
  8004204e25:	48 b9 b6 ef 20 04 80 	movabs $0x800420efb6,%rcx
  8004204e2c:	00 00 00 
  8004204e2f:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204e36:	00 00 00 
  8004204e39:	be 2e 04 00 00       	mov    $0x42e,%esi
  8004204e3e:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204e45:	00 00 00 
  8004204e48:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204e4d:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204e54:	00 00 00 
  8004204e57:	41 ff d0             	callq  *%r8
    assert(pp2->pp_ref == 1);
  8004204e5a:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004204e5e:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004204e62:	66 83 f8 01          	cmp    $0x1,%ax
  8004204e66:	74 35                	je     8004204e9d <page_check+0x857>
  8004204e68:	48 b9 c7 ef 20 04 80 	movabs $0x800420efc7,%rcx
  8004204e6f:	00 00 00 
  8004204e72:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204e79:	00 00 00 
  8004204e7c:	be 2f 04 00 00       	mov    $0x42f,%esi
  8004204e81:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204e88:	00 00 00 
  8004204e8b:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204e90:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204e97:	00 00 00 
  8004204e9a:	41 ff d0             	callq  *%r8
    //should be able to map pp3 at PGSIZE because pp0 is already allocated for page table
    assert(page_insert(boot_pml4e, pp3, (void*) PGSIZE, 0) == 0);
  8004204e9d:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204ea4:	00 00 00 
  8004204ea7:	48 8b 00             	mov    (%rax),%rax
  8004204eaa:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  8004204eae:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004204eb3:	ba 00 10 00 00       	mov    $0x1000,%edx
  8004204eb8:	48 89 c7             	mov    %rax,%rdi
  8004204ebb:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004204ec2:	00 00 00 
  8004204ec5:	ff d0                	callq  *%rax
  8004204ec7:	85 c0                	test   %eax,%eax
  8004204ec9:	74 35                	je     8004204f00 <page_check+0x8ba>
  8004204ecb:	48 b9 d8 ef 20 04 80 	movabs $0x800420efd8,%rcx
  8004204ed2:	00 00 00 
  8004204ed5:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204edc:	00 00 00 
  8004204edf:	be 31 04 00 00       	mov    $0x431,%esi
  8004204ee4:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204eeb:	00 00 00 
  8004204eee:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204ef3:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204efa:	00 00 00 
  8004204efd:	41 ff d0             	callq  *%r8
    assert(check_va2pa(boot_pml4e, PGSIZE) == page2pa(pp3));
  8004204f00:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004204f07:	00 00 00 
  8004204f0a:	48 8b 00             	mov    (%rax),%rax
  8004204f0d:	be 00 10 00 00       	mov    $0x1000,%esi
  8004204f12:	48 89 c7             	mov    %rax,%rdi
  8004204f15:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004204f1c:	00 00 00 
  8004204f1f:	ff d0                	callq  *%rax
  8004204f21:	48 89 c3             	mov    %rax,%rbx
  8004204f24:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004204f28:	48 89 c7             	mov    %rax,%rdi
  8004204f2b:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004204f32:	00 00 00 
  8004204f35:	ff d0                	callq  *%rax
  8004204f37:	48 39 c3             	cmp    %rax,%rbx
  8004204f3a:	74 35                	je     8004204f71 <page_check+0x92b>
  8004204f3c:	48 b9 10 f0 20 04 80 	movabs $0x800420f010,%rcx
  8004204f43:	00 00 00 
  8004204f46:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204f4d:	00 00 00 
  8004204f50:	be 32 04 00 00       	mov    $0x432,%esi
  8004204f55:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204f5c:	00 00 00 
  8004204f5f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204f64:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204f6b:	00 00 00 
  8004204f6e:	41 ff d0             	callq  *%r8
    assert(pp3->pp_ref == 2);
  8004204f71:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004204f75:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004204f79:	66 83 f8 02          	cmp    $0x2,%ax
  8004204f7d:	74 35                	je     8004204fb4 <page_check+0x96e>
  8004204f7f:	48 b9 40 f0 20 04 80 	movabs $0x800420f040,%rcx
  8004204f86:	00 00 00 
  8004204f89:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204f90:	00 00 00 
  8004204f93:	be 33 04 00 00       	mov    $0x433,%esi
  8004204f98:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204f9f:	00 00 00 
  8004204fa2:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204fa7:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204fae:	00 00 00 
  8004204fb1:	41 ff d0             	callq  *%r8

    // should be no free memory
    assert(!page_alloc(0));
  8004204fb4:	bf 00 00 00 00       	mov    $0x0,%edi
  8004204fb9:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004204fc0:	00 00 00 
  8004204fc3:	ff d0                	callq  *%rax
  8004204fc5:	48 85 c0             	test   %rax,%rax
  8004204fc8:	74 35                	je     8004204fff <page_check+0x9b9>
  8004204fca:	48 b9 87 eb 20 04 80 	movabs $0x800420eb87,%rcx
  8004204fd1:	00 00 00 
  8004204fd4:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004204fdb:	00 00 00 
  8004204fde:	be 36 04 00 00       	mov    $0x436,%esi
  8004204fe3:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004204fea:	00 00 00 
  8004204fed:	b8 00 00 00 00       	mov    $0x0,%eax
  8004204ff2:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004204ff9:	00 00 00 
  8004204ffc:	41 ff d0             	callq  *%r8

    // should be able to map pp3 at PGSIZE because it's already there
    assert(page_insert(boot_pml4e, pp3, (void*) PGSIZE, 0) == 0);
  8004204fff:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205006:	00 00 00 
  8004205009:	48 8b 00             	mov    (%rax),%rax
  800420500c:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  8004205010:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004205015:	ba 00 10 00 00       	mov    $0x1000,%edx
  800420501a:	48 89 c7             	mov    %rax,%rdi
  800420501d:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004205024:	00 00 00 
  8004205027:	ff d0                	callq  *%rax
  8004205029:	85 c0                	test   %eax,%eax
  800420502b:	74 35                	je     8004205062 <page_check+0xa1c>
  800420502d:	48 b9 d8 ef 20 04 80 	movabs $0x800420efd8,%rcx
  8004205034:	00 00 00 
  8004205037:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420503e:	00 00 00 
  8004205041:	be 39 04 00 00       	mov    $0x439,%esi
  8004205046:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420504d:	00 00 00 
  8004205050:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205055:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420505c:	00 00 00 
  800420505f:	41 ff d0             	callq  *%r8
    assert(check_va2pa(boot_pml4e, PGSIZE) == page2pa(pp3));
  8004205062:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205069:	00 00 00 
  800420506c:	48 8b 00             	mov    (%rax),%rax
  800420506f:	be 00 10 00 00       	mov    $0x1000,%esi
  8004205074:	48 89 c7             	mov    %rax,%rdi
  8004205077:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  800420507e:	00 00 00 
  8004205081:	ff d0                	callq  *%rax
  8004205083:	48 89 c3             	mov    %rax,%rbx
  8004205086:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420508a:	48 89 c7             	mov    %rax,%rdi
  800420508d:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  8004205094:	00 00 00 
  8004205097:	ff d0                	callq  *%rax
  8004205099:	48 39 c3             	cmp    %rax,%rbx
  800420509c:	74 35                	je     80042050d3 <page_check+0xa8d>
  800420509e:	48 b9 10 f0 20 04 80 	movabs $0x800420f010,%rcx
  80042050a5:	00 00 00 
  80042050a8:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042050af:	00 00 00 
  80042050b2:	be 3a 04 00 00       	mov    $0x43a,%esi
  80042050b7:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042050be:	00 00 00 
  80042050c1:	b8 00 00 00 00       	mov    $0x0,%eax
  80042050c6:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042050cd:	00 00 00 
  80042050d0:	41 ff d0             	callq  *%r8
    assert(pp3->pp_ref == 2);
  80042050d3:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80042050d7:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042050db:	66 83 f8 02          	cmp    $0x2,%ax
  80042050df:	74 35                	je     8004205116 <page_check+0xad0>
  80042050e1:	48 b9 40 f0 20 04 80 	movabs $0x800420f040,%rcx
  80042050e8:	00 00 00 
  80042050eb:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042050f2:	00 00 00 
  80042050f5:	be 3b 04 00 00       	mov    $0x43b,%esi
  80042050fa:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205101:	00 00 00 
  8004205104:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205109:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205110:	00 00 00 
  8004205113:	41 ff d0             	callq  *%r8

    // pp3 should NOT be on the free list
    // could happen in ref counts are handled sloppily in page_insert
    assert(!page_alloc(0));
  8004205116:	bf 00 00 00 00       	mov    $0x0,%edi
  800420511b:	48 b8 eb 26 20 04 80 	movabs $0x80042026eb,%rax
  8004205122:	00 00 00 
  8004205125:	ff d0                	callq  *%rax
  8004205127:	48 85 c0             	test   %rax,%rax
  800420512a:	74 35                	je     8004205161 <page_check+0xb1b>
  800420512c:	48 b9 87 eb 20 04 80 	movabs $0x800420eb87,%rcx
  8004205133:	00 00 00 
  8004205136:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420513d:	00 00 00 
  8004205140:	be 3f 04 00 00       	mov    $0x43f,%esi
  8004205145:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420514c:	00 00 00 
  800420514f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205154:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420515b:	00 00 00 
  800420515e:	41 ff d0             	callq  *%r8
    // check that pgdir_walk returns a pointer to the pte
    pdpe = KADDR(PTE_ADDR(boot_pml4e[PML4(PGSIZE)]));
  8004205161:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205168:	00 00 00 
  800420516b:	48 8b 00             	mov    (%rax),%rax
  800420516e:	48 8b 00             	mov    (%rax),%rax
  8004205171:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205177:	48 89 45 a8          	mov    %rax,-0x58(%rbp)
  800420517b:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420517f:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205183:	89 45 a4             	mov    %eax,-0x5c(%rbp)
  8004205186:	8b 55 a4             	mov    -0x5c(%rbp),%edx
  8004205189:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004205190:	00 00 00 
  8004205193:	48 8b 00             	mov    (%rax),%rax
  8004205196:	48 39 c2             	cmp    %rax,%rdx
  8004205199:	72 32                	jb     80042051cd <page_check+0xb87>
  800420519b:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420519f:	48 89 c1             	mov    %rax,%rcx
  80042051a2:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  80042051a9:	00 00 00 
  80042051ac:	be 41 04 00 00       	mov    $0x441,%esi
  80042051b1:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042051b8:	00 00 00 
  80042051bb:	b8 00 00 00 00       	mov    $0x0,%eax
  80042051c0:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042051c7:	00 00 00 
  80042051ca:	41 ff d0             	callq  *%r8
  80042051cd:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042051d4:	00 00 00 
  80042051d7:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042051db:	48 01 d0             	add    %rdx,%rax
  80042051de:	48 89 45 98          	mov    %rax,-0x68(%rbp)
    pde = KADDR(PTE_ADDR(pdpe[PDPE(PGSIZE)]));
  80042051e2:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  80042051e6:	48 8b 00             	mov    (%rax),%rax
  80042051e9:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  80042051ef:	48 89 45 90          	mov    %rax,-0x70(%rbp)
  80042051f3:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  80042051f7:	48 c1 e8 0c          	shr    $0xc,%rax
  80042051fb:	89 45 8c             	mov    %eax,-0x74(%rbp)
  80042051fe:	8b 55 8c             	mov    -0x74(%rbp),%edx
  8004205201:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004205208:	00 00 00 
  800420520b:	48 8b 00             	mov    (%rax),%rax
  800420520e:	48 39 c2             	cmp    %rax,%rdx
  8004205211:	72 32                	jb     8004205245 <page_check+0xbff>
  8004205213:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004205217:	48 89 c1             	mov    %rax,%rcx
  800420521a:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004205221:	00 00 00 
  8004205224:	be 42 04 00 00       	mov    $0x442,%esi
  8004205229:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205230:	00 00 00 
  8004205233:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205238:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420523f:	00 00 00 
  8004205242:	41 ff d0             	callq  *%r8
  8004205245:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  800420524c:	00 00 00 
  800420524f:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  8004205253:	48 01 d0             	add    %rdx,%rax
  8004205256:	48 89 45 80          	mov    %rax,-0x80(%rbp)
    ptep = KADDR(PTE_ADDR(pde[PDX(PGSIZE)]));
  800420525a:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420525e:	48 8b 00             	mov    (%rax),%rax
  8004205261:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205267:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
  800420526e:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  8004205275:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205279:	89 85 74 ff ff ff    	mov    %eax,-0x8c(%rbp)
  800420527f:	8b 95 74 ff ff ff    	mov    -0x8c(%rbp),%edx
  8004205285:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  800420528c:	00 00 00 
  800420528f:	48 8b 00             	mov    (%rax),%rax
  8004205292:	48 39 c2             	cmp    %rax,%rdx
  8004205295:	72 35                	jb     80042052cc <page_check+0xc86>
  8004205297:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420529e:	48 89 c1             	mov    %rax,%rcx
  80042052a1:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  80042052a8:	00 00 00 
  80042052ab:	be 43 04 00 00       	mov    $0x443,%esi
  80042052b0:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042052b7:	00 00 00 
  80042052ba:	b8 00 00 00 00       	mov    $0x0,%eax
  80042052bf:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042052c6:	00 00 00 
  80042052c9:	41 ff d0             	callq  *%r8
  80042052cc:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042052d3:	00 00 00 
  80042052d6:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  80042052dd:	48 01 d0             	add    %rdx,%rax
  80042052e0:	48 89 85 f0 fe ff ff 	mov    %rax,-0x110(%rbp)
    assert(pml4e_walk(boot_pml4e, (void*)PGSIZE, 0) == ptep+PTX(PGSIZE));
  80042052e7:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042052ee:	00 00 00 
  80042052f1:	48 8b 00             	mov    (%rax),%rax
  80042052f4:	ba 00 00 00 00       	mov    $0x0,%edx
  80042052f9:	be 00 10 00 00       	mov    $0x1000,%esi
  80042052fe:	48 89 c7             	mov    %rax,%rdi
  8004205301:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  8004205308:	00 00 00 
  800420530b:	ff d0                	callq  *%rax
  800420530d:	48 8b 95 f0 fe ff ff 	mov    -0x110(%rbp),%rdx
  8004205314:	48 83 c2 08          	add    $0x8,%rdx
  8004205318:	48 39 d0             	cmp    %rdx,%rax
  800420531b:	74 35                	je     8004205352 <page_check+0xd0c>
  800420531d:	48 b9 58 f0 20 04 80 	movabs $0x800420f058,%rcx
  8004205324:	00 00 00 
  8004205327:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420532e:	00 00 00 
  8004205331:	be 44 04 00 00       	mov    $0x444,%esi
  8004205336:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420533d:	00 00 00 
  8004205340:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205345:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420534c:	00 00 00 
  800420534f:	41 ff d0             	callq  *%r8

    // should be able to change permissions too.
    assert(page_insert(boot_pml4e, pp3, (void*) PGSIZE, PTE_U) == 0);
  8004205352:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205359:	00 00 00 
  800420535c:	48 8b 00             	mov    (%rax),%rax
  800420535f:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  8004205363:	b9 04 00 00 00       	mov    $0x4,%ecx
  8004205368:	ba 00 10 00 00       	mov    $0x1000,%edx
  800420536d:	48 89 c7             	mov    %rax,%rdi
  8004205370:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004205377:	00 00 00 
  800420537a:	ff d0                	callq  *%rax
  800420537c:	85 c0                	test   %eax,%eax
  800420537e:	74 35                	je     80042053b5 <page_check+0xd6f>
  8004205380:	48 b9 98 f0 20 04 80 	movabs $0x800420f098,%rcx
  8004205387:	00 00 00 
  800420538a:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205391:	00 00 00 
  8004205394:	be 47 04 00 00       	mov    $0x447,%esi
  8004205399:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042053a0:	00 00 00 
  80042053a3:	b8 00 00 00 00       	mov    $0x0,%eax
  80042053a8:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042053af:	00 00 00 
  80042053b2:	41 ff d0             	callq  *%r8
    assert(check_va2pa(boot_pml4e, PGSIZE) == page2pa(pp3));
  80042053b5:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042053bc:	00 00 00 
  80042053bf:	48 8b 00             	mov    (%rax),%rax
  80042053c2:	be 00 10 00 00       	mov    $0x1000,%esi
  80042053c7:	48 89 c7             	mov    %rax,%rdi
  80042053ca:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  80042053d1:	00 00 00 
  80042053d4:	ff d0                	callq  *%rax
  80042053d6:	48 89 c3             	mov    %rax,%rbx
  80042053d9:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80042053dd:	48 89 c7             	mov    %rax,%rdi
  80042053e0:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  80042053e7:	00 00 00 
  80042053ea:	ff d0                	callq  *%rax
  80042053ec:	48 39 c3             	cmp    %rax,%rbx
  80042053ef:	74 35                	je     8004205426 <page_check+0xde0>
  80042053f1:	48 b9 10 f0 20 04 80 	movabs $0x800420f010,%rcx
  80042053f8:	00 00 00 
  80042053fb:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205402:	00 00 00 
  8004205405:	be 48 04 00 00       	mov    $0x448,%esi
  800420540a:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205411:	00 00 00 
  8004205414:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205419:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205420:	00 00 00 
  8004205423:	41 ff d0             	callq  *%r8
    assert(pp3->pp_ref == 2);
  8004205426:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420542a:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  800420542e:	66 83 f8 02          	cmp    $0x2,%ax
  8004205432:	74 35                	je     8004205469 <page_check+0xe23>
  8004205434:	48 b9 40 f0 20 04 80 	movabs $0x800420f040,%rcx
  800420543b:	00 00 00 
  800420543e:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205445:	00 00 00 
  8004205448:	be 49 04 00 00       	mov    $0x449,%esi
  800420544d:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205454:	00 00 00 
  8004205457:	b8 00 00 00 00       	mov    $0x0,%eax
  800420545c:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205463:	00 00 00 
  8004205466:	41 ff d0             	callq  *%r8
    assert(*pml4e_walk(boot_pml4e, (void*) PGSIZE, 0) & PTE_U);
  8004205469:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205470:	00 00 00 
  8004205473:	48 8b 00             	mov    (%rax),%rax
  8004205476:	ba 00 00 00 00       	mov    $0x0,%edx
  800420547b:	be 00 10 00 00       	mov    $0x1000,%esi
  8004205480:	48 89 c7             	mov    %rax,%rdi
  8004205483:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  800420548a:	00 00 00 
  800420548d:	ff d0                	callq  *%rax
  800420548f:	48 8b 00             	mov    (%rax),%rax
  8004205492:	83 e0 04             	and    $0x4,%eax
  8004205495:	48 85 c0             	test   %rax,%rax
  8004205498:	75 35                	jne    80042054cf <page_check+0xe89>
  800420549a:	48 b9 d8 f0 20 04 80 	movabs $0x800420f0d8,%rcx
  80042054a1:	00 00 00 
  80042054a4:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042054ab:	00 00 00 
  80042054ae:	be 4a 04 00 00       	mov    $0x44a,%esi
  80042054b3:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042054ba:	00 00 00 
  80042054bd:	b8 00 00 00 00       	mov    $0x0,%eax
  80042054c2:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042054c9:	00 00 00 
  80042054cc:	41 ff d0             	callq  *%r8
    assert(boot_pml4e[0] & PTE_U);
  80042054cf:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042054d6:	00 00 00 
  80042054d9:	48 8b 00             	mov    (%rax),%rax
  80042054dc:	48 8b 00             	mov    (%rax),%rax
  80042054df:	83 e0 04             	and    $0x4,%eax
  80042054e2:	48 85 c0             	test   %rax,%rax
  80042054e5:	75 35                	jne    800420551c <page_check+0xed6>
  80042054e7:	48 b9 0b f1 20 04 80 	movabs $0x800420f10b,%rcx
  80042054ee:	00 00 00 
  80042054f1:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042054f8:	00 00 00 
  80042054fb:	be 4b 04 00 00       	mov    $0x44b,%esi
  8004205500:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205507:	00 00 00 
  800420550a:	b8 00 00 00 00       	mov    $0x0,%eax
  800420550f:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205516:	00 00 00 
  8004205519:	41 ff d0             	callq  *%r8


    // should not be able to map at PTSIZE because need free page for page table
    assert(page_insert(boot_pml4e, pp0, (void*) PTSIZE, 0) < 0);
  800420551c:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205523:	00 00 00 
  8004205526:	48 8b 00             	mov    (%rax),%rax
  8004205529:	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
  800420552d:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004205532:	ba 00 00 20 00       	mov    $0x200000,%edx
  8004205537:	48 89 c7             	mov    %rax,%rdi
  800420553a:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004205541:	00 00 00 
  8004205544:	ff d0                	callq  *%rax
  8004205546:	85 c0                	test   %eax,%eax
  8004205548:	78 35                	js     800420557f <page_check+0xf39>
  800420554a:	48 b9 28 f1 20 04 80 	movabs $0x800420f128,%rcx
  8004205551:	00 00 00 
  8004205554:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420555b:	00 00 00 
  800420555e:	be 4f 04 00 00       	mov    $0x44f,%esi
  8004205563:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420556a:	00 00 00 
  800420556d:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205572:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205579:	00 00 00 
  800420557c:	41 ff d0             	callq  *%r8

    // insert pp1 at PGSIZE (replacing pp3)
    assert(page_insert(boot_pml4e, pp1, (void*) PGSIZE, 0) == 0);
  800420557f:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205586:	00 00 00 
  8004205589:	48 8b 00             	mov    (%rax),%rax
  800420558c:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  8004205590:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004205595:	ba 00 10 00 00       	mov    $0x1000,%edx
  800420559a:	48 89 c7             	mov    %rax,%rdi
  800420559d:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  80042055a4:	00 00 00 
  80042055a7:	ff d0                	callq  *%rax
  80042055a9:	85 c0                	test   %eax,%eax
  80042055ab:	74 35                	je     80042055e2 <page_check+0xf9c>
  80042055ad:	48 b9 60 f1 20 04 80 	movabs $0x800420f160,%rcx
  80042055b4:	00 00 00 
  80042055b7:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042055be:	00 00 00 
  80042055c1:	be 52 04 00 00       	mov    $0x452,%esi
  80042055c6:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042055cd:	00 00 00 
  80042055d0:	b8 00 00 00 00       	mov    $0x0,%eax
  80042055d5:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042055dc:	00 00 00 
  80042055df:	41 ff d0             	callq  *%r8
    assert(!(*pml4e_walk(boot_pml4e, (void*) PGSIZE, 0) & PTE_U));
  80042055e2:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042055e9:	00 00 00 
  80042055ec:	48 8b 00             	mov    (%rax),%rax
  80042055ef:	ba 00 00 00 00       	mov    $0x0,%edx
  80042055f4:	be 00 10 00 00       	mov    $0x1000,%esi
  80042055f9:	48 89 c7             	mov    %rax,%rdi
  80042055fc:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  8004205603:	00 00 00 
  8004205606:	ff d0                	callq  *%rax
  8004205608:	48 8b 00             	mov    (%rax),%rax
  800420560b:	83 e0 04             	and    $0x4,%eax
  800420560e:	48 85 c0             	test   %rax,%rax
  8004205611:	74 35                	je     8004205648 <page_check+0x1002>
  8004205613:	48 b9 98 f1 20 04 80 	movabs $0x800420f198,%rcx
  800420561a:	00 00 00 
  800420561d:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205624:	00 00 00 
  8004205627:	be 53 04 00 00       	mov    $0x453,%esi
  800420562c:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205633:	00 00 00 
  8004205636:	b8 00 00 00 00       	mov    $0x0,%eax
  800420563b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205642:	00 00 00 
  8004205645:	41 ff d0             	callq  *%r8

    // should have pp1 at both 0 and PGSIZE
    assert(check_va2pa(boot_pml4e, 0) == page2pa(pp1));
  8004205648:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  800420564f:	00 00 00 
  8004205652:	48 8b 00             	mov    (%rax),%rax
  8004205655:	be 00 00 00 00       	mov    $0x0,%esi
  800420565a:	48 89 c7             	mov    %rax,%rdi
  800420565d:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004205664:	00 00 00 
  8004205667:	ff d0                	callq  *%rax
  8004205669:	48 89 c3             	mov    %rax,%rbx
  800420566c:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004205670:	48 89 c7             	mov    %rax,%rdi
  8004205673:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  800420567a:	00 00 00 
  800420567d:	ff d0                	callq  *%rax
  800420567f:	48 39 c3             	cmp    %rax,%rbx
  8004205682:	74 35                	je     80042056b9 <page_check+0x1073>
  8004205684:	48 b9 d0 f1 20 04 80 	movabs $0x800420f1d0,%rcx
  800420568b:	00 00 00 
  800420568e:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205695:	00 00 00 
  8004205698:	be 56 04 00 00       	mov    $0x456,%esi
  800420569d:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042056a4:	00 00 00 
  80042056a7:	b8 00 00 00 00       	mov    $0x0,%eax
  80042056ac:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042056b3:	00 00 00 
  80042056b6:	41 ff d0             	callq  *%r8
    assert(check_va2pa(boot_pml4e, PGSIZE) == page2pa(pp1));
  80042056b9:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042056c0:	00 00 00 
  80042056c3:	48 8b 00             	mov    (%rax),%rax
  80042056c6:	be 00 10 00 00       	mov    $0x1000,%esi
  80042056cb:	48 89 c7             	mov    %rax,%rdi
  80042056ce:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  80042056d5:	00 00 00 
  80042056d8:	ff d0                	callq  *%rax
  80042056da:	48 89 c3             	mov    %rax,%rbx
  80042056dd:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042056e1:	48 89 c7             	mov    %rax,%rdi
  80042056e4:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  80042056eb:	00 00 00 
  80042056ee:	ff d0                	callq  *%rax
  80042056f0:	48 39 c3             	cmp    %rax,%rbx
  80042056f3:	74 35                	je     800420572a <page_check+0x10e4>
  80042056f5:	48 b9 00 f2 20 04 80 	movabs $0x800420f200,%rcx
  80042056fc:	00 00 00 
  80042056ff:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205706:	00 00 00 
  8004205709:	be 57 04 00 00       	mov    $0x457,%esi
  800420570e:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205715:	00 00 00 
  8004205718:	b8 00 00 00 00       	mov    $0x0,%eax
  800420571d:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205724:	00 00 00 
  8004205727:	41 ff d0             	callq  *%r8
    // ... and ref counts should reflect this
    assert(pp1->pp_ref == 2);
  800420572a:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420572e:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004205732:	66 83 f8 02          	cmp    $0x2,%ax
  8004205736:	74 35                	je     800420576d <page_check+0x1127>
  8004205738:	48 b9 30 f2 20 04 80 	movabs $0x800420f230,%rcx
  800420573f:	00 00 00 
  8004205742:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205749:	00 00 00 
  800420574c:	be 59 04 00 00       	mov    $0x459,%esi
  8004205751:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205758:	00 00 00 
  800420575b:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205760:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205767:	00 00 00 
  800420576a:	41 ff d0             	callq  *%r8
    assert(pp3->pp_ref == 1);
  800420576d:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004205771:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004205775:	66 83 f8 01          	cmp    $0x1,%ax
  8004205779:	74 35                	je     80042057b0 <page_check+0x116a>
  800420577b:	48 b9 41 f2 20 04 80 	movabs $0x800420f241,%rcx
  8004205782:	00 00 00 
  8004205785:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420578c:	00 00 00 
  800420578f:	be 5a 04 00 00       	mov    $0x45a,%esi
  8004205794:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420579b:	00 00 00 
  800420579e:	b8 00 00 00 00       	mov    $0x0,%eax
  80042057a3:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042057aa:	00 00 00 
  80042057ad:	41 ff d0             	callq  *%r8


    // unmapping pp1 at 0 should keep pp1 at PGSIZE
    page_remove(boot_pml4e, 0x0);
  80042057b0:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042057b7:	00 00 00 
  80042057ba:	48 8b 00             	mov    (%rax),%rax
  80042057bd:	be 00 00 00 00       	mov    $0x0,%esi
  80042057c2:	48 89 c7             	mov    %rax,%rdi
  80042057c5:	48 b8 c5 2e 20 04 80 	movabs $0x8004202ec5,%rax
  80042057cc:	00 00 00 
  80042057cf:	ff d0                	callq  *%rax
    assert(check_va2pa(boot_pml4e, 0x0) == ~0);
  80042057d1:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  80042057d8:	00 00 00 
  80042057db:	48 8b 00             	mov    (%rax),%rax
  80042057de:	be 00 00 00 00       	mov    $0x0,%esi
  80042057e3:	48 89 c7             	mov    %rax,%rdi
  80042057e6:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  80042057ed:	00 00 00 
  80042057f0:	ff d0                	callq  *%rax
  80042057f2:	48 83 f8 ff          	cmp    $0xffffffffffffffff,%rax
  80042057f6:	74 35                	je     800420582d <page_check+0x11e7>
  80042057f8:	48 b9 58 f2 20 04 80 	movabs $0x800420f258,%rcx
  80042057ff:	00 00 00 
  8004205802:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205809:	00 00 00 
  800420580c:	be 5f 04 00 00       	mov    $0x45f,%esi
  8004205811:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205818:	00 00 00 
  800420581b:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205820:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205827:	00 00 00 
  800420582a:	41 ff d0             	callq  *%r8
    assert(check_va2pa(boot_pml4e, PGSIZE) == page2pa(pp1));
  800420582d:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205834:	00 00 00 
  8004205837:	48 8b 00             	mov    (%rax),%rax
  800420583a:	be 00 10 00 00       	mov    $0x1000,%esi
  800420583f:	48 89 c7             	mov    %rax,%rdi
  8004205842:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004205849:	00 00 00 
  800420584c:	ff d0                	callq  *%rax
  800420584e:	48 89 c3             	mov    %rax,%rbx
  8004205851:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004205855:	48 89 c7             	mov    %rax,%rdi
  8004205858:	48 b8 9f 14 20 04 80 	movabs $0x800420149f,%rax
  800420585f:	00 00 00 
  8004205862:	ff d0                	callq  *%rax
  8004205864:	48 39 c3             	cmp    %rax,%rbx
  8004205867:	74 35                	je     800420589e <page_check+0x1258>
  8004205869:	48 b9 00 f2 20 04 80 	movabs $0x800420f200,%rcx
  8004205870:	00 00 00 
  8004205873:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420587a:	00 00 00 
  800420587d:	be 60 04 00 00       	mov    $0x460,%esi
  8004205882:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205889:	00 00 00 
  800420588c:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205891:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205898:	00 00 00 
  800420589b:	41 ff d0             	callq  *%r8
    assert(pp1->pp_ref == 1);
  800420589e:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042058a2:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042058a6:	66 83 f8 01          	cmp    $0x1,%ax
  80042058aa:	74 35                	je     80042058e1 <page_check+0x129b>
  80042058ac:	48 b9 a5 ef 20 04 80 	movabs $0x800420efa5,%rcx
  80042058b3:	00 00 00 
  80042058b6:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042058bd:	00 00 00 
  80042058c0:	be 61 04 00 00       	mov    $0x461,%esi
  80042058c5:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042058cc:	00 00 00 
  80042058cf:	b8 00 00 00 00       	mov    $0x0,%eax
  80042058d4:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042058db:	00 00 00 
  80042058de:	41 ff d0             	callq  *%r8
    assert(pp3->pp_ref == 1);
  80042058e1:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80042058e5:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042058e9:	66 83 f8 01          	cmp    $0x1,%ax
  80042058ed:	74 35                	je     8004205924 <page_check+0x12de>
  80042058ef:	48 b9 41 f2 20 04 80 	movabs $0x800420f241,%rcx
  80042058f6:	00 00 00 
  80042058f9:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205900:	00 00 00 
  8004205903:	be 62 04 00 00       	mov    $0x462,%esi
  8004205908:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420590f:	00 00 00 
  8004205912:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205917:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420591e:	00 00 00 
  8004205921:	41 ff d0             	callq  *%r8

    // Test re-inserting pp1 at PGSIZE.
    // Thanks to Varun Agrawal for suggesting this test case.
    assert(page_insert(boot_pml4e, pp1, (void*) PGSIZE, 0) == 0);
  8004205924:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  800420592b:	00 00 00 
  800420592e:	48 8b 00             	mov    (%rax),%rax
  8004205931:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  8004205935:	b9 00 00 00 00       	mov    $0x0,%ecx
  800420593a:	ba 00 10 00 00       	mov    $0x1000,%edx
  800420593f:	48 89 c7             	mov    %rax,%rdi
  8004205942:	48 b8 91 2d 20 04 80 	movabs $0x8004202d91,%rax
  8004205949:	00 00 00 
  800420594c:	ff d0                	callq  *%rax
  800420594e:	85 c0                	test   %eax,%eax
  8004205950:	74 35                	je     8004205987 <page_check+0x1341>
  8004205952:	48 b9 60 f1 20 04 80 	movabs $0x800420f160,%rcx
  8004205959:	00 00 00 
  800420595c:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205963:	00 00 00 
  8004205966:	be 66 04 00 00       	mov    $0x466,%esi
  800420596b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205972:	00 00 00 
  8004205975:	b8 00 00 00 00       	mov    $0x0,%eax
  800420597a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205981:	00 00 00 
  8004205984:	41 ff d0             	callq  *%r8
    assert(pp1->pp_ref);
  8004205987:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420598b:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  800420598f:	66 85 c0             	test   %ax,%ax
  8004205992:	75 35                	jne    80042059c9 <page_check+0x1383>
  8004205994:	48 b9 7b f2 20 04 80 	movabs $0x800420f27b,%rcx
  800420599b:	00 00 00 
  800420599e:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042059a5:	00 00 00 
  80042059a8:	be 67 04 00 00       	mov    $0x467,%esi
  80042059ad:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042059b4:	00 00 00 
  80042059b7:	b8 00 00 00 00       	mov    $0x0,%eax
  80042059bc:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042059c3:	00 00 00 
  80042059c6:	41 ff d0             	callq  *%r8
    assert(pp1->pp_link == NULL);
  80042059c9:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042059cd:	48 8b 00             	mov    (%rax),%rax
  80042059d0:	48 85 c0             	test   %rax,%rax
  80042059d3:	74 35                	je     8004205a0a <page_check+0x13c4>
  80042059d5:	48 b9 87 f2 20 04 80 	movabs $0x800420f287,%rcx
  80042059dc:	00 00 00 
  80042059df:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042059e6:	00 00 00 
  80042059e9:	be 68 04 00 00       	mov    $0x468,%esi
  80042059ee:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042059f5:	00 00 00 
  80042059f8:	b8 00 00 00 00       	mov    $0x0,%eax
  80042059fd:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205a04:	00 00 00 
  8004205a07:	41 ff d0             	callq  *%r8

    // unmapping pp1 at PGSIZE should free it
    page_remove(boot_pml4e, (void*) PGSIZE);
  8004205a0a:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205a11:	00 00 00 
  8004205a14:	48 8b 00             	mov    (%rax),%rax
  8004205a17:	be 00 10 00 00       	mov    $0x1000,%esi
  8004205a1c:	48 89 c7             	mov    %rax,%rdi
  8004205a1f:	48 b8 c5 2e 20 04 80 	movabs $0x8004202ec5,%rax
  8004205a26:	00 00 00 
  8004205a29:	ff d0                	callq  *%rax
    assert(check_va2pa(boot_pml4e, 0x0) == ~0);
  8004205a2b:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205a32:	00 00 00 
  8004205a35:	48 8b 00             	mov    (%rax),%rax
  8004205a38:	be 00 00 00 00       	mov    $0x0,%esi
  8004205a3d:	48 89 c7             	mov    %rax,%rdi
  8004205a40:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004205a47:	00 00 00 
  8004205a4a:	ff d0                	callq  *%rax
  8004205a4c:	48 83 f8 ff          	cmp    $0xffffffffffffffff,%rax
  8004205a50:	74 35                	je     8004205a87 <page_check+0x1441>
  8004205a52:	48 b9 58 f2 20 04 80 	movabs $0x800420f258,%rcx
  8004205a59:	00 00 00 
  8004205a5c:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205a63:	00 00 00 
  8004205a66:	be 6c 04 00 00       	mov    $0x46c,%esi
  8004205a6b:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205a72:	00 00 00 
  8004205a75:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205a7a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205a81:	00 00 00 
  8004205a84:	41 ff d0             	callq  *%r8
    assert(check_va2pa(boot_pml4e, PGSIZE) == ~0);
  8004205a87:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205a8e:	00 00 00 
  8004205a91:	48 8b 00             	mov    (%rax),%rax
  8004205a94:	be 00 10 00 00       	mov    $0x1000,%esi
  8004205a99:	48 89 c7             	mov    %rax,%rdi
  8004205a9c:	48 b8 cc 43 20 04 80 	movabs $0x80042043cc,%rax
  8004205aa3:	00 00 00 
  8004205aa6:	ff d0                	callq  *%rax
  8004205aa8:	48 83 f8 ff          	cmp    $0xffffffffffffffff,%rax
  8004205aac:	74 35                	je     8004205ae3 <page_check+0x149d>
  8004205aae:	48 b9 a0 f2 20 04 80 	movabs $0x800420f2a0,%rcx
  8004205ab5:	00 00 00 
  8004205ab8:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205abf:	00 00 00 
  8004205ac2:	be 6d 04 00 00       	mov    $0x46d,%esi
  8004205ac7:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205ace:	00 00 00 
  8004205ad1:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205ad6:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205add:	00 00 00 
  8004205ae0:	41 ff d0             	callq  *%r8
    assert(pp1->pp_ref == 0);
  8004205ae3:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004205ae7:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004205aeb:	66 85 c0             	test   %ax,%ax
  8004205aee:	74 35                	je     8004205b25 <page_check+0x14df>
  8004205af0:	48 b9 c6 f2 20 04 80 	movabs $0x800420f2c6,%rcx
  8004205af7:	00 00 00 
  8004205afa:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205b01:	00 00 00 
  8004205b04:	be 6e 04 00 00       	mov    $0x46e,%esi
  8004205b09:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205b10:	00 00 00 
  8004205b13:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205b18:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205b1f:	00 00 00 
  8004205b22:	41 ff d0             	callq  *%r8
    assert(pp3->pp_ref == 1);
  8004205b25:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004205b29:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004205b2d:	66 83 f8 01          	cmp    $0x1,%ax
  8004205b31:	74 35                	je     8004205b68 <page_check+0x1522>
  8004205b33:	48 b9 41 f2 20 04 80 	movabs $0x800420f241,%rcx
  8004205b3a:	00 00 00 
  8004205b3d:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205b44:	00 00 00 
  8004205b47:	be 6f 04 00 00       	mov    $0x46f,%esi
  8004205b4c:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205b53:	00 00 00 
  8004205b56:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205b5b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205b62:	00 00 00 
  8004205b65:	41 ff d0             	callq  *%r8
	page_remove(boot_pgdir, 0x0);
	assert(pp2->pp_ref == 0);
#endif

    // forcibly take pp3 back
    struct PageInfo *pp_l1 = pa2page(PTE_ADDR(boot_pml4e[0]));
  8004205b68:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205b6f:	00 00 00 
  8004205b72:	48 8b 00             	mov    (%rax),%rax
  8004205b75:	48 8b 00             	mov    (%rax),%rax
  8004205b78:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205b7e:	48 89 c7             	mov    %rax,%rdi
  8004205b81:	48 b8 c4 14 20 04 80 	movabs $0x80042014c4,%rax
  8004205b88:	00 00 00 
  8004205b8b:	ff d0                	callq  *%rax
  8004205b8d:	48 89 85 68 ff ff ff 	mov    %rax,-0x98(%rbp)
    boot_pml4e[0] = 0;
  8004205b94:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205b9b:	00 00 00 
  8004205b9e:	48 8b 00             	mov    (%rax),%rax
  8004205ba1:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
    assert(pp3->pp_ref == 1);
  8004205ba8:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004205bac:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004205bb0:	66 83 f8 01          	cmp    $0x1,%ax
  8004205bb4:	74 35                	je     8004205beb <page_check+0x15a5>
  8004205bb6:	48 b9 41 f2 20 04 80 	movabs $0x800420f241,%rcx
  8004205bbd:	00 00 00 
  8004205bc0:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205bc7:	00 00 00 
  8004205bca:	be 85 04 00 00       	mov    $0x485,%esi
  8004205bcf:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205bd6:	00 00 00 
  8004205bd9:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205bde:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205be5:	00 00 00 
  8004205be8:	41 ff d0             	callq  *%r8
    page_decref(pp_l1);
  8004205beb:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004205bf2:	48 89 c7             	mov    %rax,%rdi
  8004205bf5:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  8004205bfc:	00 00 00 
  8004205bff:	ff d0                	callq  *%rax
    // check pointer arithmetic in pml4e_walk
    if (pp_l1 != pp3) page_decref(pp3);
  8004205c01:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004205c08:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  8004205c0c:	74 13                	je     8004205c21 <page_check+0x15db>
  8004205c0e:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004205c12:	48 89 c7             	mov    %rax,%rdi
  8004205c15:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  8004205c1c:	00 00 00 
  8004205c1f:	ff d0                	callq  *%rax
    if (pp_l1 != pp2) page_decref(pp2);
  8004205c21:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004205c28:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  8004205c2c:	74 13                	je     8004205c41 <page_check+0x15fb>
  8004205c2e:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004205c32:	48 89 c7             	mov    %rax,%rdi
  8004205c35:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  8004205c3c:	00 00 00 
  8004205c3f:	ff d0                	callq  *%rax
    if (pp_l1 != pp0) page_decref(pp0);
  8004205c41:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004205c48:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  8004205c4c:	74 13                	je     8004205c61 <page_check+0x161b>
  8004205c4e:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004205c52:	48 89 c7             	mov    %rax,%rdi
  8004205c55:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  8004205c5c:	00 00 00 
  8004205c5f:	ff d0                	callq  *%rax
    va = (void*)(PGSIZE * 100);
  8004205c61:	48 c7 85 60 ff ff ff 	movq   $0x64000,-0xa0(%rbp)
  8004205c68:	00 40 06 00 
    ptep = pml4e_walk(boot_pml4e, va, 1);
  8004205c6c:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205c73:	00 00 00 
  8004205c76:	48 8b 00             	mov    (%rax),%rax
  8004205c79:	48 8b 8d 60 ff ff ff 	mov    -0xa0(%rbp),%rcx
  8004205c80:	ba 01 00 00 00       	mov    $0x1,%edx
  8004205c85:	48 89 ce             	mov    %rcx,%rsi
  8004205c88:	48 89 c7             	mov    %rax,%rdi
  8004205c8b:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  8004205c92:	00 00 00 
  8004205c95:	ff d0                	callq  *%rax
  8004205c97:	48 89 85 f0 fe ff ff 	mov    %rax,-0x110(%rbp)
    pdpe = KADDR(PTE_ADDR(boot_pml4e[PML4(va)]));
  8004205c9e:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205ca5:	00 00 00 
  8004205ca8:	48 8b 00             	mov    (%rax),%rax
  8004205cab:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  8004205cb2:	48 c1 ea 27          	shr    $0x27,%rdx
  8004205cb6:	81 e2 ff 01 00 00    	and    $0x1ff,%edx
  8004205cbc:	48 c1 e2 03          	shl    $0x3,%rdx
  8004205cc0:	48 01 d0             	add    %rdx,%rax
  8004205cc3:	48 8b 00             	mov    (%rax),%rax
  8004205cc6:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205ccc:	48 89 85 58 ff ff ff 	mov    %rax,-0xa8(%rbp)
  8004205cd3:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  8004205cda:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205cde:	89 85 54 ff ff ff    	mov    %eax,-0xac(%rbp)
  8004205ce4:	8b 95 54 ff ff ff    	mov    -0xac(%rbp),%edx
  8004205cea:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004205cf1:	00 00 00 
  8004205cf4:	48 8b 00             	mov    (%rax),%rax
  8004205cf7:	48 39 c2             	cmp    %rax,%rdx
  8004205cfa:	72 35                	jb     8004205d31 <page_check+0x16eb>
  8004205cfc:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  8004205d03:	48 89 c1             	mov    %rax,%rcx
  8004205d06:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004205d0d:	00 00 00 
  8004205d10:	be 8d 04 00 00       	mov    $0x48d,%esi
  8004205d15:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205d1c:	00 00 00 
  8004205d1f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205d24:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205d2b:	00 00 00 
  8004205d2e:	41 ff d0             	callq  *%r8
  8004205d31:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004205d38:	00 00 00 
  8004205d3b:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  8004205d42:	48 01 d0             	add    %rdx,%rax
  8004205d45:	48 89 45 98          	mov    %rax,-0x68(%rbp)
    pde  = KADDR(PTE_ADDR(pdpe[PDPE(va)]));
  8004205d49:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004205d50:	48 c1 e8 1e          	shr    $0x1e,%rax
  8004205d54:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004205d59:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004205d60:	00 
  8004205d61:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004205d65:	48 01 d0             	add    %rdx,%rax
  8004205d68:	48 8b 00             	mov    (%rax),%rax
  8004205d6b:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205d71:	48 89 85 48 ff ff ff 	mov    %rax,-0xb8(%rbp)
  8004205d78:	48 8b 85 48 ff ff ff 	mov    -0xb8(%rbp),%rax
  8004205d7f:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205d83:	89 85 44 ff ff ff    	mov    %eax,-0xbc(%rbp)
  8004205d89:	8b 95 44 ff ff ff    	mov    -0xbc(%rbp),%edx
  8004205d8f:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004205d96:	00 00 00 
  8004205d99:	48 8b 00             	mov    (%rax),%rax
  8004205d9c:	48 39 c2             	cmp    %rax,%rdx
  8004205d9f:	72 35                	jb     8004205dd6 <page_check+0x1790>
  8004205da1:	48 8b 85 48 ff ff ff 	mov    -0xb8(%rbp),%rax
  8004205da8:	48 89 c1             	mov    %rax,%rcx
  8004205dab:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004205db2:	00 00 00 
  8004205db5:	be 8e 04 00 00       	mov    $0x48e,%esi
  8004205dba:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205dc1:	00 00 00 
  8004205dc4:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205dc9:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205dd0:	00 00 00 
  8004205dd3:	41 ff d0             	callq  *%r8
  8004205dd6:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004205ddd:	00 00 00 
  8004205de0:	48 8b 85 48 ff ff ff 	mov    -0xb8(%rbp),%rax
  8004205de7:	48 01 d0             	add    %rdx,%rax
  8004205dea:	48 89 45 80          	mov    %rax,-0x80(%rbp)
    ptep1 = KADDR(PTE_ADDR(pde[PDX(va)]));
  8004205dee:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004205df5:	48 c1 e8 15          	shr    $0x15,%rax
  8004205df9:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004205dfe:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004205e05:	00 
  8004205e06:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  8004205e0a:	48 01 d0             	add    %rdx,%rax
  8004205e0d:	48 8b 00             	mov    (%rax),%rax
  8004205e10:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205e16:	48 89 85 38 ff ff ff 	mov    %rax,-0xc8(%rbp)
  8004205e1d:	48 8b 85 38 ff ff ff 	mov    -0xc8(%rbp),%rax
  8004205e24:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205e28:	89 85 34 ff ff ff    	mov    %eax,-0xcc(%rbp)
  8004205e2e:	8b 95 34 ff ff ff    	mov    -0xcc(%rbp),%edx
  8004205e34:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004205e3b:	00 00 00 
  8004205e3e:	48 8b 00             	mov    (%rax),%rax
  8004205e41:	48 39 c2             	cmp    %rax,%rdx
  8004205e44:	72 35                	jb     8004205e7b <page_check+0x1835>
  8004205e46:	48 8b 85 38 ff ff ff 	mov    -0xc8(%rbp),%rax
  8004205e4d:	48 89 c1             	mov    %rax,%rcx
  8004205e50:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004205e57:	00 00 00 
  8004205e5a:	be 8f 04 00 00       	mov    $0x48f,%esi
  8004205e5f:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205e66:	00 00 00 
  8004205e69:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205e6e:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205e75:	00 00 00 
  8004205e78:	41 ff d0             	callq  *%r8
  8004205e7b:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004205e82:	00 00 00 
  8004205e85:	48 8b 85 38 ff ff ff 	mov    -0xc8(%rbp),%rax
  8004205e8c:	48 01 d0             	add    %rdx,%rax
  8004205e8f:	48 89 85 28 ff ff ff 	mov    %rax,-0xd8(%rbp)
    assert(ptep == ptep1 + PTX(va));
  8004205e96:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  8004205e9d:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205ea1:	25 ff 01 00 00       	and    $0x1ff,%eax
  8004205ea6:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004205ead:	00 
  8004205eae:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  8004205eb5:	48 01 c2             	add    %rax,%rdx
  8004205eb8:	48 8b 85 f0 fe ff ff 	mov    -0x110(%rbp),%rax
  8004205ebf:	48 39 c2             	cmp    %rax,%rdx
  8004205ec2:	74 35                	je     8004205ef9 <page_check+0x18b3>
  8004205ec4:	48 b9 d7 f2 20 04 80 	movabs $0x800420f2d7,%rcx
  8004205ecb:	00 00 00 
  8004205ece:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004205ed5:	00 00 00 
  8004205ed8:	be 90 04 00 00       	mov    $0x490,%esi
  8004205edd:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205ee4:	00 00 00 
  8004205ee7:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205eec:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205ef3:	00 00 00 
  8004205ef6:	41 ff d0             	callq  *%r8

    // check that new page tables get cleared
    memset(page2kva(pp4), 0xFF, PGSIZE);
  8004205ef9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004205efd:	48 89 c7             	mov    %rax,%rdi
  8004205f00:	48 b8 35 15 20 04 80 	movabs $0x8004201535,%rax
  8004205f07:	00 00 00 
  8004205f0a:	ff d0                	callq  *%rax
  8004205f0c:	ba 00 10 00 00       	mov    $0x1000,%edx
  8004205f11:	be ff 00 00 00       	mov    $0xff,%esi
  8004205f16:	48 89 c7             	mov    %rax,%rdi
  8004205f19:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  8004205f20:	00 00 00 
  8004205f23:	ff d0                	callq  *%rax
    pml4e_walk(boot_pml4e, 0x0, 1);
  8004205f25:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205f2c:	00 00 00 
  8004205f2f:	48 8b 00             	mov    (%rax),%rax
  8004205f32:	ba 01 00 00 00       	mov    $0x1,%edx
  8004205f37:	be 00 00 00 00       	mov    $0x0,%esi
  8004205f3c:	48 89 c7             	mov    %rax,%rdi
  8004205f3f:	48 b8 5d 28 20 04 80 	movabs $0x800420285d,%rax
  8004205f46:	00 00 00 
  8004205f49:	ff d0                	callq  *%rax
    pdpe = KADDR(PTE_ADDR(boot_pml4e[0]));
  8004205f4b:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004205f52:	00 00 00 
  8004205f55:	48 8b 00             	mov    (%rax),%rax
  8004205f58:	48 8b 00             	mov    (%rax),%rax
  8004205f5b:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205f61:	48 89 85 20 ff ff ff 	mov    %rax,-0xe0(%rbp)
  8004205f68:	48 8b 85 20 ff ff ff 	mov    -0xe0(%rbp),%rax
  8004205f6f:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205f73:	89 85 1c ff ff ff    	mov    %eax,-0xe4(%rbp)
  8004205f79:	8b 95 1c ff ff ff    	mov    -0xe4(%rbp),%edx
  8004205f7f:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004205f86:	00 00 00 
  8004205f89:	48 8b 00             	mov    (%rax),%rax
  8004205f8c:	48 39 c2             	cmp    %rax,%rdx
  8004205f8f:	72 35                	jb     8004205fc6 <page_check+0x1980>
  8004205f91:	48 8b 85 20 ff ff ff 	mov    -0xe0(%rbp),%rax
  8004205f98:	48 89 c1             	mov    %rax,%rcx
  8004205f9b:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  8004205fa2:	00 00 00 
  8004205fa5:	be 95 04 00 00       	mov    $0x495,%esi
  8004205faa:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004205fb1:	00 00 00 
  8004205fb4:	b8 00 00 00 00       	mov    $0x0,%eax
  8004205fb9:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004205fc0:	00 00 00 
  8004205fc3:	41 ff d0             	callq  *%r8
  8004205fc6:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004205fcd:	00 00 00 
  8004205fd0:	48 8b 85 20 ff ff ff 	mov    -0xe0(%rbp),%rax
  8004205fd7:	48 01 d0             	add    %rdx,%rax
  8004205fda:	48 89 45 98          	mov    %rax,-0x68(%rbp)
    pde  = KADDR(PTE_ADDR(pdpe[0]));
  8004205fde:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004205fe2:	48 8b 00             	mov    (%rax),%rax
  8004205fe5:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004205feb:	48 89 85 10 ff ff ff 	mov    %rax,-0xf0(%rbp)
  8004205ff2:	48 8b 85 10 ff ff ff 	mov    -0xf0(%rbp),%rax
  8004205ff9:	48 c1 e8 0c          	shr    $0xc,%rax
  8004205ffd:	89 85 0c ff ff ff    	mov    %eax,-0xf4(%rbp)
  8004206003:	8b 95 0c ff ff ff    	mov    -0xf4(%rbp),%edx
  8004206009:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  8004206010:	00 00 00 
  8004206013:	48 8b 00             	mov    (%rax),%rax
  8004206016:	48 39 c2             	cmp    %rax,%rdx
  8004206019:	72 35                	jb     8004206050 <page_check+0x1a0a>
  800420601b:	48 8b 85 10 ff ff ff 	mov    -0xf0(%rbp),%rax
  8004206022:	48 89 c1             	mov    %rax,%rcx
  8004206025:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  800420602c:	00 00 00 
  800420602f:	be 96 04 00 00       	mov    $0x496,%esi
  8004206034:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420603b:	00 00 00 
  800420603e:	b8 00 00 00 00       	mov    $0x0,%eax
  8004206043:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420604a:	00 00 00 
  800420604d:	41 ff d0             	callq  *%r8
  8004206050:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  8004206057:	00 00 00 
  800420605a:	48 8b 85 10 ff ff ff 	mov    -0xf0(%rbp),%rax
  8004206061:	48 01 d0             	add    %rdx,%rax
  8004206064:	48 89 45 80          	mov    %rax,-0x80(%rbp)
    ptep  = KADDR(PTE_ADDR(pde[0]));
  8004206068:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420606c:	48 8b 00             	mov    (%rax),%rax
  800420606f:	48 25 00 f0 ff ff    	and    $0xfffffffffffff000,%rax
  8004206075:	48 89 85 00 ff ff ff 	mov    %rax,-0x100(%rbp)
  800420607c:	48 8b 85 00 ff ff ff 	mov    -0x100(%rbp),%rax
  8004206083:	48 c1 e8 0c          	shr    $0xc,%rax
  8004206087:	89 85 fc fe ff ff    	mov    %eax,-0x104(%rbp)
  800420608d:	8b 95 fc fe ff ff    	mov    -0x104(%rbp),%edx
  8004206093:	48 b8 88 2d 22 04 80 	movabs $0x8004222d88,%rax
  800420609a:	00 00 00 
  800420609d:	48 8b 00             	mov    (%rax),%rax
  80042060a0:	48 39 c2             	cmp    %rax,%rdx
  80042060a3:	72 35                	jb     80042060da <page_check+0x1a94>
  80042060a5:	48 8b 85 00 ff ff ff 	mov    -0x100(%rbp),%rax
  80042060ac:	48 89 c1             	mov    %rax,%rcx
  80042060af:	48 ba d0 e6 20 04 80 	movabs $0x800420e6d0,%rdx
  80042060b6:	00 00 00 
  80042060b9:	be 97 04 00 00       	mov    $0x497,%esi
  80042060be:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042060c5:	00 00 00 
  80042060c8:	b8 00 00 00 00       	mov    $0x0,%eax
  80042060cd:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042060d4:	00 00 00 
  80042060d7:	41 ff d0             	callq  *%r8
  80042060da:	48 ba 00 00 00 04 80 	movabs $0x8004000000,%rdx
  80042060e1:	00 00 00 
  80042060e4:	48 8b 85 00 ff ff ff 	mov    -0x100(%rbp),%rax
  80042060eb:	48 01 d0             	add    %rdx,%rax
  80042060ee:	48 89 85 f0 fe ff ff 	mov    %rax,-0x110(%rbp)
    for(i=0; i<NPTENTRIES; i++)
  80042060f5:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%rbp)
  80042060fc:	eb 58                	jmp    8004206156 <page_check+0x1b10>
        assert((ptep[i] & PTE_P) == 0);
  80042060fe:	48 8b 85 f0 fe ff ff 	mov    -0x110(%rbp),%rax
  8004206105:	8b 55 ec             	mov    -0x14(%rbp),%edx
  8004206108:	48 63 d2             	movslq %edx,%rdx
  800420610b:	48 c1 e2 03          	shl    $0x3,%rdx
  800420610f:	48 01 d0             	add    %rdx,%rax
  8004206112:	48 8b 00             	mov    (%rax),%rax
  8004206115:	83 e0 01             	and    $0x1,%eax
  8004206118:	48 85 c0             	test   %rax,%rax
  800420611b:	74 35                	je     8004206152 <page_check+0x1b0c>
  800420611d:	48 b9 ef f2 20 04 80 	movabs $0x800420f2ef,%rcx
  8004206124:	00 00 00 
  8004206127:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420612e:	00 00 00 
  8004206131:	be 99 04 00 00       	mov    $0x499,%esi
  8004206136:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420613d:	00 00 00 
  8004206140:	b8 00 00 00 00       	mov    $0x0,%eax
  8004206145:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420614c:	00 00 00 
  800420614f:	41 ff d0             	callq  *%r8
    memset(page2kva(pp4), 0xFF, PGSIZE);
    pml4e_walk(boot_pml4e, 0x0, 1);
    pdpe = KADDR(PTE_ADDR(boot_pml4e[0]));
    pde  = KADDR(PTE_ADDR(pdpe[0]));
    ptep  = KADDR(PTE_ADDR(pde[0]));
    for(i=0; i<NPTENTRIES; i++)
  8004206152:	83 45 ec 01          	addl   $0x1,-0x14(%rbp)
  8004206156:	81 7d ec ff 01 00 00 	cmpl   $0x1ff,-0x14(%rbp)
  800420615d:	7e 9f                	jle    80042060fe <page_check+0x1ab8>
        assert((ptep[i] & PTE_P) == 0);
    boot_pml4e[0] = 0;
  800420615f:	48 b8 80 2d 22 04 80 	movabs $0x8004222d80,%rax
  8004206166:	00 00 00 
  8004206169:	48 8b 00             	mov    (%rax),%rax
  800420616c:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)

    // give free list back
    page_free_list = fl;
  8004206173:	48 b8 d8 28 22 04 80 	movabs $0x80042228d8,%rax
  800420617a:	00 00 00 
  800420617d:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  8004206181:	48 89 10             	mov    %rdx,(%rax)

    // free the pages we took
    page_decref(pp0);
  8004206184:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  8004206188:	48 89 c7             	mov    %rax,%rdi
  800420618b:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  8004206192:	00 00 00 
  8004206195:	ff d0                	callq  *%rax
    page_decref(pp2);
  8004206197:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420619b:	48 89 c7             	mov    %rax,%rdi
  800420619e:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  80042061a5:	00 00 00 
  80042061a8:	ff d0                	callq  *%rax
    page_decref(pp3);
  80042061aa:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80042061ae:	48 89 c7             	mov    %rax,%rdi
  80042061b1:	48 b8 1c 28 20 04 80 	movabs $0x800420281c,%rax
  80042061b8:	00 00 00 
  80042061bb:	ff d0                	callq  *%rax

    // Triple check that we got the ref counts right
    assert(pp0->pp_ref == 0);
  80042061bd:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  80042061c1:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042061c5:	66 85 c0             	test   %ax,%ax
  80042061c8:	74 35                	je     80042061ff <page_check+0x1bb9>
  80042061ca:	48 b9 06 f3 20 04 80 	movabs $0x800420f306,%rcx
  80042061d1:	00 00 00 
  80042061d4:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042061db:	00 00 00 
  80042061de:	be a5 04 00 00       	mov    $0x4a5,%esi
  80042061e3:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042061ea:	00 00 00 
  80042061ed:	b8 00 00 00 00       	mov    $0x0,%eax
  80042061f2:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042061f9:	00 00 00 
  80042061fc:	41 ff d0             	callq  *%r8
    assert(pp1->pp_ref == 0);
  80042061ff:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  8004206203:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004206207:	66 85 c0             	test   %ax,%ax
  800420620a:	74 35                	je     8004206241 <page_check+0x1bfb>
  800420620c:	48 b9 c6 f2 20 04 80 	movabs $0x800420f2c6,%rcx
  8004206213:	00 00 00 
  8004206216:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420621d:	00 00 00 
  8004206220:	be a6 04 00 00       	mov    $0x4a6,%esi
  8004206225:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420622c:	00 00 00 
  800420622f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004206234:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420623b:	00 00 00 
  800420623e:	41 ff d0             	callq  *%r8
    assert(pp2->pp_ref == 0);
  8004206241:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004206245:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004206249:	66 85 c0             	test   %ax,%ax
  800420624c:	74 35                	je     8004206283 <page_check+0x1c3d>
  800420624e:	48 b9 17 f3 20 04 80 	movabs $0x800420f317,%rcx
  8004206255:	00 00 00 
  8004206258:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  800420625f:	00 00 00 
  8004206262:	be a7 04 00 00       	mov    $0x4a7,%esi
  8004206267:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  800420626e:	00 00 00 
  8004206271:	b8 00 00 00 00       	mov    $0x0,%eax
  8004206276:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420627d:	00 00 00 
  8004206280:	41 ff d0             	callq  *%r8
    assert(pp3->pp_ref == 0);
  8004206283:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004206287:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  800420628b:	66 85 c0             	test   %ax,%ax
  800420628e:	74 35                	je     80042062c5 <page_check+0x1c7f>
  8004206290:	48 b9 28 f3 20 04 80 	movabs $0x800420f328,%rcx
  8004206297:	00 00 00 
  800420629a:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042062a1:	00 00 00 
  80042062a4:	be a8 04 00 00       	mov    $0x4a8,%esi
  80042062a9:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042062b0:	00 00 00 
  80042062b3:	b8 00 00 00 00       	mov    $0x0,%eax
  80042062b8:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042062bf:	00 00 00 
  80042062c2:	41 ff d0             	callq  *%r8
    assert(pp4->pp_ref == 0);
  80042062c5:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042062c9:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042062cd:	66 85 c0             	test   %ax,%ax
  80042062d0:	74 35                	je     8004206307 <page_check+0x1cc1>
  80042062d2:	48 b9 39 f3 20 04 80 	movabs $0x800420f339,%rcx
  80042062d9:	00 00 00 
  80042062dc:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  80042062e3:	00 00 00 
  80042062e6:	be a9 04 00 00       	mov    $0x4a9,%esi
  80042062eb:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  80042062f2:	00 00 00 
  80042062f5:	b8 00 00 00 00       	mov    $0x0,%eax
  80042062fa:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004206301:	00 00 00 
  8004206304:	41 ff d0             	callq  *%r8
    assert(pp5->pp_ref == 0);
  8004206307:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420630b:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  800420630f:	66 85 c0             	test   %ax,%ax
  8004206312:	74 35                	je     8004206349 <page_check+0x1d03>
  8004206314:	48 b9 4a f3 20 04 80 	movabs $0x800420f34a,%rcx
  800420631b:	00 00 00 
  800420631e:	48 ba 49 e7 20 04 80 	movabs $0x800420e749,%rdx
  8004206325:	00 00 00 
  8004206328:	be aa 04 00 00       	mov    $0x4aa,%esi
  800420632d:	48 bf 5e e7 20 04 80 	movabs $0x800420e75e,%rdi
  8004206334:	00 00 00 
  8004206337:	b8 00 00 00 00       	mov    $0x0,%eax
  800420633c:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004206343:	00 00 00 
  8004206346:	41 ff d0             	callq  *%r8

    cprintf("check_page() succeeded!\n");
  8004206349:	48 bf 5b f3 20 04 80 	movabs $0x800420f35b,%rdi
  8004206350:	00 00 00 
  8004206353:	b8 00 00 00 00       	mov    $0x0,%eax
  8004206358:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  800420635f:	00 00 00 
  8004206362:	ff d2                	callq  *%rdx
}
  8004206364:	48 81 c4 08 01 00 00 	add    $0x108,%rsp
  800420636b:	5b                   	pop    %rbx
  800420636c:	5d                   	pop    %rbp
  800420636d:	c3                   	retq   

000000800420636e <mc146818_read>:
#include <kern/kclock.h>


unsigned
mc146818_read(unsigned reg)
{
  800420636e:	55                   	push   %rbp
  800420636f:	48 89 e5             	mov    %rsp,%rbp
  8004206372:	48 83 ec 14          	sub    $0x14,%rsp
  8004206376:	89 7d ec             	mov    %edi,-0x14(%rbp)
	outb(IO_RTC, reg);
  8004206379:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420637c:	0f b6 c0             	movzbl %al,%eax
  800420637f:	c7 45 fc 70 00 00 00 	movl   $0x70,-0x4(%rbp)
  8004206386:	88 45 fb             	mov    %al,-0x5(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  8004206389:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  800420638d:	8b 55 fc             	mov    -0x4(%rbp),%edx
  8004206390:	ee                   	out    %al,(%dx)
  8004206391:	c7 45 f4 71 00 00 00 	movl   $0x71,-0xc(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  8004206398:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420639b:	89 c2                	mov    %eax,%edx
  800420639d:	ec                   	in     (%dx),%al
  800420639e:	88 45 f3             	mov    %al,-0xd(%rbp)
	return data;
  80042063a1:	0f b6 45 f3          	movzbl -0xd(%rbp),%eax
	return inb(IO_RTC+1);
  80042063a5:	0f b6 c0             	movzbl %al,%eax
}
  80042063a8:	c9                   	leaveq 
  80042063a9:	c3                   	retq   

00000080042063aa <mc146818_write>:

void
mc146818_write(unsigned reg, unsigned datum)
{
  80042063aa:	55                   	push   %rbp
  80042063ab:	48 89 e5             	mov    %rsp,%rbp
  80042063ae:	48 83 ec 18          	sub    $0x18,%rsp
  80042063b2:	89 7d ec             	mov    %edi,-0x14(%rbp)
  80042063b5:	89 75 e8             	mov    %esi,-0x18(%rbp)
	outb(IO_RTC, reg);
  80042063b8:	8b 45 ec             	mov    -0x14(%rbp),%eax
  80042063bb:	0f b6 c0             	movzbl %al,%eax
  80042063be:	c7 45 fc 70 00 00 00 	movl   $0x70,-0x4(%rbp)
  80042063c5:	88 45 fb             	mov    %al,-0x5(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  80042063c8:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  80042063cc:	8b 55 fc             	mov    -0x4(%rbp),%edx
  80042063cf:	ee                   	out    %al,(%dx)
	outb(IO_RTC+1, datum);
  80042063d0:	8b 45 e8             	mov    -0x18(%rbp),%eax
  80042063d3:	0f b6 c0             	movzbl %al,%eax
  80042063d6:	c7 45 f4 71 00 00 00 	movl   $0x71,-0xc(%rbp)
  80042063dd:	88 45 f3             	mov    %al,-0xd(%rbp)
  80042063e0:	0f b6 45 f3          	movzbl -0xd(%rbp),%eax
  80042063e4:	8b 55 f4             	mov    -0xc(%rbp),%edx
  80042063e7:	ee                   	out    %al,(%dx)
}
  80042063e8:	c9                   	leaveq 
  80042063e9:	c3                   	retq   

00000080042063ea <putch>:
#include <inc/stdarg.h>


static void
putch(int ch, int *cnt)
{
  80042063ea:	55                   	push   %rbp
  80042063eb:	48 89 e5             	mov    %rsp,%rbp
  80042063ee:	48 83 ec 10          	sub    $0x10,%rsp
  80042063f2:	89 7d fc             	mov    %edi,-0x4(%rbp)
  80042063f5:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	cputchar(ch);
  80042063f9:	8b 45 fc             	mov    -0x4(%rbp),%eax
  80042063fc:	89 c7                	mov    %eax,%edi
  80042063fe:	48 b8 cf 0d 20 04 80 	movabs $0x8004200dcf,%rax
  8004206405:	00 00 00 
  8004206408:	ff d0                	callq  *%rax
	*cnt++;
  800420640a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420640e:	48 83 c0 04          	add    $0x4,%rax
  8004206412:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
}
  8004206416:	c9                   	leaveq 
  8004206417:	c3                   	retq   

0000008004206418 <vcprintf>:

int
vcprintf(const char *fmt, va_list ap)
{
  8004206418:	55                   	push   %rbp
  8004206419:	48 89 e5             	mov    %rsp,%rbp
  800420641c:	48 83 ec 30          	sub    $0x30,%rsp
  8004206420:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  8004206424:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
	int cnt = 0;
  8004206428:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
	va_list aq;
	va_copy(aq,ap);
  800420642f:	48 8d 45 e0          	lea    -0x20(%rbp),%rax
  8004206433:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  8004206437:	48 8b 0a             	mov    (%rdx),%rcx
  800420643a:	48 89 08             	mov    %rcx,(%rax)
  800420643d:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  8004206441:	48 89 48 08          	mov    %rcx,0x8(%rax)
  8004206445:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  8004206449:	48 89 50 10          	mov    %rdx,0x10(%rax)
	vprintfmt((void*)putch, &cnt, fmt, aq);
  800420644d:	48 8d 4d e0          	lea    -0x20(%rbp),%rcx
  8004206451:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  8004206455:	48 8d 45 fc          	lea    -0x4(%rbp),%rax
  8004206459:	48 89 c6             	mov    %rax,%rsi
  800420645c:	48 bf ea 63 20 04 80 	movabs $0x80042063ea,%rdi
  8004206463:	00 00 00 
  8004206466:	48 b8 ca 73 20 04 80 	movabs $0x80042073ca,%rax
  800420646d:	00 00 00 
  8004206470:	ff d0                	callq  *%rax
	va_end(aq);
	return cnt;
  8004206472:	8b 45 fc             	mov    -0x4(%rbp),%eax

}
  8004206475:	c9                   	leaveq 
  8004206476:	c3                   	retq   

0000008004206477 <cprintf>:

int
cprintf(const char *fmt, ...)
{
  8004206477:	55                   	push   %rbp
  8004206478:	48 89 e5             	mov    %rsp,%rbp
  800420647b:	48 81 ec 00 01 00 00 	sub    $0x100,%rsp
  8004206482:	48 89 b5 58 ff ff ff 	mov    %rsi,-0xa8(%rbp)
  8004206489:	48 89 95 60 ff ff ff 	mov    %rdx,-0xa0(%rbp)
  8004206490:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  8004206497:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  800420649e:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  80042064a5:	84 c0                	test   %al,%al
  80042064a7:	74 20                	je     80042064c9 <cprintf+0x52>
  80042064a9:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  80042064ad:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  80042064b1:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  80042064b5:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  80042064b9:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  80042064bd:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  80042064c1:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  80042064c5:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  80042064c9:	48 89 bd 08 ff ff ff 	mov    %rdi,-0xf8(%rbp)
	va_list ap;
	int cnt;
	va_start(ap, fmt);
  80042064d0:	c7 85 30 ff ff ff 08 	movl   $0x8,-0xd0(%rbp)
  80042064d7:	00 00 00 
  80042064da:	c7 85 34 ff ff ff 30 	movl   $0x30,-0xcc(%rbp)
  80042064e1:	00 00 00 
  80042064e4:	48 8d 45 10          	lea    0x10(%rbp),%rax
  80042064e8:	48 89 85 38 ff ff ff 	mov    %rax,-0xc8(%rbp)
  80042064ef:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  80042064f6:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
	va_list aq;
	va_copy(aq,ap);
  80042064fd:	48 8d 85 18 ff ff ff 	lea    -0xe8(%rbp),%rax
  8004206504:	48 8d 95 30 ff ff ff 	lea    -0xd0(%rbp),%rdx
  800420650b:	48 8b 0a             	mov    (%rdx),%rcx
  800420650e:	48 89 08             	mov    %rcx,(%rax)
  8004206511:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  8004206515:	48 89 48 08          	mov    %rcx,0x8(%rax)
  8004206519:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  800420651d:	48 89 50 10          	mov    %rdx,0x10(%rax)
	cnt = vcprintf(fmt, aq);
  8004206521:	48 8d 95 18 ff ff ff 	lea    -0xe8(%rbp),%rdx
  8004206528:	48 8b 85 08 ff ff ff 	mov    -0xf8(%rbp),%rax
  800420652f:	48 89 d6             	mov    %rdx,%rsi
  8004206532:	48 89 c7             	mov    %rax,%rdi
  8004206535:	48 b8 18 64 20 04 80 	movabs $0x8004206418,%rax
  800420653c:	00 00 00 
  800420653f:	ff d0                	callq  *%rax
  8004206541:	89 85 4c ff ff ff    	mov    %eax,-0xb4(%rbp)
	va_end(aq);

	return cnt;
  8004206547:	8b 85 4c ff ff ff    	mov    -0xb4(%rbp),%eax
}
  800420654d:	c9                   	leaveq 
  800420654e:	c3                   	retq   

000000800420654f <syscall>:


// Dispatches to the correct kernel function, passing the arguments.
int64_t
syscall(uint64_t syscallno, uint64_t a1, uint64_t a2, uint64_t a3, uint64_t a4, uint64_t a5)
{
  800420654f:	55                   	push   %rbp
  8004206550:	48 89 e5             	mov    %rsp,%rbp
  8004206553:	48 83 ec 30          	sub    $0x30,%rsp
  8004206557:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  800420655b:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  800420655f:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004206563:	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
  8004206567:	4c 89 45 d8          	mov    %r8,-0x28(%rbp)
  800420656b:	4c 89 4d d0          	mov    %r9,-0x30(%rbp)
	// Call the function corresponding to the 'syscallno' parameter.
	// Return any appropriate return value.
	// LAB 3: Your code here.

	panic("syscall not implemented");
  800420656f:	48 ba 74 f3 20 04 80 	movabs $0x800420f374,%rdx
  8004206576:	00 00 00 
  8004206579:	be 0e 00 00 00       	mov    $0xe,%esi
  800420657e:	48 bf 8c f3 20 04 80 	movabs $0x800420f38c,%rdi
  8004206585:	00 00 00 
  8004206588:	b8 00 00 00 00       	mov    $0x0,%eax
  800420658d:	48 b9 14 01 20 04 80 	movabs $0x8004200114,%rcx
  8004206594:	00 00 00 
  8004206597:	ff d1                	callq  *%rcx

0000008004206599 <list_func_die>:

#endif


int list_func_die(struct Ripdebuginfo *info, Dwarf_Die *die, uint64_t addr)
{
  8004206599:	55                   	push   %rbp
  800420659a:	48 89 e5             	mov    %rsp,%rbp
  800420659d:	48 81 ec f0 61 00 00 	sub    $0x61f0,%rsp
  80042065a4:	48 89 bd 58 9e ff ff 	mov    %rdi,-0x61a8(%rbp)
  80042065ab:	48 89 b5 50 9e ff ff 	mov    %rsi,-0x61b0(%rbp)
  80042065b2:	48 89 95 48 9e ff ff 	mov    %rdx,-0x61b8(%rbp)
	_Dwarf_Line ln;
	Dwarf_Attribute *low;
	Dwarf_Attribute *high;
	Dwarf_CU *cu = die->cu_header;
  80042065b9:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  80042065c0:	48 8b 80 60 03 00 00 	mov    0x360(%rax),%rax
  80042065c7:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	Dwarf_Die *cudie = die->cu_die; 
  80042065cb:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  80042065d2:	48 8b 80 68 03 00 00 	mov    0x368(%rax),%rax
  80042065d9:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	Dwarf_Die ret, sib=*die; 
  80042065dd:	48 8b 95 50 9e ff ff 	mov    -0x61b0(%rbp),%rdx
  80042065e4:	48 8d 85 70 9e ff ff 	lea    -0x6190(%rbp),%rax
  80042065eb:	48 89 d1             	mov    %rdx,%rcx
  80042065ee:	ba 70 30 00 00       	mov    $0x3070,%edx
  80042065f3:	48 89 ce             	mov    %rcx,%rsi
  80042065f6:	48 89 c7             	mov    %rax,%rdi
  80042065f9:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  8004206600:	00 00 00 
  8004206603:	ff d0                	callq  *%rax
	Dwarf_Attribute *attr;
	uint64_t offset;
	uint64_t ret_val=8;
  8004206605:	48 c7 45 f8 08 00 00 	movq   $0x8,-0x8(%rbp)
  800420660c:	00 
	uint64_t ret_offset=0;
  800420660d:	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
  8004206614:	00 

	if(die->die_tag != DW_TAG_subprogram)
  8004206615:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  800420661c:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004206620:	48 83 f8 2e          	cmp    $0x2e,%rax
  8004206624:	74 0a                	je     8004206630 <list_func_die+0x97>
		return 0;
  8004206626:	b8 00 00 00 00       	mov    $0x0,%eax
  800420662b:	e9 cd 06 00 00       	jmpq   8004206cfd <list_func_die+0x764>

	memset(&ln, 0, sizeof(_Dwarf_Line));
  8004206630:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  8004206637:	ba 38 00 00 00       	mov    $0x38,%edx
  800420663c:	be 00 00 00 00       	mov    $0x0,%esi
  8004206641:	48 89 c7             	mov    %rax,%rdi
  8004206644:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420664b:	00 00 00 
  800420664e:	ff d0                	callq  *%rax

	low  = _dwarf_attr_find(die, DW_AT_low_pc);
  8004206650:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  8004206657:	be 11 00 00 00       	mov    $0x11,%esi
  800420665c:	48 89 c7             	mov    %rax,%rdi
  800420665f:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206666:	00 00 00 
  8004206669:	ff d0                	callq  *%rax
  800420666b:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	high = _dwarf_attr_find(die, DW_AT_high_pc);
  800420666f:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  8004206676:	be 12 00 00 00       	mov    $0x12,%esi
  800420667b:	48 89 c7             	mov    %rax,%rdi
  800420667e:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206685:	00 00 00 
  8004206688:	ff d0                	callq  *%rax
  800420668a:	48 89 45 c8          	mov    %rax,-0x38(%rbp)

	if((low && (low->u[0].u64 < addr)) && (high && (high->u[0].u64 > addr)))
  800420668e:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  8004206693:	0f 84 5f 06 00 00    	je     8004206cf8 <list_func_die+0x75f>
  8004206699:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420669d:	48 8b 40 28          	mov    0x28(%rax),%rax
  80042066a1:	48 3b 85 48 9e ff ff 	cmp    -0x61b8(%rbp),%rax
  80042066a8:	0f 83 4a 06 00 00    	jae    8004206cf8 <list_func_die+0x75f>
  80042066ae:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  80042066b3:	0f 84 3f 06 00 00    	je     8004206cf8 <list_func_die+0x75f>
  80042066b9:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042066bd:	48 8b 40 28          	mov    0x28(%rax),%rax
  80042066c1:	48 3b 85 48 9e ff ff 	cmp    -0x61b8(%rbp),%rax
  80042066c8:	0f 86 2a 06 00 00    	jbe    8004206cf8 <list_func_die+0x75f>
	{
		info->rip_file = die->cu_die->die_name;
  80042066ce:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  80042066d5:	48 8b 80 68 03 00 00 	mov    0x368(%rax),%rax
  80042066dc:	48 8b 90 50 03 00 00 	mov    0x350(%rax),%rdx
  80042066e3:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  80042066ea:	48 89 10             	mov    %rdx,(%rax)

		info->rip_fn_name = die->die_name;
  80042066ed:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  80042066f4:	48 8b 90 50 03 00 00 	mov    0x350(%rax),%rdx
  80042066fb:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206702:	48 89 50 10          	mov    %rdx,0x10(%rax)
		info->rip_fn_namelen = strlen(die->die_name);
  8004206706:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  800420670d:	48 8b 80 50 03 00 00 	mov    0x350(%rax),%rax
  8004206714:	48 89 c7             	mov    %rax,%rdi
  8004206717:	48 b8 c2 7c 20 04 80 	movabs $0x8004207cc2,%rax
  800420671e:	00 00 00 
  8004206721:	ff d0                	callq  *%rax
  8004206723:	48 8b 95 58 9e ff ff 	mov    -0x61a8(%rbp),%rdx
  800420672a:	89 42 18             	mov    %eax,0x18(%rdx)

		info->rip_fn_addr = (uintptr_t)low->u[0].u64;
  800420672d:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004206731:	48 8b 50 28          	mov    0x28(%rax),%rdx
  8004206735:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  800420673c:	48 89 50 20          	mov    %rdx,0x20(%rax)

		assert(die->cu_die);	
  8004206740:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  8004206747:	48 8b 80 68 03 00 00 	mov    0x368(%rax),%rax
  800420674e:	48 85 c0             	test   %rax,%rax
  8004206751:	75 35                	jne    8004206788 <list_func_die+0x1ef>
  8004206753:	48 b9 c0 f6 20 04 80 	movabs $0x800420f6c0,%rcx
  800420675a:	00 00 00 
  800420675d:	48 ba cc f6 20 04 80 	movabs $0x800420f6cc,%rdx
  8004206764:	00 00 00 
  8004206767:	be 88 00 00 00       	mov    $0x88,%esi
  800420676c:	48 bf e1 f6 20 04 80 	movabs $0x800420f6e1,%rdi
  8004206773:	00 00 00 
  8004206776:	b8 00 00 00 00       	mov    $0x0,%eax
  800420677b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004206782:	00 00 00 
  8004206785:	41 ff d0             	callq  *%r8
		dwarf_srclines(die->cu_die, &ln, addr, NULL); 
  8004206788:	48 8b 85 50 9e ff ff 	mov    -0x61b0(%rbp),%rax
  800420678f:	48 8b 80 68 03 00 00 	mov    0x368(%rax),%rax
  8004206796:	48 8b 95 48 9e ff ff 	mov    -0x61b8(%rbp),%rdx
  800420679d:	48 8d b5 50 ff ff ff 	lea    -0xb0(%rbp),%rsi
  80042067a4:	b9 00 00 00 00       	mov    $0x0,%ecx
  80042067a9:	48 89 c7             	mov    %rax,%rdi
  80042067ac:	48 b8 23 d5 20 04 80 	movabs $0x800420d523,%rax
  80042067b3:	00 00 00 
  80042067b6:	ff d0                	callq  *%rax

		info->rip_line = ln.ln_lineno;
  80042067b8:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042067bf:	89 c2                	mov    %eax,%edx
  80042067c1:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  80042067c8:	89 50 08             	mov    %edx,0x8(%rax)
		info->rip_fn_narg = 0;
  80042067cb:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  80042067d2:	c7 40 28 00 00 00 00 	movl   $0x0,0x28(%rax)

		Dwarf_Attribute* attr;

		if(dwarf_child(dbg, cu, &sib, &ret) != DW_DLE_NO_ENTRY)
  80042067d9:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  80042067e0:	00 00 00 
  80042067e3:	48 8b 00             	mov    (%rax),%rax
  80042067e6:	48 8d 8d e0 ce ff ff 	lea    -0x3120(%rbp),%rcx
  80042067ed:	48 8d 95 70 9e ff ff 	lea    -0x6190(%rbp),%rdx
  80042067f4:	48 8b 75 e0          	mov    -0x20(%rbp),%rsi
  80042067f8:	48 89 c7             	mov    %rax,%rdi
  80042067fb:	48 b8 d3 a1 20 04 80 	movabs $0x800420a1d3,%rax
  8004206802:	00 00 00 
  8004206805:	ff d0                	callq  *%rax
  8004206807:	83 f8 04             	cmp    $0x4,%eax
  800420680a:	0f 84 e1 04 00 00    	je     8004206cf1 <list_func_die+0x758>
		{
			if(ret.die_tag != DW_TAG_formal_parameter)
  8004206810:	48 8b 85 f8 ce ff ff 	mov    -0x3108(%rbp),%rax
  8004206817:	48 83 f8 05          	cmp    $0x5,%rax
  800420681b:	74 05                	je     8004206822 <list_func_die+0x289>
				goto last;
  800420681d:	e9 cf 04 00 00       	jmpq   8004206cf1 <list_func_die+0x758>

			attr = _dwarf_attr_find(&ret, DW_AT_type);
  8004206822:	48 8d 85 e0 ce ff ff 	lea    -0x3120(%rbp),%rax
  8004206829:	be 49 00 00 00       	mov    $0x49,%esi
  800420682e:	48 89 c7             	mov    %rax,%rdi
  8004206831:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206838:	00 00 00 
  800420683b:	ff d0                	callq  *%rax
  800420683d:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	
		try_again:
			if(attr != NULL)
  8004206841:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004206846:	0f 84 d7 00 00 00    	je     8004206923 <list_func_die+0x38a>
			{
				offset = (uint64_t)cu->cu_offset + attr->u[0].u64;
  800420684c:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004206850:	48 8b 50 30          	mov    0x30(%rax),%rdx
  8004206854:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206858:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420685c:	48 01 d0             	add    %rdx,%rax
  800420685f:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
				dwarf_offdie(dbg, offset, &sib, *cu);
  8004206863:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420686a:	00 00 00 
  800420686d:	48 8b 08             	mov    (%rax),%rcx
  8004206870:	48 8d 95 70 9e ff ff 	lea    -0x6190(%rbp),%rdx
  8004206877:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  800420687b:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420687f:	48 8b 38             	mov    (%rax),%rdi
  8004206882:	48 89 3c 24          	mov    %rdi,(%rsp)
  8004206886:	48 8b 78 08          	mov    0x8(%rax),%rdi
  800420688a:	48 89 7c 24 08       	mov    %rdi,0x8(%rsp)
  800420688f:	48 8b 78 10          	mov    0x10(%rax),%rdi
  8004206893:	48 89 7c 24 10       	mov    %rdi,0x10(%rsp)
  8004206898:	48 8b 78 18          	mov    0x18(%rax),%rdi
  800420689c:	48 89 7c 24 18       	mov    %rdi,0x18(%rsp)
  80042068a1:	48 8b 78 20          	mov    0x20(%rax),%rdi
  80042068a5:	48 89 7c 24 20       	mov    %rdi,0x20(%rsp)
  80042068aa:	48 8b 78 28          	mov    0x28(%rax),%rdi
  80042068ae:	48 89 7c 24 28       	mov    %rdi,0x28(%rsp)
  80042068b3:	48 8b 40 30          	mov    0x30(%rax),%rax
  80042068b7:	48 89 44 24 30       	mov    %rax,0x30(%rsp)
  80042068bc:	48 89 cf             	mov    %rcx,%rdi
  80042068bf:	48 b8 f9 9d 20 04 80 	movabs $0x8004209df9,%rax
  80042068c6:	00 00 00 
  80042068c9:	ff d0                	callq  *%rax
				attr = _dwarf_attr_find(&sib, DW_AT_byte_size);
  80042068cb:	48 8d 85 70 9e ff ff 	lea    -0x6190(%rbp),%rax
  80042068d2:	be 0b 00 00 00       	mov    $0xb,%esi
  80042068d7:	48 89 c7             	mov    %rax,%rdi
  80042068da:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  80042068e1:	00 00 00 
  80042068e4:	ff d0                	callq  *%rax
  80042068e6:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
		
				if(attr != NULL)
  80042068ea:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  80042068ef:	74 0e                	je     80042068ff <list_func_die+0x366>
				{
					ret_val = attr->u[0].u64;
  80042068f1:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042068f5:	48 8b 40 28          	mov    0x28(%rax),%rax
  80042068f9:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  80042068fd:	eb 24                	jmp    8004206923 <list_func_die+0x38a>
				}
				else
				{
					attr = _dwarf_attr_find(&sib, DW_AT_type);
  80042068ff:	48 8d 85 70 9e ff ff 	lea    -0x6190(%rbp),%rax
  8004206906:	be 49 00 00 00       	mov    $0x49,%esi
  800420690b:	48 89 c7             	mov    %rax,%rdi
  800420690e:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206915:	00 00 00 
  8004206918:	ff d0                	callq  *%rax
  800420691a:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
					goto try_again;
  800420691e:	e9 1e ff ff ff       	jmpq   8004206841 <list_func_die+0x2a8>
				}
			}

			ret_offset = 0;
  8004206923:	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
  800420692a:	00 
			attr = _dwarf_attr_find(&ret, DW_AT_location);
  800420692b:	48 8d 85 e0 ce ff ff 	lea    -0x3120(%rbp),%rax
  8004206932:	be 02 00 00 00       	mov    $0x2,%esi
  8004206937:	48 89 c7             	mov    %rax,%rdi
  800420693a:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206941:	00 00 00 
  8004206944:	ff d0                	callq  *%rax
  8004206946:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			if (attr != NULL)
  800420694a:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  800420694f:	0f 84 a2 00 00 00    	je     80042069f7 <list_func_die+0x45e>
			{
				Dwarf_Unsigned loc_len = attr->at_block.bl_len;
  8004206955:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206959:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420695d:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
				Dwarf_Small *loc_ptr = attr->at_block.bl_data;
  8004206961:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206965:	48 8b 40 40          	mov    0x40(%rax),%rax
  8004206969:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
				Dwarf_Small atom;
				Dwarf_Unsigned op1, op2;

				switch(attr->at_form) {
  800420696d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206971:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004206975:	48 83 f8 03          	cmp    $0x3,%rax
  8004206979:	72 7c                	jb     80042069f7 <list_func_die+0x45e>
  800420697b:	48 83 f8 04          	cmp    $0x4,%rax
  800420697f:	76 06                	jbe    8004206987 <list_func_die+0x3ee>
  8004206981:	48 83 f8 0a          	cmp    $0xa,%rax
  8004206985:	75 70                	jne    80042069f7 <list_func_die+0x45e>
					case DW_FORM_block1:
					case DW_FORM_block2:
					case DW_FORM_block4:
						offset = 0;
  8004206987:	48 c7 45 c0 00 00 00 	movq   $0x0,-0x40(%rbp)
  800420698e:	00 
						atom = *(loc_ptr++);
  800420698f:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  8004206993:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004206997:	48 89 55 b0          	mov    %rdx,-0x50(%rbp)
  800420699b:	0f b6 00             	movzbl (%rax),%eax
  800420699e:	88 45 af             	mov    %al,-0x51(%rbp)
						offset++;
  80042069a1:	48 83 45 c0 01       	addq   $0x1,-0x40(%rbp)
						if (atom == DW_OP_fbreg) {
  80042069a6:	80 7d af 91          	cmpb   $0x91,-0x51(%rbp)
  80042069aa:	75 4a                	jne    80042069f6 <list_func_die+0x45d>
							uint8_t *p = loc_ptr;
  80042069ac:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  80042069b0:	48 89 85 68 9e ff ff 	mov    %rax,-0x6198(%rbp)
							ret_offset = _dwarf_decode_sleb128(&p);
  80042069b7:	48 8d 85 68 9e ff ff 	lea    -0x6198(%rbp),%rax
  80042069be:	48 89 c7             	mov    %rax,%rdi
  80042069c1:	48 b8 58 8b 20 04 80 	movabs $0x8004208b58,%rax
  80042069c8:	00 00 00 
  80042069cb:	ff d0                	callq  *%rax
  80042069cd:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
							offset += p - loc_ptr;
  80042069d1:	48 8b 85 68 9e ff ff 	mov    -0x6198(%rbp),%rax
  80042069d8:	48 89 c2             	mov    %rax,%rdx
  80042069db:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  80042069df:	48 29 c2             	sub    %rax,%rdx
  80042069e2:	48 89 d0             	mov    %rdx,%rax
  80042069e5:	48 01 45 c0          	add    %rax,-0x40(%rbp)
							loc_ptr = p;
  80042069e9:	48 8b 85 68 9e ff ff 	mov    -0x6198(%rbp),%rax
  80042069f0:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
						}
						break;
  80042069f4:	eb 00                	jmp    80042069f6 <list_func_die+0x45d>
  80042069f6:	90                   	nop
				}
			}

			info->size_fn_arg[info->rip_fn_narg] = ret_val;
  80042069f7:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  80042069fe:	8b 48 28             	mov    0x28(%rax),%ecx
  8004206a01:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004206a05:	89 c2                	mov    %eax,%edx
  8004206a07:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206a0e:	48 63 c9             	movslq %ecx,%rcx
  8004206a11:	48 83 c1 08          	add    $0x8,%rcx
  8004206a15:	89 54 88 0c          	mov    %edx,0xc(%rax,%rcx,4)
			info->offset_fn_arg[info->rip_fn_narg] = ret_offset;
  8004206a19:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206a20:	8b 50 28             	mov    0x28(%rax),%edx
  8004206a23:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206a2a:	48 63 d2             	movslq %edx,%rdx
  8004206a2d:	48 8d 4a 0a          	lea    0xa(%rdx),%rcx
  8004206a31:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004206a35:	48 89 54 c8 08       	mov    %rdx,0x8(%rax,%rcx,8)
			info->rip_fn_narg++;
  8004206a3a:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206a41:	8b 40 28             	mov    0x28(%rax),%eax
  8004206a44:	8d 50 01             	lea    0x1(%rax),%edx
  8004206a47:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206a4e:	89 50 28             	mov    %edx,0x28(%rax)
			sib = ret; 
  8004206a51:	48 8d 85 70 9e ff ff 	lea    -0x6190(%rbp),%rax
  8004206a58:	48 8d 8d e0 ce ff ff 	lea    -0x3120(%rbp),%rcx
  8004206a5f:	ba 70 30 00 00       	mov    $0x3070,%edx
  8004206a64:	48 89 ce             	mov    %rcx,%rsi
  8004206a67:	48 89 c7             	mov    %rax,%rdi
  8004206a6a:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  8004206a71:	00 00 00 
  8004206a74:	ff d0                	callq  *%rax

			while(dwarf_siblingof(dbg, &sib, &ret, cu) == DW_DLV_OK)	
  8004206a76:	e9 40 02 00 00       	jmpq   8004206cbb <list_func_die+0x722>
			{
				if(ret.die_tag != DW_TAG_formal_parameter)
  8004206a7b:	48 8b 85 f8 ce ff ff 	mov    -0x3108(%rbp),%rax
  8004206a82:	48 83 f8 05          	cmp    $0x5,%rax
  8004206a86:	74 05                	je     8004206a8d <list_func_die+0x4f4>
					break;
  8004206a88:	e9 64 02 00 00       	jmpq   8004206cf1 <list_func_die+0x758>

				attr = _dwarf_attr_find(&ret, DW_AT_type);
  8004206a8d:	48 8d 85 e0 ce ff ff 	lea    -0x3120(%rbp),%rax
  8004206a94:	be 49 00 00 00       	mov    $0x49,%esi
  8004206a99:	48 89 c7             	mov    %rax,%rdi
  8004206a9c:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206aa3:	00 00 00 
  8004206aa6:	ff d0                	callq  *%rax
  8004206aa8:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
    
				if(attr != NULL)
  8004206aac:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004206ab1:	0f 84 b1 00 00 00    	je     8004206b68 <list_func_die+0x5cf>
				{	   
					offset = (uint64_t)cu->cu_offset + attr->u[0].u64;
  8004206ab7:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004206abb:	48 8b 50 30          	mov    0x30(%rax),%rdx
  8004206abf:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206ac3:	48 8b 40 28          	mov    0x28(%rax),%rax
  8004206ac7:	48 01 d0             	add    %rdx,%rax
  8004206aca:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
					dwarf_offdie(dbg, offset, &sib, *cu);
  8004206ace:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206ad5:	00 00 00 
  8004206ad8:	48 8b 08             	mov    (%rax),%rcx
  8004206adb:	48 8d 95 70 9e ff ff 	lea    -0x6190(%rbp),%rdx
  8004206ae2:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  8004206ae6:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004206aea:	48 8b 38             	mov    (%rax),%rdi
  8004206aed:	48 89 3c 24          	mov    %rdi,(%rsp)
  8004206af1:	48 8b 78 08          	mov    0x8(%rax),%rdi
  8004206af5:	48 89 7c 24 08       	mov    %rdi,0x8(%rsp)
  8004206afa:	48 8b 78 10          	mov    0x10(%rax),%rdi
  8004206afe:	48 89 7c 24 10       	mov    %rdi,0x10(%rsp)
  8004206b03:	48 8b 78 18          	mov    0x18(%rax),%rdi
  8004206b07:	48 89 7c 24 18       	mov    %rdi,0x18(%rsp)
  8004206b0c:	48 8b 78 20          	mov    0x20(%rax),%rdi
  8004206b10:	48 89 7c 24 20       	mov    %rdi,0x20(%rsp)
  8004206b15:	48 8b 78 28          	mov    0x28(%rax),%rdi
  8004206b19:	48 89 7c 24 28       	mov    %rdi,0x28(%rsp)
  8004206b1e:	48 8b 40 30          	mov    0x30(%rax),%rax
  8004206b22:	48 89 44 24 30       	mov    %rax,0x30(%rsp)
  8004206b27:	48 89 cf             	mov    %rcx,%rdi
  8004206b2a:	48 b8 f9 9d 20 04 80 	movabs $0x8004209df9,%rax
  8004206b31:	00 00 00 
  8004206b34:	ff d0                	callq  *%rax
					attr = _dwarf_attr_find(&sib, DW_AT_byte_size);
  8004206b36:	48 8d 85 70 9e ff ff 	lea    -0x6190(%rbp),%rax
  8004206b3d:	be 0b 00 00 00       	mov    $0xb,%esi
  8004206b42:	48 89 c7             	mov    %rax,%rdi
  8004206b45:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206b4c:	00 00 00 
  8004206b4f:	ff d0                	callq  *%rax
  8004206b51:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
        
					if(attr != NULL)
  8004206b55:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004206b5a:	74 0c                	je     8004206b68 <list_func_die+0x5cf>
					{
						ret_val = attr->u[0].u64;
  8004206b5c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206b60:	48 8b 40 28          	mov    0x28(%rax),%rax
  8004206b64:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
					}
				}
	
				ret_offset = 0;
  8004206b68:	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
  8004206b6f:	00 
				attr = _dwarf_attr_find(&ret, DW_AT_location);
  8004206b70:	48 8d 85 e0 ce ff ff 	lea    -0x3120(%rbp),%rax
  8004206b77:	be 02 00 00 00       	mov    $0x2,%esi
  8004206b7c:	48 89 c7             	mov    %rax,%rdi
  8004206b7f:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  8004206b86:	00 00 00 
  8004206b89:	ff d0                	callq  *%rax
  8004206b8b:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
				if (attr != NULL)
  8004206b8f:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004206b94:	0f 84 a2 00 00 00    	je     8004206c3c <list_func_die+0x6a3>
				{
					Dwarf_Unsigned loc_len = attr->at_block.bl_len;
  8004206b9a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206b9e:	48 8b 40 38          	mov    0x38(%rax),%rax
  8004206ba2:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
					Dwarf_Small *loc_ptr = attr->at_block.bl_data;
  8004206ba6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206baa:	48 8b 40 40          	mov    0x40(%rax),%rax
  8004206bae:	48 89 45 98          	mov    %rax,-0x68(%rbp)
					Dwarf_Small atom;
					Dwarf_Unsigned op1, op2;

					switch(attr->at_form) {
  8004206bb2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004206bb6:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004206bba:	48 83 f8 03          	cmp    $0x3,%rax
  8004206bbe:	72 7c                	jb     8004206c3c <list_func_die+0x6a3>
  8004206bc0:	48 83 f8 04          	cmp    $0x4,%rax
  8004206bc4:	76 06                	jbe    8004206bcc <list_func_die+0x633>
  8004206bc6:	48 83 f8 0a          	cmp    $0xa,%rax
  8004206bca:	75 70                	jne    8004206c3c <list_func_die+0x6a3>
						case DW_FORM_block1:
						case DW_FORM_block2:
						case DW_FORM_block4:
							offset = 0;
  8004206bcc:	48 c7 45 c0 00 00 00 	movq   $0x0,-0x40(%rbp)
  8004206bd3:	00 
							atom = *(loc_ptr++);
  8004206bd4:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004206bd8:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004206bdc:	48 89 55 98          	mov    %rdx,-0x68(%rbp)
  8004206be0:	0f b6 00             	movzbl (%rax),%eax
  8004206be3:	88 45 97             	mov    %al,-0x69(%rbp)
							offset++;
  8004206be6:	48 83 45 c0 01       	addq   $0x1,-0x40(%rbp)
							if (atom == DW_OP_fbreg) {
  8004206beb:	80 7d 97 91          	cmpb   $0x91,-0x69(%rbp)
  8004206bef:	75 4a                	jne    8004206c3b <list_func_die+0x6a2>
								uint8_t *p = loc_ptr;
  8004206bf1:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004206bf5:	48 89 85 60 9e ff ff 	mov    %rax,-0x61a0(%rbp)
								ret_offset = _dwarf_decode_sleb128(&p);
  8004206bfc:	48 8d 85 60 9e ff ff 	lea    -0x61a0(%rbp),%rax
  8004206c03:	48 89 c7             	mov    %rax,%rdi
  8004206c06:	48 b8 58 8b 20 04 80 	movabs $0x8004208b58,%rax
  8004206c0d:	00 00 00 
  8004206c10:	ff d0                	callq  *%rax
  8004206c12:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
								offset += p - loc_ptr;
  8004206c16:	48 8b 85 60 9e ff ff 	mov    -0x61a0(%rbp),%rax
  8004206c1d:	48 89 c2             	mov    %rax,%rdx
  8004206c20:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004206c24:	48 29 c2             	sub    %rax,%rdx
  8004206c27:	48 89 d0             	mov    %rdx,%rax
  8004206c2a:	48 01 45 c0          	add    %rax,-0x40(%rbp)
								loc_ptr = p;
  8004206c2e:	48 8b 85 60 9e ff ff 	mov    -0x61a0(%rbp),%rax
  8004206c35:	48 89 45 98          	mov    %rax,-0x68(%rbp)
							}
							break;
  8004206c39:	eb 00                	jmp    8004206c3b <list_func_die+0x6a2>
  8004206c3b:	90                   	nop
					}
				}

				info->size_fn_arg[info->rip_fn_narg]=ret_val;// _get_arg_size(ret);
  8004206c3c:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206c43:	8b 48 28             	mov    0x28(%rax),%ecx
  8004206c46:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004206c4a:	89 c2                	mov    %eax,%edx
  8004206c4c:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206c53:	48 63 c9             	movslq %ecx,%rcx
  8004206c56:	48 83 c1 08          	add    $0x8,%rcx
  8004206c5a:	89 54 88 0c          	mov    %edx,0xc(%rax,%rcx,4)
				info->offset_fn_arg[info->rip_fn_narg]=ret_offset;
  8004206c5e:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206c65:	8b 50 28             	mov    0x28(%rax),%edx
  8004206c68:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206c6f:	48 63 d2             	movslq %edx,%rdx
  8004206c72:	48 8d 4a 0a          	lea    0xa(%rdx),%rcx
  8004206c76:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004206c7a:	48 89 54 c8 08       	mov    %rdx,0x8(%rax,%rcx,8)
				info->rip_fn_narg++;
  8004206c7f:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206c86:	8b 40 28             	mov    0x28(%rax),%eax
  8004206c89:	8d 50 01             	lea    0x1(%rax),%edx
  8004206c8c:	48 8b 85 58 9e ff ff 	mov    -0x61a8(%rbp),%rax
  8004206c93:	89 50 28             	mov    %edx,0x28(%rax)
				sib = ret; 
  8004206c96:	48 8d 85 70 9e ff ff 	lea    -0x6190(%rbp),%rax
  8004206c9d:	48 8d 8d e0 ce ff ff 	lea    -0x3120(%rbp),%rcx
  8004206ca4:	ba 70 30 00 00       	mov    $0x3070,%edx
  8004206ca9:	48 89 ce             	mov    %rcx,%rsi
  8004206cac:	48 89 c7             	mov    %rax,%rdi
  8004206caf:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  8004206cb6:	00 00 00 
  8004206cb9:	ff d0                	callq  *%rax
			info->size_fn_arg[info->rip_fn_narg] = ret_val;
			info->offset_fn_arg[info->rip_fn_narg] = ret_offset;
			info->rip_fn_narg++;
			sib = ret; 

			while(dwarf_siblingof(dbg, &sib, &ret, cu) == DW_DLV_OK)	
  8004206cbb:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206cc2:	00 00 00 
  8004206cc5:	48 8b 00             	mov    (%rax),%rax
  8004206cc8:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  8004206ccc:	48 8d 95 e0 ce ff ff 	lea    -0x3120(%rbp),%rdx
  8004206cd3:	48 8d b5 70 9e ff ff 	lea    -0x6190(%rbp),%rsi
  8004206cda:	48 89 c7             	mov    %rax,%rdi
  8004206cdd:	48 b8 8f 9f 20 04 80 	movabs $0x8004209f8f,%rax
  8004206ce4:	00 00 00 
  8004206ce7:	ff d0                	callq  *%rax
  8004206ce9:	85 c0                	test   %eax,%eax
  8004206ceb:	0f 84 8a fd ff ff    	je     8004206a7b <list_func_die+0x4e2>
				info->rip_fn_narg++;
				sib = ret; 
			}
		}
	last:	
		return 1;
  8004206cf1:	b8 01 00 00 00       	mov    $0x1,%eax
  8004206cf6:	eb 05                	jmp    8004206cfd <list_func_die+0x764>
	}

	return 0;
  8004206cf8:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004206cfd:	c9                   	leaveq 
  8004206cfe:	c3                   	retq   

0000008004206cff <debuginfo_rip>:
//	negative if not.  But even if it returns negative it has stored some
//	information into '*info'.
//
int
debuginfo_rip(uintptr_t addr, struct Ripdebuginfo *info)
{
  8004206cff:	55                   	push   %rbp
  8004206d00:	48 89 e5             	mov    %rsp,%rbp
  8004206d03:	53                   	push   %rbx
  8004206d04:	48 81 ec c8 91 00 00 	sub    $0x91c8,%rsp
  8004206d0b:	48 89 bd 38 6e ff ff 	mov    %rdi,-0x91c8(%rbp)
  8004206d12:	48 89 b5 30 6e ff ff 	mov    %rsi,-0x91d0(%rbp)
	static struct Env* lastenv = NULL;
	void* elf;    
	Dwarf_Section *sect;
	Dwarf_CU cu;
	Dwarf_Die die, cudie, die2;
	Dwarf_Regtable *rt = NULL;
  8004206d19:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  8004206d20:	00 
	//Set up initial pc
	uint64_t pc  = (uintptr_t)addr;
  8004206d21:	48 8b 85 38 6e ff ff 	mov    -0x91c8(%rbp),%rax
  8004206d28:	48 89 45 e0          	mov    %rax,-0x20(%rbp)

    
	// Initialize *info
	info->rip_file = "<unknown>";
  8004206d2c:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  8004206d33:	48 bb ef f6 20 04 80 	movabs $0x800420f6ef,%rbx
  8004206d3a:	00 00 00 
  8004206d3d:	48 89 18             	mov    %rbx,(%rax)
	info->rip_line = 0;
  8004206d40:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  8004206d47:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%rax)
	info->rip_fn_name = "<unknown>";
  8004206d4e:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  8004206d55:	48 bb ef f6 20 04 80 	movabs $0x800420f6ef,%rbx
  8004206d5c:	00 00 00 
  8004206d5f:	48 89 58 10          	mov    %rbx,0x10(%rax)
	info->rip_fn_namelen = 9;
  8004206d63:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  8004206d6a:	c7 40 18 09 00 00 00 	movl   $0x9,0x18(%rax)
	info->rip_fn_addr = addr;
  8004206d71:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  8004206d78:	48 8b 95 38 6e ff ff 	mov    -0x91c8(%rbp),%rdx
  8004206d7f:	48 89 50 20          	mov    %rdx,0x20(%rax)
	info->rip_fn_narg = 0;
  8004206d83:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  8004206d8a:	c7 40 28 00 00 00 00 	movl   $0x0,0x28(%rax)
    
	// Find the relevant set of stabs
	if (addr >= ULIM) {
  8004206d91:	48 b8 ff ff bf 03 80 	movabs $0x8003bfffff,%rax
  8004206d98:	00 00 00 
  8004206d9b:	48 39 85 38 6e ff ff 	cmp    %rax,-0x91c8(%rbp)
  8004206da2:	0f 86 95 00 00 00    	jbe    8004206e3d <debuginfo_rip+0x13e>
		elf = (void *)0x10000 + KERNBASE;
  8004206da8:	48 b8 00 00 01 04 80 	movabs $0x8004010000,%rax
  8004206daf:	00 00 00 
  8004206db2:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	} else {
		// Can't search for user-level addresses yet!
		panic("User address");
	}
	_dwarf_init(dbg, elf);
  8004206db6:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206dbd:	00 00 00 
  8004206dc0:	48 8b 00             	mov    (%rax),%rax
  8004206dc3:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  8004206dc7:	48 89 d6             	mov    %rdx,%rsi
  8004206dca:	48 89 c7             	mov    %rax,%rdi
  8004206dcd:	48 b8 07 8e 20 04 80 	movabs $0x8004208e07,%rax
  8004206dd4:	00 00 00 
  8004206dd7:	ff d0                	callq  *%rax

	sect = _dwarf_find_section(".debug_info");	
  8004206dd9:	48 bf 06 f7 20 04 80 	movabs $0x800420f706,%rdi
  8004206de0:	00 00 00 
  8004206de3:	48 b8 9e d6 20 04 80 	movabs $0x800420d69e,%rax
  8004206dea:	00 00 00 
  8004206ded:	ff d0                	callq  *%rax
  8004206def:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	dbg->dbg_info_offset_elf = (uint64_t)sect->ds_data; 
  8004206df3:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206dfa:	00 00 00 
  8004206dfd:	48 8b 00             	mov    (%rax),%rax
  8004206e00:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  8004206e04:	48 8b 52 08          	mov    0x8(%rdx),%rdx
  8004206e08:	48 89 50 08          	mov    %rdx,0x8(%rax)
	dbg->dbg_info_size = sect->ds_size;
  8004206e0c:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206e13:	00 00 00 
  8004206e16:	48 8b 00             	mov    (%rax),%rax
  8004206e19:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  8004206e1d:	48 8b 52 18          	mov    0x18(%rdx),%rdx
  8004206e21:	48 89 50 10          	mov    %rdx,0x10(%rax)

	assert(dbg->dbg_info_size);
  8004206e25:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206e2c:	00 00 00 
  8004206e2f:	48 8b 00             	mov    (%rax),%rax
  8004206e32:	48 8b 40 10          	mov    0x10(%rax),%rax
  8004206e36:	48 85 c0             	test   %rax,%rax
  8004206e39:	75 61                	jne    8004206e9c <debuginfo_rip+0x19d>
  8004206e3b:	eb 2a                	jmp    8004206e67 <debuginfo_rip+0x168>
	// Find the relevant set of stabs
	if (addr >= ULIM) {
		elf = (void *)0x10000 + KERNBASE;
	} else {
		// Can't search for user-level addresses yet!
		panic("User address");
  8004206e3d:	48 ba f9 f6 20 04 80 	movabs $0x800420f6f9,%rdx
  8004206e44:	00 00 00 
  8004206e47:	be 23 01 00 00       	mov    $0x123,%esi
  8004206e4c:	48 bf e1 f6 20 04 80 	movabs $0x800420f6e1,%rdi
  8004206e53:	00 00 00 
  8004206e56:	b8 00 00 00 00       	mov    $0x0,%eax
  8004206e5b:	48 b9 14 01 20 04 80 	movabs $0x8004200114,%rcx
  8004206e62:	00 00 00 
  8004206e65:	ff d1                	callq  *%rcx

	sect = _dwarf_find_section(".debug_info");	
	dbg->dbg_info_offset_elf = (uint64_t)sect->ds_data; 
	dbg->dbg_info_size = sect->ds_size;

	assert(dbg->dbg_info_size);
  8004206e67:	48 b9 12 f7 20 04 80 	movabs $0x800420f712,%rcx
  8004206e6e:	00 00 00 
  8004206e71:	48 ba cc f6 20 04 80 	movabs $0x800420f6cc,%rdx
  8004206e78:	00 00 00 
  8004206e7b:	be 2b 01 00 00       	mov    $0x12b,%esi
  8004206e80:	48 bf e1 f6 20 04 80 	movabs $0x800420f6e1,%rdi
  8004206e87:	00 00 00 
  8004206e8a:	b8 00 00 00 00       	mov    $0x0,%eax
  8004206e8f:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004206e96:	00 00 00 
  8004206e99:	41 ff d0             	callq  *%r8
	while(_get_next_cu(dbg, &cu) == 0)
  8004206e9c:	e9 6f 01 00 00       	jmpq   8004207010 <debuginfo_rip+0x311>
	{
		if(dwarf_siblingof(dbg, NULL, &cudie, &cu) == DW_DLE_NO_ENTRY)
  8004206ea1:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206ea8:	00 00 00 
  8004206eab:	48 8b 00             	mov    (%rax),%rax
  8004206eae:	48 8d 4d 90          	lea    -0x70(%rbp),%rcx
  8004206eb2:	48 8d 95 b0 9e ff ff 	lea    -0x6150(%rbp),%rdx
  8004206eb9:	be 00 00 00 00       	mov    $0x0,%esi
  8004206ebe:	48 89 c7             	mov    %rax,%rdi
  8004206ec1:	48 b8 8f 9f 20 04 80 	movabs $0x8004209f8f,%rax
  8004206ec8:	00 00 00 
  8004206ecb:	ff d0                	callq  *%rax
  8004206ecd:	83 f8 04             	cmp    $0x4,%eax
  8004206ed0:	75 05                	jne    8004206ed7 <debuginfo_rip+0x1d8>
			continue;
  8004206ed2:	e9 39 01 00 00       	jmpq   8004207010 <debuginfo_rip+0x311>

		cudie.cu_header = &cu;
  8004206ed7:	48 8d 45 90          	lea    -0x70(%rbp),%rax
  8004206edb:	48 89 85 10 a2 ff ff 	mov    %rax,-0x5df0(%rbp)
		cudie.cu_die = NULL;
  8004206ee2:	48 c7 85 18 a2 ff ff 	movq   $0x0,-0x5de8(%rbp)
  8004206ee9:	00 00 00 00 

		if(dwarf_child(dbg, &cu, &cudie, &die) == DW_DLE_NO_ENTRY)
  8004206eed:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206ef4:	00 00 00 
  8004206ef7:	48 8b 00             	mov    (%rax),%rax
  8004206efa:	48 8d 8d 20 cf ff ff 	lea    -0x30e0(%rbp),%rcx
  8004206f01:	48 8d 95 b0 9e ff ff 	lea    -0x6150(%rbp),%rdx
  8004206f08:	48 8d 75 90          	lea    -0x70(%rbp),%rsi
  8004206f0c:	48 89 c7             	mov    %rax,%rdi
  8004206f0f:	48 b8 d3 a1 20 04 80 	movabs $0x800420a1d3,%rax
  8004206f16:	00 00 00 
  8004206f19:	ff d0                	callq  *%rax
  8004206f1b:	83 f8 04             	cmp    $0x4,%eax
  8004206f1e:	75 05                	jne    8004206f25 <debuginfo_rip+0x226>
			continue;
  8004206f20:	e9 eb 00 00 00       	jmpq   8004207010 <debuginfo_rip+0x311>

		die.cu_header = &cu;
  8004206f25:	48 8d 45 90          	lea    -0x70(%rbp),%rax
  8004206f29:	48 89 85 80 d2 ff ff 	mov    %rax,-0x2d80(%rbp)
		die.cu_die = &cudie;
  8004206f30:	48 8d 85 b0 9e ff ff 	lea    -0x6150(%rbp),%rax
  8004206f37:	48 89 85 88 d2 ff ff 	mov    %rax,-0x2d78(%rbp)
		while(1)
		{
			if(list_func_die(info, &die, addr))
  8004206f3e:	48 8b 95 38 6e ff ff 	mov    -0x91c8(%rbp),%rdx
  8004206f45:	48 8d 8d 20 cf ff ff 	lea    -0x30e0(%rbp),%rcx
  8004206f4c:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  8004206f53:	48 89 ce             	mov    %rcx,%rsi
  8004206f56:	48 89 c7             	mov    %rax,%rdi
  8004206f59:	48 b8 99 65 20 04 80 	movabs $0x8004206599,%rax
  8004206f60:	00 00 00 
  8004206f63:	ff d0                	callq  *%rax
  8004206f65:	85 c0                	test   %eax,%eax
  8004206f67:	74 30                	je     8004206f99 <debuginfo_rip+0x29a>
				goto find_done;
  8004206f69:	90                   	nop

	return -1;

find_done:

	if (dwarf_init_eh_section(dbg, NULL) == DW_DLV_ERROR)
  8004206f6a:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206f71:	00 00 00 
  8004206f74:	48 8b 00             	mov    (%rax),%rax
  8004206f77:	be 00 00 00 00       	mov    $0x0,%esi
  8004206f7c:	48 89 c7             	mov    %rax,%rdi
  8004206f7f:	48 b8 ab c8 20 04 80 	movabs $0x800420c8ab,%rax
  8004206f86:	00 00 00 
  8004206f89:	ff d0                	callq  *%rax
  8004206f8b:	83 f8 01             	cmp    $0x1,%eax
  8004206f8e:	0f 85 bb 00 00 00    	jne    800420704f <debuginfo_rip+0x350>
  8004206f94:	e9 ac 00 00 00       	jmpq   8004207045 <debuginfo_rip+0x346>
		die.cu_die = &cudie;
		while(1)
		{
			if(list_func_die(info, &die, addr))
				goto find_done;
			if(dwarf_siblingof(dbg, &die, &die2, &cu) < 0)
  8004206f99:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004206fa0:	00 00 00 
  8004206fa3:	48 8b 00             	mov    (%rax),%rax
  8004206fa6:	48 8d 4d 90          	lea    -0x70(%rbp),%rcx
  8004206faa:	48 8d 95 40 6e ff ff 	lea    -0x91c0(%rbp),%rdx
  8004206fb1:	48 8d b5 20 cf ff ff 	lea    -0x30e0(%rbp),%rsi
  8004206fb8:	48 89 c7             	mov    %rax,%rdi
  8004206fbb:	48 b8 8f 9f 20 04 80 	movabs $0x8004209f8f,%rax
  8004206fc2:	00 00 00 
  8004206fc5:	ff d0                	callq  *%rax
  8004206fc7:	85 c0                	test   %eax,%eax
  8004206fc9:	79 02                	jns    8004206fcd <debuginfo_rip+0x2ce>
				break; 
  8004206fcb:	eb 43                	jmp    8004207010 <debuginfo_rip+0x311>
			die = die2;
  8004206fcd:	48 8d 85 20 cf ff ff 	lea    -0x30e0(%rbp),%rax
  8004206fd4:	48 8d 8d 40 6e ff ff 	lea    -0x91c0(%rbp),%rcx
  8004206fdb:	ba 70 30 00 00       	mov    $0x3070,%edx
  8004206fe0:	48 89 ce             	mov    %rcx,%rsi
  8004206fe3:	48 89 c7             	mov    %rax,%rdi
  8004206fe6:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  8004206fed:	00 00 00 
  8004206ff0:	ff d0                	callq  *%rax
			die.cu_header = &cu;
  8004206ff2:	48 8d 45 90          	lea    -0x70(%rbp),%rax
  8004206ff6:	48 89 85 80 d2 ff ff 	mov    %rax,-0x2d80(%rbp)
			die.cu_die = &cudie;
  8004206ffd:	48 8d 85 b0 9e ff ff 	lea    -0x6150(%rbp),%rax
  8004207004:	48 89 85 88 d2 ff ff 	mov    %rax,-0x2d78(%rbp)
		}
  800420700b:	e9 2e ff ff ff       	jmpq   8004206f3e <debuginfo_rip+0x23f>
	sect = _dwarf_find_section(".debug_info");	
	dbg->dbg_info_offset_elf = (uint64_t)sect->ds_data; 
	dbg->dbg_info_size = sect->ds_size;

	assert(dbg->dbg_info_size);
	while(_get_next_cu(dbg, &cu) == 0)
  8004207010:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004207017:	00 00 00 
  800420701a:	48 8b 00             	mov    (%rax),%rax
  800420701d:	48 8d 55 90          	lea    -0x70(%rbp),%rdx
  8004207021:	48 89 d6             	mov    %rdx,%rsi
  8004207024:	48 89 c7             	mov    %rax,%rdi
  8004207027:	48 b8 e9 8e 20 04 80 	movabs $0x8004208ee9,%rax
  800420702e:	00 00 00 
  8004207031:	ff d0                	callq  *%rax
  8004207033:	85 c0                	test   %eax,%eax
  8004207035:	0f 84 66 fe ff ff    	je     8004206ea1 <debuginfo_rip+0x1a2>
			die.cu_header = &cu;
			die.cu_die = &cudie;
		}
	}

	return -1;
  800420703b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  8004207040:	e9 a0 00 00 00       	jmpq   80042070e5 <debuginfo_rip+0x3e6>

find_done:

	if (dwarf_init_eh_section(dbg, NULL) == DW_DLV_ERROR)
		return -1;
  8004207045:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420704a:	e9 96 00 00 00       	jmpq   80042070e5 <debuginfo_rip+0x3e6>

	if (dwarf_get_fde_at_pc(dbg, addr, fde, cie, NULL) == DW_DLV_OK) {
  800420704f:	48 b8 d0 25 22 04 80 	movabs $0x80042225d0,%rax
  8004207056:	00 00 00 
  8004207059:	48 8b 08             	mov    (%rax),%rcx
  800420705c:	48 b8 c8 25 22 04 80 	movabs $0x80042225c8,%rax
  8004207063:	00 00 00 
  8004207066:	48 8b 10             	mov    (%rax),%rdx
  8004207069:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  8004207070:	00 00 00 
  8004207073:	48 8b 00             	mov    (%rax),%rax
  8004207076:	48 8b b5 38 6e ff ff 	mov    -0x91c8(%rbp),%rsi
  800420707d:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  8004207083:	48 89 c7             	mov    %rax,%rdi
  8004207086:	48 b8 14 a4 20 04 80 	movabs $0x800420a414,%rax
  800420708d:	00 00 00 
  8004207090:	ff d0                	callq  *%rax
  8004207092:	85 c0                	test   %eax,%eax
  8004207094:	75 4a                	jne    80042070e0 <debuginfo_rip+0x3e1>
		dwarf_get_fde_info_for_all_regs(dbg, fde, addr,
  8004207096:	48 8b 85 30 6e ff ff 	mov    -0x91d0(%rbp),%rax
  800420709d:	48 8d 88 a8 00 00 00 	lea    0xa8(%rax),%rcx
  80042070a4:	48 b8 c8 25 22 04 80 	movabs $0x80042225c8,%rax
  80042070ab:	00 00 00 
  80042070ae:	48 8b 30             	mov    (%rax),%rsi
  80042070b1:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  80042070b8:	00 00 00 
  80042070bb:	48 8b 00             	mov    (%rax),%rax
  80042070be:	48 8b 95 38 6e ff ff 	mov    -0x91c8(%rbp),%rdx
  80042070c5:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  80042070cb:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  80042070d1:	48 89 c7             	mov    %rax,%rdi
  80042070d4:	48 b8 20 b7 20 04 80 	movabs $0x800420b720,%rax
  80042070db:	00 00 00 
  80042070de:	ff d0                	callq  *%rax
					break;
			}
		}
#endif
	}
	return 0;
  80042070e0:	b8 00 00 00 00       	mov    $0x0,%eax
}
  80042070e5:	48 81 c4 c8 91 00 00 	add    $0x91c8,%rsp
  80042070ec:	5b                   	pop    %rbx
  80042070ed:	5d                   	pop    %rbp
  80042070ee:	c3                   	retq   

00000080042070ef <printnum>:
 * using specified putch function and associated pointer putdat.
 */
static void
printnum(void (*putch)(int, void*), void *putdat,
	 unsigned long long num, unsigned base, int width, int padc)
{
  80042070ef:	55                   	push   %rbp
  80042070f0:	48 89 e5             	mov    %rsp,%rbp
  80042070f3:	53                   	push   %rbx
  80042070f4:	48 83 ec 38          	sub    $0x38,%rsp
  80042070f8:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80042070fc:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004207100:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  8004207104:	89 4d d4             	mov    %ecx,-0x2c(%rbp)
  8004207107:	44 89 45 d0          	mov    %r8d,-0x30(%rbp)
  800420710b:	44 89 4d cc          	mov    %r9d,-0x34(%rbp)
	// first recursively print all preceding (more significant) digits
	if (num >= base) {
  800420710f:	8b 45 d4             	mov    -0x2c(%rbp),%eax
  8004207112:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  8004207116:	77 3b                	ja     8004207153 <printnum+0x64>
		printnum(putch, putdat, num / base, base, width - 1, padc);
  8004207118:	8b 45 d0             	mov    -0x30(%rbp),%eax
  800420711b:	44 8d 40 ff          	lea    -0x1(%rax),%r8d
  800420711f:	8b 5d d4             	mov    -0x2c(%rbp),%ebx
  8004207122:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004207126:	ba 00 00 00 00       	mov    $0x0,%edx
  800420712b:	48 f7 f3             	div    %rbx
  800420712e:	48 89 c2             	mov    %rax,%rdx
  8004207131:	8b 7d cc             	mov    -0x34(%rbp),%edi
  8004207134:	8b 4d d4             	mov    -0x2c(%rbp),%ecx
  8004207137:	48 8b 75 e0          	mov    -0x20(%rbp),%rsi
  800420713b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420713f:	41 89 f9             	mov    %edi,%r9d
  8004207142:	48 89 c7             	mov    %rax,%rdi
  8004207145:	48 b8 ef 70 20 04 80 	movabs $0x80042070ef,%rax
  800420714c:	00 00 00 
  800420714f:	ff d0                	callq  *%rax
  8004207151:	eb 1e                	jmp    8004207171 <printnum+0x82>
	} else {
		// print any needed pad characters before first digit
		while (--width > 0)
  8004207153:	eb 12                	jmp    8004207167 <printnum+0x78>
			putch(padc, putdat);
  8004207155:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  8004207159:	8b 55 cc             	mov    -0x34(%rbp),%edx
  800420715c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207160:	48 89 ce             	mov    %rcx,%rsi
  8004207163:	89 d7                	mov    %edx,%edi
  8004207165:	ff d0                	callq  *%rax
	// first recursively print all preceding (more significant) digits
	if (num >= base) {
		printnum(putch, putdat, num / base, base, width - 1, padc);
	} else {
		// print any needed pad characters before first digit
		while (--width > 0)
  8004207167:	83 6d d0 01          	subl   $0x1,-0x30(%rbp)
  800420716b:	83 7d d0 00          	cmpl   $0x0,-0x30(%rbp)
  800420716f:	7f e4                	jg     8004207155 <printnum+0x66>
			putch(padc, putdat);
	}

	// then print this (the least significant) digit
	putch("0123456789abcdef"[num % base], putdat);
  8004207171:	8b 4d d4             	mov    -0x2c(%rbp),%ecx
  8004207174:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004207178:	ba 00 00 00 00       	mov    $0x0,%edx
  800420717d:	48 f7 f1             	div    %rcx
  8004207180:	48 89 d0             	mov    %rdx,%rax
  8004207183:	48 ba 70 f8 20 04 80 	movabs $0x800420f870,%rdx
  800420718a:	00 00 00 
  800420718d:	0f b6 04 02          	movzbl (%rdx,%rax,1),%eax
  8004207191:	0f be d0             	movsbl %al,%edx
  8004207194:	48 8b 4d e0          	mov    -0x20(%rbp),%rcx
  8004207198:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420719c:	48 89 ce             	mov    %rcx,%rsi
  800420719f:	89 d7                	mov    %edx,%edi
  80042071a1:	ff d0                	callq  *%rax
}
  80042071a3:	48 83 c4 38          	add    $0x38,%rsp
  80042071a7:	5b                   	pop    %rbx
  80042071a8:	5d                   	pop    %rbp
  80042071a9:	c3                   	retq   

00000080042071aa <getuint>:

// Get an unsigned int of various possible sizes from a varargs list,
// depending on the lflag parameter.
static unsigned long long
getuint(va_list *ap, int lflag)
{
  80042071aa:	55                   	push   %rbp
  80042071ab:	48 89 e5             	mov    %rsp,%rbp
  80042071ae:	48 83 ec 1c          	sub    $0x1c,%rsp
  80042071b2:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80042071b6:	89 75 e4             	mov    %esi,-0x1c(%rbp)
	unsigned long long x;    
	if (lflag >= 2)
  80042071b9:	83 7d e4 01          	cmpl   $0x1,-0x1c(%rbp)
  80042071bd:	7e 52                	jle    8004207211 <getuint+0x67>
		x= va_arg(*ap, unsigned long long);
  80042071bf:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042071c3:	8b 00                	mov    (%rax),%eax
  80042071c5:	83 f8 30             	cmp    $0x30,%eax
  80042071c8:	73 24                	jae    80042071ee <getuint+0x44>
  80042071ca:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042071ce:	48 8b 50 10          	mov    0x10(%rax),%rdx
  80042071d2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042071d6:	8b 00                	mov    (%rax),%eax
  80042071d8:	89 c0                	mov    %eax,%eax
  80042071da:	48 01 d0             	add    %rdx,%rax
  80042071dd:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042071e1:	8b 12                	mov    (%rdx),%edx
  80042071e3:	8d 4a 08             	lea    0x8(%rdx),%ecx
  80042071e6:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042071ea:	89 0a                	mov    %ecx,(%rdx)
  80042071ec:	eb 17                	jmp    8004207205 <getuint+0x5b>
  80042071ee:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042071f2:	48 8b 50 08          	mov    0x8(%rax),%rdx
  80042071f6:	48 89 d0             	mov    %rdx,%rax
  80042071f9:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  80042071fd:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207201:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  8004207205:	48 8b 00             	mov    (%rax),%rax
  8004207208:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420720c:	e9 a3 00 00 00       	jmpq   80042072b4 <getuint+0x10a>
	else if (lflag)
  8004207211:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  8004207215:	74 4f                	je     8004207266 <getuint+0xbc>
		x= va_arg(*ap, unsigned long);
  8004207217:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420721b:	8b 00                	mov    (%rax),%eax
  800420721d:	83 f8 30             	cmp    $0x30,%eax
  8004207220:	73 24                	jae    8004207246 <getuint+0x9c>
  8004207222:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207226:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420722a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420722e:	8b 00                	mov    (%rax),%eax
  8004207230:	89 c0                	mov    %eax,%eax
  8004207232:	48 01 d0             	add    %rdx,%rax
  8004207235:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207239:	8b 12                	mov    (%rdx),%edx
  800420723b:	8d 4a 08             	lea    0x8(%rdx),%ecx
  800420723e:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207242:	89 0a                	mov    %ecx,(%rdx)
  8004207244:	eb 17                	jmp    800420725d <getuint+0xb3>
  8004207246:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420724a:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420724e:	48 89 d0             	mov    %rdx,%rax
  8004207251:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  8004207255:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207259:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  800420725d:	48 8b 00             	mov    (%rax),%rax
  8004207260:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004207264:	eb 4e                	jmp    80042072b4 <getuint+0x10a>
	else
		x= va_arg(*ap, unsigned int);
  8004207266:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420726a:	8b 00                	mov    (%rax),%eax
  800420726c:	83 f8 30             	cmp    $0x30,%eax
  800420726f:	73 24                	jae    8004207295 <getuint+0xeb>
  8004207271:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207275:	48 8b 50 10          	mov    0x10(%rax),%rdx
  8004207279:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420727d:	8b 00                	mov    (%rax),%eax
  800420727f:	89 c0                	mov    %eax,%eax
  8004207281:	48 01 d0             	add    %rdx,%rax
  8004207284:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207288:	8b 12                	mov    (%rdx),%edx
  800420728a:	8d 4a 08             	lea    0x8(%rdx),%ecx
  800420728d:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207291:	89 0a                	mov    %ecx,(%rdx)
  8004207293:	eb 17                	jmp    80042072ac <getuint+0x102>
  8004207295:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207299:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420729d:	48 89 d0             	mov    %rdx,%rax
  80042072a0:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  80042072a4:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042072a8:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  80042072ac:	8b 00                	mov    (%rax),%eax
  80042072ae:	89 c0                	mov    %eax,%eax
  80042072b0:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	return x;
  80042072b4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  80042072b8:	c9                   	leaveq 
  80042072b9:	c3                   	retq   

00000080042072ba <getint>:

// Same as getuint but signed - can't use getuint
// because of sign extension
static long long
getint(va_list *ap, int lflag)
{
  80042072ba:	55                   	push   %rbp
  80042072bb:	48 89 e5             	mov    %rsp,%rbp
  80042072be:	48 83 ec 1c          	sub    $0x1c,%rsp
  80042072c2:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80042072c6:	89 75 e4             	mov    %esi,-0x1c(%rbp)
	long long x;
	if (lflag >= 2)
  80042072c9:	83 7d e4 01          	cmpl   $0x1,-0x1c(%rbp)
  80042072cd:	7e 52                	jle    8004207321 <getint+0x67>
		x=va_arg(*ap, long long);
  80042072cf:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042072d3:	8b 00                	mov    (%rax),%eax
  80042072d5:	83 f8 30             	cmp    $0x30,%eax
  80042072d8:	73 24                	jae    80042072fe <getint+0x44>
  80042072da:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042072de:	48 8b 50 10          	mov    0x10(%rax),%rdx
  80042072e2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042072e6:	8b 00                	mov    (%rax),%eax
  80042072e8:	89 c0                	mov    %eax,%eax
  80042072ea:	48 01 d0             	add    %rdx,%rax
  80042072ed:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042072f1:	8b 12                	mov    (%rdx),%edx
  80042072f3:	8d 4a 08             	lea    0x8(%rdx),%ecx
  80042072f6:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042072fa:	89 0a                	mov    %ecx,(%rdx)
  80042072fc:	eb 17                	jmp    8004207315 <getint+0x5b>
  80042072fe:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207302:	48 8b 50 08          	mov    0x8(%rax),%rdx
  8004207306:	48 89 d0             	mov    %rdx,%rax
  8004207309:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  800420730d:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207311:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  8004207315:	48 8b 00             	mov    (%rax),%rax
  8004207318:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420731c:	e9 a3 00 00 00       	jmpq   80042073c4 <getint+0x10a>
	else if (lflag)
  8004207321:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  8004207325:	74 4f                	je     8004207376 <getint+0xbc>
		x=va_arg(*ap, long);
  8004207327:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420732b:	8b 00                	mov    (%rax),%eax
  800420732d:	83 f8 30             	cmp    $0x30,%eax
  8004207330:	73 24                	jae    8004207356 <getint+0x9c>
  8004207332:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207336:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420733a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420733e:	8b 00                	mov    (%rax),%eax
  8004207340:	89 c0                	mov    %eax,%eax
  8004207342:	48 01 d0             	add    %rdx,%rax
  8004207345:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207349:	8b 12                	mov    (%rdx),%edx
  800420734b:	8d 4a 08             	lea    0x8(%rdx),%ecx
  800420734e:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207352:	89 0a                	mov    %ecx,(%rdx)
  8004207354:	eb 17                	jmp    800420736d <getint+0xb3>
  8004207356:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420735a:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420735e:	48 89 d0             	mov    %rdx,%rax
  8004207361:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  8004207365:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207369:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  800420736d:	48 8b 00             	mov    (%rax),%rax
  8004207370:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004207374:	eb 4e                	jmp    80042073c4 <getint+0x10a>
	else
		x=va_arg(*ap, int);
  8004207376:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420737a:	8b 00                	mov    (%rax),%eax
  800420737c:	83 f8 30             	cmp    $0x30,%eax
  800420737f:	73 24                	jae    80042073a5 <getint+0xeb>
  8004207381:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207385:	48 8b 50 10          	mov    0x10(%rax),%rdx
  8004207389:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420738d:	8b 00                	mov    (%rax),%eax
  800420738f:	89 c0                	mov    %eax,%eax
  8004207391:	48 01 d0             	add    %rdx,%rax
  8004207394:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207398:	8b 12                	mov    (%rdx),%edx
  800420739a:	8d 4a 08             	lea    0x8(%rdx),%ecx
  800420739d:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042073a1:	89 0a                	mov    %ecx,(%rdx)
  80042073a3:	eb 17                	jmp    80042073bc <getint+0x102>
  80042073a5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042073a9:	48 8b 50 08          	mov    0x8(%rax),%rdx
  80042073ad:	48 89 d0             	mov    %rdx,%rax
  80042073b0:	48 8d 4a 08          	lea    0x8(%rdx),%rcx
  80042073b4:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042073b8:	48 89 4a 08          	mov    %rcx,0x8(%rdx)
  80042073bc:	8b 00                	mov    (%rax),%eax
  80042073be:	48 98                	cltq   
  80042073c0:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	return x;
  80042073c4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  80042073c8:	c9                   	leaveq 
  80042073c9:	c3                   	retq   

00000080042073ca <vprintfmt>:
// Main function to format and print a string.
void printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...);

void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap)
{
  80042073ca:	55                   	push   %rbp
  80042073cb:	48 89 e5             	mov    %rsp,%rbp
  80042073ce:	41 54                	push   %r12
  80042073d0:	53                   	push   %rbx
  80042073d1:	48 83 ec 60          	sub    $0x60,%rsp
  80042073d5:	48 89 7d a8          	mov    %rdi,-0x58(%rbp)
  80042073d9:	48 89 75 a0          	mov    %rsi,-0x60(%rbp)
  80042073dd:	48 89 55 98          	mov    %rdx,-0x68(%rbp)
  80042073e1:	48 89 4d 90          	mov    %rcx,-0x70(%rbp)
	register int ch, err;
	unsigned long long num;
	int base, lflag, width, precision, altflag;
	char padc;
	va_list aq;
	va_copy(aq,ap);
  80042073e5:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  80042073e9:	48 8b 55 90          	mov    -0x70(%rbp),%rdx
  80042073ed:	48 8b 0a             	mov    (%rdx),%rcx
  80042073f0:	48 89 08             	mov    %rcx,(%rax)
  80042073f3:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  80042073f7:	48 89 48 08          	mov    %rcx,0x8(%rax)
  80042073fb:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  80042073ff:	48 89 50 10          	mov    %rdx,0x10(%rax)
	while (1) {
		while ((ch = *(unsigned char *) fmt++) != '%') {
  8004207403:	eb 17                	jmp    800420741c <vprintfmt+0x52>
			if (ch == '\0')
  8004207405:	85 db                	test   %ebx,%ebx
  8004207407:	0f 84 df 04 00 00    	je     80042078ec <vprintfmt+0x522>
				return;
			putch(ch, putdat);
  800420740d:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  8004207411:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004207415:	48 89 d6             	mov    %rdx,%rsi
  8004207418:	89 df                	mov    %ebx,%edi
  800420741a:	ff d0                	callq  *%rax
	int base, lflag, width, precision, altflag;
	char padc;
	va_list aq;
	va_copy(aq,ap);
	while (1) {
		while ((ch = *(unsigned char *) fmt++) != '%') {
  800420741c:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004207420:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004207424:	48 89 55 98          	mov    %rdx,-0x68(%rbp)
  8004207428:	0f b6 00             	movzbl (%rax),%eax
  800420742b:	0f b6 d8             	movzbl %al,%ebx
  800420742e:	83 fb 25             	cmp    $0x25,%ebx
  8004207431:	75 d2                	jne    8004207405 <vprintfmt+0x3b>
				return;
			putch(ch, putdat);
		}

		// Process a %-escape sequence
		padc = ' ';
  8004207433:	c6 45 d3 20          	movb   $0x20,-0x2d(%rbp)
		width = -1;
  8004207437:	c7 45 dc ff ff ff ff 	movl   $0xffffffff,-0x24(%rbp)
		precision = -1;
  800420743e:	c7 45 d8 ff ff ff ff 	movl   $0xffffffff,-0x28(%rbp)
		lflag = 0;
  8004207445:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%rbp)
		altflag = 0;
  800420744c:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%rbp)
	reswitch:
		switch (ch = *(unsigned char *) fmt++) {
  8004207453:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004207457:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420745b:	48 89 55 98          	mov    %rdx,-0x68(%rbp)
  800420745f:	0f b6 00             	movzbl (%rax),%eax
  8004207462:	0f b6 d8             	movzbl %al,%ebx
  8004207465:	8d 43 dd             	lea    -0x23(%rbx),%eax
  8004207468:	83 f8 55             	cmp    $0x55,%eax
  800420746b:	0f 87 47 04 00 00    	ja     80042078b8 <vprintfmt+0x4ee>
  8004207471:	89 c0                	mov    %eax,%eax
  8004207473:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  800420747a:	00 
  800420747b:	48 b8 98 f8 20 04 80 	movabs $0x800420f898,%rax
  8004207482:	00 00 00 
  8004207485:	48 01 d0             	add    %rdx,%rax
  8004207488:	48 8b 00             	mov    (%rax),%rax
  800420748b:	ff e0                	jmpq   *%rax

			// flag to pad on the right
		case '-':
			padc = '-';
  800420748d:	c6 45 d3 2d          	movb   $0x2d,-0x2d(%rbp)
			goto reswitch;
  8004207491:	eb c0                	jmp    8004207453 <vprintfmt+0x89>

			// flag to pad with 0's instead of spaces
		case '0':
			padc = '0';
  8004207493:	c6 45 d3 30          	movb   $0x30,-0x2d(%rbp)
			goto reswitch;
  8004207497:	eb ba                	jmp    8004207453 <vprintfmt+0x89>
		case '5':
		case '6':
		case '7':
		case '8':
		case '9':
			for (precision = 0; ; ++fmt) {
  8004207499:	c7 45 d8 00 00 00 00 	movl   $0x0,-0x28(%rbp)
				precision = precision * 10 + ch - '0';
  80042074a0:	8b 55 d8             	mov    -0x28(%rbp),%edx
  80042074a3:	89 d0                	mov    %edx,%eax
  80042074a5:	c1 e0 02             	shl    $0x2,%eax
  80042074a8:	01 d0                	add    %edx,%eax
  80042074aa:	01 c0                	add    %eax,%eax
  80042074ac:	01 d8                	add    %ebx,%eax
  80042074ae:	83 e8 30             	sub    $0x30,%eax
  80042074b1:	89 45 d8             	mov    %eax,-0x28(%rbp)
				ch = *fmt;
  80042074b4:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  80042074b8:	0f b6 00             	movzbl (%rax),%eax
  80042074bb:	0f be d8             	movsbl %al,%ebx
				if (ch < '0' || ch > '9')
  80042074be:	83 fb 2f             	cmp    $0x2f,%ebx
  80042074c1:	7e 0c                	jle    80042074cf <vprintfmt+0x105>
  80042074c3:	83 fb 39             	cmp    $0x39,%ebx
  80042074c6:	7f 07                	jg     80042074cf <vprintfmt+0x105>
		case '5':
		case '6':
		case '7':
		case '8':
		case '9':
			for (precision = 0; ; ++fmt) {
  80042074c8:	48 83 45 98 01       	addq   $0x1,-0x68(%rbp)
				precision = precision * 10 + ch - '0';
				ch = *fmt;
				if (ch < '0' || ch > '9')
					break;
			}
  80042074cd:	eb d1                	jmp    80042074a0 <vprintfmt+0xd6>
			goto process_precision;
  80042074cf:	eb 58                	jmp    8004207529 <vprintfmt+0x15f>

		case '*':
			precision = va_arg(aq, int);
  80042074d1:	8b 45 b8             	mov    -0x48(%rbp),%eax
  80042074d4:	83 f8 30             	cmp    $0x30,%eax
  80042074d7:	73 17                	jae    80042074f0 <vprintfmt+0x126>
  80042074d9:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  80042074dd:	8b 45 b8             	mov    -0x48(%rbp),%eax
  80042074e0:	89 c0                	mov    %eax,%eax
  80042074e2:	48 01 d0             	add    %rdx,%rax
  80042074e5:	8b 55 b8             	mov    -0x48(%rbp),%edx
  80042074e8:	83 c2 08             	add    $0x8,%edx
  80042074eb:	89 55 b8             	mov    %edx,-0x48(%rbp)
  80042074ee:	eb 0f                	jmp    80042074ff <vprintfmt+0x135>
  80042074f0:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  80042074f4:	48 89 d0             	mov    %rdx,%rax
  80042074f7:	48 83 c2 08          	add    $0x8,%rdx
  80042074fb:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  80042074ff:	8b 00                	mov    (%rax),%eax
  8004207501:	89 45 d8             	mov    %eax,-0x28(%rbp)
			goto process_precision;
  8004207504:	eb 23                	jmp    8004207529 <vprintfmt+0x15f>

		case '.':
			if (width < 0)
  8004207506:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800420750a:	79 0c                	jns    8004207518 <vprintfmt+0x14e>
				width = 0;
  800420750c:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%rbp)
			goto reswitch;
  8004207513:	e9 3b ff ff ff       	jmpq   8004207453 <vprintfmt+0x89>
  8004207518:	e9 36 ff ff ff       	jmpq   8004207453 <vprintfmt+0x89>

		case '#':
			altflag = 1;
  800420751d:	c7 45 d4 01 00 00 00 	movl   $0x1,-0x2c(%rbp)
			goto reswitch;
  8004207524:	e9 2a ff ff ff       	jmpq   8004207453 <vprintfmt+0x89>

		process_precision:
			if (width < 0)
  8004207529:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800420752d:	79 12                	jns    8004207541 <vprintfmt+0x177>
				width = precision, precision = -1;
  800420752f:	8b 45 d8             	mov    -0x28(%rbp),%eax
  8004207532:	89 45 dc             	mov    %eax,-0x24(%rbp)
  8004207535:	c7 45 d8 ff ff ff ff 	movl   $0xffffffff,-0x28(%rbp)
			goto reswitch;
  800420753c:	e9 12 ff ff ff       	jmpq   8004207453 <vprintfmt+0x89>
  8004207541:	e9 0d ff ff ff       	jmpq   8004207453 <vprintfmt+0x89>

			// long flag (doubled for long long)
		case 'l':
			lflag++;
  8004207546:	83 45 e0 01          	addl   $0x1,-0x20(%rbp)
			goto reswitch;
  800420754a:	e9 04 ff ff ff       	jmpq   8004207453 <vprintfmt+0x89>

			// character
		case 'c':
			putch(va_arg(aq, int), putdat);
  800420754f:	8b 45 b8             	mov    -0x48(%rbp),%eax
  8004207552:	83 f8 30             	cmp    $0x30,%eax
  8004207555:	73 17                	jae    800420756e <vprintfmt+0x1a4>
  8004207557:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420755b:	8b 45 b8             	mov    -0x48(%rbp),%eax
  800420755e:	89 c0                	mov    %eax,%eax
  8004207560:	48 01 d0             	add    %rdx,%rax
  8004207563:	8b 55 b8             	mov    -0x48(%rbp),%edx
  8004207566:	83 c2 08             	add    $0x8,%edx
  8004207569:	89 55 b8             	mov    %edx,-0x48(%rbp)
  800420756c:	eb 0f                	jmp    800420757d <vprintfmt+0x1b3>
  800420756e:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  8004207572:	48 89 d0             	mov    %rdx,%rax
  8004207575:	48 83 c2 08          	add    $0x8,%rdx
  8004207579:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  800420757d:	8b 10                	mov    (%rax),%edx
  800420757f:	48 8b 4d a0          	mov    -0x60(%rbp),%rcx
  8004207583:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004207587:	48 89 ce             	mov    %rcx,%rsi
  800420758a:	89 d7                	mov    %edx,%edi
  800420758c:	ff d0                	callq  *%rax
			break;
  800420758e:	e9 53 03 00 00       	jmpq   80042078e6 <vprintfmt+0x51c>

			// error message
		case 'e':
			err = va_arg(aq, int);
  8004207593:	8b 45 b8             	mov    -0x48(%rbp),%eax
  8004207596:	83 f8 30             	cmp    $0x30,%eax
  8004207599:	73 17                	jae    80042075b2 <vprintfmt+0x1e8>
  800420759b:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420759f:	8b 45 b8             	mov    -0x48(%rbp),%eax
  80042075a2:	89 c0                	mov    %eax,%eax
  80042075a4:	48 01 d0             	add    %rdx,%rax
  80042075a7:	8b 55 b8             	mov    -0x48(%rbp),%edx
  80042075aa:	83 c2 08             	add    $0x8,%edx
  80042075ad:	89 55 b8             	mov    %edx,-0x48(%rbp)
  80042075b0:	eb 0f                	jmp    80042075c1 <vprintfmt+0x1f7>
  80042075b2:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  80042075b6:	48 89 d0             	mov    %rdx,%rax
  80042075b9:	48 83 c2 08          	add    $0x8,%rdx
  80042075bd:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  80042075c1:	8b 18                	mov    (%rax),%ebx
			if (err < 0)
  80042075c3:	85 db                	test   %ebx,%ebx
  80042075c5:	79 02                	jns    80042075c9 <vprintfmt+0x1ff>
				err = -err;
  80042075c7:	f7 db                	neg    %ebx
			if (err >= MAXERROR || (p = error_string[err]) == NULL)
  80042075c9:	83 fb 15             	cmp    $0x15,%ebx
  80042075cc:	7f 16                	jg     80042075e4 <vprintfmt+0x21a>
  80042075ce:	48 b8 c0 f7 20 04 80 	movabs $0x800420f7c0,%rax
  80042075d5:	00 00 00 
  80042075d8:	48 63 d3             	movslq %ebx,%rdx
  80042075db:	4c 8b 24 d0          	mov    (%rax,%rdx,8),%r12
  80042075df:	4d 85 e4             	test   %r12,%r12
  80042075e2:	75 2e                	jne    8004207612 <vprintfmt+0x248>
				printfmt(putch, putdat, "error %d", err);
  80042075e4:	48 8b 75 a0          	mov    -0x60(%rbp),%rsi
  80042075e8:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042075ec:	89 d9                	mov    %ebx,%ecx
  80042075ee:	48 ba 81 f8 20 04 80 	movabs $0x800420f881,%rdx
  80042075f5:	00 00 00 
  80042075f8:	48 89 c7             	mov    %rax,%rdi
  80042075fb:	b8 00 00 00 00       	mov    $0x0,%eax
  8004207600:	49 b8 f5 78 20 04 80 	movabs $0x80042078f5,%r8
  8004207607:	00 00 00 
  800420760a:	41 ff d0             	callq  *%r8
			else
				printfmt(putch, putdat, "%s", p);
			break;
  800420760d:	e9 d4 02 00 00       	jmpq   80042078e6 <vprintfmt+0x51c>
			if (err < 0)
				err = -err;
			if (err >= MAXERROR || (p = error_string[err]) == NULL)
				printfmt(putch, putdat, "error %d", err);
			else
				printfmt(putch, putdat, "%s", p);
  8004207612:	48 8b 75 a0          	mov    -0x60(%rbp),%rsi
  8004207616:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420761a:	4c 89 e1             	mov    %r12,%rcx
  800420761d:	48 ba 8a f8 20 04 80 	movabs $0x800420f88a,%rdx
  8004207624:	00 00 00 
  8004207627:	48 89 c7             	mov    %rax,%rdi
  800420762a:	b8 00 00 00 00       	mov    $0x0,%eax
  800420762f:	49 b8 f5 78 20 04 80 	movabs $0x80042078f5,%r8
  8004207636:	00 00 00 
  8004207639:	41 ff d0             	callq  *%r8
			break;
  800420763c:	e9 a5 02 00 00       	jmpq   80042078e6 <vprintfmt+0x51c>

			// string
		case 's':
			if ((p = va_arg(aq, char *)) == NULL)
  8004207641:	8b 45 b8             	mov    -0x48(%rbp),%eax
  8004207644:	83 f8 30             	cmp    $0x30,%eax
  8004207647:	73 17                	jae    8004207660 <vprintfmt+0x296>
  8004207649:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420764d:	8b 45 b8             	mov    -0x48(%rbp),%eax
  8004207650:	89 c0                	mov    %eax,%eax
  8004207652:	48 01 d0             	add    %rdx,%rax
  8004207655:	8b 55 b8             	mov    -0x48(%rbp),%edx
  8004207658:	83 c2 08             	add    $0x8,%edx
  800420765b:	89 55 b8             	mov    %edx,-0x48(%rbp)
  800420765e:	eb 0f                	jmp    800420766f <vprintfmt+0x2a5>
  8004207660:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  8004207664:	48 89 d0             	mov    %rdx,%rax
  8004207667:	48 83 c2 08          	add    $0x8,%rdx
  800420766b:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  800420766f:	4c 8b 20             	mov    (%rax),%r12
  8004207672:	4d 85 e4             	test   %r12,%r12
  8004207675:	75 0a                	jne    8004207681 <vprintfmt+0x2b7>
				p = "(null)";
  8004207677:	49 bc 8d f8 20 04 80 	movabs $0x800420f88d,%r12
  800420767e:	00 00 00 
			if (width > 0 && padc != '-')
  8004207681:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  8004207685:	7e 3f                	jle    80042076c6 <vprintfmt+0x2fc>
  8004207687:	80 7d d3 2d          	cmpb   $0x2d,-0x2d(%rbp)
  800420768b:	74 39                	je     80042076c6 <vprintfmt+0x2fc>
				for (width -= strnlen(p, precision); width > 0; width--)
  800420768d:	8b 45 d8             	mov    -0x28(%rbp),%eax
  8004207690:	48 98                	cltq   
  8004207692:	48 89 c6             	mov    %rax,%rsi
  8004207695:	4c 89 e7             	mov    %r12,%rdi
  8004207698:	48 b8 f0 7c 20 04 80 	movabs $0x8004207cf0,%rax
  800420769f:	00 00 00 
  80042076a2:	ff d0                	callq  *%rax
  80042076a4:	29 45 dc             	sub    %eax,-0x24(%rbp)
  80042076a7:	eb 17                	jmp    80042076c0 <vprintfmt+0x2f6>
					putch(padc, putdat);
  80042076a9:	0f be 55 d3          	movsbl -0x2d(%rbp),%edx
  80042076ad:	48 8b 4d a0          	mov    -0x60(%rbp),%rcx
  80042076b1:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042076b5:	48 89 ce             	mov    %rcx,%rsi
  80042076b8:	89 d7                	mov    %edx,%edi
  80042076ba:	ff d0                	callq  *%rax
			// string
		case 's':
			if ((p = va_arg(aq, char *)) == NULL)
				p = "(null)";
			if (width > 0 && padc != '-')
				for (width -= strnlen(p, precision); width > 0; width--)
  80042076bc:	83 6d dc 01          	subl   $0x1,-0x24(%rbp)
  80042076c0:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  80042076c4:	7f e3                	jg     80042076a9 <vprintfmt+0x2df>
					putch(padc, putdat);
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
  80042076c6:	eb 37                	jmp    80042076ff <vprintfmt+0x335>
				if (altflag && (ch < ' ' || ch > '~'))
  80042076c8:	83 7d d4 00          	cmpl   $0x0,-0x2c(%rbp)
  80042076cc:	74 1e                	je     80042076ec <vprintfmt+0x322>
  80042076ce:	83 fb 1f             	cmp    $0x1f,%ebx
  80042076d1:	7e 05                	jle    80042076d8 <vprintfmt+0x30e>
  80042076d3:	83 fb 7e             	cmp    $0x7e,%ebx
  80042076d6:	7e 14                	jle    80042076ec <vprintfmt+0x322>
					putch('?', putdat);
  80042076d8:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042076dc:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042076e0:	48 89 d6             	mov    %rdx,%rsi
  80042076e3:	bf 3f 00 00 00       	mov    $0x3f,%edi
  80042076e8:	ff d0                	callq  *%rax
  80042076ea:	eb 0f                	jmp    80042076fb <vprintfmt+0x331>
				else
					putch(ch, putdat);
  80042076ec:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042076f0:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042076f4:	48 89 d6             	mov    %rdx,%rsi
  80042076f7:	89 df                	mov    %ebx,%edi
  80042076f9:	ff d0                	callq  *%rax
			if ((p = va_arg(aq, char *)) == NULL)
				p = "(null)";
			if (width > 0 && padc != '-')
				for (width -= strnlen(p, precision); width > 0; width--)
					putch(padc, putdat);
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
  80042076fb:	83 6d dc 01          	subl   $0x1,-0x24(%rbp)
  80042076ff:	4c 89 e0             	mov    %r12,%rax
  8004207702:	4c 8d 60 01          	lea    0x1(%rax),%r12
  8004207706:	0f b6 00             	movzbl (%rax),%eax
  8004207709:	0f be d8             	movsbl %al,%ebx
  800420770c:	85 db                	test   %ebx,%ebx
  800420770e:	74 10                	je     8004207720 <vprintfmt+0x356>
  8004207710:	83 7d d8 00          	cmpl   $0x0,-0x28(%rbp)
  8004207714:	78 b2                	js     80042076c8 <vprintfmt+0x2fe>
  8004207716:	83 6d d8 01          	subl   $0x1,-0x28(%rbp)
  800420771a:	83 7d d8 00          	cmpl   $0x0,-0x28(%rbp)
  800420771e:	79 a8                	jns    80042076c8 <vprintfmt+0x2fe>
				if (altflag && (ch < ' ' || ch > '~'))
					putch('?', putdat);
				else
					putch(ch, putdat);
			for (; width > 0; width--)
  8004207720:	eb 16                	jmp    8004207738 <vprintfmt+0x36e>
				putch(' ', putdat);
  8004207722:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  8004207726:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420772a:	48 89 d6             	mov    %rdx,%rsi
  800420772d:	bf 20 00 00 00       	mov    $0x20,%edi
  8004207732:	ff d0                	callq  *%rax
			for (; (ch = *p++) != '\0' && (precision < 0 || --precision >= 0); width--)
				if (altflag && (ch < ' ' || ch > '~'))
					putch('?', putdat);
				else
					putch(ch, putdat);
			for (; width > 0; width--)
  8004207734:	83 6d dc 01          	subl   $0x1,-0x24(%rbp)
  8004207738:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800420773c:	7f e4                	jg     8004207722 <vprintfmt+0x358>
				putch(' ', putdat);
			break;
  800420773e:	e9 a3 01 00 00       	jmpq   80042078e6 <vprintfmt+0x51c>

			// (signed) decimal
		case 'd':
			num = getint(&aq, 3);
  8004207743:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  8004207747:	be 03 00 00 00       	mov    $0x3,%esi
  800420774c:	48 89 c7             	mov    %rax,%rdi
  800420774f:	48 b8 ba 72 20 04 80 	movabs $0x80042072ba,%rax
  8004207756:	00 00 00 
  8004207759:	ff d0                	callq  *%rax
  800420775b:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			if ((long long) num < 0) {
  800420775f:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207763:	48 85 c0             	test   %rax,%rax
  8004207766:	79 1d                	jns    8004207785 <vprintfmt+0x3bb>
				putch('-', putdat);
  8004207768:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800420776c:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004207770:	48 89 d6             	mov    %rdx,%rsi
  8004207773:	bf 2d 00 00 00       	mov    $0x2d,%edi
  8004207778:	ff d0                	callq  *%rax
				num = -(long long) num;
  800420777a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420777e:	48 f7 d8             	neg    %rax
  8004207781:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			}
			base = 10;
  8004207785:	c7 45 e4 0a 00 00 00 	movl   $0xa,-0x1c(%rbp)
			goto number;
  800420778c:	e9 e8 00 00 00       	jmpq   8004207879 <vprintfmt+0x4af>

			// unsigned decimal
		case 'u':
			num = getuint(&aq, 3);
  8004207791:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  8004207795:	be 03 00 00 00       	mov    $0x3,%esi
  800420779a:	48 89 c7             	mov    %rax,%rdi
  800420779d:	48 b8 aa 71 20 04 80 	movabs $0x80042071aa,%rax
  80042077a4:	00 00 00 
  80042077a7:	ff d0                	callq  *%rax
  80042077a9:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			base = 10;
  80042077ad:	c7 45 e4 0a 00 00 00 	movl   $0xa,-0x1c(%rbp)
			goto number;
  80042077b4:	e9 c0 00 00 00       	jmpq   8004207879 <vprintfmt+0x4af>

			// (unsigned) octal
		case 'o':
			// Replace this with your code.
			putch('X', putdat);
  80042077b9:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042077bd:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042077c1:	48 89 d6             	mov    %rdx,%rsi
  80042077c4:	bf 58 00 00 00       	mov    $0x58,%edi
  80042077c9:	ff d0                	callq  *%rax
			putch('X', putdat);
  80042077cb:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042077cf:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042077d3:	48 89 d6             	mov    %rdx,%rsi
  80042077d6:	bf 58 00 00 00       	mov    $0x58,%edi
  80042077db:	ff d0                	callq  *%rax
			putch('X', putdat);
  80042077dd:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042077e1:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042077e5:	48 89 d6             	mov    %rdx,%rsi
  80042077e8:	bf 58 00 00 00       	mov    $0x58,%edi
  80042077ed:	ff d0                	callq  *%rax
			break;
  80042077ef:	e9 f2 00 00 00       	jmpq   80042078e6 <vprintfmt+0x51c>

			// pointer
		case 'p':
			putch('0', putdat);
  80042077f4:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042077f8:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042077fc:	48 89 d6             	mov    %rdx,%rsi
  80042077ff:	bf 30 00 00 00       	mov    $0x30,%edi
  8004207804:	ff d0                	callq  *%rax
			putch('x', putdat);
  8004207806:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800420780a:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420780e:	48 89 d6             	mov    %rdx,%rsi
  8004207811:	bf 78 00 00 00       	mov    $0x78,%edi
  8004207816:	ff d0                	callq  *%rax
			num = (unsigned long long)
				(uintptr_t) va_arg(aq, void *);
  8004207818:	8b 45 b8             	mov    -0x48(%rbp),%eax
  800420781b:	83 f8 30             	cmp    $0x30,%eax
  800420781e:	73 17                	jae    8004207837 <vprintfmt+0x46d>
  8004207820:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  8004207824:	8b 45 b8             	mov    -0x48(%rbp),%eax
  8004207827:	89 c0                	mov    %eax,%eax
  8004207829:	48 01 d0             	add    %rdx,%rax
  800420782c:	8b 55 b8             	mov    -0x48(%rbp),%edx
  800420782f:	83 c2 08             	add    $0x8,%edx
  8004207832:	89 55 b8             	mov    %edx,-0x48(%rbp)

			// pointer
		case 'p':
			putch('0', putdat);
			putch('x', putdat);
			num = (unsigned long long)
  8004207835:	eb 0f                	jmp    8004207846 <vprintfmt+0x47c>
				(uintptr_t) va_arg(aq, void *);
  8004207837:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420783b:	48 89 d0             	mov    %rdx,%rax
  800420783e:	48 83 c2 08          	add    $0x8,%rdx
  8004207842:	48 89 55 c0          	mov    %rdx,-0x40(%rbp)
  8004207846:	48 8b 00             	mov    (%rax),%rax

			// pointer
		case 'p':
			putch('0', putdat);
			putch('x', putdat);
			num = (unsigned long long)
  8004207849:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
				(uintptr_t) va_arg(aq, void *);
			base = 16;
  800420784d:	c7 45 e4 10 00 00 00 	movl   $0x10,-0x1c(%rbp)
			goto number;
  8004207854:	eb 23                	jmp    8004207879 <vprintfmt+0x4af>

			// (unsigned) hexadecimal
		case 'x':
			num = getuint(&aq, 3);
  8004207856:	48 8d 45 b8          	lea    -0x48(%rbp),%rax
  800420785a:	be 03 00 00 00       	mov    $0x3,%esi
  800420785f:	48 89 c7             	mov    %rax,%rdi
  8004207862:	48 b8 aa 71 20 04 80 	movabs $0x80042071aa,%rax
  8004207869:	00 00 00 
  800420786c:	ff d0                	callq  *%rax
  800420786e:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
			base = 16;
  8004207872:	c7 45 e4 10 00 00 00 	movl   $0x10,-0x1c(%rbp)
		number:
			printnum(putch, putdat, num, base, width, padc);
  8004207879:	44 0f be 45 d3       	movsbl -0x2d(%rbp),%r8d
  800420787e:	8b 4d e4             	mov    -0x1c(%rbp),%ecx
  8004207881:	8b 7d dc             	mov    -0x24(%rbp),%edi
  8004207884:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207888:	48 8b 75 a0          	mov    -0x60(%rbp),%rsi
  800420788c:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004207890:	45 89 c1             	mov    %r8d,%r9d
  8004207893:	41 89 f8             	mov    %edi,%r8d
  8004207896:	48 89 c7             	mov    %rax,%rdi
  8004207899:	48 b8 ef 70 20 04 80 	movabs $0x80042070ef,%rax
  80042078a0:	00 00 00 
  80042078a3:	ff d0                	callq  *%rax
			break;
  80042078a5:	eb 3f                	jmp    80042078e6 <vprintfmt+0x51c>

			// escaped '%' character
		case '%':
			putch(ch, putdat);
  80042078a7:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042078ab:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042078af:	48 89 d6             	mov    %rdx,%rsi
  80042078b2:	89 df                	mov    %ebx,%edi
  80042078b4:	ff d0                	callq  *%rax
			break;
  80042078b6:	eb 2e                	jmp    80042078e6 <vprintfmt+0x51c>

			// unrecognized escape sequence - just print it literally
		default:
			putch('%', putdat);
  80042078b8:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  80042078bc:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042078c0:	48 89 d6             	mov    %rdx,%rsi
  80042078c3:	bf 25 00 00 00       	mov    $0x25,%edi
  80042078c8:	ff d0                	callq  *%rax
			for (fmt--; fmt[-1] != '%'; fmt--)
  80042078ca:	48 83 6d 98 01       	subq   $0x1,-0x68(%rbp)
  80042078cf:	eb 05                	jmp    80042078d6 <vprintfmt+0x50c>
  80042078d1:	48 83 6d 98 01       	subq   $0x1,-0x68(%rbp)
  80042078d6:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  80042078da:	48 83 e8 01          	sub    $0x1,%rax
  80042078de:	0f b6 00             	movzbl (%rax),%eax
  80042078e1:	3c 25                	cmp    $0x25,%al
  80042078e3:	75 ec                	jne    80042078d1 <vprintfmt+0x507>
				/* do nothing */;
			break;
  80042078e5:	90                   	nop
		}
	}
  80042078e6:	90                   	nop
	int base, lflag, width, precision, altflag;
	char padc;
	va_list aq;
	va_copy(aq,ap);
	while (1) {
		while ((ch = *(unsigned char *) fmt++) != '%') {
  80042078e7:	e9 30 fb ff ff       	jmpq   800420741c <vprintfmt+0x52>
				/* do nothing */;
			break;
		}
	}
	va_end(aq);
}
  80042078ec:	48 83 c4 60          	add    $0x60,%rsp
  80042078f0:	5b                   	pop    %rbx
  80042078f1:	41 5c                	pop    %r12
  80042078f3:	5d                   	pop    %rbp
  80042078f4:	c3                   	retq   

00000080042078f5 <printfmt>:

void
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...)
{
  80042078f5:	55                   	push   %rbp
  80042078f6:	48 89 e5             	mov    %rsp,%rbp
  80042078f9:	48 81 ec f0 00 00 00 	sub    $0xf0,%rsp
  8004207900:	48 89 bd 28 ff ff ff 	mov    %rdi,-0xd8(%rbp)
  8004207907:	48 89 b5 20 ff ff ff 	mov    %rsi,-0xe0(%rbp)
  800420790e:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  8004207915:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  800420791c:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  8004207923:	84 c0                	test   %al,%al
  8004207925:	74 20                	je     8004207947 <printfmt+0x52>
  8004207927:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  800420792b:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  800420792f:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  8004207933:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  8004207937:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  800420793b:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  800420793f:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  8004207943:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  8004207947:	48 89 95 18 ff ff ff 	mov    %rdx,-0xe8(%rbp)
	va_list ap;

	va_start(ap, fmt);
  800420794e:	c7 85 38 ff ff ff 18 	movl   $0x18,-0xc8(%rbp)
  8004207955:	00 00 00 
  8004207958:	c7 85 3c ff ff ff 30 	movl   $0x30,-0xc4(%rbp)
  800420795f:	00 00 00 
  8004207962:	48 8d 45 10          	lea    0x10(%rbp),%rax
  8004207966:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
  800420796d:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  8004207974:	48 89 85 48 ff ff ff 	mov    %rax,-0xb8(%rbp)
	vprintfmt(putch, putdat, fmt, ap);
  800420797b:	48 8d 8d 38 ff ff ff 	lea    -0xc8(%rbp),%rcx
  8004207982:	48 8b 95 18 ff ff ff 	mov    -0xe8(%rbp),%rdx
  8004207989:	48 8b b5 20 ff ff ff 	mov    -0xe0(%rbp),%rsi
  8004207990:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  8004207997:	48 89 c7             	mov    %rax,%rdi
  800420799a:	48 b8 ca 73 20 04 80 	movabs $0x80042073ca,%rax
  80042079a1:	00 00 00 
  80042079a4:	ff d0                	callq  *%rax
	va_end(ap);
}
  80042079a6:	c9                   	leaveq 
  80042079a7:	c3                   	retq   

00000080042079a8 <sprintputch>:
	int cnt;
};

static void
sprintputch(int ch, struct sprintbuf *b)
{
  80042079a8:	55                   	push   %rbp
  80042079a9:	48 89 e5             	mov    %rsp,%rbp
  80042079ac:	48 83 ec 10          	sub    $0x10,%rsp
  80042079b0:	89 7d fc             	mov    %edi,-0x4(%rbp)
  80042079b3:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	b->cnt++;
  80042079b7:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042079bb:	8b 40 10             	mov    0x10(%rax),%eax
  80042079be:	8d 50 01             	lea    0x1(%rax),%edx
  80042079c1:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042079c5:	89 50 10             	mov    %edx,0x10(%rax)
	if (b->buf < b->ebuf)
  80042079c8:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042079cc:	48 8b 10             	mov    (%rax),%rdx
  80042079cf:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042079d3:	48 8b 40 08          	mov    0x8(%rax),%rax
  80042079d7:	48 39 c2             	cmp    %rax,%rdx
  80042079da:	73 17                	jae    80042079f3 <sprintputch+0x4b>
		*b->buf++ = ch;
  80042079dc:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042079e0:	48 8b 00             	mov    (%rax),%rax
  80042079e3:	48 8d 48 01          	lea    0x1(%rax),%rcx
  80042079e7:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  80042079eb:	48 89 0a             	mov    %rcx,(%rdx)
  80042079ee:	8b 55 fc             	mov    -0x4(%rbp),%edx
  80042079f1:	88 10                	mov    %dl,(%rax)
}
  80042079f3:	c9                   	leaveq 
  80042079f4:	c3                   	retq   

00000080042079f5 <vsnprintf>:

int
vsnprintf(char *buf, int n, const char *fmt, va_list ap)
{
  80042079f5:	55                   	push   %rbp
  80042079f6:	48 89 e5             	mov    %rsp,%rbp
  80042079f9:	48 83 ec 50          	sub    $0x50,%rsp
  80042079fd:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  8004207a01:	89 75 c4             	mov    %esi,-0x3c(%rbp)
  8004207a04:	48 89 55 b8          	mov    %rdx,-0x48(%rbp)
  8004207a08:	48 89 4d b0          	mov    %rcx,-0x50(%rbp)
	va_list aq;
	va_copy(aq,ap);
  8004207a0c:	48 8d 45 e8          	lea    -0x18(%rbp),%rax
  8004207a10:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  8004207a14:	48 8b 0a             	mov    (%rdx),%rcx
  8004207a17:	48 89 08             	mov    %rcx,(%rax)
  8004207a1a:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  8004207a1e:	48 89 48 08          	mov    %rcx,0x8(%rax)
  8004207a22:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  8004207a26:	48 89 50 10          	mov    %rdx,0x10(%rax)
	struct sprintbuf b = {buf, buf+n-1, 0};
  8004207a2a:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004207a2e:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
  8004207a32:	8b 45 c4             	mov    -0x3c(%rbp),%eax
  8004207a35:	48 98                	cltq   
  8004207a37:	48 8d 50 ff          	lea    -0x1(%rax),%rdx
  8004207a3b:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004207a3f:	48 01 d0             	add    %rdx,%rax
  8004207a42:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
  8004207a46:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%rbp)

	if (buf == NULL || n < 1)
  8004207a4d:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  8004207a52:	74 06                	je     8004207a5a <vsnprintf+0x65>
  8004207a54:	83 7d c4 00          	cmpl   $0x0,-0x3c(%rbp)
  8004207a58:	7f 07                	jg     8004207a61 <vsnprintf+0x6c>
		return -E_INVAL;
  8004207a5a:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  8004207a5f:	eb 2f                	jmp    8004207a90 <vsnprintf+0x9b>

	// print the string to the buffer
	vprintfmt((void*)sprintputch, &b, fmt, aq);
  8004207a61:	48 8d 4d e8          	lea    -0x18(%rbp),%rcx
  8004207a65:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  8004207a69:	48 8d 45 d0          	lea    -0x30(%rbp),%rax
  8004207a6d:	48 89 c6             	mov    %rax,%rsi
  8004207a70:	48 bf a8 79 20 04 80 	movabs $0x80042079a8,%rdi
  8004207a77:	00 00 00 
  8004207a7a:	48 b8 ca 73 20 04 80 	movabs $0x80042073ca,%rax
  8004207a81:	00 00 00 
  8004207a84:	ff d0                	callq  *%rax
	va_end(aq);
	// null terminate the buffer
	*b.buf = '\0';
  8004207a86:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004207a8a:	c6 00 00             	movb   $0x0,(%rax)

	return b.cnt;
  8004207a8d:	8b 45 e0             	mov    -0x20(%rbp),%eax
}
  8004207a90:	c9                   	leaveq 
  8004207a91:	c3                   	retq   

0000008004207a92 <snprintf>:

int
snprintf(char *buf, int n, const char *fmt, ...)
{
  8004207a92:	55                   	push   %rbp
  8004207a93:	48 89 e5             	mov    %rsp,%rbp
  8004207a96:	48 81 ec 10 01 00 00 	sub    $0x110,%rsp
  8004207a9d:	48 89 bd 08 ff ff ff 	mov    %rdi,-0xf8(%rbp)
  8004207aa4:	89 b5 04 ff ff ff    	mov    %esi,-0xfc(%rbp)
  8004207aaa:	48 89 8d 68 ff ff ff 	mov    %rcx,-0x98(%rbp)
  8004207ab1:	4c 89 85 70 ff ff ff 	mov    %r8,-0x90(%rbp)
  8004207ab8:	4c 89 8d 78 ff ff ff 	mov    %r9,-0x88(%rbp)
  8004207abf:	84 c0                	test   %al,%al
  8004207ac1:	74 20                	je     8004207ae3 <snprintf+0x51>
  8004207ac3:	0f 29 45 80          	movaps %xmm0,-0x80(%rbp)
  8004207ac7:	0f 29 4d 90          	movaps %xmm1,-0x70(%rbp)
  8004207acb:	0f 29 55 a0          	movaps %xmm2,-0x60(%rbp)
  8004207acf:	0f 29 5d b0          	movaps %xmm3,-0x50(%rbp)
  8004207ad3:	0f 29 65 c0          	movaps %xmm4,-0x40(%rbp)
  8004207ad7:	0f 29 6d d0          	movaps %xmm5,-0x30(%rbp)
  8004207adb:	0f 29 75 e0          	movaps %xmm6,-0x20(%rbp)
  8004207adf:	0f 29 7d f0          	movaps %xmm7,-0x10(%rbp)
  8004207ae3:	48 89 95 f8 fe ff ff 	mov    %rdx,-0x108(%rbp)
	va_list ap;
	int rc;
	va_list aq;
	va_start(ap, fmt);
  8004207aea:	c7 85 30 ff ff ff 18 	movl   $0x18,-0xd0(%rbp)
  8004207af1:	00 00 00 
  8004207af4:	c7 85 34 ff ff ff 30 	movl   $0x30,-0xcc(%rbp)
  8004207afb:	00 00 00 
  8004207afe:	48 8d 45 10          	lea    0x10(%rbp),%rax
  8004207b02:	48 89 85 38 ff ff ff 	mov    %rax,-0xc8(%rbp)
  8004207b09:	48 8d 85 50 ff ff ff 	lea    -0xb0(%rbp),%rax
  8004207b10:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
	va_copy(aq,ap);
  8004207b17:	48 8d 85 18 ff ff ff 	lea    -0xe8(%rbp),%rax
  8004207b1e:	48 8d 95 30 ff ff ff 	lea    -0xd0(%rbp),%rdx
  8004207b25:	48 8b 0a             	mov    (%rdx),%rcx
  8004207b28:	48 89 08             	mov    %rcx,(%rax)
  8004207b2b:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  8004207b2f:	48 89 48 08          	mov    %rcx,0x8(%rax)
  8004207b33:	48 8b 52 10          	mov    0x10(%rdx),%rdx
  8004207b37:	48 89 50 10          	mov    %rdx,0x10(%rax)
	rc = vsnprintf(buf, n, fmt, aq);
  8004207b3b:	48 8d 8d 18 ff ff ff 	lea    -0xe8(%rbp),%rcx
  8004207b42:	48 8b 95 f8 fe ff ff 	mov    -0x108(%rbp),%rdx
  8004207b49:	8b b5 04 ff ff ff    	mov    -0xfc(%rbp),%esi
  8004207b4f:	48 8b 85 08 ff ff ff 	mov    -0xf8(%rbp),%rax
  8004207b56:	48 89 c7             	mov    %rax,%rdi
  8004207b59:	48 b8 f5 79 20 04 80 	movabs $0x80042079f5,%rax
  8004207b60:	00 00 00 
  8004207b63:	ff d0                	callq  *%rax
  8004207b65:	89 85 4c ff ff ff    	mov    %eax,-0xb4(%rbp)
	va_end(aq);

	return rc;
  8004207b6b:	8b 85 4c ff ff ff    	mov    -0xb4(%rbp),%eax
}
  8004207b71:	c9                   	leaveq 
  8004207b72:	c3                   	retq   

0000008004207b73 <readline>:
#define BUFLEN 1024
static char buf[BUFLEN];

char *
readline(const char *prompt)
{
  8004207b73:	55                   	push   %rbp
  8004207b74:	48 89 e5             	mov    %rsp,%rbp
  8004207b77:	48 83 ec 20          	sub    $0x20,%rsp
  8004207b7b:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	int i, c, echoing;

	if (prompt != NULL)
  8004207b7f:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004207b84:	74 22                	je     8004207ba8 <readline+0x35>
		cprintf("%s", prompt);
  8004207b86:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207b8a:	48 89 c6             	mov    %rax,%rsi
  8004207b8d:	48 bf 48 fb 20 04 80 	movabs $0x800420fb48,%rdi
  8004207b94:	00 00 00 
  8004207b97:	b8 00 00 00 00       	mov    $0x0,%eax
  8004207b9c:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004207ba3:	00 00 00 
  8004207ba6:	ff d2                	callq  *%rdx

	i = 0;
  8004207ba8:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
	echoing = iscons(0);
  8004207baf:	bf 00 00 00 00       	mov    $0x0,%edi
  8004207bb4:	48 b8 0f 0e 20 04 80 	movabs $0x8004200e0f,%rax
  8004207bbb:	00 00 00 
  8004207bbe:	ff d0                	callq  *%rax
  8004207bc0:	89 45 f8             	mov    %eax,-0x8(%rbp)
	while (1) {
		c = getchar();
  8004207bc3:	48 b8 ed 0d 20 04 80 	movabs $0x8004200ded,%rax
  8004207bca:	00 00 00 
  8004207bcd:	ff d0                	callq  *%rax
  8004207bcf:	89 45 f4             	mov    %eax,-0xc(%rbp)
		if (c < 0) {
  8004207bd2:	83 7d f4 00          	cmpl   $0x0,-0xc(%rbp)
  8004207bd6:	79 2a                	jns    8004207c02 <readline+0x8f>
			cprintf("read error: %e\n", c);
  8004207bd8:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004207bdb:	89 c6                	mov    %eax,%esi
  8004207bdd:	48 bf 4b fb 20 04 80 	movabs $0x800420fb4b,%rdi
  8004207be4:	00 00 00 
  8004207be7:	b8 00 00 00 00       	mov    $0x0,%eax
  8004207bec:	48 ba 77 64 20 04 80 	movabs $0x8004206477,%rdx
  8004207bf3:	00 00 00 
  8004207bf6:	ff d2                	callq  *%rdx
			return NULL;
  8004207bf8:	b8 00 00 00 00       	mov    $0x0,%eax
  8004207bfd:	e9 be 00 00 00       	jmpq   8004207cc0 <readline+0x14d>
		} else if ((c == '\b' || c == '\x7f') && i > 0) {
  8004207c02:	83 7d f4 08          	cmpl   $0x8,-0xc(%rbp)
  8004207c06:	74 06                	je     8004207c0e <readline+0x9b>
  8004207c08:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%rbp)
  8004207c0c:	75 26                	jne    8004207c34 <readline+0xc1>
  8004207c0e:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  8004207c12:	7e 20                	jle    8004207c34 <readline+0xc1>
			if (echoing)
  8004207c14:	83 7d f8 00          	cmpl   $0x0,-0x8(%rbp)
  8004207c18:	74 11                	je     8004207c2b <readline+0xb8>
				cputchar('\b');
  8004207c1a:	bf 08 00 00 00       	mov    $0x8,%edi
  8004207c1f:	48 b8 cf 0d 20 04 80 	movabs $0x8004200dcf,%rax
  8004207c26:	00 00 00 
  8004207c29:	ff d0                	callq  *%rax
			i--;
  8004207c2b:	83 6d fc 01          	subl   $0x1,-0x4(%rbp)
  8004207c2f:	e9 87 00 00 00       	jmpq   8004207cbb <readline+0x148>
		} else if (c >= ' ' && i < BUFLEN-1) {
  8004207c34:	83 7d f4 1f          	cmpl   $0x1f,-0xc(%rbp)
  8004207c38:	7e 3f                	jle    8004207c79 <readline+0x106>
  8004207c3a:	81 7d fc fe 03 00 00 	cmpl   $0x3fe,-0x4(%rbp)
  8004207c41:	7f 36                	jg     8004207c79 <readline+0x106>
			if (echoing)
  8004207c43:	83 7d f8 00          	cmpl   $0x0,-0x8(%rbp)
  8004207c47:	74 11                	je     8004207c5a <readline+0xe7>
				cputchar(c);
  8004207c49:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004207c4c:	89 c7                	mov    %eax,%edi
  8004207c4e:	48 b8 cf 0d 20 04 80 	movabs $0x8004200dcf,%rax
  8004207c55:	00 00 00 
  8004207c58:	ff d0                	callq  *%rax
			buf[i++] = c;
  8004207c5a:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004207c5d:	8d 50 01             	lea    0x1(%rax),%edx
  8004207c60:	89 55 fc             	mov    %edx,-0x4(%rbp)
  8004207c63:	8b 55 f4             	mov    -0xc(%rbp),%edx
  8004207c66:	89 d1                	mov    %edx,%ecx
  8004207c68:	48 ba 00 29 22 04 80 	movabs $0x8004222900,%rdx
  8004207c6f:	00 00 00 
  8004207c72:	48 98                	cltq   
  8004207c74:	88 0c 02             	mov    %cl,(%rdx,%rax,1)
  8004207c77:	eb 42                	jmp    8004207cbb <readline+0x148>
		} else if (c == '\n' || c == '\r') {
  8004207c79:	83 7d f4 0a          	cmpl   $0xa,-0xc(%rbp)
  8004207c7d:	74 06                	je     8004207c85 <readline+0x112>
  8004207c7f:	83 7d f4 0d          	cmpl   $0xd,-0xc(%rbp)
  8004207c83:	75 36                	jne    8004207cbb <readline+0x148>
			if (echoing)
  8004207c85:	83 7d f8 00          	cmpl   $0x0,-0x8(%rbp)
  8004207c89:	74 11                	je     8004207c9c <readline+0x129>
				cputchar('\n');
  8004207c8b:	bf 0a 00 00 00       	mov    $0xa,%edi
  8004207c90:	48 b8 cf 0d 20 04 80 	movabs $0x8004200dcf,%rax
  8004207c97:	00 00 00 
  8004207c9a:	ff d0                	callq  *%rax
			buf[i] = 0;
  8004207c9c:	48 ba 00 29 22 04 80 	movabs $0x8004222900,%rdx
  8004207ca3:	00 00 00 
  8004207ca6:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004207ca9:	48 98                	cltq   
  8004207cab:	c6 04 02 00          	movb   $0x0,(%rdx,%rax,1)
			return buf;
  8004207caf:	48 b8 00 29 22 04 80 	movabs $0x8004222900,%rax
  8004207cb6:	00 00 00 
  8004207cb9:	eb 05                	jmp    8004207cc0 <readline+0x14d>
		}
	}
  8004207cbb:	e9 03 ff ff ff       	jmpq   8004207bc3 <readline+0x50>
}
  8004207cc0:	c9                   	leaveq 
  8004207cc1:	c3                   	retq   

0000008004207cc2 <strlen>:
// Primespipe runs 3x faster this way.
#define ASM 1

int
strlen(const char *s)
{
  8004207cc2:	55                   	push   %rbp
  8004207cc3:	48 89 e5             	mov    %rsp,%rbp
  8004207cc6:	48 83 ec 18          	sub    $0x18,%rsp
  8004207cca:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	int n;

	for (n = 0; *s != '\0'; s++)
  8004207cce:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  8004207cd5:	eb 09                	jmp    8004207ce0 <strlen+0x1e>
		n++;
  8004207cd7:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
int
strlen(const char *s)
{
	int n;

	for (n = 0; *s != '\0'; s++)
  8004207cdb:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
  8004207ce0:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207ce4:	0f b6 00             	movzbl (%rax),%eax
  8004207ce7:	84 c0                	test   %al,%al
  8004207ce9:	75 ec                	jne    8004207cd7 <strlen+0x15>
		n++;
	return n;
  8004207ceb:	8b 45 fc             	mov    -0x4(%rbp),%eax
}
  8004207cee:	c9                   	leaveq 
  8004207cef:	c3                   	retq   

0000008004207cf0 <strnlen>:

int
strnlen(const char *s, size_t size)
{
  8004207cf0:	55                   	push   %rbp
  8004207cf1:	48 89 e5             	mov    %rsp,%rbp
  8004207cf4:	48 83 ec 20          	sub    $0x20,%rsp
  8004207cf8:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004207cfc:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	int n;

	for (n = 0; size > 0 && *s != '\0'; s++, size--)
  8004207d00:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  8004207d07:	eb 0e                	jmp    8004207d17 <strnlen+0x27>
		n++;
  8004207d09:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
int
strnlen(const char *s, size_t size)
{
	int n;

	for (n = 0; size > 0 && *s != '\0'; s++, size--)
  8004207d0d:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
  8004207d12:	48 83 6d e0 01       	subq   $0x1,-0x20(%rbp)
  8004207d17:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  8004207d1c:	74 0b                	je     8004207d29 <strnlen+0x39>
  8004207d1e:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207d22:	0f b6 00             	movzbl (%rax),%eax
  8004207d25:	84 c0                	test   %al,%al
  8004207d27:	75 e0                	jne    8004207d09 <strnlen+0x19>
		n++;
	return n;
  8004207d29:	8b 45 fc             	mov    -0x4(%rbp),%eax
}
  8004207d2c:	c9                   	leaveq 
  8004207d2d:	c3                   	retq   

0000008004207d2e <strcpy>:

char *
strcpy(char *dst, const char *src)
{
  8004207d2e:	55                   	push   %rbp
  8004207d2f:	48 89 e5             	mov    %rsp,%rbp
  8004207d32:	48 83 ec 20          	sub    $0x20,%rsp
  8004207d36:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004207d3a:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	char *ret;

	ret = dst;
  8004207d3e:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207d42:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	while ((*dst++ = *src++) != '\0')
  8004207d46:	90                   	nop
  8004207d47:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207d4b:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004207d4f:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004207d53:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004207d57:	48 8d 4a 01          	lea    0x1(%rdx),%rcx
  8004207d5b:	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
  8004207d5f:	0f b6 12             	movzbl (%rdx),%edx
  8004207d62:	88 10                	mov    %dl,(%rax)
  8004207d64:	0f b6 00             	movzbl (%rax),%eax
  8004207d67:	84 c0                	test   %al,%al
  8004207d69:	75 dc                	jne    8004207d47 <strcpy+0x19>
		/* do nothing */;
	return ret;
  8004207d6b:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004207d6f:	c9                   	leaveq 
  8004207d70:	c3                   	retq   

0000008004207d71 <strcat>:

char *
strcat(char *dst, const char *src)
{
  8004207d71:	55                   	push   %rbp
  8004207d72:	48 89 e5             	mov    %rsp,%rbp
  8004207d75:	48 83 ec 20          	sub    $0x20,%rsp
  8004207d79:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004207d7d:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	int len = strlen(dst);
  8004207d81:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207d85:	48 89 c7             	mov    %rax,%rdi
  8004207d88:	48 b8 c2 7c 20 04 80 	movabs $0x8004207cc2,%rax
  8004207d8f:	00 00 00 
  8004207d92:	ff d0                	callq  *%rax
  8004207d94:	89 45 fc             	mov    %eax,-0x4(%rbp)
	strcpy(dst + len, src);
  8004207d97:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004207d9a:	48 63 d0             	movslq %eax,%rdx
  8004207d9d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207da1:	48 01 c2             	add    %rax,%rdx
  8004207da4:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004207da8:	48 89 c6             	mov    %rax,%rsi
  8004207dab:	48 89 d7             	mov    %rdx,%rdi
  8004207dae:	48 b8 2e 7d 20 04 80 	movabs $0x8004207d2e,%rax
  8004207db5:	00 00 00 
  8004207db8:	ff d0                	callq  *%rax
	return dst;
  8004207dba:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  8004207dbe:	c9                   	leaveq 
  8004207dbf:	c3                   	retq   

0000008004207dc0 <strncpy>:

char *
strncpy(char *dst, const char *src, size_t size) {
  8004207dc0:	55                   	push   %rbp
  8004207dc1:	48 89 e5             	mov    %rsp,%rbp
  8004207dc4:	48 83 ec 28          	sub    $0x28,%rsp
  8004207dc8:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004207dcc:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004207dd0:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	size_t i;
	char *ret;

	ret = dst;
  8004207dd4:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207dd8:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	for (i = 0; i < size; i++) {
  8004207ddc:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  8004207de3:	00 
  8004207de4:	eb 2a                	jmp    8004207e10 <strncpy+0x50>
		*dst++ = *src;
  8004207de6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207dea:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004207dee:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004207df2:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004207df6:	0f b6 12             	movzbl (%rdx),%edx
  8004207df9:	88 10                	mov    %dl,(%rax)
		// If strlen(src) < size, null-pad 'dst' out to 'size' chars
		if (*src != '\0')
  8004207dfb:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004207dff:	0f b6 00             	movzbl (%rax),%eax
  8004207e02:	84 c0                	test   %al,%al
  8004207e04:	74 05                	je     8004207e0b <strncpy+0x4b>
			src++;
  8004207e06:	48 83 45 e0 01       	addq   $0x1,-0x20(%rbp)
strncpy(char *dst, const char *src, size_t size) {
	size_t i;
	char *ret;

	ret = dst;
	for (i = 0; i < size; i++) {
  8004207e0b:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  8004207e10:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207e14:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  8004207e18:	72 cc                	jb     8004207de6 <strncpy+0x26>
		*dst++ = *src;
		// If strlen(src) < size, null-pad 'dst' out to 'size' chars
		if (*src != '\0')
			src++;
	}
	return ret;
  8004207e1a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
}
  8004207e1e:	c9                   	leaveq 
  8004207e1f:	c3                   	retq   

0000008004207e20 <strlcpy>:

size_t
strlcpy(char *dst, const char *src, size_t size)
{
  8004207e20:	55                   	push   %rbp
  8004207e21:	48 89 e5             	mov    %rsp,%rbp
  8004207e24:	48 83 ec 28          	sub    $0x28,%rsp
  8004207e28:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004207e2c:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004207e30:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	char *dst_in;

	dst_in = dst;
  8004207e34:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207e38:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	if (size > 0) {
  8004207e3c:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  8004207e41:	74 3d                	je     8004207e80 <strlcpy+0x60>
		while (--size > 0 && *src != '\0')
  8004207e43:	eb 1d                	jmp    8004207e62 <strlcpy+0x42>
			*dst++ = *src++;
  8004207e45:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207e49:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004207e4d:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004207e51:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004207e55:	48 8d 4a 01          	lea    0x1(%rdx),%rcx
  8004207e59:	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
  8004207e5d:	0f b6 12             	movzbl (%rdx),%edx
  8004207e60:	88 10                	mov    %dl,(%rax)
{
	char *dst_in;

	dst_in = dst;
	if (size > 0) {
		while (--size > 0 && *src != '\0')
  8004207e62:	48 83 6d d8 01       	subq   $0x1,-0x28(%rbp)
  8004207e67:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  8004207e6c:	74 0b                	je     8004207e79 <strlcpy+0x59>
  8004207e6e:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004207e72:	0f b6 00             	movzbl (%rax),%eax
  8004207e75:	84 c0                	test   %al,%al
  8004207e77:	75 cc                	jne    8004207e45 <strlcpy+0x25>
			*dst++ = *src++;
		*dst = '\0';
  8004207e79:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207e7d:	c6 00 00             	movb   $0x0,(%rax)
	}
	return dst - dst_in;
  8004207e80:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004207e84:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207e88:	48 29 c2             	sub    %rax,%rdx
  8004207e8b:	48 89 d0             	mov    %rdx,%rax
}
  8004207e8e:	c9                   	leaveq 
  8004207e8f:	c3                   	retq   

0000008004207e90 <strcmp>:

int
strcmp(const char *p, const char *q)
{
  8004207e90:	55                   	push   %rbp
  8004207e91:	48 89 e5             	mov    %rsp,%rbp
  8004207e94:	48 83 ec 10          	sub    $0x10,%rsp
  8004207e98:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8004207e9c:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	while (*p && *p == *q)
  8004207ea0:	eb 0a                	jmp    8004207eac <strcmp+0x1c>
		p++, q++;
  8004207ea2:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  8004207ea7:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
}

int
strcmp(const char *p, const char *q)
{
	while (*p && *p == *q)
  8004207eac:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207eb0:	0f b6 00             	movzbl (%rax),%eax
  8004207eb3:	84 c0                	test   %al,%al
  8004207eb5:	74 12                	je     8004207ec9 <strcmp+0x39>
  8004207eb7:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207ebb:	0f b6 10             	movzbl (%rax),%edx
  8004207ebe:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004207ec2:	0f b6 00             	movzbl (%rax),%eax
  8004207ec5:	38 c2                	cmp    %al,%dl
  8004207ec7:	74 d9                	je     8004207ea2 <strcmp+0x12>
		p++, q++;
	return (int) ((unsigned char) *p - (unsigned char) *q);
  8004207ec9:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207ecd:	0f b6 00             	movzbl (%rax),%eax
  8004207ed0:	0f b6 d0             	movzbl %al,%edx
  8004207ed3:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004207ed7:	0f b6 00             	movzbl (%rax),%eax
  8004207eda:	0f b6 c0             	movzbl %al,%eax
  8004207edd:	29 c2                	sub    %eax,%edx
  8004207edf:	89 d0                	mov    %edx,%eax
}
  8004207ee1:	c9                   	leaveq 
  8004207ee2:	c3                   	retq   

0000008004207ee3 <strncmp>:

int
strncmp(const char *p, const char *q, size_t n)
{
  8004207ee3:	55                   	push   %rbp
  8004207ee4:	48 89 e5             	mov    %rsp,%rbp
  8004207ee7:	48 83 ec 18          	sub    $0x18,%rsp
  8004207eeb:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8004207eef:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  8004207ef3:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	while (n > 0 && *p && *p == *q)
  8004207ef7:	eb 0f                	jmp    8004207f08 <strncmp+0x25>
		n--, p++, q++;
  8004207ef9:	48 83 6d e8 01       	subq   $0x1,-0x18(%rbp)
  8004207efe:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  8004207f03:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
}

int
strncmp(const char *p, const char *q, size_t n)
{
	while (n > 0 && *p && *p == *q)
  8004207f08:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004207f0d:	74 1d                	je     8004207f2c <strncmp+0x49>
  8004207f0f:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207f13:	0f b6 00             	movzbl (%rax),%eax
  8004207f16:	84 c0                	test   %al,%al
  8004207f18:	74 12                	je     8004207f2c <strncmp+0x49>
  8004207f1a:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207f1e:	0f b6 10             	movzbl (%rax),%edx
  8004207f21:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004207f25:	0f b6 00             	movzbl (%rax),%eax
  8004207f28:	38 c2                	cmp    %al,%dl
  8004207f2a:	74 cd                	je     8004207ef9 <strncmp+0x16>
		n--, p++, q++;
	if (n == 0)
  8004207f2c:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004207f31:	75 07                	jne    8004207f3a <strncmp+0x57>
		return 0;
  8004207f33:	b8 00 00 00 00       	mov    $0x0,%eax
  8004207f38:	eb 18                	jmp    8004207f52 <strncmp+0x6f>
	else
		return (int) ((unsigned char) *p - (unsigned char) *q);
  8004207f3a:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207f3e:	0f b6 00             	movzbl (%rax),%eax
  8004207f41:	0f b6 d0             	movzbl %al,%edx
  8004207f44:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004207f48:	0f b6 00             	movzbl (%rax),%eax
  8004207f4b:	0f b6 c0             	movzbl %al,%eax
  8004207f4e:	29 c2                	sub    %eax,%edx
  8004207f50:	89 d0                	mov    %edx,%eax
}
  8004207f52:	c9                   	leaveq 
  8004207f53:	c3                   	retq   

0000008004207f54 <strchr>:

// Return a pointer to the first occurrence of 'c' in 's',
// or a null pointer if the string has no 'c'.
char *
strchr(const char *s, char c)
{
  8004207f54:	55                   	push   %rbp
  8004207f55:	48 89 e5             	mov    %rsp,%rbp
  8004207f58:	48 83 ec 0c          	sub    $0xc,%rsp
  8004207f5c:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8004207f60:	89 f0                	mov    %esi,%eax
  8004207f62:	88 45 f4             	mov    %al,-0xc(%rbp)
	for (; *s; s++)
  8004207f65:	eb 17                	jmp    8004207f7e <strchr+0x2a>
		if (*s == c)
  8004207f67:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207f6b:	0f b6 00             	movzbl (%rax),%eax
  8004207f6e:	3a 45 f4             	cmp    -0xc(%rbp),%al
  8004207f71:	75 06                	jne    8004207f79 <strchr+0x25>
			return (char *) s;
  8004207f73:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207f77:	eb 15                	jmp    8004207f8e <strchr+0x3a>
// Return a pointer to the first occurrence of 'c' in 's',
// or a null pointer if the string has no 'c'.
char *
strchr(const char *s, char c)
{
	for (; *s; s++)
  8004207f79:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  8004207f7e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207f82:	0f b6 00             	movzbl (%rax),%eax
  8004207f85:	84 c0                	test   %al,%al
  8004207f87:	75 de                	jne    8004207f67 <strchr+0x13>
		if (*s == c)
			return (char *) s;
	return 0;
  8004207f89:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004207f8e:	c9                   	leaveq 
  8004207f8f:	c3                   	retq   

0000008004207f90 <strfind>:

// Return a pointer to the first occurrence of 'c' in 's',
// or a pointer to the string-ending null character if the string has no 'c'.
char *
strfind(const char *s, char c)
{
  8004207f90:	55                   	push   %rbp
  8004207f91:	48 89 e5             	mov    %rsp,%rbp
  8004207f94:	48 83 ec 0c          	sub    $0xc,%rsp
  8004207f98:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8004207f9c:	89 f0                	mov    %esi,%eax
  8004207f9e:	88 45 f4             	mov    %al,-0xc(%rbp)
	for (; *s; s++)
  8004207fa1:	eb 13                	jmp    8004207fb6 <strfind+0x26>
		if (*s == c)
  8004207fa3:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207fa7:	0f b6 00             	movzbl (%rax),%eax
  8004207faa:	3a 45 f4             	cmp    -0xc(%rbp),%al
  8004207fad:	75 02                	jne    8004207fb1 <strfind+0x21>
			break;
  8004207faf:	eb 10                	jmp    8004207fc1 <strfind+0x31>
// Return a pointer to the first occurrence of 'c' in 's',
// or a pointer to the string-ending null character if the string has no 'c'.
char *
strfind(const char *s, char c)
{
	for (; *s; s++)
  8004207fb1:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  8004207fb6:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207fba:	0f b6 00             	movzbl (%rax),%eax
  8004207fbd:	84 c0                	test   %al,%al
  8004207fbf:	75 e2                	jne    8004207fa3 <strfind+0x13>
		if (*s == c)
			break;
	return (char *) s;
  8004207fc1:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004207fc5:	c9                   	leaveq 
  8004207fc6:	c3                   	retq   

0000008004207fc7 <memset>:

#if ASM
void *
memset(void *v, int c, size_t n)
{
  8004207fc7:	55                   	push   %rbp
  8004207fc8:	48 89 e5             	mov    %rsp,%rbp
  8004207fcb:	48 83 ec 18          	sub    $0x18,%rsp
  8004207fcf:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8004207fd3:	89 75 f4             	mov    %esi,-0xc(%rbp)
  8004207fd6:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	char *p;

	if (n == 0)
  8004207fda:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004207fdf:	75 06                	jne    8004207fe7 <memset+0x20>
		return v;
  8004207fe1:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207fe5:	eb 69                	jmp    8004208050 <memset+0x89>
	if ((int64_t)v%4 == 0 && n%4 == 0) {
  8004207fe7:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004207feb:	83 e0 03             	and    $0x3,%eax
  8004207fee:	48 85 c0             	test   %rax,%rax
  8004207ff1:	75 48                	jne    800420803b <memset+0x74>
  8004207ff3:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004207ff7:	83 e0 03             	and    $0x3,%eax
  8004207ffa:	48 85 c0             	test   %rax,%rax
  8004207ffd:	75 3c                	jne    800420803b <memset+0x74>
		c &= 0xFF;
  8004207fff:	81 65 f4 ff 00 00 00 	andl   $0xff,-0xc(%rbp)
		c = (c<<24)|(c<<16)|(c<<8)|c;
  8004208006:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208009:	c1 e0 18             	shl    $0x18,%eax
  800420800c:	89 c2                	mov    %eax,%edx
  800420800e:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208011:	c1 e0 10             	shl    $0x10,%eax
  8004208014:	09 c2                	or     %eax,%edx
  8004208016:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208019:	c1 e0 08             	shl    $0x8,%eax
  800420801c:	09 d0                	or     %edx,%eax
  800420801e:	09 45 f4             	or     %eax,-0xc(%rbp)
		asm volatile("cld; rep stosl\n"
			     :: "D" (v), "a" (c), "c" (n/4)
  8004208021:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208025:	48 c1 e8 02          	shr    $0x2,%rax
  8004208029:	48 89 c1             	mov    %rax,%rcx
	if (n == 0)
		return v;
	if ((int64_t)v%4 == 0 && n%4 == 0) {
		c &= 0xFF;
		c = (c<<24)|(c<<16)|(c<<8)|c;
		asm volatile("cld; rep stosl\n"
  800420802c:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004208030:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208033:	48 89 d7             	mov    %rdx,%rdi
  8004208036:	fc                   	cld    
  8004208037:	f3 ab                	rep stos %eax,%es:(%rdi)
  8004208039:	eb 11                	jmp    800420804c <memset+0x85>
			     :: "D" (v), "a" (c), "c" (n/4)
			     : "cc", "memory");
	} else
		asm volatile("cld; rep stosb\n"
  800420803b:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420803f:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208042:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8004208046:	48 89 d7             	mov    %rdx,%rdi
  8004208049:	fc                   	cld    
  800420804a:	f3 aa                	rep stos %al,%es:(%rdi)
			     :: "D" (v), "a" (c), "c" (n)
			     : "cc", "memory");
	return v;
  800420804c:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004208050:	c9                   	leaveq 
  8004208051:	c3                   	retq   

0000008004208052 <memmove>:

void *
memmove(void *dst, const void *src, size_t n)
{
  8004208052:	55                   	push   %rbp
  8004208053:	48 89 e5             	mov    %rsp,%rbp
  8004208056:	48 83 ec 28          	sub    $0x28,%rsp
  800420805a:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420805e:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004208062:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	const char *s;
	char *d;

	s = src;
  8004208066:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420806a:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	d = dst;
  800420806e:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208072:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	if (s < d && s + n > d) {
  8004208076:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420807a:	48 3b 45 f0          	cmp    -0x10(%rbp),%rax
  800420807e:	0f 83 88 00 00 00    	jae    800420810c <memmove+0xba>
  8004208084:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208088:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420808c:	48 01 d0             	add    %rdx,%rax
  800420808f:	48 3b 45 f0          	cmp    -0x10(%rbp),%rax
  8004208093:	76 77                	jbe    800420810c <memmove+0xba>
		s += n;
  8004208095:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208099:	48 01 45 f8          	add    %rax,-0x8(%rbp)
		d += n;
  800420809d:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042080a1:	48 01 45 f0          	add    %rax,-0x10(%rbp)
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
  80042080a5:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042080a9:	83 e0 03             	and    $0x3,%eax
  80042080ac:	48 85 c0             	test   %rax,%rax
  80042080af:	75 3b                	jne    80042080ec <memmove+0x9a>
  80042080b1:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042080b5:	83 e0 03             	and    $0x3,%eax
  80042080b8:	48 85 c0             	test   %rax,%rax
  80042080bb:	75 2f                	jne    80042080ec <memmove+0x9a>
  80042080bd:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042080c1:	83 e0 03             	and    $0x3,%eax
  80042080c4:	48 85 c0             	test   %rax,%rax
  80042080c7:	75 23                	jne    80042080ec <memmove+0x9a>
			asm volatile("std; rep movsl\n"
				     :: "D" (d-4), "S" (s-4), "c" (n/4) : "cc", "memory");
  80042080c9:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042080cd:	48 83 e8 04          	sub    $0x4,%rax
  80042080d1:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  80042080d5:	48 83 ea 04          	sub    $0x4,%rdx
  80042080d9:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  80042080dd:	48 c1 e9 02          	shr    $0x2,%rcx
	d = dst;
	if (s < d && s + n > d) {
		s += n;
		d += n;
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
			asm volatile("std; rep movsl\n"
  80042080e1:	48 89 c7             	mov    %rax,%rdi
  80042080e4:	48 89 d6             	mov    %rdx,%rsi
  80042080e7:	fd                   	std    
  80042080e8:	f3 a5                	rep movsl %ds:(%rsi),%es:(%rdi)
  80042080ea:	eb 1d                	jmp    8004208109 <memmove+0xb7>
				     :: "D" (d-4), "S" (s-4), "c" (n/4) : "cc", "memory");
		else
			asm volatile("std; rep movsb\n"
				     :: "D" (d-1), "S" (s-1), "c" (n) : "cc", "memory");
  80042080ec:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042080f0:	48 8d 50 ff          	lea    -0x1(%rax),%rdx
  80042080f4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042080f8:	48 8d 70 ff          	lea    -0x1(%rax),%rsi
		d += n;
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
			asm volatile("std; rep movsl\n"
				     :: "D" (d-4), "S" (s-4), "c" (n/4) : "cc", "memory");
		else
			asm volatile("std; rep movsb\n"
  80042080fc:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208100:	48 89 d7             	mov    %rdx,%rdi
  8004208103:	48 89 c1             	mov    %rax,%rcx
  8004208106:	fd                   	std    
  8004208107:	f3 a4                	rep movsb %ds:(%rsi),%es:(%rdi)
				     :: "D" (d-1), "S" (s-1), "c" (n) : "cc", "memory");
		// Some versions of GCC rely on DF being clear
		asm volatile("cld" ::: "cc");
  8004208109:	fc                   	cld    
  800420810a:	eb 57                	jmp    8004208163 <memmove+0x111>
	} else {
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
  800420810c:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208110:	83 e0 03             	and    $0x3,%eax
  8004208113:	48 85 c0             	test   %rax,%rax
  8004208116:	75 36                	jne    800420814e <memmove+0xfc>
  8004208118:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420811c:	83 e0 03             	and    $0x3,%eax
  800420811f:	48 85 c0             	test   %rax,%rax
  8004208122:	75 2a                	jne    800420814e <memmove+0xfc>
  8004208124:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208128:	83 e0 03             	and    $0x3,%eax
  800420812b:	48 85 c0             	test   %rax,%rax
  800420812e:	75 1e                	jne    800420814e <memmove+0xfc>
			asm volatile("cld; rep movsl\n"
				     :: "D" (d), "S" (s), "c" (n/4) : "cc", "memory");
  8004208130:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208134:	48 c1 e8 02          	shr    $0x2,%rax
  8004208138:	48 89 c1             	mov    %rax,%rcx
				     :: "D" (d-1), "S" (s-1), "c" (n) : "cc", "memory");
		// Some versions of GCC rely on DF being clear
		asm volatile("cld" ::: "cc");
	} else {
		if ((int64_t)s%4 == 0 && (int64_t)d%4 == 0 && n%4 == 0)
			asm volatile("cld; rep movsl\n"
  800420813b:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420813f:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004208143:	48 89 c7             	mov    %rax,%rdi
  8004208146:	48 89 d6             	mov    %rdx,%rsi
  8004208149:	fc                   	cld    
  800420814a:	f3 a5                	rep movsl %ds:(%rsi),%es:(%rdi)
  800420814c:	eb 15                	jmp    8004208163 <memmove+0x111>
				     :: "D" (d), "S" (s), "c" (n/4) : "cc", "memory");
		else
			asm volatile("cld; rep movsb\n"
  800420814e:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208152:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  8004208156:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420815a:	48 89 c7             	mov    %rax,%rdi
  800420815d:	48 89 d6             	mov    %rdx,%rsi
  8004208160:	fc                   	cld    
  8004208161:	f3 a4                	rep movsb %ds:(%rsi),%es:(%rdi)
				     :: "D" (d), "S" (s), "c" (n) : "cc", "memory");
	}
	return dst;
  8004208163:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  8004208167:	c9                   	leaveq 
  8004208168:	c3                   	retq   

0000008004208169 <memcpy>:
}
#endif

void *
memcpy(void *dst, const void *src, size_t n)
{
  8004208169:	55                   	push   %rbp
  800420816a:	48 89 e5             	mov    %rsp,%rbp
  800420816d:	48 83 ec 18          	sub    $0x18,%rsp
  8004208171:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  8004208175:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
  8004208179:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	return memmove(dst, src, n);
  800420817d:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004208181:	48 8b 4d f0          	mov    -0x10(%rbp),%rcx
  8004208185:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208189:	48 89 ce             	mov    %rcx,%rsi
  800420818c:	48 89 c7             	mov    %rax,%rdi
  800420818f:	48 b8 52 80 20 04 80 	movabs $0x8004208052,%rax
  8004208196:	00 00 00 
  8004208199:	ff d0                	callq  *%rax
}
  800420819b:	c9                   	leaveq 
  800420819c:	c3                   	retq   

000000800420819d <memcmp>:

int
memcmp(const void *v1, const void *v2, size_t n)
{
  800420819d:	55                   	push   %rbp
  800420819e:	48 89 e5             	mov    %rsp,%rbp
  80042081a1:	48 83 ec 28          	sub    $0x28,%rsp
  80042081a5:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80042081a9:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  80042081ad:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	const uint8_t *s1 = (const uint8_t *) v1;
  80042081b1:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042081b5:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	const uint8_t *s2 = (const uint8_t *) v2;
  80042081b9:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042081bd:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	while (n-- > 0) {
  80042081c1:	eb 36                	jmp    80042081f9 <memcmp+0x5c>
		if (*s1 != *s2)
  80042081c3:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042081c7:	0f b6 10             	movzbl (%rax),%edx
  80042081ca:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042081ce:	0f b6 00             	movzbl (%rax),%eax
  80042081d1:	38 c2                	cmp    %al,%dl
  80042081d3:	74 1a                	je     80042081ef <memcmp+0x52>
			return (int) *s1 - (int) *s2;
  80042081d5:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042081d9:	0f b6 00             	movzbl (%rax),%eax
  80042081dc:	0f b6 d0             	movzbl %al,%edx
  80042081df:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042081e3:	0f b6 00             	movzbl (%rax),%eax
  80042081e6:	0f b6 c0             	movzbl %al,%eax
  80042081e9:	29 c2                	sub    %eax,%edx
  80042081eb:	89 d0                	mov    %edx,%eax
  80042081ed:	eb 20                	jmp    800420820f <memcmp+0x72>
		s1++, s2++;
  80042081ef:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
  80042081f4:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
memcmp(const void *v1, const void *v2, size_t n)
{
	const uint8_t *s1 = (const uint8_t *) v1;
	const uint8_t *s2 = (const uint8_t *) v2;

	while (n-- > 0) {
  80042081f9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042081fd:	48 8d 50 ff          	lea    -0x1(%rax),%rdx
  8004208201:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  8004208205:	48 85 c0             	test   %rax,%rax
  8004208208:	75 b9                	jne    80042081c3 <memcmp+0x26>
		if (*s1 != *s2)
			return (int) *s1 - (int) *s2;
		s1++, s2++;
	}

	return 0;
  800420820a:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420820f:	c9                   	leaveq 
  8004208210:	c3                   	retq   

0000008004208211 <memfind>:

void *
memfind(const void *s, int c, size_t n)
{
  8004208211:	55                   	push   %rbp
  8004208212:	48 89 e5             	mov    %rsp,%rbp
  8004208215:	48 83 ec 28          	sub    $0x28,%rsp
  8004208219:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420821d:	89 75 e4             	mov    %esi,-0x1c(%rbp)
  8004208220:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	const void *ends = (const char *) s + n;
  8004208224:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208228:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420822c:	48 01 d0             	add    %rdx,%rax
  800420822f:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	for (; s < ends; s++)
  8004208233:	eb 15                	jmp    800420824a <memfind+0x39>
		if (*(const unsigned char *) s == (unsigned char) c)
  8004208235:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208239:	0f b6 10             	movzbl (%rax),%edx
  800420823c:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  800420823f:	38 c2                	cmp    %al,%dl
  8004208241:	75 02                	jne    8004208245 <memfind+0x34>
			break;
  8004208243:	eb 0f                	jmp    8004208254 <memfind+0x43>

void *
memfind(const void *s, int c, size_t n)
{
	const void *ends = (const char *) s + n;
	for (; s < ends; s++)
  8004208245:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
  800420824a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420824e:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  8004208252:	72 e1                	jb     8004208235 <memfind+0x24>
		if (*(const unsigned char *) s == (unsigned char) c)
			break;
	return (void *) s;
  8004208254:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
}
  8004208258:	c9                   	leaveq 
  8004208259:	c3                   	retq   

000000800420825a <strtol>:

long
strtol(const char *s, char **endptr, int base)
{
  800420825a:	55                   	push   %rbp
  800420825b:	48 89 e5             	mov    %rsp,%rbp
  800420825e:	48 83 ec 34          	sub    $0x34,%rsp
  8004208262:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  8004208266:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
  800420826a:	89 55 cc             	mov    %edx,-0x34(%rbp)
	int neg = 0;
  800420826d:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
	long val = 0;
  8004208274:	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
  800420827b:	00 

	// gobble initial whitespace
	while (*s == ' ' || *s == '\t')
  800420827c:	eb 05                	jmp    8004208283 <strtol+0x29>
		s++;
  800420827e:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
{
	int neg = 0;
	long val = 0;

	// gobble initial whitespace
	while (*s == ' ' || *s == '\t')
  8004208283:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208287:	0f b6 00             	movzbl (%rax),%eax
  800420828a:	3c 20                	cmp    $0x20,%al
  800420828c:	74 f0                	je     800420827e <strtol+0x24>
  800420828e:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208292:	0f b6 00             	movzbl (%rax),%eax
  8004208295:	3c 09                	cmp    $0x9,%al
  8004208297:	74 e5                	je     800420827e <strtol+0x24>
		s++;

	// plus/minus sign
	if (*s == '+')
  8004208299:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420829d:	0f b6 00             	movzbl (%rax),%eax
  80042082a0:	3c 2b                	cmp    $0x2b,%al
  80042082a2:	75 07                	jne    80042082ab <strtol+0x51>
		s++;
  80042082a4:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  80042082a9:	eb 17                	jmp    80042082c2 <strtol+0x68>
	else if (*s == '-')
  80042082ab:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042082af:	0f b6 00             	movzbl (%rax),%eax
  80042082b2:	3c 2d                	cmp    $0x2d,%al
  80042082b4:	75 0c                	jne    80042082c2 <strtol+0x68>
		s++, neg = 1;
  80042082b6:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  80042082bb:	c7 45 fc 01 00 00 00 	movl   $0x1,-0x4(%rbp)

	// hex or octal base prefix
	if ((base == 0 || base == 16) && (s[0] == '0' && s[1] == 'x'))
  80042082c2:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  80042082c6:	74 06                	je     80042082ce <strtol+0x74>
  80042082c8:	83 7d cc 10          	cmpl   $0x10,-0x34(%rbp)
  80042082cc:	75 28                	jne    80042082f6 <strtol+0x9c>
  80042082ce:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042082d2:	0f b6 00             	movzbl (%rax),%eax
  80042082d5:	3c 30                	cmp    $0x30,%al
  80042082d7:	75 1d                	jne    80042082f6 <strtol+0x9c>
  80042082d9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042082dd:	48 83 c0 01          	add    $0x1,%rax
  80042082e1:	0f b6 00             	movzbl (%rax),%eax
  80042082e4:	3c 78                	cmp    $0x78,%al
  80042082e6:	75 0e                	jne    80042082f6 <strtol+0x9c>
		s += 2, base = 16;
  80042082e8:	48 83 45 d8 02       	addq   $0x2,-0x28(%rbp)
  80042082ed:	c7 45 cc 10 00 00 00 	movl   $0x10,-0x34(%rbp)
  80042082f4:	eb 2c                	jmp    8004208322 <strtol+0xc8>
	else if (base == 0 && s[0] == '0')
  80042082f6:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  80042082fa:	75 19                	jne    8004208315 <strtol+0xbb>
  80042082fc:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208300:	0f b6 00             	movzbl (%rax),%eax
  8004208303:	3c 30                	cmp    $0x30,%al
  8004208305:	75 0e                	jne    8004208315 <strtol+0xbb>
		s++, base = 8;
  8004208307:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  800420830c:	c7 45 cc 08 00 00 00 	movl   $0x8,-0x34(%rbp)
  8004208313:	eb 0d                	jmp    8004208322 <strtol+0xc8>
	else if (base == 0)
  8004208315:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  8004208319:	75 07                	jne    8004208322 <strtol+0xc8>
		base = 10;
  800420831b:	c7 45 cc 0a 00 00 00 	movl   $0xa,-0x34(%rbp)

	// digits
	while (1) {
		int dig;

		if (*s >= '0' && *s <= '9')
  8004208322:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208326:	0f b6 00             	movzbl (%rax),%eax
  8004208329:	3c 2f                	cmp    $0x2f,%al
  800420832b:	7e 1d                	jle    800420834a <strtol+0xf0>
  800420832d:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208331:	0f b6 00             	movzbl (%rax),%eax
  8004208334:	3c 39                	cmp    $0x39,%al
  8004208336:	7f 12                	jg     800420834a <strtol+0xf0>
			dig = *s - '0';
  8004208338:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420833c:	0f b6 00             	movzbl (%rax),%eax
  800420833f:	0f be c0             	movsbl %al,%eax
  8004208342:	83 e8 30             	sub    $0x30,%eax
  8004208345:	89 45 ec             	mov    %eax,-0x14(%rbp)
  8004208348:	eb 4e                	jmp    8004208398 <strtol+0x13e>
		else if (*s >= 'a' && *s <= 'z')
  800420834a:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420834e:	0f b6 00             	movzbl (%rax),%eax
  8004208351:	3c 60                	cmp    $0x60,%al
  8004208353:	7e 1d                	jle    8004208372 <strtol+0x118>
  8004208355:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208359:	0f b6 00             	movzbl (%rax),%eax
  800420835c:	3c 7a                	cmp    $0x7a,%al
  800420835e:	7f 12                	jg     8004208372 <strtol+0x118>
			dig = *s - 'a' + 10;
  8004208360:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208364:	0f b6 00             	movzbl (%rax),%eax
  8004208367:	0f be c0             	movsbl %al,%eax
  800420836a:	83 e8 57             	sub    $0x57,%eax
  800420836d:	89 45 ec             	mov    %eax,-0x14(%rbp)
  8004208370:	eb 26                	jmp    8004208398 <strtol+0x13e>
		else if (*s >= 'A' && *s <= 'Z')
  8004208372:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208376:	0f b6 00             	movzbl (%rax),%eax
  8004208379:	3c 40                	cmp    $0x40,%al
  800420837b:	7e 48                	jle    80042083c5 <strtol+0x16b>
  800420837d:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208381:	0f b6 00             	movzbl (%rax),%eax
  8004208384:	3c 5a                	cmp    $0x5a,%al
  8004208386:	7f 3d                	jg     80042083c5 <strtol+0x16b>
			dig = *s - 'A' + 10;
  8004208388:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420838c:	0f b6 00             	movzbl (%rax),%eax
  800420838f:	0f be c0             	movsbl %al,%eax
  8004208392:	83 e8 37             	sub    $0x37,%eax
  8004208395:	89 45 ec             	mov    %eax,-0x14(%rbp)
		else
			break;
		if (dig >= base)
  8004208398:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420839b:	3b 45 cc             	cmp    -0x34(%rbp),%eax
  800420839e:	7c 02                	jl     80042083a2 <strtol+0x148>
			break;
  80042083a0:	eb 23                	jmp    80042083c5 <strtol+0x16b>
		s++, val = (val * base) + dig;
  80042083a2:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
  80042083a7:	8b 45 cc             	mov    -0x34(%rbp),%eax
  80042083aa:	48 98                	cltq   
  80042083ac:	48 0f af 45 f0       	imul   -0x10(%rbp),%rax
  80042083b1:	48 89 c2             	mov    %rax,%rdx
  80042083b4:	8b 45 ec             	mov    -0x14(%rbp),%eax
  80042083b7:	48 98                	cltq   
  80042083b9:	48 01 d0             	add    %rdx,%rax
  80042083bc:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
		// we don't properly detect overflow!
	}
  80042083c0:	e9 5d ff ff ff       	jmpq   8004208322 <strtol+0xc8>

	if (endptr)
  80042083c5:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  80042083ca:	74 0b                	je     80042083d7 <strtol+0x17d>
		*endptr = (char *) s;
  80042083cc:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80042083d0:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  80042083d4:	48 89 10             	mov    %rdx,(%rax)
	return (neg ? -val : val);
  80042083d7:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  80042083db:	74 09                	je     80042083e6 <strtol+0x18c>
  80042083dd:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042083e1:	48 f7 d8             	neg    %rax
  80042083e4:	eb 04                	jmp    80042083ea <strtol+0x190>
  80042083e6:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
}
  80042083ea:	c9                   	leaveq 
  80042083eb:	c3                   	retq   

00000080042083ec <strstr>:

char * strstr(const char *in, const char *str)
{
  80042083ec:	55                   	push   %rbp
  80042083ed:	48 89 e5             	mov    %rsp,%rbp
  80042083f0:	48 83 ec 30          	sub    $0x30,%rsp
  80042083f4:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  80042083f8:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
	char c;
	size_t len;

	c = *str++;
  80042083fc:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004208400:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208404:	48 89 55 d0          	mov    %rdx,-0x30(%rbp)
  8004208408:	0f b6 00             	movzbl (%rax),%eax
  800420840b:	88 45 ff             	mov    %al,-0x1(%rbp)
	if (!c)
  800420840e:	80 7d ff 00          	cmpb   $0x0,-0x1(%rbp)
  8004208412:	75 06                	jne    800420841a <strstr+0x2e>
		return (char *) in;	// Trivial empty string case
  8004208414:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208418:	eb 6b                	jmp    8004208485 <strstr+0x99>

	len = strlen(str);
  800420841a:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420841e:	48 89 c7             	mov    %rax,%rdi
  8004208421:	48 b8 c2 7c 20 04 80 	movabs $0x8004207cc2,%rax
  8004208428:	00 00 00 
  800420842b:	ff d0                	callq  *%rax
  800420842d:	48 98                	cltq   
  800420842f:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	do {
		char sc;

		do {
			sc = *in++;
  8004208433:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208437:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420843b:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  800420843f:	0f b6 00             	movzbl (%rax),%eax
  8004208442:	88 45 ef             	mov    %al,-0x11(%rbp)
			if (!sc)
  8004208445:	80 7d ef 00          	cmpb   $0x0,-0x11(%rbp)
  8004208449:	75 07                	jne    8004208452 <strstr+0x66>
				return (char *) 0;
  800420844b:	b8 00 00 00 00       	mov    $0x0,%eax
  8004208450:	eb 33                	jmp    8004208485 <strstr+0x99>
		} while (sc != c);
  8004208452:	0f b6 45 ef          	movzbl -0x11(%rbp),%eax
  8004208456:	3a 45 ff             	cmp    -0x1(%rbp),%al
  8004208459:	75 d8                	jne    8004208433 <strstr+0x47>
	} while (strncmp(in, str, len) != 0);
  800420845b:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800420845f:	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
  8004208463:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208467:	48 89 ce             	mov    %rcx,%rsi
  800420846a:	48 89 c7             	mov    %rax,%rdi
  800420846d:	48 b8 e3 7e 20 04 80 	movabs $0x8004207ee3,%rax
  8004208474:	00 00 00 
  8004208477:	ff d0                	callq  *%rax
  8004208479:	85 c0                	test   %eax,%eax
  800420847b:	75 b6                	jne    8004208433 <strstr+0x47>

	return (char *) (in - 1);
  800420847d:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208481:	48 83 e8 01          	sub    $0x1,%rax
}
  8004208485:	c9                   	leaveq 
  8004208486:	c3                   	retq   

0000008004208487 <_dwarf_read_lsb>:
Dwarf_Section *
_dwarf_find_section(const char *name);

uint64_t
_dwarf_read_lsb(uint8_t *data, uint64_t *offsetp, int bytes_to_read)
{
  8004208487:	55                   	push   %rbp
  8004208488:	48 89 e5             	mov    %rsp,%rbp
  800420848b:	48 83 ec 24          	sub    $0x24,%rsp
  800420848f:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004208493:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004208497:	89 55 dc             	mov    %edx,-0x24(%rbp)
	uint64_t ret;
	uint8_t *src;

	src = data + *offsetp;
  800420849a:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420849e:	48 8b 10             	mov    (%rax),%rdx
  80042084a1:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042084a5:	48 01 d0             	add    %rdx,%rax
  80042084a8:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	ret = 0;
  80042084ac:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  80042084b3:	00 
	switch (bytes_to_read) {
  80042084b4:	8b 45 dc             	mov    -0x24(%rbp),%eax
  80042084b7:	83 f8 02             	cmp    $0x2,%eax
  80042084ba:	0f 84 ab 00 00 00    	je     800420856b <_dwarf_read_lsb+0xe4>
  80042084c0:	83 f8 02             	cmp    $0x2,%eax
  80042084c3:	7f 0e                	jg     80042084d3 <_dwarf_read_lsb+0x4c>
  80042084c5:	83 f8 01             	cmp    $0x1,%eax
  80042084c8:	0f 84 b3 00 00 00    	je     8004208581 <_dwarf_read_lsb+0xfa>
  80042084ce:	e9 d9 00 00 00       	jmpq   80042085ac <_dwarf_read_lsb+0x125>
  80042084d3:	83 f8 04             	cmp    $0x4,%eax
  80042084d6:	74 65                	je     800420853d <_dwarf_read_lsb+0xb6>
  80042084d8:	83 f8 08             	cmp    $0x8,%eax
  80042084db:	0f 85 cb 00 00 00    	jne    80042085ac <_dwarf_read_lsb+0x125>
	case 8:
		ret |= ((uint64_t) src[4]) << 32 | ((uint64_t) src[5]) << 40;
  80042084e1:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042084e5:	48 83 c0 04          	add    $0x4,%rax
  80042084e9:	0f b6 00             	movzbl (%rax),%eax
  80042084ec:	0f b6 c0             	movzbl %al,%eax
  80042084ef:	48 c1 e0 20          	shl    $0x20,%rax
  80042084f3:	48 89 c2             	mov    %rax,%rdx
  80042084f6:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042084fa:	48 83 c0 05          	add    $0x5,%rax
  80042084fe:	0f b6 00             	movzbl (%rax),%eax
  8004208501:	0f b6 c0             	movzbl %al,%eax
  8004208504:	48 c1 e0 28          	shl    $0x28,%rax
  8004208508:	48 09 d0             	or     %rdx,%rax
  800420850b:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[6]) << 48 | ((uint64_t) src[7]) << 56;
  800420850f:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208513:	48 83 c0 06          	add    $0x6,%rax
  8004208517:	0f b6 00             	movzbl (%rax),%eax
  800420851a:	0f b6 c0             	movzbl %al,%eax
  800420851d:	48 c1 e0 30          	shl    $0x30,%rax
  8004208521:	48 89 c2             	mov    %rax,%rdx
  8004208524:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208528:	48 83 c0 07          	add    $0x7,%rax
  800420852c:	0f b6 00             	movzbl (%rax),%eax
  800420852f:	0f b6 c0             	movzbl %al,%eax
  8004208532:	48 c1 e0 38          	shl    $0x38,%rax
  8004208536:	48 09 d0             	or     %rdx,%rax
  8004208539:	48 09 45 f8          	or     %rax,-0x8(%rbp)
	case 4:
		ret |= ((uint64_t) src[2]) << 16 | ((uint64_t) src[3]) << 24;
  800420853d:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208541:	48 83 c0 02          	add    $0x2,%rax
  8004208545:	0f b6 00             	movzbl (%rax),%eax
  8004208548:	0f b6 c0             	movzbl %al,%eax
  800420854b:	48 c1 e0 10          	shl    $0x10,%rax
  800420854f:	48 89 c2             	mov    %rax,%rdx
  8004208552:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208556:	48 83 c0 03          	add    $0x3,%rax
  800420855a:	0f b6 00             	movzbl (%rax),%eax
  800420855d:	0f b6 c0             	movzbl %al,%eax
  8004208560:	48 c1 e0 18          	shl    $0x18,%rax
  8004208564:	48 09 d0             	or     %rdx,%rax
  8004208567:	48 09 45 f8          	or     %rax,-0x8(%rbp)
	case 2:
		ret |= ((uint64_t) src[1]) << 8;
  800420856b:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420856f:	48 83 c0 01          	add    $0x1,%rax
  8004208573:	0f b6 00             	movzbl (%rax),%eax
  8004208576:	0f b6 c0             	movzbl %al,%eax
  8004208579:	48 c1 e0 08          	shl    $0x8,%rax
  800420857d:	48 09 45 f8          	or     %rax,-0x8(%rbp)
	case 1:
		ret |= src[0];
  8004208581:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208585:	0f b6 00             	movzbl (%rax),%eax
  8004208588:	0f b6 c0             	movzbl %al,%eax
  800420858b:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		break;
  800420858f:	90                   	nop
	default:
		return (0);
	}

	*offsetp += bytes_to_read;
  8004208590:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208594:	48 8b 10             	mov    (%rax),%rdx
  8004208597:	8b 45 dc             	mov    -0x24(%rbp),%eax
  800420859a:	48 98                	cltq   
  800420859c:	48 01 c2             	add    %rax,%rdx
  800420859f:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042085a3:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  80042085a6:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042085aa:	eb 05                	jmp    80042085b1 <_dwarf_read_lsb+0x12a>
		ret |= ((uint64_t) src[1]) << 8;
	case 1:
		ret |= src[0];
		break;
	default:
		return (0);
  80042085ac:	b8 00 00 00 00       	mov    $0x0,%eax
	}

	*offsetp += bytes_to_read;

	return (ret);
}
  80042085b1:	c9                   	leaveq 
  80042085b2:	c3                   	retq   

00000080042085b3 <_dwarf_decode_lsb>:

uint64_t
_dwarf_decode_lsb(uint8_t **data, int bytes_to_read)
{
  80042085b3:	55                   	push   %rbp
  80042085b4:	48 89 e5             	mov    %rsp,%rbp
  80042085b7:	48 83 ec 1c          	sub    $0x1c,%rsp
  80042085bb:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80042085bf:	89 75 e4             	mov    %esi,-0x1c(%rbp)
	uint64_t ret;
	uint8_t *src;

	src = *data;
  80042085c2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042085c6:	48 8b 00             	mov    (%rax),%rax
  80042085c9:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	ret = 0;
  80042085cd:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  80042085d4:	00 
	switch (bytes_to_read) {
  80042085d5:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  80042085d8:	83 f8 02             	cmp    $0x2,%eax
  80042085db:	0f 84 ab 00 00 00    	je     800420868c <_dwarf_decode_lsb+0xd9>
  80042085e1:	83 f8 02             	cmp    $0x2,%eax
  80042085e4:	7f 0e                	jg     80042085f4 <_dwarf_decode_lsb+0x41>
  80042085e6:	83 f8 01             	cmp    $0x1,%eax
  80042085e9:	0f 84 b3 00 00 00    	je     80042086a2 <_dwarf_decode_lsb+0xef>
  80042085ef:	e9 d9 00 00 00       	jmpq   80042086cd <_dwarf_decode_lsb+0x11a>
  80042085f4:	83 f8 04             	cmp    $0x4,%eax
  80042085f7:	74 65                	je     800420865e <_dwarf_decode_lsb+0xab>
  80042085f9:	83 f8 08             	cmp    $0x8,%eax
  80042085fc:	0f 85 cb 00 00 00    	jne    80042086cd <_dwarf_decode_lsb+0x11a>
	case 8:
		ret |= ((uint64_t) src[4]) << 32 | ((uint64_t) src[5]) << 40;
  8004208602:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208606:	48 83 c0 04          	add    $0x4,%rax
  800420860a:	0f b6 00             	movzbl (%rax),%eax
  800420860d:	0f b6 c0             	movzbl %al,%eax
  8004208610:	48 c1 e0 20          	shl    $0x20,%rax
  8004208614:	48 89 c2             	mov    %rax,%rdx
  8004208617:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420861b:	48 83 c0 05          	add    $0x5,%rax
  800420861f:	0f b6 00             	movzbl (%rax),%eax
  8004208622:	0f b6 c0             	movzbl %al,%eax
  8004208625:	48 c1 e0 28          	shl    $0x28,%rax
  8004208629:	48 09 d0             	or     %rdx,%rax
  800420862c:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[6]) << 48 | ((uint64_t) src[7]) << 56;
  8004208630:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208634:	48 83 c0 06          	add    $0x6,%rax
  8004208638:	0f b6 00             	movzbl (%rax),%eax
  800420863b:	0f b6 c0             	movzbl %al,%eax
  800420863e:	48 c1 e0 30          	shl    $0x30,%rax
  8004208642:	48 89 c2             	mov    %rax,%rdx
  8004208645:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208649:	48 83 c0 07          	add    $0x7,%rax
  800420864d:	0f b6 00             	movzbl (%rax),%eax
  8004208650:	0f b6 c0             	movzbl %al,%eax
  8004208653:	48 c1 e0 38          	shl    $0x38,%rax
  8004208657:	48 09 d0             	or     %rdx,%rax
  800420865a:	48 09 45 f8          	or     %rax,-0x8(%rbp)
	case 4:
		ret |= ((uint64_t) src[2]) << 16 | ((uint64_t) src[3]) << 24;
  800420865e:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208662:	48 83 c0 02          	add    $0x2,%rax
  8004208666:	0f b6 00             	movzbl (%rax),%eax
  8004208669:	0f b6 c0             	movzbl %al,%eax
  800420866c:	48 c1 e0 10          	shl    $0x10,%rax
  8004208670:	48 89 c2             	mov    %rax,%rdx
  8004208673:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208677:	48 83 c0 03          	add    $0x3,%rax
  800420867b:	0f b6 00             	movzbl (%rax),%eax
  800420867e:	0f b6 c0             	movzbl %al,%eax
  8004208681:	48 c1 e0 18          	shl    $0x18,%rax
  8004208685:	48 09 d0             	or     %rdx,%rax
  8004208688:	48 09 45 f8          	or     %rax,-0x8(%rbp)
	case 2:
		ret |= ((uint64_t) src[1]) << 8;
  800420868c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208690:	48 83 c0 01          	add    $0x1,%rax
  8004208694:	0f b6 00             	movzbl (%rax),%eax
  8004208697:	0f b6 c0             	movzbl %al,%eax
  800420869a:	48 c1 e0 08          	shl    $0x8,%rax
  800420869e:	48 09 45 f8          	or     %rax,-0x8(%rbp)
	case 1:
		ret |= src[0];
  80042086a2:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042086a6:	0f b6 00             	movzbl (%rax),%eax
  80042086a9:	0f b6 c0             	movzbl %al,%eax
  80042086ac:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		break;
  80042086b0:	90                   	nop
	default:
		return (0);
	}

	*data += bytes_to_read;
  80042086b1:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042086b5:	48 8b 10             	mov    (%rax),%rdx
  80042086b8:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  80042086bb:	48 98                	cltq   
  80042086bd:	48 01 c2             	add    %rax,%rdx
  80042086c0:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042086c4:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  80042086c7:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  80042086cb:	eb 05                	jmp    80042086d2 <_dwarf_decode_lsb+0x11f>
		ret |= ((uint64_t) src[1]) << 8;
	case 1:
		ret |= src[0];
		break;
	default:
		return (0);
  80042086cd:	b8 00 00 00 00       	mov    $0x0,%eax
	}

	*data += bytes_to_read;

	return (ret);
}
  80042086d2:	c9                   	leaveq 
  80042086d3:	c3                   	retq   

00000080042086d4 <_dwarf_read_msb>:

uint64_t
_dwarf_read_msb(uint8_t *data, uint64_t *offsetp, int bytes_to_read)
{
  80042086d4:	55                   	push   %rbp
  80042086d5:	48 89 e5             	mov    %rsp,%rbp
  80042086d8:	48 83 ec 24          	sub    $0x24,%rsp
  80042086dc:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  80042086e0:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  80042086e4:	89 55 dc             	mov    %edx,-0x24(%rbp)
	uint64_t ret;
	uint8_t *src;

	src = data + *offsetp;
  80042086e7:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  80042086eb:	48 8b 10             	mov    (%rax),%rdx
  80042086ee:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042086f2:	48 01 d0             	add    %rdx,%rax
  80042086f5:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	switch (bytes_to_read) {
  80042086f9:	8b 45 dc             	mov    -0x24(%rbp),%eax
  80042086fc:	83 f8 02             	cmp    $0x2,%eax
  80042086ff:	74 35                	je     8004208736 <_dwarf_read_msb+0x62>
  8004208701:	83 f8 02             	cmp    $0x2,%eax
  8004208704:	7f 0a                	jg     8004208710 <_dwarf_read_msb+0x3c>
  8004208706:	83 f8 01             	cmp    $0x1,%eax
  8004208709:	74 18                	je     8004208723 <_dwarf_read_msb+0x4f>
  800420870b:	e9 53 01 00 00       	jmpq   8004208863 <_dwarf_read_msb+0x18f>
  8004208710:	83 f8 04             	cmp    $0x4,%eax
  8004208713:	74 49                	je     800420875e <_dwarf_read_msb+0x8a>
  8004208715:	83 f8 08             	cmp    $0x8,%eax
  8004208718:	0f 84 96 00 00 00    	je     80042087b4 <_dwarf_read_msb+0xe0>
  800420871e:	e9 40 01 00 00       	jmpq   8004208863 <_dwarf_read_msb+0x18f>
	case 1:
		ret = src[0];
  8004208723:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208727:	0f b6 00             	movzbl (%rax),%eax
  800420872a:	0f b6 c0             	movzbl %al,%eax
  800420872d:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		break;
  8004208731:	e9 34 01 00 00       	jmpq   800420886a <_dwarf_read_msb+0x196>
	case 2:
		ret = src[1] | ((uint64_t) src[0]) << 8;
  8004208736:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420873a:	48 83 c0 01          	add    $0x1,%rax
  800420873e:	0f b6 00             	movzbl (%rax),%eax
  8004208741:	0f b6 d0             	movzbl %al,%edx
  8004208744:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208748:	0f b6 00             	movzbl (%rax),%eax
  800420874b:	0f b6 c0             	movzbl %al,%eax
  800420874e:	48 c1 e0 08          	shl    $0x8,%rax
  8004208752:	48 09 d0             	or     %rdx,%rax
  8004208755:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		break;
  8004208759:	e9 0c 01 00 00       	jmpq   800420886a <_dwarf_read_msb+0x196>
	case 4:
		ret = src[3] | ((uint64_t) src[2]) << 8;
  800420875e:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208762:	48 83 c0 03          	add    $0x3,%rax
  8004208766:	0f b6 00             	movzbl (%rax),%eax
  8004208769:	0f b6 c0             	movzbl %al,%eax
  800420876c:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004208770:	48 83 c2 02          	add    $0x2,%rdx
  8004208774:	0f b6 12             	movzbl (%rdx),%edx
  8004208777:	0f b6 d2             	movzbl %dl,%edx
  800420877a:	48 c1 e2 08          	shl    $0x8,%rdx
  800420877e:	48 09 d0             	or     %rdx,%rax
  8004208781:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[1]) << 16 | ((uint64_t) src[0]) << 24;
  8004208785:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208789:	48 83 c0 01          	add    $0x1,%rax
  800420878d:	0f b6 00             	movzbl (%rax),%eax
  8004208790:	0f b6 c0             	movzbl %al,%eax
  8004208793:	48 c1 e0 10          	shl    $0x10,%rax
  8004208797:	48 89 c2             	mov    %rax,%rdx
  800420879a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420879e:	0f b6 00             	movzbl (%rax),%eax
  80042087a1:	0f b6 c0             	movzbl %al,%eax
  80042087a4:	48 c1 e0 18          	shl    $0x18,%rax
  80042087a8:	48 09 d0             	or     %rdx,%rax
  80042087ab:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		break;
  80042087af:	e9 b6 00 00 00       	jmpq   800420886a <_dwarf_read_msb+0x196>
	case 8:
		ret = src[7] | ((uint64_t) src[6]) << 8;
  80042087b4:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042087b8:	48 83 c0 07          	add    $0x7,%rax
  80042087bc:	0f b6 00             	movzbl (%rax),%eax
  80042087bf:	0f b6 c0             	movzbl %al,%eax
  80042087c2:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  80042087c6:	48 83 c2 06          	add    $0x6,%rdx
  80042087ca:	0f b6 12             	movzbl (%rdx),%edx
  80042087cd:	0f b6 d2             	movzbl %dl,%edx
  80042087d0:	48 c1 e2 08          	shl    $0x8,%rdx
  80042087d4:	48 09 d0             	or     %rdx,%rax
  80042087d7:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[5]) << 16 | ((uint64_t) src[4]) << 24;
  80042087db:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042087df:	48 83 c0 05          	add    $0x5,%rax
  80042087e3:	0f b6 00             	movzbl (%rax),%eax
  80042087e6:	0f b6 c0             	movzbl %al,%eax
  80042087e9:	48 c1 e0 10          	shl    $0x10,%rax
  80042087ed:	48 89 c2             	mov    %rax,%rdx
  80042087f0:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042087f4:	48 83 c0 04          	add    $0x4,%rax
  80042087f8:	0f b6 00             	movzbl (%rax),%eax
  80042087fb:	0f b6 c0             	movzbl %al,%eax
  80042087fe:	48 c1 e0 18          	shl    $0x18,%rax
  8004208802:	48 09 d0             	or     %rdx,%rax
  8004208805:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[3]) << 32 | ((uint64_t) src[2]) << 40;
  8004208809:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420880d:	48 83 c0 03          	add    $0x3,%rax
  8004208811:	0f b6 00             	movzbl (%rax),%eax
  8004208814:	0f b6 c0             	movzbl %al,%eax
  8004208817:	48 c1 e0 20          	shl    $0x20,%rax
  800420881b:	48 89 c2             	mov    %rax,%rdx
  800420881e:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208822:	48 83 c0 02          	add    $0x2,%rax
  8004208826:	0f b6 00             	movzbl (%rax),%eax
  8004208829:	0f b6 c0             	movzbl %al,%eax
  800420882c:	48 c1 e0 28          	shl    $0x28,%rax
  8004208830:	48 09 d0             	or     %rdx,%rax
  8004208833:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[1]) << 48 | ((uint64_t) src[0]) << 56;
  8004208837:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420883b:	48 83 c0 01          	add    $0x1,%rax
  800420883f:	0f b6 00             	movzbl (%rax),%eax
  8004208842:	0f b6 c0             	movzbl %al,%eax
  8004208845:	48 c1 e0 30          	shl    $0x30,%rax
  8004208849:	48 89 c2             	mov    %rax,%rdx
  800420884c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208850:	0f b6 00             	movzbl (%rax),%eax
  8004208853:	0f b6 c0             	movzbl %al,%eax
  8004208856:	48 c1 e0 38          	shl    $0x38,%rax
  800420885a:	48 09 d0             	or     %rdx,%rax
  800420885d:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		break;
  8004208861:	eb 07                	jmp    800420886a <_dwarf_read_msb+0x196>
	default:
		return (0);
  8004208863:	b8 00 00 00 00       	mov    $0x0,%eax
  8004208868:	eb 1a                	jmp    8004208884 <_dwarf_read_msb+0x1b0>
	}

	*offsetp += bytes_to_read;
  800420886a:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420886e:	48 8b 10             	mov    (%rax),%rdx
  8004208871:	8b 45 dc             	mov    -0x24(%rbp),%eax
  8004208874:	48 98                	cltq   
  8004208876:	48 01 c2             	add    %rax,%rdx
  8004208879:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420887d:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  8004208880:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004208884:	c9                   	leaveq 
  8004208885:	c3                   	retq   

0000008004208886 <_dwarf_decode_msb>:

uint64_t
_dwarf_decode_msb(uint8_t **data, int bytes_to_read)
{
  8004208886:	55                   	push   %rbp
  8004208887:	48 89 e5             	mov    %rsp,%rbp
  800420888a:	48 83 ec 1c          	sub    $0x1c,%rsp
  800420888e:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004208892:	89 75 e4             	mov    %esi,-0x1c(%rbp)
	uint64_t ret;
	uint8_t *src;

	src = *data;
  8004208895:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208899:	48 8b 00             	mov    (%rax),%rax
  800420889c:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	ret = 0;
  80042088a0:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  80042088a7:	00 
	switch (bytes_to_read) {
  80042088a8:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  80042088ab:	83 f8 02             	cmp    $0x2,%eax
  80042088ae:	74 35                	je     80042088e5 <_dwarf_decode_msb+0x5f>
  80042088b0:	83 f8 02             	cmp    $0x2,%eax
  80042088b3:	7f 0a                	jg     80042088bf <_dwarf_decode_msb+0x39>
  80042088b5:	83 f8 01             	cmp    $0x1,%eax
  80042088b8:	74 18                	je     80042088d2 <_dwarf_decode_msb+0x4c>
  80042088ba:	e9 53 01 00 00       	jmpq   8004208a12 <_dwarf_decode_msb+0x18c>
  80042088bf:	83 f8 04             	cmp    $0x4,%eax
  80042088c2:	74 49                	je     800420890d <_dwarf_decode_msb+0x87>
  80042088c4:	83 f8 08             	cmp    $0x8,%eax
  80042088c7:	0f 84 96 00 00 00    	je     8004208963 <_dwarf_decode_msb+0xdd>
  80042088cd:	e9 40 01 00 00       	jmpq   8004208a12 <_dwarf_decode_msb+0x18c>
	case 1:
		ret = src[0];
  80042088d2:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042088d6:	0f b6 00             	movzbl (%rax),%eax
  80042088d9:	0f b6 c0             	movzbl %al,%eax
  80042088dc:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		break;
  80042088e0:	e9 34 01 00 00       	jmpq   8004208a19 <_dwarf_decode_msb+0x193>
	case 2:
		ret = src[1] | ((uint64_t) src[0]) << 8;
  80042088e5:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042088e9:	48 83 c0 01          	add    $0x1,%rax
  80042088ed:	0f b6 00             	movzbl (%rax),%eax
  80042088f0:	0f b6 d0             	movzbl %al,%edx
  80042088f3:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042088f7:	0f b6 00             	movzbl (%rax),%eax
  80042088fa:	0f b6 c0             	movzbl %al,%eax
  80042088fd:	48 c1 e0 08          	shl    $0x8,%rax
  8004208901:	48 09 d0             	or     %rdx,%rax
  8004208904:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		break;
  8004208908:	e9 0c 01 00 00       	jmpq   8004208a19 <_dwarf_decode_msb+0x193>
	case 4:
		ret = src[3] | ((uint64_t) src[2]) << 8;
  800420890d:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208911:	48 83 c0 03          	add    $0x3,%rax
  8004208915:	0f b6 00             	movzbl (%rax),%eax
  8004208918:	0f b6 c0             	movzbl %al,%eax
  800420891b:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800420891f:	48 83 c2 02          	add    $0x2,%rdx
  8004208923:	0f b6 12             	movzbl (%rdx),%edx
  8004208926:	0f b6 d2             	movzbl %dl,%edx
  8004208929:	48 c1 e2 08          	shl    $0x8,%rdx
  800420892d:	48 09 d0             	or     %rdx,%rax
  8004208930:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[1]) << 16 | ((uint64_t) src[0]) << 24;
  8004208934:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208938:	48 83 c0 01          	add    $0x1,%rax
  800420893c:	0f b6 00             	movzbl (%rax),%eax
  800420893f:	0f b6 c0             	movzbl %al,%eax
  8004208942:	48 c1 e0 10          	shl    $0x10,%rax
  8004208946:	48 89 c2             	mov    %rax,%rdx
  8004208949:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420894d:	0f b6 00             	movzbl (%rax),%eax
  8004208950:	0f b6 c0             	movzbl %al,%eax
  8004208953:	48 c1 e0 18          	shl    $0x18,%rax
  8004208957:	48 09 d0             	or     %rdx,%rax
  800420895a:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		break;
  800420895e:	e9 b6 00 00 00       	jmpq   8004208a19 <_dwarf_decode_msb+0x193>
	case 8:
		ret = src[7] | ((uint64_t) src[6]) << 8;
  8004208963:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208967:	48 83 c0 07          	add    $0x7,%rax
  800420896b:	0f b6 00             	movzbl (%rax),%eax
  800420896e:	0f b6 c0             	movzbl %al,%eax
  8004208971:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004208975:	48 83 c2 06          	add    $0x6,%rdx
  8004208979:	0f b6 12             	movzbl (%rdx),%edx
  800420897c:	0f b6 d2             	movzbl %dl,%edx
  800420897f:	48 c1 e2 08          	shl    $0x8,%rdx
  8004208983:	48 09 d0             	or     %rdx,%rax
  8004208986:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[5]) << 16 | ((uint64_t) src[4]) << 24;
  800420898a:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420898e:	48 83 c0 05          	add    $0x5,%rax
  8004208992:	0f b6 00             	movzbl (%rax),%eax
  8004208995:	0f b6 c0             	movzbl %al,%eax
  8004208998:	48 c1 e0 10          	shl    $0x10,%rax
  800420899c:	48 89 c2             	mov    %rax,%rdx
  800420899f:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042089a3:	48 83 c0 04          	add    $0x4,%rax
  80042089a7:	0f b6 00             	movzbl (%rax),%eax
  80042089aa:	0f b6 c0             	movzbl %al,%eax
  80042089ad:	48 c1 e0 18          	shl    $0x18,%rax
  80042089b1:	48 09 d0             	or     %rdx,%rax
  80042089b4:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[3]) << 32 | ((uint64_t) src[2]) << 40;
  80042089b8:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042089bc:	48 83 c0 03          	add    $0x3,%rax
  80042089c0:	0f b6 00             	movzbl (%rax),%eax
  80042089c3:	0f b6 c0             	movzbl %al,%eax
  80042089c6:	48 c1 e0 20          	shl    $0x20,%rax
  80042089ca:	48 89 c2             	mov    %rax,%rdx
  80042089cd:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042089d1:	48 83 c0 02          	add    $0x2,%rax
  80042089d5:	0f b6 00             	movzbl (%rax),%eax
  80042089d8:	0f b6 c0             	movzbl %al,%eax
  80042089db:	48 c1 e0 28          	shl    $0x28,%rax
  80042089df:	48 09 d0             	or     %rdx,%rax
  80042089e2:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		ret |= ((uint64_t) src[1]) << 48 | ((uint64_t) src[0]) << 56;
  80042089e6:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042089ea:	48 83 c0 01          	add    $0x1,%rax
  80042089ee:	0f b6 00             	movzbl (%rax),%eax
  80042089f1:	0f b6 c0             	movzbl %al,%eax
  80042089f4:	48 c1 e0 30          	shl    $0x30,%rax
  80042089f8:	48 89 c2             	mov    %rax,%rdx
  80042089fb:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042089ff:	0f b6 00             	movzbl (%rax),%eax
  8004208a02:	0f b6 c0             	movzbl %al,%eax
  8004208a05:	48 c1 e0 38          	shl    $0x38,%rax
  8004208a09:	48 09 d0             	or     %rdx,%rax
  8004208a0c:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		break;
  8004208a10:	eb 07                	jmp    8004208a19 <_dwarf_decode_msb+0x193>
	default:
		return (0);
  8004208a12:	b8 00 00 00 00       	mov    $0x0,%eax
  8004208a17:	eb 1a                	jmp    8004208a33 <_dwarf_decode_msb+0x1ad>
		break;
	}

	*data += bytes_to_read;
  8004208a19:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208a1d:	48 8b 10             	mov    (%rax),%rdx
  8004208a20:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  8004208a23:	48 98                	cltq   
  8004208a25:	48 01 c2             	add    %rax,%rdx
  8004208a28:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208a2c:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  8004208a2f:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004208a33:	c9                   	leaveq 
  8004208a34:	c3                   	retq   

0000008004208a35 <_dwarf_read_sleb128>:

int64_t
_dwarf_read_sleb128(uint8_t *data, uint64_t *offsetp)
{
  8004208a35:	55                   	push   %rbp
  8004208a36:	48 89 e5             	mov    %rsp,%rbp
  8004208a39:	48 83 ec 30          	sub    $0x30,%rsp
  8004208a3d:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  8004208a41:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
	int64_t ret = 0;
  8004208a45:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  8004208a4c:	00 
	uint8_t b;
	int shift = 0;
  8004208a4d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
	uint8_t *src;

	src = data + *offsetp;
  8004208a54:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004208a58:	48 8b 10             	mov    (%rax),%rdx
  8004208a5b:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208a5f:	48 01 d0             	add    %rdx,%rax
  8004208a62:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

	do {
		b = *src++;
  8004208a66:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208a6a:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208a6e:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004208a72:	0f b6 00             	movzbl (%rax),%eax
  8004208a75:	88 45 e7             	mov    %al,-0x19(%rbp)
		ret |= ((b & 0x7f) << shift);
  8004208a78:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208a7c:	83 e0 7f             	and    $0x7f,%eax
  8004208a7f:	89 c2                	mov    %eax,%edx
  8004208a81:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208a84:	89 c1                	mov    %eax,%ecx
  8004208a86:	d3 e2                	shl    %cl,%edx
  8004208a88:	89 d0                	mov    %edx,%eax
  8004208a8a:	48 98                	cltq   
  8004208a8c:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		(*offsetp)++;
  8004208a90:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004208a94:	48 8b 00             	mov    (%rax),%rax
  8004208a97:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208a9b:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004208a9f:	48 89 10             	mov    %rdx,(%rax)
		shift += 7;
  8004208aa2:	83 45 f4 07          	addl   $0x7,-0xc(%rbp)
	} while ((b & 0x80) != 0);
  8004208aa6:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208aaa:	84 c0                	test   %al,%al
  8004208aac:	78 b8                	js     8004208a66 <_dwarf_read_sleb128+0x31>

	if (shift < 32 && (b & 0x40) != 0)
  8004208aae:	83 7d f4 1f          	cmpl   $0x1f,-0xc(%rbp)
  8004208ab2:	7f 1f                	jg     8004208ad3 <_dwarf_read_sleb128+0x9e>
  8004208ab4:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208ab8:	83 e0 40             	and    $0x40,%eax
  8004208abb:	85 c0                	test   %eax,%eax
  8004208abd:	74 14                	je     8004208ad3 <_dwarf_read_sleb128+0x9e>
		ret |= (-1 << shift);
  8004208abf:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208ac2:	ba ff ff ff ff       	mov    $0xffffffff,%edx
  8004208ac7:	89 c1                	mov    %eax,%ecx
  8004208ac9:	d3 e2                	shl    %cl,%edx
  8004208acb:	89 d0                	mov    %edx,%eax
  8004208acd:	48 98                	cltq   
  8004208acf:	48 09 45 f8          	or     %rax,-0x8(%rbp)

	return (ret);
  8004208ad3:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004208ad7:	c9                   	leaveq 
  8004208ad8:	c3                   	retq   

0000008004208ad9 <_dwarf_read_uleb128>:

uint64_t
_dwarf_read_uleb128(uint8_t *data, uint64_t *offsetp)
{
  8004208ad9:	55                   	push   %rbp
  8004208ada:	48 89 e5             	mov    %rsp,%rbp
  8004208add:	48 83 ec 30          	sub    $0x30,%rsp
  8004208ae1:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  8004208ae5:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
	uint64_t ret = 0;
  8004208ae9:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  8004208af0:	00 
	uint8_t b;
	int shift = 0;
  8004208af1:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
	uint8_t *src;

	src = data + *offsetp;
  8004208af8:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004208afc:	48 8b 10             	mov    (%rax),%rdx
  8004208aff:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208b03:	48 01 d0             	add    %rdx,%rax
  8004208b06:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

	do {
		b = *src++;
  8004208b0a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208b0e:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208b12:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004208b16:	0f b6 00             	movzbl (%rax),%eax
  8004208b19:	88 45 e7             	mov    %al,-0x19(%rbp)
		ret |= ((b & 0x7f) << shift);
  8004208b1c:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208b20:	83 e0 7f             	and    $0x7f,%eax
  8004208b23:	89 c2                	mov    %eax,%edx
  8004208b25:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208b28:	89 c1                	mov    %eax,%ecx
  8004208b2a:	d3 e2                	shl    %cl,%edx
  8004208b2c:	89 d0                	mov    %edx,%eax
  8004208b2e:	48 98                	cltq   
  8004208b30:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		(*offsetp)++;
  8004208b34:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004208b38:	48 8b 00             	mov    (%rax),%rax
  8004208b3b:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208b3f:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  8004208b43:	48 89 10             	mov    %rdx,(%rax)
		shift += 7;
  8004208b46:	83 45 f4 07          	addl   $0x7,-0xc(%rbp)
	} while ((b & 0x80) != 0);
  8004208b4a:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208b4e:	84 c0                	test   %al,%al
  8004208b50:	78 b8                	js     8004208b0a <_dwarf_read_uleb128+0x31>

	return (ret);
  8004208b52:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004208b56:	c9                   	leaveq 
  8004208b57:	c3                   	retq   

0000008004208b58 <_dwarf_decode_sleb128>:

int64_t
_dwarf_decode_sleb128(uint8_t **dp)
{
  8004208b58:	55                   	push   %rbp
  8004208b59:	48 89 e5             	mov    %rsp,%rbp
  8004208b5c:	48 83 ec 28          	sub    $0x28,%rsp
  8004208b60:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
	int64_t ret = 0;
  8004208b64:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  8004208b6b:	00 
	uint8_t b;
	int shift = 0;
  8004208b6c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)

	uint8_t *src = *dp;
  8004208b73:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208b77:	48 8b 00             	mov    (%rax),%rax
  8004208b7a:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

	do {
		b = *src++;
  8004208b7e:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208b82:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208b86:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004208b8a:	0f b6 00             	movzbl (%rax),%eax
  8004208b8d:	88 45 e7             	mov    %al,-0x19(%rbp)
		ret |= ((b & 0x7f) << shift);
  8004208b90:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208b94:	83 e0 7f             	and    $0x7f,%eax
  8004208b97:	89 c2                	mov    %eax,%edx
  8004208b99:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208b9c:	89 c1                	mov    %eax,%ecx
  8004208b9e:	d3 e2                	shl    %cl,%edx
  8004208ba0:	89 d0                	mov    %edx,%eax
  8004208ba2:	48 98                	cltq   
  8004208ba4:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		shift += 7;
  8004208ba8:	83 45 f4 07          	addl   $0x7,-0xc(%rbp)
	} while ((b & 0x80) != 0);
  8004208bac:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208bb0:	84 c0                	test   %al,%al
  8004208bb2:	78 ca                	js     8004208b7e <_dwarf_decode_sleb128+0x26>

	if (shift < 32 && (b & 0x40) != 0)
  8004208bb4:	83 7d f4 1f          	cmpl   $0x1f,-0xc(%rbp)
  8004208bb8:	7f 1f                	jg     8004208bd9 <_dwarf_decode_sleb128+0x81>
  8004208bba:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208bbe:	83 e0 40             	and    $0x40,%eax
  8004208bc1:	85 c0                	test   %eax,%eax
  8004208bc3:	74 14                	je     8004208bd9 <_dwarf_decode_sleb128+0x81>
		ret |= (-1 << shift);
  8004208bc5:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208bc8:	ba ff ff ff ff       	mov    $0xffffffff,%edx
  8004208bcd:	89 c1                	mov    %eax,%ecx
  8004208bcf:	d3 e2                	shl    %cl,%edx
  8004208bd1:	89 d0                	mov    %edx,%eax
  8004208bd3:	48 98                	cltq   
  8004208bd5:	48 09 45 f8          	or     %rax,-0x8(%rbp)

	*dp = src;
  8004208bd9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208bdd:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004208be1:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  8004208be4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004208be8:	c9                   	leaveq 
  8004208be9:	c3                   	retq   

0000008004208bea <_dwarf_decode_uleb128>:

uint64_t
_dwarf_decode_uleb128(uint8_t **dp)
{
  8004208bea:	55                   	push   %rbp
  8004208beb:	48 89 e5             	mov    %rsp,%rbp
  8004208bee:	48 83 ec 28          	sub    $0x28,%rsp
  8004208bf2:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
	uint64_t ret = 0;
  8004208bf6:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  8004208bfd:	00 
	uint8_t b;
	int shift = 0;
  8004208bfe:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)

	uint8_t *src = *dp;
  8004208c05:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208c09:	48 8b 00             	mov    (%rax),%rax
  8004208c0c:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

	do {
		b = *src++;
  8004208c10:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208c14:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208c18:	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
  8004208c1c:	0f b6 00             	movzbl (%rax),%eax
  8004208c1f:	88 45 e7             	mov    %al,-0x19(%rbp)
		ret |= ((b & 0x7f) << shift);
  8004208c22:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208c26:	83 e0 7f             	and    $0x7f,%eax
  8004208c29:	89 c2                	mov    %eax,%edx
  8004208c2b:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004208c2e:	89 c1                	mov    %eax,%ecx
  8004208c30:	d3 e2                	shl    %cl,%edx
  8004208c32:	89 d0                	mov    %edx,%eax
  8004208c34:	48 98                	cltq   
  8004208c36:	48 09 45 f8          	or     %rax,-0x8(%rbp)
		shift += 7;
  8004208c3a:	83 45 f4 07          	addl   $0x7,-0xc(%rbp)
	} while ((b & 0x80) != 0);
  8004208c3e:	0f b6 45 e7          	movzbl -0x19(%rbp),%eax
  8004208c42:	84 c0                	test   %al,%al
  8004208c44:	78 ca                	js     8004208c10 <_dwarf_decode_uleb128+0x26>

	*dp = src;
  8004208c46:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208c4a:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004208c4e:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  8004208c51:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004208c55:	c9                   	leaveq 
  8004208c56:	c3                   	retq   

0000008004208c57 <_dwarf_read_string>:

#define Dwarf_Unsigned uint64_t

char *
_dwarf_read_string(void *data, Dwarf_Unsigned size, uint64_t *offsetp)
{
  8004208c57:	55                   	push   %rbp
  8004208c58:	48 89 e5             	mov    %rsp,%rbp
  8004208c5b:	48 83 ec 28          	sub    $0x28,%rsp
  8004208c5f:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004208c63:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004208c67:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	char *ret, *src;

	ret = src = (char *) data + *offsetp;
  8004208c6b:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208c6f:	48 8b 10             	mov    (%rax),%rdx
  8004208c72:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208c76:	48 01 d0             	add    %rdx,%rax
  8004208c79:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004208c7d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208c81:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	while (*src != '\0' && *offsetp < size) {
  8004208c85:	eb 17                	jmp    8004208c9e <_dwarf_read_string+0x47>
		src++;
  8004208c87:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
		(*offsetp)++;
  8004208c8c:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208c90:	48 8b 00             	mov    (%rax),%rax
  8004208c93:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208c97:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208c9b:	48 89 10             	mov    %rdx,(%rax)
{
	char *ret, *src;

	ret = src = (char *) data + *offsetp;

	while (*src != '\0' && *offsetp < size) {
  8004208c9e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208ca2:	0f b6 00             	movzbl (%rax),%eax
  8004208ca5:	84 c0                	test   %al,%al
  8004208ca7:	74 0d                	je     8004208cb6 <_dwarf_read_string+0x5f>
  8004208ca9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208cad:	48 8b 00             	mov    (%rax),%rax
  8004208cb0:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  8004208cb4:	72 d1                	jb     8004208c87 <_dwarf_read_string+0x30>
		src++;
		(*offsetp)++;
	}

	if (*src == '\0' && *offsetp < size)
  8004208cb6:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208cba:	0f b6 00             	movzbl (%rax),%eax
  8004208cbd:	84 c0                	test   %al,%al
  8004208cbf:	75 1f                	jne    8004208ce0 <_dwarf_read_string+0x89>
  8004208cc1:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208cc5:	48 8b 00             	mov    (%rax),%rax
  8004208cc8:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  8004208ccc:	73 12                	jae    8004208ce0 <_dwarf_read_string+0x89>
		(*offsetp)++;
  8004208cce:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208cd2:	48 8b 00             	mov    (%rax),%rax
  8004208cd5:	48 8d 50 01          	lea    0x1(%rax),%rdx
  8004208cd9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208cdd:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  8004208ce0:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
}
  8004208ce4:	c9                   	leaveq 
  8004208ce5:	c3                   	retq   

0000008004208ce6 <_dwarf_read_block>:

uint8_t *
_dwarf_read_block(void *data, uint64_t *offsetp, uint64_t length)
{
  8004208ce6:	55                   	push   %rbp
  8004208ce7:	48 89 e5             	mov    %rsp,%rbp
  8004208cea:	48 83 ec 28          	sub    $0x28,%rsp
  8004208cee:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004208cf2:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004208cf6:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	uint8_t *ret, *src;

	ret = src = (uint8_t *) data + *offsetp;
  8004208cfa:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208cfe:	48 8b 10             	mov    (%rax),%rdx
  8004208d01:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208d05:	48 01 d0             	add    %rdx,%rax
  8004208d08:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  8004208d0c:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208d10:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	(*offsetp) += length;
  8004208d14:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208d18:	48 8b 10             	mov    (%rax),%rdx
  8004208d1b:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  8004208d1f:	48 01 c2             	add    %rax,%rdx
  8004208d22:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208d26:	48 89 10             	mov    %rdx,(%rax)

	return (ret);
  8004208d29:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
}
  8004208d2d:	c9                   	leaveq 
  8004208d2e:	c3                   	retq   

0000008004208d2f <_dwarf_elf_get_byte_order>:

Dwarf_Endianness
_dwarf_elf_get_byte_order(void *obj)
{
  8004208d2f:	55                   	push   %rbp
  8004208d30:	48 89 e5             	mov    %rsp,%rbp
  8004208d33:	48 83 ec 20          	sub    $0x20,%rsp
  8004208d37:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	Elf *e;

	e = (Elf *)obj;
  8004208d3b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208d3f:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	assert(e != NULL);
  8004208d43:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004208d48:	75 35                	jne    8004208d7f <_dwarf_elf_get_byte_order+0x50>
  8004208d4a:	48 b9 60 fb 20 04 80 	movabs $0x800420fb60,%rcx
  8004208d51:	00 00 00 
  8004208d54:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004208d5b:	00 00 00 
  8004208d5e:	be 29 01 00 00       	mov    $0x129,%esi
  8004208d63:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004208d6a:	00 00 00 
  8004208d6d:	b8 00 00 00 00       	mov    $0x0,%eax
  8004208d72:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004208d79:	00 00 00 
  8004208d7c:	41 ff d0             	callq  *%r8

//TODO: Need to check for 64bit here. Because currently Elf header for
//      64bit doesn't have any memeber e_ident. But need to see what is
//      similar in 64bit.
	switch (e->e_ident[EI_DATA]) {
  8004208d7f:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208d83:	0f b6 40 05          	movzbl 0x5(%rax),%eax
  8004208d87:	0f b6 c0             	movzbl %al,%eax
  8004208d8a:	83 f8 02             	cmp    $0x2,%eax
  8004208d8d:	75 07                	jne    8004208d96 <_dwarf_elf_get_byte_order+0x67>
	case ELFDATA2MSB:
		return (DW_OBJECT_MSB);
  8004208d8f:	b8 00 00 00 00       	mov    $0x0,%eax
  8004208d94:	eb 05                	jmp    8004208d9b <_dwarf_elf_get_byte_order+0x6c>

	case ELFDATA2LSB:
	case ELFDATANONE:
	default:
		return (DW_OBJECT_LSB);
  8004208d96:	b8 01 00 00 00       	mov    $0x1,%eax
	}
}
  8004208d9b:	c9                   	leaveq 
  8004208d9c:	c3                   	retq   

0000008004208d9d <_dwarf_elf_get_pointer_size>:

Dwarf_Small
_dwarf_elf_get_pointer_size(void *obj)
{
  8004208d9d:	55                   	push   %rbp
  8004208d9e:	48 89 e5             	mov    %rsp,%rbp
  8004208da1:	48 83 ec 20          	sub    $0x20,%rsp
  8004208da5:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	Elf *e;

	e = (Elf *) obj;
  8004208da9:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208dad:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	assert(e != NULL);
  8004208db1:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004208db6:	75 35                	jne    8004208ded <_dwarf_elf_get_pointer_size+0x50>
  8004208db8:	48 b9 60 fb 20 04 80 	movabs $0x800420fb60,%rcx
  8004208dbf:	00 00 00 
  8004208dc2:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004208dc9:	00 00 00 
  8004208dcc:	be 3f 01 00 00       	mov    $0x13f,%esi
  8004208dd1:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004208dd8:	00 00 00 
  8004208ddb:	b8 00 00 00 00       	mov    $0x0,%eax
  8004208de0:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004208de7:	00 00 00 
  8004208dea:	41 ff d0             	callq  *%r8

	if (e->e_ident[4] == ELFCLASS32)
  8004208ded:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004208df1:	0f b6 40 04          	movzbl 0x4(%rax),%eax
  8004208df5:	3c 01                	cmp    $0x1,%al
  8004208df7:	75 07                	jne    8004208e00 <_dwarf_elf_get_pointer_size+0x63>
		return (4);
  8004208df9:	b8 04 00 00 00       	mov    $0x4,%eax
  8004208dfe:	eb 05                	jmp    8004208e05 <_dwarf_elf_get_pointer_size+0x68>
	else
		return (8);
  8004208e00:	b8 08 00 00 00       	mov    $0x8,%eax
}
  8004208e05:	c9                   	leaveq 
  8004208e06:	c3                   	retq   

0000008004208e07 <_dwarf_init>:

//Return 0 on success
int _dwarf_init(Dwarf_Debug dbg, void *obj)
{
  8004208e07:	55                   	push   %rbp
  8004208e08:	48 89 e5             	mov    %rsp,%rbp
  8004208e0b:	53                   	push   %rbx
  8004208e0c:	48 83 ec 18          	sub    $0x18,%rsp
  8004208e10:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004208e14:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	memset(dbg, 0, sizeof(struct _Dwarf_Debug));
  8004208e18:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208e1c:	ba 60 00 00 00       	mov    $0x60,%edx
  8004208e21:	be 00 00 00 00       	mov    $0x0,%esi
  8004208e26:	48 89 c7             	mov    %rax,%rdi
  8004208e29:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  8004208e30:	00 00 00 
  8004208e33:	ff d0                	callq  *%rax
	dbg->curr_off_dbginfo = 0;
  8004208e35:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208e39:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
	dbg->dbg_info_size = 0;
  8004208e40:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208e44:	48 c7 40 10 00 00 00 	movq   $0x0,0x10(%rax)
  8004208e4b:	00 
	dbg->dbg_pointer_size = _dwarf_elf_get_pointer_size(obj); 
  8004208e4c:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208e50:	48 89 c7             	mov    %rax,%rdi
  8004208e53:	48 b8 9d 8d 20 04 80 	movabs $0x8004208d9d,%rax
  8004208e5a:	00 00 00 
  8004208e5d:	ff d0                	callq  *%rax
  8004208e5f:	0f b6 d0             	movzbl %al,%edx
  8004208e62:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208e66:	89 50 28             	mov    %edx,0x28(%rax)

	if (_dwarf_elf_get_byte_order(obj) == DW_OBJECT_MSB) {
  8004208e69:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208e6d:	48 89 c7             	mov    %rax,%rdi
  8004208e70:	48 b8 2f 8d 20 04 80 	movabs $0x8004208d2f,%rax
  8004208e77:	00 00 00 
  8004208e7a:	ff d0                	callq  *%rax
  8004208e7c:	85 c0                	test   %eax,%eax
  8004208e7e:	75 26                	jne    8004208ea6 <_dwarf_init+0x9f>
		dbg->read = _dwarf_read_msb;
  8004208e80:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208e84:	48 b9 d4 86 20 04 80 	movabs $0x80042086d4,%rcx
  8004208e8b:	00 00 00 
  8004208e8e:	48 89 48 18          	mov    %rcx,0x18(%rax)
		dbg->decode = _dwarf_decode_msb;
  8004208e92:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208e96:	48 bb 86 88 20 04 80 	movabs $0x8004208886,%rbx
  8004208e9d:	00 00 00 
  8004208ea0:	48 89 58 20          	mov    %rbx,0x20(%rax)
  8004208ea4:	eb 24                	jmp    8004208eca <_dwarf_init+0xc3>
	} else {
		dbg->read = _dwarf_read_lsb;
  8004208ea6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208eaa:	48 b9 87 84 20 04 80 	movabs $0x8004208487,%rcx
  8004208eb1:	00 00 00 
  8004208eb4:	48 89 48 18          	mov    %rcx,0x18(%rax)
		dbg->decode = _dwarf_decode_lsb;
  8004208eb8:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208ebc:	48 be b3 85 20 04 80 	movabs $0x80042085b3,%rsi
  8004208ec3:	00 00 00 
  8004208ec6:	48 89 70 20          	mov    %rsi,0x20(%rax)
	}
	_dwarf_frame_params_init(dbg);
  8004208eca:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208ece:	48 89 c7             	mov    %rax,%rdi
  8004208ed1:	48 b8 d4 a3 20 04 80 	movabs $0x800420a3d4,%rax
  8004208ed8:	00 00 00 
  8004208edb:	ff d0                	callq  *%rax
	return 0;
  8004208edd:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004208ee2:	48 83 c4 18          	add    $0x18,%rsp
  8004208ee6:	5b                   	pop    %rbx
  8004208ee7:	5d                   	pop    %rbp
  8004208ee8:	c3                   	retq   

0000008004208ee9 <_get_next_cu>:

//Return 0 on success
int _get_next_cu(Dwarf_Debug dbg, Dwarf_CU *cu)
{
  8004208ee9:	55                   	push   %rbp
  8004208eea:	48 89 e5             	mov    %rsp,%rbp
  8004208eed:	48 83 ec 20          	sub    $0x20,%rsp
  8004208ef1:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004208ef5:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	uint32_t length;
	uint64_t offset;
	uint8_t dwarf_size;

	if(dbg->curr_off_dbginfo > dbg->dbg_info_size)
  8004208ef9:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208efd:	48 8b 10             	mov    (%rax),%rdx
  8004208f00:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208f04:	48 8b 40 10          	mov    0x10(%rax),%rax
  8004208f08:	48 39 c2             	cmp    %rax,%rdx
  8004208f0b:	76 0a                	jbe    8004208f17 <_get_next_cu+0x2e>
		return -1;
  8004208f0d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  8004208f12:	e9 6b 01 00 00       	jmpq   8004209082 <_get_next_cu+0x199>

	offset = dbg->curr_off_dbginfo;
  8004208f17:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208f1b:	48 8b 00             	mov    (%rax),%rax
  8004208f1e:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	cu->cu_offset = offset;
  8004208f22:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004208f26:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208f2a:	48 89 50 30          	mov    %rdx,0x30(%rax)

	length = dbg->read((uint8_t *)dbg->dbg_info_offset_elf, &offset,4);
  8004208f2e:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208f32:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004208f36:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004208f3a:	48 8b 52 08          	mov    0x8(%rdx),%rdx
  8004208f3e:	48 89 d1             	mov    %rdx,%rcx
  8004208f41:	48 8d 75 f0          	lea    -0x10(%rbp),%rsi
  8004208f45:	ba 04 00 00 00       	mov    $0x4,%edx
  8004208f4a:	48 89 cf             	mov    %rcx,%rdi
  8004208f4d:	ff d0                	callq  *%rax
  8004208f4f:	89 45 fc             	mov    %eax,-0x4(%rbp)
	if (length == 0xffffffff) {
  8004208f52:	83 7d fc ff          	cmpl   $0xffffffff,-0x4(%rbp)
  8004208f56:	75 2a                	jne    8004208f82 <_get_next_cu+0x99>
		length = dbg->read((uint8_t *)dbg->dbg_info_offset_elf, &offset, 8);
  8004208f58:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208f5c:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004208f60:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004208f64:	48 8b 52 08          	mov    0x8(%rdx),%rdx
  8004208f68:	48 89 d1             	mov    %rdx,%rcx
  8004208f6b:	48 8d 75 f0          	lea    -0x10(%rbp),%rsi
  8004208f6f:	ba 08 00 00 00       	mov    $0x8,%edx
  8004208f74:	48 89 cf             	mov    %rcx,%rdi
  8004208f77:	ff d0                	callq  *%rax
  8004208f79:	89 45 fc             	mov    %eax,-0x4(%rbp)
		dwarf_size = 8;
  8004208f7c:	c6 45 fb 08          	movb   $0x8,-0x5(%rbp)
  8004208f80:	eb 04                	jmp    8004208f86 <_get_next_cu+0x9d>
	} else {
		dwarf_size = 4;
  8004208f82:	c6 45 fb 04          	movb   $0x4,-0x5(%rbp)
	}

	cu->cu_dwarf_size = dwarf_size;
  8004208f86:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208f8a:	0f b6 55 fb          	movzbl -0x5(%rbp),%edx
  8004208f8e:	88 50 19             	mov    %dl,0x19(%rax)
	 if (length > ds->ds_size - offset) {
	 return (DW_DLE_CU_LENGTH_ERROR);
	 }*/

	/* Compute the offset to the next compilation unit: */
	dbg->curr_off_dbginfo = offset + length;
  8004208f91:	8b 55 fc             	mov    -0x4(%rbp),%edx
  8004208f94:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004208f98:	48 01 c2             	add    %rax,%rdx
  8004208f9b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208f9f:	48 89 10             	mov    %rdx,(%rax)
	cu->cu_next_offset   = dbg->curr_off_dbginfo;
  8004208fa2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208fa6:	48 8b 10             	mov    (%rax),%rdx
  8004208fa9:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208fad:	48 89 50 20          	mov    %rdx,0x20(%rax)

	/* Initialise the compilation unit. */
	cu->cu_length = (uint64_t)length;
  8004208fb1:	8b 55 fc             	mov    -0x4(%rbp),%edx
  8004208fb4:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208fb8:	48 89 10             	mov    %rdx,(%rax)

	cu->cu_length_size   = (dwarf_size == 4 ? 4 : 12);
  8004208fbb:	80 7d fb 04          	cmpb   $0x4,-0x5(%rbp)
  8004208fbf:	75 07                	jne    8004208fc8 <_get_next_cu+0xdf>
  8004208fc1:	b8 04 00 00 00       	mov    $0x4,%eax
  8004208fc6:	eb 05                	jmp    8004208fcd <_get_next_cu+0xe4>
  8004208fc8:	b8 0c 00 00 00       	mov    $0xc,%eax
  8004208fcd:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004208fd1:	88 42 18             	mov    %al,0x18(%rdx)
	cu->version              = dbg->read((uint8_t *)dbg->dbg_info_offset_elf, &offset, 2);
  8004208fd4:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004208fd8:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004208fdc:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004208fe0:	48 8b 52 08          	mov    0x8(%rdx),%rdx
  8004208fe4:	48 89 d1             	mov    %rdx,%rcx
  8004208fe7:	48 8d 75 f0          	lea    -0x10(%rbp),%rsi
  8004208feb:	ba 02 00 00 00       	mov    $0x2,%edx
  8004208ff0:	48 89 cf             	mov    %rcx,%rdi
  8004208ff3:	ff d0                	callq  *%rax
  8004208ff5:	89 c2                	mov    %eax,%edx
  8004208ff7:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004208ffb:	66 89 50 08          	mov    %dx,0x8(%rax)
	cu->debug_abbrev_offset  = dbg->read((uint8_t *)dbg->dbg_info_offset_elf, &offset, dwarf_size);
  8004208fff:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209003:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004209007:	0f b6 55 fb          	movzbl -0x5(%rbp),%edx
  800420900b:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  800420900f:	48 8b 49 08          	mov    0x8(%rcx),%rcx
  8004209013:	48 8d 75 f0          	lea    -0x10(%rbp),%rsi
  8004209017:	48 89 cf             	mov    %rcx,%rdi
  800420901a:	ff d0                	callq  *%rax
  800420901c:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004209020:	48 89 42 10          	mov    %rax,0x10(%rdx)
	//cu->cu_abbrev_offset_cur = cu->cu_abbrev_offset;
	cu->addr_size  = dbg->read((uint8_t *)dbg->dbg_info_offset_elf, &offset, 1);
  8004209024:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209028:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420902c:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004209030:	48 8b 52 08          	mov    0x8(%rdx),%rdx
  8004209034:	48 89 d1             	mov    %rdx,%rcx
  8004209037:	48 8d 75 f0          	lea    -0x10(%rbp),%rsi
  800420903b:	ba 01 00 00 00       	mov    $0x1,%edx
  8004209040:	48 89 cf             	mov    %rcx,%rdi
  8004209043:	ff d0                	callq  *%rax
  8004209045:	89 c2                	mov    %eax,%edx
  8004209047:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420904b:	88 50 0a             	mov    %dl,0xa(%rax)

	if (cu->version < 2 || cu->version > 4) {
  800420904e:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004209052:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004209056:	66 83 f8 01          	cmp    $0x1,%ax
  800420905a:	76 0e                	jbe    800420906a <_get_next_cu+0x181>
  800420905c:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004209060:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  8004209064:	66 83 f8 04          	cmp    $0x4,%ax
  8004209068:	76 07                	jbe    8004209071 <_get_next_cu+0x188>
		return -1;
  800420906a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420906f:	eb 11                	jmp    8004209082 <_get_next_cu+0x199>
	}

	cu->cu_die_offset = offset;
  8004209071:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004209075:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  8004209079:	48 89 50 28          	mov    %rdx,0x28(%rax)

	return 0;
  800420907d:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004209082:	c9                   	leaveq 
  8004209083:	c3                   	retq   

0000008004209084 <print_cu>:

void print_cu(Dwarf_CU cu)
{
  8004209084:	55                   	push   %rbp
  8004209085:	48 89 e5             	mov    %rsp,%rbp
	cprintf("%ld---%du--%d\n",cu.cu_length,cu.version,cu.addr_size);
  8004209088:	0f b6 45 1a          	movzbl 0x1a(%rbp),%eax
  800420908c:	0f b6 c8             	movzbl %al,%ecx
  800420908f:	0f b7 45 18          	movzwl 0x18(%rbp),%eax
  8004209093:	0f b7 d0             	movzwl %ax,%edx
  8004209096:	48 8b 45 10          	mov    0x10(%rbp),%rax
  800420909a:	48 89 c6             	mov    %rax,%rsi
  800420909d:	48 bf 92 fb 20 04 80 	movabs $0x800420fb92,%rdi
  80042090a4:	00 00 00 
  80042090a7:	b8 00 00 00 00       	mov    $0x0,%eax
  80042090ac:	49 b8 77 64 20 04 80 	movabs $0x8004206477,%r8
  80042090b3:	00 00 00 
  80042090b6:	41 ff d0             	callq  *%r8
}
  80042090b9:	5d                   	pop    %rbp
  80042090ba:	c3                   	retq   

00000080042090bb <_dwarf_abbrev_parse>:

//Return 0 on success
int
_dwarf_abbrev_parse(Dwarf_Debug dbg, Dwarf_CU cu, Dwarf_Unsigned *offset,
		    Dwarf_Abbrev *abp, Dwarf_Section *ds)
{
  80042090bb:	55                   	push   %rbp
  80042090bc:	48 89 e5             	mov    %rsp,%rbp
  80042090bf:	48 83 ec 60          	sub    $0x60,%rsp
  80042090c3:	48 89 7d b8          	mov    %rdi,-0x48(%rbp)
  80042090c7:	48 89 75 b0          	mov    %rsi,-0x50(%rbp)
  80042090cb:	48 89 55 a8          	mov    %rdx,-0x58(%rbp)
  80042090cf:	48 89 4d a0          	mov    %rcx,-0x60(%rbp)
	uint64_t tag;
	uint8_t children;
	uint64_t abbr_addr;
	int ret;

	assert(abp != NULL);
  80042090d3:	48 83 7d a8 00       	cmpq   $0x0,-0x58(%rbp)
  80042090d8:	75 35                	jne    800420910f <_dwarf_abbrev_parse+0x54>
  80042090da:	48 b9 a1 fb 20 04 80 	movabs $0x800420fba1,%rcx
  80042090e1:	00 00 00 
  80042090e4:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  80042090eb:	00 00 00 
  80042090ee:	be a4 01 00 00       	mov    $0x1a4,%esi
  80042090f3:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  80042090fa:	00 00 00 
  80042090fd:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209102:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209109:	00 00 00 
  800420910c:	41 ff d0             	callq  *%r8
	assert(ds != NULL);
  800420910f:	48 83 7d a0 00       	cmpq   $0x0,-0x60(%rbp)
  8004209114:	75 35                	jne    800420914b <_dwarf_abbrev_parse+0x90>
  8004209116:	48 b9 ad fb 20 04 80 	movabs $0x800420fbad,%rcx
  800420911d:	00 00 00 
  8004209120:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209127:	00 00 00 
  800420912a:	be a5 01 00 00       	mov    $0x1a5,%esi
  800420912f:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004209136:	00 00 00 
  8004209139:	b8 00 00 00 00       	mov    $0x0,%eax
  800420913e:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209145:	00 00 00 
  8004209148:	41 ff d0             	callq  *%r8

	if (*offset >= ds->ds_size)
  800420914b:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420914f:	48 8b 10             	mov    (%rax),%rdx
  8004209152:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  8004209156:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420915a:	48 39 c2             	cmp    %rax,%rdx
  800420915d:	72 0a                	jb     8004209169 <_dwarf_abbrev_parse+0xae>
        	return (DW_DLE_NO_ENTRY);
  800420915f:	b8 04 00 00 00       	mov    $0x4,%eax
  8004209164:	e9 d3 01 00 00       	jmpq   800420933c <_dwarf_abbrev_parse+0x281>

	aboff = *offset;
  8004209169:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420916d:	48 8b 00             	mov    (%rax),%rax
  8004209170:	48 89 45 f8          	mov    %rax,-0x8(%rbp)

	abbr_addr = (uint64_t)ds->ds_data; //(uint64_t)((uint8_t *)elf_base_ptr + ds->sh_offset);
  8004209174:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  8004209178:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420917c:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	entry = _dwarf_read_uleb128((uint8_t *)abbr_addr, offset);
  8004209180:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004209184:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  8004209188:	48 89 d6             	mov    %rdx,%rsi
  800420918b:	48 89 c7             	mov    %rax,%rdi
  800420918e:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  8004209195:	00 00 00 
  8004209198:	ff d0                	callq  *%rax
  800420919a:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

	if (entry == 0) {
  800420919e:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  80042091a3:	75 15                	jne    80042091ba <_dwarf_abbrev_parse+0xff>
		/* Last entry. */
		//Need to make connection from below function
		abp->ab_entry = 0;
  80042091a5:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042091a9:	48 c7 00 00 00 00 00 	movq   $0x0,(%rax)
		return DW_DLE_NONE;
  80042091b0:	b8 00 00 00 00       	mov    $0x0,%eax
  80042091b5:	e9 82 01 00 00       	jmpq   800420933c <_dwarf_abbrev_parse+0x281>
	}

	tag = _dwarf_read_uleb128((uint8_t *)abbr_addr, offset);
  80042091ba:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042091be:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  80042091c2:	48 89 d6             	mov    %rdx,%rsi
  80042091c5:	48 89 c7             	mov    %rax,%rdi
  80042091c8:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  80042091cf:	00 00 00 
  80042091d2:	ff d0                	callq  *%rax
  80042091d4:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	children = dbg->read((uint8_t *)abbr_addr, offset, 1);
  80042091d8:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  80042091dc:	48 8b 40 18          	mov    0x18(%rax),%rax
  80042091e0:	48 8b 4d f0          	mov    -0x10(%rbp),%rcx
  80042091e4:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  80042091e8:	ba 01 00 00 00       	mov    $0x1,%edx
  80042091ed:	48 89 cf             	mov    %rcx,%rdi
  80042091f0:	ff d0                	callq  *%rax
  80042091f2:	88 45 df             	mov    %al,-0x21(%rbp)

	abp->ab_entry    = entry;
  80042091f5:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042091f9:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  80042091fd:	48 89 10             	mov    %rdx,(%rax)
	abp->ab_tag      = tag;
  8004209200:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209204:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  8004209208:	48 89 50 08          	mov    %rdx,0x8(%rax)
	abp->ab_children = children;
  800420920c:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209210:	0f b6 55 df          	movzbl -0x21(%rbp),%edx
  8004209214:	88 50 10             	mov    %dl,0x10(%rax)
	abp->ab_offset   = aboff;
  8004209217:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420921b:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420921f:	48 89 50 18          	mov    %rdx,0x18(%rax)
	abp->ab_length   = 0;    /* fill in later. */
  8004209223:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209227:	48 c7 40 20 00 00 00 	movq   $0x0,0x20(%rax)
  800420922e:	00 
	abp->ab_atnum    = 0;
  800420922f:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209233:	48 c7 40 28 00 00 00 	movq   $0x0,0x28(%rax)
  800420923a:	00 

	/* Parse attribute definitions. */
	do {
		adoff = *offset;
  800420923b:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420923f:	48 8b 00             	mov    (%rax),%rax
  8004209242:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
		attr = _dwarf_read_uleb128((uint8_t *)abbr_addr, offset);
  8004209246:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420924a:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  800420924e:	48 89 d6             	mov    %rdx,%rsi
  8004209251:	48 89 c7             	mov    %rax,%rdi
  8004209254:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  800420925b:	00 00 00 
  800420925e:	ff d0                	callq  *%rax
  8004209260:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
		form = _dwarf_read_uleb128((uint8_t *)abbr_addr, offset);
  8004209264:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  8004209268:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  800420926c:	48 89 d6             	mov    %rdx,%rsi
  800420926f:	48 89 c7             	mov    %rax,%rdi
  8004209272:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  8004209279:	00 00 00 
  800420927c:	ff d0                	callq  *%rax
  800420927e:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
		if (attr != 0)
  8004209282:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  8004209287:	0f 84 89 00 00 00    	je     8004209316 <_dwarf_abbrev_parse+0x25b>
		{
			/* Initialise the attribute definition structure. */
			abp->ab_attrdef[abp->ab_atnum].ad_attrib = attr;
  800420928d:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209291:	48 8b 50 28          	mov    0x28(%rax),%rdx
  8004209295:	48 8b 4d a8          	mov    -0x58(%rbp),%rcx
  8004209299:	48 89 d0             	mov    %rdx,%rax
  800420929c:	48 01 c0             	add    %rax,%rax
  800420929f:	48 01 d0             	add    %rdx,%rax
  80042092a2:	48 c1 e0 03          	shl    $0x3,%rax
  80042092a6:	48 01 c8             	add    %rcx,%rax
  80042092a9:	48 8d 50 30          	lea    0x30(%rax),%rdx
  80042092ad:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  80042092b1:	48 89 02             	mov    %rax,(%rdx)
			abp->ab_attrdef[abp->ab_atnum].ad_form   = form;
  80042092b4:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042092b8:	48 8b 50 28          	mov    0x28(%rax),%rdx
  80042092bc:	48 8b 4d a8          	mov    -0x58(%rbp),%rcx
  80042092c0:	48 89 d0             	mov    %rdx,%rax
  80042092c3:	48 01 c0             	add    %rax,%rax
  80042092c6:	48 01 d0             	add    %rdx,%rax
  80042092c9:	48 c1 e0 03          	shl    $0x3,%rax
  80042092cd:	48 01 c8             	add    %rcx,%rax
  80042092d0:	48 8d 50 38          	lea    0x38(%rax),%rdx
  80042092d4:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  80042092d8:	48 89 02             	mov    %rax,(%rdx)
			abp->ab_attrdef[abp->ab_atnum].ad_offset = adoff;
  80042092db:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  80042092df:	48 8b 50 28          	mov    0x28(%rax),%rdx
  80042092e3:	48 8b 4d a8          	mov    -0x58(%rbp),%rcx
  80042092e7:	48 89 d0             	mov    %rdx,%rax
  80042092ea:	48 01 c0             	add    %rax,%rax
  80042092ed:	48 01 d0             	add    %rdx,%rax
  80042092f0:	48 c1 e0 03          	shl    $0x3,%rax
  80042092f4:	48 01 c8             	add    %rcx,%rax
  80042092f7:	48 8d 50 40          	lea    0x40(%rax),%rdx
  80042092fb:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  80042092ff:	48 89 02             	mov    %rax,(%rdx)
			abp->ab_atnum++;
  8004209302:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209306:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420930a:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420930e:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209312:	48 89 50 28          	mov    %rdx,0x28(%rax)
		}
	} while (attr != 0);
  8004209316:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  800420931b:	0f 85 1a ff ff ff    	jne    800420923b <_dwarf_abbrev_parse+0x180>

	//(*abp)->ab_length = *offset - aboff;
	abp->ab_length = (uint64_t)(*offset - aboff);
  8004209321:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  8004209325:	48 8b 00             	mov    (%rax),%rax
  8004209328:	48 2b 45 f8          	sub    -0x8(%rbp),%rax
  800420932c:	48 89 c2             	mov    %rax,%rdx
  800420932f:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  8004209333:	48 89 50 20          	mov    %rdx,0x20(%rax)

	return DW_DLV_OK;
  8004209337:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420933c:	c9                   	leaveq 
  800420933d:	c3                   	retq   

000000800420933e <_dwarf_abbrev_find>:

//Return 0 on success
int
_dwarf_abbrev_find(Dwarf_Debug dbg, Dwarf_CU cu, uint64_t entry, Dwarf_Abbrev *abp)
{
  800420933e:	55                   	push   %rbp
  800420933f:	48 89 e5             	mov    %rsp,%rbp
  8004209342:	48 83 ec 70          	sub    $0x70,%rsp
  8004209346:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  800420934a:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
  800420934e:	48 89 55 c8          	mov    %rdx,-0x38(%rbp)
	Dwarf_Section *ds;
	uint64_t offset;
	int ret;

	if (entry == 0)
  8004209352:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  8004209357:	75 0a                	jne    8004209363 <_dwarf_abbrev_find+0x25>
	{
		return (DW_DLE_NO_ENTRY);
  8004209359:	b8 04 00 00 00       	mov    $0x4,%eax
  800420935e:	e9 0a 01 00 00       	jmpq   800420946d <_dwarf_abbrev_find+0x12f>
	}

	/* Load and search the abbrev table. */
	ds = _dwarf_find_section(".debug_abbrev");
  8004209363:	48 bf b8 fb 20 04 80 	movabs $0x800420fbb8,%rdi
  800420936a:	00 00 00 
  800420936d:	48 b8 9e d6 20 04 80 	movabs $0x800420d69e,%rax
  8004209374:	00 00 00 
  8004209377:	ff d0                	callq  *%rax
  8004209379:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	assert(ds != NULL);
  800420937d:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  8004209382:	75 35                	jne    80042093b9 <_dwarf_abbrev_find+0x7b>
  8004209384:	48 b9 ad fb 20 04 80 	movabs $0x800420fbad,%rcx
  800420938b:	00 00 00 
  800420938e:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209395:	00 00 00 
  8004209398:	be e5 01 00 00       	mov    $0x1e5,%esi
  800420939d:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  80042093a4:	00 00 00 
  80042093a7:	b8 00 00 00 00       	mov    $0x0,%eax
  80042093ac:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  80042093b3:	00 00 00 
  80042093b6:	41 ff d0             	callq  *%r8

	//TODO: We are starting offset from 0, however libdwarf logic
	//      is keeping a counter for current offset. Ok. let use
	//      that. I relent, but this will be done in Phase 2. :)
	//offset = 0; //cu->cu_abbrev_offset_cur;
	offset = cu.debug_abbrev_offset; //cu->cu_abbrev_offset_cur;
  80042093b9:	48 8b 45 20          	mov    0x20(%rbp),%rax
  80042093bd:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	while (offset < ds->ds_size) {
  80042093c1:	e9 8d 00 00 00       	jmpq   8004209453 <_dwarf_abbrev_find+0x115>
		ret = _dwarf_abbrev_parse(dbg, cu, &offset, abp, ds);
  80042093c6:	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
  80042093ca:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  80042093ce:	48 8d 75 e8          	lea    -0x18(%rbp),%rsi
  80042093d2:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  80042093d6:	48 8b 7d 10          	mov    0x10(%rbp),%rdi
  80042093da:	48 89 3c 24          	mov    %rdi,(%rsp)
  80042093de:	48 8b 7d 18          	mov    0x18(%rbp),%rdi
  80042093e2:	48 89 7c 24 08       	mov    %rdi,0x8(%rsp)
  80042093e7:	48 8b 7d 20          	mov    0x20(%rbp),%rdi
  80042093eb:	48 89 7c 24 10       	mov    %rdi,0x10(%rsp)
  80042093f0:	48 8b 7d 28          	mov    0x28(%rbp),%rdi
  80042093f4:	48 89 7c 24 18       	mov    %rdi,0x18(%rsp)
  80042093f9:	48 8b 7d 30          	mov    0x30(%rbp),%rdi
  80042093fd:	48 89 7c 24 20       	mov    %rdi,0x20(%rsp)
  8004209402:	48 8b 7d 38          	mov    0x38(%rbp),%rdi
  8004209406:	48 89 7c 24 28       	mov    %rdi,0x28(%rsp)
  800420940b:	48 8b 7d 40          	mov    0x40(%rbp),%rdi
  800420940f:	48 89 7c 24 30       	mov    %rdi,0x30(%rsp)
  8004209414:	48 89 c7             	mov    %rax,%rdi
  8004209417:	48 b8 bb 90 20 04 80 	movabs $0x80042090bb,%rax
  800420941e:	00 00 00 
  8004209421:	ff d0                	callq  *%rax
  8004209423:	89 45 f4             	mov    %eax,-0xc(%rbp)
		if (ret != DW_DLE_NONE)
  8004209426:	83 7d f4 00          	cmpl   $0x0,-0xc(%rbp)
  800420942a:	74 05                	je     8004209431 <_dwarf_abbrev_find+0xf3>
			return (ret);
  800420942c:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420942f:	eb 3c                	jmp    800420946d <_dwarf_abbrev_find+0x12f>
		if (abp->ab_entry == entry) {
  8004209431:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004209435:	48 8b 00             	mov    (%rax),%rax
  8004209438:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420943c:	75 07                	jne    8004209445 <_dwarf_abbrev_find+0x107>
			//cu->cu_abbrev_offset_cur = offset;
			return DW_DLE_NONE;
  800420943e:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209443:	eb 28                	jmp    800420946d <_dwarf_abbrev_find+0x12f>
		}
		if (abp->ab_entry == 0) {
  8004209445:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  8004209449:	48 8b 00             	mov    (%rax),%rax
  800420944c:	48 85 c0             	test   %rax,%rax
  800420944f:	75 02                	jne    8004209453 <_dwarf_abbrev_find+0x115>
			//cu->cu_abbrev_offset_cur = offset;
			//cu->cu_abbrev_loaded = 1;
			break;
  8004209451:	eb 15                	jmp    8004209468 <_dwarf_abbrev_find+0x12a>
	//TODO: We are starting offset from 0, however libdwarf logic
	//      is keeping a counter for current offset. Ok. let use
	//      that. I relent, but this will be done in Phase 2. :)
	//offset = 0; //cu->cu_abbrev_offset_cur;
	offset = cu.debug_abbrev_offset; //cu->cu_abbrev_offset_cur;
	while (offset < ds->ds_size) {
  8004209453:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  8004209457:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420945b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420945f:	48 39 c2             	cmp    %rax,%rdx
  8004209462:	0f 87 5e ff ff ff    	ja     80042093c6 <_dwarf_abbrev_find+0x88>
			//cu->cu_abbrev_loaded = 1;
			break;
		}
	}

	return DW_DLE_NO_ENTRY;
  8004209468:	b8 04 00 00 00       	mov    $0x4,%eax
}
  800420946d:	c9                   	leaveq 
  800420946e:	c3                   	retq   

000000800420946f <_dwarf_attr_init>:

//Return 0 on success
int
_dwarf_attr_init(Dwarf_Debug dbg, uint64_t *offsetp, Dwarf_CU *cu, Dwarf_Die *ret_die, Dwarf_AttrDef *ad,
		 uint64_t form, int indirect)
{
  800420946f:	55                   	push   %rbp
  8004209470:	48 89 e5             	mov    %rsp,%rbp
  8004209473:	48 81 ec d0 00 00 00 	sub    $0xd0,%rsp
  800420947a:	48 89 bd 68 ff ff ff 	mov    %rdi,-0x98(%rbp)
  8004209481:	48 89 b5 60 ff ff ff 	mov    %rsi,-0xa0(%rbp)
  8004209488:	48 89 95 58 ff ff ff 	mov    %rdx,-0xa8(%rbp)
  800420948f:	48 89 8d 50 ff ff ff 	mov    %rcx,-0xb0(%rbp)
  8004209496:	4c 89 85 48 ff ff ff 	mov    %r8,-0xb8(%rbp)
  800420949d:	4c 89 8d 40 ff ff ff 	mov    %r9,-0xc0(%rbp)
	struct _Dwarf_Attribute atref;
	Dwarf_Section *str;
	int ret;
	Dwarf_Section *ds = _dwarf_find_section(".debug_info");
  80042094a4:	48 bf c6 fb 20 04 80 	movabs $0x800420fbc6,%rdi
  80042094ab:	00 00 00 
  80042094ae:	48 b8 9e d6 20 04 80 	movabs $0x800420d69e,%rax
  80042094b5:	00 00 00 
  80042094b8:	ff d0                	callq  *%rax
  80042094ba:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	uint8_t *ds_data = (uint8_t *)ds->ds_data; //(uint8_t *)dbg->dbg_info_offset_elf;
  80042094be:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042094c2:	48 8b 40 08          	mov    0x8(%rax),%rax
  80042094c6:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	uint8_t dwarf_size = cu->cu_dwarf_size;
  80042094ca:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  80042094d1:	0f b6 40 19          	movzbl 0x19(%rax),%eax
  80042094d5:	88 45 e7             	mov    %al,-0x19(%rbp)

	ret = DW_DLE_NONE;
  80042094d8:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
	memset(&atref, 0, sizeof(atref));
  80042094df:	48 8d 85 70 ff ff ff 	lea    -0x90(%rbp),%rax
  80042094e6:	ba 60 00 00 00       	mov    $0x60,%edx
  80042094eb:	be 00 00 00 00       	mov    $0x0,%esi
  80042094f0:	48 89 c7             	mov    %rax,%rdi
  80042094f3:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  80042094fa:	00 00 00 
  80042094fd:	ff d0                	callq  *%rax
	atref.at_die = ret_die;
  80042094ff:	48 8b 85 50 ff ff ff 	mov    -0xb0(%rbp),%rax
  8004209506:	48 89 85 70 ff ff ff 	mov    %rax,-0x90(%rbp)
	atref.at_attrib = ad->ad_attrib;
  800420950d:	48 8b 85 48 ff ff ff 	mov    -0xb8(%rbp),%rax
  8004209514:	48 8b 00             	mov    (%rax),%rax
  8004209517:	48 89 45 80          	mov    %rax,-0x80(%rbp)
	atref.at_form = ad->ad_form;
  800420951b:	48 8b 85 48 ff ff ff 	mov    -0xb8(%rbp),%rax
  8004209522:	48 8b 40 08          	mov    0x8(%rax),%rax
  8004209526:	48 89 45 88          	mov    %rax,-0x78(%rbp)
	atref.at_indirect = indirect;
  800420952a:	8b 45 10             	mov    0x10(%rbp),%eax
  800420952d:	89 45 90             	mov    %eax,-0x70(%rbp)
	atref.at_ld = NULL;
  8004209530:	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
  8004209537:	00 

	switch (form) {
  8004209538:	48 83 bd 40 ff ff ff 	cmpq   $0x20,-0xc0(%rbp)
  800420953f:	20 
  8004209540:	0f 87 82 04 00 00    	ja     80042099c8 <_dwarf_attr_init+0x559>
  8004209546:	48 8b 85 40 ff ff ff 	mov    -0xc0(%rbp),%rax
  800420954d:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  8004209554:	00 
  8004209555:	48 b8 f0 fb 20 04 80 	movabs $0x800420fbf0,%rax
  800420955c:	00 00 00 
  800420955f:	48 01 d0             	add    %rdx,%rax
  8004209562:	48 8b 00             	mov    (%rax),%rax
  8004209565:	ff e0                	jmpq   *%rax
	case DW_FORM_addr:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, cu->addr_size);
  8004209567:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420956e:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004209572:	48 8b 95 58 ff ff ff 	mov    -0xa8(%rbp),%rdx
  8004209579:	0f b6 52 0a          	movzbl 0xa(%rdx),%edx
  800420957d:	0f b6 d2             	movzbl %dl,%edx
  8004209580:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209587:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  800420958b:	48 89 cf             	mov    %rcx,%rdi
  800420958e:	ff d0                	callq  *%rax
  8004209590:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  8004209594:	e9 37 04 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_block:
	case DW_FORM_exprloc:
		atref.u[0].u64 = _dwarf_read_uleb128(ds_data, offsetp);
  8004209599:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  80042095a0:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042095a4:	48 89 d6             	mov    %rdx,%rsi
  80042095a7:	48 89 c7             	mov    %rax,%rdi
  80042095aa:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  80042095b1:	00 00 00 
  80042095b4:	ff d0                	callq  *%rax
  80042095b6:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		atref.u[1].u8p = (uint8_t*)_dwarf_read_block(ds_data, offsetp, atref.u[0].u64);
  80042095ba:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  80042095be:	48 8b 8d 60 ff ff ff 	mov    -0xa0(%rbp),%rcx
  80042095c5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042095c9:	48 89 ce             	mov    %rcx,%rsi
  80042095cc:	48 89 c7             	mov    %rax,%rdi
  80042095cf:	48 b8 e6 8c 20 04 80 	movabs $0x8004208ce6,%rax
  80042095d6:	00 00 00 
  80042095d9:	ff d0                	callq  *%rax
  80042095db:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
		break;
  80042095df:	e9 ec 03 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_block1:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, 1);
  80042095e4:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042095eb:	48 8b 40 18          	mov    0x18(%rax),%rax
  80042095ef:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  80042095f6:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  80042095fa:	ba 01 00 00 00       	mov    $0x1,%edx
  80042095ff:	48 89 cf             	mov    %rcx,%rdi
  8004209602:	ff d0                	callq  *%rax
  8004209604:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		atref.u[1].u8p = (uint8_t*)_dwarf_read_block(ds_data, offsetp, atref.u[0].u64);
  8004209608:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  800420960c:	48 8b 8d 60 ff ff ff 	mov    -0xa0(%rbp),%rcx
  8004209613:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209617:	48 89 ce             	mov    %rcx,%rsi
  800420961a:	48 89 c7             	mov    %rax,%rdi
  800420961d:	48 b8 e6 8c 20 04 80 	movabs $0x8004208ce6,%rax
  8004209624:	00 00 00 
  8004209627:	ff d0                	callq  *%rax
  8004209629:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
		break;
  800420962d:	e9 9e 03 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_block2:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, 2);
  8004209632:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004209639:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420963d:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209644:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8004209648:	ba 02 00 00 00       	mov    $0x2,%edx
  800420964d:	48 89 cf             	mov    %rcx,%rdi
  8004209650:	ff d0                	callq  *%rax
  8004209652:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		atref.u[1].u8p = (uint8_t*)_dwarf_read_block(ds_data, offsetp, atref.u[0].u64);
  8004209656:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  800420965a:	48 8b 8d 60 ff ff ff 	mov    -0xa0(%rbp),%rcx
  8004209661:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209665:	48 89 ce             	mov    %rcx,%rsi
  8004209668:	48 89 c7             	mov    %rax,%rdi
  800420966b:	48 b8 e6 8c 20 04 80 	movabs $0x8004208ce6,%rax
  8004209672:	00 00 00 
  8004209675:	ff d0                	callq  *%rax
  8004209677:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
		break;
  800420967b:	e9 50 03 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_block4:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, 4);
  8004209680:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004209687:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420968b:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209692:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8004209696:	ba 04 00 00 00       	mov    $0x4,%edx
  800420969b:	48 89 cf             	mov    %rcx,%rdi
  800420969e:	ff d0                	callq  *%rax
  80042096a0:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		atref.u[1].u8p = (uint8_t*)_dwarf_read_block(ds_data, offsetp, atref.u[0].u64);
  80042096a4:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  80042096a8:	48 8b 8d 60 ff ff ff 	mov    -0xa0(%rbp),%rcx
  80042096af:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042096b3:	48 89 ce             	mov    %rcx,%rsi
  80042096b6:	48 89 c7             	mov    %rax,%rdi
  80042096b9:	48 b8 e6 8c 20 04 80 	movabs $0x8004208ce6,%rax
  80042096c0:	00 00 00 
  80042096c3:	ff d0                	callq  *%rax
  80042096c5:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
		break;
  80042096c9:	e9 02 03 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_data1:
	case DW_FORM_flag:
	case DW_FORM_ref1:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, 1);
  80042096ce:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042096d5:	48 8b 40 18          	mov    0x18(%rax),%rax
  80042096d9:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  80042096e0:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  80042096e4:	ba 01 00 00 00       	mov    $0x1,%edx
  80042096e9:	48 89 cf             	mov    %rcx,%rdi
  80042096ec:	ff d0                	callq  *%rax
  80042096ee:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  80042096f2:	e9 d9 02 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_data2:
	case DW_FORM_ref2:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, 2);
  80042096f7:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042096fe:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004209702:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209709:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  800420970d:	ba 02 00 00 00       	mov    $0x2,%edx
  8004209712:	48 89 cf             	mov    %rcx,%rdi
  8004209715:	ff d0                	callq  *%rax
  8004209717:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  800420971b:	e9 b0 02 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_data4:
	case DW_FORM_ref4:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, 4);
  8004209720:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004209727:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420972b:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209732:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8004209736:	ba 04 00 00 00       	mov    $0x4,%edx
  800420973b:	48 89 cf             	mov    %rcx,%rdi
  800420973e:	ff d0                	callq  *%rax
  8004209740:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  8004209744:	e9 87 02 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_data8:
	case DW_FORM_ref8:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, 8);
  8004209749:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004209750:	48 8b 40 18          	mov    0x18(%rax),%rax
  8004209754:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  800420975b:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  800420975f:	ba 08 00 00 00       	mov    $0x8,%edx
  8004209764:	48 89 cf             	mov    %rcx,%rdi
  8004209767:	ff d0                	callq  *%rax
  8004209769:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  800420976d:	e9 5e 02 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_indirect:
		form = _dwarf_read_uleb128(ds_data, offsetp);
  8004209772:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  8004209779:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420977d:	48 89 d6             	mov    %rdx,%rsi
  8004209780:	48 89 c7             	mov    %rax,%rdi
  8004209783:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  800420978a:	00 00 00 
  800420978d:	ff d0                	callq  *%rax
  800420978f:	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
		return (_dwarf_attr_init(dbg, offsetp, cu, ret_die, ad, form, 1));
  8004209796:	4c 8b 85 40 ff ff ff 	mov    -0xc0(%rbp),%r8
  800420979d:	48 8b bd 48 ff ff ff 	mov    -0xb8(%rbp),%rdi
  80042097a4:	48 8b 8d 50 ff ff ff 	mov    -0xb0(%rbp),%rcx
  80042097ab:	48 8b 95 58 ff ff ff 	mov    -0xa8(%rbp),%rdx
  80042097b2:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  80042097b9:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042097c0:	c7 04 24 01 00 00 00 	movl   $0x1,(%rsp)
  80042097c7:	4d 89 c1             	mov    %r8,%r9
  80042097ca:	49 89 f8             	mov    %rdi,%r8
  80042097cd:	48 89 c7             	mov    %rax,%rdi
  80042097d0:	48 b8 6f 94 20 04 80 	movabs $0x800420946f,%rax
  80042097d7:	00 00 00 
  80042097da:	ff d0                	callq  *%rax
  80042097dc:	e9 1d 03 00 00       	jmpq   8004209afe <_dwarf_attr_init+0x68f>
	case DW_FORM_ref_addr:
		if (cu->version == 2)
  80042097e1:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  80042097e8:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  80042097ec:	66 83 f8 02          	cmp    $0x2,%ax
  80042097f0:	75 2f                	jne    8004209821 <_dwarf_attr_init+0x3b2>
			atref.u[0].u64 = dbg->read(ds_data, offsetp, cu->addr_size);
  80042097f2:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042097f9:	48 8b 40 18          	mov    0x18(%rax),%rax
  80042097fd:	48 8b 95 58 ff ff ff 	mov    -0xa8(%rbp),%rdx
  8004209804:	0f b6 52 0a          	movzbl 0xa(%rdx),%edx
  8004209808:	0f b6 d2             	movzbl %dl,%edx
  800420980b:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209812:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8004209816:	48 89 cf             	mov    %rcx,%rdi
  8004209819:	ff d0                	callq  *%rax
  800420981b:	48 89 45 98          	mov    %rax,-0x68(%rbp)
  800420981f:	eb 39                	jmp    800420985a <_dwarf_attr_init+0x3eb>
		else if (cu->version == 3)
  8004209821:	48 8b 85 58 ff ff ff 	mov    -0xa8(%rbp),%rax
  8004209828:	0f b7 40 08          	movzwl 0x8(%rax),%eax
  800420982c:	66 83 f8 03          	cmp    $0x3,%ax
  8004209830:	75 28                	jne    800420985a <_dwarf_attr_init+0x3eb>
			atref.u[0].u64 = dbg->read(ds_data, offsetp, dwarf_size);
  8004209832:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004209839:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420983d:	0f b6 55 e7          	movzbl -0x19(%rbp),%edx
  8004209841:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209848:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  800420984c:	48 89 cf             	mov    %rcx,%rdi
  800420984f:	ff d0                	callq  *%rax
  8004209851:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  8004209855:	e9 76 01 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
  800420985a:	e9 71 01 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_ref_udata:
	case DW_FORM_udata:
		atref.u[0].u64 = _dwarf_read_uleb128(ds_data, offsetp);
  800420985f:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  8004209866:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420986a:	48 89 d6             	mov    %rdx,%rsi
  800420986d:	48 89 c7             	mov    %rax,%rdi
  8004209870:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  8004209877:	00 00 00 
  800420987a:	ff d0                	callq  *%rax
  800420987c:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  8004209880:	e9 4b 01 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_sdata:
		atref.u[0].s64 = _dwarf_read_sleb128(ds_data, offsetp);
  8004209885:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  800420988c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209890:	48 89 d6             	mov    %rdx,%rsi
  8004209893:	48 89 c7             	mov    %rax,%rdi
  8004209896:	48 b8 35 8a 20 04 80 	movabs $0x8004208a35,%rax
  800420989d:	00 00 00 
  80042098a0:	ff d0                	callq  *%rax
  80042098a2:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  80042098a6:	e9 25 01 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_sec_offset:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, dwarf_size);
  80042098ab:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  80042098b2:	48 8b 40 18          	mov    0x18(%rax),%rax
  80042098b6:	0f b6 55 e7          	movzbl -0x19(%rbp),%edx
  80042098ba:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  80042098c1:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  80042098c5:	48 89 cf             	mov    %rcx,%rdi
  80042098c8:	ff d0                	callq  *%rax
  80042098ca:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  80042098ce:	e9 fd 00 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_string:
		atref.u[0].s =(char*) _dwarf_read_string(ds_data, (uint64_t)ds->ds_size, offsetp);
  80042098d3:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  80042098d7:	48 8b 48 18          	mov    0x18(%rax),%rcx
  80042098db:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  80042098e2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042098e6:	48 89 ce             	mov    %rcx,%rsi
  80042098e9:	48 89 c7             	mov    %rax,%rdi
  80042098ec:	48 b8 57 8c 20 04 80 	movabs $0x8004208c57,%rax
  80042098f3:	00 00 00 
  80042098f6:	ff d0                	callq  *%rax
  80042098f8:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		break;
  80042098fc:	e9 cf 00 00 00       	jmpq   80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_strp:
		atref.u[0].u64 = dbg->read(ds_data, offsetp, dwarf_size);
  8004209901:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  8004209908:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420990c:	0f b6 55 e7          	movzbl -0x19(%rbp),%edx
  8004209910:	48 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%rsi
  8004209917:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  800420991b:	48 89 cf             	mov    %rcx,%rdi
  800420991e:	ff d0                	callq  *%rax
  8004209920:	48 89 45 98          	mov    %rax,-0x68(%rbp)
		str = _dwarf_find_section(".debug_str");
  8004209924:	48 bf d2 fb 20 04 80 	movabs $0x800420fbd2,%rdi
  800420992b:	00 00 00 
  800420992e:	48 b8 9e d6 20 04 80 	movabs $0x800420d69e,%rax
  8004209935:	00 00 00 
  8004209938:	ff d0                	callq  *%rax
  800420993a:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
		assert(str != NULL);
  800420993e:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  8004209943:	75 35                	jne    800420997a <_dwarf_attr_init+0x50b>
  8004209945:	48 b9 dd fb 20 04 80 	movabs $0x800420fbdd,%rcx
  800420994c:	00 00 00 
  800420994f:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209956:	00 00 00 
  8004209959:	be 51 02 00 00       	mov    $0x251,%esi
  800420995e:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004209965:	00 00 00 
  8004209968:	b8 00 00 00 00       	mov    $0x0,%eax
  800420996d:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209974:	00 00 00 
  8004209977:	41 ff d0             	callq  *%r8
		//atref.u[1].s = (char *)(elf_base_ptr + str->sh_offset) + atref.u[0].u64;
		atref.u[1].s = (char *)str->ds_data + atref.u[0].u64;
  800420997a:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420997e:	48 8b 50 08          	mov    0x8(%rax),%rdx
  8004209982:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004209986:	48 01 d0             	add    %rdx,%rax
  8004209989:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
		break;
  800420998d:	eb 41                	jmp    80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_ref_sig8:
		atref.u[0].u64 = 8;
  800420998f:	48 c7 45 98 08 00 00 	movq   $0x8,-0x68(%rbp)
  8004209996:	00 
		atref.u[1].u8p = (uint8_t*)(_dwarf_read_block(ds_data, offsetp, atref.u[0].u64));
  8004209997:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  800420999b:	48 8b 8d 60 ff ff ff 	mov    -0xa0(%rbp),%rcx
  80042099a2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  80042099a6:	48 89 ce             	mov    %rcx,%rsi
  80042099a9:	48 89 c7             	mov    %rax,%rdi
  80042099ac:	48 b8 e6 8c 20 04 80 	movabs $0x8004208ce6,%rax
  80042099b3:	00 00 00 
  80042099b6:	ff d0                	callq  *%rax
  80042099b8:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
		break;
  80042099bc:	eb 12                	jmp    80042099d0 <_dwarf_attr_init+0x561>
	case DW_FORM_flag_present:
		/* This form has no value encoded in the DIE. */
		atref.u[0].u64 = 1;
  80042099be:	48 c7 45 98 01 00 00 	movq   $0x1,-0x68(%rbp)
  80042099c5:	00 
		break;
  80042099c6:	eb 08                	jmp    80042099d0 <_dwarf_attr_init+0x561>
	default:
		//DWARF_SET_ERROR(dbg, error, DW_DLE_ATTR_FORM_BAD);
		ret = DW_DLE_ATTR_FORM_BAD;
  80042099c8:	c7 45 fc 0e 00 00 00 	movl   $0xe,-0x4(%rbp)
		break;
  80042099cf:	90                   	nop
	}

	if (ret == DW_DLE_NONE) {
  80042099d0:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  80042099d4:	0f 85 21 01 00 00    	jne    8004209afb <_dwarf_attr_init+0x68c>
		if (form == DW_FORM_block || form == DW_FORM_block1 ||
  80042099da:	48 83 bd 40 ff ff ff 	cmpq   $0x9,-0xc0(%rbp)
  80042099e1:	09 
  80042099e2:	74 1e                	je     8004209a02 <_dwarf_attr_init+0x593>
  80042099e4:	48 83 bd 40 ff ff ff 	cmpq   $0xa,-0xc0(%rbp)
  80042099eb:	0a 
  80042099ec:	74 14                	je     8004209a02 <_dwarf_attr_init+0x593>
  80042099ee:	48 83 bd 40 ff ff ff 	cmpq   $0x3,-0xc0(%rbp)
  80042099f5:	03 
  80042099f6:	74 0a                	je     8004209a02 <_dwarf_attr_init+0x593>
		    form == DW_FORM_block2 || form == DW_FORM_block4) {
  80042099f8:	48 83 bd 40 ff ff ff 	cmpq   $0x4,-0xc0(%rbp)
  80042099ff:	04 
  8004209a00:	75 10                	jne    8004209a12 <_dwarf_attr_init+0x5a3>
			atref.at_block.bl_len = atref.u[0].u64;
  8004209a02:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  8004209a06:	48 89 45 a8          	mov    %rax,-0x58(%rbp)
			atref.at_block.bl_data = atref.u[1].u8p;
  8004209a0a:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  8004209a0e:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
		}
		//ret = _dwarf_attr_add(die, &atref, NULL, error);
		if (atref.at_attrib == DW_AT_name) {
  8004209a12:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  8004209a16:	48 83 f8 03          	cmp    $0x3,%rax
  8004209a1a:	75 39                	jne    8004209a55 <_dwarf_attr_init+0x5e6>
			switch (atref.at_form) {
  8004209a1c:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  8004209a20:	48 83 f8 08          	cmp    $0x8,%rax
  8004209a24:	74 1c                	je     8004209a42 <_dwarf_attr_init+0x5d3>
  8004209a26:	48 83 f8 0e          	cmp    $0xe,%rax
  8004209a2a:	74 02                	je     8004209a2e <_dwarf_attr_init+0x5bf>
				break;
			case DW_FORM_string:
				ret_die->die_name = atref.u[0].s;
				break;
			default:
				break;
  8004209a2c:	eb 27                	jmp    8004209a55 <_dwarf_attr_init+0x5e6>
		}
		//ret = _dwarf_attr_add(die, &atref, NULL, error);
		if (atref.at_attrib == DW_AT_name) {
			switch (atref.at_form) {
			case DW_FORM_strp:
				ret_die->die_name = atref.u[1].s;
  8004209a2e:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  8004209a32:	48 8b 85 50 ff ff ff 	mov    -0xb0(%rbp),%rax
  8004209a39:	48 89 90 50 03 00 00 	mov    %rdx,0x350(%rax)
				break;
  8004209a40:	eb 13                	jmp    8004209a55 <_dwarf_attr_init+0x5e6>
			case DW_FORM_string:
				ret_die->die_name = atref.u[0].s;
  8004209a42:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  8004209a46:	48 8b 85 50 ff ff ff 	mov    -0xb0(%rbp),%rax
  8004209a4d:	48 89 90 50 03 00 00 	mov    %rdx,0x350(%rax)
				break;
  8004209a54:	90                   	nop
			default:
				break;
			}
		}
		ret_die->die_attr[ret_die->die_attr_count++] = atref;
  8004209a55:	48 8b 85 50 ff ff ff 	mov    -0xb0(%rbp),%rax
  8004209a5c:	0f b6 80 58 03 00 00 	movzbl 0x358(%rax),%eax
  8004209a63:	8d 48 01             	lea    0x1(%rax),%ecx
  8004209a66:	48 8b 95 50 ff ff ff 	mov    -0xb0(%rbp),%rdx
  8004209a6d:	88 8a 58 03 00 00    	mov    %cl,0x358(%rdx)
  8004209a73:	0f b6 c0             	movzbl %al,%eax
  8004209a76:	48 8b 8d 50 ff ff ff 	mov    -0xb0(%rbp),%rcx
  8004209a7d:	48 63 d0             	movslq %eax,%rdx
  8004209a80:	48 89 d0             	mov    %rdx,%rax
  8004209a83:	48 01 c0             	add    %rax,%rax
  8004209a86:	48 01 d0             	add    %rdx,%rax
  8004209a89:	48 c1 e0 05          	shl    $0x5,%rax
  8004209a8d:	48 01 c8             	add    %rcx,%rax
  8004209a90:	48 05 70 03 00 00    	add    $0x370,%rax
  8004209a96:	48 8b 95 70 ff ff ff 	mov    -0x90(%rbp),%rdx
  8004209a9d:	48 89 10             	mov    %rdx,(%rax)
  8004209aa0:	48 8b 95 78 ff ff ff 	mov    -0x88(%rbp),%rdx
  8004209aa7:	48 89 50 08          	mov    %rdx,0x8(%rax)
  8004209aab:	48 8b 55 80          	mov    -0x80(%rbp),%rdx
  8004209aaf:	48 89 50 10          	mov    %rdx,0x10(%rax)
  8004209ab3:	48 8b 55 88          	mov    -0x78(%rbp),%rdx
  8004209ab7:	48 89 50 18          	mov    %rdx,0x18(%rax)
  8004209abb:	48 8b 55 90          	mov    -0x70(%rbp),%rdx
  8004209abf:	48 89 50 20          	mov    %rdx,0x20(%rax)
  8004209ac3:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  8004209ac7:	48 89 50 28          	mov    %rdx,0x28(%rax)
  8004209acb:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  8004209acf:	48 89 50 30          	mov    %rdx,0x30(%rax)
  8004209ad3:	48 8b 55 a8          	mov    -0x58(%rbp),%rdx
  8004209ad7:	48 89 50 38          	mov    %rdx,0x38(%rax)
  8004209adb:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  8004209adf:	48 89 50 40          	mov    %rdx,0x40(%rax)
  8004209ae3:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  8004209ae7:	48 89 50 48          	mov    %rdx,0x48(%rax)
  8004209aeb:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  8004209aef:	48 89 50 50          	mov    %rdx,0x50(%rax)
  8004209af3:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  8004209af7:	48 89 50 58          	mov    %rdx,0x58(%rax)
	}

	return (ret);
  8004209afb:	8b 45 fc             	mov    -0x4(%rbp),%eax
}
  8004209afe:	c9                   	leaveq 
  8004209aff:	c3                   	retq   

0000008004209b00 <dwarf_search_die_within_cu>:

int
dwarf_search_die_within_cu(Dwarf_Debug dbg, Dwarf_CU cu, uint64_t offset, Dwarf_Die *ret_die, int search_sibling)
{
  8004209b00:	55                   	push   %rbp
  8004209b01:	48 89 e5             	mov    %rsp,%rbp
  8004209b04:	48 81 ec d0 03 00 00 	sub    $0x3d0,%rsp
  8004209b0b:	48 89 bd 88 fc ff ff 	mov    %rdi,-0x378(%rbp)
  8004209b12:	48 89 b5 80 fc ff ff 	mov    %rsi,-0x380(%rbp)
  8004209b19:	48 89 95 78 fc ff ff 	mov    %rdx,-0x388(%rbp)
  8004209b20:	89 8d 74 fc ff ff    	mov    %ecx,-0x38c(%rbp)
	uint64_t abnum;
	uint64_t die_offset;
	int ret, level;
	int i;

	assert(dbg);
  8004209b26:	48 83 bd 88 fc ff ff 	cmpq   $0x0,-0x378(%rbp)
  8004209b2d:	00 
  8004209b2e:	75 35                	jne    8004209b65 <dwarf_search_die_within_cu+0x65>
  8004209b30:	48 b9 f8 fc 20 04 80 	movabs $0x800420fcf8,%rcx
  8004209b37:	00 00 00 
  8004209b3a:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209b41:	00 00 00 
  8004209b44:	be 86 02 00 00       	mov    $0x286,%esi
  8004209b49:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004209b50:	00 00 00 
  8004209b53:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209b58:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209b5f:	00 00 00 
  8004209b62:	41 ff d0             	callq  *%r8
	//assert(cu);
	assert(ret_die);
  8004209b65:	48 83 bd 78 fc ff ff 	cmpq   $0x0,-0x388(%rbp)
  8004209b6c:	00 
  8004209b6d:	75 35                	jne    8004209ba4 <dwarf_search_die_within_cu+0xa4>
  8004209b6f:	48 b9 fc fc 20 04 80 	movabs $0x800420fcfc,%rcx
  8004209b76:	00 00 00 
  8004209b79:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209b80:	00 00 00 
  8004209b83:	be 88 02 00 00       	mov    $0x288,%esi
  8004209b88:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004209b8f:	00 00 00 
  8004209b92:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209b97:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209b9e:	00 00 00 
  8004209ba1:	41 ff d0             	callq  *%r8

	level = 1;
  8004209ba4:	c7 45 fc 01 00 00 00 	movl   $0x1,-0x4(%rbp)

	while (offset < cu.cu_next_offset && offset < dbg->dbg_info_size) {
  8004209bab:	e9 17 02 00 00       	jmpq   8004209dc7 <dwarf_search_die_within_cu+0x2c7>

		die_offset = offset;
  8004209bb0:	48 8b 85 80 fc ff ff 	mov    -0x380(%rbp),%rax
  8004209bb7:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

		abnum = _dwarf_read_uleb128((uint8_t *)dbg->dbg_info_offset_elf, &offset);
  8004209bbb:	48 8b 85 88 fc ff ff 	mov    -0x378(%rbp),%rax
  8004209bc2:	48 8b 40 08          	mov    0x8(%rax),%rax
  8004209bc6:	48 8d 95 80 fc ff ff 	lea    -0x380(%rbp),%rdx
  8004209bcd:	48 89 d6             	mov    %rdx,%rsi
  8004209bd0:	48 89 c7             	mov    %rax,%rdi
  8004209bd3:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  8004209bda:	00 00 00 
  8004209bdd:	ff d0                	callq  *%rax
  8004209bdf:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

		if (abnum == 0) {
  8004209be3:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004209be8:	75 22                	jne    8004209c0c <dwarf_search_die_within_cu+0x10c>
			if (level == 0 || !search_sibling) {
  8004209bea:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  8004209bee:	74 09                	je     8004209bf9 <dwarf_search_die_within_cu+0xf9>
  8004209bf0:	83 bd 74 fc ff ff 00 	cmpl   $0x0,-0x38c(%rbp)
  8004209bf7:	75 0a                	jne    8004209c03 <dwarf_search_die_within_cu+0x103>
				//No more entry
				return (DW_DLE_NO_ENTRY);
  8004209bf9:	b8 04 00 00 00       	mov    $0x4,%eax
  8004209bfe:	e9 f4 01 00 00       	jmpq   8004209df7 <dwarf_search_die_within_cu+0x2f7>
			}
			/*
			 * Return to previous DIE level.
			 */
			level--;
  8004209c03:	83 6d fc 01          	subl   $0x1,-0x4(%rbp)
			continue;
  8004209c07:	e9 bb 01 00 00       	jmpq   8004209dc7 <dwarf_search_die_within_cu+0x2c7>
		}

		if ((ret = _dwarf_abbrev_find(dbg, cu, abnum, &ab)) != DW_DLE_NONE)
  8004209c0c:	48 8d 95 b0 fc ff ff 	lea    -0x350(%rbp),%rdx
  8004209c13:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8004209c17:	48 8b 85 88 fc ff ff 	mov    -0x378(%rbp),%rax
  8004209c1e:	48 8b 75 10          	mov    0x10(%rbp),%rsi
  8004209c22:	48 89 34 24          	mov    %rsi,(%rsp)
  8004209c26:	48 8b 75 18          	mov    0x18(%rbp),%rsi
  8004209c2a:	48 89 74 24 08       	mov    %rsi,0x8(%rsp)
  8004209c2f:	48 8b 75 20          	mov    0x20(%rbp),%rsi
  8004209c33:	48 89 74 24 10       	mov    %rsi,0x10(%rsp)
  8004209c38:	48 8b 75 28          	mov    0x28(%rbp),%rsi
  8004209c3c:	48 89 74 24 18       	mov    %rsi,0x18(%rsp)
  8004209c41:	48 8b 75 30          	mov    0x30(%rbp),%rsi
  8004209c45:	48 89 74 24 20       	mov    %rsi,0x20(%rsp)
  8004209c4a:	48 8b 75 38          	mov    0x38(%rbp),%rsi
  8004209c4e:	48 89 74 24 28       	mov    %rsi,0x28(%rsp)
  8004209c53:	48 8b 75 40          	mov    0x40(%rbp),%rsi
  8004209c57:	48 89 74 24 30       	mov    %rsi,0x30(%rsp)
  8004209c5c:	48 89 ce             	mov    %rcx,%rsi
  8004209c5f:	48 89 c7             	mov    %rax,%rdi
  8004209c62:	48 b8 3e 93 20 04 80 	movabs $0x800420933e,%rax
  8004209c69:	00 00 00 
  8004209c6c:	ff d0                	callq  *%rax
  8004209c6e:	89 45 e4             	mov    %eax,-0x1c(%rbp)
  8004209c71:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  8004209c75:	74 08                	je     8004209c7f <dwarf_search_die_within_cu+0x17f>
			return (ret);
  8004209c77:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  8004209c7a:	e9 78 01 00 00       	jmpq   8004209df7 <dwarf_search_die_within_cu+0x2f7>
		ret_die->die_offset = die_offset;
  8004209c7f:	48 8b 85 78 fc ff ff 	mov    -0x388(%rbp),%rax
  8004209c86:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  8004209c8a:	48 89 10             	mov    %rdx,(%rax)
		ret_die->die_abnum  = abnum;
  8004209c8d:	48 8b 85 78 fc ff ff 	mov    -0x388(%rbp),%rax
  8004209c94:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  8004209c98:	48 89 50 10          	mov    %rdx,0x10(%rax)
		ret_die->die_ab  = ab;
  8004209c9c:	48 8b 85 78 fc ff ff 	mov    -0x388(%rbp),%rax
  8004209ca3:	48 8d 78 20          	lea    0x20(%rax),%rdi
  8004209ca7:	48 8d 95 b0 fc ff ff 	lea    -0x350(%rbp),%rdx
  8004209cae:	b8 66 00 00 00       	mov    $0x66,%eax
  8004209cb3:	48 89 d6             	mov    %rdx,%rsi
  8004209cb6:	48 89 c1             	mov    %rax,%rcx
  8004209cb9:	f3 48 a5             	rep movsq %ds:(%rsi),%es:(%rdi)
		ret_die->die_attr_count = 0;
  8004209cbc:	48 8b 85 78 fc ff ff 	mov    -0x388(%rbp),%rax
  8004209cc3:	c6 80 58 03 00 00 00 	movb   $0x0,0x358(%rax)
		ret_die->die_tag = ab.ab_tag;
  8004209cca:	48 8b 95 b8 fc ff ff 	mov    -0x348(%rbp),%rdx
  8004209cd1:	48 8b 85 78 fc ff ff 	mov    -0x388(%rbp),%rax
  8004209cd8:	48 89 50 18          	mov    %rdx,0x18(%rax)
		//ret_die->die_cu  = cu;
		//ret_die->die_dbg = cu->cu_dbg;

		for(i=0; i < ab.ab_atnum; i++)
  8004209cdc:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%rbp)
  8004209ce3:	e9 8e 00 00 00       	jmpq   8004209d76 <dwarf_search_die_within_cu+0x276>
		{
			if ((ret = _dwarf_attr_init(dbg, &offset, &cu, ret_die, &ab.ab_attrdef[i], ab.ab_attrdef[i].ad_form, 0)) != DW_DLE_NONE)
  8004209ce8:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8004209ceb:	48 63 d0             	movslq %eax,%rdx
  8004209cee:	48 89 d0             	mov    %rdx,%rax
  8004209cf1:	48 01 c0             	add    %rax,%rax
  8004209cf4:	48 01 d0             	add    %rdx,%rax
  8004209cf7:	48 c1 e0 03          	shl    $0x3,%rax
  8004209cfb:	48 01 e8             	add    %rbp,%rax
  8004209cfe:	48 2d 18 03 00 00    	sub    $0x318,%rax
  8004209d04:	48 8b 08             	mov    (%rax),%rcx
  8004209d07:	48 8d b5 b0 fc ff ff 	lea    -0x350(%rbp),%rsi
  8004209d0e:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8004209d11:	48 63 d0             	movslq %eax,%rdx
  8004209d14:	48 89 d0             	mov    %rdx,%rax
  8004209d17:	48 01 c0             	add    %rax,%rax
  8004209d1a:	48 01 d0             	add    %rdx,%rax
  8004209d1d:	48 c1 e0 03          	shl    $0x3,%rax
  8004209d21:	48 83 c0 30          	add    $0x30,%rax
  8004209d25:	48 8d 3c 06          	lea    (%rsi,%rax,1),%rdi
  8004209d29:	48 8b 95 78 fc ff ff 	mov    -0x388(%rbp),%rdx
  8004209d30:	48 8d b5 80 fc ff ff 	lea    -0x380(%rbp),%rsi
  8004209d37:	48 8b 85 88 fc ff ff 	mov    -0x378(%rbp),%rax
  8004209d3e:	c7 04 24 00 00 00 00 	movl   $0x0,(%rsp)
  8004209d45:	49 89 c9             	mov    %rcx,%r9
  8004209d48:	49 89 f8             	mov    %rdi,%r8
  8004209d4b:	48 89 d1             	mov    %rdx,%rcx
  8004209d4e:	48 8d 55 10          	lea    0x10(%rbp),%rdx
  8004209d52:	48 89 c7             	mov    %rax,%rdi
  8004209d55:	48 b8 6f 94 20 04 80 	movabs $0x800420946f,%rax
  8004209d5c:	00 00 00 
  8004209d5f:	ff d0                	callq  *%rax
  8004209d61:	89 45 e4             	mov    %eax,-0x1c(%rbp)
  8004209d64:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  8004209d68:	74 08                	je     8004209d72 <dwarf_search_die_within_cu+0x272>
				return (ret);
  8004209d6a:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  8004209d6d:	e9 85 00 00 00       	jmpq   8004209df7 <dwarf_search_die_within_cu+0x2f7>
		ret_die->die_attr_count = 0;
		ret_die->die_tag = ab.ab_tag;
		//ret_die->die_cu  = cu;
		//ret_die->die_dbg = cu->cu_dbg;

		for(i=0; i < ab.ab_atnum; i++)
  8004209d72:	83 45 f8 01          	addl   $0x1,-0x8(%rbp)
  8004209d76:	8b 45 f8             	mov    -0x8(%rbp),%eax
  8004209d79:	48 63 d0             	movslq %eax,%rdx
  8004209d7c:	48 8b 85 d8 fc ff ff 	mov    -0x328(%rbp),%rax
  8004209d83:	48 39 c2             	cmp    %rax,%rdx
  8004209d86:	0f 82 5c ff ff ff    	jb     8004209ce8 <dwarf_search_die_within_cu+0x1e8>
		{
			if ((ret = _dwarf_attr_init(dbg, &offset, &cu, ret_die, &ab.ab_attrdef[i], ab.ab_attrdef[i].ad_form, 0)) != DW_DLE_NONE)
				return (ret);
		}

		ret_die->die_next_off = offset;
  8004209d8c:	48 8b 95 80 fc ff ff 	mov    -0x380(%rbp),%rdx
  8004209d93:	48 8b 85 78 fc ff ff 	mov    -0x388(%rbp),%rax
  8004209d9a:	48 89 50 08          	mov    %rdx,0x8(%rax)
		if (search_sibling && level > 0) {
  8004209d9e:	83 bd 74 fc ff ff 00 	cmpl   $0x0,-0x38c(%rbp)
  8004209da5:	74 19                	je     8004209dc0 <dwarf_search_die_within_cu+0x2c0>
  8004209da7:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  8004209dab:	7e 13                	jle    8004209dc0 <dwarf_search_die_within_cu+0x2c0>
			//dwarf_dealloc(dbg, die, DW_DLA_DIE);
			if (ab.ab_children == DW_CHILDREN_yes) {
  8004209dad:	0f b6 85 c0 fc ff ff 	movzbl -0x340(%rbp),%eax
  8004209db4:	3c 01                	cmp    $0x1,%al
  8004209db6:	75 06                	jne    8004209dbe <dwarf_search_die_within_cu+0x2be>
				/* Advance to next DIE level. */
				level++;
  8004209db8:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
		}

		ret_die->die_next_off = offset;
		if (search_sibling && level > 0) {
			//dwarf_dealloc(dbg, die, DW_DLA_DIE);
			if (ab.ab_children == DW_CHILDREN_yes) {
  8004209dbc:	eb 09                	jmp    8004209dc7 <dwarf_search_die_within_cu+0x2c7>
  8004209dbe:	eb 07                	jmp    8004209dc7 <dwarf_search_die_within_cu+0x2c7>
				/* Advance to next DIE level. */
				level++;
			}
		} else {
			//*ret_die = die;
			return (DW_DLE_NONE);
  8004209dc0:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209dc5:	eb 30                	jmp    8004209df7 <dwarf_search_die_within_cu+0x2f7>
	//assert(cu);
	assert(ret_die);

	level = 1;

	while (offset < cu.cu_next_offset && offset < dbg->dbg_info_size) {
  8004209dc7:	48 8b 55 30          	mov    0x30(%rbp),%rdx
  8004209dcb:	48 8b 85 80 fc ff ff 	mov    -0x380(%rbp),%rax
  8004209dd2:	48 39 c2             	cmp    %rax,%rdx
  8004209dd5:	76 1b                	jbe    8004209df2 <dwarf_search_die_within_cu+0x2f2>
  8004209dd7:	48 8b 85 88 fc ff ff 	mov    -0x378(%rbp),%rax
  8004209dde:	48 8b 50 10          	mov    0x10(%rax),%rdx
  8004209de2:	48 8b 85 80 fc ff ff 	mov    -0x380(%rbp),%rax
  8004209de9:	48 39 c2             	cmp    %rax,%rdx
  8004209dec:	0f 87 be fd ff ff    	ja     8004209bb0 <dwarf_search_die_within_cu+0xb0>
			//*ret_die = die;
			return (DW_DLE_NONE);
		}
	}

	return (DW_DLE_NO_ENTRY);
  8004209df2:	b8 04 00 00 00       	mov    $0x4,%eax
}
  8004209df7:	c9                   	leaveq 
  8004209df8:	c3                   	retq   

0000008004209df9 <dwarf_offdie>:

//Return 0 on success
int
dwarf_offdie(Dwarf_Debug dbg, uint64_t offset, Dwarf_Die *ret_die, Dwarf_CU cu)
{
  8004209df9:	55                   	push   %rbp
  8004209dfa:	48 89 e5             	mov    %rsp,%rbp
  8004209dfd:	48 83 ec 60          	sub    $0x60,%rsp
  8004209e01:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004209e05:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  8004209e09:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	int ret;

	assert(dbg);
  8004209e0d:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  8004209e12:	75 35                	jne    8004209e49 <dwarf_offdie+0x50>
  8004209e14:	48 b9 f8 fc 20 04 80 	movabs $0x800420fcf8,%rcx
  8004209e1b:	00 00 00 
  8004209e1e:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209e25:	00 00 00 
  8004209e28:	be c4 02 00 00       	mov    $0x2c4,%esi
  8004209e2d:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004209e34:	00 00 00 
  8004209e37:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209e3c:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209e43:	00 00 00 
  8004209e46:	41 ff d0             	callq  *%r8
	assert(ret_die);
  8004209e49:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  8004209e4e:	75 35                	jne    8004209e85 <dwarf_offdie+0x8c>
  8004209e50:	48 b9 fc fc 20 04 80 	movabs $0x800420fcfc,%rcx
  8004209e57:	00 00 00 
  8004209e5a:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209e61:	00 00 00 
  8004209e64:	be c5 02 00 00       	mov    $0x2c5,%esi
  8004209e69:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004209e70:	00 00 00 
  8004209e73:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209e78:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209e7f:	00 00 00 
  8004209e82:	41 ff d0             	callq  *%r8

	/* First search the current CU. */
	if (offset < cu.cu_next_offset) {
  8004209e85:	48 8b 45 30          	mov    0x30(%rbp),%rax
  8004209e89:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  8004209e8d:	76 66                	jbe    8004209ef5 <dwarf_offdie+0xfc>
		ret = dwarf_search_die_within_cu(dbg, cu, offset, ret_die, 0);
  8004209e8f:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  8004209e93:	48 8b 75 e0          	mov    -0x20(%rbp),%rsi
  8004209e97:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209e9b:	48 8b 4d 10          	mov    0x10(%rbp),%rcx
  8004209e9f:	48 89 0c 24          	mov    %rcx,(%rsp)
  8004209ea3:	48 8b 4d 18          	mov    0x18(%rbp),%rcx
  8004209ea7:	48 89 4c 24 08       	mov    %rcx,0x8(%rsp)
  8004209eac:	48 8b 4d 20          	mov    0x20(%rbp),%rcx
  8004209eb0:	48 89 4c 24 10       	mov    %rcx,0x10(%rsp)
  8004209eb5:	48 8b 4d 28          	mov    0x28(%rbp),%rcx
  8004209eb9:	48 89 4c 24 18       	mov    %rcx,0x18(%rsp)
  8004209ebe:	48 8b 4d 30          	mov    0x30(%rbp),%rcx
  8004209ec2:	48 89 4c 24 20       	mov    %rcx,0x20(%rsp)
  8004209ec7:	48 8b 4d 38          	mov    0x38(%rbp),%rcx
  8004209ecb:	48 89 4c 24 28       	mov    %rcx,0x28(%rsp)
  8004209ed0:	48 8b 4d 40          	mov    0x40(%rbp),%rcx
  8004209ed4:	48 89 4c 24 30       	mov    %rcx,0x30(%rsp)
  8004209ed9:	b9 00 00 00 00       	mov    $0x0,%ecx
  8004209ede:	48 89 c7             	mov    %rax,%rdi
  8004209ee1:	48 b8 00 9b 20 04 80 	movabs $0x8004209b00,%rax
  8004209ee8:	00 00 00 
  8004209eeb:	ff d0                	callq  *%rax
  8004209eed:	89 45 fc             	mov    %eax,-0x4(%rbp)
		return ret;
  8004209ef0:	8b 45 fc             	mov    -0x4(%rbp),%eax
  8004209ef3:	eb 05                	jmp    8004209efa <dwarf_offdie+0x101>
	}

	/*TODO: Search other CU*/
	return DW_DLV_OK;
  8004209ef5:	b8 00 00 00 00       	mov    $0x0,%eax
}
  8004209efa:	c9                   	leaveq 
  8004209efb:	c3                   	retq   

0000008004209efc <_dwarf_attr_find>:

Dwarf_Attribute*
_dwarf_attr_find(Dwarf_Die *die, uint16_t attr)
{
  8004209efc:	55                   	push   %rbp
  8004209efd:	48 89 e5             	mov    %rsp,%rbp
  8004209f00:	48 83 ec 1c          	sub    $0x1c,%rsp
  8004209f04:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  8004209f08:	89 f0                	mov    %esi,%eax
  8004209f0a:	66 89 45 e4          	mov    %ax,-0x1c(%rbp)
	Dwarf_Attribute *myat = NULL;
  8004209f0e:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  8004209f15:	00 
	int i;
    
	for(i=0; i < die->die_attr_count; i++)
  8004209f16:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
  8004209f1d:	eb 57                	jmp    8004209f76 <_dwarf_attr_find+0x7a>
	{
		if (die->die_attr[i].at_attrib == attr)
  8004209f1f:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  8004209f23:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004209f26:	48 63 d0             	movslq %eax,%rdx
  8004209f29:	48 89 d0             	mov    %rdx,%rax
  8004209f2c:	48 01 c0             	add    %rax,%rax
  8004209f2f:	48 01 d0             	add    %rdx,%rax
  8004209f32:	48 c1 e0 05          	shl    $0x5,%rax
  8004209f36:	48 01 c8             	add    %rcx,%rax
  8004209f39:	48 05 80 03 00 00    	add    $0x380,%rax
  8004209f3f:	48 8b 10             	mov    (%rax),%rdx
  8004209f42:	0f b7 45 e4          	movzwl -0x1c(%rbp),%eax
  8004209f46:	48 39 c2             	cmp    %rax,%rdx
  8004209f49:	75 27                	jne    8004209f72 <_dwarf_attr_find+0x76>
		{
			myat = &(die->die_attr[i]);
  8004209f4b:	8b 45 f4             	mov    -0xc(%rbp),%eax
  8004209f4e:	48 63 d0             	movslq %eax,%rdx
  8004209f51:	48 89 d0             	mov    %rdx,%rax
  8004209f54:	48 01 c0             	add    %rax,%rax
  8004209f57:	48 01 d0             	add    %rdx,%rax
  8004209f5a:	48 c1 e0 05          	shl    $0x5,%rax
  8004209f5e:	48 8d 90 70 03 00 00 	lea    0x370(%rax),%rdx
  8004209f65:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209f69:	48 01 d0             	add    %rdx,%rax
  8004209f6c:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
			break;
  8004209f70:	eb 17                	jmp    8004209f89 <_dwarf_attr_find+0x8d>
_dwarf_attr_find(Dwarf_Die *die, uint16_t attr)
{
	Dwarf_Attribute *myat = NULL;
	int i;
    
	for(i=0; i < die->die_attr_count; i++)
  8004209f72:	83 45 f4 01          	addl   $0x1,-0xc(%rbp)
  8004209f76:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  8004209f7a:	0f b6 80 58 03 00 00 	movzbl 0x358(%rax),%eax
  8004209f81:	0f b6 c0             	movzbl %al,%eax
  8004209f84:	3b 45 f4             	cmp    -0xc(%rbp),%eax
  8004209f87:	7f 96                	jg     8004209f1f <_dwarf_attr_find+0x23>
			myat = &(die->die_attr[i]);
			break;
		}
	}

	return myat;
  8004209f89:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  8004209f8d:	c9                   	leaveq 
  8004209f8e:	c3                   	retq   

0000008004209f8f <dwarf_siblingof>:

//Return 0 on success
int
dwarf_siblingof(Dwarf_Debug dbg, Dwarf_Die *die, Dwarf_Die *ret_die,
		Dwarf_CU *cu)
{
  8004209f8f:	55                   	push   %rbp
  8004209f90:	48 89 e5             	mov    %rsp,%rbp
  8004209f93:	48 83 c4 80          	add    $0xffffffffffffff80,%rsp
  8004209f97:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  8004209f9b:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
  8004209f9f:	48 89 55 c8          	mov    %rdx,-0x38(%rbp)
  8004209fa3:	48 89 4d c0          	mov    %rcx,-0x40(%rbp)
	Dwarf_Attribute *at;
	uint64_t offset;
	int ret, search_sibling;

	assert(dbg);
  8004209fa7:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  8004209fac:	75 35                	jne    8004209fe3 <dwarf_siblingof+0x54>
  8004209fae:	48 b9 f8 fc 20 04 80 	movabs $0x800420fcf8,%rcx
  8004209fb5:	00 00 00 
  8004209fb8:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209fbf:	00 00 00 
  8004209fc2:	be ec 02 00 00       	mov    $0x2ec,%esi
  8004209fc7:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  8004209fce:	00 00 00 
  8004209fd1:	b8 00 00 00 00       	mov    $0x0,%eax
  8004209fd6:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  8004209fdd:	00 00 00 
  8004209fe0:	41 ff d0             	callq  *%r8
	assert(ret_die);
  8004209fe3:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  8004209fe8:	75 35                	jne    800420a01f <dwarf_siblingof+0x90>
  8004209fea:	48 b9 fc fc 20 04 80 	movabs $0x800420fcfc,%rcx
  8004209ff1:	00 00 00 
  8004209ff4:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  8004209ffb:	00 00 00 
  8004209ffe:	be ed 02 00 00       	mov    $0x2ed,%esi
  800420a003:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  800420a00a:	00 00 00 
  800420a00d:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a012:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a019:	00 00 00 
  800420a01c:	41 ff d0             	callq  *%r8
	assert(cu);
  800420a01f:	48 83 7d c0 00       	cmpq   $0x0,-0x40(%rbp)
  800420a024:	75 35                	jne    800420a05b <dwarf_siblingof+0xcc>
  800420a026:	48 b9 04 fd 20 04 80 	movabs $0x800420fd04,%rcx
  800420a02d:	00 00 00 
  800420a030:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  800420a037:	00 00 00 
  800420a03a:	be ee 02 00 00       	mov    $0x2ee,%esi
  800420a03f:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  800420a046:	00 00 00 
  800420a049:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a04e:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a055:	00 00 00 
  800420a058:	41 ff d0             	callq  *%r8

	/* Application requests the first DIE in this CU. */
	if (die == NULL)
  800420a05b:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  800420a060:	75 65                	jne    800420a0c7 <dwarf_siblingof+0x138>
		return (dwarf_offdie(dbg, cu->cu_die_offset, ret_die, *cu));
  800420a062:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420a066:	48 8b 70 28          	mov    0x28(%rax),%rsi
  800420a06a:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420a06e:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420a072:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420a076:	48 8b 38             	mov    (%rax),%rdi
  800420a079:	48 89 3c 24          	mov    %rdi,(%rsp)
  800420a07d:	48 8b 78 08          	mov    0x8(%rax),%rdi
  800420a081:	48 89 7c 24 08       	mov    %rdi,0x8(%rsp)
  800420a086:	48 8b 78 10          	mov    0x10(%rax),%rdi
  800420a08a:	48 89 7c 24 10       	mov    %rdi,0x10(%rsp)
  800420a08f:	48 8b 78 18          	mov    0x18(%rax),%rdi
  800420a093:	48 89 7c 24 18       	mov    %rdi,0x18(%rsp)
  800420a098:	48 8b 78 20          	mov    0x20(%rax),%rdi
  800420a09c:	48 89 7c 24 20       	mov    %rdi,0x20(%rsp)
  800420a0a1:	48 8b 78 28          	mov    0x28(%rax),%rdi
  800420a0a5:	48 89 7c 24 28       	mov    %rdi,0x28(%rsp)
  800420a0aa:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420a0ae:	48 89 44 24 30       	mov    %rax,0x30(%rsp)
  800420a0b3:	48 89 cf             	mov    %rcx,%rdi
  800420a0b6:	48 b8 f9 9d 20 04 80 	movabs $0x8004209df9,%rax
  800420a0bd:	00 00 00 
  800420a0c0:	ff d0                	callq  *%rax
  800420a0c2:	e9 0a 01 00 00       	jmpq   800420a1d1 <dwarf_siblingof+0x242>

	/*
	 * If the DIE doesn't have any children, its sibling sits next
	 * right to it.
	 */
	search_sibling = 0;
  800420a0c7:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
	if (die->die_ab.ab_children == DW_CHILDREN_no)
  800420a0ce:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a0d2:	0f b6 40 30          	movzbl 0x30(%rax),%eax
  800420a0d6:	84 c0                	test   %al,%al
  800420a0d8:	75 0e                	jne    800420a0e8 <dwarf_siblingof+0x159>
		offset = die->die_next_off;
  800420a0da:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a0de:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420a0e2:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420a0e6:	eb 6b                	jmp    800420a153 <dwarf_siblingof+0x1c4>
	else {
		/*
		 * Look for DW_AT_sibling attribute for the offset of
		 * its sibling.
		 */
		if ((at = _dwarf_attr_find(die, DW_AT_sibling)) != NULL) {
  800420a0e8:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a0ec:	be 01 00 00 00       	mov    $0x1,%esi
  800420a0f1:	48 89 c7             	mov    %rax,%rdi
  800420a0f4:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  800420a0fb:	00 00 00 
  800420a0fe:	ff d0                	callq  *%rax
  800420a100:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
  800420a104:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  800420a109:	74 35                	je     800420a140 <dwarf_siblingof+0x1b1>
			if (at->at_form != DW_FORM_ref_addr)
  800420a10b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a10f:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420a113:	48 83 f8 10          	cmp    $0x10,%rax
  800420a117:	74 19                	je     800420a132 <dwarf_siblingof+0x1a3>
				offset = at->u[0].u64 + cu->cu_offset;
  800420a119:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a11d:	48 8b 50 28          	mov    0x28(%rax),%rdx
  800420a121:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420a125:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420a129:	48 01 d0             	add    %rdx,%rax
  800420a12c:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420a130:	eb 21                	jmp    800420a153 <dwarf_siblingof+0x1c4>
			else
				offset = at->u[0].u64;
  800420a132:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a136:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420a13a:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420a13e:	eb 13                	jmp    800420a153 <dwarf_siblingof+0x1c4>
		} else {
			offset = die->die_next_off;
  800420a140:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a144:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420a148:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
			search_sibling = 1;
  800420a14c:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%rbp)
		}
	}

	ret = dwarf_search_die_within_cu(dbg, *cu, offset, ret_die, search_sibling);
  800420a153:	8b 4d f4             	mov    -0xc(%rbp),%ecx
  800420a156:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420a15a:	48 8b 75 f8          	mov    -0x8(%rbp),%rsi
  800420a15e:	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
  800420a162:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420a166:	4c 8b 00             	mov    (%rax),%r8
  800420a169:	4c 89 04 24          	mov    %r8,(%rsp)
  800420a16d:	4c 8b 40 08          	mov    0x8(%rax),%r8
  800420a171:	4c 89 44 24 08       	mov    %r8,0x8(%rsp)
  800420a176:	4c 8b 40 10          	mov    0x10(%rax),%r8
  800420a17a:	4c 89 44 24 10       	mov    %r8,0x10(%rsp)
  800420a17f:	4c 8b 40 18          	mov    0x18(%rax),%r8
  800420a183:	4c 89 44 24 18       	mov    %r8,0x18(%rsp)
  800420a188:	4c 8b 40 20          	mov    0x20(%rax),%r8
  800420a18c:	4c 89 44 24 20       	mov    %r8,0x20(%rsp)
  800420a191:	4c 8b 40 28          	mov    0x28(%rax),%r8
  800420a195:	4c 89 44 24 28       	mov    %r8,0x28(%rsp)
  800420a19a:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420a19e:	48 89 44 24 30       	mov    %rax,0x30(%rsp)
  800420a1a3:	48 b8 00 9b 20 04 80 	movabs $0x8004209b00,%rax
  800420a1aa:	00 00 00 
  800420a1ad:	ff d0                	callq  *%rax
  800420a1af:	89 45 e4             	mov    %eax,-0x1c(%rbp)


	if (ret == DW_DLE_NO_ENTRY) {
  800420a1b2:	83 7d e4 04          	cmpl   $0x4,-0x1c(%rbp)
  800420a1b6:	75 07                	jne    800420a1bf <dwarf_siblingof+0x230>
		return (DW_DLV_NO_ENTRY);
  800420a1b8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420a1bd:	eb 12                	jmp    800420a1d1 <dwarf_siblingof+0x242>
	} else if (ret != DW_DLE_NONE)
  800420a1bf:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  800420a1c3:	74 07                	je     800420a1cc <dwarf_siblingof+0x23d>
		return (DW_DLV_ERROR);
  800420a1c5:	b8 01 00 00 00       	mov    $0x1,%eax
  800420a1ca:	eb 05                	jmp    800420a1d1 <dwarf_siblingof+0x242>


	return (DW_DLV_OK);
  800420a1cc:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420a1d1:	c9                   	leaveq 
  800420a1d2:	c3                   	retq   

000000800420a1d3 <dwarf_child>:

int
dwarf_child(Dwarf_Debug dbg, Dwarf_CU *cu, Dwarf_Die *die, Dwarf_Die *ret_die)
{
  800420a1d3:	55                   	push   %rbp
  800420a1d4:	48 89 e5             	mov    %rsp,%rbp
  800420a1d7:	48 83 ec 70          	sub    $0x70,%rsp
  800420a1db:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420a1df:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  800420a1e3:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  800420a1e7:	48 89 4d d0          	mov    %rcx,-0x30(%rbp)
	int ret;

	assert(die);
  800420a1eb:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  800420a1f0:	75 35                	jne    800420a227 <dwarf_child+0x54>
  800420a1f2:	48 b9 07 fd 20 04 80 	movabs $0x800420fd07,%rcx
  800420a1f9:	00 00 00 
  800420a1fc:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  800420a203:	00 00 00 
  800420a206:	be 1c 03 00 00       	mov    $0x31c,%esi
  800420a20b:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  800420a212:	00 00 00 
  800420a215:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a21a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a221:	00 00 00 
  800420a224:	41 ff d0             	callq  *%r8
	assert(ret_die);
  800420a227:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  800420a22c:	75 35                	jne    800420a263 <dwarf_child+0x90>
  800420a22e:	48 b9 fc fc 20 04 80 	movabs $0x800420fcfc,%rcx
  800420a235:	00 00 00 
  800420a238:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  800420a23f:	00 00 00 
  800420a242:	be 1d 03 00 00       	mov    $0x31d,%esi
  800420a247:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  800420a24e:	00 00 00 
  800420a251:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a256:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a25d:	00 00 00 
  800420a260:	41 ff d0             	callq  *%r8
	assert(dbg);
  800420a263:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  800420a268:	75 35                	jne    800420a29f <dwarf_child+0xcc>
  800420a26a:	48 b9 f8 fc 20 04 80 	movabs $0x800420fcf8,%rcx
  800420a271:	00 00 00 
  800420a274:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  800420a27b:	00 00 00 
  800420a27e:	be 1e 03 00 00       	mov    $0x31e,%esi
  800420a283:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  800420a28a:	00 00 00 
  800420a28d:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a292:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a299:	00 00 00 
  800420a29c:	41 ff d0             	callq  *%r8
	assert(cu);
  800420a29f:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  800420a2a4:	75 35                	jne    800420a2db <dwarf_child+0x108>
  800420a2a6:	48 b9 04 fd 20 04 80 	movabs $0x800420fd04,%rcx
  800420a2ad:	00 00 00 
  800420a2b0:	48 ba 6a fb 20 04 80 	movabs $0x800420fb6a,%rdx
  800420a2b7:	00 00 00 
  800420a2ba:	be 1f 03 00 00       	mov    $0x31f,%esi
  800420a2bf:	48 bf 7f fb 20 04 80 	movabs $0x800420fb7f,%rdi
  800420a2c6:	00 00 00 
  800420a2c9:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a2ce:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a2d5:	00 00 00 
  800420a2d8:	41 ff d0             	callq  *%r8

	if (die->die_ab.ab_children == DW_CHILDREN_no)
  800420a2db:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420a2df:	0f b6 40 30          	movzbl 0x30(%rax),%eax
  800420a2e3:	84 c0                	test   %al,%al
  800420a2e5:	75 0a                	jne    800420a2f1 <dwarf_child+0x11e>
		return (DW_DLE_NO_ENTRY);
  800420a2e7:	b8 04 00 00 00       	mov    $0x4,%eax
  800420a2ec:	e9 84 00 00 00       	jmpq   800420a375 <dwarf_child+0x1a2>

	ret = dwarf_search_die_within_cu(dbg, *cu, die->die_next_off, ret_die, 0);
  800420a2f1:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420a2f5:	48 8b 70 08          	mov    0x8(%rax),%rsi
  800420a2f9:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420a2fd:	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
  800420a301:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420a305:	48 8b 08             	mov    (%rax),%rcx
  800420a308:	48 89 0c 24          	mov    %rcx,(%rsp)
  800420a30c:	48 8b 48 08          	mov    0x8(%rax),%rcx
  800420a310:	48 89 4c 24 08       	mov    %rcx,0x8(%rsp)
  800420a315:	48 8b 48 10          	mov    0x10(%rax),%rcx
  800420a319:	48 89 4c 24 10       	mov    %rcx,0x10(%rsp)
  800420a31e:	48 8b 48 18          	mov    0x18(%rax),%rcx
  800420a322:	48 89 4c 24 18       	mov    %rcx,0x18(%rsp)
  800420a327:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a32b:	48 89 4c 24 20       	mov    %rcx,0x20(%rsp)
  800420a330:	48 8b 48 28          	mov    0x28(%rax),%rcx
  800420a334:	48 89 4c 24 28       	mov    %rcx,0x28(%rsp)
  800420a339:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420a33d:	48 89 44 24 30       	mov    %rax,0x30(%rsp)
  800420a342:	b9 00 00 00 00       	mov    $0x0,%ecx
  800420a347:	48 b8 00 9b 20 04 80 	movabs $0x8004209b00,%rax
  800420a34e:	00 00 00 
  800420a351:	ff d0                	callq  *%rax
  800420a353:	89 45 fc             	mov    %eax,-0x4(%rbp)

	if (ret == DW_DLE_NO_ENTRY) {
  800420a356:	83 7d fc 04          	cmpl   $0x4,-0x4(%rbp)
  800420a35a:	75 07                	jne    800420a363 <dwarf_child+0x190>
		DWARF_SET_ERROR(dbg, error, DW_DLE_NO_ENTRY);
		return (DW_DLV_NO_ENTRY);
  800420a35c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420a361:	eb 12                	jmp    800420a375 <dwarf_child+0x1a2>
	} else if (ret != DW_DLE_NONE)
  800420a363:	83 7d fc 00          	cmpl   $0x0,-0x4(%rbp)
  800420a367:	74 07                	je     800420a370 <dwarf_child+0x19d>
		return (DW_DLV_ERROR);
  800420a369:	b8 01 00 00 00       	mov    $0x1,%eax
  800420a36e:	eb 05                	jmp    800420a375 <dwarf_child+0x1a2>

	return (DW_DLV_OK);
  800420a370:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420a375:	c9                   	leaveq 
  800420a376:	c3                   	retq   

000000800420a377 <_dwarf_find_section_enhanced>:


int  _dwarf_find_section_enhanced(Dwarf_Section *ds)
{
  800420a377:	55                   	push   %rbp
  800420a378:	48 89 e5             	mov    %rsp,%rbp
  800420a37b:	48 83 ec 20          	sub    $0x20,%rsp
  800420a37f:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	Dwarf_Section *secthdr = _dwarf_find_section(ds->ds_name);
  800420a383:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a387:	48 8b 00             	mov    (%rax),%rax
  800420a38a:	48 89 c7             	mov    %rax,%rdi
  800420a38d:	48 b8 9e d6 20 04 80 	movabs $0x800420d69e,%rax
  800420a394:	00 00 00 
  800420a397:	ff d0                	callq  *%rax
  800420a399:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	ds->ds_data = secthdr->ds_data;//(Dwarf_Small*)((uint8_t *)elf_base_ptr + secthdr->sh_offset);
  800420a39d:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a3a1:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420a3a5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a3a9:	48 89 50 08          	mov    %rdx,0x8(%rax)
	ds->ds_addr = secthdr->ds_addr;
  800420a3ad:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a3b1:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420a3b5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a3b9:	48 89 50 10          	mov    %rdx,0x10(%rax)
	ds->ds_size = secthdr->ds_size;
  800420a3bd:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a3c1:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420a3c5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a3c9:	48 89 50 18          	mov    %rdx,0x18(%rax)
	return 0;
  800420a3cd:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420a3d2:	c9                   	leaveq 
  800420a3d3:	c3                   	retq   

000000800420a3d4 <_dwarf_frame_params_init>:

extern int  _dwarf_find_section_enhanced(Dwarf_Section *ds);

void
_dwarf_frame_params_init(Dwarf_Debug dbg)
{
  800420a3d4:	55                   	push   %rbp
  800420a3d5:	48 89 e5             	mov    %rsp,%rbp
  800420a3d8:	48 83 ec 08          	sub    $0x8,%rsp
  800420a3dc:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	/* Initialise call frame related parameters. */
	dbg->dbg_frame_rule_table_size = DW_FRAME_LAST_REG_NUM;
  800420a3e0:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a3e4:	66 c7 40 48 42 00    	movw   $0x42,0x48(%rax)
	dbg->dbg_frame_rule_initial_value = DW_FRAME_REG_INITIAL_VALUE;
  800420a3ea:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a3ee:	66 c7 40 4a 0b 04    	movw   $0x40b,0x4a(%rax)
	dbg->dbg_frame_cfa_value = DW_FRAME_CFA_COL3;
  800420a3f4:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a3f8:	66 c7 40 4c 9c 05    	movw   $0x59c,0x4c(%rax)
	dbg->dbg_frame_same_value = DW_FRAME_SAME_VAL;
  800420a3fe:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a402:	66 c7 40 4e 0b 04    	movw   $0x40b,0x4e(%rax)
	dbg->dbg_frame_undefined_value = DW_FRAME_UNDEFINED_VAL;
  800420a408:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a40c:	66 c7 40 50 0a 04    	movw   $0x40a,0x50(%rax)
}
  800420a412:	c9                   	leaveq 
  800420a413:	c3                   	retq   

000000800420a414 <dwarf_get_fde_at_pc>:

int
dwarf_get_fde_at_pc(Dwarf_Debug dbg, Dwarf_Addr pc,
		    struct _Dwarf_Fde *ret_fde, Dwarf_Cie cie,
		    Dwarf_Error *error)
{
  800420a414:	55                   	push   %rbp
  800420a415:	48 89 e5             	mov    %rsp,%rbp
  800420a418:	48 83 ec 40          	sub    $0x40,%rsp
  800420a41c:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420a420:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  800420a424:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  800420a428:	48 89 4d d0          	mov    %rcx,-0x30(%rbp)
  800420a42c:	4c 89 45 c8          	mov    %r8,-0x38(%rbp)
	Dwarf_Fde fde = ret_fde;
  800420a430:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420a434:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	memset(fde, 0, sizeof(struct _Dwarf_Fde));
  800420a438:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a43c:	ba 80 00 00 00       	mov    $0x80,%edx
  800420a441:	be 00 00 00 00       	mov    $0x0,%esi
  800420a446:	48 89 c7             	mov    %rax,%rdi
  800420a449:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420a450:	00 00 00 
  800420a453:	ff d0                	callq  *%rax
	fde->fde_cie = cie;
  800420a455:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a459:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420a45d:	48 89 50 08          	mov    %rdx,0x8(%rax)
	
	if (ret_fde == NULL)
  800420a461:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  800420a466:	75 07                	jne    800420a46f <dwarf_get_fde_at_pc+0x5b>
		return (DW_DLV_ERROR);
  800420a468:	b8 01 00 00 00       	mov    $0x1,%eax
  800420a46d:	eb 75                	jmp    800420a4e4 <dwarf_get_fde_at_pc+0xd0>

	while(dbg->curr_off_eh < dbg->dbg_eh_size) {
  800420a46f:	eb 59                	jmp    800420a4ca <dwarf_get_fde_at_pc+0xb6>
		if (_dwarf_get_next_fde(dbg, true, error, fde) < 0)
  800420a471:	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
  800420a475:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420a479:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a47d:	be 01 00 00 00       	mov    $0x1,%esi
  800420a482:	48 89 c7             	mov    %rax,%rdi
  800420a485:	48 b8 29 c6 20 04 80 	movabs $0x800420c629,%rax
  800420a48c:	00 00 00 
  800420a48f:	ff d0                	callq  *%rax
  800420a491:	85 c0                	test   %eax,%eax
  800420a493:	79 07                	jns    800420a49c <dwarf_get_fde_at_pc+0x88>
		{
			return DW_DLV_NO_ENTRY;
  800420a495:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420a49a:	eb 48                	jmp    800420a4e4 <dwarf_get_fde_at_pc+0xd0>
		}
		if (pc >= fde->fde_initloc && pc < fde->fde_initloc +
  800420a49c:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a4a0:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420a4a4:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  800420a4a8:	77 20                	ja     800420a4ca <dwarf_get_fde_at_pc+0xb6>
  800420a4aa:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a4ae:	48 8b 50 30          	mov    0x30(%rax),%rdx
		    fde->fde_adrange)
  800420a4b2:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420a4b6:	48 8b 40 38          	mov    0x38(%rax),%rax
	while(dbg->curr_off_eh < dbg->dbg_eh_size) {
		if (_dwarf_get_next_fde(dbg, true, error, fde) < 0)
		{
			return DW_DLV_NO_ENTRY;
		}
		if (pc >= fde->fde_initloc && pc < fde->fde_initloc +
  800420a4ba:	48 01 d0             	add    %rdx,%rax
  800420a4bd:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  800420a4c1:	76 07                	jbe    800420a4ca <dwarf_get_fde_at_pc+0xb6>
		    fde->fde_adrange)
			return (DW_DLV_OK);
  800420a4c3:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a4c8:	eb 1a                	jmp    800420a4e4 <dwarf_get_fde_at_pc+0xd0>
	fde->fde_cie = cie;
	
	if (ret_fde == NULL)
		return (DW_DLV_ERROR);

	while(dbg->curr_off_eh < dbg->dbg_eh_size) {
  800420a4ca:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a4ce:	48 8b 50 30          	mov    0x30(%rax),%rdx
  800420a4d2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420a4d6:	48 8b 40 40          	mov    0x40(%rax),%rax
  800420a4da:	48 39 c2             	cmp    %rax,%rdx
  800420a4dd:	72 92                	jb     800420a471 <dwarf_get_fde_at_pc+0x5d>
		    fde->fde_adrange)
			return (DW_DLV_OK);
	}

	DWARF_SET_ERROR(dbg, error, DW_DLE_NO_ENTRY);
	return (DW_DLV_NO_ENTRY);
  800420a4df:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
  800420a4e4:	c9                   	leaveq 
  800420a4e5:	c3                   	retq   

000000800420a4e6 <_dwarf_frame_regtable_copy>:

int
_dwarf_frame_regtable_copy(Dwarf_Debug dbg, Dwarf_Regtable3 **dest,
			   Dwarf_Regtable3 *src, Dwarf_Error *error)
{
  800420a4e6:	55                   	push   %rbp
  800420a4e7:	48 89 e5             	mov    %rsp,%rbp
  800420a4ea:	53                   	push   %rbx
  800420a4eb:	48 83 ec 38          	sub    $0x38,%rsp
  800420a4ef:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  800420a4f3:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
  800420a4f7:	48 89 55 c8          	mov    %rdx,-0x38(%rbp)
  800420a4fb:	48 89 4d c0          	mov    %rcx,-0x40(%rbp)
	int i;

	assert(dest != NULL);
  800420a4ff:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  800420a504:	75 35                	jne    800420a53b <_dwarf_frame_regtable_copy+0x55>
  800420a506:	48 b9 1a fd 20 04 80 	movabs $0x800420fd1a,%rcx
  800420a50d:	00 00 00 
  800420a510:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420a517:	00 00 00 
  800420a51a:	be 57 00 00 00       	mov    $0x57,%esi
  800420a51f:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420a526:	00 00 00 
  800420a529:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a52e:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a535:	00 00 00 
  800420a538:	41 ff d0             	callq  *%r8
	assert(src != NULL);
  800420a53b:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  800420a540:	75 35                	jne    800420a577 <_dwarf_frame_regtable_copy+0x91>
  800420a542:	48 b9 52 fd 20 04 80 	movabs $0x800420fd52,%rcx
  800420a549:	00 00 00 
  800420a54c:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420a553:	00 00 00 
  800420a556:	be 58 00 00 00       	mov    $0x58,%esi
  800420a55b:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420a562:	00 00 00 
  800420a565:	b8 00 00 00 00       	mov    $0x0,%eax
  800420a56a:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420a571:	00 00 00 
  800420a574:	41 ff d0             	callq  *%r8

	if (*dest == NULL) {
  800420a577:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a57b:	48 8b 00             	mov    (%rax),%rax
  800420a57e:	48 85 c0             	test   %rax,%rax
  800420a581:	75 39                	jne    800420a5bc <_dwarf_frame_regtable_copy+0xd6>
		*dest = &global_rt_table_shadow;
  800420a583:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a587:	48 bb 40 2d 22 04 80 	movabs $0x8004222d40,%rbx
  800420a58e:	00 00 00 
  800420a591:	48 89 18             	mov    %rbx,(%rax)
		(*dest)->rt3_reg_table_size = src->rt3_reg_table_size;
  800420a594:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a598:	48 8b 00             	mov    (%rax),%rax
  800420a59b:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420a59f:	0f b7 52 18          	movzwl 0x18(%rdx),%edx
  800420a5a3:	66 89 50 18          	mov    %dx,0x18(%rax)
		(*dest)->rt3_rules = global_rules_shadow;
  800420a5a7:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a5ab:	48 8b 00             	mov    (%rax),%rax
  800420a5ae:	48 bb 00 2f 22 04 80 	movabs $0x8004222f00,%rbx
  800420a5b5:	00 00 00 
  800420a5b8:	48 89 58 20          	mov    %rbx,0x20(%rax)
	}

	memcpy(&(*dest)->rt3_cfa_rule, &src->rt3_cfa_rule,
  800420a5bc:	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
  800420a5c0:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a5c4:	48 8b 00             	mov    (%rax),%rax
  800420a5c7:	ba 18 00 00 00       	mov    $0x18,%edx
  800420a5cc:	48 89 ce             	mov    %rcx,%rsi
  800420a5cf:	48 89 c7             	mov    %rax,%rdi
  800420a5d2:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  800420a5d9:	00 00 00 
  800420a5dc:	ff d0                	callq  *%rax
	       sizeof(Dwarf_Regtable_Entry3));

	for (i = 0; i < (*dest)->rt3_reg_table_size &&
  800420a5de:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%rbp)
  800420a5e5:	eb 5a                	jmp    800420a641 <_dwarf_frame_regtable_copy+0x15b>
		     i < src->rt3_reg_table_size; i++)
		memcpy(&(*dest)->rt3_rules[i], &src->rt3_rules[i],
  800420a5e7:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420a5eb:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a5ef:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420a5f2:	48 63 d0             	movslq %eax,%rdx
  800420a5f5:	48 89 d0             	mov    %rdx,%rax
  800420a5f8:	48 01 c0             	add    %rax,%rax
  800420a5fb:	48 01 d0             	add    %rdx,%rax
  800420a5fe:	48 c1 e0 03          	shl    $0x3,%rax
  800420a602:	48 01 c1             	add    %rax,%rcx
  800420a605:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a609:	48 8b 00             	mov    (%rax),%rax
  800420a60c:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420a610:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420a613:	48 63 d0             	movslq %eax,%rdx
  800420a616:	48 89 d0             	mov    %rdx,%rax
  800420a619:	48 01 c0             	add    %rax,%rax
  800420a61c:	48 01 d0             	add    %rdx,%rax
  800420a61f:	48 c1 e0 03          	shl    $0x3,%rax
  800420a623:	48 01 f0             	add    %rsi,%rax
  800420a626:	ba 18 00 00 00       	mov    $0x18,%edx
  800420a62b:	48 89 ce             	mov    %rcx,%rsi
  800420a62e:	48 89 c7             	mov    %rax,%rdi
  800420a631:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  800420a638:	00 00 00 
  800420a63b:	ff d0                	callq  *%rax

	memcpy(&(*dest)->rt3_cfa_rule, &src->rt3_cfa_rule,
	       sizeof(Dwarf_Regtable_Entry3));

	for (i = 0; i < (*dest)->rt3_reg_table_size &&
		     i < src->rt3_reg_table_size; i++)
  800420a63d:	83 45 ec 01          	addl   $0x1,-0x14(%rbp)
	}

	memcpy(&(*dest)->rt3_cfa_rule, &src->rt3_cfa_rule,
	       sizeof(Dwarf_Regtable_Entry3));

	for (i = 0; i < (*dest)->rt3_reg_table_size &&
  800420a641:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a645:	48 8b 00             	mov    (%rax),%rax
  800420a648:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420a64c:	0f b7 c0             	movzwl %ax,%eax
  800420a64f:	3b 45 ec             	cmp    -0x14(%rbp),%eax
  800420a652:	7e 10                	jle    800420a664 <_dwarf_frame_regtable_copy+0x17e>
		     i < src->rt3_reg_table_size; i++)
  800420a654:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420a658:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420a65c:	0f b7 c0             	movzwl %ax,%eax
	}

	memcpy(&(*dest)->rt3_cfa_rule, &src->rt3_cfa_rule,
	       sizeof(Dwarf_Regtable_Entry3));

	for (i = 0; i < (*dest)->rt3_reg_table_size &&
  800420a65f:	3b 45 ec             	cmp    -0x14(%rbp),%eax
  800420a662:	7f 83                	jg     800420a5e7 <_dwarf_frame_regtable_copy+0x101>
		     i < src->rt3_reg_table_size; i++)
		memcpy(&(*dest)->rt3_rules[i], &src->rt3_rules[i],
		       sizeof(Dwarf_Regtable_Entry3));

	for (; i < (*dest)->rt3_reg_table_size; i++)
  800420a664:	eb 32                	jmp    800420a698 <_dwarf_frame_regtable_copy+0x1b2>
		(*dest)->rt3_rules[i].dw_regnum =
  800420a666:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a66a:	48 8b 00             	mov    (%rax),%rax
  800420a66d:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a671:	8b 45 ec             	mov    -0x14(%rbp),%eax
  800420a674:	48 63 d0             	movslq %eax,%rdx
  800420a677:	48 89 d0             	mov    %rdx,%rax
  800420a67a:	48 01 c0             	add    %rax,%rax
  800420a67d:	48 01 d0             	add    %rdx,%rax
  800420a680:	48 c1 e0 03          	shl    $0x3,%rax
  800420a684:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
			dbg->dbg_frame_undefined_value;
  800420a688:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420a68c:	0f b7 40 50          	movzwl 0x50(%rax),%eax
		     i < src->rt3_reg_table_size; i++)
		memcpy(&(*dest)->rt3_rules[i], &src->rt3_rules[i],
		       sizeof(Dwarf_Regtable_Entry3));

	for (; i < (*dest)->rt3_reg_table_size; i++)
		(*dest)->rt3_rules[i].dw_regnum =
  800420a690:	66 89 42 02          	mov    %ax,0x2(%rdx)
	for (i = 0; i < (*dest)->rt3_reg_table_size &&
		     i < src->rt3_reg_table_size; i++)
		memcpy(&(*dest)->rt3_rules[i], &src->rt3_rules[i],
		       sizeof(Dwarf_Regtable_Entry3));

	for (; i < (*dest)->rt3_reg_table_size; i++)
  800420a694:	83 45 ec 01          	addl   $0x1,-0x14(%rbp)
  800420a698:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420a69c:	48 8b 00             	mov    (%rax),%rax
  800420a69f:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420a6a3:	0f b7 c0             	movzwl %ax,%eax
  800420a6a6:	3b 45 ec             	cmp    -0x14(%rbp),%eax
  800420a6a9:	7f bb                	jg     800420a666 <_dwarf_frame_regtable_copy+0x180>
		(*dest)->rt3_rules[i].dw_regnum =
			dbg->dbg_frame_undefined_value;

	return (DW_DLE_NONE);
  800420a6ab:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420a6b0:	48 83 c4 38          	add    $0x38,%rsp
  800420a6b4:	5b                   	pop    %rbx
  800420a6b5:	5d                   	pop    %rbp
  800420a6b6:	c3                   	retq   

000000800420a6b7 <_dwarf_frame_run_inst>:

static int
_dwarf_frame_run_inst(Dwarf_Debug dbg, Dwarf_Regtable3 *rt, uint8_t *insts,
		      Dwarf_Unsigned len, Dwarf_Unsigned caf, Dwarf_Signed daf, Dwarf_Addr pc,
		      Dwarf_Addr pc_req, Dwarf_Addr *row_pc, Dwarf_Error *error)
{
  800420a6b7:	55                   	push   %rbp
  800420a6b8:	48 89 e5             	mov    %rsp,%rbp
  800420a6bb:	53                   	push   %rbx
  800420a6bc:	48 81 ec 88 00 00 00 	sub    $0x88,%rsp
  800420a6c3:	48 89 7d 98          	mov    %rdi,-0x68(%rbp)
  800420a6c7:	48 89 75 90          	mov    %rsi,-0x70(%rbp)
  800420a6cb:	48 89 55 88          	mov    %rdx,-0x78(%rbp)
  800420a6cf:	48 89 4d 80          	mov    %rcx,-0x80(%rbp)
  800420a6d3:	4c 89 85 78 ff ff ff 	mov    %r8,-0x88(%rbp)
  800420a6da:	4c 89 8d 70 ff ff ff 	mov    %r9,-0x90(%rbp)
			ret = DW_DLE_DF_REG_NUM_TOO_HIGH;               \
			goto program_done;                              \
		}                                                       \
	} while(0)

	ret = DW_DLE_NONE;
  800420a6e1:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%rbp)
	init_rt = saved_rt = NULL;
  800420a6e8:	48 c7 45 a8 00 00 00 	movq   $0x0,-0x58(%rbp)
  800420a6ef:	00 
  800420a6f0:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420a6f4:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
	*row_pc = pc;
  800420a6f8:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420a6fc:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420a700:	48 89 10             	mov    %rdx,(%rax)

	/* Save a copy of the table as initial state. */
	_dwarf_frame_regtable_copy(dbg, &init_rt, rt, error);
  800420a703:	48 8b 55 90          	mov    -0x70(%rbp),%rdx
  800420a707:	48 8b 4d 28          	mov    0x28(%rbp),%rcx
  800420a70b:	48 8d 75 b0          	lea    -0x50(%rbp),%rsi
  800420a70f:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420a713:	48 89 c7             	mov    %rax,%rdi
  800420a716:	48 b8 e6 a4 20 04 80 	movabs $0x800420a4e6,%rax
  800420a71d:	00 00 00 
  800420a720:	ff d0                	callq  *%rax
	p = insts;
  800420a722:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  800420a726:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
	pe = p + len;
  800420a72a:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800420a72e:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420a732:	48 01 d0             	add    %rdx,%rax
  800420a735:	48 89 45 e0          	mov    %rax,-0x20(%rbp)

	while (p < pe) {
  800420a739:	e9 3a 0d 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		if (*p == DW_CFA_nop) {
  800420a73e:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420a742:	0f b6 00             	movzbl (%rax),%eax
  800420a745:	84 c0                	test   %al,%al
  800420a747:	75 11                	jne    800420a75a <_dwarf_frame_run_inst+0xa3>
			p++;
  800420a749:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420a74d:	48 83 c0 01          	add    $0x1,%rax
  800420a751:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
			continue;
  800420a755:	e9 1e 0d 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		}

		high2 = *p & 0xc0;
  800420a75a:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420a75e:	0f b6 00             	movzbl (%rax),%eax
  800420a761:	83 e0 c0             	and    $0xffffffc0,%eax
  800420a764:	88 45 df             	mov    %al,-0x21(%rbp)
		low6 = *p & 0x3f;
  800420a767:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420a76b:	0f b6 00             	movzbl (%rax),%eax
  800420a76e:	83 e0 3f             	and    $0x3f,%eax
  800420a771:	88 45 de             	mov    %al,-0x22(%rbp)
		p++;
  800420a774:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420a778:	48 83 c0 01          	add    $0x1,%rax
  800420a77c:	48 89 45 a0          	mov    %rax,-0x60(%rbp)

		if (high2 > 0) {
  800420a780:	80 7d df 00          	cmpb   $0x0,-0x21(%rbp)
  800420a784:	0f 84 a1 01 00 00    	je     800420a92b <_dwarf_frame_run_inst+0x274>
			switch (high2) {
  800420a78a:	0f b6 45 df          	movzbl -0x21(%rbp),%eax
  800420a78e:	3d 80 00 00 00       	cmp    $0x80,%eax
  800420a793:	74 38                	je     800420a7cd <_dwarf_frame_run_inst+0x116>
  800420a795:	3d c0 00 00 00       	cmp    $0xc0,%eax
  800420a79a:	0f 84 01 01 00 00    	je     800420a8a1 <_dwarf_frame_run_inst+0x1ea>
  800420a7a0:	83 f8 40             	cmp    $0x40,%eax
  800420a7a3:	0f 85 71 01 00 00    	jne    800420a91a <_dwarf_frame_run_inst+0x263>
			case DW_CFA_advance_loc:
			        pc += low6 * caf;
  800420a7a9:	0f b6 45 de          	movzbl -0x22(%rbp),%eax
  800420a7ad:	48 0f af 85 78 ff ff 	imul   -0x88(%rbp),%rax
  800420a7b4:	ff 
  800420a7b5:	48 01 45 10          	add    %rax,0x10(%rbp)
			        if (pc_req < pc)
  800420a7b9:	48 8b 45 18          	mov    0x18(%rbp),%rax
  800420a7bd:	48 3b 45 10          	cmp    0x10(%rbp),%rax
  800420a7c1:	73 05                	jae    800420a7c8 <_dwarf_frame_run_inst+0x111>
			                goto program_done;
  800420a7c3:	e9 be 0c 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			        break;
  800420a7c8:	e9 59 01 00 00       	jmpq   800420a926 <_dwarf_frame_run_inst+0x26f>
			case DW_CFA_offset:
			        *row_pc = pc;
  800420a7cd:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420a7d1:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420a7d5:	48 89 10             	mov    %rdx,(%rax)
			        CHECK_TABLE_SIZE(low6);
  800420a7d8:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a7dc:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420a7e0:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420a7e4:	66 39 c2             	cmp    %ax,%dx
  800420a7e7:	72 0c                	jb     800420a7f5 <_dwarf_frame_run_inst+0x13e>
  800420a7e9:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420a7f0:	e9 91 0c 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			        RL[low6].dw_offset_relevant = 1;
  800420a7f5:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420a7f9:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a7fd:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a801:	48 89 d0             	mov    %rdx,%rax
  800420a804:	48 01 c0             	add    %rax,%rax
  800420a807:	48 01 d0             	add    %rdx,%rax
  800420a80a:	48 c1 e0 03          	shl    $0x3,%rax
  800420a80e:	48 01 c8             	add    %rcx,%rax
  800420a811:	c6 00 01             	movb   $0x1,(%rax)
			        RL[low6].dw_value_type = DW_EXPR_OFFSET;
  800420a814:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420a818:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a81c:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a820:	48 89 d0             	mov    %rdx,%rax
  800420a823:	48 01 c0             	add    %rax,%rax
  800420a826:	48 01 d0             	add    %rdx,%rax
  800420a829:	48 c1 e0 03          	shl    $0x3,%rax
  800420a82d:	48 01 c8             	add    %rcx,%rax
  800420a830:	c6 40 01 00          	movb   $0x0,0x1(%rax)
			        RL[low6].dw_regnum = dbg->dbg_frame_cfa_value;
  800420a834:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420a838:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a83c:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a840:	48 89 d0             	mov    %rdx,%rax
  800420a843:	48 01 c0             	add    %rax,%rax
  800420a846:	48 01 d0             	add    %rdx,%rax
  800420a849:	48 c1 e0 03          	shl    $0x3,%rax
  800420a84d:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420a851:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420a855:	0f b7 40 4c          	movzwl 0x4c(%rax),%eax
  800420a859:	66 89 42 02          	mov    %ax,0x2(%rdx)
			        RL[low6].dw_offset_or_block_len =
  800420a85d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420a861:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a865:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a869:	48 89 d0             	mov    %rdx,%rax
  800420a86c:	48 01 c0             	add    %rax,%rax
  800420a86f:	48 01 d0             	add    %rdx,%rax
  800420a872:	48 c1 e0 03          	shl    $0x3,%rax
  800420a876:	48 8d 1c 01          	lea    (%rcx,%rax,1),%rbx
					_dwarf_decode_uleb128(&p) * daf;
  800420a87a:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420a87e:	48 89 c7             	mov    %rax,%rdi
  800420a881:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420a888:	00 00 00 
  800420a88b:	ff d0                	callq  *%rax
  800420a88d:	48 8b 95 70 ff ff ff 	mov    -0x90(%rbp),%rdx
  800420a894:	48 0f af c2          	imul   %rdx,%rax
			        *row_pc = pc;
			        CHECK_TABLE_SIZE(low6);
			        RL[low6].dw_offset_relevant = 1;
			        RL[low6].dw_value_type = DW_EXPR_OFFSET;
			        RL[low6].dw_regnum = dbg->dbg_frame_cfa_value;
			        RL[low6].dw_offset_or_block_len =
  800420a898:	48 89 43 08          	mov    %rax,0x8(%rbx)
					_dwarf_decode_uleb128(&p) * daf;
			        break;
  800420a89c:	e9 85 00 00 00       	jmpq   800420a926 <_dwarf_frame_run_inst+0x26f>
			case DW_CFA_restore:
			        *row_pc = pc;
  800420a8a1:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420a8a5:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420a8a9:	48 89 10             	mov    %rdx,(%rax)
			        CHECK_TABLE_SIZE(low6);
  800420a8ac:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a8b0:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420a8b4:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420a8b8:	66 39 c2             	cmp    %ax,%dx
  800420a8bb:	72 0c                	jb     800420a8c9 <_dwarf_frame_run_inst+0x212>
  800420a8bd:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420a8c4:	e9 bd 0b 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			        memcpy(&RL[low6], &INITRL[low6],
  800420a8c9:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420a8cd:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420a8d1:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a8d5:	48 89 d0             	mov    %rdx,%rax
  800420a8d8:	48 01 c0             	add    %rax,%rax
  800420a8db:	48 01 d0             	add    %rdx,%rax
  800420a8de:	48 c1 e0 03          	shl    $0x3,%rax
  800420a8e2:	48 01 c1             	add    %rax,%rcx
  800420a8e5:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420a8e9:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420a8ed:	0f b6 55 de          	movzbl -0x22(%rbp),%edx
  800420a8f1:	48 89 d0             	mov    %rdx,%rax
  800420a8f4:	48 01 c0             	add    %rax,%rax
  800420a8f7:	48 01 d0             	add    %rdx,%rax
  800420a8fa:	48 c1 e0 03          	shl    $0x3,%rax
  800420a8fe:	48 01 f0             	add    %rsi,%rax
  800420a901:	ba 18 00 00 00       	mov    $0x18,%edx
  800420a906:	48 89 ce             	mov    %rcx,%rsi
  800420a909:	48 89 c7             	mov    %rax,%rdi
  800420a90c:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  800420a913:	00 00 00 
  800420a916:	ff d0                	callq  *%rax
				       sizeof(Dwarf_Regtable_Entry3));
			        break;
  800420a918:	eb 0c                	jmp    800420a926 <_dwarf_frame_run_inst+0x26f>
			default:
			        DWARF_SET_ERROR(dbg, error,
						DW_DLE_FRAME_INSTR_EXEC_ERROR);
			        ret = DW_DLE_FRAME_INSTR_EXEC_ERROR;
  800420a91a:	c7 45 ec 15 00 00 00 	movl   $0x15,-0x14(%rbp)
			        goto program_done;
  800420a921:	e9 60 0b 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			}

			continue;
  800420a926:	e9 4d 0b 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		}

		switch (low6) {
  800420a92b:	0f b6 45 de          	movzbl -0x22(%rbp),%eax
  800420a92f:	83 f8 16             	cmp    $0x16,%eax
  800420a932:	0f 87 37 0b 00 00    	ja     800420b46f <_dwarf_frame_run_inst+0xdb8>
  800420a938:	89 c0                	mov    %eax,%eax
  800420a93a:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  800420a941:	00 
  800420a942:	48 b8 60 fd 20 04 80 	movabs $0x800420fd60,%rax
  800420a949:	00 00 00 
  800420a94c:	48 01 d0             	add    %rdx,%rax
  800420a94f:	48 8b 00             	mov    (%rax),%rax
  800420a952:	ff e0                	jmpq   *%rax
		case DW_CFA_set_loc:
			pc = dbg->decode(&p, dbg->dbg_pointer_size);
  800420a954:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420a958:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420a95c:	48 8b 55 98          	mov    -0x68(%rbp),%rdx
  800420a960:	8b 4a 28             	mov    0x28(%rdx),%ecx
  800420a963:	48 8d 55 a0          	lea    -0x60(%rbp),%rdx
  800420a967:	89 ce                	mov    %ecx,%esi
  800420a969:	48 89 d7             	mov    %rdx,%rdi
  800420a96c:	ff d0                	callq  *%rax
  800420a96e:	48 89 45 10          	mov    %rax,0x10(%rbp)
			if (pc_req < pc)
  800420a972:	48 8b 45 18          	mov    0x18(%rbp),%rax
  800420a976:	48 3b 45 10          	cmp    0x10(%rbp),%rax
  800420a97a:	73 05                	jae    800420a981 <_dwarf_frame_run_inst+0x2ca>
			        goto program_done;
  800420a97c:	e9 05 0b 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			break;
  800420a981:	e9 f2 0a 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_advance_loc1:
			pc += dbg->decode(&p, 1) * caf;
  800420a986:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420a98a:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420a98e:	48 8d 55 a0          	lea    -0x60(%rbp),%rdx
  800420a992:	be 01 00 00 00       	mov    $0x1,%esi
  800420a997:	48 89 d7             	mov    %rdx,%rdi
  800420a99a:	ff d0                	callq  *%rax
  800420a99c:	48 0f af 85 78 ff ff 	imul   -0x88(%rbp),%rax
  800420a9a3:	ff 
  800420a9a4:	48 01 45 10          	add    %rax,0x10(%rbp)
			if (pc_req < pc)
  800420a9a8:	48 8b 45 18          	mov    0x18(%rbp),%rax
  800420a9ac:	48 3b 45 10          	cmp    0x10(%rbp),%rax
  800420a9b0:	73 05                	jae    800420a9b7 <_dwarf_frame_run_inst+0x300>
			        goto program_done;
  800420a9b2:	e9 cf 0a 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			break;
  800420a9b7:	e9 bc 0a 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_advance_loc2:
			pc += dbg->decode(&p, 2) * caf;
  800420a9bc:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420a9c0:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420a9c4:	48 8d 55 a0          	lea    -0x60(%rbp),%rdx
  800420a9c8:	be 02 00 00 00       	mov    $0x2,%esi
  800420a9cd:	48 89 d7             	mov    %rdx,%rdi
  800420a9d0:	ff d0                	callq  *%rax
  800420a9d2:	48 0f af 85 78 ff ff 	imul   -0x88(%rbp),%rax
  800420a9d9:	ff 
  800420a9da:	48 01 45 10          	add    %rax,0x10(%rbp)
			if (pc_req < pc)
  800420a9de:	48 8b 45 18          	mov    0x18(%rbp),%rax
  800420a9e2:	48 3b 45 10          	cmp    0x10(%rbp),%rax
  800420a9e6:	73 05                	jae    800420a9ed <_dwarf_frame_run_inst+0x336>
			        goto program_done;
  800420a9e8:	e9 99 0a 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			break;
  800420a9ed:	e9 86 0a 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_advance_loc4:
			pc += dbg->decode(&p, 4) * caf;
  800420a9f2:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420a9f6:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420a9fa:	48 8d 55 a0          	lea    -0x60(%rbp),%rdx
  800420a9fe:	be 04 00 00 00       	mov    $0x4,%esi
  800420aa03:	48 89 d7             	mov    %rdx,%rdi
  800420aa06:	ff d0                	callq  *%rax
  800420aa08:	48 0f af 85 78 ff ff 	imul   -0x88(%rbp),%rax
  800420aa0f:	ff 
  800420aa10:	48 01 45 10          	add    %rax,0x10(%rbp)
			if (pc_req < pc)
  800420aa14:	48 8b 45 18          	mov    0x18(%rbp),%rax
  800420aa18:	48 3b 45 10          	cmp    0x10(%rbp),%rax
  800420aa1c:	73 05                	jae    800420aa23 <_dwarf_frame_run_inst+0x36c>
			        goto program_done;
  800420aa1e:	e9 63 0a 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			break;
  800420aa23:	e9 50 0a 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_offset_extended:
			*row_pc = pc;
  800420aa28:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420aa2c:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420aa30:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420aa33:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420aa37:	48 89 c7             	mov    %rax,%rdi
  800420aa3a:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420aa41:	00 00 00 
  800420aa44:	ff d0                	callq  *%rax
  800420aa46:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			uoff = _dwarf_decode_uleb128(&p);
  800420aa4a:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420aa4e:	48 89 c7             	mov    %rax,%rdi
  800420aa51:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420aa58:	00 00 00 
  800420aa5b:	ff d0                	callq  *%rax
  800420aa5d:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420aa61:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420aa65:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420aa69:	0f b7 c0             	movzwl %ax,%eax
  800420aa6c:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420aa70:	77 0c                	ja     800420aa7e <_dwarf_frame_run_inst+0x3c7>
  800420aa72:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420aa79:	e9 08 0a 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 1;
  800420aa7e:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420aa82:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420aa86:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420aa8a:	48 89 d0             	mov    %rdx,%rax
  800420aa8d:	48 01 c0             	add    %rax,%rax
  800420aa90:	48 01 d0             	add    %rdx,%rax
  800420aa93:	48 c1 e0 03          	shl    $0x3,%rax
  800420aa97:	48 01 c8             	add    %rcx,%rax
  800420aa9a:	c6 00 01             	movb   $0x1,(%rax)
			RL[reg].dw_value_type = DW_EXPR_OFFSET;
  800420aa9d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420aaa1:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420aaa5:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420aaa9:	48 89 d0             	mov    %rdx,%rax
  800420aaac:	48 01 c0             	add    %rax,%rax
  800420aaaf:	48 01 d0             	add    %rdx,%rax
  800420aab2:	48 c1 e0 03          	shl    $0x3,%rax
  800420aab6:	48 01 c8             	add    %rcx,%rax
  800420aab9:	c6 40 01 00          	movb   $0x0,0x1(%rax)
			RL[reg].dw_regnum = dbg->dbg_frame_cfa_value;
  800420aabd:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420aac1:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420aac5:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420aac9:	48 89 d0             	mov    %rdx,%rax
  800420aacc:	48 01 c0             	add    %rax,%rax
  800420aacf:	48 01 d0             	add    %rdx,%rax
  800420aad2:	48 c1 e0 03          	shl    $0x3,%rax
  800420aad6:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420aada:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420aade:	0f b7 40 4c          	movzwl 0x4c(%rax),%eax
  800420aae2:	66 89 42 02          	mov    %ax,0x2(%rdx)
			RL[reg].dw_offset_or_block_len = uoff * daf;
  800420aae6:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420aaea:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420aaee:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420aaf2:	48 89 d0             	mov    %rdx,%rax
  800420aaf5:	48 01 c0             	add    %rax,%rax
  800420aaf8:	48 01 d0             	add    %rdx,%rax
  800420aafb:	48 c1 e0 03          	shl    $0x3,%rax
  800420aaff:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420ab03:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  800420ab0a:	48 0f af 45 c8       	imul   -0x38(%rbp),%rax
  800420ab0f:	48 89 42 08          	mov    %rax,0x8(%rdx)
			break;
  800420ab13:	e9 60 09 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_restore_extended:
			*row_pc = pc;
  800420ab18:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420ab1c:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420ab20:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420ab23:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420ab27:	48 89 c7             	mov    %rax,%rdi
  800420ab2a:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ab31:	00 00 00 
  800420ab34:	ff d0                	callq  *%rax
  800420ab36:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420ab3a:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ab3e:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420ab42:	0f b7 c0             	movzwl %ax,%eax
  800420ab45:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420ab49:	77 0c                	ja     800420ab57 <_dwarf_frame_run_inst+0x4a0>
  800420ab4b:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420ab52:	e9 2f 09 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			memcpy(&RL[reg], &INITRL[reg],
  800420ab57:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420ab5b:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420ab5f:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ab63:	48 89 d0             	mov    %rdx,%rax
  800420ab66:	48 01 c0             	add    %rax,%rax
  800420ab69:	48 01 d0             	add    %rdx,%rax
  800420ab6c:	48 c1 e0 03          	shl    $0x3,%rax
  800420ab70:	48 01 c1             	add    %rax,%rcx
  800420ab73:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ab77:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420ab7b:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ab7f:	48 89 d0             	mov    %rdx,%rax
  800420ab82:	48 01 c0             	add    %rax,%rax
  800420ab85:	48 01 d0             	add    %rdx,%rax
  800420ab88:	48 c1 e0 03          	shl    $0x3,%rax
  800420ab8c:	48 01 f0             	add    %rsi,%rax
  800420ab8f:	ba 18 00 00 00       	mov    $0x18,%edx
  800420ab94:	48 89 ce             	mov    %rcx,%rsi
  800420ab97:	48 89 c7             	mov    %rax,%rdi
  800420ab9a:	48 b8 69 81 20 04 80 	movabs $0x8004208169,%rax
  800420aba1:	00 00 00 
  800420aba4:	ff d0                	callq  *%rax
			       sizeof(Dwarf_Regtable_Entry3));
			break;
  800420aba6:	e9 cd 08 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_undefined:
			*row_pc = pc;
  800420abab:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420abaf:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420abb3:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420abb6:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420abba:	48 89 c7             	mov    %rax,%rdi
  800420abbd:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420abc4:	00 00 00 
  800420abc7:	ff d0                	callq  *%rax
  800420abc9:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420abcd:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420abd1:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420abd5:	0f b7 c0             	movzwl %ax,%eax
  800420abd8:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420abdc:	77 0c                	ja     800420abea <_dwarf_frame_run_inst+0x533>
  800420abde:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420abe5:	e9 9c 08 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 0;
  800420abea:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420abee:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420abf2:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420abf6:	48 89 d0             	mov    %rdx,%rax
  800420abf9:	48 01 c0             	add    %rax,%rax
  800420abfc:	48 01 d0             	add    %rdx,%rax
  800420abff:	48 c1 e0 03          	shl    $0x3,%rax
  800420ac03:	48 01 c8             	add    %rcx,%rax
  800420ac06:	c6 00 00             	movb   $0x0,(%rax)
			RL[reg].dw_regnum = dbg->dbg_frame_undefined_value;
  800420ac09:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ac0d:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420ac11:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ac15:	48 89 d0             	mov    %rdx,%rax
  800420ac18:	48 01 c0             	add    %rax,%rax
  800420ac1b:	48 01 d0             	add    %rdx,%rax
  800420ac1e:	48 c1 e0 03          	shl    $0x3,%rax
  800420ac22:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420ac26:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420ac2a:	0f b7 40 50          	movzwl 0x50(%rax),%eax
  800420ac2e:	66 89 42 02          	mov    %ax,0x2(%rdx)
			break;
  800420ac32:	e9 41 08 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_same_value:
			reg = _dwarf_decode_uleb128(&p);
  800420ac37:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420ac3b:	48 89 c7             	mov    %rax,%rdi
  800420ac3e:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ac45:	00 00 00 
  800420ac48:	ff d0                	callq  *%rax
  800420ac4a:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420ac4e:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ac52:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420ac56:	0f b7 c0             	movzwl %ax,%eax
  800420ac59:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420ac5d:	77 0c                	ja     800420ac6b <_dwarf_frame_run_inst+0x5b4>
  800420ac5f:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420ac66:	e9 1b 08 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 0;
  800420ac6b:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ac6f:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420ac73:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ac77:	48 89 d0             	mov    %rdx,%rax
  800420ac7a:	48 01 c0             	add    %rax,%rax
  800420ac7d:	48 01 d0             	add    %rdx,%rax
  800420ac80:	48 c1 e0 03          	shl    $0x3,%rax
  800420ac84:	48 01 c8             	add    %rcx,%rax
  800420ac87:	c6 00 00             	movb   $0x0,(%rax)
			RL[reg].dw_regnum = dbg->dbg_frame_same_value;
  800420ac8a:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ac8e:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420ac92:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ac96:	48 89 d0             	mov    %rdx,%rax
  800420ac99:	48 01 c0             	add    %rax,%rax
  800420ac9c:	48 01 d0             	add    %rdx,%rax
  800420ac9f:	48 c1 e0 03          	shl    $0x3,%rax
  800420aca3:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420aca7:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420acab:	0f b7 40 4e          	movzwl 0x4e(%rax),%eax
  800420acaf:	66 89 42 02          	mov    %ax,0x2(%rdx)
			break;
  800420acb3:	e9 c0 07 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_register:
			*row_pc = pc;
  800420acb8:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420acbc:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420acc0:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420acc3:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420acc7:	48 89 c7             	mov    %rax,%rdi
  800420acca:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420acd1:	00 00 00 
  800420acd4:	ff d0                	callq  *%rax
  800420acd6:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			reg2 = _dwarf_decode_uleb128(&p);
  800420acda:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420acde:	48 89 c7             	mov    %rax,%rdi
  800420ace1:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ace8:	00 00 00 
  800420aceb:	ff d0                	callq  *%rax
  800420aced:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420acf1:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420acf5:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420acf9:	0f b7 c0             	movzwl %ax,%eax
  800420acfc:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420ad00:	77 0c                	ja     800420ad0e <_dwarf_frame_run_inst+0x657>
  800420ad02:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420ad09:	e9 78 07 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 0;
  800420ad0e:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ad12:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420ad16:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ad1a:	48 89 d0             	mov    %rdx,%rax
  800420ad1d:	48 01 c0             	add    %rax,%rax
  800420ad20:	48 01 d0             	add    %rdx,%rax
  800420ad23:	48 c1 e0 03          	shl    $0x3,%rax
  800420ad27:	48 01 c8             	add    %rcx,%rax
  800420ad2a:	c6 00 00             	movb   $0x0,(%rax)
			RL[reg].dw_regnum = reg2;
  800420ad2d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ad31:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420ad35:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ad39:	48 89 d0             	mov    %rdx,%rax
  800420ad3c:	48 01 c0             	add    %rax,%rax
  800420ad3f:	48 01 d0             	add    %rdx,%rax
  800420ad42:	48 c1 e0 03          	shl    $0x3,%rax
  800420ad46:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420ad4a:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420ad4e:	66 89 42 02          	mov    %ax,0x2(%rdx)
			break;
  800420ad52:	e9 21 07 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_remember_state:
			_dwarf_frame_regtable_copy(dbg, &saved_rt, rt, error);
  800420ad57:	48 8b 55 90          	mov    -0x70(%rbp),%rdx
  800420ad5b:	48 8b 4d 28          	mov    0x28(%rbp),%rcx
  800420ad5f:	48 8d 75 a8          	lea    -0x58(%rbp),%rsi
  800420ad63:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420ad67:	48 89 c7             	mov    %rax,%rdi
  800420ad6a:	48 b8 e6 a4 20 04 80 	movabs $0x800420a4e6,%rax
  800420ad71:	00 00 00 
  800420ad74:	ff d0                	callq  *%rax
			break;
  800420ad76:	e9 fd 06 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_restore_state:
			*row_pc = pc;
  800420ad7b:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420ad7f:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420ad83:	48 89 10             	mov    %rdx,(%rax)
			_dwarf_frame_regtable_copy(dbg, &rt, saved_rt, error);
  800420ad86:	48 8b 55 a8          	mov    -0x58(%rbp),%rdx
  800420ad8a:	48 8b 4d 28          	mov    0x28(%rbp),%rcx
  800420ad8e:	48 8d 75 90          	lea    -0x70(%rbp),%rsi
  800420ad92:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420ad96:	48 89 c7             	mov    %rax,%rdi
  800420ad99:	48 b8 e6 a4 20 04 80 	movabs $0x800420a4e6,%rax
  800420ada0:	00 00 00 
  800420ada3:	ff d0                	callq  *%rax
			break;
  800420ada5:	e9 ce 06 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_def_cfa:
			*row_pc = pc;
  800420adaa:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420adae:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420adb2:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420adb5:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420adb9:	48 89 c7             	mov    %rax,%rdi
  800420adbc:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420adc3:	00 00 00 
  800420adc6:	ff d0                	callq  *%rax
  800420adc8:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			uoff = _dwarf_decode_uleb128(&p);
  800420adcc:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420add0:	48 89 c7             	mov    %rax,%rdi
  800420add3:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420adda:	00 00 00 
  800420addd:	ff d0                	callq  *%rax
  800420addf:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
			CFA.dw_offset_relevant = 1;
  800420ade3:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ade7:	c6 00 01             	movb   $0x1,(%rax)
			CFA.dw_value_type = DW_EXPR_OFFSET;
  800420adea:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420adee:	c6 40 01 00          	movb   $0x0,0x1(%rax)
			CFA.dw_regnum = reg;
  800420adf2:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420adf6:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420adfa:	66 89 50 02          	mov    %dx,0x2(%rax)
			CFA.dw_offset_or_block_len = uoff;
  800420adfe:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ae02:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420ae06:	48 89 50 08          	mov    %rdx,0x8(%rax)
			break;
  800420ae0a:	e9 69 06 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_def_cfa_register:
			*row_pc = pc;
  800420ae0f:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420ae13:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420ae17:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420ae1a:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420ae1e:	48 89 c7             	mov    %rax,%rdi
  800420ae21:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ae28:	00 00 00 
  800420ae2b:	ff d0                	callq  *%rax
  800420ae2d:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			CFA.dw_regnum = reg;
  800420ae31:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ae35:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ae39:	66 89 50 02          	mov    %dx,0x2(%rax)
			 * Note that DW_CFA_def_cfa_register change the CFA
			 * rule register while keep the old offset. So we
			 * should not touch the CFA.dw_offset_relevant flag
			 * here.
			 */
			break;
  800420ae3d:	e9 36 06 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_def_cfa_offset:
			*row_pc = pc;
  800420ae42:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420ae46:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420ae4a:	48 89 10             	mov    %rdx,(%rax)
			uoff = _dwarf_decode_uleb128(&p);
  800420ae4d:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420ae51:	48 89 c7             	mov    %rax,%rdi
  800420ae54:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ae5b:	00 00 00 
  800420ae5e:	ff d0                	callq  *%rax
  800420ae60:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
			CFA.dw_offset_relevant = 1;
  800420ae64:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ae68:	c6 00 01             	movb   $0x1,(%rax)
			CFA.dw_value_type = DW_EXPR_OFFSET;
  800420ae6b:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ae6f:	c6 40 01 00          	movb   $0x0,0x1(%rax)
			CFA.dw_offset_or_block_len = uoff;
  800420ae73:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ae77:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420ae7b:	48 89 50 08          	mov    %rdx,0x8(%rax)
			break;
  800420ae7f:	e9 f4 05 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_def_cfa_expression:
			*row_pc = pc;
  800420ae84:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420ae88:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420ae8c:	48 89 10             	mov    %rdx,(%rax)
			CFA.dw_offset_relevant = 0;
  800420ae8f:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ae93:	c6 00 00             	movb   $0x0,(%rax)
			CFA.dw_value_type = DW_EXPR_EXPRESSION;
  800420ae96:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420ae9a:	c6 40 01 02          	movb   $0x2,0x1(%rax)
			CFA.dw_offset_or_block_len = _dwarf_decode_uleb128(&p);
  800420ae9e:	48 8b 5d 90          	mov    -0x70(%rbp),%rbx
  800420aea2:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420aea6:	48 89 c7             	mov    %rax,%rdi
  800420aea9:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420aeb0:	00 00 00 
  800420aeb3:	ff d0                	callq  *%rax
  800420aeb5:	48 89 43 08          	mov    %rax,0x8(%rbx)
			CFA.dw_block_ptr = p;
  800420aeb9:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420aebd:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800420aec1:	48 89 50 10          	mov    %rdx,0x10(%rax)
			p += CFA.dw_offset_or_block_len;
  800420aec5:	48 8b 55 a0          	mov    -0x60(%rbp),%rdx
  800420aec9:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420aecd:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420aed1:	48 01 d0             	add    %rdx,%rax
  800420aed4:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
			break;
  800420aed8:	e9 9b 05 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_expression:
			*row_pc = pc;
  800420aedd:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420aee1:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420aee5:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420aee8:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420aeec:	48 89 c7             	mov    %rax,%rdi
  800420aeef:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420aef6:	00 00 00 
  800420aef9:	ff d0                	callq  *%rax
  800420aefb:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420aeff:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420af03:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420af07:	0f b7 c0             	movzwl %ax,%eax
  800420af0a:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420af0e:	77 0c                	ja     800420af1c <_dwarf_frame_run_inst+0x865>
  800420af10:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420af17:	e9 6a 05 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 0;
  800420af1c:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420af20:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420af24:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420af28:	48 89 d0             	mov    %rdx,%rax
  800420af2b:	48 01 c0             	add    %rax,%rax
  800420af2e:	48 01 d0             	add    %rdx,%rax
  800420af31:	48 c1 e0 03          	shl    $0x3,%rax
  800420af35:	48 01 c8             	add    %rcx,%rax
  800420af38:	c6 00 00             	movb   $0x0,(%rax)
			RL[reg].dw_value_type = DW_EXPR_EXPRESSION;
  800420af3b:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420af3f:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420af43:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420af47:	48 89 d0             	mov    %rdx,%rax
  800420af4a:	48 01 c0             	add    %rax,%rax
  800420af4d:	48 01 d0             	add    %rdx,%rax
  800420af50:	48 c1 e0 03          	shl    $0x3,%rax
  800420af54:	48 01 c8             	add    %rcx,%rax
  800420af57:	c6 40 01 02          	movb   $0x2,0x1(%rax)
			RL[reg].dw_offset_or_block_len =
  800420af5b:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420af5f:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420af63:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420af67:	48 89 d0             	mov    %rdx,%rax
  800420af6a:	48 01 c0             	add    %rax,%rax
  800420af6d:	48 01 d0             	add    %rdx,%rax
  800420af70:	48 c1 e0 03          	shl    $0x3,%rax
  800420af74:	48 8d 1c 01          	lea    (%rcx,%rax,1),%rbx
				_dwarf_decode_uleb128(&p);
  800420af78:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420af7c:	48 89 c7             	mov    %rax,%rdi
  800420af7f:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420af86:	00 00 00 
  800420af89:	ff d0                	callq  *%rax
			*row_pc = pc;
			reg = _dwarf_decode_uleb128(&p);
			CHECK_TABLE_SIZE(reg);
			RL[reg].dw_offset_relevant = 0;
			RL[reg].dw_value_type = DW_EXPR_EXPRESSION;
			RL[reg].dw_offset_or_block_len =
  800420af8b:	48 89 43 08          	mov    %rax,0x8(%rbx)
				_dwarf_decode_uleb128(&p);
			RL[reg].dw_block_ptr = p;
  800420af8f:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420af93:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420af97:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420af9b:	48 89 d0             	mov    %rdx,%rax
  800420af9e:	48 01 c0             	add    %rax,%rax
  800420afa1:	48 01 d0             	add    %rdx,%rax
  800420afa4:	48 c1 e0 03          	shl    $0x3,%rax
  800420afa8:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420afac:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420afb0:	48 89 42 10          	mov    %rax,0x10(%rdx)
			p += RL[reg].dw_offset_or_block_len;
  800420afb4:	48 8b 4d a0          	mov    -0x60(%rbp),%rcx
  800420afb8:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420afbc:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420afc0:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420afc4:	48 89 d0             	mov    %rdx,%rax
  800420afc7:	48 01 c0             	add    %rax,%rax
  800420afca:	48 01 d0             	add    %rdx,%rax
  800420afcd:	48 c1 e0 03          	shl    $0x3,%rax
  800420afd1:	48 01 f0             	add    %rsi,%rax
  800420afd4:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420afd8:	48 01 c8             	add    %rcx,%rax
  800420afdb:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
			break;
  800420afdf:	e9 94 04 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_offset_extended_sf:
			*row_pc = pc;
  800420afe4:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420afe8:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420afec:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420afef:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420aff3:	48 89 c7             	mov    %rax,%rdi
  800420aff6:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420affd:	00 00 00 
  800420b000:	ff d0                	callq  *%rax
  800420b002:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			soff = _dwarf_decode_sleb128(&p);
  800420b006:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b00a:	48 89 c7             	mov    %rax,%rdi
  800420b00d:	48 b8 58 8b 20 04 80 	movabs $0x8004208b58,%rax
  800420b014:	00 00 00 
  800420b017:	ff d0                	callq  *%rax
  800420b019:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420b01d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b021:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420b025:	0f b7 c0             	movzwl %ax,%eax
  800420b028:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420b02c:	77 0c                	ja     800420b03a <_dwarf_frame_run_inst+0x983>
  800420b02e:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420b035:	e9 4c 04 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 1;
  800420b03a:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b03e:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b042:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b046:	48 89 d0             	mov    %rdx,%rax
  800420b049:	48 01 c0             	add    %rax,%rax
  800420b04c:	48 01 d0             	add    %rdx,%rax
  800420b04f:	48 c1 e0 03          	shl    $0x3,%rax
  800420b053:	48 01 c8             	add    %rcx,%rax
  800420b056:	c6 00 01             	movb   $0x1,(%rax)
			RL[reg].dw_value_type = DW_EXPR_OFFSET;
  800420b059:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b05d:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b061:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b065:	48 89 d0             	mov    %rdx,%rax
  800420b068:	48 01 c0             	add    %rax,%rax
  800420b06b:	48 01 d0             	add    %rdx,%rax
  800420b06e:	48 c1 e0 03          	shl    $0x3,%rax
  800420b072:	48 01 c8             	add    %rcx,%rax
  800420b075:	c6 40 01 00          	movb   $0x0,0x1(%rax)
			RL[reg].dw_regnum = dbg->dbg_frame_cfa_value;
  800420b079:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b07d:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b081:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b085:	48 89 d0             	mov    %rdx,%rax
  800420b088:	48 01 c0             	add    %rax,%rax
  800420b08b:	48 01 d0             	add    %rdx,%rax
  800420b08e:	48 c1 e0 03          	shl    $0x3,%rax
  800420b092:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b096:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420b09a:	0f b7 40 4c          	movzwl 0x4c(%rax),%eax
  800420b09e:	66 89 42 02          	mov    %ax,0x2(%rdx)
			RL[reg].dw_offset_or_block_len = soff * daf;
  800420b0a2:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b0a6:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b0aa:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b0ae:	48 89 d0             	mov    %rdx,%rax
  800420b0b1:	48 01 c0             	add    %rax,%rax
  800420b0b4:	48 01 d0             	add    %rdx,%rax
  800420b0b7:	48 c1 e0 03          	shl    $0x3,%rax
  800420b0bb:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b0bf:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  800420b0c6:	48 0f af 45 b8       	imul   -0x48(%rbp),%rax
  800420b0cb:	48 89 42 08          	mov    %rax,0x8(%rdx)
			break;
  800420b0cf:	e9 a4 03 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_def_cfa_sf:
			*row_pc = pc;
  800420b0d4:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420b0d8:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420b0dc:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420b0df:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b0e3:	48 89 c7             	mov    %rax,%rdi
  800420b0e6:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420b0ed:	00 00 00 
  800420b0f0:	ff d0                	callq  *%rax
  800420b0f2:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			soff = _dwarf_decode_sleb128(&p);
  800420b0f6:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b0fa:	48 89 c7             	mov    %rax,%rdi
  800420b0fd:	48 b8 58 8b 20 04 80 	movabs $0x8004208b58,%rax
  800420b104:	00 00 00 
  800420b107:	ff d0                	callq  *%rax
  800420b109:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
			CFA.dw_offset_relevant = 1;
  800420b10d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b111:	c6 00 01             	movb   $0x1,(%rax)
			CFA.dw_value_type = DW_EXPR_OFFSET;
  800420b114:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b118:	c6 40 01 00          	movb   $0x0,0x1(%rax)
			CFA.dw_regnum = reg;
  800420b11c:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b120:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b124:	66 89 50 02          	mov    %dx,0x2(%rax)
			CFA.dw_offset_or_block_len = soff * daf;
  800420b128:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b12c:	48 8b 95 70 ff ff ff 	mov    -0x90(%rbp),%rdx
  800420b133:	48 0f af 55 b8       	imul   -0x48(%rbp),%rdx
  800420b138:	48 89 50 08          	mov    %rdx,0x8(%rax)
			break;
  800420b13c:	e9 37 03 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_def_cfa_offset_sf:
			*row_pc = pc;
  800420b141:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420b145:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420b149:	48 89 10             	mov    %rdx,(%rax)
			soff = _dwarf_decode_sleb128(&p);
  800420b14c:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b150:	48 89 c7             	mov    %rax,%rdi
  800420b153:	48 b8 58 8b 20 04 80 	movabs $0x8004208b58,%rax
  800420b15a:	00 00 00 
  800420b15d:	ff d0                	callq  *%rax
  800420b15f:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
			CFA.dw_offset_relevant = 1;
  800420b163:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b167:	c6 00 01             	movb   $0x1,(%rax)
			CFA.dw_value_type = DW_EXPR_OFFSET;
  800420b16a:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b16e:	c6 40 01 00          	movb   $0x0,0x1(%rax)
			CFA.dw_offset_or_block_len = soff * daf;
  800420b172:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b176:	48 8b 95 70 ff ff ff 	mov    -0x90(%rbp),%rdx
  800420b17d:	48 0f af 55 b8       	imul   -0x48(%rbp),%rdx
  800420b182:	48 89 50 08          	mov    %rdx,0x8(%rax)
			break;
  800420b186:	e9 ed 02 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_val_offset:
			*row_pc = pc;
  800420b18b:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420b18f:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420b193:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420b196:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b19a:	48 89 c7             	mov    %rax,%rdi
  800420b19d:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420b1a4:	00 00 00 
  800420b1a7:	ff d0                	callq  *%rax
  800420b1a9:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			uoff = _dwarf_decode_uleb128(&p);
  800420b1ad:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b1b1:	48 89 c7             	mov    %rax,%rdi
  800420b1b4:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420b1bb:	00 00 00 
  800420b1be:	ff d0                	callq  *%rax
  800420b1c0:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420b1c4:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b1c8:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420b1cc:	0f b7 c0             	movzwl %ax,%eax
  800420b1cf:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420b1d3:	77 0c                	ja     800420b1e1 <_dwarf_frame_run_inst+0xb2a>
  800420b1d5:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420b1dc:	e9 a5 02 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 1;
  800420b1e1:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b1e5:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b1e9:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b1ed:	48 89 d0             	mov    %rdx,%rax
  800420b1f0:	48 01 c0             	add    %rax,%rax
  800420b1f3:	48 01 d0             	add    %rdx,%rax
  800420b1f6:	48 c1 e0 03          	shl    $0x3,%rax
  800420b1fa:	48 01 c8             	add    %rcx,%rax
  800420b1fd:	c6 00 01             	movb   $0x1,(%rax)
			RL[reg].dw_value_type = DW_EXPR_VAL_OFFSET;
  800420b200:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b204:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b208:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b20c:	48 89 d0             	mov    %rdx,%rax
  800420b20f:	48 01 c0             	add    %rax,%rax
  800420b212:	48 01 d0             	add    %rdx,%rax
  800420b215:	48 c1 e0 03          	shl    $0x3,%rax
  800420b219:	48 01 c8             	add    %rcx,%rax
  800420b21c:	c6 40 01 01          	movb   $0x1,0x1(%rax)
			RL[reg].dw_regnum = dbg->dbg_frame_cfa_value;
  800420b220:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b224:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b228:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b22c:	48 89 d0             	mov    %rdx,%rax
  800420b22f:	48 01 c0             	add    %rax,%rax
  800420b232:	48 01 d0             	add    %rdx,%rax
  800420b235:	48 c1 e0 03          	shl    $0x3,%rax
  800420b239:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b23d:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420b241:	0f b7 40 4c          	movzwl 0x4c(%rax),%eax
  800420b245:	66 89 42 02          	mov    %ax,0x2(%rdx)
			RL[reg].dw_offset_or_block_len = uoff * daf;
  800420b249:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b24d:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b251:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b255:	48 89 d0             	mov    %rdx,%rax
  800420b258:	48 01 c0             	add    %rax,%rax
  800420b25b:	48 01 d0             	add    %rdx,%rax
  800420b25e:	48 c1 e0 03          	shl    $0x3,%rax
  800420b262:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b266:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  800420b26d:	48 0f af 45 c8       	imul   -0x38(%rbp),%rax
  800420b272:	48 89 42 08          	mov    %rax,0x8(%rdx)
			break;
  800420b276:	e9 fd 01 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_val_offset_sf:
			*row_pc = pc;
  800420b27b:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420b27f:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420b283:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420b286:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b28a:	48 89 c7             	mov    %rax,%rdi
  800420b28d:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420b294:	00 00 00 
  800420b297:	ff d0                	callq  *%rax
  800420b299:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			soff = _dwarf_decode_sleb128(&p);
  800420b29d:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b2a1:	48 89 c7             	mov    %rax,%rdi
  800420b2a4:	48 b8 58 8b 20 04 80 	movabs $0x8004208b58,%rax
  800420b2ab:	00 00 00 
  800420b2ae:	ff d0                	callq  *%rax
  800420b2b0:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420b2b4:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b2b8:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420b2bc:	0f b7 c0             	movzwl %ax,%eax
  800420b2bf:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420b2c3:	77 0c                	ja     800420b2d1 <_dwarf_frame_run_inst+0xc1a>
  800420b2c5:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420b2cc:	e9 b5 01 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 1;
  800420b2d1:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b2d5:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b2d9:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b2dd:	48 89 d0             	mov    %rdx,%rax
  800420b2e0:	48 01 c0             	add    %rax,%rax
  800420b2e3:	48 01 d0             	add    %rdx,%rax
  800420b2e6:	48 c1 e0 03          	shl    $0x3,%rax
  800420b2ea:	48 01 c8             	add    %rcx,%rax
  800420b2ed:	c6 00 01             	movb   $0x1,(%rax)
			RL[reg].dw_value_type = DW_EXPR_VAL_OFFSET;
  800420b2f0:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b2f4:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b2f8:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b2fc:	48 89 d0             	mov    %rdx,%rax
  800420b2ff:	48 01 c0             	add    %rax,%rax
  800420b302:	48 01 d0             	add    %rdx,%rax
  800420b305:	48 c1 e0 03          	shl    $0x3,%rax
  800420b309:	48 01 c8             	add    %rcx,%rax
  800420b30c:	c6 40 01 01          	movb   $0x1,0x1(%rax)
			RL[reg].dw_regnum = dbg->dbg_frame_cfa_value;
  800420b310:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b314:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b318:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b31c:	48 89 d0             	mov    %rdx,%rax
  800420b31f:	48 01 c0             	add    %rax,%rax
  800420b322:	48 01 d0             	add    %rdx,%rax
  800420b325:	48 c1 e0 03          	shl    $0x3,%rax
  800420b329:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b32d:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420b331:	0f b7 40 4c          	movzwl 0x4c(%rax),%eax
  800420b335:	66 89 42 02          	mov    %ax,0x2(%rdx)
			RL[reg].dw_offset_or_block_len = soff * daf;
  800420b339:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b33d:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b341:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b345:	48 89 d0             	mov    %rdx,%rax
  800420b348:	48 01 c0             	add    %rax,%rax
  800420b34b:	48 01 d0             	add    %rdx,%rax
  800420b34e:	48 c1 e0 03          	shl    $0x3,%rax
  800420b352:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b356:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  800420b35d:	48 0f af 45 b8       	imul   -0x48(%rbp),%rax
  800420b362:	48 89 42 08          	mov    %rax,0x8(%rdx)
			break;
  800420b366:	e9 0d 01 00 00       	jmpq   800420b478 <_dwarf_frame_run_inst+0xdc1>
		case DW_CFA_val_expression:
			*row_pc = pc;
  800420b36b:	48 8b 45 20          	mov    0x20(%rbp),%rax
  800420b36f:	48 8b 55 10          	mov    0x10(%rbp),%rdx
  800420b373:	48 89 10             	mov    %rdx,(%rax)
			reg = _dwarf_decode_uleb128(&p);
  800420b376:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b37a:	48 89 c7             	mov    %rax,%rdi
  800420b37d:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420b384:	00 00 00 
  800420b387:	ff d0                	callq  *%rax
  800420b389:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
			CHECK_TABLE_SIZE(reg);
  800420b38d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b391:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420b395:	0f b7 c0             	movzwl %ax,%eax
  800420b398:	48 3b 45 d0          	cmp    -0x30(%rbp),%rax
  800420b39c:	77 0c                	ja     800420b3aa <_dwarf_frame_run_inst+0xcf3>
  800420b39e:	c7 45 ec 18 00 00 00 	movl   $0x18,-0x14(%rbp)
  800420b3a5:	e9 dc 00 00 00       	jmpq   800420b486 <_dwarf_frame_run_inst+0xdcf>
			RL[reg].dw_offset_relevant = 0;
  800420b3aa:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b3ae:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b3b2:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b3b6:	48 89 d0             	mov    %rdx,%rax
  800420b3b9:	48 01 c0             	add    %rax,%rax
  800420b3bc:	48 01 d0             	add    %rdx,%rax
  800420b3bf:	48 c1 e0 03          	shl    $0x3,%rax
  800420b3c3:	48 01 c8             	add    %rcx,%rax
  800420b3c6:	c6 00 00             	movb   $0x0,(%rax)
			RL[reg].dw_value_type = DW_EXPR_VAL_EXPRESSION;
  800420b3c9:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b3cd:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b3d1:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b3d5:	48 89 d0             	mov    %rdx,%rax
  800420b3d8:	48 01 c0             	add    %rax,%rax
  800420b3db:	48 01 d0             	add    %rdx,%rax
  800420b3de:	48 c1 e0 03          	shl    $0x3,%rax
  800420b3e2:	48 01 c8             	add    %rcx,%rax
  800420b3e5:	c6 40 01 03          	movb   $0x3,0x1(%rax)
			RL[reg].dw_offset_or_block_len =
  800420b3e9:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b3ed:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b3f1:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b3f5:	48 89 d0             	mov    %rdx,%rax
  800420b3f8:	48 01 c0             	add    %rax,%rax
  800420b3fb:	48 01 d0             	add    %rdx,%rax
  800420b3fe:	48 c1 e0 03          	shl    $0x3,%rax
  800420b402:	48 8d 1c 01          	lea    (%rcx,%rax,1),%rbx
				_dwarf_decode_uleb128(&p);
  800420b406:	48 8d 45 a0          	lea    -0x60(%rbp),%rax
  800420b40a:	48 89 c7             	mov    %rax,%rdi
  800420b40d:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420b414:	00 00 00 
  800420b417:	ff d0                	callq  *%rax
			*row_pc = pc;
			reg = _dwarf_decode_uleb128(&p);
			CHECK_TABLE_SIZE(reg);
			RL[reg].dw_offset_relevant = 0;
			RL[reg].dw_value_type = DW_EXPR_VAL_EXPRESSION;
			RL[reg].dw_offset_or_block_len =
  800420b419:	48 89 43 08          	mov    %rax,0x8(%rbx)
				_dwarf_decode_uleb128(&p);
			RL[reg].dw_block_ptr = p;
  800420b41d:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b421:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b425:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b429:	48 89 d0             	mov    %rdx,%rax
  800420b42c:	48 01 c0             	add    %rax,%rax
  800420b42f:	48 01 d0             	add    %rdx,%rax
  800420b432:	48 c1 e0 03          	shl    $0x3,%rax
  800420b436:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b43a:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420b43e:	48 89 42 10          	mov    %rax,0x10(%rdx)
			p += RL[reg].dw_offset_or_block_len;
  800420b442:	48 8b 4d a0          	mov    -0x60(%rbp),%rcx
  800420b446:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420b44a:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420b44e:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420b452:	48 89 d0             	mov    %rdx,%rax
  800420b455:	48 01 c0             	add    %rax,%rax
  800420b458:	48 01 d0             	add    %rdx,%rax
  800420b45b:	48 c1 e0 03          	shl    $0x3,%rax
  800420b45f:	48 01 f0             	add    %rsi,%rax
  800420b462:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420b466:	48 01 c8             	add    %rcx,%rax
  800420b469:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
			break;
  800420b46d:	eb 09                	jmp    800420b478 <_dwarf_frame_run_inst+0xdc1>
		default:
			DWARF_SET_ERROR(dbg, error,
					DW_DLE_FRAME_INSTR_EXEC_ERROR);
			ret = DW_DLE_FRAME_INSTR_EXEC_ERROR;
  800420b46f:	c7 45 ec 15 00 00 00 	movl   $0x15,-0x14(%rbp)
			goto program_done;
  800420b476:	eb 0e                	jmp    800420b486 <_dwarf_frame_run_inst+0xdcf>
	/* Save a copy of the table as initial state. */
	_dwarf_frame_regtable_copy(dbg, &init_rt, rt, error);
	p = insts;
	pe = p + len;

	while (p < pe) {
  800420b478:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420b47c:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  800420b480:	0f 82 b8 f2 ff ff    	jb     800420a73e <_dwarf_frame_run_inst+0x87>
			goto program_done;
		}
	}

program_done:
	return (ret);
  800420b486:	8b 45 ec             	mov    -0x14(%rbp),%eax
#undef  CFA
#undef  INITCFA
#undef  RL
#undef  INITRL
#undef  CHECK_TABLE_SIZE
}
  800420b489:	48 81 c4 88 00 00 00 	add    $0x88,%rsp
  800420b490:	5b                   	pop    %rbx
  800420b491:	5d                   	pop    %rbp
  800420b492:	c3                   	retq   

000000800420b493 <_dwarf_frame_get_internal_table>:
int
_dwarf_frame_get_internal_table(Dwarf_Debug dbg, Dwarf_Fde fde,
				Dwarf_Addr pc_req, Dwarf_Regtable3 **ret_rt,
				Dwarf_Addr *ret_row_pc,
				Dwarf_Error *error)
{
  800420b493:	55                   	push   %rbp
  800420b494:	48 89 e5             	mov    %rsp,%rbp
  800420b497:	48 83 c4 80          	add    $0xffffffffffffff80,%rsp
  800420b49b:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  800420b49f:	48 89 75 c0          	mov    %rsi,-0x40(%rbp)
  800420b4a3:	48 89 55 b8          	mov    %rdx,-0x48(%rbp)
  800420b4a7:	48 89 4d b0          	mov    %rcx,-0x50(%rbp)
  800420b4ab:	4c 89 45 a8          	mov    %r8,-0x58(%rbp)
  800420b4af:	4c 89 4d a0          	mov    %r9,-0x60(%rbp)
	Dwarf_Cie cie;
	Dwarf_Regtable3 *rt;
	Dwarf_Addr row_pc;
	int i, ret;

	assert(ret_rt != NULL);
  800420b4b3:	48 83 7d b0 00       	cmpq   $0x0,-0x50(%rbp)
  800420b4b8:	75 35                	jne    800420b4ef <_dwarf_frame_get_internal_table+0x5c>
  800420b4ba:	48 b9 18 fe 20 04 80 	movabs $0x800420fe18,%rcx
  800420b4c1:	00 00 00 
  800420b4c4:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420b4cb:	00 00 00 
  800420b4ce:	be 83 01 00 00       	mov    $0x183,%esi
  800420b4d3:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420b4da:	00 00 00 
  800420b4dd:	b8 00 00 00 00       	mov    $0x0,%eax
  800420b4e2:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420b4e9:	00 00 00 
  800420b4ec:	41 ff d0             	callq  *%r8

	//dbg = fde->fde_dbg;
	assert(dbg != NULL);
  800420b4ef:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  800420b4f4:	75 35                	jne    800420b52b <_dwarf_frame_get_internal_table+0x98>
  800420b4f6:	48 b9 27 fe 20 04 80 	movabs $0x800420fe27,%rcx
  800420b4fd:	00 00 00 
  800420b500:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420b507:	00 00 00 
  800420b50a:	be 86 01 00 00       	mov    $0x186,%esi
  800420b50f:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420b516:	00 00 00 
  800420b519:	b8 00 00 00 00       	mov    $0x0,%eax
  800420b51e:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420b525:	00 00 00 
  800420b528:	41 ff d0             	callq  *%r8

	rt = dbg->dbg_internal_reg_table;
  800420b52b:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420b52f:	48 8b 40 58          	mov    0x58(%rax),%rax
  800420b533:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	/* Clear the content of regtable from previous run. */
	memset(&rt->rt3_cfa_rule, 0, sizeof(Dwarf_Regtable_Entry3));
  800420b537:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420b53b:	ba 18 00 00 00       	mov    $0x18,%edx
  800420b540:	be 00 00 00 00       	mov    $0x0,%esi
  800420b545:	48 89 c7             	mov    %rax,%rdi
  800420b548:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420b54f:	00 00 00 
  800420b552:	ff d0                	callq  *%rax
	memset(rt->rt3_rules, 0, rt->rt3_reg_table_size *
  800420b554:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420b558:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420b55c:	0f b7 d0             	movzwl %ax,%edx
  800420b55f:	48 89 d0             	mov    %rdx,%rax
  800420b562:	48 01 c0             	add    %rax,%rax
  800420b565:	48 01 d0             	add    %rdx,%rax
  800420b568:	48 c1 e0 03          	shl    $0x3,%rax
  800420b56c:	48 89 c2             	mov    %rax,%rdx
  800420b56f:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420b573:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420b577:	be 00 00 00 00       	mov    $0x0,%esi
  800420b57c:	48 89 c7             	mov    %rax,%rdi
  800420b57f:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420b586:	00 00 00 
  800420b589:	ff d0                	callq  *%rax
	       sizeof(Dwarf_Regtable_Entry3));

	/* Set rules to initial values. */
	for (i = 0; i < rt->rt3_reg_table_size; i++)
  800420b58b:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  800420b592:	eb 2f                	jmp    800420b5c3 <_dwarf_frame_get_internal_table+0x130>
		rt->rt3_rules[i].dw_regnum = dbg->dbg_frame_rule_initial_value;
  800420b594:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420b598:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b59c:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800420b59f:	48 63 d0             	movslq %eax,%rdx
  800420b5a2:	48 89 d0             	mov    %rdx,%rax
  800420b5a5:	48 01 c0             	add    %rax,%rax
  800420b5a8:	48 01 d0             	add    %rdx,%rax
  800420b5ab:	48 c1 e0 03          	shl    $0x3,%rax
  800420b5af:	48 8d 14 01          	lea    (%rcx,%rax,1),%rdx
  800420b5b3:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420b5b7:	0f b7 40 4a          	movzwl 0x4a(%rax),%eax
  800420b5bb:	66 89 42 02          	mov    %ax,0x2(%rdx)
	memset(&rt->rt3_cfa_rule, 0, sizeof(Dwarf_Regtable_Entry3));
	memset(rt->rt3_rules, 0, rt->rt3_reg_table_size *
	       sizeof(Dwarf_Regtable_Entry3));

	/* Set rules to initial values. */
	for (i = 0; i < rt->rt3_reg_table_size; i++)
  800420b5bf:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
  800420b5c3:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420b5c7:	0f b7 40 18          	movzwl 0x18(%rax),%eax
  800420b5cb:	0f b7 c0             	movzwl %ax,%eax
  800420b5ce:	3b 45 fc             	cmp    -0x4(%rbp),%eax
  800420b5d1:	7f c1                	jg     800420b594 <_dwarf_frame_get_internal_table+0x101>
		rt->rt3_rules[i].dw_regnum = dbg->dbg_frame_rule_initial_value;

	/* Run initial instructions in CIE. */
	cie = fde->fde_cie;
  800420b5d3:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b5d7:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420b5db:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	assert(cie != NULL);
  800420b5df:	48 83 7d e8 00       	cmpq   $0x0,-0x18(%rbp)
  800420b5e4:	75 35                	jne    800420b61b <_dwarf_frame_get_internal_table+0x188>
  800420b5e6:	48 b9 33 fe 20 04 80 	movabs $0x800420fe33,%rcx
  800420b5ed:	00 00 00 
  800420b5f0:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420b5f7:	00 00 00 
  800420b5fa:	be 95 01 00 00       	mov    $0x195,%esi
  800420b5ff:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420b606:	00 00 00 
  800420b609:	b8 00 00 00 00       	mov    $0x0,%eax
  800420b60e:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420b615:	00 00 00 
  800420b618:	41 ff d0             	callq  *%r8
	ret = _dwarf_frame_run_inst(dbg, rt, cie->cie_initinst,
  800420b61b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b61f:	4c 8b 48 40          	mov    0x40(%rax),%r9
  800420b623:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b627:	4c 8b 40 38          	mov    0x38(%rax),%r8
  800420b62b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b62f:	48 8b 48 70          	mov    0x70(%rax),%rcx
  800420b633:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b637:	48 8b 50 68          	mov    0x68(%rax),%rdx
  800420b63b:	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
  800420b63f:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420b643:	48 8b 7d a0          	mov    -0x60(%rbp),%rdi
  800420b647:	48 89 7c 24 18       	mov    %rdi,0x18(%rsp)
  800420b64c:	48 8d 7d d8          	lea    -0x28(%rbp),%rdi
  800420b650:	48 89 7c 24 10       	mov    %rdi,0x10(%rsp)
  800420b655:	48 c7 44 24 08 ff ff 	movq   $0xffffffffffffffff,0x8(%rsp)
  800420b65c:	ff ff 
  800420b65e:	48 c7 04 24 00 00 00 	movq   $0x0,(%rsp)
  800420b665:	00 
  800420b666:	48 89 c7             	mov    %rax,%rdi
  800420b669:	48 b8 b7 a6 20 04 80 	movabs $0x800420a6b7,%rax
  800420b670:	00 00 00 
  800420b673:	ff d0                	callq  *%rax
  800420b675:	89 45 e4             	mov    %eax,-0x1c(%rbp)
				    cie->cie_instlen, cie->cie_caf,
				    cie->cie_daf, 0, ~0ULL,
				    &row_pc, error);
	if (ret != DW_DLE_NONE)
  800420b678:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  800420b67c:	74 08                	je     800420b686 <_dwarf_frame_get_internal_table+0x1f3>
		return (ret);
  800420b67e:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  800420b681:	e9 98 00 00 00       	jmpq   800420b71e <_dwarf_frame_get_internal_table+0x28b>
	/* Run instructions in FDE. */
	if (pc_req >= fde->fde_initloc) {
  800420b686:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b68a:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420b68e:	48 3b 45 b8          	cmp    -0x48(%rbp),%rax
  800420b692:	77 6f                	ja     800420b703 <_dwarf_frame_get_internal_table+0x270>
		ret = _dwarf_frame_run_inst(dbg, rt, fde->fde_inst,
  800420b694:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b698:	48 8b 78 30          	mov    0x30(%rax),%rdi
  800420b69c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b6a0:	4c 8b 48 40          	mov    0x40(%rax),%r9
  800420b6a4:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b6a8:	4c 8b 50 38          	mov    0x38(%rax),%r10
  800420b6ac:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b6b0:	48 8b 48 58          	mov    0x58(%rax),%rcx
  800420b6b4:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b6b8:	48 8b 50 50          	mov    0x50(%rax),%rdx
  800420b6bc:	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
  800420b6c0:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420b6c4:	4c 8b 45 a0          	mov    -0x60(%rbp),%r8
  800420b6c8:	4c 89 44 24 18       	mov    %r8,0x18(%rsp)
  800420b6cd:	4c 8d 45 d8          	lea    -0x28(%rbp),%r8
  800420b6d1:	4c 89 44 24 10       	mov    %r8,0x10(%rsp)
  800420b6d6:	4c 8b 45 b8          	mov    -0x48(%rbp),%r8
  800420b6da:	4c 89 44 24 08       	mov    %r8,0x8(%rsp)
  800420b6df:	48 89 3c 24          	mov    %rdi,(%rsp)
  800420b6e3:	4d 89 d0             	mov    %r10,%r8
  800420b6e6:	48 89 c7             	mov    %rax,%rdi
  800420b6e9:	48 b8 b7 a6 20 04 80 	movabs $0x800420a6b7,%rax
  800420b6f0:	00 00 00 
  800420b6f3:	ff d0                	callq  *%rax
  800420b6f5:	89 45 e4             	mov    %eax,-0x1c(%rbp)
					    fde->fde_instlen, cie->cie_caf,
					    cie->cie_daf,
					    fde->fde_initloc, pc_req,
					    &row_pc, error);
		if (ret != DW_DLE_NONE)
  800420b6f8:	83 7d e4 00          	cmpl   $0x0,-0x1c(%rbp)
  800420b6fc:	74 05                	je     800420b703 <_dwarf_frame_get_internal_table+0x270>
			return (ret);
  800420b6fe:	8b 45 e4             	mov    -0x1c(%rbp),%eax
  800420b701:	eb 1b                	jmp    800420b71e <_dwarf_frame_get_internal_table+0x28b>
	}

	*ret_rt = rt;
  800420b703:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420b707:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800420b70b:	48 89 10             	mov    %rdx,(%rax)
	*ret_row_pc = row_pc;
  800420b70e:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420b712:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420b716:	48 89 10             	mov    %rdx,(%rax)

	return (DW_DLE_NONE);
  800420b719:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420b71e:	c9                   	leaveq 
  800420b71f:	c3                   	retq   

000000800420b720 <dwarf_get_fde_info_for_all_regs>:
int
dwarf_get_fde_info_for_all_regs(Dwarf_Debug dbg, Dwarf_Fde fde,
				Dwarf_Addr pc_requested,
				Dwarf_Regtable *reg_table, Dwarf_Addr *row_pc,
				Dwarf_Error *error)
{
  800420b720:	55                   	push   %rbp
  800420b721:	48 89 e5             	mov    %rsp,%rbp
  800420b724:	48 83 ec 50          	sub    $0x50,%rsp
  800420b728:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  800420b72c:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
  800420b730:	48 89 55 c8          	mov    %rdx,-0x38(%rbp)
  800420b734:	48 89 4d c0          	mov    %rcx,-0x40(%rbp)
  800420b738:	4c 89 45 b8          	mov    %r8,-0x48(%rbp)
  800420b73c:	4c 89 4d b0          	mov    %r9,-0x50(%rbp)
	Dwarf_Regtable3 *rt;
	Dwarf_Addr pc;
	Dwarf_Half cfa;
	int i, ret;

	if (fde == NULL || reg_table == NULL) {
  800420b740:	48 83 7d d0 00       	cmpq   $0x0,-0x30(%rbp)
  800420b745:	74 07                	je     800420b74e <dwarf_get_fde_info_for_all_regs+0x2e>
  800420b747:	48 83 7d c0 00       	cmpq   $0x0,-0x40(%rbp)
  800420b74c:	75 0a                	jne    800420b758 <dwarf_get_fde_info_for_all_regs+0x38>
		DWARF_SET_ERROR(dbg, error, DW_DLE_ARGUMENT);
		return (DW_DLV_ERROR);
  800420b74e:	b8 01 00 00 00       	mov    $0x1,%eax
  800420b753:	e9 eb 02 00 00       	jmpq   800420ba43 <dwarf_get_fde_info_for_all_regs+0x323>
	}

	assert(dbg != NULL);
  800420b758:	48 83 7d d8 00       	cmpq   $0x0,-0x28(%rbp)
  800420b75d:	75 35                	jne    800420b794 <dwarf_get_fde_info_for_all_regs+0x74>
  800420b75f:	48 b9 27 fe 20 04 80 	movabs $0x800420fe27,%rcx
  800420b766:	00 00 00 
  800420b769:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420b770:	00 00 00 
  800420b773:	be bf 01 00 00       	mov    $0x1bf,%esi
  800420b778:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420b77f:	00 00 00 
  800420b782:	b8 00 00 00 00       	mov    $0x0,%eax
  800420b787:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420b78e:	00 00 00 
  800420b791:	41 ff d0             	callq  *%r8

	if (pc_requested < fde->fde_initloc ||
  800420b794:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420b798:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420b79c:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  800420b7a0:	77 19                	ja     800420b7bb <dwarf_get_fde_info_for_all_regs+0x9b>
	    pc_requested >= fde->fde_initloc + fde->fde_adrange) {
  800420b7a2:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420b7a6:	48 8b 50 30          	mov    0x30(%rax),%rdx
  800420b7aa:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420b7ae:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420b7b2:	48 01 d0             	add    %rdx,%rax
		return (DW_DLV_ERROR);
	}

	assert(dbg != NULL);

	if (pc_requested < fde->fde_initloc ||
  800420b7b5:	48 3b 45 c8          	cmp    -0x38(%rbp),%rax
  800420b7b9:	77 0a                	ja     800420b7c5 <dwarf_get_fde_info_for_all_regs+0xa5>
	    pc_requested >= fde->fde_initloc + fde->fde_adrange) {
		DWARF_SET_ERROR(dbg, error, DW_DLE_PC_NOT_IN_FDE_RANGE);
		return (DW_DLV_ERROR);
  800420b7bb:	b8 01 00 00 00       	mov    $0x1,%eax
  800420b7c0:	e9 7e 02 00 00       	jmpq   800420ba43 <dwarf_get_fde_info_for_all_regs+0x323>
	}

	ret = _dwarf_frame_get_internal_table(dbg, fde, pc_requested, &rt, &pc,
  800420b7c5:	4c 8b 45 b0          	mov    -0x50(%rbp),%r8
  800420b7c9:	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
  800420b7cd:	48 8d 4d e8          	lea    -0x18(%rbp),%rcx
  800420b7d1:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420b7d5:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420b7d9:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420b7dd:	4d 89 c1             	mov    %r8,%r9
  800420b7e0:	49 89 f8             	mov    %rdi,%r8
  800420b7e3:	48 89 c7             	mov    %rax,%rdi
  800420b7e6:	48 b8 93 b4 20 04 80 	movabs $0x800420b493,%rax
  800420b7ed:	00 00 00 
  800420b7f0:	ff d0                	callq  *%rax
  800420b7f2:	89 45 f8             	mov    %eax,-0x8(%rbp)
					      error);
	if (ret != DW_DLE_NONE)
  800420b7f5:	83 7d f8 00          	cmpl   $0x0,-0x8(%rbp)
  800420b7f9:	74 0a                	je     800420b805 <dwarf_get_fde_info_for_all_regs+0xe5>
		return (DW_DLV_ERROR);
  800420b7fb:	b8 01 00 00 00       	mov    $0x1,%eax
  800420b800:	e9 3e 02 00 00       	jmpq   800420ba43 <dwarf_get_fde_info_for_all_regs+0x323>
	/*
	 * Copy the CFA rule to the column intended for holding the CFA,
	 * if it's within the range of regtable.
	 */
#define CFA rt->rt3_cfa_rule
	cfa = dbg->dbg_frame_cfa_value;
  800420b805:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420b809:	0f b7 40 4c          	movzwl 0x4c(%rax),%eax
  800420b80d:	66 89 45 f6          	mov    %ax,-0xa(%rbp)
	if (cfa < DW_REG_TABLE_SIZE) {
  800420b811:	66 83 7d f6 41       	cmpw   $0x41,-0xa(%rbp)
  800420b816:	0f 87 b1 00 00 00    	ja     800420b8cd <dwarf_get_fde_info_for_all_regs+0x1ad>
		reg_table->rules[cfa].dw_offset_relevant =
  800420b81c:	0f b7 4d f6          	movzwl -0xa(%rbp),%ecx
			CFA.dw_offset_relevant;
  800420b820:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b824:	0f b6 00             	movzbl (%rax),%eax
	 * if it's within the range of regtable.
	 */
#define CFA rt->rt3_cfa_rule
	cfa = dbg->dbg_frame_cfa_value;
	if (cfa < DW_REG_TABLE_SIZE) {
		reg_table->rules[cfa].dw_offset_relevant =
  800420b827:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b82b:	48 63 c9             	movslq %ecx,%rcx
  800420b82e:	48 83 c1 01          	add    $0x1,%rcx
  800420b832:	48 c1 e1 04          	shl    $0x4,%rcx
  800420b836:	48 01 ca             	add    %rcx,%rdx
  800420b839:	88 02                	mov    %al,(%rdx)
			CFA.dw_offset_relevant;
		reg_table->rules[cfa].dw_value_type = CFA.dw_value_type;
  800420b83b:	0f b7 4d f6          	movzwl -0xa(%rbp),%ecx
  800420b83f:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b843:	0f b6 40 01          	movzbl 0x1(%rax),%eax
  800420b847:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b84b:	48 63 c9             	movslq %ecx,%rcx
  800420b84e:	48 83 c1 01          	add    $0x1,%rcx
  800420b852:	48 c1 e1 04          	shl    $0x4,%rcx
  800420b856:	48 01 ca             	add    %rcx,%rdx
  800420b859:	88 42 01             	mov    %al,0x1(%rdx)
		reg_table->rules[cfa].dw_regnum = CFA.dw_regnum;
  800420b85c:	0f b7 4d f6          	movzwl -0xa(%rbp),%ecx
  800420b860:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b864:	0f b7 40 02          	movzwl 0x2(%rax),%eax
  800420b868:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b86c:	48 63 c9             	movslq %ecx,%rcx
  800420b86f:	48 83 c1 01          	add    $0x1,%rcx
  800420b873:	48 c1 e1 04          	shl    $0x4,%rcx
  800420b877:	48 01 ca             	add    %rcx,%rdx
  800420b87a:	66 89 42 02          	mov    %ax,0x2(%rdx)
		reg_table->rules[cfa].dw_offset = CFA.dw_offset_or_block_len;
  800420b87e:	0f b7 4d f6          	movzwl -0xa(%rbp),%ecx
  800420b882:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b886:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420b88a:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b88e:	48 63 c9             	movslq %ecx,%rcx
  800420b891:	48 83 c1 01          	add    $0x1,%rcx
  800420b895:	48 c1 e1 04          	shl    $0x4,%rcx
  800420b899:	48 01 ca             	add    %rcx,%rdx
  800420b89c:	48 83 c2 08          	add    $0x8,%rdx
  800420b8a0:	48 89 02             	mov    %rax,(%rdx)
		reg_table->cfa_rule = reg_table->rules[cfa];
  800420b8a3:	0f b7 55 f6          	movzwl -0xa(%rbp),%edx
  800420b8a7:	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
  800420b8ab:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b8af:	48 63 d2             	movslq %edx,%rdx
  800420b8b2:	48 83 c2 01          	add    $0x1,%rdx
  800420b8b6:	48 c1 e2 04          	shl    $0x4,%rdx
  800420b8ba:	48 01 d0             	add    %rdx,%rax
  800420b8bd:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420b8c1:	48 8b 00             	mov    (%rax),%rax
  800420b8c4:	48 89 01             	mov    %rax,(%rcx)
  800420b8c7:	48 89 51 08          	mov    %rdx,0x8(%rcx)
  800420b8cb:	eb 3c                	jmp    800420b909 <dwarf_get_fde_info_for_all_regs+0x1e9>
	} else {
		reg_table->cfa_rule.dw_offset_relevant =
		    CFA.dw_offset_relevant;
  800420b8cd:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b8d1:	0f b6 10             	movzbl (%rax),%edx
		reg_table->rules[cfa].dw_value_type = CFA.dw_value_type;
		reg_table->rules[cfa].dw_regnum = CFA.dw_regnum;
		reg_table->rules[cfa].dw_offset = CFA.dw_offset_or_block_len;
		reg_table->cfa_rule = reg_table->rules[cfa];
	} else {
		reg_table->cfa_rule.dw_offset_relevant =
  800420b8d4:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b8d8:	88 10                	mov    %dl,(%rax)
		    CFA.dw_offset_relevant;
		reg_table->cfa_rule.dw_value_type = CFA.dw_value_type;
  800420b8da:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b8de:	0f b6 50 01          	movzbl 0x1(%rax),%edx
  800420b8e2:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b8e6:	88 50 01             	mov    %dl,0x1(%rax)
		reg_table->cfa_rule.dw_regnum = CFA.dw_regnum;
  800420b8e9:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b8ed:	0f b7 50 02          	movzwl 0x2(%rax),%edx
  800420b8f1:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b8f5:	66 89 50 02          	mov    %dx,0x2(%rax)
		reg_table->cfa_rule.dw_offset = CFA.dw_offset_or_block_len;
  800420b8f9:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b8fd:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420b901:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420b905:	48 89 50 08          	mov    %rdx,0x8(%rax)
	}

	/*
	 * Copy other columns.
	 */
	for (i = 0; i < DW_REG_TABLE_SIZE && i < dbg->dbg_frame_rule_table_size;
  800420b909:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%rbp)
  800420b910:	e9 fd 00 00 00       	jmpq   800420ba12 <dwarf_get_fde_info_for_all_regs+0x2f2>
	     i++) {

		/* Do not overwrite CFA column */
		if (i == cfa)
  800420b915:	0f b7 45 f6          	movzwl -0xa(%rbp),%eax
  800420b919:	3b 45 fc             	cmp    -0x4(%rbp),%eax
  800420b91c:	75 05                	jne    800420b923 <dwarf_get_fde_info_for_all_regs+0x203>
			continue;
  800420b91e:	e9 eb 00 00 00       	jmpq   800420ba0e <dwarf_get_fde_info_for_all_regs+0x2ee>

		reg_table->rules[i].dw_offset_relevant =
			rt->rt3_rules[i].dw_offset_relevant;
  800420b923:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b927:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b92b:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800420b92e:	48 63 d0             	movslq %eax,%rdx
  800420b931:	48 89 d0             	mov    %rdx,%rax
  800420b934:	48 01 c0             	add    %rax,%rax
  800420b937:	48 01 d0             	add    %rdx,%rax
  800420b93a:	48 c1 e0 03          	shl    $0x3,%rax
  800420b93e:	48 01 c8             	add    %rcx,%rax
  800420b941:	0f b6 00             	movzbl (%rax),%eax

		/* Do not overwrite CFA column */
		if (i == cfa)
			continue;

		reg_table->rules[i].dw_offset_relevant =
  800420b944:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b948:	8b 4d fc             	mov    -0x4(%rbp),%ecx
  800420b94b:	48 63 c9             	movslq %ecx,%rcx
  800420b94e:	48 83 c1 01          	add    $0x1,%rcx
  800420b952:	48 c1 e1 04          	shl    $0x4,%rcx
  800420b956:	48 01 ca             	add    %rcx,%rdx
  800420b959:	88 02                	mov    %al,(%rdx)
			rt->rt3_rules[i].dw_offset_relevant;
		reg_table->rules[i].dw_value_type =
			rt->rt3_rules[i].dw_value_type;
  800420b95b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b95f:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b963:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800420b966:	48 63 d0             	movslq %eax,%rdx
  800420b969:	48 89 d0             	mov    %rdx,%rax
  800420b96c:	48 01 c0             	add    %rax,%rax
  800420b96f:	48 01 d0             	add    %rdx,%rax
  800420b972:	48 c1 e0 03          	shl    $0x3,%rax
  800420b976:	48 01 c8             	add    %rcx,%rax
  800420b979:	0f b6 40 01          	movzbl 0x1(%rax),%eax
		if (i == cfa)
			continue;

		reg_table->rules[i].dw_offset_relevant =
			rt->rt3_rules[i].dw_offset_relevant;
		reg_table->rules[i].dw_value_type =
  800420b97d:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b981:	8b 4d fc             	mov    -0x4(%rbp),%ecx
  800420b984:	48 63 c9             	movslq %ecx,%rcx
  800420b987:	48 83 c1 01          	add    $0x1,%rcx
  800420b98b:	48 c1 e1 04          	shl    $0x4,%rcx
  800420b98f:	48 01 ca             	add    %rcx,%rdx
  800420b992:	88 42 01             	mov    %al,0x1(%rdx)
			rt->rt3_rules[i].dw_value_type;
		reg_table->rules[i].dw_regnum = rt->rt3_rules[i].dw_regnum;
  800420b995:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b999:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b99d:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800420b9a0:	48 63 d0             	movslq %eax,%rdx
  800420b9a3:	48 89 d0             	mov    %rdx,%rax
  800420b9a6:	48 01 c0             	add    %rax,%rax
  800420b9a9:	48 01 d0             	add    %rdx,%rax
  800420b9ac:	48 c1 e0 03          	shl    $0x3,%rax
  800420b9b0:	48 01 c8             	add    %rcx,%rax
  800420b9b3:	0f b7 40 02          	movzwl 0x2(%rax),%eax
  800420b9b7:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b9bb:	8b 4d fc             	mov    -0x4(%rbp),%ecx
  800420b9be:	48 63 c9             	movslq %ecx,%rcx
  800420b9c1:	48 83 c1 01          	add    $0x1,%rcx
  800420b9c5:	48 c1 e1 04          	shl    $0x4,%rcx
  800420b9c9:	48 01 ca             	add    %rcx,%rdx
  800420b9cc:	66 89 42 02          	mov    %ax,0x2(%rdx)
		reg_table->rules[i].dw_offset =
			rt->rt3_rules[i].dw_offset_or_block_len;
  800420b9d0:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420b9d4:	48 8b 48 20          	mov    0x20(%rax),%rcx
  800420b9d8:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800420b9db:	48 63 d0             	movslq %eax,%rdx
  800420b9de:	48 89 d0             	mov    %rdx,%rax
  800420b9e1:	48 01 c0             	add    %rax,%rax
  800420b9e4:	48 01 d0             	add    %rdx,%rax
  800420b9e7:	48 c1 e0 03          	shl    $0x3,%rax
  800420b9eb:	48 01 c8             	add    %rcx,%rax
  800420b9ee:	48 8b 40 08          	mov    0x8(%rax),%rax
		reg_table->rules[i].dw_offset_relevant =
			rt->rt3_rules[i].dw_offset_relevant;
		reg_table->rules[i].dw_value_type =
			rt->rt3_rules[i].dw_value_type;
		reg_table->rules[i].dw_regnum = rt->rt3_rules[i].dw_regnum;
		reg_table->rules[i].dw_offset =
  800420b9f2:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420b9f6:	8b 4d fc             	mov    -0x4(%rbp),%ecx
  800420b9f9:	48 63 c9             	movslq %ecx,%rcx
  800420b9fc:	48 83 c1 01          	add    $0x1,%rcx
  800420ba00:	48 c1 e1 04          	shl    $0x4,%rcx
  800420ba04:	48 01 ca             	add    %rcx,%rdx
  800420ba07:	48 83 c2 08          	add    $0x8,%rdx
  800420ba0b:	48 89 02             	mov    %rax,(%rdx)

	/*
	 * Copy other columns.
	 */
	for (i = 0; i < DW_REG_TABLE_SIZE && i < dbg->dbg_frame_rule_table_size;
	     i++) {
  800420ba0e:	83 45 fc 01          	addl   $0x1,-0x4(%rbp)
	}

	/*
	 * Copy other columns.
	 */
	for (i = 0; i < DW_REG_TABLE_SIZE && i < dbg->dbg_frame_rule_table_size;
  800420ba12:	83 7d fc 41          	cmpl   $0x41,-0x4(%rbp)
  800420ba16:	7f 14                	jg     800420ba2c <dwarf_get_fde_info_for_all_regs+0x30c>
  800420ba18:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420ba1c:	0f b7 40 48          	movzwl 0x48(%rax),%eax
  800420ba20:	0f b7 c0             	movzwl %ax,%eax
  800420ba23:	3b 45 fc             	cmp    -0x4(%rbp),%eax
  800420ba26:	0f 8f e9 fe ff ff    	jg     800420b915 <dwarf_get_fde_info_for_all_regs+0x1f5>
		reg_table->rules[i].dw_regnum = rt->rt3_rules[i].dw_regnum;
		reg_table->rules[i].dw_offset =
			rt->rt3_rules[i].dw_offset_or_block_len;
	}

	if (row_pc) *row_pc = pc;
  800420ba2c:	48 83 7d b8 00       	cmpq   $0x0,-0x48(%rbp)
  800420ba31:	74 0b                	je     800420ba3e <dwarf_get_fde_info_for_all_regs+0x31e>
  800420ba33:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420ba37:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ba3b:	48 89 10             	mov    %rdx,(%rax)
	return (DW_DLV_OK);
  800420ba3e:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420ba43:	c9                   	leaveq 
  800420ba44:	c3                   	retq   

000000800420ba45 <_dwarf_frame_read_lsb_encoded>:

static int
_dwarf_frame_read_lsb_encoded(Dwarf_Debug dbg, uint64_t *val, uint8_t *data,
			      uint64_t *offsetp, uint8_t encode, Dwarf_Addr pc, Dwarf_Error *error)
{
  800420ba45:	55                   	push   %rbp
  800420ba46:	48 89 e5             	mov    %rsp,%rbp
  800420ba49:	48 83 ec 40          	sub    $0x40,%rsp
  800420ba4d:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420ba51:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  800420ba55:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  800420ba59:	48 89 4d d0          	mov    %rcx,-0x30(%rbp)
  800420ba5d:	44 89 c0             	mov    %r8d,%eax
  800420ba60:	4c 89 4d c0          	mov    %r9,-0x40(%rbp)
  800420ba64:	88 45 cc             	mov    %al,-0x34(%rbp)
	uint8_t application;

	if (encode == DW_EH_PE_omit)
  800420ba67:	80 7d cc ff          	cmpb   $0xff,-0x34(%rbp)
  800420ba6b:	75 0a                	jne    800420ba77 <_dwarf_frame_read_lsb_encoded+0x32>
		return (DW_DLE_NONE);
  800420ba6d:	b8 00 00 00 00       	mov    $0x0,%eax
  800420ba72:	e9 e6 01 00 00       	jmpq   800420bc5d <_dwarf_frame_read_lsb_encoded+0x218>

	application = encode & 0xf0;
  800420ba77:	0f b6 45 cc          	movzbl -0x34(%rbp),%eax
  800420ba7b:	83 e0 f0             	and    $0xfffffff0,%eax
  800420ba7e:	88 45 ff             	mov    %al,-0x1(%rbp)
	encode &= 0x0f;
  800420ba81:	80 65 cc 0f          	andb   $0xf,-0x34(%rbp)

	switch (encode) {
  800420ba85:	0f b6 45 cc          	movzbl -0x34(%rbp),%eax
  800420ba89:	83 f8 0c             	cmp    $0xc,%eax
  800420ba8c:	0f 87 72 01 00 00    	ja     800420bc04 <_dwarf_frame_read_lsb_encoded+0x1bf>
  800420ba92:	89 c0                	mov    %eax,%eax
  800420ba94:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  800420ba9b:	00 
  800420ba9c:	48 b8 40 fe 20 04 80 	movabs $0x800420fe40,%rax
  800420baa3:	00 00 00 
  800420baa6:	48 01 d0             	add    %rdx,%rax
  800420baa9:	48 8b 00             	mov    (%rax),%rax
  800420baac:	ff e0                	jmpq   *%rax
	case DW_EH_PE_absptr:
		*val = dbg->read(data, offsetp, dbg->dbg_pointer_size);
  800420baae:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bab2:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bab6:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420baba:	8b 52 28             	mov    0x28(%rdx),%edx
  800420babd:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420bac1:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420bac5:	48 89 cf             	mov    %rcx,%rdi
  800420bac8:	ff d0                	callq  *%rax
  800420baca:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420bace:	48 89 02             	mov    %rax,(%rdx)
		break;
  800420bad1:	e9 35 01 00 00       	jmpq   800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_uleb128:
		*val = _dwarf_read_uleb128(data, offsetp);
  800420bad6:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420bada:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420bade:	48 89 d6             	mov    %rdx,%rsi
  800420bae1:	48 89 c7             	mov    %rax,%rdi
  800420bae4:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  800420baeb:	00 00 00 
  800420baee:	ff d0                	callq  *%rax
  800420baf0:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420baf4:	48 89 02             	mov    %rax,(%rdx)
		break;
  800420baf7:	e9 0f 01 00 00       	jmpq   800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_udata2:
		*val = dbg->read(data, offsetp, 2);
  800420bafc:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bb00:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bb04:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420bb08:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420bb0c:	ba 02 00 00 00       	mov    $0x2,%edx
  800420bb11:	48 89 cf             	mov    %rcx,%rdi
  800420bb14:	ff d0                	callq  *%rax
  800420bb16:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420bb1a:	48 89 02             	mov    %rax,(%rdx)
		break;
  800420bb1d:	e9 e9 00 00 00       	jmpq   800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_udata4:
		*val = dbg->read(data, offsetp, 4);
  800420bb22:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bb26:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bb2a:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420bb2e:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420bb32:	ba 04 00 00 00       	mov    $0x4,%edx
  800420bb37:	48 89 cf             	mov    %rcx,%rdi
  800420bb3a:	ff d0                	callq  *%rax
  800420bb3c:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420bb40:	48 89 02             	mov    %rax,(%rdx)
		break;
  800420bb43:	e9 c3 00 00 00       	jmpq   800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_udata8:
		*val = dbg->read(data, offsetp, 8);
  800420bb48:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bb4c:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bb50:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420bb54:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420bb58:	ba 08 00 00 00       	mov    $0x8,%edx
  800420bb5d:	48 89 cf             	mov    %rcx,%rdi
  800420bb60:	ff d0                	callq  *%rax
  800420bb62:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420bb66:	48 89 02             	mov    %rax,(%rdx)
		break;
  800420bb69:	e9 9d 00 00 00       	jmpq   800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_sleb128:
		*val = _dwarf_read_sleb128(data, offsetp);
  800420bb6e:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420bb72:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420bb76:	48 89 d6             	mov    %rdx,%rsi
  800420bb79:	48 89 c7             	mov    %rax,%rdi
  800420bb7c:	48 b8 35 8a 20 04 80 	movabs $0x8004208a35,%rax
  800420bb83:	00 00 00 
  800420bb86:	ff d0                	callq  *%rax
  800420bb88:	48 89 c2             	mov    %rax,%rdx
  800420bb8b:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420bb8f:	48 89 10             	mov    %rdx,(%rax)
		break;
  800420bb92:	eb 77                	jmp    800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_sdata2:
		*val = (int16_t) dbg->read(data, offsetp, 2);
  800420bb94:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bb98:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bb9c:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420bba0:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420bba4:	ba 02 00 00 00       	mov    $0x2,%edx
  800420bba9:	48 89 cf             	mov    %rcx,%rdi
  800420bbac:	ff d0                	callq  *%rax
  800420bbae:	48 0f bf d0          	movswq %ax,%rdx
  800420bbb2:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420bbb6:	48 89 10             	mov    %rdx,(%rax)
		break;
  800420bbb9:	eb 50                	jmp    800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_sdata4:
		*val = (int32_t) dbg->read(data, offsetp, 4);
  800420bbbb:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bbbf:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bbc3:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420bbc7:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420bbcb:	ba 04 00 00 00       	mov    $0x4,%edx
  800420bbd0:	48 89 cf             	mov    %rcx,%rdi
  800420bbd3:	ff d0                	callq  *%rax
  800420bbd5:	48 63 d0             	movslq %eax,%rdx
  800420bbd8:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420bbdc:	48 89 10             	mov    %rdx,(%rax)
		break;
  800420bbdf:	eb 2a                	jmp    800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	case DW_EH_PE_sdata8:
		*val = dbg->read(data, offsetp, 8);
  800420bbe1:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bbe5:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bbe9:	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
  800420bbed:	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
  800420bbf1:	ba 08 00 00 00       	mov    $0x8,%edx
  800420bbf6:	48 89 cf             	mov    %rcx,%rdi
  800420bbf9:	ff d0                	callq  *%rax
  800420bbfb:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420bbff:	48 89 02             	mov    %rax,(%rdx)
		break;
  800420bc02:	eb 07                	jmp    800420bc0b <_dwarf_frame_read_lsb_encoded+0x1c6>
	default:
		DWARF_SET_ERROR(dbg, error, DW_DLE_FRAME_AUGMENTATION_UNKNOWN);
		return (DW_DLE_FRAME_AUGMENTATION_UNKNOWN);
  800420bc04:	b8 14 00 00 00       	mov    $0x14,%eax
  800420bc09:	eb 52                	jmp    800420bc5d <_dwarf_frame_read_lsb_encoded+0x218>
	}

	if (application == DW_EH_PE_pcrel) {
  800420bc0b:	80 7d ff 10          	cmpb   $0x10,-0x1(%rbp)
  800420bc0f:	75 47                	jne    800420bc58 <_dwarf_frame_read_lsb_encoded+0x213>
		/*
		 * Value is relative to .eh_frame section virtual addr.
		 */
		switch (encode) {
  800420bc11:	0f b6 45 cc          	movzbl -0x34(%rbp),%eax
  800420bc15:	83 f8 01             	cmp    $0x1,%eax
  800420bc18:	7c 3d                	jl     800420bc57 <_dwarf_frame_read_lsb_encoded+0x212>
  800420bc1a:	83 f8 04             	cmp    $0x4,%eax
  800420bc1d:	7e 0a                	jle    800420bc29 <_dwarf_frame_read_lsb_encoded+0x1e4>
  800420bc1f:	83 e8 09             	sub    $0x9,%eax
  800420bc22:	83 f8 03             	cmp    $0x3,%eax
  800420bc25:	77 30                	ja     800420bc57 <_dwarf_frame_read_lsb_encoded+0x212>
  800420bc27:	eb 17                	jmp    800420bc40 <_dwarf_frame_read_lsb_encoded+0x1fb>
		case DW_EH_PE_uleb128:
		case DW_EH_PE_udata2:
		case DW_EH_PE_udata4:
		case DW_EH_PE_udata8:
			*val += pc;
  800420bc29:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420bc2d:	48 8b 10             	mov    (%rax),%rdx
  800420bc30:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420bc34:	48 01 c2             	add    %rax,%rdx
  800420bc37:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420bc3b:	48 89 10             	mov    %rdx,(%rax)
			break;
  800420bc3e:	eb 18                	jmp    800420bc58 <_dwarf_frame_read_lsb_encoded+0x213>
		case DW_EH_PE_sleb128:
		case DW_EH_PE_sdata2:
		case DW_EH_PE_sdata4:
		case DW_EH_PE_sdata8:
			*val = pc + (int64_t) *val;
  800420bc40:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420bc44:	48 8b 10             	mov    (%rax),%rdx
  800420bc47:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420bc4b:	48 01 c2             	add    %rax,%rdx
  800420bc4e:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420bc52:	48 89 10             	mov    %rdx,(%rax)
			break;
  800420bc55:	eb 01                	jmp    800420bc58 <_dwarf_frame_read_lsb_encoded+0x213>
		default:
			/* DW_EH_PE_absptr is absolute value. */
			break;
  800420bc57:	90                   	nop
		}
	}

	/* XXX Applications other than DW_EH_PE_pcrel are not handled. */

	return (DW_DLE_NONE);
  800420bc58:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420bc5d:	c9                   	leaveq 
  800420bc5e:	c3                   	retq   

000000800420bc5f <_dwarf_frame_parse_lsb_cie_augment>:

static int
_dwarf_frame_parse_lsb_cie_augment(Dwarf_Debug dbg, Dwarf_Cie cie,
				   Dwarf_Error *error)
{
  800420bc5f:	55                   	push   %rbp
  800420bc60:	48 89 e5             	mov    %rsp,%rbp
  800420bc63:	48 83 ec 50          	sub    $0x50,%rsp
  800420bc67:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  800420bc6b:	48 89 75 c0          	mov    %rsi,-0x40(%rbp)
  800420bc6f:	48 89 55 b8          	mov    %rdx,-0x48(%rbp)
	uint8_t *aug_p, *augdata_p;
	uint64_t val, offset;
	uint8_t encode;
	int ret;

	assert(cie->cie_augment != NULL && *cie->cie_augment == 'z');
  800420bc73:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420bc77:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420bc7b:	48 85 c0             	test   %rax,%rax
  800420bc7e:	74 0f                	je     800420bc8f <_dwarf_frame_parse_lsb_cie_augment+0x30>
  800420bc80:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420bc84:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420bc88:	0f b6 00             	movzbl (%rax),%eax
  800420bc8b:	3c 7a                	cmp    $0x7a,%al
  800420bc8d:	74 35                	je     800420bcc4 <_dwarf_frame_parse_lsb_cie_augment+0x65>
  800420bc8f:	48 b9 a8 fe 20 04 80 	movabs $0x800420fea8,%rcx
  800420bc96:	00 00 00 
  800420bc99:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420bca0:	00 00 00 
  800420bca3:	be 4a 02 00 00       	mov    $0x24a,%esi
  800420bca8:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420bcaf:	00 00 00 
  800420bcb2:	b8 00 00 00 00       	mov    $0x0,%eax
  800420bcb7:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420bcbe:	00 00 00 
  800420bcc1:	41 ff d0             	callq  *%r8
	/*
	 * Here we're only interested in the presence of augment 'R'
	 * and associated CIE augment data, which describes the
	 * encoding scheme of FDE PC begin and range.
	 */
	aug_p = &cie->cie_augment[1];
  800420bcc4:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420bcc8:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420bccc:	48 83 c0 01          	add    $0x1,%rax
  800420bcd0:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	augdata_p = cie->cie_augdata;
  800420bcd4:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420bcd8:	48 8b 40 58          	mov    0x58(%rax),%rax
  800420bcdc:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	while (*aug_p != '\0') {
  800420bce0:	e9 af 00 00 00       	jmpq   800420bd94 <_dwarf_frame_parse_lsb_cie_augment+0x135>
		switch (*aug_p) {
  800420bce5:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420bce9:	0f b6 00             	movzbl (%rax),%eax
  800420bcec:	0f b6 c0             	movzbl %al,%eax
  800420bcef:	83 f8 50             	cmp    $0x50,%eax
  800420bcf2:	74 18                	je     800420bd0c <_dwarf_frame_parse_lsb_cie_augment+0xad>
  800420bcf4:	83 f8 52             	cmp    $0x52,%eax
  800420bcf7:	74 77                	je     800420bd70 <_dwarf_frame_parse_lsb_cie_augment+0x111>
  800420bcf9:	83 f8 4c             	cmp    $0x4c,%eax
  800420bcfc:	0f 85 86 00 00 00    	jne    800420bd88 <_dwarf_frame_parse_lsb_cie_augment+0x129>
		case 'L':
			/* Skip one augment in augment data. */
			augdata_p++;
  800420bd02:	48 83 45 f0 01       	addq   $0x1,-0x10(%rbp)
			break;
  800420bd07:	e9 83 00 00 00       	jmpq   800420bd8f <_dwarf_frame_parse_lsb_cie_augment+0x130>
		case 'P':
			/* Skip two augments in augment data. */
			encode = *augdata_p++;
  800420bd0c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420bd10:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420bd14:	48 89 55 f0          	mov    %rdx,-0x10(%rbp)
  800420bd18:	0f b6 00             	movzbl (%rax),%eax
  800420bd1b:	88 45 ef             	mov    %al,-0x11(%rbp)
			offset = 0;
  800420bd1e:	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
  800420bd25:	00 
			ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
  800420bd26:	44 0f b6 45 ef       	movzbl -0x11(%rbp),%r8d
  800420bd2b:	48 8d 4d d8          	lea    -0x28(%rbp),%rcx
  800420bd2f:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800420bd33:	48 8d 75 e0          	lea    -0x20(%rbp),%rsi
  800420bd37:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420bd3b:	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
  800420bd3f:	48 89 3c 24          	mov    %rdi,(%rsp)
  800420bd43:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  800420bd49:	48 89 c7             	mov    %rax,%rdi
  800420bd4c:	48 b8 45 ba 20 04 80 	movabs $0x800420ba45,%rax
  800420bd53:	00 00 00 
  800420bd56:	ff d0                	callq  *%rax
  800420bd58:	89 45 e8             	mov    %eax,-0x18(%rbp)
							    augdata_p, &offset, encode, 0, error);
			if (ret != DW_DLE_NONE)
  800420bd5b:	83 7d e8 00          	cmpl   $0x0,-0x18(%rbp)
  800420bd5f:	74 05                	je     800420bd66 <_dwarf_frame_parse_lsb_cie_augment+0x107>
				return (ret);
  800420bd61:	8b 45 e8             	mov    -0x18(%rbp),%eax
  800420bd64:	eb 42                	jmp    800420bda8 <_dwarf_frame_parse_lsb_cie_augment+0x149>
			augdata_p += offset;
  800420bd66:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420bd6a:	48 01 45 f0          	add    %rax,-0x10(%rbp)
			break;
  800420bd6e:	eb 1f                	jmp    800420bd8f <_dwarf_frame_parse_lsb_cie_augment+0x130>
		case 'R':
			cie->cie_fde_encode = *augdata_p++;
  800420bd70:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420bd74:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420bd78:	48 89 55 f0          	mov    %rdx,-0x10(%rbp)
  800420bd7c:	0f b6 10             	movzbl (%rax),%edx
  800420bd7f:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420bd83:	88 50 60             	mov    %dl,0x60(%rax)
			break;
  800420bd86:	eb 07                	jmp    800420bd8f <_dwarf_frame_parse_lsb_cie_augment+0x130>
		default:
			DWARF_SET_ERROR(dbg, error,
					DW_DLE_FRAME_AUGMENTATION_UNKNOWN);
			return (DW_DLE_FRAME_AUGMENTATION_UNKNOWN);
  800420bd88:	b8 14 00 00 00       	mov    $0x14,%eax
  800420bd8d:	eb 19                	jmp    800420bda8 <_dwarf_frame_parse_lsb_cie_augment+0x149>
		}
		aug_p++;
  800420bd8f:	48 83 45 f8 01       	addq   $0x1,-0x8(%rbp)
	 * and associated CIE augment data, which describes the
	 * encoding scheme of FDE PC begin and range.
	 */
	aug_p = &cie->cie_augment[1];
	augdata_p = cie->cie_augdata;
	while (*aug_p != '\0') {
  800420bd94:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420bd98:	0f b6 00             	movzbl (%rax),%eax
  800420bd9b:	84 c0                	test   %al,%al
  800420bd9d:	0f 85 42 ff ff ff    	jne    800420bce5 <_dwarf_frame_parse_lsb_cie_augment+0x86>
			return (DW_DLE_FRAME_AUGMENTATION_UNKNOWN);
		}
		aug_p++;
	}

	return (DW_DLE_NONE);
  800420bda3:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420bda8:	c9                   	leaveq 
  800420bda9:	c3                   	retq   

000000800420bdaa <_dwarf_frame_set_cie>:


static int
_dwarf_frame_set_cie(Dwarf_Debug dbg, Dwarf_Section *ds,
		     Dwarf_Unsigned *off, Dwarf_Cie ret_cie, Dwarf_Error *error)
{
  800420bdaa:	55                   	push   %rbp
  800420bdab:	48 89 e5             	mov    %rsp,%rbp
  800420bdae:	48 83 ec 60          	sub    $0x60,%rsp
  800420bdb2:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  800420bdb6:	48 89 75 c0          	mov    %rsi,-0x40(%rbp)
  800420bdba:	48 89 55 b8          	mov    %rdx,-0x48(%rbp)
  800420bdbe:	48 89 4d b0          	mov    %rcx,-0x50(%rbp)
  800420bdc2:	4c 89 45 a8          	mov    %r8,-0x58(%rbp)
	Dwarf_Cie cie;
	uint64_t length;
	int dwarf_size, ret;
	char *p;

	assert(ret_cie);
  800420bdc6:	48 83 7d b0 00       	cmpq   $0x0,-0x50(%rbp)
  800420bdcb:	75 35                	jne    800420be02 <_dwarf_frame_set_cie+0x58>
  800420bdcd:	48 b9 dd fe 20 04 80 	movabs $0x800420fedd,%rcx
  800420bdd4:	00 00 00 
  800420bdd7:	48 ba 27 fd 20 04 80 	movabs $0x800420fd27,%rdx
  800420bdde:	00 00 00 
  800420bde1:	be 7b 02 00 00       	mov    $0x27b,%esi
  800420bde6:	48 bf 3c fd 20 04 80 	movabs $0x800420fd3c,%rdi
  800420bded:	00 00 00 
  800420bdf0:	b8 00 00 00 00       	mov    $0x0,%eax
  800420bdf5:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420bdfc:	00 00 00 
  800420bdff:	41 ff d0             	callq  *%r8
	cie = ret_cie;
  800420be02:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420be06:	48 89 45 e8          	mov    %rax,-0x18(%rbp)

	cie->cie_dbg = dbg;
  800420be0a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420be0e:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420be12:	48 89 10             	mov    %rdx,(%rax)
	cie->cie_offset = *off;
  800420be15:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420be19:	48 8b 10             	mov    (%rax),%rdx
  800420be1c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420be20:	48 89 50 10          	mov    %rdx,0x10(%rax)

	length = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 4);
  800420be24:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420be28:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420be2c:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420be30:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420be34:	48 89 d1             	mov    %rdx,%rcx
  800420be37:	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
  800420be3b:	ba 04 00 00 00       	mov    $0x4,%edx
  800420be40:	48 89 cf             	mov    %rcx,%rdi
  800420be43:	ff d0                	callq  *%rax
  800420be45:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	if (length == 0xffffffff) {
  800420be49:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420be4e:	48 39 45 f8          	cmp    %rax,-0x8(%rbp)
  800420be52:	75 2e                	jne    800420be82 <_dwarf_frame_set_cie+0xd8>
		dwarf_size = 8;
  800420be54:	c7 45 f4 08 00 00 00 	movl   $0x8,-0xc(%rbp)
		length = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 8);
  800420be5b:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420be5f:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420be63:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420be67:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420be6b:	48 89 d1             	mov    %rdx,%rcx
  800420be6e:	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
  800420be72:	ba 08 00 00 00       	mov    $0x8,%edx
  800420be77:	48 89 cf             	mov    %rcx,%rdi
  800420be7a:	ff d0                	callq  *%rax
  800420be7c:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420be80:	eb 07                	jmp    800420be89 <_dwarf_frame_set_cie+0xdf>
	} else
		dwarf_size = 4;
  800420be82:	c7 45 f4 04 00 00 00 	movl   $0x4,-0xc(%rbp)

	if (length > dbg->dbg_eh_size - *off) {
  800420be89:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420be8d:	48 8b 50 40          	mov    0x40(%rax),%rdx
  800420be91:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420be95:	48 8b 00             	mov    (%rax),%rax
  800420be98:	48 29 c2             	sub    %rax,%rdx
  800420be9b:	48 89 d0             	mov    %rdx,%rax
  800420be9e:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  800420bea2:	73 0a                	jae    800420beae <_dwarf_frame_set_cie+0x104>
		DWARF_SET_ERROR(dbg, error, DW_DLE_DEBUG_FRAME_LENGTH_BAD);
		return (DW_DLE_DEBUG_FRAME_LENGTH_BAD);
  800420bea4:	b8 12 00 00 00       	mov    $0x12,%eax
  800420bea9:	e9 5d 03 00 00       	jmpq   800420c20b <_dwarf_frame_set_cie+0x461>
	}

	(void) dbg->read((uint8_t *)dbg->dbg_eh_offset, off, dwarf_size); /* Skip CIE id. */
  800420beae:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420beb2:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420beb6:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420beba:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420bebe:	48 89 d1             	mov    %rdx,%rcx
  800420bec1:	8b 55 f4             	mov    -0xc(%rbp),%edx
  800420bec4:	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
  800420bec8:	48 89 cf             	mov    %rcx,%rdi
  800420becb:	ff d0                	callq  *%rax
	cie->cie_length = length;
  800420becd:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bed1:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420bed5:	48 89 50 18          	mov    %rdx,0x18(%rax)

	cie->cie_version = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 1);
  800420bed9:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420bedd:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420bee1:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420bee5:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420bee9:	48 89 d1             	mov    %rdx,%rcx
  800420beec:	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
  800420bef0:	ba 01 00 00 00       	mov    $0x1,%edx
  800420bef5:	48 89 cf             	mov    %rcx,%rdi
  800420bef8:	ff d0                	callq  *%rax
  800420befa:	89 c2                	mov    %eax,%edx
  800420befc:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bf00:	66 89 50 20          	mov    %dx,0x20(%rax)
	if (cie->cie_version != 1 && cie->cie_version != 3 &&
  800420bf04:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bf08:	0f b7 40 20          	movzwl 0x20(%rax),%eax
  800420bf0c:	66 83 f8 01          	cmp    $0x1,%ax
  800420bf10:	74 26                	je     800420bf38 <_dwarf_frame_set_cie+0x18e>
  800420bf12:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bf16:	0f b7 40 20          	movzwl 0x20(%rax),%eax
  800420bf1a:	66 83 f8 03          	cmp    $0x3,%ax
  800420bf1e:	74 18                	je     800420bf38 <_dwarf_frame_set_cie+0x18e>
	    cie->cie_version != 4) {
  800420bf20:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bf24:	0f b7 40 20          	movzwl 0x20(%rax),%eax

	(void) dbg->read((uint8_t *)dbg->dbg_eh_offset, off, dwarf_size); /* Skip CIE id. */
	cie->cie_length = length;

	cie->cie_version = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 1);
	if (cie->cie_version != 1 && cie->cie_version != 3 &&
  800420bf28:	66 83 f8 04          	cmp    $0x4,%ax
  800420bf2c:	74 0a                	je     800420bf38 <_dwarf_frame_set_cie+0x18e>
	    cie->cie_version != 4) {
		DWARF_SET_ERROR(dbg, error, DW_DLE_FRAME_VERSION_BAD);
		return (DW_DLE_FRAME_VERSION_BAD);
  800420bf2e:	b8 16 00 00 00       	mov    $0x16,%eax
  800420bf33:	e9 d3 02 00 00       	jmpq   800420c20b <_dwarf_frame_set_cie+0x461>
	}

	cie->cie_augment = (uint8_t *)dbg->dbg_eh_offset + *off;
  800420bf38:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420bf3c:	48 8b 10             	mov    (%rax),%rdx
  800420bf3f:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420bf43:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420bf47:	48 01 d0             	add    %rdx,%rax
  800420bf4a:	48 89 c2             	mov    %rax,%rdx
  800420bf4d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bf51:	48 89 50 28          	mov    %rdx,0x28(%rax)
	p = (char *)dbg->dbg_eh_offset;
  800420bf55:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420bf59:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420bf5d:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	while (p[(*off)++] != '\0')
  800420bf61:	90                   	nop
  800420bf62:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420bf66:	48 8b 00             	mov    (%rax),%rax
  800420bf69:	48 8d 48 01          	lea    0x1(%rax),%rcx
  800420bf6d:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800420bf71:	48 89 0a             	mov    %rcx,(%rdx)
  800420bf74:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420bf78:	48 01 d0             	add    %rdx,%rax
  800420bf7b:	0f b6 00             	movzbl (%rax),%eax
  800420bf7e:	84 c0                	test   %al,%al
  800420bf80:	75 e0                	jne    800420bf62 <_dwarf_frame_set_cie+0x1b8>
		;

	/* We only recognize normal .dwarf_frame and GNU .eh_frame sections. */
	if (*cie->cie_augment != 0 && *cie->cie_augment != 'z') {
  800420bf82:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bf86:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420bf8a:	0f b6 00             	movzbl (%rax),%eax
  800420bf8d:	84 c0                	test   %al,%al
  800420bf8f:	74 48                	je     800420bfd9 <_dwarf_frame_set_cie+0x22f>
  800420bf91:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bf95:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420bf99:	0f b6 00             	movzbl (%rax),%eax
  800420bf9c:	3c 7a                	cmp    $0x7a,%al
  800420bf9e:	74 39                	je     800420bfd9 <_dwarf_frame_set_cie+0x22f>
		*off = cie->cie_offset + ((dwarf_size == 4) ? 4 : 12) +
  800420bfa0:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bfa4:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420bfa8:	83 7d f4 04          	cmpl   $0x4,-0xc(%rbp)
  800420bfac:	75 07                	jne    800420bfb5 <_dwarf_frame_set_cie+0x20b>
  800420bfae:	b8 04 00 00 00       	mov    $0x4,%eax
  800420bfb3:	eb 05                	jmp    800420bfba <_dwarf_frame_set_cie+0x210>
  800420bfb5:	b8 0c 00 00 00       	mov    $0xc,%eax
  800420bfba:	48 01 c2             	add    %rax,%rdx
			cie->cie_length;
  800420bfbd:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bfc1:	48 8b 40 18          	mov    0x18(%rax),%rax
	while (p[(*off)++] != '\0')
		;

	/* We only recognize normal .dwarf_frame and GNU .eh_frame sections. */
	if (*cie->cie_augment != 0 && *cie->cie_augment != 'z') {
		*off = cie->cie_offset + ((dwarf_size == 4) ? 4 : 12) +
  800420bfc5:	48 01 c2             	add    %rax,%rdx
  800420bfc8:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420bfcc:	48 89 10             	mov    %rdx,(%rax)
			cie->cie_length;
		return (DW_DLE_NONE);
  800420bfcf:	b8 00 00 00 00       	mov    $0x0,%eax
  800420bfd4:	e9 32 02 00 00       	jmpq   800420c20b <_dwarf_frame_set_cie+0x461>
	}

	/* Optional EH Data field for .eh_frame section. */
	if (strstr((char *)cie->cie_augment, "eh") != NULL)
  800420bfd9:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420bfdd:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420bfe1:	48 be e5 fe 20 04 80 	movabs $0x800420fee5,%rsi
  800420bfe8:	00 00 00 
  800420bfeb:	48 89 c7             	mov    %rax,%rdi
  800420bfee:	48 b8 ec 83 20 04 80 	movabs $0x80042083ec,%rax
  800420bff5:	00 00 00 
  800420bff8:	ff d0                	callq  *%rax
  800420bffa:	48 85 c0             	test   %rax,%rax
  800420bffd:	74 28                	je     800420c027 <_dwarf_frame_set_cie+0x27d>
		cie->cie_ehdata = dbg->read((uint8_t *)dbg->dbg_eh_offset, off,
  800420bfff:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c003:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c007:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c00b:	8b 52 28             	mov    0x28(%rdx),%edx
  800420c00e:	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
  800420c012:	48 8b 49 38          	mov    0x38(%rcx),%rcx
  800420c016:	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
  800420c01a:	48 89 cf             	mov    %rcx,%rdi
  800420c01d:	ff d0                	callq  *%rax
  800420c01f:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c023:	48 89 42 30          	mov    %rax,0x30(%rdx)
					    dbg->dbg_pointer_size);

	cie->cie_caf = _dwarf_read_uleb128((uint8_t *)dbg->dbg_eh_offset, off);
  800420c027:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c02b:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c02f:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800420c033:	48 89 d6             	mov    %rdx,%rsi
  800420c036:	48 89 c7             	mov    %rax,%rdi
  800420c039:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  800420c040:	00 00 00 
  800420c043:	ff d0                	callq  *%rax
  800420c045:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c049:	48 89 42 38          	mov    %rax,0x38(%rdx)
	cie->cie_daf = _dwarf_read_sleb128((uint8_t *)dbg->dbg_eh_offset, off);
  800420c04d:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c051:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c055:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800420c059:	48 89 d6             	mov    %rdx,%rsi
  800420c05c:	48 89 c7             	mov    %rax,%rdi
  800420c05f:	48 b8 35 8a 20 04 80 	movabs $0x8004208a35,%rax
  800420c066:	00 00 00 
  800420c069:	ff d0                	callq  *%rax
  800420c06b:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c06f:	48 89 42 40          	mov    %rax,0x40(%rdx)

	/* Return address register. */
	if (cie->cie_version == 1)
  800420c073:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c077:	0f b7 40 20          	movzwl 0x20(%rax),%eax
  800420c07b:	66 83 f8 01          	cmp    $0x1,%ax
  800420c07f:	75 2b                	jne    800420c0ac <_dwarf_frame_set_cie+0x302>
		cie->cie_ra = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 1);
  800420c081:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c085:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c089:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c08d:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c091:	48 89 d1             	mov    %rdx,%rcx
  800420c094:	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
  800420c098:	ba 01 00 00 00       	mov    $0x1,%edx
  800420c09d:	48 89 cf             	mov    %rcx,%rdi
  800420c0a0:	ff d0                	callq  *%rax
  800420c0a2:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c0a6:	48 89 42 48          	mov    %rax,0x48(%rdx)
  800420c0aa:	eb 26                	jmp    800420c0d2 <_dwarf_frame_set_cie+0x328>
	else
		cie->cie_ra = _dwarf_read_uleb128((uint8_t *)dbg->dbg_eh_offset, off);
  800420c0ac:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c0b0:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c0b4:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800420c0b8:	48 89 d6             	mov    %rdx,%rsi
  800420c0bb:	48 89 c7             	mov    %rax,%rdi
  800420c0be:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  800420c0c5:	00 00 00 
  800420c0c8:	ff d0                	callq  *%rax
  800420c0ca:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c0ce:	48 89 42 48          	mov    %rax,0x48(%rdx)

	/* Optional CIE augmentation data for .eh_frame section. */
	if (*cie->cie_augment == 'z') {
  800420c0d2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c0d6:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420c0da:	0f b6 00             	movzbl (%rax),%eax
  800420c0dd:	3c 7a                	cmp    $0x7a,%al
  800420c0df:	0f 85 93 00 00 00    	jne    800420c178 <_dwarf_frame_set_cie+0x3ce>
		cie->cie_auglen = _dwarf_read_uleb128((uint8_t *)dbg->dbg_eh_offset, off);
  800420c0e5:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c0e9:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c0ed:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800420c0f1:	48 89 d6             	mov    %rdx,%rsi
  800420c0f4:	48 89 c7             	mov    %rax,%rdi
  800420c0f7:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  800420c0fe:	00 00 00 
  800420c101:	ff d0                	callq  *%rax
  800420c103:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c107:	48 89 42 50          	mov    %rax,0x50(%rdx)
		cie->cie_augdata = (uint8_t *)dbg->dbg_eh_offset + *off;
  800420c10b:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c10f:	48 8b 10             	mov    (%rax),%rdx
  800420c112:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c116:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c11a:	48 01 d0             	add    %rdx,%rax
  800420c11d:	48 89 c2             	mov    %rax,%rdx
  800420c120:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c124:	48 89 50 58          	mov    %rdx,0x58(%rax)
		*off += cie->cie_auglen;
  800420c128:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c12c:	48 8b 10             	mov    (%rax),%rdx
  800420c12f:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c133:	48 8b 40 50          	mov    0x50(%rax),%rax
  800420c137:	48 01 c2             	add    %rax,%rdx
  800420c13a:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c13e:	48 89 10             	mov    %rdx,(%rax)
		/*
		 * XXX Use DW_EH_PE_absptr for default FDE PC start/range,
		 * in case _dwarf_frame_parse_lsb_cie_augment fails to
		 * find out the real encode.
		 */
		cie->cie_fde_encode = DW_EH_PE_absptr;
  800420c141:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c145:	c6 40 60 00          	movb   $0x0,0x60(%rax)
		ret = _dwarf_frame_parse_lsb_cie_augment(dbg, cie, error);
  800420c149:	48 8b 55 a8          	mov    -0x58(%rbp),%rdx
  800420c14d:	48 8b 4d e8          	mov    -0x18(%rbp),%rcx
  800420c151:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c155:	48 89 ce             	mov    %rcx,%rsi
  800420c158:	48 89 c7             	mov    %rax,%rdi
  800420c15b:	48 b8 5f bc 20 04 80 	movabs $0x800420bc5f,%rax
  800420c162:	00 00 00 
  800420c165:	ff d0                	callq  *%rax
  800420c167:	89 45 dc             	mov    %eax,-0x24(%rbp)
		if (ret != DW_DLE_NONE)
  800420c16a:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800420c16e:	74 08                	je     800420c178 <_dwarf_frame_set_cie+0x3ce>
			return (ret);
  800420c170:	8b 45 dc             	mov    -0x24(%rbp),%eax
  800420c173:	e9 93 00 00 00       	jmpq   800420c20b <_dwarf_frame_set_cie+0x461>
	}

	/* CIE Initial instructions. */
	cie->cie_initinst = (uint8_t *)dbg->dbg_eh_offset + *off;
  800420c178:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c17c:	48 8b 10             	mov    (%rax),%rdx
  800420c17f:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c183:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c187:	48 01 d0             	add    %rdx,%rax
  800420c18a:	48 89 c2             	mov    %rax,%rdx
  800420c18d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c191:	48 89 50 68          	mov    %rdx,0x68(%rax)
	if (dwarf_size == 4)
  800420c195:	83 7d f4 04          	cmpl   $0x4,-0xc(%rbp)
  800420c199:	75 2a                	jne    800420c1c5 <_dwarf_frame_set_cie+0x41b>
		cie->cie_instlen = cie->cie_offset + 4 + length - *off;
  800420c19b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c19f:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420c1a3:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c1a7:	48 01 c2             	add    %rax,%rdx
  800420c1aa:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c1ae:	48 8b 00             	mov    (%rax),%rax
  800420c1b1:	48 29 c2             	sub    %rax,%rdx
  800420c1b4:	48 89 d0             	mov    %rdx,%rax
  800420c1b7:	48 8d 50 04          	lea    0x4(%rax),%rdx
  800420c1bb:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c1bf:	48 89 50 70          	mov    %rdx,0x70(%rax)
  800420c1c3:	eb 28                	jmp    800420c1ed <_dwarf_frame_set_cie+0x443>
	else
		cie->cie_instlen = cie->cie_offset + 12 + length - *off;
  800420c1c5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c1c9:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420c1cd:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c1d1:	48 01 c2             	add    %rax,%rdx
  800420c1d4:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c1d8:	48 8b 00             	mov    (%rax),%rax
  800420c1db:	48 29 c2             	sub    %rax,%rdx
  800420c1de:	48 89 d0             	mov    %rdx,%rax
  800420c1e1:	48 8d 50 0c          	lea    0xc(%rax),%rdx
  800420c1e5:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c1e9:	48 89 50 70          	mov    %rdx,0x70(%rax)

	*off += cie->cie_instlen;
  800420c1ed:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c1f1:	48 8b 10             	mov    (%rax),%rdx
  800420c1f4:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c1f8:	48 8b 40 70          	mov    0x70(%rax),%rax
  800420c1fc:	48 01 c2             	add    %rax,%rdx
  800420c1ff:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c203:	48 89 10             	mov    %rdx,(%rax)
	return (DW_DLE_NONE);
  800420c206:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420c20b:	c9                   	leaveq 
  800420c20c:	c3                   	retq   

000000800420c20d <_dwarf_frame_set_fde>:

static int
_dwarf_frame_set_fde(Dwarf_Debug dbg, Dwarf_Fde ret_fde, Dwarf_Section *ds,
		     Dwarf_Unsigned *off, int eh_frame, Dwarf_Cie cie, Dwarf_Error *error)
{
  800420c20d:	55                   	push   %rbp
  800420c20e:	48 89 e5             	mov    %rsp,%rbp
  800420c211:	48 83 ec 70          	sub    $0x70,%rsp
  800420c215:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  800420c219:	48 89 75 c0          	mov    %rsi,-0x40(%rbp)
  800420c21d:	48 89 55 b8          	mov    %rdx,-0x48(%rbp)
  800420c221:	48 89 4d b0          	mov    %rcx,-0x50(%rbp)
  800420c225:	44 89 45 ac          	mov    %r8d,-0x54(%rbp)
  800420c229:	4c 89 4d a0          	mov    %r9,-0x60(%rbp)
	Dwarf_Fde fde;
	Dwarf_Unsigned cieoff;
	uint64_t length, val;
	int dwarf_size, ret;

	fde = ret_fde;
  800420c22d:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420c231:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	fde->fde_dbg = dbg;
  800420c235:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c239:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c23d:	48 89 10             	mov    %rdx,(%rax)
	fde->fde_addr = (uint8_t *)dbg->dbg_eh_offset + *off;
  800420c240:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c244:	48 8b 10             	mov    (%rax),%rdx
  800420c247:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c24b:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c24f:	48 01 d0             	add    %rdx,%rax
  800420c252:	48 89 c2             	mov    %rax,%rdx
  800420c255:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c259:	48 89 50 10          	mov    %rdx,0x10(%rax)
	fde->fde_offset = *off;
  800420c25d:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c261:	48 8b 10             	mov    (%rax),%rdx
  800420c264:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c268:	48 89 50 18          	mov    %rdx,0x18(%rax)

	length = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 4);
  800420c26c:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c270:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c274:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c278:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c27c:	48 89 d1             	mov    %rdx,%rcx
  800420c27f:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c283:	ba 04 00 00 00       	mov    $0x4,%edx
  800420c288:	48 89 cf             	mov    %rcx,%rdi
  800420c28b:	ff d0                	callq  *%rax
  800420c28d:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
	if (length == 0xffffffff) {
  800420c291:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420c296:	48 39 45 f8          	cmp    %rax,-0x8(%rbp)
  800420c29a:	75 2e                	jne    800420c2ca <_dwarf_frame_set_fde+0xbd>
		dwarf_size = 8;
  800420c29c:	c7 45 f4 08 00 00 00 	movl   $0x8,-0xc(%rbp)
		length = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 8);
  800420c2a3:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c2a7:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c2ab:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c2af:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c2b3:	48 89 d1             	mov    %rdx,%rcx
  800420c2b6:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c2ba:	ba 08 00 00 00       	mov    $0x8,%edx
  800420c2bf:	48 89 cf             	mov    %rcx,%rdi
  800420c2c2:	ff d0                	callq  *%rax
  800420c2c4:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420c2c8:	eb 07                	jmp    800420c2d1 <_dwarf_frame_set_fde+0xc4>
	} else
		dwarf_size = 4;
  800420c2ca:	c7 45 f4 04 00 00 00 	movl   $0x4,-0xc(%rbp)

	if (length > dbg->dbg_eh_size - *off) {
  800420c2d1:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c2d5:	48 8b 50 40          	mov    0x40(%rax),%rdx
  800420c2d9:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c2dd:	48 8b 00             	mov    (%rax),%rax
  800420c2e0:	48 29 c2             	sub    %rax,%rdx
  800420c2e3:	48 89 d0             	mov    %rdx,%rax
  800420c2e6:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  800420c2ea:	73 0a                	jae    800420c2f6 <_dwarf_frame_set_fde+0xe9>
		DWARF_SET_ERROR(dbg, error, DW_DLE_DEBUG_FRAME_LENGTH_BAD);
		return (DW_DLE_DEBUG_FRAME_LENGTH_BAD);
  800420c2ec:	b8 12 00 00 00       	mov    $0x12,%eax
  800420c2f1:	e9 ca 02 00 00       	jmpq   800420c5c0 <_dwarf_frame_set_fde+0x3b3>
	}

	fde->fde_length = length;
  800420c2f6:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c2fa:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420c2fe:	48 89 50 20          	mov    %rdx,0x20(%rax)

	if (eh_frame) {
  800420c302:	83 7d ac 00          	cmpl   $0x0,-0x54(%rbp)
  800420c306:	74 5e                	je     800420c366 <_dwarf_frame_set_fde+0x159>
		fde->fde_cieoff = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, 4);
  800420c308:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c30c:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c310:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c314:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c318:	48 89 d1             	mov    %rdx,%rcx
  800420c31b:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c31f:	ba 04 00 00 00       	mov    $0x4,%edx
  800420c324:	48 89 cf             	mov    %rcx,%rdi
  800420c327:	ff d0                	callq  *%rax
  800420c329:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c32d:	48 89 42 28          	mov    %rax,0x28(%rdx)
		cieoff = *off - (4 + fde->fde_cieoff);
  800420c331:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c335:	48 8b 10             	mov    (%rax),%rdx
  800420c338:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c33c:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420c340:	48 29 c2             	sub    %rax,%rdx
  800420c343:	48 89 d0             	mov    %rdx,%rax
  800420c346:	48 83 e8 04          	sub    $0x4,%rax
  800420c34a:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
		/* This delta should never be 0. */
		if (cieoff == fde->fde_offset) {
  800420c34e:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c352:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c356:	48 3b 45 e0          	cmp    -0x20(%rbp),%rax
  800420c35a:	75 3d                	jne    800420c399 <_dwarf_frame_set_fde+0x18c>
			DWARF_SET_ERROR(dbg, error, DW_DLE_NO_CIE_FOR_FDE);
			return (DW_DLE_NO_CIE_FOR_FDE);
  800420c35c:	b8 13 00 00 00       	mov    $0x13,%eax
  800420c361:	e9 5a 02 00 00       	jmpq   800420c5c0 <_dwarf_frame_set_fde+0x3b3>
		}
	} else {
		fde->fde_cieoff = dbg->read((uint8_t *)dbg->dbg_eh_offset, off, dwarf_size);
  800420c366:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c36a:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c36e:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c372:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c376:	48 89 d1             	mov    %rdx,%rcx
  800420c379:	8b 55 f4             	mov    -0xc(%rbp),%edx
  800420c37c:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c380:	48 89 cf             	mov    %rcx,%rdi
  800420c383:	ff d0                	callq  *%rax
  800420c385:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c389:	48 89 42 28          	mov    %rax,0x28(%rdx)
		cieoff = fde->fde_cieoff;
  800420c38d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c391:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420c395:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	}

	if (eh_frame) {
  800420c399:	83 7d ac 00          	cmpl   $0x0,-0x54(%rbp)
  800420c39d:	0f 84 c9 00 00 00    	je     800420c46c <_dwarf_frame_set_fde+0x25f>
		 * The FDE PC start/range for .eh_frame is encoded according
		 * to the LSB spec's extension to DWARF2.
		 */
		ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
						    (uint8_t *)dbg->dbg_eh_offset,
						    off, cie->cie_fde_encode, ds->ds_addr + *off, error);
  800420c3a3:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420c3a7:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420c3ab:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c3af:	48 8b 00             	mov    (%rax),%rax
	if (eh_frame) {
		/*
		 * The FDE PC start/range for .eh_frame is encoded according
		 * to the LSB spec's extension to DWARF2.
		 */
		ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
  800420c3b2:	4c 8d 0c 02          	lea    (%rdx,%rax,1),%r9
						    (uint8_t *)dbg->dbg_eh_offset,
						    off, cie->cie_fde_encode, ds->ds_addr + *off, error);
  800420c3b6:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420c3ba:	0f b6 40 60          	movzbl 0x60(%rax),%eax
	if (eh_frame) {
		/*
		 * The FDE PC start/range for .eh_frame is encoded according
		 * to the LSB spec's extension to DWARF2.
		 */
		ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
  800420c3be:	44 0f b6 c0          	movzbl %al,%r8d
						    (uint8_t *)dbg->dbg_eh_offset,
  800420c3c2:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c3c6:	48 8b 40 38          	mov    0x38(%rax),%rax
	if (eh_frame) {
		/*
		 * The FDE PC start/range for .eh_frame is encoded according
		 * to the LSB spec's extension to DWARF2.
		 */
		ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
  800420c3ca:	48 89 c2             	mov    %rax,%rdx
  800420c3cd:	48 8b 4d b0          	mov    -0x50(%rbp),%rcx
  800420c3d1:	48 8d 75 d0          	lea    -0x30(%rbp),%rsi
  800420c3d5:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c3d9:	48 8b 7d 10          	mov    0x10(%rbp),%rdi
  800420c3dd:	48 89 3c 24          	mov    %rdi,(%rsp)
  800420c3e1:	48 89 c7             	mov    %rax,%rdi
  800420c3e4:	48 b8 45 ba 20 04 80 	movabs $0x800420ba45,%rax
  800420c3eb:	00 00 00 
  800420c3ee:	ff d0                	callq  *%rax
  800420c3f0:	89 45 dc             	mov    %eax,-0x24(%rbp)
						    (uint8_t *)dbg->dbg_eh_offset,
						    off, cie->cie_fde_encode, ds->ds_addr + *off, error);
		if (ret != DW_DLE_NONE)
  800420c3f3:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800420c3f7:	74 08                	je     800420c401 <_dwarf_frame_set_fde+0x1f4>
			return (ret);
  800420c3f9:	8b 45 dc             	mov    -0x24(%rbp),%eax
  800420c3fc:	e9 bf 01 00 00       	jmpq   800420c5c0 <_dwarf_frame_set_fde+0x3b3>
		fde->fde_initloc = val;
  800420c401:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420c405:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c409:	48 89 50 30          	mov    %rdx,0x30(%rax)
		 * FDE PC range should not be relative value to anything.
		 * So pass 0 for pc value.
		 */
		ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
						    (uint8_t *)dbg->dbg_eh_offset,
						    off, cie->cie_fde_encode, 0, error);
  800420c40d:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420c411:	0f b6 40 60          	movzbl 0x60(%rax),%eax
		fde->fde_initloc = val;
		/*
		 * FDE PC range should not be relative value to anything.
		 * So pass 0 for pc value.
		 */
		ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
  800420c415:	44 0f b6 c0          	movzbl %al,%r8d
						    (uint8_t *)dbg->dbg_eh_offset,
  800420c419:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c41d:	48 8b 40 38          	mov    0x38(%rax),%rax
		fde->fde_initloc = val;
		/*
		 * FDE PC range should not be relative value to anything.
		 * So pass 0 for pc value.
		 */
		ret = _dwarf_frame_read_lsb_encoded(dbg, &val,
  800420c421:	48 89 c2             	mov    %rax,%rdx
  800420c424:	48 8b 4d b0          	mov    -0x50(%rbp),%rcx
  800420c428:	48 8d 75 d0          	lea    -0x30(%rbp),%rsi
  800420c42c:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c430:	48 8b 7d 10          	mov    0x10(%rbp),%rdi
  800420c434:	48 89 3c 24          	mov    %rdi,(%rsp)
  800420c438:	41 b9 00 00 00 00    	mov    $0x0,%r9d
  800420c43e:	48 89 c7             	mov    %rax,%rdi
  800420c441:	48 b8 45 ba 20 04 80 	movabs $0x800420ba45,%rax
  800420c448:	00 00 00 
  800420c44b:	ff d0                	callq  *%rax
  800420c44d:	89 45 dc             	mov    %eax,-0x24(%rbp)
						    (uint8_t *)dbg->dbg_eh_offset,
						    off, cie->cie_fde_encode, 0, error);
		if (ret != DW_DLE_NONE)
  800420c450:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800420c454:	74 08                	je     800420c45e <_dwarf_frame_set_fde+0x251>
			return (ret);
  800420c456:	8b 45 dc             	mov    -0x24(%rbp),%eax
  800420c459:	e9 62 01 00 00       	jmpq   800420c5c0 <_dwarf_frame_set_fde+0x3b3>
		fde->fde_adrange = val;
  800420c45e:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420c462:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c466:	48 89 50 38          	mov    %rdx,0x38(%rax)
  800420c46a:	eb 50                	jmp    800420c4bc <_dwarf_frame_set_fde+0x2af>
	} else {
		fde->fde_initloc = dbg->read((uint8_t *)dbg->dbg_eh_offset, off,
  800420c46c:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c470:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c474:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c478:	8b 52 28             	mov    0x28(%rdx),%edx
  800420c47b:	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
  800420c47f:	48 8b 49 38          	mov    0x38(%rcx),%rcx
  800420c483:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c487:	48 89 cf             	mov    %rcx,%rdi
  800420c48a:	ff d0                	callq  *%rax
  800420c48c:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c490:	48 89 42 30          	mov    %rax,0x30(%rdx)
					     dbg->dbg_pointer_size);
		fde->fde_adrange = dbg->read((uint8_t *)dbg->dbg_eh_offset, off,
  800420c494:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c498:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c49c:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c4a0:	8b 52 28             	mov    0x28(%rdx),%edx
  800420c4a3:	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
  800420c4a7:	48 8b 49 38          	mov    0x38(%rcx),%rcx
  800420c4ab:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c4af:	48 89 cf             	mov    %rcx,%rdi
  800420c4b2:	ff d0                	callq  *%rax
  800420c4b4:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c4b8:	48 89 42 38          	mov    %rax,0x38(%rdx)
					     dbg->dbg_pointer_size);
	}

	/* Optional FDE augmentation data for .eh_frame section. (ignored) */
	if (eh_frame && *cie->cie_augment == 'z') {
  800420c4bc:	83 7d ac 00          	cmpl   $0x0,-0x54(%rbp)
  800420c4c0:	74 6b                	je     800420c52d <_dwarf_frame_set_fde+0x320>
  800420c4c2:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420c4c6:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420c4ca:	0f b6 00             	movzbl (%rax),%eax
  800420c4cd:	3c 7a                	cmp    $0x7a,%al
  800420c4cf:	75 5c                	jne    800420c52d <_dwarf_frame_set_fde+0x320>
		fde->fde_auglen = _dwarf_read_uleb128((uint8_t *)dbg->dbg_eh_offset, off);
  800420c4d1:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c4d5:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c4d9:	48 8b 55 b0          	mov    -0x50(%rbp),%rdx
  800420c4dd:	48 89 d6             	mov    %rdx,%rsi
  800420c4e0:	48 89 c7             	mov    %rax,%rdi
  800420c4e3:	48 b8 d9 8a 20 04 80 	movabs $0x8004208ad9,%rax
  800420c4ea:	00 00 00 
  800420c4ed:	ff d0                	callq  *%rax
  800420c4ef:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c4f3:	48 89 42 40          	mov    %rax,0x40(%rdx)
		fde->fde_augdata = (uint8_t *)dbg->dbg_eh_offset + *off;
  800420c4f7:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c4fb:	48 8b 10             	mov    (%rax),%rdx
  800420c4fe:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c502:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c506:	48 01 d0             	add    %rdx,%rax
  800420c509:	48 89 c2             	mov    %rax,%rdx
  800420c50c:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c510:	48 89 50 48          	mov    %rdx,0x48(%rax)
		*off += fde->fde_auglen;
  800420c514:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c518:	48 8b 10             	mov    (%rax),%rdx
  800420c51b:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c51f:	48 8b 40 40          	mov    0x40(%rax),%rax
  800420c523:	48 01 c2             	add    %rax,%rdx
  800420c526:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c52a:	48 89 10             	mov    %rdx,(%rax)
	}

	fde->fde_inst = (uint8_t *)dbg->dbg_eh_offset + *off;
  800420c52d:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c531:	48 8b 10             	mov    (%rax),%rdx
  800420c534:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c538:	48 8b 40 38          	mov    0x38(%rax),%rax
  800420c53c:	48 01 d0             	add    %rdx,%rax
  800420c53f:	48 89 c2             	mov    %rax,%rdx
  800420c542:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c546:	48 89 50 50          	mov    %rdx,0x50(%rax)
	if (dwarf_size == 4)
  800420c54a:	83 7d f4 04          	cmpl   $0x4,-0xc(%rbp)
  800420c54e:	75 2a                	jne    800420c57a <_dwarf_frame_set_fde+0x36d>
		fde->fde_instlen = fde->fde_offset + 4 + length - *off;
  800420c550:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c554:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420c558:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c55c:	48 01 c2             	add    %rax,%rdx
  800420c55f:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c563:	48 8b 00             	mov    (%rax),%rax
  800420c566:	48 29 c2             	sub    %rax,%rdx
  800420c569:	48 89 d0             	mov    %rdx,%rax
  800420c56c:	48 8d 50 04          	lea    0x4(%rax),%rdx
  800420c570:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c574:	48 89 50 58          	mov    %rdx,0x58(%rax)
  800420c578:	eb 28                	jmp    800420c5a2 <_dwarf_frame_set_fde+0x395>
	else
		fde->fde_instlen = fde->fde_offset + 12 + length - *off;
  800420c57a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c57e:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420c582:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c586:	48 01 c2             	add    %rax,%rdx
  800420c589:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c58d:	48 8b 00             	mov    (%rax),%rax
  800420c590:	48 29 c2             	sub    %rax,%rdx
  800420c593:	48 89 d0             	mov    %rdx,%rax
  800420c596:	48 8d 50 0c          	lea    0xc(%rax),%rdx
  800420c59a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c59e:	48 89 50 58          	mov    %rdx,0x58(%rax)

	*off += fde->fde_instlen;
  800420c5a2:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c5a6:	48 8b 10             	mov    (%rax),%rdx
  800420c5a9:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c5ad:	48 8b 40 58          	mov    0x58(%rax),%rax
  800420c5b1:	48 01 c2             	add    %rax,%rdx
  800420c5b4:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c5b8:	48 89 10             	mov    %rdx,(%rax)
	return (DW_DLE_NONE);
  800420c5bb:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420c5c0:	c9                   	leaveq 
  800420c5c1:	c3                   	retq   

000000800420c5c2 <_dwarf_frame_interal_table_init>:


int
_dwarf_frame_interal_table_init(Dwarf_Debug dbg, Dwarf_Error *error)
{
  800420c5c2:	55                   	push   %rbp
  800420c5c3:	48 89 e5             	mov    %rsp,%rbp
  800420c5c6:	48 83 ec 20          	sub    $0x20,%rsp
  800420c5ca:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420c5ce:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
	Dwarf_Regtable3 *rt = &global_rt_table;
  800420c5d2:	48 b8 00 2d 22 04 80 	movabs $0x8004222d00,%rax
  800420c5d9:	00 00 00 
  800420c5dc:	48 89 45 f8          	mov    %rax,-0x8(%rbp)

	if (dbg->dbg_internal_reg_table != NULL)
  800420c5e0:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c5e4:	48 8b 40 58          	mov    0x58(%rax),%rax
  800420c5e8:	48 85 c0             	test   %rax,%rax
  800420c5eb:	74 07                	je     800420c5f4 <_dwarf_frame_interal_table_init+0x32>
		return (DW_DLE_NONE);
  800420c5ed:	b8 00 00 00 00       	mov    $0x0,%eax
  800420c5f2:	eb 33                	jmp    800420c627 <_dwarf_frame_interal_table_init+0x65>

	rt->rt3_reg_table_size = dbg->dbg_frame_rule_table_size;
  800420c5f4:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c5f8:	0f b7 50 48          	movzwl 0x48(%rax),%edx
  800420c5fc:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c600:	66 89 50 18          	mov    %dx,0x18(%rax)
	rt->rt3_rules = global_rules;
  800420c604:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c608:	48 b9 40 35 22 04 80 	movabs $0x8004223540,%rcx
  800420c60f:	00 00 00 
  800420c612:	48 89 48 20          	mov    %rcx,0x20(%rax)

	dbg->dbg_internal_reg_table = rt;
  800420c616:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c61a:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420c61e:	48 89 50 58          	mov    %rdx,0x58(%rax)

	return (DW_DLE_NONE);
  800420c622:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420c627:	c9                   	leaveq 
  800420c628:	c3                   	retq   

000000800420c629 <_dwarf_get_next_fde>:

static int
_dwarf_get_next_fde(Dwarf_Debug dbg,
		    int eh_frame, Dwarf_Error *error, Dwarf_Fde ret_fde)
{
  800420c629:	55                   	push   %rbp
  800420c62a:	48 89 e5             	mov    %rsp,%rbp
  800420c62d:	48 83 ec 60          	sub    $0x60,%rsp
  800420c631:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
  800420c635:	89 75 c4             	mov    %esi,-0x3c(%rbp)
  800420c638:	48 89 55 b8          	mov    %rdx,-0x48(%rbp)
  800420c63c:	48 89 4d b0          	mov    %rcx,-0x50(%rbp)
	Dwarf_Section *ds = &debug_frame_sec; 
  800420c640:	48 b8 e0 25 22 04 80 	movabs $0x80042225e0,%rax
  800420c647:	00 00 00 
  800420c64a:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	uint64_t length, offset, cie_id, entry_off;
	int dwarf_size, i, ret=-1;
  800420c64e:	c7 45 f0 ff ff ff ff 	movl   $0xffffffff,-0x10(%rbp)

	offset = dbg->curr_off_eh;
  800420c655:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c659:	48 8b 40 30          	mov    0x30(%rax),%rax
  800420c65d:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	if (offset < dbg->dbg_eh_size) {
  800420c661:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c665:	48 8b 50 40          	mov    0x40(%rax),%rdx
  800420c669:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420c66d:	48 39 c2             	cmp    %rax,%rdx
  800420c670:	0f 86 fe 01 00 00    	jbe    800420c874 <_dwarf_get_next_fde+0x24b>
		entry_off = offset;
  800420c676:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420c67a:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
		length = dbg->read((uint8_t *)dbg->dbg_eh_offset, &offset, 4);
  800420c67e:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c682:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c686:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c68a:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c68e:	48 89 d1             	mov    %rdx,%rcx
  800420c691:	48 8d 75 d8          	lea    -0x28(%rbp),%rsi
  800420c695:	ba 04 00 00 00       	mov    $0x4,%edx
  800420c69a:	48 89 cf             	mov    %rcx,%rdi
  800420c69d:	ff d0                	callq  *%rax
  800420c69f:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
		if (length == 0xffffffff) {
  800420c6a3:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420c6a8:	48 39 45 f8          	cmp    %rax,-0x8(%rbp)
  800420c6ac:	75 2e                	jne    800420c6dc <_dwarf_get_next_fde+0xb3>
			dwarf_size = 8;
  800420c6ae:	c7 45 f4 08 00 00 00 	movl   $0x8,-0xc(%rbp)
			length = dbg->read((uint8_t *)dbg->dbg_eh_offset, &offset, 8);
  800420c6b5:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c6b9:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c6bd:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c6c1:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c6c5:	48 89 d1             	mov    %rdx,%rcx
  800420c6c8:	48 8d 75 d8          	lea    -0x28(%rbp),%rsi
  800420c6cc:	ba 08 00 00 00       	mov    $0x8,%edx
  800420c6d1:	48 89 cf             	mov    %rcx,%rdi
  800420c6d4:	ff d0                	callq  *%rax
  800420c6d6:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420c6da:	eb 07                	jmp    800420c6e3 <_dwarf_get_next_fde+0xba>
		} else
			dwarf_size = 4;
  800420c6dc:	c7 45 f4 04 00 00 00 	movl   $0x4,-0xc(%rbp)

		if (length > dbg->dbg_eh_size - offset || (length == 0 && !eh_frame)) {
  800420c6e3:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c6e7:	48 8b 50 40          	mov    0x40(%rax),%rdx
  800420c6eb:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420c6ef:	48 29 c2             	sub    %rax,%rdx
  800420c6f2:	48 89 d0             	mov    %rdx,%rax
  800420c6f5:	48 3b 45 f8          	cmp    -0x8(%rbp),%rax
  800420c6f9:	72 0d                	jb     800420c708 <_dwarf_get_next_fde+0xdf>
  800420c6fb:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  800420c700:	75 10                	jne    800420c712 <_dwarf_get_next_fde+0xe9>
  800420c702:	83 7d c4 00          	cmpl   $0x0,-0x3c(%rbp)
  800420c706:	75 0a                	jne    800420c712 <_dwarf_get_next_fde+0xe9>
			DWARF_SET_ERROR(dbg, error,
					DW_DLE_DEBUG_FRAME_LENGTH_BAD);
			return (DW_DLE_DEBUG_FRAME_LENGTH_BAD);
  800420c708:	b8 12 00 00 00       	mov    $0x12,%eax
  800420c70d:	e9 67 01 00 00       	jmpq   800420c879 <_dwarf_get_next_fde+0x250>
		}

		/* Check terminator for .eh_frame */
		if (eh_frame && length == 0)
  800420c712:	83 7d c4 00          	cmpl   $0x0,-0x3c(%rbp)
  800420c716:	74 11                	je     800420c729 <_dwarf_get_next_fde+0x100>
  800420c718:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  800420c71d:	75 0a                	jne    800420c729 <_dwarf_get_next_fde+0x100>
			return(-1);
  800420c71f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420c724:	e9 50 01 00 00       	jmpq   800420c879 <_dwarf_get_next_fde+0x250>

		cie_id = dbg->read((uint8_t *)dbg->dbg_eh_offset, &offset, dwarf_size);
  800420c729:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c72d:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420c731:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420c735:	48 8b 52 38          	mov    0x38(%rdx),%rdx
  800420c739:	48 89 d1             	mov    %rdx,%rcx
  800420c73c:	8b 55 f4             	mov    -0xc(%rbp),%edx
  800420c73f:	48 8d 75 d8          	lea    -0x28(%rbp),%rsi
  800420c743:	48 89 cf             	mov    %rcx,%rdi
  800420c746:	ff d0                	callq  *%rax
  800420c748:	48 89 45 e0          	mov    %rax,-0x20(%rbp)

		if (eh_frame) {
  800420c74c:	83 7d c4 00          	cmpl   $0x0,-0x3c(%rbp)
  800420c750:	74 79                	je     800420c7cb <_dwarf_get_next_fde+0x1a2>
			/* GNU .eh_frame use CIE id 0. */
			if (cie_id == 0)
  800420c752:	48 83 7d e0 00       	cmpq   $0x0,-0x20(%rbp)
  800420c757:	75 32                	jne    800420c78b <_dwarf_get_next_fde+0x162>
				ret = _dwarf_frame_set_cie(dbg, ds,
  800420c759:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c75d:	48 8b 48 08          	mov    0x8(%rax),%rcx
  800420c761:	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
  800420c765:	48 8d 55 d0          	lea    -0x30(%rbp),%rdx
  800420c769:	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
  800420c76d:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c771:	49 89 f8             	mov    %rdi,%r8
  800420c774:	48 89 c7             	mov    %rax,%rdi
  800420c777:	48 b8 aa bd 20 04 80 	movabs $0x800420bdaa,%rax
  800420c77e:	00 00 00 
  800420c781:	ff d0                	callq  *%rax
  800420c783:	89 45 f0             	mov    %eax,-0x10(%rbp)
  800420c786:	e9 c8 00 00 00       	jmpq   800420c853 <_dwarf_get_next_fde+0x22a>
							   &entry_off, ret_fde->fde_cie, error);
			else
				ret = _dwarf_frame_set_fde(dbg,ret_fde, ds,
  800420c78b:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c78f:	4c 8b 40 08          	mov    0x8(%rax),%r8
  800420c793:	48 8d 4d d0          	lea    -0x30(%rbp),%rcx
  800420c797:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c79b:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c79f:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c7a3:	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
  800420c7a7:	48 89 3c 24          	mov    %rdi,(%rsp)
  800420c7ab:	4d 89 c1             	mov    %r8,%r9
  800420c7ae:	41 b8 01 00 00 00    	mov    $0x1,%r8d
  800420c7b4:	48 89 c7             	mov    %rax,%rdi
  800420c7b7:	48 b8 0d c2 20 04 80 	movabs $0x800420c20d,%rax
  800420c7be:	00 00 00 
  800420c7c1:	ff d0                	callq  *%rax
  800420c7c3:	89 45 f0             	mov    %eax,-0x10(%rbp)
  800420c7c6:	e9 88 00 00 00       	jmpq   800420c853 <_dwarf_get_next_fde+0x22a>
							   &entry_off, 1, ret_fde->fde_cie, error);
		} else {
			/* .dwarf_frame use CIE id ~0 */
			if ((dwarf_size == 4 && cie_id == ~0U) ||
  800420c7cb:	83 7d f4 04          	cmpl   $0x4,-0xc(%rbp)
  800420c7cf:	75 0b                	jne    800420c7dc <_dwarf_get_next_fde+0x1b3>
  800420c7d1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420c7d6:	48 39 45 e0          	cmp    %rax,-0x20(%rbp)
  800420c7da:	74 0d                	je     800420c7e9 <_dwarf_get_next_fde+0x1c0>
  800420c7dc:	83 7d f4 08          	cmpl   $0x8,-0xc(%rbp)
  800420c7e0:	75 36                	jne    800420c818 <_dwarf_get_next_fde+0x1ef>
			    (dwarf_size == 8 && cie_id == ~0ULL))
  800420c7e2:	48 83 7d e0 ff       	cmpq   $0xffffffffffffffff,-0x20(%rbp)
  800420c7e7:	75 2f                	jne    800420c818 <_dwarf_get_next_fde+0x1ef>
				ret = _dwarf_frame_set_cie(dbg, ds,
  800420c7e9:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c7ed:	48 8b 48 08          	mov    0x8(%rax),%rcx
  800420c7f1:	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
  800420c7f5:	48 8d 55 d0          	lea    -0x30(%rbp),%rdx
  800420c7f9:	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
  800420c7fd:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c801:	49 89 f8             	mov    %rdi,%r8
  800420c804:	48 89 c7             	mov    %rax,%rdi
  800420c807:	48 b8 aa bd 20 04 80 	movabs $0x800420bdaa,%rax
  800420c80e:	00 00 00 
  800420c811:	ff d0                	callq  *%rax
  800420c813:	89 45 f0             	mov    %eax,-0x10(%rbp)
  800420c816:	eb 3b                	jmp    800420c853 <_dwarf_get_next_fde+0x22a>
							   &entry_off, ret_fde->fde_cie, error);
			else
				ret = _dwarf_frame_set_fde(dbg, ret_fde, ds,
  800420c818:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420c81c:	4c 8b 40 08          	mov    0x8(%rax),%r8
  800420c820:	48 8d 4d d0          	lea    -0x30(%rbp),%rcx
  800420c824:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420c828:	48 8b 75 b0          	mov    -0x50(%rbp),%rsi
  800420c82c:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c830:	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
  800420c834:	48 89 3c 24          	mov    %rdi,(%rsp)
  800420c838:	4d 89 c1             	mov    %r8,%r9
  800420c83b:	41 b8 00 00 00 00    	mov    $0x0,%r8d
  800420c841:	48 89 c7             	mov    %rax,%rdi
  800420c844:	48 b8 0d c2 20 04 80 	movabs $0x800420c20d,%rax
  800420c84b:	00 00 00 
  800420c84e:	ff d0                	callq  *%rax
  800420c850:	89 45 f0             	mov    %eax,-0x10(%rbp)
							   &entry_off, 0, ret_fde->fde_cie, error);
		}

		if (ret != DW_DLE_NONE)
  800420c853:	83 7d f0 00          	cmpl   $0x0,-0x10(%rbp)
  800420c857:	74 07                	je     800420c860 <_dwarf_get_next_fde+0x237>
			return(-1);
  800420c859:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420c85e:	eb 19                	jmp    800420c879 <_dwarf_get_next_fde+0x250>

		offset = entry_off;
  800420c860:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420c864:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
		dbg->curr_off_eh = offset;
  800420c868:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420c86c:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420c870:	48 89 50 30          	mov    %rdx,0x30(%rax)
	}

	return (0);
  800420c874:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420c879:	c9                   	leaveq 
  800420c87a:	c3                   	retq   

000000800420c87b <dwarf_set_frame_cfa_value>:

Dwarf_Half
dwarf_set_frame_cfa_value(Dwarf_Debug dbg, Dwarf_Half value)
{
  800420c87b:	55                   	push   %rbp
  800420c87c:	48 89 e5             	mov    %rsp,%rbp
  800420c87f:	48 83 ec 1c          	sub    $0x1c,%rsp
  800420c883:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420c887:	89 f0                	mov    %esi,%eax
  800420c889:	66 89 45 e4          	mov    %ax,-0x1c(%rbp)
	Dwarf_Half old_value;

	old_value = dbg->dbg_frame_cfa_value;
  800420c88d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c891:	0f b7 40 4c          	movzwl 0x4c(%rax),%eax
  800420c895:	66 89 45 fe          	mov    %ax,-0x2(%rbp)
	dbg->dbg_frame_cfa_value = value;
  800420c899:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420c89d:	0f b7 55 e4          	movzwl -0x1c(%rbp),%edx
  800420c8a1:	66 89 50 4c          	mov    %dx,0x4c(%rax)

	return (old_value);
  800420c8a5:	0f b7 45 fe          	movzwl -0x2(%rbp),%eax
}
  800420c8a9:	c9                   	leaveq 
  800420c8aa:	c3                   	retq   

000000800420c8ab <dwarf_init_eh_section>:

int dwarf_init_eh_section(Dwarf_Debug dbg, Dwarf_Error *error)
{
  800420c8ab:	55                   	push   %rbp
  800420c8ac:	48 89 e5             	mov    %rsp,%rbp
  800420c8af:	48 83 ec 10          	sub    $0x10,%rsp
  800420c8b3:	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
  800420c8b7:	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	Dwarf_Section *section;

	if (dbg == NULL) {
  800420c8bb:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  800420c8c0:	75 0a                	jne    800420c8cc <dwarf_init_eh_section+0x21>
		DWARF_SET_ERROR(dbg, error, DW_DLE_ARGUMENT);
		return (DW_DLV_ERROR);
  800420c8c2:	b8 01 00 00 00       	mov    $0x1,%eax
  800420c8c7:	e9 85 00 00 00       	jmpq   800420c951 <dwarf_init_eh_section+0xa6>
	}

	if (dbg->dbg_internal_reg_table == NULL) {
  800420c8cc:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c8d0:	48 8b 40 58          	mov    0x58(%rax),%rax
  800420c8d4:	48 85 c0             	test   %rax,%rax
  800420c8d7:	75 25                	jne    800420c8fe <dwarf_init_eh_section+0x53>
		if (_dwarf_frame_interal_table_init(dbg, error) != DW_DLE_NONE)
  800420c8d9:	48 8b 55 f0          	mov    -0x10(%rbp),%rdx
  800420c8dd:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c8e1:	48 89 d6             	mov    %rdx,%rsi
  800420c8e4:	48 89 c7             	mov    %rax,%rdi
  800420c8e7:	48 b8 c2 c5 20 04 80 	movabs $0x800420c5c2,%rax
  800420c8ee:	00 00 00 
  800420c8f1:	ff d0                	callq  *%rax
  800420c8f3:	85 c0                	test   %eax,%eax
  800420c8f5:	74 07                	je     800420c8fe <dwarf_init_eh_section+0x53>
			return (DW_DLV_ERROR);
  800420c8f7:	b8 01 00 00 00       	mov    $0x1,%eax
  800420c8fc:	eb 53                	jmp    800420c951 <dwarf_init_eh_section+0xa6>
	}

	_dwarf_find_section_enhanced(&debug_frame_sec);
  800420c8fe:	48 bf e0 25 22 04 80 	movabs $0x80042225e0,%rdi
  800420c905:	00 00 00 
  800420c908:	48 b8 77 a3 20 04 80 	movabs $0x800420a377,%rax
  800420c90f:	00 00 00 
  800420c912:	ff d0                	callq  *%rax

	dbg->curr_off_eh = 0;
  800420c914:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c918:	48 c7 40 30 00 00 00 	movq   $0x0,0x30(%rax)
  800420c91f:	00 
	dbg->dbg_eh_offset = debug_frame_sec.ds_addr;
  800420c920:	48 b8 e0 25 22 04 80 	movabs $0x80042225e0,%rax
  800420c927:	00 00 00 
  800420c92a:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420c92e:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c932:	48 89 50 38          	mov    %rdx,0x38(%rax)
	dbg->dbg_eh_size = debug_frame_sec.ds_size;
  800420c936:	48 b8 e0 25 22 04 80 	movabs $0x80042225e0,%rax
  800420c93d:	00 00 00 
  800420c940:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420c944:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420c948:	48 89 50 40          	mov    %rdx,0x40(%rax)

	return (DW_DLV_OK);
  800420c94c:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420c951:	c9                   	leaveq 
  800420c952:	c3                   	retq   

000000800420c953 <_dwarf_lineno_run_program>:
int  _dwarf_find_section_enhanced(Dwarf_Section *ds);

static int
_dwarf_lineno_run_program(Dwarf_CU *cu, Dwarf_LineInfo li, uint8_t *p,
			  uint8_t *pe, Dwarf_Addr pc, Dwarf_Error *error)
{
  800420c953:	55                   	push   %rbp
  800420c954:	48 89 e5             	mov    %rsp,%rbp
  800420c957:	53                   	push   %rbx
  800420c958:	48 81 ec 98 00 00 00 	sub    $0x98,%rsp
  800420c95f:	48 89 7d 88          	mov    %rdi,-0x78(%rbp)
  800420c963:	48 89 75 80          	mov    %rsi,-0x80(%rbp)
  800420c967:	48 89 95 78 ff ff ff 	mov    %rdx,-0x88(%rbp)
  800420c96e:	48 89 8d 70 ff ff ff 	mov    %rcx,-0x90(%rbp)
  800420c975:	4c 89 85 68 ff ff ff 	mov    %r8,-0x98(%rbp)
  800420c97c:	4c 89 8d 60 ff ff ff 	mov    %r9,-0xa0(%rbp)
	uint64_t address, file, line, column, isa, opsize;
	int is_stmt, basic_block, end_sequence;
	int prologue_end, epilogue_begin;
	int ret;

	ln = &li->li_line;
  800420c983:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420c987:	48 83 c0 48          	add    $0x48,%rax
  800420c98b:	48 89 45 b8          	mov    %rax,-0x48(%rbp)

	/*
	 *   ln->ln_li     = li;             \
	 * Set registers to their default values.
	 */
	RESET_REGISTERS;
  800420c98f:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  800420c996:	00 
  800420c997:	48 c7 45 e0 01 00 00 	movq   $0x1,-0x20(%rbp)
  800420c99e:	00 
  800420c99f:	48 c7 45 d8 01 00 00 	movq   $0x1,-0x28(%rbp)
  800420c9a6:	00 
  800420c9a7:	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
  800420c9ae:	00 
  800420c9af:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420c9b3:	0f b6 40 19          	movzbl 0x19(%rax),%eax
  800420c9b7:	0f b6 c0             	movzbl %al,%eax
  800420c9ba:	89 45 cc             	mov    %eax,-0x34(%rbp)
  800420c9bd:	c7 45 c8 00 00 00 00 	movl   $0x0,-0x38(%rbp)
  800420c9c4:	c7 45 c4 00 00 00 00 	movl   $0x0,-0x3c(%rbp)
  800420c9cb:	c7 45 b4 00 00 00 00 	movl   $0x0,-0x4c(%rbp)
  800420c9d2:	c7 45 b0 00 00 00 00 	movl   $0x0,-0x50(%rbp)

	/*
	 * Start line number program.
	 */
	while (p < pe) {
  800420c9d9:	e9 0a 05 00 00       	jmpq   800420cee8 <_dwarf_lineno_run_program+0x595>
		if (*p == 0) {
  800420c9de:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420c9e5:	0f b6 00             	movzbl (%rax),%eax
  800420c9e8:	84 c0                	test   %al,%al
  800420c9ea:	0f 85 78 01 00 00    	jne    800420cb68 <_dwarf_lineno_run_program+0x215>

			/*
			 * Extended Opcodes.
			 */

			p++;
  800420c9f0:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420c9f7:	48 83 c0 01          	add    $0x1,%rax
  800420c9fb:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
			opsize = _dwarf_decode_uleb128(&p);
  800420ca02:	48 8d 85 78 ff ff ff 	lea    -0x88(%rbp),%rax
  800420ca09:	48 89 c7             	mov    %rax,%rdi
  800420ca0c:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ca13:	00 00 00 
  800420ca16:	ff d0                	callq  *%rax
  800420ca18:	48 89 45 a8          	mov    %rax,-0x58(%rbp)
			switch (*p) {
  800420ca1c:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420ca23:	0f b6 00             	movzbl (%rax),%eax
  800420ca26:	0f b6 c0             	movzbl %al,%eax
  800420ca29:	83 f8 02             	cmp    $0x2,%eax
  800420ca2c:	74 7a                	je     800420caa8 <_dwarf_lineno_run_program+0x155>
  800420ca2e:	83 f8 03             	cmp    $0x3,%eax
  800420ca31:	0f 84 b3 00 00 00    	je     800420caea <_dwarf_lineno_run_program+0x197>
  800420ca37:	83 f8 01             	cmp    $0x1,%eax
  800420ca3a:	0f 85 09 01 00 00    	jne    800420cb49 <_dwarf_lineno_run_program+0x1f6>
			case DW_LNE_end_sequence:
				p++;
  800420ca40:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420ca47:	48 83 c0 01          	add    $0x1,%rax
  800420ca4b:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
				end_sequence = 1;
  800420ca52:	c7 45 c4 01 00 00 00 	movl   $0x1,-0x3c(%rbp)
				RESET_REGISTERS;
  800420ca59:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  800420ca60:	00 
  800420ca61:	48 c7 45 e0 01 00 00 	movq   $0x1,-0x20(%rbp)
  800420ca68:	00 
  800420ca69:	48 c7 45 d8 01 00 00 	movq   $0x1,-0x28(%rbp)
  800420ca70:	00 
  800420ca71:	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
  800420ca78:	00 
  800420ca79:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420ca7d:	0f b6 40 19          	movzbl 0x19(%rax),%eax
  800420ca81:	0f b6 c0             	movzbl %al,%eax
  800420ca84:	89 45 cc             	mov    %eax,-0x34(%rbp)
  800420ca87:	c7 45 c8 00 00 00 00 	movl   $0x0,-0x38(%rbp)
  800420ca8e:	c7 45 c4 00 00 00 00 	movl   $0x0,-0x3c(%rbp)
  800420ca95:	c7 45 b4 00 00 00 00 	movl   $0x0,-0x4c(%rbp)
  800420ca9c:	c7 45 b0 00 00 00 00 	movl   $0x0,-0x50(%rbp)
				break;
  800420caa3:	e9 bb 00 00 00       	jmpq   800420cb63 <_dwarf_lineno_run_program+0x210>
			case DW_LNE_set_address:
				p++;
  800420caa8:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420caaf:	48 83 c0 01          	add    $0x1,%rax
  800420cab3:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
				address = dbg->decode(&p, cu->addr_size);
  800420caba:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420cac1:	00 00 00 
  800420cac4:	48 8b 00             	mov    (%rax),%rax
  800420cac7:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420cacb:	48 8b 55 88          	mov    -0x78(%rbp),%rdx
  800420cacf:	0f b6 52 0a          	movzbl 0xa(%rdx),%edx
  800420cad3:	0f b6 ca             	movzbl %dl,%ecx
  800420cad6:	48 8d 95 78 ff ff ff 	lea    -0x88(%rbp),%rdx
  800420cadd:	89 ce                	mov    %ecx,%esi
  800420cadf:	48 89 d7             	mov    %rdx,%rdi
  800420cae2:	ff d0                	callq  *%rax
  800420cae4:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
				break;
  800420cae8:	eb 79                	jmp    800420cb63 <_dwarf_lineno_run_program+0x210>
			case DW_LNE_define_file:
				p++;
  800420caea:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420caf1:	48 83 c0 01          	add    $0x1,%rax
  800420caf5:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
				ret = _dwarf_lineno_add_file(li, &p, NULL,
  800420cafc:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420cb03:	00 00 00 
  800420cb06:	48 8b 08             	mov    (%rax),%rcx
  800420cb09:	48 8b 95 60 ff ff ff 	mov    -0xa0(%rbp),%rdx
  800420cb10:	48 8d b5 78 ff ff ff 	lea    -0x88(%rbp),%rsi
  800420cb17:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cb1b:	49 89 c8             	mov    %rcx,%r8
  800420cb1e:	48 89 d1             	mov    %rdx,%rcx
  800420cb21:	ba 00 00 00 00       	mov    $0x0,%edx
  800420cb26:	48 89 c7             	mov    %rax,%rdi
  800420cb29:	48 b8 0b cf 20 04 80 	movabs $0x800420cf0b,%rax
  800420cb30:	00 00 00 
  800420cb33:	ff d0                	callq  *%rax
  800420cb35:	89 45 a4             	mov    %eax,-0x5c(%rbp)
							     error, dbg);
				if (ret != DW_DLE_NONE)
  800420cb38:	83 7d a4 00          	cmpl   $0x0,-0x5c(%rbp)
  800420cb3c:	74 09                	je     800420cb47 <_dwarf_lineno_run_program+0x1f4>
					goto prog_fail;
  800420cb3e:	90                   	nop

	return (DW_DLE_NONE);

prog_fail:

	return (ret);
  800420cb3f:	8b 45 a4             	mov    -0x5c(%rbp),%eax
  800420cb42:	e9 ba 03 00 00       	jmpq   800420cf01 <_dwarf_lineno_run_program+0x5ae>
				p++;
				ret = _dwarf_lineno_add_file(li, &p, NULL,
							     error, dbg);
				if (ret != DW_DLE_NONE)
					goto prog_fail;
				break;
  800420cb47:	eb 1a                	jmp    800420cb63 <_dwarf_lineno_run_program+0x210>
			default:
				/* Unrecognized extened opcodes. */
				p += opsize;
  800420cb49:	48 8b 95 78 ff ff ff 	mov    -0x88(%rbp),%rdx
  800420cb50:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420cb54:	48 01 d0             	add    %rdx,%rax
  800420cb57:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
  800420cb5e:	e9 85 03 00 00       	jmpq   800420cee8 <_dwarf_lineno_run_program+0x595>
  800420cb63:	e9 80 03 00 00       	jmpq   800420cee8 <_dwarf_lineno_run_program+0x595>
			}

		} else if (*p > 0 && *p < li->li_opbase) {
  800420cb68:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420cb6f:	0f b6 00             	movzbl (%rax),%eax
  800420cb72:	84 c0                	test   %al,%al
  800420cb74:	0f 84 3c 02 00 00    	je     800420cdb6 <_dwarf_lineno_run_program+0x463>
  800420cb7a:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420cb81:	0f b6 10             	movzbl (%rax),%edx
  800420cb84:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cb88:	0f b6 40 1c          	movzbl 0x1c(%rax),%eax
  800420cb8c:	38 c2                	cmp    %al,%dl
  800420cb8e:	0f 83 22 02 00 00    	jae    800420cdb6 <_dwarf_lineno_run_program+0x463>

			/*
			 * Standard Opcodes.
			 */

			switch (*p++) {
  800420cb94:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420cb9b:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420cb9f:	48 89 95 78 ff ff ff 	mov    %rdx,-0x88(%rbp)
  800420cba6:	0f b6 00             	movzbl (%rax),%eax
  800420cba9:	0f b6 c0             	movzbl %al,%eax
  800420cbac:	83 f8 0c             	cmp    $0xc,%eax
  800420cbaf:	0f 87 fb 01 00 00    	ja     800420cdb0 <_dwarf_lineno_run_program+0x45d>
  800420cbb5:	89 c0                	mov    %eax,%eax
  800420cbb7:	48 8d 14 c5 00 00 00 	lea    0x0(,%rax,8),%rdx
  800420cbbe:	00 
  800420cbbf:	48 b8 e8 fe 20 04 80 	movabs $0x800420fee8,%rax
  800420cbc6:	00 00 00 
  800420cbc9:	48 01 d0             	add    %rdx,%rax
  800420cbcc:	48 8b 00             	mov    (%rax),%rax
  800420cbcf:	ff e0                	jmpq   *%rax
			case DW_LNS_copy:
				APPEND_ROW;
  800420cbd1:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420cbd8:	48 3b 45 e8          	cmp    -0x18(%rbp),%rax
  800420cbdc:	73 0a                	jae    800420cbe8 <_dwarf_lineno_run_program+0x295>
  800420cbde:	b8 00 00 00 00       	mov    $0x0,%eax
  800420cbe3:	e9 19 03 00 00       	jmpq   800420cf01 <_dwarf_lineno_run_program+0x5ae>
  800420cbe8:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cbec:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420cbf0:	48 89 10             	mov    %rdx,(%rax)
  800420cbf3:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cbf7:	48 c7 40 08 00 00 00 	movq   $0x0,0x8(%rax)
  800420cbfe:	00 
  800420cbff:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cc03:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420cc07:	48 89 50 10          	mov    %rdx,0x10(%rax)
  800420cc0b:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cc0f:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420cc13:	48 89 50 18          	mov    %rdx,0x18(%rax)
  800420cc17:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420cc1b:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cc1f:	48 89 50 20          	mov    %rdx,0x20(%rax)
  800420cc23:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cc27:	8b 55 c8             	mov    -0x38(%rbp),%edx
  800420cc2a:	89 50 28             	mov    %edx,0x28(%rax)
  800420cc2d:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cc31:	8b 55 cc             	mov    -0x34(%rbp),%edx
  800420cc34:	89 50 2c             	mov    %edx,0x2c(%rax)
  800420cc37:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cc3b:	8b 55 c4             	mov    -0x3c(%rbp),%edx
  800420cc3e:	89 50 30             	mov    %edx,0x30(%rax)
  800420cc41:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cc45:	48 8b 80 80 00 00 00 	mov    0x80(%rax),%rax
  800420cc4c:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420cc50:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cc54:	48 89 90 80 00 00 00 	mov    %rdx,0x80(%rax)
				basic_block = 0;
  800420cc5b:	c7 45 c8 00 00 00 00 	movl   $0x0,-0x38(%rbp)
				prologue_end = 0;
  800420cc62:	c7 45 b4 00 00 00 00 	movl   $0x0,-0x4c(%rbp)
				epilogue_begin = 0;
  800420cc69:	c7 45 b0 00 00 00 00 	movl   $0x0,-0x50(%rbp)
				break;
  800420cc70:	e9 3c 01 00 00       	jmpq   800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_advance_pc:
				address += _dwarf_decode_uleb128(&p) *
  800420cc75:	48 8d 85 78 ff ff ff 	lea    -0x88(%rbp),%rax
  800420cc7c:	48 89 c7             	mov    %rax,%rdi
  800420cc7f:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420cc86:	00 00 00 
  800420cc89:	ff d0                	callq  *%rax
					li->li_minlen;
  800420cc8b:	48 8b 55 80          	mov    -0x80(%rbp),%rdx
  800420cc8f:	0f b6 52 18          	movzbl 0x18(%rdx),%edx
				basic_block = 0;
				prologue_end = 0;
				epilogue_begin = 0;
				break;
			case DW_LNS_advance_pc:
				address += _dwarf_decode_uleb128(&p) *
  800420cc93:	0f b6 d2             	movzbl %dl,%edx
  800420cc96:	48 0f af c2          	imul   %rdx,%rax
  800420cc9a:	48 01 45 e8          	add    %rax,-0x18(%rbp)
					li->li_minlen;
				break;
  800420cc9e:	e9 0e 01 00 00       	jmpq   800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_advance_line:
				line += _dwarf_decode_sleb128(&p);
  800420cca3:	48 8d 85 78 ff ff ff 	lea    -0x88(%rbp),%rax
  800420ccaa:	48 89 c7             	mov    %rax,%rdi
  800420ccad:	48 b8 58 8b 20 04 80 	movabs $0x8004208b58,%rax
  800420ccb4:	00 00 00 
  800420ccb7:	ff d0                	callq  *%rax
  800420ccb9:	48 01 45 d8          	add    %rax,-0x28(%rbp)
				break;
  800420ccbd:	e9 ef 00 00 00       	jmpq   800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_set_file:
				file = _dwarf_decode_uleb128(&p);
  800420ccc2:	48 8d 85 78 ff ff ff 	lea    -0x88(%rbp),%rax
  800420ccc9:	48 89 c7             	mov    %rax,%rdi
  800420cccc:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ccd3:	00 00 00 
  800420ccd6:	ff d0                	callq  *%rax
  800420ccd8:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
				break;
  800420ccdc:	e9 d0 00 00 00       	jmpq   800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_set_column:
				column = _dwarf_decode_uleb128(&p);
  800420cce1:	48 8d 85 78 ff ff ff 	lea    -0x88(%rbp),%rax
  800420cce8:	48 89 c7             	mov    %rax,%rdi
  800420cceb:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420ccf2:	00 00 00 
  800420ccf5:	ff d0                	callq  *%rax
  800420ccf7:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
				break;
  800420ccfb:	e9 b1 00 00 00       	jmpq   800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_negate_stmt:
				is_stmt = !is_stmt;
  800420cd00:	83 7d cc 00          	cmpl   $0x0,-0x34(%rbp)
  800420cd04:	0f 94 c0             	sete   %al
  800420cd07:	0f b6 c0             	movzbl %al,%eax
  800420cd0a:	89 45 cc             	mov    %eax,-0x34(%rbp)
				break;
  800420cd0d:	e9 9f 00 00 00       	jmpq   800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_set_basic_block:
				basic_block = 1;
  800420cd12:	c7 45 c8 01 00 00 00 	movl   $0x1,-0x38(%rbp)
				break;
  800420cd19:	e9 93 00 00 00       	jmpq   800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_const_add_pc:
				address += ADDRESS(255);
  800420cd1e:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cd22:	0f b6 40 1c          	movzbl 0x1c(%rax),%eax
  800420cd26:	0f b6 c0             	movzbl %al,%eax
  800420cd29:	ba ff 00 00 00       	mov    $0xff,%edx
  800420cd2e:	89 d1                	mov    %edx,%ecx
  800420cd30:	29 c1                	sub    %eax,%ecx
  800420cd32:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cd36:	0f b6 40 1b          	movzbl 0x1b(%rax),%eax
  800420cd3a:	0f b6 d8             	movzbl %al,%ebx
  800420cd3d:	89 c8                	mov    %ecx,%eax
  800420cd3f:	99                   	cltd   
  800420cd40:	f7 fb                	idiv   %ebx
  800420cd42:	89 c2                	mov    %eax,%edx
  800420cd44:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cd48:	0f b6 40 18          	movzbl 0x18(%rax),%eax
  800420cd4c:	0f b6 c0             	movzbl %al,%eax
  800420cd4f:	0f af c2             	imul   %edx,%eax
  800420cd52:	48 98                	cltq   
  800420cd54:	48 01 45 e8          	add    %rax,-0x18(%rbp)
				break;
  800420cd58:	eb 57                	jmp    800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_fixed_advance_pc:
				address += dbg->decode(&p, 2);
  800420cd5a:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420cd61:	00 00 00 
  800420cd64:	48 8b 00             	mov    (%rax),%rax
  800420cd67:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420cd6b:	48 8d 95 78 ff ff ff 	lea    -0x88(%rbp),%rdx
  800420cd72:	be 02 00 00 00       	mov    $0x2,%esi
  800420cd77:	48 89 d7             	mov    %rdx,%rdi
  800420cd7a:	ff d0                	callq  *%rax
  800420cd7c:	48 01 45 e8          	add    %rax,-0x18(%rbp)
				break;
  800420cd80:	eb 2f                	jmp    800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_set_prologue_end:
				prologue_end = 1;
  800420cd82:	c7 45 b4 01 00 00 00 	movl   $0x1,-0x4c(%rbp)
				break;
  800420cd89:	eb 26                	jmp    800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_set_epilogue_begin:
				epilogue_begin = 1;
  800420cd8b:	c7 45 b0 01 00 00 00 	movl   $0x1,-0x50(%rbp)
				break;
  800420cd92:	eb 1d                	jmp    800420cdb1 <_dwarf_lineno_run_program+0x45e>
			case DW_LNS_set_isa:
				isa = _dwarf_decode_uleb128(&p);
  800420cd94:	48 8d 85 78 ff ff ff 	lea    -0x88(%rbp),%rax
  800420cd9b:	48 89 c7             	mov    %rax,%rdi
  800420cd9e:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420cda5:	00 00 00 
  800420cda8:	ff d0                	callq  *%rax
  800420cdaa:	48 89 45 98          	mov    %rax,-0x68(%rbp)
				break;
  800420cdae:	eb 01                	jmp    800420cdb1 <_dwarf_lineno_run_program+0x45e>
			default:
				/* Unrecognized extened opcodes. What to do? */
				break;
  800420cdb0:	90                   	nop
			}

		} else {
  800420cdb1:	e9 32 01 00 00       	jmpq   800420cee8 <_dwarf_lineno_run_program+0x595>

			/*
			 * Special Opcodes.
			 */

			line += LINE(*p);
  800420cdb6:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cdba:	0f b6 40 1a          	movzbl 0x1a(%rax),%eax
  800420cdbe:	0f be c8             	movsbl %al,%ecx
  800420cdc1:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420cdc8:	0f b6 00             	movzbl (%rax),%eax
  800420cdcb:	0f b6 d0             	movzbl %al,%edx
  800420cdce:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cdd2:	0f b6 40 1c          	movzbl 0x1c(%rax),%eax
  800420cdd6:	0f b6 c0             	movzbl %al,%eax
  800420cdd9:	29 c2                	sub    %eax,%edx
  800420cddb:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420cddf:	0f b6 40 1b          	movzbl 0x1b(%rax),%eax
  800420cde3:	0f b6 f0             	movzbl %al,%esi
  800420cde6:	89 d0                	mov    %edx,%eax
  800420cde8:	99                   	cltd   
  800420cde9:	f7 fe                	idiv   %esi
  800420cdeb:	89 d0                	mov    %edx,%eax
  800420cded:	01 c8                	add    %ecx,%eax
  800420cdef:	48 98                	cltq   
  800420cdf1:	48 01 45 d8          	add    %rax,-0x28(%rbp)
			address += ADDRESS(*p);
  800420cdf5:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420cdfc:	0f b6 00             	movzbl (%rax),%eax
  800420cdff:	0f b6 d0             	movzbl %al,%edx
  800420ce02:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420ce06:	0f b6 40 1c          	movzbl 0x1c(%rax),%eax
  800420ce0a:	0f b6 c0             	movzbl %al,%eax
  800420ce0d:	89 d1                	mov    %edx,%ecx
  800420ce0f:	29 c1                	sub    %eax,%ecx
  800420ce11:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420ce15:	0f b6 40 1b          	movzbl 0x1b(%rax),%eax
  800420ce19:	0f b6 d8             	movzbl %al,%ebx
  800420ce1c:	89 c8                	mov    %ecx,%eax
  800420ce1e:	99                   	cltd   
  800420ce1f:	f7 fb                	idiv   %ebx
  800420ce21:	89 c2                	mov    %eax,%edx
  800420ce23:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420ce27:	0f b6 40 18          	movzbl 0x18(%rax),%eax
  800420ce2b:	0f b6 c0             	movzbl %al,%eax
  800420ce2e:	0f af c2             	imul   %edx,%eax
  800420ce31:	48 98                	cltq   
  800420ce33:	48 01 45 e8          	add    %rax,-0x18(%rbp)
			APPEND_ROW;
  800420ce37:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420ce3e:	48 3b 45 e8          	cmp    -0x18(%rbp),%rax
  800420ce42:	73 0a                	jae    800420ce4e <_dwarf_lineno_run_program+0x4fb>
  800420ce44:	b8 00 00 00 00       	mov    $0x0,%eax
  800420ce49:	e9 b3 00 00 00       	jmpq   800420cf01 <_dwarf_lineno_run_program+0x5ae>
  800420ce4e:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ce52:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420ce56:	48 89 10             	mov    %rdx,(%rax)
  800420ce59:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ce5d:	48 c7 40 08 00 00 00 	movq   $0x0,0x8(%rax)
  800420ce64:	00 
  800420ce65:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ce69:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420ce6d:	48 89 50 10          	mov    %rdx,0x10(%rax)
  800420ce71:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ce75:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420ce79:	48 89 50 18          	mov    %rdx,0x18(%rax)
  800420ce7d:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420ce81:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ce85:	48 89 50 20          	mov    %rdx,0x20(%rax)
  800420ce89:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ce8d:	8b 55 c8             	mov    -0x38(%rbp),%edx
  800420ce90:	89 50 28             	mov    %edx,0x28(%rax)
  800420ce93:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420ce97:	8b 55 cc             	mov    -0x34(%rbp),%edx
  800420ce9a:	89 50 2c             	mov    %edx,0x2c(%rax)
  800420ce9d:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420cea1:	8b 55 c4             	mov    -0x3c(%rbp),%edx
  800420cea4:	89 50 30             	mov    %edx,0x30(%rax)
  800420cea7:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420ceab:	48 8b 80 80 00 00 00 	mov    0x80(%rax),%rax
  800420ceb2:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420ceb6:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420ceba:	48 89 90 80 00 00 00 	mov    %rdx,0x80(%rax)
			basic_block = 0;
  800420cec1:	c7 45 c8 00 00 00 00 	movl   $0x0,-0x38(%rbp)
			prologue_end = 0;
  800420cec8:	c7 45 b4 00 00 00 00 	movl   $0x0,-0x4c(%rbp)
			epilogue_begin = 0;
  800420cecf:	c7 45 b0 00 00 00 00 	movl   $0x0,-0x50(%rbp)
			p++;
  800420ced6:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420cedd:	48 83 c0 01          	add    $0x1,%rax
  800420cee1:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
	RESET_REGISTERS;

	/*
	 * Start line number program.
	 */
	while (p < pe) {
  800420cee8:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420ceef:	48 3b 85 70 ff ff ff 	cmp    -0x90(%rbp),%rax
  800420cef6:	0f 82 e2 fa ff ff    	jb     800420c9de <_dwarf_lineno_run_program+0x8b>
			epilogue_begin = 0;
			p++;
		}
	}

	return (DW_DLE_NONE);
  800420cefc:	b8 00 00 00 00       	mov    $0x0,%eax

#undef  RESET_REGISTERS
#undef  APPEND_ROW
#undef  LINE
#undef  ADDRESS
}
  800420cf01:	48 81 c4 98 00 00 00 	add    $0x98,%rsp
  800420cf08:	5b                   	pop    %rbx
  800420cf09:	5d                   	pop    %rbp
  800420cf0a:	c3                   	retq   

000000800420cf0b <_dwarf_lineno_add_file>:

static int
_dwarf_lineno_add_file(Dwarf_LineInfo li, uint8_t **p, const char *compdir,
		       Dwarf_Error *error, Dwarf_Debug dbg)
{
  800420cf0b:	55                   	push   %rbp
  800420cf0c:	48 89 e5             	mov    %rsp,%rbp
  800420cf0f:	53                   	push   %rbx
  800420cf10:	48 83 ec 48          	sub    $0x48,%rsp
  800420cf14:	48 89 7d d8          	mov    %rdi,-0x28(%rbp)
  800420cf18:	48 89 75 d0          	mov    %rsi,-0x30(%rbp)
  800420cf1c:	48 89 55 c8          	mov    %rdx,-0x38(%rbp)
  800420cf20:	48 89 4d c0          	mov    %rcx,-0x40(%rbp)
  800420cf24:	4c 89 45 b8          	mov    %r8,-0x48(%rbp)
	char *fname;
	//const char *dirname;
	uint8_t *src;
	int slen;

	src = *p;
  800420cf28:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420cf2c:	48 8b 00             	mov    (%rax),%rax
  800420cf2f:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  DWARF_SET_ERROR(dbg, error, DW_DLE_MEMORY);
  return (DW_DLE_MEMORY);
  }
*/  
	//lf->lf_fullpath = NULL;
	fname = (char *) src;
  800420cf33:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420cf37:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	src += strlen(fname) + 1;
  800420cf3b:	48 8b 5d e0          	mov    -0x20(%rbp),%rbx
  800420cf3f:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420cf43:	48 89 c7             	mov    %rax,%rdi
  800420cf46:	48 b8 c2 7c 20 04 80 	movabs $0x8004207cc2,%rax
  800420cf4d:	00 00 00 
  800420cf50:	ff d0                	callq  *%rax
  800420cf52:	48 98                	cltq   
  800420cf54:	48 83 c0 01          	add    $0x1,%rax
  800420cf58:	48 01 d8             	add    %rbx,%rax
  800420cf5b:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	_dwarf_decode_uleb128(&src);
  800420cf5f:	48 8d 45 e0          	lea    -0x20(%rbp),%rax
  800420cf63:	48 89 c7             	mov    %rax,%rdi
  800420cf66:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420cf6d:	00 00 00 
  800420cf70:	ff d0                	callq  *%rax
	   snprintf(lf->lf_fullpath, slen, "%s/%s", dirname,
	   lf->lf_fname);
	   }
	   }
	*/
	_dwarf_decode_uleb128(&src);
  800420cf72:	48 8d 45 e0          	lea    -0x20(%rbp),%rax
  800420cf76:	48 89 c7             	mov    %rax,%rdi
  800420cf79:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420cf80:	00 00 00 
  800420cf83:	ff d0                	callq  *%rax
	_dwarf_decode_uleb128(&src);
  800420cf85:	48 8d 45 e0          	lea    -0x20(%rbp),%rax
  800420cf89:	48 89 c7             	mov    %rax,%rdi
  800420cf8c:	48 b8 ea 8b 20 04 80 	movabs $0x8004208bea,%rax
  800420cf93:	00 00 00 
  800420cf96:	ff d0                	callq  *%rax
	//STAILQ_INSERT_TAIL(&li->li_lflist, lf, lf_next);
	//li->li_lflen++;

	*p = src;
  800420cf98:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420cf9c:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420cfa0:	48 89 10             	mov    %rdx,(%rax)

	return (DW_DLE_NONE);
  800420cfa3:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420cfa8:	48 83 c4 48          	add    $0x48,%rsp
  800420cfac:	5b                   	pop    %rbx
  800420cfad:	5d                   	pop    %rbp
  800420cfae:	c3                   	retq   

000000800420cfaf <_dwarf_lineno_init>:

int     
_dwarf_lineno_init(Dwarf_Die *die, uint64_t offset, Dwarf_LineInfo linfo, Dwarf_Addr pc, Dwarf_Error *error)
{   
  800420cfaf:	55                   	push   %rbp
  800420cfb0:	48 89 e5             	mov    %rsp,%rbp
  800420cfb3:	53                   	push   %rbx
  800420cfb4:	48 81 ec 08 01 00 00 	sub    $0x108,%rsp
  800420cfbb:	48 89 bd 18 ff ff ff 	mov    %rdi,-0xe8(%rbp)
  800420cfc2:	48 89 b5 10 ff ff ff 	mov    %rsi,-0xf0(%rbp)
  800420cfc9:	48 89 95 08 ff ff ff 	mov    %rdx,-0xf8(%rbp)
  800420cfd0:	48 89 8d 00 ff ff ff 	mov    %rcx,-0x100(%rbp)
  800420cfd7:	4c 89 85 f8 fe ff ff 	mov    %r8,-0x108(%rbp)
	Dwarf_Section myds = {.ds_name = ".debug_line"};
  800420cfde:	48 c7 45 90 00 00 00 	movq   $0x0,-0x70(%rbp)
  800420cfe5:	00 
  800420cfe6:	48 c7 45 98 00 00 00 	movq   $0x0,-0x68(%rbp)
  800420cfed:	00 
  800420cfee:	48 c7 45 a0 00 00 00 	movq   $0x0,-0x60(%rbp)
  800420cff5:	00 
  800420cff6:	48 c7 45 a8 00 00 00 	movq   $0x0,-0x58(%rbp)
  800420cffd:	00 
  800420cffe:	48 b8 50 ff 20 04 80 	movabs $0x800420ff50,%rax
  800420d005:	00 00 00 
  800420d008:	48 89 45 90          	mov    %rax,-0x70(%rbp)
	Dwarf_Section *ds = &myds;
  800420d00c:	48 8d 45 90          	lea    -0x70(%rbp),%rax
  800420d010:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	//Dwarf_LineFile lf, tlf;
	uint64_t length, hdroff, endoff;
	uint8_t *p;
	int dwarf_size, i, ret;
            
	cu = die->cu_header;
  800420d014:	48 8b 85 18 ff ff ff 	mov    -0xe8(%rbp),%rax
  800420d01b:	48 8b 80 60 03 00 00 	mov    0x360(%rax),%rax
  800420d022:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	assert(cu != NULL); 
  800420d026:	48 83 7d c8 00       	cmpq   $0x0,-0x38(%rbp)
  800420d02b:	75 35                	jne    800420d062 <_dwarf_lineno_init+0xb3>
  800420d02d:	48 b9 5c ff 20 04 80 	movabs $0x800420ff5c,%rcx
  800420d034:	00 00 00 
  800420d037:	48 ba 67 ff 20 04 80 	movabs $0x800420ff67,%rdx
  800420d03e:	00 00 00 
  800420d041:	be 13 01 00 00       	mov    $0x113,%esi
  800420d046:	48 bf 7c ff 20 04 80 	movabs $0x800420ff7c,%rdi
  800420d04d:	00 00 00 
  800420d050:	b8 00 00 00 00       	mov    $0x0,%eax
  800420d055:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420d05c:	00 00 00 
  800420d05f:	41 ff d0             	callq  *%r8
	assert(dbg != NULL);
  800420d062:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d069:	00 00 00 
  800420d06c:	48 8b 00             	mov    (%rax),%rax
  800420d06f:	48 85 c0             	test   %rax,%rax
  800420d072:	75 35                	jne    800420d0a9 <_dwarf_lineno_init+0xfa>
  800420d074:	48 b9 93 ff 20 04 80 	movabs $0x800420ff93,%rcx
  800420d07b:	00 00 00 
  800420d07e:	48 ba 67 ff 20 04 80 	movabs $0x800420ff67,%rdx
  800420d085:	00 00 00 
  800420d088:	be 14 01 00 00       	mov    $0x114,%esi
  800420d08d:	48 bf 7c ff 20 04 80 	movabs $0x800420ff7c,%rdi
  800420d094:	00 00 00 
  800420d097:	b8 00 00 00 00       	mov    $0x0,%eax
  800420d09c:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420d0a3:	00 00 00 
  800420d0a6:	41 ff d0             	callq  *%r8

	if ((_dwarf_find_section_enhanced(ds)) != 0)
  800420d0a9:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d0ad:	48 89 c7             	mov    %rax,%rdi
  800420d0b0:	48 b8 77 a3 20 04 80 	movabs $0x800420a377,%rax
  800420d0b7:	00 00 00 
  800420d0ba:	ff d0                	callq  *%rax
  800420d0bc:	85 c0                	test   %eax,%eax
  800420d0be:	74 0a                	je     800420d0ca <_dwarf_lineno_init+0x11b>
		return (DW_DLE_NONE);
  800420d0c0:	b8 00 00 00 00       	mov    $0x0,%eax
  800420d0c5:	e9 4f 04 00 00       	jmpq   800420d519 <_dwarf_lineno_init+0x56a>

	li = linfo;
  800420d0ca:	48 8b 85 08 ff ff ff 	mov    -0xf8(%rbp),%rax
  800420d0d1:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	 break;
	 }
	 }
	*/

	length = dbg->read(ds->ds_data, &offset, 4);
  800420d0d5:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d0dc:	00 00 00 
  800420d0df:	48 8b 00             	mov    (%rax),%rax
  800420d0e2:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d0e6:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d0ea:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d0ee:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d0f5:	ba 04 00 00 00       	mov    $0x4,%edx
  800420d0fa:	48 89 cf             	mov    %rcx,%rdi
  800420d0fd:	ff d0                	callq  *%rax
  800420d0ff:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	if (length == 0xffffffff) {
  800420d103:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420d108:	48 39 45 e8          	cmp    %rax,-0x18(%rbp)
  800420d10c:	75 37                	jne    800420d145 <_dwarf_lineno_init+0x196>
		dwarf_size = 8;
  800420d10e:	c7 45 e4 08 00 00 00 	movl   $0x8,-0x1c(%rbp)
		length = dbg->read(ds->ds_data, &offset, 8);
  800420d115:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d11c:	00 00 00 
  800420d11f:	48 8b 00             	mov    (%rax),%rax
  800420d122:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d126:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d12a:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d12e:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d135:	ba 08 00 00 00       	mov    $0x8,%edx
  800420d13a:	48 89 cf             	mov    %rcx,%rdi
  800420d13d:	ff d0                	callq  *%rax
  800420d13f:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
  800420d143:	eb 07                	jmp    800420d14c <_dwarf_lineno_init+0x19d>
	} else
		dwarf_size = 4;
  800420d145:	c7 45 e4 04 00 00 00 	movl   $0x4,-0x1c(%rbp)

	if (length > ds->ds_size - offset) {
  800420d14c:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d150:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420d154:	48 8b 85 10 ff ff ff 	mov    -0xf0(%rbp),%rax
  800420d15b:	48 29 c2             	sub    %rax,%rdx
  800420d15e:	48 89 d0             	mov    %rdx,%rax
  800420d161:	48 3b 45 e8          	cmp    -0x18(%rbp),%rax
  800420d165:	73 0a                	jae    800420d171 <_dwarf_lineno_init+0x1c2>
		DWARF_SET_ERROR(dbg, error, DW_DLE_DEBUG_LINE_LENGTH_BAD);
		return (DW_DLE_DEBUG_LINE_LENGTH_BAD);
  800420d167:	b8 0f 00 00 00       	mov    $0xf,%eax
  800420d16c:	e9 a8 03 00 00       	jmpq   800420d519 <_dwarf_lineno_init+0x56a>
	}
	/*
	 * Read in line number program header.
	 */
	li->li_length = length;
  800420d171:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d175:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420d179:	48 89 10             	mov    %rdx,(%rax)
	endoff = offset + length;
  800420d17c:	48 8b 95 10 ff ff ff 	mov    -0xf0(%rbp),%rdx
  800420d183:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420d187:	48 01 d0             	add    %rdx,%rax
  800420d18a:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	li->li_version = dbg->read(ds->ds_data, &offset, 2); /* FIXME: verify version */
  800420d18e:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d195:	00 00 00 
  800420d198:	48 8b 00             	mov    (%rax),%rax
  800420d19b:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d19f:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d1a3:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d1a7:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d1ae:	ba 02 00 00 00       	mov    $0x2,%edx
  800420d1b3:	48 89 cf             	mov    %rcx,%rdi
  800420d1b6:	ff d0                	callq  *%rax
  800420d1b8:	89 c2                	mov    %eax,%edx
  800420d1ba:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d1be:	66 89 50 08          	mov    %dx,0x8(%rax)
	li->li_hdrlen = dbg->read(ds->ds_data, &offset, dwarf_size);
  800420d1c2:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d1c9:	00 00 00 
  800420d1cc:	48 8b 00             	mov    (%rax),%rax
  800420d1cf:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d1d3:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d1d7:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d1db:	8b 55 e4             	mov    -0x1c(%rbp),%edx
  800420d1de:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d1e5:	48 89 cf             	mov    %rcx,%rdi
  800420d1e8:	ff d0                	callq  *%rax
  800420d1ea:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420d1ee:	48 89 42 10          	mov    %rax,0x10(%rdx)
	hdroff = offset;
  800420d1f2:	48 8b 85 10 ff ff ff 	mov    -0xf0(%rbp),%rax
  800420d1f9:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
	li->li_minlen = dbg->read(ds->ds_data, &offset, 1);
  800420d1fd:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d204:	00 00 00 
  800420d207:	48 8b 00             	mov    (%rax),%rax
  800420d20a:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d20e:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d212:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d216:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d21d:	ba 01 00 00 00       	mov    $0x1,%edx
  800420d222:	48 89 cf             	mov    %rcx,%rdi
  800420d225:	ff d0                	callq  *%rax
  800420d227:	89 c2                	mov    %eax,%edx
  800420d229:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d22d:	88 50 18             	mov    %dl,0x18(%rax)
	li->li_defstmt = dbg->read(ds->ds_data, &offset, 1);
  800420d230:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d237:	00 00 00 
  800420d23a:	48 8b 00             	mov    (%rax),%rax
  800420d23d:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d241:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d245:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d249:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d250:	ba 01 00 00 00       	mov    $0x1,%edx
  800420d255:	48 89 cf             	mov    %rcx,%rdi
  800420d258:	ff d0                	callq  *%rax
  800420d25a:	89 c2                	mov    %eax,%edx
  800420d25c:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d260:	88 50 19             	mov    %dl,0x19(%rax)
	li->li_lbase = dbg->read(ds->ds_data, &offset, 1);
  800420d263:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d26a:	00 00 00 
  800420d26d:	48 8b 00             	mov    (%rax),%rax
  800420d270:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d274:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d278:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d27c:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d283:	ba 01 00 00 00       	mov    $0x1,%edx
  800420d288:	48 89 cf             	mov    %rcx,%rdi
  800420d28b:	ff d0                	callq  *%rax
  800420d28d:	89 c2                	mov    %eax,%edx
  800420d28f:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d293:	88 50 1a             	mov    %dl,0x1a(%rax)
	li->li_lrange = dbg->read(ds->ds_data, &offset, 1);
  800420d296:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d29d:	00 00 00 
  800420d2a0:	48 8b 00             	mov    (%rax),%rax
  800420d2a3:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d2a7:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d2ab:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d2af:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d2b6:	ba 01 00 00 00       	mov    $0x1,%edx
  800420d2bb:	48 89 cf             	mov    %rcx,%rdi
  800420d2be:	ff d0                	callq  *%rax
  800420d2c0:	89 c2                	mov    %eax,%edx
  800420d2c2:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d2c6:	88 50 1b             	mov    %dl,0x1b(%rax)
	li->li_opbase = dbg->read(ds->ds_data, &offset, 1);
  800420d2c9:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d2d0:	00 00 00 
  800420d2d3:	48 8b 00             	mov    (%rax),%rax
  800420d2d6:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d2da:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d2de:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d2e2:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d2e9:	ba 01 00 00 00       	mov    $0x1,%edx
  800420d2ee:	48 89 cf             	mov    %rcx,%rdi
  800420d2f1:	ff d0                	callq  *%rax
  800420d2f3:	89 c2                	mov    %eax,%edx
  800420d2f5:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d2f9:	88 50 1c             	mov    %dl,0x1c(%rax)
	//STAILQ_INIT(&li->li_lflist);
	//STAILQ_INIT(&li->li_lnlist);

	if ((int)li->li_hdrlen - 5 < li->li_opbase - 1) {
  800420d2fc:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d300:	48 8b 40 10          	mov    0x10(%rax),%rax
  800420d304:	8d 50 fb             	lea    -0x5(%rax),%edx
  800420d307:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d30b:	0f b6 40 1c          	movzbl 0x1c(%rax),%eax
  800420d30f:	0f b6 c0             	movzbl %al,%eax
  800420d312:	83 e8 01             	sub    $0x1,%eax
  800420d315:	39 c2                	cmp    %eax,%edx
  800420d317:	7d 0c                	jge    800420d325 <_dwarf_lineno_init+0x376>
		ret = DW_DLE_DEBUG_LINE_LENGTH_BAD;
  800420d319:	c7 45 dc 0f 00 00 00 	movl   $0xf,-0x24(%rbp)
		DWARF_SET_ERROR(dbg, error, ret);
		goto fail_cleanup;
  800420d320:	e9 f1 01 00 00       	jmpq   800420d516 <_dwarf_lineno_init+0x567>
	}

	li->li_oplen = global_std_op;
  800420d325:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d329:	48 bb 80 3b 22 04 80 	movabs $0x8004223b80,%rbx
  800420d330:	00 00 00 
  800420d333:	48 89 58 20          	mov    %rbx,0x20(%rax)

	/*
	 * Read in std opcode arg length list. Note that the first
	 * element is not used.
	 */
	for (i = 1; i < li->li_opbase; i++)
  800420d337:	c7 45 e0 01 00 00 00 	movl   $0x1,-0x20(%rbp)
  800420d33e:	eb 41                	jmp    800420d381 <_dwarf_lineno_init+0x3d2>
		li->li_oplen[i] = dbg->read(ds->ds_data, &offset, 1);
  800420d340:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d344:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420d348:	8b 45 e0             	mov    -0x20(%rbp),%eax
  800420d34b:	48 98                	cltq   
  800420d34d:	48 8d 1c 02          	lea    (%rdx,%rax,1),%rbx
  800420d351:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d358:	00 00 00 
  800420d35b:	48 8b 00             	mov    (%rax),%rax
  800420d35e:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d362:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d366:	48 8b 4a 08          	mov    0x8(%rdx),%rcx
  800420d36a:	48 8d b5 10 ff ff ff 	lea    -0xf0(%rbp),%rsi
  800420d371:	ba 01 00 00 00       	mov    $0x1,%edx
  800420d376:	48 89 cf             	mov    %rcx,%rdi
  800420d379:	ff d0                	callq  *%rax
  800420d37b:	88 03                	mov    %al,(%rbx)

	/*
	 * Read in std opcode arg length list. Note that the first
	 * element is not used.
	 */
	for (i = 1; i < li->li_opbase; i++)
  800420d37d:	83 45 e0 01          	addl   $0x1,-0x20(%rbp)
  800420d381:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d385:	0f b6 40 1c          	movzbl 0x1c(%rax),%eax
  800420d389:	0f b6 c0             	movzbl %al,%eax
  800420d38c:	3b 45 e0             	cmp    -0x20(%rbp),%eax
  800420d38f:	7f af                	jg     800420d340 <_dwarf_lineno_init+0x391>
		li->li_oplen[i] = dbg->read(ds->ds_data, &offset, 1);

	/*
	 * Check how many strings in the include dir string array.
	 */
	length = 0;
  800420d391:	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
  800420d398:	00 
	p = ds->ds_data + offset;
  800420d399:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d39d:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420d3a1:	48 8b 85 10 ff ff ff 	mov    -0xf0(%rbp),%rax
  800420d3a8:	48 01 d0             	add    %rdx,%rax
  800420d3ab:	48 89 85 28 ff ff ff 	mov    %rax,-0xd8(%rbp)
	while (*p != '\0') {
  800420d3b2:	eb 1f                	jmp    800420d3d3 <_dwarf_lineno_init+0x424>
		while (*p++ != '\0')
  800420d3b4:	90                   	nop
  800420d3b5:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800420d3bc:	48 8d 50 01          	lea    0x1(%rax),%rdx
  800420d3c0:	48 89 95 28 ff ff ff 	mov    %rdx,-0xd8(%rbp)
  800420d3c7:	0f b6 00             	movzbl (%rax),%eax
  800420d3ca:	84 c0                	test   %al,%al
  800420d3cc:	75 e7                	jne    800420d3b5 <_dwarf_lineno_init+0x406>
			;
		length++;
  800420d3ce:	48 83 45 e8 01       	addq   $0x1,-0x18(%rbp)
	/*
	 * Check how many strings in the include dir string array.
	 */
	length = 0;
	p = ds->ds_data + offset;
	while (*p != '\0') {
  800420d3d3:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800420d3da:	0f b6 00             	movzbl (%rax),%eax
  800420d3dd:	84 c0                	test   %al,%al
  800420d3df:	75 d3                	jne    800420d3b4 <_dwarf_lineno_init+0x405>
		while (*p++ != '\0')
			;
		length++;
	}
	li->li_inclen = length;
  800420d3e1:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d3e5:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420d3e9:	48 89 50 30          	mov    %rdx,0x30(%rax)

	/* Sanity check. */
	if (p - ds->ds_data > (int) ds->ds_size) {
  800420d3ed:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800420d3f4:	48 89 c2             	mov    %rax,%rdx
  800420d3f7:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d3fb:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420d3ff:	48 29 c2             	sub    %rax,%rdx
  800420d402:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d406:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420d40a:	48 98                	cltq   
  800420d40c:	48 39 c2             	cmp    %rax,%rdx
  800420d40f:	7e 0c                	jle    800420d41d <_dwarf_lineno_init+0x46e>
		ret = DW_DLE_DEBUG_LINE_LENGTH_BAD;
  800420d411:	c7 45 dc 0f 00 00 00 	movl   $0xf,-0x24(%rbp)
		DWARF_SET_ERROR(dbg, error, ret);
		goto fail_cleanup;
  800420d418:	e9 f9 00 00 00       	jmpq   800420d516 <_dwarf_lineno_init+0x567>
	}
	p++;
  800420d41d:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800420d424:	48 83 c0 01          	add    $0x1,%rax
  800420d428:	48 89 85 28 ff ff ff 	mov    %rax,-0xd8(%rbp)

	/*
	 * Process file list.
	 */
	while (*p != '\0') {
  800420d42f:	eb 3c                	jmp    800420d46d <_dwarf_lineno_init+0x4be>
		ret = _dwarf_lineno_add_file(li, &p, NULL, error, dbg);
  800420d431:	48 b8 d8 25 22 04 80 	movabs $0x80042225d8,%rax
  800420d438:	00 00 00 
  800420d43b:	48 8b 08             	mov    (%rax),%rcx
  800420d43e:	48 8b 95 f8 fe ff ff 	mov    -0x108(%rbp),%rdx
  800420d445:	48 8d b5 28 ff ff ff 	lea    -0xd8(%rbp),%rsi
  800420d44c:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d450:	49 89 c8             	mov    %rcx,%r8
  800420d453:	48 89 d1             	mov    %rdx,%rcx
  800420d456:	ba 00 00 00 00       	mov    $0x0,%edx
  800420d45b:	48 89 c7             	mov    %rax,%rdi
  800420d45e:	48 b8 0b cf 20 04 80 	movabs $0x800420cf0b,%rax
  800420d465:	00 00 00 
  800420d468:	ff d0                	callq  *%rax
  800420d46a:	89 45 dc             	mov    %eax,-0x24(%rbp)
	p++;

	/*
	 * Process file list.
	 */
	while (*p != '\0') {
  800420d46d:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800420d474:	0f b6 00             	movzbl (%rax),%eax
  800420d477:	84 c0                	test   %al,%al
  800420d479:	75 b6                	jne    800420d431 <_dwarf_lineno_init+0x482>
		ret = _dwarf_lineno_add_file(li, &p, NULL, error, dbg);
		//p++;
	}

	p++;
  800420d47b:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800420d482:	48 83 c0 01          	add    $0x1,%rax
  800420d486:	48 89 85 28 ff ff ff 	mov    %rax,-0xd8(%rbp)
	/* Sanity check. */
	if (p - ds->ds_data - hdroff != li->li_hdrlen) {
  800420d48d:	48 8b 85 28 ff ff ff 	mov    -0xd8(%rbp),%rax
  800420d494:	48 89 c2             	mov    %rax,%rdx
  800420d497:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d49b:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420d49f:	48 29 c2             	sub    %rax,%rdx
  800420d4a2:	48 89 d0             	mov    %rdx,%rax
  800420d4a5:	48 2b 45 b0          	sub    -0x50(%rbp),%rax
  800420d4a9:	48 89 c2             	mov    %rax,%rdx
  800420d4ac:	48 8b 45 c0          	mov    -0x40(%rbp),%rax
  800420d4b0:	48 8b 40 10          	mov    0x10(%rax),%rax
  800420d4b4:	48 39 c2             	cmp    %rax,%rdx
  800420d4b7:	74 09                	je     800420d4c2 <_dwarf_lineno_init+0x513>
		ret = DW_DLE_DEBUG_LINE_LENGTH_BAD;
  800420d4b9:	c7 45 dc 0f 00 00 00 	movl   $0xf,-0x24(%rbp)
		DWARF_SET_ERROR(dbg, error, ret);
		goto fail_cleanup;
  800420d4c0:	eb 54                	jmp    800420d516 <_dwarf_lineno_init+0x567>
	}

	/*
	 * Process line number program.
	 */
	ret = _dwarf_lineno_run_program(cu, li, p, ds->ds_data + endoff, pc,
  800420d4c2:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d4c6:	48 8b 50 08          	mov    0x8(%rax),%rdx
  800420d4ca:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420d4ce:	48 8d 0c 02          	lea    (%rdx,%rax,1),%rcx
  800420d4d2:	48 8b 95 28 ff ff ff 	mov    -0xd8(%rbp),%rdx
  800420d4d9:	4c 8b 85 f8 fe ff ff 	mov    -0x108(%rbp),%r8
  800420d4e0:	48 8b bd 00 ff ff ff 	mov    -0x100(%rbp),%rdi
  800420d4e7:	48 8b 75 c0          	mov    -0x40(%rbp),%rsi
  800420d4eb:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420d4ef:	4d 89 c1             	mov    %r8,%r9
  800420d4f2:	49 89 f8             	mov    %rdi,%r8
  800420d4f5:	48 89 c7             	mov    %rax,%rdi
  800420d4f8:	48 b8 53 c9 20 04 80 	movabs $0x800420c953,%rax
  800420d4ff:	00 00 00 
  800420d502:	ff d0                	callq  *%rax
  800420d504:	89 45 dc             	mov    %eax,-0x24(%rbp)
					error);
	if (ret != DW_DLE_NONE)
  800420d507:	83 7d dc 00          	cmpl   $0x0,-0x24(%rbp)
  800420d50b:	74 02                	je     800420d50f <_dwarf_lineno_init+0x560>
		goto fail_cleanup;
  800420d50d:	eb 07                	jmp    800420d516 <_dwarf_lineno_init+0x567>

	//cu->cu_lineinfo = li;

	return (DW_DLE_NONE);
  800420d50f:	b8 00 00 00 00       	mov    $0x0,%eax
  800420d514:	eb 03                	jmp    800420d519 <_dwarf_lineno_init+0x56a>
fail_cleanup:

	/*if (li->li_oplen)
	  free(li->li_oplen);*/

	return (ret);
  800420d516:	8b 45 dc             	mov    -0x24(%rbp),%eax
}
  800420d519:	48 81 c4 08 01 00 00 	add    $0x108,%rsp
  800420d520:	5b                   	pop    %rbx
  800420d521:	5d                   	pop    %rbp
  800420d522:	c3                   	retq   

000000800420d523 <dwarf_srclines>:

int
dwarf_srclines(Dwarf_Die *die, Dwarf_Line linebuf, Dwarf_Addr pc, Dwarf_Error *error)
{
  800420d523:	55                   	push   %rbp
  800420d524:	48 89 e5             	mov    %rsp,%rbp
  800420d527:	48 81 ec b0 00 00 00 	sub    $0xb0,%rsp
  800420d52e:	48 89 bd 68 ff ff ff 	mov    %rdi,-0x98(%rbp)
  800420d535:	48 89 b5 60 ff ff ff 	mov    %rsi,-0xa0(%rbp)
  800420d53c:	48 89 95 58 ff ff ff 	mov    %rdx,-0xa8(%rbp)
  800420d543:	48 89 8d 50 ff ff ff 	mov    %rcx,-0xb0(%rbp)
	_Dwarf_LineInfo li;
	Dwarf_Attribute *at;

	assert(die);
  800420d54a:	48 83 bd 68 ff ff ff 	cmpq   $0x0,-0x98(%rbp)
  800420d551:	00 
  800420d552:	75 35                	jne    800420d589 <dwarf_srclines+0x66>
  800420d554:	48 b9 9f ff 20 04 80 	movabs $0x800420ff9f,%rcx
  800420d55b:	00 00 00 
  800420d55e:	48 ba 67 ff 20 04 80 	movabs $0x800420ff67,%rdx
  800420d565:	00 00 00 
  800420d568:	be 9a 01 00 00       	mov    $0x19a,%esi
  800420d56d:	48 bf 7c ff 20 04 80 	movabs $0x800420ff7c,%rdi
  800420d574:	00 00 00 
  800420d577:	b8 00 00 00 00       	mov    $0x0,%eax
  800420d57c:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420d583:	00 00 00 
  800420d586:	41 ff d0             	callq  *%r8
	assert(linebuf);
  800420d589:	48 83 bd 60 ff ff ff 	cmpq   $0x0,-0xa0(%rbp)
  800420d590:	00 
  800420d591:	75 35                	jne    800420d5c8 <dwarf_srclines+0xa5>
  800420d593:	48 b9 a3 ff 20 04 80 	movabs $0x800420ffa3,%rcx
  800420d59a:	00 00 00 
  800420d59d:	48 ba 67 ff 20 04 80 	movabs $0x800420ff67,%rdx
  800420d5a4:	00 00 00 
  800420d5a7:	be 9b 01 00 00       	mov    $0x19b,%esi
  800420d5ac:	48 bf 7c ff 20 04 80 	movabs $0x800420ff7c,%rdi
  800420d5b3:	00 00 00 
  800420d5b6:	b8 00 00 00 00       	mov    $0x0,%eax
  800420d5bb:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420d5c2:	00 00 00 
  800420d5c5:	41 ff d0             	callq  *%r8

	memset(&li, 0, sizeof(_Dwarf_LineInfo));
  800420d5c8:	48 8d 85 70 ff ff ff 	lea    -0x90(%rbp),%rax
  800420d5cf:	ba 88 00 00 00       	mov    $0x88,%edx
  800420d5d4:	be 00 00 00 00       	mov    $0x0,%esi
  800420d5d9:	48 89 c7             	mov    %rax,%rdi
  800420d5dc:	48 b8 c7 7f 20 04 80 	movabs $0x8004207fc7,%rax
  800420d5e3:	00 00 00 
  800420d5e6:	ff d0                	callq  *%rax

	if ((at = _dwarf_attr_find(die, DW_AT_stmt_list)) == NULL) {
  800420d5e8:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420d5ef:	be 10 00 00 00       	mov    $0x10,%esi
  800420d5f4:	48 89 c7             	mov    %rax,%rdi
  800420d5f7:	48 b8 fc 9e 20 04 80 	movabs $0x8004209efc,%rax
  800420d5fe:	00 00 00 
  800420d601:	ff d0                	callq  *%rax
  800420d603:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420d607:	48 83 7d f8 00       	cmpq   $0x0,-0x8(%rbp)
  800420d60c:	75 0a                	jne    800420d618 <dwarf_srclines+0xf5>
		DWARF_SET_ERROR(dbg, error, DW_DLE_NO_ENTRY);
		return (DW_DLV_NO_ENTRY);
  800420d60e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  800420d613:	e9 84 00 00 00       	jmpq   800420d69c <dwarf_srclines+0x179>
	}

	if (_dwarf_lineno_init(die, at->u[0].u64, &li, pc, error) !=
  800420d618:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420d61c:	48 8b 70 28          	mov    0x28(%rax),%rsi
  800420d620:	48 8b bd 50 ff ff ff 	mov    -0xb0(%rbp),%rdi
  800420d627:	48 8b 8d 58 ff ff ff 	mov    -0xa8(%rbp),%rcx
  800420d62e:	48 8d 95 70 ff ff ff 	lea    -0x90(%rbp),%rdx
  800420d635:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420d63c:	49 89 f8             	mov    %rdi,%r8
  800420d63f:	48 89 c7             	mov    %rax,%rdi
  800420d642:	48 b8 af cf 20 04 80 	movabs $0x800420cfaf,%rax
  800420d649:	00 00 00 
  800420d64c:	ff d0                	callq  *%rax
  800420d64e:	85 c0                	test   %eax,%eax
  800420d650:	74 07                	je     800420d659 <dwarf_srclines+0x136>
	    DW_DLE_NONE)
	{
		return (DW_DLV_ERROR);
  800420d652:	b8 01 00 00 00       	mov    $0x1,%eax
  800420d657:	eb 43                	jmp    800420d69c <dwarf_srclines+0x179>
	}
	*linebuf = li.li_line;
  800420d659:	48 8b 85 60 ff ff ff 	mov    -0xa0(%rbp),%rax
  800420d660:	48 8b 55 b8          	mov    -0x48(%rbp),%rdx
  800420d664:	48 89 10             	mov    %rdx,(%rax)
  800420d667:	48 8b 55 c0          	mov    -0x40(%rbp),%rdx
  800420d66b:	48 89 50 08          	mov    %rdx,0x8(%rax)
  800420d66f:	48 8b 55 c8          	mov    -0x38(%rbp),%rdx
  800420d673:	48 89 50 10          	mov    %rdx,0x10(%rax)
  800420d677:	48 8b 55 d0          	mov    -0x30(%rbp),%rdx
  800420d67b:	48 89 50 18          	mov    %rdx,0x18(%rax)
  800420d67f:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420d683:	48 89 50 20          	mov    %rdx,0x20(%rax)
  800420d687:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420d68b:	48 89 50 28          	mov    %rdx,0x28(%rax)
  800420d68f:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420d693:	48 89 50 30          	mov    %rdx,0x30(%rax)

	return (DW_DLV_OK);
  800420d697:	b8 00 00 00 00       	mov    $0x0,%eax
}
  800420d69c:	c9                   	leaveq 
  800420d69d:	c3                   	retq   

000000800420d69e <_dwarf_find_section>:
uintptr_t
read_section_headers(uintptr_t, uintptr_t);

Dwarf_Section *
_dwarf_find_section(const char *name)
{
  800420d69e:	55                   	push   %rbp
  800420d69f:	48 89 e5             	mov    %rsp,%rbp
  800420d6a2:	48 83 ec 20          	sub    $0x20,%rsp
  800420d6a6:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
	Dwarf_Section *ret=NULL;
  800420d6aa:	48 c7 45 f8 00 00 00 	movq   $0x0,-0x8(%rbp)
  800420d6b1:	00 
	int i;

	for(i=0; i < NDEBUG_SECT; i++) {
  800420d6b2:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
  800420d6b9:	eb 57                	jmp    800420d712 <_dwarf_find_section+0x74>
		if(!strcmp(section_info[i].ds_name, name)) {
  800420d6bb:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d6c2:	00 00 00 
  800420d6c5:	8b 55 f4             	mov    -0xc(%rbp),%edx
  800420d6c8:	48 63 d2             	movslq %edx,%rdx
  800420d6cb:	48 c1 e2 05          	shl    $0x5,%rdx
  800420d6cf:	48 01 d0             	add    %rdx,%rax
  800420d6d2:	48 8b 00             	mov    (%rax),%rax
  800420d6d5:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420d6d9:	48 89 d6             	mov    %rdx,%rsi
  800420d6dc:	48 89 c7             	mov    %rax,%rdi
  800420d6df:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420d6e6:	00 00 00 
  800420d6e9:	ff d0                	callq  *%rax
  800420d6eb:	85 c0                	test   %eax,%eax
  800420d6ed:	75 1f                	jne    800420d70e <_dwarf_find_section+0x70>
			ret = (section_info + i);
  800420d6ef:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420d6f2:	48 98                	cltq   
  800420d6f4:	48 c1 e0 05          	shl    $0x5,%rax
  800420d6f8:	48 89 c2             	mov    %rax,%rdx
  800420d6fb:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d702:	00 00 00 
  800420d705:	48 01 d0             	add    %rdx,%rax
  800420d708:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
			break;
  800420d70c:	eb 0a                	jmp    800420d718 <_dwarf_find_section+0x7a>
_dwarf_find_section(const char *name)
{
	Dwarf_Section *ret=NULL;
	int i;

	for(i=0; i < NDEBUG_SECT; i++) {
  800420d70e:	83 45 f4 01          	addl   $0x1,-0xc(%rbp)
  800420d712:	83 7d f4 04          	cmpl   $0x4,-0xc(%rbp)
  800420d716:	7e a3                	jle    800420d6bb <_dwarf_find_section+0x1d>
			ret = (section_info + i);
			break;
		}
	}

	return ret;
  800420d718:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
}
  800420d71c:	c9                   	leaveq 
  800420d71d:	c3                   	retq   

000000800420d71e <find_debug_sections>:

void find_debug_sections(uintptr_t elf) 
{
  800420d71e:	55                   	push   %rbp
  800420d71f:	48 89 e5             	mov    %rsp,%rbp
  800420d722:	48 83 ec 40          	sub    $0x40,%rsp
  800420d726:	48 89 7d c8          	mov    %rdi,-0x38(%rbp)
	Elf *ehdr = (Elf *)elf;
  800420d72a:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420d72e:	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	uintptr_t debug_address = USTABDATA;
  800420d732:	48 c7 45 f8 00 00 20 	movq   $0x200000,-0x8(%rbp)
  800420d739:	00 
	Secthdr *sh = (Secthdr *)(((uint8_t *)ehdr + ehdr->e_shoff));
  800420d73a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420d73e:	48 8b 50 28          	mov    0x28(%rax),%rdx
  800420d742:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420d746:	48 01 d0             	add    %rdx,%rax
  800420d749:	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	Secthdr *shstr_tab = sh + ehdr->e_shstrndx;
  800420d74d:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420d751:	0f b7 40 3e          	movzwl 0x3e(%rax),%eax
  800420d755:	0f b7 c0             	movzwl %ax,%eax
  800420d758:	48 c1 e0 06          	shl    $0x6,%rax
  800420d75c:	48 89 c2             	mov    %rax,%rdx
  800420d75f:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d763:	48 01 d0             	add    %rdx,%rax
  800420d766:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	Secthdr* esh = sh + ehdr->e_shnum;
  800420d76a:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420d76e:	0f b7 40 3c          	movzwl 0x3c(%rax),%eax
  800420d772:	0f b7 c0             	movzwl %ax,%eax
  800420d775:	48 c1 e0 06          	shl    $0x6,%rax
  800420d779:	48 89 c2             	mov    %rax,%rdx
  800420d77c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d780:	48 01 d0             	add    %rdx,%rax
  800420d783:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	for(;sh < esh; sh++) {
  800420d787:	e9 4b 02 00 00       	jmpq   800420d9d7 <find_debug_sections+0x2b9>
		char* name = (char*)((uint8_t*)elf + shstr_tab->sh_offset) + sh->sh_name;
  800420d78c:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d790:	8b 00                	mov    (%rax),%eax
  800420d792:	89 c2                	mov    %eax,%edx
  800420d794:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420d798:	48 8b 48 18          	mov    0x18(%rax),%rcx
  800420d79c:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420d7a0:	48 01 c8             	add    %rcx,%rax
  800420d7a3:	48 01 d0             	add    %rdx,%rax
  800420d7a6:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
		if(!strcmp(name, ".debug_info")) {
  800420d7aa:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d7ae:	48 be ab ff 20 04 80 	movabs $0x800420ffab,%rsi
  800420d7b5:	00 00 00 
  800420d7b8:	48 89 c7             	mov    %rax,%rdi
  800420d7bb:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420d7c2:	00 00 00 
  800420d7c5:	ff d0                	callq  *%rax
  800420d7c7:	85 c0                	test   %eax,%eax
  800420d7c9:	75 4b                	jne    800420d816 <find_debug_sections+0xf8>
			section_info[DEBUG_INFO].ds_data = (uint8_t*)debug_address;
  800420d7cb:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d7cf:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d7d6:	00 00 00 
  800420d7d9:	48 89 50 08          	mov    %rdx,0x8(%rax)
			section_info[DEBUG_INFO].ds_addr = debug_address;
  800420d7dd:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d7e4:	00 00 00 
  800420d7e7:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d7eb:	48 89 50 10          	mov    %rdx,0x10(%rax)
			section_info[DEBUG_INFO].ds_size = sh->sh_size;
  800420d7ef:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d7f3:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420d7f7:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d7fe:	00 00 00 
  800420d801:	48 89 50 18          	mov    %rdx,0x18(%rax)
			debug_address += sh->sh_size;
  800420d805:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d809:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420d80d:	48 01 45 f8          	add    %rax,-0x8(%rbp)
  800420d811:	e9 bc 01 00 00       	jmpq   800420d9d2 <find_debug_sections+0x2b4>
		} else if(!strcmp(name, ".debug_abbrev")) {
  800420d816:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d81a:	48 be b7 ff 20 04 80 	movabs $0x800420ffb7,%rsi
  800420d821:	00 00 00 
  800420d824:	48 89 c7             	mov    %rax,%rdi
  800420d827:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420d82e:	00 00 00 
  800420d831:	ff d0                	callq  *%rax
  800420d833:	85 c0                	test   %eax,%eax
  800420d835:	75 4b                	jne    800420d882 <find_debug_sections+0x164>
			section_info[DEBUG_ABBREV].ds_data = (uint8_t*)debug_address;
  800420d837:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d83b:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d842:	00 00 00 
  800420d845:	48 89 50 28          	mov    %rdx,0x28(%rax)
			section_info[DEBUG_ABBREV].ds_addr = debug_address;
  800420d849:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d850:	00 00 00 
  800420d853:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d857:	48 89 50 30          	mov    %rdx,0x30(%rax)
			section_info[DEBUG_ABBREV].ds_size = sh->sh_size;
  800420d85b:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d85f:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420d863:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d86a:	00 00 00 
  800420d86d:	48 89 50 38          	mov    %rdx,0x38(%rax)
			debug_address += sh->sh_size;
  800420d871:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d875:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420d879:	48 01 45 f8          	add    %rax,-0x8(%rbp)
  800420d87d:	e9 50 01 00 00       	jmpq   800420d9d2 <find_debug_sections+0x2b4>
		} else if(!strcmp(name, ".debug_line")){
  800420d882:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d886:	48 be cf ff 20 04 80 	movabs $0x800420ffcf,%rsi
  800420d88d:	00 00 00 
  800420d890:	48 89 c7             	mov    %rax,%rdi
  800420d893:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420d89a:	00 00 00 
  800420d89d:	ff d0                	callq  *%rax
  800420d89f:	85 c0                	test   %eax,%eax
  800420d8a1:	75 4b                	jne    800420d8ee <find_debug_sections+0x1d0>
			section_info[DEBUG_LINE].ds_data = (uint8_t*)debug_address;
  800420d8a3:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d8a7:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d8ae:	00 00 00 
  800420d8b1:	48 89 50 68          	mov    %rdx,0x68(%rax)
			section_info[DEBUG_LINE].ds_addr = debug_address;
  800420d8b5:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d8bc:	00 00 00 
  800420d8bf:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d8c3:	48 89 50 70          	mov    %rdx,0x70(%rax)
			section_info[DEBUG_LINE].ds_size = sh->sh_size;
  800420d8c7:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d8cb:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420d8cf:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d8d6:	00 00 00 
  800420d8d9:	48 89 50 78          	mov    %rdx,0x78(%rax)
			debug_address += sh->sh_size;
  800420d8dd:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d8e1:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420d8e5:	48 01 45 f8          	add    %rax,-0x8(%rbp)
  800420d8e9:	e9 e4 00 00 00       	jmpq   800420d9d2 <find_debug_sections+0x2b4>
		} else if(!strcmp(name, ".eh_frame")){
  800420d8ee:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d8f2:	48 be c5 ff 20 04 80 	movabs $0x800420ffc5,%rsi
  800420d8f9:	00 00 00 
  800420d8fc:	48 89 c7             	mov    %rax,%rdi
  800420d8ff:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420d906:	00 00 00 
  800420d909:	ff d0                	callq  *%rax
  800420d90b:	85 c0                	test   %eax,%eax
  800420d90d:	75 53                	jne    800420d962 <find_debug_sections+0x244>
			section_info[DEBUG_FRAME].ds_data = (uint8_t*)sh->sh_addr;
  800420d90f:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d913:	48 8b 40 10          	mov    0x10(%rax),%rax
  800420d917:	48 89 c2             	mov    %rax,%rdx
  800420d91a:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d921:	00 00 00 
  800420d924:	48 89 50 48          	mov    %rdx,0x48(%rax)
			section_info[DEBUG_FRAME].ds_addr = sh->sh_addr;
  800420d928:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d92c:	48 8b 50 10          	mov    0x10(%rax),%rdx
  800420d930:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d937:	00 00 00 
  800420d93a:	48 89 50 50          	mov    %rdx,0x50(%rax)
			section_info[DEBUG_FRAME].ds_size = sh->sh_size;
  800420d93e:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d942:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420d946:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d94d:	00 00 00 
  800420d950:	48 89 50 58          	mov    %rdx,0x58(%rax)
			debug_address += sh->sh_size;
  800420d954:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d958:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420d95c:	48 01 45 f8          	add    %rax,-0x8(%rbp)
  800420d960:	eb 70                	jmp    800420d9d2 <find_debug_sections+0x2b4>
		} else if(!strcmp(name, ".debug_str")) {
  800420d962:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420d966:	48 be db ff 20 04 80 	movabs $0x800420ffdb,%rsi
  800420d96d:	00 00 00 
  800420d970:	48 89 c7             	mov    %rax,%rdi
  800420d973:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420d97a:	00 00 00 
  800420d97d:	ff d0                	callq  *%rax
  800420d97f:	85 c0                	test   %eax,%eax
  800420d981:	75 4f                	jne    800420d9d2 <find_debug_sections+0x2b4>
			section_info[DEBUG_STR].ds_data = (uint8_t*)debug_address;
  800420d983:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d987:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d98e:	00 00 00 
  800420d991:	48 89 90 88 00 00 00 	mov    %rdx,0x88(%rax)
			section_info[DEBUG_STR].ds_addr = debug_address;
  800420d998:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d99f:	00 00 00 
  800420d9a2:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420d9a6:	48 89 90 90 00 00 00 	mov    %rdx,0x90(%rax)
			section_info[DEBUG_STR].ds_size = sh->sh_size;
  800420d9ad:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d9b1:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420d9b5:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420d9bc:	00 00 00 
  800420d9bf:	48 89 90 98 00 00 00 	mov    %rdx,0x98(%rax)
			debug_address += sh->sh_size;
  800420d9c6:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d9ca:	48 8b 40 20          	mov    0x20(%rax),%rax
  800420d9ce:	48 01 45 f8          	add    %rax,-0x8(%rbp)
	Elf *ehdr = (Elf *)elf;
	uintptr_t debug_address = USTABDATA;
	Secthdr *sh = (Secthdr *)(((uint8_t *)ehdr + ehdr->e_shoff));
	Secthdr *shstr_tab = sh + ehdr->e_shstrndx;
	Secthdr* esh = sh + ehdr->e_shnum;
	for(;sh < esh; sh++) {
  800420d9d2:	48 83 45 f0 40       	addq   $0x40,-0x10(%rbp)
  800420d9d7:	48 8b 45 f0          	mov    -0x10(%rbp),%rax
  800420d9db:	48 3b 45 d8          	cmp    -0x28(%rbp),%rax
  800420d9df:	0f 82 a7 fd ff ff    	jb     800420d78c <find_debug_sections+0x6e>
			section_info[DEBUG_STR].ds_size = sh->sh_size;
			debug_address += sh->sh_size;
		}
	}

}
  800420d9e5:	c9                   	leaveq 
  800420d9e6:	c3                   	retq   

000000800420d9e7 <read_section_headers>:

uint64_t
read_section_headers(uintptr_t elfhdr, uintptr_t to_va)
{
  800420d9e7:	55                   	push   %rbp
  800420d9e8:	48 89 e5             	mov    %rsp,%rbp
  800420d9eb:	48 81 ec 60 01 00 00 	sub    $0x160,%rsp
  800420d9f2:	48 89 bd a8 fe ff ff 	mov    %rdi,-0x158(%rbp)
  800420d9f9:	48 89 b5 a0 fe ff ff 	mov    %rsi,-0x160(%rbp)
	Secthdr* secthdr_ptr[20] = {0};
  800420da00:	48 8d b5 c0 fe ff ff 	lea    -0x140(%rbp),%rsi
  800420da07:	b8 00 00 00 00       	mov    $0x0,%eax
  800420da0c:	ba 14 00 00 00       	mov    $0x14,%edx
  800420da11:	48 89 f7             	mov    %rsi,%rdi
  800420da14:	48 89 d1             	mov    %rdx,%rcx
  800420da17:	f3 48 ab             	rep stos %rax,%es:(%rdi)
	char* kvbase = ROUNDUP((char*)to_va, SECTSIZE);
  800420da1a:	48 c7 45 e8 00 02 00 	movq   $0x200,-0x18(%rbp)
  800420da21:	00 
  800420da22:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420da26:	48 8b 95 a0 fe ff ff 	mov    -0x160(%rbp),%rdx
  800420da2d:	48 01 d0             	add    %rdx,%rax
  800420da30:	48 83 e8 01          	sub    $0x1,%rax
  800420da34:	48 89 45 e0          	mov    %rax,-0x20(%rbp)
  800420da38:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420da3c:	ba 00 00 00 00       	mov    $0x0,%edx
  800420da41:	48 f7 75 e8          	divq   -0x18(%rbp)
  800420da45:	48 89 d0             	mov    %rdx,%rax
  800420da48:	48 8b 55 e0          	mov    -0x20(%rbp),%rdx
  800420da4c:	48 29 c2             	sub    %rax,%rdx
  800420da4f:	48 89 d0             	mov    %rdx,%rax
  800420da52:	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	uint64_t kvoffset = 0;
  800420da56:	48 c7 85 b8 fe ff ff 	movq   $0x0,-0x148(%rbp)
  800420da5d:	00 00 00 00 
	char *orig_secthdr = (char*)kvbase;
  800420da61:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420da65:	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	char * secthdr = NULL;
  800420da69:	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
  800420da70:	00 
	uint64_t offset;
	if(elfhdr == KELFHDR)
  800420da71:	48 b8 00 00 01 04 80 	movabs $0x8004010000,%rax
  800420da78:	00 00 00 
  800420da7b:	48 39 85 a8 fe ff ff 	cmp    %rax,-0x158(%rbp)
  800420da82:	75 11                	jne    800420da95 <read_section_headers+0xae>
		offset = ((Elf*)elfhdr)->e_shoff;
  800420da84:	48 8b 85 a8 fe ff ff 	mov    -0x158(%rbp),%rax
  800420da8b:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420da8f:	48 89 45 f8          	mov    %rax,-0x8(%rbp)
  800420da93:	eb 26                	jmp    800420dabb <read_section_headers+0xd4>
	else
		offset = ((Elf*)elfhdr)->e_shoff + (elfhdr - KERNBASE);
  800420da95:	48 8b 85 a8 fe ff ff 	mov    -0x158(%rbp),%rax
  800420da9c:	48 8b 50 28          	mov    0x28(%rax),%rdx
  800420daa0:	48 8b 85 a8 fe ff ff 	mov    -0x158(%rbp),%rax
  800420daa7:	48 01 c2             	add    %rax,%rdx
  800420daaa:	48 b8 00 00 00 fc 7f 	movabs $0xffffff7ffc000000,%rax
  800420dab1:	ff ff ff 
  800420dab4:	48 01 d0             	add    %rdx,%rax
  800420dab7:	48 89 45 f8          	mov    %rax,-0x8(%rbp)

	int numSectionHeaders = ((Elf*)elfhdr)->e_shnum;
  800420dabb:	48 8b 85 a8 fe ff ff 	mov    -0x158(%rbp),%rax
  800420dac2:	0f b7 40 3c          	movzwl 0x3c(%rax),%eax
  800420dac6:	0f b7 c0             	movzwl %ax,%eax
  800420dac9:	89 45 c4             	mov    %eax,-0x3c(%rbp)
	int sizeSections = ((Elf*)elfhdr)->e_shentsize;
  800420dacc:	48 8b 85 a8 fe ff ff 	mov    -0x158(%rbp),%rax
  800420dad3:	0f b7 40 3a          	movzwl 0x3a(%rax),%eax
  800420dad7:	0f b7 c0             	movzwl %ax,%eax
  800420dada:	89 45 c0             	mov    %eax,-0x40(%rbp)
	char *nametab;
	int i;
	uint64_t temp;
	char *name;

	Elf *ehdr = (Elf *)elfhdr;
  800420dadd:	48 8b 85 a8 fe ff ff 	mov    -0x158(%rbp),%rax
  800420dae4:	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	Secthdr *sec_name;  

	readseg((uint64_t)orig_secthdr , numSectionHeaders * sizeSections,
  800420dae8:	8b 45 c4             	mov    -0x3c(%rbp),%eax
  800420daeb:	0f af 45 c0          	imul   -0x40(%rbp),%eax
  800420daef:	48 63 f0             	movslq %eax,%rsi
  800420daf2:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420daf6:	48 8d 8d b8 fe ff ff 	lea    -0x148(%rbp),%rcx
  800420dafd:	48 8b 55 f8          	mov    -0x8(%rbp),%rdx
  800420db01:	48 89 c7             	mov    %rax,%rdi
  800420db04:	48 b8 26 e1 20 04 80 	movabs $0x800420e126,%rax
  800420db0b:	00 00 00 
  800420db0e:	ff d0                	callq  *%rax
		offset, &kvoffset);
	secthdr = (char*)orig_secthdr + (offset - ROUNDDOWN(offset, SECTSIZE));
  800420db10:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420db14:	48 89 45 b0          	mov    %rax,-0x50(%rbp)
  800420db18:	48 8b 45 b0          	mov    -0x50(%rbp),%rax
  800420db1c:	48 25 00 fe ff ff    	and    $0xfffffffffffffe00,%rax
  800420db22:	48 89 c2             	mov    %rax,%rdx
  800420db25:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420db29:	48 29 d0             	sub    %rdx,%rax
  800420db2c:	48 89 c2             	mov    %rax,%rdx
  800420db2f:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420db33:	48 01 d0             	add    %rdx,%rax
  800420db36:	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	for (i = 0; i < numSectionHeaders; i++)
  800420db3a:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
  800420db41:	eb 24                	jmp    800420db67 <read_section_headers+0x180>
	{
		secthdr_ptr[i] = (Secthdr*)(secthdr) + i;
  800420db43:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420db46:	48 98                	cltq   
  800420db48:	48 c1 e0 06          	shl    $0x6,%rax
  800420db4c:	48 89 c2             	mov    %rax,%rdx
  800420db4f:	48 8b 45 c8          	mov    -0x38(%rbp),%rax
  800420db53:	48 01 c2             	add    %rax,%rdx
  800420db56:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420db59:	48 98                	cltq   
  800420db5b:	48 89 94 c5 c0 fe ff 	mov    %rdx,-0x140(%rbp,%rax,8)
  800420db62:	ff 
	Secthdr *sec_name;  

	readseg((uint64_t)orig_secthdr , numSectionHeaders * sizeSections,
		offset, &kvoffset);
	secthdr = (char*)orig_secthdr + (offset - ROUNDDOWN(offset, SECTSIZE));
	for (i = 0; i < numSectionHeaders; i++)
  800420db63:	83 45 f4 01          	addl   $0x1,-0xc(%rbp)
  800420db67:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420db6a:	3b 45 c4             	cmp    -0x3c(%rbp),%eax
  800420db6d:	7c d4                	jl     800420db43 <read_section_headers+0x15c>
	{
		secthdr_ptr[i] = (Secthdr*)(secthdr) + i;
	}
	
	sec_name = secthdr_ptr[ehdr->e_shstrndx]; 
  800420db6f:	48 8b 45 b8          	mov    -0x48(%rbp),%rax
  800420db73:	0f b7 40 3e          	movzwl 0x3e(%rax),%eax
  800420db77:	0f b7 c0             	movzwl %ax,%eax
  800420db7a:	48 98                	cltq   
  800420db7c:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420db83:	ff 
  800420db84:	48 89 45 a8          	mov    %rax,-0x58(%rbp)
	temp = kvoffset;
  800420db88:	48 8b 85 b8 fe ff ff 	mov    -0x148(%rbp),%rax
  800420db8f:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
	readseg((uint64_t)((char *)kvbase + kvoffset), sec_name->sh_size,
  800420db93:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420db97:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420db9b:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420db9f:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420dba3:	48 8b 8d b8 fe ff ff 	mov    -0x148(%rbp),%rcx
  800420dbaa:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420dbae:	48 01 c8             	add    %rcx,%rax
  800420dbb1:	48 8d 8d b8 fe ff ff 	lea    -0x148(%rbp),%rcx
  800420dbb8:	48 89 c7             	mov    %rax,%rdi
  800420dbbb:	48 b8 26 e1 20 04 80 	movabs $0x800420e126,%rax
  800420dbc2:	00 00 00 
  800420dbc5:	ff d0                	callq  *%rax
		sec_name->sh_offset, &kvoffset);
	nametab = (char *)((char *)kvbase + temp) + OFFSET_CORRECT(sec_name->sh_offset);	
  800420dbc7:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420dbcb:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420dbcf:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420dbd3:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420dbd7:	48 89 45 98          	mov    %rax,-0x68(%rbp)
  800420dbdb:	48 8b 45 98          	mov    -0x68(%rbp),%rax
  800420dbdf:	48 25 00 fe ff ff    	and    $0xfffffffffffffe00,%rax
  800420dbe5:	48 29 c2             	sub    %rax,%rdx
  800420dbe8:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420dbec:	48 01 c2             	add    %rax,%rdx
  800420dbef:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420dbf3:	48 01 d0             	add    %rdx,%rax
  800420dbf6:	48 89 45 90          	mov    %rax,-0x70(%rbp)

	for (i = 0; i < numSectionHeaders; i++)
  800420dbfa:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%rbp)
  800420dc01:	e9 04 05 00 00       	jmpq   800420e10a <read_section_headers+0x723>
	{
		name = (char *)(nametab + secthdr_ptr[i]->sh_name);
  800420dc06:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dc09:	48 98                	cltq   
  800420dc0b:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dc12:	ff 
  800420dc13:	8b 00                	mov    (%rax),%eax
  800420dc15:	89 c2                	mov    %eax,%edx
  800420dc17:	48 8b 45 90          	mov    -0x70(%rbp),%rax
  800420dc1b:	48 01 d0             	add    %rdx,%rax
  800420dc1e:	48 89 45 88          	mov    %rax,-0x78(%rbp)
		assert(kvoffset % SECTSIZE == 0);
  800420dc22:	48 8b 85 b8 fe ff ff 	mov    -0x148(%rbp),%rax
  800420dc29:	25 ff 01 00 00       	and    $0x1ff,%eax
  800420dc2e:	48 85 c0             	test   %rax,%rax
  800420dc31:	74 35                	je     800420dc68 <read_section_headers+0x281>
  800420dc33:	48 b9 e6 ff 20 04 80 	movabs $0x800420ffe6,%rcx
  800420dc3a:	00 00 00 
  800420dc3d:	48 ba ff ff 20 04 80 	movabs $0x800420ffff,%rdx
  800420dc44:	00 00 00 
  800420dc47:	be 86 00 00 00       	mov    $0x86,%esi
  800420dc4c:	48 bf 14 00 21 04 80 	movabs $0x8004210014,%rdi
  800420dc53:	00 00 00 
  800420dc56:	b8 00 00 00 00       	mov    $0x0,%eax
  800420dc5b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420dc62:	00 00 00 
  800420dc65:	41 ff d0             	callq  *%r8
		temp = kvoffset;
  800420dc68:	48 8b 85 b8 fe ff ff 	mov    -0x148(%rbp),%rax
  800420dc6f:	48 89 45 a0          	mov    %rax,-0x60(%rbp)
#ifdef DWARF_DEBUG
		cprintf("SectName: %s\n", name);
#endif
		if(!strcmp(name, ".debug_info"))
  800420dc73:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  800420dc77:	48 be ab ff 20 04 80 	movabs $0x800420ffab,%rsi
  800420dc7e:	00 00 00 
  800420dc81:	48 89 c7             	mov    %rax,%rdi
  800420dc84:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420dc8b:	00 00 00 
  800420dc8e:	ff d0                	callq  *%rax
  800420dc90:	85 c0                	test   %eax,%eax
  800420dc92:	0f 85 d8 00 00 00    	jne    800420dd70 <read_section_headers+0x389>
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
				secthdr_ptr[i]->sh_offset, &kvoffset);	
  800420dc98:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dc9b:	48 98                	cltq   
  800420dc9d:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dca4:	ff 
#ifdef DWARF_DEBUG
		cprintf("SectName: %s\n", name);
#endif
		if(!strcmp(name, ".debug_info"))
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
  800420dca5:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420dca9:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dcac:	48 98                	cltq   
  800420dcae:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dcb5:	ff 
  800420dcb6:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420dcba:	48 8b 8d b8 fe ff ff 	mov    -0x148(%rbp),%rcx
  800420dcc1:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420dcc5:	48 01 c8             	add    %rcx,%rax
  800420dcc8:	48 8d 8d b8 fe ff ff 	lea    -0x148(%rbp),%rcx
  800420dccf:	48 89 c7             	mov    %rax,%rdi
  800420dcd2:	48 b8 26 e1 20 04 80 	movabs $0x800420e126,%rax
  800420dcd9:	00 00 00 
  800420dcdc:	ff d0                	callq  *%rax
				secthdr_ptr[i]->sh_offset, &kvoffset);	
			section_info[DEBUG_INFO].ds_data = (uint8_t *)((char *)kvbase + temp) + OFFSET_CORRECT(secthdr_ptr[i]->sh_offset);
  800420dcde:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dce1:	48 98                	cltq   
  800420dce3:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dcea:	ff 
  800420dceb:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420dcef:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dcf2:	48 98                	cltq   
  800420dcf4:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dcfb:	ff 
  800420dcfc:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420dd00:	48 89 45 80          	mov    %rax,-0x80(%rbp)
  800420dd04:	48 8b 45 80          	mov    -0x80(%rbp),%rax
  800420dd08:	48 25 00 fe ff ff    	and    $0xfffffffffffffe00,%rax
  800420dd0e:	48 29 c2             	sub    %rax,%rdx
  800420dd11:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420dd15:	48 01 c2             	add    %rax,%rdx
  800420dd18:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420dd1c:	48 01 c2             	add    %rax,%rdx
  800420dd1f:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dd26:	00 00 00 
  800420dd29:	48 89 50 08          	mov    %rdx,0x8(%rax)
			section_info[DEBUG_INFO].ds_addr = (uintptr_t)section_info[DEBUG_INFO].ds_data;
  800420dd2d:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dd34:	00 00 00 
  800420dd37:	48 8b 40 08          	mov    0x8(%rax),%rax
  800420dd3b:	48 89 c2             	mov    %rax,%rdx
  800420dd3e:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dd45:	00 00 00 
  800420dd48:	48 89 50 10          	mov    %rdx,0x10(%rax)
			section_info[DEBUG_INFO].ds_size = secthdr_ptr[i]->sh_size;
  800420dd4c:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dd4f:	48 98                	cltq   
  800420dd51:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dd58:	ff 
  800420dd59:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420dd5d:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dd64:	00 00 00 
  800420dd67:	48 89 50 18          	mov    %rdx,0x18(%rax)
  800420dd6b:	e9 96 03 00 00       	jmpq   800420e106 <read_section_headers+0x71f>
		}
		else if(!strcmp(name, ".debug_abbrev"))
  800420dd70:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  800420dd74:	48 be b7 ff 20 04 80 	movabs $0x800420ffb7,%rsi
  800420dd7b:	00 00 00 
  800420dd7e:	48 89 c7             	mov    %rax,%rdi
  800420dd81:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420dd88:	00 00 00 
  800420dd8b:	ff d0                	callq  *%rax
  800420dd8d:	85 c0                	test   %eax,%eax
  800420dd8f:	0f 85 de 00 00 00    	jne    800420de73 <read_section_headers+0x48c>
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
				secthdr_ptr[i]->sh_offset, &kvoffset);	
  800420dd95:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dd98:	48 98                	cltq   
  800420dd9a:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dda1:	ff 
			section_info[DEBUG_INFO].ds_addr = (uintptr_t)section_info[DEBUG_INFO].ds_data;
			section_info[DEBUG_INFO].ds_size = secthdr_ptr[i]->sh_size;
		}
		else if(!strcmp(name, ".debug_abbrev"))
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
  800420dda2:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420dda6:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dda9:	48 98                	cltq   
  800420ddab:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420ddb2:	ff 
  800420ddb3:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420ddb7:	48 8b 8d b8 fe ff ff 	mov    -0x148(%rbp),%rcx
  800420ddbe:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420ddc2:	48 01 c8             	add    %rcx,%rax
  800420ddc5:	48 8d 8d b8 fe ff ff 	lea    -0x148(%rbp),%rcx
  800420ddcc:	48 89 c7             	mov    %rax,%rdi
  800420ddcf:	48 b8 26 e1 20 04 80 	movabs $0x800420e126,%rax
  800420ddd6:	00 00 00 
  800420ddd9:	ff d0                	callq  *%rax
				secthdr_ptr[i]->sh_offset, &kvoffset);	
			section_info[DEBUG_ABBREV].ds_data = (uint8_t *)((char *)kvbase + temp) + OFFSET_CORRECT(secthdr_ptr[i]->sh_offset);
  800420dddb:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420ddde:	48 98                	cltq   
  800420dde0:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dde7:	ff 
  800420dde8:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420ddec:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420ddef:	48 98                	cltq   
  800420ddf1:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420ddf8:	ff 
  800420ddf9:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420ddfd:	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
  800420de04:	48 8b 85 78 ff ff ff 	mov    -0x88(%rbp),%rax
  800420de0b:	48 25 00 fe ff ff    	and    $0xfffffffffffffe00,%rax
  800420de11:	48 29 c2             	sub    %rax,%rdx
  800420de14:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420de18:	48 01 c2             	add    %rax,%rdx
  800420de1b:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420de1f:	48 01 c2             	add    %rax,%rdx
  800420de22:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420de29:	00 00 00 
  800420de2c:	48 89 50 28          	mov    %rdx,0x28(%rax)
			section_info[DEBUG_ABBREV].ds_addr = (uintptr_t)section_info[DEBUG_ABBREV].ds_data;
  800420de30:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420de37:	00 00 00 
  800420de3a:	48 8b 40 28          	mov    0x28(%rax),%rax
  800420de3e:	48 89 c2             	mov    %rax,%rdx
  800420de41:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420de48:	00 00 00 
  800420de4b:	48 89 50 30          	mov    %rdx,0x30(%rax)
			section_info[DEBUG_ABBREV].ds_size = secthdr_ptr[i]->sh_size;
  800420de4f:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420de52:	48 98                	cltq   
  800420de54:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420de5b:	ff 
  800420de5c:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420de60:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420de67:	00 00 00 
  800420de6a:	48 89 50 38          	mov    %rdx,0x38(%rax)
  800420de6e:	e9 93 02 00 00       	jmpq   800420e106 <read_section_headers+0x71f>
		}
		else if(!strcmp(name, ".debug_line"))
  800420de73:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  800420de77:	48 be cf ff 20 04 80 	movabs $0x800420ffcf,%rsi
  800420de7e:	00 00 00 
  800420de81:	48 89 c7             	mov    %rax,%rdi
  800420de84:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420de8b:	00 00 00 
  800420de8e:	ff d0                	callq  *%rax
  800420de90:	85 c0                	test   %eax,%eax
  800420de92:	0f 85 de 00 00 00    	jne    800420df76 <read_section_headers+0x58f>
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
				secthdr_ptr[i]->sh_offset, &kvoffset);	
  800420de98:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420de9b:	48 98                	cltq   
  800420de9d:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dea4:	ff 
			section_info[DEBUG_ABBREV].ds_addr = (uintptr_t)section_info[DEBUG_ABBREV].ds_data;
			section_info[DEBUG_ABBREV].ds_size = secthdr_ptr[i]->sh_size;
		}
		else if(!strcmp(name, ".debug_line"))
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
  800420dea5:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420dea9:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420deac:	48 98                	cltq   
  800420deae:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420deb5:	ff 
  800420deb6:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420deba:	48 8b 8d b8 fe ff ff 	mov    -0x148(%rbp),%rcx
  800420dec1:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420dec5:	48 01 c8             	add    %rcx,%rax
  800420dec8:	48 8d 8d b8 fe ff ff 	lea    -0x148(%rbp),%rcx
  800420decf:	48 89 c7             	mov    %rax,%rdi
  800420ded2:	48 b8 26 e1 20 04 80 	movabs $0x800420e126,%rax
  800420ded9:	00 00 00 
  800420dedc:	ff d0                	callq  *%rax
				secthdr_ptr[i]->sh_offset, &kvoffset);	
			section_info[DEBUG_LINE].ds_data = (uint8_t *)((char *)kvbase + temp) + OFFSET_CORRECT(secthdr_ptr[i]->sh_offset);
  800420dede:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dee1:	48 98                	cltq   
  800420dee3:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420deea:	ff 
  800420deeb:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420deef:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420def2:	48 98                	cltq   
  800420def4:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420defb:	ff 
  800420defc:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420df00:	48 89 85 70 ff ff ff 	mov    %rax,-0x90(%rbp)
  800420df07:	48 8b 85 70 ff ff ff 	mov    -0x90(%rbp),%rax
  800420df0e:	48 25 00 fe ff ff    	and    $0xfffffffffffffe00,%rax
  800420df14:	48 29 c2             	sub    %rax,%rdx
  800420df17:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420df1b:	48 01 c2             	add    %rax,%rdx
  800420df1e:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420df22:	48 01 c2             	add    %rax,%rdx
  800420df25:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420df2c:	00 00 00 
  800420df2f:	48 89 50 68          	mov    %rdx,0x68(%rax)
			section_info[DEBUG_LINE].ds_addr = (uintptr_t)section_info[DEBUG_LINE].ds_data;
  800420df33:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420df3a:	00 00 00 
  800420df3d:	48 8b 40 68          	mov    0x68(%rax),%rax
  800420df41:	48 89 c2             	mov    %rax,%rdx
  800420df44:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420df4b:	00 00 00 
  800420df4e:	48 89 50 70          	mov    %rdx,0x70(%rax)
			section_info[DEBUG_LINE].ds_size = secthdr_ptr[i]->sh_size;
  800420df52:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420df55:	48 98                	cltq   
  800420df57:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420df5e:	ff 
  800420df5f:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420df63:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420df6a:	00 00 00 
  800420df6d:	48 89 50 78          	mov    %rdx,0x78(%rax)
  800420df71:	e9 90 01 00 00       	jmpq   800420e106 <read_section_headers+0x71f>
		}
		else if(!strcmp(name, ".eh_frame"))
  800420df76:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  800420df7a:	48 be c5 ff 20 04 80 	movabs $0x800420ffc5,%rsi
  800420df81:	00 00 00 
  800420df84:	48 89 c7             	mov    %rax,%rdi
  800420df87:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420df8e:	00 00 00 
  800420df91:	ff d0                	callq  *%rax
  800420df93:	85 c0                	test   %eax,%eax
  800420df95:	75 65                	jne    800420dffc <read_section_headers+0x615>
		{
			section_info[DEBUG_FRAME].ds_data = (uint8_t *)secthdr_ptr[i]->sh_addr;
  800420df97:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420df9a:	48 98                	cltq   
  800420df9c:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dfa3:	ff 
  800420dfa4:	48 8b 40 10          	mov    0x10(%rax),%rax
  800420dfa8:	48 89 c2             	mov    %rax,%rdx
  800420dfab:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dfb2:	00 00 00 
  800420dfb5:	48 89 50 48          	mov    %rdx,0x48(%rax)
			section_info[DEBUG_FRAME].ds_addr = (uintptr_t)section_info[DEBUG_FRAME].ds_data;
  800420dfb9:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dfc0:	00 00 00 
  800420dfc3:	48 8b 40 48          	mov    0x48(%rax),%rax
  800420dfc7:	48 89 c2             	mov    %rax,%rdx
  800420dfca:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dfd1:	00 00 00 
  800420dfd4:	48 89 50 50          	mov    %rdx,0x50(%rax)
			section_info[DEBUG_FRAME].ds_size = secthdr_ptr[i]->sh_size;
  800420dfd8:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420dfdb:	48 98                	cltq   
  800420dfdd:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420dfe4:	ff 
  800420dfe5:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420dfe9:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420dff0:	00 00 00 
  800420dff3:	48 89 50 58          	mov    %rdx,0x58(%rax)
  800420dff7:	e9 0a 01 00 00       	jmpq   800420e106 <read_section_headers+0x71f>
		}
		else if(!strcmp(name, ".debug_str"))
  800420dffc:	48 8b 45 88          	mov    -0x78(%rbp),%rax
  800420e000:	48 be db ff 20 04 80 	movabs $0x800420ffdb,%rsi
  800420e007:	00 00 00 
  800420e00a:	48 89 c7             	mov    %rax,%rdi
  800420e00d:	48 b8 90 7e 20 04 80 	movabs $0x8004207e90,%rax
  800420e014:	00 00 00 
  800420e017:	ff d0                	callq  *%rax
  800420e019:	85 c0                	test   %eax,%eax
  800420e01b:	0f 85 e5 00 00 00    	jne    800420e106 <read_section_headers+0x71f>
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
				secthdr_ptr[i]->sh_offset, &kvoffset);	
  800420e021:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420e024:	48 98                	cltq   
  800420e026:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420e02d:	ff 
			section_info[DEBUG_FRAME].ds_addr = (uintptr_t)section_info[DEBUG_FRAME].ds_data;
			section_info[DEBUG_FRAME].ds_size = secthdr_ptr[i]->sh_size;
		}
		else if(!strcmp(name, ".debug_str"))
		{
			readseg((uint64_t)((char *)kvbase + kvoffset), secthdr_ptr[i]->sh_size, 
  800420e02e:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420e032:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420e035:	48 98                	cltq   
  800420e037:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420e03e:	ff 
  800420e03f:	48 8b 70 20          	mov    0x20(%rax),%rsi
  800420e043:	48 8b 8d b8 fe ff ff 	mov    -0x148(%rbp),%rcx
  800420e04a:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420e04e:	48 01 c8             	add    %rcx,%rax
  800420e051:	48 8d 8d b8 fe ff ff 	lea    -0x148(%rbp),%rcx
  800420e058:	48 89 c7             	mov    %rax,%rdi
  800420e05b:	48 b8 26 e1 20 04 80 	movabs $0x800420e126,%rax
  800420e062:	00 00 00 
  800420e065:	ff d0                	callq  *%rax
				secthdr_ptr[i]->sh_offset, &kvoffset);	
			section_info[DEBUG_STR].ds_data = (uint8_t *)((char *)kvbase + temp) + OFFSET_CORRECT(secthdr_ptr[i]->sh_offset);
  800420e067:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420e06a:	48 98                	cltq   
  800420e06c:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420e073:	ff 
  800420e074:	48 8b 50 18          	mov    0x18(%rax),%rdx
  800420e078:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420e07b:	48 98                	cltq   
  800420e07d:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420e084:	ff 
  800420e085:	48 8b 40 18          	mov    0x18(%rax),%rax
  800420e089:	48 89 85 68 ff ff ff 	mov    %rax,-0x98(%rbp)
  800420e090:	48 8b 85 68 ff ff ff 	mov    -0x98(%rbp),%rax
  800420e097:	48 25 00 fe ff ff    	and    $0xfffffffffffffe00,%rax
  800420e09d:	48 29 c2             	sub    %rax,%rdx
  800420e0a0:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420e0a4:	48 01 c2             	add    %rax,%rdx
  800420e0a7:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420e0ab:	48 01 c2             	add    %rax,%rdx
  800420e0ae:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420e0b5:	00 00 00 
  800420e0b8:	48 89 90 88 00 00 00 	mov    %rdx,0x88(%rax)
			section_info[DEBUG_STR].ds_addr = (uintptr_t)section_info[DEBUG_STR].ds_data;
  800420e0bf:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420e0c6:	00 00 00 
  800420e0c9:	48 8b 80 88 00 00 00 	mov    0x88(%rax),%rax
  800420e0d0:	48 89 c2             	mov    %rax,%rdx
  800420e0d3:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420e0da:	00 00 00 
  800420e0dd:	48 89 90 90 00 00 00 	mov    %rdx,0x90(%rax)
			section_info[DEBUG_STR].ds_size = secthdr_ptr[i]->sh_size;
  800420e0e4:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420e0e7:	48 98                	cltq   
  800420e0e9:	48 8b 84 c5 c0 fe ff 	mov    -0x140(%rbp,%rax,8),%rax
  800420e0f0:	ff 
  800420e0f1:	48 8b 50 20          	mov    0x20(%rax),%rdx
  800420e0f5:	48 b8 00 26 22 04 80 	movabs $0x8004222600,%rax
  800420e0fc:	00 00 00 
  800420e0ff:	48 89 90 98 00 00 00 	mov    %rdx,0x98(%rax)
	temp = kvoffset;
	readseg((uint64_t)((char *)kvbase + kvoffset), sec_name->sh_size,
		sec_name->sh_offset, &kvoffset);
	nametab = (char *)((char *)kvbase + temp) + OFFSET_CORRECT(sec_name->sh_offset);	

	for (i = 0; i < numSectionHeaders; i++)
  800420e106:	83 45 f4 01          	addl   $0x1,-0xc(%rbp)
  800420e10a:	8b 45 f4             	mov    -0xc(%rbp),%eax
  800420e10d:	3b 45 c4             	cmp    -0x3c(%rbp),%eax
  800420e110:	0f 8c f0 fa ff ff    	jl     800420dc06 <read_section_headers+0x21f>
			section_info[DEBUG_STR].ds_addr = (uintptr_t)section_info[DEBUG_STR].ds_data;
			section_info[DEBUG_STR].ds_size = secthdr_ptr[i]->sh_size;
		}
	}
	
	return ((uintptr_t)kvbase + kvoffset);
  800420e116:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420e11a:	48 8b 85 b8 fe ff ff 	mov    -0x148(%rbp),%rax
  800420e121:	48 01 d0             	add    %rdx,%rax
}
  800420e124:	c9                   	leaveq 
  800420e125:	c3                   	retq   

000000800420e126 <readseg>:

// Read 'count' bytes at 'offset' from kernel into physical address 'pa'.
// Might copy more than asked
void
readseg(uint64_t pa, uint64_t count, uint64_t offset, uint64_t* kvoffset)
{
  800420e126:	55                   	push   %rbp
  800420e127:	48 89 e5             	mov    %rsp,%rbp
  800420e12a:	48 83 ec 30          	sub    $0x30,%rsp
  800420e12e:	48 89 7d e8          	mov    %rdi,-0x18(%rbp)
  800420e132:	48 89 75 e0          	mov    %rsi,-0x20(%rbp)
  800420e136:	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
  800420e13a:	48 89 4d d0          	mov    %rcx,-0x30(%rbp)
	uint64_t end_pa;
	uint64_t orgoff = offset;
  800420e13e:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420e142:	48 89 45 f8          	mov    %rax,-0x8(%rbp)

	end_pa = pa + count;
  800420e146:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420e14a:	48 8b 55 e8          	mov    -0x18(%rbp),%rdx
  800420e14e:	48 01 d0             	add    %rdx,%rax
  800420e151:	48 89 45 f0          	mov    %rax,-0x10(%rbp)

	assert(pa % SECTSIZE == 0);	
  800420e155:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420e159:	25 ff 01 00 00       	and    $0x1ff,%eax
  800420e15e:	48 85 c0             	test   %rax,%rax
  800420e161:	74 35                	je     800420e198 <readseg+0x72>
  800420e163:	48 b9 22 00 21 04 80 	movabs $0x8004210022,%rcx
  800420e16a:	00 00 00 
  800420e16d:	48 ba ff ff 20 04 80 	movabs $0x800420ffff,%rdx
  800420e174:	00 00 00 
  800420e177:	be c0 00 00 00       	mov    $0xc0,%esi
  800420e17c:	48 bf 14 00 21 04 80 	movabs $0x8004210014,%rdi
  800420e183:	00 00 00 
  800420e186:	b8 00 00 00 00       	mov    $0x0,%eax
  800420e18b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420e192:	00 00 00 
  800420e195:	41 ff d0             	callq  *%r8
	// round down to sector boundary
	pa &= ~(SECTSIZE - 1);
  800420e198:	48 81 65 e8 00 fe ff 	andq   $0xfffffffffffffe00,-0x18(%rbp)
  800420e19f:	ff 

	// translate from bytes to sectors, and kernel starts at sector 1
	offset = (offset / SECTSIZE) + 1;
  800420e1a0:	48 8b 45 d8          	mov    -0x28(%rbp),%rax
  800420e1a4:	48 c1 e8 09          	shr    $0x9,%rax
  800420e1a8:	48 83 c0 01          	add    $0x1,%rax
  800420e1ac:	48 89 45 d8          	mov    %rax,-0x28(%rbp)

	// If this is too slow, we could read lots of sectors at a time.
	// We'd write more to memory than asked, but it doesn't matter --
	// we load in increasing order.
	while (pa < end_pa) {
  800420e1b0:	eb 3c                	jmp    800420e1ee <readseg+0xc8>
		readsect((uint8_t*) pa, offset);
  800420e1b2:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420e1b6:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420e1ba:	48 89 d6             	mov    %rdx,%rsi
  800420e1bd:	48 89 c7             	mov    %rax,%rdi
  800420e1c0:	48 b8 b6 e2 20 04 80 	movabs $0x800420e2b6,%rax
  800420e1c7:	00 00 00 
  800420e1ca:	ff d0                	callq  *%rax
		pa += SECTSIZE;
  800420e1cc:	48 81 45 e8 00 02 00 	addq   $0x200,-0x18(%rbp)
  800420e1d3:	00 
		*kvoffset += SECTSIZE;
  800420e1d4:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420e1d8:	48 8b 00             	mov    (%rax),%rax
  800420e1db:	48 8d 90 00 02 00 00 	lea    0x200(%rax),%rdx
  800420e1e2:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420e1e6:	48 89 10             	mov    %rdx,(%rax)
		offset++;
  800420e1e9:	48 83 45 d8 01       	addq   $0x1,-0x28(%rbp)
	offset = (offset / SECTSIZE) + 1;

	// If this is too slow, we could read lots of sectors at a time.
	// We'd write more to memory than asked, but it doesn't matter --
	// we load in increasing order.
	while (pa < end_pa) {
  800420e1ee:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420e1f2:	48 3b 45 f0          	cmp    -0x10(%rbp),%rax
  800420e1f6:	72 ba                	jb     800420e1b2 <readseg+0x8c>
		pa += SECTSIZE;
		*kvoffset += SECTSIZE;
		offset++;
	}

	if(((orgoff % SECTSIZE) + count) > SECTSIZE)
  800420e1f8:	48 8b 45 f8          	mov    -0x8(%rbp),%rax
  800420e1fc:	25 ff 01 00 00       	and    $0x1ff,%eax
  800420e201:	48 89 c2             	mov    %rax,%rdx
  800420e204:	48 8b 45 e0          	mov    -0x20(%rbp),%rax
  800420e208:	48 01 d0             	add    %rdx,%rax
  800420e20b:	48 3d 00 02 00 00    	cmp    $0x200,%rax
  800420e211:	76 2f                	jbe    800420e242 <readseg+0x11c>
	{
		readsect((uint8_t*) pa, offset);
  800420e213:	48 8b 45 e8          	mov    -0x18(%rbp),%rax
  800420e217:	48 8b 55 d8          	mov    -0x28(%rbp),%rdx
  800420e21b:	48 89 d6             	mov    %rdx,%rsi
  800420e21e:	48 89 c7             	mov    %rax,%rdi
  800420e221:	48 b8 b6 e2 20 04 80 	movabs $0x800420e2b6,%rax
  800420e228:	00 00 00 
  800420e22b:	ff d0                	callq  *%rax
		*kvoffset += SECTSIZE;
  800420e22d:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420e231:	48 8b 00             	mov    (%rax),%rax
  800420e234:	48 8d 90 00 02 00 00 	lea    0x200(%rax),%rdx
  800420e23b:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420e23f:	48 89 10             	mov    %rdx,(%rax)
	}
	assert(*kvoffset % SECTSIZE == 0);
  800420e242:	48 8b 45 d0          	mov    -0x30(%rbp),%rax
  800420e246:	48 8b 00             	mov    (%rax),%rax
  800420e249:	25 ff 01 00 00       	and    $0x1ff,%eax
  800420e24e:	48 85 c0             	test   %rax,%rax
  800420e251:	74 35                	je     800420e288 <readseg+0x162>
  800420e253:	48 b9 35 00 21 04 80 	movabs $0x8004210035,%rcx
  800420e25a:	00 00 00 
  800420e25d:	48 ba ff ff 20 04 80 	movabs $0x800420ffff,%rdx
  800420e264:	00 00 00 
  800420e267:	be d6 00 00 00       	mov    $0xd6,%esi
  800420e26c:	48 bf 14 00 21 04 80 	movabs $0x8004210014,%rdi
  800420e273:	00 00 00 
  800420e276:	b8 00 00 00 00       	mov    $0x0,%eax
  800420e27b:	49 b8 14 01 20 04 80 	movabs $0x8004200114,%r8
  800420e282:	00 00 00 
  800420e285:	41 ff d0             	callq  *%r8
}
  800420e288:	c9                   	leaveq 
  800420e289:	c3                   	retq   

000000800420e28a <waitdisk>:

void
waitdisk(void)
{
  800420e28a:	55                   	push   %rbp
  800420e28b:	48 89 e5             	mov    %rsp,%rbp
  800420e28e:	48 83 ec 10          	sub    $0x10,%rsp
	// wait for disk reaady
	while ((inb(0x1F7) & 0xC0) != 0x40)
  800420e292:	90                   	nop
  800420e293:	c7 45 fc f7 01 00 00 	movl   $0x1f7,-0x4(%rbp)

static __inline uint8_t
inb(int port)
{
	uint8_t data;
	__asm __volatile("inb %w1,%0" : "=a" (data) : "d" (port));
  800420e29a:	8b 45 fc             	mov    -0x4(%rbp),%eax
  800420e29d:	89 c2                	mov    %eax,%edx
  800420e29f:	ec                   	in     (%dx),%al
  800420e2a0:	88 45 fb             	mov    %al,-0x5(%rbp)
	return data;
  800420e2a3:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  800420e2a7:	0f b6 c0             	movzbl %al,%eax
  800420e2aa:	25 c0 00 00 00       	and    $0xc0,%eax
  800420e2af:	83 f8 40             	cmp    $0x40,%eax
  800420e2b2:	75 df                	jne    800420e293 <waitdisk+0x9>
		/* do nothing */;
}
  800420e2b4:	c9                   	leaveq 
  800420e2b5:	c3                   	retq   

000000800420e2b6 <readsect>:

void
readsect(void *dst, uint64_t offset)
{
  800420e2b6:	55                   	push   %rbp
  800420e2b7:	48 89 e5             	mov    %rsp,%rbp
  800420e2ba:	48 83 ec 60          	sub    $0x60,%rsp
  800420e2be:	48 89 7d a8          	mov    %rdi,-0x58(%rbp)
  800420e2c2:	48 89 75 a0          	mov    %rsi,-0x60(%rbp)
	// wait for disk to be ready
	waitdisk();
  800420e2c6:	48 b8 8a e2 20 04 80 	movabs $0x800420e28a,%rax
  800420e2cd:	00 00 00 
  800420e2d0:	ff d0                	callq  *%rax
  800420e2d2:	c7 45 fc f2 01 00 00 	movl   $0x1f2,-0x4(%rbp)
  800420e2d9:	c6 45 fb 01          	movb   $0x1,-0x5(%rbp)
}

static __inline void
outb(int port, uint8_t data)
{
	__asm __volatile("outb %0,%w1" : : "a" (data), "d" (port));
  800420e2dd:	0f b6 45 fb          	movzbl -0x5(%rbp),%eax
  800420e2e1:	8b 55 fc             	mov    -0x4(%rbp),%edx
  800420e2e4:	ee                   	out    %al,(%dx)

	outb(0x1F2, 1);		// count = 1
	outb(0x1F3, offset);
  800420e2e5:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420e2e9:	0f b6 c0             	movzbl %al,%eax
  800420e2ec:	c7 45 f4 f3 01 00 00 	movl   $0x1f3,-0xc(%rbp)
  800420e2f3:	88 45 f3             	mov    %al,-0xd(%rbp)
  800420e2f6:	0f b6 45 f3          	movzbl -0xd(%rbp),%eax
  800420e2fa:	8b 55 f4             	mov    -0xc(%rbp),%edx
  800420e2fd:	ee                   	out    %al,(%dx)
	outb(0x1F4, offset >> 8);
  800420e2fe:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420e302:	48 c1 e8 08          	shr    $0x8,%rax
  800420e306:	0f b6 c0             	movzbl %al,%eax
  800420e309:	c7 45 ec f4 01 00 00 	movl   $0x1f4,-0x14(%rbp)
  800420e310:	88 45 eb             	mov    %al,-0x15(%rbp)
  800420e313:	0f b6 45 eb          	movzbl -0x15(%rbp),%eax
  800420e317:	8b 55 ec             	mov    -0x14(%rbp),%edx
  800420e31a:	ee                   	out    %al,(%dx)
	outb(0x1F5, offset >> 16);
  800420e31b:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420e31f:	48 c1 e8 10          	shr    $0x10,%rax
  800420e323:	0f b6 c0             	movzbl %al,%eax
  800420e326:	c7 45 e4 f5 01 00 00 	movl   $0x1f5,-0x1c(%rbp)
  800420e32d:	88 45 e3             	mov    %al,-0x1d(%rbp)
  800420e330:	0f b6 45 e3          	movzbl -0x1d(%rbp),%eax
  800420e334:	8b 55 e4             	mov    -0x1c(%rbp),%edx
  800420e337:	ee                   	out    %al,(%dx)
	outb(0x1F6, (offset >> 24) | 0xE0);
  800420e338:	48 8b 45 a0          	mov    -0x60(%rbp),%rax
  800420e33c:	48 c1 e8 18          	shr    $0x18,%rax
  800420e340:	83 c8 e0             	or     $0xffffffe0,%eax
  800420e343:	0f b6 c0             	movzbl %al,%eax
  800420e346:	c7 45 dc f6 01 00 00 	movl   $0x1f6,-0x24(%rbp)
  800420e34d:	88 45 db             	mov    %al,-0x25(%rbp)
  800420e350:	0f b6 45 db          	movzbl -0x25(%rbp),%eax
  800420e354:	8b 55 dc             	mov    -0x24(%rbp),%edx
  800420e357:	ee                   	out    %al,(%dx)
  800420e358:	c7 45 d4 f7 01 00 00 	movl   $0x1f7,-0x2c(%rbp)
  800420e35f:	c6 45 d3 20          	movb   $0x20,-0x2d(%rbp)
  800420e363:	0f b6 45 d3          	movzbl -0x2d(%rbp),%eax
  800420e367:	8b 55 d4             	mov    -0x2c(%rbp),%edx
  800420e36a:	ee                   	out    %al,(%dx)
	outb(0x1F7, 0x20);	// cmd 0x20 - read sectors

	// wait for disk to be ready
	waitdisk();
  800420e36b:	48 b8 8a e2 20 04 80 	movabs $0x800420e28a,%rax
  800420e372:	00 00 00 
  800420e375:	ff d0                	callq  *%rax
  800420e377:	c7 45 cc f0 01 00 00 	movl   $0x1f0,-0x34(%rbp)
  800420e37e:	48 8b 45 a8          	mov    -0x58(%rbp),%rax
  800420e382:	48 89 45 c0          	mov    %rax,-0x40(%rbp)
  800420e386:	c7 45 bc 80 00 00 00 	movl   $0x80,-0x44(%rbp)
}

static __inline void
insl(int port, void *addr, int cnt)
{
	__asm __volatile("cld\n\trepne\n\tinsl"			:
  800420e38d:	8b 55 cc             	mov    -0x34(%rbp),%edx
  800420e390:	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
  800420e394:	8b 45 bc             	mov    -0x44(%rbp),%eax
  800420e397:	48 89 ce             	mov    %rcx,%rsi
  800420e39a:	48 89 f7             	mov    %rsi,%rdi
  800420e39d:	89 c1                	mov    %eax,%ecx
  800420e39f:	fc                   	cld    
  800420e3a0:	f2 6d                	repnz insl (%dx),%es:(%rdi)
  800420e3a2:	89 c8                	mov    %ecx,%eax
  800420e3a4:	48 89 fe             	mov    %rdi,%rsi
  800420e3a7:	48 89 75 c0          	mov    %rsi,-0x40(%rbp)
  800420e3ab:	89 45 bc             	mov    %eax,-0x44(%rbp)

	// read a sector
	insl(0x1F0, dst, SECTSIZE/4);
}
  800420e3ae:	c9                   	leaveq 
  800420e3af:	c3                   	retq   
