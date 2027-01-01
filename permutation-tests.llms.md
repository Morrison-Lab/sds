# Permutation Tests

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-31 21:11:12 (PST)

The p-value of a [t-test](basic-statistical-methods.llms.md#def-two-sample-t-test) comes from a distributional approximation: the statistic is only approximately t-distributed unless the data are Gaussian. A **permutation test** takes its null distribution from the data instead [\[1\]](#ref-wikipedia_resampling_statistics). If the null hypothesis says that two groups have the same distribution, then under that hypothesis the group labels carry no information, so reassigning the labels at random produces data sets that are as plausible as the observed one. The spread of the test statistic across those relabelings is its null distribution.

This page defines exchangeability, the permutation distribution and the permutation p-value, shows why that p-value is valid, and then approximates it by random relabelings, which is how it is computed in practice. It continues the [bootstrap](bootstrap.llms.md) page’s idea of computing a [sampling distribution](estimation.llms.md#def-sampling-distribution) by resampling, and supplies the p-values that the [multiple testing](multiple-testing.llms.md) page corrects. These notes follow chapter 13 of James et al. [\[2\]](#ref-james2021islr2e) and the treatment in Good [\[3\]](#ref-good2005permutation).

# 1 The Khan gene expression data

The examples on this page use gene expression data from Khan et al. [\[4\]](#ref-khan2001classification), who measured 2308 genes in tissue samples from children with small round blue cell tumors. The samples fall into four tumor classes, numbered 1 to 4 in the data. This site keeps a copy of the 63 training samples at [`data/khan.csv`](data/khan.csv), taken from the `Khan` data of the R package [`ISLR2`](https://cran.r-project.org/package=ISLR2) [\[2\]](#ref-james2021islr2e): the column `tumor_class` holds the class, and the columns `gene_1` to `gene_2308` hold the expression values. The examples compare classes 2 and 4.

``` downlit
khan <- read.csv("data/khan.csv")
khan_pair <- khan[khan$tumor_class %in% c(2, 4), ]
table(tumor_class = khan_pair$tumor_class)
#> tumor_class
#>  2  4 
#> 23 20
```

# 2 Exchangeability under the null hypothesis

> **NOTE:**
>
> **Definition 1 (Exchangeable random variables)** For a permutation $\pi$ of ${\mathopen{}\left\{1, \ldots, n\right\}\mathclose{}}$ and a vector $y = (y_1, \ldots, y_n)$, write $y_\pi \stackrel{\text{def}}{=}(y_{\pi(1)}, \ldots, y_{\pi(n)})$ for the vector with its entries reordered by $\pi$. Random variables $Y_1, \ldots, Y_n$ are **exchangeable** if reordering them does not change their joint distribution: for every permutation $\pi$ and every set $A$ of vectors,
>
> $$\Pr(Y_\pi \in A) = \Pr(Y \in A).$$
>
> Source: Wikipedia contributors [\[5\]](#ref-wikipedia_exchangeable_random_variables).

> **NOTE:**
>
> **Example 1 (Two groups with the same distribution)** Let a gene’s expression be measured in $n_1$ samples from tumor class 2 and $n_2$ samples from tumor class 4, and let $H_0$ say that the expression has the same distribution in both classes. Under $H_0$ the $n = n_1 + n_2$ values $Y_1, \ldots, Y_n$ are independent and identically distributed, and independent, identically distributed variables are exchangeable, because their joint distribution is the product of the same marginal distribution $n$ times, which does not depend on the order of the factors. Given the set of observed values, every assignment of them to the two groups is then equally likely. With 23 samples in class 2 and 20 in class 4 there are
>
> ``` downlit
> choose(43, 20)
> #> [1] 9.60567e+11
> ```
>
> ways to choose which 20 of the 43 values form the class 4 group.

# 3 The permutation distribution and p-value

## 3.1 The permutation distribution

> **NOTE:**
>
> **Definition 2 (Permutation distribution)** Let $y = (y_1, \ldots, y_n)$ hold the observed values, with the first $n_1$ entries belonging to group 1 and the rest to group 2, and let $T(y)$ be a [test statistic](inference.llms.md#def-test-statistic) computed from the data and the group assignment. Let $S_n$ be the set of all $n!$ permutations of ${\mathopen{}\left\{1, \ldots, n\right\}\mathclose{}}$. The **permutation distribution** of $T$ is the distribution of $T(y_\pi)$ when $\pi$ is drawn uniformly from $S_n$ and $y$ is held fixed. It puts probability $1 / n!$ on each relabeling $y_\pi$, so for every $t$
>
> $$\Pr_\pi\mathopen{}\left(T(y_\pi) \ge t\right)\mathclose{} \stackrel{\text{def}}{=}\frac{1}{n!} \sum_{\pi \in S_n} \mathbb{1}_{T(y_\pi) \ge t}.$$

> **NOTE:**
>
> **Example 2 (The permutation distribution of six expression values)** Take gene 3 in the Khan data, and keep the first three samples from tumor class 2 and the first three from class 4. The test statistic is the absolute value of [Welch’s t statistic](basic-statistical-methods.llms.md#def-two-sample-t-test). Only $\binom{6}{3} =$ 20 relabelings differ in which values form group 1 (the other $3! \times 3!$ permutations within each group give the same statistic), so all of them can be listed:
>
> ``` downlit
> toy <- rbind(
>   head(khan_pair[khan_pair$tumor_class == 2, ], 3),
>   head(khan_pair[khan_pair$tumor_class == 4, ], 3)
> )
> y_toy <- toy$gene_3
> abs_welch_t <- function(y, in_group1) {
>   x1 <- y[in_group1]
>   x2 <- y[!in_group1]
>   abs(mean(x1) - mean(x2)) / sqrt(var(x1) / length(x1) + var(x2) / length(x2))
> }
> group1_choices <- combn(6, 3)
> t_toy <- apply(
>   group1_choices, 2,
>   function(idx) abs_welch_t(y_toy, seq_along(y_toy) %in% idx)
> )
> t_observed_toy <- abs_welch_t(y_toy, seq_along(y_toy) %in% 1:3)
> data.frame(
>   group_1 = apply(group1_choices, 2, paste, collapse = " "),
>   statistic = t_toy
> ) |>
>   dplyr::arrange(dplyr::desc(statistic)) |>
>   knitr::kable(digits = 3)
> ```
>
> | group_1 | statistic |
> |:--------|----------:|
> | 1 4 5   |     1.793 |
> | 2 3 6   |     1.793 |
> | 1 3 5   |     1.624 |
> | 2 4 6   |     1.624 |
> | 1 2 6   |     1.312 |
> | 3 4 5   |     1.312 |
> | 1 5 6   |     1.270 |
> | 2 3 4   |     1.270 |
> | 1 2 3   |     1.019 |
> | 4 5 6   |     1.019 |
> | 1 2 4   |     0.917 |
> | 3 5 6   |     0.917 |
> | 1 2 5   |     0.646 |
> | 3 4 6   |     0.646 |
> | 1 3 6   |     0.463 |
> | 2 4 5   |     0.463 |
> | 1 4 6   |     0.383 |
> | 2 3 5   |     0.383 |
> | 1 3 4   |     0.188 |
> | 2 5 6   |     0.188 |
>
> The statistics come in equal pairs, because swapping the two groups gives the same absolute value. The observed statistic is 1.019, the value of the relabeling `1 2 3`.

## 3.2 The permutation p-value

> **NOTE:**
>
> **Definition 3 (Permutation p-value)** With the notation of [Definition 2](#def-permutation-distribution), the **permutation p-value** of the observed statistic $t = T(y)$ is the proportion of relabelings whose statistic is at least as extreme as the observed one:
>
> $$p_{\text{perm}} \stackrel{\text{def}}{=}\Pr_\pi\mathopen{}\left(T(y_\pi) \ge T(y)\right)\mathclose{} = \frac{1}{n!} \sum_{\pi \in S_n} \mathbb{1}_{T(y_\pi) \ge T(y)}.$$
>
> Because the identity permutation is one of the $n!$ relabelings, $p_{\text{perm}} \ge 1 / n!$.
>
> Source: Wikipedia contributors [\[6\]](#ref-wikipedia_permutation_test).

> **NOTE:**
>
> **Example 3 (Exact permutation p-value for six expression values)** Of the 20 relabelings in [Example 2](#exm-permutation-distribution), count those whose statistic is at least the observed one. Rounding before the comparison keeps floating-point error from separating values that are equal in exact arithmetic, such as the observed statistic and the one for its mirror image:
>
> ``` downlit
> n_extreme <- sum(round(t_toy, 10) >= round(t_observed_toy, 10))
> c(
>   extreme = n_extreme,
>   relabelings = length(t_toy),
>   p_perm = n_extreme / length(t_toy)
> )
> #>     extreme relabelings      p_perm 
> #>        10.0        20.0         0.5
> ```
>
> The exact permutation p-value is 0.5. With three samples per group the smallest p-value any data could give is $2 / 20 =$ 0.1, because each statistic has a mirror image, so six samples cannot provide evidence at the 5% level.

> **NOTE:**
>
> *Remark 1* (What a permutation test tests). Relabeling is justified only if the null hypothesis makes the labels irrelevant, that is, if the two groups have the same distribution. A permutation test of a difference in means therefore tests the hypothesis of equal distributions. Such a test can reject because the groups differ in spread rather than in mean, and a test that does not assume equal distributions needs a different method.

## 3.3 Why the permutation p-value is valid

> **NOTE:**
>
> **Exercise 1 (Counting values with few larger-or-equal values)** Let $t_1, \ldots, t_N$ be real numbers, and for each $j$ let $N_j$ be the number of $i$ with $t_i \ge t_j$ (including $i = j$). Show that for every integer $k \ge 0$, at most $k$ of the $N_j$ are at most $k$:
>
> $$\sum_{j=1}^N \mathbb{1}_{N_j \le k} \le k.$$

> **NOTE:**
>
> *Solution 1*. List the values in decreasing order, breaking ties arbitrarily, so that $t_{[1]} \ge t_{[2]} \ge \cdots \ge t_{[N]}$. Suppose the value $t_{[r]}$ at position $r > k$ has $N_j \le k$, where $j$ is its original index. Then the $r$ values at positions $1, \ldots, r$ are all at least $t_{[r]}$, so $N_j \ge r > k$, which contradicts $N_j \le k$. So every $j$ with $N_j \le k$ sits at a position $r \le k$ of the sorted list. That list has $k$ such positions, and each belongs to one index, so at most $k$ indices have $N_j \le k$.

> **NOTE:**
>
> **Lemma 1 (At most** $k$ values have $k$ or fewer values at least as large) Let $t_1, \ldots, t_N$ be real numbers, and for each $j$ let $N_j$ be the number of indices $i$ with $t_i \ge t_j$ (including $i = j$). Then for every integer $k \ge 0$, at most $k$ of the $N_j$ are at most $k$:
>
> $$\sum_{j=1}^N \mathbb{1}_{N_j \le k} \le k,$$
>
> where $\mathbb{1}_{A}$ is $1$ if $A$ is true and $0$ otherwise.

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 1](#exr-top-k-count), worked in [Solution 1](#sol-top-k-count).

> **NOTE:**
>
> **Exercise 2 (Relabeling the data permutes the relabelings)** For a permutation $\sigma$ define $N_\sigma(y)$, the number of relabelings at least as extreme as $y_\sigma$:
>
> $$N_\sigma(y) \stackrel{\text{def}}{=}\sum_{\pi \in S_n} \mathbb{1}_{T(y_\pi) \ge T(y_\sigma)}.$$
>
> Write $\iota$ for the identity permutation, so $N_\iota(y)$ is $n!$ times the permutation p-value of [Definition 3](#def-permutation-p-value). Express $N_\sigma(y)$ in terms of $N_\iota$.

> **NOTE:**
>
> *Solution 2*. The entries of $(y_\sigma)_{\pi'}$ are $y_{\sigma(\pi'(i))}$, so $(y_\sigma)_{\pi'} = y_{\sigma \circ \pi'}$.
>
> $$\begin{aligned}
> N_\iota(y_\sigma)
> &= \sum_{\pi' \in S_n} \mathbb{1}_{T\mathopen{}\left((y_\sigma)_{\pi'}\right)\mathclose{} \ge T(y_\sigma)}
> && \text{(definition, with $y_\sigma$ in place of $y$)}\\
> &= \sum_{\pi' \in S_n} \mathbb{1}_{T\mathopen{}\left(y_{\sigma \circ \pi'}\right)\mathclose{} \ge T(y_\sigma)}
> && \text{($(y_\sigma)_{\pi'} = y_{\sigma \circ \pi'}$)}\\
> &= \sum_{\pi \in S_n} \mathbb{1}_{T(y_\pi) \ge T(y_\sigma)}
> && \text{($\pi = \sigma \circ \pi'$ is a bijection of $S_n$)}\\
> &= N_\sigma(y)
> && \text{(definition)}
> \end{aligned}$$
>
> So $N_\sigma(y) = N_\iota(y_\sigma)$.

> **NOTE:**
>
> **Lemma 2 (Relabeling the data permutes the relabelings)** Let $T$ be a statistic, let $y = (y_1, \ldots, y_n)$ be data, let $S_n$ be the set of permutations of $\{1, \ldots, n\}$, and let $y_\sigma$ be $y$ with its entries relabeled by $\sigma \in S_n$. For $\sigma \in S_n$ let $N_\sigma(y) \stackrel{\text{def}}{=}\sum_{\pi \in S_n} \mathbb{1}_{T(y_\pi) \ge T(y_\sigma)}$ be the number of relabelings at least as extreme as $y_\sigma$, and write $\iota$ for the identity permutation, so that $N_\iota(y)$ is $n!$ times the [permutation p-value](#def-permutation-p-value) of $T(y)$. Then relabeling the data by $\sigma$ turns $N_\iota$ into $N_\sigma$:
>
> $$N_\sigma(y) = N_\iota(y_\sigma).$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 2](#exr-relabeling-count), worked in [Solution 2](#sol-relabeling-count).

> **NOTE:**
>
> **Theorem 1 (The permutation p-value is valid)** Let $Y = (Y_1, \ldots, Y_n)$ be exchangeable under $H_0$ ([Definition 1](#def-exchangeable)), and let $p_{\text{perm}}$ be the [permutation p-value](#def-permutation-p-value) of $T(Y)$. Then $p_{\text{perm}}$ is a [valid p-value](multiple-testing.llms.md#def-valid-p-value):
>
> $$\Pr_{H_0}\mathopen{}\left(p_{\text{perm}} \le u\right)\mathclose{} \le u \quad \text{for every } u \in [0, 1].$$

> **NOTE:**
>
> *Proof*. Since $p_{\text{perm}} = N_\iota(Y) / n!$ takes values in multiples of $1 / n!$, it is enough to take $u = k / n!$ for an integer $k$ with $0 \le k \le n!$: for other $u$ the event ${\mathopen{}\left\{p_{\text{perm}} \le u\right\}\mathclose{}}$ equals the event for $\mathopen{}\left\lfloor u \, n!\right\rfloor\mathclose{} / n!$, which is at most $u$.
>
> $$\begin{aligned}
> \Pr_{H_0}\mathopen{}\left(p_{\text{perm}} \le \frac{k}{n!}\right)\mathclose{}
> &= \Pr_{H_0}\mathopen{}\left(N_\iota(Y) \le k\right)\mathclose{}
> && \text{(multiply the inequality by $n!$)}\\
> &= \Pr_{H_0}\mathopen{}\left(N_\iota(Y_\sigma) \le k\right)\mathclose{}
> && \text{(for each $\sigma$, $Y_\sigma$ has the distribution of $Y$, by exchangeability)}\\
> &= \Pr_{H_0}\mathopen{}\left(N_\sigma(Y) \le k\right)\mathclose{}
> && \text{(relabeling identity)}\\
> &= {\mathbb{E}\mathopen{}\left[\mathbb{1}_{N_\sigma(Y) \le k}\right]\mathclose{}}
> && \text{(probability of an event is the expected value of its indicator)}\\
> &= \frac{1}{n!} \sum_{\sigma \in S_n} {\mathbb{E}\mathopen{}\left[\mathbb{1}_{N_\sigma(Y) \le k}\right]\mathclose{}}
> && \text{(the average of $n!$ equal terms)}\\
> &= \frac{1}{n!} {\mathbb{E}\mathopen{}\left[\sum_{\sigma \in S_n} \mathbb{1}_{N_\sigma(Y) \le k}\right]\mathclose{}}
> && \text{(expectation of a sum is the sum of expectations)}\\
> &\le \frac{1}{n!} {\mathbb{E}\mathopen{}\left[k\right]\mathclose{}}
> && \text{(counting bound, with $N = n!$ and $t_\sigma = T(Y_\sigma)$)}\\
> &= \frac{k}{n!}
> && \text{(the expected value of a constant is the constant)}
> \end{aligned}$$
>
> The justifications of the third and the seventh line are [Lemma 2](#lem-relabeling-count) and [Lemma 1](#lem-top-k-count).

> **NOTE:**
>
> **Example 4 (Validity in a small simulation)** Simulate $10^4$ data sets of 6 independent standard Gaussian values, three per group, so that $H_0$ holds, and compute the exact permutation p-value of $\mathopen{}\left|\bar y_1 - \bar y_2\right|\mathclose{}$ for each:
>
> ``` downlit
> set.seed(580)
> group1_choices <- combn(6, 3)
> exact_p <- replicate(1e4, {
>   y <- rnorm(6)
>   stats <- apply(group1_choices, 2, function(idx) {
>     in1 <- 1:6 %in% idx
>     abs(mean(y[in1]) - mean(y[!in1]))
>   })
>   mean(round(stats, 10) >= round(stats[1], 10))
> })
> u <- c(0.1, 0.2, 0.5)
> data.frame(
>   u = u,
>   fraction_p_at_most_u = sapply(u, function(x) mean(exact_p <= x))
> )
> ```
>
> Each fraction is close to its $u$, within simulation error. Here the exact p-value takes the values $0.1, 0.2, \ldots, 1$ with equal probability, because the 20 statistics form 10 mirror pairs with no other ties, so [Theorem 1](#thm-permutation-p-valid) holds with equality.

> **NOTE:**
>
> - Hogg et al. [\[7, Sec. 8.5, pp. 392–402\]](#ref-hoggtanis2015) covers some distribution-free tests.
> - Rice [\[8, Sec. 11.2.3, pp. 435–442\]](#ref-rice2007mathematical) covers the Mann–Whitney test.
> - Rice [\[8, Sec. 11.4.6, p. 456\]](#ref-rice2007mathematical) covers randomization.

# 4 The Monte Carlo approximation

> **NOTE:**
>
> **Definition 4 (Monte Carlo permutation p-value)** With the notation of [Definition 2](#def-permutation-distribution), draw $B$ permutations $\pi_1, \ldots, \pi_B$ independently and uniformly from $S_n$, and let $T_b \stackrel{\text{def}}{=}T(y_{\pi_b})$. The **Monte Carlo permutation p-value** counts the observed labeling as one more relabeling, so it adds 1 to the numerator and to the denominator:
>
> $$\hat p_{\text{perm}} \stackrel{\text{def}}{=}\frac{1 + \sum_{b=1}^B \mathbb{1}_{T_b \ge T(y)}}{B + 1}.$$
>
> Source: Phipson and Smyth [\[9\]](#ref-phipson2010permutation).

> **NOTE:**
>
> **Example 5 (Monte Carlo p-value for gene 3)** Compare tumor classes 2 and 4 on gene 3 of the Khan data, using $\mathopen{}\left|t\right|\mathclose{}$ of Welch’s statistic and $B = 10{,}000$ random relabelings. The $43$ values admit $\binom{43}{20} =$ 960,566,918,220 relabelings ([Example 1](#exm-exchangeable)), too many to list:
>
> ``` downlit
> y3 <- khan_pair$gene_3
> in_class4 <- khan_pair$tumor_class == 4
> t_obs <- abs_welch_t(y3, in_class4)
>
> B <- 10000
> set.seed(581)
> t_perm <- replicate(B, abs_welch_t(y3, sample(in_class4)))
> n_exceed <- sum(t_perm >= t_obs)
> p_mc <- (1 + n_exceed) / (B + 1)
> c(
>   t_observed = t_obs,
>   exceedances = n_exceed,
>   p_mc = p_mc,
>   p_welch = t.test(y3 ~ khan_pair$tumor_class)$p.value
> )
> #>  t_observed exceedances        p_mc     p_welch 
> #> 3.723675686 5.000000000 0.000599940 0.000641807
> ```
>
> Only 5 of the 10,000 relabelings give a statistic at least as large as the observed 3.72. The Monte Carlo p-value is 0.0006, close to the p-value 0.00064 from Welch’s t-test. [Figure 1](#fig-permutation-distribution-gene3) shows the permutation distribution.
>
> Show code
>
> ``` downlit
> ggplot(data.frame(t = t_perm), aes(x = t)) +
>   geom_histogram(bins = 50, fill = "grey60", color = "white") +
>   geom_vline(xintercept = t_obs, color = "firebrick", linewidth = 1) +
>   labs(x = "Absolute Welch t statistic", y = "Number of relabelings")
> ```
>
> > **NOTE:**
> >
> > [![Histogram of 10,000 permuted absolute Welch t statistics for gene 3. The histogram is concentrated between 0 and 2, with a long thin right tail. A vertical line marks the observed statistic, which lies far out in the right tail, where almost none of the permuted statistics fall.](permutation-tests_files/figure-html/fig-permutation-distribution-gene3-1.png)](permutation-tests_files/figure-html/fig-permutation-distribution-gene3-1.png "Figure 1: Permutation distribution of the absolute Welch t statistic for gene 3, from 10,000 random relabelings of tumor classes 2 and 4. The vertical line is the observed statistic.")
> >
> > Figure 1: Permutation distribution of the absolute Welch t statistic for gene 3, from 10,000 random relabelings of tumor classes 2 and 4. The vertical line is the observed statistic.
>
> The Monte Carlo error of $\hat p_{\text{perm}}$ is about $\sqrt{\hat p_{\text{perm}} (1 - \hat p_{\text{perm}}) / B} =$ 0.00024, which is comparable to the p-value itself, so a p-value this small needs a larger $B$ before its second digit means anything.

> **NOTE:**
>
> **Theorem 2 (The Monte Carlo permutation p-value is valid)** Let $Y$ be exchangeable under $H_0$ ([Definition 1](#def-exchangeable)), and let $\hat p_{\text{perm}}$ be the [Monte Carlo permutation p-value](#def-monte-carlo-p-value) of $T(Y)$ from $B$ independent uniform permutations. Then $\hat p_{\text{perm}}$ is a [valid p-value](multiple-testing.llms.md#def-valid-p-value):
>
> $$\Pr_{H_0}\mathopen{}\left(\hat p_{\text{perm}} \le u\right)\mathclose{} \le u \quad \text{for every } u \in [0, 1].$$

> **NOTE:**
>
> *Remark 2* (Source: The Monte Carlo permutation p-value is valid). Phipson and Smyth [\[9\]](#ref-phipson2010permutation) show that the Monte Carlo p-value with the added 1 is valid for random permutations. The proof is omitted here.

> **NOTE:**
>
> **Example 6 (Validity in a small simulation)** Simulate 2000 data sets of 20 independent standard Gaussian values, ten per group, so that $H_0$ holds. For each, compute $\hat p_{\text{perm}}$ of the absolute difference in means with $B = 99$:
>
> ``` downlit
> set.seed(582)
> in_group1 <- rep(c(TRUE, FALSE), each = 10)
> abs_diff_means <- function(y, in1) abs(mean(y[in1]) - mean(y[!in1]))
> p_hat <- replicate(2000, {
>   y <- rnorm(20)
>   t_obs <- abs_diff_means(y, in_group1)
>   t_perm <- replicate(99, abs_diff_means(y, sample(in_group1)))
>   (1 + sum(t_perm >= t_obs)) / 100
> })
> u <- c(0.01, 0.05, 0.1)
> data.frame(
>   u = u,
>   fraction_p_at_most_u = sapply(u, function(x) mean(p_hat <= x))
> )
> ```
>
> With $B = 99$ the p-value takes the values $0.01, 0.02, \ldots, 1$, and for a statistic with no ties each value has probability $0.01$ under $H_0$, so $\Pr(\hat p_{\text{perm}} \le u) = u$ for $u$ in that grid. The fractions are close to $u$, within simulation error. Choosing $B + 1$ to be a round number such as 100 makes the grid easy to read.

> **NOTE:**
>
> *Remark 3* (Why add 1). Without the 1, a data set whose statistic exceeds all $B$ permuted statistics would get a p-value of 0, which claims that the observed result is impossible under $H_0$. Under $H_0$, with no ties, that happens with probability $1 / (B + 1)$, because the observed statistic is equally likely to be any one of the $B + 1$ values it is compared with. A p-value that equals 0 with positive probability is not valid. With the 1, the smallest value of $\hat p_{\text{perm}}$ is $1 / (B + 1)$.

> **NOTE:**
>
> Hogg et al. [\[7, Sec. 7.7, pp. 353–360\]](#ref-hoggtanis2015) covers resampling methods.

# 5 Permutation tests and multiple testing

## 5.1 Permutation p-values for every gene

> **NOTE:**
>
> **Example 7 (Permutation p-values for all 2308 genes)** Relabeling the samples once permutes every gene at the same time, so $B = 1000$ relabelings give a permutation null distribution for each of the 2308 genes. This computes $\mathopen{}\left|t\right|\mathclose{}$ for all genes from column means and sums of squares, in a function checked against [`t.test()`](https://rdrr.io/r/stats/t.test.html) on gene 3:
>
> ``` downlit
> expr_matrix <- as.matrix(khan_pair[, grepl("^gene_", names(khan_pair))])
> abs_welch_t_all <- function(x, in_group1) {
>   n1 <- sum(in_group1)
>   n2 <- sum(!in_group1)
>   mean1 <- colMeans(x[in_group1, , drop = FALSE])
>   mean2 <- colMeans(x[!in_group1, , drop = FALSE])
>   var1 <- (colSums(x[in_group1, , drop = FALSE]^2) - n1 * mean1^2) / (n1 - 1)
>   var2 <- (colSums(x[!in_group1, , drop = FALSE]^2) - n2 * mean2^2) / (n2 - 1)
>   abs(mean1 - mean2) / sqrt(var1 / n1 + var2 / n2)
> }
> t_all <- abs_welch_t_all(expr_matrix, in_class4)
> all.equal(unname(t_all["gene_3"]), t_obs)
> #> [1] TRUE
> ```
>
> Each relabeling yields 2308 statistics, one per gene. The permutation p-value of a gene counts the relabelings whose statistic for that gene reaches its observed one:
>
> ``` downlit
> B_all <- 1000
> set.seed(583)
> exceed_counts <- Reduce(
>   `+`,
>   lapply(seq_len(B_all), function(b) {
>     abs_welch_t_all(expr_matrix, sample(in_class4)) >= t_all
>   })
> )
> p_perm_all <- (1 + exceed_counts) / (B_all + 1)
> c(
>   smallest_possible = 1 / (B_all + 1),
>   genes_at_smallest = sum(p_perm_all == 1 / (B_all + 1)),
>   bonferroni_threshold = 0.05 / length(p_perm_all)
> )
> #>    smallest_possible    genes_at_smallest bonferroni_threshold 
> #>          9.99001e-04          1.36000e+02          2.16638e-05
> ```
>
> The smallest p-value that 1000 relabelings can give is 0.001, and 136 genes reach it. The Bonferroni threshold, 0.000022, is far below the smallest possible p-value, so the Bonferroni correction cannot reject any gene with these p-values. For a Bonferroni correction at level $\alpha$ across $m$ tests the p-values must be able to fall below $\alpha/ m$, which needs $B + 1 \ge m / \alpha$, here $B \ge$ 46,159 relabelings. The [BH procedure](multiple-testing.llms.md#def-bh) needs less resolution, because its thresholds grow with the rank. At $q = 0.05$ it rejects genes from the permutation p-values and from Welch’s t-test p-values as follows:
>
> ``` downlit
> welch_p_all <- vapply(
>   as.data.frame(expr_matrix),
>   function(x) t.test(x ~ khan_pair$tumor_class)$p.value,
>   numeric(1)
> )
> bh_counts <- c(
>   permutation = sum(p.adjust(p_perm_all, method = "BH") <= 0.05),
>   welch = sum(p.adjust(welch_p_all, method = "BH") <= 0.05)
> )
> bh_counts
> #> permutation       welch 
> #>         249         250
> ```
>
> The two sets of p-values give BH rejection counts of 249 and 250.

## 5.2 A permutation estimate of the false discovery rate

> **NOTE:**
>
> **Definition 5 (Permutation estimate of the number of false positives)** Let $T_1, \ldots, T_m$ be the [test statistics](inference.llms.md#def-test-statistic) of $m$ [null hypotheses](inference.llms.md#def-null-hypothesis), each computed from the same $n$ [samples](exploratory-descriptive.llms.md#def-sample). Reject every null hypothesis whose [statistic](sufficiency.llms.md#def-statistic) is at least a fixed threshold $c$. The [false positives](multiple-testing.llms.md#def-rejection-counts) are the rejected null hypotheses that are true. Draw $B$ [random relabelings](#def-monte-carlo-p-value) of the samples, and let $T_{j,b}$ be the statistic of null hypothesis $j$ after relabeling $b$. The **permutation estimate of the number of false positives** is the [mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) [number of rejections](multiple-testing.llms.md#def-rejection-counts) in a relabeled [data set](model-validation.llms.md#def-data-set):
>
> $$\hat{V}(c) \stackrel{\text{def}}{=}\frac{1}{B}\sum_{b=1}^{B} \sum_{j=1}^{m} \mathbb{1}_{T_{j,b} \ge c}. \tag{1}$$

> **NOTE:**
>
> **Example 8 (False positives expected among the Khan genes)** The $m = 2308$ [statistics](sufficiency.llms.md#def-statistic) are the values of $\mathopen{}\left|t\right|\mathclose{}$ from [Example 7](#exm-permutation-all-genes), which compare tumor [classes](classification.llms.md#def-class) 2 and 4. At the threshold $c = 3$, the code counts the [rejections](multiple-testing.llms.md#def-rejection-counts) in the observed [data](model-validation.llms.md#def-data-set), and the [mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) of the same count over 1000 [random relabelings](#def-monte-carlo-p-value). [Figure 2](#fig-permutation-false-positives) shows how many genes are rejected in each relabeled [data set](model-validation.llms.md#def-data-set). Its bars are 5 genes wide, because bars of 1 gene would leave gaps in the thin right tail.
>
> Show code
>
> ``` downlit
> n_shuffles <- 1000
> threshold <- 3
> set.seed(584)
> t_shuffled <- replicate(n_shuffles, {
>   shuffled_labels <- sample(in_class4)
>   abs_welch_t_all(expr_matrix, shuffled_labels)
> })
> n_rejected <- sum(t_all >= threshold)
> v_estimate <- sum(t_shuffled >= threshold) / n_shuffles
> c(
>   rejections = n_rejected,
>   false_positives_estimate = v_estimate
> )
> #>               rejections false_positives_estimate 
> #>                  243.000                   11.012
> ```
>
> Show code
>
> ``` downlit
> shuffled_counts <- colSums(t_shuffled >= threshold)
> genes_label <- "Number of rejected genes"
> data_sets_label <- "Number of relabeled data sets"
> tibble::tibble(rejected = shuffled_counts) |>
>   ggplot() +
>   aes(x = rejected) +
>   geom_histogram(
>     binwidth = 5,
>     boundary = 0,
>     fill = "grey60",
>     color = "white"
>   ) +
>   geom_vline(
>     xintercept = v_estimate,
>     linetype = "dashed",
>     linewidth = 1
>   ) +
>   geom_vline(
>     xintercept = n_rejected,
>     color = "firebrick",
>     linewidth = 1
>   ) +
>   labs(
>     x = genes_label,
>     y = data_sets_label
>   )
> ```
>
> > **NOTE:**
> >
> > [![Histogram of the number of rejected genes in 1000 relabeled data sets. Most counts are below 25, and a thin tail extends to the right. A dashed vertical line marks the mean, near 11. A solid vertical line at 243, far to the right of nearly all the counts, marks the observed data.](permutation-tests_files/figure-html/fig-permutation-false-positives-1.png)](permutation-tests_files/figure-html/fig-permutation-false-positives-1.png "Figure 2: Number of genes with an absolute Welch t statistic of at least 3 in each of 1000 relabeled data sets. The dashed line is the mean of the counts, and the solid line is the count in the observed data.")
> >
> > Figure 2: Number of genes with an absolute Welch t statistic of at least 3 in each of 1000 relabeled data sets. The dashed line is the mean of the counts, and the solid line is the count in the observed data.
>
> The observed data give 243 rejections. A relabeled data set gives $\hat{V}(3) \approx 11$ of them on [average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean).

> **NOTE:**
>
> **Definition 6 (Permutation estimate of the false discovery rate)** Consider the [false discovery rate](multiple-testing.llms.md#def-fdr) of the rule that rejects every [null hypothesis](inference.llms.md#def-null-hypothesis) whose [test statistic](inference.llms.md#def-test-statistic) is at least a threshold $c$. Let $R(c)$ be the [number of rejections](multiple-testing.llms.md#def-rejection-counts), and suppose that $R(c) \ge 1$. Let $\hat{V}(c)$ be the [permutation estimate of the number of false positives](#def-permutation-false-positives). The **permutation estimate of the false discovery rate** is their [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio):
>
> $$\hat{\text{FDR}}(c) \stackrel{\text{def}}{=}\frac{\hat{V}(c)}{R(c)}. \tag{2}$$

> **NOTE:**
>
> *Remark 4* (Source: Permutation estimate of the false discovery rate). James et al. [\[2, Sec. 13.5.2\]](#ref-james2021islr2e) call $\hat{\text{FDR}}(c)$ the plug-in [estimate](estimation.llms.md#def-estimate) of the [false discovery rate](multiple-testing.llms.md#def-fdr). It replaces the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $V / R$ by the ratio of an estimated mean of $V$ to the observed $R$.

> **NOTE:**
>
> **Example 9 (The estimated FDR of each list of Khan genes)** At the threshold $c = 3$, [Example 8](#exm-permutation-false-positives) gives the [estimate](estimation.llms.md#def-estimate) $\hat{\text{FDR}}(3) \approx \frac{11}{243} \approx 0.045$. Each observed [statistic](sufficiency.llms.md#def-statistic), used as the threshold, gives the estimate for one number of rejected genes. [Definition 5](#def-permutation-false-positives) has a fixed threshold. These thresholds come from the [data](model-validation.llms.md#def-data-set), so the curve uses [Equation 1](#eq-permutation-false-positives) outside that setting. [Figure 3](#fig-permutation-fdr) compares these estimates with the smallest [level](inference.llms.md#def-significance-level) at which the [BH procedure](multiple-testing.llms.md#def-bh) rejects at least as many genes from their Welch [p-values](inference.llms.md#def-p-value). These levels are the sorted [adjusted p-values](multiple-testing.llms.md#def-adjusted-p-value) from [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html).
>
> Show code
>
> ``` downlit
> thresholds <- sort(t_all, decreasing = TRUE)
> # tied genes are rejected together, so each counts all of its ties
> n_at_least <- rank(-thresholds, ties.method = "max")
> shuffled_sorted <- sort(t_shuffled)
> # left.open = TRUE counts only values below the threshold: ties stay in ">="
> n_below <- findInterval(thresholds, shuffled_sorted, left.open = TRUE)
> v_estimates <- (length(shuffled_sorted) - n_below) / n_shuffles
> fdr_estimates <- v_estimates / n_at_least
> bh_adjusted_welch <- p.adjust(welch_p_all, method = "BH")
> bh_levels <- sort(bh_adjusted_welch)
> bh_position <- seq_along(bh_levels)
> fdr_at500 <- c(
>   permutation = fdr_estimates[[500]],
>   bh = bh_levels[[500]]
> )
> round(fdr_at500, 3)
> #> permutation          bh 
> #>       0.199       0.198
> ```
>
> Show code
>
> ``` downlit
> genes_label <- "Number of rejected genes"
> fdr_label <- "Estimated false discovery rate"
> permutation_curve <- tibble::tibble(
>   k = n_at_least,
>   fdr = fdr_estimates,
>   method = "Permutation estimate"
> )
> bh_curve <- tibble::tibble(
>   k = bh_position,
>   fdr = bh_levels,
>   method = "BH, Welch p-values"
> )
> curve_types <- c(
>   "Permutation estimate" = "dashed",
>   "BH, Welch p-values" = "solid"
> )
> dplyr::bind_rows(permutation_curve, bh_curve) |>
>   ggplot() +
>   aes(
>     x = k,
>     y = fdr,
>     color = method,
>     linetype = method
>   ) +
>   geom_line(linewidth = 1) +
>   scale_linetype_manual(values = curve_types) +
>   labs(
>     x = genes_label,
>     y = fdr_label,
>     color = NULL,
>     linetype = NULL
>   ) +
>   theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![Line plot with the number of rejected genes, 0 to 2308, on the horizontal axis and the estimated false discovery rate, 0 to 1, on the vertical axis. A dashed curve for the permutation estimate and a solid curve for the BH procedure almost coincide. Both stay near 0 up to about 100 genes, reach about 0.2 at 500 genes and about 0.5 at 1000 genes, and end at 1.](permutation-tests_files/figure-html/fig-permutation-fdr-1.png)](permutation-tests_files/figure-html/fig-permutation-fdr-1.png "Figure 3: Estimated false discovery rate for each number of rejected genes, from 1000 random relabelings and from the BH procedure on Welch p-values.")
> >
> > Figure 3: Estimated false discovery rate for each number of rejected genes, from 1000 random relabelings and from the BH procedure on Welch p-values.
>
> The two curves almost coincide, so the null [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) that [Welch’s t-test](basic-statistical-methods.llms.md#def-two-sample-t-test) assumes and the relabeled statistics give nearly the same estimates for these genes. Rejecting 500 genes gives an estimated [false discovery rate](multiple-testing.llms.md#def-fdr) of 0.199.

> **NOTE:**
>
> **Exercise 3 (The mean of the permutation estimate)** Of $m$ [null hypotheses](inference.llms.md#def-null-hypothesis), reject those whose [statistic](sufficiency.llms.md#def-statistic) is at least a threshold $c$. Let $V(c)$ be the number of [false positives](multiple-testing.llms.md#def-rejection-counts). Suppose that for every true null hypothesis the [samples](exploratory-descriptive.llms.md#def-sample) behind its statistic are [exchangeable](#def-exchangeable).
>
> Compare the [expected values](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of $V(c)$ and of its [permutation estimate](#def-permutation-false-positives) $\hat{V}(c)$.

> **NOTE:**
>
> *Solution 3*. Let $T_j$ and $T_{j,b}$ be the [statistics](sufficiency.llms.md#def-statistic) of [null hypothesis](inference.llms.md#def-null-hypothesis) $j$ before and after random relabeling $b$, and let $J_0$ be the [set](https://morrison-lab.github.io/mcs/chapters/sets.html#def-set) of the true null hypotheses. For $j$ in $J_0$, the [samples](exploratory-descriptive.llms.md#def-sample) are [exchangeable](#def-exchangeable), so each fixed relabeling leaves the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of the statistic unchanged. The relabelings are drawn [independently](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the [data](model-validation.llms.md#def-data-set), so the same holds for a [random](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) one:
>
> $${\Pr\mathopen{}\left(T_{j,b} \ge c\right)\mathclose{}} = {\Pr\mathopen{}\left(T_j \ge c\right)\mathclose{}}. \tag{3}$$
>
> The [expected value](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [estimate](estimation.llms.md#def-estimate) is a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) over all $m$ null hypotheses. Those outside $J_0$ add terms that are at least 0:
>
> $$\begin{aligned}
> &{\mathbb{E}\mathopen{}\left[\hat{V}(c)\right]\mathclose{}}\\
> &\quad= \frac{1}{B}\sum_{b=1}^{B} \sum_{j=1}^{m} {\Pr\mathopen{}\left(T_{j,b} \ge c\right)\mathclose{}}
> && \text{(linearity)}\\
> &\quad\ge \frac{1}{B}\sum_{b=1}^{B} \sum_{j \in J_0} {\Pr\mathopen{}\left(T_{j,b} \ge c\right)\mathclose{}}
> && \text{(fewer terms)}\\
> &\quad= \frac{1}{B}\sum_{b=1}^{B} \sum_{j \in J_0} {\Pr\mathopen{}\left(T_j \ge c\right)\mathclose{}}
> && \text{(relabel)}\\
> &\quad= \sum_{j \in J_0} {\Pr\mathopen{}\left(T_j \ge c\right)\mathclose{}}
> && \text{(equal terms)}\\
> &\quad= {\mathbb{E}\mathopen{}\left[V(c)\right]\mathclose{}}
> && \text{(linearity)}
> \end{aligned}
> \tag{4}$$
>
> If every null hypothesis is true, then $J_0$ holds all $m$ of them. No terms are left out, and the two sides are equal.

> **NOTE:**
>
> **Theorem 3 (The permutation estimate is at least the number of false positives on average)** Of $m$ [null hypotheses](inference.llms.md#def-null-hypothesis), reject those whose [statistic](sufficiency.llms.md#def-statistic) is at least a fixed threshold $c$. Let $V(c)$ be the number of [false positives](multiple-testing.llms.md#def-rejection-counts). Suppose that for every true null hypothesis the [samples](exploratory-descriptive.llms.md#def-sample) behind its statistic are [exchangeable](#def-exchangeable). Then the [permutation estimate](#def-permutation-false-positives) $\hat{V}(c)$ is at least $V(c)$ on [average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean):
>
> $${\mathbb{E}\mathopen{}\left[\hat{V}(c)\right]\mathclose{}} \ge {\mathbb{E}\mathopen{}\left[V(c)\right]\mathclose{}}. \tag{5}$$
>
> The two sides are equal if every null hypothesis is true.

> **NOTE:**
>
> *Proof*. This result is the solution to [Exercise 3](#exr-permutation-false-positives-mean).

> **NOTE:**
>
> **Example 10 (The estimate and the count in simulated data)** Simulate 500 [data sets](model-validation.llms.md#def-data-set), each with $m = 100$ variables measured on two groups of ten [samples](exploratory-descriptive.llms.md#def-sample). Each variable is tested with the [absolute value](https://morrison-lab.github.io/mds/algebra-basics.html#def-absolute-value) of [Welch’s t statistic](basic-statistical-methods.llms.md#def-two-sample-t-test). For 80 variables the two groups have the same [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal). For the other 20 the second group has [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) 1.5. Each data set gets $B = 20$ [random relabelings](#def-monte-carlo-p-value) and the threshold $c = 2$:
>
> Show code
>
> ``` downlit
> second_group <- seq_len(20) > 10
> is_null <- seq_len(100) <= 80
> group_means <- 1.5 * outer(second_group, !is_null)
> set.seed(585)
> data_set_counts <- replicate(500, {
>   x_simulated <- group_means + rnorm(2000)
>   t_simulated <- abs_welch_t_all(x_simulated, second_group)
>   rejected_simulated <- t_simulated >= 2
>   rejection_rates <- replicate(20, {
>     relabeled_group <- sample(second_group)
>     abs_welch_t_all(x_simulated, relabeled_group) >= 2
>   }) |>
>     rowMeans()
>   counts <- cbind( # nolint: undesirable_function_linter.
>     false_positives = rejected_simulated * is_null,
>     estimate = rejection_rates,
>     estimate_true_nulls = rejection_rates * is_null
>   )
>   colSums(counts)
> })
> mean_counts <- rowMeans(data_set_counts)
> round(mean_counts, 2)
> #>     false_positives            estimate estimate_true_nulls 
> #>                4.76                6.09                4.88
> ```
>
> The mean number of [false positives](multiple-testing.llms.md#def-rejection-counts) is $4.76$, and the part of the [estimate](estimation.llms.md#def-estimate) from the 80 true [null hypotheses](inference.llms.md#def-null-hypothesis) has a mean of $4.88$. The 20 false null hypotheses raise the mean of $\hat{V}(2)$ to $6.09$, in agreement with [Theorem 3](#thm-permutation-false-positives-mean).

## 5.3 Pooled p-values and the BH procedure

> **NOTE:**
>
> **Definition 7 (Pooled permutation p-value)** Let $T_j$ be the [statistic](sufficiency.llms.md#def-statistic) of [null hypothesis](inference.llms.md#def-null-hypothesis) $j$, and let $T_{i,b}$ be the statistic of null hypothesis $i$ after random relabeling $b$ of the [samples](exploratory-descriptive.llms.md#def-sample), as in [Definition 5](#def-permutation-false-positives). The **pooled permutation p-value** of null hypothesis $j$ is the [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) of all $B m$ relabeled statistics that are at least $T_j$:
>
> $$p_j \stackrel{\text{def}}{=}\frac{1}{B m} \sum_{b=1}^{B} \sum_{i=1}^{m} \mathbb{1}_{T_{i,b} \ge T_j}. \tag{6}$$

> **NOTE:**
>
> **Example 11 (Pooled p-values of the Khan genes)** The [pooled p-value](#def-pooled-permutation-p-value) of a gene counts the relabeled [statistics](sufficiency.llms.md#def-statistic) of all 2308 genes. Its [Monte Carlo permutation p-value](#def-monte-carlo-p-value) uses those of that gene alone. [Figure 4](#fig-pooled-permutation-p-value) compares the two for every gene.
>
> Show code
>
> ``` downlit
> n_relabeled <- length(shuffled_sorted)
> # left.open = TRUE counts only values below t_all: ties stay in ">="
> n_smaller <- findInterval(t_all, shuffled_sorted, left.open = TRUE)
> p_pooled <- 1 - n_smaller / n_relabeled
> p_pooled_drawn <- pmax(p_pooled, 1 / n_relabeled)
> own_label <- "p-value from the gene's own relabelings"
> pooled_label <- "Pooled p-value"
> tibble::tibble(
>   own = p_perm_all,
>   pooled = p_pooled_drawn
> ) |>
>   ggplot() +
>   aes(
>     x = own,
>     y = pooled
>   ) +
>   geom_abline(
>     color = "firebrick",
>     linewidth = 1
>   ) +
>   geom_point(alpha = 0.3) +
>   scale_x_log10() +
>   scale_y_log10() +
>   labs(
>     x = own_label,
>     y = pooled_label
>   )
> ```
>
> > **NOTE:**
> >
> > [![Scatter plot of 2308 genes on log scales, with the p-value from each gene's own relabelings on the horizontal axis and the pooled p-value on the vertical axis. The points follow the diagonal line. At the left edge, where the gene's own p-value is 1 in 1001, a column of points extends far below the line.](permutation-tests_files/figure-html/fig-pooled-permutation-p-value-1.png)](permutation-tests_files/figure-html/fig-pooled-permutation-p-value-1.png "Figure 4: Pooled permutation p-value of each Khan gene against its own Monte Carlo permutation p-value, on log scales. The line is where the two are equal. A pooled p-value of 0 is drawn at the smallest positive value it can take.")
> >
> > Figure 4: Pooled permutation p-value of each Khan gene against its own Monte Carlo permutation p-value, on log scales. The line is where the two are equal. A pooled p-value of 0 is drawn at the smallest positive value it can take.
>
> Some genes have the smallest [p-value](inference.llms.md#def-p-value) that 1000 relabelings can give a gene on its own, $1 / 1001$. Many of their pooled p-values are smaller still, because a pooled p-value rests on $B m$ relabeled statistics rather than $B$.

> **NOTE:**
>
> **Exercise 4 (The BH procedure on pooled p-values)** Let $\hat{\text{FDR}}(c)$ be the [permutation estimate of the false discovery rate](#def-permutation-fdr) at a threshold $c$, and let $q$ be a [level](inference.llms.md#def-significance-level).
>
> Find the [null hypotheses](inference.llms.md#def-null-hypothesis) that the [BH procedure](multiple-testing.llms.md#def-bh) at level $q$ rejects from the [pooled permutation p-values](#def-pooled-permutation-p-value), in terms of $\hat{\text{FDR}}$.

> **NOTE:**
>
> *Solution 4*. Let $T_{(k)}$ be the $k$th largest of the $m$ [statistics](sufficiency.llms.md#def-statistic), and let $p_{(k)}$ be the $k$th smallest [pooled p-value](#def-pooled-permutation-p-value). A larger statistic has a [p-value](inference.llms.md#def-p-value) that is no larger, so $p_{(k)}$ is the p-value of $T_{(k)}$:
>
> $$p_{(k)} = \frac{\hat{V}(T_{(k)})}{m}. \tag{7}$$
>
> In the [BH procedure](multiple-testing.llms.md#def-bh), position $k$ passes if
>
> $$p_{(k)} \le \frac{k q}{m}. \tag{8}$$
>
> With [Equation 7](#eq-pooled-p-value-count), position $k$ passes if
>
> $$\hat{V}(T_{(k)}) \le k q. \tag{9}$$
>
> Let $c$ be an observed statistic, and let $R(c)$ be the number of statistics that are at least $c$. The last position that holds the value $c$ is $R(c)$, and it passes if
>
> $$\hat{\text{FDR}}(c) \le q. \tag{10}$$
>
> If any position with the value $c$ passes, then position $R(c)$ passes too: in [Equation 9](#eq-pooled-bh-condition), it has the same left side and a right side that is no smaller. So the [largest position that passes](multiple-testing.llms.md#def-bh-cutoff) is $R(c)$ for the smallest observed $c$ that satisfies [Equation 10](#eq-pooled-bh-fdr). The [null hypotheses](inference.llms.md#def-null-hypothesis) up to that position are those whose statistic is at least $c$.

> **NOTE:**
>
> **Theorem 4 (BH on pooled p-values uses the smallest threshold with a low estimated FDR)** Let $T_1, \ldots, T_m$ be the [statistics](sufficiency.llms.md#def-statistic) of $m$ [null hypotheses](inference.llms.md#def-null-hypothesis), and let $\hat{\text{FDR}}(c)$ be the [permutation estimate of the false discovery rate](#def-permutation-fdr) at a threshold $c$. Let $c^*$ be the smallest observed statistic whose [estimated](estimation.llms.md#def-estimate) false discovery rate is at most the [level](inference.llms.md#def-significance-level) $q$:
>
> $$c^* \stackrel{\text{def}}{=}\min {{\mathopen{}\left\{T_i : \hat{\text{FDR}}(T_i) \le q\right\}\mathclose{}}}. \tag{11}$$
>
> Then the [BH procedure](multiple-testing.llms.md#def-bh) at level $q$ on the [pooled permutation p-values](#def-pooled-permutation-p-value) uses the threshold $c^*$: it rejects the null hypotheses whose statistic is at least $c^*$, and no others. If no observed statistic has an estimate of at most $q$, then it rejects none.

> **NOTE:**
>
> *Proof*. This result is the solution to [Exercise 4](#exr-permutation-fdr-bh).

> **NOTE:**
>
> **Example 12 (Rejecting Khan genes at an estimated FDR of 0.05)** At the [level](inference.llms.md#def-significance-level) $q = 0.05$ on the Khan genes, the code finds the threshold $c^*$ of [Theorem 4](#thm-permutation-fdr-bh), and then runs the [BH procedure](multiple-testing.llms.md#def-bh) on the [pooled p-values](#def-pooled-permutation-p-value):
>
> Show code
>
> ``` downlit
> passing <- fdr_estimates <= 0.05
> c_star <- min(thresholds[passing])
> bh_adjusted <- p.adjust(p_pooled, method = "BH")
> n_threshold_rule <- sum(t_all >= c_star)
> n_bh_pooled <- sum(bh_adjusted <= 0.05)
> c(
>   threshold_rule = n_threshold_rule,
>   bh_pooled = n_bh_pooled,
>   bh_welch = bh_counts[["welch"]]
> )
> #> threshold_rule      bh_pooled       bh_welch 
> #>            251            251            250
> ```
>
> The threshold is $c^* = 2.96$. The threshold rule and the BH procedure on the pooled p-values both reject 251 genes. BH on the Welch [p-values](inference.llms.md#def-p-value) rejects 250.

> **NOTE:**
>
> *Remark 5* (Pooling assumes that the statistics share a null distribution). A [pooled p-value](#def-pooled-permutation-p-value) judges one gene by the relabeled [statistics](sufficiency.llms.md#def-statistic) of every gene. For a gene with noisy measurements, the gap between two [sample means](exploratory-descriptive.llms.md#def-sample-mean) has a wide null [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution), so pooled p-values of such gaps would be too small for that gene. [Welch’s statistic](basic-statistical-methods.llms.md#def-two-sample-t-test) measures the gap in units of its [standard error](estimation.llms.md#def-SE), so its null distribution does not depend on the units of the gene’s measurements.

> **NOTE:**
>
> *Remark 6* (A pooled p-value can equal 0). [Definition 7](#def-pooled-permutation-p-value) does not add the 1 that [Definition 4](#def-monte-carlo-p-value) adds. So the [pooled p-value](#def-pooled-permutation-p-value) of a gene is 0 if no relabeled [statistic](sufficiency.llms.md#def-statistic) reaches the gene’s own. [Remark 3](#rem-plus-one) shows why such a [p-value](inference.llms.md#def-p-value), used on its own, is not a [valid p-value](multiple-testing.llms.md#def-valid-p-value). The 1 is left out here because [Theorem 4](#thm-permutation-fdr-bh) needs $\hat{V}(T_j) = m p_j$ exactly. Adding it would change little: with $B m$ relabeled statistics, each pooled p-value would grow by at most $1 / (B m + 1)$.

# 6 Further reading

- Good [\[3\]](#ref-good2005permutation) gives a book-length treatment of permutation tests.
- Phipson and Smyth [\[9\]](#ref-phipson2010permutation) explain why [Monte Carlo permutation p-values](#def-monte-carlo-p-value) need the added 1.
- Chapter 12 of the [*Computational and Inferential Thinking*](https://www.inferentialthinking.com/) textbook for UC Berkeley’s Data 8 introduces permutation tests through plain-language A/B testing examples.
- Section 24.2 of Lange’s textbook [\[10\]](#ref-lange2010numerical) covers permutation tests, with an emphasis on computation.
- Chapter 13 of James et al. [\[2\]](#ref-james2021islr2e) applies permutation and other resampling methods to multiple testing.
- [Lecture 5](https://artowen.su.domains/courses/305a-2627/lec05_twosample.pdf) of [Art Owen](https://artowen.su.domains/)’s [Stanford STATS 305A notes](https://artowen.su.domains/courses/305a-2627/) shows how a permutation test of equal [means](https://morrison-lab.github.io/pds/expectation.html#def-expectation) can fail when the two groups differ in both [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) and size, and how a studentized version repairs it.

# Definitions on this page

- [Definition 1 (Exchangeable random variables)](#def-exchangeable)
- [Definition 2 (Permutation distribution)](#def-permutation-distribution)
- [Definition 3 (Permutation p-value)](#def-permutation-p-value)
- [Definition 4 (Monte Carlo permutation p-value)](#def-monte-carlo-p-value)
- [Definition 5 (Permutation estimate of the number of false positives)](#def-permutation-false-positives)
- [Definition 6 (Permutation estimate of the false discovery rate)](#def-permutation-fdr)
- [Definition 7 (Pooled permutation p-value)](#def-pooled-permutation-p-value)

# References

\[1\]

Wikipedia contributors, “Resampling (statistics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Resampling_%28statistics%29>

\[2\]

G. James, D. Witten, T. Hastie, and R. Tibshirani, *An introduction to statistical learning: With applications in R*, 2nd ed. Springer, 2021. doi: [10.1007/978-1-0716-1418-1](https://doi.org/10.1007/978-1-0716-1418-1).

\[3\]

P. I. Good, *Permutation, parametric and bootstrap tests of hypotheses*, 3rd ed. New York: Springer, 2005. doi: [10.1007/b138696](https://doi.org/10.1007/b138696).

\[4\]

J. Khan *et al.*, “Classification and diagnostic prediction of cancers using gene expression profiling and artificial neural networks,” *Nature Medicine*, vol. 7, no. 6, pp. 673–679, 2001, doi: [10.1038/89044](https://doi.org/10.1038/89044).

\[5\]

Wikipedia contributors, “Exchangeable random variables — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Exchangeable_random_variables>

\[6\]

Wikipedia contributors, “Permutation test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Permutation_test>

\[7\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[8\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[9\]

B. Phipson and G. K. Smyth, “Permutation p-values should never be zero: Calculating exact p-values when permutations are randomly drawn,” *Statistical Applications in Genetics and Molecular Biology*, vol. 9, no. 1, 2010, doi: [10.2202/1544-6115.1585](https://doi.org/10.2202/1544-6115.1585).

\[10\]

K. Lange, *Numerical analysis for statisticians*, 2nd ed. in Statistics and computing. Springer, 2010. doi: [10.1007/978-1-4419-5945-4](https://doi.org/10.1007/978-1-4419-5945-4).

Back to top
