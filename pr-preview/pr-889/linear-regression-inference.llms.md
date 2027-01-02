# Inference for Linear Regression Coefficients

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-02 02:46:34 (PST)

Show code

``` downlit
# The Python chunks import numpy, pandas, matplotlib, scipy and statsmodels;
# reticulate provisions them.
library(reticulate) # nolint: undesirable_function_linter
py_packages <- c("numpy", "pandas", "matplotlib", "scipy", "statsmodels")
py_require(py_packages)
# A positive number in scientific notation, for display math: 2.4\times10^{2}.
sci <- function(v) { # nolint: function_location_linter
  e <- v |> log10() |> floor()
  m <- signif(v / 10^e, 2)
  carry <- m >= 10
  if (carry) {
    m <- m / 10
    e <- e + 1
  }
  sprintf("%.1f\\times10^{%d}", m, e)
}
```

> **NOTE:**
>
> Each section of this page follows [\[1, Ch. 3\]](#ref-james2023introduction).

# 1 Fitted models on the Auto data

The Auto [data](model-validation.llms.md#def-data-set) describe 392 cars and come from the Auto MPG dataset [\[2\]](#ref-quinlan1993auto). *An Introduction to Statistical Learning* uses these 392 cars [\[1\]](#ref-james2023introduction), [\[3\]](#ref-james2021islr2e). The file [`data/auto.csv`](data/auto.csv) has one [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) per car. The examples on this page use four of its variables:

- `mpg`: fuel economy, in miles per gallon;
- `horsepower`: the engine’s [power](https://en.wikipedia.org/wiki/Horsepower), in horsepower;
- `weight`: the weight of the car, in pounds;
- `origin`: where the car was made, coded 1 for American, 2 for European, and 3 for Japanese.

The other variables are `cylinders`, `displacement`, `acceleration`, `year`, and `name`.

Dataset 1: The Auto [data](model-validation.llms.md#def-data-set)

The examples on this page use four [least squares](correlation-regression.llms.md#def-ols) fits to the [Auto data](#dat-auto), each of a car’s miles per gallon (`mpg`) on some of its [features](model-validation.llms.md#def-feature):

- the one-feature fit, on `horsepower`;
- the two-feature fit, on `horsepower` and `weight`;
- the [quadratic](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-quadratic-cubic) fit, on `horsepower` and its [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square);
- the origin fit, on `weight` and [indicators](https://morrison-lab.github.io/mds/indicator-functions.html#def-indicator-function) for European and Japanese cars.

For more practice, [the Auto lab](https://morrison-lab.github.io/lds/chapters/linear-regression-auto.html#sec-auto-lab) in the Machine Learning notes makes the same fits step by step.

## Python

Show code

``` python
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import statsmodels.api as sm
from scipy import stats

# ISLP's load_data("Auto") reads this same file.
Auto = pd.read_csv("data/auto.csv")
mpg = Auto["mpg"]
y = mpg.to_numpy()
horsepower = Auto["horsepower"].to_numpy(float)
weight = Auto["weight"].to_numpy(float)
n = len(y)
origin = Auto["origin"].to_numpy()
european = (origin == 2).astype(float)
japanese = (origin == 3).astype(float)
place = Auto["origin"].map({1: "American", 2: "European", 3: "Japanese"})
origin_columns = pd.get_dummies(place, drop_first=True, dtype=float)
```

``` python
def fit(columns):
    Phi = np.column_stack([np.ones(n)] + columns)
    beta_hat = np.linalg.lstsq(Phi, y, rcond=None)[0]
    return beta_hat, Phi

def mean_squared_error(beta_hat, Phi):
    return np.mean((Phi @ beta_hat - y) ** 2)

def rmse(beta_hat, Phi):
    return np.sqrt(mean_squared_error(beta_hat, Phi))

def r_squared(beta_hat, Phi):
    sst = np.sum((y - y.mean()) ** 2)
    return 1 - mean_squared_error(beta_hat, Phi) * n / sst

def ols_summary(beta_hat, Phi, y_obs=y):
    """Residual degrees of freedom, the estimated noise variance, and (Phi'Phi)^{-1}."""
    df = len(y_obs) - Phi.shape[1]
    sigma2 = np.sum((y_obs - Phi @ beta_hat) ** 2) / df
    # The pseudoinverse gives (Phi'Phi)^{-1} without forming Phi'Phi,
    # which is badly conditioned for high-degree polynomials
    pinv = np.linalg.pinv(Phi)
    return df, sigma2, pinv @ pinv.T

def coef_ci(beta_hat, Phi):
    """95% interval for each coefficient: the estimate plus or minus a t quantile times its standard error."""
    df, sigma2, PtP_inv = ols_summary(beta_hat, Phi)
    half = stats.t.ppf(0.975, df) * np.sqrt(sigma2 * np.diag(PtP_inv))
    return np.column_stack([beta_hat - half, beta_hat + half])

def contrast_ci(beta_hat, Phi, c):
    """95% interval for the linear combination c'beta of the coefficients."""
    df, sigma2, PtP_inv = ols_summary(beta_hat, Phi)
    half = stats.t.ppf(0.975, df) * np.sqrt(sigma2 * c @ PtP_inv @ c)
    return c @ beta_hat - half, c @ beta_hat + half

def mean_ci(beta_hat, Phi, Phi_new, prediction=False, y_obs=y):
    """95% interval at the rows of Phi_new: for the mean response, or with prediction=True for one new response."""
    df, sigma2, PtP_inv = ols_summary(beta_hat, Phi, y_obs)
    # The variance of the fitted value, plus the noise of one new response for a prediction interval
    variance = sigma2 * (np.sum((Phi_new @ PtP_inv) * Phi_new, axis=1) + prediction)
    half = stats.t.ppf(0.975, df) * np.sqrt(variance)
    fitted_new = Phi_new @ beta_hat
    return fitted_new - half, fitted_new + half

def bootstrap_r2_ci(Phi, B=2000, seed=571):
    """95% percentile interval for R^2 from B resamples of the cars, refitted each time."""
    rng = np.random.default_rng(seed)
    r2 = np.empty(B)
    for b in range(B):
        rows = rng.integers(0, n, n)
        beta_b = np.linalg.lstsq(Phi[rows], y[rows], rcond=None)[0]
        sse = np.sum((y[rows] - Phi[rows] @ beta_b) ** 2)
        r2[b] = 1 - sse / np.sum((y[rows] - y[rows].mean()) ** 2)
    return np.quantile(r2, [0.025, 0.975])
```

Show code

``` python
beta_simple, Phi_simple = fit([horsepower])
beta_multiple, Phi_multiple = fit([horsepower, weight])
beta_quadratic, Phi_quadratic = fit([horsepower, horsepower ** 2])
beta_origin_weight, Phi_origin_weight = fit([weight, european, japanese])
fits = {
    "one-feature": beta_simple,
    "two-feature": beta_multiple,
    "quadratic": beta_quadratic,
    "origin": beta_origin_weight,
}
for name, beta in fits.items():
    print(f"{name}: {np.round(beta, 4)}")
#> one-feature: [39.9359 -0.1578]
#> two-feature: [ 4.56402e+01 -4.73000e-02 -5.80000e-03]
#> quadratic: [ 5.69001e+01 -4.66200e-01  1.20000e-03]
#> origin: [ 4.37322e+01 -7.00000e-03  9.70900e-01  2.32710e+00]
```

## R

Show code

``` downlit
library(tidymodels) # nolint: undesirable_function_linter

auto <- readr::read_csv("data/auto.csv", show_col_types = FALSE)
lm_spec <- linear_reg() |> set_engine("lm")
fit_simple <- lm(mpg ~ horsepower, data = auto)
fit_multiple <- lm(mpg ~ horsepower + weight, data = auto)
fit_quadratic <- lm(mpg ~ horsepower + I(horsepower^2), data = auto)
fit_origin_weight <- lm(mpg ~ weight + factor(origin), data = auto)
fits <- list(
  one_feature = fit_simple,
  two_feature = fit_multiple,
  quadratic = fit_quadratic,
  origin = fit_origin_weight
)
fits |> map(coef)
#> $one_feature
#> (Intercept)  horsepower 
#>   39.935861   -0.157845 
#> 
#> $two_feature
#> (Intercept)  horsepower      weight 
#> 45.64021084 -0.04730286 -0.00579416 
#> 
#> $quadratic
#>     (Intercept)      horsepower I(horsepower^2) 
#>     56.90009970     -0.46618963      0.00123054 
#> 
#> $origin
#>     (Intercept)          weight factor(origin)2 factor(origin)3 
#>     43.73223615     -0.00702708      0.97090559      2.32714990
```

# 2 The residual standard error

> **NOTE:**
>
> **Definition 1 (Residual standard error, standard error of the regression)** Fit a [linear regression model](correlation-regression.llms.md#def-linear-regression) to $n$ [observations](exploratory-descriptive.llms.md#def-observation) by [least squares](correlation-regression.llms.md#def-ols). Let $p^{*}$ be its number of [coefficients](correlation-regression.llms.md#def-linear-regression), counting the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), and suppose that $p^{*}$ is less than $n$. Let $\operatorname{RSS}$ be its [residual sum of squares](correlation-regression.llms.md#def-rss). The **residual standard error** (or **standard error of the regression**) is the [square root](https://morrison-lab.github.io/mds/algebra-basics.html#def-square-root) of the residual sum of squares divided by the number of observations minus the number of coefficients:
>
> $$\hat{\sigma}\stackrel{\text{def}}{=}\sqrt{\frac{\operatorname{RSS}}{n- p^{*}}}.
> \tag{1}$$
>
> Source: [\[1, Sec. 3.2.2\]](#ref-james2023introduction).

> **NOTE:**
>
> **Example 1 (The residual standard error of the horsepower line)** The [one-feature fit](#sec-auto-fits) has two [coefficients](correlation-regression.llms.md#def-linear-regression), so $p^{*}= 2$. Compute its [residual standard error](#def-residual-standard-error) from the [residuals](correlation-regression.llms.md#def-rss):
>
> ## Python
>
> Code: the residual standard error by hand
>
> ``` python
> residuals_simple = y - Phi_simple @ beta_simple
> rss_simple = np.sum(residuals_simple ** 2)
> sigma_simple = np.sqrt(rss_simple / (n - 2))
> print(rss_simple, n - 2, sigma_simple)
> #> 9385.915871932417 390 4.905756919545939
> ```
>
> ## R
>
> Code: the residual standard error by hand and from summary()
>
> ``` downlit
> residuals_simple <- fit_simple$residuals
> squared_residuals <- residuals_simple^2
> rss_simple <- squared_residuals |> sum()
> sigma_simple <- sqrt(rss_simple / fit_simple$df.residual)
> sigma_simple
> #> [1] 4.90576
> summary(fit_simple)$sigma
> #> [1] 4.90576
> ```
>
> The residual standard error is $\hat{\sigma}=$ 4.91 miles per gallon. [Figure 1](#fig-residual-standard-error) draws a dashed line that far above the [least squares](correlation-regression.llms.md#def-ols) line and another that far below it: 68% of the cars lie between them.
>
> Code: draw the line and its residual standard error
>
> ``` downlit
> simple_line <- fit_simple$coefficients
> line_intercept <- simple_line[["(Intercept)"]]
> line_slope <- simple_line[["horsepower"]]
> auto |>
>   labelled::set_variable_labels(
>     horsepower = "Horsepower",
>     mpg = "Miles per gallon"
>   ) |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = horsepower, y = mpg) +
>   ggplot2::geom_point(colour = "grey50", alpha = 0.6) +
>   ggplot2::geom_abline(
>     intercept = line_intercept,
>     slope = line_slope,
>     colour = "firebrick"
>   ) +
>   ggplot2::geom_abline(
>     intercept = line_intercept - sigma_simple,
>     slope = line_slope,
>     colour = "firebrick",
>     linetype = "dashed"
>   ) +
>   ggplot2::geom_abline(
>     intercept = line_intercept + sigma_simple,
>     slope = line_slope,
>     colour = "firebrick",
>     linetype = "dashed"
>   )
> ```
>
> > **NOTE:**
> >
> > [![Scatter plot of miles per gallon against horsepower with a downward solid line. Two dashed lines parallel to it lie about 5 miles per gallon on each side, and most of the points fall between them.](linear-regression-inference_files/figure-html/fig-residual-standard-error-1.png)](linear-regression-inference_files/figure-html/fig-residual-standard-error-1.png "Figure 1: Fuel economy against horsepower for the 392 Auto cars, with the least squares line (solid) and the lines one residual standard error from it on each side (dashed).")
> >
> > Figure 1: Fuel economy against horsepower for the 392 Auto cars, with the least squares line (solid) and the lines one residual standard error from it on each side (dashed).

# 3 Inference for the coefficients

## 3.1 How precise is a coefficient?

> **NOTE:**
>
> **Exercise 1 (How much would the slope change with new data?)** The [one-feature fit](#sec-auto-fits) has a [slope](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-slope) of -0.158 miles per gallon per horsepower to $392$ cars. Suppose we measured $392$ different cars of the same kinds and fitted the same model. Would we get the same slope?

> **NOTE:**
>
> *Solution 1*. No. Each [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) is $y_i = \phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i) \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} + \varepsilon_i$, and the [noise](model-validation.llms.md#def-noise) terms $\varepsilon_i$ differ from one [sample](exploratory-descriptive.llms.md#def-sample) to the next. The estimate $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}= ({\mathbf{D}}^{\top} \mathbf{D})^{-1} {\mathbf{D}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$ is a function of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$, so it is a random variable too.

> **NOTE:**
>
> **Exercise 2 (How much would the slope change with new data? (part 2))** Use the setup of [Exercise 1](#exr-coef-sampling).
>
> What would describe how much the [slope](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-slope) changes from one sample of cars to another?

> **NOTE:**
>
> *Solution 2*. The [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) of $\hat{\beta}_{1}$ over repeated [samples](exploratory-descriptive.llms.md#def-sample) describes how much the [slope](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-slope) changes. A small standard deviation shows that one sample pins the slope down well.

## 3.2 The covariance of the least squares estimate

> **NOTE:**
>
> **Exercise 3 (The mean and covariance of the least squares estimate)** Suppose $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$, where $\mathbf{D}$ is a fixed $n \times p^*$ design matrix with full column rank, ${\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right]\mathclose{}} = \mathbf{0}_{n \times 1}$ and ${\operatorname{Cov}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}} = \sigma^2 \mathbf{I}_n$. Find the mean ${\mathbb{E}\mathopen{}\left[\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right]\mathclose{}}$ and the [covariance matrix](https://morrison-lab.github.io/pds/variance-covariance.html#def-cov-vec-x) ${\operatorname{Cov}\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}$ of the least squares estimate $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}= ({\mathbf{D}}^{\top} \mathbf{D})^{-1} {\mathbf{D}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$.
>
> > **TIP:**
> >
> > First write $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}- \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ as a [matrix](https://morrison-lab.github.io/mds/linear-algebra-matrices.html#def-matrix) times $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$.

> **NOTE:**
>
> *Solution 3*. Let $\mathbf{A} = ({\mathbf{D}}^{\top} \mathbf{D})^{-1} {\mathbf{D}}^{\top}$, a fixed $p^* \times n$ matrix. Substitute the model for $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$:
>
> $$\begin{aligned}
> \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}
> &= \mathbf{A} (\mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}})
> && \text{(substitute } \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\text{)} \\
> &= ({\mathbf{D}}^{\top} \mathbf{D})^{-1} {\mathbf{D}}^{\top} \mathbf{D} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathbf{A} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(distribute)} \\
> &= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathbf{A} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} {\mathbf{D}}^{\top} \mathbf{D} = \mathbf{I}_{p^*} \text{)}
> \end{aligned}
> \tag{2}$$
>
> The mean follows from linearity of expectation:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right]\mathclose{}}
> &= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathbf{A} \, {\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right]\mathclose{}}
> && \text{(linearity; } \mathbf{A} \text{ is fixed)} \\
> &= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}
> && \text{(} {\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right]\mathclose{}} = \mathbf{0} \text{)}
> \end{aligned}
> \tag{3}$$
>
> So $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ is unbiased. For the [covariance](https://morrison-lab.github.io/pds/variance-covariance.html#def-cov), $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}- {\mathbb{E}\mathopen{}\left[\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right]\mathclose{}} = \mathbf{A}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$:
>
> $$\begin{aligned}
> {\operatorname{Cov}\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[(\mathbf{A}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}){\mathopen{}\left(\mathbf{A}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}}^{\top}\right]\mathclose{}}
> && \text{(definition of covariance)} \\
> &= {\mathbb{E}\mathopen{}\left[(\mathbf{A}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}) \, {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}}^{\top} \, {\mathbf{A}}^{\top}\right]\mathclose{}}
> && \text{(the transpose of a product reverses its factors)} \\
> &= {\mathbb{E}\mathopen{}\left[\mathbf{A} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}} {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}}^{\top} {\mathbf{A}}^{\top}\right]\mathclose{}}
> && \text{(matrix multiplication is associative)} \\
> &= \mathbf{A} \, {\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}} {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}}^{\top}\right]\mathclose{}} {\mathbf{A}}^{\top}
> && \text{(linearity; } \mathbf{A} \text{ is fixed)} \\
> &= \mathbf{A} \, {\operatorname{Cov}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}} {\mathbf{A}}^{\top}
> && \text{(} {\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}} {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}}^{\top}\right]\mathclose{}} = {\operatorname{Cov}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}} \text{, since } {\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right]\mathclose{}} = \mathbf{0} \text{)} \\
> &= \mathbf{A} \, (\sigma^2 \mathbf{I}_n) {\mathbf{A}}^{\top}
> && \text{(} {\operatorname{Cov}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}} = \sigma^2 \mathbf{I}_n \text{, by assumption)} \\
> &= \sigma^2 \, \mathbf{A} \mathbf{I}_n {\mathbf{A}}^{\top}
> && \text{(a scalar factor moves to the front)} \\
> &= \sigma^2 \, \mathbf{A} {\mathbf{A}}^{\top}
> && \text{(} \mathbf{A} \mathbf{I}_n = \mathbf{A} \text{)} \\
> &= \sigma^2 ({\mathbf{D}}^{\top} \mathbf{D})^{-1} {\mathbf{D}}^{\top} \mathbf{D} ({\mathbf{D}}^{\top} \mathbf{D})^{-1}
> && \text{(substitute } \mathbf{A} \text{ and } {\mathbf{A}}^{\top} = \mathbf{D}({\mathbf{D}}^{\top} \mathbf{D})^{-1} \text{, as } {\mathbf{D}}^{\top} \mathbf{D} \text{ is symmetric)} \\
> &= \sigma^2 \, \mathbf{I}_{p^*} ({\mathbf{D}}^{\top} \mathbf{D})^{-1}
> && \text{(} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} {\mathbf{D}}^{\top} \mathbf{D} = \mathbf{I}_{p^*} \text{)} \\
> &= \sigma^2 ({\mathbf{D}}^{\top} \mathbf{D})^{-1}
> && \text{(} \mathbf{I}_{p^*} \text{ times a matrix is that matrix)}
> \end{aligned}
> \tag{4}$$

