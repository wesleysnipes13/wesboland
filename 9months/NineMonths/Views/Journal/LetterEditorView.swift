import SwiftUI
import PhotosUI

struct LetterEditorView: View {
    let week: Int
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    @State private var entry: JournalEntry?
    @State private var text = ""
    @State private var photoFile: String?
    @State private var pickerItem: PhotosPickerItem?
    @State private var confirmDelete = false
    @FocusState private var editorFocused: Bool

    private var prompt: String { store.personalize(JournalPrompts.prompt(for: week)) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("WEEK \(week)")
                            .font(.system(size: 13, weight: .bold))
                            .kerning(2)
                            .foregroundStyle(theme.color)
                        Text("“\(prompt)”")
                            .font(.system(size: 24, weight: .semibold, design: .serif))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    photoSection

                    ZStack(alignment: .topLeading) {
                        if text.isEmpty {
                            Text(store.personalize("Dear {Baby},"))
                                .font(.system(size: 19, design: .serif))
                                .foregroundStyle(Color.nmTextTertiary)
                                .padding(.top, 8)
                                .padding(.leading, 5)
                        }
                        TextEditor(text: $text)
                            .font(.system(size: 19, design: .serif))
                            .foregroundStyle(.white)
                            .scrollContentBackground(.hidden)
                            .focused($editorFocused)
                            .frame(minHeight: 320)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.nmSurface))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.nmStroke, lineWidth: 1))

                    Text("\(text.split(whereSeparator: \.isWhitespace).count) words · saved automatically")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.nmTextTertiary)

                    if entry != nil {
                        Button(role: .destructive) { confirmDelete = true } label: {
                            Label("Delete this letter", systemImage: "trash")
                        }
                        .foregroundStyle(Color.nmDanger)
                        .padding(.top, 8)
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .nmScreen()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { save(); dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .confirmationDialog("Delete this letter?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    if let entry { store.deleteEntry(entry) }
                    self.entry = nil
                    text = ""
                    photoFile = nil
                    dismiss()
                }
            }
            .onAppear(perform: load)
            .onDisappear(perform: save)
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let name = PhotoStore.save(data) {
                        await MainActor.run {
                            if let old = photoFile { PhotoStore.delete(old) }
                            photoFile = name
                            save()
                        }
                    }
                }
            }
        }
        .presentationBackground(Color.nmBackground)
    }

    @ViewBuilder
    private var photoSection: some View {
        if let file = photoFile, let img = PhotoStore.load(file) {
            ZStack(alignment: .topTrailing) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                Button {
                    PhotoStore.delete(file)
                    photoFile = nil
                    save()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(.black.opacity(0.55)))
                }
                .padding(10)
                .accessibilityLabel("Remove photo")
            }
        } else {
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label("Add a photo (bump, scan, nursery…)", systemImage: "camera.fill")
            }
            .buttonStyle(SoftButtonStyle())
        }
    }

    private func load() {
        guard entry == nil else { return }
        if let existing = store.entry(for: week) {
            entry = existing
            text = existing.text
            photoFile = existing.photoFilename
        }
    }

    private func save() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty && photoFile == nil {
            return
        }
        var e = entry ?? JournalEntry(week: week, prompt: prompt, text: "")
        e.text = text
        e.photoFilename = photoFile
        store.saveEntry(e)
        entry = store.entry(for: week)
    }
}
