#import <UIKit/UIKit.h>

@interface ViewController : UIViewController
// Sets the screen back to the brightness the page last asked for.
// Called when the app becomes active, since iOS may have changed it meanwhile.
- (void)reapplyBrightness;
@end