> **NOTE:**
>
> **Theorem 1 (The least squares estimate is unbiased, with covariance the noise variance times** $({\mathbf{D}}^{\top} \mathbf{D})^{-1}$) If $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$ with the [design matrix](correlation-regression.llms.md#def-design-matrix) $\mathbf{D}$ fixed and of [full column rank](https://morrison-lab.github.io/mds/linear-algebra-subspaces.html#def-full-column-rank), ${\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right]\mathclose{}} = \mathbf{0}_{n \times 1}$ and ${\operatorname{Cov}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}} = \sigma^2 \mathbf{I}_n$, then the [least squares](correlation-regression.llms.md#def-ols) [estimate](estimation.llms.md#def-estimate) $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ is [unbiased](estimation.llms.md#def-unbiased), and its [covariance](https://morrison-lab.github.io/pds/variance-covariance.html#def-cov) is the [noise](model-validation.llms.md#def-noise) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ times $({\mathbf{D}}^{\top} \mathbf{D})^{-1}$:
>
> $${\mathbb{E}\mathopen{}\left[\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right]\mathclose{}} = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}},
> \qquad
> {\operatorname{Cov}\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}} = \sigma^2 \underbrace{({\mathbf{D}}^{\top} \mathbf{D})^{-1}}_{p^* \times p^*}.$$
>
> In particular, ${\operatorname{Var}\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}} = \sigma^2 \mathopen{}\left[({\mathbf{D}}^{\top} \mathbf{D})^{-1}\right]\mathclose{}_{jj}$ [\[1, Sec. 3.1.2, for simple regression\]](#ref-james2023introduction).

> **NOTE:**
>
> *Proof*. By [Solution 3](#sol-coef-covariance).

> **NOTE:**
>
> **Example 2 (Checking the slope’s variance by simulation)** Take the [design matrix](correlation-regression.llms.md#def-design-matrix) of the [one-feature fit](#sec-auto-fits) (an intercept and `horsepower` for the $392$ Auto cars), treat its fitted coefficients as the true $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$, and take $\sigma$ to be its [residual standard error](#def-residual-standard-error). Simulate $2000$ new [response vectors](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$ with $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\sim \operatorname{N}(\mathbf{0}, \sigma^2 \mathbf{I}_n)$, refit each one, and compare the standard deviation of the $2000$ slopes with $\sqrt{\sigma^2 [({\mathbf{D}}^{\top} \mathbf{D})^{-1}]_{11}}$ from [Theorem 1](#thm-coef-covariance):
>
> ## Python
>
> ``` python
> PtP_inv = np.linalg.inv(Phi_simple.T @ Phi_simple)
> sd_theory = sigma_simple * np.sqrt(PtP_inv[1, 1])
>
> rng = np.random.default_rng(571)
> n_sims = 2000
> sim_slopes = np.empty(n_sims)
> sim_ses = np.empty(n_sims)
> for sim in range(n_sims):
>     y_sim = Phi_simple @ beta_simple + rng.normal(0, sigma_simple, n)
>     b_sim = PtP_inv @ Phi_simple.T @ y_sim
>     rse_sim = np.sqrt(np.sum((y_sim - Phi_simple @ b_sim) ** 2) / (n - 2))
>     sim_slopes[sim] = b_sim[1]
>     sim_ses[sim] = rse_sim * np.sqrt(PtP_inv[1, 1])
>
> from scipy import stats
>
> # The simulated slopes are exactly Gaussian, so (N - 1) s^2 / sd^2 follows
> # a chi-squared distribution with N - 1 degrees of freedom;
> # inverting that statement gives a 95% interval for the true standard deviation.
> sd_sim = np.std(sim_slopes, ddof=1)
> sd_sim_ci = sd_sim * np.sqrt((n_sims - 1) / stats.chi2.ppf([0.975, 0.025], df=n_sims - 1))
> print(sd_theory, sd_sim, sd_sim_ci)
> #> 0.006445500517685036 0.006482351093736395 [0.00628751 0.00668974]
> ```
>
> ## R
>
> ``` downlit
> design <- model.matrix(fit_simple)
> xtx_inv <- solve(crossprod(design))
> sd_theory <- sigma_simple * sqrt(xtx_inv[2, 2])
>
> set.seed(571)
> sim_fits <- replicate(2000, {
>   y_sim <- fitted(fit_simple) + rnorm(nrow(design), 0, sigma_simple)
>   coef(summary(lm(y_sim ~ design - 1)))[2, c("Estimate", "Std. Error")]
> })
> sd_sim <- sd(sim_fits["Estimate", ])
> n_sims <- ncol(sim_fits)
> # The simulated slopes are exactly Gaussian, so (N - 1) s^2 / sd^2 follows
> # a chi-squared distribution with N - 1 degrees of freedom;
> # inverting that statement gives a 95% interval for the true standard deviation.
> chi_sq <- qchisq(c(0.975, 0.025), df = n_sims - 1)
> sd_sim_ci <- sd_sim * sqrt((n_sims - 1) / chi_sq)
> c(theory = sd_theory, simulated = sd_sim,
>   lower = sd_sim_ci[1], upper = sd_sim_ci[2])
> #>     theory  simulated      lower      upper 
> #> 0.00644550 0.00636736 0.00617598 0.00657108
> ```
>
> The [formula](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) gives 0.00645, and the $2000$ simulated slopes have standard deviation 0.00648, with a $95\%$ confidence interval from 0.00629 to 0.00669. The interval measures only the simulation error of using $2000$ draws, and it uses the exact chi-squared distribution of a Gaussian sample’s variance. The formula’s value lies inside it, so the two agree to within simulation error.
>
> [Figure 2](#fig-slope-sd-running) shows the same comparison as the simulation grows. With few [slopes](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope), their [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) is far from the formula’s value. With more slopes, it settles near that value.
>
> Code: draw the standard deviation of the first slopes
>
> ``` downlit
> first_slopes <- as.vector(py$sim_slopes)
> slope_order <- seq_along(first_slopes)
> running_sd <- tibble::tibble(
>   centered = first_slopes - mean(first_slopes),
>   n_slopes = slope_order
> ) |>
>   dplyr::mutate(
>     sum_squares = cumsum(centered^2),
>     running_mean = dplyr::cummean(centered),
>     squared_spread = sum_squares - n_slopes * running_mean^2,
>     sd_so_far = sqrt(squared_spread / (n_slopes - 1))
>   ) |>
>   dplyr::filter(n_slopes >= 10) |>
>   labelled::set_variable_labels(
>     n_slopes = "Number of simulated slopes",
>     sd_so_far = "Standard deviation of the slopes"
>   )
> running_sd |>
>   ggplot2::ggplot() +
>   ggplot2::aes(
>     x = n_slopes,
>     y = sd_so_far
>   ) +
>   ggplot2::geom_hline(
>     yintercept = py$sd_theory,
>     linetype = "dashed"
>   ) +
>   ggplot2::geom_line()
> ```
>
> > **NOTE:**
> >
> > [![A jagged solid line against the number of simulated slopes, from 10 to 2000. It swings widely at the left, and then stays close to a dashed horizontal line at the value from the formula.](linear-regression-inference_files/figure-html/fig-slope-sd-running-1.png)](linear-regression-inference_files/figure-html/fig-slope-sd-running-1.png "Figure 2: The standard deviation of the first simulated slopes (solid), and the value from the formula (dashed).")
> >
> > Figure 2: The standard deviation of the first simulated slopes (solid), and the value from the formula (dashed).

## 3.3 Standard errors

> **NOTE:**
>
> **Definition 2 (Standard error of a coefficient)**
>
> The **[standard error](estimation.llms.md#def-SE)** of the [least squares](correlation-regression.llms.md#def-ols) [estimate](estimation.llms.md#def-estimate) $\hat{\beta}_{j}$ is its [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) over repeated [samples](exploratory-descriptive.llms.md#def-sample):
>
> $${\operatorname{SE}\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}} \stackrel{\text{def}}{=}{\operatorname{SD}\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}.
> \tag{5}$$

> **NOTE:**
>
> **Example 3 (The standard error is the spread of the simulated slopes)** [Figure 3](#fig-simulated-slopes) shows the $2000$ [slopes](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) that [Example 2](#exm-coef-covariance) simulated. We chose 40 bars because they are narrow enough to show the bell shape and wide enough to hold 50 slopes each on average. The slopes’ [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd), 0.00648, approximates the slope’s [standard error](#def-standard-error).
>
> Show code
>
> ``` downlit
> simulated_slopes <- as.vector(py$sim_slopes)
> true_slope <- fit_simple$coefficients[["horsepower"]]
> slope_marks <- true_slope + c(-1, 1) * sd(simulated_slopes)
> slope_draws <- tibble::tibble(slope = simulated_slopes) |>
>   labelled::set_variable_labels(
>     slope = "Simulated slope (miles per gallon per horsepower)"
>   )
> slope_draws |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = slope) +
>   ggplot2::geom_histogram(bins = 40, fill = "grey75", colour = "white") +
>   ggplot2::geom_vline(xintercept = true_slope) +
>   ggplot2::geom_vline(xintercept = slope_marks, linetype = "dashed") +
>   # The histogram layer computes the counts, so no column holds this label.
>   ggplot2::ylab("Number of slopes") # nolint: hardcoded_label_linter.
> ```
>
> > **NOTE:**
> >
> > [![Histogram of 2000 simulated slopes, bell-shaped and centered on a solid vertical line at the true slope, which is negative. Two dashed vertical lines, one on each side, enclose roughly the middle two thirds of the slopes.](linear-regression-inference_files/figure-html/fig-simulated-slopes-1.png)](linear-regression-inference_files/figure-html/fig-simulated-slopes-1.png "Figure 3: The 2000 simulated slopes. The solid line marks the true slope, and the dashed lines mark one standard deviation of the slopes on each side of it.")
> >
> > Figure 3: The 2000 simulated slopes. The solid line marks the true slope, and the dashed lines mark one standard deviation of the slopes on each side of it.

> **NOTE:**
>
> **Corollary 1 (The standard error of a coefficient is the noise level times a function of the design matrix)** Under the assumptions of [Theorem 1](#thm-coef-covariance), the [standard error](#def-standard-error) of $\hat{\beta}_{j}$ is
>
> $${\operatorname{SE}\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}} = \sigma\sqrt{\mathopen{}\left[({\mathbf{D}}^{\top} \mathbf{D})^{-1}\right]\mathclose{}_{jj}}.
> \tag{6}$$

> **NOTE:**
>
> *Proof*. By [Theorem 1](#thm-coef-covariance), the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of $\hat{\beta}_{j}$ is $\sigma^2\mathopen{}\left[({\mathbf{D}}^{\top} \mathbf{D})^{-1}\right]\mathclose{}_{jj}$. Its [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) is the [square root](https://morrison-lab.github.io/mds/algebra-basics.html#def-square-root) of that variance.

> **NOTE:**
>
> **Example 4 (Standard errors when** $\sigma$ is known)
>
> In the simulation of [Example 2](#exm-coef-covariance), the [noise](model-validation.llms.md#def-noise) level $\sigma$ is known, so we can compute the [standard errors](#def-standard-error) of [Corollary 1](#cor-coef-standard-error) exactly:
>
> ## Python
>
> ``` python
> se_known_sigma = sigma_simple * np.sqrt(np.diag(PtP_inv))
> print(se_known_sigma)
> #> [0.71749866 0.0064455 ]
> ```
>
> ## R
>
> ``` downlit
> se_known_sigma <- sigma_simple * sqrt(diag(xtx_inv))
> se_known_sigma
> #> (Intercept)  horsepower 
> #>   0.7174987   0.0064455
> ```
>
> The slope’s standard error is 0.00645. It is one fixed number for the whole simulation, and it matches the spread of the $2000$ simulated slopes, whose standard deviation is 0.00648.

> **NOTE:**
>
> **Definition 3 (Estimated standard error)** Let $\hat{\sigma}$ be the [residual standard error](#def-residual-standard-error) of a [linear regression model](correlation-regression.llms.md#def-linear-regression) [fitted](model-validation.llms.md#def-fitted-model) by [least squares](correlation-regression.llms.md#def-ols). The **estimated standard error** of $\hat{\beta}_{j}$ puts $\hat{\sigma}$ in place of the unknown [noise](model-validation.llms.md#def-noise) level $\sigma$ of [Corollary 1](#cor-coef-standard-error):
>
> $${\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}} \stackrel{\text{def}}{=}\hat{\sigma}\sqrt{\mathopen{}\left[({\mathbf{D}}^{\top} \mathbf{D})^{-1}\right]\mathclose{}_{jj}}.
> \tag{7}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_standard_error).

> **NOTE:**
>
> **Example 5 (The slope’s estimated standard error for the Auto data)**
>
> For the [one-feature fit](#sec-auto-fits), compute ${\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{1}\right)\mathclose{}}$ from [Definition 3](#def-estimated-standard-error), and compare it with the standard error in the table from R’s parameters package:
>
> ## Python
>
> ``` python
> se_simple = sigma_simple * np.sqrt(np.diag(PtP_inv))
> print(se_simple)
> #> [0.71749866 0.0064455 ]
> ```
>
> ## R
>
> ``` downlit
> se_by_hand <- sigma_simple * sqrt(diag(xtx_inv))
> se_by_hand
> #> (Intercept)  horsepower 
> #>   0.7174987   0.0064455
> parameters::parameters(fit_simple) |>
>   parameters::print_md(digits = 4)
> ```
>
> | Parameter   | Coefficient |   SE   |       95% CI       |  t(390)  |    p    |
> |:------------|:-----------:|:------:|:------------------:|:--------:|:-------:|
> | (Intercept) |   39.9359   | 0.7175 | (38.5252, 41.3465) | 55.6598  | \< .001 |
> | horsepower  |   -0.1578   | 0.0064 | (-0.1705, -0.1452) | -24.4891 | \< .001 |
>
> The residual standard error is $\hat\sigma =$ 4.91, and ${\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{1}\right)\mathclose{}} =$ 0.00645, the same value as the standard error column of the parameters table. It also equals the standard error of [Example 4](#exm-standard-error), because that simulation set $\sigma$ to this same $\hat\sigma$. The slope $\hat{\beta}_{1} =$ -0.158 is about 24 standard errors away from $0$.
>
> Unlike the standard error, the estimate changes from one data set to the next. Across the $2000$ simulated data sets of [Example 2](#exm-coef-covariance), ${\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{1}\right)\mathclose{}}$ ranges from 0.0057 to 0.00727, around the standard error 0.00645 of [Example 4](#exm-standard-error).

> **NOTE:**
>
> *Remark 1* (Software calls the estimate the standard error). Software output, and most books, call the [estimated standard error](#def-estimated-standard-error) ${\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$ “the [standard error](#def-standard-error)” too [\[1, Sec. 3.1.2, p. 75\]](#ref-james2023introduction).

## 3.4 The expected value of the squared residual standard error

> **NOTE:**
>
> **Exercise 4 (The residuals as a function of the noise)** Under the assumptions of [Theorem 1](#thm-coef-covariance), let $\mathbf{H}= {\mathbf{H}}_{\mathbf{D}}$ be the [hat matrix](correlation-regression.llms.md#def-hat-matrix) of the [design matrix](correlation-regression.llms.md#def-design-matrix), and let $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}= {\mathopen{}\left({\mathbf{D}}^{\top} \mathbf{D}\right)\mathclose{}}^{-1}{\mathbf{D}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$ be the [least squares](correlation-regression.llms.md#def-ols) [estimate](estimation.llms.md#def-estimate).
>
> Express the [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) of [residuals](correlation-regression.llms.md#def-rss) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}- \mathbf{D}\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ in terms of $\mathbf{H}$ and $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$ alone.

> **NOTE:**
>
> **Lemma 1 (The residuals are the noise minus its projection onto the column space of the design matrix)** Under the assumptions of [Theorem 1](#thm-coef-covariance), let $\mathbf{H}= {\mathbf{H}}_{\mathbf{D}}$ be the [hat matrix](correlation-regression.llms.md#def-hat-matrix) of the [design matrix](correlation-regression.llms.md#def-design-matrix), and let $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}= {\mathopen{}\left({\mathbf{D}}^{\top} \mathbf{D}\right)\mathclose{}}^{-1}{\mathbf{D}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$ be the [least squares](correlation-regression.llms.md#def-ols) [estimate](estimation.llms.md#def-estimate). Then
>
> $$\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}- \mathbf{D}\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}= \mathopen{}\left(\mathbf{I}_n- \mathbf{H}\right)\mathclose{} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}.
> \tag{8}$$

> **NOTE:**
>
> *Proof*. This solves [Exercise 4](#exr-residuals-from-noise). The [product](https://morrison-lab.github.io/lads/linear-algebra-matrix-multiplication.html#def-matrix-mult) $\mathbf{H}\mathbf{D}$ is $\mathbf{D}$:
>
> $$\begin{aligned}
> \mathbf{H}\mathbf{D}
> &= \mathbf{D}{\mathopen{}\left({\mathbf{D}}^{\top} \mathbf{D}\right)\mathclose{}}^{-1} {\mathbf{D}}^{\top} \mathbf{D}
> && \text{(definition of } \mathbf{H}\text{)} \\
> &= \mathbf{D}\mathbf{I}_{p^{*}}
> && \text{(a matrix times its inverse)} \\
> &= \mathbf{D}.
> && \text{(multiply by the identity matrix)}
> \end{aligned}
> \tag{9}$$
>
> Therefore
>
> $$\begin{aligned}
> \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}- \mathbf{D}\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}
> &= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}- \mathbf{D}{\mathopen{}\left({\mathbf{D}}^{\top} \mathbf{D}\right)\mathclose{}}^{-1} {\mathbf{D}}^{\top} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}
> && \text{(definition of } \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\text{)} \\
> &= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}- \mathbf{H}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}
> && \text{(definition of } \mathbf{H}\text{)} \\
> &= \mathopen{}\left(\mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{} - \mathbf{H}\mathopen{}\left(\mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}
> && \text{(substitute } \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\text{)} \\
> &= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}- \mathbf{H}\mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}- \mathbf{H}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(distribute)} \\
> &= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}- \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}- \mathbf{H}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(} \mathbf{H}\mathbf{D}= \mathbf{D}\text{)} \\
> &= \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}- \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}+ \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}- \mathbf{H}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(reorder the terms)} \\
> &= \mathopen{}\left(\mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}- \mathbf{D}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\right)\mathclose{} + {\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}} - \mathbf{H}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}}
> && \text{(group the terms)} \\
> &= \mathbf{0}_{n\times 1} + {\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}} - \mathbf{H}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}}
> && \text{(a vector minus itself is } \mathbf{0} \text{)} \\
> &= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}- \mathbf{H}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(adding } \mathbf{0} \text{ changes nothing)} \\
> &= \mathopen{}\left(\mathbf{I}_n- \mathbf{H}\right)\mathclose{} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}.
> && \text{(factor out } \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\text{)}
> \end{aligned}
> \tag{10}$$

