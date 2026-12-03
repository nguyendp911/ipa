#import <UIKit/UIKit.h>
static UIButton *entry;
static UIWindow *host;
@interface VPNMenu : NSObject
+(void)tick;
+(void)open;
@end
@implementation VPNMenu
+(UIViewController *)top {
 UIViewController *v=host.rootViewController;
 while(v.presentedViewController) v=v.presentedViewController;
 return v;
}
+(void)edit:(NSString *)name key:(NSString *)key copy:(BOOL)copy {
 UIAlertController *a=[UIAlertController alertControllerWithTitle:name message:@"Lưu cục bộ trên thiết bị" preferredStyle:UIAlertControllerStyleAlert];
 [a addTextFieldWithConfigurationHandler:^(UITextField *f){f.text=[[NSUserDefaults standardUserDefaults] stringForKey:key];}];
 [a addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];
 [a addAction:[UIAlertAction actionWithTitle:copy?@"Lưu và sao chép":@"Lưu" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x){
 NSString *s=a.textFields.firstObject.text ?: @"";
 [[NSUserDefaults standardUserDefaults] setObject:s forKey:key];
 if(copy) UIPasteboard.generalPasteboard.string=s;
 }]];
 [[self top] presentViewController:a animated:YES completion:nil];
}
+(void)open {
 UIAlertController *a=[UIAlertController alertControllerWithTitle:@"ViePN Plus+" message:@"Tiện ích cá nhân" preferredStyle:UIAlertControllerStyleAlert];
 NSArray *names=@[@"Ghi chú cá nhân",@"Câu trả lời nhanh 1",@"Câu trả lời nhanh 2"];
 for(NSUInteger i=0;i<names.count;i++){
 [a addAction:[UIAlertAction actionWithTitle:names[i] style:UIAlertActionStyleDefault handler:^(UIAlertAction *x){
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC/2),dispatch_get_main_queue(),^{[self edit:names[i] key:[NSString stringWithFormat:@"viepn.local.%lu",(unsigned long)i] copy:i>0];});
 }]];
 }
 [a addAction:[UIAlertAction actionWithTitle:@"Đóng" style:UIAlertActionStyleCancel handler:nil]];
 [[self top] presentViewController:a animated:YES completion:nil];
}
+(void)tick {
 UIWindow *w=nil;
 for(UIScene *scene in UIApplication.sharedApplication.connectedScenes){
 if(scene.activationState!=UISceneActivationStateForegroundActive || ![scene isKindOfClass:UIWindowScene.class]) continue;
 for(UIWindow *candidate in ((UIWindowScene *)scene).windows) if(candidate.isKeyWindow){w=candidate;break;}
 if(w) break;
 }
 if(w && (host!=w || !entry.superview)){
 [entry removeFromSuperview];host=w;
 entry=[UIButton buttonWithType:UIButtonTypeSystem];
 entry.frame=CGRectMake(w.bounds.size.width-108,w.safeAreaInsets.top+8,96,34);
 entry.autoresizingMask=UIViewAutoresizingFlexibleLeftMargin;
 entry.backgroundColor=UIColor.systemBlueColor;
 entry.layer.cornerRadius=12;
 [entry setTitle:@"ViePN +" forState:UIControlStateNormal];
 [entry setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
 [entry addTarget:self action:@selector(open) forControlEvents:UIControlEventTouchUpInside];
 [w addSubview:entry];
 }
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,2*NSEC_PER_SEC),dispatch_get_main_queue(),^{[self tick];});
}
@end
__attribute__((constructor)) static void start(void){
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,3*NSEC_PER_SEC),dispatch_get_main_queue(),^{[VPNMenu tick];});
}
