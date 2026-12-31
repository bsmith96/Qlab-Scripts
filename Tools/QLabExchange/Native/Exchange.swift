import SwiftUI
import AppKit

let extensions = [3:"cues",4:"qlab4",5:"qlab5"]
struct Session {
    let url: URL
    let version: String
}

func runEngine(_ arguments: [String]) throws -> String {
    let task = Process(), pipe = Pipe()
    task.executableURL = URL(fileURLWithPath: "/bin/bash")
    task.arguments = [Bundle.main.resourcePath! + "/engine.sh", "bridge"] + arguments
    task.standardOutput = pipe
    task.standardError = pipe
    try task.run()
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    task.waitUntilExit()
    let message = String(decoding:data,as:UTF8.self).trimmingCharacters(in:.whitespacesAndNewlines)
    guard task.terminationStatus == 0 else {
        throw NSError(domain:"Exchange",code:1,userInfo:[NSLocalizedDescriptionKey:message])
    }
    return message
}

func availableOutput(_ folder: URL, _ stem: String, _ ext: String) -> URL {
    var index = 1
    while true {
        let suffix = index == 1 ? "" : " (\(index))"
        let url = folder.appendingPathComponent(stem + suffix + "." + ext)
        if !FileManager.default.fileExists(atPath: url.path) { return url }
        index += 1
    }
}

struct Panel: View {
    @State var sources: [Session] = []
    @State var target = "5.6.6"
    var versions: [String] {
        switch major {
        case 3: return ["3.2.15"]
        case 4: return ["4.7"]
        default: return ["5.6.6","5.6.5","5.0"]
        }
    }
    var profile: String {
        if target == "5.6.6" { return "5.6.5" }
        return target
    }
    var template: URL {
        let local = major == 3 || profile == "5.0"
        let folder = local ? Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("Modelos locais") : Bundle.main.resourceURL!
        let native = folder.appendingPathComponent("Default v3.cues")
        if major == 3 && FileManager.default.fileExists(atPath: native.path) { return native }
        return folder.appendingPathComponent(profile + "." + extensions[major]!)
    }
    var identical: Bool { !sources.isEmpty && pending.isEmpty }
    var copying: Bool { sources.count == 1 && sources.first?.version == profile && !identical }
    var info: String {
        if identical { return "A origem já está na versão selecionada." }
        if copying { return "Será salva uma cópia no formato " + profile + " para abrir no " + target + ". Compatibilidade não verificada." }
        if major == 3 { return "QLab 3.2.15 · Carts serão convertidos em listas normais. Confira os atalhos e os dispositivos." }
        if major == 4 { return "QLab 4.7 · Ajustes compatíveis vêm da origem. Confira os patches e as permissões da base." }
        if profile == "5.0" { return "QLab 5.0 · Conversão experimental. Confira fades, patches e comandos de rede antes de usar." }
        return "O modelo 5.6.5 exige QLab 5.5 ou posterior. A mídia permanece externa."
    }
    @State var major = 5
    @State private var busy = false
    @State private var highlighted = false
    @State private var progress = ""
    @State private var report = ""
    @State private var saved: [URL] = []
    @State private var failed = false
    var pending: [Session] { sources.filter { $0.version != target } }

    func process(_ args: [String]) async throws -> String {
        try await Task.detached(priority: .userInitiated) { try runEngine(args) }.value
    }

    func add(_ files: [URL]) -> Bool {
        guard !busy else { return false }
        var seen = Set(sources.map { $0.url })
        let urls = files.filter { $0.isFileURL }.map { $0.standardizedFileURL }
            .filter { seen.insert($0).inserted }
        guard !urls.isEmpty else { return false }
        busy = true
        failed = false
        report = ""
        Task { @MainActor in
            defer { busy = false; progress = "" }
            for (i, url) in urls.enumerated() {
                progress = "Lendo \(i + 1) de \(urls.count)"
                guard extensions.values.contains(url.pathExtension.lowercased()) else {
                    report += "\(url.lastPathComponent) — extensão incompatível.\n"
                    failed = true
                    continue
                }
                do {
                    let version = try await process([url.path])
                    sources.append(Session(url: url, version: version))
                } catch {
                    failed = true
                    report += "\(url.lastPathComponent) — \(error.localizedDescription)\n"
                }
            }
        }
        return true
    }