> **NOTE:**
>
> **Exercise 5 (The trace of the hat matrix)** Let $\mathbf{H}= {\mathbf{H}}_{\mathbf{D}}$ be the [hat matrix](correlation-regression.llms.md#def-hat-matrix) of an $n\times p^{*}$ [design matrix](correlation-regression.llms.md#def-design-matrix) $\mathbf{D}$ with [full column rank](https://morrison-lab.github.io/lads/linear-algebra-subspaces.html#def-full-column-rank).
>
> Find its [trace](https://morrison-lab.github.io/lads/linear-algebra-trace.html#def-trace) ${\operatorname{tr}\mathopen{}\left(\mathbf{H}\right)\mathclose{}}$.

> **NOTE:**
>
> **Lemma 2 (The trace of the hat matrix is the number of coefficients)** Let $\mathbf{H}= {\mathbf{H}}_{\mathbf{D}}$ be the [hat matrix](correlation-regression.llms.md#def-hat-matrix) of an $n\times p^{*}$ [design matrix](correlation-regression.llms.md#def-design-matrix) $\mathbf{D}$ with [full column rank](https://morrison-lab.github.io/lads/linear-algebra-subspaces.html#def-full-column-rank). Then its [trace](https://morrison-lab.github.io/lads/linear-algebra-trace.html#def-trace) is
>
> $${\operatorname{tr}\mathopen{}\left(\mathbf{H}\right)\mathclose{}} = p^{*}.
> \tag{11}$$

> **NOTE:**
>
> *Proof*. This solves [Exercise 5](#exr-trace-hat-matrix).
>
> $$\begin{aligned}
> {\operatorname{tr}\mathopen{}\left(\mathbf{H}\right)\mathclose{}}
> &= {\operatorname{tr}\mathopen{}\left(\mathbf{D}{\mathopen{}\left({\mathbf{D}}^{\top} \mathbf{D}\right)\mathclose{}}^{-1} {\mathbf{D}}^{\top}\right)\mathclose{}}
> && \text{(definition of } \mathbf{H}\text{)} \\
> &= {\operatorname{tr}\mathopen{}\left({\mathopen{}\left({\mathbf{D}}^{\top} \mathbf{D}\right)\mathclose{}}^{-1} {\mathbf{D}}^{\top} \mathbf{D}\right)\mathclose{}}
> && \text{(move } \mathbf{D}\text{ to the end)} \\
> &= {\operatorname{tr}\mathopen{}\left(\mathbf{I}_{p^{*}}\right)\mathclose{}}
> && \text{(a matrix times its inverse)} \\
> &= p^{*}
> && \text{(add } p^{*}\text{ ones)}
> \end{aligned}
> \tag{12}$$
>
> The second step uses the fact that [the trace of a product does not change when its two factors trade places](https://morrison-lab.github.io/lads/linear-algebra-trace.html#thm-trace-cyclic).

> **NOTE:**
>
> **Example 6 (The trace of the hat matrix of the horsepower line)**
>
> The [one-feature fit](#sec-auto-fits) has two [coefficients](correlation-regression.llms.md#def-linear-regression), so by [Lemma 2](#lem-trace-hat-matrix) its [hat matrix](correlation-regression.llms.md#def-hat-matrix) has [trace](https://morrison-lab.github.io/lads/linear-algebra-trace.html#def-trace) $2$. Compute the entries on the hat matrix’s [main diagonal](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-main-diagonal) and add them. In R, [`hatvalues()`](https://rdrr.io/r/stats/influence.measures.html) returns those entries:
>
> ## Python
>
> Code: the trace of the hat matrix
>
> ``` python
> hat_simple = Phi_simple @ PtP_inv @ Phi_simple.T
> print(np.trace(hat_simple))
> #> 2.000000000000001
> ```
>
> ## R
>
> Code: the trace of the hat matrix
>
> ``` downlit
> fit_simple |> hatvalues() |> sum()
> #> [1] 2
> ```

> **NOTE:**
>
> **Theorem 2 (The squared residual standard error is an unbiased estimator of the noise variance)** Under the assumptions of [Theorem 1](#thm-coef-covariance), suppose also that $n> p^{*}$. Then the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) $\hat{\sigma}^2$ of the [residual standard error](#def-residual-standard-error) $\hat{\sigma}$ is [unbiased](estimation.llms.md#def-unbiased) for the [noise](model-validation.llms.md#def-noise) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$:
>
> $${\mathbb{E}\mathopen{}\left[\hat{\sigma}^2\right]\mathclose{}} = \sigma^2.
> \tag{13}$$

> **NOTE:**
>
> *Proof*. Let $\mathbf{H}= {\mathbf{H}}_{\mathbf{D}}$ be the [hat matrix](correlation-regression.llms.md#def-hat-matrix), and let $\mathbf{M} = \mathbf{I}_n- \mathbf{H}$, with entries $M_{ij}$. Let $H_{ii}$ be the $i$th [diagonal entry](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-diagonal-entry) of $\mathbf{H}$. Since $\mathbf{H}$ is an [orthogonal projection matrix](correlation-regression.llms.md#thm-hat-matrix), [so is its complement](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#thm-projection-complement) $\mathbf{M}$: it has ${\mathbf{M}}^{\top} = \mathbf{M}$ and $\mathbf{M}\mathbf{M} = \mathbf{M}$.
>
> By [Lemma 1](#lem-residuals-from-noise), the [residuals](correlation-regression.llms.md#def-rss) are $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}- \mathbf{D}\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}= \mathbf{M}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$, so the [residual sum of squares](correlation-regression.llms.md#def-rss) is
>
> $$\begin{aligned}
> \operatorname{RSS}
> &= {\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}- \mathbf{D}\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}^{\top}{\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}} - \mathbf{D}\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}
> && \text{(sum of the squared residuals)} \\
> &= {\mathopen{}\left(\mathbf{M}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}}^{\top}\mathopen{}\left(\mathbf{M}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}
> && \text{(the residuals are } \mathbf{M}\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\text{)} \\
> &= {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}}^{\top} {\mathbf{M}}^{\top} \mathbf{M} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(transpose of a product)} \\
> &= {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}}^{\top} \mathbf{M}\mathbf{M} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(} \mathbf{M} \text{ is symmetric)} \\
> &= {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}}^{\top} \mathbf{M} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}
> && \text{(} \mathbf{M}\mathbf{M} = \mathbf{M} \text{)} \\
> &= \sum_{i=1}^n\sum_{j=1}^nM_{ij} \varepsilon_i \varepsilon_j.
> && \text{(write out the matrix products)}
> \end{aligned}
> \tag{14}$$
>
> Since ${\mathbb{E}\mathopen{}\left[\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right]\mathclose{}} = \mathbf{0}_{n\times 1}$ and ${\operatorname{Cov}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\right)\mathclose{}} = \sigma^2\mathbf{I}_n$, ${\mathbb{E}\mathopen{}\left[\varepsilon_i \varepsilon_j\right]\mathclose{}}$ is $\sigma^2$ when $i = j$ and $0$ when $i \neq j$. By [Lemma 2](#lem-trace-hat-matrix), the trace of $\mathbf{H}$ is $p^{*}$. So
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\operatorname{RSS}\right]\mathclose{}}
> &= \sum_{i=1}^n\sum_{j=1}^nM_{ij} {\mathbb{E}\mathopen{}\left[\varepsilon_i \varepsilon_j\right]\mathclose{}}
> && \text{(linearity of expectation)} \\
> &= \sum_{i=1}^nM_{ii} {\mathbb{E}\mathopen{}\left[\varepsilon_i \varepsilon_i\right]\mathclose{}}
> && \text{(the terms with } i \neq j \text{ are zero)} \\
> &= \sum_{i=1}^nM_{ii} \sigma^2
> && \text{(} {\mathbb{E}\mathopen{}\left[\varepsilon_i \varepsilon_i\right]\mathclose{}} = \sigma^2\text{)} \\
> &= \sigma^2\sum_{i=1}^nM_{ii}
> && \text{(factor out } \sigma^2\text{)} \\
> &= \sigma^2\sum_{i=1}^n{\mathopen{}\left(1 - H_{ii}\right)\mathclose{}}
> && \text{(diagonal entries of } \mathbf{I}_n- \mathbf{H}\text{)} \\
> &= \sigma^2{\mathopen{}\left(\sum_{i=1}^n1 - \sum_{i=1}^nH_{ii}\right)\mathclose{}}
> && \text{(split the sum)} \\
> &= \sigma^2{\mathopen{}\left(n - \sum_{i=1}^nH_{ii}\right)\mathclose{}}
> && \text{(add } n\text{ ones)} \\
> &= \sigma^2{\mathopen{}\left(n - {\operatorname{tr}\mathopen{}\left(\mathbf{H}\right)\mathclose{}}\right)\mathclose{}}
> && \text{(definition of the trace)} \\
> &= \sigma^2{\mathopen{}\left(n - p^{*}\right)\mathclose{}}.
> && \text{(} {\operatorname{tr}\mathopen{}\left(\mathbf{H}\right)\mathclose{}} = p^{*}\text{)}
> \end{aligned}
> \tag{15}$$
>
> Finally,
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\hat{\sigma}^2\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[\frac{\operatorname{RSS}}{n- p^{*}}\right]\mathclose{}}
> && \text{(definition of } \hat{\sigma}\text{)} \\
> &= \frac{{\mathbb{E}\mathopen{}\left[\operatorname{RSS}\right]\mathclose{}}}{n- p^{*}}
> && \text{(linearity of expectation)} \\
> &= \frac{\sigma^2{\mathopen{}\left(n - p^{*}\right)\mathclose{}}}{n- p^{*}}
> && \text{(substitute } {\mathbb{E}\mathopen{}\left[\operatorname{RSS}\right]\mathclose{}} \text{)} \\
> &= \sigma^2\cdot\frac{n- p^{*}}{n- p^{*}}
> && \text{(group the factors)} \\
> &= \sigma^2\cdot 1
> && \text{(a nonzero number divided by itself is } 1 \text{)} \\
> &= \sigma^2.
> && \text{(multiplying by } 1 \text{ changes nothing)}
> \end{aligned}
> \tag{16}$$

