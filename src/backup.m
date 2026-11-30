#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
static UIButton *button;
static BOOL busy=NO;
static UIViewController *top(void){
 UIWindow *w=button.window; UIViewController *v=w.rootViewController;
 while(v.presentedViewController) v=v.presentedViewController;
 return v;
}
static void alert(NSString *s){UIAlertController *a=[UIAlertController alertControllerWithTitle:@"ViePN Backup" message:s preferredStyle:UIAlertControllerStyleAlert]; [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]]; [top() presentViewController:a animated:YES completion:nil];}
@interface ViePNBackup : NSObject
-(void)tap;
@end
@implementation ViePNBackup
-(void)tap {
 if(busy)return;
 UIAlertController *a=[UIAlertController alertControllerWithTitle:@"ViePN Media Backup 0.1" message:@"Xuất media hiện có trong vùng dữ liệu của ứng dụng này. ZIP không mã hóa. Chưa hỗ trợ tin nhắn hoặc khôi phục." preferredStyle:UIAlertControllerStyleAlert];
 [a addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];
 [a addAction:[UIAlertAction actionWithTitle:@"Xuất media" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action){
 busy=YES; button.enabled=NO;
 dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY,0), ^{
 NSFileManager *fm=NSFileManager.defaultManager;
 NSString *token=NSUUID.UUID.UUIDString;
 NSURL *dest=[NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:token] isDirectory:YES];
 NSSet *ext=[NSSet setWithArray:@[@"jpg",@"jpeg",@"png",@"heic",@"gif",@"webp",@"mp4",@"mov",@"m4a",@"aac",@"amr",@"wav",@"opus",@"pdf",@"docx",@"xlsx",@"pptx"]];
 NSUInteger count=0,failed=0;
 for(NSString *root in @[@"Documents",@"Library/Application Support",@"Library/Caches"]){
 NSURL *base=[NSURL fileURLWithPath:[NSHomeDirectory() stringByAppendingPathComponent:root] isDirectory:YES];
 NSDirectoryEnumerator *en=[fm enumeratorAtURL:base includingPropertiesForKeys:@[NSURLIsRegularFileKey,NSURLIsSymbolicLinkKey] options:NSDirectoryEnumerationSkipsHiddenFiles errorHandler:nil];
 for(NSURL *src in en){
 NSString *rel=[src.path substringFromIndex:base.path.length+1];
 NSString *low=rel.lowercaseString;
 if([low containsString:@"token"]||[low containsString:@"credential"]||[low containsString:@"password"]||[low containsString:@"keychain"]){[en skipDescendants];continue;}
 NSNumber *regular=nil,*symlink=nil;
 [src getResourceValue:&regular forKey:NSURLIsRegularFileKey error:nil];[src getResourceValue:&symlink forKey:NSURLIsSymbolicLinkKey error:nil];
 if(symlink.boolValue||!regular.boolValue||![ext containsObject:src.pathExtension.lowercaseString])continue;
 NSURL *out=[[dest URLByAppendingPathComponent:root] URLByAppendingPathComponent:rel];
 if([fm createDirectoryAtURL:out.URLByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:nil]&&[fm copyItemAtURL:src toURL:out error:nil])count++;else failed++;
 }}
 __block NSURL *zip=nil;
 if(count){NSFileCoordinator *co=[NSFileCoordinator new]; NSError *error=nil;
 [co coordinateReadingItemAtURL:dest options:NSFileCoordinatorReadingForUploading error:&error byAccessor:^(NSURL *url){
 NSURL *out=[NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"ViePN-Media-%@.zip",token]]];
 if([fm copyItemAtURL:url toURL:out error:nil])zip=out;
 }];}
 [fm removeItemAtURL:dest error:nil];
 dispatch_async(dispatch_get_main_queue(), ^{
 busy=NO;button.enabled=YES;
 if(!zip){alert(@"Không tạo được bản sao lưu media.");return;}
 UIActivityViewController *vc=[[UIActivityViewController alloc] initWithActivityItems:@[zip] applicationActivities:nil];
 vc.popoverPresentationController.sourceView=button;vc.popoverPresentationController.sourceRect=button.bounds;
 vc.completionWithItemsHandler=^(UIActivityType t,BOOL done,NSArray *items,NSError *err){[fm removeItemAtURL:zip error:nil];};
 [top() presentViewController:vc animated:YES completion:nil];
 });
 });
 }]];
 [top() presentViewController:a animated:YES completion:nil];
}
@end
static ViePNBackup *target;
static NSTimer *refreshTimer;
static void install(void){
 UIWindow *w=nil;
 for(UIScene *scene in UIApplication.sharedApplication.connectedScenes){
 if(scene.activationState!=UISceneActivationStateForegroundActive||![scene isKindOfClass:UIWindowScene.class])continue;
 for(UIWindow *candidate in ((UIWindowScene *)scene).windows)if(candidate.isKeyWindow){w=candidate;break;}
 if(w)break;
 }
 if(!w)return;
 if(!button){
 target=[ViePNBackup new];button=[UIButton buttonWithType:UIButtonTypeSystem];
 button.autoresizingMask=UIViewAutoresizingFlexibleLeftMargin;
 button.backgroundColor=UIColor.systemBlueColor;button.layer.cornerRadius=12;
 [button setTitle:@"Backup" forState:UIControlStateNormal];[button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
 [button addTarget:target action:@selector(tap) forControlEvents:UIControlEventTouchUpInside];
 }
 if(button.superview!=w){
 [button removeFromSuperview];button.frame=CGRectMake(w.bounds.size.width-104,MAX(90,w.safeAreaInsets.top+12),94,38);
 [w addSubview:button];
 }
 [w bringSubviewToFront:button];
}
__attribute__((constructor)) static void start(void){dispatch_async(dispatch_get_main_queue(), ^{
 refreshTimer=[NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer){install();}];
 [NSRunLoop.mainRunLoop addTimer:refreshTimer forMode:NSRunLoopCommonModes];
 install();
});}
