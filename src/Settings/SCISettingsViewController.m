#import "SCISettingsViewController.h"
#import "../Appearance/SCITheme.h"

static char rowStaticRef[] = "row";

static UIColor *SCISettingsBackground(void) {
    return SCITheme.backgroundColor;
}

// Puts the site's blurple wash behind the list, like the glow under the cards on axonai.lol.
 static void SCISettingsAttachGlass(UIViewController *controller) {
 if (!controller) return;
 if ([controller.view viewWithTag:9071]) return;
 UIView *glow = [[UIView alloc] initWithFrame:controller.view.bounds];
 glow.tag = 9071;
 glow.userInteractionEnabled = NO;
 [controller.view insertSubview:glow atIndex:0];
 [SCITheme addGlowToView:glow];
 }

static UILabel *SCISettingsLabel(NSString *text, CGFloat size, UIFontWeight weight, UIColor *color) {
    UILabel *label = [UILabel new];
    label.text = text;
    label.font = [[UIFontMetrics defaultMetrics] scaledFontForFont:[UIFont systemFontOfSize:size weight:weight]];
    label.adjustsFontForContentSizeCategory = YES;
    label.textColor = color;
    label.numberOfLines = 0;
    return label;
}

@interface SCISettingsViewController () <UITableViewDataSource, UITableViewDelegate, UISearchResultsUpdating>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray *sections;
@property (nonatomic) BOOL reduceMargin;
@property (nonatomic, copy) NSArray *allSections;

@end

///

@implementation SCISettingsViewController


- (instancetype)initWithTitle:(NSString *)title sections:(NSArray *)sections reduceMargin:(BOOL)reduceMargin {
    self = [super init];
    
    if (self) {
        self.title = title;
        self.reduceMargin = reduceMargin;
        
        // Exclude development cells from release builds
        NSMutableArray *mutableSections = [sections mutableCopy];
        
        [mutableSections enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(NSDictionary *section, NSUInteger index, BOOL *stop) {
        
            if ([section[@"header"] hasPrefix:@"_"] && [section[@"footer"] hasPrefix:@"_"]) {
                if (![[SCIUtils IGVersionString] isEqualToString:@"0.0.0"]) {
                    [mutableSections removeObjectAtIndex:index];
                }
            }
            
        }];
        
        self.sections = [mutableSections copy];
        self.allSections = self.sections;
    }
    
    
    return self;
}

- (instancetype)init {
    return [self initWithTitle:[SCITweakSettings title] sections:[SCITweakSettings sections] reduceMargin:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.overrideUserInterfaceStyle = SCITheme.interfaceStyle;
    self.navigationController.overrideUserInterfaceStyle = SCITheme.interfaceStyle;
    self.navigationController.navigationBar.prefersLargeTitles = NO;
    
    [self applyAppearance];
    if (self.reduceMargin) {
        self.navigationItem.title = [SCITweakSettings title];
        self.navigationItem.backButtonDisplayMode = UINavigationItemBackButtonDisplayModeMinimal;
        self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
            initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(closeSettings:)];
        UISearchController *search = [[UISearchController alloc] initWithSearchResultsController:nil];
        search.searchResultsUpdater = self;
        search.obscuresBackgroundDuringPresentation = NO;
        search.searchBar.placeholder = @"Search";
        self.navigationItem.searchController = search;
        self.navigationItem.hidesSearchBarWhenScrolling = NO;
        self.definesPresentationContext = YES;
    }

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleInsetGrouped];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
 self.tableView.contentInset = UIEdgeInsetsMake(8, 0, 32, 0);
    self.tableView.delegate = self;
    self.tableView.backgroundColor = UIColor.clearColor;
self.tableView.tintColor = SCITheme.accentColor;
 self.tableView.separatorColor = UIColor.clearColor;
self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 52;
 self.tableView.sectionHeaderTopPadding = 18;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:self.tableView];
SCISettingsAttachGlass(self);
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(settingsUpdated:)
        name:SCISettingsDidChangeNotification object:nil];
}

