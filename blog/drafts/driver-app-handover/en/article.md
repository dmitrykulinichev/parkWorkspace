---
excerpt: The driver returns the car from the phone and enters the odometer reading. The fleet sees the shift length and kilometres, and the car is free for the next driver.
keywords: taxi driver vehicle return, end of a taxi driver shift
cover: handover.webp
---
# Returning a fleet car: end the taxi shift from the phone

Everyone remembers when a shift starts. The end is often blurry: the driver parked the car by the office and handed over the keys, but in the system they are still on it. In the evening the manager cannot put the night driver on the car because it is "taken". The next day nobody remembers when the shift really ended or what the odometer said.

So returning the car in the app is as short as [taking it, which we wrote about earlier](/blog/driver-app-start-shift).

On the Home screen under the car there is a red "Return Vehicle" button. It opens a form with the car's photo and plate and the "Odometer reading" field. The field already holds the car's last known mileage, so the driver usually adds only the last digits. You cannot enter less than the car has already driven: the hint under the field turns red and the button stays disabled.

![Returning the Passat at 198 457 km and Home after the return](handover.webp)

After "Return Vehicle", "Vehicle returned" appears at the bottom for a few seconds with an "Undo" button. Picked the wrong car or mistyped a digit? There is time to change your mind. Then Home shows "You are not in a vehicle" and reminds the driver which car the schedule gives them today.

## What the fleet sees

The car is released at once. Another driver already sees it among available cars with the new mileage and can take it, and the manager does not have to unassign anyone by hand.

In the cabinet, on the **Drivers → Assignments** page, the shift closes by itself. The card shows when the driver took and returned the car, the mileage at the start and the end, and the difference. For example, on Saturday Petrenko took the Camry at 07:00 at 20 146 km and returned it at 10:29 at 20 238 km: 92 kilometres in 3 hours 26 minutes.

![Shift card in the cabinet: mileage, distance and duration](https://app.g24.com.ua/api/v1/files/piNBScU3BbPdymf421ErN4Zg6cCcAv3gIA4CFAZXXAvVoAIFImF9Q1AyAs7bUKVt)

This cabinet page is in Ukrainian for now, so the screenshot is too.

The mileage from the return also goes into the car's mileage history, next to the readings drivers send during the day. So if a week later someone asks "who put on the extra 200 km", the answer is accurate to the shift.

While preparing this article we noticed that a return from the app was recorded differently from a return in the cabinet or via Telegram: without the kilometre total and without a mileage history entry. Now all three ways work the same. The server also stopped accepting obvious mistakes like an extra zero: it will not take a jump of more than 5000 km at once, just like the cabinet.