> **NOTE:**
>
> **Example 7 (Dividing by** $n$ instead gives an estimate that is too small on average) Dividing by $n$ instead of $n- p^{*}$ matters most when $n$ is small, so take every 33rd car of the [Auto data](#dat-auto), which leaves $n= 12$. Keep the model of [Example 2](#exm-coef-covariance), whose [noise](model-validation.llms.md#def-noise) level $\sigma$ is known. Simulate $2000$ noise [vectors](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector), find the [residuals](correlation-regression.llms.md#def-rss) that each gives by [Lemma 1](#lem-residuals-from-noise), and divide the [residual sum of squares](correlation-regression.llms.md#def-rss) by $n- p^{*}$ and by $n$:
>
> Code: simulate the two estimates of the noise variance
>
> ``` downlit
> set.seed(708)
> n_small <- 12
> n_draws <- 2000
> small_rows <- seq(from = 1, by = 33, length.out = n_small)
> small_design <- design[small_rows, ] # nolint: base_subset_linter.
> small_xtx_inv <- small_design |> crossprod() |> solve()
> small_hat <- small_design %*% small_xtx_inv %*% t(small_design)
> residual_maker <- diag(n_small) - small_hat
> all_noise <- rnorm(n_small * n_draws, mean = 0, sd = sigma_simple)
> noise_vectors <- matrix(all_noise, nrow = n_small)
> simulated_residuals <- residual_maker %*% noise_vectors
> rss_draws <- colSums(simulated_residuals^2)
> variance_draws <- tibble::tibble(
>   `RSS / (n - p*)` = rss_draws / (n_small - 2),
>   `RSS / n` = rss_draws / n_small
> ) |>
>   tidyr::pivot_longer(
>     cols = dplyr::everything(),
>     names_to = "estimator",
>     values_to = "estimate"
>   )
> average_estimates <- variance_draws |>
>   dplyr::summarise(estimate = mean(estimate), .by = estimator)
> average_estimates
> ```
>
> The true noise [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) is $\sigma^2=$ 24.1. The $2000$ values of $\operatorname{RSS}/ (n- p^{*})$ average 23.9, as [Theorem 2](#thm-residual-variance-unbiased) leads us to expect. The values of $\operatorname{RSS}/ n$ average only 19.9, near $\frac{n- p^{*}}{n} \sigma^2=$ 20.1.
>
> [Figure 4](#fig-residual-variance-unbiased) shows both sets of values. We chose bars 2 units wide because the two [averages](exploratory-descriptive.llms.md#def-sample-mean) are only about 4 units apart, and much wider bars would not show that the two sets of values are centered in different places. Much narrower ones would hold too few of the $2000$ values to show a smooth shape. The bar edges are multiples of 2, counted from 0, the smallest value that either [estimate](estimation.llms.md#def-estimate) can take.
>
> Code: draw the two sets of simulated estimates
>
> ``` downlit
> variance_draws |>
>   labelled::set_variable_labels(
>     estimate = "Estimated noise variance (squared miles per gallon)"
>   ) |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = estimate) +
>   ggplot2::geom_histogram(
>     binwidth = 2,
>     boundary = 0,
>     fill = "grey75",
>     colour = "white"
>   ) +
>   ggplot2::geom_vline(xintercept = sigma_simple^2) +
>   ggplot2::geom_vline(
>     ggplot2::aes(xintercept = estimate),
>     data = average_estimates,
>     linetype = "dashed"
>   ) +
>   ggplot2::facet_wrap(ggplot2::vars(estimator), ncol = 1) +
>   # The histogram layer computes the counts, so no column holds this label.
>   ggplot2::ylab("Number of simulations") # nolint: hardcoded_label_linter.
> ```
>
> > **NOTE:**
> >
> > [![Two stacked right-skewed histograms on one horizontal axis. For the residual sum of squares divided by n minus p star, the dashed average line lies on the solid true-variance line near 24. For the sum divided by n, the dashed line lies to the left of the solid line, near 20.](linear-regression-inference_files/figure-html/fig-residual-variance-unbiased-1.png)](linear-regression-inference_files/figure-html/fig-residual-variance-unbiased-1.png "Figure 4: The 2000 simulated values of each estimate of the noise variance. The solid line marks the true noise variance, and the dashed line marks the average of the simulated values.")
> >
> > Figure 4: The 2000 simulated values of each estimate of the noise variance. The solid line marks the true noise variance, and the dashed line marks the average of the simulated values.

## 3.5 The $t$ distribution of a coefficient

> **NOTE:**
>
> **Theorem 3 (The standardized coefficient has a** $t$ distribution) Under the assumptions of [Theorem 1](#thm-coef-covariance), suppose also that the [noise](model-validation.llms.md#def-noise) is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}\sim \operatorname{N}(\mathbf{0}, \sigma^2\mathbf{I}_{n})$. Then for each coefficient,
>
> $$T_j = \frac{\hat{\beta}_{j} - \beta_{j}}{{\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}} \sim t_{n- p^{*}},
> \tag{17}$$
>
> the $t$ distribution with $n- p^{*}$ degrees of freedom [\[1, Sec. 3.1.2, p. 77\]](#ref-james2023introduction).

> **NOTE:**
>
> **Example 8 (Checking the** $t$ distribution by simulation) For each of the $2000$ simulated samples of [Example 2](#exm-coef-covariance), compute $T_1 = (\hat{\beta}_{1} - \beta_{1}) / {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{1}\right)\mathclose{}}$. By [Theorem 3](#thm-coef-t-distribution), about $5\%$ of them should land outside $\pm t_{n-2}(0.975)$, the $97.5$th percentile of $t_{n-2}$:
>
> ## Python
>
> ``` python
> from scipy import stats
>
> t_sim = (sim_slopes - beta_simple[1]) / sim_ses
> t_crit = stats.t.ppf(0.975, df=n - 2)
> n_outside = int(np.sum(np.abs(t_sim) > t_crit))
> # An exact (Clopper-Pearson) 95% interval for the proportion outside.
> outside_ci = stats.binomtest(n_outside, len(t_sim)).proportion_ci(
>     confidence_level=0.95, method="exact")
> outside_lo, outside_hi = outside_ci.low, outside_ci.high
> print(t_crit, n_outside / len(t_sim), outside_lo, outside_hi)
> #> 1.9660653313011052 0.0495 0.04041037792654773 0.05993731615842642
> ```
>
> ## R
>
> ``` downlit
> t_sim <- (sim_fits["Estimate", ] - coef(fit_simple)[["horsepower"]]) /
>   sim_fits["Std. Error", ]
> t_crit <- qt(0.975, df = fit_simple$df.residual)
> n_outside <- sum(abs(t_sim) > t_crit)
> # binom.test gives an exact (Clopper-Pearson) 95% interval
> # for the proportion outside.
> outside_ci <- binom.test(n_outside, length(t_sim))$conf.int
> c(t_crit = t_crit, outside = n_outside / length(t_sim),
>   lower = outside_ci[1], upper = outside_ci[2])
> #>    t_crit   outside     lower     upper 
> #> 1.9660653 0.0440000 0.0354362 0.0539305
> ```
>
> With $n - 2 =$ 390 degrees of freedom, $t_{n-2}(0.975) =$ 1.966, and 5.0% of the simulated $T_1$ values land outside $\pm$ 1.966, with an exact $95\%$ confidence interval for that proportion from 4.0% to 6.0%. The interval covers the nominal $5\%$, and it measures only the simulation error of $2000$ draws.

> **NOTE:**
>
> *Remark 2* (These notes do not prove the $t$ distribution of a coefficient). A proof of [Theorem 3](#thm-coef-t-distribution) needs the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of $\hat{\sigma}^2$ and its [independence](https://morrison-lab.github.io/pds/independence.html#def-indpt) from $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$, which these notes do not cover. James et al. [\[1, Sec. 3.1.2\]](#ref-james2023introduction) states the result for simple linear regression, and [the rme notes](https://morrison-lab.github.io/rme/chapters/Linear-models-overview.html#wald-tests-and-confidence-intervals) state it for multiple regression.

## 3.6 Confidence intervals

> **NOTE:**
>
> **Exercise 6 (An interval that catches the true coefficient)** Use [Theorem 3](#thm-coef-t-distribution) to find an interval, computed from the data, that contains the true $\beta_{j}$ with probability $0.95$.

> **NOTE:**
>
> *Solution 4*. Let ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ be the $0.975$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the $t$ distribution with $n- p^{*}$ degrees of freedom. By [Theorem 3](#thm-coef-t-distribution), $T_j$ has that distribution, whose [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) takes equal values at $-u$ and $u$, so $T_j$ is below $-{\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.025$ and above ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ with probability $0.025$:
>
> $$\begin{aligned}
> 0.95
> &= {\mathbb{P}\mathopen{}\left(T_j \in \mathopen{}\left[-{\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}, {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}\right]\mathclose{}\right)\mathclose{}}
> && \text{(} 0.025 \text{ lies on each side)} \\
> &= {\mathbb{P}\mathopen{}\left(\frac{\hat{\beta}_{j} - \beta_{j}}{{\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}} \in \mathopen{}\left[-{\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}, {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}\right]\mathclose{}\right)\mathclose{}}
> && \text{(definition of } T_j \text{)} \\
> &= {\mathbb{P}\mathopen{}\left(\hat{\beta}_{j} - \beta_{j} \in \mathopen{}\left[-{\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}, {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}\right]\mathclose{}\right)\mathclose{}}
> && \text{(multiply by } {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}} > 0 \text{)} \\
> &= {\mathbb{P}\mathopen{}\left(\beta_{j} \in \mathopen{}\left[\hat{\beta}_{j} - {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}, \hat{\beta}_{j} + {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}\right]\mathclose{}\right)\mathclose{}}
> && \text{(rearrange for } \beta_{j} \text{)}
> \end{aligned}
> \tag{18}$$
>
> So the [interval](inference.llms.md#def-confidence-interval) $\hat{\beta}_{j} \pm {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$ contains $\beta_{j}$ with probability $0.95$. The interval is random, and $\beta_{j}$ is fixed.

> **NOTE:**
>
> **Theorem 4 (The coefficient interval has probability** $0.95$ of containing the coefficient) Let ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ be the $0.975$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the $t$ distribution with $n- p^{*}$ degrees of freedom. Under the assumptions of [Theorem 3](#thm-coef-t-distribution),
>
> $${\mathbb{P}\mathopen{}\left(\beta_{j} \in \mathopen{}\left[\hat{\beta}_{j} - {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}, \hat{\beta}_{j} + {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}\right]\mathclose{}\right)\mathclose{}} = 0.95.
> \tag{19}$$
>
> The interval is random, and $\beta_{j}$ is fixed.

> **NOTE:**
>
> *Proof*. By [Theorem 3](#thm-coef-t-distribution), $T_j = (\hat{\beta}_{j} - \beta_{j}) / {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$ has the $t$ distribution with $n- p^{*}$ degrees of freedom. Because ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ is its $0.975$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function), $T_j > {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ has [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.025$. The [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $T_j$ takes equal values at $-u$ and $u$ for every $u$, so $T_j < -{\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ also has probability $0.025$, and $T_j \in \mathopen{}\left[-{\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}, {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}\right]\mathclose{}$ has probability $0.95$. Because ${\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}} > 0$, $T_j \in \mathopen{}\left[-{\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}, {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}\right]\mathclose{}$ exactly when $\hat{\beta}_{j} - \beta_{j}$ is within ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$ of $0$, which is exactly when $\beta_{j}$ is between $\hat{\beta}_{j} - {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$ and $\hat{\beta}_{j} + {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$.

> **NOTE:**
>
> **Example 9 (Coverage of the coefficient interval in simulation)** Simulate $5000$ [data sets](model-validation.llms.md#def-data-set) of $30$ [observations](exploratory-descriptive.llms.md#def-observation) from the model $y = 1 + 2x + \varepsilon$. Draw each $x$ uniformly between $0$ and $1$, and draw each [noise](model-validation.llms.md#def-noise) term $\varepsilon$ from ${\operatorname{N}\mathopen{}\left(0, 1\right)\mathclose{}}$. For each of them, compute the [confidence interval](inference.llms.md#def-confidence-interval) of [Theorem 4](#thm-coef-ci-coverage) for the [slope](correlation-regression.llms.md#def-slr-slope) and check whether it contains the true slope, $2$:
>
> Show code
>
> ``` downlit
> n_datasets <- 5000
> n_points <- 30
> n_draws <- n_datasets * n_points
> t_quantile <- qt(0.975, df = n_points - 2)
> # with_seed() restores the random seed afterwards,
> # so this example does not change later random output.
> coverage_draws <- tidyr::expand_grid(
>   dataset = 1:n_datasets,
>   point = 1:n_points
> ) |>
>   dplyr::mutate(x = runif(n_draws), y = 1 + 2 * x + rnorm(n_draws)) |>
>   withr::with_seed(seed = 571)
> # Fit every line at once, from the sums of squares and products.
> coverage_intervals <- coverage_draws |>
>   dplyr::mutate(
>     .by = dataset,
>     x_centered = x - mean(x),
>     y_centered = y - mean(y)
>   ) |>
>   dplyr::summarize(
>     .by = dataset,
>     s_xx = sum(x_centered^2),
>     s_xy = sum(x_centered * y_centered),
>     s_yy = sum(y_centered^2)
>   ) |>
>   dplyr::mutate(
>     slope = s_xy / s_xx,
>     rss = s_yy - slope * s_xy,
>     se = sqrt(rss / (n_points - 2) / s_xx),
>     lower = slope - t_quantile * se,
>     upper = slope + t_quantile * se,
>     covers = lower <= 2 & upper >= 2
>   )
> ci_covered <- coverage_intervals$covers
> mean(ci_covered)
> #> [1] 0.9544
> ```
>
> The [intervals](inference.llms.md#def-confidence-interval) contain the true slope in 95.4% of the simulations, close to $95\%$. [Figure 5](#fig-coef-ci-coverage) draws the first $100$ of them.
>
> Show code
>
> ``` downlit
> coverage_first <- coverage_intervals |>
>   dplyr::filter(dataset <= 100) |>
>   dplyr::mutate(covers = dplyr::if_else(covers, "yes", "no")) |>
>   labelled::set_variable_labels(
>     dataset = "Simulated data set",
>     slope = "Slope",
>     covers = "Contains the true slope"
>   )
> cover_colours <- c(no = "#D55E00", yes = "#0072B2")
> cover_widths <- c(no = 1.2, yes = 0.4)
> coverage_first |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = slope, y = dataset, colour = covers) +
>   ggplot2::geom_vline(xintercept = 2) +
>   ggplot2::geom_linerange(
>     ggplot2::aes(xmin = lower, xmax = upper, linewidth = covers)
>   ) +
>   ggplot2::geom_point(size = 0.6) +
>   ggplot2::scale_colour_manual(values = cover_colours) +
>   ggplot2::scale_linewidth_manual(values = cover_widths) +
>   ggplot2::theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![One hundred horizontal intervals, stacked by data set, around a vertical line at the true slope of 2. Most intervals cross the line. The few that miss it are drawn thicker, in a second color.](linear-regression-inference_files/figure-html/fig-coef-ci-coverage-1.png)](linear-regression-inference_files/figure-html/fig-coef-ci-coverage-1.png "Figure 5: The 95% intervals for the slope from the first 100 simulated data sets. The vertical line marks the true slope, 2.")
> >
> > Figure 5: The 95% intervals for the slope from the first 100 simulated data sets. The vertical line marks the true slope, 2.

> **NOTE:**
>
> **Definition 4 (Confidence interval for a coefficient)** Let ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ be the $0.975$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the $t$ distribution with $n- p^{*}$ degrees of freedom. The $95\%$ **[confidence interval](inference.llms.md#def-confidence-interval) for the [coefficient](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient)** $\beta_{j}$ is
>
> $$I_j \stackrel{\text{def}}{=}\mathopen{}\left[\hat{\beta}_{j} - {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}, \hat{\beta}_{j} + {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}\right]\mathclose{}.
> \tag{20}$$
>
> Source: [\[1, Sec. 3.1.2, p. 75\]](#ref-james2023introduction).

> **NOTE:**
>
> **Example 10 (A confidence interval for the horsepower slope)** Compute the $95\%$ [confidence interval](inference.llms.md#def-confidence-interval) for the [slope](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-slope) of the [one-feature fit](#sec-auto-fits) from [Definition 4](#def-coef-ci), and compare it with the 95% confidence interval columns of the table from R’s parameters package:
>
> ## Python
>
> ``` python
> ci_slope = beta_simple[1] + np.array([-1, 1]) * t_crit * se_simple[1]
> print(ci_slope)
> #> [-0.17051701 -0.14517246]
> ```
>
> ## R
>
> ``` downlit
> coef(fit_simple)[["horsepower"]] + c(-1, 1) * t_crit * se_by_hand[[2]]
> #> [1] -0.170517 -0.145172
> parameters::parameters(fit_simple) |>
>   parameters::print_md(digits = 4, ci_digits = 4)
> ```
>
> | Parameter   | Coefficient |   SE   |       95% CI       |  t(390)  |    p    |
> |:------------|:-----------:|:------:|:------------------:|:--------:|:-------:|
> | (Intercept) |   39.9359   | 0.7175 | (38.5252, 41.3465) | 55.6598  | \< .001 |
> | horsepower  |   -0.1578   | 0.0064 | (-0.1705, -0.1452) | -24.4891 | \< .001 |
>
> The [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) runs from -0.171 to -0.145 miles per gallon per horsepower. Every value in the interval is negative, so the interval excludes a slope of zero.
>
> [Figure 6](#fig-coef-ci-lines) draws the [fitted](model-validation.llms.md#def-fitted-model) [line](https://morrison-lab.github.io/lads/linear-algebra-affine-maps.html#def-hyperplane), and the lines whose [slopes](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) are the two ends of the interval. All three go through the [point](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-real-coordinate-space) of the mean horsepower and the mean fuel economy, because the [least squares](correlation-regression.llms.md#def-ols) line with any given slope does. Every line in the shaded region falls from left to right.
>
> Code: draw the lines at the two ends of the interval
>
> ``` downlit
> slope_ends <- as.vector(py$ci_slope)
> center_horsepower <- mean(auto$horsepower)
> center_mpg <- mean(auto$mpg)
> fitted_slope <- coef(fit_simple)[["horsepower"]]
> slope_lines <- auto |>
>   dplyr::distinct(horsepower) |>
>   dplyr::mutate(
>     from_center = horsepower - center_horsepower,
>     fitted_line = center_mpg + fitted_slope * from_center,
>     steep_line = center_mpg + slope_ends[1] * from_center,
>     flat_line = center_mpg + slope_ends[2] * from_center
>   )
> auto |>
>   labelled::set_variable_labels(
>     horsepower = "Horsepower",
>     mpg = "Miles per gallon"
>   ) |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = horsepower) +
>   ggplot2::geom_point(
>     mapping = ggplot2::aes(y = mpg),
>     colour = "grey50",
>     alpha = 0.4
>   ) +
>   ggplot2::geom_ribbon(
>     mapping = ggplot2::aes(
>       ymin = pmin(steep_line, flat_line),
>       ymax = pmax(steep_line, flat_line)
>     ),
>     data = slope_lines,
>     fill = "firebrick",
>     alpha = 0.3
>   ) +
>   ggplot2::geom_line(
>     mapping = ggplot2::aes(y = steep_line),
>     data = slope_lines,
>     linetype = "dashed"
>   ) +
>   ggplot2::geom_line(
>     mapping = ggplot2::aes(y = flat_line),
>     data = slope_lines,
>     linetype = "dashed"
>   ) +
>   ggplot2::geom_line(
>     mapping = ggplot2::aes(y = fitted_line),
>     data = slope_lines,
>     colour = "firebrick"
>   )
> ```
>
> > **NOTE:**
> >
> > [![Scatter plot of miles per gallon against horsepower with a solid fitted line that falls from left to right. Two dashed lines cross it at the middle of the cars, one a little steeper and one a little flatter, and the narrow region between them is shaded.](linear-regression-inference_files/figure-html/fig-coef-ci-lines-1.png)](linear-regression-inference_files/figure-html/fig-coef-ci-lines-1.png "Figure 6: The cars, the fitted line (solid), and the lines with the slopes at the two ends of the 95% confidence interval (dashed).")
> >
> > Figure 6: The cars, the fitted line (solid), and the lines with the slopes at the two ends of the 95% confidence interval (dashed).

> **NOTE:**
>
> *Remark 3* (With many observations, the interval is about two standard errors on each side). For large $n$, the [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ in [Definition 4](#def-coef-ci) is close to $1.96$, so James et al. [\[1, Sec. 3.1.2, p. 75\]](#ref-james2023introduction) uses this [confidence interval](#def-coef-ci): $\hat{\beta}_{j} \pm 2 \, {\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$.

## 3.7 Testing whether a coefficient is zero

> **NOTE:**
>
> **Definition 5 (The** $t$-test for a coefficient) The $t$-test of the [null hypothesis](inference.llms.md#def-null-hypothesis) $H_0: \beta_{j} = 0$ against the [alternative](inference.llms.md#def-alternative-hypothesis) $H_A: \beta_{j} \neq 0$ has the [test statistic](inference.llms.md#def-test-statistic) $\mathopen{}\left|t_j\right|\mathclose{}$, where the $t$-statistic $t_j$ is the [estimated coefficient](correlation-regression.llms.md#def-ols) $\hat{\beta}_{j}$ divided by its [estimated standard error](#def-estimated-standard-error) ${\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}$:
>
> $$t_j \stackrel{\text{def}}{=}\frac{\hat{\beta}_{j}}{{\mathop{\widehat{\operatorname{se}}}\nolimits\mathopen{}\left(\hat{\beta}_{j}\right)\mathclose{}}}.
> \tag{21}$$
>
> The $t$-test rejects $H_0$ at [significance level](inference.llms.md#def-significance-level) $\alpha$ if its $p$-value is at most $\alpha$.
>
> Source: [\[1, Sec. 3.1.2, p. 77\]](#ref-james2023introduction).

> **NOTE:**
>
> **Example 11 (The** $t$-statistic of the horsepower slope)
>
> In the [one-feature fit](#sec-auto-fits), the [slope](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) is -0.158 and its [estimated standard error](#def-estimated-standard-error) is 0.00645, so its $t$-statistic is $t_1 =$ -24.5.

> **NOTE:**
>
> *Remark 4* (The null hypothesis is about a feature given the others). Under $H_0: \beta_{j} = 0$, [feature](model-validation.llms.md#def-feature) $j$ adds nothing to the [model](correlation-regression.llms.md#def-linear-regression) that already contains the other features. The $t$-statistic therefore depends on which other features the model has.

> **NOTE:**
>
> **Theorem 5 (The** $p$-value of the $t$-test is twice a tail probability of the $t$ distribution) Under the assumptions of [Theorem 3](#thm-coef-t-distribution), let $T$ have the $t$ distribution with $n- p^{*}$ degrees of freedom. With the size $\mathopen{}\left|t_j\right|\mathclose{}$ of the $t$-statistic as the [test statistic](inference.llms.md#def-test-statistic) for $H_0: \beta_{j} = 0$, the $p$-value is
>
> $${\mathbb{P}\mathopen{}\left(\mathopen{}\left|T\right|\mathclose{} \ge \mathopen{}\left|t_j\right|\mathclose{}\right)\mathclose{}} = 2 \, {\mathbb{P}\mathopen{}\left(T \ge \mathopen{}\left|t_j\right|\mathclose{}\right)\mathclose{}}
> \tag{22}$$
>
> Source: [\[1, Sec. 3.1.2, p. 77\]](#ref-james2023introduction).

> **NOTE:**
>
> *Proof*. Under $H_0$, $\beta_{j} = 0$, so the $t$-statistic is the standardized [coefficient](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) of [Theorem 3](#thm-coef-t-distribution) and has the same [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) as $T$. The $p$-value is therefore the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that $\mathopen{}\left|T\right|\mathclose{}$ is at least $\mathopen{}\left|t_j\right|\mathclose{}$. The [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $T$ takes equal values at $-u$ and $u$ for every $u$, so the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) $T \le -\mathopen{}\left|t_j\right|\mathclose{}$ is as likely as the event $T \ge \mathopen{}\left|t_j\right|\mathclose{}$. Their [union](https://morrison-lab.github.io/mcs/chapters/set-operations.html#def-union) is the event $\mathopen{}\left|T\right|\mathclose{} \ge \mathopen{}\left|t_j\right|\mathclose{}$. They overlap at most in the single value $0$, which has probability $0$. Their probabilities therefore add to $2 \, {\mathbb{P}\mathopen{}\left(T \ge \mathopen{}\left|t_j\right|\mathclose{}\right)\mathclose{}}$.

> **NOTE:**
>
> **Example 12 (Does horsepower matter once weight is in the model?)**
>
> For the [two-feature fit](#sec-auto-fits), compute the $t$-statistic for `horsepower` and its $p$-value from [Theorem 5](#thm-coef-t-test-p-value), and compare them with the table from R’s parameters package:
>
> ## Python
>
> ``` python
> p_star = Phi_multiple.shape[1]
> rse_multiple = np.sqrt(
>     np.sum((y - Phi_multiple @ beta_multiple) ** 2) / (n - p_star)
> )
> se_multiple = rse_multiple * np.sqrt(
>     np.diag(np.linalg.inv(Phi_multiple.T @ Phi_multiple))
> )
> t_multiple = beta_multiple / se_multiple
> p_multiple = 2 * stats.t.sf(np.abs(t_multiple), df=n - p_star)
> print(t_multiple)
> #> [ 57.5396503   -4.26725251 -11.53463263]
> print(p_multiple)
> #> [2.31711323e-192 2.48848204e-005 1.12436236e-026]
> ```
>
> ## R
>
> ``` downlit
> parameters::parameters(fit_multiple) |>
>   parameters::print_md(digits = 4)
> ```
>
> | Parameter   | Coefficient |   SE   |       95% CI       |  t(389)  |    p    |
> |:------------|:-----------:|:------:|:------------------:|:--------:|:-------:|
> | (Intercept) |   45.6402   | 0.7932 | (44.0807, 47.1997) | 57.5397  | \< .001 |
> | horsepower  |   -0.0473   | 0.0111 | (-0.0691, -0.0255) | -4.2673  | \< .001 |
> | weight      |   -0.0058   | 0.0005 | (-0.0068, -0.0048) | -11.5346 | \< .001 |
>
> For `horsepower`, $t =$ -4.27 with $n- p^{*}=$ 389 degrees of freedom, so $p = 2.5\times10^{-5}$. Even with `weight` held fixed, the data are unlikely under $H_0: \beta_{\text{hp}} = 0$. The $t$-statistic for `horsepower` is much smaller in size than in the one-feature fit, where it was -24.5, because `horsepower` and `weight` carry much of the same information.

# 4 Tests of several coefficients

## 4.1 Is any feature useful?

> **NOTE:**
>
> **Exercise 7 (Why not just check each** $t$-test?) Suppose a model has $p= 100$ [features](model-validation.llms.md#def-feature), and none of them is related to the [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome), so $\beta_{j} = 0$ for every $j \in \{1, \ldots, 100\}$. We run the $t$-test of [Theorem 5](#thm-coef-t-test-p-value) on each [coefficient](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) at level $0.05$.
>
> About how many of the $100$ $p$-values will fall below $0.05$?

> **NOTE:**
>
> *Solution 5*. Under $H_0: \beta_{j} = 0$, each $p$-value falls below $0.05$ with probability $0.05$. So we expect about $100 \times 0.05 = 5$ of them to fall below $0.05$ by chance, even though no feature is related to the response.

> **NOTE:**
>
> **Exercise 8 (Why not just check each** $t$-test? (part 2)) Continue from [Exercise 7](#exr-many-t-tests).
>
> What does the number of small $p$-values say about using the separate $t$-tests to decide whether any [feature](model-validation.llms.md#def-feature) is related to the [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome)?

> **NOTE:**
>
> *Solution 6*. If we declared a relationship whenever any one $p$-value was small, we would almost always find one. We need a single test of all the [coefficients](correlation-regression.llms.md#def-linear-regression) together, whose chance of a false alarm is $0.05$ no matter how many [features](model-validation.llms.md#def-feature) there are [\[1, Sec. 3.2.2, p. 86\]](#ref-james2023introduction).

> **NOTE:**
>
> **Definition 6 (The** $F$-test that any feature is useful) Fit a [linear regression model](correlation-regression.llms.md#def-linear-regression) with an [intercept term](correlation-regression.llms.md#def-slr-intercept) and $p$ [features](model-validation.llms.md#def-feature) to $n$ [observations](exploratory-descriptive.llms.md#def-observation) by [least squares](correlation-regression.llms.md#def-ols). Let $\operatorname{TSS}$ be its [total sum of squares](r-squared-nested-models.llms.md#def-tss), and let $\operatorname{RSS}$ be its [residual sum of squares](correlation-regression.llms.md#def-rss). The $F$-test of the [null hypothesis](inference.llms.md#def-null-hypothesis) $H_0$ that $\beta_{j} = 0$ for every $j \in \{1, \ldots, p\}$ against the [alternative](inference.llms.md#def-alternative-hypothesis) $H_A$ that at least one $\beta_{j} \neq 0$ has the [test statistic](inference.llms.md#def-test-statistic)
>
> $$F \stackrel{\text{def}}{=}\frac{(\operatorname{TSS}- \operatorname{RSS}) / p}{\operatorname{RSS}/ (n- p- 1)}
> \tag{23}$$
>
> called the $F$-statistic. The $F$-test rejects $H_0$ at [significance level](inference.llms.md#def-significance-level) $\alpha$ if its $p$-value is at most $\alpha$.
>
> Source: [\[1, Sec. 3.2.2, p. 84\]](#ref-james2023introduction).

> **NOTE:**
>
> **Example 13 (The** $F$-statistic for horsepower and weight)
>
> For the [two-feature fit](#sec-auto-fits), compute $F$ from [Definition 6](#def-f-statistic), and compare it with the $F$-statistic that [`broom::glance()`](https://generics.r-lib.org/reference/glance.html) reports in R:
>
> ## Python
>
> Show code
>
> ``` python
> tss = np.sum((y - y.mean()) ** 2)
> rss_multiple = np.sum((y - Phi_multiple @ beta_multiple) ** 2)
> p_features = 2
> f_multiple = ((tss - rss_multiple) / p_features) / (
>     rss_multiple / (n - p_features - 1)
> )
> print(f_multiple)
> #> 467.91015349994683
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> broom::glance(fit_multiple) |>
>   dplyr::select(statistic, p.value, df, df.residual)
> ```
>
> Both give $F =$ 467.9, far above $1$.

> **NOTE:**
>
> *Remark 5* (The $F$-statistic compares two estimates of the noise variance). Work under the assumptions of [Theorem 1](#thm-coef-covariance). The $F$-statistic divides the drop in the [residual sum of squares](correlation-regression.llms.md#def-rss) per [feature](model-validation.llms.md#def-feature) by $\hat{\sigma}^2$, the squared [residual standard error](#def-residual-standard-error). By [Theorem 2](#thm-residual-variance-unbiased), the [expected value](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of $\hat{\sigma}^2$ is $\sigma^2$. If no feature is useful, the expected value of the drop per feature is $\sigma^2$ too, so the top and the bottom of $F$ have the same expected value. If some feature is useful, the expected value of the drop per feature is larger than $\sigma^2$, so $F$ tends to be larger than it would be with no useful feature [\[1, Sec. 3.2.2, p. 84\]](#ref-james2023introduction).

> **NOTE:**
>
> **Theorem 6 (The** $F$-statistic has an $F$ distribution if no feature is useful) Under the assumptions of [Theorem 3](#thm-coef-t-distribution), if $\beta_{j} = 0$ for every $j \in \{1, \ldots, p\}$, then the $F$-statistic has the $F$ distribution with $p$ and $n- p- 1$ degrees of freedom:
>
> $$F \sim F_{p, \, n- p- 1}
> \tag{24}$$
>
> The $p$-value of an observed $F$ is ${\mathbb{P}\mathopen{}\left(F^* \ge F\right)\mathclose{}}$, where $F^*$ is a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with that distribution.
>
> Source: [\[1, Sec. 3.2.2, p. 85\]](#ref-james2023introduction), which states the result without a proof.

> **NOTE:**
>
> **Example 14 (The** $F$-test for horsepower and weight) Work under the assumptions of [Theorem 3](#thm-coef-t-distribution), suppose that neither `horsepower` nor `weight` is related to `mpg`, and take the $F$-statistic of [Example 13](#exm-f-statistic) as the [test statistic](inference.llms.md#def-test-statistic). Its $p$-value is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $F^*$ with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of [Theorem 6](#thm-f-statistic-distribution) is at least as large:
>
> ## Python
>
> Show code
>
> ``` python
> p_f_multiple = stats.f.sf(f_multiple, p_features, n - p_features - 1)
> print(p_f_multiple)
> #> 3.059606299669705e-104
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> pf(py$f_multiple, df1 = 2, df2 = nrow(auto) - 3, lower.tail = FALSE)
> #> [1] 3.05961e-104
> ```
>
> $F =$ 467.9 on $2$ and 389 degrees of freedom, and its $p$-value is $3.1\times10^{-104}$, so a [statistic](sufficiency.llms.md#def-statistic) this large would almost never happen if neither [feature](model-validation.llms.md#def-feature) were related to `mpg`. We conclude that at least one of them is. In [Figure 7](#fig-f-test-density), the value of $F$ would sit far off the right edge.
>
> Show code
>
> ``` downlit
> f_df2 <- nrow(auto) - 3
> f_cutoff <- qf(0.95, df1 = 2, df2 = f_df2)
> f_grid <- seq(0, 6, length.out = 301)
> f_heights <- df(f_grid, df1 = 2, df2 = f_df2)
> f_density <- tibble::tibble(f = f_grid, density = f_heights) |>
>   labelled::set_variable_labels(
>     f = "F-statistic when no feature is useful",
>     density = "Density"
>   )
> f_tail <- f_density |> dplyr::filter(f >= f_cutoff)
> f_density |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = f, y = density) +
>   ggplot2::geom_area(data = f_tail, fill = "#D55E00", alpha = 0.5) +
>   ggplot2::geom_line() +
>   ggplot2::geom_vline(xintercept = f_cutoff, linetype = "dashed")
> ```
>
> > **NOTE:**
> >
> > [![A density curve that starts at 1 where F is 0 and falls steadily toward 0 by F equal to 6. The tail to the right of a dashed vertical line is shaded.](linear-regression-inference_files/figure-html/fig-f-test-density-1.png)](linear-regression-inference_files/figure-html/fig-f-test-density-1.png "Figure 7: The density of the F distribution that the F-statistic has when no feature is useful. The shaded tail, to the right of the dashed line, has probability 0.05.")
> >
> > Figure 7: The density of the F distribution that the F-statistic has when no feature is useful. The shaded tail, to the right of the dashed line, has probability 0.05.

## 4.2 Testing a group of features

The next example, [Example 15](#exm-partial-f-test), uses the [partial](r-squared-nested-models.llms.md#def-partial-f-test) $F$-test to ask whether $q$ [features](model-validation.llms.md#def-feature), taken together, add anything to a [linear regression model](correlation-regression.llms.md#def-linear-regression) that already contains the other $p- q$.

> **NOTE:**
>
> **Example 15 (Does origin matter once weight is known?)**
>
> The [origin fit](#sec-auto-fits) fits `mpg` on `weight` and the two origin indicators. Test whether the two indicators together add anything to `weight` alone, so $q = 2$ and $p = 3$:
>
> ## Python
>
> ``` python
> beta_weight, Phi_weight = fit([weight])
> rss_0 = np.sum((y - Phi_weight @ beta_weight) ** 2)
> rss_1 = np.sum((y - Phi_origin_weight @ beta_origin_weight) ** 2)
> f_origin = ((rss_0 - rss_1) / 2) / (rss_1 / (n - 3 - 1))
> print(f_origin, stats.f.sf(f_origin, 2, n - 3 - 1))
> #> 6.126802214577667 0.002400578748351605
> ```
>
> ## R
>
> ``` downlit
> fit_weight <- lm(mpg ~ weight, data = auto)
> anova(fit_weight, fit_origin_weight) |>
>   parameters::parameters() |>
>   parameters::print_md(footer = "")
> ```
>
> | Parameter | RSS | Sum_Squares | df | df (error) | Mean_Square | F | p |
> |:---|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
> | Model 1: mpg ~ weight | 7321.23 |  |  | 390 |  |  |  |
> | Model 2: mpg ~ weight + factor(origin) | 7097.10 | 224.14 | 2 | 388 | 112.07 | 6.13 | 0.002 |
>
> $F =$ 6.13 on $2$ and 388 degrees of freedom, with $p =$ 0.0024. An $F$-statistic this large or larger would be unlikely if origin added nothing once weight is known.

> **NOTE:**
>
> *Remark 6* (Two special cases of the partial $F$-test). For two values of $q$, the [partial](r-squared-nested-models.llms.md#def-partial-f-test) $F$-statistic reduces to the $F$-statistic or the $t$-statistic defined earlier on this page [\[1, Sec. 3.2.2, p. 85, Equation 3.24 and footnote 7\]](#ref-james2023introduction):
>
> - **The case** $q = p$: the smaller [model](correlation-regression.llms.md#def-linear-regression) keeps none of the $p$ [features](model-validation.llms.md#def-feature), and its [residual sum of squares](correlation-regression.llms.md#def-rss) is the [total sum of squares](r-squared-nested-models.llms.md#def-tss), so the partial $F$-statistic is the $F$-statistic.
> - **The case** $q = 1$: the partial $F$-statistic is the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of that feature’s $t$-statistic.
>
> [The rme notes](https://morrison-lab.github.io/rme/chapters/Linear-models-overview.html#sec-partial-F-test) derive this [test](r-squared-nested-models.llms.md#def-partial-f-test) and connect it to the [likelihood ratio test](intro-MLEs.llms.md#def-lrt-stat).

# 5 Confidence and prediction intervals

## 5.1 Sources of uncertainty in a prediction

> **NOTE:**
>
> **Exercise 9 (Two questions about a** $98$-horsepower car) The [one-feature fit](#sec-auto-fits) [predicts](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) 24.5 miles per gallon for a car with $98$ horsepower.
>
> Which sources of error make that number uncertain as an [estimate](estimation.llms.md#def-estimate) of the *average* `mpg` of all $98$-horsepower cars?

> **NOTE:**
>
> *Solution 7*. In [Exercise 9](#exr-prediction-uncertainty), the average `mpg` at $98$ horsepower is $\phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0) \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$, with $\phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0) = {[1, 98]}^{\top}$. Its [estimate](estimation.llms.md#def-estimate) $\phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0) \cdot \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ is off only because $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ differs from $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$, so its only error is [estimation error](estimation.llms.md#def-estimation-error).

> **NOTE:**
>
> **Exercise 10 (Two questions about a** $98$-horsepower car (part 2)) Continue from [Exercise 9](#exr-prediction-uncertainty).
>
> Which sources of error make the predicted `mpg` uncertain as a guess at the `mpg` of *one particular* $98$-horsepower car?

> **NOTE:**
>
> *Solution 8*. One car’s `mpg` is $y_0 = \phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0) \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} + \varepsilon_0$. The guess has the same error from $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$, plus the car’s own [noise](model-validation.llms.md#def-noise) $\varepsilon_0$, whose [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) is the $\sigma^2$ of [Theorem 1](#thm-coef-covariance).

> **NOTE:**
>
> **Exercise 11 (Two questions about a** $98$-horsepower car (part 3)) Continue from [Exercise 9](#exr-prediction-uncertainty).
>
> Should we be less sure about the average `mpg` of all $98$-horsepower cars, or about the `mpg` of one particular car?

> **NOTE:**
>
> *Solution 9*. We should be less sure about the single car, because its [prediction error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) adds the [noise](model-validation.llms.md#def-noise) $\varepsilon_0$ to the error in $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ [\[1, Sec. 3.2.2, p. 90\]](#ref-james2023introduction).

## 5.2 The variance of a prediction

> **NOTE:**
>
> **Exercise 12 (The variance of a prediction)** Under the assumptions of [Theorem 1](#thm-coef-covariance), let $\phi_0 = \phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0)$ be the feature vector of a new input, let $\hat{y}_0 = \phi_0 \cdot \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$, and let $y_0 = \phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} + \varepsilon_0$, where $\varepsilon_0$ has [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $0$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ and is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the [training](model-validation.llms.md#def-fitting-procedure) [noise](model-validation.llms.md#def-noise) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\varepsilon}}\vphantom{\varepsilon}}$.
>
> Find the variance ${\operatorname{Var}\mathopen{}\left(\hat{y}_0\right)\mathclose{}}$ of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value).

> **NOTE:**
>
> *Solution 10*. Here $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0$ is the new [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input) of [Exercise 12](#exr-prediction-variance), $\phi_0$ is its [feature vector](model-validation.llms.md#def-feature), $\varepsilon_0$ is the [noise](model-validation.llms.md#def-noise) in the new [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $Y_0$ at $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0$, and $\sigma^2$ is the noise [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of [Theorem 1](#thm-coef-covariance).
>
> $\hat{Y}_0 = \phi_0 \cdot \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ is a [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) of the entries of $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ with the fixed weights $\phi_0$, and [Theorem 1](#thm-coef-covariance) gives its covariance, so
>
> $$\begin{aligned}
> {\operatorname{Var}\mathopen{}\left(\hat{Y}_0\right)\mathclose{}}
> &= {\phi_0}^{\top} \, {\operatorname{Cov}\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}} \, \phi_0
> && \text{(variance of a fixed linear combination)} \\
> &= {\phi_0}^{\top} \, \sigma^2({\mathbf{D}}^{\top} \mathbf{D})^{-1} \, \phi_0
> && \text{(covariance of } \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\text{)} \\
> &= \sigma^2\, {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0
> && \text{(move the noise variance } \sigma^2\text{ out)} \\
> &= \sigma^2h_{0}
> && \text{(let } h_{0} \text{ be the leverage of the new input, } {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0 \text{)}
> \end{aligned}
> \tag{25}$$

> **NOTE:**
>
> **Exercise 13 (The variance of a prediction (part 2))** Continue from [Exercise 12](#exr-prediction-variance).
>
> Find the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left(y_0 - \hat{y}_0\right)\mathclose{}}$ of the difference between the new [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) and its [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value).

> **NOTE:**
>
> *Solution 11*. Subtract the predicted value from the model for the new car’s [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome):
>
> $$Y_0 - \hat{Y}_0 = \phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} + \varepsilon_0 - \hat{Y}_0 \tag{26}$$
>
> The mean $\phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ is a [constant](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-constant-function). The new [noise](model-validation.llms.md#def-noise) $\varepsilon_0$ is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$, which depends only on the [training](model-validation.llms.md#def-fitting-procedure) noise, so
>
> $$\begin{aligned}
> {\operatorname{Var}\mathopen{}\left(Y_0 - \hat{Y}_0\right)\mathclose{}}
> &= {\operatorname{Var}\mathopen{}\left(\varepsilon_0 - \hat{Y}_0\right)\mathclose{}}
> && \text{(a constant adds no variance)} \\
> &= {\operatorname{Var}\mathopen{}\left(\varepsilon_0\right)\mathclose{}} + {\operatorname{Var}\mathopen{}\left(\hat{Y}_0\right)\mathclose{}}
> && \text{(independent terms)} \\
> &= \sigma^2+ \sigma^2h_{0}
> && \text{(variance of the prediction)} \\
> &= \sigma^2\mathopen{}\left(1 + h_{0}\right)\mathclose{}
> && \text{(factor out } \sigma^2\text{)}
> \end{aligned}
> \tag{27}$$
>
> The third step uses the [variance of the prediction](#sol-prediction-variance). The extra $1$ comes from the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ of the new car’s own noise $\varepsilon_0$, the second source of error in [Solution 8](#sol-prediction-uncertainty-part2).

> **NOTE:**
>
> **Theorem 7 (The variance of a least squares prediction at a new input** $\phi_0$ is the noise variance times ${\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0$) Under the assumptions of [Theorem 1](#thm-coef-covariance), let $\phi_0 = \phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0)$ be the [feature vector](model-validation.llms.md#def-feature) of a new [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input), and let $\hat{y}_0 = \phi_0 \cdot \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$. Then the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value)’s [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) is
>
> $${\operatorname{Var}\mathopen{}\left(\hat{y}_0\right)\mathclose{}} = \sigma^2\, {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0.
> \tag{28}$$

> **NOTE:**
>
> *Proof*. By [Theorem 1](#thm-coef-covariance), ${\operatorname{Cov}\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}} = \sigma^2({\mathbf{D}}^{\top} \mathbf{D})^{-1}$. The [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) $\phi_0 \cdot \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ is a [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) of the entries of $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ with the fixed weights $\phi_0$, so its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) is ${\phi_0}^{\top} \, {\operatorname{Cov}\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}} \, \phi_0$, by the [variance of a linear combination](https://morrison-lab.github.io/pds/covariance-matrix.html#thm-var-lincom). Substituting ${\operatorname{Cov}\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}$ gives $\sigma^2\, {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0$.

> **NOTE:**
>
> **Example 16 (The variance of a prediction at a new input)** Fit a line to the inputs $x = 1, 2, 3, 4, 5$ with noise variance $\sigma^2 = 4$, and predict at $x_0 = 3.5$, so $\phi_0 = {[1, 3.5]}^{\top}$.
>
> Show code
>
> ``` downlit
> # cbind() builds a design matrix here, not a data frame.
> pv_design <- cbind(1, 1:5) # nolint: undesirable_function_linter.
> pv_phi0 <- c(1, 3.5)
> pv_sigma2 <- 4
> pv_h0 <- drop(t(pv_phi0) %*% solve(t(pv_design) %*% pv_design) %*% pv_phi0)
> c(h0 = pv_h0, var_prediction = pv_sigma2 * pv_h0)
> #>             h0 var_prediction 
> #>          0.225          0.900
> ```
>
> By [Theorem 7](#thm-prediction-variance), ${\operatorname{Var}\mathopen{}\left(\hat{y}_0\right)\mathclose{}} = 4 \times 0.225 = 0.9$. The variance is smallest at the center of the inputs, $x_0 = 3$, and grows as $x_0$ moves away from it.
>
> Show code
>
> ``` downlit
> pv_coef <- pv_design |>
>   crossprod() |>
>   solve() |>
>   as.vector()
> pv_x0 <- seq(0, 6, length.out = 121)
> pv_h <- pv_coef[1] + 2 * pv_coef[2] * pv_x0 + pv_coef[4] * pv_x0^2
> pv_curve <- tibble::tibble(x0 = pv_x0, variance = pv_sigma2 * pv_h)
> attr(pv_curve$x0, "label") <- "New input"
> attr(pv_curve$variance, "label") <- "Variance of the prediction"
> pv_point <- tibble::tibble(x0 = 3.5, variance = pv_sigma2 * pv_h0)
> pv_curve |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = x0, y = variance) +
>   ggplot2::geom_line() +
>   ggplot2::geom_vline(xintercept = 3, linetype = "dotted") +
>   ggplot2::geom_point(data = pv_point, size = 2)
> ```
>
> > **NOTE:**
> >
> > [![A U-shaped curve of the variance of the prediction against the new input from 0 to 6. The curve is lowest, at 0.8, where the new input is 3, and rises to 4.4 at 0 and at 6. A dot sits on the curve at 3.5, slightly above the minimum, and a dotted vertical line marks the input 3.](linear-regression-inference_files/figure-html/fig-prediction-variance-1.png)](linear-regression-inference_files/figure-html/fig-prediction-variance-1.png "Figure 8: The variance of the prediction as the new input moves, for the inputs 1 to 5 with noise variance 4. The dot marks the prediction at 3.5, and the dotted line marks the center of the inputs, 3.")
> >
> > Figure 8: The variance of the prediction as the new input moves, for the inputs 1 to 5 with noise variance 4. The dot marks the prediction at 3.5, and the dotted line marks the center of the inputs, 3.

> **NOTE:**
>
> **Theorem 8 (The variance of a least squares prediction error at a new input is the noise variance plus the variance of the prediction)** In the setting of [Theorem 7](#thm-prediction-variance), let $y_0 = \phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} + \varepsilon_0$, where $\varepsilon_0$ has [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $0$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ and is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the [training](model-validation.llms.md#def-fitting-procedure) [noise](model-validation.llms.md#def-noise). Then
>
> $${\operatorname{Var}\mathopen{}\left(y_0 - \hat{y}_0\right)\mathclose{}} = \sigma^2\mathopen{}\left(1 + {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0\right)\mathclose{}.
> \tag{29}$$

> **NOTE:**
>
> *Proof*. The mean $\phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ of $y_0$ is a [constant](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-constant-function), so $y_0 - \hat{y}_0$ has the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) as $\varepsilon_0 - \hat{y}_0$. The [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) $\hat{y}_0$ depends only on the [training](model-validation.llms.md#def-fitting-procedure) [noise](model-validation.llms.md#def-noise), so it is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of $\varepsilon_0$, and the [variance of their difference](https://morrison-lab.github.io/pds/covariance-matrix.html#cor-var-lincom2) is ${\operatorname{Var}\mathopen{}\left(\varepsilon_0\right)\mathclose{}} + {\operatorname{Var}\mathopen{}\left(\hat{y}_0\right)\mathclose{}}$. The first term is $\sigma^2$, and the second is $\sigma^2\, {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0$ by [Theorem 7](#thm-prediction-variance). Factoring out $\sigma^2$ gives the result.

> **NOTE:**
>
> **Example 17 (The variance of a prediction error)** Continue [Example 16](#exm-prediction-variance), with $\sigma^2= 4$ and $\phi_0 = {[1, 3.5]}^{\top}$ for the [inputs](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $1, \dots, 5$.
>
> Show code
>
> ``` downlit
> # cbind() builds a design matrix here, not a data frame.
> pe_design <- cbind(1, 1:5) # nolint: undesirable_function_linter.
> pe_phi0 <- c(1, 3.5)
> pe_sigma2 <- 4
> pe_h0 <- drop(t(pe_phi0) %*% solve(t(pe_design) %*% pe_design) %*% pe_phi0)
> c(var_prediction = pe_sigma2 * pe_h0, var_error = pe_sigma2 * (1 + pe_h0))
> #> var_prediction      var_error 
> #>            0.9            4.9
> ```
>
> By [Theorem 8](#thm-prediction-error-variance), ${\operatorname{Var}\mathopen{}\left(y_0 - \hat{y}_0\right)\mathclose{}} = 4 \times (1 + 0.225) = 4.9$. Of that [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), $4$ comes from the new [response’s](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) own [noise](model-validation.llms.md#def-noise), which no amount of [training](model-validation.llms.md#def-fitting-procedure) [data](model-validation.llms.md#def-data-set) removes.
>
> Show code
>
> ``` downlit
> pe_coef <- pe_design |>
>   crossprod() |>
>   solve() |>
>   as.vector()
> pe_x0 <- seq(0, 6, length.out = 121)
> pe_h <- pe_coef[1] + 2 * pe_coef[2] * pe_x0 + pe_coef[4] * pe_x0^2
> pe_pred <- tibble::tibble(
>   x0 = pe_x0,
>   quantity = "prediction",
>   variance = pe_sigma2 * pe_h
> )
> pe_err <- tibble::tibble(
>   x0 = pe_x0,
>   quantity = "prediction error",
>   variance = pe_sigma2 + pe_sigma2 * pe_h
> )
> pe_curves <- dplyr::bind_rows(pe_pred, pe_err)
> attr(pe_curves$x0, "label") <- "New input"
> attr(pe_curves$variance, "label") <- "Variance"
> attr(pe_curves$quantity, "label") <- "Variance of the"
> pe_curves |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = x0, y = variance, linetype = quantity) +
>   ggplot2::geom_line()
> ```
>
> > **NOTE:**
> >
> > [![Two U-shaped curves against the new input from 0 to 6. The solid curve, the variance of the prediction, is lowest at 0.8 where the new input is 3. The dashed curve, the variance of the prediction error, has the same shape shifted up by 4, so it is lowest at 4.8. The vertical gap between them is 4 at every input.](linear-regression-inference_files/figure-html/fig-prediction-error-variance-1.png)](linear-regression-inference_files/figure-html/fig-prediction-error-variance-1.png "Figure 9: The variance of the prediction (solid) and of the prediction error (dashed) as the new input moves, for the inputs 1 to 5 with noise variance 4. The gap between the curves is always 4, the new response’s own noise.")
> >
> > Figure 9: The variance of the prediction (solid) and of the prediction error (dashed) as the new input moves, for the inputs 1 to 5 with noise variance 4. The gap between the curves is always 4, the new response’s own noise.

## 5.3 Intervals for the mean response and for a new response

> **NOTE:**
>
> **Definition 7 (Confidence interval for the mean response)** Let $\phi_0 = \phi(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0)$ be the [feature vector](model-validation.llms.md#def-feature) of a new [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0$, and let $\hat{y}_0 = \phi_0 \cdot \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ be its [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value). Let $\hat{\sigma}$ be the [residual standard error](#def-residual-standard-error), and let $h_{0} = {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0$. Let ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ be the [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) in [Definition 4](#def-coef-ci). The $95\%$ **[confidence interval](inference.llms.md#def-confidence-interval) for the mean [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome)** $\phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ is
>
> $$I_{\text{conf}} \stackrel{\text{def}}{=}\mathopen{}\left[\hat{y}_0 - {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \hat{\sigma}\sqrt{h_{0}}, \hat{y}_0 + {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \hat{\sigma}\sqrt{h_{0}}\right]\mathclose{}.
> \tag{30}$$
>
> Source: [\[1, Sec. 3.2.2, p. 90\]](#ref-james2023introduction).

> **NOTE:**
>
> **Example 18 (Average fuel economy at** $98$ horsepower) For the [one-feature fit](#sec-auto-fits) and $\phi_0 = {[1, 98]}^{\top}$, compute the confidence interval of [Definition 7](#def-mean-confidence-interval), and compare it with R’s `predict(..., interval = "confidence")`:
>
> ## Python
>
> ``` python
> # PtP_inv and sigma_simple come from the covariance example,
> # and t_crit from the t-distribution example, earlier in this chapter.
> phi_0 = np.array([1, 98])
> y_hat_0 = phi_0 @ beta_simple
> h_0 = phi_0 @ PtP_inv @ phi_0
> mean_ci = y_hat_0 + np.array([-1, 1]) * t_crit * sigma_simple * np.sqrt(h_0)
> print(y_hat_0, mean_ci)
> #> 24.467077152512417 [23.97307896 24.96107534]
> ```
>
> ## R
>
> ``` downlit
> predict(fit_simple, tibble::tibble(horsepower = 98), interval = "confidence")
> #>       fit     lwr     upr
> #> 1 24.4671 23.9731 24.9611
> ```
>
> The [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) runs from 23.97 to 24.96 miles per gallon. It is narrow, because $392$ cars pin down the line well near $98$ horsepower.
>
> [Figure 10](#fig-mean-interval-98) draws the interval on the [fitted](model-validation.llms.md#def-fitted-model) [line](https://morrison-lab.github.io/lads/linear-algebra-affine-maps.html#def-hyperplane), among the cars with 80 to 120 horsepower. It is an interval for the mean fuel economy at $98$ horsepower, not for one car, and many cars lie outside it.
>
> Code: draw the confidence interval at 98 horsepower
>
> ``` downlit
> mean_interval <- tibble::tibble(
>   horsepower = 98,
>   fit = py$y_hat_0,
>   lower = py$mean_ci[1],
>   upper = py$mean_ci[2]
> )
> auto |>
>   dplyr::mutate(fitted_mpg = fitted(fit_simple)) |>
>   dplyr::filter(dplyr::between(horsepower, 80, 120)) |>
>   labelled::set_variable_labels(
>     horsepower = "Horsepower",
>     mpg = "Miles per gallon"
>   ) |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = horsepower) +
>   ggplot2::geom_point(
>     mapping = ggplot2::aes(y = mpg),
>     colour = "grey50",
>     alpha = 0.6
>   ) +
>   ggplot2::geom_line(
>     mapping = ggplot2::aes(y = fitted_mpg),
>     colour = "firebrick"
>   ) +
>   ggplot2::geom_errorbar(
>     mapping = ggplot2::aes(
>       ymin = lower,
>       ymax = upper
>     ),
>     data = mean_interval,
>     width = 1.5,
>     linewidth = 1
>   )
> ```
>
> > **NOTE:**
> >
> > [![Scatter plot of miles per gallon against horsepower for cars with 80 to 120 horsepower, with a falling fitted line. A short vertical bar on the line at 98 horsepower is the confidence interval. It is much shorter than the spread of the cars.](linear-regression-inference_files/figure-html/fig-mean-interval-98-1.png)](linear-regression-inference_files/figure-html/fig-mean-interval-98-1.png "Figure 10: The cars with 80 to 120 horsepower, the fitted line, and the 95% confidence interval for the mean response at 98 horsepower.")
> >
> > Figure 10: The cars with 80 to 120 horsepower, the fitted line, and the 95% confidence interval for the mean response at 98 horsepower.

> **NOTE:**
>
> **Theorem 9 (The confidence interval contains the mean response with probability** $0.95$)
>
> Under the assumptions of [Theorem 3](#thm-coef-t-distribution), the [confidence interval](#def-mean-confidence-interval) for the mean [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) has [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.95$ of containing it:
>
> $${\mathbb{P}\mathopen{}\left(\phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \in I_{\text{conf}}\right)\mathclose{}} = 0.95
> \tag{31}$$
>
> Source: [\[1, Sec. 3.2.2, p. 90\]](#ref-james2023introduction), which states the result without a proof.

> **NOTE:**
>
> **Definition 8 (Prediction interval for a new response of a linear regression)**
>
> With the notation of [Definition 7](#def-mean-confidence-interval), the $95\%$ **[prediction interval](prediction-intervals.llms.md#def-prediction-interval)** for a single new [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $y_0$ at the [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0$ is
>
> $$I_{\text{pred}} \stackrel{\text{def}}{=}\mathopen{}\left[\hat{y}_0 - {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \hat{\sigma}\sqrt{1 + h_{0}}, \hat{y}_0 + {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \hat{\sigma}\sqrt{1 + h_{0}}\right]\mathclose{}.
> \tag{32}$$
>
> Source: [\[5\]](#ref-wikipedia_prediction_interval).

> **NOTE:**
>
> **Example 19 (One car at** $98$ horsepower) Compute the prediction interval of [Definition 8](#def-regression-prediction-interval) at $98$ horsepower, compare it with R’s `predict(..., interval = "prediction")`, and draw both intervals across the range of horsepower:
>
> ## Python
>
> ``` python
> pred_int = y_hat_0 + np.array([-1, 1]) * t_crit * sigma_simple * np.sqrt(1 + h_0)
> print(pred_int)
> #> [14.80939607 34.12475823]
> ```
>
> ## R
>
> Code: the prediction interval at 98 horsepower from predict()
>
> ``` downlit
> new_car <- tibble::tibble(horsepower = 98)
> predict(fit_simple, new_car, interval = "prediction")
> #>       fit     lwr     upr
> #> 1 24.4671 14.8094 34.1248
> ```
>
> [Figure 11](#fig-prediction-bands) draws the [confidence interval](inference.llms.md#def-confidence-interval) and the [prediction interval](#def-regression-prediction-interval) at every horsepower from the smallest to the largest in the data:
>
> > **NOTE:**
> >
> > Code: plot the confidence and prediction bands
> >
> > ``` python
> > # A function, so the plotting calls' return values are not printed.
> > def plot_prediction_bands():
> >     grid = np.linspace(horsepower.min(), horsepower.max(), 100)
> >     Phi_grid = np.column_stack([np.ones_like(grid), grid])
> >     fitted_grid = Phi_grid @ beta_simple
> >     h_grid = np.sum(Phi_grid @ PtP_inv * Phi_grid, axis=1)
> >     half_mean = t_crit * sigma_simple * np.sqrt(h_grid)
> >     half_pred = t_crit * sigma_simple * np.sqrt(1 + h_grid)
> >     fig, ax = plt.subplots(figsize=(6, 4), layout="constrained")
> >     ax.scatter(horsepower, y, s=12, alpha=0.4, color="grey");
> >     ax.plot(grid, fitted_grid, color="C3", label="Fitted line");
> >     ax.fill_between(grid, fitted_grid - half_mean, fitted_grid + half_mean,
> >                     color="C3", alpha=0.3, label="95% confidence band");
> >     ax.plot(grid, fitted_grid - half_pred, color="C0", linestyle="--",
> >             label="95% prediction band");
> >     ax.plot(grid, fitted_grid + half_pred, color="C0", linestyle="--");
> >     ax.set_xlabel("Horsepower");
> >     ax.set_ylabel("Miles per gallon");
> >     fig.legend(loc="outside lower center", ncol=3);
> >     plt.show()
> >
> > plot_prediction_bands()
> > ```
> >
> > Code: plot the confidence and prediction bands
> >
> > ``` downlit
> > hp_min <- min(auto$horsepower)
> > hp_max <- max(auto$horsepower)
> > hp_grid <- seq(hp_min, hp_max, length.out = 100)
> > grid <- tibble::tibble(horsepower = hp_grid)
> > band_mean <- fit_simple |>
> >   predict(grid, interval = "confidence") |>
> >   tibble::as_tibble()
> > band_pred <- fit_simple |>
> >   predict(grid, interval = "prediction") |>
> >   tibble::as_tibble()
> > bands <- tibble::tibble(
> >   grid,
> >   fit = band_mean$fit,
> >   mean_lwr = band_mean$lwr,
> >   mean_upr = band_mean$upr,
> >   pred_lwr = band_pred$lwr,
> >   pred_upr = band_pred$upr
> > )
> > auto |>
> >   labelled::set_variable_labels(
> >     horsepower = "Horsepower",
> >     mpg = "Miles per gallon"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = horsepower, y = mpg) +
> >   ggplot2::geom_point(colour = "grey50", alpha = 0.6) +
> >   ggplot2::geom_ribbon(
> >     ggplot2::aes(y = fit, ymin = mean_lwr, ymax = mean_upr),
> >     data = bands,
> >     fill = "firebrick",
> >     alpha = 0.3
> >   ) +
> >   ggplot2::geom_line(
> >     ggplot2::aes(y = fit),
> >     data = bands,
> >     colour = "firebrick"
> >   ) +
> >   ggplot2::geom_line(
> >     ggplot2::aes(y = pred_lwr),
> >     data = bands,
> >     colour = "steelblue",
> >     linetype = "dashed"
> >   ) +
> >   ggplot2::geom_line(
> >     ggplot2::aes(y = pred_upr),
> >     data = bands,
> >     colour = "steelblue",
> >     linetype = "dashed"
> >   )
> > ```
> >
> > ## Python
> >
> > [![Scatter plot of miles per gallon against horsepower for 392 cars with a downward fitted line. A narrow shaded band hugs the line; it is the confidence band. Two dashed curves sit about 10 miles per gallon above and below the line; they form the prediction band, and most of the points fall between them.](linear-regression-inference_files/figure-html/unnamed-chunk-34-1.png)](linear-regression-inference_files/figure-html/unnamed-chunk-34-1.png "Figure 11: Fuel economy against horsepower for the Auto data, with the least squares line, its 95% confidence band for the mean response, and its 95% prediction band.")
> >
> > ## R
> >
> > [![Scatter plot of miles per gallon against horsepower for 392 cars, drawn in R with ggplot2, with a downward fitted line, a narrow shaded confidence band around it, and wider dashed prediction-band curves that contain most of the points. ](linear-regression-inference_files/figure-html/unnamed-chunk-35-3.png)](linear-regression-inference_files/figure-html/unnamed-chunk-35-3.png "Figure 11: Fuel economy against horsepower for the Auto data, with the least squares line, its 95% confidence band for the mean response, and its 95% prediction band.")
> >
> > Figure 11: Fuel economy against horsepower for the Auto data, with the [least squares](correlation-regression.llms.md#def-ols) line, its 95% [confidence](inference.llms.md#def-confidence-interval) band for the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome), and its 95% [prediction](#def-regression-prediction-interval) band.
>
> The prediction interval at $98$ horsepower runs from 14.8 to 34.1 miles per gallon, about 20 times as wide as the confidence interval of [Example 18](#exm-mean-confidence-interval). The number of cars controls the width of the confidence band, which would shrink toward the line with more data. The [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) band would not shrink below about $\pm 2 \hat{\sigma}$, because no amount of data removes a new car’s own noise.

> **NOTE:**
>
> **Exercise 14 (An interval that catches the next observation)** Let $Y_1, \ldots, Y_{16}$ and $Y_0$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), each [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$. Let ${\bar{Y}}$ and $\hat{\sigma}^2$ be the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) and the [sample variance](exploratory-descriptive.llms.md#def-sample-variance) of the first $16$.
>
> Find an [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval), computed from the first $16$ [observations](exploratory-descriptive.llms.md#def-observation), that contains $Y_0$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.95$.

> **NOTE:**
>
> *Solution 12*. The [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{Y}}$ is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2/16$, and it is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of $Y_0$. So $Y_0 - {\bar{Y}}$ is Gaussian with mean $0$ and variance:
>
> $$\begin{aligned}
> {\operatorname{Var}\mathopen{}\left(Y_0 - {\bar{Y}}\right)\mathclose{}}
> &= {\operatorname{Var}\mathopen{}\left(Y_0\right)\mathclose{}} + {\operatorname{Var}\mathopen{}\left({\bar{Y}}\right)\mathclose{}}
> && \text{(independence)} \\
> &= \sigma^2+ \frac{\sigma^2}{16}
> && \text{(substitute)} \\
> &= \frac{17}{16} \sigma^2
> && \text{(add)}
> \end{aligned}
> \tag{33}$$
>
> Replacing $\sigma^2$ by the [sample variance](exploratory-descriptive.llms.md#def-sample-variance) $\hat{\sigma}^2$ turns the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) into a [t-distribution](inference.llms.md#def-t-dist), as in [the t-ratio theorem](inference.llms.md#thm-t-ratio):
>
> $$\frac{Y_0 - {\bar{Y}}}{\hat{\sigma}\sqrt{17/16}} \sim \operatorname{t}_{15}
> \tag{34}$$
>
> [Equation 34](#eq-next-observation-t) holds for two reasons: $15 \, \hat{\sigma}^2/ \sigma^2$ has the [chi-square distribution](inference.llms.md#def-chi-square-dist) $\chi^{2}_{15}$, and it is independent of ${\bar{Y}}$ [\[6, Sec. 5.5\]](#ref-hoggtanis2015). Both depend only on the first $16$ [observations](exploratory-descriptive.llms.md#def-observation), so the sample variance is independent of the pair $\mathopen{}\left({\bar{Y}}, Y_0\right)\mathclose{}$. The $0.975$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of $\operatorname{t}_{15}$ is 2.13, and $\sqrt{17/16}$ is about 1.03, so the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) is ${\bar{Y}} \pm 2.2 \, \hat{\sigma}$.

> **NOTE:**
>
> **Theorem 10 (The prediction interval contains the new response with probability** $0.95$) Under the assumptions of [Theorem 3](#thm-coef-t-distribution), let the new [response](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) be $y_0 = \phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} + \varepsilon_0$, where the [noise](model-validation.llms.md#def-noise) term $\varepsilon_0 \sim {\operatorname{N}\mathopen{}\left(0, \sigma^2\right)\mathclose{}}$ is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the [training](model-validation.llms.md#def-fitting-procedure) noise. Then the [prediction interval](#def-regression-prediction-interval) has [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.95$ of containing $y_0$:
>
> $${\mathbb{P}\mathopen{}\left(y_0 \in I_{\text{pred}}\right)\mathclose{}} = 0.95
> \tag{35}$$
>
> Wikipedia contributors [\[5\]](#ref-wikipedia_prediction_interval) states the result without a proof.

> **NOTE:**
>
> *Proof*. Let $h_{0} = {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0$, as in [Definition 7](#def-mean-confidence-interval), and let $\operatorname{df}= n- p^{*}$. The [error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) of the [prediction](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction) $\hat{y}_0$ is
>
> $$\begin{aligned}
> y_0 - \hat{y}_0
> &= \phi_0 \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} + \varepsilon_0 - \phi_0 \cdot \hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}
> && \text{(definitions)} \\
> &= \varepsilon_0 - \phi_0 \cdot {\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}} - \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\right)\mathclose{}}.
> && \text{(combine the dot products)}
> \end{aligned}
> \tag{36}$$
>
> [Theorem 1](#thm-coef-covariance) gives $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}- \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mathbf{0}$, so the error has mean $0$. [Theorem 8](#thm-prediction-error-variance) gives its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), $\sigma^2\mathopen{}\left(1 + h_{0}\right)\mathclose{}$. The error is a [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) of the [training](model-validation.llms.md#def-fitting-procedure) [noise](model-validation.llms.md#def-noise) terms and $\varepsilon_0$, which are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), so it is Gaussian. Dividing the error by its [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) gives a [standard Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable):
>
> $$Z= \frac{y_0 - \hat{y}_0}{\sigma\sqrt{1 + h_{0}}}
> \tag{37}$$
>
> For Gaussian noise, $V= \operatorname{df}\, \hat{\sigma}^2/ \sigma^2$ has the [chi-square distribution](inference.llms.md#def-chi-square-dist) $\chi^{2}_{\operatorname{df}}$, and it is independent of $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ [\[7\]](#ref-wikipedia_ordinary_least_squares). Both depend only on the training noise, so $V$, $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$, and $\varepsilon_0$ are [mutually independent](https://morrison-lab.github.io/pds/independence.html#def-indpt). [Equation 36](#eq-prediction-error-split) writes the error, and with it $Z$, as a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$ and $\varepsilon_0$, so $Z$ is independent of $V$. Then [the t-ratio theorem](inference.llms.md#thm-t-ratio) gives a [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) with the $\operatorname{t}_{\operatorname{df}}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution):
>
> $$\begin{aligned}
> \frac{Z}{\sqrt{V/ \operatorname{df}}}
> &= \frac{Z}{\sqrt{\hat{\sigma}^2/ \sigma^2}}
> && \text{(substitute } V\text{)} \\
> &= \frac{Z}{\hat{\sigma}/ \sigma}
> && \text{(take the square root)} \\
> &= \frac{y_0 - \hat{y}_0}{\hat{\sigma}\sqrt{1 + h_{0}}}
> && \text{(substitute } Z\text{)}
> \end{aligned}
> \tag{38}$$
>
> The $\operatorname{t}_{\operatorname{df}}$ distribution is symmetric about $0$, so this ratio is within ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ of $0$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.95$:
>
> $$\begin{aligned}
> 0.95
> &= {\mathbb{P}\mathopen{}\left(\mathopen{}\left|\frac{y_0 - \hat{y}_0}{\hat{\sigma}\sqrt{1 + h_{0}}}\right|\mathclose{} \le {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}\right)\mathclose{}}
> && \text{(symmetry)} \\
> &= {\mathbb{P}\mathopen{}\left(y_0 \in I_{\text{pred}}\right)\mathclose{}}
> && \text{(multiply by the denominator)}
> \end{aligned}
> \tag{39}$$

> **NOTE:**
>
> **Example 20 (Prediction intervals for held-out cars)** Fit miles per gallon on horsepower and its [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) to a random half of the Auto cars, and count how many of the other $196$ cars fall inside their own [prediction intervals](#def-regression-prediction-interval):
>
> Show code
>
> ``` downlit
> all_cars <- auto |>
>   tibble::rowid_to_column("car")
> half_cars <- all_cars |>
>   dplyr::slice_sample(n = 196) |>
>   withr::with_seed(seed = 571)
> held_out_cars <- all_cars |>
>   dplyr::anti_join(half_cars, by = "car")
> fit_half <- lm(mpg ~ horsepower + I(horsepower^2), data = half_cars)
> held_out_bands <- fit_half |>
>   predict(held_out_cars, interval = "prediction") |>
>   tibble::as_tibble()
> held_out <- held_out_cars |>
>   dplyr::bind_cols(held_out_bands) |>
>   dplyr::mutate(caught = lwr <= mpg & mpg <= upr)
> mean(held_out$caught)
> #> [1] 0.943878
> ```
>
> The [intervals](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) contain 185 of the 196 cars left out, or 94.4%, close to the $95\%$ of [Theorem 10](#thm-prediction-interval-coverage). In [Figure 12](#fig-prediction-interval-coverage), the missed cars are not spread evenly: 10 of the 11 have a horsepower below the [median](exploratory-descriptive.llms.md#def-sample-median) of all the cars left out. [Theorem 10](#thm-prediction-interval-coverage) assumes the same [noise](model-validation.llms.md#def-noise) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) at every [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input), and this pattern suggests that the variance is larger at low horsepower.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > held_out_plot <- held_out |>
> >   dplyr::mutate(
> >     `Prediction interval` = caught |>
> >       dplyr::if_else("contains the car", "misses the car")
> >   ) |>
> >   dplyr::rename(Horsepower = horsepower, `Miles per gallon` = mpg)
> > caught_colours <- c("grey40", "firebrick")
> >
> > held_out_plot |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = Horsepower, y = `Miles per gallon`) +
> >   ggplot2::geom_ribbon(
> >     ggplot2::aes(ymin = lwr, ymax = upr),
> >     fill = "steelblue",
> >     alpha = 0.2
> >   ) +
> >   ggplot2::geom_line(ggplot2::aes(y = fit), colour = "steelblue") +
> >   ggplot2::geom_point(
> >     ggplot2::aes(shape = `Prediction interval`, colour = `Prediction interval`),
> >     size = 2
> >   ) +
> >   ggplot2::scale_colour_manual(values = caught_colours) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Scatter plot of miles per gallon against horsepower for the 196 held-out cars, with a downward curve and a shaded band of nearly constant height around it. Most cars are circles inside the band. The cars outside it are triangles.](linear-regression-inference_files/figure-html/prediction-interval-coverage-plot-1.png)](linear-regression-inference_files/figure-html/prediction-interval-coverage-plot-1.png "Figure 12: The 95\% prediction intervals of a fit to half of the Auto cars, and the 196 cars left out of that fit.")
> >
> > Figure 12: The $95\%$ [prediction intervals](#def-regression-prediction-interval) of a fit to half of the Auto cars, and the $196$ cars left out of that fit.

> **NOTE:**
>
> **Theorem 11 (The prediction interval is wider than the confidence interval)** At the same input $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0$ and the same level, the prediction interval of [Definition 8](#def-regression-prediction-interval) is wider than the confidence interval for the mean response of [Definition 7](#def-mean-confidence-interval). With $h_{0} = {\phi_0}^{\top} ({\mathbf{D}}^{\top} \mathbf{D})^{-1} \phi_0$, the width $w_{\text{pred}}$ of the prediction interval and the width $w_{\text{conf}}$ of the [confidence interval](inference.llms.md#def-confidence-interval) have the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio)
>
> $$\frac{w_{\text{pred}}}{w_{\text{conf}}} = \sqrt{\frac{1 + h_{0}}{h_{0}}} > 1$$
>
> [\[1, Sec. 3.2.2, p. 90\]](#ref-james2023introduction).

> **NOTE:**
>
> *Proof*. Both [intervals](inference.llms.md#def-confidence-interval) have the center $\hat{y}_0$, and both use $\hat{\sigma}$ and the [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ in [Definition 4](#def-coef-ci). Their [half-width](inference.llms.md#def-margin-error)s are
>
> $${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \hat{\sigma}\sqrt{h_{0}}
> \quad \text{and} \quad
> {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \hat{\sigma}\sqrt{1 + h_{0}}.
> \tag{40}$$
>
> Because $1 + h_{0} > h_{0}$, the second is larger. The ratio of the two is $\sqrt{(1 + h_{0}) / h_{0}}$. The extra $1$ is the variance of the new response’s own noise.

> **NOTE:**
>
> **Example 21 (Both intervals at every car)** For each car of the `Auto` data, take its own horsepower as $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_0$. Compute the width of the confidence interval for the mean response and of the prediction interval, and check that the prediction interval is wider at every car, with the width ratio of [Theorem 11](#thm-prediction-interval-wider):
>
> ## Python
>
> ``` python
> # Phi_simple, PtP_inv, sigma_simple and t_crit come from the examples earlier in this chapter.
> h_cars = np.sum(Phi_simple @ PtP_inv * Phi_simple, axis=1)
> width_mean = 2 * t_crit * sigma_simple * np.sqrt(h_cars)
> width_pred = 2 * t_crit * sigma_simple * np.sqrt(1 + h_cars)
> ratio_cars = width_pred / width_mean
> print(np.all(width_pred > width_mean), ratio_cars.min(), ratio_cars.max())
> #> True 5.883031030489702 19.82234421472044
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> conf_cars <- fit_simple |>
>   predict(auto, interval = "confidence") |>
>   tibble::as_tibble()
> pred_cars <- fit_simple |>
>   predict(auto, interval = "prediction") |>
>   tibble::as_tibble()
> interval_widths <- tibble::tibble(
>   horsepower = auto$horsepower,
>   width_conf = conf_cars$upr - conf_cars$lwr,
>   width_pred = pred_cars$upr - pred_cars$lwr,
>   ratio = width_pred / width_conf
> ) |>
>   labelled::set_variable_labels(
>     horsepower = "Horsepower",
>     ratio = "Prediction width / confidence width"
>   )
> interval_widths |>
>   dplyr::summarize(
>     all_wider = all(width_pred > width_conf),
>     min_ratio = min(ratio),
>     max_ratio = max(ratio)
>   )
> ```
>
> The prediction interval is wider than the confidence interval at 392 of the 392 cars. The ratio of widths runs from 5.9 to 19.8. It is smallest where $h_{0}$ is largest, at the largest horsepower, where the [fitted](model-validation.llms.md#def-fitted-model) line is least certain ([Figure 13](#fig-interval-width-ratio)). Even there, the new car’s own noise makes the prediction interval wider.
>
> Show code
>
> ``` downlit
> mean_horsepower <- mean(auto$horsepower)
> interval_widths |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = horsepower, y = ratio) +
>   ggplot2::geom_vline(xintercept = mean_horsepower, linetype = "dotted") +
>   ggplot2::geom_point(alpha = 0.4) +
>   ggplot2::expand_limits(y = 0)
> ```
>
> > **NOTE:**
> >
> > [![Points of the width ratio against horsepower. The ratio peaks at the mean horsepower and falls on both sides. It is smallest at the largest horsepower.](linear-regression-inference_files/figure-html/fig-interval-width-ratio-1.png)](linear-regression-inference_files/figure-html/fig-interval-width-ratio-1.png "Figure 13: The width of the prediction interval divided by the width of the confidence interval, for each car. The vertical line marks the mean horsepower.")
> >
> > Figure 13: The width of the prediction interval divided by the width of the confidence interval, for each car. The vertical line marks the mean horsepower.

# Definitions on this page

- [Definition 1 (Residual standard error, standard error of the regression)](#def-residual-standard-error)
- [Definition 2 (Standard error of a coefficient)](#def-standard-error)
- [Definition 3 (Estimated standard error)](#def-estimated-standard-error)
- [Definition 4 (Confidence interval for a coefficient)](#def-coef-ci)
- [Definition 5 (The](#def-coef-t-test) $t$-test for a coefficient)
- [Definition 6 (The](#def-f-statistic) $F$-test that any feature is useful)
- [Definition 7 (Confidence interval for the mean response)](#def-mean-confidence-interval)
- [Definition 8 (Prediction interval for a new response of a linear regression)](#def-regression-prediction-interval)

Back to top

## References

\[1\]

G. James, D. Witten, T. Hastie, R. Tibshirani, and J. Taylor, *An introduction to statistical learning: With applications in Python*. Springer, 2023. doi: [10.1007/978-3-031-38747-0](https://doi.org/10.1007/978-3-031-38747-0).

\[2\]

R. Quinlan, “Auto MPG.” UCI Machine Learning Repository, 1993. doi: [10.24432/C5859H](https://doi.org/10.24432/C5859H).

\[3\]

G. James, D. Witten, T. Hastie, and R. Tibshirani, *An introduction to statistical learning: With applications in R*, 2nd ed. Springer, 2021. doi: [10.1007/978-1-0716-1418-1](https://doi.org/10.1007/978-1-0716-1418-1).

\[4\]

Wikipedia contributors, “Standard error — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Standard_error>

\[5\]

Wikipedia contributors, “Prediction interval — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Prediction_interval>

\[6\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[7\]

Wikipedia contributors, “Ordinary least squares — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Ordinary_least_squares>
