# Nonparametric Models

Code

Published

Last modified: 2027-01-02 03:24:56 (PST)

# 1 Empirical distribution

> **NOTE:**
>
> **Definition 1 (Frequency, absolute frequency)** For [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$ and a [set](https://morrison-lab.github.io/mcs/chapters/sets.html#def-set) $A$, the **frequency** (or **absolute frequency**) of $A$ in the [sample](exploratory-descriptive.llms.md#def-sample) is the number of observed values that lie in $A$ [\[1\]](#ref-wiktionary_frequency), [\[2\]](#ref-wiktionary_absolute_frequency):
>
> $${n_{A}} \stackrel{\text{def}}{=}\sum_{i=1}^{n} {\mathbb{1}\mathopen{}\left(x_{i} \in A\right)\mathclose{}}. \tag{1}$$
>
> Source: Wikipedia contributors [\[3\]](#ref-wikipedia_frequency).

> **NOTE:**
>
> **Example 1 (Frequency)** Suppose the [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) are $4, 1, 7, 3$, and let $A= [2, 5)$. Two of the four values lie in the set: 4 and 3. So the [frequency](#def-frequency) of the set is ${n_{A}} = 2$.

> **NOTE:**
>
> **Definition 2 (Relative frequency)** The **relative frequency** of a [set](https://morrison-lab.github.io/mcs/chapters/sets.html#def-set) $A$ in a [sample](exploratory-descriptive.llms.md#def-sample) of $n$ [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) is its [frequency](#def-frequency) divided by the sample size [\[4\]](#ref-wiktionary_relative_frequency). We [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) it by ${f_{A}}$:
>
> $${f_{A}} \stackrel{\text{def}}{=}\frac{{n_{A}}}{n}. \tag{2}$$
>
> Source: Wikipedia contributors [\[3\]](#ref-wikipedia_frequency).

> **NOTE:**
>
> **Example 2 (Relative frequency)** In the setting of [Example 1](#exm-frequency), with $n= 4$ [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization), the [relative frequency](#def-relative-frequency) of the set is ${f_{A}} = 2/4$, or $0.5$.

> **NOTE:**
>
> **Definition 3 (Empirical distribution)** For [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$, the **empirical distribution** is the [probability distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of a value [chosen at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from the [sample](exploratory-descriptive.llms.md#def-sample), each of the $n$ [observations](exploratory-descriptive.llms.md#def-observation) being equally likely: the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\mathop{\widehat{\Pr}}\nolimits\mathopen{}\left(A\right)\mathclose{}}$ that the value falls in a [set](https://morrison-lab.github.io/mcs/chapters/sets.html#def-set) $A$ is the [relative frequency](#def-relative-frequency) of $A$ in the sample:
>
> $${\mathop{\widehat{\Pr}}\nolimits\mathopen{}\left(A\right)\mathclose{}} \stackrel{\text{def}}{=}{f_{A}}. \tag{3}$$
>
> Source: Wikipedia contributors [\[5\]](#ref-wikipedia_empirical_measure).

> **NOTE:**
>
> **Example 3 (Empirical distribution)** Suppose the [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) are $4, 1, 7, 3$, so $n= 4$, and let $A= [2, 5)$. The [relative frequency](#def-relative-frequency) of the set is ${f_{A}} = 0.5$. So the [empirical distribution](#def-empirical-distribution) gives it [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\mathop{\widehat{\Pr}}\nolimits\mathopen{}\left(A\right)\mathclose{}} = 0.5$. Each observed value has probability $1/4$, and any set containing none of them has probability $0$.

> **NOTE:**
>
> *Remark* (What “empirical” means). “Empirical” means computed from the observed data, not from a model or a population. An empirical quantity is the matching population quantity with the [population distribution](exploratory-descriptive.llms.md#def-population-distribution) replaced by the empirical distribution. For example, the mean of the empirical distribution is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean), and its CDF is the [empirical CDF](#def-empirical-cdf). Machine learning uses the same replacement to turn the risk of a prediction model into its *empirical risk*.
>
> Because it needs only the data in hand, an empirical quantity can always be computed, and it serves as an estimate of the population quantity it mimics. The bootstrap rests on this replacement: it estimates the variability of a statistic by sampling from the empirical distribution [\[6, Sec. 7.11, p. 250\]](#ref-hastie2009elements), [\[7\]](#ref-efron1993introduction).

# 2 Empirical CDF

> **NOTE:**
>
> **Definition 4 (Empirical CDF)** For observed values $x_1, \ldots, x_n$, the **empirical cumulative distribution function** (**empirical CDF**) is the [CDF](https://morrison-lab.github.io/pds/random-variables.html#def-cdf) of the [empirical distribution](#def-empirical-distribution), the [function](https://morrison-lab.github.io/mcs/functions.html#def-function)
>
> $${\mathop{\hat{\mathbb{F}}}\nolimits\mathopen{}\left(t\right)\mathclose{}} \stackrel{\text{def}}{=}\frac{1}{n}\sum_{j=1}^nI(x_j \le t), \quad t \in \mathbb{R},$$
>
> where $I(A)$ is the indicator function: $I(A) = 1$ if $A$ holds, and $I(A) = 0$ otherwise. So its value at any [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) is the [relative frequency](#def-relative-frequency) of the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) of values at or below that number.
>
> Source: Wikipedia contributors [\[8\]](#ref-wikipedia_empirical_distribution_function).

> **NOTE:**
>
> **Example 4 (Numerical example: empirical CDF)** Suppose the observed values are $4, 1, 7, 3$, so $n = 4$. Two of the four values (1 and 3) are at most 3.5, so:
>
> $$\begin{aligned}
> \hat F(3.5)
> &= \frac{1}{4}\mathopen{}\left(I(4 \le 3.5) + I(1 \le 3.5) + I(7 \le 3.5) + I(3 \le 3.5)\right)\mathclose{}
> && \text{(definition of $\hat F$)}\\
> &= \frac{1}{4}(0 + 1 + 0 + 1)
> && \text{(evaluate each indicator)}\\
> &= 0.5
> && \text{(arithmetic)}
> \end{aligned}$$
>
> Similarly, $\hat F(0) = 0$, because no value is at most 0, and $\hat F(7) = 1$, because every value is at most 7.

> **NOTE:**
>
> Rice [\[9, Sec. 10.2.1, pp. 378–379\]](#ref-rice2007mathematical) covers the empirical CDF.

# 3 Order statistics

> **NOTE:**
>
> **Definition 5 (Order statistics)** For observed values $x_1, \ldots, x_n$, the **order statistics** are the same values sorted in increasing order, written
>
> $$x_{(1)} \le x_{(2)} \le \cdots \le x_{(n)}.$$
>
> So $x_{(1)}$ is the smallest value and $x_{(n)}$ is the largest.
>
> Source: Wikipedia contributors [\[10\]](#ref-wikipedia_order_statistic).

> **NOTE:**
>
> **Example 5 (Numerical example: order statistics)** If the observed values are $4, 1, 7, 3$, then the order statistics are $x_{(1)} = 1$, $x_{(2)} = 3$, $x_{(3)} = 4$, and $x_{(4)} = 7$.

> **NOTE:**
>
> - Hogg et al. [\[11, Sec. 6.3, pp. 256–263\]](#ref-hoggtanis2015) covers order statistics.
> - Casella and Berger [\[12, Sec. 5.4, pp. 226–231\]](#ref-CaseBerg01) covers order statistics.

# 4 Sample quantiles

> **NOTE:**
>
> **Definition 6 (Sample quantile function (empirical quantile function))** Given an [empirical CDF](#def-empirical-cdf) $\hat F$, the **sample quantile function** (also called the **empirical quantile function**) is
>
> $$\hat Q(p) \stackrel{\text{def}}{=}\inf\mathopen{}\left\{t : \hat F(t) \ge p\right\}\mathclose{}, \quad 0 < p \le 1.$$
>
> Source: Wikipedia contributors [\[13\]](#ref-wikipedia_quantile).

> **NOTE:**
>
> **Definition 7 (Sample** $p$ quantile (sample $100p$th percentile)) For a given $p$, the value $\hat Q(p)$ of the [sample quantile function](#def-sample-quantile) is the **sample** $p$ quantile, also called the **sample** $100p$th percentile.

The [CDF](https://morrison-lab.github.io/pds/random-variables.html#def-cdf) $F$ and the [quantile function](https://morrison-lab.github.io/pds/random-variables.html#def-quantile-function) $Q$ describe a probability distribution, while $\hat F$ and $\hat Q$ describe a sample, and serve as estimates of $F$ and $Q$.

> **NOTE:**
>
> **Theorem 1 (Order-statistics form of the sample quantile)** If $x_{(1)} \le \cdots \le x_{(n)}$ are the [order statistics](#def-order-statistics) and $i \in \mathopen{}\left\{1, \ldots, n\right\}\mathclose{}$, then $\hat Q(p) = x_{(i)}$ for every $p$ with $(i-1)/n < p \le i/n$. In particular, $\hat Q(i/n) = x_{(i)}$.

> **NOTE:**
>
> *Proof*. Let $p$ satisfy $(i-1)/n < p \le i/n$.
>
> For any $t < x_{(i)}$, the $n - i + 1$ values $x_{(i)}, \ldots, x_{(n)}$ all exceed $t$, so at most $i - 1$ values are at most $t$, and:
>
> $$\begin{aligned}
> \hat F(t)
> &\le \frac{i-1}{n}
> && \text{(at most $i - 1$ indicators equal 1)}\\
> &< p
> && \text{(choice of $p$)}
> \end{aligned}$$
>
> So no $t < x_{(i)}$ belongs to the set $\mathopen{}\left\{t : \hat F(t) \ge p\right\}\mathclose{}$.
>
> At $t = x_{(i)}$, the $i$ values $x_{(1)}, \ldots, x_{(i)}$ are all at most $x_{(i)}$, so:
>
> $$\begin{aligned}
> \hat F\mathopen{}\left(x_{(i)}\right)\mathclose{}
> &\ge \frac{i}{n}
> && \text{(at least $i$ indicators equal 1)}\\
> &\ge p
> && \text{(choice of $p$)}
> \end{aligned}$$
>
> So $x_{(i)}$ belongs to the set, and it is the smallest member of the set, because no smaller $t$ belongs to it. Therefore $\hat Q(p) = x_{(i)}$.

> **NOTE:**
>
> **Example 6 (Numerical example: sample quantiles)** Using the same data $4, 1, 7, 3$, with order statistics $1, 3, 4, 7$, [Theorem 1](#thm-sample-quantile-order-statistics) says the sample quantile function is a step function:
>
> - $\hat Q(p) = 1$ for $0 < p \le 1/4$;
> - $\hat Q(p) = 3$ for $1/4 < p \le 1/2$;
> - $\hat Q(p) = 4$ for $1/2 < p \le 3/4$;
> - $\hat Q(p) = 7$ for $3/4 < p \le 1$.
>
> So $\hat Q(0.5) = 3$ and $\hat Q(0.9) = 7$. R’s [`quantile()`](https://rdrr.io/r/stats/quantile.html) function computes this definition when called with `type = 1`:
>
> ``` downlit
> quantile(c(4, 1, 7, 3), probs = c(0.5, 0.9), type = 1)
> #> 50% 90% 
> #>   3   7
> ```

> **NOTE:**
>
> *Remark 1* (Quantile conventions). Other sources, and other software defaults, define sample quantiles differently, mostly by interpolating between order statistics. R’s [`quantile()`](https://rdrr.io/r/stats/quantile.html) offers nine definitions through its `type` argument, and its default (`type = 7`) interpolates, so `quantile(c(4, 1, 7, 3), 0.5)` returns 3.5, not 3. The usual sample median is another interpolated quantile: for an even number of observations, it averages the two middle order statistics. These notes use [Definition 6](#def-sample-quantile), which always returns one of the observed values.

> **NOTE:**
>
> Hogg et al. [\[11, Sec. 7.5, pp. 337–343\]](#ref-hoggtanis2015) covers distribution-free confidence intervals for percentiles.

# 5 The empirical CDF and quantile function as generalized inverses

> **NOTE:**
>
> Show code
>
> ``` downlit
> x <- c(4, 1, 7, 3)
> n <- length(x)
> x_ord <- sort(x)
> p_ord <- seq_len(n) / n
> ecdf_x_padding <- 0.8
> x_min <- min(x_ord) - ecdf_x_padding
> x_max <- max(x_ord) + ecdf_x_padding
>
> x_left <- c(x_min, x_ord)
> x_right <- c(x_ord, x_max)
> f_levels <- c(0, p_ord)
>
> ecdf_pieces <- tibble::tibble(x = x_left, xend = x_right, y = f_levels)
> ecdf_open <- tibble::tibble(x = x_ord, y = f_levels[seq_len(n)])
> ecdf_closed <- tibble::tibble(x = x_ord, y = f_levels[seq_len(n) + 1])
>
> ggplot2::ggplot() +
>   ggplot2::geom_segment(
>     ggplot2::aes(x = x, xend = xend, y = y, yend = y),
>     data = ecdf_pieces, linewidth = 1, color = "blue"
>   ) +
>   ggplot2::geom_point(
>     ggplot2::aes(x = x, y = y), data = ecdf_open, shape = 1, color = "blue"
>   ) +
>   ggplot2::geom_point(
>     ggplot2::aes(x = x, y = y), data = ecdf_closed, shape = 19, color = "blue"
>   ) +
>   ggplot2::coord_cartesian(xlim = c(x_min, x_max), ylim = c(0, 1.05)) +
>   ggplot2::labs(
>     x = "Value, t",
>     y = expression("Empirical CDF, " * hat(plain("F"))(t))
>   ) +
>   ggplot2::theme_minimal()
> ```
>
> [![](nonparametric-models_files/figure-html/unnamed-chunk-2-1.png)](nonparametric-models_files/figure-html/unnamed-chunk-2-1.png "Figure 1 (a): Empirical CDF, horizontal pieces only. Closed circles mark included endpoints; open circles mark excluded endpoints.")
>
> \(a\) Empirical CDF, horizontal pieces only. Closed circles mark included endpoints; open circles mark excluded endpoints.
>
> Show code
>
> ``` downlit
> eqf_y_padding <- 0.5
> q_left <- c(0, p_ord[-n])
> q_right <- p_ord
> eqf_pieces <- tibble::tibble(x = q_left, xend = q_right, y = x_ord)
>
> ggplot2::ggplot(eqf_pieces) +
>   ggplot2::geom_segment(
>     ggplot2::aes(x = x, xend = xend, y = y, yend = y),
>     linewidth = 1, color = "blue"
>   ) +
>   ggplot2::geom_point(ggplot2::aes(x = x, y = y), shape = 1, color = "blue") +
>   ggplot2::geom_point(
>     ggplot2::aes(x = xend, y = y), shape = 19, color = "blue"
>   ) +
>   ggplot2::coord_cartesian(
>     xlim = c(0, 1),
>     ylim = c(min(x_ord) - eqf_y_padding, max(x_ord) + eqf_y_padding)
>   ) +
>   ggplot2::labs(
>     x = "Probability, p",
>     y = expression("Sample quantile, " * hat(Q)(p))
>   ) +
>   ggplot2::theme_minimal()
> ```
>
> [![](nonparametric-models_files/figure-html/unnamed-chunk-3-1.png)](nonparametric-models_files/figure-html/unnamed-chunk-3-1.png "Figure 1 (b): Sample quantile function, horizontal pieces only. Open circles mark excluded left endpoints; closed circles mark included right endpoints.")
>
> \(b\) Sample quantile function, horizontal pieces only. Open circles mark excluded left endpoints; closed circles mark included right endpoints.
>
> Figure 1: The empirical CDF and the sample quantile function for the data 4, 1, 7, 3 (order statistics 1, 3, 4, 7).

Both functions in [Figure 1](#fig-ecdf-sample-quantile-example) are step functions, so neither is one-to-one. Each flat piece of one function corresponds to a jump of the other: for example, $\hat F(t) = 0.5$ for every $t \in [3, 4)$, and $\hat Q$ jumps from 3 to 4 at $p = 0.5$. So $\hat Q$ is a *generalized* inverse of $\hat F$, not an inverse in the usual sense: $\hat Q(\hat F(t)) \le t$ for every $t \ge x_{(1)}$, with equality only at the observed values.

> **NOTE:**
>
> These readings look ahead from the empirical CDF to distribution-free tests, which this page does not cover:
>
> - Hogg et al. [\[11, Sec. 8.5, pp. 392–402\]](#ref-hoggtanis2015) covers some distribution-free tests.
> - Rice [\[9, Sec. 11.2.3, pp. 435–442\]](#ref-rice2007mathematical) covers the Mann–Whitney test.
> - Rice [\[9, Sec. 11.3.2, pp. 448–449\]](#ref-rice2007mathematical) covers the signed rank test.
> - Rice [\[9, Sec. 12.2.3, p. 488\]](#ref-rice2007mathematical) covers the Kruskal–Wallis test.

# Definitions on this page

- [Definition 1 (Frequency, absolute frequency)](#def-frequency)
- [Definition 2 (Relative frequency)](#def-relative-frequency)
- [Definition 3 (Empirical distribution)](#def-empirical-distribution)
- [Definition 4 (Empirical CDF)](#def-empirical-cdf)
- [Definition 5 (Order statistics)](#def-order-statistics)
- [Definition 6 (Sample quantile function (empirical quantile function))](#def-sample-quantile)
- [Definition 7 (Sample](#def-sample-p-quantile) $p$ quantile (sample $100p$th percentile))

# References

\[1\]

Wiktionary contributors, “Frequency — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/frequency>

\[2\]

Wiktionary contributors, “Absolute frequency — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/absolute_frequency>

\[3\]

Wikipedia contributors, “Frequency (statistics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Frequency_(statistics)>

\[4\]

Wiktionary contributors, “Relative frequency — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/relative_frequency>

\[5\]

Wikipedia contributors, “Empirical measure — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Empirical_measure>

\[6\]

T. Hastie, R. Tibshirani, and J. Friedman, *The elements of statistical learning: Data mining, inference, and prediction*, 2nd ed. Springer, 2009. doi: [10.1007/978-0-387-84858-7](https://doi.org/10.1007/978-0-387-84858-7).

\[7\]

B. Efron and R. J. Tibshirani, *An introduction to the bootstrap*. in Monographs on statistics and applied probability, no. 57. New York: Chapman & Hall/CRC, 1993. doi: [10.1201/9780429246593](https://doi.org/10.1201/9780429246593).

\[8\]

Wikipedia contributors, “Empirical distribution function — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Empirical_distribution_function>

\[9\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[10\]

Wikipedia contributors, “Order statistic — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Order_statistic>

\[11\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[12\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[13\]

Wikipedia contributors, “Quantile — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Quantile>

Back to top
