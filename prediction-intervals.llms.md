# Prediction Intervals

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 00:45:19 (PST)

# 1 Covering the next observation

> **NOTE:**
>
> **Definition 1 (Prediction interval)**
>
> A $100(1-\alpha)\%$ **prediction interval** for a future [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $Y_{*}$ is a pair of [statistics](sufficiency.llms.md#def-statistic) $L\le U$ computed from the observed [data](model-validation.llms.md#def-data-set), such that the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) from $L$ to $U$ contains $Y_{*}$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $1 - \alpha$ [\[1\]](#ref-wikipedia_prediction_interval):
>
> $${\Pr\mathopen{}\left(Y_{*}\in \mathopen{}\left[L, U\right]\mathclose{}\right)\mathclose{}} = 1 - \alpha
> \tag{1}$$
>
> The probability is over both the observed data and $Y_{*}$.

> **NOTE:**
>
> **Example 1 (Prediction interval when the distribution is known)** Suppose $Y_{*}$ is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with a known [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ and a known [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) $\sigma$. Let ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \approx 1.96$ be the $0.975$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal). Then $\mu\pm {\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \sigma$ is a 95% [prediction interval](#def-prediction-interval) for $Y_{*}$. Its ends need no [data](model-validation.llms.md#def-data-set), because nothing has to be [estimated](estimation.llms.md#def-estimate). [Figure 1](#fig-prediction-interval-known) shows one with mean $226$ mg/dL and standard deviation $43$ mg/dL, about the values for cholesterol in the WCGS. The rest of this page is about [distributions](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) that are not fully known.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > known_density <- tibble::tibble(chol = 80:372) |>
> >   dplyr::mutate(density = dnorm(chol, mean = 226, sd = 43)) |>
> >   labelled::set_variable_labels(
> >     chol = "Cholesterol (mg/dL)",
> >     density = "Density (per mg/dL)"
> >   )
> > inside_known <- known_density |>
> >   dplyr::filter(abs(chol - 226) <= qnorm(0.975) * 43)
> >
> > known_density |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = chol, y = density) +
> >   ggplot2::geom_area(data = inside_known, fill = "steelblue", alpha = 0.3) +
> >   ggplot2::geom_line() +
> >   ggplot2::annotate("text", x = 226, y = 0.004, label = "95%", size = 6)
> > ```
> >
> > [![A bell curve centered at 226 mg/dL. The area under it between about 142 and 310 mg/dL is shaded and labeled 95%, which leaves a thin tail on each side.](prediction-intervals_files/figure-html/prediction-interval-known-plot-1.png)](prediction-intervals_files/figure-html/prediction-interval-known-plot-1.png "Figure 1: A Gaussian density for the next man’s cholesterol, with the 95% prediction interval shaded.")
> >
> > Figure 1: A [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal) for the next man’s cholesterol, with the 95% [prediction interval](#def-prediction-interval) shaded.

> **NOTE:**
>
> *Remark 1* (Prediction intervals versus confidence intervals). A [confidence interval](inference.llms.md#def-confidence-interval) covers a fixed parameter, such as the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$, while a [prediction interval](#def-prediction-interval) covers a random quantity, such as the next [observation](exploratory-descriptive.llms.md#def-observation). A confidence interval for the mean cholesterol of a [population](exploratory-descriptive.llms.md#def-population) says nothing direct about one man’s cholesterol, because men differ from the mean of their population. The same contrast holds in regression, between [a confidence interval for the mean response](linear-regression-inference.llms.md#def-mean-confidence-interval) and [a prediction interval for one new response](linear-regression-inference.llms.md#def-regression-prediction-interval).

> **NOTE:**
>
> Stats with Brian [\[2\]](#ref-statswithbrian_videos) compares [prediction intervals with confidence intervals](https://www.youtube.com/watch?v=nA0BnTm_bU0).

# 2 Gaussian observations with a known variance

> **NOTE:**
>
> **Theorem 1 (The interval built from a Gaussian quantile is a prediction interval when the variance is known)** Take $n+ m$ [observations](exploratory-descriptive.llms.md#def-observation) that are all [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with the same [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$. Let ${\bar{Y}}$ be the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the first $n$, and let ${\bar{Y_{*}}}$ be the sample mean of the other $m$. Suppose the variance $\sigma^2$ is known, and let ${\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}}$ be the $1 - \alpha/2$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal). Then the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) with center ${\bar{Y}}$ and [half-width](inference.llms.md#def-margin-error) ${\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \sigma\sqrt{\frac{1}{m} + \frac{1}{n}}$, written as its center plus or minus its half-width, contains ${\bar{Y_{*}}}$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $1 - \alpha$:
>
> $${\Pr\mathopen{}\left({\bar{Y_{*}}} \in {\bar{Y}} \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \sigma\sqrt{\frac{1}{m} + \frac{1}{n}}\right)\mathclose{}} = 1 - \alpha
> \tag{2}$$

> **NOTE:**
>
> *Proof*. The [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the first $n$ [observations](exploratory-descriptive.llms.md#def-observation) and that of the other $m$ are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), so the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of their difference is:
>
> $$\begin{aligned}
> {\operatorname{Var}\mathopen{}\left({\bar{Y_{*}}} - {\bar{Y}}\right)\mathclose{}}
> &= {\operatorname{Var}\mathopen{}\left({\bar{Y_{*}}}\right)\mathclose{}} + {\operatorname{Var}\mathopen{}\left({\bar{Y}}\right)\mathclose{}}
> && \text{(independence)} \\
> &= \frac{\sigma^2}{m} + \frac{\sigma^2}{n}
> && \text{(variance of a sample mean)} \\
> &= \sigma^2\mathopen{}\left(\frac{1}{m} + \frac{1}{n}\right)\mathclose{}
> && \text{(factor out } \sigma^2\text{)}
> \end{aligned}
> \tag{3}$$
>
> Both sample means have [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$, so their difference has mean $0$. The difference is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), because it is a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of multiples of independent Gaussian variables. Dividing it by its [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) gives a [standard Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) variable:
>
> $$Z= \frac{{\bar{Y_{*}}} - {\bar{Y}}}{\sigma\sqrt{\frac{1}{m} + \frac{1}{n}}}
> \tag{4}$$
>
> The standard Gaussian density is symmetric about $0$, so $Z$ is within ${\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}}$ of $0$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $1 - \alpha$:
>
> $$\begin{aligned}
> 1 - \alpha
> &= {\Pr\mathopen{}\left(Z\in 0 \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}}\right)\mathclose{}}
> && \text{(symmetry)} \\
> &= {\Pr\mathopen{}\left({\bar{Y_{*}}} - {\bar{Y}} \in 0 \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \sigma\sqrt{\frac{1}{m} + \frac{1}{n}}\right)\mathclose{}}
> && \text{(multiply)} \\
> &= {\Pr\mathopen{}\left({\bar{Y_{*}}} \in {\bar{Y}} \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \sigma\sqrt{\frac{1}{m} + \frac{1}{n}}\right)\mathclose{}}
> && \text{(add } {\bar{Y}} \text{)}
> \end{aligned}
> \tag{5}$$

> **NOTE:**
>
> **Example 2 (More data cannot shrink a prediction interval to zero)** Suppose cholesterol in a [population](exploratory-descriptive.llms.md#def-population) is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with a known [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) of $40$ mg/dL, and [predict](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction) one new man, so $m= 1$. [Figure 2](#fig-interval-half-widths) compares the [half-width](inference.llms.md#def-margin-error) of the 95% [prediction interval](#def-prediction-interval) in [Theorem 1](#thm-prediction-interval-known-variance) with the half-width of the 95% [confidence interval](inference.llms.md#def-confidence-interval) for the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation), ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \sigma/ \sqrt{n}$, where ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}}$ is the $0.975$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal). The prediction interval is the wider of the two at every $n$, because the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) behind it has the extra term $\sigma^2/ m$, the variance of the new [sample mean](exploratory-descriptive.llms.md#def-sample-mean). As $n$ grows, the half-width of the prediction interval falls toward ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \sigma\approx 78.4$ mg/dL, and that of the confidence interval falls toward $0$. More men narrow the confidence interval for the mean, but they do not make one new man’s cholesterol any less variable. For the sample mean of $m$ new men, the half-width of the prediction interval falls toward ${\mathbb{Q}\mathopen{}\left(0.975\right)\mathclose{}} \, \sigma/ \sqrt{m}$ instead.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > half_widths <- tibble::tibble(n = 2:1000) |>
> >   dplyr::mutate(
> >     `Prediction interval, one new man` = qnorm(0.975) * 40 * sqrt(1 + 1 / n),
> >     `Confidence interval, mean` = qnorm(0.975) * 40 * sqrt(1 / n)
> >   ) |>
> >   tidyr::pivot_longer(
> >     cols = -n,
> >     names_to = "Interval",
> >     values_to = "half_width"
> >   ) |>
> >   labelled::set_variable_labels(
> >     n = "Sample size (men, log scale)",
> >     half_width = "Half-width (mg/dL)"
> >   )
> >
> > half_widths |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = n, y = half_width, colour = Interval, linetype = Interval) +
> >   ggplot2::geom_hline(
> >     yintercept = qnorm(0.975) * 40,
> >     linetype = "dashed",
> >     colour = "grey50"
> >   ) +
> >   ggplot2::geom_line(linewidth = 1) +
> >   ggplot2::scale_x_log10() +
> >   ggplot2::expand_limits(y = 0) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Two falling curves of interval half-width against sample size, on a logarithmic horizontal axis from 2 to 1000. The prediction interval's curve levels off at a dashed line near 78 mg/dL. The confidence interval's curve falls from about 55 toward 0.](prediction-intervals_files/figure-html/interval-half-widths-plot-1.png)](prediction-intervals_files/figure-html/interval-half-widths-plot-1.png "Figure 2: Half-widths of the 95% prediction interval for one new man’s cholesterol and of the 95% confidence interval for the mean, by sample size. The dashed line is the prediction interval’s limit.")
> >
> > Figure 2: [Half-widths](inference.llms.md#def-margin-error) of the 95% [prediction interval](#def-prediction-interval) for one new man’s cholesterol and of the 95% [confidence interval](inference.llms.md#def-confidence-interval) for the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation), by [sample](exploratory-descriptive.llms.md#def-sample) size. The dashed line is the prediction interval’s [limit](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-limit).

# 3 Gaussian observations with an unknown variance

> **NOTE:**
>
> **Theorem 2 (The interval built from a t quantile is a prediction interval when the variance is estimated)** Take $n+ m$ [observations](exploratory-descriptive.llms.md#def-observation) that are all [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with the same [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$. Let ${\bar{Y}}$ be the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the first $n$, and let ${\bar{Y_{*}}}$ be the sample mean of the other $m$. Suppose the first group has at least two observations, $n\ge 2$. Let $\hat{\sigma}^2$ be the [sample variance](exploratory-descriptive.llms.md#def-sample-variance) of the first $n$ observations, and let ${\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}}$ be the $1 - \alpha/2$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the [t-distribution](inference.llms.md#def-t-dist) with $n- 1$ degrees of freedom. Then the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) with center ${\bar{Y}}$ and [half-width](inference.llms.md#def-margin-error) ${\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \hat{\sigma}\sqrt{\frac{1}{m} + \frac{1}{n}}$, written as its center plus or minus its half-width, contains ${\bar{Y_{*}}}$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $1 - \alpha$:
>
> $${\Pr\mathopen{}\left({\bar{Y_{*}}} \in {\bar{Y}} \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \hat{\sigma}\sqrt{\frac{1}{m} + \frac{1}{n}}\right)\mathclose{}} = 1 - \alpha
> \tag{6}$$

> **NOTE:**
>
> *Proof*. The proof of [Theorem 1](#thm-prediction-interval-known-variance) shows that the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $Z$ defined next has the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal):
>
> $$Z= \frac{{\bar{Y_{*}}} - {\bar{Y}}}{\sigma\sqrt{\frac{1}{m} + \frac{1}{n}}}
> \tag{7}$$
>
> For a [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) sample, $V= {\mathopen{}\left(n - 1\right)\mathclose{}} \hat{\sigma}^2/ \sigma^2$ has the [chi-square distribution](inference.llms.md#def-chi-square-dist) with $n- 1$ degrees of freedom and is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of ${\bar{Y}}$ [\[3, Sec. 5.5\]](#ref-hoggtanis2015). The other $m$ [observations](exploratory-descriptive.llms.md#def-observation) are independent of the first $n$, so $V$ is independent of the pair $\mathopen{}\left({\bar{Y}}, {\bar{Y_{*}}}\right)\mathclose{}$, and so of $Z$. Then [the t-ratio theorem](inference.llms.md#thm-t-ratio) gives a ratio with the $\operatorname{t}_{n- 1}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution):
>
> $$\begin{aligned}
> \frac{Z}{\sqrt{V/ {\mathopen{}\left(n - 1\right)\mathclose{}}}}
> &= \frac{Z}{\sqrt{\hat{\sigma}^2/ \sigma^2}}
> && \text{(substitute } V\text{)} \\
> &= \frac{Z}{\hat{\sigma}/ \sigma}
> && \text{(take the square root)} \\
> &= \frac{\mathopen{}\left({\bar{Y_{*}}} - {\bar{Y}}\right)\mathclose{} / \mathopen{}\left(\sigma\sqrt{\frac{1}{m} + \frac{1}{n}}\right)\mathclose{}}{\hat{\sigma}/ \sigma}
> && \text{(substitute } Z\text{)} \\
> &= \frac{{\bar{Y_{*}}} - {\bar{Y}}}{\hat{\sigma}\sqrt{\frac{1}{m} + \frac{1}{n}}}
> && \text{(multiply top and bottom by } \sigma\text{)}
> \end{aligned}
> \tag{8}$$
>
> The $\operatorname{t}_{n- 1}$ density is symmetric about $0$, so this ratio is within ${\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}}$ of $0$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $1 - \alpha$:
>
> $$\begin{aligned}
> 1 - \alpha
> &= {\Pr\mathopen{}\left(\frac{{\bar{Y_{*}}} - {\bar{Y}}}{\hat{\sigma}\sqrt{\frac{1}{m} + \frac{1}{n}}} \in 0 \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}}\right)\mathclose{}}
> && \text{(symmetry)} \\
> &= {\Pr\mathopen{}\left({\bar{Y_{*}}} - {\bar{Y}} \in 0 \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \hat{\sigma}\sqrt{\frac{1}{m} + \frac{1}{n}}\right)\mathclose{}}
> && \text{(multiply)} \\
> &= {\Pr\mathopen{}\left({\bar{Y_{*}}} \in {\bar{Y}} \pm {\mathbb{Q}\mathopen{}\left(1 - \alpha/2\right)\mathclose{}} \, \hat{\sigma}\sqrt{\frac{1}{m} + \frac{1}{n}}\right)\mathclose{}}
> && \text{(add } {\bar{Y}} \text{)}
> \end{aligned}
> \tag{9}$$

> **NOTE:**
>
> **Example 3 (Prediction interval for one man’s cholesterol in the WCGS)** Take a [random sample](exploratory-descriptive.llms.md#def-random-sample) of $25$ men with a cholesterol measurement from the WCGS, and compute the 95% [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) of [Theorem 2](#thm-prediction-interval-unknown-variance) for one new man, with $m= 1$:
>
> Show code
>
> ``` downlit
> cholesterol <- rmb::wcgs |>
>   dplyr::filter(!is.na(chol)) |>
>   dplyr::select(id, chol)
> sampled_men <- cholesterol |>
>   dplyr::slice_sample(n = 25) |>
>   withr::with_seed(seed = 146)
> chol_interval <- sampled_men |>
>   dplyr::summarize(
>     n = dplyr::n(),
>     mean = mean(chol),
>     sd = sd(chol),
>     half_width = qt(0.975, df = n - 1) * sd * sqrt(1 + 1 / n),
>     lower = mean - half_width,
>     upper = mean + half_width
>   )
> other_men <- cholesterol |>
>   dplyr::anti_join(sampled_men, by = "id") |>
>   dplyr::mutate(
>     caught = dplyr::between(chol, chol_interval$lower, chol_interval$upper)
>   )
> chol_interval
> ```
>
> The [prediction interval](#def-prediction-interval) runs from 146 to 304 mg/dL. It contains 93.5% of the 3117 other men ([Figure 3](#fig-prediction-interval-wcgs)). That share varies from one [sample](exploratory-descriptive.llms.md#def-sample) of $25$ men to the next, and the $95\%$ of [Theorem 2](#thm-prediction-interval-unknown-variance) is its average over samples from a [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [population](exploratory-descriptive.llms.md#def-population). Cholesterol in the WCGS is only approximately Gaussian: its right tail is longer, and one man’s value is 645 mg/dL.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > other_men_plot <- other_men |>
> >   dplyr::mutate(bar_center = 10 * floor(chol / 10) + 5) |>
> >   dplyr::count(bar_center, name = "men") |>
> >   labelled::set_variable_labels(
> >     bar_center = "Cholesterol (mg/dL)",
> >     men = "Number of men"
> >   )
> >
> > other_men_plot |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = bar_center, y = men) +
> >   ggplot2::annotate(
> >     "rect",
> >     xmin = chol_interval$lower,
> >     xmax = chol_interval$upper,
> >     ymin = 0,
> >     ymax = Inf,
> >     fill = "steelblue",
> >     alpha = 0.2
> >   ) +
> >   ggplot2::geom_col(width = 10, fill = "grey40", colour = "white") +
> >   ggplot2::geom_vline(xintercept = chol_interval$mean, colour = "steelblue")
> > ```
> >
> > [![Histogram of cholesterol for the WCGS men who were not sampled, with a single peak near 220 mg/dL and a longer right tail. Bars inside the shaded prediction interval hold most of the men. A few bars lie outside it on each side.](prediction-intervals_files/figure-html/prediction-interval-wcgs-plot-1.png)](prediction-intervals_files/figure-html/prediction-interval-wcgs-plot-1.png "Figure 3: Cholesterol of the 3117 WCGS men who were not sampled. The band is the 95% prediction interval computed from the 25 sampled men, and the line is their mean. The bars are 10 mg/dL wide, about a quarter of the men’s standard deviation, because that is narrow enough to show the tail and wide enough to give a smooth outline.")
> >
> > Figure 3: Cholesterol of the 3117 WCGS men who were not sampled. The band is the 95% [prediction interval](#def-prediction-interval) computed from the $25$ sampled men, and the line is their [mean](exploratory-descriptive.llms.md#def-sample-mean). The bars are $10$ mg/dL wide, about a quarter of the men’s [standard deviation](exploratory-descriptive.llms.md#def-sample-sd), because that is narrow enough to show the tail and wide enough to give a smooth outline.

# 4 Observations from any continuous distribution

> **NOTE:**
>
> **Theorem 3 (The interval from the smallest to the largest observation is a prediction interval for the next one)** Let $Y_1, \ldots, Y_n$ and $Y_{*}$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the same [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution). Then the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) from the [smallest](https://morrison-lab.github.io/mds/algebra-basics.html#def-minimum) to the [largest](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) of the first $n$ [observations](exploratory-descriptive.llms.md#def-observation) contains $Y_{*}$ with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability):
>
> $${\Pr\mathopen{}\left(Y_{*}\in \mathopen{}\left[\min_{i} Y_{i}, \, \max_{i} Y_{i}\right]\mathclose{}\right)\mathclose{}} = \frac{n- 1}{n+ 1}
> \tag{10}$$
>
> Source: Wikipedia contributors [\[1\]](#ref-wikipedia_prediction_interval).

> **NOTE:**
>
> *Proof*. The [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) is [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), so with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one no two of the $n+ 1$ variables are equal. They are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) with the same distribution, so each of them is equally likely to be the smallest, and equally likely to be the largest:
>
> $${\Pr\mathopen{}\left(Y_{*}< \min_{i} Y_{i}\right)\mathclose{}} = {\Pr\mathopen{}\left(Y_{*}> \max_{i} Y_{i}\right)\mathclose{}} = \frac{1}{n+ 1}
> \tag{11}$$
>
> $Y_{*}$ cannot be both the smallest and the largest, so the two probabilities add:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(Y_{*}\in \mathopen{}\left[\min_{i} Y_{i}, \, \max_{i} Y_{i}\right]\mathclose{}\right)\mathclose{}}
> &= 1 - {\Pr\mathopen{}\left(Y_{*}< \min_{i} Y_{i}\right)\mathclose{}} - {\Pr\mathopen{}\left(Y_{*}> \max_{i} Y_{i}\right)\mathclose{}}
> && \text{(complement)} \\
> &= 1 - \frac{1}{n+ 1} - \frac{1}{n+ 1}
> && \text{(substitute)} \\
> &= \frac{n- 1}{n+ 1}
> && \text{(subtract)}
> \end{aligned}
> \tag{12}$$

> **NOTE:**
>
> **Example 4 (The lowest and highest of 39 cholesterol values are the ends of a 95% prediction interval)** With $n= 39$ [observations](exploratory-descriptive.llms.md#def-observation), [Theorem 3](#thm-prediction-interval-range) gives the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $38/40 = 0.95$. So the lowest and highest cholesterol of a [random sample](exploratory-descriptive.llms.md#def-random-sample) of $39$ WCGS men are the ends of a 95% [prediction interval](#def-prediction-interval), with no assumption that cholesterol is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal):
>
> Show code
>
> ``` downlit
> cholesterol <- rmb::wcgs |>
>   dplyr::filter(!is.na(chol)) |>
>   dplyr::select(id, chol)
> range_men <- cholesterol |>
>   dplyr::slice_sample(n = 39) |>
>   withr::with_seed(seed = 146)
> range_interval <- range_men |>
>   dplyr::summarize(lower = min(chol), upper = max(chol))
> other_range_men <- cholesterol |>
>   dplyr::anti_join(range_men, by = "id") |>
>   dplyr::mutate(
>     caught = dplyr::between(chol, range_interval$lower, range_interval$upper)
>   )
> range_interval
> ```
>
> The [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) contains 89.6% of the 3103 other men. This share comes from one [sample](exploratory-descriptive.llms.md#def-sample), and the $95\%$ is the average over samples.
>
> Each end is one man’s value ([Figure 4](#fig-prediction-interval-range)), so a single unusual man in the sample moves it. The $95\%$ is also slightly approximate, because cholesterol is recorded in whole mg/dL, and so is not exactly [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > range_plot <- range_men |>
> >   dplyr::mutate(
> >     Man = dplyr::if_else(
> >       chol %in% range(chol),
> >       "Lowest or highest",
> >       "In between"
> >     )
> >   ) |>
> >   labelled::set_variable_labels(chol = "Cholesterol (mg/dL)")
> >
> > dot_spread <- ggplot2::position_jitter(width = 0, height = 0.3, seed = 146)
> > dot_colours <- c("grey30", "firebrick")
> > strip_limits <- c(-0.5, 0.5)
> >
> > range_plot |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = chol, y = 0, colour = Man, shape = Man) +
> >   ggplot2::annotate(
> >     "rect",
> >     xmin = range_interval$lower,
> >     xmax = range_interval$upper,
> >     ymin = -Inf,
> >     ymax = Inf,
> >     fill = "steelblue",
> >     alpha = 0.2
> >   ) +
> >   ggplot2::geom_point(size = 2.5, position = dot_spread) +
> >   ggplot2::scale_colour_manual(values = dot_colours) +
> >   ggplot2::scale_y_continuous(
> >     name = NULL,
> >     breaks = NULL,
> >     limits = strip_limits
> >   ) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![One dot for each of 39 men along a cholesterol axis. The dots are densest near 230 mg/dL. The lowest and highest dots are red triangles at the two ends of a shaded band.](prediction-intervals_files/figure-html/prediction-interval-range-plot-1.png)](prediction-intervals_files/figure-html/prediction-interval-range-plot-1.png "Figure 4: Cholesterol of the 39 sampled men, spread vertically so that the dots do not overlap. The band is the 95% prediction interval of Theorem 3.")
> >
> > Figure 4: Cholesterol of the $39$ sampled men, spread vertically so that the dots do not overlap. The band is the 95% [prediction interval](#def-prediction-interval) of [Theorem 3](#thm-prediction-interval-range).

> **NOTE:**
>
> **Exercise 1 (Sample size for a 99% prediction interval)** A laboratory measures a quantity with a [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution). It wants the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) from the lowest to the highest value in a [random sample](exploratory-descriptive.llms.md#def-random-sample) of healthy adults to be a 99% [prediction interval](#def-prediction-interval) for the next healthy adult.
>
> Find the smallest [sample](exploratory-descriptive.llms.md#def-sample) size that is enough.

> **NOTE:**
>
> *Solution 1*. Set the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) in [Theorem 3](#thm-prediction-interval-range) to $0.99$ and solve for $n$:
>
> $$\begin{aligned}
> \frac{n- 1}{n+ 1} &= 0.99
> && \text{(set equal to } 0.99 \text{)} \\
> n- 1 &= 0.99 n+ 0.99
> && \text{(multiply by } n+ 1 \text{)} \\
> 0.01 n&= 1.99
> && \text{(collect terms)} \\
> n&= 199
> && \text{(divide by } 0.01 \text{)}
> \end{aligned}
> \tag{13}$$
>
> The probability rises with $n$, so $199$ adults are the fewest that are enough.

# 5 Further reading

- [Lecture 17](https://artowen.su.domains/courses/305a-2627/lec17_quantileregression.pdf) of [Art Owen](https://artowen.su.domains/)’s [Stanford STATS 305A notes](https://artowen.su.domains/courses/305a-2627/) covers [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) regression. It also shows how conformal prediction adjusts [prediction intervals](#def-prediction-interval) built from two quantile regressions, so that a [new observation](https://morrison-lab.github.io/pds/loss-risk.html#def-new-observation) falls inside with at least the chosen [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) when the observed [data](model-validation.llms.md#def-data-set) and the new observation are [exchangeable](permutation-tests.llms.md#def-exchangeable).

# Definitions on this page

- [Definition 1 (Prediction interval)](#def-prediction-interval)

# References

\[1\]

Wikipedia contributors, “Prediction interval — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Prediction_interval>

\[2\]

Stats with Brian, “Statistics videos.” Video channel on YouTube. Accessed: Dec. 29, 2026. \[Online\]. Available: <https://www.youtube.com/@statswithbrian>

\[3\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

Back to top
