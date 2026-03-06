import Foundation
import ZeticMLange

actor LLMService {
    enum LLMError: Error, Equatable {
        case notPrepared
        case sdkInitializerUnavailable
    }

    private var model: ZeticMLangeLLMModel?
    private var stopRequested = false

    deinit {
        try? model?.cleanUp()
    }

    func prepareModel(onState: @escaping (ModelLoadingState) -> Void) async throws {
        onState(ModelLoadingState(stage: .downloading, progress: 0))

#if compiler(>=5.3) && $NonescapableTypes
        let loadedModel = try ZeticMLangeLLMModel(
            personalKey: AppConfig.personalKey,
            name: AppConfig.modelID,
            version: Optional<Int>.none,
            modelMode: LLMModelMode.RUN_SPEED,
            onDownload: { progress in
                onState(ModelLoadingState(stage: .downloading, progress: progress))
            }
        )

        onState(ModelLoadingState(stage: .loading, progress: 1))
        model = loadedModel
        onState(ModelLoadingState(stage: .ready, progress: 1))
#else
        throw LLMError.sdkInitializerUnavailable
#endif
    }

    func stream(prompt: String, onToken: @escaping (String) async -> Void) async throws -> GenerationDiagnostics {
        guard let model else { throw LLMError.notPrepared }

        stopRequested = false
        try? model.cleanUp()

        let start = Date()
        var tokenCount = 0
        var rawLog = ""

        do {
            try model.run(prompt)

            while true {
                if stopRequested {
                    try? model.cleanUp()
                    throw CancellationError()
                }

                let result = model.waitForNextToken()
                if result.generatedTokens == 0 {
                    break
                }

                tokenCount += result.generatedTokens
                rawLog += result.token
                await onToken(result.token)
            }

            try? model.cleanUp()
        } catch {
            try? model.cleanUp()
            throw error
        }

        return GenerationDiagnostics(
            lastDuration: Date().timeIntervalSince(start),
            lastTokenCount: tokenCount,
            lastRunAt: Date(),
            lastRawLog: rawLog
        )
    }

    func stop() {
        stopRequested = true
        try? model?.cleanUp()
    }

    func shutdown() {
        stopRequested = true
        try? model?.cleanUp()
    }
}
