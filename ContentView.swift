import SwiftUI

struct ContentView: View {

    @StateObject private var engine = AttackEngine()

    @State private var target: String = ""
    @State private var seconds: Double = 60
    @State private var threads: Double = 120
    @State private var mode: AttackMode = .mixed

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.bg, Theme.bg2, Theme.bg],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    targetCard
                    configCard
                    actionArea
                    statsCard
                    logCard
                    footer
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 18)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 8) {
            HStack(spacing: 7) {
                Circle()
                    .fill(engine.running ? Theme.ok : Theme.danger)
                    .frame(width: 8, height: 8)
                    .shadow(color: (engine.running ? Theme.ok : Theme.danger).opacity(0.9), radius: 6)
                Text(engine.running ? "ĐANG CHẠY" : "STANDBY")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(engine.running ? Theme.ok : Theme.textDim)
            }

            Text("DDoS DARK")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: Theme.accent.opacity(0.85), radius: 14)

            Text("HTTP FLOOD ENGINE · v1.0")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(Theme.textDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 2)
    }

    // MARK: - Target

    private var targetCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("MỤC TIÊU", systemImage: "globe")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.cyan)

            HStack(spacing: 9) {
                Image(systemName: "link")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Theme.textDim)

                TextField("", text: $target)
                    .placeholder(when: target.isEmpty) {
                        Text("https://web.com  ·  1.2.3.4:80")
                            .foregroundColor(Theme.textDim)
                    }
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .foregroundColor(.white)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .disabled(engine.running)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Theme.bg.opacity(0.85))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Theme.stroke.opacity(0.5), lineWidth: 1)
            )
        }
        .card()
    }

    // MARK: - Config

    private var configCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("CẤU HÌNH", systemImage: "slider.horizontal.3")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.cyan)

            HStack(spacing: 8) {
                ForEach(AttackMode.allCases) { m in
                    Button {
                        mode = m
                    } label: {
                        Text(m.short)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(mode == m ? Color.black : Theme.textDim)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 9)
                                    .fill(mode == m ? Theme.cyan : Theme.bg.opacity(0.7))
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(engine.running)
                }
            }

            sliderBlock(title: "THỜI GIAN", valueText: "\(Int(seconds))s",
                        value: $seconds, range: 10...600, step: 10)

            sliderBlock(title: "LUỒNG", valueText: "\(Int(threads))",
                        value: $threads, range: 1...512, step: 1)
        }
        .card()
    }

    private func sliderBlock(
        title: String,
        valueText: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double
    ) -> some View {
        VStack(spacing: 7) {
            HStack {
                Text(title)
                Spacer()
                Text(valueText)
                    .foregroundColor(Theme.cyan)
            }
            .font(.system(size: 11, weight: .bold, design: .monospaced))
            .foregroundColor(Theme.textDim)

            Slider(value: value, in: range, step: step)
                .tint(Theme.accent)
                .disabled(engine.running)
        }
    }

    // MARK: - Action

    private var actionArea: some View {
        VStack(spacing: 10) {
            Button {
                if engine.running {
                    engine.stop()
                } else {
                    engine.start(
                        rawTarget: target,
                        seconds: Int(seconds),
                        threads: Int(threads),
                        mode: mode
                    )
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: engine.running ? "stop.fill" : "bolt.fill")
                        .font(.system(size: 15, weight: .black))
                    Text(engine.running ? "DỪNG" : "BẮT ĐẦU")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .tracking(1.5)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: engine.running
                                    ? [Theme.danger, Theme.danger.opacity(0.65)]
                                    : [Theme.accent, Theme.cyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(
                    color: (engine.running ? Theme.danger : Theme.accent).opacity(0.45),
                    radius: 14,
                    y: 5
                )
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(!engine.running && target.trimmingCharacters(in: .whitespaces).isEmpty)

            ProgressView(value: engine.progress)
                .progressViewStyle(LinearProgressViewStyle(tint: Theme.cyan))
                .opacity(engine.progress > 0 ? 1 : 0)
        }
    }

    // MARK: - Stats

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("LIVE", systemImage: "waveform.path.ecg")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.cyan)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 10),
                    GridItem(.flexible(), spacing: 10)
                ],
                spacing: 10
            ) {
                StatBox(title: "REQUESTS", value: formatted(engine.requests), color: Theme.cyan)
                StatBox(title: "RPS", value: String(format: "%.0f", engine.rps), color: Theme.ok)
                StatBox(title: "ERRORS", value: formatted(engine.errors), color: Theme.danger)
                StatBox(title: "DATA", value: bytesText(engine.bytes), color: Theme.accent)
                StatBox(title: "ELAPSED", value: "\(engine.elapsed)s", color: .white)
                StatBox(title: "THREADS", value: "\(Int(threads))", color: .white)
            }
        }
        .card()
    }

    private func formatted(_ value: Int64) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = "."
        return f.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    private func bytesText(_ value: Int64) -> String {
        let kb = Double(value) / 1024.0
        if kb < 1024 {
            return String(format: "%.0f KB", kb)
        }
        return String(format: "%.1f MB", kb / 1024.0)
    }

    // MARK: - Log

    private var logCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("LOG", systemImage: "terminal")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.cyan)

            ScrollView {
                VStack(alignment: .leading, spacing: 3) {
                    if engine.logs.isEmpty {
                        Text("chưa có hoạt động")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(Theme.textDim)
                    }
                    ForEach(Array(engine.logs.indices), id: \.self) { index in
                        Text(engine.logs[index])
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(Theme.textDim)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 118)
        }
        .card()
    }

    private var footer: some View {
        Text("engine chạy trực tiếp trên thiết bị · không cần server")
            .font(.system(size: 9, weight: .medium, design: .monospaced))
            .foregroundColor(Theme.textDim.opacity(0.7))
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.textDim)
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .monospaced))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.bg.opacity(0.65))
        )
    }
}
