import SwiftUI

struct TodosView: View {
    @EnvironmentObject private var store: AppStore
    @State private var draftTitle: String = ""
    @State private var draftPriority: TodoPriority = .normal
    @State private var filter: TodoFilter = .all

    private var filteredTodos: [TodoItem] {
        let base: [TodoItem]
        switch filter {
        case .all: base = store.todos
        case .pending: base = store.todos.filter { !$0.isCompleted }
        case .completed: base = store.todos.filter { $0.isCompleted }
        }
        return base.sorted { lhs, rhs in
            if lhs.isCompleted != rhs.isCompleted {
                return !lhs.isCompleted
            }
            if lhs.priority.rawValue != rhs.priority.rawValue {
                return lhs.priority.rawValue > rhs.priority.rawValue
            }
            return lhs.createdAt > rhs.createdAt
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            // 新建待办输入框
            HStack(spacing: 8) {
                Button {
                    draftPriority = draftPriority.next()
                } label: {
                    Circle()
                        .fill(draftPriority.color)
                        .frame(width: 9, height: 9)
                        .padding(4)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help("优先级：\(draftPriority.label)（点击切换）")

                TextField("添加新待办，回车保存…", text: $draftTitle)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .onSubmit(submitTodo)

                if !draftTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                    Button(action: submitTodo) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 17))
                            .foregroundStyle(store.theme.gradient)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8.5)
            .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.65)
            )

            // 轻盈筛选条
            HStack(spacing: 6) {
                ForEach(TodoFilter.allCases) { f in
                    let active = filter == f
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            filter = f
                        }
                    } label: {
                        Text(f.rawValue)
                            .font(.system(size: 11, weight: active ? .semibold : .medium))
                            .foregroundStyle(active ? store.theme.primaryAccent : .secondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule()
                                    .fill(active ? store.theme.primaryAccent.opacity(0.14) : Color.primary.opacity(0.045))
                            )
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                if store.completedTodoCount > 0 {
                    Button("清除已完成") {
                        store.clearCompletedTodos()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                }
            }

            // 待办列表
            if filteredTodos.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: filter == .completed ? "checkmark.seal" : "sparkles")
                        .font(.system(size: 24))
                        .foregroundStyle(store.theme.gradient)
                        .opacity(0.75)
                    Text(filter == .completed ? "还没有已完成的待办" : "今天很清爽，暂无待办")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 6) {
                        ForEach(filteredTodos) { item in
                            TodoRowView(item: item)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            // 底部主题渐变进度条
            footerBar
        }
    }

    private var footerBar: some View {
        VStack(spacing: 6) {
            let total = max(1, store.todos.count)
            let progress = store.todos.isEmpty ? 0.0 : Double(store.completedTodoCount) / Double(total)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.primary.opacity(0.08))
                    Capsule()
                        .fill(store.theme.gradient)
                        .frame(width: max(progress > 0 ? 8 : 0, geo.size.width * progress))
                        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: progress)
                }
            }
            .frame(height: 5)

            HStack {
                Text("今日完成 \(store.completedTodoCount) / \(store.todos.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                Text("\(Int(progress * 100))%")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(store.theme.primaryAccent)
            }
        }
        .padding(.top, 2)
    }

    private func submitTodo() {
        store.addTodo(title: draftTitle, priority: draftPriority)
        draftTitle = ""
        draftPriority = .normal
    }
}

private struct TodoRowView: View {
    @EnvironmentObject private var store: AppStore
    let item: TodoItem
    @State private var isHovering = false
    @State private var isEditing = false
    @State private var editDraft = ""

    var body: some View {
        HStack(spacing: 9) {
            Button {
                store.toggleTodo(item.id)
            } label: {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16.5, weight: .medium))
                    .foregroundStyle(item.isCompleted ? store.theme.primaryAccent : item.priority.color)
                    .scaleEffect(item.isCompleted ? 1.05 : 1.0)
            }
            .buttonStyle(.plain)

            if isEditing {
                TextField("修改待办内容", text: $editDraft)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .onSubmit {
                        store.updateTodoTitle(item.id, title: editDraft)
                        isEditing = false
                    }
                    .onExitCommand {
                        isEditing = false
                    }
            } else {
                Text(item.title)
                    .font(.system(size: 13))
                    .strikethrough(item.isCompleted, color: .secondary)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        editDraft = item.title
                        isEditing = true
                    }
            }

            if isHovering && !isEditing {
                HStack(spacing: 7) {
                    if !item.isCompleted {
                        Button {
                            store.focusTodoInPomodoro(item.id)
                        } label: {
                            Image(systemName: "timer")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(store.focusedTodoId == item.id ? store.theme.primaryAccent : .secondary)
                        }
                        .buttonStyle(.plain)
                        .help("带此任务进入番茄钟专注")
                    }

                    Button {
                        store.cyclePriority(item.id)
                    } label: {
                        Circle()
                            .fill(item.priority.color)
                            .frame(width: 8.5, height: 8.5)
                    }
                    .buttonStyle(.plain)
                    .help("切换优先级（当前：\(item.priority.label)）")

                    Button {
                        store.deleteTodo(item.id)
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("删除")
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8.5)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isHovering ? Color.primary.opacity(0.085) : Color.primary.opacity(0.048))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    isHovering ? Color.white.opacity(0.16) : Color.clear,
                    lineWidth: 0.6
                )
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.14)) {
                isHovering = hovering
            }
        }
    }
}
