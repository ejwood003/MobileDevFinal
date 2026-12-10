# Cougar Tech Repair

The repair desk's language for a device moving across the shop board.

## Language

**Work Order**:
One customer, one device, and one problem, sitting in exactly one lane.
_Avoid_: job, ticket, form, card

**Lane**:
Ready, In Progress, Contact Owner, or Complete.
_Avoid_: status, column

**Customer**:
The person who brought in the device.
_Avoid_: owner, client

**Device**:
The single computer on a work order, named in one line such as MacBook Pro 14".
_Avoid_: unit, asset

**Log Entry**:
A note one technician wrote at one time. It cannot be changed afterward.
_Avoid_: comment, update

**Technician**:
Alex, Sam, or Morgan. The person the app is Working as.
_Avoid_: user, employee

**Assignee**:
The technician who currently owns the device.
_Avoid_: owner, Working as

**Follow-up clock**:
How long since the customer was last contacted.
_Avoid_: SLA, due date

**Record Contact**:
The act of reaching the customer, which restarts the follow-up clock.
_Avoid_: follow-up, touch
