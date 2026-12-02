#import "SCIBrandMarkView.h"

// The Axon mark from axonai.lol: a black disc, the white A and its blurple slash.
static UIColor *SCIMarkAccent(void) {
return [UIColor colorWithRed:0.44 green:0.40 blue:0.95 alpha:1];
}

@implementation SCIBrandMarkView
- (instancetype)initWithFrame:(CGRect)frame {
if ((self = [super initWithFrame:frame])) {
self.backgroundColor = UIColor.clearColor;
self.contentMode = UIViewContentModeRedraw;
self.tintColor = UIColor.whiteColor;
self.isAccessibilityElement = YES;
self.accessibilityLabel = @"Peki Scripter V2";
}
return self;
}
- (void)tintColorDidChange {
[super tintColorDidChange];
[self setNeedsDisplay];
}
- (void)drawRect:(CGRect)rect {
CGContextRef context = UIGraphicsGetCurrentContext();
if (!context) return;
CGContextSaveGState(context);
CGFloat scale = MIN(self.bounds.size.width, self.bounds.size.height) / 56.0;
CGContextTranslateCTM(context, (self.bounds.size.width - 56 * scale) / 2,
(self.bounds.size.height - 56 * scale) / 2);
CGContextScaleCTM(context, scale, scale);
UIBezierPath *disc = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(4, 4, 48, 48)];
[UIColor.blackColor setFill];
[disc fill];
CGContextSaveGState(context);
[disc addClip];
UIBezierPath *slash = [UIBezierPath new];
[slash moveToPoint:CGPointMake(9, 47)];
[slash addLineToPoint:CGPointMake(47, 9)];
slash.lineWidth = 7;
slash.lineCapStyle = kCGLineCapRound;
[SCIMarkAccent() setStroke];
[slash stroke];
CGContextRestoreGState(context);
UIBezierPath *left = [UIBezierPath new];
[left moveToPoint:CGPointMake(28.5, 14)];
[left addLineToPoint:CGPointMake(14.5, 42)];
left.lineWidth = 4.6;
left.lineCapStyle = kCGLineCapButt;
UIBezierPath *right = [UIBezierPath new];
[right moveToPoint:CGPointMake(28.5, 14)];
[right addLineToPoint:CGPointMake(42.5, 42)];
right.lineWidth = 4.6;
right.lineCapStyle = kCGLineCapButt;
UIBezierPath *bar = [UIBezierPath new];
[bar moveToPoint:CGPointMake(19.5, 33.5)];
[bar addLineToPoint:CGPointMake(37.5, 33.5)];
bar.lineWidth = 4.6;
bar.lineCapStyle = kCGLineCapButt;
[UIColor.whiteColor setStroke];
[left stroke];
[right stroke];
[bar stroke];
UIBezierPath *rim = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(4.5, 4.5, 47, 47)];
rim.lineWidth = 1;
[[UIColor.whiteColor colorWithAlphaComponent:0.12] setStroke];
[rim stroke];
CGContextRestoreGState(context);
}
@end
