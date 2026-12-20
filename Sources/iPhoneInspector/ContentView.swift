import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ContentView: View {
    @State private var showImporter = false
    @State private var tendiesName: String = "Не выбран"
    @State private var tendiesFiles: [String] = []
    @State private var previewImage: UIImage?
    @State private var tendiesURL: URL?

    let infoSections = DeviceInfoManager.sections()

    var body: some View {
        TabView {
            NavigationView {
                List {
                    ForEach(infoSections, id: \.0) { section in
                        Section(header: Text(section.0)) {
                            ForEach(section.1) { item in
                                HStack {
                                    Text(item.title).foregroundColor(.secondary)
                                    Spacer()
                                    Text(item.value).fontWeight(.semibold)
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Инфо о телефоне")
            }
            .tabItem { Label("Устройство", systemImage: "iphone") }

            NavigationView {
                VStack(spacing: 16) {
                    Button("Выбрать .tendies") {
                        showImporter = true
                    }
                    .buttonStyle(.borderedProminent)

                    Text("Файл: \(tendiesName)")
                        .font(.subheadline)

                    if let previewImage {
                        Image(uiImage: previewImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 260)
                            .cornerRadius(12)
                    }

                    if !tendiesFiles.isEmpty {
                        List(tendiesFiles, id: \.self) { file in
                            Text(file)
                        }
                    }

                    if let tendiesURL {
                        Button("Поделиться / открыть в SwissKnife") {
                            share(url: tendiesURL)
                        }
                        .buttonStyle(.bordered)
                    }

                    Spacer()
                }
                .padding()
                .navigationTitle("Tendies")
            }
            .tabItem { Label("Tendies", systemImage: "photo.on.rectangle") }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.data],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
    }

    func handleImport(_ result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            let local = FileManager.default.temporaryDirectory.appendingPathComponent(url.lastPathComponent)
            try? FileManager.default.removeItem(at: local)
            try FileManager.default.copyItem(at: url, to: local)

            tendiesURL = local
            tendiesName = local.lastPathComponent

            let unpacked = try TendiesManager.unpack(local)
            tendiesFiles = unpacked.files
            previewImage = unpacked.preview
        } catch {
            tendiesName = "Ошибка: \(error.localizedDescription)"
        }
    }

    func share(url: URL) {
        let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(av, animated: true)
        }
    }
}