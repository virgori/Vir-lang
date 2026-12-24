/*
 * tools/ui_apple/vir_ui_apple.m — Thin macOS Cocoa/AppKit Shell for vir.ui
 * =========================================================================
 * STLB-PLN-0068 Phase 2: Provides ONLY OS-owned capabilities (window lifecycle,
 * event loop, raw input, OS IME via NSTextInputClient, clipboard, HiDPI scale,
 * cursor, native file dialogs, and RGBA framebuffer presentation).
 * All UI widgets, layout, and rendering live 100% in pure Vir (`vir.ui`).
 */

#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct VirRawEvent {
    int64_t kind;
    double a;
    double b;
    int64_t c;
    char text[256];
} VirRawEvent;

@interface VirUiView : NSView <NSTextInputClient> {
@public
    VirRawEvent *queue;
    size_t queueCount;
    size_t queueCapacity;
    NSRect imeRect;
    NSMutableString *markedText;
    BOOL closeRequested;
}
- (void)pushEvent:(VirRawEvent)ev;
- (BOOL)popEvent:(VirRawEvent *)outEv;
@end

@implementation VirUiView

- (instancetype)initWithFrame:(NSRect)frameRect {
    self = [super initWithFrame:frameRect];
    if (self) {
        self.wantsLayer = YES;
        self.layer.contentsGravity = kCAGravityResize;
        queueCapacity = 64;
        queueCount = 0;
        queue = (VirRawEvent *)calloc(queueCapacity, sizeof(VirRawEvent));
        imeRect = NSMakeRect(0, 0, 1, 20);
        markedText = [[NSMutableString alloc] init];
        closeRequested = NO;
    }
    return self;
}

- (void)dealloc {
    free(queue);
    [markedText release];
    [super dealloc];
}

- (BOOL)isFlipped {
    return YES;
}

- (BOOL)acceptsFirstResponder {
    return YES;
}

- (void)pushEvent:(VirRawEvent)ev {
    if (queueCount >= queueCapacity) {
        size_t newCap = queueCapacity * 2;
        VirRawEvent *next = (VirRawEvent *)realloc(queue, newCap * sizeof(VirRawEvent));
        if (!next) return;
        queue = next;
        queueCapacity = newCap;
    }
    queue[queueCount++] = ev;
}

- (BOOL)popEvent:(VirRawEvent *)outEv {
    if (queueCount == 0) return NO;
    *outEv = queue[0];
    if (queueCount > 1) {
        memmove(&queue[0], &queue[1], (queueCount - 1) * sizeof(VirRawEvent));
    }
    queueCount--;
    return YES;
}

- (void)mouseMoved:(NSEvent *)event {
    NSPoint p = [self convertPoint:[event locationInWindow] fromView:nil];
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 3; /* PointerMoved */
    ev.a = p.x;
    ev.b = p.y;
    [self pushEvent:ev];
}

- (void)mouseDown:(NSEvent *)event {
    NSPoint p = [self convertPoint:[event locationInWindow] fromView:nil];
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 4; /* PointerDown */
    ev.a = p.x;
    ev.b = p.y;
    ev.c = 1; /* Left */
    [self pushEvent:ev];
}

- (void)mouseUp:(NSEvent *)event {
    NSPoint p = [self convertPoint:[event locationInWindow] fromView:nil];
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 5; /* PointerUp */
    ev.a = p.x;
    ev.b = p.y;
    ev.c = 1;
    [self pushEvent:ev];
}

- (void)scrollWheel:(NSEvent *)event {
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 6; /* ScrollWheel */
    ev.a = [event scrollingDeltaX];
    ev.b = [event scrollingDeltaY];
    [self pushEvent:ev];
}

- (void)keyDown:(NSEvent *)event {
    [self interpretKeyEvents:@[event]];
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 7; /* KeyDown */
    unsigned short code = [event keyCode];
    int64_t mapped = 0;
    if (code == 36) mapped = 1;       /* Enter */
    else if (code == 53) mapped = 2;  /* Escape */
    else if (code == 51) mapped = 3;  /* Backspace */
    else if (code == 117) mapped = 4; /* Delete */
    else if (code == 48) mapped = 5;  /* Tab */
    else if (code == 49) mapped = 6;  /* Space */
    else if (code == 126) mapped = 7; /* Up */
    else if (code == 125) mapped = 8; /* Down */
    else if (code == 123) mapped = 9; /* Left */
    else if (code == 124) mapped = 10;/* Right */
    ev.c = mapped;
    [self pushEvent:ev];
}

