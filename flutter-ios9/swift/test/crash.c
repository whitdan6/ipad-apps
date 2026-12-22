#define _XOPEN_SOURCE 700
#define _DARWIN_C_SOURCE
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <dlfcn.h>
#include <execinfo.h>
#include <sys/ucontext.h>
static void who(const char *n, unsigned a){ Dl_info i; if(dladdr((void*)a,&i)) printf("%s %08x %s+0x%x (%s)\n",n,a,i.dli_sname?i.dli_sname:"?",a-(unsigned)i.dli_saddr,i.dli_fname); else printf("%s %08x\n",n,a); }
static void h(int s, siginfo_t *si, void *u){ struct __darwin_arm_thread_state *r=&((ucontext_t*)u)->uc_mcontext->__ss;
 printf("signal %d addr %p thumb=%d\n",s,si->si_addr,(r->__cpsr>>5)&1); who("pc",r->__pc); who("lr",r->__lr);
 for(int i=0;i<13;i++) printf("r%d=%08x ",i,r->__r[i]); puts("");
 unsigned fp=r->__r[7]; for(int i=0;i<14&&fp>0x1000&&!(fp&3);i++){ unsigned *f=(unsigned*)fp; who("  bt",f[1]); if(f[0]<=fp)break; fp=f[0]; }
 fflush(stdout); _exit(99); }
__attribute__((constructor)) static void init(void){ setvbuf(stdout,0,_IONBF,0); struct sigaction a={0}; a.sa_sigaction=h; a.sa_flags=SA_SIGINFO; sigaction(SIGSEGV,&a,0); sigaction(SIGBUS,&a,0); sigaction(SIGILL,&a,0); sigaction(SIGTRAP,&a,0); sigaction(SIGABRT,&a,0); puts("constructor ok"); }
