#import <AppKit/AppKit.h>

static BOOL IsCJK(UniChar c) {
    return (c >= 0x3400 && c <= 0x4DBF) ||
        (c >= 0x4E00 && c <= 0x9FFF) ||
        (c >= 0xF900 && c <= 0xFAFF);
}

static BOOL IsToneMark(NSString *glyph) {
    return [glyph isEqualToString:@"ˊ"] ||
        [glyph isEqualToString:@"ˇ"] ||
        [glyph isEqualToString:@"ˋ"] ||
        [glyph isEqualToString:@"˙"];
}

static NSDictionary<NSString *, NSString *> *AccentMap(void) {
    static NSDictionary<NSString *, NSString *> *map;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        map = @{
            @"ā": @"a1", @"á": @"a2", @"ǎ": @"a3", @"à": @"a4",
            @"ē": @"e1", @"é": @"e2", @"ě": @"e3", @"è": @"e4",
            @"ī": @"i1", @"í": @"i2", @"ǐ": @"i3", @"ì": @"i4",
            @"ō": @"o1", @"ó": @"o2", @"ǒ": @"o3", @"ò": @"o4",
            @"ū": @"u1", @"ú": @"u2", @"ǔ": @"u3", @"ù": @"u4",
            @"ǖ": @"v1", @"ǘ": @"v2", @"ǚ": @"v3", @"ǜ": @"v4",
            @"ü": @"v",  @"ń": @"n2", @"ň": @"n3", @"ǹ": @"n4",
            @"ḿ": @"m2"
        };
    });
    return map;
}

static NSDictionary<NSString *, NSString *> *FinalMap(void) {
    static NSDictionary<NSString *, NSString *> *map;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        map = @{
            @"a": @"ㄚ", @"o": @"ㄛ", @"e": @"ㄜ", @"ai": @"ㄞ", @"ei": @"ㄟ",
            @"ao": @"ㄠ", @"ou": @"ㄡ", @"an": @"ㄢ", @"en": @"ㄣ",
            @"ang": @"ㄤ", @"eng": @"ㄥ", @"er": @"ㄦ",
            @"i": @"ㄧ", @"ia": @"ㄧㄚ", @"ie": @"ㄧㄝ", @"iao": @"ㄧㄠ",
            @"iu": @"ㄧㄡ", @"ian": @"ㄧㄢ", @"in": @"ㄧㄣ", @"iang": @"ㄧㄤ",
            @"ing": @"ㄧㄥ", @"iong": @"ㄩㄥ",
            @"u": @"ㄨ", @"ua": @"ㄨㄚ", @"uo": @"ㄨㄛ", @"uai": @"ㄨㄞ",
            @"ui": @"ㄨㄟ", @"uan": @"ㄨㄢ", @"un": @"ㄨㄣ", @"uang": @"ㄨㄤ",
            @"ong": @"ㄨㄥ",
            @"v": @"ㄩ", @"ve": @"ㄩㄝ", @"van": @"ㄩㄢ", @"vn": @"ㄩㄣ"
        };
    });
    return map;
}

static NSDictionary<NSString *, NSString *> *InitialMap(void) {
    static NSDictionary<NSString *, NSString *> *map;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        map = @{
            @"b": @"ㄅ", @"p": @"ㄆ", @"m": @"ㄇ", @"f": @"ㄈ",
            @"d": @"ㄉ", @"t": @"ㄊ", @"n": @"ㄋ", @"l": @"ㄌ",
            @"g": @"ㄍ", @"k": @"ㄎ", @"h": @"ㄏ",
            @"j": @"ㄐ", @"q": @"ㄑ", @"x": @"ㄒ",
            @"zh": @"ㄓ", @"ch": @"ㄔ", @"sh": @"ㄕ", @"r": @"ㄖ",
            @"z": @"ㄗ", @"c": @"ㄘ", @"s": @"ㄙ"
        };
    });
    return map;
}

static NSDictionary<NSString *, NSString *> *WholeSyllableMap(void) {
    static NSDictionary<NSString *, NSString *> *map;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        map = @{
            @"zhi": @"ㄓ", @"chi": @"ㄔ", @"shi": @"ㄕ", @"ri": @"ㄖ",
            @"zi": @"ㄗ", @"ci": @"ㄘ", @"si": @"ㄙ",
            @"yi": @"ㄧ", @"ya": @"ㄧㄚ", @"yo": @"ㄧㄛ", @"ye": @"ㄧㄝ",
            @"yao": @"ㄧㄠ", @"you": @"ㄧㄡ", @"yan": @"ㄧㄢ",
            @"yin": @"ㄧㄣ", @"yang": @"ㄧㄤ", @"ying": @"ㄧㄥ",
            @"yong": @"ㄩㄥ",
            @"wu": @"ㄨ", @"wa": @"ㄨㄚ", @"wo": @"ㄨㄛ", @"wai": @"ㄨㄞ",
            @"wei": @"ㄨㄟ", @"wan": @"ㄨㄢ", @"wen": @"ㄨㄣ",
            @"wang": @"ㄨㄤ", @"weng": @"ㄨㄥ",
            @"yu": @"ㄩ", @"yue": @"ㄩㄝ", @"yuan": @"ㄩㄢ", @"yun": @"ㄩㄣ"
        };
    });
    return map;
}

