# Least Squares and Maximum Likelihood

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-31 17:52:49 (PST)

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
> > [![](least-squares-likelihood_files/figure-revealjs/unnamed-chunk-1-1.png)](least-squares-likelihood_files/figure-revealjs/unnamed-chunk-1-1.png "Figure 1: The residual sum of squares (top) and the sMSE (bottom) of glucose lines with the OLS intercept term, by slope. The dashed line marks the OLS slope.")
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
> > [![](least-squares-likelihood_files/figure-revealjs/unnamed-chunk-2-1.png)](least-squares-likelihood_files/figure-revealjs/unnamed-chunk-2-1.png "Figure 2: Log-likelihood against residual sum of squares for the glucose lines of Figure 1, with the variance held fixed")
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
> > [![](least-squares-likelihood_files/figure-revealjs/unnamed-chunk-3-1.png)](least-squares-likelihood_files/figure-revealjs/unnamed-chunk-3-1.png "Figure 3: Gaussian log-likelihood of glucose lines with the OLS intercept term, by slope, with the variance held fixed. The dashed line marks the OLS slope.")
> >
> > Figure 3: [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [log-likelihood](intro-MLEs.llms.md#def-loglik) of glucose lines with the [OLS](correlation-regression.llms.md#def-ols) [intercept term](correlation-regression.llms.md#def-slr-intercept), by [slope](correlation-regression.llms.md#def-slr-slope), with the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) held fixed. The dashed line marks the OLS slope.

> **NOTE:**
>
> *Remark 1* (Four criteria with one answer). The same parameter [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ maximizes ${\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}}$ for every $\sigma^2$ in [Corollary 2](#cor-mle-ols), so the mean parameters in the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of $(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2)$ are the [OLS estimate](correlation-regression.llms.md#def-ols). As [Corollary 1](#cor-rss-mse-minimizers) shows, that [estimate](estimation.llms.md#def-estimate) also minimizes the [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse) of the [predictions](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value), and [the likelihood has the same maximizers as the log-likelihood](intro-MLEs.llms.md#thm-mle-use-log).

# 4 Likelihood ratio test of nested models

> **NOTE:**
>
> **Exercise 2 (The error variance that maximizes the Gaussian log-likelihood)** For [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) from a [homoskedastic](correlation-regression.llms.md#def-homoskedastic) [conditional Gaussian model](correlation-regression.llms.md#def-cond-gaussian), hold the mean parameters at $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$, where the [residual sum of squares](correlation-regression.llms.md#def-rss) $\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})$ is positive.
>
> Which value of the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2> 0$ maximizes the [log-likelihood](intro-MLEs.llms.md#def-loglik) ${\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}, \sigma^2\right)\mathclose{}}$ of [Theorem 1](#thm-gaussian-loglik-rss)?

> **NOTE:**
>
> *Solution 2*. Differentiate [Equation 4](#eq-gaussian-loglik-rss) with respect to $\sigma^2$:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \sigma^2} {\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}, \sigma^2\right)\mathclose{}}
> &= -\frac{n}{2\sigma^2} + \frac{\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})}{2 (\sigma^2)^2}
> && \text{(differentiate each term)}\\
> &= \frac{n}{2 (\sigma^2)^2} \mathopen{}\left(\frac{\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})}{n} - \sigma^2\right)\mathclose{}
> && \text{(factor out $n/ (2 (\sigma^2)^2)$)}
> \end{aligned}
> \tag{7}$$
>
> The [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) is positive while $\sigma^2< \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / n$ and negative once $\sigma^2> \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / n$. So the [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) is at $\sigma^2= \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / n$.

> **NOTE:**
>
> **Theorem 2 (The maximized Gaussian log-likelihood depends on the data only through the sample size and the residual sum of squares)** For [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) from a [homoskedastic](correlation-regression.llms.md#def-homoskedastic) [conditional Gaussian model](correlation-regression.llms.md#def-cond-gaussian), let $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ minimize the [residual sum of squares](correlation-regression.llms.md#def-rss), and let $\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})$ be positive. Then the largest value of the [log-likelihood](intro-MLEs.llms.md#def-loglik) over all $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ and all $\sigma^2> 0$ is
>
> $$\max_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}},\, \sigma^2} {\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, \sigma^2\right)\mathclose{}} = -\frac{n}{2} {\operatorname{log}\mathopen{}\left\{\frac{2 \pi\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})}{n}\right\}\mathclose{}} - \frac{n}{2} \tag{8}$$

> **NOTE:**
>
> *Proof*. For every $\sigma^2$, the mean parameters $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ maximize the [log-likelihood](intro-MLEs.llms.md#def-loglik), by [Corollary 2](#cor-mle-ols). Hold the mean parameters at $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$. By [Equation 7](#eq-gaussian-loglik-variance-derivative), the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) with respect to $\sigma^2$ is positive for smaller values of $\sigma^2$ than $\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / n$, and negative for larger ones. So the [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) over $\sigma^2$ is at $\sigma^2= \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / n$. Substitute it into [Equation 4](#eq-gaussian-loglik-rss):
>
> $${\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}, \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / n\right)\mathclose{}} = -\frac{n}{2} {\operatorname{log}\mathopen{}\left\{\frac{2 \pi\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})}{n}\right\}\mathclose{}} - \frac{n}{2 \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})} \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) \tag{9}$$
>
> The last term simplifies to $n/ 2$, which gives [Equation 8](#eq-max-gaussian-loglik):
>
> $$\begin{aligned}
> \frac{n}{2 \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})} \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})
> &= \frac{n}{2} \cdot\frac{1}{\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})} \cdot\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})
> && \text{(multiply by the reciprocal)}\\
> &= \frac{n}{2} \cdot\mathopen{}\left(\frac{1}{\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})} \cdot\operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})\right)\mathclose{}
> && \text{(group two factors)}\\
> &= \frac{n}{2} \cdot 1
> && \text{($\frac{1}{a} \cdot a = 1$)}\\
> &= \frac{n}{2}
> && \text{($b \cdot 1 = b$)}
> \end{aligned}
> \tag{10}$$

