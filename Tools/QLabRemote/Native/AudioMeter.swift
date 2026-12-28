import SwiftUI

struct OutputPatch: Decodable {
    let uniqueID,name:String
    let routing:[Int?]?

    func match(_ labels:[String])->Int? {
        let matches=labels.indices.filter { i in
            let parts=labels[i].components(separatedBy:" · OUT ")
            guard parts.count==2 else{return false}
            let device=parts[0].lowercased(), text=name.lowercased()
            guard text.hasSuffix(" - "+device) || text.contains(" - "+device+" - ") else{return false}
            let range=parts[1].components(separatedBy:"–").compactMap{Int($0)}
            guard range.count==2 else{return false}
            return (routing ?? []).compactMap{$0}.filter{$0>0}.allSatisfy{$0>=range[0] && $0<=range[1]}
        }
        return matches.count==1 ? matches[0]:nil
    }
}

final class AudioMeter:ObservableObject {
    @Published var outputs=[String]()
    @Published var patches=[OutputPatch]()
    @Published var patch=""
    @Published var stream = -1
    @Published var running=false
    @Published var loading=false
    @Published var error=""
    @Published var session=""
    @Published var automatic=UserDefaults.standard.bool(forKey:"meterAuto"){
        didSet {if !automatic {pending=false};UserDefaults.standard.set(automatic,forKey:"meterAuto")}
    }
    var workspace=""
    private var request=UUID()
    private var pending=false
    private var patchKey:String {"meterPatch."+workspace}
    private var outputKey:String {"meterStream."+workspace+"."+patch}
    var selected:OutputPatch? {patches.first{$0.uniqueID==patch}}
    var status:String {running ? "🟢 Active":error.isEmpty ? "🟡 Waiting":"🔴 Unavailable"}

    func sync(_ id:String,_ root:URL){
        var next=""
        if let data=try? Data(contentsOf:root.appendingPathComponent("session.json")),
           let state=try? JSONSerialization.jsonObject(with:data) as? [String:Any],
           state["workspace"] as? String == id,let pid=state["pid"] as? Int32,
           kill(pid,0)==0,FileManager.default.fileExists(atPath:root.appendingPathComponent("peaks.sock").path){
            next=String(pid)
        }
        if running && !MeterRunning(){running=false;error="Metering stopped. Refresh outputs."}
        guard workspace != id || session != next else{return}
        stop()
        workspace=id
        session=next
        pending=automatic && !next.isEmpty
        refresh()
    }
    func refresh(){
        guard !running else{return}
        request=UUID()
        error=""
        outputs=workspace.isEmpty ? []:MeterDevices()
        patches=[]
        patch=""
        stream = -1
        loading = !workspace.isEmpty
        guard loading else{return}
        let token=request,id=workspace
        DispatchQueue.global().async {
            let p=Process(),pipe=Pipe()
            p.executableURL=Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("remote")
            p.arguments=["patches",id]
            p.standardOutput=pipe
            p.standardError=FileHandle.nullDevice
            let result:[OutputPatch]
            do {
                try p.run()
                let data=pipe.fileHandleForReading.readDataToEndOfFile()
                p.waitUntilExit()
                result=try JSONDecoder().decode([OutputPatch].self,from:data)
            } catch {result=[]}
            DispatchQueue.main.async { [self] in
                guard token==request else{return}
                loading=false
                patches=result
                guard let first=result.first else{error="No audio patches found. Open a QLab workspace, then click Refresh.";return}
                let saved=UserDefaults.standard.string(forKey:patchKey)
                let preferred=result.first{$0.name=="OUT 1-2" || $0.name.hasPrefix("OUT 1-2 - ")} ?? first
                if let saved, !result.contains(where:{$0.uniqueID==saved}){
                    pending=false
                    error="Saved patch unavailable. Choose another."
                    return
                }
                choose(saved ?? preferred.uniqueID)
            }
        }
    }
    func choose(_ id:String){
        patch=id
        guard let selected else{return}
        UserDefaults.standard.set(id,forKey:patchKey)
        error=""
        if let key=UserDefaults.standard.string(forKey:outputKey){
            stream=outputs.indices.first{MeterKey($0)==key} ?? -1
            if stream<0 {error="Saved output unavailable. Choose another."}
        }else{stream=selected.match(outputs) ?? -1}
        if outputs.isEmpty {error="No audio outputs available."}
        if pending && stream>=0 {start()}else{pending=false}
    }
    func selectOutput(_ index:Int){
        guard outputs.indices.contains(index) else{return}
        stream=index
        error=""
        UserDefaults.standard.set(MeterKey(index),forKey:outputKey)
        pending=false
    }
    func stop(){
        pending=false
        if running {MeterStop()}
        running=false
    }
    func start(){
        guard !running,!session.isEmpty,outputs.indices.contains(stream),let selected else{return}
        pending=false
        error=MeterStart(stream,selected.name)
        running=error.isEmpty
    }
}

struct MeterControls:View {
    @ObservedObject var meter:AudioMeter
    var body:some View {
        VStack(alignment:.leading,spacing:9){
            Grid(alignment:.leading,horizontalSpacing:14,verticalSpacing:8){
                GridRow{
                    Text("Output Patch")
                    Picker("Patch",selection:Binding(get:{meter.patch},set:meter.choose)){
                        Text("Select").tag("").disabled(true)
                        ForEach(meter.patches,id:\.uniqueID){Text($0.name).tag($0.uniqueID)}
                    }.labelsHidden()
                }
                GridRow{
                    Text("Device")
                    Picker("Device",selection:Binding(get:{meter.stream},set:meter.selectOutput)){
                        Text("Select").tag(-1).disabled(true)
                        ForEach(meter.outputs.indices,id:\.self){i in Text(meter.outputs[i]).tag(i)}
                    }.labelsHidden()
                }
            }.disabled(meter.running || meter.loading)
            HStack{
                Toggle("Start with engine",isOn:$meter.automatic)
                Spacer()
                Button("Refresh"){meter.refresh()}.disabled(meter.running || meter.loading)
                Button(meter.running ? "Stop metering":"Enable metering"){
                    if meter.running {meter.stop()}else{meter.start()}
                }.disabled(meter.session.isEmpty || meter.stream<0 || meter.loading)
            }
            Text(meter.error.isEmpty ? "Keep the app open. Meters combine all QLab workspaces on this stream.":meter.error)
                .font(.caption).foregroundColor(meter.error.isEmpty ? Color.secondary:Color.orange)
        }.padding(.top,6)
    }
}
