import SwiftData
import SwiftUI

struct BoardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkOrder.createdAt) private var orders: [WorkOrder]
    @AppStorage("workingAs") private var workingAs = "Alex"
    @State private var lane: Lane = .ready
    @State private var showingCreate = false
    @State private var showingAppleQueue = false

    private var visibleOrders: [WorkOrder] {
        let filtered = showingAppleQueue
            ? orders.filter(\.appleEscalated)
            : orders.filter { $0.lane == lane }
        return filtered.sorted { $0.lastContactedAt < $1.lastContactedAt }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                LaneBar(lane: $lane)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .opacity(showingAppleQueue ? 0.45 : 1)
                Button {
                    showingAppleQueue.toggle()
                } label: {
                    Text(showingAppleQueue ? "Showing Apple queue" : "Apple queue")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(
                            showingAppleQueue ? Color.accentColor : Color(.tertiarySystemFill),
                            in: RoundedRectangle(cornerRadius: 8)
                        )
                        .foregroundStyle(showingAppleQueue ? Color.white : Color.primary)
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
                .accessibilityAddTraits(showingAppleQueue ? .isSelected : [])
                if visibleOrders.isEmpty {
                    ContentUnavailableView(
                        showingAppleQueue ? "No Apple jobs" : "No work orders",
                        systemImage: "tray",
                        description: Text(
                            showingAppleQueue
                                ? "Nothing is escalated for Morgan."
                                : "Nothing is in \(lane.rawValue)."
                        )
                    )
                } else {
                    List(visibleOrders) { order in
                        NavigationLink {
                            WorkOrderDetailView(order: order)
                        } label: {
                            WorkOrderCard(order: order, showsLane: showingAppleQueue)
                        }
                        .listRowBackground(rowColor(for: order))
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Cougar Tech")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    WorkingAsMenu(workingAs: $workingAs)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCreate = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("New work order")
                }
            }
            .sheet(isPresented: $showingCreate) {
                CreateWorkOrderView()
            }
        }
        .task {
            ShopSeed.insertIfNeeded(into: modelContext)
        }
    }

    private func rowColor(for order: WorkOrder) -> Color {
        let tone = order.followUpTone
        if tone == .complete { return Color.gray.opacity(0.15) }
        return toneColor(tone).opacity(0.28)
    }
}

struct LaneBar: View {
    @Binding var lane: Lane

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Lane.allCases) { item in
                Button {
                    lane = item
                } label: {
                    Text(item.rawValue)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .padding(.horizontal, 2)
                        .background(
                            lane == item ? Color.accentColor : Color(.tertiarySystemFill),
                            in: RoundedRectangle(cornerRadius: 8)
                        )
                        .foregroundStyle(lane == item ? Color.white : Color.primary)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(lane == item ? .isSelected : [])
            }
        }
    }
}

struct WorkOrderCard: View {
    let order: WorkOrder
    var showsLane = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            RoundedRectangle(cornerRadius: 3)
                .fill(toneColor(order.followUpTone))
                .frame(width: 8)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(order.customerName)
                        .font(.headline)
                    if order.appleEscalated {
                        Text("Apple")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.accentColor.opacity(0.18), in: Capsule())
                    }
                }
                Text(showsLane ? "\(order.device) · \(order.lane.rawValue)" : order.device)
                    .font(.subheadline)
                Text(order.assignedTechnician.map { "Assignee: \($0)" } ?? "Unassigned")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 4) {
                Text(order.followUpTone.rawValue)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(toneColor(order.followUpTone))
                if order.lane != .complete {
                    Text(order.contactAgeLabel)
                        .font(.caption)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

struct WorkingAsMenu: View {
    @Binding var workingAs: String

    var body: some View {
        Menu {
            Picker("Working as", selection: $workingAs) {
                ForEach(Technician.names, id: \.self) { name in
                    Text(name).tag(name)
                }
            }
        } label: {
            Label(workingAs, systemImage: "person.fill")
                .font(.headline)
        }
        .accessibilityLabel("Working as \(workingAs)")
    }
}

func toneColor(_ tone: FollowUpTone) -> Color {
    switch tone {
    case .onTime: .green
    case .dueSoon: .orange
    case .overdue: .red
    case .complete: .gray
    }
}