/* NSTextInputClient for native macOS IME (Vietnamese/CJK) */
- (void)insertText:(id)string replacementRange:(NSRange)replacementRange {
    (void)replacementRange;
    NSString *str = [string isKindOfClass:[NSAttributedString class]]
        ? [(NSAttributedString *)string string]
        : (NSString *)string;
    [markedText setString:@""];
    if (str && [str length] > 0) {
        VirRawEvent ev;
        memset(&ev, 0, sizeof(ev));
        ev.kind = 9; /* TextInput */
        const char *utf8 = [str UTF8String];
        if (utf8) {
            strncpy(ev.text, utf8, sizeof(ev.text) - 1);
        }
        [self pushEvent:ev];
    }
}

- (void)setMarkedText:(id)string selectedRange:(NSRange)selectedRange replacementRange:(NSRange)replacementRange {
    (void)selectedRange;
    (void)replacementRange;
    NSString *str = [string isKindOfClass:[NSAttributedString class]]
        ? [(NSAttributedString *)string string]
        : (NSString *)string;
    [markedText setString:(str ? str : @"")];
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 10; /* ImeUpdate */
    const char *utf8 = [markedText UTF8String];
    if (utf8) {
        strncpy(ev.text, utf8, sizeof(ev.text) - 1);
    }
    [self pushEvent:ev];
}

- (void)unmarkText {
    [markedText setString:@""];
}

- (NSRange)selectedRange { return NSMakeRange(NSNotFound, 0); }
- (NSRange)markedRange {
    return [markedText length] > 0 ? NSMakeRange(0, [markedText length]) : NSMakeRange(NSNotFound, 0);
}
- (BOOL)hasMarkedText { return [markedText length] > 0; }
- (NSAttributedString *)attributedSubstringForProposedRange:(NSRange)range actualRange:(NSRangePointer)actualRange {
    (void)range; (void)actualRange; return nil;
}
- (NSArray<NSAttributedStringKey> *)validAttributesForMarkedText { return @[]; }
- (NSRect)firstRectForCharacterRange:(NSRange)range actualRange:(NSRangePointer)actualRange {
    (void)range; (void)actualRange;
    NSRect inWindow = [self convertRect:imeRect toView:nil];
    return [self.window convertRectToScreen:inWindow];
}
- (NSUInteger)characterIndexForPoint:(NSPoint)point { (void)point; return 0; }
- (void)doCommandBySelector:(SEL)selector { (void)selector; }

@end

@interface VirWindowDelegate : NSObject <NSWindowDelegate> {
@public
    VirUiView *view;
}
@end

@implementation VirWindowDelegate
- (void)windowDidResize:(NSNotification *)notification {
    NSWindow *win = (NSWindow *)[notification object];
    NSRect content = [[win contentView] bounds];
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 1; /* WindowResized */
    ev.a = content.size.width;
    ev.b = content.size.height;
    [view pushEvent:ev];
}

- (void)windowDidChangeBackingProperties:(NSNotification *)notification {
    NSWindow *win = (NSWindow *)[notification object];
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 2; /* ScaleFactorChanged */
    ev.a = [win backingScaleFactor];
    [view pushEvent:ev];
}

- (BOOL)windowShouldClose:(NSWindow *)sender {
    (void)sender;
    VirRawEvent ev;
    memset(&ev, 0, sizeof(ev));
    ev.kind = 12; /* CloseRequested */
    [view pushEvent:ev];
    view->closeRequested = YES;
    return NO;
}
@end

typedef struct VirUiWindowHandle {
    NSWindow *window;
    VirUiView *view;
    VirWindowDelegate *delegate;
} VirUiWindowHandle;

int64_t vir_ui_is_available(void) {
    return 1;
}

void *vir_ui_app_create(void) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        return (void *)app;
    }
}

void *vir_ui_window_open(
    void *appPtr,
    const char *titleUtf8,
    double width,
    double height,
    double minWidth,
    double minHeight,
    int64_t isResizable
) {
    (void)appPtr;
    @autoreleasepool {
        NSUInteger style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable;
        if (isResizable) {
            style |= NSWindowStyleMaskResizable;
        }
        NSRect frame = NSMakeRect(100, 100, width > 0 ? width : 800, height > 0 ? height : 600);
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame
                                                       styleMask:style
                                                         backing:NSBackingStoreBuffered
                                                           defer:NO];
        if (!window) return NULL;
        [window setAppearance:[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua]];
        [window setBackgroundColor:[NSColor colorWithSRGBRed:15.0/255.0 green:23.0/255.0 blue:42.0/255.0 alpha:1.0]];
        if (titleUtf8) {
            [window setTitle:[NSString stringWithUTF8String:titleUtf8]];
        }
        if (minWidth > 0 && minHeight > 0) {
            [window setContentMinSize:NSMakeSize(minWidth, minHeight)];
        }
        [window setAcceptsMouseMovedEvents:YES];

        VirUiView *view = [[VirUiView alloc] initWithFrame:NSMakeRect(0, 0, frame.size.width, frame.size.height)];
        VirWindowDelegate *delegate = [[VirWindowDelegate alloc] init];
        delegate->view = view;
        [window setDelegate:delegate];
        [window setContentView:view];
        [window makeFirstResponder:view];
        [window center];
        [window makeKeyAndOrderFront:nil];
        [[NSApplication sharedApplication] activateIgnoringOtherApps:YES];

        VirUiWindowHandle *handle = (VirUiWindowHandle *)calloc(1, sizeof(VirUiWindowHandle));
        handle->window = window;
        handle->view = view;
        handle->delegate = delegate;
        return (void *)handle;
    }
}

