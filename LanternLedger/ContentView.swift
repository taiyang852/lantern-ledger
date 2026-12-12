import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: LedgerStore
    @State private var title = ""
    @State private var amountText = ""
    @State private var showingAbout = false
    @FocusState private var amountFocused: Bool

    private var amount: Double? {
        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    private var canAdd: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (amount ?? 0) != 0
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Today")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(LedgerMath.formatted(store.todayTotal))
                            .font(.system(size: 40, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.accentColor)
                        Text("\(store.entries.count) \(store.entries.count == 1 ? "entry" : "entries")")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                Section("Recent") {
                    if store.entries.isEmpty {
                        ContentUnavailableView(
                            "No entries yet",
                            systemImage: "book.closed",
                            description: Text("Add a small amount to start your ledger.")
                        )
                    } else {
                        ForEach(store.entries) { entry in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.title)
                                    Text(entry.createdAt, style: .time)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(LedgerMath.formatted(entry.amount))
                                    .monospacedDigit()
                            }
                        }
                        .onDelete(perform: store.delete)
                    }
                }
            }
            .navigationTitle("Lantern Ledger")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAbout = true
                    } label: {
                        Image(systemName: "info.circle")
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                addBar
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
        }
    }

    private var addBar: some View {
        HStack(spacing: 10) {
            TextField("What for?", text: $title)
                .textFieldStyle(.roundedBorder)
            TextField("0.00", text: $amountText)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .frame(width: 88)
                .focused($amountFocused)
            Button(action: add) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
            }
            .disabled(!canAdd)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func add() {
        guard let value = amount else { return }
        store.add(title: title, amount: value)
        title = ""
        amountText = ""
        amountFocused = false
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Lantern Ledger is a quiet, local-first ledger for small daily entries.")
                    Text("Your entries stay on this device. No account, no ads, no tracking.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Data") {
                    Text("Entries are stored in the app's private App Group so the optional widget can show today's total.")
                }
            }
            .navigationTitle("About")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
