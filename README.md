# Online Shop Analysis

Sales grew by 52% in two years, but profit fell in 2026. In this project I use SQL to find out where an online electronics shop loses money and what it can do about it.

**Tools:** SQL Server (T-SQL), PowerPoint

## Presentation and video

- **[Open the presentation (PDF)](online_shop_presentation.pdf)**
- [Download the PowerPoint file](https://github.com/HarutHakobyan11/online-shop-analysis/raw/main/online_shop_presentation.pptx)
- [Download the video with sound (1 minute)](https://github.com/HarutHakobyan11/online-shop-analysis/raw/main/online_shop_video.mp4)

![Short video about the project](online_shop_video.gif)

![Sales and profit by year](sales_and_profit.png)

## Main findings

| Question | Answer |
| --- | --- |
| Is the shop growing? | Yes. Sales went from 478.9 to 726.5 million AMD (2024 to 2026) |
| Is profit growing too? | No. It fell from 75.7 to 66.0 million AMD in 2026. Profit percent fell from 13.5% (2024) to 9.1% |
| Which categories earn the most? | Laptops bring the most profit in total. Phones are second in sales but keep only 4.7%. Phone accessories keep 53.1% |
| Which brand is returned most often? | Veltrix: 17.8% of items come back, mostly because they are broken. Other brands: 2.5% - 4.6% |
| Which courier is late? | Courier C: 33.7% of deliveries. Courier A: 7.5% |
| Does late delivery hurt? | Late orders get 2.66 of 5 in reviews, on-time orders get 4.06 |
| Which ads are too expensive? | TV: 61,197 AMD for one new customer. Social media: 5,159 AMD |
| Do customers come back? | 50.8% after an on-time first delivery, 21.9% after a late one |

## Orders that lose money

After product cost and delivery, 15.2% of orders in 2026 lose money. In 2024 it was 4.8%. In the same period the average discount grew from 2.7% to 7.9%.

![Discounts and orders that lose money](discounts_and_losses.png)

## My recommendations

1. **Stop 10% discounts on phones.** Offer an accessory instead.
2. **Move orders from Courier C to Courier A.**
3. **Cut TV ads** and check the quality of Veltrix products.

## About the data

- 14 tables, 69,550 rows, January 2024 - November 2026
- **The data is not real.** It was generated with AI for practice. The shop, brands and people are invented.

## Data cleaning

| Problem | What I did |
| --- | --- |
| Payment methods written in 12 different ways | Changed them to 3 names |
| 60 repeated reviews | Kept one of each |
| 45 impossible birth years (1900, 2030) | Changed them to NULL |
| 35 delivered orders without a delivery date | Kept NULL and did not use them for late deliveries |

## Limits

- 2026 has no December, so years are compared from January to November.
- Profit is sales minus product cost. Ads are not included. Delivery is included only in "Orders that lose money".
- Discounts and losses grew together. This does not fully prove that discounts are the only reason.

## Files

- `01_load_data.sql` - creates the database and loads the data
- `02_analysis.sql` - my queries
- `online_shop_presentation` (PDF and PowerPoint) and `online_shop_video` (GIF and MP4) - slides and a short video, made with the help of AI

## How to run

1. Open `01_load_data.sql` in SQL Server Management Studio and press F5.
2. Open `02_analysis.sql` and run the queries one by one.
