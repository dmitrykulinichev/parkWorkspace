---
excerpt: The new Map page shows the vehicles of all your parks at once. A GPS tracker and Uklon merge into one marker, and if their points disagree, the map warns you.
cover: map.webp
---
# One map for every vehicle: trackers and Uklon together

Last week we showed how to connect GPS trackers. But not every car has a tracker, and Uklon already knows where a driver is while they are on the line. So we built a map that takes data from both sources.

It sits in the main menu right under "Schedule" and is simply called "Map". Like the schedule, it shows every park you work in, and at the top you can keep only the ones you need.

![Park map: trackers and Uklon drivers on one map](map.webp)

## One vehicle, one marker

The first thing we wanted to get rid of was duplicates. If a Camry has a tracker and its driver works in Uklon, you will not see two dots side by side. You will see one, marked GPS and U.

The location comes from the tracker: it is fixed to the car and more accurate than a phone. The colour shows the Uklon status: green when the driver is free, blue when carrying a passenger. The marker shows only the digits of the plate, 9001 or 1002. It is quicker to spot your car that way, and the full plate, make and model are in the popup.

![Vehicle popup: tracker and Uklon data in separate blocks](popup.webp)

A click on the marker sorts it all out: what the tracker says (speed, ignition, time of the last point) and what Uklon says (who is driving, whether the phone is online).

## When the points disagree

Sometimes the tracker shows a car in one place and Uklon shows the driver somewhere else entirely. That is a signal: the driver works in Uklon from a different car than the one assigned, or something is wrong with the tracker. If the points are more than 300 metres apart, a red triangle appears on the marker, and the popup explains it with the distance.

![Warning: tracker and Uklon points disagree](mismatch.webp)

## Who is not on the map

Drivers who are off the line right now do not vanish. They are listed under the map, together with those who are on the line but Uklon sent no coordinates for. The counter at the top honestly shows how many vehicles are on the map out of the total.

The map refreshes itself every 30 seconds. The "Uklon" and "GPS trackers" layers switch on separately, so you can look at one source only. All park staff can see the map, and Uklon data is visible to those with access to the Uklon integration.
