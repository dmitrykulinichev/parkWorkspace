---
excerpt: Drivers mark a service station visit themselves in the app or in the Telegram group. The fleet sees when the car was at the service and the driver was not working.
keywords: service station visit, fleet vehicle downtime, vehicle downtime tracking, vehicle unavailability
cover: app.webp
---
# Service station visit: an hour of downtime you can now see

It happens in every fleet every day. In the middle of a shift a driver stops for new tyres, an oil change or at the electrician because something started blinking. An hour, sometimes two. Then back to work.

For the fleet that hour used to disappear. The report shows the driver earned less than usual on Tuesday, and finding out why meant phone calls. The «Vehicle unavailability» section in the dashboard did not fit: an administrator sends a car there when it goes for a long repair, and the driver is taken off the car. Nobody did that for an hour at the service.

So we added a separate type: **service station visit**. The driver marks it.

## In the app: «+» → «Service»

Like every shift record, a visit is made with the «+» button. The driver taps «Service», optionally writes what is being done, for example «oil change», and taps «At service». A yellow bar with the arrival time appears under the car on the home screen.

![Service station visit in the driver app: the sheet, the bar on the home screen and an ongoing visit](app.webp)

When it is done, the driver opens «+» → «Service» again. It shows when they arrived and how long it has been, and one button: «Left service».

The car stays with the driver the whole time. No need to return it and take it again, and the schedule is not affected.

## In Telegram: one word

Many drivers run their shift through the fleet group without the app. For them it is enough to write `сто` in the group on arrival and `сто виїхав` on leaving. The bot replies with the arrival time and reminds how to close the visit. It understands natural variants too: «на сто», «заїхав на сто», «виїхав з сто».

Visits marked in the app are posted by the bot to the group, just like cash trips or mileage. You decide which group gets them: in the group settings it is a separate permission, «Service station visits».

## Forgot to mark leaving

Honestly, this will happen often. The driver leaves the service, takes an order and forgets about the app. So the visit closes by itself as soon as the driver starts working: adds a cash trip or returns the car. The leaving time is taken from that action. Such a visit is marked «auto-closed» in the dashboard, and the bot tells the group what closed it, so the administrator can fix the time if needed.

There is no timer. If the car is at the service from morning till evening, you see it as it is.

## What the fleet sees

Visits go to the same «Vehicle unavailability» section, next to accidents and maintenance, with their own label. You see the driver, where the record came from (app, bot or dashboard), the comment and the duration. The vehicle list shows «at service station since 11:20» next to the status, so «where is the car right now» has an answer straight away.

There is no moderation: the driver's record is taken as true. If something is off, the administrator fixes it in the dashboard like any other unavailability record.

Instructions for drivers that you can forward to the group: [Service station visit](https://driver.g24.com.ua/en/service-visit).
