import SwiftUI
import Foundation
import AppKit

struct ReleaseVersion:Comparable,Equatable {
    let major:Int,minor:Int,patch:Int
    init?(_ text:String) {
        let parts=text.split(separator:".",omittingEmptySubsequences:false)
        guard parts.count==3,parts.allSatisfy({!$0.isEmpty && $0.utf8.allSatisfy{(48...57).contains($0)} && $0.count<=5}),
              let a=Int(parts[0]),let b=Int(parts[1]),let c=Int(parts[2]) else{return nil}
        major=a;minor=b;patch=c
    }
    var text:String {"\(major).\(minor).\(patch)"}
    static func <(a:Self,b:Self)->Bool {(a.major,a.minor,a.patch)<(b.major,b.minor,b.patch)}
}
struct GitHubBetaRelease:Decodable {
    let tag_name:String
    let draft:Bool
    let prerelease:Bool
    let published_at:Date?
}
enum UpdateEligibility {
    static let grace:TimeInterval=7200
    static func newest(_ list:[GitHubBetaRelease],installed:ReleaseVersion,serverDate:Date)->ReleaseVersion? {
        list.compactMap { r -> ReleaseVersion? in
            guard !r.draft,r.prerelease,r.tag_name.hasPrefix("v"),r.tag_name.hasSuffix("-beta"),
                  let published=r.published_at,serverDate.timeIntervalSince(published)>=grace,
                  let version=ReleaseVersion(String(r.tag_name.dropFirst().dropLast(5))),version>installed,
                  r.tag_name=="v"+version.text+"-beta" else {return nil}
            return version
        }.max()
    }
    static func decode(_ data:Data)throws->[GitHubBetaRelease] {
        let decoder=JSONDecoder();decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([GitHubBetaRelease].self,from:data)
    }
    static func releaseURL(_ version:ReleaseVersion)->URL {
        // Only a fixed, trusted repository and canonical version string.
        URL(string:"https://github.com/videodvoika/CapsCleet/releases/tag/v"+version.text+"-beta")!
    }
    static func selfTest() {
        let now=Date(timeIntervalSince1970:1000000),current=ReleaseVersion("0.5.18")!
        let r=GitHubBetaRelease(tag_name:"v0.5.19-beta",draft:false,prerelease:true,published_at:now)
        precondition(newest([r],installed:current,serverDate:now.addingTimeInterval(7199))==nil)
        precondition(newest([r],installed:current,serverDate:now.addingTimeInterval(7200))?.text=="0.5.19")
        let invalid=[
            GitHubBetaRelease(tag_name:"v9.9.9-beta",draft:true,prerelease:true,published_at:now),
            GitHubBetaRelease(tag_name:"v0.5.18-beta",draft:false,prerelease:true,published_at:now),
            GitHubBetaRelease(tag_name:"v9.9.9-beta/evil",draft:false,prerelease:true,published_at:now),
            GitHubBetaRelease(tag_name:"v9.9.9-beta",draft:false,prerelease:true,published_at:nil),
            GitHubBetaRelease(tag_name:"v9.9.9-beta",draft:false,prerelease:false,published_at:now)]
        precondition(newest(invalid,installed:current,serverDate:now.addingTimeInterval(9000))==nil)
        precondition(ReleaseVersion("0.5.9")!<ReleaseVersion("0.5.10")!)
        precondition(ReleaseVersion("0.5.-1")==nil && ReleaseVersion("0.5")==nil)
        precondition(releaseURL(ReleaseVersion("0.5.19")!).absoluteString=="https://github.com/videodvoika/CapsCleet/releases/tag/v0.5.19-beta")
        let data=Data("[{\"tag_name\":\"v0.5.19-beta\",\"draft\":false,\"prerelease\":true,\"published_at\":\"2026-12-30T12:00:00Z\"}]".utf8)
        precondition((try? decode(data).count)==1)
        precondition((try? decode(Data("invalid".utf8)))==nil)
        print("PASS: update grant at 7200s exactly; draft, old, malformed, missing timestamp excluded; fixed URL, JSON")
    }
}
@MainActor final class UpdateChecker:ObservableObject {
    enum State:Equatable {case idle,checking,current,available(ReleaseVersion),unavailable}
    @Published private(set) var state:State = .idle
    @Published private(set) var showManualResult=false
    private var feedback:Task<Void,Never>?
    private var timer:Timer?
    private var task:Task<Void,Never>?
    // No token, telemetry, installation or shell commands. Metadata only.
    private let endpoint=URL(string:"https://api.github.com/repos/videodvoika/CapsCleet/releases?per_page=30")!
    func start(){
        guard timer==nil else{return}
        check()
        timer=Timer.scheduledTimer(withTimeInterval:900,repeats:true){[weak self] _ in
            Task{ @MainActor in self?.check() }
        }
    }
    func stop(){timer?.invalidate();timer=nil;task?.cancel();task=nil;feedback?.cancel();feedback=nil;showManualResult=false}
    func check(manual:Bool=false){
        guard state != .checking else{return}
        feedback?.cancel();feedback=nil;showManualResult=false
        guard let version=Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
              let installed=ReleaseVersion(version) else{state = .unavailable;return}
        state = .checking
        task=Task{[weak self] in
            guard let self else{return}
            do{
                var req=URLRequest(url:self.endpoint,cachePolicy:.reloadIgnoringLocalCacheData,timeoutInterval:10)
                req.setValue("application/vnd.github+json",forHTTPHeaderField:"Accept")
                req.setValue("CapsCleet-UpdateCheck",forHTTPHeaderField:"User-Agent")
                let config=URLSessionConfiguration.ephemeral;config.httpCookieStorage=nil;config.urlCredentialStorage=nil
                let session=URLSession(configuration:config);defer{session.finishTasksAndInvalidate()}
                let (data,response)=try await session.data(for:req)
                guard !Task.isCancelled else{return}
                guard let http=response as? HTTPURLResponse,http.statusCode==200,
                    http.url?.scheme=="https",http.url?.host=="api.github.com",
                    http.url?.path=="/repos/videodvoika/CapsCleet/releases",
                    data.count<=2_000_000,
                    let stamp=http.value(forHTTPHeaderField:"Date") else{self.state = .unavailable;return}
                let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.timeZone=TimeZone(secondsFromGMT:0);f.dateFormat="EEE, dd MMM yyyy HH:mm:ss zzz"
                guard let trustedDate=f.date(from:stamp) else{self.state = .unavailable;return}
                let releases=try UpdateEligibility.decode(data)
                if let newest=UpdateEligibility.newest(releases,installed:installed,serverDate:trustedDate) {
                    self.state = .available(newest)
                } else {
                    self.state = .current
                    if manual {
                        self.showManualResult=true
                        self.feedback=Task { @MainActor [weak self] in
                            try? await Task.sleep(nanoseconds:4_000_000_000)
                            if !Task.isCancelled {self?.showManualResult=false}
                        }
                    }
                }
            }catch{
                if !Task.isCancelled {self.state = .unavailable}
            }
        }
    }
    func openUpdate(){
        guard case let .available(version)=state else{return}
        NSWorkspace.shared.open(UpdateEligibility.releaseURL(version))
    }
}