static NSString *NormalizePinyin(NSString *pinyin, NSInteger *tone) {
    NSMutableString *result = [NSMutableString string];
    *tone = 5;

    NSDictionary<NSString *, NSString *> *accentMap = AccentMap();
    NSString *lower = [[pinyin lowercaseString] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];

    for (NSUInteger i = 0; i < [lower length]; i++) {
        NSString *glyph = [lower substringWithRange:NSMakeRange(i, 1)];
        NSString *replacement = accentMap[glyph];
        if (replacement) {
            NSString *base = [replacement substringToIndex:1];
            [result appendString:base];
            if ([replacement length] > 1) {
                *tone = [[replacement substringFromIndex:1] integerValue];
            }
        } else if ([glyph rangeOfCharacterFromSet:[NSCharacterSet letterCharacterSet]].location != NSNotFound) {
            [result appendString:glyph];
        }
    }

    return result;
}

static NSString *ToneMark(NSInteger tone) {
    switch (tone) {
        case 2: return @"ˊ";
        case 3: return @"ˇ";
        case 4: return @"ˋ";
        case 5: return @"˙";
        default: return @"";
    }
}

static NSString *ZhuyinBodyForSyllable(NSString *syllable) {
    NSString *whole = WholeSyllableMap()[syllable];
    if (whole) {
        return whole;
    }

    NSString *initial = @"";
    NSString *final = syllable;

    for (NSString *candidate in @[@"zh", @"ch", @"sh"]) {
        if ([syllable hasPrefix:candidate]) {
            initial = InitialMap()[candidate];
            final = [syllable substringFromIndex:[candidate length]];
            break;
        }
    }

    if ([initial length] == 0 && [syllable length] > 0) {
        NSString *candidate = [syllable substringToIndex:1];
        NSString *mapped = InitialMap()[candidate];
        if (mapped) {
            initial = mapped;
            final = [syllable substringFromIndex:1];
        }
    }

    if (([initial isEqualToString:@"ㄐ"] || [initial isEqualToString:@"ㄑ"] || [initial isEqualToString:@"ㄒ"]) &&
        ([final isEqualToString:@"u"] || [final isEqualToString:@"ue"] || [final isEqualToString:@"uan"] || [final isEqualToString:@"un"])) {
        final = [@"v" stringByAppendingString:[final substringFromIndex:1]];
    }

    NSString *finalZhuyin = FinalMap()[final];
    if (!finalZhuyin) {
        return syllable;
    }

    return [initial stringByAppendingString:finalZhuyin];
}

static NSString *PinyinForCharacter(NSString *character) {
    NSMutableString *mutable = [character mutableCopy];
    if (!CFStringTransform((__bridge CFMutableStringRef)mutable, NULL, kCFStringTransformMandarinLatin, false)) {
        return @"";
    }
    return mutable;
}

static NSString *ZhuyinForCharacter(NSString *character) {
    NSInteger tone = 5;
    NSString *syllable = NormalizePinyin(PinyinForCharacter(character), &tone);
    if ([syllable length] == 0) {
        return @"";
    }

    return [ZhuyinBodyForSyllable(syllable) stringByAppendingString:ToneMark(tone)];
}

static void DrawText(NSString *text, CGFloat x, CGFloat y, NSFont *font, NSColor *color) {
    NSDictionary *attrs = @{
        NSFontAttributeName: font,
        NSForegroundColorAttributeName: color
    };
    [text drawAtPoint:NSMakePoint(x, y) withAttributes:attrs];
}

static CGFloat TextWidth(NSString *text, NSFont *font) {
    return [text sizeWithAttributes:@{NSFontAttributeName: font}].width;
}

static void DrawRubyGlyph(NSString *glyph, CGFloat x, CGFloat y, NSFont *font, NSColor *color) {
    if ([glyph isEqualToString:@"ㄧ"]) {
        [color setStroke];
        NSBezierPath *path = [NSBezierPath bezierPath];
        CGFloat centerY = y + font.pointSize * 0.45;
        CGFloat leftX = x + font.pointSize * 0.1;
        CGFloat rightX = x + font.pointSize * 0.9;
        [path moveToPoint:NSMakePoint(leftX, centerY)];
        [path lineToPoint:NSMakePoint(rightX, centerY)];
        [path setLineWidth:2.0];
        [path stroke];
        return;
    }

    DrawText(glyph, x, y, font, color);
}

