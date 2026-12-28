import SwiftUI
import AppKit
struct AccessRow:View {
    let name:String
    @Binding var mode:String
    @Binding var fixed:String
    let active:String?
    @State var reveal=false
    @State var copied=false
    func copy(_ code:String){
        let pb=NSPasteboard.general
        pb.clearContents()
        pb.setString(code,forType:.string)
        copied=true
        DispatchQueue.main.asyncAfter(deadline:.now()+2){copied=false}
    }
    var body:some View {
        GroupBox {
            VStack(alignment:.leading,spacing:10){
                HStack{
                    Text(name).font(.headline)
                    Spacer()
                    Button{reveal.toggle()}label:{Image(systemName:reveal ? "eye.slash":"eye")}
                    .help("Show or hide")
                }
                Picker("",selection:$mode){
                    Text("Random").tag("auto")
                    Text("Fixed").tag("fixed")
                    Text("No password").tag("off")
                }.labelsHidden().pickerStyle(.segmented)
                if mode=="fixed" {
                    HStack {
                        if reveal {TextField("New password",text:$fixed)}
                        else {SecureField("New password",text:$fixed)}
                        Button("Copy fixed"){copy(fixed)}.disabled(fixed.isEmpty)
                    }
                }
                HStack {
                    Text("In use").foregroundColor(.secondary)
                    if let code=active,!code.isEmpty {
                        Text(reveal ? code:"••••••••").font(.system(.body,design:.monospaced)).lineLimit(1)
                        Spacer()
                        Button("Copy active"){copy(code)}
                    }else{ Text(active==nil ? "Unavailable":"No password") }
                    if copied {Text("Copied").foregroundColor(.green)}
                }
            }.padding(6)
        }
    }
}

private struct NetworkState: Decodable {
    struct Grant: Decodable {
        let mode, token: String
        var guest: String? = nil
    }
    let address, workspace, epoch: String
    let peer: Bool
    let grants: [String:Grant]
}

// Only the local account can open the engine's private Unix socket.
private func localRequest<T:Decodable>(_ url: URL, request: [String:String]) throws -> T {
    var address = sockaddr_un()
    address.sun_family = sa_family_t(AF_UNIX)
    address.sun_len = UInt8(MemoryLayout<sockaddr_un>.size)
    let path = url.path.utf8CString
    guard path.count <= MemoryLayout.size(ofValue:address.sun_path) else { throw CocoaError(.fileReadInvalidFileName) }
    withUnsafeMutableBytes(of:&address.sun_path) { dst in
        path.withUnsafeBytes { dst.copyBytes(from:$0) }
    }
    let fd = socket(AF_UNIX,SOCK_STREAM,0)
    guard fd >= 0 else { throw CocoaError(.fileReadUnknown) }
    let handle = FileHandle(fileDescriptor:fd,closeOnDealloc:true)
    defer {try? handle.close()}
    var flag:Int32 = 1
    setsockopt(fd,SOL_SOCKET,SO_NOSIGPIPE,&flag,socklen_t(MemoryLayout<Int32>.size))
    var timeout = timeval(tv_sec:5,tv_usec:0)
    setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&timeout,socklen_t(MemoryLayout<timeval>.size))
    let length = socklen_t(address.sun_len)
    let result = withUnsafePointer(to:&address) { ptr in
        ptr.withMemoryRebound(to:sockaddr.self,capacity:1){ Darwin.connect(fd,$0,length) }
    }
    guard result == 0 else {throw CocoaError(.fileReadNoSuchFile)}
    try handle.write(contentsOf:JSONEncoder().encode(request)+Data([10]))
    let data = try handle.readToEnd() ?? Data()
    if let error = try? JSONDecoder().decode([String:String].self,from:data)["error"] {
        throw NSError(domain:"Remote",code:1,userInfo:[NSLocalizedDescriptionKey:error])
    }
    return try JSONDecoder().decode(T.self,from:data)
}