- (void)applyAppearance {
    self.overrideUserInterfaceStyle = SCITheme.interfaceStyle;
    self.navigationController.overrideUserInterfaceStyle = SCITheme.interfaceStyle;
    UINavigationBarAppearance *navigationAppearance = [UINavigationBarAppearance new];
    [navigationAppearance configureWithTransparentBackground];
navigationAppearance.backgroundColor = [SCISettingsBackground() colorWithAlphaComponent:0.55];
navigationAppearance.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
navigationAppearance.shadowColor = [SCITheme.accentColor colorWithAlphaComponent:0.30];
    navigationAppearance.titleTextAttributes = @{
        NSForegroundColorAttributeName: SCITheme.textColor,
        NSFontAttributeName: [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold]
    };
    self.navigationController.navigationBar.standardAppearance = navigationAppearance;
    self.navigationController.navigationBar.scrollEdgeAppearance = navigationAppearance;
    self.navigationController.navigationBar.compactAppearance = navigationAppearance;
    self.navigationController.navigationBar.tintColor = SCITheme.textColor;
    self.view.backgroundColor = SCISettingsBackground();
self.tableView.backgroundColor = UIColor.clearColor;
self.tableView.tintColor = SCITheme.accentColor;
 self.tableView.separatorColor = UIColor.clearColor;
self.navigationItem.searchController.searchBar.tintColor = SCITheme.accentColor;
}

- (void)settingsUpdated:(NSNotification *)notification {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self settingsUpdated:notification]; });
        return;
    }
    [self applyAppearance];
    [self.tableView reloadData];
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self applyAppearance];
    [self.tableView reloadData];
}

- (void)closeSettings:(id)sender {
    [self.navigationController dismissViewControllerAnimated:YES completion:nil];
}

- (void)collectMatches:(NSArray *)sections query:(NSString *)query path:(NSString *)path into:(NSMutableArray *)results {
    for (NSDictionary *section in sections) {
        NSMutableArray *matches = [NSMutableArray new];
        for (SCISetting *row in section[@"rows"]) {
            if (row.type == SCITableCellNavigation) {
                if ([row.title localizedCaseInsensitiveContainsString:query]) {
                    [matches addObject:row];
                } else {
                    [self collectMatches:row.navSections query:query path:row.title into:results];
                }
            } else if ([row.title localizedCaseInsensitiveContainsString:query]
                || [row.subtitle localizedCaseInsensitiveContainsString:query]) {
                [matches addObject:row];
            }
        }
        if (matches.count) {
            [results addObject:@{@"header": path.length ? path : (section[@"header"] ?: @""), @"rows": matches}];
        }
    }
}

- (void)updateSearchResultsForSearchController:(UISearchController *)searchController {
    NSString *query = [searchController.searchBar.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (query.length) {
        NSMutableArray *matches = [NSMutableArray new];
        [self collectMatches:self.allSections query:query path:@"" into:matches];
        self.sections = matches;
    } else {
        self.sections = self.allSections;
    }
    if (query.length && !self.sections.count) {
        UILabel *empty = SCISettingsLabel(@"No matching settings", 15, UIFontWeightMedium, SCITheme.secondaryTextColor);
        empty.textAlignment = NSTextAlignmentCenter;
        self.tableView.backgroundView = empty;
    } else {
        self.tableView.backgroundView = nil;
    }
    [self.tableView reloadData];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.reduceMargin) [NSUserDefaults.standardUserDefaults setObject:SCIVersionString forKey:@"SCInstaFirstRun"];
}

