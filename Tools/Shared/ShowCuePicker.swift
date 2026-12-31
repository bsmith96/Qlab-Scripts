import AppKit

final class CuePickerWindow: NSWindow {
    override var canBecomeMain: Bool { true }
    override var canBecomeKey: Bool { true }
}

// Indices always refer to the original workspace order, even during a search.
struct Picks {
    var order = [Int]()
    var visited = Set<Int>()
    var adding = true
    mutating func begin(_ id: Int) {
        visited.removeAll()
        adding = !order.contains(id)
        visit(id)
    }
    mutating func visit(_ id: Int) {
        guard visited.insert(id).inserted else { return }
        if adding {
            if !order.contains(id) { order.append(id) }
        } else { order.removeAll { $0 == id } }
    }
}

final class CueTable: NSTableView {
    var paint: ((Int, Bool) -> Void)?
    override func mouseDown(with event: NSEvent) {
        guard let window else { return }
        track(event) { window.nextEvent(matching: [.leftMouseDragged, .leftMouseUp]) }
    }
    func track(_ event: NSEvent, nextEvent: () -> NSEvent?) {
        var last = row(at: convert(event.locationInWindow, from: nil))
        guard last >= 0 else { return }
        paint?(last, true)
        while let e = nextEvent() {
            if e.type == .leftMouseUp { break }
            if !visibleRect.contains(convert(e.locationInWindow, from:nil)) { autoscroll(with:e) }
            let next = row(at: convert(e.locationInWindow, from: nil))
            if next < 0 || next == last { continue }
            let step = next > last ? 1 : -1
            for i in stride(from: last + step, through: next, by: step) { paint?(i, false) }
            last = next
        }
    }
}

