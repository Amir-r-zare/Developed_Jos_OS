//
// Lab1 - ex1
// Simple inline assembly example
// 
// Zare-401131008
// Hosseini - 401131008 
//

#include <stdio.h>

int
main(int argc, char **argv)
{
  int x = 1;
  printf("Hello x = %d\n", x);
  
  //
  // Put in-line assembly here to increment
  // the value of x by 1 using in-line assembly
  //
	asm ("add $1, %[DEST]"
    		 : [DEST] "=r" (x)
     		 : "[DEST]" (x));

  printf("Hello x = %d after increment\n", x);

  if(x == 2){
    printf("OK\n");
  }
  else{
    printf("ERROR\n");
  }
}
