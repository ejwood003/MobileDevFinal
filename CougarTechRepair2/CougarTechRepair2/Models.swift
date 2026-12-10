import Foundation
import SwiftData

enum Lane: String, CaseIterable, Identifiable, Codable {
    case ready = "Ready"
    case inProgress = "In Progress"
    case contactOwner = "Contact Owner"
    case complete = "Complete"

    var id: String { rawValue }
}

enum Technician {
    static let names = ["Alex", "Sam", "Morgan"]
    static let appleCertified = "Morgan"
}

enum FollowUpTone: String {
    case onTime = "On time"
    case dueSoon = "Due soon"
    case overdue = "Overdue"
    case complete = "Complete"
}

@Model
final class LogEntry {
    var technicianName: String
    var timestamp: Date
    var note: String
    var workOrder: WorkOrder?

    init(technicianName: String, timestamp: Date = .now, note: String) {
        self.technicianName = technicianName
        self.timestamp = timestamp
        self.note = note
    }
}

@Model
final class WorkOrder {
    var customerName: String
    var phone: String
    var email: String
    var device: String
    var problem: String
    var underWarranty: Bool
    var laneRaw: String
    var lastContactedAt: Date
    var createdAt: Date
    var assignedTechnician: String?
    var appleEscalated: Bool = false

    @Relationship(deleteRule: .cascade, inverse: \LogEntry.workOrder)
    var logEntries: [LogEntry]

    var lane: Lane {
        get { Lane(rawValue: laneRaw) ?? .ready }
        set { laneRaw = newValue.rawValue }
    }

    var hoursSinceContact: Double {
        Date.now.timeIntervalSince(lastContactedAt) / 3600
    }

    var followUpTone: FollowUpTone {
        if lane == .complete { return .complete }
        if hoursSinceContact < 24 { return .onTime }
        if hoursSinceContact <= 48 { return .dueSoon }
        return .overdue
    }

    var contactAgeLabel: String {
        let hours = hoursSinceContact
        if hours >= 48 {
            let days = max(1, Int((hours / 24).rounded(.down)))
            return days == 1 ? "1 day since contact" : "\(days) days since contact"
        }
        let wholeHours = max(0, Int(hours.rounded(.down)))
        return wholeHours == 1 ? "1 hour since contact" : "\(wholeHours) hours since contact"
    }

    var sortedLogs: [LogEntry] {
        logEntries.sorted { $0.timestamp > $1.timestamp }
    }

    init(
        customerName: String,
        phone: String,
        email: String,
        device: String,
        problem: String,
        underWarranty: Bool,
        lane: Lane,
        lastContactedAt: Date,
        createdAt: Date = .now,
        assignedTechnician: String? = nil,
        appleEscalated: Bool = false
    ) {
        self.customerName = customerName
        self.phone = phone
        self.email = email
        self.device = device
        self.problem = problem
        self.underWarranty = underWarranty
        self.laneRaw = lane.rawValue
        self.lastContactedAt = lastContactedAt
        self.createdAt = createdAt
        self.assignedTechnician = assignedTechnician
        self.appleEscalated = appleEscalated
        self.logEntries = []
    }
}

enum ShopSeed {
    @MainActor
    static func insertIfNeeded(into context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<WorkOrder>())) ?? 0
        guard count == 0 else { return }

        let thirtyHoursAgo = Date.now.addingTimeInterval(-30 * 60 * 60)
        let threeDaysAgo = Date.now.addingTimeInterval(-3 * 24 * 60 * 60)

        let priya = WorkOrder(
            customerName: "Priya Shah",
            phone: "(801) 555-0174",
            email: "",
            device: "HP Pavilion 15",
            problem: "RAM upgrade to 16 GB",
            underWarranty: false,
            lane: .inProgress,
            lastContactedAt: thirtyHoursAgo,
            createdAt: threeDaysAgo,
            assignedTechnician: "Alex"
        )
        let priyaLog = LogEntry(
            technicianName: "Alex",
            timestamp: thirtyHoursAgo,
            note: "Ordered the 16 GB stick."
        )

        let tom = WorkOrder(
            customerName: "Tom Nguyen",
            phone: "(801) 555-0190",
            email: "",
            device: "Dell XPS 13",
            problem: "Windows won't boot",
            underWarranty: false,
            lane: .ready,
            lastContactedAt: threeDaysAgo,
            createdAt: threeDaysAgo,
            assignedTechnician: nil
        )

        context.insert(priya)
        context.insert(priyaLog)
        context.insert(tom)
        priya.logEntries.append(priyaLog)
        try? context.save()
    }
}
