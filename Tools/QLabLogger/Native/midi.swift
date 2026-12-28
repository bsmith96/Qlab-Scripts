import Foundation
import CoreMIDI
import Darwin

func send(_ object: [String:Any]) {
    guard var data = try? JSONSerialization.data(withJSONObject: object) else { return }
    data.append(10)
    FileHandle.standardOutput.write(data)
}
func check(_ code: OSStatus) {
    if code != noErr { send(["error": Int(code)]); exit(1) }
}
let sources = (0..<MIDIGetNumberOfSources()).map { MIDIGetSource($0) }
func label(_ endpoint: MIDIEndpointRef) -> String {
    var text: Unmanaged<CFString>?
    MIDIObjectGetStringProperty(endpoint, kMIDIPropertyDisplayName, &text)
    return (text?.takeRetainedValue() as String?) ?? "MIDI"
}
if CommandLine.arguments.count < 2 {
    for (i, endpoint) in sources.enumerated() { print(i, label(endpoint)) }
    if sources.isEmpty { print("Nenhuma entrada MIDI disponível.") }
    exit(0)
}
guard let index = Int(CommandLine.arguments[1]), sources.indices.contains(index) else { exit(2) }
let source = sources[index]
var client = MIDIClientRef()
var port = MIDIPortRef()
check(MIDIClientCreateWithBlock("Show Logger" as CFString, &client) { note in
    if note.pointee.messageID == .msgSetupChanged {
        send(["event":"setup_changed"])
    }
})
check(MIDIInputPortCreateWithBlock(client, "Monitor" as CFString, &port) { packets, _ in
    let offset = MemoryLayout<MIDIPacketList>.offset(of: \.packet)!
    var packet = UnsafeRawPointer(packets).advanced(by: offset).assumingMemoryBound(to: MIDIPacket.self)
    for _ in 0..<packets.pointee.numPackets {
        let bytes = UnsafeRawPointer(packet).advanced(by: MemoryLayout<MIDIPacket>.offset(of: \.data)!)
        let count = Int(packet.pointee.length)
        let data = Array(UnsafeRawBufferPointer(start: bytes, count: count))
        if data != [0xFE] && data != [0xF8] {
            send(["ticks":packet.pointee.timeStamp, "bytes": data])
        }
        packet = UnsafePointer(MIDIPacketNext(packet))
    }
})
check(MIDIPortConnectSource(port, source, nil))
send(["event":"source", "name":label(source)])
RunLoop.current.run()
