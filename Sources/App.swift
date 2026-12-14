import SwiftUI
import ReplayKit

@main
struct MyScreenRecorderApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var isRecording = false
    @State private var statusText = "Ready to Record"
    let recorder = RPScreenRecorder.shared()

    var body: some View {
        VStack(spacing: 30) {
            Text(statusText)
                .font(.headline)
            
            Button(action: toggleRecording) {
                Text(isRecording ? "Stop Recording" : "Start Recording + Facecam")
                    .font(.title2.bold())
                    .padding()
                    .frame(maxWidth: 300)
                    .background(isRecording ? Color.red : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(15)
            }
        }
        .padding()
    }

    func toggleRecording() {
        if !isRecording {
            recorder.isMicrophoneEnabled = true
            recorder.isCameraEnabled = true
            recorder.startRecording { error in
                DispatchQueue.main.async {
                    if let error = error {
                        statusText = "Error: \(error.localizedDescription)"
                    } else {
                        isRecording = true
                        statusText = "Recording..."
                    }
                }
            }
        } else {
            recorder.stopRecording { previewVC, error in
                DispatchQueue.main.async {
                    isRecording = false
                    statusText = "Saved / Preview Closed"
                    if let preview = previewVC,
                       let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let rootVC = windowScene.windows.first?.rootViewController {
                        preview.previewControllerDelegate = PreviewDelegate.shared
                        rootVC.present(preview, animated: true)
                    }
                }
            }
        }
    }
}

class PreviewDelegate: NSObject, RPPreviewViewControllerDelegate {
    static let shared = PreviewDelegate()
    func previewControllerDidFinish(_ previewController: RPPreviewViewController) {
        previewController.dismiss(animated: true)
    }
}
