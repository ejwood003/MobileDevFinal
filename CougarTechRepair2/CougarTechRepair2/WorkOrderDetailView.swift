import SwiftData
import SwiftUI

struct WorkOrderDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var order: WorkOrder
    @AppStorage("workingAs") private var workingAs = "Alex"
    @State private var draftNote = ""
    @State private var showingDelete = false

    var body: some View {
        VStack(spacing: 0) {
            handoffCallout
            Form {
                Section("Customer") {
                    TextField("Name", text: $order.customerName)
                    TextField("Phone", text: $order.phone)
                        .keyboardType(.phonePad)
                    TextField("Email", text: $order.email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                }
                Section("Device") {
                    TextField("Make and model", text: $order.device)
                    TextField("Problem", text: $order.problem, axis: .vertical)
                        .lineLimit(2...4)
                    Toggle("Under warranty", isOn: $order.underWarranty)
                }
                Section("Lane") {
                    Picker("Lane", selection: laneBinding) {
                        ForEach(Lane.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.menu)
                }
                Section {
                    Picker("Assignee", selection: assigneeBinding) {
                        Text("Unassigned").tag("")
                        ForEach(Technician.names, id: \.self) { name in
                            Text(name).tag(name)
                        }
                    }
                    .disabled(order.appleEscalated)
                    if order.appleEscalated {
                        Text("Morgan stays assigned while this order has the Apple badge.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Assignee")
                }
                Section("Log") {
                    if order.sortedLogs.isEmpty {
                        Text("No notes yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(order.sortedLogs) { entry in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.note)
                                Text("\(entry.technicianName) · \(entry.timestamp.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Section {
                    TextField("Note", text: $draftNote, axis: .vertical)
                        .lineLimit(2...4)
                    Button("Add log entry") { addNote() }
                        .disabled(draftNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } header: {
                    Text("Add a log entry")
                } footer: {
                    Text(order.appleEscalated
                        ? "Saved as \(workingAs). Morgan stays the assignee. Notes cannot be edited."
                        : "Saved as \(workingAs), who becomes the assignee. Notes cannot be edited.")
                }
                Section {
                    if order.appleEscalated {
                        Text("Escalated for Morgan. The lane stays \(order.lane.rawValue).")
                        Button("Remove Apple escalation") {
                            order.appleEscalated = false
                        }
                    } else {
                        Button("Escalate to Apple") {
                            order.appleEscalated = true
                            order.assignedTechnician = Technician.appleCertified
                        }
                    }
                } header: {
                    Text("Apple")
                } footer: {
                    Text("Escalating assigns Morgan. Morgan cannot be unassigned while the Apple badge is on. The card stays in its lane.")
                }
                Section {
                    Button("Record Contact") { recordContact() }
                        .font(.headline)
                } footer: {
                    Text("Resets the follow-up clock and writes a log. The lane stays put.")
                }
                Section {
                    Button("Delete work order", role: .destructive) {
                        showingDelete = true
                    }
                }
            }
        }
        .navigationTitle(order.customerName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                WorkingAsMenu(workingAs: $workingAs)
            }
        }
        .confirmationDialog(
            "Delete this work order?",
            isPresented: $showingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                modelContext.delete(order)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The log entries go with it.")
        }
    }

    private var handoffCallout: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Where they left off")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            if let latest = order.sortedLogs.first {
                Text(latest.note)
                    .font(.title3.weight(.semibold))
                Text("\(latest.technicianName) · \(latest.timestamp.formatted(date: .abbreviated, time: .shortened))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("No notes yet")
                    .font(.title3.weight(.semibold))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.yellow.opacity(0.35))
    }

    private var laneBinding: Binding<Lane> {
        Binding(
            get: { order.lane },
            set: { newLane in
                let enteredInProgress = newLane == .inProgress && order.lane != .inProgress
                order.lane = newLane
                if enteredInProgress && !order.appleEscalated {
                    order.assignedTechnician = workingAs
                }
            }
        )
    }

    private var assigneeBinding: Binding<String> {
        Binding(
            get: { order.assignedTechnician ?? "" },
            set: { newValue in
                if order.appleEscalated {
                    order.assignedTechnician = Technician.appleCertified
                    return
                }
                order.assignedTechnician = newValue.isEmpty ? nil : newValue
            }
        )
    }

    private func addNote() {
        let note = draftNote.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !note.isEmpty else { return }
        appendLog(note)
        draftNote = ""
    }

    private func recordContact() {
        order.lastContactedAt = .now
        appendLog("Contacted the customer")
    }

    private func appendLog(_ note: String) {
        let entry = LogEntry(technicianName: workingAs, note: note)
        modelContext.insert(entry)
        order.logEntries.append(entry)
        if order.appleEscalated {
            order.assignedTechnician = Technician.appleCertified
        } else {
            order.assignedTechnician = workingAs
        }
        try? modelContext.save()
    }
}