> **NOTE:**
>
> **Example 4 (Maximized log-likelihood of the larger glucose model)** Take the larger of the two [nested models for fasting glucose](r-squared-nested-models.llms.md#exm-hers-nested-models) in HERS. Fit both models to the participants with all four variables measured, whom the last line of code counts:
>
> Show code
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
> Compute the maximized [log-likelihood](intro-MLEs.llms.md#def-loglik) with [Equation 8](#eq-max-gaussian-loglik) and with R’s [`logLik()`](https://rdrr.io/r/stats/logLik.html):
>
> Show code
>
> ``` downlit
> n_nested <- nobs(fit_larger)
> rss_larger <- deviance(fit_larger)
> mean_square <- rss_larger / n_nested
> log_term <- log(2 * pi * mean_square)
> loglik_object <- logLik(fit_larger)
> loglik_value <- as.numeric(loglik_object)
> c(
>   from_formula = -n_nested / 2 * log_term - n_nested / 2,
>   from_loglik = loglik_value
> )
> #> from_formula  from_loglik 
> #>     -13752.3     -13752.3
> ```
>
> The two values are equal.
>
> [Figure 4](#fig-max-gaussian-loglik) shows the log-likelihood as a function of the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$, with the mean parameters at their [least squares](correlation-regression.llms.md#def-ols) [estimates](estimation.llms.md#def-estimate). Its peak is at $\sigma^2= \operatorname{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / n= 1255$ (mg/dL)².
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > variance_curve <- dplyr::tibble(
> >   `Error variance, (mg/dL)^2` = seq(0.7, 1.5, by = 0.005) * mean_square,
> >   `Log-likelihood` =
> >     -n_nested / 2 * log(2 * pi * `Error variance, (mg/dL)^2`) -
> >     rss_larger / (2 * `Error variance, (mg/dL)^2`)
> > )
> >
> > variance_curve |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = `Error variance, (mg/dL)^2`, y = `Log-likelihood`) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(xintercept = mean_square, linetype = "dashed")
> > ```
> >
> > [![A curve of the log-likelihood against the variance. It climbs steeply, peaks where a dashed vertical line marks the residual sum of squares divided by the number of participants, and then falls more slowly.](least-squares-likelihood_files/figure-revealjs/max-loglik-curve-1.png)](least-squares-likelihood_files/figure-revealjs/max-loglik-curve-1.png "Figure 4: Log-likelihood of the larger glucose model against the error variance, with the mean parameters at their least squares estimates. The dashed line marks the residual sum of squares divided by the number of participants.")
> >
> > Figure 4: [Log-likelihood](intro-MLEs.llms.md#def-loglik) of the larger glucose model against the error [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), with the mean parameters at their [least squares](correlation-regression.llms.md#def-ols) [estimates](estimation.llms.md#def-estimate). The dashed line marks the [residual sum of squares](correlation-regression.llms.md#def-rss) divided by the number of participants.

> **NOTE:**
>
> **Exercise 3 (Likelihood ratio statistic of two small nested fits)** Two [nested linear regression models](r-squared-nested-models.llms.md#def-nested-regression-models) have [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) errors, and both use the same $n= 20$ [observations](exploratory-descriptive.llms.md#def-observation). [Ordinary least squares](correlation-regression.llms.md#def-ols) leaves the [residual sum of squares](correlation-regression.llms.md#def-rss) $\operatorname{RSS}_0 = 30$ in the smaller model and $\operatorname{RSS}_1 = 20$ in the larger one.
>
> What is the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) of the [null hypothesis](inference.llms.md#def-null-hypothesis) that the smaller model holds?

> **NOTE:**
>
> *Solution 3*. The [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) is twice the difference of the two maximized [log-likelihood](intro-MLEs.llms.md#def-loglik) values, which [Theorem 2](#thm-max-gaussian-loglik) gives. Let $\hat\theta_{\text{ML}}$ and $\hat{\theta}_0$ be the [maximum likelihood estimates](intro-MLEs.llms.md#def-mle) of the parameters of the larger and the smaller model. The smaller model’s log-likelihood is largest at the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) [estimate](estimation.llms.md#def-estimate) $\hat{\sigma}^2_0 = 30 / 20 = 1.5$, and that of the [larger model](r-squared-nested-models.llms.md#def-nested-regression-models) is largest at $\hat{\sigma}^2_1 = 20 / 20 = 1$. With $n/ 2 = 10$, factor $-10$ out of [Equation 8](#eq-max-gaussian-loglik) for each model:
>
> $$\begin{aligned}
> \ell(\hat\theta_{\text{ML}}) &= -10 \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}} + 1\right)\mathclose{}\\
> \ell(\hat{\theta}_0) &= -10 \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} + 1\right)\mathclose{}
> \end{aligned}
> \tag{11}$$
>
> So the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) is
>
> $$\begin{aligned}
> \Lambda
> &= 2 \mathopen{}\left(\ell(\hat\theta_{\text{ML}}) - \ell(\hat{\theta}_0)\right)\mathclose{}
> && \text{(definition of $\Lambda$)}\\
> &= 2 \mathopen{}\left(-10 \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}} + 1\right)\mathclose{} + 10 \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} + 1\right)\mathclose{}\right)\mathclose{}
> && \text{(substitute)}\\
> &= 2 \cdot 10 \mathopen{}\left(-\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}} + 1\right)\mathclose{} + \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} + 1\right)\mathclose{}\right)\mathclose{}
> && \text{(factor out $10$)}\\
> &= 20 \mathopen{}\left(-\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}} + 1\right)\mathclose{} + \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} + 1\right)\mathclose{}\right)\mathclose{}
> && \text{(multiply)}\\
> &= 20 \mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}} - 1 + {\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} + 1\right)\mathclose{}
> && \text{(distribute $-1$)}\\
> &= 20 \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}} + 1 - 1\right)\mathclose{}
> && \text{(reorder the terms)}\\
> &= 20 \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}} + 0\right)\mathclose{}
> && \text{(subtract)}\\
> &= 20 \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1.5\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{2 \pi\cdot 1\right\}\mathclose{}}\right)\mathclose{}
> && \text{(add $0$)}\\
> &= 20 {\operatorname{log}\mathopen{}\left\{\frac{2 \pi\cdot 1.5}{2 \pi\cdot 1}\right\}\mathclose{}}
> && \text{(log of a ratio)}\\
> &= 20 {\operatorname{log}\mathopen{}\left\{1.5\right\}\mathclose{}}
> && \text{(divide both by $2 \pi$)}\\
> &\approx 8.11
> && \text{(evaluate)}
> \end{aligned}
> \tag{12}$$

> **NOTE:**
>
> **Theorem 3 (The likelihood ratio statistic of nested Gaussian regressions is a function of the ratio of their residual sums of squares)** Let two [nested linear regression models](r-squared-nested-models.llms.md#def-nested-regression-models) have [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) errors with a common [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$, and let both use the same $n$ [observations](exploratory-descriptive.llms.md#def-observation). Let $\operatorname{RSS}_0$ and $\operatorname{RSS}_1 > 0$ be the [residual sums of squares](correlation-regression.llms.md#def-rss) that [ordinary least squares](correlation-regression.llms.md#def-ols) leaves in the smaller and the [larger model](r-squared-nested-models.llms.md#def-nested-regression-models). Then the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) of the [null hypothesis](inference.llms.md#def-null-hypothesis) that the smaller model holds is
>
> $$\Lambda= n{\operatorname{log}\mathopen{}\left\{1 + \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}\right\}\mathclose{}} \tag{13}$$

> **NOTE:**
>
> *Proof*. By [Corollary 2](#cor-mle-ols), the [ordinary least squares](correlation-regression.llms.md#def-ols) [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) of each model maximize its [log-likelihood](intro-MLEs.llms.md#def-loglik), so [Theorem 2](#thm-max-gaussian-loglik) gives the maximized log-likelihood of each model. Let $\hat\theta_{\text{ML}}$ and $\hat{\theta}_0$ be the [maximum likelihood estimates](intro-MLEs.llms.md#def-mle) of the parameters of the larger and the smaller model. The largest log-likelihood of the smaller model is at the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) [estimate](estimation.llms.md#def-estimate) $\hat{\sigma}^2_0 = \operatorname{RSS}_0 / n$, and that of the [larger model](r-squared-nested-models.llms.md#def-nested-regression-models) is at $\hat{\sigma}^2_1 = \operatorname{RSS}_1 / n$. Factor $-n/ 2$ out of [Equation 8](#eq-max-gaussian-loglik) for each model:
>
> $$\begin{aligned}
> \ell(\hat\theta_{\text{ML}}) &= -\frac{n}{2} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}} + 1\right)\mathclose{}\\
> \ell(\hat{\theta}_0) &= -\frac{n}{2} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} + 1\right)\mathclose{}
> \end{aligned}
> \tag{14}$$
>
> The [expression](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-expression) inside the [logarithm](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) in [Equation 13](#eq-nested-lrt) simplifies:
>
> $$\begin{aligned}
> 1 + \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> &= \frac{\operatorname{RSS}_1}{\operatorname{RSS}_1} + \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> && \text{(write $1$ as a ratio)}\\
> &= \frac{\operatorname{RSS}_1 + (\operatorname{RSS}_0 - \operatorname{RSS}_1)}{\operatorname{RSS}_1}
> && \text{(add fractions)}\\
> &= \frac{\operatorname{RSS}_1 + \operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> && \text{(remove parentheses)}\\
> &= \frac{\operatorname{RSS}_0 + \operatorname{RSS}_1 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> && \text{(reorder the terms)}\\
> &= \frac{\operatorname{RSS}_0 + (\operatorname{RSS}_1 - \operatorname{RSS}_1)}{\operatorname{RSS}_1}
> && \text{(group two terms)}\\
> &= \frac{\operatorname{RSS}_0 + 0}{\operatorname{RSS}_1}
> && \text{(subtract)}\\
> &= \frac{\operatorname{RSS}_0}{\operatorname{RSS}_1}
> && \text{(add $0$)}
> \end{aligned}
> \tag{15}$$
>
> The [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) is twice the difference of the two maximized log-likelihoods:
>
> $$\begin{aligned}
> \Lambda
> &= 2 \mathopen{}\left(\ell(\hat\theta_{\text{ML}}) - \ell(\hat{\theta}_0)\right)\mathclose{}
> && \text{(definition of $\Lambda$)}\\
> &= 2 \mathopen{}\left(-\frac{n}{2} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}} + 1\right)\mathclose{} + \frac{n}{2} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} + 1\right)\mathclose{}\right)\mathclose{}
> && \text{(substitute)}\\
> &= 2 \cdot\frac{n}{2} \mathopen{}\left(-\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}} + 1\right)\mathclose{} + \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} + 1\right)\mathclose{}\right)\mathclose{}
> && \text{(factor out $n/ 2$)}\\
> &= n\mathopen{}\left(-\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}} + 1\right)\mathclose{} + \mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} + 1\right)\mathclose{}\right)\mathclose{}
> && \text{(multiply)}\\
> &= n\mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}} - 1 + {\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} + 1\right)\mathclose{}
> && \text{(distribute $-1$)}\\
> &= n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}} + 1 - 1\right)\mathclose{}
> && \text{(reorder the terms)}\\
> &= n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}} + 0\right)\mathclose{}
> && \text{(subtract)}\\
> &= n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_0\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{2 \pi\hat{\sigma}^2_1\right\}\mathclose{}}\right)\mathclose{}
> && \text{(add $0$)}\\
> &= n{\operatorname{log}\mathopen{}\left\{\frac{2 \pi\hat{\sigma}^2_0}{2 \pi\hat{\sigma}^2_1}\right\}\mathclose{}}
> && \text{(log of a ratio)}\\
> &= n{\operatorname{log}\mathopen{}\left\{\frac{\hat{\sigma}^2_0}{\hat{\sigma}^2_1}\right\}\mathclose{}}
> && \text{(divide both by $2 \pi$)}\\
> &= n{\operatorname{log}\mathopen{}\left\{\frac{\operatorname{RSS}_0 / n}{\operatorname{RSS}_1 / n}\right\}\mathclose{}}
> && \text{(substitute)}\\
> &= n{\operatorname{log}\mathopen{}\left\{\frac{\operatorname{RSS}_0}{\operatorname{RSS}_1}\right\}\mathclose{}}
> && \text{(multiply both by $n$)}\\
> &= n{\operatorname{log}\mathopen{}\left\{1 + \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}\right\}\mathclose{}}
> && \text{(simplified above)}
> \end{aligned}
> \tag{16}$$

> **NOTE:**
>
> **Example 5 (Likelihood ratio test of age and exercise in HERS)** For the [nested models for fasting glucose](r-squared-nested-models.llms.md#exm-hers-nested-models), [Equation 13](#eq-nested-lrt) gives the same [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) as twice the difference between the two values of [`logLik()`](https://rdrr.io/r/stats/logLik.html):
>
> Show code
>
> ``` downlit
> rss_smaller <- deviance(fit_smaller)
> relative_drop <- (rss_smaller - rss_larger) / rss_larger
> lr_stat <- n_nested * log(1 + relative_drop)
> loglik_gain <- logLik(fit_larger) - logLik(fit_smaller)
> c(
>   from_formula = lr_stat,
>   from_loglik = 2 * as.numeric(loglik_gain)
> )
> #> from_formula  from_loglik 
> #>      7.31256      7.31256
> lr_p_value <- pchisq(lr_stat, df = 2, lower.tail = FALSE)
> lr_p_value
> #> [1] 0.0258284
> ```
>
> The models differ by two [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient), so [Wilks’s theorem](intro-MLEs.llms.md#thm-wilks) gives the [statistic](sufficiency.llms.md#def-statistic), for large $n$, approximately the $\chi^{2}_{2}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) under the [null hypothesis](inference.llms.md#def-null-hypothesis) that both are $0$. [Figure 5](#fig-nested-lrt) shades the [p-value](inference.llms.md#def-p-value), 0.026, as an area under that distribution’s curve.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > largest_statistic <- max(15, 1.2 * lr_stat)
> > statistic_grid <- seq(0, largest_statistic, by = 0.05)
> > density_grid <- dchisq(statistic_grid, df = 2)
> > chisq_curve <- dplyr::tibble(
> >   `Likelihood ratio statistic` = statistic_grid,
> >   `Density under the null hypothesis` = density_grid
> > )
> > upper_tail <- chisq_curve |>
> >   dplyr::filter(`Likelihood ratio statistic` >= lr_stat)
> >
> > chisq_curve |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = `Likelihood ratio statistic`,
> >     y = `Density under the null hypothesis`
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_area(data = upper_tail, alpha = 0.4) +
> >   ggplot2::geom_vline(xintercept = lr_stat, linetype = "dashed")
> > ```
> >
> > [![The density of the chi-squared distribution with 2 degrees of freedom falls steadily from one half at 0. A dashed vertical line marks the observed statistic, and the area under the curve to its right is shaded.](least-squares-likelihood_files/figure-revealjs/nested-lrt-density-1.png)](least-squares-likelihood_files/figure-revealjs/nested-lrt-density-1.png "Figure 5: Approximate distribution of the likelihood ratio statistic under the null hypothesis, \chi^{2}_{2}. The dashed line marks the statistic of the two glucose models, and the shaded area to its right is the p-value.")
> >
> > Figure 5: Approximate [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) under the [null hypothesis](inference.llms.md#def-null-hypothesis), $\chi^{2}_{2}$. The dashed line marks the [statistic](sufficiency.llms.md#def-statistic) of the two glucose models, and the shaded area to its right is the [p-value](inference.llms.md#def-p-value).

# 5 The likelihood ratio statistic and the partial F-statistic

> **NOTE:**
>
> **Exercise 4 (Likelihood ratio statistic from a partial F-statistic)** Two [nested linear regression models](r-squared-nested-models.llms.md#def-nested-regression-models) have [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [errors](model-validation.llms.md#def-noise), and both use the same $n= 20$ [observations](exploratory-descriptive.llms.md#def-observation). The larger one has $p= 3$ [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) besides the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), and the smaller one has $\operatorname{df}= 2$ fewer. Let $\operatorname{RSS}_0$ and $\operatorname{RSS}_1$ be the [residual sums of squares](correlation-regression.llms.md#def-rss) of the smaller and the larger fit.
>
> Express the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) $\Lambda$ as a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of the [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) $F$.

> **NOTE:**
>
> *Solution 4*. Here $n- p- 1$ is $20 - 3 - 1$, or 16. Solve [the formula for](r-squared-nested-models.llms.md#def-partial-f-test) $F$ for the relative drop in the [residual sum of squares](correlation-regression.llms.md#def-rss):
>
> $$\begin{aligned}
> F
> &= \frac{(\operatorname{RSS}_0 - \operatorname{RSS}_1) / 2}{\operatorname{RSS}_1 / 16}
> && \text{(define)}\\
> &= \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{2} \cdot\frac{16}{\operatorname{RSS}_1}
> && \text{(invert)}\\
> &= \frac{16}{2} \cdot\frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> && \text{(order)}\\
> &= 8 \cdot\frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> && \text{(divide)}\\
> \frac{F}{8}
> &= \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> && \text{(divide)}
> \end{aligned}
> \tag{17}$$
>
> [Equation 13](#eq-nested-lrt) gives $\Lambda$ as $20 {\operatorname{log}\mathopen{}\left\{1 + d\right\}\mathclose{}}$ for a relative drop $d$, and [Equation 17](#eq-lrt-partial-f-exercise-drop) says that $d$ is $F / 8$:
>
> $$\Lambda= 20 {\operatorname{log}\mathopen{}\left\{1 + \frac{F}{8}\right\}\mathclose{}}
> \tag{18}$$

> **NOTE:**
>
> **Theorem 4 (The likelihood ratio statistic of nested Gaussian regressions is a function of the partial F-statistic)** In the setting of [Theorem 3](#thm-nested-lrt), let the [larger model](r-squared-nested-models.llms.md#def-nested-regression-models) have $p$ [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) besides the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), let the smaller one have $\operatorname{df}$ fewer, and let the number of [observations](exploratory-descriptive.llms.md#def-observation) $n$ exceed $p+ 1$. Let $F$ be the [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) of the two models. Then
>
> $$\Lambda= n{\operatorname{log}\mathopen{}\left\{1 + \frac{\operatorname{df}\cdot F}{n- p- 1}\right\}\mathclose{}} \tag{19}$$

> **NOTE:**
>
> *Proof*. Let $m = n- p- 1$. Then
>
> $$\begin{aligned}
> F
> &= \frac{(\operatorname{RSS}_0 - \operatorname{RSS}_1) / \operatorname{df}}{\operatorname{RSS}_1 / m}
> && \text{(define)}\\
> &= \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{df}} \cdot\frac{m}{\operatorname{RSS}_1}
> && \text{(invert)}\\
> &= \frac{m}{\operatorname{df}} \cdot\frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}
> && \text{(reorder)}
> \end{aligned}
> \tag{20}$$
>
> So $\operatorname{df}\cdot F / m$ is $(\operatorname{RSS}_0 - \operatorname{RSS}_1) / \operatorname{RSS}_1$.
>
> [Theorem 3](#thm-nested-lrt) gives $\Lambda$ as a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of that [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio):
>
> $$\begin{aligned}
> \Lambda
> &= n{\operatorname{log}\mathopen{}\left\{1 + \frac{\operatorname{RSS}_0 - \operatorname{RSS}_1}{\operatorname{RSS}_1}\right\}\mathclose{}}\\
> &= n{\operatorname{log}\mathopen{}\left\{1 + \frac{\operatorname{df}\cdot F}{n- p- 1}\right\}\mathclose{}}.
> \end{aligned}
> \tag{21}$$

> **NOTE:**
>
> **Example 6 (The likelihood ratio statistic of age and exercise from its partial F-statistic)**
>
> For the [nested models for fasting glucose](r-squared-nested-models.llms.md#exm-hers-nested-models), [Equation 19](#eq-lrt-partial-f) turns the [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) from [`anova()`](https://rdrr.io/r/stats/anova.html) into the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) of [Example 5](#exm-nested-lrt):
>
> Show code
>
> ``` downlit
> nested_anova <- anova(fit_smaller, fit_larger)
> f_nested <- nested_anova$F[2]
> df_nested <- nested_anova$Df[2]
> residual_df <- df.residual(fit_larger)
> c(
>   partial_f = f_nested,
>   df_times_f = df_nested * f_nested,
>   lr_from_f = n_nested * log(1 + df_nested * f_nested / residual_df),
>   lr_from_rss = lr_stat
> )
> #>   partial_f  df_times_f   lr_from_f lr_from_rss 
> #>     3.65582     7.31164     7.31256     7.31256
> ```
>
> The two values of the likelihood ratio statistic agree, and `df_times_f` is close to them.

> **NOTE:**
>
> **Corollary 3 (For a fixed partial F-statistic, the likelihood ratio statistic approaches** $\operatorname{df}$ times it) In the setting of [Theorem 4](#thm-lrt-partial-f), hold $\operatorname{df}$, $p$, and the [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) $F$ fixed. As the number of [observations](exploratory-descriptive.llms.md#def-observation) $n$ grows, the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) has the [limit](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-sequence-limit)
>
> $$\lim_{n\to \infty} n{\operatorname{log}\mathopen{}\left\{1 + \frac{\operatorname{df}\cdot F}{n- p- 1}\right\}\mathclose{}} = \operatorname{df}\cdot F \tag{22}$$

> **NOTE:**
>
> *Proof*. A [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) is never negative. If $F = 0$, both sides are $0$, since ${\operatorname{log}\mathopen{}\left\{1\right\}\mathclose{}} = 0$.
>
> Suppose instead that $F > 0$, and let $r_{n} = \operatorname{df}\cdot F / (n- p- 1)$ for $n> p+ 1$. This [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) is positive, and it approaches $0$ as the number of [observations](exploratory-descriptive.llms.md#def-observation) grows, since its [numerator](https://morrison-lab.github.io/mds/algebra-sums.html#def-numerator) stays fixed while its [denominator](https://morrison-lab.github.io/mds/algebra-sums.html#def-denominator) grows to infinity.
>
> The [derivative of the logarithm](https://morrison-lab.github.io/mds/calculus-derivatives.html#thm-deriv-log) at $1$ is $1 / 1 = 1$, so the [definition of the derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) gives
>
> $$\lim_{n\to \infty} \frac{{\operatorname{log}\mathopen{}\left\{1 + r_{n}\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{1\right\}\mathclose{}}}{r_{n}} = 1.
> \tag{23}$$
>
> Since ${\operatorname{log}\mathopen{}\left\{1\right\}\mathclose{}} = 0$, this result says that ${\operatorname{log}\mathopen{}\left\{1 + r_{n}\right\}\mathclose{}} / r_{n}$ approaches $1$.
>
> Multiplied by the number of observations, the ratio is
>
> $$\begin{aligned}
> &n\cdot r_{n}\\
> &\quad= n\cdot\frac{\operatorname{df}\cdot F}{n- p- 1}
> && \text{(define)}\\
> &\quad= \operatorname{df}\cdot F \cdot\frac{n}{n- p- 1}
> && \text{(reorder)}\\
> &\quad= \operatorname{df}\cdot F \cdot\frac{1}{1 - (p+ 1) / n}
> && \text{(divide)}
> \end{aligned}
> \tag{24}$$
>
> and $(p+ 1) / n$ approaches $0$, so $n\cdot r_{n}$ approaches $\operatorname{df}\cdot F$. $n{\operatorname{log}\mathopen{}\left\{1 + r_{n}\right\}\mathclose{}}$ is the product of $n\cdot r_{n}$ and ${\operatorname{log}\mathopen{}\left\{1 + r_{n}\right\}\mathclose{}} / r_{n}$, and the [limit](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-sequence-limit) of a product is the product of the limits:
>
> $$\begin{aligned}
> \lim_{n\to \infty} n{\operatorname{log}\mathopen{}\left\{1 + r_{n}\right\}\mathclose{}}
> &= \operatorname{df}\cdot F \cdot 1\\
> &= \operatorname{df}\cdot F.
> \end{aligned}
> \tag{25}$$

> **NOTE:**
>
> **Example 7 (The likelihood ratio statistic for 10 to 200 observations)** Let the [larger model](r-squared-nested-models.llms.md#def-nested-regression-models) have $p= 3$ [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) besides the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), as in [Exercise 4](#exr-lrt-partial-f), and let the smaller one have $\operatorname{df}= 2$ fewer. [Figure 6](#fig-lrt-partial-f-limit) plots [Equation 19](#eq-lrt-partial-f) for $n= 10$, $20$, $50$, and $200$ [observations](exploratory-descriptive.llms.md#def-observation). A [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) of 10 puts the dashed line at 20. There the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) is about 14.7 for a fit to 10 observations and 19.4 for a fit to 200.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > sample_sizes <- c(10, 20, 50, 200)
> > f_grid <- seq(0, 10, by = 0.05)
> > statistic_curves <- tidyr::expand_grid(
> >   n_obs = sample_sizes,
> >   partial_f = f_grid
> > ) |>
> >   dplyr::mutate(
> >     lr_statistic = n_obs * log(1 + 2 * partial_f / (n_obs - 4)),
> >     sample_size = factor(n_obs)
> >   ) |>
> >   labelled::set_variable_labels(
> >     partial_f = "Partial F-statistic",
> >     lr_statistic = "Likelihood ratio statistic",
> >     sample_size = "Observations"
> >   )
> >
> > statistic_curves |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = partial_f,
> >     y = lr_statistic,
> >     color = sample_size
> >   ) +
> >   ggplot2::geom_line(linewidth = 0.8) +
> >   ggplot2::geom_abline(slope = 2, intercept = 0, linetype = "dashed") +
> >   ggplot2::scale_color_viridis_d(end = 0.85)
> > ```
> >
> > [![Four curves that rise from 0 and bend down, one per sample size, beside a dashed straight line of slope 2. Each curve starts above the line, meets it at a partial F-statistic between 4 and 5, and ends below it. The curve for 10 observations bends the most, and the curve for 200 observations nearly lies on the line.](least-squares-likelihood_files/figure-revealjs/lrt-partial-f-limit-1.png)](least-squares-likelihood_files/figure-revealjs/lrt-partial-f-limit-1.png "Figure 6: The likelihood ratio statistic of two nested Gaussian regressions as a function of their partial F-statistic, for p= 3 and \operatorname{df}= 2. The dashed line is \operatorname{df}\cdot F, the limit in Corollary 3.")
> >
> > Figure 6: The [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) of two [nested](r-squared-nested-models.llms.md#def-nested-regression-models) [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) regressions as a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of their [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test), for $p= 3$ and $\operatorname{df}= 2$. The dashed line is $\operatorname{df}\cdot F$, the [limit](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-sequence-limit) in [Corollary 3](#cor-lrt-partial-f-limit).

> **NOTE:**
>
> **Theorem 5 (The distribution of** $\operatorname{df}$ times the partial F-statistic converges to a chi-square distribution) Let two [nested linear regression models](r-squared-nested-models.llms.md#def-nested-regression-models) describe the same $n$ [observations](exploratory-descriptive.llms.md#def-observation). Let the [larger model](r-squared-nested-models.llms.md#def-nested-regression-models) have $p$ [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) besides the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), and let the smaller one have $\operatorname{df}$ fewer, where $\operatorname{df}$ is a [positive integer](https://morrison-lab.github.io/mcs/chapters/sets.html#def-positive-integer). Let the [errors](model-validation.llms.md#def-noise) $\varepsilon_1, \ldots, \varepsilon_{n}$ of the larger model be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $0$ and a common [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$, and let the [null hypothesis](inference.llms.md#def-null-hypothesis) that the smaller model is correct hold. Let $V_1$ have the [chi-square distribution](inference.llms.md#def-chi-square-dist) $\chi^{2}_{\operatorname{df}}$, and hold $\operatorname{df}$ and $p$ fixed as $n$ grows. Then for every positive number $v$, the [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) $F$ of the two models satisfies
>
> $$\lim_{n\to \infty} {\Pr\mathopen{}\left(\operatorname{df}\cdot F \le v\right)\mathclose{}} = {\Pr\mathopen{}\left(V_1 \le v\right)\mathclose{}} \tag{26}$$

> **NOTE:**
>
> *Proof*. Let $V_2$ have the [chi-square distribution](inference.llms.md#def-chi-square-dist) $\chi^{2}_{n- p- 1}$ and be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of $V_1$, and let $R = V_2 / (n- p- 1)$. [Under the null hypothesis, the partial F-statistic has an F-distribution](r-squared-nested-models.llms.md#thm-partial-f-null), which is [the distribution of a ratio of independent scaled chi-square variables](inference.llms.md#thm-f-ratio). So $F$ and $(V_1 / \operatorname{df}) / R$ have the same [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution), and with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one $R$ is positive:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(\operatorname{df}\cdot F \le v\right)\mathclose{}}\\
> &\quad= {\Pr\mathopen{}\left(\operatorname{df}\cdot\frac{V_1 / \operatorname{df}}{R} \le v\right)\mathclose{}}
> && \text{(replace)}\\
> &\quad= {\Pr\mathopen{}\left(\frac{\operatorname{df}}{\operatorname{df}} \cdot\frac{V_1}{R} \le v\right)\mathclose{}}
> && \text{(group)}\\
> &\quad= {\Pr\mathopen{}\left(1 \cdot\frac{V_1}{R} \le v\right)\mathclose{}}
> && \text{(divide)}\\
> &\quad= {\Pr\mathopen{}\left(\frac{V_1}{R} \le v\right)\mathclose{}}
> && \text{(multiply)}\\
> &\quad= {\Pr\mathopen{}\left(V_1 \le vR\right)\mathclose{}}
> && \text{(times $R$)}
> \end{aligned}
> \tag{27}$$
>
> Let $Z_1, Z_2, \ldots$ be independent [standard Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) variables. [The sum of the first](inference.llms.md#thm-chi-square-sum-squares) $n- p- 1$ of their squares has the distribution of $V_2$, so the [average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) of those squares has the distribution of $R$. The squares are [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $1$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $2$, so [the theorem on averages of such variables](https://morrison-lab.github.io/pds/limit-theorems.html#thm-wlln) applies. For every number $\delta > 0$,
>
> $$\lim_{n\to \infty} {\Pr\mathopen{}\left(\mathopen{}\left|R - 1\right|\mathclose{} > \delta\right)\mathclose{}} = 0 \tag{28}$$
>
> Fix a number $\delta$ between $0$ and $1$. If $\mathopen{}\left|R - 1\right|\mathclose{} > \delta$ does not hold, then the product $vR$ lies between $v(1 - \delta)$ and $v(1 + \delta)$, because $v$ is positive. Two facts about [events](https://morrison-lab.github.io/pds/probability-basics.html#def-event) follow:
>
> - If $V_1 \le v(1 - \delta)$, then $V_1 \le vR$ or $\mathopen{}\left|R - 1\right|\mathclose{} > \delta$.
> - If $V_1 \le vR$, then $V_1 \le v(1 + \delta)$ or $\mathopen{}\left|R - 1\right|\mathclose{} > \delta$.
>
> The probability that at least one of two events happens is at most the sum of their probabilities:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(V_1 \le v(1 - \delta)\right)\mathclose{}}\\
> &\quad\le {\Pr\mathopen{}\left(V_1 \le vR\right)\mathclose{}} + {\Pr\mathopen{}\left(\mathopen{}\left|R - 1\right|\mathclose{} > \delta\right)\mathclose{}}\\
> &{\Pr\mathopen{}\left(V_1 \le vR\right)\mathclose{}}\\
> &\quad\le {\Pr\mathopen{}\left(V_1 \le v(1 + \delta)\right)\mathclose{}} + {\Pr\mathopen{}\left(\mathopen{}\left|R - 1\right|\mathclose{} > \delta\right)\mathclose{}}
> \end{aligned}
> \tag{29}$$
>
> By [Equation 27](#eq-partial-f-large-sample-ratio), ${\Pr\mathopen{}\left(V_1 \le vR\right)\mathclose{}}$ is ${\Pr\mathopen{}\left(\operatorname{df}\cdot F \le v\right)\mathclose{}}$. Put that into both lines of [Equation 29](#eq-partial-f-large-sample-events), and subtract ${\Pr\mathopen{}\left(\mathopen{}\left|R - 1\right|\mathclose{} > \delta\right)\mathclose{}}$ from both sides of the first line:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(\operatorname{df}\cdot F \le v\right)\mathclose{}}\\
> &\quad\ge {\Pr\mathopen{}\left(V_1 \le v(1 - \delta)\right)\mathclose{}} - {\Pr\mathopen{}\left(\mathopen{}\left|R - 1\right|\mathclose{} > \delta\right)\mathclose{}}\\
> &{\Pr\mathopen{}\left(\operatorname{df}\cdot F \le v\right)\mathclose{}}\\
> &\quad\le {\Pr\mathopen{}\left(V_1 \le v(1 + \delta)\right)\mathclose{}} + {\Pr\mathopen{}\left(\mathopen{}\left|R - 1\right|\mathclose{} > \delta\right)\mathclose{}}
> \end{aligned}
> \tag{30}$$
>
> Let $\gamma$ be any positive number. The [cumulative distribution function](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-cdf) of $V_1$ is [continuous](https://morrison-lab.github.io/mds/calculus-integration.html#def-continuous), since $V_1$ has a [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf). So for a small enough $\delta$, ${\Pr\mathopen{}\left(V_1 \le v(1 - \delta)\right)\mathclose{}}$ and ${\Pr\mathopen{}\left(V_1 \le v(1 + \delta)\right)\mathclose{}}$ are both within $\gamma / 2$ of ${\Pr\mathopen{}\left(V_1 \le v\right)\mathclose{}}$. With that $\delta$, [Equation 28](#eq-partial-f-large-sample-lln) makes ${\Pr\mathopen{}\left(\mathopen{}\left|R - 1\right|\mathclose{} > \delta\right)\mathclose{}}$ less than $\gamma / 2$ for every large enough $n$. Then [Equation 30](#eq-partial-f-large-sample-bounds) puts ${\Pr\mathopen{}\left(\operatorname{df}\cdot F \le v\right)\mathclose{}}$ within $\gamma$ of ${\Pr\mathopen{}\left(V_1 \le v\right)\mathclose{}}$, which is the [limit](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-sequence-limit) in [Equation 26](#eq-partial-f-large-sample).

> **NOTE:**
>
> **Example 8 (Three p-values for age and exercise in HERS)**
>
> The [nested models for fasting glucose](r-squared-nested-models.llms.md#exm-hers-nested-models) have 2758 [observations](exploratory-descriptive.llms.md#def-observation), so the [F-distribution of the partial F-statistic](r-squared-nested-models.llms.md#thm-partial-f-null) and the [chi-square distribution](inference.llms.md#def-chi-square-dist) of [Theorem 5](#thm-partial-f-large-sample) give nearly the same [p-value](inference.llms.md#def-p-value), and so does the [likelihood ratio test](intro-MLEs.llms.md#def-lrt-stat) of [Example 5](#exm-nested-lrt):
>
> Show code
>
> ``` downlit
> df_times_f <- df_nested * f_nested
> exact_p <- pf(f_nested, df_nested, residual_df, lower.tail = FALSE)
> chisq_p <- pchisq(df_times_f, df_nested, lower.tail = FALSE)
> c(exact_f = exact_p, chisq_f = chisq_p, likelihood_ratio = lr_p_value)
> #>          exact_f          chisq_f likelihood_ratio 
> #>        0.0259658        0.0258403        0.0258284
> ```

> **NOTE:**
>
> *Remark 2* (The partial F-test is exact where the likelihood ratio test is approximate). [Theorem 4](#thm-lrt-partial-f) shows that a larger [partial F-statistic](r-squared-nested-models.llms.md#def-partial-f-test) always comes with a larger [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) for a fixed number of [observations](exploratory-descriptive.llms.md#def-observation) and fixed numbers of [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) in the two models. What separates the [partial F-test](r-squared-nested-models.llms.md#def-partial-f-test) from the [likelihood ratio test](intro-MLEs.llms.md#def-lrt-stat) is the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) that turns each [statistic](sufficiency.llms.md#def-statistic) into a [p-value](inference.llms.md#def-p-value). The partial F-test uses the [exact null distribution](r-squared-nested-models.llms.md#thm-partial-f-null) for [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [errors](model-validation.llms.md#def-noise), whatever the [sample](exploratory-descriptive.llms.md#def-sample) size. The likelihood ratio test uses the $\chi^{2}_{\operatorname{df}}$ distribution of [Wilks’s theorem](intro-MLEs.llms.md#thm-wilks), which [Theorem 5](#thm-partial-f-large-sample) shows is also the large-sample distribution of $\operatorname{df}$ times the partial F-statistic. [Corollary 3](#cor-lrt-partial-f-limit) shows that the two statistics are themselves close in large samples, so their p-values are close there. In small samples the partial F-test is the better choice for [linear regressions](correlation-regression.llms.md#def-linear-regression). The likelihood ratio test also covers models that [least squares](correlation-regression.llms.md#def-ols) does not fit, such as [Poisson models for counts](intro-MLEs.llms.md#exm-wilks-poisson).

# 6 Nonlinear least squares

When the [mean function](model-validation.llms.md#def-mean-function) $\mu(x; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ of the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) is not [linear](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-linear-function) in its [parameters](bayesian-inference.llms.md#def-parameter-space), [least squares](correlation-regression.llms.md#def-ols) has no closed-form [estimate](estimation.llms.md#def-estimate) in general, and we search for the estimate step by step. Each step uses two quantities at the current guess ${\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*$. The first is the [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}$ of [residuals](correlation-regression.llms.md#def-rss), with entries

$$\hat{\varepsilon}_i = y_i - \mu(x_i; {\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*) \tag{31}$$

The second is the [Jacobian matrix](https://morrison-lab.github.io/vcods/vector-calculus-derivative-rules.html#def-jacobian-matrix) $\mathbf{J}$ of the mean function, with one [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) per [observation](exploratory-descriptive.llms.md#def-observation) and one [column](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column) per parameter:

$$\mathbf{J}_{ij} = \left.\frac{\partial \mu(x_i; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})}{\partial \theta_j}\right|_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}= {\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*} \tag{32}$$

> **NOTE:**
>
> **Definition 1 (Gauss-Newton algorithm)**
>
> The **Gauss-Newton algorithm** for [least squares](correlation-regression.llms.md#def-ols) is an [algorithm](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-algorithm) that repeats the update in [Equation 33](#eq-gauss-newton). It computes $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}$ from [Equation 31](#eq-nls-residual) and $\mathbf{J}$ from [Equation 32](#eq-nls-jacobian) again at each new guess [\[1\]](#ref-wikipedia_gauss-newton_algorithm):
>
> $${\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^* \leftarrow {\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^* + {\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}^{-1} {\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}
> \tag{33}$$

> **NOTE:**
>
> **Theorem 6 (The Gauss-Newton step is the Fisher scoring step for Gaussian outcomes)** Let the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) follow the [conditional Gaussian model](correlation-regression.llms.md#def-cond-gaussian) of [Theorem 1](#thm-gaussian-loglik-rss) with a known [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$. Suppose the [mean function](model-validation.llms.md#def-mean-function) has [continuous](https://morrison-lab.github.io/vcods/vector-calculus-hessian.html#def-continuous-on) [second partial derivatives](https://morrison-lab.github.io/vcods/vector-calculus-hessian.html#def-second-partial-derivative) in $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, and ${\mathbf{J}}^{\top} \mathbf{J}$ is [invertible](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#def-matrix-inverse). Then the [Fisher scoring](mle-data-examples.llms.md#def-fisher-scoring) step from ${\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*$ is the [Gauss-Newton step](#def-gauss-newton):
>
> $${\mathopen{}\left({\mathcal{I}\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}} = {\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}^{-1} {\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}
> \tag{34}$$

> **NOTE:**
>
> *Proof*. Let $\mu_i$ [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) $\mu(x_i; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$. [Theorem 1](#thm-gaussian-loglik-rss) gives the [log-likelihood](intro-MLEs.llms.md#def-loglik), and only its term with the [residual sum of squares](correlation-regression.llms.md#def-rss) varies with $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$. The chain rule gives the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of one [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [residual](correlation-regression.llms.md#def-rss):
>
> $$\frac{\partial}{\partial \theta_j} {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}}^{2} = -2 {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} \frac{\partial}{\partial \theta_j} \mu_i
> \tag{35}$$
>
> Entry $j$ of the [score](intro-MLEs.llms.md#def-score) is then
>
> $$\begin{aligned}
> &\frac{\partial}{\partial \theta_j} {\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}\right)\mathclose{}}\\
> &\quad= -\frac{1}{2\sigma^2} \sum_{i=1}^n\frac{\partial}{\partial \theta_j} {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}}^{2}
> && \text{(sum)}\\
> &\quad= \frac{1}{\sigma^2} \sum_{i=1}^n{\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} \frac{\partial}{\partial \theta_j} \mu_i
> && \text{(insert)}
> \end{aligned}
> \tag{36}$$
>
> At ${\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*$, entry $j$ of the score is entry $j$ of ${\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}} / \sigma^2$. The factor $1/\sigma^2$ does not vary with $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, so leave it out until [Equation 39](#eq-nls-information). The product rule gives the derivative in $\theta_k$ of one term of [Equation 36](#eq-nls-score) without that factor:
>
> $$\begin{aligned}
> &\frac{\partial}{\partial \theta_k} \mathopen{}\left[{\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} \frac{\partial}{\partial \theta_j} \mu_i\right]\mathclose{}\\
> &\quad= {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} \frac{\partial}{\partial \theta_k} \frac{\partial}{\partial \theta_j} \mu_i\\
> &\qquad - \mathopen{}\left(\frac{\partial}{\partial \theta_k} \mu_i\right)\mathclose{} \mathopen{}\left(\frac{\partial}{\partial \theta_j} \mu_i\right)\mathclose{}
> \end{aligned}
> \tag{37}$$
>
> For the [expected information](intro-MLEs.llms.md#def-einf), replace each $y_i$ by the [random](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $Y_i$, and take the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) the negative. Since $\mu_i$ is the expectation of $Y_i$, the term with ${\mathopen{}\left(Y_i - \mu_i\right)\mathclose{}}$ has [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $0$, and only the other term is left:
>
> $$\begin{aligned}
> &{\mathbb{E}\mathopen{}\left[-\frac{\partial}{\partial \theta_k} \mathopen{}\left[{\mathopen{}\left(Y_i - \mu_i\right)\mathclose{}} \frac{\partial}{\partial \theta_j} \mu_i\right]\mathclose{}\right]\mathclose{}}\\
> &\quad= \mathopen{}\left(\frac{\partial}{\partial \theta_k} \mu_i\right)\mathclose{} \mathopen{}\left(\frac{\partial}{\partial \theta_j} \mu_i\right)\mathclose{}
> \end{aligned}
> \tag{38}$$
>
> At ${\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*$, this product is $\mathbf{J}_{ik} \mathbf{J}_{ij}$. Its [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) over $i$ is entry $(k, j)$ of ${\mathbf{J}}^{\top} \mathbf{J}$. Putting the factor $1/\sigma^2$ back gives
>
> $${\mathcal{I}\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}} = \frac{1}{\sigma^2} {\mathbf{J}}^{\top} \mathbf{J} \tag{39}$$
>
> The step is then
>
> $$\begin{aligned}
> &{\mathopen{}\left({\mathcal{I}\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}}\\
> &\quad= {\mathopen{}\left(\frac{1}{\sigma^2} {\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}^{-1} \frac{1}{\sigma^2} {\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}
> && \text{(insert)}\\
> &\quad= \sigma^2{\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}^{-1} \frac{1}{\sigma^2} {\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}
> && \text{(invert)}\\
> &\quad= \sigma^2\cdot\frac{1}{\sigma^2} {\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}^{-1} {\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}
> && \text{(reorder)}\\
> &\quad= {\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}^{-1} {\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}
> && \text{(divide)}
> \end{aligned}
> \tag{40}$$

> **NOTE:**
>
> **Example 9 (Gauss-Newton for an enzyme reaction)** R includes [data](model-validation.llms.md#def-data-set) on the [rate](https://morrison-lab.github.io/mds/algebra-sums.html#def-rate) of an enzyme reaction, `Puromycin`, measured at several concentrations of the substrate, the chemical that the enzyme acts on [\[2, Appendix A1.3\]](#ref-bates1988nonlinear). For the 12 runs with enzyme treated with puromycin, we model the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) rate at concentration $x$ with the Michaelis-Menten curve,
>
> $$\mu(x; \theta_1, \theta_2) = \frac{\theta_1 x}{\theta_2 + x}
> \tag{41}$$
>
> The rate levels off at $\theta_1$, and reaches half of $\theta_1$ at concentration $\theta_2$. The curve is not a [linear function](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-linear-function) of $\theta_2$, so [least squares](correlation-regression.llms.md#def-ols) has no closed form here. The two [columns of](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column) $\mathbf{J}$ come from differentiating [Equation 41](#eq-michaelis-menten):
>
> $$\mathbf{J}_{i1} = \frac{x_i}{\theta_2 + x_i}
> \qquad
> \mathbf{J}_{i2} = -\frac{\theta_1 x_i}{{\mathopen{}\left(\theta_2 + x_i\right)\mathclose{}}^{2}}
> \tag{42}$$
>
> The highest rates are near 200, and the rates at concentration 0.06 are about half of that, so we start at ${\widehat{\theta}}^*_1 = 200$ and ${\widehat{\theta}}^*_2 = 0.05$. The [Gauss-Newton step](#def-gauss-newton) is the least squares fit of the [residuals](correlation-regression.llms.md#def-rss) on the columns of $\mathbf{J}$, so [`lm()`](https://rdrr.io/r/stats/lm.html) computes it:
>
> Show code
>
> ``` downlit
> treated <- datasets::Puromycin |>
>   dplyr::filter(state == "treated")
> top_rate <- 200
> half_conc <- 0.05
> puromycin_steps <- dplyr::tibble(step = 0, top_rate, half_conc)
> for (iteration in 1:4) {
>   residual_fit <- treated |>
>     dplyr::mutate(
>       residual = rate - top_rate * conc / (half_conc + conc),
>       slope_1 = conc / (half_conc + conc),
>       slope_2 = -top_rate * conc / (half_conc + conc)^2
>     ) |>
>     lm(formula = residual ~ 0 + slope_1 + slope_2)
>   update <- coef(residual_fit)
>   top_rate <- top_rate + update[["slope_1"]]
>   half_conc <- half_conc + update[["slope_2"]]
>   puromycin_steps <- puromycin_steps |>
>     dplyr::add_row(step = iteration, top_rate, half_conc)
> }
> puromycin_steps |>
>   dplyr::mutate(dplyr::across(c(top_rate, half_conc), \(x) signif(x, 4)))
> ```
>
> The [estimates](estimation.llms.md#def-estimate) settle by the fourth step, and R’s [`nls()`](https://rdrr.io/r/stats/nls.html) uses the same [algorithm](#def-gauss-newton) and agrees:
>
> Show code
>
> ``` downlit
> nls_start <- list(
>   top_rate = 200,
>   half_conc = 0.05
> )
> puromycin_fit <- nls(
>   rate ~ top_rate * conc / (half_conc + conc),
>   data = treated,
>   start = nls_start
> )
> coef(puromycin_fit)
> #>   top_rate  half_conc 
> #> 212.683580   0.064121
> ```
>
> [Figure 7](#fig-gauss-newton-puromycin) shows the curve at the start and after four steps.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > conc_grid <- seq(0, 1.1, by = 0.01)
> > puromycin_curves <- puromycin_steps |>
> >   dplyr::filter(step %in% c(0, 4)) |>
> >   dplyr::mutate(
> >     curve = dplyr::if_else(step == 0, "Start", "After four steps")
> >   ) |>
> >   tidyr::expand_grid(conc = conc_grid) |>
> >   dplyr::mutate(rate = top_rate * conc / (half_conc + conc))
> >
> > treated |>
> >   labelled::set_variable_labels(
> >     conc = "Substrate concentration (parts per million)",
> >     rate = "Reaction rate (counts/min/min)"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = conc,
> >     y = rate
> >   ) +
> >   ggplot2::geom_point() +
> >   ggplot2::geom_line(
> >     data = puromycin_curves,
> >     ggplot2::aes(
> >       color = curve,
> >       linetype = curve
> >     )
> >   ) +
> >   ggplot2::labs(
> >     color = NULL,
> >     linetype = NULL
> >   )
> > ```
> >
> > [![Reaction rate against substrate concentration for 12 runs. The rates climb steeply up to a concentration of about 0.2 and then level off near 200. The curve at the starting values runs just below most of the points at high concentrations, and the curve after four Gauss-Newton steps runs through the middle of them.](least-squares-likelihood_files/figure-revealjs/puromycin-curves-1.png)](least-squares-likelihood_files/figure-revealjs/puromycin-curves-1.png "Figure 7: The Michaelis-Menten curve for the treated enzyme at the starting values and after four Gauss-Newton steps.")
> >
> > Figure 7: The Michaelis-Menten curve for the treated enzyme at the starting values and after four [Gauss-Newton steps](#def-gauss-newton).

> **NOTE:**
>
> **Definition 2 (Levenberg-Marquardt algorithm, damped least squares)** The **Levenberg-Marquardt algorithm** is the [Gauss-Newton algorithm](#def-gauss-newton) with the [diagonal entries](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-diagonal-entry) of ${\mathbf{J}}^{\top} \mathbf{J}$ enlarged by a factor $1 + \lambda$, for a damping constant $\lambda\ge 0$ [\[3\]](#ref-wikipedia_levenberg-marquardt_algorithm):
>
> $${\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^* \leftarrow {\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^* + {\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J} + \lambda{\operatorname{diag}\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}\right)\mathclose{}}^{-1} {\mathbf{J}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\hat{\varepsilon}}}\vphantom{\hat{\varepsilon}}}
> \tag{43}$$
>
> Here ${\operatorname{diag}\mathopen{}\left({\mathbf{J}}^{\top} \mathbf{J}\right)\mathclose{}}$ is the [diagonal matrix](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#def-diagonal-matrix) with the diagonal entries of ${\mathbf{J}}^{\top} \mathbf{J}$.

> **NOTE:**
>
> **Example 10 (Damping repairs a first step from a poor starting value)** Take the enzyme model of [Example 9](#exm-gauss-newton-puromycin) and a poorer starting value, ${\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^* = {(100, 0.3)}^{\top}$. We try one step with each of five damping [constants](https://morrison-lab.github.io/mcs/chapters/functions.html#def-constant) $\lambda$:
>
> Show code
>
> ``` downlit
> poor_start <- c(100, 0.3)
> denominator <- poor_start[2] + treated$conc
> jacobian <- dplyr::tibble(
>   slope_1 = treated$conc / denominator,
>   slope_2 = -poor_start[1] * treated$conc / denominator^2
> ) |>
>   as.matrix()
> residuals <- treated$rate - poor_start[1] * treated$conc / denominator
> information <- crossprod(jacobian)
> diagonal_part <- information * diag(2)
> right_side <- crossprod(jacobian, residuals)
> damping <- c(0, 1, 10, 30, 100)
> damped_steps <- dplyr::tibble(damping) |>
>   dplyr::mutate(
>     step = purrr::map(damping, \(damping) {
>       damped <- information + damping * diagonal_part
>       solve(damped, right_side)
>     }),
>     top_rate = poor_start[1] + purrr::map_dbl(step, 1),
>     half_conc = poor_start[2] + purrr::map_dbl(step, 2)
>   ) |>
>   dplyr::select(!step) |>
>   tidyr::expand_grid(treated) |>
>   dplyr::summarise(
>     rss = sum((rate - top_rate * conc / (half_conc + conc))^2),
>     .by = c(damping, top_rate, half_conc)
>   )
> start_rss <- sum(residuals^2)
> damped_steps |>
>   dplyr::mutate(dplyr::across(top_rate:rss, \(x) signif(x, 4)))
> ```
>
> With no damping, the [Gauss-Newton step](#def-gauss-newton) makes ${\widehat{\theta}}^*_2$ negative, which no concentration can be, and the [residual sum of squares](correlation-regression.llms.md#def-rss) rises from 134,170 to several million. A damping constant of 1 is too small to prevent that failure. Each step with damping 10 or more keeps ${\widehat{\theta}}^*_2$ positive and reduces the residual sum of squares ([Figure 8](#fig-levenberg-marquardt)). In practice $\lambda$ is raised when a step increases the residual sum of squares, and lowered when a step reduces it [\[3\]](#ref-wikipedia_levenberg-marquardt_algorithm).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > damped_curves <- damped_steps |>
> >   dplyr::filter(half_conc > 0) |>
> >   dplyr::mutate(curve = paste("Damping", damping)) |>
> >   dplyr::add_row(
> >     curve = "Start",
> >     top_rate = poor_start[1],
> >     half_conc = poor_start[2]
> >   ) |>
> >   dplyr::mutate(curve = factor(curve, levels = curve)) |>
> >   tidyr::expand_grid(conc = conc_grid) |>
> >   dplyr::mutate(rate = top_rate * conc / (half_conc + conc))
> >
> > treated |>
> >   labelled::set_variable_labels(
> >     conc = "Substrate concentration (parts per million)",
> >     rate = "Reaction rate (counts/min/min)"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = conc,
> >     y = rate
> >   ) +
> >   ggplot2::geom_point() +
> >   ggplot2::geom_line(
> >     data = damped_curves,
> >     ggplot2::aes(
> >       color = curve,
> >       linetype = curve
> >     )
> >   ) +
> >   ggplot2::labs(
> >     color = NULL,
> >     linetype = NULL
> >   )
> > ```
> >
> > [![Reaction rate against substrate concentration for the 12 runs, with four curves. The curve at the poor starting values lies far below the points, reaching only about 80 at the highest concentration. The curves after one step with damping 100, 30 and 10 lie progressively higher and closer to the points, but still below them.](least-squares-likelihood_files/figure-revealjs/puromycin-damped-curves-1.png)](least-squares-likelihood_files/figure-revealjs/puromycin-damped-curves-1.png "Figure 8: The enzyme model’s curve at the poor starting value and after one Levenberg-Marquardt step with each damping constant of 10 or more. Each of those steps moves the curve toward the observations, and less damping moves it farther.")
> >
> > Figure 8: The enzyme model’s curve at the poor starting value and after one [Levenberg-Marquardt step](#def-levenberg-marquardt) with each damping constant of 10 or more. Each of those steps moves the curve toward the [observations](exploratory-descriptive.llms.md#def-observation), and less damping moves it farther.

# Definitions on this page

- [Definition 1 (Gauss-Newton algorithm)](#def-gauss-newton)
- [Definition 2 (Levenberg-Marquardt algorithm, damped least squares)](#def-levenberg-marquardt)

# References

\[1\]

Wikipedia contributors, “Gauss–Newton algorithm — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Gauss-Newton_algorithm>

\[2\]

D. M. Bates and D. G. Watts, *Nonlinear regression analysis and its applications*. Wiley, 1988. doi: [10.1002/9780470316757](https://doi.org/10.1002/9780470316757).

\[3\]

Wikipedia contributors, “Levenberg–Marquardt algorithm — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Levenberg-Marquardt_algorithm>

Back to top