static void SplitZhuyin(NSString *zhuyin, NSMutableArray<NSString *> *letters, NSString **tone) {
    *tone = @"";
    for (NSUInteger i = 0; i < [zhuyin length]; i++) {
        NSString *glyph = [zhuyin substringWithRange:NSMakeRange(i, 1)];
        if (IsToneMark(glyph)) {
            *tone = glyph;
        } else {
            [letters addObject:glyph];
        }
    }
}

static void DrawRuby(NSString *zhuyin, CGFloat x, CGFloat y, CGFloat bodyHeight, NSFont *font, NSColor *color) {
    NSMutableArray<NSString *> *letters = [NSMutableArray array];
    NSString *tone = @"";
    SplitZhuyin(zhuyin, letters, &tone);

    CGFloat lineHeight = font.pointSize + 3.0;
    CGFloat totalHeight = (CGFloat)[letters count] * lineHeight;
    CGFloat topY = y + (bodyHeight + totalHeight) / 2.0 - lineHeight;

    for (NSUInteger i = 0; i < [letters count]; i++) {
        DrawRubyGlyph(letters[i], x, topY - (CGFloat)i * lineHeight, font, color);
    }

    if ([tone length] > 0) {
        if ([tone isEqualToString:@"˙"]) {
            DrawText(tone, x + 1.0, topY + lineHeight - 6.0, font, color);
        } else {
            CGFloat toneY = topY - MAX(0, (CGFloat)[letters count] - 1.0) * lineHeight / 2.0;
            DrawText(tone, x + font.pointSize, toneY, font, color);
        }
    }
}

