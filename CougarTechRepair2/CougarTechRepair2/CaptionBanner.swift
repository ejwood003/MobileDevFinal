import SwiftUI

struct CaptionBanner: View {
    @AppStorage("demoCaptionIndex") private var step = 0

    private let captions = [
        "Step 1 — Create Jane Doe, MacBook Pro 14\", cracked screen, under warranty.",
        "Step 2 — Jane is on the board in Ready.",
        "Step 3 — Working as Alex. Move Jane to In Progress and add a diagnostic note.",
        "Step 4 — Working as Sam. Read Alex's note, then add the handoff note.",
        "Step 5 — Escalate Jane to Apple, then open the Apple queue. She stays in her lane.",
        "Step 6 — Tom is red (3 days). Priya is amber (30 hours). Complete is neutral.",
        "Step 7 — Move Jane to Contact Owner, record the contact, then move her to Complete.",
        "Step 8 — Edit a field, then delete an order."
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(captions[step])
                .font(.title3.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Text("\(step + 1) of \(captions.count)")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button("Replay") { step = 0 }
                    .buttonStyle(.bordered)
                Button("Next") {
                    if step < captions.count - 1 { step += 1 }
                }
                .buttonStyle(.borderedProminent)
                .disabled(step == captions.count - 1)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black)
        .foregroundStyle(Color.white)
        .accessibilityElement(children: .combine)
    }
}
