#import <UIKit/UIKit.h>
#include <mach/mach.h>
#include <sys/mman.h>
#include <stdlib.h>
static NSString *probe(void){
 NSMutableString *s=[NSMutableString string];
 const uint64_t LO=0x100000000ULL,HI=0x11a600000ULL; uint64_t occ=0,res=0; int fails=0; vm_address_t a=LO;
 while(a<HI){
  vm_address_t r=a; vm_size_t sz=0; vm_region_basic_info_data_64_t inf; mach_msg_type_number_t c=VM_REGION_BASIC_INFO_COUNT_64; mach_port_t o;
  kern_return_t kr=vm_region_64(mach_task_self(),&r,&sz,VM_REGION_BASIC_INFO_64,(vm_region_info_t)&inf,&c,&o);
  vm_address_t ge=(kr==0&&r<HI)?r:HI;
  if(ge>a){vm_address_t g=a;if(vm_allocate(mach_task_self(),&g,ge-a,VM_FLAGS_FIXED)==0){vm_protect(mach_task_self(),g,ge-a,0,VM_PROT_NONE);res+=ge-a;}else fails++;}
  if(kr!=0||r>=HI)break;
  vm_address_t re=r+sz;if(re>HI)re=HI;occ+=re-(r>a?r:a);a=r+sz;}
 int ov=0; void *pp[3000]; int n=0;
 for(int i=0;i<3000;i++){void*p=mmap(NULL,16384,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANON,-1,0);pp[n++]=p;uint64_t x=(uint64_t)p;if(x<HI&&x+16384>LO)ov++;}
 for(int i=0;i<n;i++)munmap(pp[i],16384);
 for(int i=0;i<3000;i++){size_t z=(size_t)1<<(i%25);void*p=malloc(z);uint64_t x=(uint64_t)p;if(x<HI&&x+z>LO)ov++;free(p);}
 void*ar=mmap(NULL,0x1a600000ULL,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANON,-1,0);
 [s appendFormat:@"occupied=0x%llx reserved=0x%llx resfail=%d\noverlaps(mmap+malloc)=%d\narena=%p\n",occ,res,fails,ov,ar];
 NSLog(@"PROBE %@",s);return s;}
@interface SD : UIResponder <UIWindowSceneDelegate>
@property (strong) UIWindow *window;
@end
@implementation SD
- (void)scene:(UIScene*)scene willConnectToSession:(UISceneSession*)ss options:(UISceneConnectionOptions*)o {
 NSString *t=probe();
 self.window=[[UIWindow alloc] initWithWindowScene:(UIWindowScene*)scene];
 UIViewController *vc=[UIViewController new];vc.view.backgroundColor=UIColor.blackColor;
 UILabel *l=[[UILabel alloc] initWithFrame:CGRectInset(vc.view.bounds,12,60)];l.numberOfLines=0;l.textColor=UIColor.greenColor;l.font=[UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];l.text=t;[vc.view addSubview:l];
 self.window.rootViewController=vc;[self.window makeKeyAndVisible];}
@end
@interface AD : UIResponder <UIApplicationDelegate>
@end
@implementation AD
- (UISceneConfiguration*)application:(UIApplication*)a configurationForConnectingSceneSession:(UISceneSession*)ss options:(UISceneConnectionOptions*)o {
 UISceneConfiguration *c=[[UISceneConfiguration alloc] initWithName:@"Default" sessionRole:ss.role];
 c.delegateClass=[SD class];return c;}
@end
int main(int c,char**v){@autoreleasepool{return UIApplicationMain(c,v,nil,@"AD");}}
