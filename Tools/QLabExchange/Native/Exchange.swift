import SwiftUI
import AppKit

let extensions = [3:"cues",4:"qlab4",5:"qlab5"]
struct Session {
    let url: URL
    let version: String
}

func runEngine(_ arguments: [String]) throws -> String {
    let task = Process(), pipe = Pipe()
    task.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
    task.arguments = ["-I","-B","-c","import sys,runpy; sys.path.insert(0,sys.argv.pop(1)); runpy.run_module('bridge',run_name='__main__')",Bundle.main.resourcePath!] + arguments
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

struct Panel: View {
    @State var source: Session?
    @State var target = "5.6.6"
    var versions: [String] {
        switch major {
        case 3: return ["3.2.15"]
        case 4: return ["4.7","4.6.12","4.6.11","4.6.10"]
        default: return ["5.6.6","5.6.5"]
        }
    }
    var profile: String {
        if target == "5.6.6" { return "5.6.5" }
        if target.hasPrefix("4.6.") { return "4.6.10" }
        return target
    }
    var template: URL {
        let local = major == 3 || profile == "4.6.10"
        let folder = local ? Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("Modelos locais") : Bundle.main.resourceURL!
        return folder.appendingPathComponent(profile + "." + extensions[major]!)
    }
    var identical: Bool { source?.version == target }
    var copying: Bool { source?.version == profile && !identical }
    var info: String {
        if identical { return "A origem já está na versão selecionada." }
        if copying { return "Será salva uma cópia no formato " + profile + " para abrir no " + target + ". Compatibilidade não verificada." }
        let name = major == 3 ? "Captain Slog" : profile == "4.6.10" ? "Vibre 2026" : "Default"
        return "Formato " + profile + " · A cópia herda configurações, permissões de rede e patches de " + name + ". A mídia permanece externa. Teste no QLab de destino."
    }
    @State var major = 5
    @State var busy = false
    @State var report = ""
    @State var saved: URL?
    @State var failed = false

    func perform(_ args:[String], completion:@escaping (String)->Void) {
        busy = true
        failed = false
        saved = nil
        report = "Processando workspace…"
        DispatchQueue.global(qos:.userInitiated).async {
            let result = Result { try runEngine(args) }
            DispatchQueue.main.async {
                busy = false
                report = ""
                switch result {
                case .success(let text): completion(text)
                case .failure(let error): failed = true; report = error.localizedDescription
                }
            }
        }
    }

    func row(_ item:Session?) -> some View {
        HStack(spacing:12) {
            Image(systemName:"doc").font(.title2).foregroundColor(.accentColor)
            VStack(alignment:.leading,spacing:4) {
                Text(item?.url.lastPathComponent ?? ("Workspace de origem")).fontWeight(.medium).lineLimit(1).truncationMode(.middle)
                Text(item.map { "QLab " + $0.version } ?? (".cues, .qlab4 ou .qlab5")).foregroundColor(.secondary)
            }
            Spacer()
            Button(item == nil ? "Escolher…" : "Trocar…") {
                let panel = NSOpenPanel()
                panel.allowedFileTypes = Array(extensions.values)
                panel.message = "Escolha o workspace que deseja converter."
                if panel.runModal() == .OK, let url = panel.url { source = nil; perform([url.path]) { source = Session(url:url,version:$0) } }
            }
        }.padding(14).background(Color(nsColor:.controlBackgroundColor)).cornerRadius(10).help(item?.url.path ?? "")
    }

    func save() {
        guard let s = source else { return }
        let panel = NSSavePanel()
        panel.directoryURL = s.url.deletingLastPathComponent()
        panel.allowedFileTypes = [extensions[major]!]
        panel.nameFieldStringValue = s.url.deletingPathExtension().lastPathComponent + "_QLab" + target + "." + extensions[major]!
        if panel.runModal() == .OK, let url = panel.url {
            perform([s.url.path,template.path,url.path,s.version,profile,target]) { text in
                saved = url
                report = text
            }
        }
    }

    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack {
                Image(nsImage:NSApp.applicationIconImage).resizable().frame(width:58,height:58)
                VStack(alignment:.leading) {
                    Text("QLab Exchange").font(.title.bold())
                    Text("Converta uma cópia do workspace").foregroundColor(.secondary)
                }
            }
            row(source)
            Picker("Destino",selection:$major) {
                ForEach(3...5,id:\.self) { n in Text("QLab \(n)").tag(n) }
            }.pickerStyle(.segmented).onChange(of:major) { _ in target = versions[0] }
            Picker("Subversão",selection:$target) {
                ForEach(versions,id:\.self) { version in
                    Text(version == versions.first ? version + "  (mais recente)" : version).tag(version)
                }
            }.onChange(of:target) { _ in saved = nil; report = ""; failed = false }
            Text(info).font(.callout).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
            Divider()
            ScrollView {
                Text(report).frame(maxWidth:.infinity,alignment:.leading).foregroundColor(failed ? .red : .primary).textSelection(.enabled)
            }
            HStack {
                if busy { ProgressView().controlSize(.small) }
                if let url = saved { Button("Mostrar no Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) } }
                Spacer()
                Button(copying ? "Salvar cópia…" : "Converter e salvar…",action:save).keyboardShortcut(.defaultAction).controlSize(.large).disabled(source == nil || identical)
            }
        }.padding(24).frame(width:560,height:550).disabled(busy)
    }
}

@main struct ExchangeApp: App {
    var body: some Scene {
        Window("QLab Exchange",id:"exchange") { Panel() }.windowResizability(.contentSize)
    }
}
