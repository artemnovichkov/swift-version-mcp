import MCP
import Foundation

let server = Server(name: "Swift Version Server", version: "1.0.0")

let tool = Tool(name: "swift_version",
                description: "Returns the current Swift version",
                inputSchema: [
                    "type": "object",
                    "additionalProperties": false
                ])

await server.addTool(tool) { _, _ in
    .text(swiftVersion() ?? "No version")
}

func swiftVersion() -> String? {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = ["swift", "--version"]

    let outputPipe = Pipe()
    process.standardOutput = outputPipe

    do {
        try process.run()
        process.waitUntilExit()

        let data = outputPipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)
    } catch {
        return "Error running swift-version: \(error)"
    }
}

try await server.start(transport: StdioTransport())
try await server.waitUntilFinished()
