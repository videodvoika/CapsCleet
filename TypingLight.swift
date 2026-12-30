import SwiftUI
import CoreGraphics
import AppKit
// No event taps, key codes, text, event history, files, or network.
// Only an aggregate count of keyDown events from the OS, sampled in memory.
struct TypingEnvelope {
    var level:Double = 0.02
    var heat:Double = 0
    var idleElapsed:Double = 0
    static let idleDelay=2.0
    static let breathingPeriod=10.0
    mutating func step(delta:UInt32, dt:Double, ceiling:Double=0.80, breathing:Bool=false, typing:Bool=true, baseline:Double=0.02) -> Double {
        let limit=min(0.80,max(0.10,ceiling))
        let seconds=max(0.01,min(1,dt))
        heat = typing ? min(12, heat * exp(-seconds/0.85) + Double(min(delta,20))) : 0
        idleElapsed = delta>0 ? 0 : idleElapsed+seconds
        let typingTarget = 0.02 + (limit-0.02)*min(1,heat/7)
        var target=typing ? typingTarget : min(limit,max(0.02,baseline))
        if breathing && idleElapsed>=Self.idleDelay {
            // Slow 10s raised cosine across the user-selected brightness range.
            let phase=(idleElapsed-Self.idleDelay).truncatingRemainder(dividingBy:Self.breathingPeriod)
            let wave=0.5-0.5*cos(2*Double.pi*phase/Self.breathingPeriod)
            let idlePeak=limit
            target=max(typing ? typingTarget : 0.02,0.02+(idlePeak-0.02)*wave)
        }
        let tau = target > level ? 0.20 : 0.65
        level += (target-level)*(1-exp(-seconds/tau))
        level = min(limit, max(0.02,level))
        if level<0.025 {level=0.02}
        return level
    }
    static func delta(previous:UInt32,current:UInt32)->UInt32 {
        // Window-server reset or wrap must not cause a flash.
        current >= previous ? min(20,current-previous) : 0
    }
    static func selfTest() {
        var e=TypingEnvelope()
        for _ in 0..<50 { _=e.step(delta:0,dt:0.10) }
        precondition(e.level==0.02)
        for _ in 0..<30 { _=e.step(delta:1,dt:0.10) }
        let typing=e.level;precondition(typing>0.5 && typing<=0.8)
        for _ in 0..<80 { _=e.step(delta:0,dt:0.10) }
        precondition(e.level<0.03)
        precondition(delta(previous:100,current:98)==0 && delta(previous:123,current:129)==6)
        precondition(delta(previous:0,current:1000)==20)
        for limit in [0.10,0.40,0.80] {
            var profile=TypingEnvelope()
            for _ in 0..<60 { _=profile.step(delta:3,dt:0.10,ceiling:limit) }
            precondition(abs(profile.level-limit)<0.005)
            _=profile.step(delta:3,dt:0.10,ceiling:0.10)
            precondition(profile.level<=0.10)
        }
        print("PASS: typing intensity, smooth idle decay, brightness limits 10/40/80%, downward limit and counter reset")
        var breath=TypingEnvelope()
        for _ in 0..<20 { _=breath.step(delta:0,dt:0.1,breathing:true) }
        precondition(breath.level<0.03)
        for _ in 0..<50 { _=breath.step(delta:0,dt:0.1,breathing:true) }
        precondition(breath.level>0.70 && breath.level<=0.80)
        for _ in 0..<50 { _=breath.step(delta:0,dt:0.1,breathing:true) }
        precondition(breath.level<0.09)
        for _ in 0..<50 { _=breath.step(delta:0,dt:0.1,breathing:true) }
        precondition(breath.level>0.70)
        _=breath.step(delta:3,dt:0.1,breathing:true)
        precondition(breath.idleElapsed==0)
        for _ in 0..<80 { _=breath.step(delta:0,dt:0.1,ceiling:0.10,breathing:false) }
        precondition(breath.level<0.03)
        var alone=TypingEnvelope()
        for _ in 0..<70 { _=alone.step(delta:0,dt:0.1,breathing:true,typing:false,baseline:0.2) }
        precondition(alone.level>0.70)
        _=alone.step(delta:1,dt:0.1,breathing:true,typing:false,baseline:0.2)
        precondition(alone.idleElapsed==0 && alone.heat==0)
        print("PASS: 10s breathing cycles, independent breathing, idle delay, new typing interrupt, disabled fallback")
    }
}
final class TypingSession:ObservableObject {
    @Published private(set) var running=false
    @Published private(set) var percent=0
    @Published private(set) var isBreathing=false
    private var idleBreathing=false
    private var typingEnabled=false
    private var originalBrightness=0.02
    func setModes(typing:Bool, breathing:Bool) {
        typingEnabled=typing;idleBreathing=breathing
        if !breathing {isBreathing=false}
        if typing || breathing {start()} else {stop()}
    }
    @Published private(set) var error:String?
    private var timer:Timer?
    private(set) var maximumPercent:Int=80
    func setMaximum(_ value:Int) {
        maximumPercent=max(10,min(80,value))
        if running && lastWritten>Double(maximumPercent)/100 {
            let limit=Double(maximumPercent)/100
            guard ccKeyboardSet(Float(limit)) else{stop();error="Keyboard backlight unavailable.";return}
            envelope.level=limit;lastWritten=limit;percent=maximumPercent
        }
    }
    private var envelope=TypingEnvelope()
    private var previous:UInt32=0
    private var lastTime=0.0
    private var lastWritten:Double = -1
    private func count()->UInt32 {
        CGEventSource.counterForEventType(.hidSystemState,eventType:.keyDown)
    }
    func start() {
        guard !running else{return}
        error=nil
        var original:Float=0
        guard ccKeyboardBegin(&original) else{error="Keyboard backlight unavailable.";return}
        originalBrightness=Double(original)
        envelope=TypingEnvelope(level:Double(original))
        previous=count();lastTime=ProcessInfo.processInfo.systemUptime
        lastWritten=Double(original);percent=Int((Double(original)*100).rounded())
        running=true
        let t=Timer(timeInterval:0.10,repeats:true){[weak self] _ in self?.tick()}
        timer=t;RunLoop.main.add(t,forMode:.common)
    }
    private func tick() {
        guard running else{return}
        let now=ProcessInfo.processInfo.systemUptime, current=count()
        let d=TypingEnvelope.delta(previous:previous,current:current)
        let dt=now-lastTime;previous=current;lastTime=now
        if dt>2 {stop();return}
        let level=envelope.step(delta:d,dt:dt,ceiling:Double(maximumPercent)/100,breathing:idleBreathing,typing:typingEnabled,baseline:originalBrightness)
        let breathingNow=idleBreathing && envelope.idleElapsed>=TypingEnvelope.idleDelay
        if breathingNow != isBreathing {isBreathing=breathingNow}
        if abs(level-lastWritten)>=0.012 || (level==0.02 && lastWritten != level) {
            guard ccKeyboardSet(Float(level)) else{stop();error="Keyboard backlight unavailable.";return}
            lastWritten=level
        }
        let p=Int((lastWritten*100).rounded())
        if p != percent {percent=p}
    }
    func stop() {
        timer?.invalidate();timer=nil
        if running && !ccKeyboardRestore(){error="Restore brightness in Control Centre."}
        running=false;percent=0;isBreathing=false
    }
}
