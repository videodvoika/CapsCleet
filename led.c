#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hidsystem/IOHIDEventSystemClient.h>
#include <IOKit/hidsystem/IOHIDServiceClient.h>
#include <IOKit/hid/IOHIDUsageTables.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
extern IOHIDEventSystemClientRef IOHIDEventSystemClientCreateWithType(CFAllocatorRef, uint32_t, CFDictionaryRef) __attribute__((weak_import));
static volatile sig_atomic_t stopped;
static void stop(int s){(void)s; stopped=1;}
static IOHIDEventSystemClientRef client;
static IOHIDServiceClientRef keyboard;
static int set(CFStringRef v){return IOHIDServiceClientSetProperty(keyboard,CFSTR("HIDCapsLockLED"),v);}
// Only inspect the logical modifier flag; never synthesize events or change it.
static int caps_active(void){
  CFTypeRef state=IOHIDServiceClientCopyProperty(keyboard,CFSTR("HIDCapsLockState"));
  if(!state)return -1;
  int result=-1;
  if(CFGetTypeID(state)==CFBooleanGetTypeID())result=CFBooleanGetValue(state)?1:0;
  CFRelease(state);return result;
}
static int write_ack(char c){return fputc(c,stdout)!=EOF && fflush(stdout)==0;}
static char effective_mode(int caps,char requested){
  // If state is unknown, relinquish the LED rather than alter the modifier.
  if(caps<0)return 'P';
  // Preserve the steady native LED state between beats; invert each pulse
  // when Caps Lock is on. The logical modifier is only read, never set.
  return caps==1 ? (requested=='1'?'0':'1') : requested;
}
static void print_status(void){
  const char *keys[]={"HIDCapsLockLED","HIDCapsLockLEDOn","HIDCapsLockState"};
  for(int n=0;n<3;n++){CFStringRef key=CFStringCreateWithCString(NULL,keys[n],kCFStringEncodingUTF8);CFTypeRef v=IOHIDServiceClientCopyProperty(keyboard,key);if(v){CFStringRef str=CFCopyDescription(v);char out[200];if(CFStringGetCString(str,out,sizeof out,kCFStringEncodingUTF8))printf("%s=%s ",keys[n],out);CFRelease(str);CFRelease(v);}CFRelease(key);}puts(""); fflush(stdout);
}
int main(int argc,char **argv){
  if(argc==2&&!strcmp(argv[1],"--self-test")){
    for(int caps=-1;caps<=1;caps++){
      char idle=effective_mode(caps,'0'),pulse=effective_mode(caps,'1');
      if(caps<0){if(idle!='P'||pulse!='P')return 1;}
      else if(caps==0){if(idle!='0'||pulse!='1')return 1;}
      else{if(idle!='1'||pulse!='0')return 1;}
      if(effective_mode(caps,'0')!=idle)return 1;
    }
    if(effective_mode(0,'0')==effective_mode(1,'0')||effective_mode(0,'1')==effective_mode(1,'1'))return 1;
    puts("PASS: both Caps Lock states, inverse pulse, idle baseline, state transitions, unknown-state fallback");return 0;
  }
  if(argc!=2){fputs("usage: caps-led status|test|stream|restore\n",stderr);return 64;}
  if(!IOHIDEventSystemClientCreateWithType)return 2;
  client=IOHIDEventSystemClientCreateWithType(NULL,2,NULL);if(!client)return 2;
  CFArrayRef services=IOHIDEventSystemClientCopyServices(client);if(!services)return 2;
  for(CFIndex i=0;i<CFArrayGetCount(services);i++){
    IOHIDServiceClientRef s=(IOHIDServiceClientRef)CFArrayGetValueAtIndex(services,i);
    if(!IOHIDServiceClientConformsTo(s,kHIDPage_GenericDesktop,kHIDUsage_GD_Keyboard))continue;
    CFTypeRef builtin=IOHIDServiceClientCopyProperty(s,CFSTR("Built-In"));
    int value=0; int yes=builtin&&((CFGetTypeID(builtin)==CFBooleanGetTypeID()&&CFBooleanGetValue(builtin))||(CFGetTypeID(builtin)==CFNumberGetTypeID()&&CFNumberGetValue(builtin,kCFNumberIntType,&value)&&value!=0));
    if(builtin)CFRelease(builtin);if(!yes)continue;
    CFTypeRef mode=IOHIDServiceClientCopyProperty(s,CFSTR("HIDCapsLockLED"));if(mode){CFRelease(mode);keyboard=(IOHIDServiceClientRef)CFRetain(s);break;}
  }
  CFRelease(services);if(!keyboard){fputs("No supported internal LED\n",stderr);return 2;}
  signal(SIGTERM,stop);signal(SIGINT,stop);signal(SIGHUP,stop);signal(SIGPIPE,SIG_IGN);
  int ok=1;
  if(!strcmp(argv[1],"status")){print_status();}
  else if(!strcmp(argv[1],"restore")){ok=set(CFSTR("Auto"));print_status();}
  else if(!strcmp(argv[1],"test")){for(int n=0;n<3&&!stopped;n++){ok &= set(CFSTR("On"));print_status();usleep(180000);ok &= set(CFSTR("Off"));print_status();usleep(350000);}ok &= set(CFSTR("Auto"));print_status();}
  else if(!strcmp(argv[1],"stream")){
    char line[16],previous=0;
    while(!stopped&&fgets(line,sizeof line,stdin)){
      if(line[0]!='0'&&line[0]!='1')break;
      char mode=effective_mode(caps_active(),line[0]);
      if(mode!=previous){
        if(!set(mode=='P'?CFSTR("Auto"):(mode=='1'?CFSTR("On"):CFSTR("Off")))){ok=0;break;}
        if(!write_ack(mode)){ok=0;break;}
        previous=mode;
      }
    }
    ok &= set(CFSTR("Auto"));
  }
  else ok=0;
  CFRelease(keyboard);CFRelease(client);return ok?0:3;
}
