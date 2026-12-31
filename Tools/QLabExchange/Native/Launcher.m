#import <Cocoa/Cocoa.h>
#include <unistd.h>

@interface DropQueue : NSTextField
@property(retain) NSMutableOrderedSet *files;
@end
@implementation DropQueue
- (void)refresh {
    NSMutableArray *names = [NSMutableArray array];
    for (NSURL *url in self.files) [names addObject:url.lastPathComponent];
    self.stringValue = names.count ? [names componentsJoinedByString:@" • "] : @"Arraste os workspaces para cá";
}
- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)sender {
    return NSDragOperationCopy;
}
- (BOOL)performDragOperation:(id<NSDraggingInfo>)sender {
    NSArray *urls = [[sender draggingPasteboard] readObjectsForClasses:@[[NSURL class]]
        options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
    for (NSURL *url in urls)
        if ([@[@"cues", @"qlab4", @"qlab5"] containsObject:url.pathExtension.lowercaseString])
            [self.files addObject:url];
    [self refresh];
    return urls.count > 0;
}
@end

int main(void) {
    @autoreleasepool {
        NSBundle *bundle = [NSBundle mainBundle];
        if (@available(macOS 13.0, *)) {
            const char *ui = [[bundle pathForAuxiliaryExecutable:@"ExchangeUI"] fileSystemRepresentation];
            if (ui) execl(ui, ui, (char *)NULL);
        }
        [NSApplication sharedApplication];
        [NSApp activateIgnoringOtherApps:YES];
        DropQueue *queue = [[DropQueue alloc] initWithFrame:NSMakeRect(0,0,350,85)];
        queue.editable = NO;
        queue.files = [NSMutableOrderedSet orderedSet];
        [queue registerForDraggedTypes:@[NSFilenamesPboardType]];
        NSString *summary = @"";
        while (YES) {
            [queue refresh];
            NSAlert *alert = [NSAlert new];
            alert.messageText = [NSString stringWithFormat:@"QLab Exchange • %lu na fila", (unsigned long)queue.files.count];
            alert.informativeText = summary;
            alert.accessoryView = queue;
            [alert addButtonWithTitle:@"Adicionar…"];
            [alert addButtonWithTitle:@"Escolher base e converter…"];
            [alert addButtonWithTitle:@"Fechar"];
            NSInteger action = [alert runModal];
            if (action == NSAlertThirdButtonReturn) return 0;
            NSOpenPanel *panel = [NSOpenPanel openPanel];
            panel.allowedFileTypes = @[@"cues", @"qlab4", @"qlab5"];
            panel.allowsMultipleSelection = action == NSAlertFirstButtonReturn;
            panel.message = panel.allowsMultipleSelection ? @"Escolha as origens" : @"Escolha uma base da versão de destino";
            if ([panel runModal] != NSFileHandlingPanelOKButton) continue;
            if (action == NSAlertFirstButtonReturn) {
                [queue.files addObjectsFromArray:panel.URLs];
                continue;
            }
            NSMutableString *results = [NSMutableString string];
            for (NSURL *url in [queue.files.array copy]) {
                NSTask *task = [NSTask new];
                task.launchPath = @"/bin/bash";
                task.arguments = @[[bundle pathForResource:@"engine" ofType:@"sh"], @"convert", url.path, panel.URL.path];
                NSPipe *pipe = [NSPipe pipe];
                task.standardOutput = task.standardError = pipe;
                [task launch];
                NSData *data = [[pipe fileHandleForReading] readDataToEndOfFile];
                [task waitUntilExit];
                if (!task.terminationStatus) [queue.files removeObject:url];
                else [results appendFormat:@"%@ — %@\n",url.lastPathComponent,
                      [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding]];
            }
            summary = results.length ? results : @"Cópias salvas junto às origens.";
        }
    }
}