// Make the control fill its column regardless of the longest choice.
private struct PageMenu: NSViewRepresentable {
    let label:String
    let choices:[(String,String)]
    let selection:String
    let change:(String)->Void
    class Coordinator:NSObject {
        var menu:PageMenu
        init(_ menu:PageMenu){self.menu=menu}
        @objc func selectItem(_ sender:NSPopUpButton){
            let index=sender.indexOfSelectedItem
            guard menu.choices.indices.contains(index) else{return}
            let mode=menu.choices[index].0
            if mode != menu.selection {menu.change(mode)}
        }
    }
    func makeCoordinator()->Coordinator {Coordinator(self)}
    func makeNSView(context:Context)->NSPopUpButton {
        let button=NSPopUpButton(frame:.zero,pullsDown:false)
        button.setContentHuggingPriority(.defaultLow,for:.horizontal)
        button.target=context.coordinator
        button.action=#selector(Coordinator.selectItem(_:))
        return button
    }
    func updateNSView(_ button:NSPopUpButton,context:Context){
        context.coordinator.menu=self
        button.setAccessibilityLabel(label)
        let titles=choices.map{$0.1}
        if button.itemTitles != titles {
            button.removeAllItems()
            button.addItems(withTitles:titles)
        }
        button.selectItem(at:choices.firstIndex{$0.0==selection} ?? 0)
        button.isEnabled=context.environment.isEnabled
    }
    func sizeThatFits(_ proposal:ProposedViewSize,nsView:NSPopUpButton,context:Context)->CGSize? {
        CGSize(width:208,height:nsView.intrinsicContentSize.height)
    }
}

