---
excerpt: A panic button in the car now works just like the driver's SOS. One press, and the park gets a push and a Telegram message with the plate number, the driver and a point on the map. If it was pressed by accident, the driver cancels it.
cover: cover.webp
---
# SOS button in the car: when you can't reach your phone

The SOS button in the driver app has been there for a long time. But to use it, you have to pick up the phone, unlock it and find the button. When a passenger in the back seat behaves in a way that makes sudden moves a bad idea, there is neither time nor a chance to do that.

So we built a second way. A small button under the dashboard, which the driver presses without looking, now raises the same SOS.

![Panic button in the car and SOS on the park's phone](cover.webp)

## How it works

The button is wired to the GPS tracker in the car. We tested it on a Teltonika FMC920: the button goes on the grey wire, a minute of work for an electrician. When it is pressed, the tracker sends an alarm to the server, and from there it reaches the cabinet within seconds.

From then on it works like an SOS from the driver, only the message is different. Everyone in the park gets an SOS push saying it came from the car, and Telegram groups with SOS turned on get a message with the plate number and a point on the map. It also shows who is on this car right now: the system already knows the assignment, so nobody has to dig through the schedule.

We kept the two kinds of SOS apart on purpose. When the driver presses the button in the app, it is their decision and their phone. When the button in the car fires, the phone may be anywhere, and the driver may no longer be behind the wheel. The dispatcher needs to see at once where the signal came from.

## When GPS can't see satellites

A tracker in an underground garage or between tall buildings sometimes has no fresh position. In that case we don't pass an old point off as a new one: the signal says plainly that the location is approximate and shows the time of the last known point. Better to know the car was here 12 minutes ago than to drive to the wrong place.

## Pressed by accident

It happens. The button is near the knee, and the driver caught it while getting in. That's why the driver who is on this car right now sees a "SOS in your vehicle" window in their app with an "All good, cancel" button. Confirm, and the signal is closed.

Cancelling isn't silent either: everyone in the park gets a message that the driver cancelled the SOS, with their name. If something is off, it shows right away.

Real signals are closed by staff in the cabinet, on the "SOS signals" page in the "Fleet" section. The history is there too: when it fired, from which car or which driver, and who closed it.

## What the park needs

A GPS tracker with a panic button connected to Garage24. If your trackers work through our GPS server, there is nothing to set up: the button rule already applies to all Teltonika trackers, and a new tracker is picked up on its own within 10 minutes. Your own Traccar server works too, as long as the tracker raises an SOS alarm on it.

The Telegram group that should receive the signals needs SOS turned on. Staff get the push even without that, in the new version of the app.

The button costs next to nothing, and when you can't reach your phone, it may be the only way to call for help.
