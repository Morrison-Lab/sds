# R-Squared and Nested Regression Models

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-29 16:58:49 (PST)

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
> **Definition 2 (Explained sum of squares)** Let a [fitted model](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-fitted-statistical-model) with parameter [estimate](estimation.llms.md#def-estimate) $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ have the [fitted value](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-fitted-value) $\hat{y}_i$ for [observation](exploratory-descriptive.llms.md#def-observation) $i$, and let ${\bar{y}}$ be the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $y_1, \ldots, y_n$. The **explained sum of squares** is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) differences between the fitted values $\hat{y}_i$ and ${\bar{y}}$:
>
> $$\operatorname{ESS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) \stackrel{\text{def}}{=}\sum_{i=1}^n{\mathopen{}\left(\hat{y}_i- {\bar{y}}\right)\mathclose{}}^{2}.
> \tag{1}$$
>
> Source: Wikipedia contributors [\[3\]](#ref-wikipedia_explained_sum_of_squares).

> **NOTE:**
>
> **Example 2 (Explained sum of squares of a line through three points)** Consider the three [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) of [Example 1](#exm-tss), $1$, $2$, and $2$. Let their [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) values be $0$, $1$, and $2$. The [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the outcomes is ${\bar{y}}= 5/3$. The [OLS](correlation-regression.llms.md#def-ols) line has [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term) $\hat{\beta}_{0}= 7/6$ and [slope](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) $\hat{\beta}_{x} = 1/2$. The [fitted values](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-fitted-value) are $7/6$, $5/3$, and $13/6$. [Figure 1](#fig-explained-sum-of-squares) draws their differences from ${\bar{y}}$.
>
> Code: draw the fitted values and the mean
>
> ``` downlit
> predictor_values <- c(0, 1, 2)
> outcome_values <- c(1, 2, 2)
> three_points <- tibble::tibble(
>   x = predictor_values,
>   y = outcome_values
> )
> three_fit <- lm(y ~ x, data = three_points)
> three_sums <- three_fit |>
>   broom::augment() |>
>   dplyr::mutate(y_mean = mean(y)) |>
>   labelled::set_variable_labels(x = "Predictor", y = "Outcome")
>
> three_sums |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = x, y = y) +
>   ggplot2::geom_point(shape = 1, size = 3) +
>   ggplot2::geom_line(
>     ggplot2::aes(y = .fitted),
>     color = "steelblue"
>   ) +
>   ggplot2::geom_line(
>     ggplot2::aes(y = y_mean),
>     linetype = "dashed"
>   ) +
>   ggplot2::geom_segment(
>     ggplot2::aes(xend = x, y = y_mean, yend = .fitted),
>     color = "firebrick",
>     linewidth = 1
>   ) +
>   ggplot2::geom_point(
>     ggplot2::aes(y = .fitted),
>     color = "steelblue",
>     size = 3
>   )
> ```
>
> > **NOTE:**
> >
> > [![Plot of outcome against predictor. The open circles are at (0, 1), (1, 2), and (2, 2). A line rises from 1.17 at 0 to 2.17 at 2. A dashed horizontal line is at 1.67. Red vertical segments of length 0.5 join the two lines at 0 and at 2, and the lines cross at 1.](r-squared-nested-models_files/figure-html/fig-explained-sum-of-squares-1.png)](r-squared-nested-models_files/figure-html/fig-explained-sum-of-squares-1.png "Figure 1: Three outcomes (open circles), the OLS line, and the fitted values (filled circles). The dashed line is the sample mean of the outcomes. Each red segment runs from the sample mean to a fitted value.")
> >
> > Figure 1: Three outcomes (open circles), the OLS line, and the fitted values (filled circles). The dashed line is the sample mean of the outcomes. Each red segment runs from the sample mean to a fitted value.
>
> The [explained sum of squares](#def-explained-sum-of-squares) is
>
> $$\begin{aligned}
> \operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x})
> &= {\mathopen{}\left(\tfrac{7}{6} - \tfrac{5}{3}\right)\mathclose{}}^{2} + {\mathopen{}\left(\tfrac{5}{3} - \tfrac{5}{3}\right)\mathclose{}}^{2} + {\mathopen{}\left(\tfrac{13}{6} - \tfrac{5}{3}\right)\mathclose{}}^{2}
> && \text{(definition of the ESS)}\\
> &= {\mathopen{}\left(-\tfrac{1}{2}\right)\mathclose{}}^{2} + {\mathopen{}\left(0\right)\mathclose{}}^{2} + {\mathopen{}\left(\tfrac{1}{2}\right)\mathclose{}}^{2}
> && \text{(subtract)}\\
> &= \tfrac{1}{4} + 0 + \tfrac{1}{4}
> && \text{(square)}\\
> &= \tfrac{1}{2}
> && \text{(add)}
> \end{aligned}
> \tag{2}$$

> **NOTE:**
>
> *Remark 1* (Names of the three sums of squares). Books and software use several names for the three [sums](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of [squares](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of a [fitted model](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-fitted-statistical-model). [Table 1](#tbl-sum-of-squares-names) lists the names [\[2\]](#ref-wikipedia_total_sum_of_squares), [\[3\]](#ref-wikipedia_explained_sum_of_squares), [\[4\]](#ref-wikipedia_residual_sum_of_squares).
>
> > **NOTE:**
> >
> > | These notes | Definition | Other names |
> > |----|----|----|
> > | [TSS](#def-tss) | $\operatorname{TSS}= \sum_{i=1}^n{\mathopen{}\left(y_i- {\bar{y}}\right)\mathclose{}}^{2}$ | SST |
> > | [ESS](#def-explained-sum-of-squares) | $\operatorname{ESS}= \sum_{i=1}^n{\mathopen{}\left(\hat{y}_i- {\bar{y}}\right)\mathclose{}}^{2}$ | SSR, [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of [squares](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) due to regression |
> > | [RSS](correlation-regression.llms.md#def-rss) | $\operatorname{RSS}= \sum_{i=1}^n{\mathopen{}\left(y_i- \hat{y}_i\right)\mathclose{}}^{2}$ | SSR, sum of [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [residuals](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-residual); SSE, sum of [squared errors](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) |
> >
> > Table 1: Names of the three sums of squares, in these notes and in other sources

> **NOTE:**
>
> *Remark 2* (SSR has two meanings). SSR can abbreviate either the [explained sum of squares](#def-explained-sum-of-squares) or the [residual sum of squares](correlation-regression.llms.md#def-rss), since “regression” and “[residual](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-residual)” start with the same letter. These notes use [ESS](#def-explained-sum-of-squares) and [RSS](correlation-regression.llms.md#def-rss) instead of SSR.

> **NOTE:**
>
> **Definition 3 (Coefficient of determination)** The **coefficient of determination** of a model fitted with parameter estimate $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ is one minus the ratio of its [residual sum of squares](correlation-regression.llms.md#def-rss) at $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ to the [total sum of squares](#def-tss) of its outcomes:
>
> $$R^2 \stackrel{\text{def}}{=}1 - \frac{\text{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}})}{\text{TSS}}.$$
>
> Source: Wikipedia contributors [\[5\]](#ref-wikipedia_coefficient_of_determination).

> **NOTE:**
>
> *Remark 3* (Interpreting the coefficient of determination). $R^2$ is often described as the proportion of the variation in $Y$ explained by the regression on $X$.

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
> **Exercise 2 (Explained sum of squares of the OLS fit)** Consider a [simple linear regression](correlation-regression.llms.md#def-linear-regression) whose [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) has a positive [centered sum of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$.
>
> Express the [explained sum of squares](#def-explained-sum-of-squares) $\operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x})$ at the [OLS estimates](correlation-regression.llms.md#thm-ols-slr) in terms of $S_{xx}$ and the [centered sum of cross-products](correlation-regression.llms.md#def-centered-cross-product) $S_{xy}$.

> **NOTE:**
>
> *Solution 2*. The [slope](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) and the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term) are $\hat{\beta}_{x} = S_{xy}/ S_{xx}$ and $\hat{\beta}_{0}= {\bar{y}}- \hat{\beta}_{x} {\bar{x}}$, by the [theorem on OLS estimates](correlation-regression.llms.md#thm-ols-slr). So the difference between a [fitted value](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-fitted-value) and ${\bar{y}}$ is
>
> $$\begin{aligned}
> \hat{y}_i- {\bar{y}}
> &= \hat{\beta}_{0}+ \hat{\beta}_{x} x_i- {\bar{y}}
> && \text{(definition of a fitted value)}\\
> &= {\bar{y}}- \hat{\beta}_{x} {\bar{x}}+ \hat{\beta}_{x} x_i- {\bar{y}}
> && \text{(substitute $\hat{\beta}_{0}$)}\\
> &= \hat{\beta}_{x} x_i- \hat{\beta}_{x} {\bar{x}}+ {\bar{y}}- {\bar{y}}
> && \text{(reorder the terms)}\\
> &= \hat{\beta}_{x} x_i- \hat{\beta}_{x} {\bar{x}}+ 0
> && \text{(subtract ${\bar{y}}$ from itself)}\\
> &= \hat{\beta}_{x} x_i- \hat{\beta}_{x} {\bar{x}}
> && \text{(drop the 0)}\\
> &= \hat{\beta}_{x} \mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}
> && \text{(factor out $\hat{\beta}_{x}$)}
> \end{aligned}
> \tag{3}$$
>
> We [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) these differences and add them:
>
> $$\begin{aligned}
> \operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x})
> &= \sum_{i=1}^n{\mathopen{}\left(\hat{\beta}_{x} \mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}\right)\mathclose{}}^{2}
> && \text{(substitute the differences)}\\
> &= \sum_{i=1}^n\hat{\beta}_{x}^2 {\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}
> && \text{(square of a product)}\\
> &= \hat{\beta}_{x}^2 \sum_{i=1}^n{\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}
> && \text{(constant factor out of the sum)}\\
> &= \hat{\beta}_{x}^2 S_{xx}
> && \text{(definition of $S_{xx}$)}\\
> &= {\mathopen{}\left(\frac{S_{xy}}{S_{xx}}\right)\mathclose{}}^{2} S_{xx}
> && \text{(substitute $\hat{\beta}_{x}$)}\\
> &= \frac{S_{xy}^2}{S_{xx}^2} S_{xx}
> && \text{(square of a quotient)}\\
> &= \frac{S_{xy}^2}{S_{xx}} \cdot \frac{S_{xx}}{S_{xx}}
> && \text{(split the denominator)}\\
> &= \frac{S_{xy}^2}{S_{xx}} \cdot 1
> && \text{(divide $S_{xx}$ by itself)}\\
> &= \frac{S_{xy}^2}{S_{xx}}
> && \text{(multiply by 1)}
> \end{aligned}
> \tag{4}$$

> **NOTE:**
>
> **Lemma 2 (The explained sum of squares of the OLS fit is a ratio of centered sums)** For a [simple linear regression](correlation-regression.llms.md#def-linear-regression) whose [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) has a positive [centered sum of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$, the [explained sum of squares](#def-explained-sum-of-squares) at the [OLS estimates](correlation-regression.llms.md#thm-ols-slr) $\hat{\beta}_{0}$ and $\hat{\beta}_{x}$ is the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the [centered sum of cross-products](correlation-regression.llms.md#def-centered-cross-product) $S_{xy}$, divided by $S_{xx}$:
>
> $$\operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x}) = \frac{S_{xy}^2}{S_{xx}}.
> \tag{5}$$

> **NOTE:**
>
> *Proof*. The [slope](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) and the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term) are $\hat{\beta}_{x} = S_{xy}/ S_{xx}$ and $\hat{\beta}_{0}= {\bar{y}}- \hat{\beta}_{x} {\bar{x}}$, by the [theorem on OLS estimates](correlation-regression.llms.md#thm-ols-slr). So the difference between a [fitted value](https://morrison-lab.github.io/lds/chapters/anatomy.html#def-fitted-value) and ${\bar{y}}$ is
>
> $$\begin{aligned}
> \hat{y}_i- {\bar{y}}
> &= \hat{\beta}_{0}+ \hat{\beta}_{x} x_i- {\bar{y}}
> && \text{(definition of a fitted value)}\\
> &= {\bar{y}}- \hat{\beta}_{x} {\bar{x}}+ \hat{\beta}_{x} x_i- {\bar{y}}
> && \text{(substitute $\hat{\beta}_{0}$)}\\
> &= \hat{\beta}_{x} x_i- \hat{\beta}_{x} {\bar{x}}+ {\bar{y}}- {\bar{y}}
> && \text{(reorder the terms)}\\
> &= \hat{\beta}_{x} x_i- \hat{\beta}_{x} {\bar{x}}+ 0
> && \text{(subtract ${\bar{y}}$ from itself)}\\
> &= \hat{\beta}_{x} x_i- \hat{\beta}_{x} {\bar{x}}
> && \text{(drop the 0)}\\
> &= \hat{\beta}_{x} \mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}
> && \text{(factor out $\hat{\beta}_{x}$)}
> \end{aligned}
> \tag{6}$$
>
> We [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) these differences and add them:
>
> $$\begin{aligned}
> \operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x})
> &= \sum_{i=1}^n{\mathopen{}\left(\hat{\beta}_{x} \mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}\right)\mathclose{}}^{2}
> && \text{(substitute the differences)}\\
> &= \sum_{i=1}^n\hat{\beta}_{x}^2 {\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}
> && \text{(square of a product)}\\
> &= \hat{\beta}_{x}^2 \sum_{i=1}^n{\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}
> && \text{(constant factor out of the sum)}\\
> &= \hat{\beta}_{x}^2 S_{xx}
> && \text{(definition of $S_{xx}$)}\\
> &= {\mathopen{}\left(\frac{S_{xy}}{S_{xx}}\right)\mathclose{}}^{2} S_{xx}
> && \text{(substitute $\hat{\beta}_{x}$)}\\
> &= \frac{S_{xy}^2}{S_{xx}^2} S_{xx}
> && \text{(square of a quotient)}\\
> &= \frac{S_{xy}^2}{S_{xx}} \cdot \frac{S_{xx}}{S_{xx}}
> && \text{(split the denominator)}\\
> &= \frac{S_{xy}^2}{S_{xx}} \cdot 1
> && \text{(divide $S_{xx}$ by itself)}\\
> &= \frac{S_{xy}^2}{S_{xx}}
> && \text{(multiply by 1)}
> \end{aligned}
> \tag{7}$$

> **NOTE:**
>
> **Exercise 3 (The explained and residual sums of squares of the OLS fit)** Consider a [simple linear regression](correlation-regression.llms.md#def-linear-regression) whose [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) has a positive [centered sum of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$.
>
> Show that the [explained sum of squares](#def-explained-sum-of-squares) and the [residual sum of squares](correlation-regression.llms.md#def-rss) of the [OLS](correlation-regression.llms.md#def-ols) line add up to the [total sum of squares](#def-tss).

> **NOTE:**
>
> *Solution 3*. The [total sum of squares](#def-tss) is $S_{yy}$, by the [definition of](correlation-regression.llms.md#def-centered-sums) $S_{yy}$. We add the [residual sum of squares](correlation-regression.llms.md#def-rss) from [Lemma 1](#lem-rss-ols-fit) to the [explained sum of squares](#def-explained-sum-of-squares) from [Lemma 2](#lem-ess-ols-fit):
>
> $$\begin{aligned}
> \operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x}) + \operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})
> &= \frac{S_{xy}^2}{S_{xx}} + S_{yy}- \frac{S_{xy}^2}{S_{xx}}
> && \text{(substitute both sums)}\\
> &= S_{yy}+ \frac{S_{xy}^2}{S_{xx}} - \frac{S_{xy}^2}{S_{xx}}
> && \text{(reorder the terms)}\\
> &= S_{yy}+ 0
> && \text{(subtract)}\\
> &= S_{yy}
> && \text{(drop the 0)}\\
> &= \operatorname{TSS}
> && \text{(definition of the TSS)}
> \end{aligned}
> \tag{8}$$

> **NOTE:**
>
> **Theorem 1 (The total sum of squares is the explained plus the residual sum of squares)** For the [OLS](correlation-regression.llms.md#def-ols) fit of a [simple linear regression](correlation-regression.llms.md#def-linear-regression) with a positive [centered sum of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ of the [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input), the [total sum of squares](#def-tss) is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the [explained sum of squares](#def-explained-sum-of-squares) and the [residual sum of squares](correlation-regression.llms.md#def-rss):
>
> $$\operatorname{TSS}= \operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x}) + \operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x}).
> \tag{9}$$

