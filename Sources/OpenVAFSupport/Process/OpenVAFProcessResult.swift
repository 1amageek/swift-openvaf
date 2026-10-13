import Foundation

#if OpenVAFCLI

package struct OpenVAFProcessResult: Sendable, Equatable {
    package let exitCode: Int32
    package let standardOutputData: Data
    package let standardErrorData: Data
    package var standardOutput: String { String(decoding: standardOutputData, as: UTF8.self) }
    package var standardError: String { String(decoding: standardErrorData, as: UTF8.self) }
    package let startedAt: Date
    package let finishedAt: Date

    package init(
        exitCode: Int32,
        standardOutput: String,
        standardError: String,
        startedAt: Date,
        finishedAt: Date
    ) {
        self.exitCode = exitCode
        self.standardOutputData = Data(standardOutput.utf8)
        self.standardErrorData = Data(standardError.utf8)
        self.startedAt = startedAt
        self.finishedAt = finishedAt
    }
    package init(exitCode: Int32, standardOutputData: Data, standardErrorData: Data,
        startedAt: Date, finishedAt: Date) {
        self.exitCode = exitCode
        self.standardOutputData = standardOutputData
        self.standardErrorData = standardErrorData
        self.startedAt = startedAt
        self.finishedAt = finishedAt
    }
}

#endif
