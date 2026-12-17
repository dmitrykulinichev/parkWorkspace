---
excerpt: Fleet value now shows as a separate figure in Fleet Economics. We start from the purchase price, count age and mileage, in dollars at the NBU rate.
keywords: fleet value, taxi car valuation, taxi fleet depreciation, taxi fleet economics
---
# Fleet value: what your cars are worth today

A fleet buys cars. You open Fleet Economics for the whole period and the balance says minus 5.6 million. The number is true: the money really went out. But it did not disappear. It is parked in the yard and goes out on the line every day. The report did not show that.

Now it does. Below the main figures there is a separate "Asset value" card: what the fleet's cars are worth at the end of the selected period. In the demo fleet on the screenshot it is 4.7 million hryvnias for nine cars.

![Balance and asset value in Fleet Economics](../assets.webp)

## How we calculate it

Only a buyer on the day of sale knows the exact price of a car. We needed something else: a fair estimate that calculates itself and works the same way for every car. So we start from what the fleet knows for sure: how much it paid.

From the purchase price we subtract two things. Age: minus 8% for every year. Mileage: minus 2.5% for every 10 thousand kilometres after purchase. For a taxi, mileage matters as much as age, since a taxi covers in a year what a private car covers in three. The estimate never drops below 20% of the purchase price, because even a worn car is worth something.

We calculate in dollars. The used car market lives in dollars, and when the hryvnia weakens, a car does not lose value in hryvnias the way a plain hryvnia formula would show. We take the NBU rate on the purchase day and on the valuation date. The system collects the rates into its own database every day.

And one rule we heard from fleets: we never value a car above what was paid for it. Fleets usually buy used cars and rarely manage to sell them for more. So even if the exchange rate has grown, the estimate will not exceed the purchase price.

## What the details show

Under the card there are "Asset details": for every car the purchase price and date, how much was taken off for age, how much for mileage, and the value in hryvnias and dollars.

![Asset details: valuation of each car](../assets-details.webp)

This shows which car "eats" its value fastest. A 2024 Camry covered almost 100 thousand kilometres in a year and a half of taxi work, and mileage took more from it than age. Two identical cars bought on the same day can differ by tens of thousands of hryvnias after a year or two if one of them drove twice as much.

## What the fleet needs to do

Just one thing: record the car purchase as an expense on that car, with the description "Купівля авто" (car purchase). The amount and date of the expense are the purchase price and date. A car without such a record goes into the "purchase price not set" line and is left out of the total, so that we do not make up numbers.

Asset value is not part of the balance. The balance still shows the movement of money, and the card next to it shows what that money turned into.

Next we will refine the estimate: accidents with expensive repairs, whether scheduled maintenance was done on time, whether breakdowns became more frequent. All of this is already in the maintenance log, and it also affects the price at sale.
