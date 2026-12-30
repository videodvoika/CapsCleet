import SwiftUI
import CoreAudio
import AudioToolbox
import AppKit

// Local level analysis only: no samples are written or transmitted.
final class BeatDetector {
    private var slow: Float = 0, slow2: Float = 0, low: Float = 0, second: Float = 0, average: Float = 0.008
    private var elapsed = 0.0, lastBeat = -1.0
    func process(_ samples: UnsafeBufferPointer<Float>, rate: Double, channels: Int, sensitivity: Double, minimumInterval: Double = 0.5) -> (Float, Bool) {
        guard channels > 0, samples.count >= channels, rate > 0 else { return (0,false) }
        let a = Float(1-exp(-2*Double.pi*150/rate)), h = Float(1-exp(-2*Double.pi*40/rate)); var raw: Float = 0, bass: Float = 0
        var frames = 0
        for i in stride(from: 0, to: samples.count-channels+1, by: channels) {
            var v: Float = 0
            for j in 0..<channels { v += samples[i+j] }
            v /= Float(channels); if !v.isFinite { continue }
            slow += h*(v-slow); let hp=v-slow; slow2 += h*(hp-slow2); let band=hp-slow2
            low += a*(band-low); second += a*(low-second)
            raw += v*v; bass += second*second; frames += 1
        }
        guard frames > 0 else { return (0,false) }
        let dt=Double(frames)/rate; elapsed += dt
        let level=sqrt(raw/Float(frames)), b=sqrt(bass/Float(frames))
        let threshold=max(0.004,average*Float(2.5-1.15*sensitivity))
        let bassShare=b/max(level,0.0001)
        let beat=level>0.009 && b>threshold && bassShare>0.18 && elapsed-lastBeat>=minimumInterval
        if beat { lastBeat=elapsed }
        average += Float(min(1,dt/0.8))*(b-average)
        return (min(1,level*4),beat)
    }
}
struct AudioError: LocalizedError { let stage:String; let status:OSStatus; var errorDescription:String? { "\(stage): \(status)" } }
final class SystemAudio {
    private var tap:AudioObjectID=0, aggregate:AudioObjectID=0
    private var proc:AudioDeviceIOProcID?
    private var running=false
    private let queue=DispatchQueue(label:"CapsDisco.Audio")
    private let detector=BeatDetector()
    private var lastUpdate=0.0
    func start(sensitivity:Double, minimumInterval:Double, update:@escaping(Float,Bool)->Void) throws {
        let desc=CATapDescription(stereoGlobalTapButExcludeProcesses: [])
        desc.name="CapsCleet • audio levels"; desc.isPrivate=true; desc.muteBehavior = .unmuted
        do {
            try check(AudioHardwareCreateProcessTap(desc,&tap),"Creating audio tap")
            var asbd=AudioStreamBasicDescription(); var size=UInt32(MemoryLayout.size(ofValue:asbd))
            var addr=AudioObjectPropertyAddress(mSelector:kAudioTapPropertyFormat,mScope:kAudioObjectPropertyScopeGlobal,mElement:kAudioObjectPropertyElementMain)
            try check(AudioObjectGetPropertyData(tap,&addr,0,nil,&size,&asbd),"Audio format")
            guard asbd.mFormatID==kAudioFormatLinearPCM, asbd.mFormatFlags & kAudioFormatFlagIsFloat != 0, asbd.mBitsPerChannel==32 else { throw AudioError(stage:"Unsupported audio format",status:-1) }
            let configuration:[String:Any] = [kAudioAggregateDeviceNameKey:"CapsCleet • Private",kAudioAggregateDeviceUIDKey:UUID().uuidString,kAudioAggregateDeviceIsPrivateKey:true,kAudioAggregateDeviceTapAutoStartKey:true,kAudioAggregateDeviceTapListKey:[[kAudioSubTapUIDKey:desc.uuid.uuidString,kAudioSubTapDriftCompensationKey:true]]]
            try check(AudioHardwareCreateAggregateDevice(configuration as CFDictionary,&aggregate),"Connecting audio")
            let rate=asbd.mSampleRate
            try check(AudioDeviceCreateIOProcIDWithBlock(&proc,aggregate,queue) { [weak self] _, input, _, _, _ in
                guard let self else { return }
                let list=UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating:input))
                guard let buf=list.first, let p=buf.mData else { return }
                let count=Int(buf.mDataByteSize)/MemoryLayout<Float>.size
                let values=UnsafeBufferPointer(start:p.assumingMemoryBound(to:Float.self),count:count)
                let (level,beat)=self.detector.process(values,rate:rate,channels:Int(buf.mNumberChannels),sensitivity:sensitivity,minimumInterval:minimumInterval)
                let now=ProcessInfo.processInfo.systemUptime
                if beat || now-self.lastUpdate>=0.05 { self.lastUpdate=now; DispatchQueue.main.async { update(level,beat) } }
            },"Configuring audio")
            guard let proc else { throw AudioError(stage:"Audio callback unavailable",status:-1) }
            try check(AudioDeviceStart(aggregate,proc),"Starting audio (check macOS permission)"); running=true
        } catch { stop(); throw error }
    }
    private func check(_ result:OSStatus,_ stage:String) throws { if result != noErr { throw AudioError(stage:stage,status:result) } }
    func stop(){ if let proc { if running { AudioDeviceStop(aggregate,proc) }; AudioDeviceDestroyIOProcID(aggregate,proc); self.proc=nil }; running=false; if aggregate != 0 { AudioHardwareDestroyAggregateDevice(aggregate); aggregate=0 }; if tap != 0 { AudioHardwareDestroyProcessTap(tap); tap=0 } }
    deinit { stop() }
}
// The CoreAudio HAL can stall while destroying an I/O proc. Isolate capture
// in a child of this same signed executable. Its only output is ready/beat/error,
// never audio or keystrokes. Parent can promptly restore the LED and end the
// worker if the OS teardown stalls.
func runAudioWorker() -> Never {
    let owner=getppid()
    let tap=SystemAudio()
    let watchdog=DispatchSource.makeTimerSource(queue:DispatchQueue.global(qos:.utility))
    watchdog.schedule(deadline:.now()+0.25,repeating:0.25)
    watchdog.setEventHandler {if getppid() != owner {_exit(0)}}
    watchdog.resume()
    FileHandle.standardInput.readabilityHandler={ h in
        if h.availableData.isEmpty {
            h.readabilityHandler=nil
            // Hard bound only this disposable audio worker, not the app or an
            // OS service, if the HAL does not return.
            DispatchQueue.global(qos:.utility).asyncAfter(deadline:.now()+0.8){_exit(0)}
            DispatchQueue.main.async {tap.stop();exit(0)}
        }
    }
    func signalByte(_ c:UInt8) {try? FileHandle.standardOutput.write(contentsOf:Data([c]))}
    do {
        try tap.start(sensitivity:0.8,minimumInterval:1.0/3.0){_,beat in if beat{signalByte(66)}}
        signalByte(82)
    } catch {
        signalByte(69);exit(2)
    }
    withExtendedLifetime(watchdog){dispatchMain()}
}
final class BeatSession:ObservableObject {
    @Published var running=false
    @Published var lit=false
    @Published var pausedForCaps=false
    @Published var error:String?=nil
    @Published var cleanupPending=false
    @Published var waitingForAudio=false
    private let lifecycleQueue=DispatchQueue(label:"CapsCleet.AudioLifecycle",qos:.userInitiated)
    private var helper:Process?,input:Pipe?,ack:Pipe?,timer:Timer?
    private var audioWorker:Process?,audioInput:Pipe?,audioOutput:Pipe?
    private var generation=UUID()
    private var started=0.0,lastBeat = -10.0,pulseUntil=0.0,lastRise = -10.0,lastWrite=0.0,lastState:Bool?
    private let interval=1.0/3.0
    private var didStart=false
    func autoStart(){guard !didStart else{return};didStart=true;start()}
    func start(){
        guard !running,!cleanupPending else{return}
        error=nil;generation=UUID();let token=generation
        do{
            guard let resource=Bundle.main.resourceURL,let executable=Bundle.main.executableURL else{throw AudioError(stage:"App resources missing",status:-1)}
            let p=Process(),i=Pipe(),a=Pipe()
            p.executableURL=resource.appendingPathComponent("caps-led");p.arguments=["stream"];p.standardInput=i;p.standardOutput=a;p.standardError=FileHandle.nullDevice
            a.fileHandleForReading.readabilityHandler={ [weak self] h in
                let data=h.availableData
                if data.isEmpty {h.readabilityHandler=nil;return}
                guard let last=data.last else{return}
                DispatchQueue.main.async {guard let self,self.running,self.generation==token else{return};self.pausedForCaps=last==80;self.lit=last==49}
            }
            do{try p.run()}catch{a.fileHandleForReading.readabilityHandler=nil;throw error}
            helper=p;input=i;ack=a;running=true;waitingForAudio=true
            let now=ProcessInfo.processInfo.systemUptime;started=now;lastBeat=now-10;lastRise=now-10;lastWrite=0;pulseUntil=0;lastState=nil
            let worker=Process(),wi=Pipe(),wo=Pipe()
            worker.executableURL=executable;worker.arguments=["--audio-worker"];worker.standardInput=wi;worker.standardOutput=wo;worker.standardError=FileHandle.nullDevice
            wo.fileHandleForReading.readabilityHandler={ [weak self] h in
                let data=h.availableData
                if data.isEmpty{h.readabilityHandler=nil;return}
                DispatchQueue.main.async {
                    guard let self,self.running,self.generation==token else{return}
                    if data.contains(69) {
                        self.stop(); self.error="System audio unavailable. Check the system audio permission.";return
                    }
                    if data.contains(82) {self.waitingForAudio=false}
                    if data.contains(66) {
                        let now=ProcessInfo.processInfo.systemUptime
                        if now-self.lastBeat>=self.interval{self.lastBeat=now;self.pulseUntil=now+0.25}
                    }
                }
            }
            do{try worker.run()}catch{wo.fileHandleForReading.readabilityHandler=nil;throw error}
            audioWorker=worker;audioInput=wi;audioOutput=wo
            timer=Timer.scheduledTimer(withTimeInterval:0.04,repeats:true){[weak self] _ in self?.tick()}
        }catch{stop();self.error=error.localizedDescription}
    }
    // A healthy session continues until it is explicitly stopped.
    // Only the startup timeout and actual worker failures terminate it.
    static func stopReason(waitingForAudio: Bool, elapsed: Double, ledRunning: Bool, audioRunning: Bool) -> String? {
        if waitingForAudio && elapsed>=20 {
            return "System audio did not start. Check permission and retry. If it persists, restart your Mac."
        }
        if !ledRunning { return "LED unavailable" }
        if !audioRunning { return "System audio unavailable. Check the system audio permission." }
        return nil
    }
    private func tick(){
        guard running else{return}
        let now=ProcessInfo.processInfo.systemUptime
        if let reason = BeatSession.stopReason(waitingForAudio: waitingForAudio, elapsed: now-started,
                                               ledRunning: helper?.isRunning == true,
                                               audioRunning: audioWorker?.isRunning == true) {
            stop(); error=reason; return
        }
        var desired=now<pulseUntil
        if desired && lastState != true {if now-lastRise<interval{desired=false}else{lastRise=now}}
        if lastState != desired || now-lastWrite>0.12 {
            do{try input?.fileHandleForWriting.write(contentsOf:Data((desired ? "1\n":"0\n").utf8));lastState=desired;lastWrite=now}
            catch{stop();self.error="LED unavailable"}
        }
    }
    func stop(){
        guard !cleanupPending else{return}
        generation=UUID();let token=generation
        timer?.invalidate();timer=nil
        let oldHelper=helper;helper=nil
        let oldWorker=audioWorker;audioWorker=nil
        // Release the physical LED before waiting for audio cleanup.
        try? input?.fileHandleForWriting.close();input=nil
        ack?.fileHandleForReading.readabilityHandler=nil;ack=nil
        try? audioInput?.fileHandleForWriting.close();audioInput=nil
        audioOutput?.fileHandleForReading.readabilityHandler=nil;audioOutput=nil
        running=false;lit=false;pausedForCaps=false;waitingForAudio=false
        guard oldHelper != nil || oldWorker != nil else{return}
        cleanupPending=true
        lifecycleQueue.async { [weak self] in
            // The worker exits on EOF (or its own watchdog). Bound cleanup so
            // repeated toggles cannot create overlapping CoreAudio taps.
            if let w=oldWorker {
                let deadline=ProcessInfo.processInfo.systemUptime+1.2
                while w.isRunning && ProcessInfo.processInfo.systemUptime<deadline {Thread.sleep(forTimeInterval:0.025)}
                if w.isRunning { w.terminate() }
                let termDeadline=ProcessInfo.processInfo.systemUptime+0.5
                while w.isRunning && ProcessInfo.processInfo.systemUptime<termDeadline {Thread.sleep(forTimeInterval:0.025)}
                if w.isRunning {kill(w.processIdentifier,SIGKILL)}
                w.waitUntilExit()
            }
            if let h=oldHelper,h.isRunning{h.waitUntilExit()}
            DispatchQueue.main.async {
                guard let self,self.generation==token else{return}
                self.cleanupPending=false
            }
        }
    }
}
struct BrandImage: View {
    let name: String
    let width: CGFloat
    let height: CGFloat
    let tint: Color
    var body: some View {
        Group {
            if let url = Bundle.main.url(forResource: name, withExtension: "png"),
               let image = NSImage(contentsOf: url) {
                Image(nsImage: image).renderingMode(.template).resizable()
                    .foregroundStyle(tint).frame(width: width, height: height)
            }
        }.accessibilityHidden(true)
    }
}
struct BrandMark: View {
    let dark: Bool
    let lit: Bool
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 14).fill(dark ? Color.white : Color(red:0.125,green:0.13,blue:0.125))
            Path(BrandGeometry.bracket(mirrored:false)).fill(dark ? Color.black : Color.white)
            Path(BrandGeometry.bracket(mirrored:true)).fill(dark ? Color.black : Color.white)
            Circle().fill(lit ? Color(red:0.04,green:0.84,blue:0.16) :
                (dark ? Color(red:0.68,green:0.80,blue:0.70) : Color(red:0.19,green:0.31,blue:0.21)))
                .frame(width:BrandGeometry.dotDiameter,height:BrandGeometry.dotDiameter)
                .offset(x:BrandGeometry.dotCenter.x-BrandGeometry.dotDiameter/2,y:BrandGeometry.dotCenter.y-BrandGeometry.dotDiameter/2)
        }.frame(width:60,height:60)
         .accessibilityLabel(lit ? "Beat indicator active" : "Beat indicator idle")
    }
}
struct Panel: View {
    @StateObject private var model=BeatSession()
    @StateObject private var typing=TypingSession()
    @AppStorage("CapsCleet.darkTheme") private var darkTheme=false
    @AppStorage("CapsCleet.language") private var language="en"
    @AppStorage("CapsCleet.typingMax") private var typingMax=80
    @State private var idleBreathing=false
    @State private var typingActive=false
    private func syncLightModes(){
        typing.setMaximum(typingMax);typing.setModes(typing:typingActive,breathing:idleBreathing)
        if !typing.running {typingActive=false;idleBreathing=false}
    }
    private func tr(_ en:String,_ ru:String)->String {language == "ru" ? ru : en}
    @State private var capsOn=NSEvent.modifierFlags.contains(.capsLock)
    private let capsPoll=Timer.publish(every:0.2,on:.main,in:.common).autoconnect()
    private func translatedError(_ error:String)->String {
        guard language=="ru" else{return error}
        switch error {
        case "Keyboard backlight unavailable.":return "Подсветка клавиатуры недоступна."
        case "Restore brightness in Control Centre.":return "Восстанови яркость в Пункте управления."
        case "LED unavailable":return "Индикатор недоступен."
        case "System audio unavailable. Check the system audio permission.":return "Нет доступа к системному звуку. Проверь разрешение."
        case "System audio did not start. Check permission and retry. If it persists, restart your Mac.":return "Звук не запустился. Проверь разрешение и повтори попытку."
        default:return "Ошибка: "+error
        }
    }
    private var ink:Color{darkTheme ? .white : Color(red:0.12,green:0.12,blue:0.11)}
    private var background:Color{darkTheme ? Color(red:0.125,green:0.13,blue:0.125) : .white}
    var body: some View {
        VStack(spacing:0) {
            ZStack {
                Text("BETA").font(.system(size:10,weight:.semibold))
                    .tracking(0.7).foregroundStyle(ink.opacity(0.66))
                    .accessibilityLabel("Beta version")
                HStack(spacing:5) {
                    Spacer()
                    Button { language = language == "en" ? "ru" : "en" } label: {
                        Text(language.uppercased()).font(.system(size:10,weight:.semibold)).tracking(0.3)
                            .foregroundStyle(ink.opacity(0.84)).frame(width:28,height:30)
                    }.buttonStyle(.plain).accessibilityLabel(tr("Change language to Russian","Переключить на английский"))
                     .help(tr("Русский","English"))
                    Button { darkTheme.toggle() } label: {
                        Image(systemName:darkTheme ? "sun.max" : "moon.fill")
                            .font(.system(size:13,weight:.medium))
                            .foregroundStyle(ink.opacity(0.76))
                            .frame(width:30,height:30)
                            .background(Circle().fill(ink.opacity(0.055)))
                    }.buttonStyle(.plain)
                     .accessibilityLabel(darkTheme ? tr("Switch to light theme","Светлая тема") : tr("Switch to dark theme","Тёмная тема"))
                     .help(darkTheme ? tr("Light theme","Светлая тема") : tr("Dark theme","Тёмная тема"))
                }.padding(.horizontal,12)
            }.frame(height:32)
            HStack(spacing:13) {
                BrandMark(dark:darkTheme,lit:model.running && model.lit)
                VStack(spacing:5) {
                    BrandImage(name:"wordmark",width:144,height:27,tint:ink)
                    BrandImage(name:"slogan",width:119,height:12.5,tint:ink.opacity(0.82))
                }.accessibilityElement(children:.ignore)
                 .accessibilityLabel("CapsCleet. A little touch of light.")
            }.frame(maxWidth:.infinity,alignment:.leading).padding(.horizontal,14).padding(.top,8)
            HStack {
                VStack(alignment:.leading,spacing:2) {
                    Text(tr("Beat mode","Светомузыка")).font(.system(size:12,weight:.medium)).foregroundStyle(ink)
                    HStack(spacing:5) {
                        Text("Caps Lock").font(.system(size:10,weight:.regular))
                            .foregroundStyle(ink.opacity(0.76))
                        Text("·").font(.system(size:10,weight:.medium))
                            .foregroundStyle(ink.opacity(0.45))
                        Text(capsOn ? tr("ON","ВКЛ") : tr("OFF","ВЫКЛ"))
                            .font(.system(size:10,weight:.bold,design:.default))
                            .tracking(0.35)
                            .foregroundStyle(capsOn ?
                                (darkTheme ? Color(red:0.43,green:0.91,blue:0.56) : Color(red:0.07,green:0.41,blue:0.19))
                                : ink.opacity(0.66))
                            .frame(minWidth:24,alignment:.leading)
                    }.accessibilityElement(children:.ignore)
                     .accessibilityLabel(capsOn ? tr("Caps Lock is on","Caps Lock включён") : tr("Caps Lock is off","Caps Lock выключен"))
                     .help(tr("Actual typing state, independent of the blinking keyboard LED.","Фактическое состояние Caps Lock независимо от мигания индикатора."))
                }
                Spacer()
                Toggle(tr("Beat mode","Светомузыка"),isOn:Binding(get:{model.running},set:{if $0{model.start()}else{model.stop()}}))
                    .toggleStyle(.switch).labelsHidden().tint(Color(red:0.11,green:0.75,blue:0.27))
                    .disabled(model.cleanupPending)
            }.padding(.horizontal,14).padding(.top,12).padding(.bottom,12)
            Divider().padding(.horizontal,14)
            HStack {
                VStack(alignment:.leading,spacing:3) {
                    Text(tr("Typing glow","Подсветка от печати")).font(.system(size:12,weight:.medium)).foregroundStyle(ink)
                    Text(tr("Reacts to typing speed","Реакция на темп печати"))
                        .font(.system(size:10)).foregroundStyle(ink.opacity(0.76)).monospacedDigit()
                }
                Spacer()
                Toggle(tr("Typing glow","Подсветка от печати"),isOn:Binding(get:{typingActive},set:{typingActive=$0;syncLightModes()}))
                    .toggleStyle(.switch).labelsHidden().tint(Color(red:0.11,green:0.75,blue:0.27))
                    .help(tr("Uses only the number of keystrokes, never their contents.","Только число нажатий. Текст не читается и не записывается."))
            }.padding(.horizontal,14).padding(.vertical,12)
            VStack(alignment:.leading,spacing:4) {
                HStack {
                    Text(tr("Max brightness","Макс. яркость")).font(.system(size:10,weight:.medium)).foregroundStyle(ink.opacity(0.8))
                    Spacer()
                    Text("\(typingMax)%").font(.system(size:10,weight:.semibold)).monospacedDigit().foregroundStyle(ink)
                }
                Slider(value:Binding(get:{Double(typingMax)},set:{
                    let v=Int($0.rounded());typingMax=v;typing.setMaximum(v)
                }),in:10...80,step:5)
                    .tint(Color(red:0.11,green:0.75,blue:0.27))
                    .controlSize(.small)
                    .accessibilityLabel(tr("Maximum keyboard brightness","Максимальная яркость клавиатуры"))
                    .accessibilityValue("\(typingMax)%")
            }.padding(.horizontal,14).padding(.bottom,12)
            HStack {
                Text(tr("Backlight breathing","Дыхание подсветки")).font(.system(size:10,weight:.medium)).foregroundStyle(ink.opacity(0.85))
                Spacer()
                if idleBreathing && typing.isBreathing {
                    HStack(spacing:4) {
                        Circle().fill(Color(red:0.11,green:0.75,blue:0.27))
                            .opacity(0.20 + 0.80 * min(1, Double(typing.percent) / Double(max(10, typingMax))))
                            .frame(width:6,height:6)
                            .accessibilityHidden(true)
                        Text("\(typing.percent)%")
                            .font(.system(size:10,weight:.semibold))
                            .monospacedDigit().foregroundStyle(ink.opacity(0.84))
                    }.accessibilityElement(children:.ignore)
                        .accessibilityLabel(tr("Current backlight brightness: \(typing.percent)%","Текущая яркость: \(typing.percent)%"))
                }
                Toggle(tr("Backlight breathing","Дыхание подсветки"),isOn:Binding(get:{idleBreathing},set:{idleBreathing=$0;syncLightModes()}))
                    .toggleStyle(.switch).labelsHidden().controlSize(.mini).tint(Color(red:0.11,green:0.75,blue:0.27))
                    .help(tr("A slow, gentle 10-second glow when you pause typing.","Мягкое дыхание с периодом 10 секунд в паузах печати."))
            }.padding(.horizontal,14).padding(.bottom,12)
            if let error=typing.error {
                Text(translatedError(error)).font(.caption).foregroundStyle(ink.opacity(0.8))
                    .fixedSize(horizontal:false,vertical:true).padding(.horizontal,14).padding(.bottom,10)
            }
            if model.waitingForAudio && model.error==nil {
                Text(tr("Waiting for system audio…","Ожидание системного звука…")).font(.caption).foregroundStyle(ink.opacity(0.68))
                    .padding(.horizontal,14).padding(.bottom,10)
            }
            if model.cleanupPending && model.error==nil {
                Text(tr("Stopping audio…","Остановка звука…")).font(.caption).foregroundStyle(ink.opacity(0.68))
                    .padding(.horizontal,14).padding(.bottom,10)
            }
            if let error=model.error {
                Text(translatedError(error)).font(.caption).foregroundStyle(ink.opacity(0.8))
                    .fixedSize(horizontal:false,vertical:true).padding(.horizontal,14).padding(.bottom,10)
                    .accessibilityLabel(translatedError(error))
            }
        }.padding(.bottom,-32).frame(width:244).background(background).ignoresSafeArea(.container,edges:.top)
         .preferredColorScheme(darkTheme ? .dark : .light)
         .onAppear{capsOn=NSEvent.modifierFlags.contains(.capsLock);typing.setMaximum(typingMax);model.autoStart()}.onDisappear{model.stop();typing.stop()}
         .onReceive(capsPoll){_ in
            let actual=NSEvent.modifierFlags.contains(.capsLock)
            if capsOn != actual {capsOn=actual}
         }
         .onReceive(NotificationCenter.default.publisher(for:NSApplication.willTerminateNotification)){_ in model.stop();typing.stop()}
         .onChange(of:typing.running){_,running in if !running {typingActive=false;idleBreathing=false}}
         .onReceive(NSWorkspace.shared.notificationCenter.publisher(for:NSWorkspace.willSleepNotification)){_ in typing.stop()}
         .onReceive(NSWorkspace.shared.notificationCenter.publisher(for:NSWorkspace.sessionDidResignActiveNotification)){_ in typing.stop()}
    }
}
@main struct CapsDisco:App {
    init(){signal(SIGPIPE,SIG_IGN);if CommandLine.arguments.contains("--audio-worker"){runAudioWorker()};if CommandLine.arguments.contains("--self-test"){
        TypingEnvelope.selfTest()
        for elapsed in [0.0, 19.999, 20.0, 899.999, 900.0, 900.001, 3600.0, 86400.0] {
            precondition(BeatSession.stopReason(waitingForAudio:false,elapsed:elapsed,ledRunning:true,audioRunning:true)==nil)
        }
        precondition(BeatSession.stopReason(waitingForAudio:true,elapsed:19.999,ledRunning:true,audioRunning:true)==nil)
        precondition(BeatSession.stopReason(waitingForAudio:true,elapsed:20,ledRunning:true,audioRunning:true) != nil)
        precondition(BeatSession.stopReason(waitingForAudio:false,elapsed:3600,ledRunning:false,audioRunning:true)=="LED unavailable")
        precondition(BeatSession.stopReason(waitingForAudio:false,elapsed:3600,ledRunning:true,audioRunning:false) != nil)
        print("PASS: healthy session remains active beyond 15 minutes; startup and worker-failure stops preserved")
        let detector=BeatDetector(), rate=48000.0;var beats=0
        let silence=[Float](repeating:0,count:480)
        for _ in 0..<100 {let (level,beat)=silence.withUnsafeBufferPointer{detector.process($0,rate:rate,channels:1,sensitivity:0.6)};precondition(level==0 && !beat)}
        var t=0.0
        for n in 0..<200 {let a:Float=n%60<7 ? 0.3:0.0;let signal=(0..<480).map{_ -> Float in defer{t+=1/rate};return a*Float(sin(2*Double.pi*80*t))};let (_,beat)=signal.withUnsafeBufferPointer{detector.process($0,rate:rate,channels:1,sensitivity:0.6)};if beat{beats+=1}}
        precondition(beats>=2 && beats<=4)
        let fast=BeatDetector();var fastHits=0
        for n in 0..<300 {
            let a:Float=n%35<5 ? 0.5:0.0
            let pulse=(0..<480).map{ i in a*Float(sin(2*Double.pi*80*Double(n*480+i)/rate)) }
            let (_,hit)=pulse.withUnsafeBufferPointer{fast.process($0,rate:rate,channels:1,sensitivity:0.6,minimumInterval:1.0/3.0)}
            if hit {fastHits+=1}
        }
        precondition(fastHits>=6 && fastHits<=9,"3 Hz detector test: \(fastHits)")
        print("PASS: adjustable 3 Hz detector; hits=\(fastHits)")
        for hz in [10.0,1000.0] {
            let rejected=BeatDetector(); var falseBeats=0
            for n in 0..<200 {
                let a:Float=n%60<7 ? 0.3:0.0
                let wave=(0..<480).map{ i in a*Float(sin(2*Double.pi*hz*Double(n*480+i)/rate)) }
                let (_,hit)=wave.withUnsafeBufferPointer{rejected.process($0,rate:rate,channels:1,sensitivity:0.6)}
                if hit{falseBeats+=1}
            }
            precondition(falseBeats<=1,"Off-band impulses: \(hz) Hz, \(falseBeats)")
            print("PASS: off-band \(hz) Hz, hits=\(falseBeats)")
        }
        print("PASS: silence, bass detection, flash rate; beats=\(beats)");exit(0)
    }}
    var body:some Scene{Window("CapsCleet", id:"main"){Panel()}.windowStyle(.hiddenTitleBar).windowResizability(.contentSize)}
}