    func choose() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = Array(extensions.values)
        panel.allowsMultipleSelection = true
        if panel.runModal() == .OK { _ = add(panel.urls) }
    }

    var queue: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "tray.and.arrow.down").foregroundColor(.accentColor)
                Text(highlighted ? "Solte aqui" : "Arraste workspaces para cá").fontWeight(.medium)
                Spacer()
                if !sources.isEmpty { Text("\(sources.count) na fila").foregroundColor(.secondary) }
                Button("Adicionar…", action: choose).keyboardShortcut("o")
            }
            if sources.isEmpty {
                Text(".cues   ·   .qlab4   ·   .qlab5").foregroundColor(.secondary)
                    .frame(maxHeight: .infinity)
            } else {
                Divider()
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(sources, id: \.url) { item in
                            HStack {
                                Text(item.url.lastPathComponent).lineLimit(1).truncationMode(.middle)
                                    .help(item.url.path)
                                Spacer()
                                Text(item.version == target ? "Já está em \(target)" : "QLab \(item.version)")
                                    .foregroundColor(.secondary)
                                Button { sources.removeAll { $0.url == item.url } } label: {
                                    Image(systemName: "xmark.circle")
                                }.buttonStyle(.plain).help("Remover da fila")
                            }
                        }
                    }
                }
            }
        }.padding(12).frame(height: 152)
            .background(Color(nsColor: .controlBackgroundColor))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(
                highlighted ? Color.accentColor : Color.secondary.opacity(0.4),
                style: StrokeStyle(lineWidth: 1.5, dash: [6,4])))
            .contentShape(Rectangle())
            .dropDestination(for: URL.self) { urls, _ in add(urls) }
                isTargeted: { highlighted = $0 && !busy }
    }

    func save() {
        let jobs = pending
        guard !busy, let first = jobs.first else { return }
        let ext = extensions[major]!
        func name(_ s: Session) -> String {
            s.url.deletingPathExtension().lastPathComponent + "_QLab" + target
        }
        let destination: URL
        let batch = sources.count > 1
        if batch {
            let panel = NSOpenPanel()
            panel.directoryURL = first.url.deletingLastPathComponent()
            panel.canChooseDirectories = true
            panel.canChooseFiles = false
            panel.canCreateDirectories = true
            panel.prompt = "Salvar nesta pasta"
            guard panel.runModal() == .OK, let folder = panel.url else { return }
            destination = folder
        } else {
            let panel = NSSavePanel()
            panel.directoryURL = first.url.deletingLastPathComponent()
            panel.allowedFileTypes = [ext]
            panel.nameFieldStringValue = name(first) + "." + ext
            guard panel.runModal() == .OK, let url = panel.url else { return }
            destination = url
        }
        busy = true
        failed = false
        saved = []
        report = ""
        Task { @MainActor in
            defer { busy = false; progress = "" }
            var details = [String]()
            for (i, s) in jobs.enumerated() {
                progress = "Convertendo \(i + 1) de \(jobs.count)"
                let output = batch ? availableOutput(destination, name(s), ext) : destination
                do {
                    let text = try await process([s.url.path,template.path,output.path,s.version,profile,target])
                    saved.append(output)
                    sources.removeAll { $0.url == s.url }
                    details.append("✓ \(output.lastPathComponent)\n\(text)")
                } catch {
                    failed = true
                    details.append("⚠ \(s.url.path)\n\(error.localizedDescription)")
                }
            }
            report = "\(saved.count) de \(jobs.count) salvos · \(sources.count) na fila\n\n"
                + details.joined(separator: "\n\n")
        }
    }

    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack {
                Image(nsImage:NSApp.applicationIconImage).resizable().frame(width:58,height:58)
                VStack(alignment:.leading) {
                    Text("QLab Exchange").font(.title.bold())
                    Text("Converta cópias e preserve os arquivos originais").foregroundColor(.secondary)
                }
            }
            queue
            Picker("Destino",selection:$major) {
                ForEach(3...5,id:\.self) { n in Text("QLab \(n)").tag(n) }
            }.pickerStyle(.segmented).onChange(of:major) { _ in target = versions[0] }
            if major == 5 {
                Picker("Subversão",selection:$target) {
                    ForEach(versions,id:\.self) { version in
                        Text(version == versions.first ? version + "  (mais recente)" : version).tag(version)
                    }
                }
            }
            Text(info).font(.callout).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
            Divider()
            ScrollView {
                Text(report).frame(maxWidth:.infinity,alignment:.leading).foregroundColor(failed ? .red : .primary).textSelection(.enabled)
            }
            HStack {
                if busy { ProgressView().controlSize(.small); Text(progress) }
                if !saved.isEmpty { Button("Mostrar no Finder") { NSWorkspace.shared.activateFileViewerSelecting(saved) } }
                Spacer()
                Button(sources.count > 1 ? "Converter \(pending.count)…" : copying ? "Salvar cópia…" : "Converter e salvar…",action:save).keyboardShortcut(.defaultAction).controlSize(.large).disabled(pending.isEmpty)
            }
        }.padding(24).frame(width:590,height:615).disabled(busy)
        .onChange(of:target) { _ in saved = []; report = ""; failed = false }
    }
}

@main struct ExchangeApp: App {
    var body: some Scene {
        Window("QLab Exchange",id:"exchange") { Panel() }.windowResizability(.contentSize)
    }
}
