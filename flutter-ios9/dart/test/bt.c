#include <unistd.h>
#include <execinfo.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
static void h(int s){ void*b[40]; int n=backtrace(b,40); fprintf(stderr,"SIG %d slide %lx\n",s,(long)_dyld_get_image_vmaddr_slide(0)); for(int i=0;i<n;i++){Dl_info d={0}; dladdr(b[i],&d); fprintf(stderr," %p %s %s\n",b[i],d.dli_fname?d.dli_fname:"?",d.dli_sname?d.dli_sname:"?");} _exit(99);}
__attribute__((constructor)) static void c(void){ signal(SIGABRT,h); signal(SIGSEGV,h); signal(SIGBUS,h); }
