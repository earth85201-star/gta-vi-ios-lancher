import SwiftUI
import UniformTypeIdentifiers

@main
struct GTAVILauncherApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @StateObject private var fileManager = PortFileManager()
    @State private var showFolderPicker = false
    @State private var upscaler = "fsr_xbox"
    @State private var rtxMfg = "2x"
    @State private var menyooEnabled = true
    @State private var moonlightHost = "192.168.1.100"
    @State private var runtimeMessage = ""
    @Environment(\.openURL) private var openURL

    var body: some View {
        TabView {
            launchTab
                .tabItem { Label("Launch", systemImage: "play.fill") }

            filesTab
                .tabItem { Label("Files", systemImage: "folder.fill") }

            configTab
                .tabItem { Label("INI & Bridge", systemImage: "slider.horizontal.3") }
        }
        .tint(Color(red: 1.0, green: 0.30, blue: 0.43))
        .fileImporter(
            isPresented: $showFolderPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let folder = urls.first {
                fileManager.mountFolder(folder)
            }
        }
    }

    private var launchTab: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Splash Header
                    ZStack(alignment: .bottomLeading) {
                        if let splash = fileManager.splashImage {
                            Image(uiImage: splash)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 220)
                                .clipped()
                        } else {
                            LinearGradient(
                                colors: [Color(red: 0.16, green: 0.11, blue: 0.22), Color(red: 0.06, green: 0.07, blue: 0.10)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .frame(height: 220)
                        }
                        LinearGradient(colors: [.clear, .black.opacity(0.88)], startPoint: .center, endPoint: .bottom)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("XBOX SCARLETT PORT · DARNER.EXE")
                                .font(.caption2.monospaced())
                                .foregroundStyle(.white.opacity(0.75))
                            Text("Grand Theft Auto VI")
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)
                        }
                        .padding(18)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                    // iOS Hardware & JIT Diagnostics
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("iOS JIT Status")
                            Spacer()
                            Text(DarnerBridge.isJITEnabled() ? "Active (CS_DEBUGGED)" : "Inactive")
                                .font(.caption.monospaced())
                                .foregroundStyle(DarnerBridge.isJITEnabled() ? .green : .orange)
                        }
                        HStack {
                            Text("Physical RAM")
                            Spacer()
                            Text(String(format: "%.1f GB", DarnerBridge.physicalMemoryGB()))
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Text("Game Directory")
                            Spacer()
                            Text(fileManager.mountedFolderURL?.lastPathComponent ?? "Not Mounted")
                                .font(.caption.monospaced())
                                .foregroundStyle(fileManager.mountedFolderURL != nil ? .green : .secondary)
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    // Mount Real Folder Button
                    Button {
                        showFolderPicker = true
                    } label: {
                        Label("Mount Real GTA VI Folder (Files / SSD)", systemImage: "folder.badge.plus")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.06, green: 0.72, blue: 0.50))

                    // Launch via Moonlight PC Host (100% Working Real Play on iOS)
                    Button {
                        if let url = URL(string: "moonlight://\(moonlightHost)") {
                            openURL(url)
                        }
                    } label: {
                        Label("Stream darner.exe via Moonlight (\(moonlightHost))", systemImage: "play.tv.fill")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 1.0, green: 0.30, blue: 0.43))

                    // Probe Local Native ARM64 Bridge
                    Button {
                        if let path = fileManager.mountedFolderURL?.path {
                            runtimeMessage = DarnerBridge.probeNativeRuntime(atFolder: path)
                        } else {
                            runtimeMessage = "Please mount your GTA VI folder first."
                        }
                    } label: {
                        Label("Probe Native ARM64 Darner Bridge", systemImage: "cpu")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)

                    if !runtimeMessage.isEmpty {
                        Text(runtimeMessage)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.04))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(16)
            }
            .navigationTitle("GTA VI iOS")
        }
    }

    private var filesTab: some View {
        NavigationStack {
            List {
                Section("Required Scarlett Files") {
                    statusRow("darner.exe", ok: fileManager.hasDarnerExe)
                    statusRow("game_scarlett_master.exe", ok: fileManager.hasScarlettMaster)
                    statusRow("gameos.xvd", ok: fileManager.hasGameOsXvd)
                    statusRow("levels.rpf", ok: fileManager.hasLevelsRpf)
                }

                Section("Directory Contents (\(fileManager.files.count))") {
                    ForEach(fileManager.files) { item in
                        HStack {
                            Image(systemName: item.isDirectory ? "folder.fill" : "doc.fill")
                                .foregroundStyle(item.isDirectory ? .yellow : .secondary)
                            Text(item.name)
                                .font(.footnote.monospaced())
                                .lineLimit(1)
                            Spacer()
                            Text(item.formattedSize)
                                .font(.caption2.monospaced())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Port Files")
            .toolbar {
                Button("Mount") { showFolderPicker = true }
            }
        }
    }

    private var configTab: some View {
        NavigationStack {
            Form {
                Section("Moonlight / Sunshine PC Host") {
                    TextField("PC IP Address", text: $moonlightHost)
                        .keyboardType(.URL)
                }

                Section("Scarlett Engine Profile") {
                    Picker("Upscaler", selection: $upscaler) {
                        Text("AMD FSR Xbox").tag("fsr_xbox")
                        Text("DLSS5-Compat").tag("dlss5_compat")
                        Text("MetalFX").tag("metalfx")
                    }
                    Picker("RTXMFG", selection: $rtxMfg) {
                        Text("Off").tag("off")
                        Text("2x").tag("2x")
                        Text("3x").tag("3x")
                        Text("4x").tag("4x")
                    }
                    Toggle("Menyoo Trainer (menyooStuff/)", isOn: $menyooEnabled)
                }

                Section("controls.ini") {
                    TextEditor(text: $fileManager.controlsIni)
                        .font(.caption.monospaced())
                        .frame(minHeight: 140)
                    Button("Write controls.ini to Folder") {
                        fileManager.saveTextFile(name: "controls.ini", content: fileManager.controlsIni)
                    }
                    .disabled(fileManager.mountedFolderURL == nil)
                }

                Section("Status") {
                    Text(fileManager.statusLog)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("INI & Bridge")
        }
    }

    private func statusRow(_ name: String, ok: Bool) -> some View {
        HStack {
            Text(name).font(.footnote.monospaced())
            Spacer()
            Text(ok ? "Found" : "Missing")
                .font(.caption.monospaced())
                .foregroundStyle(ok ? .green : .orange)
        }
    }
}
