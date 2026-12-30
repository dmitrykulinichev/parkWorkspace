---
excerpt: Driver work schedule: put a car on service, accident or impound right from the grid, and see who is not scheduled yet.
category: updates
tags: work schedule, drivers, vehicle unavailability
keywords: taxi driver work schedule, driver shift planning, fleet vehicle maintenance, vehicle repair in schedule, vehicle downtime tracking
cover: schedule-panel.webp
status: draft
published_at: 2027-01-07
---
# Driver schedule: service and repairs right from the grid

A dispatcher plans drivers two weeks ahead. In the middle of the plan one car goes in for service on Wednesday. The schedule used to have separate "Maint." and "Repair" buttons for this, but they only put a mark in the plan. The vehicle status stayed the same, nobody recorded the reason, and the car never showed up in the list of unavailable vehicles.

We removed those buttons and added one that works the same way as the rest of the fleet.

## "Vehicle unavailable": drop it on a cell, add the reason

The driver panel now has a "Vehicle unavailable" button. Drag it onto the right vehicle on the right day, and the usual unavailability form opens, the same one as in Vehicles. The vehicle and start date are already filled in: pick the type (service, accident or impound), add a reason and a service station if you like, and save.

![Unavailability form opened by dropping the button on a schedule cell: vehicle KA1001AA and start date already filled in](../unavailability-dialog.webp)

The schedule shows those days straight away. The record appears in the list of unavailable vehicles with its author and dates, and the vehicle status changes by itself. One action instead of two places where something could be forgotten.

Service and repair marks made the old way are still in the schedule, nothing has disappeared.

## When nobody knows how long the car will be off

After an accident, the return date is rarely known. Such downtime used to fill the whole visible period: the car stayed red for two weeks ahead, and you could not put a driver on it "for when it is back".

![Repair without a return date in the schedule: filled only up to today, the right edge fades out with a dashed line, the next days are free](../open-end.webp)

Now downtime without a return date is shown only up to today. The right edge of the last day fades out with a dashed line, so it is clear that what comes next is unknown. The following days stay free for planning. When the service station names a date, enter it in the unavailability record and the schedule adjusts.

We also fixed an annoying detail: downtime starting at midnight sometimes appeared in the schedule a day early. Days are now counted in local time.

## Who is not in the schedule yet

This one came from a fleet that plans several dozen drivers. The driver panel on the right could already show only free drivers, those with no shift in the selected period. But the narrow column fitted about ten names, and the rest meant scrolling.

Now the panel can be moved under the schedule with a button in its header. At the bottom it spans the full width, drivers sit in several columns, and with the "free" filter you see at once everyone who is not yet scheduled for the week or month. You drag them onto the schedule from there in the same way. If you are used to the panel on the right, nothing changes: it stays there until you move it, and each browser remembers its own choice.

![14-day work schedule with the driver panel under the grid and the free filter on: five drivers have no shifts yet](schedule-panel.webp)

Driver photos are now bigger, both in the panel and in schedule cells. A face is quicker to recognise than a cut-off surname.
