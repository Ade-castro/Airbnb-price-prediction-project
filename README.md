# What drives Airbnb prices in New York City?

This project uses 48,884 Airbnb listings from 2019 to find which features of a listing are most closely related to its nightly price. It covers data cleaning, exploration and a regression model in R.

**Tools:** R (base R only, no extra packages)

## Main findings

- **Room type matters most.** An entire home costs about 125% more than a private room, with the other factors in the model held equal. Room type alone explains 39% of the variation in log price.
- **Borough comes next.** Manhattan listings cost about 38% more than similar Brooklyn listings. Queens is about 14% lower, and the Bronx and Staten Island about 24% lower.
- **Other factors add little.** Minimum nights, availability, review count and host listings raise the explained variation from 46% to 49%.

### Median nightly price (USD)

| Borough | Entire home | Private room | Shared room |
|---|---|---|---|
| Manhattan | 191 | 90 | 69 |
| Brooklyn | 145 | 65 | 36 |
| Queens | 120 | 60 | 37 |
| Staten Island | 100 | 50 | 30 |
| Bronx | 100 | 54 | 40 |

## How well the model works

The model is a linear regression on log price, trained on 80% of the listings and tested on the other 20%.

| Measure on test data | Result |
|---|---|
| R squared (log price) | 0.46 |
| Median error | $29 |
| Median error if every listing gets the median price | $47 |

About half of the price variation is still unexplained. The dataset has no information on size, amenities, photos or season, which probably affect price too.

## Run it

You need R 4.0 or newer.

```bash
git clone https://github.com/Ade-castro/Airbnb-price-prediction-project.git
cd Airbnb-price-prediction-project
Rscript airbnb_price_analysis.R
```

You can also open `Airbnb_Project.Rproj` in RStudio and run the script there. It prints the results and saves a chart named `price_by_borough.png`.

## Files

| File | What it is |
|---|---|
| `airbnb_price_analysis.R` | The full analysis, from loading to the chart |
| `AB_NYC_2019.csv` | 48,895 listings; 11 with a price of 0 are removed |

## Author

Brighton Mukundwi, MS in Data Analytics and Visualization, Yeshiva University. [LinkedIn](https://www.linkedin.com/in/brighton-mukundwi-1609b0250)
