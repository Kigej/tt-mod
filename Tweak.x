#import <UIKit/UIKit.h>
#import <CoreTelephony/CTCarrier.h>
#import <objc/runtime.h>
#import "ModMenuViewController.h"

static const void *MMGestureKey = &MMGestureKey;
static const void *MMHiddenKey = &MMHiddenKey;

#pragma mark - Вызов меню

@interface MMLauncher : NSObject <UIGestureRecognizerDelegate>
+ (instancetype)shared;
@end

@implementation MMLauncher
+ (instancetype)shared {
    static MMLauncher *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [MMLauncher new]; });
    return s;
}
- (void)attach:(UIWindow *)window {
    if (!window || objc_getAssociatedObject(window, MMGestureKey)) return;
    UILongPressGestureRecognizer *g = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(pressed:)];
    g.numberOfTouchesRequired = 3;
    g.minimumPressDuration = 1.5;
    g.cancelsTouchesInView = NO;
    g.delegate = self;
    [window addGestureRecognizer:g];
    objc_setAssociatedObject(window, MMGestureKey, g, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (void)pressed:(UILongPressGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateBegan)
        [ModMenuViewController presentFromWindow:(UIWindow *)g.view];
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a
    shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b {
    return YES;
}
@end

%hook UIWindow
- (void)becomeKeyWindow {
    %orig;
    [[MMLauncher shared] attach:self];
}
- (void)motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event {
    %orig;
    if (motion == UIEventSubtypeMotionShake && self.isKeyWindow)
        [ModMenuViewController presentFromWindow:self];
}
%end

#pragma mark - Регион

// {страна, locale, MCC, MNC, оператор}; порядок как в меню
static NSArray<NSString *> *MMRegion(void) {
    // Защита от рекурсии: NSUserDefaults сам может запросить локаль
    static __thread BOOL busy;
    if (busy) return nil;
    busy = YES;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    BOOL on = [d boolForKey:MMRegionEnabled];
    NSInteger i = [d integerForKey:MMRegionIndex];
    busy = NO;
    if (!on) return nil;
    NSArray *all = @[
        @[@"us", @"en_US", @"310", @"260", @"T-Mobile"],
        @[@"jp", @"ja_JP", @"440", @"10", @"NTT DOCOMO"],
        @[@"de", @"de_DE", @"262", @"01", @"Telekom.de"],
        @[@"gb", @"en_GB", @"234", @"15", @"Vodafone UK"],
        @[@"kz", @"ru_KZ", @"401", @"02", @"Kcell"],
        @[@"by", @"ru_BY", @"257", @"01", @"A1"]];
    return (i >= 0 && i < (NSInteger)all.count) ? all[i] : nil;
}

%hook NSLocale
+ (NSLocale *)currentLocale {
    NSArray *r = MMRegion();
    return r ? [NSLocale localeWithLocaleIdentifier:r[1]] : %orig;
}
+ (NSLocale *)autoupdatingCurrentLocale {
    NSArray *r = MMRegion();
    return r ? [NSLocale localeWithLocaleIdentifier:r[1]] : %orig;
}
%end

%hook CTCarrier
- (NSString *)isoCountryCode    { NSArray *r = MMRegion(); return r ? r[0] : %orig; }
- (NSString *)mobileCountryCode { NSArray *r = MMRegion(); return r ? r[2] : %orig; }
- (NSString *)mobileNetworkCode { NSArray *r = MMRegion(); return r ? r[3] : %orig; }
- (NSString *)carrierName       { NSArray *r = MMRegion(); return r ? r[4] : %orig; }
%end

#pragma mark - Таб-бар

static BOOL MMMatches(NSString *label, NSArray<NSString *> *names) {
    for (NSString *n in names)
        if (label && [label rangeOfString:n options:NSCaseInsensitiveSearch].location != NSNotFound) return YES;
    return NO;
}

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    for (UIView *v in self.subviews) {
        BOOL friends = MMMatches(v.accessibilityLabel, @[@"Friends", @"Друзья"]);
        BOOL shop = MMMatches(v.accessibilityLabel, @[@"Shop", @"Магазин"]);
        BOOL hide = (friends && [d boolForKey:MMHideFriends]) || (shop && [d boolForKey:MMHideShop]);
        // Возвращаем только то, что скрыли сами
        if (hide) {
            v.hidden = YES;
            objc_setAssociatedObject(v, MMHiddenKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        } else if (objc_getAssociatedObject(v, MMHiddenKey)) {
            v.hidden = NO;
            objc_setAssociatedObject(v, MMHiddenKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }
}
%end

#pragma mark - Заглушки (шаг 2)
/*
 Имена ниже вымышленные: замените на реальные из заголовков приложения.

 Скачивание: модель видео + метод, отдающий URL оригинала.
 %group Download
 %hook TargetVideoModel
 - (NSURL *)playbackURL { return %orig; }
 %end
 %end

 Ghost Mode: менеджер чата (статус набора, отметка о прочтении),
 сервис истории просмотров профилей и историй.
 %group Ghost
 %hook TargetChatManager
 - (void)sendTypingState:(BOOL)typing {
     if ([NSUserDefaults.standardUserDefaults boolForKey:MMGhostTyping]) return;
     %orig;
 }
 %end
 %end

 Подключение в %ctor (только если класс существует):
 Class chat = objc_getClass("RealChatManagerClass");
 if (chat) %init(Ghost, TargetChatManager = chat);
*/

%ctor {
    %init;
}
