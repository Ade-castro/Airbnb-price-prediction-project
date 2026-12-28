# Airbnb listing prices in New York City, 2019
# Question: which listing characteristics are most strongly related to nightly price?
# Data: AB_NYC_2019.csv (same folder). Uses base R only.

# 1. Load the data ---------------------------------------------------------
# Listing and host names are not used in the model. Some contain line breaks,
# quotes and accents that make read.csv drop rows, so quoted text is replaced
# with a placeholder before the file is parsed.
txt <- iconv(readLines("AB_NYC_2019.csv", warn = FALSE), from = "latin1", to = "ASCII", sub = "")
txt <- gsub('(?<![^,\n])"[^"]*(?:""[^"]*)*"', "name", paste(txt, collapse = "\n"), perl = TRUE)
d   <- read.csv(text = txt, quote = "", stringsAsFactors = FALSE)
stopifnot(nrow(d) == 48895, !anyNA(d$price))   # stop if rows were lost while reading
cat("Listings loaded:", nrow(d), "\n")

# 2. Clean -----------------------------------------------------------------
cat("Listings with price 0 removed:", sum(d$price == 0), "\n")
d <- d[d$price > 0, ]
d$borough   <- relevel(factor(d$neighbourhood_group), ref = "Brooklyn")
d$room_type <- relevel(factor(d$room_type), ref = "Private room")
cat("Listings analyzed:", nrow(d), "\n\n")

# 3. Explore ---------------------------------------------------------------
cat("Overall median and mean price:", median(d$price), round(mean(d$price), 1), "\n\n")
cat("Median price by borough\n");   print(sort(tapply(d$price, d$borough, median), decreasing = TRUE))
cat("\nMedian price by room type\n"); print(sort(tapply(d$price, d$room_type, median), decreasing = TRUE))
cat("\nMedian price by both\n");      print(tapply(d$price, list(d$borough, d$room_type), median))

# 4. Split into training and test sets ------------------------------------
set.seed(2026)
i     <- sample(nrow(d), round(0.8 * nrow(d)))
train <- d[i, ]; test <- d[-i, ]

# 5. Regression on log price ----------------------------------------------
# Price is strongly right skewed, so the model predicts log(price).
f <- log(price) ~ room_type + borough + log(minimum_nights) + availability_365 +
     number_of_reviews + calculated_host_listings_count
m <- lm(f, data = train)
cat("\n"); print(summary(m))

# Coefficients as percent differences in price, others held equal
b <- coef(m); ci <- confint(m)
cat("\nPercent difference in price (95% CI)\n")
print(round(100 * (exp(cbind(estimate = b, ci)) - 1), 1)[-1, ])

# 6. Check on listings the model has not seen -----------------------------
p  <- predict(m, test); y <- log(test$price)
cat("\nTest R squared (log price):", round(1 - sum((y - p)^2) / sum((y - mean(y))^2), 3), "\n")
cat("Median absolute error in dollars:", round(median(abs(test$price - exp(p))), 1), "\n")
cat("Same error if every listing is given the median price:",
    round(median(abs(test$price - median(train$price))), 1), "\n")

# 7. How much each factor adds --------------------------------------------
r2 <- function(x) summary(lm(x, data = train))$r.squared
cat("R squared, room type only:", round(r2(log(price) ~ room_type), 3), "\n")
cat("R squared, room type and borough:", round(r2(log(price) ~ room_type + borough), 3), "\n")
cat("R squared, full model:", round(summary(m)$r.squared, 3), "\n")

# 8. Chart -----------------------------------------------------------------
png("price_by_borough.png", 1400, 760, res = 160)
par(mar = c(4, 4.5, 2.5, 1))
t2 <- tapply(d$price, list(d$room_type, d$borough), median)[c("Entire home/apt", "Private room", "Shared room"),
      c("Manhattan", "Brooklyn", "Queens", "Staten Island", "Bronx")]
x <- barplot(t2, beside = TRUE, col = c("#1F4E79", "#6FA3CF", "#C9D9E8"), border = NA, las = 1,
        ylim = c(0, 225), ylab = "Median nightly price (USD)", main = "Median price by borough and room type")
text(x, t2 + 7, t2, cex = 0.75)
legend("topright", rownames(t2), fill = c("#1F4E79", "#6FA3CF", "#C9D9E8"), border = NA, bty = "n")
invisible(dev.off())
