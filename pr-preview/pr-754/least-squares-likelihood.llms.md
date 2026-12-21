# Least Squares and Maximum Likelihood

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-20 20:38:12 (PST)

Fitting a regression by [least squares](correlation-regression.llms.md#def-ols), by the smallest [mean squared error](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse), and by [maximum likelihood](intro-MLEs.llms.md#def-mle) under [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) errors all give the same [estimate](estimation.llms.md#def-estimate) of the parameters of the [conditional mean](https://morrison-lab.github.io/pds/expectation.html#def-cond-expectation).

# 1 The HERS data

The examples on this page use the HERS data, which the [Comparing Means](basic-statistical-methods.llms.md#sec-hers-intro) page describes. The `rmb` R package includes the dataset; [`haven::as_factor()`](https://forcats.tidyverse.org/reference/as_factor.html) converts its Stata value labels to factors:

``` downlit
hers <- rmb::hers |> haven::as_factor()
hers |> head()
```

The examples on this page fit a [simple linear regression](correlation-regression.llms.md#def-slr) of fasting glucose on BMI, using the participants with a BMI measurement, and evaluate the [residual sum of squares](correlation-regression.llms.md#def-rss), the [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse), and the [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [log-likelihood](intro-MLEs.llms.md#def-loglik) along a range of [slopes](correlation-regression.llms.md#def-slr-slope), with the intercept term held at its OLS estimate:

Show code

``` downlit
hers_bmi <- hers |> tidyr::drop_na(BMI)
n_bmi <- nrow(hers_bmi)
ols_fit <- lm(glucose ~ BMI, data = hers_bmi)
ols_coefs <- coef(ols_fit)
ols_intercept <- ols_coefs[["(Intercept)"]]
ols_slope <- ols_coefs[["BMI"]]
ols_resid <- residuals(ols_fit)
ols_rss <- sum(ols_resid^2)
sigma2_hat <- ols_rss / n_bmi
log_two_pi_sigma2 <- log(2 * pi * sigma2_hat)
ols_loglik_formula <- -n_bmi / 2 * log_two_pi_sigma2 -
  ols_rss / (2 * sigma2_hat)
ols_loglik_lm <- ols_fit |>
  logLik() |>
  as.numeric()
ols_loglik_formula_text <- ols_loglik_formula |>
  round(1) |>
  format(big.mark = ",", nsmall = 1)
ols_loglik_lm_text <- ols_loglik_lm |>
  round(1) |>
  format(big.mark = ",", nsmall = 1)
loglik_rss_slope <- -1 / (2 * sigma2_hat)

slopes <- seq(ols_slope - 1, ols_slope + 1, length.out = 201)
slope_grid <- tibble::tibble(slope = slopes)
bmi_glucose <- hers_bmi |> dplyr::select(BMI, glucose)
slope_curve <- tidyr::expand_grid(slope_grid, bmi_glucose) |>
  dplyr::mutate(squared_resid = (glucose - ols_intercept - slope * BMI)^2) |>
  dplyr::summarise(rss = sum(squared_resid), .by = slope) |>
  dplyr::mutate(
    smse = rss / n_bmi,
    loglik = -n_bmi / 2 * log_two_pi_sigma2 - rss / (2 * sigma2_hat)
  )

slope_curve
```

# 2 Residual sum of squares and mean squared error

> **NOTE:**
>
> **Corollary 1 (Minimizing the residual sum of squares minimizes the sample mean squared error)** For a regression model with [conditional mean](https://morrison-lab.github.io/pds/expectation.html#def-cond-expectation) $\mu(x; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$, let $\hat{y}_i\stackrel{\text{def}}{=}\mu(x_i; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ be its [predictions](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) of $n\ge 1$ [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $y_1, \ldots, y_n$. A parameter [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) minimizes the [residual sum of squares](correlation-regression.llms.md#def-rss) $\operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ [if and only if](https://morrison-lab.github.io/mcs/proof-writing.html#def-iff) it minimizes the [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse) of those predictions:
>
> $$\arg \min_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}} {\operatorname{sMSE}\mathopen{}\left(\hat{y}\right)\mathclose{}} = \arg \min_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}} \operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}). \tag{1}$$