void vir_ui_window_set_title(void *winPtr, const char *titleUtf8) {
    if (!winPtr || !titleUtf8) return;
    @autoreleasepool {
        VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
        [h->window setTitle:[NSString stringWithUTF8String:titleUtf8]];
    }
}

void vir_ui_window_set_cursor(void *winPtr, int64_t cursorKind) {
    (void)winPtr;
    @autoreleasepool {
        if (cursorKind == 1) [[NSCursor pointingHandCursor] set];
        else if (cursorKind == 2) [[NSCursor IBeamCursor] set];
        else if (cursorKind == 3) [[NSCursor resizeLeftRightCursor] set];
        else if (cursorKind == 4) [[NSCursor resizeUpDownCursor] set];
        else [[NSCursor arrowCursor] set];
    }
}

double vir_ui_window_scale_factor(void *winPtr) {
    if (!winPtr) return 1.0;
    @autoreleasepool {
        VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
        CGFloat scale = [h->window backingScaleFactor];
        return scale > 0 ? (double)scale : 1.0;
    }
}

int64_t vir_ui_window_width(void *winPtr) {
    if (!winPtr) return 0;
    @autoreleasepool {
        VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
        return (int64_t)([[h->window contentView] bounds].size.width + 0.5);
    }
}

int64_t vir_ui_window_height(void *winPtr) {
    if (!winPtr) return 0;
    @autoreleasepool {
        VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
        return (int64_t)([[h->window contentView] bounds].size.height + 0.5);
    }
}

void vir_ui_window_set_ime_rect(void *winPtr, double x, double y, double width, double height) {
    if (!winPtr) return;
    VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
    h->view->imeRect = NSMakeRect(x, y, width, height);
}

int64_t vir_ui_window_present_rgba(
    void *winPtr,
    const void *rgbaPixels,
    int64_t pixelWidth,
    int64_t pixelHeight,
    int64_t stride
) {
    if (!winPtr || !rgbaPixels || pixelWidth <= 0 || pixelHeight <= 0 || stride <= 0) return 0;
    @autoreleasepool {
        VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
        size_t byteCount = (size_t)stride * (size_t)pixelHeight;
        CFDataRef data = CFDataCreate(kCFAllocatorDefault, (const UInt8 *)rgbaPixels, (CFIndex)byteCount);
        if (!data) return 0;
        CGDataProviderRef provider = CGDataProviderCreateWithCFData(data);
        CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
        CGImageRef image = CGImageCreate(
            (size_t)pixelWidth,
            (size_t)pixelHeight,
            8,
            32,
            (size_t)stride,
            colorSpace,
            kCGBitmapByteOrder32Big | kCGImageAlphaPremultipliedLast,
            provider,
            NULL,
            false,
            kCGRenderingIntentDefault
        );
        CGColorSpaceRelease(colorSpace);
        CGDataProviderRelease(provider);
        CFRelease(data);
        if (!image) return 0;

        h->view.layer.contentsScale = [h->window backingScaleFactor];
        h->view.layer.contents = (id)image;
        CGImageRelease(image);
        return 1;
    }
}

