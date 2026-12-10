import SwiftData
import SwiftUI

struct CreateWorkOrderView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var customerName = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var device = ""
    @State private var problem = ""
    @State private var underWarranty = false

    private var canSave: Bool {
        !customerName.trimmed.isEmpty
            && !device.trimmed.isEmpty
            && !problem.trimmed.isEmpty
            && (!phone.trimmed.isEmpty || !email.trimmed.isEmpty)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Customer") {
                    TextField("Name", text: $customerName)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                    TextField("Email", text: $email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                }
                Section("Device") {
                    TextField("Make and model", text: $device)
                    TextField("Problem", text: $problem, axis: .vertical)
                        .lineLimit(2...4)
                    Toggle("Under warranty", isOn: $underWarranty)
                }
                Section {
                    Button("Fill Jane Doe") { fillJane() }
                    Button("Save work order") { save() }
                        .disabled(!canSave)
                } footer: {
                    Text("Name, device, problem, and a phone or an email are required.")
                }
            }
            .navigationTitle("New work order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func fillJane() {
        customerName = "Jane Doe"
        phone = "(801) 555-0142"
        email = "jane.doe@example.com"
        device = "MacBook Pro 14\""
        problem = "Cracked screen"
        underWarranty = true
    }

    private func save() {
        let order = WorkOrder(
            customerName: customerName.trimmed,
            phone: phone.trimmed,
            email: email.trimmed,
            device: device.trimmed,
            problem: problem.trimmed,
            underWarranty: underWarranty,
            lane: .ready,
            lastContactedAt: .now
        )
        modelContext.insert(order)
        try? modelContext.save()
        dismiss()
    }
}

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
