#import "ViewController.h"

@interface ViewController () <UITextFieldDelegate, UITableViewDataSource, UITableViewDelegate>
@property(nonatomic,strong) UIVisualEffectView *glass;
@property(nonatomic,strong) UITextField *apiField;
@property(nonatomic,strong) UITextField *modelField;
@property(nonatomic,strong) UITextField *messageField;
@property(nonatomic,strong) UITableView *table;
@property(nonatomic,strong) NSMutableArray *messages;
@property(nonatomic,strong) UIActivityIndicatorView *spinner;
@property(nonatomic,strong) UILabel *statusLabel;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.messages = [[[NSUserDefaults standardUserDefaults] arrayForKey:@"chatHistory"] mutableCopy];
    if (!self.messages) self.messages = [NSMutableArray array];
    self.view.backgroundColor = [UIColor colorWithRed:0.055 green:0.075 blue:0.16 alpha:1];
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.view.bounds;
    gradient.colors = @[(id)[UIColor colorWithRed:0.22 green:0.28 blue:0.55 alpha:1].CGColor,
                        (id)[UIColor colorWithRed:0.07 green:0.10 blue:0.22 alpha:1].CGColor,
                        (id)[UIColor colorWithRed:0.28 green:0.15 blue:0.42 alpha:1].CGColor];
    gradient.startPoint = CGPointMake(0,0); gradient.endPoint = CGPointMake(1,1);
    [self.view.layer insertSublayer:gradient atIndex:0];

    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    self.glass = [[UIVisualEffectView alloc] initWithEffect:blur];
    self.glass.translatesAutoresizingMaskIntoConstraints = NO;
    self.glass.layer.cornerRadius = 22; self.glass.clipsToBounds = YES;
    self.glass.layer.borderWidth = 1; self.glass.layer.borderColor = [UIColor colorWithWhite:1 alpha:.22].CGColor;
    [self.view addSubview:self.glass];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"✦ Gemini Glass"; title.font = [UIFont boldSystemFontOfSize:27];
    title.textColor = UIColor.whiteColor;
    [self.glass.contentView addSubview:title];

    self.apiField = [self field:@"Gemini API Key" secure:YES];
    self.apiField.text = [[NSUserDefaults standardUserDefaults] stringForKey:@"apiKey"];
    [self.glass.contentView addSubview:self.apiField];

    self.modelField = [self field:@"Model (gemini-2.5-flash)" secure:NO];
    self.modelField.text = [[NSUserDefaults standardUserDefaults] stringForKey:@"model"];
    if (self.modelField.text.length == 0) self.modelField.text = @"gemini-2.5-flash";
    [self.glass.contentView addSubview:self.modelField];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"Kết nối Gemini API"; self.statusLabel.textColor = [UIColor colorWithWhite:1 alpha:.72];
    self.statusLabel.font = [UIFont systemFontOfSize:12];
    [self.glass.contentView addSubview:self.statusLabel];

    self.table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.table.backgroundColor = UIColor.clearColor; self.table.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.table.dataSource = self; self.table.delegate = self; self.table.rowHeight = UITableViewAutomaticDimension;
    self.table.estimatedRowHeight = 76; self.table.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    [self.glass.contentView addSubview:self.table];

    self.messageField = [self field:@"Nhập tin nhắn..." secure:NO];
    self.messageField.returnKeyType = UIReturnKeySend; self.messageField.delegate = self;
    [self.glass.contentView addSubview:self.messageField];

    UIButton *send = [UIButton buttonWithType:UIButtonTypeSystem];
    [send setTitle:@"Gửi  ↑" forState:UIControlStateNormal];
    [send setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    send.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    send.backgroundColor = [UIColor colorWithRed:.38 green:.34 blue:.88 alpha:.9];
    send.layer.cornerRadius = 15; [send addTarget:self action:@selector(sendMessage) forControlEvents:UIControlEventTouchUpInside];
    [self.glass.contentView addSubview:send];

    UIButton *clear = [UIButton buttonWithType:UIButtonTypeSystem];
    [clear setTitle:@"＋ Chat mới" forState:UIControlStateNormal];
    [clear setTitleColor:[UIColor colorWithWhite:1 alpha:.85] forState:UIControlStateNormal];
    clear.titleLabel.font = [UIFont systemFontOfSize:13];
    [clear addTarget:self action:@selector(clearChat) forControlEvents:UIControlEventTouchUpInside];
    [self.glass.contentView addSubview:clear];

    self.spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhite];
    [self.glass.contentView addSubview:self.spinner];

    title.translatesAutoresizingMaskIntoConstraints = NO;
    self.apiField.translatesAutoresizingMaskIntoConstraints = NO; self.modelField.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO; self.table.translatesAutoresizingMaskIntoConstraints = NO;
    self.messageField.translatesAutoresizingMaskIntoConstraints = NO; send.translatesAutoresizingMaskIntoConstraints = NO;
    clear.translatesAutoresizingMaskIntoConstraints = NO; self.spinner.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
      [self.glass.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
      [self.glass.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
      [self.glass.topAnchor constraintEqualToAnchor:self.view.topAnchor constant:22],
      [self.glass.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor constant:-22],
      [title.topAnchor constraintEqualToAnchor:self.glass.contentView.topAnchor constant:18],
      [title.leadingAnchor constraintEqualToAnchor:self.glass.contentView.leadingAnchor constant:18],
      [clear.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
      [clear.trailingAnchor constraintEqualToAnchor:self.glass.contentView.trailingAnchor constant:-14],
      [self.apiField.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:12],
      [self.apiField.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
      [self.apiField.trailingAnchor constraintEqualToAnchor:self.glass.contentView.trailingAnchor constant:-18],
      [self.apiField.heightAnchor constraintEqualToConstant:38],
      [self.modelField.topAnchor constraintEqualToAnchor:self.apiField.bottomAnchor constant:7],
      [self.modelField.leadingAnchor constraintEqualToAnchor:self.apiField.leadingAnchor],
      [self.modelField.trailingAnchor constraintEqualToAnchor:self.apiField.trailingAnchor],
      [self.modelField.heightAnchor constraintEqualToConstant:38],
      [self.statusLabel.topAnchor constraintEqualToAnchor:self.modelField.bottomAnchor constant:5],
      [self.statusLabel.leadingAnchor constraintEqualToAnchor:self.apiField.leadingAnchor],
      [self.table.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:6],
      [self.table.leadingAnchor constraintEqualToAnchor:self.apiField.leadingAnchor],
      [self.table.trailingAnchor constraintEqualToAnchor:self.apiField.trailingAnchor],
      [self.table.bottomAnchor constraintEqualToAnchor:self.messageField.topAnchor constant:-9],
      [self.messageField.leadingAnchor constraintEqualToAnchor:self.apiField.leadingAnchor],
      [self.messageField.bottomAnchor constraintEqualToAnchor:self.glass.contentView.bottomAnchor constant:-14],
      [self.messageField.heightAnchor constraintEqualToConstant:43],
      [send.leadingAnchor constraintEqualToAnchor:self.messageField.trailingAnchor constant:8],
      [send.trailingAnchor constraintEqualToAnchor:self.apiField.trailingAnchor],
      [send.centerYAnchor constraintEqualToAnchor:self.messageField.centerYAnchor],
      [send.widthAnchor constraintEqualToConstant:76],
      [self.spinner.centerXAnchor constraintEqualToAnchor:self.table.centerXAnchor],
      [self.spinner.centerYAnchor constraintEqualToAnchor:self.table.centerYAnchor]
    ]];
    self.apiField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.apiField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.modelField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    [self.table reloadData];
}
- (UITextField *)field:(NSString *)placeholder secure:(BOOL)secure {
    UITextField *f = [UITextField new]; f.placeholder = placeholder; f.secureTextEntry = secure;
    f.textColor = UIColor.whiteColor; f.font = [UIFont systemFontOfSize:14];
    f.backgroundColor = [UIColor colorWithWhite:1 alpha:.10]; f.layer.cornerRadius = 12;
    f.layer.borderWidth = 1; f.layer.borderColor = [UIColor colorWithWhite:1 alpha:.16].CGColor;
    f.leftView = [[UIView alloc] initWithFrame:CGRectMake(0,0,10,1)]; f.leftViewMode = UITextFieldViewModeAlways;
    f.attributedPlaceholder = [[NSAttributedString alloc] initWithString:placeholder attributes:@{NSForegroundColorAttributeName:[UIColor colorWithWhite:1 alpha:.48]}];
    return f;
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField { [self sendMessage]; return YES; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.messages.count; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"bubble"];
    if (!cell) { cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"bubble"]; cell.backgroundColor = UIColor.clearColor; cell.textLabel.numberOfLines = 0; cell.detailTextLabel.numberOfLines = 0; }
    NSDictionary *m = self.messages[indexPath.row];
    BOOL user = [m[@"role"] isEqualToString:@"user"];
    cell.textLabel.text = user ? @"BẠN" : @"GEMINI";
    cell.textLabel.textColor = user ? [UIColor colorWithRed:.72 green:.78 blue:1 alpha:1] : [UIColor colorWithRed:.75 green:.62 blue:1 alpha:1];
    cell.textLabel.font = [UIFont boldSystemFontOfSize:10];
    cell.detailTextLabel.text = m[@"text"]; cell.detailTextLabel.textColor = UIColor.whiteColor;
    cell.detailTextLabel.font = [UIFont systemFontOfSize:15]; cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}
