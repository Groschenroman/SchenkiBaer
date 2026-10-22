import PhotosUI
import SwiftUI

/// Form rows for choosing, taking or removing a photo. Stores a downscaled JPEG in `photoData`.
struct PhotoField: View {
    @Binding var photoData: Data?
    @State private var pickerItem: PhotosPickerItem?
    @State private var isShowingCamera = false
    @State private var isLoading = false

    var body: some View {
        if let image = photoData.flatMap(UIImage.init(data:)) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: 240)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel(Text("Foto"))
        }

        // The picker's label closure isn't main-actor isolated, so read the state outside it.
        let hasPhoto = photoData != nil
        let isLoading = isLoading
        PhotosPicker(selection: $pickerItem, matching: .images) {
            HStack {
                Label(hasPhoto ? "Anderes Foto auswählen" : "Foto auswählen", systemImage: "photo.on.rectangle")
                if isLoading {
                    Spacer()
                    ProgressView()
                }
            }
        }
        .disabled(isLoading)
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task { await loadPhoto(from: item) }
        }

        if CameraPicker.isAvailable {
            Button("Foto aufnehmen", systemImage: "camera") {
                isShowingCamera = true
            }
            .fullScreenCover(isPresented: $isShowingCamera) {
                CameraPicker { image in
                    guard let data = image.jpegData(compressionQuality: 0.9) else { return }
                    Task { await store(data) }
                }
                .ignoresSafeArea()
            }
        }

        if photoData != nil {
            Button("Foto entfernen", systemImage: "trash", role: .destructive) {
                photoData = nil
                pickerItem = nil
            }
        }
    }

    private func loadPhoto(from item: PhotosPickerItem) async {
        isLoading = true
        defer { isLoading = false }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return }
        await store(data)
    }

    private func store(_ data: Data) async {
        if let scaled = await ImageDownscaler.downscaled(data) {
            photoData = scaled
        }
    }
}

#Preview {
    @Previewable @State var photoData: Data?
    Form {
        PhotoField(photoData: $photoData)
    }
}
