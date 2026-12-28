import SwiftUI
import AppKit
@main struct RemoteApp: App {
    var body: some Scene { Window("QLab Remote",id:"remote") { Panel().onDisappear{MeterStop()}.onReceive(NotificationCenter.default.publisher(for:NSApplication.willTerminateNotification)){_ in MeterStop()}.frame(width:520).padding(24) }.windowResizability(.contentSize) }
}
struct Panel: View {
    @StateObject var meter=AudioMeter()
    @StateObject var devices=Devices()
    @AppStorage("selectedMachine") var selected=""
    @State var shows=[Show]()
    @State var mode="read"
    @State var sharing=false
    var current:Show? {shows.first{$0.id==workspace}}
    @State var autoIP=true
    @State var host="127.0.0.1"
    @State var backup=""
    @State var workspace=""
    @State var port="8795"
    @State var backupPort="8795"
    @State var status="Checking…"
    @State var share=""
    @State var controlMode="auto"
    @State var monitorMode="auto"
    @State var control=""
    @State var monitor=""
    @State var active=[String:String]()
    @State var panel=CommandLine.arguments.contains("--ab") ? 2 : 0
    @State var legacy=false
    @State var openWarning=false
    @State var pendingCommands=[[String]]()
    let root=FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/QLab Remote")
    func readFile(_ name:String)->[String:String]{
        guard let data=try? Data(contentsOf:root.appendingPathComponent(name)) else{return [:]}
        return (try? JSONDecoder().decode([String:String].self,from:data)) ?? [:]
    }
    func loadAccess(){
        let d=readFile("access.json")
        controlMode=d["controlMode"] ?? "auto"
        monitorMode=d["monitorMode"] ?? "auto"
        control=d["control"] ?? ""
        monitor=d["monitor"] ?? ""
        share=d["share"] ?? ""
    }
    func saveAccess(_ commands:[[String]],confirmed:Bool=false){
        guard [port,backupPort].allSatisfy({(1024...65535).contains(Int($0) ?? 0)}) else {status="Use a port from 1024 to 65535.";return}
        if controlMode=="fixed" && monitorMode=="fixed" && control==monitor {status="Use different passwords for Control and Monitor.";return}
        if (controlMode=="fixed" && control.trimmingCharacters(in:.whitespaces).isEmpty) || (monitorMode=="fixed" && monitor.trimmingCharacters(in:.whitespaces).isEmpty) {
            status="Enter a fixed password or select Random.";return
        }
        if !share.isEmpty {
            guard let url=URL(string:share),url.scheme=="smb",url.host != nil,url.user==nil,url.password==nil else {status="Enter the SMB address without credentials.";return}
        }
        let previous=readFile("access.json")
        let newlyOpen=(controlMode=="off" && previous["controlMode"] != "off") || (monitorMode=="off" && previous["monitorMode"] != "off")
        if !confirmed && newlyOpen{pendingCommands=commands;openWarning=true;return}
        do {
            let fm=FileManager.default
            try fm.createDirectory(at:root,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
            let path=root.appendingPathComponent("access.json")
            let data=try JSONEncoder().encode(["controlMode":controlMode,"monitorMode":monitorMode,"control":controlMode=="fixed" ? control:"","monitor":monitorMode=="fixed" ? monitor:"","share":share])
            let tmp=root.appendingPathComponent(UUID().uuidString)
            guard fm.createFile(atPath:tmp.path,contents:data,attributes:[.posixPermissions:0o600]) else {throw CocoaError(.fileWriteUnknown)}
            if rename(tmp.path,path.path) != 0 {try? fm.removeItem(at:tmp);throw CocoaError(.fileWriteUnknown)}
            run(commands)
        }catch{status=error.localizedDescription}
    }
    func openB(_ suffix:String){
        let ip=selected.isEmpty ? backup : (devices.live[selected] ?? "")
        let parts=ip.split(separator:".")
        guard parts.count==4,parts.allSatisfy({UInt8($0) != nil}),let remotePort=Int(selected.isEmpty ? backupPort : String(devices.ports[selected] ?? 8795)),(1024...65535).contains(remotePort),let url=URL(string:"http://"+ip+":\(remotePort)/"+suffix) else {status="Check the IPv4 address for B.";return}
        NSWorkspace.shared.open(url)
    }
    @State var busy=false
    @State var confirm=false
    let dir=Bundle.main.bundleURL.deletingLastPathComponent()
    func run(_ commands:[[String]]) {
        if commands.first?.count ?? 0 > 1 && commands.first?.first=="config" && !selected.isEmpty && devices.live[selected]==nil {status="Backup offline. Select an online device or manual mode.";return}
        busy=true
        let folder=dir
        DispatchQueue.global().async {
            for args in commands {
                let p=Process(),pipe=Pipe()
                p.executableURL=folder.appendingPathComponent("remote")
                p.arguments=args
                p.standardOutput=pipe;p.standardError=pipe;p.standardInput=FileHandle.nullDevice
                do {
                    try p.run()
                    let data=pipe.fileHandleForReading.readDataToEndOfFile()
                    p.waitUntilExit()
                    let msg=String(decoding:data,as:UTF8.self)
                    let ok=p.terminationStatus==0
                    DispatchQueue.main.async {
                        if args==["workspaces"],let list=try? JSONDecoder().decode([Show].self,from:data){
                            shows=list
                            if list.isEmpty {status="QLab is open. Open a workspace, then click Refresh."}
                            else if status.contains("click Refresh") || status.contains("QLab did not respond") {status="Connected to QLab."}
                            if !meter.running && workspace==meter.workspace {meter.refresh()}
                            if workspace.isEmpty || !list.contains(where:{$0.id==workspace}) {workspace=list.count==1 ? list[0].id : ""}
                        } else if args.first=="config",let d=try? JSONSerialization.jsonObject(with:data) as? [String:Any] {
                            host=d["host"] as? String ?? ""
                            autoIP=d["auto_ip"] as? Bool ?? true
                            workspace=d["workspace"] as? String ?? ""
                            backup=selected.isEmpty ? (d["backup"] as? String ?? "") : (devices.live[selected] ?? "")
                            port=String(d["port"] as? Int ?? 8795)
                            backupPort=String(d["backup_port"] as? Int ?? 8795)
                            status="Settings saved. Restart to apply."
                        } else { status=ok && msg.contains("http://") ? "Engine running" : (msg.isEmpty ? "Done" : msg) }
                    }
                    if !ok {break}
                } catch {DispatchQueue.main.async {status=error.localizedDescription};break}
            }
            DispatchQueue.main.async {
                busy=false
                active=readFile("active-access.json")
                legacy=status.contains("Previous instance active")
                if status.contains("Stopped"){active=[:]}
            }
        }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack {
                Text("QLab Remote").font(.title.bold())
                Spacer()
                if busy {ProgressView().controlSize(.small)}
                Button("Status"){run([["health"]])}
            }
            Text((busy ? "🟡 " : status.hasPrefix("PID") && !status.contains("no response") && !status.contains("unavailable") ? "🟢 " : status.contains("Stopped") || status.contains("Failed") || status.contains("no response") ? "🔴 " : "🟡 ")+status).font(.callout.monospacedDigit()).foregroundColor(.secondary).textSelection(.enabled).frame(height:58,alignment:.topLeading)
            Picker("",selection:$panel){
                Text("Engine").tag(0)
                Text("Access").tag(1)
                Text("Backup B").tag(2)
                Text("Settings").tag(3)
            }.labelsHidden().pickerStyle(.segmented)
            ScrollView{
            VStack(alignment:.leading,spacing:16){
            if panel==0 {
            Text("Local connection").font(.headline)
            Grid(alignment:.leading,horizontalSpacing:14,verticalSpacing:10){
                GridRow{Text("This Mac’s IP");HStack {Toggle("Auto",isOn:$autoIP).toggleStyle(.checkbox);TextField("127.0.0.1",text:$host).disabled(autoIP);Text("Port");TextField("8795",text:$port).frame(width:65)}}
                GridRow{Text("Workspace");HStack{
                    Picker("",selection:Binding(get:{workspace},set:{value in if !value.isEmpty && value != workspace {run([["select",value],["config"],["health"]])}})){Text("Select").tag("");ForEach(shows){w in Text(w.name+" · "+w.id.prefix(6)).tag(w.id)}}.labelsHidden()
                    Button("Refresh"){run([["workspaces"]])}
                }}
            }
            if !backup.isEmpty {Text("A/B • Transport disabled after restart").foregroundColor(.orange)}
            if legacy {Button("Quit previous instance…"){confirm=true}}
            Divider()
            VStack(alignment:.leading,spacing:4){
                HStack {
                    Text("Audio metering").font(.headline)
                    Spacer()
                    Text(meter.status).font(.callout)
                }
                MeterControls(meter:meter)
            }
            } else if panel==1 {
                DisclosureGroup("Control and Monitor passwords") {
                    VStack(alignment:.leading,spacing:10) {
                        AccessRow(name:"Control",mode:$controlMode,fixed:$control,active:active["control"])
                        AccessRow(name:"Monitor",mode:$monitorMode,fixed:$monitor,active:active["monitor"])
                        Text("Restart the engine to apply passwords. Fixed passwords are stored in a private file on this account.").font(.caption).foregroundColor(.secondary)
                    }.padding(.top,8)
                }
                Divider()
                NetworkPermissions(socketURL:root.appendingPathComponent("rede.sock"),workspace:workspace,host:host,port:port,backup:!backup.isEmpty).id(busy)
            } else if panel==2 {
                Text("Secondary engine").font(.headline)
                Grid(alignment:.leading,horizontalSpacing:14,verticalSpacing:10){
                GridRow{Text("Backup B");Picker("",selection:$selected){
                    Text("Manual / no backup").tag("")
                    ForEach(devices.known.keys.sorted(),id:\.self){id in Text((devices.known[id] ?? id)+" · "+(devices.live[id].map{"Online "+$0} ?? "Offline")).tag(id)}
                }.labelsHidden()}
                GridRow{Text("Port on B");if selected.isEmpty {TextField("8795",text:$backupPort)} else {Text(String(devices.ports[selected] ?? 8795))}}
                GridRow{Text("IPv4 on B");TextField("Leave blank for normal control",text:$backup).disabled(!selected.isEmpty)}
            }
                HStack{
                    Button("Open Control on B"){openB("control")}
                    Button("Monitor B"){openB("monitor")}
                }.disabled(backup.isEmpty)
                PairTools(url:root.appendingPathComponent("rede.sock"),a:host,b:backup,ws:workspace)
                Text("Enable Show in Access on Mac B. Use its passwords.").foregroundColor(.secondary)
            } else {
                Text("Share this workspace").font(.headline)
            if let w=current,!w.folder.isEmpty{
                Text(w.folder).font(.caption).textSelection(.enabled)
                HStack{
                    Text("SMB").lineLimit(1).fixedSize()
                    Picker("SMB",selection:$mode){Text("Read only").tag("read");Text("Read and write").tag("edit");Text("Remove").tag("remove")}.labelsHidden().pickerStyle(.segmented)
                    Button("Apply…"){sharing=true}.fixedSize()
                }
            }
                if current?.folder.isEmpty ?? true {Text("Select a saved workspace in Engine.")}
                Text("Project on the other Mac").font(.headline)
            Divider()
            HStack {
                TextField("smb://Mac-A.local/Shows",text:$share)
                Button("Connect SMB"){
                    guard let url=URL(string:share),url.scheme=="smb",url.host != nil,url.user==nil,url.password==nil else {status="Use smb://Mac.local/Folder without credentials";return}
                    NSWorkspace.shared.open(url)
                }.fixedSize()
            }
            HStack{
                
                Button("Copy project to this Mac…"){
                    let dialog=NSOpenPanel()
                    dialog.canChooseDirectories=true
                    dialog.canChooseFiles=false
                    dialog.prompt="Copy project"
                    if dialog.runModal() == .OK,let url=dialog.url { status="Copying and verifying…";run([["copy",url.path]]) }
                }
                
            }
            }
            }.padding(6).frame(maxWidth:.infinity,alignment:.leading)
            }.frame(height:350)
            Divider()
            HStack{
                Button("Save"){saveAccess([settings])}
                Spacer()
                Button("Stop"){run([["stop"],["health"]])}
                Button("Restart"){saveAccess([settings,["restart","--no-open"],["health"]])}
                Button("Start / Open"){saveAccess([settings,["start"],["health"]])}.buttonStyle(.borderedProminent)
            }
        }.disabled(busy).onAppear {loadAccess();run([["config"],["health"],["workspaces"]])}
        .alert("Allow password-free access?",isPresented:$openWarning){
            Button("Cancel",role:.cancel){}
            Button("Allow"){saveAccess(pendingCommands,confirmed:true)}
        } message:{Text("Anyone who can reach the open page can use it. Password-free Control allows cue playback even if Monitor requires a password.")}
        .onChange(of:workspace){_ in meter.sync(workspace,root)}
        .onReceive(Timer.publish(every:1,on:.main,in:.common).autoconnect()){_ in
            if !busy {meter.sync(workspace,root)}
        }
        .onChange(of:selected){id in backup=devices.live[id] ?? ""}
        .onChange(of:devices.live){d in if !selected.isEmpty {backup=d[selected] ?? ""}}
        .alert("SMB • "+mode,isPresented:$sharing){
            Button("Cancel",role:.cancel){}
            Button("Confirm"){if let w=current {run([["workspaces",w.id,w.folder,mode]])}}
        } message:{Text("This includes all files and subfolders in "+(current?.folder ?? "")+". Check macOS permissions.")}
        .alert("Quit the old Remote on port 8795?",isPresented:$confirm){
            Button("Cancel",role:.cancel){}
            Button("Quit"){run([["stop-legacy"]])}
        }
    }
    var settings:[String] {["config","--host",autoIP ? "auto":host,"--backup",selected.isEmpty ? backup : (devices.live[selected] ?? ""),"--workspace",workspace,"--port",port,"--backup-port",backupPort]}
}
