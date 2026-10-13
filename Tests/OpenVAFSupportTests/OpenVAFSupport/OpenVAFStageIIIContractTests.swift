import Foundation
import Testing
@testable import OpenVAFSupport

#if OpenVAFCLI

@Suite("OpenVAF Stage III contracts", .timeLimit(.minutes(1)))
struct OpenVAFStageIIIContractTests {
    @Test("Missing version refuses compilation")
    func missingVersionRefusesCompilation() async throws {
        let root = try sandbox()
        defer { remove(root) }
        let executable = try script("printf unknown\\n", root: root)
        let source = root.appendingPathComponent("model.va")
        try Data("module model; endmodule".utf8).write(to: source)
        let compiler: any OpenVAFCompiler = CommandLineOpenVAFCompiler(configuration: configuration(executable))
        #expect(await compiler.availability().isAvailable == false)
        do {
            _ = try await compiler.compile(sourceAt: source, to: root.appendingPathComponent("output"))
            Issue.record("Missing version must refuse compilation")
        } catch {
            guard case .unverifiedInstallation = error else { throw error }
            #expect(try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("output").path).isEmpty)
        }
    }

    @Test("Staged input mutation refuses successful evidence")
    func stagedInputMutationRefusesSuccess() async throws {
        let root = try sandbox()
        defer { remove(root) }
        let executable = try script("""
        if [ "$1" = --version ]; then printf 'OpenVAF 23.5.0\\n'; exit 0; fi
        printf changed > "$1"
        printf output > "${1%.*}.osdi"
        printf observed
        """, root: root)
        let source = root.appendingPathComponent("model.va")
        try Data("module model; endmodule".utf8).write(to: source)
        let compiler: any OpenVAFCompiler = CommandLineOpenVAFCompiler(configuration: configuration(executable))
        do {
            _ = try await compiler.compile(sourceAt: source, to: root.appendingPathComponent("output"))
            Issue.record("Changed input must refuse successful evidence")
        } catch {
            guard case .inputChanged(_, let output, _) = error else { throw error }
            #expect(output == Data("observed".utf8))
        }
    }

    @Test("Timeout preserves raw bytes in process owner and retained log")
    func timeoutPreservesRawBytes() async throws {
        let root = try sandbox()
        defer { remove(root) }
        let executable = try script("""
        if [ "$1" = --version ]; then printf 'OpenVAF 23.5.0\\n'; exit 0; fi
        printf '\\377'
        sleep 5
        """, root: root)
        let source = root.appendingPathComponent("model.va")
        try Data("module model; endmodule".utf8).write(to: source)
        var config = configuration(executable)
        config.compileTimeout = .milliseconds(100)
        let compiler: any OpenVAFCompiler = CommandLineOpenVAFCompiler(configuration: config)
        do {
            _ = try await compiler.compile(sourceAt: source, to: root.appendingPathComponent("output"))
            Issue.record("Expected timeout")
        } catch {
            guard case .processFailed(let failure, let optionalReport, let evidenceFailure) = error else { throw error }
            #expect(failure.cause == .timedOut(timeoutSeconds: 0.1))
            #expect(failure.standardOutputData == Data([255]))
            #expect(failure.cleanupHandle == nil)
            #expect(evidenceFailure == nil)
            let report = try #require(optionalReport)
            let output = try #require(report.artifactBindings.first {
                guard $0.descriptor.kind == .log else { return false }
                return try $0.localFileURL().lastPathComponent == "openvaf.stdout.log"
            })
            #expect(try Data(contentsOf: output.localFileURL()) == Data([255]))
            #expect(report.provenance.producer.build != nil)
        }
    }

    @Test("Changed failed-process input cannot produce a false report binding")
    func failedProcessInputMutationPreservesOwnerAndRefusesReport() async throws {
        let root = try sandbox()
        defer { remove(root) }
        let executable = try script("""
        if [ "$1" = --version ]; then printf 'OpenVAF 23.5.0\\n'; exit 0; fi
        printf changed > "$1"
        printf '\\377'
        sleep 5
        """, root: root)
        let source = root.appendingPathComponent("model.va")
        try Data("module model; endmodule".utf8).write(to: source)
        var config = configuration(executable)
        config.compileTimeout = .milliseconds(100)
        let compiler: any OpenVAFCompiler = CommandLineOpenVAFCompiler(configuration: config)
        do {
            _ = try await compiler.compile(sourceAt: source, to: root.appendingPathComponent("output"))
            Issue.record("Expected timeout with refused report binding")
        } catch {
            guard case .processFailed(let failure, let report, let evidenceFailure) = error else { throw error }
            #expect(failure.cause == .timedOut(timeoutSeconds: 0.1))
            #expect(failure.standardOutputData == Data([255]))
            #expect(failure.cleanupHandle == nil)
            #expect(report == nil)
            #expect(evidenceFailure?.contains("Staged input changed") == true)
        }
    }

    private func configuration(_ executable: URL) -> OpenVAFConfiguration {
        OpenVAFConfiguration(maximumOutputByteCount: 64, cleanupTimeout: .seconds(2),
            executable: .path(executable.path), terminationGrace: .milliseconds(10))
    }

    private func sandbox() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("openvaf-stageIII-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        return root
    }

    private func script(_ body: String, root: URL) throws -> URL {
        let executable = root.appendingPathComponent("openvaf")
        try Data(("#!/bin/sh\nset -eu\n" + body + "\n").utf8).write(to: executable)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: executable.path)
        return executable
    }

    private func remove(_ root: URL) {
        do { try FileManager.default.removeItem(at: root) }
        catch { Issue.record("Sandbox cleanup failed: \(error)") }
    }
}

#endif
