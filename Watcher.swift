// Spots builds, tests and installs by looking at what is running, so it works from any
// terminal, editor or coding agent with no setup.
import Darwin
import Foundation

// What a command line is doing, or nil if it is nothing worth animating.
func classify(_ argv: [String]) -> String? {
    // Tools like npm rewrite their whole command line into one string, so split on spaces.
    var words = argv.joined(separator: " ").split(separator: " ").map(String.init)
    guard !words.isEmpty else { return nil }
    func base(_ s: String) -> String { (s as NSString).lastPathComponent.lowercased() }
    var tool = base(words.removeFirst())

    // Java build tools are recognised by their launcher class.
    if tool == "java" {
        let all = words.joined(separator: " ")
        let gradle = all.contains("GradleWrapperMain") || all.contains("gradle-wrapper.jar") || all.contains("org.gradle.launcher.GradleMain")
        guard gradle || all.contains("plexus.classworlds.launcher") else { return nil }
        return words.contains { $0.lowercased().hasSuffix("test") || $0 == "verify" } ? "test" : "build"
    }
    // For scripts, the script is the real tool.
    if ["node", "ruby", "bash", "sh"].contains(tool) || tool.hasPrefix("python") {
        if let i = words.firstIndex(of: "-m"), i + 1 < words.count {
            tool = words[i + 1]
            words.removeFirst(i + 2)
        } else {
            guard let i = words.firstIndex(where: { !$0.hasPrefix("-") }), !words[..<i].contains("-c") else { return nil }
            tool = base(words[i])
            words.removeFirst(i + 1)
        }
        for ext in [".js", ".cjs", ".mjs", ".rb", ".py", ".sh"] where tool.hasSuffix(ext) { tool.removeLast(ext.count) }
        if tool == "npm-cli" { tool = "npm" }
    }

    // Watchers and dev servers never finish, so they are not builds.
    if words.contains(where: { ["--watch", "-w", "watch", "serve", "dev", "start", "--version", "-v", "-vV", "--help"].contains($0) }) { return nil }

    let plain = words.filter { !$0.hasPrefix("-") && !$0.hasPrefix("+") }
    let sub = plain.first ?? ""

    switch tool {
    case "xcodebuild": return words.contains("test") ? "test" : words.contains("-list") || words.contains("-showBuildSettings") ? nil : "build"
    case "swift-build", "swiftc", "swift-frontend", "rustc", "javac", "kotlinc", "cc1", "cc1plus", "tsc": return "build"
    case "clang", "clang++", "gcc", "g++": return words.contains("-c") || words.contains("-o") ? "build" : nil
    case "swift-test", "pytest", "jest", "rspec", "ctest", "phpunit": return "test"
    case "vitest": return words.contains("run") ? "test" : nil
    case "make", "gmake", "ninja":
        return plain.contains("test") || plain.contains("check") ? "test" : plain.contains("install") ? "install" : "build"
    case "cmake": return words.contains("--build") ? "build" : nil
    case "vite", "next", "nuxt", "astro", "expo", "flutter", "dotnet", "go", "cargo", "swift", "docker", "podman":
        if sub == "test" { return "test" }
        if ["build", "publish", "archive", "bundle", "check", "clippy", "compile", "buildx"].contains(sub) { return "build" }
        if sub == "compose" { return plain.dropFirst().first == "build" ? "build" : nil }
        return sub == "install" || sub == "add" ? "install" : nil
    case "webpack", "rollup": return "build"
    case "npm", "pnpm", "yarn", "bun":
        let script = sub == "run" ? plain.dropFirst().first ?? "" : sub
        if script.hasPrefix("build") { return "build" }
        if script.hasPrefix("test") { return "test" }
        return ["install", "i", "ci", "add"].contains(sub) ? "install" : nil
    case "pip", "pip3", "brew", "gem", "bundle", "pod", "poetry", "composer", "uv":
        return words.contains("install") || sub == "add" || sub == "upgrade" || sub == "sync" ? "install" : nil
    case "git":
        var rest = words[...]
        while let first = rest.first, first.hasPrefix("-") { rest = rest.dropFirst(first == "-C" || first == "-c" ? 2 : 1) }
        let command = rest.first ?? ""
        return ["push", "pull", "clone"].contains(command) && !words.contains("--dry-run") ? command : nil
    default: return nil
    }
}

private func arguments(of pid: pid_t) -> [String] {
    var mib: [Int32] = [CTL_KERN, KERN_PROCARGS2, pid]
    var size = 0
    guard sysctl(&mib, 3, nil, &size, nil, 0) == 0, size > 4 else { return [] }
    var buffer = [UInt8](repeating: 0, count: size)
    guard sysctl(&mib, 3, &buffer, &size, nil, 0) == 0, size > 4 else { return [] }
    let count = buffer.withUnsafeBytes { Int($0.load(as: Int32.self)) }
    // Layout: argc, executable path, zero padding, then argc zero-terminated arguments.
    var i = 4
    while i < size && buffer[i] != 0 { i += 1 }
    while i < size && buffer[i] == 0 { i += 1 }
    var result: [String] = []
    while i < size && result.count < count {
        let start = i
        while i < size && buffer[i] != 0 { i += 1 }
        result.append(String(decoding: buffer[start..<i], as: UTF8.self))
        i += 1
    }
    return result
}

// The kinds of work this user's processes are doing right now.
func runningKinds() -> Set<String> {
    var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_UID, Int32(getuid())]
    var size = 0
    guard sysctl(&mib, 4, nil, &size, nil, 0) == 0 else { return [] }
    var list = [kinfo_proc](repeating: kinfo_proc(), count: size / MemoryLayout<kinfo_proc>.stride + 16)
    size = list.count * MemoryLayout<kinfo_proc>.stride
    guard sysctl(&mib, 4, &list, &size, nil, 0) == 0 else { return [] }
    return Set(list.prefix(size / MemoryLayout<kinfo_proc>.stride).compactMap { classify(arguments(of: $0.kp_proc.p_pid)) })
}

// Turns "what is running" into start and done events, ignoring blips and the gaps between
// the many short processes that make up one build.
struct Watcher {
    var active: String?
    private var candidate: (kind: String, since: Date)?
    private var goneSince: Date?

    // `busy`: something with better information (a shell wrapper or hook) is already animating.
    mutating func tick(_ found: Set<String>, busy: Bool, now: Date = Date()) -> (action: String, kind: String)? {
        if let kind = active {
            if found.contains(kind) { goneSince = nil; return nil }
            let since = goneSince ?? now
            goneSince = since
            guard now.timeIntervalSince(since) >= 3 else { return nil }
            active = nil
            goneSince = nil
            return ("done", kind)
        }
        guard !busy, let kind = ["test", "install", "push", "pull", "clone", "build"].first(where: found.contains) else {
            candidate = nil
            return nil
        }
        if candidate?.kind != kind { candidate = (kind, now) }
        guard now.timeIntervalSince(candidate!.since) >= 1.5 else { return nil }
        candidate = nil
        active = kind
        return ("start", kind)
    }
}
