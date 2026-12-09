import AppKit
import UniformTypeIdentifiers

let args = Array(CommandLine.arguments.dropFirst())
guard let appPath = args.first else {
    FileHandle.standardError.write("usage: set-default.swift <app> [type or .extension]...\n".data(using: .utf8)!)
    exit(2)
}
let app = URL(fileURLWithPath: appPath)
var types: [UTType] = []
for name in args.dropFirst() {
    let type = name.hasPrefix(".") ? UTType(filenameExtension: String(name.dropFirst())) : UTType(name)
    if let type, !types.contains(type) { types.append(type) } else if type == nil { print("skip \(name): no such type") }
}
var failed = 0
let group = DispatchGroup()
for type in types {
    group.enter()
    NSWorkspace.shared.setDefaultApplication(at: app, toOpen: type) { error in
        if let error { failed += 1; print("\(type.identifier): \(error.localizedDescription)") }
        group.leave()
    }
}
group.notify(queue: .main) {
    print("\(app.deletingPathExtension().lastPathComponent) is the default for \(types.count - failed) of \(types.count) types")
    exit(failed == 0 ? 0 : 1)
}
RunLoop.main.run()