int64_t vir_ui_poll_event(
    void *winPtr,
    int64_t *outKind,
    int64_t *outAMilli,
    int64_t *outBMilli,
    int64_t *outC,
    char *outTextBuf,
    int64_t maxTextLen
) {
    if (!winPtr) return 0;
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
        NSDate *waitUntil = (h->view->queueCount > 0)
            ? [NSDate distantPast]
            : [NSDate dateWithTimeIntervalSinceNow:0.008];
        NSEvent *nsEv = [app nextEventMatchingMask:NSEventMaskAny
                                         untilDate:waitUntil
                                            inMode:NSDefaultRunLoopMode
                                           dequeue:YES];
        while (nsEv != nil) {
            [app sendEvent:nsEv];
            nsEv = [app nextEventMatchingMask:NSEventMaskAny
                                    untilDate:[NSDate distantPast]
                                       inMode:NSDefaultRunLoopMode
                                      dequeue:YES];
        }
        VirRawEvent ev;
        if (![h->view popEvent:&ev]) return 0;
        if (outKind) *outKind = ev.kind;
        if (outAMilli) *outAMilli = (int64_t)(ev.a * 1000.0);
        if (outBMilli) *outBMilli = (int64_t)(ev.b * 1000.0);
        if (outC) *outC = ev.c;
        if (outTextBuf && maxTextLen > 0) {
            strncpy(outTextBuf, ev.text, (size_t)maxTextLen - 1);
            outTextBuf[maxTextLen - 1] = '\0';
        }
        return 1;
    }
}

int64_t vir_ui_clipboard_read(char *outBuf, int64_t maxLen) {
    if (!outBuf || maxLen <= 0) return 0;
    @autoreleasepool {
        NSPasteboard *pb = [NSPasteboard generalPasteboard];
        NSString *str = [pb stringForType:NSPasteboardTypeString];
        if (!str) {
            outBuf[0] = '\0';
            return 0;
        }
        const char *utf8 = [str UTF8String];
        if (!utf8) {
            outBuf[0] = '\0';
            return 0;
        }
        size_t len = strlen(utf8);
        if ((int64_t)len >= maxLen) len = (size_t)(maxLen - 1);
        memcpy(outBuf, utf8, len);
        outBuf[len] = '\0';
        return (int64_t)len;
    }
}

int64_t vir_ui_clipboard_write(const char *textUtf8) {
    if (!textUtf8) return 0;
    @autoreleasepool {
        NSPasteboard *pb = [NSPasteboard generalPasteboard];
        [pb clearContents];
        NSString *str = [NSString stringWithUTF8String:textUtf8];
        return [pb setString:(str ? str : @"") forType:NSPasteboardTypeString] ? 1 : 0;
    }
}

int64_t vir_ui_open_file_dialog(const char *titleUtf8, char *outPathBuf, int64_t maxLen) {
    if (!outPathBuf || maxLen <= 0) return 0;
    @autoreleasepool {
        NSOpenPanel *panel = [NSOpenPanel openPanel];
        if (titleUtf8) [panel setTitle:[NSString stringWithUTF8String:titleUtf8]];
        [panel setCanChooseFiles:YES];
        [panel setCanChooseDirectories:NO];
        [panel setAllowsMultipleSelection:NO];
        if ([panel runModal] != NSModalResponseOK) return 0;
        NSURL *url = [[panel URLs] firstObject];
        if (!url) return 0;
        const char *utf8 = [[url path] UTF8String];
        if (!utf8) return 0;
        size_t len = strlen(utf8);
        if ((int64_t)len >= maxLen) len = (size_t)(maxLen - 1);
        memcpy(outPathBuf, utf8, len);
        outPathBuf[len] = '\0';
        return (int64_t)len;
    }
}

int64_t vir_ui_save_file_dialog(const char *titleUtf8, const char *defaultNameUtf8, char *outPathBuf, int64_t maxLen) {
    if (!outPathBuf || maxLen <= 0) return 0;
    @autoreleasepool {
        NSSavePanel *panel = [NSSavePanel savePanel];
        if (titleUtf8) [panel setTitle:[NSString stringWithUTF8String:titleUtf8]];
        if (defaultNameUtf8) [panel setNameFieldStringValue:[NSString stringWithUTF8String:defaultNameUtf8]];
        if ([panel runModal] != NSModalResponseOK) return 0;
        NSURL *url = [panel URL];
        if (!url) return 0;
        const char *utf8 = [[url path] UTF8String];
        if (!utf8) return 0;
        size_t len = strlen(utf8);
        if ((int64_t)len >= maxLen) len = (size_t)(maxLen - 1);
        memcpy(outPathBuf, utf8, len);
        outPathBuf[len] = '\0';
        return (int64_t)len;
    }
}

void vir_ui_window_close(void *winPtr) {
    if (!winPtr) return;
    @autoreleasepool {
        VirUiWindowHandle *h = (VirUiWindowHandle *)winPtr;
        [h->window orderOut:nil];
        [h->window setDelegate:nil];
        [h->window release];
        [h->view release];
        [h->delegate release];
        free(h);
    }
}

void vir_ui_app_quit(void *appPtr) {
    (void)appPtr;
    @autoreleasepool {
        [[NSApplication sharedApplication] stop:nil];
    }
}
