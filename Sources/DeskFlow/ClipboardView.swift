import SwiftUI

private enum ClipboardSubTab: String, CaseIterable, Identifiable {
    case history = "历史记录"
    case snippets = "常用片段"

    var id: String { rawValue }
}

struct ClipboardView: View {
    @EnvironmentObject private var store: AppStore
    @State private var subTab: ClipboardSubTab = .history
    @State private var searchText: String = ""
    @State private var copiedId: UUID? = nil
    @State private var isAddingSnippet: Bool = false
    @State private var draftSnippetTitle: String = ""
    @State private var draftSnippetContent: String = ""

    private var filteredHistory: [ClipboardEntry] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.clipboardHistory }
        return store.clipboardHistory.filter { $0.content.localizedCaseInsensitiveContains(q) }
    }

    private var filteredSnippets: [TextSnippet] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.snippets }
        return store.snippets.filter {
            $0.title.localizedCaseInsensitiveContains(q) || $0.content.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        VStack(spacing: 9) {
            // 搜索栏 + 隐私暂停按钮
            HStack(spacing: 7) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)

                    TextField("搜索剪贴历史或常用片段…", text: $searchText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12.5))

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.6)
                )

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.isClipboardPaused.toggle()
                    }
                } label: {
                    Image(systemName: store.isClipboardPaused ? "eye.slash.fill" : "record.circle")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(store.isClipboardPaused ? .orange : store.theme.secondaryAccent)
                        .frame(width: 30, height: 30)
                        .background(
                            (store.isClipboardPaused ? Color.orange.opacity(0.16) : Color.primary.opacity(0.07)),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
                .help(store.isClipboardPaused ? "隐私模式：已暂停记录（点击恢复）" : "正在自动记录剪贴板（点击暂停）")
            }

            // 子标签切换 + 操作按钮
            HStack(spacing: 6) {
                ForEach(ClipboardSubTab.allCases) { tab in
                    let active = subTab == tab
                    let count = tab == .history ? store.clipboardHistory.count : store.snippets.count
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            subTab = tab
                            if tab == .history { isAddingSnippet = false }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(tab.rawValue)
                                .font(.system(size: 11.5, weight: active ? .semibold : .medium))
                            Text("\(count)")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(active ? store.theme.primaryAccent : .secondary)
                        }
                        .foregroundStyle(active ? .primary : .secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4.5)
                        .background(
                            Capsule()
                                .fill(active ? store.theme.primaryAccent.opacity(0.16) : Color.primary.opacity(0.05))
                        )
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                if subTab == .history {
                    if !store.clipboardHistory.isEmpty {
                        Button("清空历史") {
                            store.clearClipboardHistory()
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                    }
                } else {
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            isAddingSnippet.toggle()
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: isAddingSnippet ? "xmark" : "plus")
                                .font(.system(size: 10, weight: .bold))
                            Text(isAddingSnippet ? "取消" : "新建")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(store.theme.primaryAccent)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(store.theme.primaryAccent.opacity(0.14), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            if store.isClipboardPaused && subTab == .history {
                HStack(spacing: 6) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 11))
                    Text("隐私模式已开启，暂时不会记录新的复制内容")
                        .font(.system(size: 11, weight: .medium))
                    Spacer()
                }
                .foregroundStyle(.orange)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))
            }

            // 新建常用片段表单
            if subTab == .snippets && isAddingSnippet {
                VStack(spacing: 6) {
                    TextField("片段标题（如：公司邮箱 / 常用回复）", text: $draftSnippetTitle)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12, weight: .medium))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))

                    TextField("要一键复制的正文内容…", text: $draftSnippetContent, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .lineLimit(2...4)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))

                    HStack {
                        Spacer()
                        Button("保存片段") {
                            store.addSnippet(title: draftSnippetTitle, content: draftSnippetContent)
                            draftSnippetTitle = ""
                            draftSnippetContent = ""
                            isAddingSnippet = false
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 5)
                        .background(store.theme.gradient, in: Capsule())
                        .disabled(draftSnippetContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .padding(9)
                .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(store.theme.primaryAccent.opacity(0.25), lineWidth: 0.7)
                )
                .transition(.opacity)
            }

            // 列表主体
            if subTab == .history {
                historyListView
            } else {
                snippetsListView
            }
        }
    }

    private var historyListView: some View {
        Group {
            if filteredHistory.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 24))
                        .foregroundStyle(store.theme.gradient)
                        .opacity(0.75)
                    Text(searchText.isEmpty ? "复制任意文字，这里会自动记录" : "没有找到匹配的历史记录")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 6) {
                        ForEach(filteredHistory) { entry in
                            ClipboardHistoryCard(
                                entry: entry,
                                isCopied: copiedId == entry.id,
                                onCopy: {
                                    triggerCopy(id: entry.id, text: entry.content)
                                },
                                onPin: {
                                    store.pinHistoryToSnippet(entry)
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        subTab = .snippets
                                    }
                                },
                                onDelete: {
                                    store.deleteClipboardEntry(entry.id)
                                }
                            )
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var snippetsListView: some View {
        Group {
            if filteredSnippets.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "star.square.on.square")
                        .font(.system(size: 24))
                        .foregroundStyle(store.theme.gradient)
                        .opacity(0.75)
                    Text(searchText.isEmpty ? "点击右上角「新建」保存常用语、邮箱或地址" : "没有找到匹配的常用片段")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 6) {
                        ForEach(filteredSnippets) { snippet in
                            SnippetCard(
                                snippet: snippet,
                                isCopied: copiedId == snippet.id,
                                onCopy: {
                                    triggerCopy(id: snippet.id, text: snippet.content)
                                },
                                onDelete: {
                                    store.deleteSnippet(snippet.id)
                                }
                            )
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private func triggerCopy(id: UUID, text: String) {
        store.copyTextToPasteboard(text)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) {
            copiedId = id
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            if copiedId == id {
                withAnimation(.easeOut(duration: 0.2)) {
                    copiedId = nil
                }
            }
        }
    }
}

private struct ClipboardHistoryCard: View {
    @EnvironmentObject private var store: AppStore
    let entry: ClipboardEntry
    let isCopied: Bool
    let onCopy: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(entry.content.trimmingCharacters(in: .whitespacesAndNewlines))
                .font(.system(size: 12.5))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 6) {
                Text("\(relativeTime(entry.copiedAt)) · \(entry.content.count) 字")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                if isCopied {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9.5, weight: .bold))
                        Text("已复制")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(store.theme.gradient, in: Capsule())
                    .transition(.scale.combined(with: .opacity))
                } else if isHovering {
                    HStack(spacing: 8) {
                        Button(action: onPin) {
                            Image(systemName: "star")
                                .font(.system(size: 10.5, weight: .semibold))
                                .foregroundStyle(store.theme.primaryAccent)
                        }
                        .buttonStyle(.plain)
                        .help("收藏为常用片段")

                        Button(action: onDelete) {
                            Image(systemName: "trash")
                                .font(.system(size: 10.5))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                        .help("删除此条")
                    }
                    .transition(.opacity)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isHovering ? Color.primary.opacity(0.085) : Color.primary.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    isCopied ? store.theme.primaryAccent.opacity(0.6) : (isHovering ? Color.white.opacity(0.16) : Color.clear),
                    lineWidth: isCopied ? 1.0 : 0.6
                )
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: onCopy)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.14)) {
                isHovering = hovering
            }
        }
    }

    private func relativeTime(_ date: Date) -> String {
        let sec = Int(Date().timeIntervalSince(date))
        if sec < 60 { return "刚刚" }
        if sec < 3600 { return "\(sec / 60) 分钟前" }
        if sec < 86400 { return "\(sec / 3600) 小时前" }
        let f = DateFormatter()
        f.dateFormat = "M/d HH:mm"
        return f.string(from: date)
    }
}

private struct SnippetCard: View {
    @EnvironmentObject private var store: AppStore
    let snippet: TextSnippet
    let isCopied: Bool
    let onCopy: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: "star.fill")
                    .font(.system(size: 9.5))
                    .foregroundStyle(store.theme.primaryAccent)

                Text(snippet.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Spacer()

                if isCopied {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9.5, weight: .bold))
                        Text("已复制")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(store.theme.gradient, in: Capsule())
                    .transition(.scale.combined(with: .opacity))
                } else if isHovering {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.system(size: 10.5))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("删除片段")
                }
            }

            Text(snippet.content)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8.5)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isHovering ? Color.primary.opacity(0.085) : Color.primary.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    isCopied ? store.theme.primaryAccent.opacity(0.6) : (isHovering ? Color.white.opacity(0.16) : Color.clear),
                    lineWidth: isCopied ? 1.0 : 0.6
                )
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: onCopy)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.14)) {
                isHovering = hovering
            }
        }
    }
}
