import Foundation
import SignoffToolSupport

#if OpenVAFCLI

package struct FoundationOpenVAFProcessRunner: OpenVAFProcessRunning {
    package init() {}

    package func run(_ command: OpenVAFProcessCommand) async throws -> OpenVAFProcessResult {
        let process = Process()
        process.executableURL = command.executableURL
        process.arguments = command.arguments
        process.environment = command.environment
        process.currentDirectoryURL = command.workingDirectory
        let startedAt = Date()
        let runner: any TimedProcessRunning = TimedProcessRunner(
            timeoutSeconds: command.timeout.secondsValue,
            terminationGraceSeconds: command.terminationGrace.secondsValue,
            pipeDrainGraceSeconds: command.postExitOutputDrainGrace.secondsValue,
            maximumOutputByteCount: command.maximumOutputByteCount,
            cleanupTimeoutSeconds: command.cleanupTimeout.secondsValue
        )
        do {
            let result = try await runner.run(process: process, control: nil)
            return OpenVAFProcessResult(exitCode: result.exitCode,
                standardOutputData: result.standardOutputData, standardErrorData: result.standardErrorData,
                startedAt: startedAt, finishedAt: Date())
        } catch let error as TimedProcessError {
            switch error {
            case .launchFailed(let path, let message):
                throw OpenVAFProcessError.launchFailed(executablePath: path, message: message)
            case .invalidConfiguration(let message):
                throw OpenVAFProcessError.launchFailed(executablePath: command.executableURL.path, message: message)
            case .executionFailed(let failure):
                throw OpenVAFProcessError.executionFailed(failure, startedAt: startedAt, finishedAt: Date())
            }
        }
    }
}

private extension Duration {
    var secondsValue: Double {
        let components = self.components
        return Double(components.seconds) + Double(components.attoseconds) / 1_000_000_000_000_000_000
    }
}

#endif