- (void)persist {
    [[NSUserDefaults standardUserDefaults] setObject:self.messages forKey:@"chatHistory"];
    [[NSUserDefaults standardUserDefaults] setObject:self.apiField.text ?: @"" forKey:@"apiKey"];
    [[NSUserDefaults standardUserDefaults] setObject:self.modelField.text ?: @"gemini-2.5-flash" forKey:@"model"];
}
- (void)clearChat { [self.messages removeAllObjects]; [self persist]; [self.table reloadData]; }
- (void)sendMessage {
    NSString *prompt = [self.messageField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *key = [self.apiField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *model = (self.modelField.text.length ? self.modelField.text : @"gemini-2.5-flash");
    if (!prompt.length) return;
    if (!key.length) { self.statusLabel.text = @"Nhập API Key trước nhé."; return; }
    self.messageField.text = @"";
    [self.messages addObject:@{@"role":@"user", @"text":prompt}];
    [self persist]; [self.table reloadData];
    [self.table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.messages.count-1 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    self.statusLabel.text = @"Gemini đang trả lời…"; [self.spinner startAnimating];
    NSMutableArray *contents = [NSMutableArray array];
    for (NSDictionary *m in self.messages) {
        [contents addObject:@{@"role":[m[@"role"] isEqual:@"assistant"] ? @"model" : @"user",
                              @"parts":@[@{@"text":m[@"text"]}]}];
    }
    NSDictionary *body = @{@"contents":contents, @"generationConfig":@{@"temperature":@0.7, @"maxOutputTokens":@2048}};
    NSData *data = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
    NSString *urlString = [NSString stringWithFormat:@"https://generativelanguage.googleapis.com/v1beta/models/%@:generateContent", model];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:[urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]]]];
    request.HTTPMethod = @"POST"; request.HTTPBody = data; request.timeoutInterval = 90;
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:key forHTTPHeaderField:@"x-goog-api-key"];
    [[[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *responseData, NSURLResponse *response, NSError *error) {
        NSString *answer = nil; NSString *failure = nil;
        if (error) failure = error.localizedDescription;
        else {
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:responseData options:NSJSONReadingMutableContainers error:nil];
            NSArray *parts = json[@"candidates"][0][@"content"][@"parts"];
            NSMutableArray *chunks = [NSMutableArray array];
            for (NSDictionary *part in parts) if ([part[@"text"] isKindOfClass:NSString.class]) [chunks addObject:part[@"text"]];
            answer = [chunks componentsJoinedByString:@"\n"];
            if (!answer.length) failure = json[@"error"][@"message"] ?: @"Gemini không trả về nội dung. Kiểm tra model/API Key.";
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.spinner stopAnimating];
            if (answer.length) {
                [self.messages addObject:@{@"role":@"assistant", @"text":answer}];
                self.statusLabel.text = @"Đã kết nối Gemini";
            } else {
                [self.messages addObject:@{@"role":@"assistant", @"text":[NSString stringWithFormat:@"Lỗi: %@", failure ?: @"Không rõ lỗi"]}];
                self.statusLabel.text = @"Có lỗi kết nối";
            }
            [self persist]; [self.table reloadData];
            if (self.messages.count) [self.table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.messages.count-1 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        });
    }] resume];
}
@end
