# R-Squared and Nested Regression Models

Code

Published

Last modified: 2026-12-23 12:07:55 (PST)

This page continues [Correlation and Simple Linear Regression](correlation-regression.llms.md#sec-simple-linear-regression). It covers how much of the variation in the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) a regression explains, and the [partial F-test](#def-partial-f-test), which compares a regression model with a smaller one [nested](#def-nested-regression-models) in it. This page is adapted from Chapters 3 and 4 of Vittinghoff et al. [\[1\]](#ref-vittinghoff2e).

# 1 The HERS data

The examples on this page use the HERS data, which the [Comparing Means](basic-statistical-methods.llms.md#sec-hers-intro) page describes. The `rmb` R package includes the dataset; [`haven::as_factor()`](https://forcats.tidyverse.org/reference/as_factor.html) converts its Stata value labels to factors:

``` downlit
hers <- rmb::hers |> haven::as_factor()
hers |> head()
```

# 2 The coefficient of determination

> **NOTE:**
>
> **Definition 1 (Total sum of squares)** The **total sum of squares** of $y_1, \ldots, y_n$ is
>
> $$\text{TSS} \stackrel{\text{def}}{=}\sum_{i=1}^n(y_i- {\bar{y}})^2.$$
>
> Source: Wikipedia contributors [\[2\]](#ref-wikipedia_total_sum_of_squares).

> **NOTE:**
>
> **Example 1 (Total sum of squares of three values)** For $y = 1, 2, 2$, $\bar y = 5/3$, so
>
> $$\begin{aligned}
> \text{TSS}
> &= \mathopen{}\left(1 - \tfrac{5}{3}\right)\mathclose{}^2 + 2\mathopen{}\left(2 - \tfrac{5}{3}\right)\mathclose{}^2
> && \text{(definition)}\\
> &= \tfrac{4}{9} + \tfrac{2}{9}
> && \text{(square the deviations)}\\
> &= \tfrac{2}{3}
> && \text{(arithmetic)}
> \end{aligned}$$

> **NOTE:**
>
> **Definition 2 (Coefficient of determination)** The **coefficient of determination** of a model fitted with parameter estimate $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ is one minus the ratio of its [residual sum of squares](correlation-regression.llms.md#def-rss) at $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ to the [total sum of squares](#def-tss) of its outcomes:
>
> $$R^2 \stackrel{\text{def}}{=}1 - \frac{\text{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})}{\text{TSS}}.$$
>
> Source: Wikipedia contributors [\[3\]](#ref-wikipedia_coefficient_of_determination).

> **NOTE:**
>
> *Remark 1* (Interpreting the coefficient of determination). $R^2$ is often described as the proportion of the variation in $Y$ explained by the regression on $X$.

> **NOTE:**
>
> **Exercise 1 (Residual sum of squares of the OLS fit)** Let the [predictor](https://morrison-lab.github.io/pds/expectation.html#def-input)’s [centered sum of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ be positive.
>
> Express the [residual sum of squares](correlation-regression.llms.md#def-rss) at the [OLS estimates](correlation-regression.llms.md#thm-ols-slr), $\text{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x}) = \sum_{i=1}^n\hat{\varepsilon}_i^2$, in terms of $S_{xx}$, $S_{yy}$ and $S_{xy}$.

> **NOTE:**
>
> *Solution 1*. The [fitted values](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-fitted-value) of the OLS fit are $\hat{y}_i= \hat{\beta}_{0}+ \hat{\beta}_{x} x_i$, so each [residual](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-residual) is
>
> $$\begin{aligned}
> \hat{\varepsilon}_i
> &= y_i- \hat{y}_i
> && \text{(definition of a residual)}\\
> &= y_i- \mathopen{}\left(\hat{\beta}_{0}+ \hat{\beta}_{x} x_i\right)\mathclose{}
> && \text{(substitute $\hat{y}_i$)}\\
> &= y_i- \mathopen{}\left({\bar{y}}- \hat{\beta}_{x} {\bar{x}}+ \hat{\beta}_{x} x_i\right)\mathclose{}
> && \text{(substitute $\hat{\beta}_{0}$)}\\
> &= y_i- {\bar{y}}+ \hat{\beta}_{x} {\bar{x}}- \hat{\beta}_{x} x_i
> && \text{(distribute the minus sign)}\\
> &= (y_i- {\bar{y}}) - \mathopen{}\left(\hat{\beta}_{x} x_i- \hat{\beta}_{x} {\bar{x}}\right)\mathclose{}
> && \text{(group terms)}\\
> &= (y_i- {\bar{y}}) - \hat{\beta}_{x} (x_i- {\bar{x}})
> && \text{(factor out $\hat{\beta}_{x}$)}
> \end{aligned}$$
>
> Squaring and summing:
>
> $$\begin{aligned}
> \sum_{i=1}^n\hat{\varepsilon}_i^2
> &= \sum_{i=1}^n\mathopen{}\left((y_i- {\bar{y}}) - \hat{\beta}_{x} (x_i- {\bar{x}})\right)\mathclose{}^2
> && \text{(substitute $\hat{\varepsilon}_i$)}\\
> &= \sum_{i=1}^n\mathopen{}\left((y_i- {\bar{y}})^2 - 2 \hat{\beta}_{x} (x_i- {\bar{x}})(y_i- {\bar{y}})
>   + \hat{\beta}_{x}^2 (x_i- {\bar{x}})^2\right)\mathclose{}
> && \text{(expand the square)}\\
> &= \sum_{i=1}^n(y_i- {\bar{y}})^2 - \sum_{i=1}^n2 \hat{\beta}_{x} (x_i- {\bar{x}})(y_i- {\bar{y}})
>   + \sum_{i=1}^n\hat{\beta}_{x}^2 (x_i- {\bar{x}})^2
> && \text{(sum of a sum)}\\
> &= \sum_{i=1}^n(y_i- {\bar{y}})^2 - 2 \hat{\beta}_{x} \sum_{i=1}^n(x_i- {\bar{x}})(y_i- {\bar{y}})
>   + \sum_{i=1}^n\hat{\beta}_{x}^2 (x_i- {\bar{x}})^2
> && \text{(constant factor out of the sum)}\\
> &= \sum_{i=1}^n(y_i- {\bar{y}})^2 - 2 \hat{\beta}_{x} \sum_{i=1}^n(x_i- {\bar{x}})(y_i- {\bar{y}})
>   + \hat{\beta}_{x}^2 \sum_{i=1}^n(x_i- {\bar{x}})^2
> && \text{(constant factor out of the sum)}\\
> &= S_{yy}- 2 \hat{\beta}_{x} \sum_{i=1}^n(x_i- {\bar{x}})(y_i- {\bar{y}})
>   + \hat{\beta}_{x}^2 \sum_{i=1}^n(x_i- {\bar{x}})^2
> && \text{(definition of $S_{yy}$)}\\
> &= S_{yy}- 2 \hat{\beta}_{x} S_{xy}+ \hat{\beta}_{x}^2 \sum_{i=1}^n(x_i- {\bar{x}})^2
> && \text{(definition of $S_{xy}$)}\\
> &= S_{yy}- 2 \hat{\beta}_{x} S_{xy}+ \hat{\beta}_{x}^2 S_{xx}
> && \text{(definition of $S_{xx}$)}\\
> &= S_{yy}- 2 \frac{S_{xy}}{S_{xx}} S_{xy}+ \mathopen{}\left(\frac{S_{xy}}{S_{xx}}\right)\mathclose{}^2 S_{xx}
> && \text{(substitute $\hat{\beta}_{x} = S_{xy}/ S_{xx}$)}\\
> &= S_{yy}- 2 \frac{S_{xy}^2}{S_{xx}} + \mathopen{}\left(\frac{S_{xy}}{S_{xx}}\right)\mathclose{}^2 S_{xx}
> && \text{(multiply)}\\
> &= S_{yy}- 2 \frac{S_{xy}^2}{S_{xx}} + \frac{S_{xy}^2}{S_{xx}^2} S_{xx}
> && \text{(square of a quotient)}\\
> &= S_{yy}- 2 \frac{S_{xy}^2}{S_{xx}} + \frac{S_{xy}^2}{S_{xx}}
> && \text{(cancel one factor of $S_{xx}$)}\\
> &= S_{yy}- \frac{S_{xy}^2}{S_{xx}}
> && \text{(combine like terms)}
> \end{aligned}$$

> **NOTE:**
>
> **Lemma 1 (Residual sum of squares of the OLS fit)** If the [predictor](https://morrison-lab.github.io/pds/expectation.html#def-input)’s [centered sum of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ is positive, the [residual sum of squares](correlation-regression.llms.md#def-rss) at the [OLS estimates](correlation-regression.llms.md#thm-ols-slr) $\hat{\beta}_{0}$ and $\hat{\beta}_{x}$ is
>
> $$\text{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x}) = \sum_{i=1}^n\hat{\varepsilon}_i^2 = S_{yy}- \frac{S_{xy}^2}{S_{xx}}.$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 1](#exr-rss-ols-fit).

> **NOTE:**
>
> **Exercise 2 (**$R^2$ and the correlation) Let the [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$ be positive.
>
> Express the [coefficient of determination](#def-r-squared) $R^2$ of the OLS fit in terms of the [Pearson correlation coefficient](exploratory-descriptive.llms.md#def-pearson-r) $r$, using [Exercise 1](#exr-rss-ols-fit).

> **NOTE:**
>
> *Solution 2*.
>
> The [total sum of squares](#def-tss) is $S_{yy}$, by the [definition of](correlation-regression.llms.md#def-centered-sums) $S_{yy}$, and [Exercise 1](#exr-rss-ols-fit) gives the residual sum of squares, so:
>
> $$\begin{aligned}
> R^2
> &= 1 - \frac{\text{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})}{\text{TSS}}
> && \text{(definition of $R^2$)}\\
> &= 1 - \frac{\text{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\text{TSS}}
> && \text{(the OLS estimate is $(\hat{\beta}_{0}, \hat{\beta}_{x})$)}\\
> &= 1 - \frac{\text{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{S_{yy}}
> && \text{(TSS is $S_{yy}$)}\\
> &= 1 - \frac{S_{yy}- S_{xy}^2 / S_{xx}}{S_{yy}}
> && \text{(residual sum of squares of the OLS fit)}\\
> &= 1 - \mathopen{}\left(\frac{S_{yy}}{S_{yy}} - \frac{S_{xy}^2 / S_{xx}}{S_{yy}}\right)\mathclose{}
> && \text{(distribute the division over the difference)}\\
> &= 1 - \mathopen{}\left(1 - \frac{S_{xy}^2 / S_{xx}}{S_{yy}}\right)\mathclose{}
> && \text{($S_{yy}/ S_{yy}= 1$)}\\
> &= 1 - 1 + \frac{S_{xy}^2 / S_{xx}}{S_{yy}}
> && \text{(distribute the minus sign)}\\
> &= \frac{S_{xy}^2 / S_{xx}}{S_{yy}}
> && \text{($1 - 1 = 0$)}\\
> &= \frac{S_{xy}^2}{S_{xx}S_{yy}}
> && \text{(divide a fraction by $S_{yy}$)}\\
> &= \mathopen{}\left(\frac{S_{xy}}{\sqrt{S_{xx}S_{yy}}}\right)\mathclose{}^2
> && \text{(write as a square)}\\
> &= r^2
> && \text{($r = S_{xy}/ \sqrt{S_{xx}S_{yy}}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 3 (Range of the coefficient of determination)** Let the [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$ be positive.
>
> Show that the [coefficient of determination](#def-r-squared) of the [OLS](correlation-regression.llms.md#def-ols) fit is in $[0, 1]$, using [Exercise 2](#exr-r-squared-slr).

> **NOTE:**
>
> *Solution 3*. By [Exercise 2](#exr-r-squared-slr), the [coefficient of determination](#def-r-squared) is the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the [Pearson correlation coefficient](exploratory-descriptive.llms.md#def-pearson-r). That coefficient is in $[-1, 1]$ ([range of the correlation coefficient](exploratory-descriptive.llms.md#thm-pearson-r-range)), so its square is at most 1. A square is never negative, so the coefficient of determination is in $[0, 1]$.

> **NOTE:**
>
> **Theorem 1 (**$R^2$ of a simple linear regression) For the OLS fit of a simple linear regression, with positive [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$, $R^2$ is the square of the [Pearson correlation coefficient](exploratory-descriptive.llms.md#def-pearson-r) $r$ of the $x_i$ and $y_i$, and so lies between 0 and 1:
>
> $$\begin{aligned}
> R^2 &= r^2, &
> 0 \le R^2 &\le 1.
> \end{aligned}$$

> **NOTE:**
>
> *Proof*. The solution to [Exercise 2](#exr-r-squared-slr) proves the first statement, using [Lemma 1](#lem-rss-ols-fit), and the solution to [Exercise 3](#exr-r-squared-range) proves the second.

> **NOTE:**
>
> **Example 2 (**$R^2$ for the regression of glucose on BMI in HERS) For the [fit of glucose on BMI](correlation-regression.llms.md#exm-hers-slr), $R^2$ computed from [Definition 2](#def-r-squared), the square of the Pearson correlation, and [`lm()`](https://rdrr.io/r/stats/lm.html)’s value agree:
>
> ``` downlit
> fit <- lm(glucose ~ BMI, data = hers)
> y <- fit$model$glucose
> c(
>   r_squared = 1 - sum(residuals(fit)^2) / sum((y - mean(y))^2),
>   cor_squared = cor(fit$model$BMI, y)^2,
>   lm = summary(fit)$r.squared
> )
> #>   r_squared cor_squared          lm 
> #>   0.0743455   0.0743455   0.0743455
> ```
>
> BMI accounts for only about 7% of the variation in baseline fasting glucose. [Figure 1](#fig-hers-r-squared) shows why: the [residuals](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-residual) of the [OLS](correlation-regression.llms.md#def-ols) line are spread almost as widely as the [deviations from the mean](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > y_mean <- mean(y)
> > centers <- c("From the mean", "From the OLS line")
> > about_mean <- fit$model |>
> >   dplyr::mutate(center = centers[1], deviation = glucose - y_mean)
> > about_line <- fit$model |>
> >   dplyr::mutate(center = centers[2], deviation = fit$residuals)
> > deviations <- dplyr::bind_rows(about_mean, about_line) |>
> >   dplyr::mutate(center = factor(center, levels = centers)) |>
> >   dplyr::rename(
> >     `BMI (kg/m^2)` = BMI,
> >     `Deviation of glucose (mg/dL)` = deviation
> >   )
> > deviations |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = `BMI (kg/m^2)`, y = `Deviation of glucose (mg/dL)`) +
> >   ggplot2::geom_point(alpha = 0.2) +
> >   ggplot2::geom_hline(yintercept = 0, color = "firebrick") +
> >   ggplot2::facet_wrap(~center)
> > ```
> >
> > [![](r-squared-nested-models_files/figure-html/unnamed-chunk-2-1.png)](r-squared-nested-models_files/figure-html/unnamed-chunk-2-1.png "Figure 1: Deviations of fasting glucose in HERS from its mean and from the OLS line, by BMI. The squares of the deviations on the left add up to the TSS, and those on the right to the RSS.")
> >
> > Figure 1: [Deviations](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) of fasting glucose in HERS from its mean and from the [OLS](correlation-regression.llms.md#def-ols) line, by BMI. The [squares](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the deviations on the left add up to the [TSS](#def-tss), and those on the right to the [RSS](correlation-regression.llms.md#def-rss).

> **NOTE:**
>
> - Hogg et al. [\[4, Sec. 7.6\]](#ref-hoggtanis2015), pp. 344–352 covers more regression.
> - Rice [\[5, Sec. 14.2.2\]](#ref-rice2007mathematical), pp. 550–559 covers assessing the fit of a regression line.

# 3 Comparing nested regression models

> **NOTE:**
>
> **Definition 3 (Nested linear regression models)** Let a [linear regression model](correlation-regression.llms.md#def-linear-regression) have $p$ features and an [intercept](correlation-regression.llms.md#def-slr-intercept). A second linear regression model is **nested** in it if it uses the same outcome and the same observations and is the special case in which $q$ of the $p$ coefficients equal $0$. The first model is the *larger* model, and the second is the *smaller* model; the smaller model has $p - q$ features.
>
> Source: Vittinghoff et al. [\[1, Sec. 4.3\]](#ref-vittinghoff2e).

> **NOTE:**
>
> **Example 3 (Nested models for fasting glucose in HERS)** In the HERS data, take the linear regression of `glucose` on `BMI` as the smaller model. The [larger model](#def-nested-regression-models) adds `age` and `exercise`, so $q = 2$:
>
> $$\begin{aligned}
>   \text{smaller:}\quad \mu(\text{glucose})
>     &= \beta_{0}+ \beta_{\text{BMI}} \cdot \text{BMI}, \\
>   \text{larger:}\quad \mu(\text{glucose})
>     &= \beta_{0}+ \beta_{\text{BMI}} \cdot \text{BMI}
>       + \beta_{\text{age}} \cdot \text{age}
>       + \beta_{\text{exercise}} \cdot \text{exercise}.
> \end{aligned}$$
>
> Both models must be fitted to the same HERS participants, so keep the participants with all four variables measured:
>
> ``` downlit
> hers_nested <- hers |>
>   tidyr::drop_na(glucose, BMI, age, exercise)
> fit_smaller <- lm(glucose ~ BMI, data = hers_nested)
> fit_larger <- lm(glucose ~ BMI + age + exercise, data = hers_nested)
> nrow(hers_nested)
> #> [1] 2758
> ```
>
> The smaller model sets $\beta_{\text{age}} = \beta_{\text{exercise}} = 0$ in the larger one. [Figure 2](#fig-hers-nested-models) draws both fits.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > mean_age <- mean(hers_nested$age)
> > exercise_levels <- c("no", "yes")
> > nested_grid <- tidyr::expand_grid(
> >   BMI = 15:50,
> >   age = mean_age,
> >   exercise = exercise_levels
> > )
> > nested_lines <- nested_grid |>
> >   dplyr::mutate(
> >     larger = predict(fit_larger, newdata = nested_grid),
> >     smaller = predict(fit_smaller, newdata = nested_grid)
> >   ) |>
> >   tidyr::pivot_longer(
> >     larger:smaller,
> >     names_to = "model",
> >     values_to = "Mean glucose (mg/dL)"
> >   ) |>
> >   dplyr::mutate(
> >     Model = dplyr::case_when(
> >       model == "smaller" ~ "smaller",
> >       exercise == "yes" ~ "larger, exercises",
> >       .default = "larger, does not exercise"
> >     )
> >   ) |>
> >   dplyr::rename(`Body mass index (kg/m^2)` = BMI)
> >
> > nested_lines |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = `Body mass index (kg/m^2)`,
> >     y = `Mean glucose (mg/dL)`,
> >     color = Model,
> >     linetype = Model
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Three rising lines of mean glucose against BMI, close together. In the larger model, the line for participants who exercise runs about 3 mg/dL below the parallel line for those who do not. The line of the smaller model is slightly steeper and starts between them.](r-squared-nested-models_files/figure-html/hers-nested-models-lines-1.png)](r-squared-nested-models_files/figure-html/hers-nested-models-lines-1.png "Figure 2: Mean fasting glucose against body mass index in the two models for HERS. The larger model has one line for participants who exercise and one for those who do not, both drawn at the mean age.")
> >
> > Figure 2: Mean fasting glucose against body mass index in the two models for HERS. The [larger model](#def-nested-regression-models) has one line for participants who exercise and one for those who do not, both drawn at the mean age.

> **NOTE:**
>
> **Definition 4 (Partial F-test)** Let a smaller [linear regression model](correlation-regression.llms.md#def-linear-regression) be [nested](#def-nested-regression-models) in a [larger model](#def-nested-regression-models) with $p$ features, so that they differ by $q$ coefficients, and let both be fitted by [ordinary least squares](correlation-regression.llms.md#def-ols) to $n$ observations. Write $\text{RSS}_0$ and $\text{RSS}_1$ for the [residual sums of squares](correlation-regression.llms.md#def-rss) of the smaller and the larger fit. The **partial F-test** of
>
> $$\begin{aligned}
>   H_0: \text{the } q \text{ coefficients are all } 0
> \end{aligned}$$
>
> uses the [statistic](sufficiency.llms.md#def-statistic)
>
> $$F \stackrel{\text{def}}{=}\frac{(\text{RSS}_0 - \text{RSS}_1) / q}{\text{RSS}_1 / (n - p - 1)}.$$
>
> Its [p-value](inference.llms.md#def-p-value) is $\Pr(F^* \ge F)$, where $F^*$ has the $F_{q,\, n-p-1}$ distribution ([F-distribution](inference.llms.md#def-f-dist)).
>
> Source: [\[1, Sec. 4.3\]](#ref-vittinghoff2e), [\[6, Sec. 6.3\]](#ref-dobson4e), [\[7\]](#ref-wikipedia_f_test), [\[8\]](#ref-wiktionary_partial).

> **NOTE:**
>
> **Theorem 2 (Null distribution of the partial F statistic)** Let the errors of the [larger model](#def-nested-regression-models) be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and Gaussian with mean $0$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). If $H_0$ of [Definition 4](#def-partial-f-test) holds, then $F$ has the $F_{q,\, n-p-1}$ distribution for every number of observations $n > p + 1$.
>
> Source: Vittinghoff et al. [\[1, Sec. 4.3\]](#ref-vittinghoff2e).

> **NOTE:**
>
> *Proof*. Under $H_0$, $(\text{RSS}_0 - \text{RSS}_1) / \sigma^2$ has the $\chi^2_q$ distribution and $\text{RSS}_1 / \sigma^2$ has the $\chi^2_{n-p-1}$ distribution, where $\sigma^2$ is the error [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). The two are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), because $\text{RSS}_1$ is the squared length of the part of the [outcome vector](model-validation.llms.md#def-outcome-vector) orthogonal to the [larger model](#def-nested-regression-models)’s [fitted values](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-fitted-value), while $\text{RSS}_0 - \text{RSS}_1$ is the squared length of the part in the larger model but orthogonal to the smaller one. Dividing each by its degrees of freedom, $\sigma^2$ cancels from the [quotient](https://morrison-lab.github.io/mds/algebra-basics.html#def-quotient). A [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) of independent scaled chi-squares [has an F-distribution](inference.llms.md#thm-f-ratio), so the [statistic](sufficiency.llms.md#def-statistic) has the stated distribution.

> **NOTE:**
>
> **Example 4 (Partial F-test of age and exercise in HERS)** For the models of [Example 3](#exm-hers-nested-models), [`anova()`](https://rdrr.io/r/stats/anova.html) gives the [partial F-test](#def-partial-f-test):
>
> ``` downlit
> anova(fit_smaller, fit_larger) |>
>   parameters::parameters() |>
>   parameters::print_md(digits = 3, footer = "")
> ```
>
> | Parameter | RSS | Sum_Squares | df | df (error) | Mean_Square | F | p |
> |:---|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
> | Model 1: glucose ~ BMI | 3.470e+06 |  |  | 2756 |  |  |  |
> | Model 2: glucose ~ BMI + age + exercise | 3.461e+06 | 9188.413 | 2 | 2754 | 4594.207 | 3.656 | 0.026 |
>
> The definition gives the same [statistic](sufficiency.llms.md#def-statistic):
>
> ``` downlit
> rss0 <- sum(residuals(fit_smaller)^2)
> rss1 <- sum(residuals(fit_larger)^2)
> n <- nobs(fit_larger)
> p <- length(coef(fit_larger)) - 1
> q <- p - (length(coef(fit_smaller)) - 1)
> f_stat <- ((rss0 - rss1) / q) / (rss1 / (n - p - 1))
> c(
>   f = f_stat,
>   p_value = pf(f_stat, q, n - p - 1, lower.tail = FALSE)
> )
> #>         f   p_value 
> #> 3.6558211 0.0259658
> ```
>
> With $q = 2$ and $n - p - 1 = 2754$, $F = 3.66$, so the data reject $H_0$ at the 5% level.

# 4 Further reading

[Linear Models Overview](https://morrison-lab.github.io/rme/chapters/Linear-models-overview.html) covers linear regression in depth, including inference for the coefficients and multiple predictors. Vittinghoff et al. [\[1\]](#ref-vittinghoff2e) cover linear regression in Chapter 4.

Courses at Western Washington University:

- [MATH 342, Statistical Methods I](https://catalog.wwu.edu/preview_course_nopop.php?catoid=23&coid=164354) covers [chi-square tests](categorical-tests.llms.md#def-chi-square-test), simple and multiple [linear regression](correlation-regression.llms.md#def-linear-regression), and [one-way analysis of variance](basic-statistical-methods.llms.md#def-one-way-anova), with a statistical software package.
- [MATH 443, Linear Statistical Models](https://catalog.wwu.edu/preview_course_nopop.php?catoid=23&coid=164376) covers the [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix) algebra of linear models, the [multivariate Gaussian distribution](https://morrison-lab.github.io/pds/multivariate-gaussian.html#def-mvn), [quadratic forms](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#def-quadratic-form), the Gauss-Markov [theorem](https://morrison-lab.github.io/mcs/proof-writing.html#def-theorem), [estimation](estimation.llms.md#def-estimator) in models of full and less than full [rank](https://morrison-lab.github.io/lads/linear-algebra-subspaces.html#def-rank), and hypothesis tests in full-rank models.
- [ECON 375, Introduction to Econometrics](https://catalog.wwu.edu/preview_course_nopop.php?catoid=23&coid=163492) covers multiple regression for estimating and testing economic models, and the problems that arise with economic [data](model-validation.llms.md#def-data-set).
- [ECON 475, Econometrics](https://catalog.wwu.edu/preview_course_nopop.php?catoid=23&coid=163515) continues ECON 375, and may cover simultaneous equations, discrete-choice models, time series, panel data, and nonparametric methods.

# Definitions on this page

- [Definition 1 (Total sum of squares)](#def-tss)
- [Definition 2 (Coefficient of determination)](#def-r-squared)
- [Definition 3 (Nested linear regression models)](#def-nested-regression-models)
- [Definition 4 (Partial F-test)](#def-partial-f-test)

# References

\[1\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

\[2\]

Wikipedia contributors, “Total sum of squares — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Total_sum_of_squares>

\[3\]

Wikipedia contributors, “Coefficient of determination — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Coefficient_of_determination>

\[4\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[5\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[6\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[7\]

Wikipedia contributors, “F-test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/F-test>

\[8\]

Wiktionary contributors, “Partial — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/partial>

Back to top
