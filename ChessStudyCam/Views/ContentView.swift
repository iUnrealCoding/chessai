import SwiftUI
import ReplayKit

struct ContentView: View {
    @StateObject private var store = AnalysisStore()
    @State private var showBroadcastHint = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                statusCard
                fenCard
                resultCard
                controls
                Spacer()
                Text("Open tool. Platform rules are yours to follow.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .navigationTitle("ChessStudyCam")
            .onAppear { store.startPolling() }
            .onDisappear { store.stopPolling() }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Status")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(store.status)
                .font(.subheadline)
            if store.confidence > 0 {
                Text(String(format: "Detection confidence: %.0f%%", store.confidence * 100))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var fenCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("FEN")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(store.latestFen.isEmpty ? "—" : store.latestFen)
                .font(.system(.footnote, design: .monospaced))
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var resultCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Analysis")
                .font(.caption)
                .foregroundStyle(.secondary)
            if let r = store.result {
                Text(r.bestMoveDisplay)
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                if let cp = r.evaluationCP {
                    Text(String(format: "Eval: %+.2f (depth %d)", Double(cp) / 100.0, r.depth))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text(store.isAnalyzing ? "…" : "—")
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Depth \(store.depth)")
                Slider(value: Binding(
                    get: { Double(store.depth) },
                    set: { store.depth = Int($0) }
                ), in: 4...20, step: 1)
            }

            Button {
                showBroadcastHint = true
            } label: {
                Label("How to start capture", systemImage: "record.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Button {
                Task { await store.forceAnalyze() }
            } label: {
                Label("Analyze current FEN", systemImage: "bolt.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .alert("Screen Broadcast", isPresented: $showBroadcastHint) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("""
            1. Open Control Center
            2. Long-press Screen Recording
            3. Select ChessStudyCam (Broadcast Extension)
            4. Start Broadcast
            5. Switch to Chess.com (or any board)
            6. Return here to see FEN + analysis
            """)
        }
    }
}

#Preview {
    ContentView()
}
