#import "ModMenuViewController.h"
#import <objc/runtime.h>

static const void *MMKey = &MMKey;

UIColor *MMAccentColor(void) {
    NSNumber *n = [NSUserDefaults.standardUserDefaults objectForKey:MMAccentHex];
    if (![n isKindOfClass:NSNumber.class]) return UIColor.systemPurpleColor;
    NSUInteger v = n.unsignedIntegerValue;
    return [UIColor colorWithRed:((v >> 16) & 255) / 255.0 green:((v >> 8) & 255) / 255.0
                            blue:(v & 255) / 255.0 alpha:1];
}

@interface ModMenuViewController ()
@property (nonatomic, strong) UIStackView *stack;
@end

@implementation ModMenuViewController

+ (void)presentFromWindow:(UIWindow *)window {
    UIViewController *top = window.rootViewController;
    while (top.presentedViewController) {
        top = top.presentedViewController;
        if ([top isKindOfClass:UINavigationController.class] &&
            [((UINavigationController *)top).viewControllers.firstObject isKindOfClass:self]) return;
    }
    if (!top || top.isBeingDismissed) return;

    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:[self new]];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    if (@available(iOS 15.0, *)) {
        UISheetPresentationController *sheet = nav.sheetPresentationController;
        sheet.detents = @[UISheetPresentationControllerDetent.mediumDetent,
                          UISheetPresentationControllerDetent.largeDetent];
        sheet.prefersGrabberVisible = YES;
        sheet.preferredCornerRadius = 24;
    }
    [top presentViewController:nav animated:YES completion:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Mod Menu";
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;
    self.view.tintColor = MMAccentColor();
    self.navigationController.view.tintColor = MMAccentColor();
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(close)];

    UIScrollView *scroll = [UIScrollView new];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];
    self.stack = [UIStackView new];
    self.stack.axis = UILayoutConstraintAxisVertical;
    self.stack.spacing = 16;
    self.stack.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:self.stack];

    UILayoutGuide *content = scroll.contentLayoutGuide, *frame = scroll.frameLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.stack.topAnchor constraintEqualToAnchor:content.topAnchor constant:16],
        [self.stack.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-32],
        [self.stack.leadingAnchor constraintEqualToAnchor:frame.leadingAnchor constant:16],
        [self.stack.trailingAnchor constraintEqualToAnchor:frame.trailingAnchor constant:-16]
    ]];

    [self card:@"Регион и сеть" views:@[
        [self toggle:@"Спуфинг региона" key:MMRegionEnabled],
        [self segments:@[@"US", @"JP", @"DE", @"GB", @"KZ", @"BY"] key:MMRegionIndex]]];
    [self card:@"Лента и контент" views:@[
        [self toggle:@"Скрывать рекламу (шаг 2)" key:MMHideAds],
        [self toggle:@"Скачивание без водяного знака (шаг 2)" key:MMDownload],
        [self toggle:@"Автопрокрутка (шаг 2)" key:MMAutoScroll],
        [self toggle:@"Чистый экран (шаг 2)" key:MMCleanScreen]]];
    [self card:@"Приватность / Ghost Mode" views:@[
        [self toggle:@"Скрывать «Печатает» (шаг 2)" key:MMGhostTyping],
        [self toggle:@"Читать без галочек (шаг 2)" key:MMGhostRead],
        [self toggle:@"Анонимный просмотр (шаг 2)" key:MMGhostViews]]];
    [self card:@"Кастомизация" views:@[
        [self colorRow],
        [self toggle:@"Скрыть «Друзья»" key:MMHideFriends],
        [self toggle:@"Скрыть «Магазин»" key:MMHideShop],
        [self label:@"Аватарки (шаг 2)"],
        [self segments:@[@"Круг", @"Скругл.", @"Квадрат"] key:MMAvatarShape],
        [self label:@"Шрифт (шаг 2)"],
        [self segments:@[@"Системный", @"Rounded", @"Serif"] key:MMFontStyle],
        [self label:@"Изменения региона и вкладок надёжнее применяются после перезапуска."]]];
}

- (void)close { [self dismissViewControllerAnimated:YES completion:nil]; }

