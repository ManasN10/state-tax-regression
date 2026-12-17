# STAT 3220 Final Project - Predicting State Tax Revenue Per Capita
# Manas Niranjan, Tony Le, Aryan Ahmed

library(car)
library(lmtest)

# --- Load data & set factor baselines ---

tax <- read.csv("state_tax_data.csv")
dim(tax)
sum(is.na(tax))

tax$PerCapita_Income_10k <- tax$PerCapita_Income / 10000

# relevel() sets Low first while leaving High before Medium (alphabetical)
tax$AI_Exposure_Tier <- relevel(factor(tax$AI_Exposure_Tier), ref = "Low")
tax$Income_Tax_Structure <- relevel(factor(tax$Income_Tax_Structure), ref = "Progressive")
tax$State_Control <- relevel(factor(tax$State_Control), ref = "Democrat")
tax$Right_to_Work <- relevel(factor(tax$Right_to_Work), ref = "No")

head(tax)
str(tax)

# --- Exploratory analysis & Appendix C plots ---

summary(tax)
sd(tax$Tax_Rev_Per_Capita)

cor(tax[, c("Tax_Rev_Per_Capita", "AI_Adoption_Pct", "Tech_Employment_Pct",
            "PerCapita_Income", "Unemployment_Rate")])

table(tax$AI_Exposure_Tier)
tapply(tax$Tax_Rev_Per_Capita, tax$AI_Exposure_Tier, mean)
tapply(tax$Tax_Rev_Per_Capita, tax$State_Control, mean)
tapply(tax$Tax_Rev_Per_Capita, tax$Right_to_Work, mean)
tapply(tax$Tax_Rev_Per_Capita, tax$Income_Tax_Structure, mean)

# Figure 1a: histogram of response
hist(tax$Tax_Rev_Per_Capita,
     breaks = seq(4000, 16000, by = 2000),
     col = "lightgray",
     main = "Tax Revenue Per Capita",
     xlab = "USD per capita")

# Figure 1b: AI adoption vs tax revenue per capita
plot(tax$AI_Adoption_Pct, tax$Tax_Rev_Per_Capita,
     main = "RQ1: AI Adoption",
     xlab = "AI adoption (%)",
     ylab = "Tax rev. per capita")
abline(lm(Tax_Rev_Per_Capita ~ AI_Adoption_Pct, data = tax), lwd = 2)

# Figure 1c: tech employment vs tax revenue per capita
plot(tax$Tech_Employment_Pct, tax$Tax_Rev_Per_Capita,
     main = "RQ2: Tech Employment",
     xlab = "Tech employment (%)",
     ylab = "Tax rev. per capita")
abline(lm(Tax_Rev_Per_Capita ~ Tech_Employment_Pct, data = tax), lwd = 2)

# Figure 1d: boxplot by AI exposure tier
boxplot(Tax_Rev_Per_Capita ~ AI_Exposure_Tier,
        data = tax,
        main = "RQ3: AI Exposure Tier",
        xlab = "Tier",
        ylab = "Tax rev. per capita")

# Figure 1e: AI adoption x right-to-work interaction plot
rtw <- tax$Right_to_Work == "Yes"
plot(tax$AI_Adoption_Pct, tax$Tax_Rev_Per_Capita,
     pch = ifelse(rtw, 17, 1),
     main = "AI Adoption x RTW",
     xlab = "AI adoption (%)",
     ylab = "Tax rev. per capita")
abline(lm(Tax_Rev_Per_Capita ~ AI_Adoption_Pct, data = tax[!rtw, ]), lty = 1, lwd = 2)
abline(lm(Tax_Rev_Per_Capita ~ AI_Adoption_Pct, data = tax[rtw, ]), lty = 2, lwd = 2)
legend("topleft",
       legend = c("Non-RTW", "RTW"),
       pch = c(1, 17),
       lty = c(1, 2),
       lwd = 2,
       bty = "n")

# --- Full model, GVIF, and backward AIC selection ---

full <- lm(Tax_Rev_Per_Capita ~ AI_Adoption_Pct + Tech_Employment_Pct +
             AI_Exposure_Tier + PerCapita_Income_10k + Unemployment_Rate +
             Income_Tax_Structure + State_Control + Right_to_Work,
           data = tax)
summary(full)
vif(full)

# keep RQ1-RQ3 and per-capita income forced into the model
final <- step(full,
              direction = "backward",
              scope = list(lower = ~ AI_Adoption_Pct + Tech_Employment_Pct +
                             AI_Exposure_Tier + PerCapita_Income_10k))
summary(final)
AIC(full, final)
anova(final, full)

# --- Diagnostics, influence checks, and Box-Cox ---

# Figure 2: residual diagnostic plots (uses numeric row indices)
par(mfrow = c(2, 2))
plot(final)
par(mfrow = c(1, 1))

shapiro.test(residuals(final))
bptest(final)

n <- nrow(tax)
p <- length(coef(final))
lev <- hatvalues(final)
sort(lev, decreasing = TRUE)[1:5]
2 * p / n

cooks <- cooks.distance(final)
sort(cooks, decreasing = TRUE)[1:5]
4 / n
cooks[cooks > 4 / n]

# Figure 3: Box-Cox profile log-likelihood (car package)
bc <- boxCox(final, lambda = seq(-3, 2, 0.01), grid = FALSE)
title(main = "Box-Cox Profile Log-Likelihood")

bc_lambda <- bc$x[which.max(bc$y)]
bc_cutoff <- max(bc$y) - qchisq(0.95, 1) / 2
bc_ci <- range(bc$x[bc$y > bc_cutoff])
bc_lambda
bc_ci

# log-transformed robustness check
log_model <- lm(log(Tax_Rev_Per_Capita) ~ AI_Adoption_Pct + Tech_Employment_Pct +
                  AI_Exposure_Tier + PerCapita_Income_10k +
                  Income_Tax_Structure + State_Control,
                data = tax)
summary(log_model)
shapiro.test(residuals(log_model))
bptest(log_model)
100 * (exp(coef(log_model)) - 1)

# --- Fit metrics and example prediction ---

summary(final)$adj.r.squared

rmse <- sqrt(mean(residuals(final)^2))
rmse

press <- sum((residuals(final) / (1 - hatvalues(final)))^2)
sst <- sum((tax$Tax_Rev_Per_Capita - mean(tax$Tax_Rev_Per_Capita))^2)
pred_r2 <- 1 - press / sst
press
pred_r2

new_state <- data.frame(
  AI_Adoption_Pct = 30,
  Tech_Employment_Pct = 5,
  AI_Exposure_Tier = "Medium",
  PerCapita_Income_10k = 8,
  Income_Tax_Structure = "Progressive",
  State_Control = "Democrat"
)
predict(final, newdata = new_state, interval = "confidence")
predict(final, newdata = new_state, interval = "prediction")
