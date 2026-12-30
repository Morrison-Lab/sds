# Comparing Proportions

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-29 16:58:49 (PST)

This page reviews tests for comparing groups on a categorical outcome: the chi-square test and Fisher’s exact test for contingency tables. It uses the chi-square reference distribution defined on the [Statistical Inference](inference.llms.md#sec-reference-distributions) page. This page is adapted from Vittinghoff et al. [\[1\]](#ref-vittinghoff2e), Chapter 3.

# 1 The HERS data

The examples on this page use the HERS data, which the [Comparing Means](basic-statistical-methods.llms.md#sec-hers-intro) page describes. The `rmb` R package includes the dataset; [`haven::as_factor()`](https://forcats.tidyverse.org/reference/as_factor.html) converts its Stata value labels to factors:

``` downlit
hers <- rmb::hers |> haven::as_factor()
hers |> head()
```

# 2 Comparing two groups: categorical outcomes

## 2.1 Contingency tables

> **NOTE:**
>
> **Example 1 (Exercise by treatment group in HERS)** [Table 1](#tbl-hers-crosstab) cross-tabulates regular exercise at baseline by treatment group, as a [contingency table](exploratory-descriptive.llms.md#def-contingency-table) with row percentages.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > hers |>
> >   gtsummary::tbl_cross(
> >     row = exercise,
> >     col = HT,
> >     label = list(
> >       exercise ~ "Exercises regularly",
> >       HT ~ "Treatment group"
> >     ),
> >     percent = "row"
> >   )
> > ```
> >
> > [TABLE]
> >
> > Table 1: Exercise by treatment group in HERS

> **NOTE:**
>
> - Hogg et al. [\[2, Sec. 7.3\]](#ref-hoggtanis2015), pp. 323–328 covers confidence intervals for proportions.
> - Hogg et al. [\[2, Sec. 8.4\]](#ref-hoggtanis2015), pp. 385–391 covers tests about proportions.

## 2.2 The chi-square test

> **NOTE:**
>
> **Definition 1 (Expected count under independence)** Let a contingency table have $r$ rows and $c$ columns, with observed count $O_{ij}$ in row $i$ and column $j$, row totals $R_i$, column totals $C_j$, and grand total $n$. The **expected count** in cell $(i, j)$ under independence is
>
> $$E_{ij} \stackrel{\text{def}}{=}\frac{R_i \, C_j}{n}.$$
>
> Source: Wikipedia contributors [\[3\]](#ref-wikipedia_contingency_table).

> **NOTE:**
>
> **Example 2 (Expected count in a 2 x 2 table)** In a table with $n = 100$, first-row total $R_1 = 30$, and first-column total $C_1 = 40$, the expected count in cell $(1, 1)$ is
>
> $$\begin{aligned}
>   E_{11} &= 30 \cdot 40 / 100 \\
>   &= 12.
> \end{aligned}$$

> **NOTE:**
>
> **Definition 2 (Pearson’s chi-square test of independence)** With observed counts $O_{ij}$ and [expected counts](#def-expected-count) $E_{ij}$ in an $r \times c$ contingency table, **Pearson’s chi-square test** of the null hypothesis that the row and column variables are independent uses the [statistic](sufficiency.llms.md#def-statistic)
>
> $$X^2 \stackrel{\text{def}}{=}\sum_{i=1}^{r} \sum_{j=1}^{c} \frac{(O_{ij} - E_{ij})^2}{E_{ij}}.$$
>
> Its p-value is $\Pr(W \ge X^2)$, where $W$ has the $\chi^2_{(r-1)(c-1)}$ distribution ([chi-square distribution](inference.llms.md#def-chi-square-dist)).
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_pearsons_chi_squared_test).

> **NOTE:**
>
> **Theorem 1 (Large-sample null distribution of the chi-square statistic)** Let $n$ observations be sampled independently and classified by two categorical variables, and let the two variables be independent. Then as $n \to \infty$, the distribution of $X^2$ ([Definition 2](#def-chi-square-test)) converges to the $\chi^2_{(r-1)(c-1)}$ distribution [\[2, Sec. 9.2\]](#ref-hoggtanis2015), p. 440.

> **NOTE:**
>
> *Remark 1* (Small expected counts). The chi-square approximation is poor when some expected counts are small. A common rule of thumb asks for every $E_{ij}$ to be at least 5.

> **NOTE:**
>
> **Example 3 (Chi-square test of exercise by treatment group in HERS)** The expected counts and statistic of [Definition 2](#def-chi-square-test) for [Table 1](#tbl-hers-crosstab):
>
> ``` downlit
> observed <- table(hers$exercise, hers$HT)
> expected <- outer(rowSums(observed), colSums(observed)) / sum(observed)
> x_squared <- sum((observed - expected)^2 / expected)
> expected
> #>     placebo hormone therapy
> #> no   848.42          846.58
> #> yes  534.58          533.42
> c(
>   x_squared = x_squared,
>   p_value = pchisq(x_squared, df = 1, lower.tail = FALSE)
> )
> #> x_squared   p_value 
> #>  0.128054  0.720458
> ```
>
> Every expected count is large, so the $\chi^2_1$ approximation of [Theorem 1](#thm-chi-square-null) is reasonable. [`chisq.test()`](https://rdrr.io/r/stats/chisq.test.html) with `correct = FALSE` reports the same values:
>
> ``` downlit
> chisq.test(hers$exercise, hers$HT, correct = FALSE)
> #> 
> #>  Pearson's Chi-squared test
> #> 
> #> data:  hers$exercise and hers$HT
> #> X-squared = 0.1281, df = 1, p-value = 0.72
> ```
>
> The p-value is large: the data give no evidence that exercise depends on treatment group, as randomization would lead us to expect.

> **NOTE:**
>
> *Remark 2* (Yates’ continuity correction). For a $2 \times 2$ table, [`chisq.test()`](https://rdrr.io/r/stats/chisq.test.html) applies Yates’ continuity correction by default, which subtracts 0.5 from each $\mathopen{}\left|O_{ij} - E_{ij}\right|\mathclose{}$ before squaring, and so gives a smaller statistic than [Definition 2](#def-chi-square-test). `correct = FALSE` turns the correction off.

> **NOTE:**
>
> - Hogg et al. [\[2, Sec. 9.1\]](#ref-hoggtanis2015), pp. 425–434 covers chi-square goodness-of-fit tests.
> - Hogg et al. [\[2, Sec. 9.2\]](#ref-hoggtanis2015), pp. 435–445 covers contingency tables.
> - Rice [\[5, Sec. 13.3\]](#ref-rice2007mathematical), pp. 516–519 covers the chi-square test of homogeneity.
> - Rice [\[5, Sec. 13.4\]](#ref-rice2007mathematical), pp. 520–522 covers the chi-square test of independence.
> - Rice [\[5, Sec. 9.5\]](#ref-rice2007mathematical), pp. 341–346 covers likelihood ratio tests for the multinomial distribution.

## 2.3 Fisher’s exact test

> **NOTE:**
>
> **Definition 3 (Fisher’s exact test)** Take a $2 \times 2$ contingency table with cells $a$, $b$, $c$, and $d$ as in [the contingency table definition](exploratory-descriptive.llms.md#def-contingency-table), and hold its row and column totals fixed. Under independence of the row and column variables, the probability that the top-left cell equals $x$ is the hypergeometric probability
>
> $$p(x) \stackrel{\text{def}}{=}\frac{\binom{a+b}{x} \binom{c+d}{a+c-x}}{\binom{n}{a+c}}.$$
>
> **Fisher’s exact test** of independence has p-value [\[6\]](#ref-wikipedia_fishers_exact_test)
>
> $$\sum_{x \,:\, p(x) \le p(a)} p(x),$$
>
> the total probability of the tables with the same totals that are no more probable than the observed table.

> **NOTE:**
>
> *Remark 3* (Why Fisher’s exact test is exact). The p-value is exact: it comes from the null distribution itself, not from a large-sample approximation, so the test is valid even when expected counts are small, and it is often used for $2 \times 2$ tables in which some expected count is below 5 ([Theorem 1](#thm-chi-square-null)). Other two-sided versions exist; this one is the version that R’s [`fisher.test()`](https://rdrr.io/r/stats/fisher.test.html) computes.

> **NOTE:**
>
> **Example 4 (Fisher’s exact test of exercise by treatment group in HERS)** The p-value of [Definition 3](#def-fishers-exact) for [Table 1](#tbl-hers-crosstab), computed from the hypergeometric probabilities with [`dhyper()`](https://rdrr.io/r/stats/Hypergeometric.html):
>
> ``` downlit
> a <- observed[1, 1]
> row1 <- sum(observed[1, ])
> row2 <- sum(observed[2, ])
> col1 <- sum(observed[, 1])
> x <- max(0, col1 - row2):min(row1, col1)
> p_x <- dhyper(x, m = row1, n = row2, k = col1)
> p_a <- dhyper(a, m = row1, n = row2, k = col1)
> sum(p_x[p_x <= p_a * (1 + 1e-7)])
> #> [1] 0.72528
> ```
>
> The tolerance `1e-7` keeps tables whose probability equals $p(a)$ up to rounding error, as [`fisher.test()`](https://rdrr.io/r/stats/fisher.test.html) does. [`fisher.test()`](https://rdrr.io/r/stats/fisher.test.html) reports the same p-value:
>
> ``` downlit
> fisher.test(hers$exercise, hers$HT)
> #> 
> #>  Fisher's Exact Test for Count Data
> #> 
> #> data:  hers$exercise and hers$HT
> #> p-value = 0.725
> #> alternative hypothesis: true odds ratio is not equal to 1
> #> 95 percent confidence interval:
> #>  0.879664 1.202192
> #> sample estimates:
> #> odds ratio 
> #>    1.02836
> ```
>
> With counts this large, the exact p-value is close to the chi-square p-value of [Example 3](#exm-hers-chisq).

> **NOTE:**
>
> Rice [\[5, Sec. 13.2\]](#ref-rice2007mathematical), pp. 514–515 covers Fisher’s exact test.

## 2.4 Measures of association for $2 \times 2$ tables

Tests of independence say whether two binary variables are associated, but not how strongly. The [risk difference](#def-risk-difference), the [risk ratio](#def-risk-ratio) and the [odds ratio](#def-odds-ratio) measure the strength of the association.

> **NOTE:**
>
> **Definition 4 (Risk of a binary outcome (also called the incidence proportion or cumulative incidence))** The **risk** of a [binary](data.llms.md#def-binary-var) outcome in a group is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that a member of the group has the outcome. When the outcome is an event, the risk is for a specified time period. The risk is also called the **incidence proportion** or **cumulative incidence**.
>
> The risk lies in $[0, 1]$, and its [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) is the proportion of the group’s observations that have the outcome.
>
> Source: Wikipedia contributors [\[7\]](#ref-wikipedia_relative_risk).

> **NOTE:**
>
> **Example 5 (Risk of regular exercise in each HERS treatment group)** In [Table 1](#tbl-hers-crosstab), the outcome is regular exercise at baseline. The estimated [risk](#def-outcome-risk) in each treatment group is the proportion of that group’s column who exercise regularly:
>
> ``` downlit
> risk_hat <- prop.table(table(hers$exercise, hers$HT), margin = 2)["yes", ]
> risk_hat
> #>         placebo hormone therapy 
> #>        0.383225        0.389855
> ```
>
> The estimated risk of regular exercise is 0.383 in the placebo group and 0.39 in the hormone therapy group.

> **NOTE:**
>
> *Remark 4* (Cumulative incidence has a second meaning). The name [cumulative incidence](#def-outcome-risk) for the [risk](#def-outcome-risk) fits a closed [population](exploratory-descriptive.llms.md#def-population), where no one enters or leaves after the start of the time period [\[8, Ch. 4\]](#ref-me4). The same name is also used for a different quantity: when several event types compete, the cumulative incidence function of one event type at time $t$ is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that this type of event occurs by time $t$ [\[8, Ch. 22\]](#ref-me4). This page uses the name only for the risk of a [binary](data.llms.md#def-binary-var) outcome.

> **NOTE:**
>
> **Definition 5 (Reference group)** In a comparison of an outcome measure between two groups, the **reference group** is the group whose measure is the subtrahend of a difference or the denominator of a quotient. The other group is the group being compared with it.

> **NOTE:**
>
> **Example 6 (The placebo group as the reference group in HERS)** To compare the [risks](#def-outcome-risk) of regular exercise in [Example 5](#exm-hers-outcome-risk), take the placebo group as the [reference group](#def-reference-group) and the hormone therapy group as the group being compared with it. Then a difference is hormone therapy minus placebo, and a quotient is hormone therapy divided by placebo.

> **NOTE:**
>
> **Definition 6 (Risk difference (also called the absolute risk reduction))** Let:
>
> - $\pi_1$ be the [risk](#def-outcome-risk) of a [binary](data.llms.md#def-binary-var) outcome in group 1.
> - $\pi_2$ be the risk of the same outcome in the [reference group](#def-reference-group), group 2.
>
> The **risk difference**, also called the **absolute risk reduction**, of group 1 compared with group 2 is
>
> $$\operatorname{RD}\stackrel{\text{def}}{=}\pi_1 - \pi_2 \in [-1, 1].$$
>
> Source: Wikipedia contributors [\[9\]](#ref-wikipedia_absolute_risk_reduction).

> **NOTE:**
>
> **Example 7 (Risk difference of regular exercise in HERS)** Take group 1 to be hormone therapy and group 2, the [reference group](#def-reference-group), to be placebo. The estimated [risk difference](#def-risk-difference) for the estimated [risks](#def-outcome-risk) of [Example 5](#exm-hers-outcome-risk) is:
>
> ``` downlit
> rd_hat <- risk_hat[["hormone therapy"]] - risk_hat[["placebo"]]
> rd_hat
> #> [1] 0.0066302
> ```
>
> The estimated [risk](#def-outcome-risk) of regular exercise is 0.007 higher in the hormone therapy group than in the placebo group. Multiplying by 100 gives 0.7 percentage points.

> **NOTE:**
>
> **Exercise 1** Let:
>
> - $\pi_1$ and $\pi_2$ be the [risks](#def-outcome-risk) of a [binary](data.llms.md#def-binary-var) outcome in group 1 and group 2.
> - $\operatorname{RD}\stackrel{\text{def}}{=}\pi_1 - \pi_2$ be the [risk difference](#def-risk-difference) of group 1 compared with group 2.
>
> Express the risk difference of group 2 compared with group 1, $\pi_2 - \pi_1$, in terms of $\operatorname{RD}$.

> **NOTE:**
>
> *Solution 1*. $$\begin{aligned}
> \pi_2 - \pi_1
> &= -1 \cdot \mathopen{}\left(\pi_1 - \pi_2\right)\mathclose{}
> && \text{(factor $-1$ out of both terms)}
> \\ &= -\operatorname{RD}
> && \text{(definition of $\operatorname{RD}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 2 (Switching the reference group in a risk difference)** Let:
>
> - $\pi_1$ and $\pi_2$ be the [risks](#def-outcome-risk) of a [binary](data.llms.md#def-binary-var) outcome in group 1 and group 2.
> - $\operatorname{RD}\stackrel{\text{def}}{=}\pi_1 - \pi_2$ be the [risk difference](#def-risk-difference) of group 1 compared with group 2, with group 2 as the [reference group](#def-reference-group).
>
> Then the risk difference of group 2 compared with group 1, with group 1 as the reference group, is the negative of $\operatorname{RD}$:
>
> $$\pi_2 - \pi_1 = -\operatorname{RD}.$$

> **NOTE:**
>
> *Proof*. This is the result of [Solution 1](#sol-risk-difference-switch-ref).

> **NOTE:**
>
> **Example 8 (Switching the reference group in the HERS risk difference)** In [Example 7](#exm-hers-risk-difference) the placebo group is the [reference group](#def-reference-group), and the estimated [risk difference](#def-risk-difference) is 0.007. Taking the hormone therapy group as the reference group instead gives:
>
> ``` downlit
> rd_hat_switched <- risk_hat[["placebo"]] - risk_hat[["hormone therapy"]]
> rd_hat_switched
> #> [1] -0.0066302
> ```
>
> This [estimate](estimation.llms.md#def-estimate), -0.007, is the negative of 0.007, as [Theorem 2](#thm-risk-difference-switch-ref) states.

> **NOTE:**
>
> **Definition 7 (Risk ratio (also called the relative risk, relative risk ratio or probability ratio))** Let:
>
> - $\pi_1$ be the [risk](#def-outcome-risk) of a [binary](data.llms.md#def-binary-var) outcome in group 1.
> - $\pi_2 > 0$ be the risk of the same outcome in the [reference group](#def-reference-group), group 2.
>
> The **risk ratio**, also called the **relative risk**, **relative risk ratio** or **probability ratio**, of group 1 compared with group 2 is
>
> $$\text{ϙ}_{\pi}\stackrel{\text{def}}{=}\frac{\pi_1}{\pi_2} \in [0, \infty).$$
>
> Source: Wikipedia contributors [\[7\]](#ref-wikipedia_relative_risk).

> **NOTE:**
>
> **Example 9 (Risk ratio of regular exercise in HERS)** Take group 1 to be hormone therapy and group 2, the [reference group](#def-reference-group), to be placebo. The estimated [risk ratio](#def-risk-ratio) for the estimated [risks](#def-outcome-risk) of [Example 5](#exm-hers-outcome-risk) is:
>
> ``` downlit
> rr_hat <- risk_hat[["hormone therapy"]] / risk_hat[["placebo"]]
> rr_hat
> #> [1] 1.0173
> ```
>
> The estimated [risk](#def-outcome-risk) of regular exercise in the hormone therapy group is 1.017 times the estimated risk in the placebo group. This [estimate](estimation.llms.md#def-estimate) is close to 1, which agrees with the large [p-value](inference.llms.md#def-p-value) of [Example 3](#exm-hers-chisq): the two groups have about the same estimated risk. The estimate alone does not show how precise it is.

> **NOTE:**
>
> *Remark 5* (The risk ratio is not the rate ratio). Some texts call the [risk ratio](#def-risk-ratio) the rate ratio. The rate ratio is a different quantity: the quotient of two event rates, as in count regression.

> **NOTE:**
>
> **Exercise 2** Let:
>
> - $\pi_1$ and $\pi_2 > 0$ be the [risks](#def-outcome-risk) of a [binary](data.llms.md#def-binary-var) outcome in group 1 and group 2.
> - $\text{ϙ}_{\pi}\stackrel{\text{def}}{=}\pi_1 / \pi_2$ be the [risk ratio](#def-risk-ratio) of group 1 compared with group 2.
> - $\text{ϙ}_{\pi}> 0$.
>
> Express the risk ratio of group 2 compared with group 1, $\pi_2 / \pi_1$, in terms of $\text{ϙ}_{\pi}$.

> **NOTE:**
>
> *Solution 2*. $$\begin{aligned}
> \frac{\pi_2}{\pi_1}
> &= \frac{1}{\pi_1 / \pi_2}
> && \text{(the reciprocal of a quotient swaps numerator and denominator)}
> \\ &= \frac{1}{\text{ϙ}_{\pi}}
> && \text{(definition of $\text{ϙ}_{\pi}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 3 (Switching the reference group in a risk ratio)** Let:
>
> - $\pi_1$ and $\pi_2 > 0$ be the [risks](#def-outcome-risk) of a [binary](data.llms.md#def-binary-var) outcome in group 1 and group 2.
> - $\text{ϙ}_{\pi}\stackrel{\text{def}}{=}\pi_1 / \pi_2$ be the [risk ratio](#def-risk-ratio) of group 1 compared with group 2, with group 2 as the [reference group](#def-reference-group).
> - $\text{ϙ}_{\pi}> 0$.
>
> Then the risk ratio of group 2 compared with group 1, with group 1 as the reference group, is the reciprocal of $\text{ϙ}_{\pi}$:
>
> $$\frac{\pi_2}{\pi_1} = \frac{1}{\text{ϙ}_{\pi}}.$$

> **NOTE:**
>
> *Proof*. This is the result of [Solution 2](#sol-risk-ratio-switch-ref).

> **NOTE:**
>
> **Example 10 (Switching the reference group in the HERS risk ratio)** In [Example 9](#exm-hers-risk-ratio) the placebo group is the [reference group](#def-reference-group), and the estimated [risk ratio](#def-risk-ratio) is 1.017. Taking the hormone therapy group as the reference group instead gives:
>
> ``` downlit
> rr_hat_switched <- risk_hat[["placebo"]] / risk_hat[["hormone therapy"]]
> rr_hat_switched
> #> [1] 0.982993
> ```
>
> This [estimate](estimation.llms.md#def-estimate), 0.983, is the reciprocal of 1.017, 0.983, as [Theorem 3](#thm-risk-ratio-switch-ref) states.

> **NOTE:**
>
> **Definition 8 (Odds ratio)** Let:
>
> - $\omega_1$ be the [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of a [binary](data.llms.md#def-binary-var) outcome in group 1.
> - $\omega_2$ be the odds of the same outcome in the [reference group](#def-reference-group), group 2.
>
> The **odds ratio** of group 1 compared with group 2 is
>
> $$\text{ϙ}_{\omega}\stackrel{\text{def}}{=}\frac{\omega_1}{\omega_2} \in (0, \infty).$$
>
> Here $\omega_g = \pi_g / (1 - \pi_g)$ for the [risk](#def-outcome-risk) $\pi_g$ of group $g$.
>
> Source: Wikipedia contributors [\[10\]](#ref-wikipedia_odds_ratio).

> **NOTE:**
>
> **Example 11 (Odds ratio of regular exercise in HERS)** Take group 1 to be hormone therapy and group 2, the [reference group](#def-reference-group), to be placebo. The [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of regular exercise in each group follow from the estimated [risks](#def-outcome-risk) of [Example 5](#exm-hers-outcome-risk). The estimated [odds ratio](#def-odds-ratio) divides the odds in the hormone therapy group by the odds in the placebo group:
>
> ``` downlit
> odds_hat <- risk_hat / (1 - risk_hat)
> or_hat <- odds_hat[["hormone therapy"]] / odds_hat[["placebo"]]
> c(odds_hat, odds_ratio = or_hat)
> #>         placebo hormone therapy      odds_ratio 
> #>        0.621336        0.638955        1.028356
> ```
>
> The estimated odds ratio 1.028 is close to the [risk ratio](#def-risk-ratio) 1.017 of [Example 9](#exm-hers-risk-ratio), because the two groups have nearly equal risks. The odds ratio is 1 exactly when the risk ratio is 1, so it also agrees with the large [p-value](inference.llms.md#def-p-value) of [Example 3](#exm-hers-chisq).

> **NOTE:**
>
> **Exercise 3** Let:
>
> - $X$ and $Y$ be [binary](data.llms.md#def-binary-var) random variables, each with values $0$ and $1$.
> - ${\mathbb{P}\mathopen{}\left(X = x, Y = y\right)\mathclose{}} > 0$ for each $x, y \in {\mathopen{}\left\{0, 1\right\}\mathclose{}}$.
>
> Express the [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of $Y = 1$ given $X = x$ in terms of the joint probabilities ${\mathbb{P}\mathopen{}\left(X = x, Y = 1\right)\mathclose{}}$ and ${\mathbb{P}\mathopen{}\left(X = x, Y = 0\right)\mathclose{}}$.

> **NOTE:**
>
> *Solution 3*. $$\begin{aligned}
> \omega
> &= \frac{{\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x\right)\mathclose{}}}{1 - {\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x\right)\mathclose{}}}
> && \text{(definition of odds)}
> \\ &= \frac{{\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(Y = 0 \mid X = x\right)\mathclose{}}}
> && \text{(the two values of $Y$ have conditional probabilities that sum to 1)}
> \\ &= \frac{{\mathbb{P}\mathopen{}\left(X = x, Y = 1\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = x\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = x, Y = 0\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = x\right)\mathclose{}}}
> && \text{(definition of conditional probability, in numerator and denominator)}
> \\ &= \frac{{\mathbb{P}\mathopen{}\left(X = x, Y = 1\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = x, Y = 0\right)\mathclose{}}}
> && \text{(divide the numerator and the denominator by the same positive number ${\mathbb{P}\mathopen{}\left(X = x\right)\mathclose{}}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 4 (The odds ratio as a ratio of cross products)** Let:
>
> - $X$ and $Y$ be [binary](data.llms.md#def-binary-var) random variables, each with values $0$ and $1$.
> - ${\mathbb{P}\mathopen{}\left(X = x, Y = y\right)\mathclose{}} > 0$ for each $x, y \in {\mathopen{}\left\{0, 1\right\}\mathclose{}}$.
>
> The [odds ratio](#def-odds-ratio) of $Y = 1$ comparing the group $X = 1$ with the [reference group](#def-reference-group) $X = 0$ is
>
> $${\text{ϙ}_{\omega}\mathopen{}\left(Y \mid X\right)\mathclose{}} = \frac{{\mathbb{P}\mathopen{}\left(X = 1, Y = 1\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(X = 0, Y = 0\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = 1, Y = 0\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(X = 0, Y = 1\right)\mathclose{}}}.$$

> **NOTE:**
>
> *Proof*. In the group $X = x$, the [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of $Y = 1$ are ${\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(Y = 0 \mid X = x\right)\mathclose{}}$, because the two [conditional probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-conditional-prob) sum to 1. Writing each [conditional probability](https://morrison-lab.github.io/pds/probability-basics.html#def-conditional-prob) as a joint [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) over ${\mathbb{P}\mathopen{}\left(X = x\right)\mathclose{}}$, which is nonzero, gives
>
> $$\frac{{\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(Y = 0 \mid X = x\right)\mathclose{}}}
> = \frac{{\mathbb{P}\mathopen{}\left(X = x, Y = 1\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = x\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = x, Y = 0\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = x\right)\mathclose{}}}
> = \frac{{\mathbb{P}\mathopen{}\left(X = x, Y = 1\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = x, Y = 0\right)\mathclose{}}},$$
>
> where the last step multiplies the numerator and denominator by the same nonzero factor ${\mathbb{P}\mathopen{}\left(X = x\right)\mathclose{}}$. So the odds of $Y = 1$ in the group $X = 1$ are ${\mathbb{P}\mathopen{}\left(X = 1, Y = 1\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = 1, Y = 0\right)\mathclose{}}$, and in the group $X = 0$ the odds are ${\mathbb{P}\mathopen{}\left(X = 0, Y = 1\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = 0, Y = 0\right)\mathclose{}}$. The [odds ratio](#def-odds-ratio) is the first odds divided by the second. Dividing by a fraction is multiplying by its reciprocal, which gives the stated product of the four joint probabilities.

> **NOTE:**
>
> **Example 12 (The HERS odds ratio from the cell proportions)** Take $X = 1$ for hormone therapy and $X = 0$ for placebo, and $Y = 1$ for regular exercise. The estimated joint probabilities are the cell proportions of the HERS table:
>
> ``` downlit
> joint_hat <- prop.table(table(HT = hers$HT, exercise = hers$exercise))
> cross_ratio <-
>   joint_hat["hormone therapy", "yes"] * joint_hat["placebo", "no"] /
>   (joint_hat["hormone therapy", "no"] * joint_hat["placebo", "yes"])
> cross_ratio
> #> [1] 1.02836
> ```
>
> The cross-product expression equals 1.028. It equals the estimated [odds ratio](#def-odds-ratio) 1.028 of [Example 11](#exm-hers-odds-ratio), as [Theorem 4](#thm-odds-ratio-cross-product) states.

> **NOTE:**
>
> **Theorem 5 (The odds ratio is reversible)** Let:
>
> - $X$ and $Y$ be [binary](data.llms.md#def-binary-var) random variables, each with values $0$ and $1$.
> - ${\mathbb{P}\mathopen{}\left(X = x, Y = y\right)\mathclose{}} > 0$ for each $x, y \in {\mathopen{}\left\{0, 1\right\}\mathclose{}}$.
>
> The [odds ratio](#def-odds-ratio) of $Y = 1$ comparing $X = 1$ with $X = 0$ equals the odds ratio of $X = 1$ comparing $Y = 1$ with $Y = 0$:
>
> $${\text{ϙ}_{\omega}\mathopen{}\left(Y \mid X\right)\mathclose{}} = {\text{ϙ}_{\omega}\mathopen{}\left(X \mid Y\right)\mathclose{}}.$$

> **NOTE:**
>
> *Proof*. By [Theorem 4](#thm-odds-ratio-cross-product), with the roles of $X$ and $Y$ exchanged,
>
> $${\text{ϙ}_{\omega}\mathopen{}\left(X \mid Y\right)\mathclose{}} = \frac{{\mathbb{P}\mathopen{}\left(Y = 1, X = 1\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(Y = 0, X = 0\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(Y = 1, X = 0\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(Y = 0, X = 1\right)\mathclose{}}}.$$
>
> The event ${\mathopen{}\left\{Y = y, X = x\right\}\mathclose{}}$ is the event ${\mathopen{}\left\{X = x, Y = y\right\}\mathclose{}}$, so each joint [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) here equals the joint probability with its arguments in the other order. The denominator is a product of two joint probabilities, and multiplication is commutative. Reordering its two factors gives the denominator of [Theorem 4](#thm-odds-ratio-cross-product) for ${\text{ϙ}_{\omega}\mathopen{}\left(Y \mid X\right)\mathclose{}}$.

> **NOTE:**
>
> **Example 13 (Reversing the roles of treatment and exercise in HERS)** In [Example 12](#exm-hers-odds-ratio-cross-product), the [odds ratio](#def-odds-ratio) compares the [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of regular exercise between the hormone therapy and placebo groups. Reversing the roles compares the odds of hormone therapy between the women who exercise regularly and those who do not:
>
> ``` downlit
> counts <- table(HT = hers$HT, exercise = hers$exercise)
> odds_ht_exercise <- counts["hormone therapy", "yes"] / counts["placebo", "yes"]
> odds_ht_no_exercise <- counts["hormone therapy", "no"] / counts["placebo", "no"]
> or_reversed <- odds_ht_exercise / odds_ht_no_exercise
> or_reversed
> #> [1] 1.02836
> ```
>
> The reversed odds ratio is 1.028. It equals the odds ratio 1.028 of [Example 11](#exm-hers-odds-ratio), as [Theorem 5](#thm-odds-ratio-reversible) states.

> **NOTE:**
>
> **Theorem 6 (The conditional odds ratio is reversible)** Let:
>
> - $X$ and $Y$ be [binary](data.llms.md#def-binary-var) random variables, each with values $0$ and $1$.
> - $Z$ be a random variable, and $z$ be a value of $Z$.
> - ${\mathbb{P}\mathopen{}\left(X = x, Y = y, Z = z\right)\mathclose{}} > 0$ for each $x, y \in {\mathopen{}\left\{0, 1\right\}\mathclose{}}$.
>
> The [odds ratio](#def-odds-ratio) of $Y = 1$ comparing $X = 1$ with the [reference group](#def-reference-group) $X = 0$, among the units with $Z = z$, equals the odds ratio of $X = 1$ comparing $Y = 1$ with $Y = 0$, among the units with $Z = z$:
>
> $${\text{ϙ}_{\omega}\mathopen{}\left(Y \mid X, Z = z\right)\mathclose{}} = {\text{ϙ}_{\omega}\mathopen{}\left(X \mid Y, Z = z\right)\mathclose{}}.$$

> **NOTE:**
>
> *Proof*. First, find the [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of $Y = 1$ in the group $X = x$ among the units with $Z = z$:
>
> $$\begin{aligned}
> \omega_{x}
> &= \frac{{\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x, Z = z\right)\mathclose{}}}{1 - {\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x, Z = z\right)\mathclose{}}}
> && \text{(definition of odds)}
> \\ &= \frac{{\mathbb{P}\mathopen{}\left(Y = 1 \mid X = x, Z = z\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(Y = 0 \mid X = x, Z = z\right)\mathclose{}}}
> && \text{(the two values of $Y$ have conditional probabilities that sum to 1)}
> \\ &= \frac{{\mathbb{P}\mathopen{}\left(X = x, Y = 1, Z = z\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = x, Z = z\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = x, Y = 0, Z = z\right)\mathclose{}} / {\mathbb{P}\mathopen{}\left(X = x, Z = z\right)\mathclose{}}}
> && \text{(definition of conditional probability, in numerator and denominator)}
> \\ &= \frac{{\mathbb{P}\mathopen{}\left(X = x, Y = 1, Z = z\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = x, Y = 0, Z = z\right)\mathclose{}}}
> && \text{(divide the numerator and the denominator by the same positive number ${\mathbb{P}\mathopen{}\left(X = x, Z = z\right)\mathclose{}}$)}
> \end{aligned}$$
>
> The [odds ratio](#def-odds-ratio) is the odds $\omega_1$ divided by the odds $\omega_0$. Dividing by a fraction is multiplying by its reciprocal, so
>
> $${\text{ϙ}_{\omega}\mathopen{}\left(Y \mid X, Z = z\right)\mathclose{}}
> = \frac{{\mathbb{P}\mathopen{}\left(X = 1, Y = 1, Z = z\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(X = 0, Y = 0, Z = z\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(X = 1, Y = 0, Z = z\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(X = 0, Y = 1, Z = z\right)\mathclose{}}}.$$
>
> The same steps with the roles of $X$ and $Y$ exchanged give
>
> $${\text{ϙ}_{\omega}\mathopen{}\left(X \mid Y, Z = z\right)\mathclose{}}
> = \frac{{\mathbb{P}\mathopen{}\left(Y = 1, X = 1, Z = z\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(Y = 0, X = 0, Z = z\right)\mathclose{}}}{{\mathbb{P}\mathopen{}\left(Y = 1, X = 0, Z = z\right)\mathclose{}} {\mathbb{P}\mathopen{}\left(Y = 0, X = 1, Z = z\right)\mathclose{}}}.$$
>
> The event ${\mathopen{}\left\{Y = y, X = x, Z = z\right\}\mathclose{}}$ is the event ${\mathopen{}\left\{X = x, Y = y, Z = z\right\}\mathclose{}}$, so each joint [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) here equals the joint probability with its arguments in the other order. The denominator is a product of two joint probabilities, and multiplication is commutative. Reordering its two factors gives the denominator of the first display.

> **NOTE:**
>
> **Example 14 (Reversing the roles of treatment and exercise within diabetes strata in HERS)** In [Example 13](#exm-hers-odds-ratio-reversible), the roles of hormone therapy and regular exercise are reversed among all the women. Here the same two [odds ratios](#def-odds-ratio) are computed separately for the women with diabetes and the women without it:
>
> ``` downlit
> or_by_diabetes <- sapply(c("no", "yes"), function(z) {
>   counts <- table(
>     HT = hers$HT[hers$diabetes == z],
>     exercise = hers$exercise[hers$diabetes == z]
>   )
>   ht <- "hormone therapy"
>   c(
>     ht_odds_ratio = unname(
>       (counts[ht, "yes"] / counts["placebo", "yes"]) /
>         (counts[ht, "no"] / counts["placebo", "no"])
>     ),
>     exercise_odds_ratio = unname(
>       (counts[ht, "yes"] / counts[ht, "no"]) /
>         (counts["placebo", "yes"] / counts["placebo", "no"])
>     )
>   )
> })
> or_by_diabetes
> #>                          no     yes
> #> ht_odds_ratio       1.02222 1.08842
> #> exercise_odds_ratio 1.02222 1.08842
> ```
>
> The first row compares the [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of hormone therapy between the women who exercise regularly and those who do not. The second row compares the odds of regular exercise between the hormone therapy and placebo groups. Among the women without diabetes the two odds ratios are 1.022 and 1.022, and among the women with diabetes they are 1.088 and 1.088. In each stratum the two agree, as [Theorem 6](#thm-conditional-odds-ratio-reversible) states. The stratum odds ratios differ from the [odds ratio](#def-odds-ratio) 1.028 of [Example 11](#exm-hers-odds-ratio) for all the women, because the theorem equates the two odds ratios within a stratum, not either one with the marginal odds ratio.

> **NOTE:**
>
> **Definition 9 (Case)** In a study that selects its participants by whether they have an outcome of interest, a **case** is a participant who has the outcome [\[8, Ch. 8\]](#ref-me4).

> **NOTE:**
>
> **Definition 10 (Control)** In a study that selects its participants by whether they have an outcome of interest, a **control** is a participant who does not have the outcome, sampled from the same [population](exploratory-descriptive.llms.md#def-population) as the [cases](#def-case) [\[8, Ch. 8\]](#ref-me4).

> **NOTE:**
>
> **Definition 11 (Case-control study)** A **case-control study** is an observational study that selects its participants by outcome: it includes the [cases](#def-case) of a [population](exploratory-descriptive.llms.md#def-population) and a [sample](exploratory-descriptive.llms.md#def-sample) of [controls](#def-control) from the same population, and then compares the exposure of the two groups [\[8, Ch. 8\]](#ref-me4).

> **NOTE:**
>
> **Example 15 (A case-control study of regular exercise in HERS)** Take the women who exercise regularly as the [cases](#def-case). Draw as many [controls](#def-control) as there are cases, at random, from the women who do not exercise regularly. Then compare the [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of hormone therapy between the cases and the controls:
>
> ``` downlit
> set.seed(571)
> cases <- hers[hers$exercise == "yes", ]
> non_cases <- hers[hers$exercise == "no", ]
> controls <- non_cases[sample(nrow(non_cases), nrow(cases)), ]
> odds_ht <- function(d) {
>   sum(d$HT == "hormone therapy") / sum(d$HT == "placebo")
> }
> or_case_control <- odds_ht(cases) / odds_ht(controls)
> or_case_control
> #> [1] 1.03816
> ```
>
> The study has 1068 cases and 1068 controls. Its [odds ratio](#def-odds-ratio) is 1.038, near the odds ratio 1.028 of [Example 11](#exm-hers-odds-ratio) from the whole cohort. The two are close because the odds ratio is reversible ([Theorem 5](#thm-odds-ratio-reversible)): sampling by outcome does not change it, although it would change the [risks](#def-outcome-risk).

> **NOTE:**
>
> *Remark 6* (Controls in experiments). The word “control” has a second meaning. In an experiment, the investigator assigns the exposure. The **controls** are the participants who receive the baseline treatment for comparison, such as a placebo [\[8, Ch. 6\]](#ref-me4). These controls are chosen by assignment, not by outcome. They are not the [controls](#def-control) of a [case-control study](#def-case-control-study).

> **NOTE:**
>
> Rice [\[5, Sec. 13.6\]](#ref-rice2007mathematical), pp. 526–529 covers odds ratios.

# 3 Comparing several ordered groups

An exposure with more than two categories needs more than one [odds ratio](#def-odds-ratio): one for each category, compared with the same [reference group](#def-reference-group). When the categories have an order, a [test for trend](#def-cochran-armitage-test) also asks whether the [risk](#def-outcome-risk) rises or falls along it.

## 3.1 Odds ratios against a reference group

> **NOTE:**
>
> **Example 16 (Odds ratios of heart disease by age group in WCGS)** The [Western Collaborative Group Study](data.llms.md#sec-wcgs-data) recorded coronary heart disease (CHD) in men of five age groups. The [reference group](#def-reference-group) is the youngest.
>
> Show code
>
> ``` downlit
> wcgs_age <- rmb::wcgs |>
>   dplyr::summarize(
>     n = dplyr::n(),
>     chd = sum(chd69),
>     .by = agec
>   ) |>
>   dplyr::arrange(agec) |>
>   dplyr::mutate(
>     age = c("35-40", "41-45", "46-50", "51-55", "56-60"),
>     odds = chd / (n - chd),
>     odds_ratio = odds / dplyr::first(odds)
>   )
>
> wcgs_age |> dplyr::select(age, n, chd, odds, odds_ratio)
> ```
>
> The [odds ratio](#def-odds-ratio) of the reference group is 1 by definition. From the second group on, the odds ratios in [Figure 1](#fig-wcgs-age-odds-ratios) rise with age, from 0.88 to 2.89.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > wcgs_age_plot <- wcgs_age |>
> >   labelled::set_variable_labels(
> >     age = "Age at entry (years)",
> >     odds_ratio = "Odds ratio of CHD vs. ages 35-40 (log scale)"
> >   )
> >
> > wcgs_age_plot |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = age, y = odds_ratio) +
> >   ggplot2::geom_point(size = 3) +
> >   ggplot2::geom_hline(yintercept = 1, linetype = "dashed") +
> >   ggplot2::scale_y_log10()
> > ```
> >
> > [![A dot for each of five age groups on a logarithmic axis. The odds ratio is 1 for ages 35 to 40, a little below 1 for ages 41 to 45, and then rises to about 1.7, 2.3, and 2.9 in the three older groups. A dashed line marks an odds ratio of 1.](categorical-tests_files/figure-revealjs/wcgs-age-odds-ratios-plot-1.png)](categorical-tests_files/figure-revealjs/wcgs-age-odds-ratios-plot-1.png "Figure 1: The dots show the odds ratio of CHD in each age group compared with the youngest group. The dashed line marks an odds ratio of 1.")
> >
> > Figure 1: The dots show the [odds ratio](#def-odds-ratio) of CHD in each age group compared with the youngest group. The dashed line marks an odds ratio of 1.

## 3.2 The trend statistic

> **NOTE:**
>
> **Definition 12 (Trend statistic)**
>
> Let $G$ groups have an order, and give group $g$ a number $x_g$, such as its position in the order. Let $n_g$ be the number of [observations](exploratory-descriptive.llms.md#def-observation) in group $g$, and let $D_g$ be the number of them that have the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome). Let $n = \sum_{g=1}^{G} n_g$, and let ${\bar{x}}= \sum_{g=1}^{G} n_g x_g / n$ be the average number. The **trend statistic** is
>
> $$T \stackrel{\text{def}}{=}{\sum_{g=1}^{G} \mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}} D_g.
> \tag{1}$$
>
> Source: Armitage [\[11\]](#ref-armitage1955tests).

> **NOTE:**
>
> **Example 17 (The trend statistic for heart disease and age in WCGS)** Number the age groups of [Example 16](#exm-wcgs-age-odds-ratios) from 1 to 5.
>
> Show code
>
> ``` downlit
> wcgs_trend <- wcgs_age |>
>   dplyr::mutate(
>     x = dplyr::row_number(),
>     x_centered = x - weighted.mean(x, w = n),
>     term = x_centered * chd
>   )
> wcgs_trend |> dplyr::select(age, x, x_centered, chd, term)
> ```
>
> Show code
>
> ``` downlit
>
> trend_statistic <- sum(wcgs_trend$term)
> trend_statistic
> #> [1] 114.929
> ```
>
> The [trend statistic](#def-trend-statistic) is 114.9. In [Figure 2](#fig-wcgs-trend-terms) the positive terms of the older groups outweigh the negative terms of the younger ones.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > wcgs_trend |>
> >   labelled::set_variable_labels(
> >     age = "Age at entry (years)",
> >     term = "Term of the trend statistic"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = age, y = term) +
> >   ggplot2::geom_col() +
> >   ggplot2::geom_hline(yintercept = 0)
> > ```
> >
> > [![A bar for each of five age groups. The bars for ages 35 to 40 and 41 to 45 point down, to about -50 and -34. The bars for ages 46 to 50, 51 to 55, and 56 to 60 point up, to about 26, 90, and 86.](categorical-tests_files/figure-revealjs/wcgs-trend-terms-plot-1.png)](categorical-tests_files/figure-revealjs/wcgs-trend-terms-plot-1.png "Figure 2: Each bar is the term that one age group adds to the trend statistic.")
> >
> > Figure 2: Each bar is the term that one age group adds to the [trend statistic](#def-trend-statistic).

> **NOTE:**
>
> **Exercise 4 (The mean of the trend statistic when every group has the same risk)** Let every group have the same [risk](#def-outcome-risk) $\pi$. Let $D_1, \ldots, D_G$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), where $D_g$ has the [binomial distribution](https://morrison-lab.github.io/pds/distributions.html#def-binomial) ${\operatorname{Bin}\mathopen{}\left(n_g, \pi\right)\mathclose{}}$.
>
> Derive the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\mathbb{E}\mathopen{}\left[T\right]\mathclose{}}$ of the [trend statistic](#def-trend-statistic).

> **NOTE:**
>
> *Solution 4*. The steps use [linearity of expectation](https://morrison-lab.github.io/pds/expectation.html#lem-linearity-finite-sum) and the [mean of a binomial variable](https://morrison-lab.github.io/pds/distributions.html#thm-binomial-moments), ${\mathbb{E}\mathopen{}\left[D_g\right]\mathclose{}} = n_g \pi$.
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[T\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{\sum_{g=1}^{G} \mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}} D_g\right]\mathclose{}}
> && \text{(definition of } T \text{)}
> \\ &= {\sum_{g=1}^{G} \mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}} {\mathbb{E}\mathopen{}\left[D_g\right]\mathclose{}}
> && \text{(linearity of expectation)}
> \\ &= {\sum_{g=1}^{G} \mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}} n_g \pi
> && \text{(binomial mean)}
> \\ &= \pi\mathopen{}\left(\sum_{g=1}^{G} n_g x_g - {\bar{x}}\sum_{g=1}^{G} n_g\right)\mathclose{}
> && \text{(factor out } \pi\text{ and split the sum)}
> \\ &= \pi\mathopen{}\left(n {\bar{x}}- {\bar{x}}n\right)\mathclose{}
> && \text{(definitions of } {\bar{x}}\text{ and } n \text{)}
> \\ &= 0
> && \text{(subtract)}
> \end{aligned}
> \tag{2}$$

> **NOTE:**
>
> **Theorem 7 (The trend statistic has mean 0 when every group has the same risk)** Let every group have the same [risk](#def-outcome-risk) $\pi$. Let $D_1, \ldots, D_G$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), where $D_g$ has the [binomial distribution](https://morrison-lab.github.io/pds/distributions.html#def-binomial) ${\operatorname{Bin}\mathopen{}\left(n_g, \pi\right)\mathclose{}}$. Then the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\mathbb{E}\mathopen{}\left[T\right]\mathclose{}}$ of the [trend statistic](#def-trend-statistic) is 0:
>
> $${\mathbb{E}\mathopen{}\left[T\right]\mathclose{}} = 0.
> \tag{3}$$

> **NOTE:**
>
> *Proof*. By [Solution 4](#sol-trend-null-mean).

> **NOTE:**
>
> **Example 18 (Expected and observed terms of the trend statistic in WCGS)** If the men of every age group had the same [risk](#def-outcome-risk) of CHD, the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the term of group $g$ would be ${\mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}} n_g \pi$. Put in the risk of all the men together for $\pi$:
>
> Show code
>
> ``` downlit
> risk_all <- sum(wcgs_trend$chd) / sum(wcgs_trend$n)
>
> trend_terms <- wcgs_trend |>
>   dplyr::mutate(expected_term = x_centered * n * risk_all)
> trend_terms |> dplyr::select(age, term, expected_term)
> ```
>
> Show code
>
> ``` downlit
>
> mean_under_null <- sum(trend_terms$expected_term)
> round(mean_under_null, 10)
> #> [1] 0
> ```
>
> The [expected](https://morrison-lab.github.io/pds/expectation.html#def-expectation) terms add up to 0, as [Theorem 7](#thm-trend-null-mean) says. In [Figure 3](#fig-wcgs-trend-expected) every observed term is higher than the expected one, so the observed terms add up to a positive number.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > dot_shapes <- c(Expected = 1, Observed = 16)
> >
> > trend_terms |>
> >   dplyr::select(age, Observed = term, Expected = expected_term) |>
> >   tidyr::pivot_longer(
> >     cols = !age,
> >     names_to = "kind",
> >     values_to = "term"
> >   ) |>
> >   labelled::set_variable_labels(
> >     age = "Age at entry (years)",
> >     term = "Term of the trend statistic"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = age, y = term, shape = kind) +
> >   ggplot2::geom_hline(yintercept = 0, color = "gray50") +
> >   ggplot2::geom_point(size = 3) +
> >   ggplot2::scale_shape_manual(values = dot_shapes) +
> >   ggplot2::labs(shape = NULL) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Two dots for each of five age groups: a filled one for the observed term of the trend statistic and an open one for the expected term. The two are close together in the middle group. The filled dots are higher in the other groups, by about 20 to 40.](categorical-tests_files/figure-revealjs/wcgs-trend-expected-plot-1.png)](categorical-tests_files/figure-revealjs/wcgs-trend-expected-plot-1.png "Figure 3: Each open dot is the expected term if every age group had the same risk, and each filled dot is the observed term.")
> >
> > Figure 3: Each open dot is the [expected](https://morrison-lab.github.io/pds/expectation.html#def-expectation) term if every age group had the same [risk](#def-outcome-risk), and each filled dot is the observed term.

> **NOTE:**
>
> **Exercise 5 (The variance of the trend statistic when every group has the same risk)** Let every group have the same [risk](#def-outcome-risk) $\pi$. Let $D_1, \ldots, D_G$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), where $D_g$ has the [binomial distribution](https://morrison-lab.github.io/pds/distributions.html#def-binomial) ${\operatorname{Bin}\mathopen{}\left(n_g, \pi\right)\mathclose{}}$.
>
> Derive the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left(T\right)\mathclose{}}$ of the [trend statistic](#def-trend-statistic).

> **NOTE:**
>
> *Solution 5*. [Independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) counts have [covariance](https://morrison-lab.github.io/pds/covariance.html#def-cov) [0](https://morrison-lab.github.io/pds/covariance.html#thm-indpt-uncorrelated), so [only the squared terms](https://morrison-lab.github.io/pds/covariance-matrix.html#thm-var-lincom) remain in the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of a [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination). The [variance of a binomial variable](https://morrison-lab.github.io/pds/distributions.html#thm-binomial-moments) is ${\operatorname{Var}\mathopen{}\left(D_g\right)\mathclose{}} = n_g \pi(1 - \pi)$.
>
> $$\begin{aligned}
> {\operatorname{Var}\mathopen{}\left(T\right)\mathclose{}}
> &= {\operatorname{Var}\mathopen{}\left({\sum_{g=1}^{G} \mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}} D_g\right)\mathclose{}}
> && \text{(definition of } T \text{)}
> \\ &= \sum_{g=1}^{G} {\mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}}^{2} {\operatorname{Var}\mathopen{}\left(D_g\right)\mathclose{}}
> && \text{(variance of a linear combination)}
> \\ &= \sum_{g=1}^{G} {\mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}}^{2} n_g \pi(1 - \pi)
> && \text{(binomial variance)}
> \\ &= \pi(1 - \pi) \sum_{g=1}^{G} n_g {\mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}}^{2}
> && \text{(factor out } \pi(1 - \pi) \text{)}
> \end{aligned}
> \tag{4}$$

> **NOTE:**
>
> **Theorem 8 (The variance of the trend statistic grows with the spread of the groups’ numbers)** Let every group have the same [risk](#def-outcome-risk) $\pi$. Let $D_1, \ldots, D_G$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), where $D_g$ has the [binomial distribution](https://morrison-lab.github.io/pds/distributions.html#def-binomial) ${\operatorname{Bin}\mathopen{}\left(n_g, \pi\right)\mathclose{}}$. Then the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left(T\right)\mathclose{}}$ of the [trend statistic](#def-trend-statistic) multiplies the variance $\pi(1 - \pi)$ of one person’s [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) by the spread of the numbers $x_g$ around their average ${\bar{x}}$:
>
> $${\operatorname{Var}\mathopen{}\left(T\right)\mathclose{}} = \pi(1 - \pi) \sum_{g=1}^{G} n_g {\mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}}^{2}.
> \tag{5}$$

> **NOTE:**
>
> *Proof*. By [Solution 5](#sol-trend-null-variance).

> **NOTE:**
>
> **Example 19 (The trend statistic of WCGS beside its distribution under equal risks)**
>
> Show code
>
> ``` downlit
> trend_variance <- risk_all * (1 - risk_all) *
>   sum(wcgs_trend$n * wcgs_trend$x_centered^2)
> trend_sd <- sqrt(trend_variance)
> trend_sd
> #> [1] 17.9994
> ```
>
> With the [risk](#def-outcome-risk) of all the men together put in for $\pi$, the [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) of the [trend statistic](#def-trend-statistic) is 18. The [observed value](https://morrison-lab.github.io/pds/random-variables.html#def-realization), 114.9, is 6.4 standard deviations above 0, far out in the tail of the curve in [Figure 4](#fig-wcgs-trend-null).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > trend_grid <- seq(-130, 130, by = 1)
> >
> > tibble::tibble(trend = trend_grid) |>
> >   dplyr::mutate(density = dnorm(trend, sd = trend_sd)) |>
> >   labelled::set_variable_labels(
> >     trend = "Trend statistic",
> >     density = "Probability density"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = trend, y = density) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(xintercept = trend_statistic, linetype = "dashed")
> > ```
> >
> > [![A bell curve centered at 0 that is close to 0 beyond about 55 on either side. A dashed vertical line at about 115 stands far to the right of it.](categorical-tests_files/figure-revealjs/wcgs-trend-null-plot-1.png)](categorical-tests_files/figure-revealjs/wcgs-trend-null-plot-1.png "Figure 4: The curve is the normal approximation to the distribution of the trend statistic if every age group had the same risk. The dashed line marks the observed value.")
> >
> > Figure 4: The curve is the [normal](https://morrison-lab.github.io/pds/random-variables.html#def-normal) approximation to the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of the [trend statistic](#def-trend-statistic) if every age group had the same [risk](#def-outcome-risk). The dashed line marks the [observed value](https://morrison-lab.github.io/pds/random-variables.html#def-realization).

## 3.3 The test for trend

> **NOTE:**
>
> **Definition 13 (Cochran-Armitage test for trend)** The **Cochran-Armitage test for trend** assesses the [null hypothesis](inference.llms.md#def-null-hypothesis) that the [risk](#def-outcome-risk) is the same in every one of $G$ ordered groups [\[11\]](#ref-armitage1955tests), [\[12\]](#ref-wikipedia_cochran_armitage). Let $\hat{\pi} = \sum_{g=1}^{G} D_g / n$ be the [estimated](estimation.llms.md#def-estimate) risk of all the groups together. Put it in [Theorem 8](#thm-trend-null-variance) to estimate the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\hat{V}$ of the [trend statistic](#def-trend-statistic) $T$:
>
> $$\hat{V} \stackrel{\text{def}}{=}\hat{\pi} (1 - \hat{\pi}) \sum_{g=1}^{G} n_g {\mathopen{}\left(x_g - {\bar{x}}\right)\mathclose{}}^{2}.
> \tag{6}$$
>
> The [test statistic](inference.llms.md#def-test-statistic) is
>
> $$X^2_{\text{CA}} \stackrel{\text{def}}{=}\frac{T^2}{\hat{V}}.
> \tag{7}$$
>
> Its [p-value](inference.llms.md#def-p-value) is ${\Pr\mathopen{}\left(W \ge X^2_{\text{CA}}\right)\mathclose{}}$, where $W$ has the [chi-square distribution](inference.llms.md#def-chi-square-dist) $\chi^2_1$.

> **NOTE:**
>
> **Example 20 (Testing for a trend of heart disease with age in WCGS)**
>
> Show code
>
> ``` downlit
> wcgs_trend_test <- tibble::tibble(
>   statistic = trend_statistic^2 / trend_variance
> ) |>
>   dplyr::mutate(p_value = pchisq(statistic, df = 1, lower.tail = FALSE))
> wcgs_trend_test
> ```
>
> [`prop.trend.test()`](https://rdrr.io/r/stats/prop.trend.test.html) reports the same [test statistic](inference.llms.md#def-test-statistic) and [p-value](inference.llms.md#def-p-value):
>
> Show code
>
> ``` downlit
> wcgs_age |>
>   with(prop.trend.test(x = chd, n = n))
> #> 
> #>  Chi-squared Test for Trend in Proportions
> #> 
> #> data:  chd out of n ,
> #>  using scores: 1 2 3 4 5
> #> X-squared = 40.77, df = 1, p-value = 1.71e-10
> ```
>
> A p-value this small would be very unusual if men of every age group had the same [risk](#def-outcome-risk) of CHD. The [trend statistic](#def-trend-statistic) is positive, so the risk rises with age, as in [Figure 5](#fig-wcgs-age-risk).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > wcgs_age |>
> >   dplyr::mutate(percent = 100 * chd / n) |>
> >   labelled::set_variable_labels(
> >     age = "Age at entry (years)",
> >     percent = "Men with CHD (%)"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = age, y = percent) +
> >   ggplot2::geom_point(size = 3) +
> >   ggplot2::geom_hline(yintercept = 100 * risk_all, linetype = "dashed") +
> >   ggplot2::expand_limits(y = 0)
> > ```
> >
> > [![Five dots for the percentage of men with coronary heart disease by age group. It is about 6 percent for ages 35 to 40, 5 percent for ages 41 to 45, 9 percent for ages 46 to 50, 12 percent for ages 51 to 55, and 15 percent for ages 56 to 60. A dashed line marks 8 percent, the percentage for all the men.](categorical-tests_files/figure-revealjs/wcgs-age-risk-plot-1.png)](categorical-tests_files/figure-revealjs/wcgs-age-risk-plot-1.png "Figure 5: Each dot is the estimated risk of CHD in one age group, as a percentage. The dashed line marks the risk of all the men together.")
> >
> > Figure 5: Each dot is the [estimated](estimation.llms.md#def-estimate) [risk](#def-outcome-risk) of CHD in one age group, as a percentage. The dashed line marks the risk of all the men together.

> **NOTE:**
>
> *Remark 7* (The groups’ numbers choose the pattern that the test looks for). The [Cochran-Armitage test](#def-cochran-armitage-test) is most likely to find a [risk](#def-outcome-risk) that rises or falls steadily with the numbers $x_g$. It can miss a risk that rises and then falls, because some terms of $T$ are then positive and others negative, so $T$ can be near zero. The [chi-square test](#def-chi-square-test) of the whole table ignores the order, so it looks for any difference between the groups. Choose the numbers before looking at the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome).

> **NOTE:**
>
> Vittinghoff et al. [\[1, Sec. 3.4.3\]](#ref-vittinghoff2e) covers exposures with more than two categories.

# 4 Further reading

- Sections 4.6 to 4.8 of Lange’s *Mathematical and Statistical Methods for Genetic Analysis* [\[13\]](#ref-lange2002genetic) cover exact tests of independence, case-control association tests, and the transmission/disequilibrium test, with genetic examples.
- [MATH 342, Statistical Methods I](https://catalog.wwu.edu/preview_course_nopop.php?catoid=23&coid=164354) at Western Washington University covers [chi-square tests](#def-chi-square-test), [linear regression](correlation-regression.llms.md#def-linear-regression), and [one-way analysis of variance](basic-statistical-methods.llms.md#def-one-way-anova).

# Definitions on this page

- [Definition 1 (Expected count under independence)](#def-expected-count)
- [Definition 2 (Pearson’s chi-square test of independence)](#def-chi-square-test)
- [Definition 3 (Fisher’s exact test)](#def-fishers-exact)
- [Definition 4 (Risk of a binary outcome (also called the incidence proportion or cumulative incidence))](#def-outcome-risk)
- [Definition 5 (Reference group)](#def-reference-group)
- [Definition 6 (Risk difference (also called the absolute risk reduction))](#def-risk-difference)
- [Definition 7 (Risk ratio (also called the relative risk, relative risk ratio or probability ratio))](#def-risk-ratio)
- [Definition 8 (Odds ratio)](#def-odds-ratio)
- [Definition 9 (Case)](#def-case)
- [Definition 10 (Control)](#def-control)
- [Definition 11 (Case-control study)](#def-case-control-study)
- [Definition 12 (Trend statistic)](#def-trend-statistic)
- [Definition 13 (Cochran-Armitage test for trend)](#def-cochran-armitage-test)

# References

\[1\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

\[2\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[3\]

Wikipedia contributors, “Contingency table — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Contingency_table>

\[4\]

Wikipedia contributors, “Pearson’s chi-squared test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Pearson%27s_chi-squared_test>

\[5\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[6\]

Wikipedia contributors, “Fisher’s exact test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Fisher%27s_exact_test>

\[7\]

Wikipedia contributors, “Relative risk — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Relative_risk>

\[8\]

K. J. Rothman, T. L. Lash, T. J. VanderWeele, and S. Haneuse, *Modern epidemiology*, 4th ed. Philadelphia: Wolters Kluwer, 2021.

\[9\]

Wikipedia contributors, “Absolute risk reduction — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Absolute_risk_reduction>

\[10\]

Wikipedia contributors, “Odds ratio — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Odds_ratio>

\[11\]

P. Armitage, “Tests for linear trends in proportions and frequencies,” *Biometrics*, vol. 11, no. 3, pp. 375–386, 1955, doi: [10.2307/3001775](https://doi.org/10.2307/3001775).

\[12\]

Wikipedia contributors, “Cochran–Armitage test for trend — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Cochran-Armitage_test_for_trend>

\[13\]

K. Lange, *Mathematical and statistical methods for genetic analysis*, 2nd ed. in Statistics for biology and health. Springer, 2002. doi: [10.1007/978-0-387-21750-5](https://doi.org/10.1007/978-0-387-21750-5).

Back to top
