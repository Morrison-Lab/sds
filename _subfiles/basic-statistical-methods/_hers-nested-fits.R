hers_nested <- hers |>
  tidyr::drop_na(glucose, BMI, age, exercise)
fit_smaller <- lm(glucose ~ BMI, data = hers_nested)
fit_larger <- lm(glucose ~ BMI + age + exercise, data = hers_nested)
nrow(hers_nested)