final class Picker: NSObject, NSTableViewDataSource, NSTableViewDelegate, NSSearchFieldDelegate {
    let rows: [[String]]
    let targets: [String]
    var visible = [Int]()
    var picks = Picks()
    let table = CueTable()
    let status = NSTextField(labelWithString: "")
    let search = NSSearchField()
    let accept = NSButton()
    let again = NSButton()
    let panel = CuePickerWindow(contentRect: NSRect(x:0,y:0,width:730,height:510),
                        styleMask:[.titled,.resizable], backing:.buffered, defer:false)
    init(rows: [[String]], targets: [String]) {
        self.rows = rows
        self.targets = targets
        super.init()
        visible = Array(rows.indices)
        panel.title = targets.isEmpty ? "Select Control Cues" : "Select Media Cues"
        panel.minSize = NSSize(width:550,height:330)
        panel.isReleasedWhenClosed = false
        search.placeholderString = "Search number, type, name or list"
        search.delegate = self
        for (name,w) in [("Order",70),("Number",95),("Type",95),("Name",265),("List",155)] {
            let column = NSTableColumn(identifier:NSUserInterfaceItemIdentifier(name))
            column.title = name
            column.width = CGFloat(w)
            table.addTableColumn(column)
        }
        table.allowsColumnReordering = false
        table.usesAlternatingRowBackgroundColors = true
        table.rowHeight = 26
        table.dataSource = self
        table.delegate = self
        table.paint = { [weak self] row, first in
            guard let self = self else { return }
            let id = self.visible[row]
            if first { self.picks.begin(id) } else { self.picks.visit(id) }
            self.refresh()
        }
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.hasHorizontalScroller = true
        scroll.documentView = table
        scroll.borderType = .bezelBorder
        let cancel = NSButton(title:"Cancel",target:self,action:#selector(cancelPick))
        cancel.keyEquivalent = "\u{1b}"
        let clear = NSButton(title:"Clear",target:self,action:#selector(reset))
        again.title = "Repeat Last"
        again.target = self
        again.action = #selector(repeatLast)
        again.isHidden = targets.isEmpty
        accept.title = "Select"
        accept.target = self
        accept.action = #selector(finish)
        accept.keyEquivalent = "\r"
        let actions = NSStackView(views:[clear,again,NSView(),cancel,accept])
        let hint = NSTextField(labelWithString:"Click or drag to toggle cues. Cues without numbers are hidden.")
        hint.textColor = .secondaryLabelColor
        let stack = NSStackView(views:[search,hint,scroll,status,actions])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        let root = panel.contentView!
        root.addSubview(stack)
        for view in [search,scroll,actions] { view.widthAnchor.constraint(equalTo:stack.widthAnchor).isActive = true }
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo:root.topAnchor,constant:16),
          stack.bottomAnchor.constraint(equalTo:root.bottomAnchor,constant:-16),
          stack.leadingAnchor.constraint(equalTo:root.leadingAnchor,constant:16),
          stack.trailingAnchor.constraint(equalTo:root.trailingAnchor,constant:-16)])
        refresh()
    }
    func numberOfRows(in tableView: NSTableView) -> Int { visible.count }
    func tableView(_ tableView: NSTableView, viewFor column: NSTableColumn?, row: Int) -> NSView? {
        guard let column = column else { return nil }
        let id = visible[row], col = table.tableColumns.firstIndex(of:column)!
        let positions = picks.order.indices.filter { picks.order[$0] == id }.map { String($0+1) }.joined(separator:", ")
        let field = NSTextField(labelWithString: col == 0 ? positions : rows[id][col-1])
        if !positions.isEmpty { field.textColor = .controlAccentColor; field.font = .boldSystemFont(ofSize:13) }
        field.toolTip = field.stringValue
        return field
    }
    func controlTextDidChange(_ obj: Notification) {
        let q = search.stringValue
        visible = rows.indices.filter { q.isEmpty || rows[$0].joined(separator:" ").localizedCaseInsensitiveContains(q) }
        table.reloadData()
    }
    func refresh() {
        let n = picks.order.count
        status.stringValue = "\(n) selected" + (targets.isEmpty ? "" : " of \(targets.count)" + (n < targets.count ? "   ·   Next control: \(targets[n])" : ""))
        accept.isEnabled = n > 0 && (targets.isEmpty || n == targets.count)
        again.isEnabled = n > 0 && n < targets.count
        table.reloadData()
    }
    @objc func reset() { picks = Picks(); refresh() }
    @objc func repeatLast() { if let id = picks.order.last { picks.order.append(id); refresh() } }
    @objc func cancelPick() {
        panel.orderOut(nil)
        NSApp.stop(nil)
    }
    @objc func finish() { print(picks.order.map { String($0+1) }.joined(separator:",")); cancelPick() }
}

func installEditingMenu(_ app: NSApplication) {
    let bar = NSMenu()
    bar.addItem(NSMenuItem())
    let edit = NSMenu(title: "Edit")
    bar.addItem(withTitle: "Edit", action: nil, keyEquivalent: "").submenu = edit
    for (title, action, key) in [("Undo","undo:","z"), ("Redo","redo:","Z"),
                                 ("Cut","cut:","x"), ("Copy","copy:","c"),
                                 ("Paste","paste:","v"), ("Select All","selectAll:","a")] {
        edit.addItem(withTitle: title, action: NSSelectorFromString(action), keyEquivalent: key)
    }
    app.mainMenu = bar
}

if CommandLine.arguments.count != 3 { exit(2) }
let lines = try String(contentsOfFile:CommandLine.arguments[1],encoding:.utf8)
let rows = lines.split(separator:"\n").map { $0.components(separatedBy:"\t") }
guard !rows.isEmpty, rows.allSatisfy({ $0.count == 4 }) else { exit(2) }
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
installEditingMenu(app)
let picker = Picker(rows:rows,targets:CommandLine.arguments[2].split(separator:",").map(String.init))
DispatchQueue.main.async {
    picker.panel.center()
    app.activate(ignoringOtherApps:true)
    picker.panel.makeKeyAndOrderFront(nil)
    picker.panel.makeFirstResponder(picker.search)
}
app.run()
