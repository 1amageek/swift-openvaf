import Foundation

#if OpenVAFCLI

package struct OpenVAFProcessCommand: Sendable, Equatable {
    package let executableURL: URL
    package let arguments: [String]
    package let environment: [String: String]?
    package let workingDirectory: URL
    package let timeout: Duration
    package let terminationGrace: Duration
    package let maximumOutputByteCount: UInt64
    package let cleanupTimeout: Duration
    package let postExitOutputDrainGrace: Duration

    package init(
        maximumOutputByteCount: UInt64,
        cleanupTimeout: Duration,
        executableURL: URL,
        arguments: [String],
        environment: [String: String]?,
        workingDirectory: URL,
        timeout: Duration,
        terminationGrace: Duration,
        postExitOutputDrainGrace: Duration = .milliseconds(100)
    ) {
        self.executableURL = executableURL
        self.arguments = arguments
        self.environment = environment
        self.workingDirectory = workingDirectory
        self.maximumOutputByteCount = maximumOutputByteCount
        self.cleanupTimeout = cleanupTimeout
        self.timeout = timeout
        self.terminationGrace = terminationGrace
        self.postExitOutputDrainGrace = postExitOutputDrainGrace
    }
}

#endif