static NSArray<NSString *> *LinesFromText(NSString *text) {
    NSString *normalized = [[text stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"] stringByReplacingOccurrencesOfString:@"\r" withString:@"\n"];
    NSArray<NSString *> *lines = [normalized componentsSeparatedByString:@"\n"];
    if ([[lines lastObject] length] == 0 && [lines count] > 1) {
        return [lines subarrayWithRange:NSMakeRange(0, [lines count] - 1)];
    }
    return lines;
}

static CGFloat WidthForLine(NSString *line, NSFont *bodyFont, NSFont *rubyFont) {
    CGFloat width = 0.0;
    CGFloat cjkAdvance = bodyFont.pointSize * 1.58;
    CGFloat rubyColumn = rubyFont.pointSize * 1.7;

    for (NSUInteger i = 0; i < [line length]; i++) {
        UniChar c = [line characterAtIndex:i];
        NSString *glyph = [line substringWithRange:NSMakeRange(i, 1)];
        if (IsCJK(c)) {
            width += cjkAdvance + rubyColumn;
        } else if (c == '\t') {
            width += bodyFont.pointSize * 2.0;
        } else {
            width += MAX(TextWidth(glyph, bodyFont), bodyFont.pointSize * 0.45);
        }
    }

    return width;
}

static void DrawLine(NSString *line, CGFloat x, CGFloat y, NSFont *bodyFont, NSFont *rubyFont, NSColor *bodyColor, NSColor *rubyColor) {
    CGFloat cursor = x;
    CGFloat cjkAdvance = bodyFont.pointSize * 1.58;
    CGFloat rubyGap = 2.0;

    for (NSUInteger i = 0; i < [line length]; i++) {
        UniChar c = [line characterAtIndex:i];
        NSString *glyph = [line substringWithRange:NSMakeRange(i, 1)];

        if (IsCJK(c)) {
            NSString *zhuyin = ZhuyinForCharacter(glyph);
            DrawText(glyph, cursor, y, bodyFont, bodyColor);
            DrawRuby(zhuyin, cursor + bodyFont.pointSize + rubyGap, y + 1.0, bodyFont.pointSize, rubyFont, rubyColor);
            cursor += cjkAdvance + rubyFont.pointSize * 1.7;
        } else if (c == '\t') {
            cursor += bodyFont.pointSize * 2.0;
        } else {
            DrawText(glyph, cursor, y, bodyFont, bodyColor);
            cursor += MAX(TextWidth(glyph, bodyFont), bodyFont.pointSize * 0.45);
        }
    }
}

static void PrintUsage(const char *programName) {
    fprintf(stderr, "Usage: %s <input.txt>\n", programName);
    fprintf(stderr, "Generates output-yyyymmdd-random.jpg in the current directory.\n");
}

static NSString *RandomString(NSUInteger length) {
    static NSString *characters = @"abcdefghijklmnopqrstuvwxyz0123456789";
    NSMutableString *result = [NSMutableString stringWithCapacity:length];

    for (NSUInteger i = 0; i < length; i++) {
        uint32_t index = arc4random_uniform((uint32_t)[characters length]);
        [result appendString:[characters substringWithRange:NSMakeRange(index, 1)]];
    }

    return result;
}

static NSString *GeneratedOutputPath(void) {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"yyyyMMdd";
    NSString *date = [formatter stringFromDate:[NSDate date]];
    NSFileManager *fileManager = [NSFileManager defaultManager];

    for (NSUInteger attempt = 0; attempt < 100; attempt++) {
        NSString *path = [NSString stringWithFormat:@"output-%@-%@.jpg", date, RandomString(8)];
        if (![fileManager fileExistsAtPath:path]) {
            return path;
        }
    }

    return [NSString stringWithFormat:@"output-%@-%@.jpg", date, RandomString(12)];
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc != 2) {
            PrintUsage(argv[0]);
            return 2;
        }

        NSString *sourcePath = [NSString stringWithUTF8String:argv[1]];
        if ([sourcePath length] == 0) {
            fprintf(stderr, "Input path cannot be empty.\n");
            PrintUsage(argv[0]);
            return 2;
        }

        BOOL isDirectory = NO;
        NSFileManager *fileManager = [NSFileManager defaultManager];
        if (![fileManager fileExistsAtPath:sourcePath isDirectory:&isDirectory]) {
            fprintf(stderr, "Input file does not exist: %s\n", [sourcePath UTF8String]);
            return 1;
        }

        if (isDirectory) {
            fprintf(stderr, "Input path must be a file, not a directory: %s\n", [sourcePath UTF8String]);
            return 1;
        }

        NSString *outputPath = GeneratedOutputPath();

        NSError *error = nil;
        NSString *source = [NSString stringWithContentsOfFile:sourcePath encoding:NSUTF8StringEncoding error:&error];
        if (!source) {
            fprintf(stderr, "Failed to read %s: %s\n", [sourcePath UTF8String], [[error localizedDescription] UTF8String]);
            return 1;
        }

        NSArray<NSString *> *lines = LinesFromText(source);
        NSFont *bodyFont = [NSFont fontWithName:@"STHeiti" size:42] ?: [NSFont systemFontOfSize:42 weight:NSFontWeightRegular];
        NSFont *rubyFont = [NSFont fontWithName:@"STHeiti" size:13] ?: [NSFont systemFontOfSize:13 weight:NSFontWeightRegular];
        NSColor *bodyColor = [NSColor blackColor];
        NSColor *rubyColor = [NSColor colorWithCalibratedRed:0.0 green:0.48 blue:0.55 alpha:1.0];

        CGFloat marginX = 70.0;
        CGFloat marginY = 65.0;
        CGFloat lineHeight = 78.0;
        CGFloat maxLineWidth = 0.0;
        for (NSString *line in lines) {
            maxLineWidth = MAX(maxLineWidth, WidthForLine(line, bodyFont, rubyFont));
        }

        CGFloat imageWidth = MAX(900.0, ceil(maxLineWidth + marginX * 2.0));
        CGFloat imageHeight = MAX(520.0, ceil(marginY * 2.0 + lineHeight * MAX(1, [lines count])));

        NSImage *image = [[NSImage alloc] initWithSize:NSMakeSize(imageWidth, imageHeight)];
        [image lockFocus];

        [[NSColor colorWithCalibratedRed:0.98 green:0.98 blue:0.94 alpha:1.0] setFill];
        NSRectFill(NSMakeRect(0, 0, imageWidth, imageHeight));

        [[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:0.83 alpha:1.0] setFill];
        NSBezierPath *paper = [NSBezierPath bezierPathWithRoundedRect:NSMakeRect(28, 28, imageWidth - 56, imageHeight - 56) xRadius:10 yRadius:10];
        [paper fill];
        [[NSColor blackColor] setStroke];
        [paper setLineWidth:2.5];
        [paper stroke];

        CGFloat firstY = imageHeight - marginY - bodyFont.pointSize;
        for (NSUInteger i = 0; i < [lines count]; i++) {
            DrawLine(lines[i], marginX, firstY - (CGFloat)i * lineHeight, bodyFont, rubyFont, bodyColor, rubyColor);
        }

        [image unlockFocus];

        NSData *tiffData = [image TIFFRepresentation];
        NSBitmapImageRep *bitmap = [NSBitmapImageRep imageRepWithData:tiffData];
        NSData *jpgData = [bitmap representationUsingType:NSBitmapImageFileTypeJPEG properties:@{NSImageCompressionFactor: @0.94}];
        if (![jpgData writeToFile:outputPath atomically:YES]) {
            fprintf(stderr, "Failed to write %s\n", [outputPath UTF8String]);
            return 1;
        }

        printf("Generated %s\n", [outputPath UTF8String]);
    }

    return 0;
}
