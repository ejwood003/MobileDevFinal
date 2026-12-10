# Cougar Tech Repair

## Problem

Cougar Tech still runs repairs on paper forms pinned to a four-lane board. Handwriting is hard to read, the next technician cannot see where the last one left off, and machines sit for days without anyone calling the customer. This phone app lets any tech create a work order, move it between lanes, leave a timestamped log, and see which jobs are overdue for a call.

## Stack & persistence

SwiftUI and SwiftData. Work orders and log entries are `@Model` types in a `modelContainer`, so data is still there after a restart. There is no backend and no login. Alex, Sam, and Morgan are a fixed list. Working as is stored with `@AppStorage` and defaults to Alex.

This fits the build window because it is the same stack as the course SwiftData projects: a model container, a list, a sheet, and a detail screen.

## Data model

Work Order

- customerName, phone, email
- device: one string for make and model
- problem
- underWarranty, default No
- lane: Ready, In Progress, Contact Owner, or Complete
- lastContactedAt, createdAt
- assignedTechnician, optional: Alex, Sam, or Morgan
- log entries, deleted with the work order

Log Entry

- technicianName, timestamp, note
- append-only: a saved entry cannot be edited or deleted

A work order has many log entries. Save on create stays disabled until name, device, problem, and at least one of phone or email are filled. There is no phone-format check. Fields on the detail screen write straight into SwiftData. There is no Save button on the detail screen.

## Screens & user flows

The caption banner is pinned to the top. Next walks eight captions. Step 5 says to escalate Jane to Apple and open the Apple queue.

The board has a four-part lane control, a card for each work order in that lane, a + button, and Working as in the nav bar. Working as is also on the detail screen so the shift handoff can switch from Alex to Sam without leaving the order. A card shows the customer, the device, the assignee, and the follow-up color. Complete cards are neutral. Warranty stays on the form.

The create sheet is the intake form. A new work order starts in Ready. A Fill Jane Doe button types the scripted customer into the fields. Save still uses the required-field rule.

The detail screen pins the newest log at the top, or "No notes yet." Under that are the editable fields, a lane picker, an assignee picker, the newest-first log, an add-note field, Record Contact, and Delete with confirmation.

Demo path: create Jane, see her in Ready, Alex moves her to In Progress and writes a diagnosis, Sam reads that note and writes the handoff, escalate Jane to Apple and open the Apple queue, show Tom red and Priya amber, move Jane to Contact Owner, record the contact, move her to Complete, edit a field, delete an order.

Seed, already on the board:

- Priya Shah, (801) 555-0174, HP Pavilion 15, RAM upgrade to 16 GB, not under warranty, In Progress, last contacted 30 hours ago, assignee Alex, one log from Alex: "Ordered the 16 GB stick."
- Tom Nguyen, (801) 555-0190, Dell XPS 13, Windows won't boot, not under warranty, Ready, last contacted 3 days ago, no assignee, no log.
- Jane Doe is not seeded. The demo creates her: (801) 555-0142, jane.doe@example.com, MacBook Pro 14", cracked screen, under warranty.

## Lane & timer rules

A new work order starts in Ready. The lane picker can move a work order from any lane to any lane, including backward and skipping.

Moving into In Progress sets the assignee to the current Working as. A later move to Ready, Contact Owner, or Complete does not clear the assignee. Adding a log entry sets the assignee to the technician who wrote it. The detail picker can change it.

Create sets lastContactedAt to now, so a new order is on time. Record Contact sets lastContactedAt to now and appends a log, "Contacted the customer," under the current Working as. It does not change the lane.

Green, labeled On time, is under 24 hours. Amber, labeled Due soon, is 24 through 48 hours, including exactly 48. Red, labeled Overdue, is over 48 hours. Complete cards use a neutral color. Ready, In Progress, and Contact Owner use the three colors.

## Decisions & edge cases

- One work order is one device. A second device would be a second work order.
- Intake counts as contact. Only Record Contact resets the clock, and that tap also writes a log. Changing lanes does not.
- Complete is neutral, so the overdue color is only for work still open. Tom stays in Ready so the red card is visible.
- The lane graph is fully open. Backward and skipping are legal, and there are no roles.
- Log entries are append-only.
- The assignee is set on the move into In Progress and is not cleared by later lane moves. A new log entry also sets the assignee to the technician who wrote it.
- Apple escalation is a flag. The card stays in its lane, and Morgan's queue is the Apple filter on the board.

## Scope

In, about 35 minutes:

- Models, Priya and Tom seed, caption banner: 8
- Lane board and cards: 6
- Create sheet: 5
- Detail edit, lane picker, delete confirmation: 7
- Working as and append-only log: 5
- Follow-up colors and Record Contact: 4

Bonus, in this order, about 6 more minutes:

- Handoff callout, newest log pinned on the detail screen: 2
- Assigned technician on the card, set by the In Progress rule: 4

Out:

- Follow-up queue, drag or swipe between lanes
- Login, search, push, email or SMS, camera, metrics
- A shipped TestFlight build
- Editing or deleting a log, a Customer entity, multiple devices on one order, phone-format validation

## Build order

1. Models, seed, caption banner
2. Lane board and colored cards
3. Create sheet
4. Detail edit, lane picker, delete
5. Working as and the log
6. Record Contact
7. Handoff callout
8. Assignee

## Deviations

- The lane control is a four-part bar with the full names, instead of the system segmented picker, so "Contact Owner" stays readable on a phone.
- The create sheet has a Fill Jane Doe button so the recording can enter the scripted customer without a typo. Save still requires the same fields.
- Adding a log entry sets the assignee to the technician who wrote it, including the log that Record Contact writes. The earlier rule only assigned someone when the card moved into In Progress. That move still assigns too. A later note hands the order to the person who wrote it, which is the shift handoff the shop actually does.
- Apple escalation is now built. It was on the Out list. It is a flag, not a fifth lane. Escalate to Apple on the detail screen, and the Apple queue button on the board lists every flagged order. The card keeps its lane.
- Escalating to Apple assigns Morgan. While the Apple badge is on, Morgan cannot be unassigned: the assignee picker is locked, and a new log or a move into In Progress does not hand the order to someone else. Removing the badge unlocks the assignee again.
