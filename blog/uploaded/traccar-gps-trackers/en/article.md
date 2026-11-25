---
excerpt: GPS trackers now connect right in the cabinet. Enter the Traccar server address and a token, link a tracker to a vehicle, and see every car of the park on the map.
cover: map.webp
---
# Your cars on the map: connect GPS trackers yourself

Where is the Camry right now? To answer that, a manager used to open a separate tracker app, look for a device called something like "car1" and try to remember which car it was on. The tracker's SIM number lived in someone's notes, and nobody knew who had changed the settings.

We brought it all into one place. The cabinet menu now has a **Traccar integration** section, and the park sets it up on its own, without us.

## Why Traccar

Traccar is an open server for GPS trackers. It works with hundreds of models, from Teltonika to an ordinary phone. Already have your own Traccar? Connect it. Don't have one? Use ours, gps.g24.com.ua. It connects exactly like any other server.

![Settings: the Traccar server is connected](settings.webp)

Connecting takes two minutes. You enter the server address and the park account token. The token is generated in the Traccar web app under "Preferences", and the step-by-step hint is right on the page. No password needed. The cabinet first checks that the server responds and the token is valid, and only then saves it, encrypted.

## Tracker, vehicle and SIM in one window

The "Trackers" page shows every tracker of the park: which vehicle it is linked to, its SIM number, and whether it is online right now.

![Park trackers with linked vehicles](trackers.webp)

A new tracker is added in a single window. Pick the vehicle and the name becomes its plate number, then type the IMEI from the label and the SIM number. The tracker appears on the Traccar server straight away and is linked to the car. A typo in the IMEI is unlikely to slip through: the cabinet checks the check digit before sending anything.

![Add tracker: vehicle, IMEI and SIM number](add-tracker.webp)

We made the SIM number a separate field on purpose. You top up the balance by it, and when a tracker loses internet, an SMS to this number is the only way to bring it back. After adding, the cabinet shows a ready SMS command with your server address already in it, so you only need to copy it.

## The map

The nicest part is the "Map" page. Every tracker of the park with its plate number, green when online, grey when not. Click a car to see speed, ignition, satellites and the time of the last point.

![The park tracker map in Kyiv](map.webp)

If a car is in an underground garage and cannot see satellites, it does not disappear from the map. It stays at its last known point with a separate marker and an explanation in the popup. The map refreshes itself every 30 seconds, about as often as a moving tracker sends points.

## Commands and the log

You can send a command to a tracker right from the cabinet: getstatus shows the connection and signal, getgps shows satellites and coordinates. The reply appears in the same window. If the tracker is offline, the command waits in a queue and goes out as soon as it connects.

Everything done with the integration goes into the "Log": who connected the server, who added a tracker, who changed a SIM or sent a command. Failed attempts too, with the reason. Commands that change tracker settings or restart it are marked separately.

![Log of integration actions](audit.webp)

The whole park staff can see the section. Traccar is supported for now, and when other tracking platforms appear, they will sit next to it in the same section.
