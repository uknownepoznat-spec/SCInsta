#import <UIKit/UIKit.h>

@interface SCITheme : NSObject
+ (NSArray<NSDictionary<NSString *, NSString *> *> *)presets;
+ (NSString *)name;
+ (UIColor *)backgroundColor;
+ (UIColor *)surfaceColor;
+ (UIColor *)textColor;
+ (UIColor *)secondaryTextColor;
+ (UIColor *)cellTextColor;
+ (UIColor *)cellSecondaryTextColor;
+ (UIColor *)borderColor;
+ (UIColor *)accentColor;
// Liquid-glass tokens shared by the in-app menus, mirroring axonai.lol.
+ (UIColor *)glassSurfaceColor;
// Barely-there glass card: 3% white fill and a hairline blurple edge.
+ (UIColor *)panelColor;
+ (UIView *)cardView;
+ (void)applyCardToCell:(UITableViewCell *)cell;
+ (UIColor *)glassBorderColor;
+ (UIColor *)accentSoftColor;
+ (UIColor *)accentLineColor;
+ (UIVisualEffectView *)glassBackdropWithFrame:(CGRect)frame;
+ (void)addGlowToView:(UIView *)view;
+ (UIColor *)nativeAccentColor;
+ (UIUserInterfaceStyle)interfaceStyle;
+ (NSString *)normalizedHex:(NSString *)hex;
+ (UIColor *)colorFromHex:(NSString *)hex fallback:(UIColor *)fallback;
+ (NSString *)hexFromColor:(UIColor *)color;
+ (void)applyToInstagramWindow:(UIWindow *)window;
+ (BOOL)isInstagramWindow:(UIWindow *)window;
+ (BOOL)isLiveContainerWindow:(UIWindow *)window;
+ (void)refreshInstagramWindows;
@end