> **NOTE:**
>
> *Proof*. The [total sum of squares](#def-tss) is $S_{yy}$, by the [definition of](correlation-regression.llms.md#def-centered-sums) $S_{yy}$. We add the [residual sum of squares](correlation-regression.llms.md#def-rss) from [Lemma 1](#lem-rss-ols-fit) to the [explained sum of squares](#def-explained-sum-of-squares) from [Lemma 2](#lem-ess-ols-fit):
>
> $$\begin{aligned}
> \operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x}) + \operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})
> &= \frac{S_{xy}^2}{S_{xx}} + S_{yy}- \frac{S_{xy}^2}{S_{xx}}
> && \text{(substitute both sums)}\\
> &= S_{yy}+ \frac{S_{xy}^2}{S_{xx}} - \frac{S_{xy}^2}{S_{xx}}
> && \text{(reorder the terms)}\\
> &= S_{yy}+ 0
> && \text{(subtract)}\\
> &= S_{yy}
> && \text{(drop the 0)}\\
> &= \operatorname{TSS}
> && \text{(definition of the TSS)}
> \end{aligned}
> \tag{10}$$

> **NOTE:**
>
> **Exercise 4 (**$R^2$ from the explained sum of squares) Consider a [simple linear regression](correlation-regression.llms.md#def-linear-regression) whose [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$ are positive.
>
> Express the [coefficient of determination](#def-r-squared) $R^2$ of the [OLS](correlation-regression.llms.md#def-ols) fit in terms of the [explained sum of squares](#def-explained-sum-of-squares) and the [total sum of squares](#def-tss).

> **NOTE:**
>
> *Solution 4*. By [Theorem 1](#thm-tss-decomposition):
>
> $$\begin{aligned}
> R^2
> &= 1 - \frac{\operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(definition of $R^2$)}\\
> &= \frac{\operatorname{TSS}}{\operatorname{TSS}} - \frac{\operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(write 1 as a quotient)}\\
> &= \frac{\operatorname{TSS}- \operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(subtract the quotients)}\\
> &= \frac{\operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(the TSS is the ESS plus the RSS)}
> \end{aligned}
> \tag{11}$$

> **NOTE:**
>
> **Corollary 1 (**$R^2$ is the explained share of the total sum of squares) For the [OLS](correlation-regression.llms.md#def-ols) fit of a [simple linear regression](correlation-regression.llms.md#def-linear-regression) with positive [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$, the [coefficient of determination](#def-r-squared) $R^2$ is the [explained sum of squares](#def-explained-sum-of-squares) divided by the [total sum of squares](#def-tss):
>
> $$R^2 = \frac{\operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}.
> \tag{12}$$

> **NOTE:**
>
> *Proof*. By [Theorem 1](#thm-tss-decomposition):
>
> $$\begin{aligned}
> R^2
> &= 1 - \frac{\operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(definition of $R^2$)}\\
> &= \frac{\operatorname{TSS}}{\operatorname{TSS}} - \frac{\operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(write 1 as a quotient)}\\
> &= \frac{\operatorname{TSS}- \operatorname{RSS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(subtract the quotients)}\\
> &= \frac{\operatorname{ESS}(\hat{\beta}_{0}, \hat{\beta}_{x})}{\operatorname{TSS}}
> && \text{(the TSS is the ESS plus the RSS)}
> \end{aligned}
> \tag{13}$$

> **NOTE:**
>
> **Exercise 5 (**$R^2$ and the correlation) Let the [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$ be positive.
>
> Express the [coefficient of determination](#def-r-squared) $R^2$ of the OLS fit in terms of the [Pearson correlation coefficient](exploratory-descriptive.llms.md#def-pearson-r) $r$, using [Exercise 1](#exr-rss-ols-fit).

> **NOTE:**
>
> *Solution 5*.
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
> **Exercise 6 (Range of the coefficient of determination)** Let the [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$ be positive.
>
> Show that the [coefficient of determination](#def-r-squared) of the [OLS](correlation-regression.llms.md#def-ols) fit is in $[0, 1]$, using [Exercise 5](#exr-r-squared-slr).

> **NOTE:**
>
> *Solution 6*. By [Exercise 5](#exr-r-squared-slr), the [coefficient of determination](#def-r-squared) is the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the [Pearson correlation coefficient](exploratory-descriptive.llms.md#def-pearson-r). That coefficient is in $[-1, 1]$ ([range of the correlation coefficient](exploratory-descriptive.llms.md#thm-pearson-r-range)), so its square is at most 1. A square is never negative, so the coefficient of determination is in $[0, 1]$.

> **NOTE:**
>
> **Theorem 2 (**$R^2$ of a simple linear regression) For the OLS fit of a simple linear regression, with positive [centered sums of squares](correlation-regression.llms.md#def-centered-sums) $S_{xx}$ and $S_{yy}$, $R^2$ is the square of the [Pearson correlation coefficient](exploratory-descriptive.llms.md#def-pearson-r) $r$ of the $x_i$ and $y_i$, and so lies between 0 and 1:
>
> $$\begin{aligned}
> R^2 &= r^2, &
> 0 \le R^2 &\le 1.
> \end{aligned}$$

> **NOTE:**
>
> *Proof*. The solution to [Exercise 5](#exr-r-squared-slr) proves the first statement, using [Lemma 1](#lem-rss-ols-fit), and the solution to [Exercise 6](#exr-r-squared-range) proves the second.

> **NOTE:**
>
> **Example 3 (**$R^2$ for the regression of glucose on BMI in HERS) For the [fit of glucose on BMI](correlation-regression.llms.md#exm-hers-slr), $R^2$ computed from [Definition 3](#def-r-squared), the square of the Pearson correlation, and [`lm()`](https://rdrr.io/r/stats/lm.html)’s value agree:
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
> BMI accounts for only about 7% of the variation in baseline fasting glucose. [Figure 2](#fig-hers-r-squared) shows why: the [residuals](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-residual) of the [OLS](correlation-regression.llms.md#def-ols) line are spread almost as widely as the [deviations from the mean](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean).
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
> > [![](r-squared-nested-models_files/figure-html/unnamed-chunk-2-1.png)](r-squared-nested-models_files/figure-html/unnamed-chunk-2-1.png "Figure 2: Deviations of fasting glucose in HERS from its mean and from the OLS line, by BMI. The squares of the deviations on the left add up to the TSS, and those on the right to the RSS.")
> >
> > Figure 2: [Deviations](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) of fasting glucose in HERS from its mean and from the [OLS](correlation-regression.llms.md#def-ols) line, by BMI. The [squares](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the deviations on the left add up to the [TSS](#def-tss), and those on the right to the [RSS](correlation-regression.llms.md#def-rss).

> **NOTE:**
>
> **Example 4 (The three sums of squares for glucose and BMI in HERS)** Consider the [fit of glucose on BMI](correlation-regression.llms.md#exm-hers-slr). We compute three [sums](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) from their definitions:
>
> - the [total sum of squares](#def-tss)
> - the [explained sum of squares](#def-explained-sum-of-squares)
> - the [residual sum of squares](correlation-regression.llms.md#def-rss)
>
> We then compare the first with the sum of the other two:
>
> Show code
>
> ``` downlit
> glucose_fit <- lm(glucose ~ BMI, data = hers)
> sums_data <- broom::augment(glucose_fit) |>
>   dplyr::mutate(explained = .fitted - mean(glucose))
>
> hers_sums <- sums_data |>
>   dplyr::summarise(
>     TSS = sum((glucose - mean(glucose))^2),
>     ESS = sum(explained^2),
>     RSS = sum((glucose - .fitted)^2)
>   ) |>
>   dplyr::mutate(`ESS + RSS` = ESS + RSS, `ESS / TSS` = ESS / TSS)
> hers_sums
> ```
>
> [The share `ESS / TSS` is](#cor-r-squared-explained) $R^2$. The computed share matches the $R^2$ of [Example 3](#exm-hers-r-squared). [Figure 3](#fig-hers-explained-differences) shows the differences in the [ESS](#def-explained-sum-of-squares). Its vertical scale is the one that [Figure 2](#fig-hers-r-squared) uses for the differences in the [TSS](#def-tss) and the [RSS](correlation-regression.llms.md#def-rss).
>
> Code: plot the fitted values minus the mean glucose
>
> ``` downlit
> residual_range <- range(glucose_fit$residuals)
> sums_data |>
>   dplyr::rename(
>     `BMI (kg/m^2)` = BMI,
>     `Fitted value minus mean (mg/dL)` = explained
>   ) |>
>   ggplot2::ggplot() +
>   ggplot2::aes(
>     x = `BMI (kg/m^2)`,
>     y = `Fitted value minus mean (mg/dL)`
>   ) +
>   ggplot2::geom_point(alpha = 0.2) +
>   ggplot2::geom_hline(yintercept = 0, color = "firebrick") +
>   ggplot2::expand_limits(y = residual_range)
> ```
>
> > **NOTE:**
> >
> > [![Scatterplot of the fitted value minus the mean against BMI. The points lie on a straight line that rises from about -24 mg/dL at a BMI of 15 to 47 mg/dL at a BMI of 54, on a vertical axis from about -95 to 205 mg/dL.](r-squared-nested-models_files/figure-html/fig-hers-explained-differences-1.png)](r-squared-nested-models_files/figure-html/fig-hers-explained-differences-1.png "Figure 3: Fitted value of fasting glucose minus mean glucose, by BMI, for the HERS participants with a BMI measurement. The horizontal line marks a difference of zero. The differences stay much closer to zero than the residuals do.")
> >
> > Figure 3: Fitted value of fasting glucose minus mean glucose, by BMI, for the HERS participants with a BMI measurement. The horizontal line marks a difference of zero. The differences stay much closer to zero than the residuals do.

> **NOTE:**
>
> - Hogg et al. [\[6, Sec. 7.6\]](#ref-hoggtanis2015), pp. 344–352 covers more regression.
> - Rice [\[7, Sec. 14.2.2\]](#ref-rice2007mathematical), pp. 550–559 covers assessing the fit of a regression line.

# 3 Comparing nested regression models

> **NOTE:**
>
> **Definition 4 (Nested linear regression models)** Let a [linear regression model](correlation-regression.llms.md#def-linear-regression) have $p$ features and an [intercept](correlation-regression.llms.md#def-slr-intercept). A second linear regression model is **nested** in it if it uses the same outcome and the same observations and is the special case in which $q$ of the $p$ coefficients equal $0$. The first model is the *larger* model, and the second is the *smaller* model; the smaller model has $p - q$ features.
>
> Source: Vittinghoff et al. [\[1, Sec. 4.3\]](#ref-vittinghoff2e).

> **NOTE:**
>
> **Example 5 (Nested models for fasting glucose in HERS)** In the HERS data, take the linear regression of `glucose` on `BMI` as the smaller model. The [larger model](#def-nested-regression-models) adds `age` and `exercise`, so $q = 2$:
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
> The smaller model sets $\beta_{\text{age}} = \beta_{\text{exercise}} = 0$ in the larger one. [Figure 4](#fig-hers-nested-models) draws both fits.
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
> > [![Three rising lines of mean glucose against BMI, close together. In the larger model, the line for participants who exercise runs about 3 mg/dL below the parallel line for those who do not. The line of the smaller model is slightly steeper and starts between them.](r-squared-nested-models_files/figure-html/hers-nested-models-lines-1.png)](r-squared-nested-models_files/figure-html/hers-nested-models-lines-1.png "Figure 4: Mean fasting glucose against body mass index in the two models for HERS. The larger model has one line for participants who exercise and one for those who do not, both drawn at the mean age.")
> >
> > Figure 4: Mean fasting glucose against body mass index in the two models for HERS. The [larger model](#def-nested-regression-models) has one line for participants who exercise and one for those who do not, both drawn at the mean age.

> **NOTE:**
>
> **Definition 5 (Partial F-test)** Let a smaller [linear regression model](correlation-regression.llms.md#def-linear-regression) be [nested](#def-nested-regression-models) in a [larger model](#def-nested-regression-models) with $p$ features, so that they differ by $q$ coefficients, and let both be fitted by [ordinary least squares](correlation-regression.llms.md#def-ols) to $n$ observations. Write $\text{RSS}_0$ and $\text{RSS}_1$ for the [residual sums of squares](correlation-regression.llms.md#def-rss) of the smaller and the larger fit. The **partial F-test** of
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
> Source: [\[1, Sec. 4.3\]](#ref-vittinghoff2e), [\[8, Sec. 6.3\]](#ref-dobson4e), [\[9\]](#ref-wikipedia_f_test), [\[10\]](#ref-wiktionary_partial).

> **NOTE:**
>
> **Theorem 3 (Null distribution of the partial F statistic)** Let the errors of the [larger model](#def-nested-regression-models) be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and Gaussian with mean $0$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). If $H_0$ of [Definition 5](#def-partial-f-test) holds, then $F$ has the $F_{q,\, n-p-1}$ distribution for every number of observations $n > p + 1$.
>
> Source: Vittinghoff et al. [\[1, Sec. 4.3\]](#ref-vittinghoff2e).

> **NOTE:**
>
> *Proof*. Under $H_0$, $(\text{RSS}_0 - \text{RSS}_1) / \sigma^2$ has the $\chi^2_q$ distribution and $\text{RSS}_1 / \sigma^2$ has the $\chi^2_{n-p-1}$ distribution, where $\sigma^2$ is the error [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). The two are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), because $\text{RSS}_1$ is the squared length of the part of the [outcome vector](model-validation.llms.md#def-outcome-vector) orthogonal to the [larger model](#def-nested-regression-models)’s [fitted values](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-fitted-value), while $\text{RSS}_0 - \text{RSS}_1$ is the squared length of the part in the larger model but orthogonal to the smaller one. Dividing each by its degrees of freedom, $\sigma^2$ cancels from the [quotient](https://morrison-lab.github.io/mds/algebra-basics.html#def-quotient). A [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) of independent scaled chi-squares [has an F-distribution](inference.llms.md#thm-f-ratio), so the [statistic](sufficiency.llms.md#def-statistic) has the stated distribution.

> **NOTE:**
>
> **Example 6 (Partial F-test of age and exercise in HERS)** For the models of [Example 5](#exm-hers-nested-models), [`anova()`](https://rdrr.io/r/stats/anova.html) gives the [partial F-test](#def-partial-f-test):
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
- [Definition 2 (Explained sum of squares)](#def-explained-sum-of-squares)
- [Definition 3 (Coefficient of determination)](#def-r-squared)
- [Definition 4 (Nested linear regression models)](#def-nested-regression-models)
- [Definition 5 (Partial F-test)](#def-partial-f-test)

# References

\[1\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

\[2\]

Wikipedia contributors, “Total sum of squares — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Total_sum_of_squares>

\[3\]

Wikipedia contributors, “Explained sum of squares — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Explained_sum_of_squares>

\[4\]

Wikipedia contributors, “Residual sum of squares — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Residual_sum_of_squares>

\[5\]

Wikipedia contributors, “Coefficient of determination — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Coefficient_of_determination>

\[6\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[7\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[8\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[9\]

Wikipedia contributors, “F-test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/F-test>

\[10\]

Wiktionary contributors, “Partial — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/partial>

Back to top
