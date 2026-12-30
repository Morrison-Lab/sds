# Least Squares and Maximum Likelihood

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-29 18:10:56 (PST)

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

> **NOTE:**
>
> *Remark 2* (The partial F-test and the likelihood ratio test agree in large samples). Let the [larger model](r-squared-nested-models.llms.md#def-nested-regression-models) of [Theorem 3](#thm-nested-lrt) have $p$ [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) besides the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), and let the smaller one have $\operatorname{df}$ fewer. For large $n$ under the [null hypothesis](inference.llms.md#def-null-hypothesis) that the smaller model is correct, the relative drop $(\operatorname{RSS}_0 - \operatorname{RSS}_1) / \operatorname{RSS}_1$ is near $0$, where the [logarithm](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) of one plus a small number is close to that number. So by [Equation 13](#eq-nested-lrt), $\Lambda$ is close to $n(\operatorname{RSS}_0 - \operatorname{RSS}_1) / \operatorname{RSS}_1$. The [statistic](sufficiency.llms.md#def-statistic) of the [partial F-test](r-squared-nested-models.llms.md#def-partial-f-test), multiplied by $\operatorname{df}$, is $(n- p- 1) (\operatorname{RSS}_0 - \operatorname{RSS}_1) / \operatorname{RSS}_1$, which is close to the same value when $n$ is much larger than $p$. Under the null hypothesis, both quantities therefore have approximately the $\chi^{2}_{\operatorname{df}}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution). The partial F-test needs no large-sample approximation when the errors are [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), while the [likelihood ratio test](intro-MLEs.llms.md#def-lrt-stat) does.

# References

Back to top
