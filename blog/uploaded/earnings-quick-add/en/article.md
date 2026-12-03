---
excerpt: A manual trip, bonus or fine can now be added straight from the "Driver earnings" table: hover over a cell, click "+", and the form already knows the driver, and for a trip also the car they worked on. Checking the week no longer means switching between three sections.
cover: forms.webp
---
# Cash trip, bonus or fine straight from the earnings table

On Monday a manager checks the week in "Driver earnings" and sees: Petrenko had three cash trips in the group chat, but the table shows two. Before, you had to go to "Manual trips", find the driver, remember which car he was on, come back and check the total. The same with a bonus for the best week or a fine for being late, only in another section.

Now all of this is done without leaving the table.

![The "+" button in the manual trips column](table.webp)

The "Driver earnings" page is in Ukrainian for now; translations are on the way.

## Hover, click "+"

Hover over a cell in the manual trips, bonus or fine column, and a small "+" appears. It opens the same form as in the corresponding section, but already filled in: the driver from this row, and for a bonus or fine the matching type.

For a manual trip the form also fills in the car: the one the driver last worked on according to the shift schedule. If he isn't in the schedule, the latest assignment is used. All that's left is the amount, a comment if you like, and "Create". The table immediately recalculates the earnings and the amount to pay.

![Manual trip and bonus forms, already filled with the driver](forms.webp)

## Silent mode by default

When a trip is added from the table, it's usually one the bot in the group didn't recognize: the driver made a typo, and the message is already in the chat. So "Silent mode" is on right away: the trip is recorded without a new Telegram message, and there's no duplicate in the group. If you do want a message in the group, switch it off.
