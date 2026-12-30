---
excerpt: The bot in a fleet's Telegram group no longer stays silent when a driver writes in the wrong format. AI suggests the correct line, and anyone in the group can tap "Yes" or "No".
keywords: telegram bot for taxi fleet, AI recognition of driver messages, bot for taxi drivers
---
# AI in the fleet's Telegram bot: it asks back instead of staying silent

A driver finishes a night shift at six in the morning, tired, and writes in the group "1005 пробіг 61250 км" (car number, the word "mileage", the reading). The car number is there, the mileage is there, any person would understand it. The bot did not know this format, though: the message stayed unrecognised, the mileage was not saved, and someone only noticed when a gap showed up in the report.

We counted on real data from one fleet over a year. The bot did not understand roughly one in four messages in the work groups. Some of them are just chat, "ok", "here", but some are exactly this: correct actions written slightly differently. Number and mileage on separate lines, "at the service station" without a car number, an extra word in the middle.

So we have started connecting AI to the bot.

## What it looks like in the group

If the bot does not recognise a driver's message, it passes the text to AI together with a description of its formats. AI does not invent numbers: it only rewrites what the driver wrote into a line the bot understands. That line is then checked again by the bot's regular rules, and only after that a reply to the driver's message appears in the group:

> 🤖 Можливо, ви мали на увазі: `1005 61250`
> [✅ Так] [❌ Ні]

![The bot replies to an unrecognised driver message with the correct line and "Yes" / "No" buttons](../suggestion.webp)

(The bot writes in Ukrainian: "Perhaps you meant", with "Yes" and "No" buttons.)

Anyone in the group can tap: the driver, a colleague or a fleet admin. After the first answer the buttons disappear, and the bot's message shows who decided what. "Yes" records the action on behalf of the driver who wrote the message, even if an admin confirmed it. "No" records nothing.

If nobody answers, the suggestion just stays in the group. We do not remove anything on purpose: the admin can see that the driver wrote it wrong and ignored the hint, and can have a word with them.

## Issue reports now need an explicit command

Before, the bot treated any message with a car number and some words as an issue report. "5581 10:25 service" became a "breakdown", although the driver had simply driven into the service station. The issue list filled up with records that meant nothing, and real actions got lost.

Now an issue report is accepted only with a command word: "5673 problem knocking in the front" or "breakdown 5673 brake light is off". The words problem, breakdown, fault and report work (in Ukrainian and Russian, as drivers write them). Everything else the bot treats as unrecognised, and then AI helps. We have already updated the drivers' cheat sheet.

## What comes next

Every such case is saved: what the driver wrote, how AI understood it and why, who tapped the button and what was recorded as a result. In a few weeks we will have proper statistics on which mistakes drivers make most often. We will move the most common ones straight into the bot's rules, so it understands them by itself, without AI and without asking back.

AI is turned on separately for each group in the Telegram integration settings: "AI recognition". The bot still handles private messages as before, AI works only in groups. We have started with a few groups and are watching how drivers react to the hints.
