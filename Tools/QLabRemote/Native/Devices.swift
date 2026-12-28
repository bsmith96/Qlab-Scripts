import Foundation
struct Show: Decodable,Identifiable {let id,name,folder:String}
final class Devices:NSObject,ObservableObject,NetServiceBrowserDelegate,NetServiceDelegate {
    @Published var known=UserDefaults.standard.dictionary(forKey:"machines") as? [String:String] ?? [:]
    @Published var ports=[String:Int]()
    @Published var live=[String:String]()
    let browser=NetServiceBrowser()
    var services=[String:NetService]()
    override init(){
        super.init()
        Timer.scheduledTimer(withTimeInterval:20,repeats:true){ [weak self] _ in
            guard let me=self else{return}
            for service in me.services.values {
                service.stop()
                service.resolve(withTimeout:6)
            }
        }
        browser.delegate=self
        browser.searchForServices(ofType:"_qlabremote._tcp.",inDomain:"local.")
    }
    func netServiceBrowser(_ browser:NetServiceBrowser,didFind service:NetService,moreComing:Bool){
        let own=try? String(contentsOf:FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/QLab Remote/device"))
        if service.name==own || !service.name.hasPrefix("QR-"){return}
        services[service.name]=service
        service.delegate=self
        service.resolve(withTimeout:6)
    }
    func netServiceBrowser(_ browser:NetServiceBrowser,didRemove service:NetService,moreComing:Bool){
        services.removeValue(forKey:service.name)
        live.removeValue(forKey:service.name)
    }
    func netService(_ sender:NetService,didNotResolve errorDict:[String:NSNumber]){
        if services[sender.name] === sender {live.removeValue(forKey:sender.name)}
    }
    func netServiceDidResolveAddress(_ sender: NetService){
        guard services[sender.name] === sender, let name=sender.hostName else{return}
        for data in sender.addresses ?? [] {
            var buf=[CChar](repeating:0,count:Int(NI_MAXHOST))
            let ok=data.withUnsafeBytes { raw -> Bool in
                guard let addr=raw.bindMemory(to:sockaddr.self).first,Int32(addr.sa_family)==AF_INET else{return false}
                var a=addr
                return getnameinfo(&a,socklen_t(a.sa_len),&buf,socklen_t(buf.count),nil,0,NI_NUMERICHOST)==0
            }
            if ok {
                known[sender.name]=name.replacingOccurrences(of:".local.",with:"")
                ports[sender.name]=sender.port
                live[sender.name]=String(cString:buf)
                UserDefaults.standard.set(known,forKey:"machines")
                break
            }
        }
    }
}
