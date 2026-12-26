#import <UIKit/UIKit.h>

static NSString * const MMRegionEnabled = @"mm.region.enabled";
static NSString * const MMRegionIndex   = @"mm.region.index";
static NSString * const MMHideAds       = @"mm.feed.hideAds";
static NSString * const MMDownload      = @"mm.feed.download";
static NSString * const MMAutoScroll    = @"mm.feed.autoScroll";
static NSString * const MMCleanScreen   = @"mm.feed.cleanScreen";
static NSString * const MMGhostTyping   = @"mm.ghost.typing";
static NSString * const MMGhostRead     = @"mm.ghost.read";
static NSString * const MMGhostViews    = @"mm.ghost.views";
static NSString * const MMAccentHex     = @"mm.ui.accent";
static NSString * const MMHideFriends   = @"mm.ui.hideFriends";
static NSString * const MMHideShop      = @"mm.ui.hideShop";
static NSString * const MMAvatarShape   = @"mm.ui.avatarShape";
static NSString * const MMFontStyle     = @"mm.ui.font";

FOUNDATION_EXPORT UIColor *MMAccentColor(void);

@interface ModMenuViewController : UIViewController
+ (void)presentFromWindow:(UIWindow *)window;
@end