- (void)card:(NSString *)title views:(NSArray<UIView *> *)views {
    UILabel *header = [self label:title];
    header.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    header.textColor = MMAccentColor();
    UIStackView *box = [[UIStackView alloc] initWithArrangedSubviews:[@[header] arrayByAddingObjectsFromArray:views]];
    box.axis = UILayoutConstraintAxisVertical;
    box.spacing = 14;
    box.layoutMarginsRelativeArrangement = YES;
    box.layoutMargins = UIEdgeInsetsMake(16, 16, 16, 16);
    box.backgroundColor = UIColor.secondarySystemGroupedBackgroundColor;
    box.layer.cornerRadius = 24;
    [self.stack addArrangedSubview:box];
}

- (UILabel *)label:(NSString *)text {
    UILabel *l = [UILabel new];
    l.text = text;
    l.numberOfLines = 0;
    l.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    l.textColor = UIColor.labelColor;
    return l;
}

- (UIView *)row:(NSString *)title control:(UIView *)control {
    [control setContentCompressionResistancePriority:UILayoutPriorityRequired
                                             forAxis:UILayoutConstraintAxisHorizontal];
    [control setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[[self label:title], control]];
    row.alignment = UIStackViewAlignmentCenter;
    row.spacing = 12;
    return row;
}

- (UIView *)toggle:(NSString *)title key:(NSString *)key {
    UISwitch *s = [UISwitch new];
    s.on = [NSUserDefaults.standardUserDefaults boolForKey:key];
    s.onTintColor = MMAccentColor();
    s.accessibilityLabel = title;
    objc_setAssociatedObject(s, MMKey, key, OBJC_ASSOCIATION_COPY_NONATOMIC);
    [s addTarget:self action:@selector(switched:) forControlEvents:UIControlEventValueChanged];
    return [self row:title control:s];
}

- (UIView *)segments:(NSArray *)items key:(NSString *)key {
    UISegmentedControl *c = [[UISegmentedControl alloc] initWithItems:items];
    NSInteger i = [NSUserDefaults.standardUserDefaults integerForKey:key];
    c.selectedSegmentIndex = (i >= 0 && i < (NSInteger)items.count) ? i : 0;
    objc_setAssociatedObject(c, MMKey, key, OBJC_ASSOCIATION_COPY_NONATOMIC);
    [c addTarget:self action:@selector(segmented:) forControlEvents:UIControlEventValueChanged];
    return c;
}

- (UIView *)colorRow {
    UIColorWell *well = [UIColorWell new];
    well.supportsAlpha = NO;
    well.selectedColor = MMAccentColor();
    [well addTarget:self action:@selector(colorChanged:) forControlEvents:UIControlEventValueChanged];
    return [self row:@"Акцентный цвет" control:well];
}

- (void)switched:(UISwitch *)s {
    [NSUserDefaults.standardUserDefaults setBool:s.on forKey:objc_getAssociatedObject(s, MMKey)];
    [self refreshTabBars:self.view.window.rootViewController.view];
}

- (void)segmented:(UISegmentedControl *)c {
    [NSUserDefaults.standardUserDefaults setInteger:c.selectedSegmentIndex
                                             forKey:objc_getAssociatedObject(c, MMKey)];
}

- (void)colorChanged:(UIColorWell *)well {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![well.selectedColor getRed:&r green:&g blue:&b alpha:&a]) return;
    NSUInteger (^byte)(CGFloat) = ^NSUInteger(CGFloat x) { return (NSUInteger)lround(MIN(MAX(x, 0), 1) * 255); };
    [NSUserDefaults.standardUserDefaults setObject:@((byte(r) << 16) | (byte(g) << 8) | byte(b)) forKey:MMAccentHex];
    self.view.tintColor = well.selectedColor;
    self.navigationController.view.tintColor = well.selectedColor;
    self.view.window.tintColor = well.selectedColor;
}

- (void)refreshTabBars:(UIView *)view {
    if ([view isKindOfClass:UITabBar.class]) [view setNeedsLayout];
    for (UIView *sub in view.subviews) [self refreshTabBars:sub];
}
@end
