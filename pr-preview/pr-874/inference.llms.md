# Statistical Inference

Code

Published

Last modified: 2027-01-01 08:59:45 (PST)

# 1 Inference

> **NOTE:**
>
> **Definition 1 (Statistical inference)** **Statistical inference** is the process of analyzing data to learn about the shape and structure of the probability distribution that generated those data.

This definition is adapted from Wikipedia’s [\[1\]](#ref-wp:statinference).

> **NOTE:**
>
> **Example 1 (Inference about cholesterol in the WCGS population)** The [WCGS](data.llms.md#sec-wcgs-data) measured total cholesterol in 3,142 of its 3,154 participants. Using those measurements to learn about the distribution of cholesterol among men like the participants, for example its population mean, and quantifying how uncertain that knowledge is, is statistical inference.

Statistical inference typically consists of two steps:

1.  fitting a statistical model to data;
2.  summarizing our uncertainty about the parameters of the fitted model, based on the data (and, in Bayesian inference, on prior beliefs).

There are two predominant paradigms for statistical inference:

- frequentist inference, which treats parameters as fixed unknown constants;
- Bayesian inference, which treats parameters as random variables with prior distributions.

# 2 Hypothesis tests

## 2.1 Hypotheses

> **NOTE:**
>
> **Definition 2 (Null hypothesis)** The **null hypothesis**, written $H_0$, is a specific claim about the parameters of a statistical model, which a hypothesis test assesses against the data.
>
> Source: Wikipedia contributors [\[2\]](#ref-wikipedia_statistical_hypothesis_test).

> **NOTE:**
>
> *Remark 1* (Why it is called the null hypothesis). The [null hypothesis](#def-null-hypothesis) is whichever claim the test is set up to try to reject; it need not say that an effect is zero or absent. For example, $H_0: \theta= \theta_0$ is a null hypothesis for any value $\theta_0$, not only for $\theta_0 = 0$. Many null hypotheses do say that an effect is zero, so a reader who meets “null” next to “no effect” can read the two as one idea. Fisher [\[3\]](#ref-fisher1935design) called this hypothesis the “null hypothesis”, and wrote that it “is never proved or established, but is possibly disproved, in the course of experimentation”.

> **NOTE:**
>
> **Definition 3 (Alternative hypothesis)** The **alternative hypothesis**, written $H_1$ or $H_A$, is the claim that a hypothesis test weighs the data as evidence *for*, against the [null hypothesis](#def-null-hypothesis).

> **NOTE:**
>
> **Definition 4 (Two-sided alternative)** For a null hypothesis that a parameter equals a value, such as $H_0: \theta= \theta_0$, the **two-sided alternative** is that the parameter differs from that value in either direction: $H_1: \theta\ne \theta_0$.
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_one_and_two_tailed_tests).

> **NOTE:**
>
> **Example 2 (Cholesterol and CHD in the WCGS)** Let $\mu_1$ and $\mu_0$ be the population mean cholesterol of men who do and do not have a CHD event by 1969, in the population the WCGS sampled. A comparison of the two groups tests the null hypothesis that the population means are equal against the [two-sided alternative](#def-two-sided-alternative) that they differ:
>
> $$H_0: \mu_1 = \mu_0 \qquad H_1: \mu_1 \ne \mu_0$$

## 2.2 p-values

> **NOTE:**
>
> **Definition 5 (Test statistic)** A **test statistic** $T$ is a function of the data whose distribution under the [null hypothesis](#def-null-hypothesis) is known, exactly or approximately, and whose larger values are more extreme, meaning less consistent with $H_0$ and more consistent with $H_1$.
>
> Source: Wikipedia contributors [\[5\]](#ref-wikipedia_test_statistic).

> **NOTE:**
>
> **Definition 6 (p-value)** Given a [test statistic](#def-test-statistic) $T$ whose observed value is $t$, the **p-value** is the probability that $T$ is at least as extreme as the value observed, computed with the data distributed as the [null hypothesis](#def-null-hypothesis) specifies:
>
> $$p \stackrel{\text{def}}{=}\Pr_{H_0}(T \ge t)$$
>
> If the null hypothesis allows more than one distribution (a *composite* null hypothesis, such as $H_0: \mu_1 = \mu_0$ with unknown variances), the p-value is the largest such probability over those distributions, or an approximation to it.
>
> Source: Wikipedia contributors [\[6\]](#ref-wikipedia_p_value).

> **NOTE:**
>
> *Remark 2* (A p-value is not the probability that the null hypothesis is true). A p-value is computed assuming $H_0$ is true, so it is not the probability that $H_0$ is true given the data.

> **NOTE:**
>
> **Definition 7 (Significance level)** A hypothesis test with **significance level** $\alpha$ rejects the [null hypothesis](#def-null-hypothesis) when the [p-value](#def-p-value) is at most $\alpha$.
>
> Source: Wikipedia contributors [\[7\]](#ref-wikipedia_statistical_significance).

> **NOTE:**
>
> *Remark 3* (Choosing a significance level). $\alpha= 0.05$ is a common convention, not a rule. When $H_0$ is true and the p-value is computed exactly, a test with significance level $\alpha$ rejects $H_0$ with probability at most $\alpha$; for a test based on an approximate p-value, such as a large-sample test, this holds only approximately.

> **NOTE:**
>
> **Definition 8 (Statistically significant)** A result is **statistically significant** at level $\alpha$ if it leads a test with [significance level](#def-significance-level) $\alpha$ to reject the null hypothesis.

> **NOTE:**
>
> *Remark 4* (“Significant” does not mean large or important). In “[statistically significant](#def-statistically-significant)”, “significant” means that the data signify, that is, give evidence, that the [null hypothesis](#def-null-hypothesis) is false at the chosen [significance level](#def-significance-level). It does not mean that the effect is large or important: a tiny effect can give a small [p-value](#def-p-value) in a large [sample](exploratory-descriptive.llms.md#def-sample), and a large effect can give a large p-value in a small sample. The American Statistical Association’s statement on p-values puts it directly: “A p-value, or statistical significance, does not measure the size of an effect or the importance of a result” [\[8, p. 132\]](#ref-wasserstein2016asa). The [Interpretation of negative findings](#interpretation-of-negative-findings) section, later on this page, gives an example.

> **NOTE:**
>
> **Example 3 (Testing whether population mean cholesterol differs by CHD status)** Continuing [Example 2](#exm-hypotheses-wcgs), let $\bar x_1$ and $\bar x_0$ be the two groups’ sample mean cholesterol, with sample variances $s_1^2$ and $s_0^2$ and sample sizes $n_1$ and $n_0$. By the [central limit theorem](https://morrison-lab.github.io/pds/limit-theorems.html#sec-clt), when $H_0$ holds and the samples are large, the statistic
>
> $$Z \stackrel{\text{def}}{=}\frac{\bar x_1 - \bar x_0}{\sqrt{s_1^2/n_1 + s_0^2/n_0}}$$
>
> has approximately a standard Gaussian distribution. Extreme values in either direction are evidence for the two-sided $H_1$, so the test statistic is $T = \mathopen{}\left|Z\right|\mathclose{}$, and the p-value is $\Pr(\mathopen{}\left|Z\right|\mathclose{} \ge \mathopen{}\left|z\right|\mathclose{}) = 2\Phi(-\mathopen{}\left|z\right|\mathclose{})$, where $\Phi$ is the standard Gaussian CDF.
>
> ``` downlit
> chol_by_chd <- split(wcgs$chol, wcgs$chd69) |>
>   lapply(function(x) x[!is.na(x)])
> x1 <- chol_by_chd[["Yes"]]
> x0 <- chol_by_chd[["No"]]
> diff_means <- mean(x1) - mean(x0)
> se_diff <- sqrt(var(x1) / length(x1) + var(x0) / length(x0))
> z <- diff_means / se_diff
> p_value <- 2 * pnorm(-abs(z))
> c(difference = diff_means, se = se_diff, z = z, p_value = p_value)
> #>  difference          se           z     p_value 
> #> 2.58087e+01 3.17988e+00 8.11626e+00 4.80780e-16
> ```
>
> The p-value is far below 0.05, so at significance level 0.05 the test rejects $H_0$: the data provide [statistically significant](#def-statistically-significant) evidence that population mean cholesterol differs between the two groups.

> **NOTE:**
>
> 5MinuteAI explains [hypothesis testing](https://www.youtube.com/watch?v=Plya_ZXkOvs) in five minutes, following the University of Washington’s CSE 312 [\[9\]](#ref-fiveminuteai_probstat).

> **NOTE:**
>
> - Hogg et al. [\[10, Sec. 8.1, pp. 361–368\]](#ref-hoggtanis2015) covers tests about one mean.
> - Hogg et al. [\[10, Sec. 8.6, pp. 403–409\]](#ref-hoggtanis2015) covers power of a statistical test.
> - Casella and Berger [\[11, Sec. 8.3, pp. 382–401\]](#ref-CaseBerg01) covers methods of evaluating tests.
> - Rice [\[12, Sec. 9.2, pp. 331–336\]](#ref-rice2007mathematical) covers the Neyman–Pearson paradigm.

# 3 Reference distributions

The tests on this page compare a test statistic with one of three families of [distributions](https://morrison-lab.github.io/pds/random-variables.html#def-distribution). Each family is defined by its [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf). A [theorem](https://morrison-lab.github.io/mcs/chapters/direct-proof.html#def-theorem) after each definition builds the family from [mutually independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal).

> **NOTE:**
>
> **Definition 9 (Chi-square distribution)** Let $\operatorname{df}\in {\mathbb{Z}_{> 0}}$. A [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$ has the **chi-square distribution with** $\operatorname{df}$ degrees of freedom, written $X\sim \chi^{2}_{\operatorname{df}}$, if $X$ is [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) with [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf):
>
> $${\mathbb{p}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}\begin{cases}
> \frac{1}{2^{\operatorname{df}/2} \Gamma(\operatorname{df}/2)} \, x^{\operatorname{df}/2 - 1} \text{e}^{-x/2}, & x> 0 \\
> 0, & x\le 0
> \end{cases}
> \tag{1}$$
>
> where $\Gamma$ is the [gamma function](https://morrison-lab.github.io/mds/calculus-ftc.html#def-gamma-function).
>
> Source: Wikipedia contributors [\[13\]](#ref-wikipedia_chi_squared_distribution).

> **NOTE:**
>
> **Example 4 (Chi-square densities for several degrees of freedom)** [Figure 1](#fig-chi-square-densities) plots the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) in [Equation 1](#eq-chi-square-density) for $\operatorname{df}= 1, 2, 4, 8$. For $\operatorname{df}\le 2$, the density decreases on $(0, \infty)$, so its values are largest near $0$. For $\operatorname{df}\ge 3$, it is largest at $x= \operatorname{df}- 2$, so its peak moves right as $\operatorname{df}$ grows.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > df_values <- c(1, 2, 4, 8)
> > x_grid <- seq(0.05, 15, length.out = 300)
> > y_window <- c(0, 0.6)
> >
> > df_table <- tibble::tibble(`degrees of freedom` = df_values)
> > x_table <- tibble::tibble(x = x_grid)
> >
> > chi_square_curves <- df_table |>
> >   dplyr::cross_join(x_table) |>
> >   dplyr::mutate(
> >     density = dchisq(x, df = `degrees of freedom`),
> >     `degrees of freedom` = factor(`degrees of freedom`)
> >   )
> >
> > chi_square_curves |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = x,
> >     y = density,
> >     col = `degrees of freedom`
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::coord_cartesian(ylim = y_window) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Line graph of four chi-square densities against x from 0 to 15. The densities for 1 and 2 degrees of freedom decrease from their largest values near 0. The densities for 4 and 8 degrees of freedom rise to a peak, at x = 2 and x = 6, and then fall, and the density for 8 degrees of freedom is the most spread out.](inference_files/figure-revealjs/unnamed-chunk-2-1.png)](inference_files/figure-revealjs/unnamed-chunk-2-1.png "Figure 1: Densities of the chi-square distribution with 1, 2, 4, and 8 degrees of freedom ")
> >
> > Figure 1: [Densities](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of the [chi-square distribution](#def-chi-square-dist) with 1, 2, 4, and 8 degrees of freedom

> **NOTE:**
>
> **Exercise 1 (Density of the square of a standard Gaussian)** Let $Z$ have the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal).
>
> Find the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $Z^2$ at every $x> 0$.

> **NOTE:**
>
> *Solution 1*. Start from the [cumulative distribution function](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-cdf) of $Z^2$. For every $x> 0$:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(Z^2 \le x\right)\mathclose{}} \\
> &\quad = {\Pr\mathopen{}\left(Z\in \mathopen{}\left[-\sqrt{x}, \sqrt{x}\right]\mathclose{}\right)\mathclose{}} \\
> &\qquad \text{(take square roots)} \\
> &\quad = {\Pr\mathopen{}\left(Z\le \sqrt{x}\right)\mathclose{}} - {\Pr\mathopen{}\left(Z\le -\sqrt{x}\right)\mathclose{}} \\
> &\qquad \text{(} Z\text{ is continuous)}
> \end{aligned}
> \tag{2}$$
>
> Take the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of both sides. The derivative of the cumulative distribution function is the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf):
>
> $$\begin{aligned}
> &{\mathbb{p}\mathopen{}\left(Z^2 = x\right)\mathclose{}} \\
> &\quad = \frac{\partial}{\partial x} {\Pr\mathopen{}\left(Z\le \sqrt{x}\right)\mathclose{}} - \frac{\partial}{\partial x} {\Pr\mathopen{}\left(Z\le -\sqrt{x}\right)\mathclose{}} \\
> &\qquad \text{(derivative of a difference)} \\
> &\quad = {\mathbb{p}\mathopen{}\left(Z= \sqrt{x}\right)\mathclose{}} \cdot\frac{1}{2\sqrt{x}} - {\mathbb{p}\mathopen{}\left(Z= -\sqrt{x}\right)\mathclose{}} \cdot\frac{-1}{2\sqrt{x}} \\
> &\qquad \text{(chain rule)} \\
> &\quad = {\mathbb{p}\mathopen{}\left(Z= \sqrt{x}\right)\mathclose{}} \cdot\frac{1}{2\sqrt{x}} + {\mathbb{p}\mathopen{}\left(Z= -\sqrt{x}\right)\mathclose{}} \cdot\frac{1}{2\sqrt{x}} \\
> &\qquad \text{(subtracting a negative)} \\
> &\quad = {\mathbb{p}\mathopen{}\left(Z= \sqrt{x}\right)\mathclose{}} \cdot\frac{1}{2\sqrt{x}} + {\mathbb{p}\mathopen{}\left(Z= \sqrt{x}\right)\mathclose{}} \cdot\frac{1}{2\sqrt{x}} \\
> &\qquad \text{(the density is even)} \\
> &\quad = {\mathbb{p}\mathopen{}\left(Z= \sqrt{x}\right)\mathclose{}} \cdot\frac{1}{\sqrt{x}} \\
> &\qquad \text{(add the two halves)} \\
> &\quad = \frac{1}{\sqrt{2\pi}} \, \text{e}^{-x/2} \cdot\frac{1}{\sqrt{x}} \\
> &\qquad \text{(standard Gaussian density)} \\
> &\quad = \frac{1}{\sqrt{2\pi}} \, x^{1/2 - 1} \text{e}^{-x/2} \\
> &\qquad \text{(} \tfrac{1}{\sqrt{x}} = x^{1/2 - 1} \text{)}
> \end{aligned}
> \tag{3}$$
>
> The second step is the [chain rule](https://morrison-lab.github.io/mds/calculus-derivatives.html#thm-chain-rule), with $\sqrt{x}$ and $-\sqrt{x}$ as the [inner functions](https://morrison-lab.github.io/mcs/chapters/functions.html#def-inner-function).

> **NOTE:**
>
> **Exercise 2 (Density of a sum of two independent chi-square variables)** Let $V_1$ and $V_2$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), and let each have a [chi-square distribution](#def-chi-square-dist).
>
> Express the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $V_1 + V_2$ at $x> 0$ as an [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) that uses the densities of $V_1$ and $V_2$.

> **NOTE:**
>
> *Solution 2*. The chi-square variables $V_1$ and $V_2$ are positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one. Their [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) is at most $x$ exactly for $V_1$ between $0$ and $x$ and $V_2$ between $0$ and $x- V_1$:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(V_1 + V_2 \le x\right)\mathclose{}} \\
> &\quad = \int_{0}^{x} \int_{0}^{x- v_1} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, dv_2 \, dv_1 \\
> &\qquad \text{(independence)} \\
> &\quad = \int_{0}^{x} \int_{v_1}^{x} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = u- v_1\right)\mathclose{}} \, du\, dv_1 \\
> &\qquad \text{(substitute } v_2 = u- v_1 \text{)} \\
> &\quad = \int_{0}^{x} \int_{0}^{u} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = u- v_1\right)\mathclose{}} \, dv_1 \, du\\
> &\qquad \text{(Tonelli)}
> \end{aligned}
> \tag{4}$$
>
> The first step uses the [product of the two densities as the joint density](https://morrison-lab.github.io/pds/independence.html#thm-indpt-density). The last step is [Tonelli’s theorem](https://morrison-lab.github.io/mds/calculus-double-integrals.html#thm-tonelli-measure). The last line is an [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) over $u$ from $0$ to $x$, and its [integrand](https://morrison-lab.github.io/mds/calculus-integration.html#def-integrand) is never negative, so that integrand is a [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of the sum. At $u= x$, it is:
>
> $$\begin{aligned}
> &{\mathbb{p}\mathopen{}\left(V_1 + V_2 = x\right)\mathclose{}} \\
> &\quad = \int_{0}^{x} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = x- v_1\right)\mathclose{}} \, dv_1
> \end{aligned}
> \tag{5}$$

> **NOTE:**
>
> **Theorem 1 (A sum of squared standard Gaussians has a chi-square distribution)** Let $Z_1, \ldots, Z_{\operatorname{df}}$ be [mutually independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable), each with the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal). Then the sum of their squares has the [chi-square distribution](#def-chi-square-dist) with $\operatorname{df}$ degrees of freedom:
>
> $$Z_1^2 + \cdots + Z_{\operatorname{df}}^2 \sim \chi^{2}_{\operatorname{df}}
> \tag{6}$$
>
> Source: Wikipedia contributors [\[13\]](#ref-wikipedia_chi_squared_distribution).

> **NOTE:**
>
> *Proof*. The proof is by [induction](https://morrison-lab.github.io/mcs/chapters/induction.html#def-proof-by-induction) on $\operatorname{df}$.
>
> **The case** $\operatorname{df}= 1$. For every $x> 0$:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(Z_1^2 \le x\right)\mathclose{}}
> &= {\Pr\mathopen{}\left(Z_1 \in \mathopen{}\left[-\sqrt{x}, \sqrt{x}\right]\mathclose{}\right)\mathclose{}}
> && \text{(take square roots)} \\
> &= \int_{-\sqrt{x}}^{\sqrt{x}} \frac{1}{\sqrt{2\pi}} \, \text{e}^{-z^2/2} \, dz
> && \text{(definition of the standard Gaussian density)} \\
> &= 2 \int_{0}^{\sqrt{x}} \frac{1}{\sqrt{2\pi}} \, \text{e}^{-z^2/2} \, dz
> && \text{(the integrand is an even function)} \\
> &= 2 \int_{0}^{x} \frac{1}{\sqrt{2\pi}} \, \text{e}^{-u/2} \, \frac{1}{2\sqrt{u}} \, du
> && \text{(substitute } z= \sqrt{u} \text{, } dz= \tfrac{1}{2\sqrt{u}} \, du\text{)} \\
> &= \int_{0}^{x} \frac{1}{\sqrt{2\pi}} \, \text{e}^{-u/2} \, \frac{1}{\sqrt{u}} \, du
> && \text{(multiply } 2 \text{ by } \tfrac{1}{2} \text{)} \\
> &= \int_{0}^{x} \frac{1}{\sqrt{2\pi}} \, u^{1/2 - 1} \text{e}^{-u/2} \, du
> && \text{(} \tfrac{1}{\sqrt{u}} = u^{1/2 - 1} \text{)}
> \end{aligned}
> \tag{7}$$
>
> The second step uses the [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with mean $0$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $1$, and the third is the rule for the [integral of an even function](https://morrison-lab.github.io/mds/calculus-ftc.html#thm-integral-even-function). The last [integrand](https://morrison-lab.github.io/mds/calculus-integration.html#def-integrand) is [continuous](https://morrison-lab.github.io/mds/calculus-integration.html#def-continuous) for $u> 0$, so by the [fundamental theorem of calculus](https://morrison-lab.github.io/mds/calculus-ftc.html#thm-ftc-part1), its value at $x$ is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [cumulative distribution function](https://morrison-lab.github.io/pds/random-variables.html#def-cdf) of $Z_1^2$. For $x\le 0$, that function is $0$: a [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) is never negative, and $Z_1$ is a [continuous random variable](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), so the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that its square is $0$ is $0$. So $Z_1^2$ is [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), and the [derivative of its cumulative distribution function is its density](https://morrison-lab.github.io/pds/random-variables.html#thm-cdf-derivative-density). This density is a constant times $x^{1/2 - 1} \text{e}^{-x/2}$ for $x> 0$, and $0$ for $x\le 0$.
>
> By [Equation 1](#eq-chi-square-density), the $\chi^{2}_{1}$ density has the same form. [Every density integrates to one](https://morrison-lab.github.io/pds/random-variables.html#thm-density-sums-to-one), so the two constants are equal. Thus $Z_1^2 \sim \chi^{2}_{1}$.
>
> **From** $\operatorname{df}$ to $\operatorname{df}+ 1$. Suppose that the result holds for every [collection](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-collection) of $\operatorname{df}$ such [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable), and let $Z_1, \ldots, Z_{\operatorname{df}+ 1}$ be [mutually independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) random variables, each with the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal). Let $V_1 = Z_1^2 + \cdots + Z_{\operatorname{df}}^2$ and $V_2 = Z_{\operatorname{df}+ 1}^2$. Then $V_1 \sim \chi^{2}_{\operatorname{df}}$ by that assumption, and $V_2 \sim \chi^{2}_{1}$ by the first case.
>
> $V_1$ and $V_2$ are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), because they are [functions](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of two separate groups of independent variables. The densities show why that is enough. The [joint density](https://morrison-lab.github.io/pds/random-variables.html#def-joint-pdf) of $Z_1, \ldots, Z_{\operatorname{df}+ 1}$ is the [product of their densities](https://morrison-lab.github.io/pds/independence.html#thm-indpt-density). An [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) about $V_1$ restricts only the first $\operatorname{df}$ variables, and an event about $V_2$ restricts only the last one. So the probability of both events is a product of two integrals: one over the first $\operatorname{df}$ variables, and one over the last variable. These two integrals are the probabilities of the two events.
>
> By [Equation 1](#eq-chi-square-density), $V_1$ and $V_2$ are positive with probability one. So ${\Pr\mathopen{}\left(V_1 + V_2 \le x\right)\mathclose{}} = 0$ for $x\le 0$. For every $x> 0$:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(V_1 + V_2 \le x\right)\mathclose{}}
> &= \int_{0}^{x} \int_{0}^{x- v_1} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, dv_2 \, dv_1
> && \text{(independence)} \\
> &= \int_{0}^{x} \int_{v_1}^{x} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = u- v_1\right)\mathclose{}} \, du\, dv_1
> && \text{(substitute } v_2 = u- v_1 \text{, } dv_2 = du\text{)} \\
> &= \int_{0}^{x} \int_{0}^{u} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = u- v_1\right)\mathclose{}} \, dv_1 \, du
> && \text{(change the order of integration)}
> \end{aligned}
> \tag{8}$$
>
> The first step uses the [product of the two densities as the joint density](https://morrison-lab.github.io/pds/independence.html#thm-indpt-density). The last step is [Tonelli’s theorem](https://morrison-lab.github.io/mds/calculus-double-integrals.html#thm-tonelli-measure), which applies because the integrand is never negative. Both orders cover the same triangle, where $v_1$ runs from $0$ to $u$ and $u$ runs up to $x$. Let ${g\mathopen{}\left(u\right)\mathclose{}}$ be the inner integral in the last line. For every $x> 0$:
>
> $$\begin{aligned}
> {g\mathopen{}\left(x\right)\mathclose{}}
> &= \int_{0}^{x} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = x- v_1\right)\mathclose{}} \, dv_1
> && \text{(definition of } g\text{)} \\
> &\propto \int_{0}^{x} v_1^{\operatorname{df}/2 - 1} \text{e}^{-v_1/2} \, {\mathopen{}\left(x- v_1\right)\mathclose{}}^{1/2 - 1} \text{e}^{-(x- v_1)/2} \, dv_1
> && \text{(definition of the chi-square density)} \\
> &= \int_{0}^{x} v_1^{\operatorname{df}/2 - 1} {\mathopen{}\left(x- v_1\right)\mathclose{}}^{1/2 - 1} \, \text{e}^{-x/2} \, dv_1
> && \text{(add the exponents of } \text{e}\text{)} \\
> &= \text{e}^{-x/2} \int_{0}^{x} v_1^{\operatorname{df}/2 - 1} {\mathopen{}\left(x- v_1\right)\mathclose{}}^{1/2 - 1} \, dv_1
> && \text{(factor out } \text{e}^{-x/2} \text{)} \\
> &= \text{e}^{-x/2} \int_{0}^{1} {\mathopen{}\left(xu\right)\mathclose{}}^{\operatorname{df}/2 - 1} {\mathopen{}\left(x- xu\right)\mathclose{}}^{1/2 - 1} \, x\, du
> && \text{(substitute } v_1 = xu\text{, } dv_1 = x\, du\text{)} \\
> &= \text{e}^{-x/2} \int_{0}^{1} {\mathopen{}\left(xu\right)\mathclose{}}^{\operatorname{df}/2 - 1} {\mathopen{}\left(x\mathopen{}\left[1 - u\right]\mathclose{}\right)\mathclose{}}^{1/2 - 1} \, x\, du
> && \text{(factor } x\text{ out of } x- xu\text{)} \\
> &= \text{e}^{-x/2} \int_{0}^{1} x^{\operatorname{df}/2 - 1} u^{\operatorname{df}/2 - 1} \, x^{1/2 - 1} {\mathopen{}\left(1 - u\right)\mathclose{}}^{1/2 - 1} \, x\, du
> && \text{(power of a product)} \\
> &= x^{\operatorname{df}/2 - 1} \, x^{1/2 - 1} \, x\, \text{e}^{-x/2} \int_{0}^{1} u^{\operatorname{df}/2 - 1} {\mathopen{}\left(1 - u\right)\mathclose{}}^{1/2 - 1} \, du
> && \text{(factor out the powers of } x\text{)} \\
> &= x^{(\operatorname{df}+ 1)/2 - 1} \text{e}^{-x/2} \int_{0}^{1} u^{\operatorname{df}/2 - 1} {\mathopen{}\left(1 - u\right)\mathclose{}}^{1/2 - 1} \, du
> && \text{(add the exponents of } x\text{)} \\
> &\propto x^{(\operatorname{df}+ 1)/2 - 1} \text{e}^{-x/2}
> && \text{(the integral does not depend on } x\text{)}
> \end{aligned}
> \tag{9}$$
>
> Here, $\propto$ [denotes](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) that the two sides are [proportional](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportional) as $x$ varies: the constant factor between them does not depend on $x$. So $g$ is [continuous at](https://morrison-lab.github.io/mds/calculus-integration.html#def-continuous) every positive number, and as in the first case, $V_1 + V_2$ is continuous with density ${g\mathopen{}\left(x\right)\mathclose{}}$ for $x> 0$ and $0$ for $x\le 0$. By [Equation 1](#eq-chi-square-density), the $\chi^{2}_{\operatorname{df}+ 1}$ density is also a constant times $x^{(\operatorname{df}+ 1)/2 - 1} \text{e}^{-x/2}$ for $x> 0$, and $0$ for $x\le 0$. Both densities integrate to one, so the two constants are equal. Thus $Z_1^2 + \cdots + Z_{\operatorname{df}+ 1}^2 \sim \chi^{2}_{\operatorname{df}+ 1}$.

> **NOTE:**
>
> **Example 5 (The 0.95 quantile of** $\chi^{2}_{1}$) By [Theorem 1](#thm-chi-square-sum-squares), $Z^2$ is a $\chi^{2}_{1}$ [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) for a [standard Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) $Z$. For every $x\ge 0$, the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that $Z^2$ is at most $x$ is the event that $Z$ lies between $-\sqrt{x}$ and $\sqrt{x}$:
>
> $${\Pr\mathopen{}\left(Z^2 \le x\right)\mathclose{}} = {\Pr\mathopen{}\left(Z\in \mathopen{}\left[-\sqrt{x}, \sqrt{x}\right]\mathclose{}\right)\mathclose{}}
> \tag{10}$$
>
> So the 0.95 quantile of $\chi^{2}_{1}$ is the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the 0.975 quantile of the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal), as [Figure 2](#fig-chi-square-quantile) shows:
>
> ``` downlit
> c(chisq = qchisq(0.95, df = 1), gaussian_squared = qnorm(0.975)^2)
> #>            chisq gaussian_squared 
> #>          3.84146          3.84146
> ```
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > chisq_quantile <- qchisq(0.95, df = 1)
> > x_grid <- seq(0.02, 8, length.out = 300)
> > y_window <- c(0, 1)
> > chisq_density <- dchisq(x_grid, df = 1)
> >
> > chisq_curve <- tibble::tibble(
> >   x = x_grid,
> >   density = chisq_density
> > )
> >
> > chisq_curve |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = x, y = density) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(xintercept = chisq_quantile, linetype = "dashed") +
> >   ggplot2::coord_cartesian(ylim = y_window)
> > ```
> >
> > [![Line graph of the chi-square density with 1 degree of freedom against x from 0 to 8. The density decreases from its largest values near 0. A dashed vertical line marks the 0.95 quantile.](inference_files/figure-revealjs/unnamed-chunk-4-1.png)](inference_files/figure-revealjs/unnamed-chunk-4-1.png "Figure 2: The \chi^{2}_{1} density, with its 0.95 quantile, 3.84, which is also the square of the 0.975 quantile of the standard Gaussian distribution (dashed line)")
> >
> > Figure 2: The $\chi^{2}_{1}$ [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf), with its 0.95 quantile, $3.84$, which is also the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the 0.975 quantile of the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) (dashed line)

> **NOTE:**
>
> **Definition 10 (t-distribution (Student’s t-distribution))** Let $\operatorname{df}\in {\mathbb{Z}_{> 0}}$. A [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$ has the **t-distribution with** $\operatorname{df}$ degrees of freedom (or **Student’s t-distribution**), written $X\sim \operatorname{t}_{\operatorname{df}}$, if $X$ is [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) with [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf):
>
> $${\mathbb{p}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}\frac{\Gamma\mathopen{}\left((\operatorname{df}+ 1)/2\right)\mathclose{}}{\sqrt{\operatorname{df}\pi} \, \Gamma(\operatorname{df}/2)}
> {\mathopen{}\left(1 + \frac{x^2}{\operatorname{df}}\right)\mathclose{}}^{-(\operatorname{df}+ 1)/2}
> \tag{11}$$
>
> for every [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) $x$, where $\Gamma$ is the [gamma function](https://morrison-lab.github.io/mds/calculus-ftc.html#def-gamma-function).
>
> Source: Wikipedia contributors [\[14\]](#ref-wikipedia_students_t_distribution).

> **NOTE:**
>
> **Example 6 (t densities have heavier tails than the standard Gaussian density)** [Figure 3](#fig-t-densities) plots the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) in [Equation 11](#eq-t-density) for $\operatorname{df}= 1, 4, 30$, with the [standard Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) for comparison. Each t density is symmetric about $0$, like the [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal), but puts more [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) far from $0$. As $\operatorname{df}$ grows, the t density approaches the Gaussian density.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > df_values <- c(1, 4, 30)
> > x_grid <- seq(-5, 5, length.out = 401)
> >
> > df_table <- tibble::tibble(k = df_values)
> > x_table <- tibble::tibble(x = x_grid)
> >
> > t_curves <- df_table |>
> >   dplyr::cross_join(x_table) |>
> >   dplyr::mutate(
> >     density = dt(x, df = k),
> >     distribution = paste0("t, ", k, " df")
> >   )
> >
> > gaussian_curve <- x_table |>
> >   dplyr::mutate(
> >     density = dnorm(x),
> >     distribution = "standard Gaussian"
> >   )
> >
> > t_labels <- paste0("t, ", df_values, " df")
> > curve_levels <- c(t_labels, "standard Gaussian")
> >
> > t_curves |>
> >   dplyr::bind_rows(gaussian_curve) |>
> >   dplyr::mutate(
> >     distribution = factor(distribution, levels = curve_levels)
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = x,
> >     y = density,
> >     col = distribution
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Line graph of four bell-shaped densities against x from -5 to 5, all centered at 0. The t density with 1 degree of freedom has the lowest peak and the highest tails. The t density with 4 degrees of freedom lies between it and the standard Gaussian density, and the t density with 30 degrees of freedom almost coincides with the Gaussian density.](inference_files/figure-revealjs/unnamed-chunk-5-1.png)](inference_files/figure-revealjs/unnamed-chunk-5-1.png "Figure 3: Densities of the t-distribution with 1, 4, and 30 degrees of freedom,  and the standard Gaussian density")
> >
> > Figure 3: [Densities](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of the [t-distribution](#def-t-dist) with 1, 4, and 30 degrees of freedom, and the [standard Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal)

> **NOTE:**
>
> **Exercise 3 (An integral with a rate in the exponent)** Express $\int_{0}^{\infty} x^{2} \text{e}^{-3x} \, dx$ as a value of the [gamma function](https://morrison-lab.github.io/mds/calculus-ftc.html#def-gamma-function) divided by a number.
>
> > **TIP:**
> >
> > Substitute $u= 3 x$.

> **NOTE:**
>
> *Solution 3*. $$\begin{aligned}
> &\int_{0}^{\infty} x^{2} \text{e}^{-3x} \, dx\\
> &\quad = \int_{0}^{\infty} {\mathopen{}\left(\frac{u}{3}\right)\mathclose{}}^{2} \text{e}^{-u} \, \frac{1}{3} \, du\\
> &\qquad \text{(substitute } x= \tfrac{u}{3} \text{)} \\
> &\quad = \int_{0}^{\infty} \frac{u^{2}}{9} \, \text{e}^{-u} \, \frac{1}{3} \, du\\
> &\qquad \text{(square of a quotient)} \\
> &\quad = \int_{0}^{\infty} \frac{u^{2}}{27} \, \text{e}^{-u} \, du\\
> &\qquad \text{(} 9 \cdot 3 = 27 \text{)} \\
> &\quad = \frac{1}{27} \int_{0}^{\infty} u^{2} \text{e}^{-u} \, du\\
> &\qquad \text{(factor out the constant)} \\
> &\quad = \frac{1}{27} \int_{0}^{\infty} u^{3 - 1} \text{e}^{-u} \, du\\
> &\qquad \text{(} 2 = 3 - 1 \text{)} \\
> &\quad = \frac{\Gamma(3)}{27} \\
> &\qquad \text{(definition of the gamma function)}
> \end{aligned}
> \tag{12}$$
>
> The divisor $27$ is the cube $3^3$ of the [rate](https://morrison-lab.github.io/mds/algebra-sums.html#def-rate) $3$ in the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral).

> **NOTE:**
>
> **Lemma 1 (An integral of a power times an exponential is a gamma function over a power)** For every positive number $\alpha$ and every positive number ${\lambda}$, the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) of $v^{\alpha- 1} \text{e}^{-{\lambda}v}$ over the positive numbers is the [gamma function](https://morrison-lab.github.io/mds/calculus-ftc.html#def-gamma-function) at $\alpha$, divided by ${\lambda}^{\alpha}$:
>
> $$\int_{0}^{\infty} v^{\alpha- 1} \text{e}^{-{\lambda}v} \, dv= \frac{\Gamma(\alpha)}{{\lambda}^{\alpha}}
> \tag{13}$$

> **NOTE:**
>
> *Proof*. $$\begin{aligned}
> \int_{0}^{\infty} v^{\alpha- 1} \text{e}^{-{\lambda}v} \, dv
> &= \int_{0}^{\infty} {\mathopen{}\left(\frac{u}{{\lambda}}\right)\mathclose{}}^{\alpha- 1} \text{e}^{-u} \, \frac{1}{{\lambda}} \, du
> && \text{(substitute } v= \tfrac{u}{{\lambda}} \text{, } dv= \tfrac{1}{{\lambda}} \, du\text{)} \\
> &= \int_{0}^{\infty} \frac{u^{\alpha- 1}}{{\lambda}^{\alpha- 1}} \, \text{e}^{-u} \, \frac{1}{{\lambda}} \, du
> && \text{(power of a quotient)} \\
> &= \int_{0}^{\infty} \frac{u^{\alpha- 1}}{{\lambda}^{\alpha}} \, \text{e}^{-u} \, du
> && \text{(} {\lambda}^{\alpha- 1} \cdot{\lambda}= {\lambda}^{\alpha} \text{)} \\
> &= \frac{1}{{\lambda}^{\alpha}} \int_{0}^{\infty} u^{\alpha- 1} \text{e}^{-u} \, du
> && \text{(factor out the constant)} \\
> &= \frac{\Gamma(\alpha)}{{\lambda}^{\alpha}}
> && \text{(definition of the gamma function)}
> \end{aligned}
> \tag{14}$$

> **NOTE:**
>
> **Exercise 4 (Density of a standard Gaussian over the root of a chi-square)** Let $Z$ have the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal), let $V$ have the [chi-square distribution](#def-chi-square-dist) with $1$ degree of freedom, and let $Z$ and $V$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt).
>
> Express the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $X= Z/ \sqrt{V}$ at $x$ as an [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) over the values $v$ of $V$.

> **NOTE:**
>
> *Solution 4*. The chi-square variable $V$ in the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $X$ is positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one. The [events](https://morrison-lab.github.io/pds/probability-basics.html#def-event) $X\le x$ and $Z\le x\sqrt{V}$ then have the same probability:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(X\le x\right)\mathclose{}} \\
> &\quad = {\Pr\mathopen{}\left(Z\le x\sqrt{V}\right)\mathclose{}} \\
> &\qquad \text{(multiply by } \sqrt{V} > 0 \text{)} \\
> &\quad = \int_{0}^{\infty} \int_{-\infty}^{x\sqrt{v}} {\mathbb{p}\mathopen{}\left(Z= z\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, dz\, dv\\
> &\qquad \text{(independence)} \\
> &\quad = \int_{0}^{\infty} \int_{-\infty}^{x} {\mathbb{p}\mathopen{}\left(Z= u\sqrt{v}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, \sqrt{v} \, du\, dv\\
> &\qquad \text{(substitute } z= u\sqrt{v} \text{)} \\
> &\quad = \int_{-\infty}^{x} \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(Z= u\sqrt{v}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, \sqrt{v} \, dv\, du\\
> &\qquad \text{(Tonelli)}
> \end{aligned}
> \tag{15}$$
>
> The second step uses the [product of the two densities as the joint density](https://morrison-lab.github.io/pds/independence.html#thm-indpt-density). The last step is [Tonelli’s theorem](https://morrison-lab.github.io/mds/calculus-double-integrals.html#thm-tonelli-measure). The last line is an [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) over $u$ up to $x$, and its [integrand](https://morrison-lab.github.io/mds/calculus-integration.html#def-integrand) is never negative, so that integrand is a [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $X$. At $u= x$, it is:
>
> $$\begin{aligned}
> &{\mathbb{p}\mathopen{}\left(X= x\right)\mathclose{}} \\
> &\quad = \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(Z= x\sqrt{v}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, \sqrt{v} \, dv
> \end{aligned}
> \tag{16}$$

> **NOTE:**
>
> **Exercise 5 (Value of the integral for the t ratio)** Evaluate the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) in [Equation 16](#eq-t-ratio-one-density).

> **NOTE:**
>
> *Solution 5*. By [Equation 1](#eq-chi-square-density), the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $V$ with $1$ degree of freedom is $\text{e}^{-v/2} / \mathopen{}\left(\sqrt{2} \, \Gamma(1/2) \sqrt{v}\right)\mathclose{}$ for $v> 0$. So:
>
> $$\begin{aligned}
> &{\mathbb{p}\mathopen{}\left(X= x\right)\mathclose{}} \\
> &\quad = \int_{0}^{\infty} \frac{\text{e}^{-x^2 v/2}}{\sqrt{2\pi}} \cdot\frac{\text{e}^{-v/2}}{\sqrt{2} \, \Gamma(1/2) \sqrt{v}} \cdot\sqrt{v} \, dv\\
> &\qquad \text{(the two densities)} \\
> &\quad = \int_{0}^{\infty} \frac{\text{e}^{-x^2 v/2}}{\sqrt{2\pi}} \cdot\frac{\text{e}^{-v/2}}{\sqrt{2} \, \Gamma(1/2)} \, dv\\
> &\qquad \text{(} \sqrt{v} / \sqrt{v} = 1 \text{)} \\
> &\quad = \frac{1}{\sqrt{2\pi} \sqrt{2} \, \Gamma(1/2)} \int_{0}^{\infty} \text{e}^{-x^2 v/2} \text{e}^{-v/2} \, dv\\
> &\qquad \text{(factor out the constants)} \\
> &\quad = \frac{1}{2 \sqrt{\pi} \, \Gamma(1/2)} \int_{0}^{\infty} \text{e}^{-x^2 v/2} \text{e}^{-v/2} \, dv\\
> &\qquad \text{(} \sqrt{2\pi} \sqrt{2} = 2 \sqrt{\pi} \text{)} \\
> &\quad = \frac{1}{2 \sqrt{\pi} \, \Gamma(1/2)} \int_{0}^{\infty} \text{e}^{-x^2 v/2 - v/2} \, dv\\
> &\qquad \text{(add the exponents of } \text{e}\text{)} \\
> &\quad = \frac{1}{2 \sqrt{\pi} \, \Gamma(1/2)} \int_{0}^{\infty} \text{e}^{-\frac{1}{2} \mathopen{}\left(1 + x^2\right)\mathclose{} v} \, dv\\
> &\qquad \text{(factor out } -v/2 \text{)} \\
> &\quad = \frac{1}{2 \sqrt{\pi} \, \Gamma(1/2)} \cdot\frac{\Gamma(1)}{\frac{1}{2} \mathopen{}\left(1 + x^2\right)\mathclose{}} \\
> &\qquad \text{(gamma integral)} \\
> &\quad = \frac{\Gamma(1)}{\sqrt{\pi} \, \Gamma(1/2)} \cdot\frac{1}{1 + x^2} \\
> &\qquad \text{(multiply } \tfrac{1}{2} \text{ by } 2 \text{)}
> \end{aligned}
> \tag{17}$$
>
> The value of the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) comes from [Lemma 1](#lem-gamma-integral), with $\alpha= 1$ and ${\lambda}= \frac{1}{2} \mathopen{}\left(1 + x^2\right)\mathclose{}$. This density is the one in [Equation 11](#eq-t-density) with $1$ degree of freedom, so $X\sim \operatorname{t}_{1}$.

> **NOTE:**
>
> **Theorem 2 (A standard Gaussian over the root of an independent scaled chi-square has a t-distribution)** Let $Z$ have the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal), let $V$ have the [chi-square distribution](#def-chi-square-dist) with $\operatorname{df}$ degrees of freedom, and let $Z$ and $V$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt). Then $Z$ divided by $\sqrt{V/\operatorname{df}}$ has the [t-distribution](#def-t-dist) with $\operatorname{df}$ degrees of freedom:
>
> $$\frac{Z}{\sqrt{V/\operatorname{df}}} \sim \operatorname{t}_{\operatorname{df}}
> \tag{18}$$
>
> Source: Wikipedia contributors [\[14\]](#ref-wikipedia_students_t_distribution).

> **NOTE:**
>
> *Proof*. By [Equation 1](#eq-chi-square-density), $V$ is positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one, so the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $X= Z/ \sqrt{V/\operatorname{df}}$ is defined with probability one. For every [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) $x$:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(X\le x\right)\mathclose{}}
> &= {\Pr\mathopen{}\left(Z\le x\sqrt{V/\operatorname{df}}\right)\mathclose{}}
> && \text{(multiply by } \sqrt{V/\operatorname{df}} > 0 \text{)} \\
> &= \int_{0}^{\infty} \int_{-\infty}^{x\sqrt{v/\operatorname{df}}} {\mathbb{p}\mathopen{}\left(Z= z\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, dz\, dv
> && \text{(independence)} \\
> &= \int_{0}^{\infty} \int_{-\infty}^{x} {\mathbb{p}\mathopen{}\left(Z= u\sqrt{v/\operatorname{df}}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, \sqrt{v/\operatorname{df}} \, du\, dv
> && \text{(substitute } z= u\sqrt{v/\operatorname{df}} \text{, } dz= \sqrt{v/\operatorname{df}} \, du\text{)} \\
> &= \int_{-\infty}^{x} \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(Z= u\sqrt{v/\operatorname{df}}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, \sqrt{v/\operatorname{df}} \, dv\, du
> && \text{(change the order of integration)}
> \end{aligned}
> \tag{19}$$
>
> The second step uses the [product of the two densities as the joint density](https://morrison-lab.github.io/pds/independence.html#thm-indpt-density). The last step is [Tonelli’s theorem](https://morrison-lab.github.io/mds/calculus-double-integrals.html#thm-tonelli-measure), which applies because the [integrand](https://morrison-lab.github.io/mds/calculus-integration.html#def-integrand) is never negative. Let ${g\mathopen{}\left(u\right)\mathclose{}}$ be the inner [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) in the last line. The densities in it are the [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with mean $0$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $1$ and the chi-square density in [Equation 1](#eq-chi-square-density):
>
> $$\begin{aligned}
> {g\mathopen{}\left(x\right)\mathclose{}}
> &= \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(Z= x\sqrt{v/\operatorname{df}}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V= v\right)\mathclose{}} \, \sqrt{v/\operatorname{df}} \, dv
> && \text{(definition of } g\text{)} \\
> &= \int_{0}^{\infty} \frac{\text{e}^{-x^2 v/(2\operatorname{df})}}{\sqrt{2\pi}} \cdot\frac{v^{\operatorname{df}/2 - 1} \text{e}^{-v/2}}{2^{\operatorname{df}/2} \Gamma(\operatorname{df}/2)} \cdot\sqrt{v/\operatorname{df}} \, dv
> && \text{(definitions of the two densities)} \\
> &= \int_{0}^{\infty} \frac{\text{e}^{-x^2 v/(2\operatorname{df})}}{\sqrt{2\pi}} \cdot\frac{v^{\operatorname{df}/2 - 1} \text{e}^{-v/2}}{2^{\operatorname{df}/2} \Gamma(\operatorname{df}/2)} \cdot\frac{v^{1/2}}{\sqrt{\operatorname{df}}} \, dv
> && \text{(root of a quotient)} \\
> &= \frac{1}{\sqrt{2\pi} \, 2^{\operatorname{df}/2} \Gamma(\operatorname{df}/2) \sqrt{\operatorname{df}}} \int_{0}^{\infty} \text{e}^{-x^2 v/(2\operatorname{df})} v^{\operatorname{df}/2 - 1} \text{e}^{-v/2} v^{1/2} \, dv
> && \text{(factor out the constants)} \\
> &= \frac{1}{\sqrt{2\pi} \, 2^{\operatorname{df}/2} \Gamma(\operatorname{df}/2) \sqrt{\operatorname{df}}} \int_{0}^{\infty} v^{(\operatorname{df}+ 1)/2 - 1} \text{e}^{-x^2 v/(2\operatorname{df})} \text{e}^{-v/2} \, dv
> && \text{(add the exponents of } v\text{)} \\
> &= \frac{1}{\sqrt{2\pi} \, 2^{\operatorname{df}/2} \Gamma(\operatorname{df}/2) \sqrt{\operatorname{df}}} \int_{0}^{\infty} v^{(\operatorname{df}+ 1)/2 - 1} \text{e}^{-x^2 v/(2\operatorname{df}) - v/2} \, dv
> && \text{(add the exponents of } \text{e}\text{)} \\
> &= \frac{1}{\sqrt{2\pi} \, 2^{\operatorname{df}/2} \Gamma(\operatorname{df}/2) \sqrt{\operatorname{df}}} \int_{0}^{\infty} v^{(\operatorname{df}+ 1)/2 - 1} \text{e}^{-\frac{1}{2} \mathopen{}\left(1 + x^2/\operatorname{df}\right)\mathclose{} v} \, dv
> && \text{(factor out } -v/2 \text{)}
> \end{aligned}
> \tag{20}$$
>
> [Lemma 1](#lem-gamma-integral) gives the last integral, with $\alpha= (\operatorname{df}+ 1)/2$ and ${\lambda}= \frac{1}{2} \mathopen{}\left(1 + x^2/\operatorname{df}\right)\mathclose{}$:
>
> $$\begin{aligned}
> \int_{0}^{\infty} v^{(\operatorname{df}+ 1)/2 - 1} \text{e}^{-\frac{1}{2} \mathopen{}\left(1 + x^2/\operatorname{df}\right)\mathclose{} v} \, dv
> &= \Gamma\mathopen{}\left((\operatorname{df}+ 1)/2\right)\mathclose{} \, {\mathopen{}\left(\frac{1}{2} \mathopen{}\left(1 + \frac{x^2}{\operatorname{df}}\right)\mathclose{}\right)\mathclose{}}^{-(\operatorname{df}+ 1)/2}
> && \text{(gamma integral)} \\
> &= \Gamma\mathopen{}\left((\operatorname{df}+ 1)/2\right)\mathclose{} \, {\mathopen{}\left(\frac{1}{2}\right)\mathclose{}}^{-(\operatorname{df}+ 1)/2} {\mathopen{}\left(1 + \frac{x^2}{\operatorname{df}}\right)\mathclose{}}^{-(\operatorname{df}+ 1)/2}
> && \text{(power of a product)} \\
> &= \Gamma\mathopen{}\left((\operatorname{df}+ 1)/2\right)\mathclose{} \, 2^{(\operatorname{df}+ 1)/2} {\mathopen{}\left(1 + \frac{x^2}{\operatorname{df}}\right)\mathclose{}}^{-(\operatorname{df}+ 1)/2}
> && \text{(negative power of } \tfrac{1}{2} \text{)}
> \end{aligned}
> \tag{21}$$
>
> The [powers](https://morrison-lab.github.io/mds/algebra-basics.html#def-power) of $2$ and the [square roots](https://morrison-lab.github.io/mds/algebra-basics.html#def-square-root) in the two displays combine:
>
> $$\begin{aligned}
> \frac{2^{(\operatorname{df}+ 1)/2}}{\sqrt{2\pi} \, 2^{\operatorname{df}/2} \sqrt{\operatorname{df}}}
> &= \frac{\sqrt{2} \cdot 2^{\operatorname{df}/2}}{\sqrt{2\pi} \, 2^{\operatorname{df}/2} \sqrt{\operatorname{df}}}
> && \text{(split the exponent of } 2 \text{)} \\
> &= \frac{\sqrt{2}}{\sqrt{2\pi} \sqrt{\operatorname{df}}}
> && \text{(divide top and bottom by } 2^{\operatorname{df}/2} \text{)} \\
> &= \frac{\sqrt{2}}{\sqrt{2} \sqrt{\pi} \sqrt{\operatorname{df}}}
> && \text{(root of a product)} \\
> &= \frac{1}{\sqrt{\pi} \sqrt{\operatorname{df}}}
> && \text{(divide top and bottom by } \sqrt{2} \text{)} \\
> &= \frac{1}{\sqrt{\operatorname{df}\pi}}
> && \text{(root of a product)}
> \end{aligned}
> \tag{22}$$
>
> Together, [Equation 20](#eq-t-ratio-density), [Equation 21](#eq-t-ratio-integral), and [Equation 22](#eq-t-ratio-constant) give:
>
> $${g\mathopen{}\left(x\right)\mathclose{}} = \frac{\Gamma\mathopen{}\left((\operatorname{df}+ 1)/2\right)\mathclose{}}{\sqrt{\operatorname{df}\pi} \, \Gamma(\operatorname{df}/2)} {\mathopen{}\left(1 + \frac{x^2}{\operatorname{df}}\right)\mathclose{}}^{-(\operatorname{df}+ 1)/2}
> \tag{23}$$
>
> So $g$ is [continuous](https://morrison-lab.github.io/mds/calculus-integration.html#def-continuous), and by [Equation 19](#eq-t-ratio-cdf) and the [fundamental theorem of calculus](https://morrison-lab.github.io/mds/calculus-ftc.html#thm-ftc-part1), $g$ is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [cumulative distribution function](https://morrison-lab.github.io/pds/random-variables.html#def-cdf) of $X$. Thus $X$ is [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), and [that derivative is its density](https://morrison-lab.github.io/pds/random-variables.html#thm-cdf-derivative-density). By [Equation 11](#eq-t-density), $g$ is the $\operatorname{t}_{\operatorname{df}}$ density.

> **NOTE:**
>
> **Example 7 (t quantiles approach Gaussian quantiles)** The 0.975 quantile of $t_k$ is larger than the standard Gaussian’s 0.975 quantile, 1.96, and approaches it as $k$ grows:
>
> ``` downlit
> k <- c(4, 9, 29, 99, 2760)
> tibble::tibble(k = k, t_quantile = qt(0.975, df = k))
> ```
>
> So t-based intervals and tests differ noticeably from Gaussian-based ones only in small samples.

> **NOTE:**
>
> **Definition 11 (F-distribution)** Let $\operatorname{df}_1, \operatorname{df}_2 \in {\mathbb{Z}_{> 0}}$. A [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$ has the **F-distribution with** $\operatorname{df}_1$ and $\operatorname{df}_2$ degrees of freedom, written $X\sim \operatorname{F}_{\operatorname{df}_1, \operatorname{df}_2}$, if $X$ is [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) with [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf):
>
> $${\mathbb{p}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}\begin{cases}
> \frac{\Gamma\mathopen{}\left((\operatorname{df}_1 + \operatorname{df}_2)/2\right)\mathclose{}}{\Gamma(\operatorname{df}_1/2) \, \Gamma(\operatorname{df}_2/2)}
> {\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2}
> x^{\operatorname{df}_1/2 - 1}
> {\mathopen{}\left(1 + \frac{\operatorname{df}_1 x}{\operatorname{df}_2}\right)\mathclose{}}^{-(\operatorname{df}_1 + \operatorname{df}_2)/2}, & x> 0 \\
> 0, & x\le 0
> \end{cases}
> \tag{24}$$
>
> where $\Gamma$ is the [gamma function](https://morrison-lab.github.io/mds/calculus-ftc.html#def-gamma-function).
>
> Source: Wikipedia contributors [\[15\]](#ref-wikipedia_f_distribution).

> **NOTE:**
>
> **Example 8 (F densities for several pairs of degrees of freedom)** [Figure 4](#fig-f-densities) plots the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) in [Equation 24](#eq-f-density) for three [pairs](https://morrison-lab.github.io/mcs/chapters/sets.html#def-ordered-pair) $(\operatorname{df}_1, \operatorname{df}_2)$. With $\operatorname{df}_1 = 1$, the density decreases on $(0, \infty)$, so its values are largest near $0$. As $\operatorname{df}_1$ and $\operatorname{df}_2$ grow, the peak moves toward $1$ and the density concentrates around it.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > x_grid <- seq(0.02, 4, length.out = 300)
> > y_window <- c(0, 1.5)
> >
> > df_pairs <- dplyr::tribble(
> >   ~k1, ~k2,
> >   1, 10,
> >   5, 10,
> >   20, 30
> > )
> > x_table <- tibble::tibble(x = x_grid)
> > pair_labels <- paste0(df_pairs$k1, " and ", df_pairs$k2)
> >
> > f_curves <- df_pairs |>
> >   dplyr::cross_join(x_table) |>
> >   dplyr::mutate(
> >     density = df(x, df1 = k1, df2 = k2),
> >     `degrees of freedom` = paste0(k1, " and ", k2),
> >     `degrees of freedom` = factor(`degrees of freedom`, levels = pair_labels)
> >   )
> >
> > f_curves |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = x,
> >     y = density,
> >     col = `degrees of freedom`
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::coord_cartesian(ylim = y_window) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Line graph of three F densities against x from 0 to 4. The density with 1 and 10 degrees of freedom decreases from its largest values near 0. The densities with 5 and 10, and with 20 and 30, degrees of freedom rise to a peak below 1 and then fall, and the one with 20 and 30 degrees of freedom has the highest, narrowest peak.](inference_files/figure-revealjs/unnamed-chunk-7-1.png)](inference_files/figure-revealjs/unnamed-chunk-7-1.png "Figure 4: Densities of the F-distribution for three pairs of degrees of freedom ")
> >
> > Figure 4: [Densities](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of the [F-distribution](#def-f-dist) for three pairs of degrees of freedom

> **NOTE:**
>
> **Exercise 6 (Density of a ratio of two chi-square variables)** Let $V_1$ and $V_2$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), and let each have the [chi-square distribution](#def-chi-square-dist) with $2$ degrees of freedom.
>
> Express the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $X= V_1 / V_2$ at $x> 0$ as an [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) over the values $v_2$ of $V_2$.

> **NOTE:**
>
> *Solution 6*. The [denominator](https://morrison-lab.github.io/mds/algebra-sums.html#def-denominator) $V_2$ of the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $X$ is positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one. The [events](https://morrison-lab.github.io/pds/probability-basics.html#def-event) $X\le x$ and $V_1 \le xV_2$ then have the same probability:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(X\le x\right)\mathclose{}} \\
> &\quad = {\Pr\mathopen{}\left(V_1 \le xV_2\right)\mathclose{}} \\
> &\qquad \text{(multiply by } V_2 > 0 \text{)} \\
> &\quad = \int_{0}^{\infty} \int_{0}^{xv_2} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, dv_1 \, dv_2 \\
> &\qquad \text{(independence)} \\
> &\quad = \int_{0}^{\infty} \int_{0}^{x} {\mathbb{p}\mathopen{}\left(V_1 = uv_2\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, v_2 \, du\, dv_2 \\
> &\qquad \text{(substitute } v_1 = uv_2 \text{)} \\
> &\quad = \int_{0}^{x} \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(V_1 = uv_2\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, v_2 \, dv_2 \, du\\
> &\qquad \text{(Tonelli)}
> \end{aligned}
> \tag{25}$$
>
> The second step uses the [product of the two densities as the joint density](https://morrison-lab.github.io/pds/independence.html#thm-indpt-density). The last step is [Tonelli’s theorem](https://morrison-lab.github.io/mds/calculus-double-integrals.html#thm-tonelli-measure). The last line is an [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) over $u$ from $0$ to $x$, and its [integrand](https://morrison-lab.github.io/mds/calculus-integration.html#def-integrand) is never negative, so that integrand is a [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $X$. At $u= x$, it is:
>
> $$\begin{aligned}
> &{\mathbb{p}\mathopen{}\left(X= x\right)\mathclose{}} \\
> &\quad = \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(V_1 = xv_2\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, v_2 \, dv_2
> \end{aligned}
> \tag{26}$$

> **NOTE:**
>
> **Exercise 7 (Value of the integral for the F ratio)** Evaluate the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) in [Equation 26](#eq-f-ratio-two-density).

> **NOTE:**
>
> *Solution 7*. By [Equation 1](#eq-chi-square-density), the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of a [chi-square distribution](#def-chi-square-dist) with $2$ degrees of freedom is $\text{e}^{-v/2} / \mathopen{}\left(2 \Gamma(1)\right)\mathclose{}$ for $v> 0$. So:
>
> $$\begin{aligned}
> &{\mathbb{p}\mathopen{}\left(X= x\right)\mathclose{}} \\
> &\quad = \int_{0}^{\infty} \frac{\text{e}^{-xv_2/2}}{2 \Gamma(1)} \cdot\frac{\text{e}^{-v_2/2}}{2 \Gamma(1)} \cdot v_2 \, dv_2 \\
> &\qquad \text{(chi-square densities)} \\
> &\quad = \frac{1}{4 \Gamma(1)^2} \int_{0}^{\infty} v_2 \, \text{e}^{-xv_2/2} \text{e}^{-v_2/2} \, dv_2 \\
> &\qquad \text{(factor out the constants)} \\
> &\quad = \frac{1}{4 \Gamma(1)^2} \int_{0}^{\infty} v_2 \, \text{e}^{-xv_2/2 - v_2/2} \, dv_2 \\
> &\qquad \text{(add the exponents of } \text{e}\text{)} \\
> &\quad = \frac{1}{4 \Gamma(1)^2} \int_{0}^{\infty} v_2^{2 - 1} \text{e}^{-\frac{1}{2} \mathopen{}\left(1 + x\right)\mathclose{} v_2} \, dv_2 \\
> &\qquad \text{(factor out } -v_2/2 \text{)} \\
> &\quad = \frac{1}{4 \Gamma(1)^2} \cdot\frac{\Gamma(2)}{{\mathopen{}\left(\frac{1}{2} \mathopen{}\left(1 + x\right)\mathclose{}\right)\mathclose{}}^{2}} \\
> &\qquad \text{(gamma integral)} \\
> &\quad = \frac{1}{4 \Gamma(1)^2} \cdot\frac{4 \, \Gamma(2)}{{\mathopen{}\left(1 + x\right)\mathclose{}}^{2}} \\
> &\qquad \text{(} {\mathopen{}\left(\tfrac{1}{2}\right)\mathclose{}}^{2} = \tfrac{1}{4} \text{)} \\
> &\quad = \frac{\Gamma(2)}{\Gamma(1)^2} \cdot\frac{1}{{\mathopen{}\left(1 + x\right)\mathclose{}}^{2}} \\
> &\qquad \text{(multiply } \tfrac{1}{4} \text{ by } 4 \text{)}
> \end{aligned}
> \tag{27}$$
>
> The value of the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) comes from [Lemma 1](#lem-gamma-integral), with $\alpha= 2$ and ${\lambda}= \frac{1}{2} \mathopen{}\left(1 + x\right)\mathclose{}$. This density is the one in [Equation 24](#eq-f-density) with $2$ and $2$ degrees of freedom, so $X\sim \operatorname{F}_{2, 2}$.

> **NOTE:**
>
> **Theorem 3 (A ratio of independent scaled chi-squares has an F-distribution)** Let $V_1$ and $V_2$ have [chi-square distributions](#def-chi-square-dist) with $\operatorname{df}_1$ and $\operatorname{df}_2$ degrees of freedom, and let $V_1$ and $V_2$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt). Then the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) of $V_1 / \operatorname{df}_1$ to $V_2 / \operatorname{df}_2$ has the [F-distribution](#def-f-dist) with $\operatorname{df}_1$ and $\operatorname{df}_2$ degrees of freedom:
>
> $$\frac{V_1 / \operatorname{df}_1}{V_2 / \operatorname{df}_2} \sim \operatorname{F}_{\operatorname{df}_1, \operatorname{df}_2}
> \tag{28}$$
>
> Source: Wikipedia contributors [\[15\]](#ref-wikipedia_f_distribution).

> **NOTE:**
>
> *Proof*. By [Equation 1](#eq-chi-square-density), $V_1$ and $V_2$ are positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one, so the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $X= \frac{V_1 / \operatorname{df}_1}{V_2 / \operatorname{df}_2}$ is defined and positive with probability one. For every $x> 0$:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(X\le x\right)\mathclose{}}
> &= {\Pr\mathopen{}\left(V_1 \le x\, \frac{\operatorname{df}_1 V_2}{\operatorname{df}_2}\right)\mathclose{}}
> && \text{(multiply by } \operatorname{df}_1 V_2 / \operatorname{df}_2 > 0 \text{)} \\
> &= \int_{0}^{\infty} \int_{0}^{x\operatorname{df}_1 v_2 / \operatorname{df}_2} {\mathbb{p}\mathopen{}\left(V_1 = v_1\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, dv_1 \, dv_2
> && \text{(independence)} \\
> &= \int_{0}^{\infty} \int_{0}^{x} {\mathbb{p}\mathopen{}\left(V_1 = u\, \frac{\operatorname{df}_1 v_2}{\operatorname{df}_2}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, \frac{\operatorname{df}_1 v_2}{\operatorname{df}_2} \, du\, dv_2
> && \text{(substitute } v_1 = u\, \tfrac{\operatorname{df}_1 v_2}{\operatorname{df}_2} \text{, } dv_1 = \tfrac{\operatorname{df}_1 v_2}{\operatorname{df}_2} \, du\text{)} \\
> &= \int_{0}^{x} \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(V_1 = u\, \frac{\operatorname{df}_1 v_2}{\operatorname{df}_2}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, \frac{\operatorname{df}_1 v_2}{\operatorname{df}_2} \, dv_2 \, du
> && \text{(change the order of integration)}
> \end{aligned}
> \tag{29}$$
>
> The second step uses the [product of the two densities as the joint density](https://morrison-lab.github.io/pds/independence.html#thm-indpt-density). The last step is [Tonelli’s theorem](https://morrison-lab.github.io/mds/calculus-double-integrals.html#thm-tonelli-measure), which applies because the [integrand](https://morrison-lab.github.io/mds/calculus-integration.html#def-integrand) is never negative. Let ${g\mathopen{}\left(u\right)\mathclose{}}$ be the inner [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) in the last line. Both densities in it are the chi-square density in [Equation 1](#eq-chi-square-density). For every $x> 0$:
>
> $$\begin{aligned}
> {g\mathopen{}\left(x\right)\mathclose{}}
> &= \int_{0}^{\infty} {\mathbb{p}\mathopen{}\left(V_1 = x\, \frac{\operatorname{df}_1 v_2}{\operatorname{df}_2}\right)\mathclose{}} \, {\mathbb{p}\mathopen{}\left(V_2 = v_2\right)\mathclose{}} \, \frac{\operatorname{df}_1 v_2}{\operatorname{df}_2} \, dv_2
> && \text{(definition of } g\text{)} \\
> &= \int_{0}^{\infty} \frac{{\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2} xv_2\right)\mathclose{}}^{\operatorname{df}_1/2 - 1} \text{e}^{-\frac{\operatorname{df}_1 x}{2 \operatorname{df}_2} v_2}}{2^{\operatorname{df}_1/2} \Gamma(\operatorname{df}_1/2)} \cdot\frac{v_2^{\operatorname{df}_2/2 - 1} \text{e}^{-v_2/2}}{2^{\operatorname{df}_2/2} \Gamma(\operatorname{df}_2/2)} \cdot\frac{\operatorname{df}_1}{\operatorname{df}_2} \, v_2 \, dv_2
> && \text{(definition of the chi-square density)} \\
> &= \int_{0}^{\infty} \frac{{\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2 - 1} x^{\operatorname{df}_1/2 - 1} v_2^{\operatorname{df}_1/2 - 1} \text{e}^{-\frac{\operatorname{df}_1 x}{2 \operatorname{df}_2} v_2}}{2^{\operatorname{df}_1/2} \Gamma(\operatorname{df}_1/2)} \cdot\frac{v_2^{\operatorname{df}_2/2 - 1} \text{e}^{-v_2/2}}{2^{\operatorname{df}_2/2} \Gamma(\operatorname{df}_2/2)} \cdot\frac{\operatorname{df}_1}{\operatorname{df}_2} \, v_2 \, dv_2
> && \text{(power of a product)} \\
> &= \frac{{\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2 - 1} \frac{\operatorname{df}_1}{\operatorname{df}_2} \, x^{\operatorname{df}_1/2 - 1}}{2^{\operatorname{df}_1/2} \Gamma(\operatorname{df}_1/2) \, 2^{\operatorname{df}_2/2} \Gamma(\operatorname{df}_2/2)} \int_{0}^{\infty} v_2^{\operatorname{df}_1/2 - 1} \text{e}^{-\frac{\operatorname{df}_1 x}{2 \operatorname{df}_2} v_2} v_2^{\operatorname{df}_2/2 - 1} \text{e}^{-v_2/2} v_2 \, dv_2
> && \text{(factor out what does not depend on } v_2 \text{)}
> \end{aligned}
> \tag{30}$$
>
> The integrand simplifies:
>
> $$\begin{aligned}
> v_2^{\operatorname{df}_1/2 - 1} \text{e}^{-\frac{\operatorname{df}_1 x}{2 \operatorname{df}_2} v_2} v_2^{\operatorname{df}_2/2 - 1} \text{e}^{-v_2/2} v_2
> &= v_2^{(\operatorname{df}_1 + \operatorname{df}_2)/2 - 1} \text{e}^{-\frac{\operatorname{df}_1 x}{2 \operatorname{df}_2} v_2} \text{e}^{-v_2/2}
> && \text{(add the exponents of } v_2 \text{)} \\
> &= v_2^{(\operatorname{df}_1 + \operatorname{df}_2)/2 - 1} \text{e}^{-\frac{\operatorname{df}_1 x}{2 \operatorname{df}_2} v_2 - v_2/2}
> && \text{(add the exponents of } \text{e}\text{)} \\
> &= v_2^{(\operatorname{df}_1 + \operatorname{df}_2)/2 - 1} \text{e}^{-\frac{1}{2} \mathopen{}\left(1 + \operatorname{df}_1 x/ \operatorname{df}_2\right)\mathclose{} v_2}
> && \text{(factor out } -v_2/2 \text{)}
> \end{aligned}
> \tag{31}$$
>
> [Lemma 1](#lem-gamma-integral) gives its integral, with $\alpha= (\operatorname{df}_1 + \operatorname{df}_2)/2$ and ${\lambda}= \frac{1}{2} \mathopen{}\left(1 + \operatorname{df}_1 x/ \operatorname{df}_2\right)\mathclose{}$:
>
> $$\begin{aligned}
> \int_{0}^{\infty} v_2^{(\operatorname{df}_1 + \operatorname{df}_2)/2 - 1} \text{e}^{-\frac{1}{2} \mathopen{}\left(1 + \operatorname{df}_1 x/ \operatorname{df}_2\right)\mathclose{} v_2} \, dv_2
> &= \Gamma\mathopen{}\left((\operatorname{df}_1 + \operatorname{df}_2)/2\right)\mathclose{} \, {\mathopen{}\left(\frac{1}{2} \mathopen{}\left(1 + \frac{\operatorname{df}_1 x}{\operatorname{df}_2}\right)\mathclose{}\right)\mathclose{}}^{-(\operatorname{df}_1 + \operatorname{df}_2)/2}
> && \text{(gamma integral)} \\
> &= \Gamma\mathopen{}\left((\operatorname{df}_1 + \operatorname{df}_2)/2\right)\mathclose{} \, {\mathopen{}\left(\frac{1}{2}\right)\mathclose{}}^{-(\operatorname{df}_1 + \operatorname{df}_2)/2} {\mathopen{}\left(1 + \frac{\operatorname{df}_1 x}{\operatorname{df}_2}\right)\mathclose{}}^{-(\operatorname{df}_1 + \operatorname{df}_2)/2}
> && \text{(power of a product)} \\
> &= \Gamma\mathopen{}\left((\operatorname{df}_1 + \operatorname{df}_2)/2\right)\mathclose{} \, 2^{(\operatorname{df}_1 + \operatorname{df}_2)/2} {\mathopen{}\left(1 + \frac{\operatorname{df}_1 x}{\operatorname{df}_2}\right)\mathclose{}}^{-(\operatorname{df}_1 + \operatorname{df}_2)/2}
> && \text{(negative power of } \tfrac{1}{2} \text{)}
> \end{aligned}
> \tag{32}$$
>
> The factors in front of the integral combine with the [power](https://morrison-lab.github.io/mds/algebra-basics.html#def-power) of $2$ here:
>
> $$\begin{aligned}
> \frac{{\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2 - 1} \frac{\operatorname{df}_1}{\operatorname{df}_2} \cdot 2^{(\operatorname{df}_1 + \operatorname{df}_2)/2}}{2^{\operatorname{df}_1/2} \, 2^{\operatorname{df}_2/2}}
> &= \frac{{\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2} \cdot 2^{(\operatorname{df}_1 + \operatorname{df}_2)/2}}{2^{\operatorname{df}_1/2} \, 2^{\operatorname{df}_2/2}}
> && \text{(add the exponents of } \tfrac{\operatorname{df}_1}{\operatorname{df}_2} \text{)} \\
> &= \frac{{\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2} \cdot 2^{(\operatorname{df}_1 + \operatorname{df}_2)/2}}{2^{(\operatorname{df}_1 + \operatorname{df}_2)/2}}
> && \text{(add the exponents of } 2 \text{)} \\
> &= {\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2}
> && \text{(divide top and bottom by } 2^{(\operatorname{df}_1 + \operatorname{df}_2)/2} \text{)}
> \end{aligned}
> \tag{33}$$
>
> Together, [Equation 30](#eq-f-ratio-density), [Equation 31](#eq-f-ratio-integrand), [Equation 32](#eq-f-ratio-integral), and [Equation 33](#eq-f-ratio-constant) give, for every $x> 0$:
>
> $${g\mathopen{}\left(x\right)\mathclose{}} = \frac{\Gamma\mathopen{}\left((\operatorname{df}_1 + \operatorname{df}_2)/2\right)\mathclose{}}{\Gamma(\operatorname{df}_1/2) \, \Gamma(\operatorname{df}_2/2)}
> {\mathopen{}\left(\frac{\operatorname{df}_1}{\operatorname{df}_2}\right)\mathclose{}}^{\operatorname{df}_1/2}
> x^{\operatorname{df}_1/2 - 1}
> {\mathopen{}\left(1 + \frac{\operatorname{df}_1 x}{\operatorname{df}_2}\right)\mathclose{}}^{-(\operatorname{df}_1 + \operatorname{df}_2)/2}
> \tag{34}$$
>
> So $g$ is [continuous at](https://morrison-lab.github.io/mds/calculus-integration.html#def-continuous) every positive number, and by [Equation 29](#eq-f-ratio-cdf) and the [fundamental theorem of calculus](https://morrison-lab.github.io/mds/calculus-ftc.html#thm-ftc-part1), ${g\mathopen{}\left(x\right)\mathclose{}}$ is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [cumulative distribution function](https://morrison-lab.github.io/pds/random-variables.html#def-cdf) of $X$ at every $x> 0$. For $x\le 0$, that function is $0$, because $X$ is positive with probability one. Thus $X$ is [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), and [the derivative of its cumulative distribution function is its density](https://morrison-lab.github.io/pds/random-variables.html#thm-cdf-derivative-density): ${g\mathopen{}\left(x\right)\mathclose{}}$ for $x> 0$, and $0$ for $x\le 0$. By [Equation 24](#eq-f-density), this density is the $\operatorname{F}_{\operatorname{df}_1, \operatorname{df}_2}$ density.

> **NOTE:**
>
> **Example 9 (A squared t random variable has an F-distribution)** Let $X= Z/ \sqrt{V/\operatorname{df}}$ as in [Theorem 2](#thm-t-ratio). Then
>
> $$X^2 = \frac{Z^2 / 1}{V/ \operatorname{df}},
> \tag{35}$$
>
> where, as [Theorem 1](#thm-chi-square-sum-squares) shows, $Z^2$ has the $\chi^{2}_{1}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution), and $Z^2$ is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of $V$. So, as [Theorem 3](#thm-f-ratio) shows, $X^2$ has the $\operatorname{F}_{1, \operatorname{df}}$ distribution, and the 0.95 quantile of $\operatorname{F}_{1, \operatorname{df}}$ is the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the 0.975 quantile of $\operatorname{t}_{\operatorname{df}}$. For $\operatorname{df}= 9$, [Figure 5](#fig-f-quantile) marks this quantile on the $\operatorname{F}_{1, 9}$ [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf):
>
> ``` downlit
> c(f = qf(0.95, df1 = 1, df2 = 9), t_squared = qt(0.975, df = 9)^2)
> #>         f t_squared 
> #>   5.11736   5.11736
> ```
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > f_quantile <- qf(0.95, df1 = 1, df2 = 9)
> > x_grid <- seq(0.02, 8, length.out = 300)
> > y_window <- c(0, 1)
> > f_density <- df(x_grid, df1 = 1, df2 = 9)
> >
> > f_curve <- tibble::tibble(
> >   x = x_grid,
> >   density = f_density
> > )
> >
> > f_curve |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = x, y = density) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(xintercept = f_quantile, linetype = "dashed") +
> >   ggplot2::coord_cartesian(ylim = y_window)
> > ```
> >
> > [![Line graph of the F density with 1 and 9 degrees of freedom against x from 0 to 8. The density decreases from its largest values near 0. A dashed vertical line marks the 0.95 quantile.](inference_files/figure-revealjs/unnamed-chunk-9-1.png)](inference_files/figure-revealjs/unnamed-chunk-9-1.png "Figure 5: The \operatorname{F}_{1, 9} density, with its 0.95 quantile, 5.12, which is also the square of the 0.975 quantile of \operatorname{t}_{9} (dashed line)")
> >
> > Figure 5: The $\operatorname{F}_{1, 9}$ [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf), with its 0.95 quantile, $5.12$, which is also the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of the 0.975 quantile of $\operatorname{t}_{9}$ (dashed line)

# 4 Confidence intervals

> **NOTE:**
>
> **Definition 12 (Confidence interval)** A $100(1-\alpha)\%$ **confidence interval** for a parameter $\theta$ is a random [closed interval](https://morrison-lab.github.io/mcs/sets.html#def-closed-interval) ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ whose endpoints ${L\mathopen{}\left(X\right)\mathclose{}} \le {U\mathopen{}\left(X\right)\mathclose{}}$ are [statistics](sufficiency.llms.md#def-statistic) computed from the data $X$, such that for every possible value of $\theta$:
>
> $${\Pr_{\theta}\mathopen{}\left(\theta\in {\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}\right)\mathclose{}} \ge 1 - \alpha$$
>
> The probability is over repeated samples from the data-generating process, with $\theta$ held fixed. The interval is random and $\theta$ is not.
>
> Source: [\[11, Definitions 9.1.1, 9.1.4 and 9.1.5\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Definition 13 (Coverage probability)** The **coverage probability** of an interval ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ for a parameter $\theta$ is ${\Pr_{\theta}\mathopen{}\left(\theta\in {\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}\right)\mathclose{}}$, computed over repeated samples with $\theta$ held fixed. A $100(1-\alpha)\%$ [confidence interval](#def-confidence-interval) has coverage probability at least $1 - \alpha$ for every $\theta$.
>
> Source: [\[11, Definition 9.1.4\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Definition 14 (Confidence coefficient)** The **confidence coefficient** of an interval ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ for a parameter $\theta$ is the infimum over $\theta$ of its [coverage probability](#def-coverage-probability), $\inf_{\theta} {\Pr_{\theta}\mathopen{}\left(\theta\in {\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}\right)\mathclose{}}$.
>
> Source: [\[11, Definition 9.1.5\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Definition 15 (Exact confidence interval)** A $100(1-\alpha)\%$ [confidence interval](#def-confidence-interval) ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ is **exact** when its [coverage probability](#def-coverage-probability) equals $1 - \alpha$ for every possible value of $\theta$.

> **NOTE:**
>
> **Definition 16 (Conservative confidence interval)** A $100(1-\alpha)\%$ [confidence interval](#def-confidence-interval) ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ is **conservative** when its [coverage probability](#def-coverage-probability) is at least $1 - \alpha$ for every possible value of $\theta$ and larger than $1 - \alpha$ for some possible value of $\theta$.

> **NOTE:**
>
> **Definition 17 (Confidence set)** A $100(1-\alpha)\%$ **confidence set** for a parameter $\theta$ is a random subset $C(X)$ of the [parameter space](bayesian-inference.llms.md#def-parameter-space), computed from the data $X$, such that for every possible value of $\theta$:
>
> $${\Pr_{\theta}\mathopen{}\left(\theta\in C(X)\right)\mathclose{}} \ge 1 - \alpha$$
>
> A [confidence interval](#def-confidence-interval) is a confidence set whose values are [closed intervals](https://morrison-lab.github.io/mcs/sets.html#def-closed-interval).
>
> Source: [\[11, Sec. 9.1\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Example 10 (A conservative interval for a binomial proportion)** Let $X \sim \text{Bin}(n, p)$ with $n = 20$, and let ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ be the Clopper-Pearson 95% interval returned by [`binom.test()`](https://rdrr.io/r/stats/binom.test.html). Its [coverage probability](#def-coverage-probability) at each $p$ is the sum of the binomial [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of the values $x$ of $X$ for which ${\mathopen{}\left[{L\mathopen{}\left(x\right)\mathclose{}}, {U\mathopen{}\left(x\right)\mathclose{}}\right]\mathclose{}}$ contains $p$:
>
> ``` downlit
> n <- 20
> cp <- t(sapply(0:n, function(x) binom.test(x, n)$conf.int))
> coverage <- function(p) {
>   sum(dbinom(0:n, n, p)[cp[, 1] <= p & p <= cp[, 2]])
> }
> p_grid <- seq(0.01, 0.99, by = 0.01)
> cover <- sapply(p_grid, coverage)
> range(cover)
> #> [1] 0.958611 0.994366
> ```
>
> The smallest coverage probability on this grid is 0.959, and the largest is 0.994. The grid is coarse and the coverage probability jumps at the interval endpoints, so the smallest grid value is only an [upper bound](https://morrison-lab.github.io/mcs/sets.html#def-bound) for the [confidence coefficient](#def-confidence-coefficient). The Clopper-Pearson interval is built to have coverage probability at least 0.95 at every $p$, and here it is above 0.95 at all 99 grid values of $p$, so it is [conservative](#def-conservative-confidence-interval).

> **NOTE:**
>
> *Remark 5* (Why most intervals are conservative). [Definition 12](#def-confidence-interval) requires the [coverage probability](#def-coverage-probability) to be at least $1 - \alpha$ at every $\theta$, which is the same as requiring the [confidence coefficient](#def-confidence-coefficient) to be at least $1 - \alpha$. The coverage probability can depend on $\theta$, and the confidence coefficient is its greatest [lower bound](https://morrison-lab.github.io/mcs/sets.html#def-bound), which the coverage probability need not attain at any $\theta$. An [exact](#def-exact-confidence-interval) interval has the same coverage probability at every $\theta$. [Discrete](data.llms.md#def-discrete-var) data take only countably many values, so they usually allow only a [conservative](#def-conservative-confidence-interval) interval, as [Example 10](#exm-conservative-interval) shows. A [confidence set](#def-confidence-set) drops the requirement that the region be an interval.

> **NOTE:**
>
> **Definition 18 (Approximate confidence interval)** An **approximate** $100(1-\alpha)\%$ confidence interval is an interval whose [coverage probability](#def-coverage-probability) is approximately $1 - \alpha$, for example only in large samples.

> **NOTE:**
>
> **Example 11 (Confidence interval for population mean cholesterol in the WCGS)** By the [central limit theorem](https://morrison-lab.github.io/pds/limit-theorems.html#sec-clt), the sample mean $\bar X$ of a large sample has approximately a Gaussian distribution with mean $\mu$ and [standard error](estimation.llms.md#def-SE) $\sigma/\sqrt{n}$, which we estimate by $s/\sqrt{n}$. So $\bar x \pm z_{0.975} \, s/\sqrt{n}$, where $z_{0.975} \approx 1.96$ is the 0.975 quantile of the standard Gaussian distribution, is an [approximate](#def-approximate-ci) 95% confidence interval for $\mu$:
>
> ``` downlit
> chol <- wcgs$chol[!is.na(wcgs$chol)]
> se_chol <- sd(chol) / sqrt(length(chol))
> mean(chol) + c(lower = -1, upper = 1) * qnorm(0.975) * se_chol
> #>   lower   upper 
> #> 224.854 227.891
> ```

> **NOTE:**
>
> **Definition 19 (Margin of error, radius, half-width)** The **margin of error** (or **radius**, or **half-width**) of a [confidence interval](#def-confidence-interval) ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ is half its width:
>
> $$\text{margin of error} = \frac{{U\mathopen{}\left(X\right)\mathclose{}} - {L\mathopen{}\left(X\right)\mathclose{}}}{2}.$$
>
> Source: Wikipedia contributors [\[16\]](#ref-wikipedia_margin_of_error).

> **NOTE:**
>
> **Example 12 (Margin of error for population mean cholesterol)** In [Example 11](#exm-confidence-interval-wcgs), the margin of error is $z_{0.975} \times s/\sqrt{n} \approx$ 1.52 mg/dL.

> **NOTE:**
>
> - 5MinuteAI explains [confidence intervals](https://www.youtube.com/watch?v=XdaAhYUqWsg) in five minutes, following the University of Washington’s CSE 312 [\[9\]](#ref-fiveminuteai_probstat).
> - Stats with Brian [\[17\]](#ref-statswithbrian_videos) explains [what a confidence interval means](https://www.youtube.com/watch?v=JyByW8YURGU).

> **NOTE:**
>
> - Hogg et al. [\[10, Sec. 7.1, pp. 307–313\]](#ref-hoggtanis2015) covers confidence intervals for means.
> - Casella and Berger [\[11, Sec. 9.2, pp. 420–439\]](#ref-CaseBerg01) covers methods of finding interval estimators.
> - Rice [\[12, Sec. 9.3, pp. 337–338\]](#ref-rice2007mathematical) covers duality of confidence intervals and hypothesis tests.

# 5 Further reading on confidence intervals

For more on confidence intervals:

- [Anatomy of a confidence interval](https://wmed.edu/sites/default/files/ANATOMY%20OF%20A%20CONFIDENCE%20INTERVAL%20%28full%29.pdf) (PDF);

- # An error occurred.

  Unable to execute JavaScript.

- [MATH 442, Mathematical Statistics](https://catalog.wwu.edu/preview_course_nopop.php?catoid=23&coid=164375) at Western Washington University covers limiting [distributions](https://morrison-lab.github.io/pds/random-variables.html#def-distribution), the [central limit theorem](https://morrison-lab.github.io/pds/limit-theorems.html#thm-clt), [confidence intervals](inference.llms.md#def-confidence-interval), [hypothesis tests](inference.llms.md#sec-hypothesis-tests), [chi-square tests](categorical-tests.llms.md#def-chi-square-test), [maximum likelihood](intro-MLEs.llms.md#def-mle) methods, and [sufficiency](sufficiency.llms.md#def-sufficient).

# 6 Interpretation of negative findings

If a confidence interval includes the null value, or a hypothesis test fails to reject the null hypothesis, that result does not *necessarily* mean that the null hypothesis is true. (When the interval and the test are built from the same statistic, with coverage $1 - \alpha$ and significance level $\alpha$, the two results coincide.) So we should not interpret such results as “the odds (or risks, hazards, or means) are not significantly different”. Instead, we should write something like “the data do not provide statistically significant *evidence* that the odds (or risks, hazards, or means) differ”. Statistical significance is a property of evidence, not of the estimands.

P-values do not distinguish between absence of evidence and evidence of absence. Confidence intervals do:

- a narrow confidence interval that includes the null value is evidence of absence (of any effect large enough to matter);
- a confidence interval that includes the null value but also includes substantially non-null values represents absence of evidence.

Conversely, even statistically significant evidence of a non-null value does not mean the value is large enough to matter; that depends on what the estimand is. For example, we might have statistically significant evidence that an exercise program prolongs human lifespans by 20 seconds, but an effect that small would be negligible in practical terms.

[Figure 6](#fig-CI-interp) sketches these scenarios.

> **NOTE:**
>
> Show code
>
> ``` downlit
> ci_scenarios <- tibble::tribble(
>   ~scenario, ~lower, ~upper,
>   "not enough data: we know almost nothing", 0.2, 5,
>   "absence of evidence", 0.5, 2,
>   "\"trending toward significance\" (still absence of evidence)", 0.95, 2.5,
>   "evidence of absence", 0.97, 1.03,
>   "evidence of a negligible effect", 1.02, 1.1,
>   "uncertain whether negligible or substantial", 1.05, 1.8,
>   "evidence of a substantial effect", 1.7, 1.8,
>   "substantial, but imprecise", 1.5, 4
> ) |>
>   dplyr::mutate(scenario = factor(scenario, levels = rev(scenario)))
>
> ci_scenarios |>
>   ggplot2::ggplot() +
>   ggplot2::aes(y = scenario, xmin = lower, xmax = upper) +
>   ggplot2::geom_errorbarh(height = 0.3) +
>   ggplot2::geom_vline(xintercept = 1, linetype = "dashed") +
>   ggplot2::scale_x_log10() +
>   ggplot2::labs(x = "Ratio estimand (log scale); null value = 1", y = NULL)
> ```
>
> [![](inference_files/figure-revealjs/unnamed-chunk-12-1.png)](inference_files/figure-revealjs/unnamed-chunk-12-1.png "Figure 6: Interpretations of hypothetical 95% confidence intervals for a ratio (such as an odds ratio), relative to the null value 1 (dashed line). Adapted from a whiteboard sketch made in office hours.")
>
> Figure 6: Interpretations of hypothetical 95% confidence intervals for a ratio (such as an odds ratio), relative to the null value 1 (dashed line). Adapted from a whiteboard sketch made in office hours.

See also [\[18, Sec. 3.7\]](#ref-vittinghoff2e).

> **NOTE:**
>
> [Lecture 4](https://artowen.su.domains/courses/305a-2627/lec04_onesample.pdf) of [Art Owen](https://artowen.su.domains/)’s [Stanford STATS 305A notes](https://artowen.su.domains/courses/305a-2627/) compares statistical with practical significance, and shows why a [significant](#def-statistically-significant) result from a low-power study tends to exaggerate the size of the effect.

# Definitions on this page

- [Definition 1 (Statistical inference)](#def-inference)
- [Definition 2 (Null hypothesis)](#def-null-hypothesis)
- [Definition 3 (Alternative hypothesis)](#def-alternative-hypothesis)
- [Definition 4 (Two-sided alternative)](#def-two-sided-alternative)
- [Definition 5 (Test statistic)](#def-test-statistic)
- [Definition 6 (p-value)](#def-p-value)
- [Definition 7 (Significance level)](#def-significance-level)
- [Definition 8 (Statistically significant)](#def-statistically-significant)
- [Definition 9 (Chi-square distribution)](#def-chi-square-dist)
- [Definition 10 (t-distribution (Student’s t-distribution))](#def-t-dist)
- [Definition 11 (F-distribution)](#def-f-dist)
- [Definition 12 (Confidence interval)](#def-confidence-interval)
- [Definition 13 (Coverage probability)](#def-coverage-probability)
- [Definition 14 (Confidence coefficient)](#def-confidence-coefficient)
- [Definition 15 (Exact confidence interval)](#def-exact-confidence-interval)
- [Definition 16 (Conservative confidence interval)](#def-conservative-confidence-interval)
- [Definition 17 (Confidence set)](#def-confidence-set)
- [Definition 18 (Approximate confidence interval)](#def-approximate-ci)
- [Definition 19 (Margin of error, radius, half-width)](#def-margin-error)

# References

\[1\]

Wikipedia contributors, “Statistical inference — Wikipedia, the free encyclopedia.” 2025. Available: <https://en.wikipedia.org/w/index.php?title=Statistical_inference&oldid=1304071803>

\[2\]

Wikipedia contributors, “Statistical hypothesis test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Statistical_hypothesis_test>

\[3\]

R. A. Fisher, *The design of experiments*. Edinburgh: Oliver; Boyd, 1935.

\[4\]

Wikipedia contributors, “One- and two-tailed tests — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/One-_and_two-tailed_tests>

\[5\]

Wikipedia contributors, “Test statistic — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Test_statistic>

\[6\]

Wikipedia contributors, “P-value — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/P-value>

\[7\]

Wikipedia contributors, “Statistical significance — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Statistical_significance>

\[8\]

R. L. Wasserstein and N. A. Lazar, “The ASA statement on p-values: Context, process, and purpose,” *The American Statistician*, vol. 70, no. 2, pp. 129–133, 2016, doi: [10.1080/00031305.2016.1154108](https://doi.org/10.1080/00031305.2016.1154108).

\[9\]

5MinuteAI, “Probability & statistics.” Video playlist on YouTube. Accessed: Oct. 12, 2026. \[Online\]. Available: <https://www.youtube.com/playlist?list=PLeB45KifGiuHesi4PALNZSYZFhViVGQJK>

\[10\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[11\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[12\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[13\]

Wikipedia contributors, “Chi-squared distribution — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Chi-squared_distribution>

\[14\]

Wikipedia contributors, “Student’s t-distribution — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Student%27s_t-distribution>

\[15\]

Wikipedia contributors, “F-distribution — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/F-distribution>

\[16\]

Wikipedia contributors, “Margin of error — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Margin_of_error>

\[17\]

Stats with Brian, “Statistics videos.” Video channel on YouTube. Accessed: Dec. 29, 2026. \[Online\]. Available: <https://www.youtube.com/@statswithbrian>

\[18\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

Back to top