> **NOTE:**
>
> *Proof*. Let $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ and $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ be any two parameter [vectors](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector), and [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) their [predictions](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) by $\hat{\hat{y}}$ and $\hat{y}$. By [the sMSE identity](correlation-regression.llms.md#thm-mse-rss), each [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse) is the matching [residual sum of squares](correlation-regression.llms.md#def-rss) divided by the number of [observations](exploratory-descriptive.llms.md#def-observation), which is positive, so
>
> $$\begin{aligned}
> {\operatorname{sMSE}\mathopen{}\left(\hat{\hat{y}}\right)\mathclose{}} \le {\operatorname{sMSE}\mathopen{}\left(\hat{y}\right)\mathclose{}}
> &\iff \frac{1}{n} \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) \le \frac{1}{n} \operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> && \text{(sMSE is RSS over $n$)}\\
> &\iff \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) \le \operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> && \text{(multiply both sides by $n> 0$)}
> \end{aligned}
> \tag{2}$$
>
> So $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ has an sMSE no larger than that of every $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ exactly when it has a residual sum of squares no larger than that of every $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$.

> **NOTE:**
>
> **Example 1 (Residual sum of squares and sMSE of glucose lines)** For the 2758 HERS participants with a BMI measurement, [Figure 1](#fig-rss-mse-slopes) holds the [intercept term](correlation-regression.llms.md#def-slr-intercept) of a [simple linear regression](correlation-regression.llms.md#def-slr) of glucose on BMI at its [OLS estimate](correlation-regression.llms.md#def-ols) and varies the [slope](correlation-regression.llms.md#def-slr-slope). The [residual sum of squares](correlation-regression.llms.md#def-rss) and the [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse) trace the same curve on scales $n$ times apart, so both reach their lowest point at the OLS slope, 1.82 mg/dL per kg/m², as [Corollary 1](#cor-rss-mse-minimizers) says.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > rss_mse_curves <- slope_curve |>
> >   dplyr::select(`Slope (mg/dL per kg/m^2)` = slope, RSS = rss, sMSE = smse) |>
> >   tidyr::pivot_longer(
> >     RSS:sMSE,
> >     names_to = "criterion",
> >     values_to = "Value at that slope"
> >   )
> >
> > rss_mse_curves |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = `Slope (mg/dL per kg/m^2)`, y = `Value at that slope`) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(xintercept = ols_slope, linetype = "dashed") +
> >   ggplot2::facet_wrap(~criterion, ncol = 1, scales = "free_y")
> > ```
> >
> > [![](least-squares-likelihood_files/figure-html/unnamed-chunk-1-1.png)](least-squares-likelihood_files/figure-html/unnamed-chunk-1-1.png "Figure 1: The residual sum of squares (top) and the sMSE (bottom) of glucose lines with the OLS intercept term, by slope. The dashed line marks the OLS slope.")
> >
> > Figure 1: The [residual sum of squares](correlation-regression.llms.md#def-rss) (top) and the [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse) (bottom) of glucose lines with the [OLS](correlation-regression.llms.md#def-ols) [intercept term](correlation-regression.llms.md#def-slr-intercept), by [slope](correlation-regression.llms.md#def-slr-slope). The dashed line marks the OLS slope.

# 3 Residual sum of squares and likelihood

> **NOTE:**
>
> **Exercise 1 (Gaussian log-likelihood in terms of the residual sum of squares)** Suppose [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $y_1, \ldots, y_n$ with [covariate](model-validation.llms.md#def-covariate) values $x_1, \ldots, x_n$ follow a [homoskedastic](correlation-regression.llms.md#def-homoskedastic) [conditional Gaussian model](correlation-regression.llms.md#def-cond-gaussian) whose [mean function](model-validation.llms.md#def-mean-function) $\mu(x; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ depends on a parameter [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, with shared [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$.
>
> Express the [log-likelihood](intro-MLEs.llms.md#def-loglik) ${\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}}$ in terms of the [residual sum of squares](correlation-regression.llms.md#def-rss) $\operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$.

> **NOTE:**
>
> *Solution 1*. Given the [covariates](model-validation.llms.md#def-covariate), the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), and outcome $Y_i$ has the [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with mean $\mu(x_i; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$. By [the log-likelihood of independent data](intro-MLEs.llms.md#thm-loglik-iid), the log-likelihood is a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of $n$ log-densities:
>
> $$\begin{aligned}
> {\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}}
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{{\mathopen{}\left(2\pi\sigma^2\right)\mathclose{}}^{-1/2}
> {\operatorname{exp}\mathopen{}\left\{-\frac{{\mathopen{}\left(y_i- \mu(x_i; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}}{2\sigma^2}\right\}\mathclose{}}\right\}\mathclose{}}
> && \text{(log of each Gaussian density)}\\
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{{\mathopen{}\left(2\pi\sigma^2\right)\mathclose{}}^{-1/2}
> {\operatorname{exp}\mathopen{}\left\{-\frac{{\mathopen{}\left(\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}}{2\sigma^2}\right\}\mathclose{}}\right\}\mathclose{}}
> && \text{(definition of $\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$)}\\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{\mathopen{}\left(2\pi\sigma^2\right)\mathclose{}}^{-1/2}\right\}\mathclose{}}
> + {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{-\frac{{\mathopen{}\left(\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}}{2\sigma^2}\right\}\mathclose{}}\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a product)}\\
> &= \sum_{i=1}^n\mathopen{}\left(-\frac{1}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
> + {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{-\frac{{\mathopen{}\left(\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}}{2\sigma^2}\right\}\mathclose{}}\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a power)}\\
> &= \sum_{i=1}^n\mathopen{}\left(-\frac{1}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
> - \frac{{\mathopen{}\left(\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}}{2\sigma^2}\right)\mathclose{}
> && \text{($\operatorname{log}$ undoes $\operatorname{exp}$)}\\
> &= \sum_{i=1}^n\mathopen{}\left(-\frac{1}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}\right)\mathclose{}
> - \sum_{i=1}^n\frac{{\mathopen{}\left(\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}}{2\sigma^2}
> && \text{(split the sum over the two terms)}\\
> &= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
> - \sum_{i=1}^n\frac{{\mathopen{}\left(\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}}{2\sigma^2}
> && \text{(sum of $n$ identical terms)}\\
> &= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
> - \frac{1}{2\sigma^2}\sum_{i=1}^n{\mathopen{}\left(\hat{\varepsilon}_i(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{2}
> && \text{(factor $\tfrac{1}{2\sigma^2}$ out of the sum)}\\
> &= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
> - \frac{1}{2\sigma^2}\operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> && \text{(definition of RSS)}
> \end{aligned}
> \tag{3}$$

> **NOTE:**
>
> **Theorem 1 (The Gaussian log-likelihood is a decreasing linear function of the residual sum of squares)** For [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $y_1, \ldots, y_n$ from a [homoskedastic](correlation-regression.llms.md#def-homoskedastic) [conditional Gaussian model](correlation-regression.llms.md#def-cond-gaussian) with [mean function](model-validation.llms.md#def-mean-function) $\mu(x; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ and shared [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$, the [log-likelihood](intro-MLEs.llms.md#def-loglik) is
>
> $${\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}} = -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} - \frac{1}{2\sigma^2}\operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}). \tag{4}$$

> **NOTE:**
>
> *Proof*. [Equation 4](#eq-gaussian-loglik-rss) is the last line of [Exercise 1](#exr-gaussian-loglik-rss).

> **NOTE:**
>
> **Example 2 (Log-likelihood of glucose lines)** Fix the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of the glucose model of [Example 1](#exm-rss-mse-minimizers) at $\sigma^2= 1258$ (mg/dL)², the [residual sum of squares](correlation-regression.llms.md#def-rss) of the [OLS](correlation-regression.llms.md#def-ols) line divided by $n$. [Figure 2](#fig-loglik-rss) plots the [log-likelihood](intro-MLEs.llms.md#def-loglik) of each line in [Figure 1](#fig-rss-mse-slopes) against its residual sum of squares. The points fall on a straight line with [slope](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-slope) $-1 / (2\sigma^2) = -3.97\times 10^{-4}$, as [Theorem 1](#thm-gaussian-loglik-rss) says. At the OLS line, [the theorem](#thm-gaussian-loglik-rss) gives a log-likelihood of -13,755.9, and R’s [`logLik()`](https://rdrr.io/r/stats/logLik.html) of the fitted model gives -13,755.9.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > slope_curve |>
> >   dplyr::select(`Residual sum of squares` = rss, `Log-likelihood` = loglik) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = `Residual sum of squares`, y = `Log-likelihood`) +
> >   ggplot2::geom_point(size = 0.8)
> > ```
> >
> > [![](least-squares-likelihood_files/figure-html/unnamed-chunk-2-1.png)](least-squares-likelihood_files/figure-html/unnamed-chunk-2-1.png "Figure 2: Log-likelihood against residual sum of squares for the glucose lines of Figure 1, with the variance held fixed")
> >
> > Figure 2: [Log-likelihood](intro-MLEs.llms.md#def-loglik) against [residual sum of squares](correlation-regression.llms.md#def-rss) for the glucose lines of [Figure 1](#fig-rss-mse-slopes), with the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) held fixed

> **NOTE:**
>
> **Corollary 2 (The Gaussian log-likelihood and the residual sum of squares have the same optimizers)** For [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) from a [homoskedastic](correlation-regression.llms.md#def-homoskedastic) [conditional Gaussian model](correlation-regression.llms.md#def-cond-gaussian) with [mean function](model-validation.llms.md#def-mean-function) $\mu(x; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$, and for every [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2> 0$, the mean parameter [vectors](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) that maximize the [log-likelihood](intro-MLEs.llms.md#def-loglik) are the ones that minimize the [residual sum of squares](correlation-regression.llms.md#def-rss):
>
> $$\arg \max_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}} {\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}} = \arg \min_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}} \operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}). \tag{5}$$