#pragma mark - UITableViewDataSource

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    SCISetting *row = self.sections[indexPath.section][@"rows"][indexPath.row];
    if (!row) return nil;
    
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    UIListContentConfiguration *cellContentConfig = cell.defaultContentConfiguration;
 cell.backgroundColor = UIColor.clearColor;
    cell.tintColor = SCITheme.accentColor;
    cellContentConfig.directionalLayoutMargins = NSDirectionalEdgeInsetsMake(13, 30, 13, 30);
    cellContentConfig.textProperties.font = [[UIFontMetrics defaultMetrics]
        scaledFontForFont:[UIFont systemFontOfSize:16 weight:UIFontWeightRegular]];
    cellContentConfig.textProperties.color = SCITheme.cellTextColor;
    cellContentConfig.secondaryTextProperties.font = [[UIFontMetrics defaultMetrics]
        scaledFontForFont:[UIFont systemFontOfSize:12 weight:UIFontWeightRegular]];
    cellContentConfig.secondaryTextProperties.color = SCITheme.cellSecondaryTextColor;
    cellContentConfig.textProperties.numberOfLines = 0;
    cellContentConfig.secondaryTextProperties.numberOfLines = 0;
    cellContentConfig.imageToTextPadding = 16;
    
    cellContentConfig.text = row.title;
    
    // Subtitle
    if (row.subtitle.length) {
        cellContentConfig.secondaryText = row.subtitle;
        cellContentConfig.textToSecondaryTextVerticalPadding = 4.5;
    }
    
    // Icon
    if (row.icon != nil) {
        cellContentConfig.image = [row.icon image];
        cellContentConfig.imageProperties.tintColor = SCITheme.accentColor;
        cellContentConfig.imageProperties.maximumSize = CGSizeMake(22, 22);
    }
    
    // Image url
    if (row.imageUrl != nil) {
        [self loadImageFromURL:row.imageUrl atIndexPath:indexPath forTableView:tableView];
        
        cellContentConfig.imageToTextPadding = 14;
    }
    
    switch (row.type) {
        case SCITableCellStatic: {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            break;
        }
            
        case SCITableCellLink: {
            cellContentConfig.textProperties.color = SCITheme.cellTextColor;
            cellContentConfig.textProperties.font = [UIFont systemFontOfSize:[UIFont preferredFontForTextStyle:UIFontTextStyleBody].pointSize
                                                                      weight:UIFontWeightMedium];
            
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            
            UIImageView *imageView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"safari"]];
            imageView.tintColor = [UIColor systemGray3Color];
            cell.accessoryView = imageView;
            
            break;
        }
            
        case SCITableCellSwitch: {
            UISwitch *toggle = [UISwitch new];
            toggle.on = [[NSUserDefaults standardUserDefaults] boolForKey:row.defaultsKey];
            toggle.onTintColor = SCITheme.accentColor;
            
            objc_setAssociatedObject(toggle, rowStaticRef, row, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            
            [toggle addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
            
            cell.accessoryView = toggle;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            break;
        }
            
        case SCITableCellStepper: {
            UIStepper *stepper = [UIStepper new];
            stepper.minimumValue = row.min;
            stepper.maximumValue = row.max;
            stepper.stepValue = row.step;
            stepper.value = [[NSUserDefaults standardUserDefaults] doubleForKey:row.defaultsKey];
            
            objc_setAssociatedObject(stepper, rowStaticRef, row, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            
            [stepper addTarget:self
                        action:@selector(stepperChanged:)
              forControlEvents:UIControlEventValueChanged];
            
            // Template subtitle
            if (row.subtitle.length) {
                cellContentConfig.secondaryText = [self formatString:row.subtitle withValue:stepper.value label:row.label singularLabel:row.singularLabel];
            }
            
            cell.accessoryView = stepper;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            break;
        }
            
        case SCITableCellButton: {
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            break;
        }
            
        case SCITableCellMenu: {
            UIButton *menuButton = [UIButton buttonWithType:UIButtonTypeSystem];
            [menuButton setTitle:@"•••" forState:UIControlStateNormal];
            menuButton.menu = [row menuForButton:menuButton];
            menuButton.showsMenuAsPrimaryAction = YES;
            menuButton.titleLabel.font = [UIFont systemFontOfSize:[UIFont preferredFontForTextStyle:UIFontTextStyleBody].pointSize
                                                           weight:UIFontWeightMedium];
            
            UIButtonConfiguration *config = menuButton.configuration ?: [UIButtonConfiguration plainButtonConfiguration];
            config.contentInsets = NSDirectionalEdgeInsetsMake(8, 12, 8, 12);
            config.baseForegroundColor = SCITheme.cellTextColor;
            menuButton.configuration = config;

            [menuButton sizeToFit];
            
            cell.accessoryView = menuButton;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            break;
        }
            
        case SCITableCellNavigation: {
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            break;
        }
        case SCITableCellController: {
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            break;
        }
    }
    
    cell.contentConfiguration = cellContentConfig;
 [SCITheme applyCardToCell:cell];

    return cell;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.sections[section][@"rows"] count];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section][@"header"];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return self.sections[section][@"footer"];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.sections.count;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView willDisplayFooterView:(UIView *)view forSection:(NSInteger)section {
 if (![view isKindOfClass:[UITableViewHeaderFooterView class]]) return;
 view.backgroundColor = UIColor.clearColor;
 UILabel *label = ((UITableViewHeaderFooterView *)view).textLabel;
 label.textColor = [SCITheme.secondaryTextColor colorWithAlphaComponent:0.72];
 label.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    if (![view isKindOfClass:[UITableViewHeaderFooterView class]]) return;
 [SCITheme applyFrostedHeader:(UITableViewHeaderFooterView *)view];
 view.backgroundColor = UIColor.clearColor;
 UILabel *label = ((UITableViewHeaderFooterView *)view).textLabel;
    label.textColor = SCITheme.secondaryTextColor;
    label.font = [[UIFontMetrics defaultMetrics] scaledFontForFont:[UIFont systemFontOfSize:11 weight:UIFontWeightBold]];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    SCISetting *row = self.sections[indexPath.section][@"rows"][indexPath.row];
    if (!row) return;

    if (row.type == SCITableCellLink) {
        [[UIApplication sharedApplication] openURL:row.url options:@{} completionHandler:nil];
    }
    else if (row.type == SCITableCellButton) {
        if (row.action != nil) {
            row.action();
        }
    }
    else if (row.type == SCITableCellNavigation) {
        if (row.navSections.count > 0) {
            UIViewController *vc = [[SCISettingsViewController alloc] initWithTitle:row.title sections:row.navSections reduceMargin:NO];
            vc.title = row.title;
            [self.navigationController pushViewController:vc animated:YES];
        }
    }
    else if (row.type == SCITableCellController && row.controllerFactory) {
        UIViewController *controller = row.controllerFactory();
        if (controller) {
            self.navigationItem.searchController.active = NO;
            [self.navigationController pushViewController:controller animated:YES];
        }
    }

    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

#pragma mark - Actions

- (void)switchChanged:(UISwitch *)sender {
    SCISetting *row = objc_getAssociatedObject(sender, rowStaticRef);
    [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:row.defaultsKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:SCISettingsDidChangeNotification object:nil];
    
    NSLog(@"Switch changed: %@", sender.isOn ? @"ON" : @"OFF");
    
    if (row.requiresRestart) {
        [SCIUtils showRestartConfirmation];
    }
}

- (void)stepperChanged:(UIStepper *)sender {
    SCISetting *row = objc_getAssociatedObject(sender, rowStaticRef);
    [[NSUserDefaults standardUserDefaults] setDouble:sender.value forKey:row.defaultsKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:SCISettingsDidChangeNotification object:nil];
    
    NSLog(@"Stepper changed: %f", sender.value);
    
    [self reloadCellForView:sender];
}

- (void)menuChanged:(UICommand *)command {
    NSDictionary *properties = command.propertyList;
    
    [[NSUserDefaults standardUserDefaults] setValue:properties[@"value"] forKey:properties[@"defaultsKey"]];
    [[NSNotificationCenter defaultCenter] postNotificationName:SCISettingsDidChangeNotification object:nil];
    if ([properties[@"defaultsKey"] hasPrefix:@"settings_"]) [self applyAppearance];
    
    NSLog(@"Menu changed: %@", command.propertyList[@"value"]);
    
    [self.tableView reloadData];
    
    if ([properties[@"requiresRestart"] boolValue]) {
        [SCIUtils showRestartConfirmation];
    }
}

#pragma mark - Helper

- (NSString *)formatString:(NSString *)template withValue:(double)value label:(NSString *)label singularLabel:(NSString *)singularLabel {
    // Singular or plural labels
    NSString *applicableLabel = fabs(value - 1.0) < 0.00001 ? singularLabel : label;
    
    // Force value to 0 to prevent it being -0
    if (fabs(value) < 0.00001) {
        value = 0.0;
    }

    // Get correct decimal value based on step value
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    formatter.numberStyle = NSNumberFormatterDecimalStyle;
    formatter.minimumFractionDigits = 0;
    formatter.maximumFractionDigits = [SCIUtils decimalPlacesInDouble:value];

    NSString *stringValue = [formatter stringFromNumber:@(value)];

    return [NSString stringWithFormat:template, stringValue, applicableLabel];
}

- (void)reloadCellForView:(UIView *)view animated:(BOOL)animated {
    UITableViewCell *cell = (UITableViewCell *)view.superview;
    while (cell && ![cell isKindOfClass:[UITableViewCell class]]) {
        cell = (UITableViewCell *)cell.superview;
    }
    if (!cell) return;

    NSIndexPath *indexPath = [self.tableView indexPathForCell:cell];
    if (!indexPath) return;
    
    [self.tableView reloadRowsAtIndexPaths:@[indexPath]
                          withRowAnimation:animated ? UITableViewRowAnimationAutomatic : UITableViewRowAnimationNone];
}
- (void)reloadCellForView:(UIView *)view {
    [self reloadCellForView:view animated:NO];
}

- (void)loadImageFromURL:(NSURL *)url atIndexPath:(NSIndexPath *)indexPath forTableView:(UITableView *)tableView
{
    if (!url) return;

    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url
                                                             completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
    {
        if (!data || error) return;

        UIImage *image = [UIImage imageWithData:data];
        if (!image) return;

        dispatch_async(dispatch_get_main_queue(), ^{
            UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
            if (!cell) return;

            UIListContentConfiguration *config = (UIListContentConfiguration *)cell.contentConfiguration;
            config.image = image;
            config.imageProperties.maximumSize = CGSizeMake(45, 45);
            cell.contentConfiguration = config;
        });
    }];

    [task resume];
}

@end
