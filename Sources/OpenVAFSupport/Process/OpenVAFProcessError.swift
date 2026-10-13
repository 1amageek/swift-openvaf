import Foundation
import SignoffToolSupport

#if OpenVAFCLI

package enum OpenVAFProcessError: Error, Sendable, Equatable {
    case executionFailed(TimedProcessFailure, startedAt: Date, finishedAt: Date)
    case launchFailed(executablePath: String, message: String)
    case timedOut(
        executablePath: String,
        timeout: Duration,
        standardOutput: String,
        standardError: String,
        startedAt: Date,
        finishedAt: Date
    )
    case cancelled(
        executablePath: String,
        standardOutput: String,
        standardError: String,
        startedAt: Date,
        finishedAt: Date
    )
}

#endif
