# Multiple Testing

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 00:49:37 (PST)

A [p-value](inference.llms.md#def-p-value) answers a question about one hypothesis. Many studies ask the question many times: a gene expression study tests every gene for a difference between two tumor types, and a screening study tests every candidate drug. Each test that uses the usual [significance level](inference.llms.md#def-significance-level) has a small chance of flagging a null hypothesis that is true, and those chances add up over thousands of tests [\[1\]](#ref-wikipedia_multiple_comparisons_problem).

This page does three things:

- shows how fast false positives accumulate;
- defines two error rates for a whole family of tests, the family-wise error rate and the false discovery rate;
- presents the standard procedures that control them: the Bonferroni correction, Holm’s step-down procedure [\[2\]](#ref-holm1979simple) and the Benjamini–Hochberg procedure [\[3\]](#ref-benjamini1995controlling), with the adjusted p-values that report their results.

The next page, [permutation tests](permutation-tests.llms.md), shows how to compute a p-value without a distributional model. These notes follow chapter 13 of James et al. [\[4\]](#ref-james2021islr2e).

# 1 The Khan gene expression data

The examples on this page use gene expression data from Khan et al. [\[5\]](#ref-khan2001classification), who measured 2308 genes in tissue samples from children with small round blue cell tumors. The samples fall into four tumor classes, numbered 1 to 4 in the data. This site keeps a copy of the 63 training samples at [`data/khan.csv`](data/khan.csv), taken from the `Khan` data of the R package [`ISLR2`](https://cran.r-project.org/package=ISLR2) [\[4\]](#ref-james2021islr2e): the column `tumor_class` holds the class, and the columns `gene_1` to `gene_2308` hold the expression values. The examples compare classes 2 and 4.

``` downlit
khan <- read.csv("data/khan.csv")
khan_pair <- khan[khan$tumor_class %in% c(2, 4), ]
table(tumor_class = khan_pair$tumor_class)
#> tumor_class
#>  2  4 
#> 23 20
```

# 2 The multiplicity problem

## 2.1 The chance of a false positive

> **NOTE:**
>
> **Exercise 1 (Probability that no test rejects)** Let $A_1, \ldots, A_m$ be independent events, where $A_j$ is the event that the $j$th of $m$ tests rejects its true null hypothesis, and each has probability $\Pr(A_j) = \alpha$ (see [significance level](inference.llms.md#def-significance-level)). Find the probability that none of the tests rejects.

> **NOTE:**
>
> *Solution 1*. No test rejects exactly when every event $A_j$ fails to occur. Write $A_j^c$ for the complement of $A_j$.
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(\text{no test rejects}\right)\mathclose{}}
> &= {\Pr\mathopen{}\left(A_1^c \cap A_2^c \cap \cdots \cap A_m^c\right)\mathclose{}}
> && \text{(no test rejects means every $A_j$ fails)}\\
> &= \Pr(A_1^c) \Pr(A_2^c) \cdots \Pr(A_m^c)
> && \text{(the events are independent, so their complements are)}\\
> &= \mathopen{}\left(1 - \Pr(A_1)\right)\mathclose{} \mathopen{}\left(1 - \Pr(A_2)\right)\mathclose{} \cdots \mathopen{}\left(1 - \Pr(A_m)\right)\mathclose{}
> && \text{(complement rule, applied to each factor)}\\
> &= \mathopen{}\left(1 - \alpha\right)\mathclose{} \mathopen{}\left(1 - \alpha\right)\mathclose{} \cdots \mathopen{}\left(1 - \alpha\right)\mathclose{}
> && \text{(each $\Pr(A_j) = \alpha$)}\\
> &= \mathopen{}\left(1 - \alpha\right)\mathclose{}^m
> && \text{(a product of $m$ equal factors)}
> \end{aligned}$$

> **NOTE:**
>
> **Lemma 1 (Probability that no test rejects)** Let $A_1, \ldots, A_m$ be independent events, where $A_j$ is the event that the $j$th of $m$ tests rejects its true null hypothesis, and each has probability $\Pr(A_j) = \alpha$ (see [significance level](inference.llms.md#def-significance-level)). Then the probability that none of the tests rejects is
>
> $${\Pr\mathopen{}\left(\text{no test rejects}\right)\mathclose{}} = \mathopen{}\left(1 - \alpha\right)\mathclose{}^m.$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 1](#exr-no-rejection-prob), worked in [Solution 1](#sol-no-rejection-prob).

> **NOTE:**
>
> **Theorem 1 (Probability of at least one false positive)** Let $A_1, \ldots, A_m$ be independent events, where $A_j$ is the event that the $j$th of $m$ tests rejects its true null hypothesis, and each has probability $\alpha$. Then the probability that at least one test rejects is
>
> $${\Pr\mathopen{}\left(A_1 \cup A_2 \cup \cdots \cup A_m\right)\mathclose{}} = 1 - \mathopen{}\left(1 - \alpha\right)\mathclose{}^m.$$

> **NOTE:**
>
> *Proof*. The last line below is [Lemma 1](#lem-no-rejection-prob).
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(A_1 \cup \cdots \cup A_m\right)\mathclose{}}
> &= 1 - {\Pr\mathopen{}\left(\mathopen{}\left(A_1 \cup \cdots \cup A_m\right)\mathclose{}^c\right)\mathclose{}}
> && \text{(complement rule)}\\
> &= 1 - {\Pr\mathopen{}\left(A_1^c \cap \cdots \cap A_m^c\right)\mathclose{}}
> && \text{(De Morgan's law)}\\
> &= 1 - \mathopen{}\left(1 - \alpha\right)\mathclose{}^m
> && \text{(probability that no test rejects)}
> \end{aligned}$$

> **NOTE:**
>
> **Example 1 (False positives accumulate with the number of tests)** With $\alpha= 0.05$, [Theorem 1](#thm-false-positive-prob) gives the chance of at least one false positive among $m$ independent tests of true null hypotheses:
>
> ``` downlit
> alpha <- 0.05
> m_values <- c(1, 5, 14, 20, 100, 2308)
> data.frame(
>   m = m_values,
>   prob_at_least_one = 1 - (1 - alpha)^m_values
> ) |>
>   knitr::kable(
>     digits = 4,
>     col.names = c("Tests m", "Pr(at least one false positive)")
>   )
> ```
>
> | Tests m | Pr(at least one false positive) |
> |--------:|--------------------------------:|
> |       1 |                          0.0500 |
> |       5 |                          0.2262 |
> |      14 |                          0.5123 |
> |      20 |                          0.6415 |
> |     100 |                          0.9941 |
> |    2308 |                          1.0000 |
>
> The chance first passes one half at 14 tests. With 2308 tests, the number of genes in the Khan data, the chance of no false positive at all is 3.9e-52, so a false positive is a near certainty.

## 2.2 Testing every gene

> **NOTE:**
>
> **Example 2 (Testing every gene in the Khan data)** For each of the 2308 genes, [Welch’s two-sample t-test](basic-statistical-methods.llms.md#def-two-sample-t-test) compares mean expression between tumor classes 2 and 4:
>
> ``` downlit
> gene_names <- setdiff(names(khan_pair), "tumor_class")
> khan_p <- vapply(
>   khan_pair[gene_names],
>   function(x) t.test(x ~ khan_pair$tumor_class)$p.value,
>   numeric(1)
> )
> m <- length(khan_p)
> c(
>   tests = m,
>   p_at_most_0.05 = sum(khan_p <= 0.05),
>   expected_if_all_null = 0.05 * m
> )
> #>                tests       p_at_most_0.05 expected_if_all_null 
> #>               2308.0                528.0                115.4
> ```
>
> 528 of the 2308 genes have a p-value of at most 0.05. If every null hypothesis were true, the p-values would be uniform on $[0, 1]$ and about 115.4 genes would fall below 0.05 by chance alone. [Figure 1](#fig-khan-p-hist) shows the p-values: the spike at the left is the signal, and the roughly flat remainder looks like p-values from true null hypotheses. The data alone do not say which of the 528 genes are the false positives.
>
> Show code
>
> ``` downlit
> ggplot(data.frame(p = khan_p), aes(x = p)) +
>   geom_histogram(
>     binwidth = 0.05, boundary = 0, fill = "grey60", color = "white"
>   ) +
>   labs(x = "p-value", y = "Number of genes")
> ```
>
> > **NOTE:**
> >
> > [![Histogram of 2308 p-values in bins of width 0.05. The first bin, from 0 to 0.05, is far taller than every other bin. The other bins are much lower: they decline from the second bin and level off toward a p-value of 1.](multiple-testing_files/figure-html/fig-khan-p-hist-1.png)](multiple-testing_files/figure-html/fig-khan-p-hist-1.png "Figure 1: Histogram of the 2308 Welch t-test p-values comparing tumor classes 2 and 4 in the Khan data.")
> >
> > Figure 1: Histogram of the 2308 Welch t-test p-values comparing tumor classes 2 and 4 in the Khan data.

# 3 Error rates for a family of tests

## 3.1 Counting errors

> **NOTE:**
>
> **Definition 1 (Outcome counts of a family of tests)** Suppose a procedure tests $m$ null hypotheses, $m_0$ of which are true. Count the outcomes as in [Table 1](#tbl-rejection-counts): $V$ true null hypotheses rejected (false positives), $S$ false null hypotheses rejected (true positives), $U$ true null hypotheses not rejected, and $T$ false null hypotheses not rejected. The total number of **rejections** is
>
> $$R \stackrel{\text{def}}{=}V + S.$$
>
> > **NOTE:**
> >
> > |                       | Not rejected | Rejected |   Total   |
> > |:----------------------|:------------:|:--------:|:---------:|
> > | Null hypothesis true  |     $U$      |   $V$    |   $m_0$   |
> > | Null hypothesis false |     $T$      |   $S$    | $m - m_0$ |
> > | Total                 |   $m - R$    |   $R$    |    $m$    |
> >
> > Table 1: Outcomes of $m$ tests, of which $m_0$ have a true null hypothesis.

> **NOTE:**
>
> **Example 3 (Outcome counts in a simulated family of 1000 tests)** With real data the truth is unknown, so $V$ and $S$ cannot be counted. A simulation knows the truth. Simulate $m = 1000$ z-tests, of which $m_0 = 900$ have a true null hypothesis (a standard Gaussian statistic $Z_j$) and 100 have a false one (a Gaussian statistic with mean 3 and variance 1). Each p-value is $2 \Phi(-\mathopen{}\left|z_j\right|\mathclose{})$. Rejecting every null hypothesis with $p_j \le 0.05$ gives the counts of [Definition 1](#def-rejection-counts):
>
> ``` downlit
> simulate_tests <- function(m = 1000, m0 = 900, shift = 3) {
>   is_null <- rep(c(TRUE, FALSE), c(m0, m - m0))
>   z <- rnorm(m, mean = ifelse(is_null, 0, shift))
>   list(p = 2 * pnorm(-abs(z)), is_null = is_null)
> }
> count_outcomes <- function(reject, is_null) {
>   c(
>     U = sum(!reject & is_null), V = sum(reject & is_null),
>     T = sum(!reject & !is_null), S = sum(reject & !is_null)
>   )
> }
>
> set.seed(571)
> sim <- simulate_tests()
> counts <- count_outcomes(sim$p <= 0.05, sim$is_null)
> matrix(
>   counts[c("U", "V", "T", "S")],
>   nrow = 2, byrow = TRUE,
>   dimnames = list(
>     c("Null true", "Null false"),
>     c("Not rejected", "Rejected")
>   )
> ) |>
>   as.table() |>
>   addmargins()
> #>            Not rejected Rejected  Sum
> #> Null true           852       48  900
> #> Null false           11       89  100
> #> Sum                 863      137 1000
> ```
>
> The procedure made $R =$ 137 rejections, of which $V =$ 48 were false positives.

> **NOTE:**
>
> *Remark 1* (Only the number of rejections is observed). $V$, $S$, $U$, $T$ and $R$ are random, because they depend on the data. In practice only $m$ and $R$ are observed; $m_0$ and the split of $R$ into $V$ and $S$ are not. Error rates are therefore defined as properties of a procedure over repeated data sets, not of the particular list of rejections that one data set produces.

## 3.2 The family-wise error rate

> **NOTE:**
>
> **Definition 2 (Family-wise error rate)** For a family of tests with $V$ false positives ([Definition 1](#def-rejection-counts)), the **family-wise error rate** (FWER) is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of at least one false positive:
>
> $$\text{FWER} \stackrel{\text{def}}{=}{\Pr\mathopen{}\left(V \ge 1\right)\mathclose{}}.$$
>
> Source: Wikipedia contributors [\[6\]](#ref-wikipedia_family_wise_error_rate).

> **NOTE:**
>
> **Definition 3 (Controlling the family-wise error rate)** A procedure **controls the FWER at level** $\alpha$ if $\text{FWER} \le \alpha$ for every possible set of true null hypotheses.

> **NOTE:**
>
> **Example 4 (FWER of unadjusted testing in the simulated family)** Repeat the simulation of [Example 3](#exm-rejection-counts) 2000 times, rejecting every null hypothesis with $p_j \le 0.05$ each time, and record the fraction of repetitions with at least one false positive:
>
> ``` downlit
> run_simulation <- function(reject_fn, reps = 2000) {
>   replicate(reps, {
>     # nolint next: object_usage_linter.
>     sim <- simulate_tests()
>     # nolint next: object_usage_linter.
>     count_outcomes(reject_fn(sim$p), sim$is_null)
>   })
> }
>
> set.seed(572)
> sim_counts <- list()
> sim_counts$unadjusted <- run_simulation(function(p) p <= 0.05)
> fwer_unadjusted <- mean(sim_counts$unadjusted["V", ] >= 1)
> fwer_unadjusted
> #> [1] 1
> ```
>
> The estimated FWER is 1: with 900 true null hypotheses, almost every repetition produces a false positive, as [Theorem 1](#thm-false-positive-prob) predicts for tests that are independent.

## 3.3 The false discovery rate

> **NOTE:**
>
> **Definition 4 (False discovery proportion)** For a family of tests with $V$ false positives among $R$ rejections ([Definition 1](#def-rejection-counts)), the **false discovery proportion** (FDP) is the fraction of rejections that are false positives, counted as 0 when there are no rejections:
>
> $$\text{FDP} \stackrel{\text{def}}{=}\frac{V}{\max(R, 1)}.$$

> **NOTE:**
>
> **Definition 5 (False discovery rate)** The **false discovery rate** (FDR) is the expected value of the [false discovery proportion](#def-fdp):
>
> $$\text{FDR} \stackrel{\text{def}}{=}{\mathbb{E}\mathopen{}\left[\text{FDP}\right]\mathclose{}}.$$
>
> Source: Wikipedia contributors [\[7\]](#ref-wikipedia_false_discovery_rate).

> **NOTE:**
>
> *Remark 2* (Source: False discovery rate). The false discovery rate was introduced by Benjamini and Hochberg [\[3\]](#ref-benjamini1995controlling); the notation $V$, $S$, $U$, $T$ and $R$ follows James et al. [\[4, Ch. 13\]](#ref-james2021islr2e).

> **NOTE:**
>
> **Definition 6 (Controlling the false discovery rate)** A procedure **controls the FDR at level** $q$ if $\text{FDR} \le q$ for every possible set of true null hypotheses.

> **NOTE:**
>
> **Example 5 (FDR of unadjusted testing in the simulated family)** In the 2000 repetitions of [Example 4](#exm-fwer), average the false discovery proportion of each repetition to estimate the FDR. The *power* of a procedure is the expected fraction of the 100 false null hypotheses it rejects, ${\mathbb{E}\mathopen{}\left[S\right]\mathclose{}} / m_1$:
>
> ``` downlit
> summarize_counts <- function(counts, m1 = 100) {
>   rejections <- colSums(counts[c("V", "S"), ])
>   c(
>     FWER = mean(counts["V", ] >= 1),
>     FDR = mean(counts["V", ] / pmax(rejections, 1)),
>     power = mean(counts["S", ]) / m1
>   )
> }
> summarize_counts(sim_counts$unadjusted)
> #>     FWER      FDR    power 
> #> 1.000000 0.344950 0.850725
> ```
>
> About 34% of the rejections are false positives on average, even though each individual test has only a 5% false positive rate. A 5% rate on 900 true null hypotheses gives about 45 false positives, which is large next to the average of 85 true positives.

> **NOTE:**
>
> *Remark 3* (The FDR is never larger than the FWER). If $V \ge 1$ then $V / \max(R, 1) \le 1$ because $V \le R$, and if $V = 0$ then $V / \max(R, 1) = 0$. So $\text{FDP} \le \mathbb{1}_{V \ge 1}$, and taking expectations gives $\text{FDR} \le \text{FWER}$. A procedure that controls the FWER at level $\alpha$ therefore controls the FDR at level $\alpha$ too, but the FDR can be controlled with many more rejections, which is why it suits exploratory screens such as the Khan genes, where a few false positives are an acceptable price for more discoveries.

## 3.4 Valid p-values

> **NOTE:**
>
> **Definition 7 (Valid p-value)** A [p-value](inference.llms.md#def-p-value) $p$ for a null hypothesis $H_0$ is **valid** if, when $H_0$ is true, it is stochastically no smaller than a uniform random variable:
>
> $$\Pr_{H_0}(p \le u) \le u \quad \text{for every } u \in [0, 1].$$

> **NOTE:**
>
> *Remark 4* (Uniform p-values). If the inequality in the definition of a valid p-value is an equality, $p$ is uniform on $[0, 1]$ under $H_0$.

> **NOTE:**
>
> **Example 6 (The two-sided z-test p-value is valid)** For a standard Gaussian statistic $Z$, the p-value $p = 2 \Phi(-\mathopen{}\left|Z\right|\mathclose{})$ is the probability that a standard Gaussian variable is at least as extreme as $Z$. Because $Z$ has a continuous distribution, this p-value is uniform on $[0, 1]$, so $\Pr(p \le u) = u$ exactly. Simulating $10^5$ true null hypotheses checks this:
>
> ``` downlit
> set.seed(573)
> p_null <- 2 * pnorm(-abs(rnorm(1e5)))
> u <- c(0.01, 0.05, 0.1, 0.5)
> data.frame(u = u, fraction_at_most_u = sapply(u, function(x) mean(p_null <= x)))
> ```
>
> Each fraction is close to its $u$.

> **NOTE:**
>
> *Remark 5* (Discrete statistics give conservative p-values). When the test statistic is discrete, as in [Fisher’s exact test](categorical-tests.llms.md#def-fishers-exact), a p-value can satisfy $\Pr_{H_0}(p \le u) < u$ for some $u$. It is still valid, but conservative: it rejects a true null hypothesis less often than its nominal level.

# 4 Controlling the family-wise error rate

## 4.1 The Bonferroni correction

> **NOTE:**
>
> **Definition 8 (Bonferroni correction)** Given $m$ null hypotheses $H_1, \ldots, H_m$ with p-values $p_1, \ldots, p_m$ and a level $\alpha$, the **Bonferroni correction** rejects $H_j$ when its p-value is at most $\alpha/ m$:
>
> $$\text{reject } H_j \iff p_j \le \frac{\alpha}{m}.$$
>
> Source: James et al. [\[4, Ch. 13\]](#ref-james2021islr2e); Wikipedia contributors [\[8\]](#ref-wikipedia_bonferroni_correction).

> **NOTE:**
>
> **Example 7 (Bonferroni correction for the Khan genes)** R functions for this page’s procedures take the vector of p-values and a level, and return a logical vector. For the Bonferroni correction with $\alpha= 0.05$:
>
> ``` downlit
> bonferroni_reject <- function(p, alpha) p <= alpha / length(p)
>
> alpha <- 0.05
> c(
>   threshold = alpha / m,
>   rejections = sum(bonferroni_reject(khan_p, alpha))
> )
> #>   threshold  rejections 
> #> 2.16638e-05 6.20000e+01
> ```
>
> With $m =$ 2308 tests the threshold is 2.17e-05, and the correction rejects 62 genes out of the 528 with an unadjusted p-value of at most 0.05. The same functions applied to the first ten genes of the data set show the arithmetic: with $m = 10$ the threshold is $0.05 / 10 = 0.005$.
>
> Show code
>
> ``` downlit
> fmt_p <- function(p) vapply(p, format, character(1), digits = 3)
> ten_genes <- khan_p[1:10]
> data.frame(
>   gene = names(ten_genes),
>   p_value = ten_genes,
>   threshold = alpha / length(ten_genes),
>   reject = bonferroni_reject(ten_genes, alpha),
>   row.names = NULL
> ) |>
>   dplyr::arrange(p_value) |>
>   dplyr::mutate(p_value = fmt_p(p_value)) |>
>   knitr::kable()
> ```
>
> | gene    | p_value  | threshold | reject |
> |:--------|:---------|----------:|:-------|
> | gene_2  | 3.78e-06 |     0.005 | TRUE   |
> | gene_3  | 0.000642 |     0.005 | TRUE   |
> | gene_7  | 0.078    |     0.005 | FALSE  |
> | gene_9  | 0.197    |     0.005 | FALSE  |
> | gene_10 | 0.28     |     0.005 | FALSE  |
> | gene_5  | 0.353    |     0.005 | FALSE  |
> | gene_4  | 0.711    |     0.005 | FALSE  |
> | gene_6  | 0.72     |     0.005 | FALSE  |
> | gene_8  | 0.773    |     0.005 | FALSE  |
> | gene_1  | 0.944    |     0.005 | FALSE  |

> **NOTE:**
>
> **Exercise 2 (Indicator of a union)** For events $A_1, \ldots, A_k$, let $\mathbb{1}_{A}$ be the indicator of the event $A$: it equals 1 if $A$ occurs and 0 if it does not. Show that, for every outcome,
>
> $$\mathbb{1}_{A_1 \cup \cdots \cup A_k} \le \mathbb{1}_{A_1} + \cdots + \mathbb{1}_{A_k}.$$

> **NOTE:**
>
> *Solution 2*. Take an outcome and consider two cases.
>
> - If none of $A_1, \ldots, A_k$ occurs, then the union does not occur, so the left side is $0$ and the right side is $0 + \cdots + 0 = 0$. The inequality holds with equality.
> - If at least one $A_j$ occurs, then the union occurs, so the left side is $1$. The right side is a sum of $k$ terms, each $0$ or $1$, and at least one of them is $1$, so the right side is at least $1$. The inequality holds.

> **NOTE:**
>
> **Lemma 2 (The indicator of a union is at most the sum of the indicators)** For events $A_1, \ldots, A_k$, let $\mathbb{1}_{A}$ be the indicator of the event $A$: it equals 1 if $A$ occurs and 0 if it does not. Then, for every outcome,
>
> $$\mathbb{1}_{A_1 \cup \cdots \cup A_k} \le \mathbb{1}_{A_1} + \cdots + \mathbb{1}_{A_k}.$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 2](#exr-union-bound), worked in [Solution 2](#sol-union-bound).

> **NOTE:**
>
> **Theorem 2 (Union bound)** For any events $A_1, \ldots, A_k$, the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of their union is at most the sum of their probabilities:
>
> $${\Pr\mathopen{}\left(A_1 \cup \cdots \cup A_k\right)\mathclose{}} \le \Pr(A_1) + \cdots + \Pr(A_k).$$
>
> Source: Wikipedia contributors [\[9\]](#ref-wikipedia_booles_inequality).

> **NOTE:**
>
> *Proof*. The inequality in the second line is [Lemma 2](#lem-indicator-union).
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(A_1 \cup \cdots \cup A_k\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[\mathbb{1}_{A_1 \cup \cdots \cup A_k}\right]\mathclose{}}
> && \text{(the expected value of an indicator is the probability of its event)}\\
> &\le {\mathbb{E}\mathopen{}\left[\mathbb{1}_{A_1} + \cdots + \mathbb{1}_{A_k}\right]\mathclose{}}
> && \text{(indicator inequality, and expectation preserves inequalities)}\\
> &= {\mathbb{E}\mathopen{}\left[\mathbb{1}_{A_1}\right]\mathclose{}} + \cdots + {\mathbb{E}\mathopen{}\left[\mathbb{1}_{A_k}\right]\mathclose{}}
> && \text{(expectation of a sum is the sum of expectations)}\\
> &= \Pr(A_1) + \cdots + \Pr(A_k)
> && \text{(the expected value of an indicator is the probability of its event)}
> \end{aligned}$$

> **NOTE:**
>
> **Example 8 (The union bound for tests of true null hypotheses)** Let $A_j$ be the event that the $j$th of $m$ tests of true null hypotheses, each at level $\alpha= 0.05$, rejects. The union bound gives ${\Pr\mathopen{}\left(A_1 \cup \cdots \cup A_m\right)\mathclose{}} \le m \times 0.05$, which for $m = 10$ is 0.5. The exact probability for independent tests is $1 - 0.95^{10} =$ 0.401 ([Theorem 1](#thm-false-positive-prob)), so the bound is not tight, but it needs no independence. For large $m$ the bound exceeds 1 and says nothing.

> **NOTE:**
>
> **Exercise 3 (Probability of a false positive under the Bonferroni correction)** Let $m$ null hypotheses have valid p-values ([Definition 7](#def-valid-p-value)), let $\mathcal{I}_0$ be the set of $m_0$ indices of the true null hypotheses, and let $V$ be the number of true null hypotheses that the [Bonferroni correction](#def-bonferroni) at level $\alpha$ rejects. Show that ${\Pr\mathopen{}\left(V \ge 1\right)\mathclose{}} \le m_0 \alpha/ m$.

> **NOTE:**
>
> *Solution 3*. The steps use the Bonferroni rule ([Definition 8](#def-bonferroni)), the union bound ([Theorem 2](#thm-union-bound)) and the validity of each p-value ([Definition 7](#def-valid-p-value)).
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(V \ge 1\right)\mathclose{}}
> &= {\Pr\mathopen{}\left(\bigcup_{j \in \mathcal{I}_0} {\mathopen{}\left\{H_j \text{ is rejected}\right\}\mathclose{}}\right)\mathclose{}}
> && \text{($V \ge 1$ means some true null hypothesis is rejected)}\\
> &= {\Pr\mathopen{}\left(\bigcup_{j \in \mathcal{I}_0} {\mathopen{}\left\{p_j \le \alpha/ m\right\}\mathclose{}}\right)\mathclose{}}
> && \text{(the Bonferroni rule)}\\
> &\le \sum_{j \in \mathcal{I}_0} {\Pr\mathopen{}\left(p_j \le \alpha/ m\right)\mathclose{}}
> && \text{(union bound)}\\
> &\le \sum_{j \in \mathcal{I}_0} \frac{\alpha}{m}
> && \text{(each $p_j$ is valid, with $u = \alpha/ m$)}\\
> &= m_0 \cdot \frac{\alpha}{m}
> && \text{(a sum of $m_0$ equal terms)}
> \end{aligned}$$

> **NOTE:**
>
> **Lemma 3 (Probability of a false positive under the Bonferroni correction)** Let $m$ null hypotheses have valid p-values ([Definition 7](#def-valid-p-value)), let $\mathcal{I}_0$ be the set of $m_0$ indices of the true null hypotheses, and let $V$ be the number of true null hypotheses that the [Bonferroni correction](#def-bonferroni) at level $\alpha$ rejects. Then the probability that at least one true null hypothesis is rejected is at most $m_0 \alpha/ m$:
>
> $${\Pr\mathopen{}\left(V \ge 1\right)\mathclose{}} \le \frac{m_0 \alpha}{m}.$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 3](#exr-bonferroni-fwer), worked in [Solution 3](#sol-bonferroni-fwer). It uses the union bound ([Theorem 2](#thm-union-bound)).

> **NOTE:**
>
> **Theorem 3 (The Bonferroni correction controls the FWER)** If all p-values of true null hypotheses are valid ([Definition 7](#def-valid-p-value)), the [Bonferroni correction](#def-bonferroni) at level $\alpha$ satisfies
>
> $$\text{FWER} \le \frac{m_0}{m} \alpha\le \alpha,$$
>
> whatever the dependence between the p-values.

> **NOTE:**
>
> *Proof*. The first line below is [Definition 2](#def-fwer), and the second is [Lemma 3](#lem-bonferroni-false-positive-prob).
>
> $$\begin{aligned}
> \text{FWER}
> &= {\Pr\mathopen{}\left(V \ge 1\right)\mathclose{}}
> && \text{(definition of the FWER)}\\
> &\le \frac{m_0}{m} \alpha
> && \text{(bound from the exercise)}\\
> &\le \alpha
> && \text{($m_0 \le m$, so $m_0 / m \le 1$)}
> \end{aligned}$$
>
> The proof uses only the union bound and the validity of each p-value, so it needs no assumption about how the p-values depend on each other.

> **NOTE:**
>
> **Example 9 (FWER of the Bonferroni correction in the simulated family)** In the simulated family of [Example 3](#exm-rejection-counts), $m_0 / m = 0.9$, so [Theorem 3](#thm-bonferroni-fwer) bounds the FWER by $0.9 \times 0.05 =$ 0.045. Repeating the simulation 2000 times with the Bonferroni correction:
>
> ``` downlit
> set.seed(574)
> sim_counts$bonferroni <- run_simulation(function(p) bonferroni_reject(p, 0.05))
> summarize_counts(sim_counts$bonferroni)
> #>       FWER        FDR      power 
> #> 0.04300000 0.00307787 0.14551000
> ```
>
> The estimated FWER, 0.043, is below the bound, up to simulation error. The Bonferroni correction loses power in exchange: it finds 15% of the 100 false null hypotheses, against 85% for unadjusted testing.

## 4.2 Holm’s step-down procedure

> **NOTE:**
>
> **Definition 9 (Holm cutoff rank)** Given $m$ null hypotheses with p-values and a level $\alpha$, order the p-values from smallest to largest, $p_{(1)} \le p_{(2)} \le \cdots \le p_{(m)}$, and let $H_{(k)}$ be the null hypothesis with p-value $p_{(k)}$. The **Holm cutoff rank** $k^*$ is the first rank at which the p-value exceeds its threshold $\alpha/ (m - k + 1)$, with $k^* \stackrel{\text{def}}{=}m + 1$ if there is no such rank:
>
> $$k^* \stackrel{\text{def}}{=}\min {\mathopen{}\left\{k : p_{(k)} > \frac{\alpha}{m - k + 1}\right\}\mathclose{}}.$$
>
> Source: Holm [\[2\]](#ref-holm1979simple).

> **NOTE:**
>
> **Definition 10 (Holm’s step-down procedure)** Given the cutoff rank $k^*$ of [Definition 9](#def-holm-cutoff), **Holm’s procedure** rejects $H_{(1)}, \ldots, H_{(k^* - 1)}$ and no others.
>
> Source: Holm [\[2\]](#ref-holm1979simple); Wikipedia contributors [\[10\]](#ref-wikipedia_holm_bonferroni_method).

> **NOTE:**
>
> **Example 10 (Holm’s procedure for the Khan genes)** A step-down procedure starts at the smallest p-value and stops at the first one that exceeds its threshold:
>
> ``` downlit
> holm_reject <- function(p, alpha) {
>   m <- length(p)
>   ord <- order(p)
>   below <- p[ord] <= alpha / (m - seq_len(m) + 1)
>   n_reject <- if (all(below)) m else which.min(below) - 1
>   reject <- rep(FALSE, m)
>   reject[ord[seq_len(n_reject)]] <- TRUE
>   reject
> }
> ```
>
> For the first ten genes at $\alpha= 0.05$, the thresholds $0.05 / (10 - k + 1)$ rise from $0.005$ for the smallest p-value to $0.05$ for the largest:
>
> Show code
>
> ``` downlit
> holm_ten <- data.frame(
>   gene = names(ten_genes),
>   p_value = ten_genes,
>   row.names = NULL
> ) |>
>   dplyr::arrange(p_value) |>
>   dplyr::mutate(
>     rank = dplyr::row_number(),
>     threshold = alpha / (length(ten_genes) - rank + 1),
>     exceeds = p_value > threshold
>   )
> holm_ten |>
>   dplyr::mutate(p_value = fmt_p(p_value)) |>
>   knitr::kable()
> ```
>
> | gene    | p_value  | rank | threshold | exceeds |
> |:--------|:---------|-----:|----------:|:--------|
> | gene_2  | 3.78e-06 |    1 |  0.005000 | FALSE   |
> | gene_3  | 0.000642 |    2 |  0.005556 | FALSE   |
> | gene_7  | 0.078    |    3 |  0.006250 | TRUE    |
> | gene_9  | 0.197    |    4 |  0.007143 | TRUE    |
> | gene_10 | 0.28     |    5 |  0.008333 | TRUE    |
> | gene_5  | 0.353    |    6 |  0.010000 | TRUE    |
> | gene_4  | 0.711    |    7 |  0.012500 | TRUE    |
> | gene_6  | 0.72     |    8 |  0.016667 | TRUE    |
> | gene_8  | 0.773    |    9 |  0.025000 | TRUE    |
> | gene_1  | 0.944    |   10 |  0.050000 | TRUE    |
>
> The first p-value that exceeds its threshold is at rank $k^* =$ 3, so Holm’s procedure rejects the 2 genes ranked before it.
>
> Holm’s procedure always rejects every hypothesis that the Bonferroni correction rejects, because its first threshold is $\alpha/ m$ and its later thresholds are larger. On all 2308 genes the two procedures reject almost the same genes:
>
> ``` downlit
> holm_comparison <- sapply(c(0.05, 0.01), function(a) {
>   c(
>     alpha = a,
>     bonferroni = sum(bonferroni_reject(khan_p, a)),
>     holm = sum(holm_reject(khan_p, a))
>   )
> })
> holm_comparison
> #>             [,1]  [,2]
> #> alpha       0.05  0.01
> #> bonferroni 62.00 43.00
> #> holm       62.00 44.00
> ```
>
> At $\alpha= 0.01$ Holm’s procedure rejects 44 genes and the Bonferroni correction 43; at $\alpha= 0.05$ they reject 62 and 62.

> **NOTE:**
>
> **Exercise 4 (A rejected true null hypothesis has a small p-value under Holm’s procedure)** Let $m$ null hypotheses have p-values, and let $\mathcal{I}_0$ be the set of $m_0 \ge 1$ indices of the true null hypotheses. Show that if [Holm’s procedure](#def-holm) at level $\alpha$ rejects at least one true null hypothesis, then the smallest p-value among the true null hypotheses is at most $\alpha/ m_0$:
>
> $$\min_{j \in \mathcal{I}_0} p_j \le \frac{\alpha}{m_0}.$$

> **NOTE:**
>
> *Solution 4*. Order the p-values as in [Definition 9](#def-holm-cutoff), and let $r$ be the smallest rank held by a true null hypothesis, so that $p_{(r)} = \min_{j \in \mathcal{I}_0} p_j$.
>
> 1.  Every hypothesis ranked before $r$ is false, and there are $m - m_0$ false null hypotheses, so
>
>     $$r - 1 \le m - m_0.$$
>
> 2.  Adding $1 - r + m_0$ to both sides of the inequality in step 1 gives
>
>     $$m_0 \le m - r + 1.$$
>
> 3.  Holm’s procedure rejects hypotheses in rank order, $H_{(1)}, \ldots, H_{(k^* - 1)}$. A true null hypothesis has rank at least $r$, so rejecting one means $k^* - 1 \ge r$, that is $k^* > r$. Rank $r$ is therefore before the first failure, and
>
>     $$p_{(r)} \le \frac{\alpha}{m - r + 1}.$$
>
> 4.  Step 2 gives $m - r + 1 \ge m_0$, so $\alpha/ (m - r + 1) \le \alpha/ m_0$. Combining this with step 3,
>
>     $$p_{(r)} \le \frac{\alpha}{m_0}.$$
>
> Since $p_{(r)} = \min_{j \in \mathcal{I}_0} p_j$, the claim follows.

> **NOTE:**
>
> **Lemma 4 (A rejected true null hypothesis has a small p-value under Holm’s procedure)** Let $m$ null hypotheses have p-values, and let $\mathcal{I}_0$ be the set of $m_0 \ge 1$ indices of the true null hypotheses. If [Holm’s procedure](#def-holm) at level $\alpha$ rejects at least one true null hypothesis, then the smallest p-value among the true null hypotheses is at most $\alpha/ m_0$:
>
> $$\min_{j \in \mathcal{I}_0} p_j \le \frac{\alpha}{m_0}.$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 4](#exr-holm-threshold), worked in [Solution 4](#sol-holm-threshold).

> **NOTE:**
>
> **Theorem 4 (Holm’s procedure controls the FWER)** If all p-values of true null hypotheses are valid ([Definition 7](#def-valid-p-value)), [Holm’s procedure](#def-holm) at level $\alpha$ satisfies
>
> $$\text{FWER} \le \alpha,$$
>
> whatever the dependence between the p-values.

> **NOTE:**
>
> *Proof*. If $m_0 = 0$ there is no true null hypothesis to reject, so $V = 0$ and $\text{FWER} = 0$. If $m_0 \ge 1$, the event $V \ge 1$ means Holm’s procedure rejects a true null hypothesis, so by [Lemma 4](#lem-holm-threshold) it is contained in the event $\min_{j \in \mathcal{I}_0} p_j \le \alpha/ m_0$:
>
> $$\begin{aligned}
> \text{FWER}
> &= {\Pr\mathopen{}\left(V \ge 1\right)\mathclose{}}
> && \text{(definition of the FWER)}\\
> &\le {\Pr\mathopen{}\left(\min_{j \in \mathcal{I}_0} p_j \le \frac{\alpha}{m_0}\right)\mathclose{}}
> && \text{(the event $V \ge 1$ lies inside this event)}\\
> &= {\Pr\mathopen{}\left(\bigcup_{j \in \mathcal{I}_0} {\mathopen{}\left\{p_j \le \frac{\alpha}{m_0}\right\}\mathclose{}}\right)\mathclose{}}
> && \text{(the minimum is at most a bound exactly when some term is)}\\
> &\le \sum_{j \in \mathcal{I}_0} {\Pr\mathopen{}\left(p_j \le \frac{\alpha}{m_0}\right)\mathclose{}}
> && \text{(union bound)}\\
> &\le \sum_{j \in \mathcal{I}_0} \frac{\alpha}{m_0}
> && \text{(each $p_j$ is valid, with $u = \alpha/ m_0$)}\\
> &= m_0 \cdot \frac{\alpha}{m_0}
> && \text{(a sum of $m_0$ equal terms)}\\
> &= \alpha
> && \text{($m_0 \cdot \frac{1}{m_0} = 1$)}
> \end{aligned}$$
>
> The union bound is [Theorem 2](#thm-union-bound) and validity is [Definition 7](#def-valid-p-value). As for the Bonferroni correction, no assumption about dependence is needed.

> **NOTE:**
>
> **Example 11 (FWER of Holm’s procedure in the simulated family)** Repeating the simulation of [Example 3](#exm-rejection-counts) 2000 times with Holm’s procedure:
>
> ``` downlit
> set.seed(575)
> sim_counts$holm <- run_simulation(function(p) holm_reject(p, 0.05))
> summarize_counts(sim_counts$holm)
> #>       FWER        FDR      power 
> #> 0.04050000 0.00269911 0.14648500
> ```
>
> The estimated FWER, 0.04, is below $\alpha= 0.05$, up to simulation error. Holm’s power is 0.146, against 0.146 for the Bonferroni correction: Holm’s procedure can only reject more, but here the extra rejections are rare.

## 4.3 Tukey’s method

> **NOTE:**
>
> **Example 12 (Five fund managers)** [Figure 2](#fig-fund-five) shows simulated monthly excess returns of five fund managers over 50 months. They are the first five managers in the `Fund` [data](model-validation.llms.md#def-data-set) [\[11\]](#ref-james2022islr2), as in Section 13.3 of James et al. [\[4\]](#ref-james2021islr2e). A manager’s excess return is the manager’s return minus a benchmark’s. The examples on this page treat the five managers as [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) groups. That assumption is an approximation, because the managers share the same 50 months. No two of the managers have a [sample correlation](correlation-regression.llms.md#sec-correlation) beyond 0.18 in size. When returns do move together, a [paired t-test](basic-statistical-methods.llms.md#def-paired-t-test) allows for the shared months.
>
> Code: load and summarize the five managers’ returns
>
> ``` downlit
> fund_five <- ISLR2::Fund |>
>   tibble::as_tibble() |>
>   dplyr::select(Manager1:Manager5) |>
>   tidyr::pivot_longer(
>     dplyr::everything(),
>     names_to = "manager",
>     names_prefix = "Manager",
>     values_to = "excess_return"
>   ) |>
>   labelled::set_variable_labels(
>     manager = "Manager",
>     excess_return = "Monthly excess return (percent)"
>   )
> fund_means <- fund_five |>
>   dplyr::summarize(
>     .by = manager,
>     n = dplyr::n(),
>     mean = mean(excess_return),
>     sd = sd(excess_return)
>   ) |>
>   labelled::set_variable_labels(
>     manager = "Manager",
>     n = "Months",
>     mean = "Mean",
>     sd = "Standard deviation"
>   )
> fund_headers <- fund_means |>
>   labelled::var_label(unlist = TRUE) |>
>   unname()
>
> fund_means |>
>   knitr::kable(
>     digits = 1,
>     col.names = fund_headers
>   )
> ```
>
> > **NOTE:**
> >
> > | Manager | Months | Mean | Standard deviation |
> > |:--------|-------:|-----:|-------------------:|
> > | 1       |     50 |  3.0 |                7.4 |
> > | 2       |     50 | -0.1 |                6.9 |
> > | 3       |     50 |  2.8 |                7.5 |
> > | 4       |     50 |  0.5 |                6.7 |
> > | 5       |     50 |  0.3 |                6.8 |
> >
> > Table 2: Months, mean, and standard deviation of the excess returns (percent) of five fund managers.
>
> Code: draw the five managers’ returns
>
> ``` downlit
> fund_five |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = manager, y = excess_return) +
>   ggplot2::geom_point(color = "gray60", size = 1) +
>   ggplot2::stat_summary(
>     fun = mean,
>     geom = "crossbar",
>     width = 0.5,
>     linewidth = 0.4
>   )
> ```
>
> > **NOTE:**
> >
> > [![Five columns of gray points, one per manager, each spread between about -14 and 17 percent. The black mean bars for managers 1 and 3 are near 3 percent, and those for managers 2, 4, and 5 are near 0.](multiple-testing_files/figure-html/fig-fund-five-1.png)](multiple-testing_files/figure-html/fig-fund-five-1.png "Figure 2: Monthly excess returns of five fund managers. Each gray point is one month, and each black bar is a manager’s mean.")
> >
> > Figure 2: Monthly excess returns of five fund managers. Each gray point is one month, and each black bar is a manager’s mean.
>
> There are ten ways to choose two of the five managers. [Testing each choice](inference.llms.md#sec-hypothesis-tests) makes a family of ten hypotheses. [Table 2](#tbl-fund-five) gives the [sample means](exploratory-descriptive.llms.md#def-sample-mean) to compare.

> **NOTE:**
>
> **Definition 11 (Studentized range distribution)** Let $Z_1, \ldots, Z_k$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [standard Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) variables, at least two in number. Let $V$ have the [chi-square distribution](inference.llms.md#def-chi-square-dist) with $\nu$ degrees of freedom, and let $V$ be independent of all of the $Z_j$. The **studentized range distribution** for $k$ groups and $\nu$ degrees of freedom is the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of
>
> $$\text{Q} \stackrel{\text{def}}{=}\frac{\max_j Z_j - \min_j Z_j}{\sqrt{V/ \nu}}.
> \tag{1}$$
>
> We [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) its [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) at $1 - \alpha$ by $\text{q}_{1 - \alpha}(k, \nu)$.
>
> Source: Wikipedia contributors [\[12\]](#ref-wikipedia_studentized_range_distribution).

> **NOTE:**
>
> **Example 13 (The studentized range with more groups)** With more groups, the largest and smallest of the $Z_j$ in [Equation 1](#eq-studentized-range) tend to be farther apart. [Figure 3](#fig-studentized-range) shows the [studentized range distributions](#def-studentized-range) for four numbers of groups. The $k = 5$ managers in [Example 12](#exm-fund-five) have $n = 250$ returns in all, so the figure takes $n - k = 245$ for $\nu$.
>
> Code: draw the studentized range distributions
>
> ``` downlit
> range_groups <- c(2, 3, 5, 10)
> range_grid <- seq(0, 6, by = 0.05)
> range_curves <- tidyr::expand_grid(
>   groups = range_groups,
>   studentized_range = range_grid
> ) |>
>   dplyr::mutate(
>     cdf = ptukey(studentized_range, nmeans = groups, df = 245),
>     groups = factor(groups)
>   ) |>
>   labelled::set_variable_labels(
>     groups = "Groups",
>     studentized_range = "Studentized range",
>     cdf = "Cumulative probability"
>   )
> range_curves |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = studentized_range, y = cdf, color = groups) +
>   ggplot2::geom_hline(yintercept = 0.95, linetype = "dashed") +
>   ggplot2::geom_line(linewidth = 0.8) +
>   ggplot2::scale_color_viridis_d(end = 0.85)
> ```
>
> > **NOTE:**
> >
> > [![Four S-shaped curves that rise from 0 to 1 as the studentized range goes from 0 to 6. The curve for 2 groups is farthest left and the curve for 10 groups is farthest right. They cross the dashed line at 0.95 at about 2.8, 3.3, 3.9, and 4.5.](multiple-testing_files/figure-html/fig-studentized-range-1.png)](multiple-testing_files/figure-html/fig-studentized-range-1.png "Figure 3: Cumulative distribution functions of the studentized range for 2, 3, 5, and 10 groups, with 245 degrees of freedom. Each curve crosses the dashed line at its 95% quantile.")
> >
> > Figure 3: Cumulative distribution functions of the studentized range for 2, 3, 5, and 10 groups, with 245 degrees of freedom. Each curve crosses the dashed line at its 95% quantile.
>
> The 95% [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) rises from 2.79 for two groups to 3.89 for five groups and 4.52 for ten.

> **NOTE:**
>
> **Definition 12 (Tukey’s method)** Let $k \ge 2$ groups have $r \ge 2$ [observations](exploratory-descriptive.llms.md#def-observation) each, and let $n = kr$ be the number of observations in all. Let $H_{jl} : \mu_j = \mu_l$ be the [null hypothesis](inference.llms.md#def-null-hypothesis) that the [means](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ and $\mu_l$ of groups $j$ and $l$ are equal. **Tukey’s method** at [level](inference.llms.md#def-significance-level) $\alpha$ rejects $H_{jl}$ when the [sample means](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{y}}_j$ and ${\bar{y}}_l$ are at least a fixed margin apart:
>
> $$\text{reject } H_{jl} \iff \mathopen{}\left(\mathopen{}\left|{\bar{y}}_j - {\bar{y}}_l\right|\mathclose{} \ge \text{q}_{1 - \alpha}(k, n - k) \sqrt{\frac{\text{MS}_\text{within}}{r}}\right)\mathclose{}.
> \tag{2}$$
>
> Here $\text{MS}_\text{within}$ is the [within-group mean square](basic-statistical-methods.llms.md#def-mean-squares), and $\text{q}_{1 - \alpha}(k, n - k)$ is a [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the [studentized range distribution](#def-studentized-range).
>
> Source: James et al. [\[4, Sec. 13.3.2\]](#ref-james2021islr2e), Wiktionary contributors [\[13\]](#ref-wiktionary_tukey_s_method), and Wikipedia contributors [\[14\]](#ref-wikipedia_tukeys_range_test).

> **NOTE:**
>
> **Example 14 (Tukey’s method for five fund managers)** The managers of [Example 12](#exm-fund-five) make these group counts and sizes:
>
> $$\begin{aligned}
> k &= 5\\
> r &= 50\\
> n - k &= 245
> \end{aligned}
> \tag{3}$$
>
> The code computes the margin of [Equation 2](#eq-tukey-rule) at [level](inference.llms.md#def-significance-level) 0.05. It also computes two margins to compare with it. One is the margin of a [t-test](basic-statistical-methods.llms.md#def-pooled-t-test) of one difference alone at level 0.05, changed so that it uses the same $\text{MS}_\text{within}$ and the same 245 degrees of freedom. The other is the margin that results when the [Bonferroni correction](#def-bonferroni) divides 0.05 among the ten [tests](inference.llms.md#sec-hypothesis-tests).
>
> Show code
>
> ``` downlit
> fund_fit <- aov(excess_return ~ manager, data = fund_five)
> fund_df <- df.residual(fund_fit)
> ms_within <- deviance(fund_fit) / fund_df
> se_difference <- sqrt(2 * ms_within / 50)
> tukey_quantile <- qtukey(0.95, nmeans = 5, df = fund_df)
> pair_margins <- c(
>   "One test" = qt(1 - 0.05 / 2, df = fund_df) * se_difference,
>   "Tukey" = tukey_quantile * sqrt(ms_within / 50),
>   "Bonferroni" = qt(1 - 0.05 / 20, df = fund_df) * se_difference
> )
> round(pair_margins, 2)
> #>   One test      Tukey Bonferroni 
> #>       2.79       3.89       4.01
> ```
>
> Code: draw the ten differences and the three margins
>
> ``` downlit
> pair_differences <- fund_means |>
>   dplyr::cross_join(fund_means) |>
>   dplyr::filter(manager.x < manager.y) |>
>   dplyr::mutate(
>     pair = paste(manager.x, "and", manager.y),
>     difference = abs(mean.x - mean.y)
>   ) |>
>   dplyr::arrange(difference) |>
>   dplyr::mutate(pair = forcats::fct_inorder(pair)) |>
>   labelled::set_variable_labels(
>     pair = "Managers",
>     difference = "Difference in mean excess return (percent)"
>   )
> margin_lines <- pair_margins |>
>   tibble::enframe(name = "rule", value = "margin") |>
>   dplyr::mutate(rule = forcats::fct_inorder(rule)) |>
>   labelled::set_variable_labels(rule = "Margin")
> pair_differences |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = difference, y = pair) +
>   ggplot2::geom_vline(
>     data = margin_lines,
>     mapping = ggplot2::aes(
>       xintercept = margin, color = rule, linetype = rule
>     ),
>     linewidth = 0.8
>   ) +
>   ggplot2::geom_point(size = 2) +
>   ggplot2::scale_color_viridis_d(end = 0.8) +
>   ggplot2::expand_limits(x = 0) +
>   ggplot2::theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![Ten points, one for each two managers, at differences from 3.1 percent for managers 1 and 2 down to 0.2 percent. Three vertical lines mark the margins: one test at 2.79, Tukey at 3.89, and Bonferroni at 4.01. The top two points, 3.1 and 2.9, are to the right of the one-test line. No point reaches the other two lines.](multiple-testing_files/figure-html/fig-tukey-1.png)](multiple-testing_files/figure-html/fig-tukey-1.png "Figure 4: The ten differences between two managers’ mean returns, largest first, against the margins that three rules at level 0.05 need for a rejection.")
> >
> > Figure 4: The ten differences between two managers’ mean returns, largest first, against the margins that three rules at level 0.05 need for a rejection.
>
> In [Figure 4](#fig-tukey), testing each difference alone would reject two of the ten [null hypotheses](inference.llms.md#def-null-hypothesis): the one for managers 1 and 2 and the one for managers 2 and 3. [Tukey’s method](#def-tukey) rejects none, because no difference reaches 3.89. Its margin is smaller than the Bonferroni margin of 4.01, so it can find differences that the Bonferroni correction misses.

> **NOTE:**
>
> **Exercise 5 (Distribution of the standardized range of the group means)** Let there be $k$ groups with $r$ [observations](exploratory-descriptive.llms.md#def-observation) each. Let both $k$ and $r$ be at least two. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group. Let $n = kr$ be the number of observations, and let $\sigma= \sqrt{\sigma^2}$. The observations and these [parameters](exploratory-descriptive.llms.md#def-population-parameter) give three variables:
>
> $$\begin{aligned}
> Z_j &\stackrel{\text{def}}{=}\sqrt{r} ({\bar{y}}_j - \mu_j) / \sigma\\
> V&\stackrel{\text{def}}{=}(n - k) \, \text{MS}_\text{within} / \sigma^2\\
> \text{Q} &\stackrel{\text{def}}{=}\frac{\max_j Z_j - \min_j Z_j}{\sqrt{V/ (n - k)}}.
> \end{aligned}
> \tag{4}$$
>
> Show that $\text{Q}$ has the [studentized range distribution](#def-studentized-range) for $k$ groups and $n - k$ degrees of freedom.

> **NOTE:**
>
> *Solution 5*. In each group, the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) and the [sample variance](exploratory-descriptive.llms.md#def-sample-variance) are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), the sample mean is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2/ r$, and the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) differences from the sample mean, divided by $\sigma^2$, has the $\chi^{2}_{r - 1}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) [\[15, Theorem 5.3.1\]](#ref-CaseBerg01). The groups are independent. So the $Z_j$ are independent [standard Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) variables, and $V$ is independent of them.
>
> $V$ adds up one such sum from each group, by the definitions of $V$, $\text{MS}_\text{within}$, and $\text{SS}_\text{within}$:
>
> $$\begin{aligned}
> V
> &= \frac{(n - k) \, \text{MS}_\text{within}}{\sigma^2}
> && \text{(definition)}\\
> &= \frac{\text{SS}_\text{within}}{\sigma^2}
> && \text{(definition)}\\
> &= \sum_{j=1}^{k} \frac{\sum_{i=1}^{r} {\mathopen{}\left(y_{ji} - {\bar{y}}_j\right)\mathclose{}}^{2}}{\sigma^2}
> && \text{(definition)}
> \end{aligned}
> \tag{5}$$
>
> Here $\text{SS}_\text{within}$ is the [within-group sum of squares](basic-statistical-methods.llms.md#def-ss-within), and $\text{MS}_\text{within}$ is the [within-group mean square](basic-statistical-methods.llms.md#def-mean-squares). So $V$ is a sum of $k$ independent $\chi^{2}_{r - 1}$ variables. Each of the $k$ variables [has the distribution of a sum of](inference.llms.md#thm-chi-square-sum-squares) $r - 1$ squared independent standard Gaussian variables. So $V$ has the distribution of a sum of $k(r - 1) = n - k$ such squared variables, which is the $\chi^{2}_{n - k}$ distribution for the same reason.
>
> So $\text{Q}$ meets the conditions of [Definition 11](#def-studentized-range) with $\nu = n - k$.

> **NOTE:**
>
> **Lemma 5 (The standardized range of the group means has a studentized range distribution)** Let there be $k$ groups with $r$ [observations](exploratory-descriptive.llms.md#def-observation) each. Let both $k$ and $r$ be at least two. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group. Let $n = kr$. Then the variable $\text{Q}$ of [Equation 4](#eq-tukey-standardized) has the [studentized range distribution](#def-studentized-range) for $k$ groups and $n - k$ degrees of freedom. In symbols, for every $\alpha$ between zero and one:
>
> $${\Pr\mathopen{}\left(\text{Q} \ge \text{q}_{1 - \alpha}(k, n - k)\right)\mathclose{}} = \alpha.
> \tag{6}$$

> **NOTE:**
>
> *Proof*. The $Z_j$ are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [standard Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) variables, because the groups are independent and each ${\bar{y}}_j$ is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2/ r$. By [Equation 5](#eq-tukey-chisq), $V$ adds up $k$ independent $\chi^{2}_{r - 1}$ variables, one from each group, so it has the $\chi^{2}_{n - k}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution). In each group the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) and the [sample variance](exploratory-descriptive.llms.md#def-sample-variance) are independent [\[15, Theorem 5.3.1\]](#ref-CaseBerg01), so $V$ is independent of the $Z_j$. So the $Z_j$ and $V$ meet the conditions of [Definition 11](#def-studentized-range).
>
> For [Equation 6](#eq-tukey-q), no single value of $\text{Q}$ may have positive [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability). If $\text{Q} = u$, then two of the $Z_j$ differ by exactly $u \sqrt{V/ (n - k)}$. Whatever the value of $V$, the difference between two independent standard Gaussian variables is Gaussian, so it equals that one number with probability zero. So ${\Pr\mathopen{}\left(\text{Q} = u\right)\mathclose{}} = 0$ for every $u$, and the probability that $\text{Q}$ is at least its $1 - \alpha$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) is $\alpha$.

> **NOTE:**
>
> **Exercise 6 (Probability of a false positive under Tukey’s method)** Let there be $k$ groups with $r$ [observations](exploratory-descriptive.llms.md#def-observation) each. Let both $k$ and $r$ be at least two. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group. [Tukey’s method](#def-tukey) at [level](inference.llms.md#def-significance-level) $\alpha$ [tests](inference.llms.md#sec-hypothesis-tests) every [null hypothesis](inference.llms.md#def-null-hypothesis) $H_{jl} : \mu_j = \mu_l$. A [false positive](#def-rejection-counts) is a rejection of a true null hypothesis.
>
> Show that the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of at least one false positive is at most $\alpha$.

> **NOTE:**
>
> *Solution 6*. Take $\sigma$, $Z_j$, $V$, and $\text{Q}$ from [Equation 4](#eq-tukey-standardized). Suppose that [Tukey’s method](#def-tukey) rejects a true [null hypothesis](inference.llms.md#def-null-hypothesis) $H_{jl}$. Then $\mu_j = \mu_l$, and
>
> $$\begin{aligned}
> &\text{q}_{1 - \alpha}(k, n - k) \sqrt{\frac{\text{MS}_\text{within}}{r}}\\
> &\quad\le \mathopen{}\left|{\bar{y}}_j - {\bar{y}}_l\right|\mathclose{}
> && \text{(rejection)}\\
> &\quad= \mathopen{}\left|({\bar{y}}_j - \mu_j) - ({\bar{y}}_l - \mu_l)\right|\mathclose{}
> && \text{($\mu_j = \mu_l$)}\\
> &\quad= \frac{\sigma}{\sqrt{r}} \mathopen{}\left|Z_j - Z_l\right|\mathclose{}
> && \text{(definition)}\\
> &\quad\le \frac{\sigma}{\sqrt{r}} \mathopen{}\left(\max_i Z_i - \min_i Z_i\right)\mathclose{}
> && \text{(widest)}\\
> &\quad= \frac{\sigma}{\sqrt{r}} \, \text{Q} \sqrt{\frac{V}{n - k}}
> && \text{(definition)}\\
> &\quad= \text{Q} \sqrt{\frac{\text{MS}_\text{within}}{r}}
> && \text{(definition)}
> \end{aligned}
> \tag{7}$$
>
> Dividing the first and last [expressions](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-expression) by $\sqrt{\text{MS}_\text{within} / r}$, which is positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one, gives $\text{Q} \ge \text{q}_{1 - \alpha}(k, n - k)$. So a [false positive](#def-rejection-counts) happens only when $\text{Q}$ is at least that large. [Lemma 5](#lem-tukey-q) gives the probability of that:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(\text{at least one false positive}\right)\mathclose{}}\\
> &\quad\le {\Pr\mathopen{}\left(\text{Q} \ge \text{q}_{1 - \alpha}(k, n - k)\right)\mathclose{}}\\
> &\quad= \alpha.
> \end{aligned}
> \tag{8}$$

> **NOTE:**
>
> **Theorem 5 (The family-wise error rate of Tukey’s method is at most its level)** Let there be $k$ groups with $r$ [observations](exploratory-descriptive.llms.md#def-observation) each. Let both $k$ and $r$ be at least two. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group. Then the [family-wise error rate](#def-fwer) of [Tukey’s method](#def-tukey) at [level](inference.llms.md#def-significance-level) $\alpha$, applied to every two groups, is at most $\alpha$. A [false positive](#def-rejection-counts) is a rejection of a true [null hypothesis](inference.llms.md#def-null-hypothesis). In symbols:
>
> $${\Pr\mathopen{}\left(\text{at least one false positive}\right)\mathclose{}} \le \alpha.
> \tag{9}$$

> **NOTE:**
>
> *Proof*. Define $\text{Q}$ by [Equation 4](#eq-tukey-standardized). Whenever [Tukey’s method](#def-tukey) rejects a true [null hypothesis](inference.llms.md#def-null-hypothesis) $H_{jl}$, [Equation 7](#eq-tukey-bound) gives $\text{Q} \ge \text{q}_{1 - \alpha}(k, n - k)$, because $Z_j$ and $Z_l$ are no farther apart than the largest and smallest of the $Z_i$. [Lemma 5](#lem-tukey-q) gives the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that $\text{Q}$ is that large:
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(\text{at least one false positive}\right)\mathclose{}}\\
> &\quad\le {\Pr\mathopen{}\left(\text{Q} \ge \text{q}_{1 - \alpha}(k, n - k)\right)\mathclose{}}\\
> &\quad= \alpha.
> \end{aligned}
> \tag{10}$$
>
> Nothing here depends on which null hypotheses are true.

> **NOTE:**
>
> **Example 15 (False positives when all five managers are the same)** Suppose that the returns of the five managers of [Example 12](#exm-fund-five) were [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with the same [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) for every manager. Every rejection would then be a [false positive](#def-rejection-counts). Each margin in [Example 14](#exm-tukey) is a fixed multiple of $\sqrt{\text{MS}_\text{within} / r}$, where $\text{MS}_\text{within}$ is the [within-group mean square](basic-statistical-methods.llms.md#def-mean-squares). A rule with such a margin would give a false positive whenever the largest and smallest [sample means](exploratory-descriptive.llms.md#def-sample-mean) are at least that far apart. So [`ptukey()`](https://rdrr.io/r/stats/Tukey.html) gives the [family-wise error rate](#def-fwer) of each margin in [Example 14](#exm-tukey):
>
> Show code
>
> ``` downlit
> standardized_margins <- pair_margins / sqrt(ms_within / 50)
> pair_fwer <- ptukey(
>   standardized_margins,
>   nmeans = 5,
>   df = fund_df,
>   lower.tail = FALSE
> )
> round(pair_fwer, 3)
> #>   One test      Tukey Bonferroni 
> #>      0.284      0.050      0.040
> ```
>
> Code: draw the family-wise error rate by number of groups
>
> ``` downlit
> fwer_curves <- tibble::tibble(groups = 2:10) |>
>   dplyr::mutate(
>     df = 49 * groups,
>     pairs = choose(groups, 2),
>     Separate = sqrt(2) * qt(1 - 0.05 / 2, df = df),
>     Tukey = qtukey(0.95, nmeans = groups, df = df),
>     Bonferroni = sqrt(2) * qt(1 - 0.05 / (2 * pairs), df = df)
>   ) |>
>   tidyr::pivot_longer(
>     Separate:Bonferroni,
>     names_to = "rule",
>     values_to = "margin"
>   ) |>
>   dplyr::mutate(
>     fwer = ptukey(margin, nmeans = groups, df = df, lower.tail = FALSE),
>     rule = forcats::fct_inorder(rule)
>   ) |>
>   labelled::set_variable_labels(
>     groups = "Number of groups",
>     fwer = "Family-wise error rate",
>     rule = "Margin"
>   )
> fwer_curves |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = groups, y = fwer, color = rule, linetype = rule) +
>   ggplot2::geom_line(linewidth = 0.8) +
>   ggplot2::geom_point() +
>   ggplot2::scale_color_viridis_d(end = 0.8) +
>   ggplot2::expand_limits(y = 0)
> ```
>
> > **NOTE:**
> >
> > [![Three lines against 2 to 10 groups. All start at 0.05 for 2 groups. The line for separate tests climbs to about 0.6 at 10 groups. The line for Tukey stays flat at 0.05, and the line for Bonferroni falls slightly below it.](multiple-testing_files/figure-html/fig-tukey-fwer-1.png)](multiple-testing_files/figure-html/fig-tukey-fwer-1.png "Figure 5: Probability of at least one false positive when every two of the groups are compared and all the groups have the same mean, with 50 observations per group.")
> >
> > Figure 5: Probability of at least one false positive when every two of the groups are compared and all the groups have the same mean, with 50 observations per group.
>
> Ten [separate tests](inference.llms.md#sec-hypothesis-tests) at [level](inference.llms.md#def-significance-level) 0.05 give at least one false positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) 0.28. [Tukey’s method](#def-tukey) brings the probability to 0.05, the largest value that [Theorem 5](#thm-tukey-fwer) allows. The [Bonferroni correction](#def-bonferroni) brings it to 0.04, which is smaller than it needs to be. [Figure 5](#fig-tukey-fwer) shows how fast the [family-wise error rate](#def-fwer) of the separate tests grows with the number of groups.

## 4.4 Scheffé’s method

> **NOTE:**
>
> **Definition 13 (Contrast)**
>
> Let $\mu_1, \ldots, \mu_k$ be the [means](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of $k$ groups, and let $c_1, \ldots, c_k$ be numbers, not all zero, whose [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) is zero. The **contrast** of the means with [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) $c_1, \ldots, c_k$ is
>
> $$\psi \stackrel{\text{def}}{=}\sum_{j=1}^{k} c_j \mu_j.
> \tag{11}$$
>
> Source: Wikipedia contributors [\[16\]](#ref-wikipedia_contrast_statistics).

> **NOTE:**
>
> **Example 16 (A contrast of five fund managers)** In [Figure 2](#fig-fund-five), managers 1 and 3 seem to do better than managers 2, 4, and 5. Take the [average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) of the first two [means](https://morrison-lab.github.io/pds/expectation.html#def-expectation) minus the average of the other three:
>
> $$\psi = \frac{\mu_1 + \mu_3}{2} - \frac{\mu_2 + \mu_4 + \mu_5}{3}.
> \tag{12}$$
>
> Its [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) are $\frac{1}{2}, -\frac{1}{3}, \frac{1}{2}, -\frac{1}{3}, -\frac{1}{3}$. Their [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) is zero, so $\psi$ is a [contrast](#def-contrast).
>
> A difference between two means, $\mu_j - \mu_l$, is a contrast too. Its coefficients are $1$, $-1$, and zeros.

> **NOTE:**
>
> **Definition 14 (Scheffé’s method)** Let $k \ge 2$ groups have $n_1, \ldots, n_k$ [observations](exploratory-descriptive.llms.md#def-observation), with $n > k$ in all, and let $H_\psi : \psi = 0$ be the [null hypothesis](inference.llms.md#def-null-hypothesis) that the [contrast](#def-contrast) $\psi = \sum_{j=1}^{k} c_j \mu_j$ is zero. **Scheffé’s method** at [level](inference.llms.md#def-significance-level) $\alpha$ rejects $H_\psi$ when the [estimate](estimation.llms.md#def-estimate) $\sum_{j=1}^{k} c_j {\bar{y}}_j$ of the contrast is at least a margin away from zero. The margin is the last line here:
>
> $$\begin{aligned}
> &\text{reject } H_\psi \iff\\
> &\quad \mathopen{}\left|\sum_{j=1}^{k} c_j {\bar{y}}_j\right|\mathclose{}\\
> &\qquad \ge \sqrt{(k - 1) \, \text{f}_{1 - \alpha}} \sqrt{\text{MS}_\text{within} \sum_{j=1}^{k} \frac{c_j^2}{n_j}}.
> \end{aligned}
> \tag{13}$$
>
> Here $\text{MS}_\text{within}$ is the [within-group mean square](basic-statistical-methods.llms.md#def-mean-squares), and $\text{f}_{1 - \alpha}$ is the [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) at $1 - \alpha$ of the [F-distribution](inference.llms.md#def-f-dist) with $k - 1$ and $n - k$ degrees of freedom.
>
> Source: James et al. [\[4, Sec. 13.3.2\]](#ref-james2021islr2e) and Wikipedia contributors [\[17\]](#ref-wikipedia_scheffes_method).

> **NOTE:**
>
> **Example 17 (Scheffé’s method for a contrast chosen from the data)** The [contrast](#def-contrast) of [Example 16](#exm-contrast) was chosen after looking at the returns, so a [t-test](basic-statistical-methods.llms.md#def-pooled-t-test) of it that ignores the choice is misleading. The code computes the [estimate](estimation.llms.md#def-estimate) of the contrast and the margin of [Equation 13](#eq-scheffe-rule) at [level](inference.llms.md#def-significance-level) 0.05. It also computes the margin of a t-test of this contrast alone. That t-test extends the two-group one: the estimate of the contrast replaces the difference between two [sample means](exploratory-descriptive.llms.md#def-sample-mean), and $\text{MS}_\text{within}$ replaces the [pooled variance](basic-statistical-methods.llms.md#def-pooled-variance). It rejects when
>
> $$\mathopen{}\left|\sum_{j=1}^{k} c_j {\bar{y}}_j\right|\mathclose{} \ge \text{t}_{1 - \alpha/ 2} \sqrt{\text{MS}_\text{within} \sum_{j=1}^{k} \frac{c_j^2}{n_j}},
> \tag{14}$$
>
> where $\text{t}_{1 - \alpha/ 2}$ is a [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of the [t-distribution](inference.llms.md#def-t-dist) with $n - k$ degrees of freedom.
>
> Show code
>
> ``` downlit
> coefficients <- c(1 / 2, -1 / 3, 1 / 2, -1 / 3, -1 / 3)
> contrast_estimate <- sum(coefficients * fund_means$mean)
> se_contrast <- sqrt(ms_within * sum(coefficients^2) / 50)
> f_quantile <- qf(0.95, df1 = 4, df2 = fund_df)
> contrast_margins <- c(
>   "One test" = qt(1 - 0.05 / 2, df = fund_df) * se_contrast,
>   "Scheffé" = sqrt(4 * f_quantile) * se_contrast
> )
> round(contrast_estimate, 2)
> #> [1] 2.67
> round(contrast_margins, 2)
> #> One test  Scheffé 
> #>     1.80     2.83
> ```
>
> Code: draw the estimate with both margins
>
> ``` downlit
> contrast_intervals <- contrast_margins |>
>   tibble::enframe(name = "rule", value = "margin") |>
>   dplyr::mutate(
>     estimate = contrast_estimate,
>     lower = estimate - margin,
>     upper = estimate + margin
>   ) |>
>   labelled::set_variable_labels(
>     rule = "Margin",
>     estimate = "Contrast of mean excess returns (percent)"
>   )
> contrast_intervals |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = estimate, y = rule, xmin = lower, xmax = upper) +
>   ggplot2::geom_vline(xintercept = 0, linetype = "dashed") +
>   ggplot2::geom_pointrange(linewidth = 0.8)
> ```
>
> > **NOTE:**
> >
> > [![Two horizontal intervals around the same estimate of 2.67 percent. The interval for one test runs from 0.87 to 4.46 and stays right of zero. The Scheffé interval runs from -0.17 to 5.50 and covers zero.](multiple-testing_files/figure-html/fig-scheffe-1.png)](multiple-testing_files/figure-html/fig-scheffe-1.png "Figure 6: The estimated contrast between managers 1 and 3 and managers 2, 4, and 5, plus or minus the margin of each rule at level 0.05.")
> >
> > Figure 6: The estimated contrast between managers 1 and 3 and managers 2, 4, and 5, plus or minus the margin of each rule at level 0.05.
>
> [Figure 6](#fig-scheffe) shows an [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) for each rule. A rule rejects when its interval does not cover zero. The t-test of this contrast alone rejects, because the estimate of 2.67 is more than 1.8. [Scheffé’s method](#def-scheffe) does not reject, because the estimate is less than 2.83. So these [data](model-validation.llms.md#def-data-set) do not show that managers 1 and 3 do better than the others once the choice among all contrasts is counted.

> **NOTE:**
>
> **Exercise 7 (Distribution of an F statistic with the group means removed)** Let there be at least two groups, $k$ in number, with $n_1, \ldots, n_k$ [observations](exploratory-descriptive.llms.md#def-observation) each, and let the number of observations in all, $n$, be more than $k$. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group.
>
> Take these three definitions:
>
> $$\begin{aligned}
> D_j &\stackrel{\text{def}}{=}{\bar{y}}_j - \mu_j\\
> \bar D &\stackrel{\text{def}}{=}\frac{1}{n} \sum_{j=1}^{k} n_j D_j\\
> F_0 &\stackrel{\text{def}}{=}\frac{\sum_{j=1}^{k} n_j {\mathopen{}\left(D_j - \bar D\right)\mathclose{}}^{2} / (k - 1)}{\text{MS}_\text{within}}.
> \end{aligned}
> \tag{15}$$
>
> Show that $F_0$ has the $\operatorname{F}_{k - 1,\, n - k}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution).

> **NOTE:**
>
> *Solution 7*. Shift each [observation](exploratory-descriptive.llms.md#def-observation) $y_{ji}$ by the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of its group, to $y_{ji} - \mu_j$. The shifted observations are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt). Each one is [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with mean zero and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$.
>
> The $D_j$ are the [sample means](exploratory-descriptive.llms.md#def-sample-mean) of the shifted observations, and $\bar D$ is their overall [average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean). So $\sum_{j=1}^{k} n_j {\mathopen{}\left(D_j - \bar D\right)\mathclose{}}^{2} / (k - 1)$ is the [between-group mean square](basic-statistical-methods.llms.md#def-mean-squares) of the shifted observations. Shifting a whole group does not change how far its observations are from their own average, so $\text{MS}_\text{within}$ is the same for the shifted observations.
>
> So $F_0$ is the F [statistic](sufficiency.llms.md#def-statistic) of a [one-way analysis of variance](basic-statistical-methods.llms.md#def-one-way-anova) on groups that all have mean zero, and it [has the](basic-statistical-methods.llms.md#thm-anova-null) $\operatorname{F}_{k - 1,\, n - k}$ distribution.

> **NOTE:**
>
> **Lemma 6 (The F statistic with the group means removed has an F-distribution)** Let there be at least two groups, $k$ in number, with $n_1, \ldots, n_k$ [observations](exploratory-descriptive.llms.md#def-observation) each, and let the number of observations in all, $n$, be more than $k$. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group. Then the variable $F_0$ of [Equation 15](#eq-scheffe-f) has the F-distribution with $k - 1$ and $n - k$ degrees of freedom:
>
> $$F_0 \sim \operatorname{F}_{k - 1,\, n - k}.
> \tag{16}$$

> **NOTE:**
>
> *Proof*. $F_0$ is the F [statistic](sufficiency.llms.md#def-statistic) of a [one-way analysis of variance](basic-statistical-methods.llms.md#def-one-way-anova) on the shifted [observations](exploratory-descriptive.llms.md#def-observation) $y_{ji} - \mu_j$. In every group the shifted observations have [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) zero, so $F_0$ [has the](basic-statistical-methods.llms.md#thm-anova-null) $\operatorname{F}_{k - 1,\, n - k}$ distribution.

> **NOTE:**
>
> **Exercise 8 (Probability of a false positive under Scheffé’s method)** Let there be at least two groups, $k$ in number, with $n_1, \ldots, n_k$ [observations](exploratory-descriptive.llms.md#def-observation) each, and let the number of observations in all, $n$, be more than $k$. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group. [Scheffé’s method](#def-scheffe) at [level](inference.llms.md#def-significance-level) $\alpha$ [tests](inference.llms.md#sec-hypothesis-tests) the [null hypothesis](inference.llms.md#def-null-hypothesis) $H_\psi : \psi = 0$ for every [contrast](#def-contrast) $\psi$. A [false positive](#def-rejection-counts) is a rejection of a true null hypothesis.
>
> Show that the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of at least one false positive is at most $\alpha$.

> **NOTE:**
>
> *Solution 8*. Take $D_j$, $\bar D$, and $F_0$ from [Equation 15](#eq-scheffe-f). Suppose that $H_\psi$ is true. Then $\sum_{j=1}^{k} c_j \mu_j = 0$. The [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the $c_j$ is zero, so subtracting $\bar D$ from every $D_j$ changes nothing:
>
> $$\begin{aligned}
> &\sum_{j=1}^{k} c_j (D_j - \bar D)\\
> &\quad= \sum_{j=1}^{k} c_j D_j - \bar D \sum_{j=1}^{k} c_j\\
> &\quad= \sum_{j=1}^{k} c_j D_j.
> \end{aligned}
> \tag{17}$$
>
> So the [estimate](estimation.llms.md#def-estimate) of the [contrast](#def-contrast) depends only on the differences $D_j - \bar D$:
>
> $$\begin{aligned}
> &\sum_{j=1}^{k} c_j {\bar{y}}_j\\
> &\quad= \sum_{j=1}^{k} c_j (D_j + \mu_j)
> && \text{(definition)}\\
> &\quad= \sum_{j=1}^{k} c_j D_j
> && \text{($H_\psi$ is true)}\\
> &\quad= \sum_{j=1}^{k} c_j (D_j - \bar D)
> && \text{(center)}
> \end{aligned}
> \tag{18}$$
>
> Define two sums:
>
> $$\begin{aligned}
> A_\psi &\stackrel{\text{def}}{=}\sum_{j=1}^{k} \frac{c_j^2}{n_j}\\
> B &\stackrel{\text{def}}{=}\sum_{j=1}^{k} n_j {\mathopen{}\left(D_j - \bar D\right)\mathclose{}}^{2}.
> \end{aligned}
> \tag{19}$$
>
> The [Cauchy–Schwarz inequality](https://morrison-lab.github.io/lads/linear-algebra-inner-products.html#thm-cauchy-schwarz) for the numbers $c_j / \sqrt{n_j}$ and $\sqrt{n_j} (D_j - \bar D)$ gives
>
> $$\begin{aligned}
> &\mathopen{}\left(\sum_{j=1}^{k} c_j {\bar{y}}_j\right)\mathclose{}^2\\
> &\quad= \mathopen{}\left(\sum_{j=1}^{k} \frac{c_j}{\sqrt{n_j}} \cdot\sqrt{n_j} (D_j - \bar D)\right)\mathclose{}^2\\
> &\quad\le A_\psi B.
> \end{aligned}
> \tag{20}$$
>
> If [Scheffé’s method](#def-scheffe) rejects $H_\psi$, then [Equation 20](#eq-scheffe-cauchy-schwarz) gives
>
> $$\begin{aligned}
> &(k - 1) \, \text{f}_{1 - \alpha} \, \text{MS}_\text{within} \, A_\psi\\
> &\quad\le \mathopen{}\left(\sum_{j=1}^{k} c_j {\bar{y}}_j\right)\mathclose{}^2
> && \text{(rejection)}\\
> &\quad\le A_\psi B
> && \text{(bound)}
> \end{aligned}
> \tag{21}$$
>
> [Equation 15](#eq-scheffe-f) gives $B = (k - 1) \, \text{MS}_\text{within} \, F_0$. The first and last [expressions](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-expression) in [Equation 21](#eq-scheffe-bound) share the factors $k - 1$, $\text{MS}_\text{within}$, and $A_\psi$, which are positive with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) one. Dividing by them gives $F_0 \ge \text{f}_{1 - \alpha}$. $F_0$ does not depend on the $c_j$. So a [false positive](#def-rejection-counts) for any [contrast](#def-contrast) at all happens only when $F_0$ is at least that large. [Lemma 6](#lem-scheffe-f) makes $\text{f}_{1 - \alpha}$ the $1 - \alpha$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function) of $F_0$. $F_0$ is a [continuous random variable](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), so
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(\text{at least one false positive}\right)\mathclose{}}\\
> &\quad\le {\Pr\mathopen{}\left(F_0 \ge \text{f}_{1 - \alpha}\right)\mathclose{}}\\
> &\quad= \alpha.
> \end{aligned}
> \tag{22}$$

> **NOTE:**
>
> **Theorem 6 (The family-wise error rate of Scheffé’s method is at most its level)** Let there be at least two groups, $k$ in number, with $n_1, \ldots, n_k$ [observations](exploratory-descriptive.llms.md#def-observation) each, and let the number of observations in all, $n$, be more than $k$. Let all the observations be [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) and [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal), with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_j$ in group $j$ and the same [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ in every group. Then the [family-wise error rate](#def-fwer) of [Scheffé’s method](#def-scheffe) at [level](inference.llms.md#def-significance-level) $\alpha$, applied to every [contrast](#def-contrast) of the groups, is at most $\alpha$. A [false positive](#def-rejection-counts) is a rejection of a true [null hypothesis](inference.llms.md#def-null-hypothesis). In symbols:
>
> $${\Pr\mathopen{}\left(\text{at least one false positive}\right)\mathclose{}} \le \alpha.
> \tag{23}$$

> **NOTE:**
>
> *Proof*. Define $F_0$ by [Equation 15](#eq-scheffe-f). Whenever [Scheffé’s method](#def-scheffe) rejects a true [null hypothesis](inference.llms.md#def-null-hypothesis) $H_\psi$, [Equation 21](#eq-scheffe-bound) gives $F_0 \ge \text{f}_{1 - \alpha}$, by the [Cauchy–Schwarz inequality](https://morrison-lab.github.io/lads/linear-algebra-inner-products.html#thm-cauchy-schwarz). $F_0$ is the same variable for every [contrast](#def-contrast), so one value of $F_0$ covers all of them, although there are infinitely many. [Lemma 6](#lem-scheffe-f) gives $F_0$ the $\operatorname{F}_{k - 1,\, n - k}$ [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution), so it is a [continuous random variable](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), and $\text{f}_{1 - \alpha}$ is its $1 - \alpha$ [quantile](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-quantile-function). So
>
> $$\begin{aligned}
> &{\Pr\mathopen{}\left(\text{at least one false positive}\right)\mathclose{}}\\
> &\quad\le {\Pr\mathopen{}\left(F_0 \ge \text{f}_{1 - \alpha}\right)\mathclose{}}\\
> &\quad= \alpha.
> \end{aligned}
> \tag{24}$$

> **NOTE:**
>
> **Example 18 (False positives of Scheffé’s method for two managers)** [Theorem 6](#thm-scheffe-fwer) covers every [contrast](#def-contrast) at once, so it also covers one chosen after looking at the [data](model-validation.llms.md#def-data-set). In return, the margin of [Scheffé’s method](#def-scheffe) is larger. For the difference between two of the five managers of [Example 14](#exm-tukey), the [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) are $1$ and $-1$, so the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) in [Equation 13](#eq-scheffe-rule) is $2/50$:
>
> Show code
>
> ``` downlit
> scheffe_pair_margin <- sqrt(4 * f_quantile) * se_difference
> round(scheffe_pair_margin, 2)
> #> [1] 4.39
> scheffe_pair_fwer <- ptukey(
>   scheffe_pair_margin / sqrt(ms_within / 50),
>   nmeans = 5,
>   df = fund_df,
>   lower.tail = FALSE
> )
> round(scheffe_pair_fwer, 3)
> #> [1] 0.018
> ```
>
> Suppose that all five managers had the same [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation), as in [Example 15](#exm-tukey-fwer). Suppose also that we compare every two of them with Scheffé’s margin, computed anew from the returns each time. We would then get at least one [false positive](#def-rejection-counts) with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) 0.018. This probability is well under 0.05, because [Theorem 6](#thm-scheffe-fwer) must also cover the false positives of every other contrast.
>
> [Tukey’s method](#def-tukey) needs a difference of only 3.89. [Figure 7](#fig-scheffe-pairs) shows that the gap between the two margins widens as the number of groups grows.
>
> Code: draw both margins by number of groups
>
> ``` downlit
> method_labels <- c(Tukey = "Tukey", Scheffe = "Scheffé")
> margin_curves <- tibble::tibble(groups = 2:10) |>
>   dplyr::mutate(
>     df = 49 * groups,
>     f_quantile = qf(0.95, df1 = groups - 1, df2 = df),
>     Tukey = qtukey(0.95, nmeans = groups, df = df) / sqrt(2),
>     Scheffe = sqrt((groups - 1) * f_quantile)
>   ) |>
>   tidyr::pivot_longer(
>     Tukey:Scheffe,
>     names_to = "method",
>     values_to = "margin"
>   ) |>
>   dplyr::mutate(
>     method = method_labels[method] |>
>       forcats::fct_inorder()
>   ) |>
>   labelled::set_variable_labels(
>     groups = "Number of groups",
>     margin = "Margin (standard errors)",
>     method = "Method"
>   )
> margin_curves |>
>   ggplot2::ggplot() +
>   ggplot2::aes(
>     x = groups,
>     y = margin,
>     color = method,
>     linetype = method
>   ) +
>   ggplot2::geom_line(linewidth = 0.8) +
>   ggplot2::geom_point() +
>   ggplot2::scale_color_viridis_d(end = 0.7) +
>   ggplot2::expand_limits(y = 0)
> ```
>
> > **NOTE:**
> >
> > [![Two rising curves against 2 to 10 groups. Both start near 2 standard errors for 2 groups. At 10 groups the Tukey margin is about 3.2 and the Scheffé margin is about 4.1.](multiple-testing_files/figure-html/fig-scheffe-pairs-1.png)](multiple-testing_files/figure-html/fig-scheffe-pairs-1.png "Figure 7: Margin for the difference between two sample means, in standard errors of that difference, at level 0.05 with 50 observations per group.")
> >
> > Figure 7: Margin for the difference between two sample means, in standard errors of that difference, at level 0.05 with 50 observations per group.
>
> So Tukey’s method is the better choice for comparing groups two at a time, and [Scheffé’s method](#def-scheffe) is for other contrasts.

> **NOTE:**
>
> - Casella and Berger [\[15, Sec. 11.2.5, pp. 534–535\]](#ref-CaseBerg01) covers simultaneous estimation of contrasts.
> - Rice [\[18, Sec. 12.2.2, pp. 485–487\]](#ref-rice2007mathematical) covers multiple comparisons.

# 5 Controlling the false discovery rate

## 5.1 The Benjamini–Hochberg procedure

> **NOTE:**
>
> **Definition 15 (Benjamini–Hochberg cutoff rank)** Given $m$ null hypotheses with ordered p-values $p_{(1)} \le \cdots \le p_{(m)}$ (as in [Definition 9](#def-holm-cutoff)) and a level $q$, the **Benjamini–Hochberg cutoff rank** $\hat k$ is the largest rank whose p-value is at most $k q / m$, with $\hat k \stackrel{\text{def}}{=}0$ if there is no such rank:
>
> $$\hat k \stackrel{\text{def}}{=}\max {\mathopen{}\left\{k : p_{(k)} \le \frac{k q}{m}\right\}\mathclose{}}.$$
>
> Source: Benjamini and Hochberg [\[3\]](#ref-benjamini1995controlling).

> **NOTE:**
>
> **Definition 16 (Benjamini–Hochberg procedure)** Given the cutoff rank $\hat k$ of [Definition 15](#def-bh-cutoff), the **Benjamini–Hochberg procedure** (BH) rejects $H_{(1)}, \ldots, H_{(\hat k)}$ and no others.
>
> Source: Benjamini and Hochberg [\[3\]](#ref-benjamini1995controlling); Wikipedia contributors [\[7\]](#ref-wikipedia_false_discovery_rate).

> **NOTE:**
>
> *Remark 6* (BH is a step-up procedure). Holm’s procedure starts at the smallest p-value and stops at the first failure. BH starts at the largest p-value and works down until one passes its threshold $k q / m$. Every hypothesis ranked at or below $\hat k$ is rejected, including those with p-values above their own thresholds. The thresholds $k q / m$ grow with the rank $k$, and the smallest, $q / m$, equals the Bonferroni threshold, so BH rejects every hypothesis that the Bonferroni correction rejects at level $\alpha= q$.

> **NOTE:**
>
> **Example 19 (The BH procedure for the Khan genes)**
>
> ``` downlit
> bh_reject <- function(p, q) {
>   m <- length(p)
>   ord <- order(p)
>   passes <- which(p[ord] <= seq_len(m) * q / m)
>   k_hat <- if (length(passes) > 0) max(passes) else 0
>   reject <- rep(FALSE, m)
>   reject[ord[seq_len(k_hat)]] <- TRUE
>   reject
> }
> ```
>
> For the first ten genes at $q = 0.05$ the thresholds $k \times 0.05 / 10$ rise from $0.005$ to $0.05$:
>
> Show code
>
> ``` downlit
> bh_ten <- data.frame(
>   gene = names(ten_genes),
>   p_value = ten_genes,
>   row.names = NULL
> ) |>
>   dplyr::arrange(p_value) |>
>   dplyr::mutate(
>     rank = dplyr::row_number(),
>     threshold = rank * alpha / length(ten_genes),
>     passes = p_value <= threshold
>   )
> bh_ten |>
>   dplyr::mutate(p_value = fmt_p(p_value)) |>
>   knitr::kable()
> ```
>
> | gene    | p_value  | rank | threshold | passes |
> |:--------|:---------|-----:|----------:|:-------|
> | gene_2  | 3.78e-06 |    1 |     0.005 | TRUE   |
> | gene_3  | 0.000642 |    2 |     0.010 | TRUE   |
> | gene_7  | 0.078    |    3 |     0.015 | FALSE  |
> | gene_9  | 0.197    |    4 |     0.020 | FALSE  |
> | gene_10 | 0.28     |    5 |     0.025 | FALSE  |
> | gene_5  | 0.353    |    6 |     0.030 | FALSE  |
> | gene_4  | 0.711    |    7 |     0.035 | FALSE  |
> | gene_6  | 0.72     |    8 |     0.040 | FALSE  |
> | gene_8  | 0.773    |    9 |     0.045 | FALSE  |
> | gene_1  | 0.944    |   10 |     0.050 | FALSE  |
>
> The largest rank that passes is $\hat k =$ 2, so BH rejects the 2 genes with the smallest p-values. On all 2308 genes at $q = 0.05$, BH rejects far more genes than the Bonferroni correction:
>
> ``` downlit
> c(
>   unadjusted = sum(khan_p <= 0.05),
>   bonferroni = sum(bonferroni_reject(khan_p, 0.05)),
>   holm = sum(holm_reject(khan_p, 0.05)),
>   bh = sum(bh_reject(khan_p, 0.05))
> )
> #> unadjusted bonferroni       holm         bh 
> #>        528         62         62        250
> ```
>
> A guarantee that $\text{FDR} \le 0.05$ is a statement about the average false discovery proportion over repeated data sets, not about this particular list of 250 genes.

> **NOTE:**
>
> **Theorem 7 (The BH procedure controls the FDR under independence)** Suppose the $m$ p-values are independent and each true null hypothesis has a p-value that is uniform on $[0, 1]$. Then the [BH procedure](#def-bh) at level $q$ satisfies
>
> $$\text{FDR} = \frac{m_0}{m} q \le q.$$

> **NOTE:**
>
> *Remark 7* (Source: The BH procedure controls the FDR under independence). Benjamini and Hochberg [\[3\]](#ref-benjamini1995controlling), which proves the result for any configuration of false null hypotheses. The proof is omitted here.

> **NOTE:**
>
> **Example 20 (FDR of the BH procedure in the simulated family)** In the simulated family of [Example 3](#exm-rejection-counts) the p-values are independent and $m_0 / m = 0.9$, so [Theorem 7](#thm-bh-fdr) gives $\text{FDR} = 0.9 \times 0.05 =$ 0.045 at $q = 0.05$. Repeating the simulation 2000 times with BH:
>
> ``` downlit
> set.seed(576)
> sim_counts$bh <- run_simulation(function(p) bh_reject(p, 0.05))
> summarize_counts(sim_counts$bh)
> #>      FWER       FDR     power 
> #> 0.8840000 0.0448999 0.4954050
> ```
>
> The estimated FDR, 0.045, is close to the theoretical value 0.045. BH also finds 50% of the false null hypotheses, more than Holm’s procedure, and in exchange it makes at least one false positive in 88% of the repetitions.

> **NOTE:**
>
> *Remark 8* (BH under dependence). Gene expression levels are usually correlated, and [Theorem 7](#thm-bh-fdr) assumes independence. Benjamini and Yekutieli [\[19\]](#ref-benjamini2001control) proved that BH still controls the FDR at level $q$ under a form of positive dependence among the p-values, and that the procedure run at level $q / \sum_{k=1}^m (1/k)$ controls it under any dependence. James et al. [\[4, Ch. 13\]](#ref-james2021islr2e) and Efron and Hastie [\[20, Ch. 15\]](#ref-efron2016computer) discuss the procedure in practice.

# 6 Adjusted p-values and q-values

> **NOTE:**
>
> **Definition 17 (Adjusted p-value)** For a multiple testing procedure that takes a level $c$ ($\alpha$ for an FWER procedure, $q$ for an FDR procedure), the **adjusted p-value** $\tilde p_j$ of $H_j$ is the smallest level at which the procedure rejects $H_j$, or $1$ if there is none:
>
> $$\tilde p_j \stackrel{\text{def}}{=}\min {\mathopen{}\left\{c \in [0, 1] : \text{the procedure at level } c \text{ rejects } H_j\right\}\mathclose{}}.$$

> **NOTE:**
>
> *Remark 9* (Applying any level to adjusted p-values). If the rejection set only grows as the level grows, as it does for the procedures on this page, the procedure at level $c$ rejects exactly the hypotheses with $\tilde p_j \le c$, so a reader can apply any level to a list of adjusted p-values without redoing the procedure.

> **NOTE:**
>
> **Example 21 (Adjusted p-values for the Khan genes)** For the Bonferroni correction, $H_j$ is rejected at level $c$ exactly when $m p_j \le c$, so $\tilde p_j = \min{\mathopen{}\left\{1, m p_j\right\}\mathclose{}}$. For Holm’s procedure and BH the adjusted p-values are
>
> $$\tilde p_{(i)}^{\text{Holm}} = \max_{k \le i} \min{\mathopen{}\left\{1, (m - k + 1)\, p_{(k)}\right\}\mathclose{}},
> \qquad
> \tilde p_{(i)}^{\text{BH}} = \min_{k \ge i} \min{\mathopen{}\left\{1, \frac{m\, p_{(k)}}{k}\right\}\mathclose{}}.$$
>
> R computes all three with [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html). For the first ten genes:
>
> Show code
>
> ``` downlit
> data.frame(
>   gene = names(ten_genes),
>   p_value = ten_genes,
>   bonferroni = p.adjust(ten_genes, method = "bonferroni"),
>   holm = p.adjust(ten_genes, method = "holm"),
>   bh = p.adjust(ten_genes, method = "BH"),
>   row.names = NULL
> ) |>
>   dplyr::arrange(p_value) |>
>   dplyr::mutate(dplyr::across(p_value:bh, fmt_p)) |>
>   knitr::kable()
> ```
>
> | gene    | p_value  | bonferroni | holm     | bh       |
> |:--------|:---------|:-----------|:---------|:---------|
> | gene_2  | 3.78e-06 | 3.78e-05   | 3.78e-05 | 3.78e-05 |
> | gene_3  | 0.000642 | 0.00642    | 0.00578  | 0.00321  |
> | gene_7  | 0.078    | 0.78       | 0.624    | 0.26     |
> | gene_9  | 0.197    | 1          | 1        | 0.493    |
> | gene_10 | 0.28     | 1          | 1        | 0.56     |
> | gene_5  | 0.353    | 1          | 1        | 0.589    |
> | gene_4  | 0.711    | 1          | 1        | 0.859    |
> | gene_6  | 0.72     | 1          | 1        | 0.859    |
> | gene_8  | 0.773    | 1          | 1        | 0.859    |
> | gene_1  | 0.944    | 1          | 1        | 0.944    |
>
> Rejecting the hypotheses whose adjusted p-value is at most the level reproduces the rejection sets of the functions defined above, on all 2308 genes:
>
> ``` downlit
> levels_to_check <- c(0.01, 0.05, 0.1)
> sapply(levels_to_check, function(a) {
>   c(
>     bonferroni = all(
>       (p.adjust(khan_p, "bonferroni") <= a) == bonferroni_reject(khan_p, a)
>     ),
>     holm = all((p.adjust(khan_p, "holm") <= a) == holm_reject(khan_p, a)),
>     bh = all((p.adjust(khan_p, "BH") <= a) == bh_reject(khan_p, a))
>   )
> }) |>
>   `colnames<-`(levels_to_check)
> #>            0.01 0.05  0.1
> #> bonferroni TRUE TRUE TRUE
> #> holm       TRUE TRUE TRUE
> #> bh         TRUE TRUE TRUE
> ```
>
> The check confirms that the formulas and functions agree on these data at these levels; it is not a proof that they agree for every data set.

> **NOTE:**
>
> *Remark 10* (q-values). The BH adjusted p-value of a hypothesis is the smallest FDR level $q$ at which BH rejects it. Some authors call this a *q-value*. Storey [\[21\]](#ref-storey2002direct) defines the q-value with the same meaning, but estimates the fraction $m_0 / m$ of true null hypotheses from the p-values and multiplies by the estimate, $\hat\pi_0$, which is usually below 1. BH is the case $\hat\pi_0 = 1$, so Storey’s q-values are smaller, and reject more, when many null hypotheses are false.

# 7 Comparing the procedures

> **NOTE:**
>
> **Example 22 (Comparing the procedures in the simulated family)** Each procedure was run on the same simulated family of [Example 3](#exm-rejection-counts) in 2000 repetitions. The table collects the estimated FWER, FDR and power:
>
> ``` downlit
> comparison <- t(sapply(sim_counts, summarize_counts))
> rownames(comparison) <- c(
>   "Unadjusted", "Bonferroni", "Holm", "Benjamini-Hochberg"
> )
> knitr::kable(comparison, digits = 3)
> ```
>
> |                    |  FWER |   FDR | power |
> |:-------------------|------:|------:|------:|
> | Unadjusted         | 1.000 | 0.345 | 0.851 |
> | Bonferroni         | 0.043 | 0.003 | 0.146 |
> | Holm               | 0.040 | 0.003 | 0.146 |
> | Benjamini-Hochberg | 0.884 | 0.045 | 0.495 |
>
> Unadjusted testing has the highest power and no error control. The two FWER procedures keep the FWER below 0.05 and give up most of the power; Holm’s procedure never rejects fewer hypotheses than the Bonferroni correction. In this simulation BH has the highest power among the procedures that control an error rate, because it only promises to control the FDR. Its FWER is far above 0.05, which BH does not promise to control.

> **NOTE:**
>
> *Remark 11* (Choosing an error rate). Control the FWER when a single false positive is costly, as in a confirmatory trial that tests a handful of outcomes. Control the FDR when the rejections are leads to follow up, as in a screen of thousands of genes, where a small fraction of false leads is acceptable. The choice should be made before looking at the data.

# 8 Further reading

- Chapter 13 of James et al. [\[4\]](#ref-james2021islr2e) covers the same procedures, with labs. The [multiple testing lab](multiple-testing-lab.llms.md) works the book’s Chapter 13 lab in Python and in R.
- Chapter 15 of Efron and Hastie [\[20\]](#ref-efron2016computer) treats large-scale testing and the false discovery rate.
- Andrew Lin’s [notes on Stanford STATS 300C](https://web.stanford.edu/~lindrew/stats300C.pdf) (Emmanuel Candès, Spring 2025) are student-written and cover global testing, the false discovery rate, e-values and conformal inference.
- Will Fithian’s [Stat 212A, *Topics in Selective Inference*](https://www.stat.berkeley.edu/~wfithian/courses/stat212a/) (UC Berkeley, Fall 2015) has a syllabus, references and homework with solutions on inference after selection, including multiple testing.
- The [permutation tests](permutation-tests.llms.md) page computes valid p-values by relabeling the data, without a distributional model for the test statistic.

# Definitions on this page

- [Definition 1 (Outcome counts of a family of tests)](#def-rejection-counts)
- [Definition 2 (Family-wise error rate)](#def-fwer)
- [Definition 3 (Controlling the family-wise error rate)](#def-fwer-control)
- [Definition 4 (False discovery proportion)](#def-fdp)
- [Definition 5 (False discovery rate)](#def-fdr)
- [Definition 6 (Controlling the false discovery rate)](#def-fdr-control)
- [Definition 7 (Valid p-value)](#def-valid-p-value)
- [Definition 8 (Bonferroni correction)](#def-bonferroni)
- [Definition 9 (Holm cutoff rank)](#def-holm-cutoff)
- [Definition 10 (Holm’s step-down procedure)](#def-holm)
- [Definition 11 (Studentized range distribution)](#def-studentized-range)
- [Definition 12 (Tukey’s method)](#def-tukey)
- [Definition 13 (Contrast)](#def-contrast)
- [Definition 14 (Scheffé’s method)](#def-scheffe)
- [Definition 15 (Benjamini–Hochberg cutoff rank)](#def-bh-cutoff)
- [Definition 16 (Benjamini–Hochberg procedure)](#def-bh)
- [Definition 17 (Adjusted p-value)](#def-adjusted-p-value)

# References

\[1\]

Wikipedia contributors, “Multiple comparisons problem — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Multiple_comparisons_problem>

\[2\]

S. Holm, “A simple sequentially rejective multiple test procedure,” *Scandinavian Journal of Statistics*, vol. 6, no. 2, pp. 65–70, 1979.

\[3\]

Y. Benjamini and Y. Hochberg, “Controlling the false discovery rate: A practical and powerful approach to multiple testing,” *Journal of the Royal Statistical Society: Series B (Methodological)*, vol. 57, no. 1, pp. 289–300, 1995, doi: [10.1111/j.2517-6161.1995.tb02031.x](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x).

\[4\]

G. James, D. Witten, T. Hastie, and R. Tibshirani, *An introduction to statistical learning: With applications in R*, 2nd ed. Springer, 2021. doi: [10.1007/978-1-0716-1418-1](https://doi.org/10.1007/978-1-0716-1418-1).

\[5\]

J. Khan *et al.*, “Classification and diagnostic prediction of cancers using gene expression profiling and artificial neural networks,” *Nature Medicine*, vol. 7, no. 6, pp. 673–679, 2001, doi: [10.1038/89044](https://doi.org/10.1038/89044).

\[6\]

Wikipedia contributors, “Family-wise error rate — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Family-wise_error_rate>

\[7\]

Wikipedia contributors, “False discovery rate — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/False_discovery_rate>

\[8\]

Wikipedia contributors, “Bonferroni correction — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Bonferroni_correction>

\[9\]

Wikipedia contributors, “Boole’s inequality — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Boole%27s_inequality>

\[10\]

Wikipedia contributors, “Holm–bonferroni method — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Holm%E2%80%93Bonferroni_method>

\[11\]

G. James, D. Witten, T. Hastie, and R. Tibshirani, *ISLR2: Introduction to statistical learning, second edition*. 2022. doi: [10.32614/CRAN.package.ISLR2](https://doi.org/10.32614/CRAN.package.ISLR2).

\[12\]

Wikipedia contributors, “Studentized range distribution — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Studentized_range_distribution>

\[13\]

Wiktionary contributors, “Tukey’s method — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/Tukey%27s_method>

\[14\]

Wikipedia contributors, “Tukey’s range test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Tukey%27s_range_test>

\[15\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[16\]

Wikipedia contributors, “Contrast (statistics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Contrast_(statistics)>

\[17\]

Wikipedia contributors, “Scheffé’s method — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Scheff%C3%A9%27s_method>

\[18\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[19\]

Y. Benjamini and D. Yekutieli, “The control of the false discovery rate in multiple testing under dependency,” *The Annals of Statistics*, vol. 29, no. 4, 2001, doi: [10.1214/aos/1013699998](https://doi.org/10.1214/aos/1013699998).

\[20\]

B. Efron and T. Hastie, *Computer age statistical inference: Algorithms, evidence, and data science*. Cambridge University Press, 2016. doi: [10.1017/CBO9781316576533](https://doi.org/10.1017/CBO9781316576533).

\[21\]

J. D. Storey, “A direct approach to false discovery rates,” *Journal of the Royal Statistical Society: Series B (Statistical Methodology)*, vol. 64, no. 3, pp. 479–498, 2002, doi: [10.1111/1467-9868.00346](https://doi.org/10.1111/1467-9868.00346).

Back to top