struct NetworkPermissions: View {
    private func choices(_ page:String,peer:Bool)->[(String,String)]{
        var items=[("off","Blocked"),("view","View")]
        if !peer && ["show","projection","volume"].contains(page){
            items.append(("edit",page=="show" ? "Control":"Edit"))
        }
        return items
    }
    let socketURL: URL
    let workspace,host,port:String
    let backup:Bool
    private struct Preset:Codable {
        let workspace,host,port:String
        var pages:[String:String]
    }
    private func load(_ url:URL,_ request:[String:String]) throws -> NetworkState {
        let directory=url.deletingLastPathComponent()
        let key=[workspace,host,port,backup ? "B":"A"].joined(separator:"|").utf8.map{String(format:"%02x",$0)}.joined()
        let file=directory.appendingPathComponent("permissions-"+key+".json")
        let fm=FileManager.default
        if fm.fileExists(atPath:url.path) {
            return try localRequest(url,request:request)
        }

        let defaults=Dictionary(uniqueKeysWithValues:pages.map{($0.0,$0.0=="show" && !backup ? "edit":"view")})
        var preset=Preset(workspace:workspace,host:host,port:port,pages:defaults)
        let source=fm.fileExists(atPath:file.path) ? file:directory.appendingPathComponent("next-access.json")
        if fm.fileExists(atPath:source.path),case let saved=try JSONDecoder().decode(Preset.self,from:Data(contentsOf:source)),
           saved.workspace==workspace,saved.host==host,saved.port==port {preset=saved}
        if let page=request["page"],let mode=request["mode"] {
            guard !workspace.isEmpty,request["epoch"]=="next" else {throw CocoaError(.fileReadUnknown)}
            if mode=="off"{preset.pages.removeValue(forKey:page)}else{preset.pages[page]=mode}
            try fm.createDirectory(at:file.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
            try JSONEncoder().encode(preset).write(to:file,options:.atomic)
            try fm.setAttributes([.posixPermissions:0o600],ofItemAtPath:file.path)
        }
        let grants=preset.pages.filter{!backup || $0.value=="view"}.mapValues{
            NetworkState.Grant(mode:$0=="dialogs" ? "edit":$0,token:"")
        }
        return NetworkState(address:"Next launch",workspace:workspace,epoch:"next",peer:backup,grants:grants)
    }
    private let pages = [("show","Show"),("notes","Notes"),("time","Timing"),("projection","Projection"),("volume","Volume"),("ab","Redundancy")]
    @State private var current:NetworkState?
    @State private var waiting=false
    @State private var message=""
    private func refresh(_ request:[String:String]=[:]){
        guard !waiting else{return}
        waiting=true
        let url=socketURL
        DispatchQueue.global().async {
            let result=Result {try load(url,request)}
            DispatchQueue.main.async {
                waiting=false
                switch result {
                case .success(let state):
                    current=state
                    message=""
                case .failure(let error):
                    current=nil
                    message=(error as NSError).domain=="Remote" ? error.localizedDescription : "Cannot read permissions. Check the Engine tab."
                }
            }
        }
    }
    var body:some View {
        VStack(alignment:.leading,spacing:8){
            if let state=current {
                let needsWorkspace=state.epoch=="next" && workspace.isEmpty
                Grid(alignment:.leading,horizontalSpacing:10,verticalSpacing:6){
                    ForEach(pages,id:\.0){page,label in
                        let grant=state.grants[page]
                        GridRow {
                            Text(label)
                            PageMenu(label:label,choices:choices(page,peer:state.peer),selection:grant?.mode ?? "off"){ mode in
                                refresh(["page":page,"mode":mode,"epoch":state.epoch])
                            }.frame(width:208)
                            Button("Copy link"){
                                guard let grant=grant else{return}

                                let link:String
                                if grant.mode=="edit" {
                                    guard let token=grant.guest,!state.peer else {
                                        message="Restart the engine to update this link."
                                        return
                                    }
                                    link=state.address+"/guest/"+page+"#"+token
                                } else {
                                    link=state.address+"/monitor/"+page+"#"+grant.token
                                }
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(link,forType:.string)
                                message="Copied link for "+label+"."
                            }.disabled(grant==nil || state.epoch=="next")
                        }
                    }
                }.disabled(waiting || needsWorkspace)
                if needsWorkspace {Text("Select a workspace in Engine to edit permissions.").font(.caption)}
            }
            if !message.isEmpty {Text(message).font(.caption)}
        }
        .onAppear{refresh()}
        .onReceive(NotificationCenter.default.publisher(for:NSApplication.didBecomeActiveNotification)){_ in refresh()}
    }
}

struct PairTools:View {
    let url:URL
    let a,b,ws:String
    @AppStorage("pairList") var list=""
    @AppStorage("pairPatch") var patch="OUT 1-2"
    @State private var demo=true
    @State private var message=""
    @State private var token:String?
    @State private var waiting=false
    @State private var confirm=false
    @State private var monitor=false
    private struct Reply:Decodable {let message:String;let token:String?}
    private func run(_ op:String){
        guard !waiting else{return}
        let payload:[String:Any]=["op":op,"a":a,"b":b,"ws":ws,"list":list,"patch":patch,"demo":demo,"token":token ?? ""]
        waiting=true;token=nil
        let endpoint=url
        DispatchQueue.global().async {
            do {
                let data=try JSONSerialization.data(withJSONObject:payload)
                let response:Reply=try localRequest(endpoint,request:["op":"pair","data":String(decoding:data,as:UTF8.self)])
                DispatchQueue.main.async {message=response.message;token=response.token;waiting=false}
            } catch {
                DispatchQueue.main.async {message=error.localizedDescription;waiting=false;monitor=false}
            }
        }
    }
    var body:some View {
        DisclosureGroup("A/B setup"){
            VStack(alignment:.leading){
                Toggle("Simulate without QLab",isOn:$demo)
                Text("Workspace · "+ws).textSelection(.enabled)
                TextField("List UUID",text:$list)
                TextField("Backup patch on B",text:$patch)
                HStack{
                    Button(monitor ? "Stop monitoring":"Monitor"){monitor.toggle();if monitor{run("status")}}
                    Button("Preview patches"){monitor=false;run("plan")}
                    Button("Apply to B"){confirm=true}.disabled(token==nil || demo)
                }
                Text(message).textSelection(.enabled)
            }.disabled(waiting)
        }
        .onReceive(Timer.publish(every:3,on:.main,in:.common).autoconnect()){_ in if monitor && !waiting {run("status")}}
        .alert("Apply patch "+patch+" to eligible media on B?",isPresented:$confirm){
            Button("Cancel",role:.cancel){}
            Button("Apply"){run("apply")}
        }
    }
}