> **NOTE:**
>
> *Proof*. Hold $\sigma^2> 0$ fixed, and let $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ and $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ be any two parameter [vectors](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector). By [Theorem 1](#thm-gaussian-loglik-rss),
>
> $$\begin{aligned}
> {\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}, \sigma^2\right)\mathclose{}} \ge {\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}}
> &\iff -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} - \frac{1}{2\sigma^2}\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})
> \ge -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} - \frac{1}{2\sigma^2}\operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> && \text{(log-likelihood in terms of RSS)}\\
> &\iff -\frac{1}{2\sigma^2}\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) \ge -\frac{1}{2\sigma^2}\operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> && \text{(add $\tfrac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}$ to both sides)}\\
> &\iff \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) \le \operatorname{RSS}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> && \text{(multiply both sides by $-2\sigma^2< 0$)}
> \end{aligned}
> \tag{6}$$
>
> So $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ has a [log-likelihood](intro-MLEs.llms.md#def-loglik) no smaller than that of every $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ exactly when it has a [residual sum of squares](correlation-regression.llms.md#def-rss) no larger than that of every $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$. This equivalence holds for each fixed $\sigma^2> 0$, so the two sets of optimizers in [Equation 5](#eq-mle-ols) are equal.

> **NOTE:**
>
> **Example 3 (Maximum likelihood line for glucose)** [Figure 3](#fig-loglik-slopes) shows the [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [log-likelihood](intro-MLEs.llms.md#def-loglik) of the glucose lines of [Figure 1](#fig-rss-mse-slopes), with the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) held at $1258$ (mg/dL)² as in [Example 2](#exm-gaussian-loglik-rss).
>
> Show code
>
> ``` downlit
> mle_slope <- slope_curve |>
>   dplyr::slice_max(loglik) |>
>   dplyr::pull(slope)
> mle_slope
> #> [1] 1.82218
> ```
>
> Of these lines, the one with the highest log-likelihood has [slope](correlation-regression.llms.md#def-slr-slope) 1.82218 mg/dL per kg/m², the [OLS](correlation-regression.llms.md#def-ols) slope 1.82218 from [`lm()`](https://rdrr.io/r/stats/lm.html), which is where [Figure 1](#fig-rss-mse-slopes) shows the [residual sum of squares](correlation-regression.llms.md#def-rss) at its lowest, as [Corollary 2](#cor-mle-ols) says.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > slope_curve |>
> >   dplyr::select(
> >     `Slope (mg/dL per kg/m^2)` = slope,
> >     `Log-likelihood` = loglik
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = `Slope (mg/dL per kg/m^2)`, y = `Log-likelihood`) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(xintercept = ols_slope, linetype = "dashed")
> > ```
> >
> > [![](least-squares-likelihood_files/figure-html/unnamed-chunk-3-1.png)](least-squares-likelihood_files/figure-html/unnamed-chunk-3-1.png "Figure 3: Gaussian log-likelihood of glucose lines with the OLS intercept term, by slope, with the variance held fixed. The dashed line marks the OLS slope.")
> >
> > Figure 3: [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [log-likelihood](intro-MLEs.llms.md#def-loglik) of glucose lines with the [OLS](correlation-regression.llms.md#def-ols) [intercept term](correlation-regression.llms.md#def-slr-intercept), by [slope](correlation-regression.llms.md#def-slr-slope), with the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) held fixed. The dashed line marks the OLS slope.

> **NOTE:**
>
> *Remark 1* (Four criteria with one answer). The same parameter [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ maximizes ${\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}}$ for every $\sigma^2$ in [Corollary 2](#cor-mle-ols), so the mean parameters in the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of $(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2)$ are the [OLS estimate](correlation-regression.llms.md#def-ols). As [Corollary 1](#cor-rss-mse-minimizers) shows, that [estimate](estimation.llms.md#def-estimate) also minimizes the [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse) of the [predictions](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value), and [the likelihood has the same maximizers as the log-likelihood](intro-MLEs.llms.md#thm-mle-use-log).

# References

Back to top
