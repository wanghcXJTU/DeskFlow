import SwiftUI

struct NotesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var copiedFeedback = false
    @State private var isRenaming = false
    @State private var renameDraft = ""

    private var currentCharCount: Int {
        store.currentNoteBinding.wrappedValue.count
    }

    var body: some View {
        VStack(spacing: 8) {
            // 多便签标签栏
            HStack(spacing: 6) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(store.notes) { note in
                            let isSelected = note.id == (store.selectedNoteId ?? store.notes.first?.id)
                            Button {
                                store.selectedNoteId = note.id
                                isRenaming = false
                            } label: {
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(note.colorTag.color)
                                        .frame(width: 6.5, height: 6.5)
                                    Text(note.title)
                                        .font(.system(size: 11.5, weight: isSelected ? .semibold : .medium))
                                        .foregroundStyle(isSelected ? .primary : .secondary)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule()
                                        .fill(isSelected ? Color.primary.opacity(0.13) : Color.primary.opacity(0.05))
                                )
                                .overlay(
                                    Capsule()
                                        .strokeBorder(
                                            isSelected ? note.colorTag.color.opacity(0.45) : Color.clear,
                                            lineWidth: 0.7
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Button {
                    store.addNote()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 24, height: 24)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help("新建便签")
            }

            // 当前便签快捷属性栏（改颜色 / 重命名 / 插清单 / 插时间）
            HStack(spacing: 8) {
                if isRenaming {
                    TextField("便签标题", text: $renameDraft)
                        .textFieldStyle(.plain)
                        .font(.system(size: 11.5, weight: .medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 7))
                        .onSubmit {
                            store.renameCurrentNote(title: renameDraft)
                            isRenaming = false
                        }

                    Button("完成") {
                        store.renameCurrentNote(title: renameDraft)
                        isRenaming = false
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(store.theme.primaryAccent)
                } else {
                    Button {
                        store.cycleCurrentNoteColor()
                    } label: {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(store.currentNote?.colorTag.color ?? .blue)
                                .frame(width: 8, height: 8)
                            Text("色标")
                                .font(.system(size: 10.5, weight: .medium))
                        }
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("切换便签色标")

                    Button {
                        renameDraft = store.currentNote?.title ?? ""
                        isRenaming = true
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "pencil")
                                .font(.system(size: 10))
                            Text("重命名")
                                .font(.system(size: 10.5, weight: .medium))
                        }
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        store.appendToCurrentNote("- [ ] ")
                    } label: {
                        Image(systemName: "checklist")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("插入清单项")

                    Button {
                        let f = DateFormatter()
                        f.dateFormat = "HH:mm"
                        store.appendToCurrentNote("[\(f.string(from: Date()))] ")
                    } label: {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("插入当前时间")
                }
            }
            .padding(.horizontal, 4)

            // 透明原生文本编辑区
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.primary.opacity(0.055))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(
                                (store.currentNote?.colorTag.color ?? .white).opacity(0.22),
                                lineWidth: 0.7
                            )
                    )

                TextEditor(text: store.currentNoteBinding)
                    .font(.system(size: 13))
                    .lineSpacing(4)
                    .scrollContentBackground(.hidden)
                    .padding(10)
                    .background(Color.clear)

                if store.currentNoteBinding.wrappedValue.isEmpty {
                    Text("在这里随手记下想法、灵感或会议纪要…")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary.opacity(0.65))
                        .padding(.horizontal, 15)
                        .padding(.vertical, 10)
                        .allowsHitTesting(false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // 底部工具条
            HStack {
                Text("\(currentCharCount) 字 · 自动保存")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                Button {
                    store.copyCurrentNote()
                    copiedFeedback = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        copiedFeedback = false
                    }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: copiedFeedback ? "checkmark" : "doc.on.doc")
                            .font(.system(size: 10.5))
                        Text(copiedFeedback ? "已复制" : "复制")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(copiedFeedback ? .green : .secondary)
                }
                .buttonStyle(.plain)

                if store.notes.count > 1 {
                    Button {
                        store.deleteCurrentNote()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, 8)
                    .help("删除当前便签")
                }
            }
            .padding(.horizontal, 2)
        }
    }
}
