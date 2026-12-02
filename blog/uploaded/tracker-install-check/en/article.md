---
excerpt: The electrician installing a GPS tracker now checks the work on their own. You send them a link, and on their phone they see the wiring diagram and the tracker's live state, switch the relay on for 20 seconds, press the SOS button and send photos at the end. The result goes straight to your fleet's Telegram group.
cover: check.webp
---
# The electrician checks the tracker, and you see the result in Telegram

The tracker is in the car, the electrician has left. A week later it turns out the tracker can't see the ignition, because the yellow wire sits on a permanent plus, and the SOS button doesn't work at all. The car goes back into the bay, and the electrician has to come again.

That's what happens when checking an installation lives in a phone call: "now turn the key", "now press the button", "so what do you see?". We removed that call. The electrician now checks everything on their own, right next to the car.

![Installer link in the fleet cabinet](link.webp)

## One link for one tracker

In the cabinet, under **Traccar integration** on the trackers page, every tracker now has a "For installer" button. It gives you a link to forward to the electrician in a messenger. The link is valid for a day and covers only this tracker. The electrician doesn't need to sign in to the cabinet and can't change any tracker settings.

There's nothing about the car on the page either, only the IMEI from the sticker. We did that on purpose: the electrician doesn't need to match anything, they see the tracker they're holding. You link it to a car later, in the cabinet.

## The diagram first

The first tab, "How to connect", is an installation guide written for the FMC920: which wire goes where, what voltage, and two separate diagrams, for the SOS button and for the blocking relay. At the top, in red, are the things that must never be done. The white wire worried us most: it's the relay output, and if it goes straight to plus, the tracker burns out. So it's mentioned in the very first line.

![Relay wiring diagram on the electrician's page](guide.webp)

The electrician's page is in Ukrainian for now: it's built for installers working in Ukraine.

## Then the check

The "Check" tab shows what the tracker is sending to the server, and the page refreshes every few seconds: is there a connection, how many satellites, the supply voltage, is the ignition on or off. The electrician turns the key and within a few seconds sees "off" change to "on". If it doesn't, the yellow wire is in the wrong place.

![The electrician's page: live tracker state and the "Installation" tab](check.webp)

The relay is checked with the "Switch on for 20 s" button. After 20 seconds the tracker switches the relay off by itself, even if the electrician has closed the page, so the car won't stay blocked. The electrician simply presses the SOS button, and "Alarm received" appears on the page. If something is unclear, "Run diagnostics" asks the tracker for a full report on its connection, GPS and inputs.

## Photos at the end

The last tab is "Installation". The electrician photographs the tracker in place and the connections, adds a comment such as "relay on the starter" and taps "Installation finished". Photos can be taken with the phone camera right away or picked from the gallery.

At the same minute a message arrives in the fleet's Telegram group: what was checked, what wasn't, the electrician's comment and all the photos. You choose the group: in the Telegram group settings, turn on the "Tracker installation" feature where it should be seen. Half a year later, when you want to know exactly how the relay was wired in a particular car, the photos will be in the group.
