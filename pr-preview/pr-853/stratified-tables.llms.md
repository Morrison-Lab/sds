# Stratified Tables

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 00:41:51 (PST)

An association between two [binary variables](data.llms.md#def-binary-var) can change, or change direction, when the [sample](exploratory-descriptive.llms.md#def-sample) is divided by a third variable. The [odds ratio](categorical-tests.llms.md#def-odds-ratio) describes the association in one table. The sections that follow combine the odds ratios of several tables.

# 1 The Whickham survey

Researchers surveyed adults in Whickham, England, between 1972 and 1974, and recorded 20 years later which of them had died [\[1\]](#ref-appleton1996ignoring). [Table 1](#tbl-whickham) counts the 1,314 women who were either current smokers or had never smoked at the first survey, by age at that survey.

> **NOTE:**
>
> Show code
>
> ``` downlit
> # Counts of the women in mosaicData::Whickham, by age group.
> whickham <- tibble::tribble(
>   ~age, ~smoker_died, ~smoker_lived, ~never_died, ~never_lived,
>   "18-24", 2, 53, 1, 71,
>   "25-34", 3, 122, 4, 152,
>   "35-44", 10, 95, 7, 104,
>   "45-54", 28, 103, 12, 66,
>   "55-64", 52, 64, 41, 81,
>   "65-74", 31, 6, 101, 28,
>   "75+", 13, 0, 64, 0
> )
> whickham_header <- c(
>   "Age", "Smoker, died", "Smoker, alive",
>   "Never smoked, died", "Never smoked, alive"
> )
> knitr::kable(whickham, col.names = whickham_header)
> ```
>
> | Age   | Smoker, died | Smoker, alive | Never smoked, died | Never smoked, alive |
> |:------|-------------:|--------------:|-------------------:|--------------------:|
> | 18-24 |            2 |            53 |                  1 |                  71 |
> | 25-34 |            3 |           122 |                  4 |                 152 |
> | 35-44 |           10 |            95 |                  7 |                 104 |
> | 45-54 |           28 |           103 |                 12 |                  66 |
> | 55-64 |           52 |            64 |                 41 |                  81 |
> | 65-74 |           31 |             6 |                101 |                  28 |
> | 75+   |           13 |             0 |                 64 |                   0 |
>
> Table 1: Women in the Whickham survey, by age group, smoking, and whether they were alive 20 years later.

The counts are those of the `Whickham` dataset in the `mosaicData` R package.

# 2 Separate and combined tables

> **NOTE:**
>
> **Definition 1 (Stratum)**
>
> A **stratum** (plural **strata**) is the group of [observations](exploratory-descriptive.llms.md#def-observation) in a [sample](exploratory-descriptive.llms.md#def-sample) that share one value of a chosen variable [\[2\]](#ref-wikipedia_cmh). If observation $i$ has value $z_{i}$ of that variable, the stratum of value $z$ is
>
> $$S_z \stackrel{\text{def}}{=}{{\mathopen{}\left\{i : z_{i} = z\right\}\mathclose{}}}.
> \tag{1}$$

> **NOTE:**
>
> **Example 1 (Age groups in Whickham)**
>
> Age group is the chosen variable in [Table 1](#tbl-whickham), and it has seven values. So the women form seven [strata](#def-stratum), one for each line of the table.

> **NOTE:**
>
> **Definition 2 (Stratum-specific odds ratio)**
>
> Let a [sample](exploratory-descriptive.llms.md#def-sample) have $G$ [strata](#def-stratum), numbered $g= 1, \ldots, G$. In stratum $g$, let the [contingency table](exploratory-descriptive.llms.md#def-contingency-table) of a [binary](data.llms.md#def-binary-var) exposure and a binary [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) have cells ${a_{g}}$, ${b_{g}}$, ${c_{g}}$, and ${d_{g}}$, which add up to ${n_{g}}$:
>
> |  | Outcome = 1 | Outcome = 0 | [Sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) |
> |----|:--:|:--:|:--:|
> | Exposure = 1 | ${a_{g}}$ | ${b_{g}}$ | ${a_{g}} + {b_{g}}$ |
> | Exposure = 0 | ${c_{g}}$ | ${d_{g}}$ | ${c_{g}} + {d_{g}}$ |
> | Sum | ${a_{g}} + {c_{g}}$ | ${b_{g}} + {d_{g}}$ | ${n_{g}}$ |
>
> The [estimated](estimation.llms.md#def-estimate) **stratum-specific odds ratio** is the [odds ratio](categorical-tests.llms.md#def-odds-ratio) within stratum $g$ [\[3\]](#ref-wikipedia_odds_ratio), for a stratum with ${b_{g}} {c_{g}} > 0$:
>
> $${\hat{\text{ϙ}_{\omega}}_{g}} \stackrel{\text{def}}{=}\frac{{a_{g}} {d_{g}}}{{b_{g}} {c_{g}}}. \tag{2}$$

> **NOTE:**
>
> **Exercise 1 (Smoking and death in Whickham, for all ages combined)** Take death within 20 years as the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) and smoking as the exposure in [Table 1](#tbl-whickham).
>
> Compute the [odds ratio](categorical-tests.llms.md#def-odds-ratio) for the women of every age together.

> **NOTE:**
>
> *Solution 1*.
>
> Show code
>
> ``` downlit
> strata <- whickham |>
>   dplyr::rename(
>     a = smoker_died, b = smoker_lived,
>     c = never_died, d = never_lived
>   )
>
> crude <- strata |>
>   dplyr::summarize(a = sum(a), b = sum(b), c = sum(c), d = sum(d)) |>
>   dplyr::mutate(odds_ratio = a * d / (b * c))
> crude
> ```
>
> The [odds ratio](categorical-tests.llms.md#def-odds-ratio) is 0.68: the smokers had smaller [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of dying.

> **NOTE:**
>
> **Exercise 2 (Smoking and death in Whickham, by age group)** Take death within 20 years as the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) and smoking as the exposure in [Table 1](#tbl-whickham).
>
> Compute the [stratum-specific odds ratio](#def-stratum-odds-ratio) for each age group.

> **NOTE:**
>
> *Solution 2*.
>
> Show code
>
> ``` downlit
> strata <- strata |>
>   dplyr::mutate(n = a + b + c + d, odds_ratio = a * d / (b * c))
> strata |> dplyr::select(age, odds_ratio)
> ```
>
> The [odds ratio](categorical-tests.llms.md#def-odds-ratio) is greater than 1 in five of the six age groups that have one, and 0.93 in the other. The oldest group has no odds ratio, because every woman in it died. [Figure 1](#fig-whickham-odds-ratios) compares the age groups’ odds ratios with that of the combined table, from [Solution 1](#sol-whickham-crude-odds-ratio).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > strata_plot <- strata |>
> >   dplyr::filter(is.finite(odds_ratio)) |>
> >   labelled::set_variable_labels(
> >     odds_ratio = "Odds ratio of death, smokers vs. never smokers (log scale)",
> >     age = "Age at first survey"
> >   )
> >
> > strata_plot |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = odds_ratio, y = age) +
> >   ggplot2::geom_point(size = 3) +
> >   ggplot2::geom_vline(xintercept = 1) +
> >   ggplot2::geom_vline(xintercept = crude$odds_ratio, linetype = "dashed") +
> >   ggplot2::scale_x_log10()
> > ```
> >
> > [![One dot for each of six age groups at its odds ratio, on a logarithmic axis. Five dots lie to the right of the solid line at 1 and one lies slightly to its left. A dashed line for all women together lies to the left of every dot.](stratified-tables_files/figure-html/whickham-odds-ratios-plot-1.png)](stratified-tables_files/figure-html/whickham-odds-ratios-plot-1.png "Figure 1: The odds ratio of death in each age group. The solid line marks an odds ratio of 1, and the dashed line marks the odds ratio for the women of every age together.")
> >
> > Figure 1: The [odds ratio](categorical-tests.llms.md#def-odds-ratio) of death in each age group. The solid line marks an odds ratio of 1, and the dashed line marks the odds ratio for the women of every age together.

> **NOTE:**
>
> **Definition 3 (Simpson’s paradox)**
>
> **Simpson’s paradox** is a reversal of an association when [strata](#def-stratum) are combined: two variables are associated in one direction within every stratum, and in the other direction in the combined table [\[4\]](#ref-wikipedia_simpsons_paradox), [\[5\]](#ref-wiktionary_simpsons_paradox). With two [binary variables](data.llms.md#def-binary-var), the [stratum-specific odds ratios](#def-stratum-odds-ratio) are all on one side of 1 and the [odds ratio](categorical-tests.llms.md#def-odds-ratio) of the combined table is on the other.

> **NOTE:**
>
> **Example 2 (Age, smoking, and death in Whickham)** In [Solution 2](#sol-whickham-odds-ratios), one age group has an [odds ratio](categorical-tests.llms.md#def-odds-ratio) slightly below 1 and another has none. Few women died in the first, and none survived in the second. Joining each of them to the age group beside it leaves five [strata](#def-stratum):
>
> Show code
>
> ``` downlit
> five_groups <- strata |>
>   dplyr::mutate(
>     age = dplyr::case_match(
>       age,
>       c("18-24", "25-34") ~ "18-34",
>       c("65-74", "75+") ~ "65+",
>       .default = age
>     )
>   ) |>
>   dplyr::summarize(
>     a = sum(a), b = sum(b), c = sum(c), d = sum(d),
>     .by = age
>   ) |>
>   dplyr::mutate(odds_ratio = a * d / (b * c))
> five_groups
> ```
>
> The odds ratio is now greater than 1 in every stratum, and it is still 0.68 for the women of every age together. This reversal is [Simpson’s paradox](#def-simpsons-paradox).
>
> [Figure 2](#fig-whickham-age) shows why it happens. The older women were less often smokers and much more often died. So the women who had never smoked were older on average, and their age raised the share of them who died.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > whickham_age <- strata |>
> >   dplyr::mutate(smoked = 100 * (a + b) / n, died = 100 * (a + c) / n) |>
> >   dplyr::select(age, smoked, died) |>
> >   tidyr::pivot_longer(!age, names_to = "group", values_to = "percent") |>
> >   labelled::set_variable_labels(
> >     age = "Age at first survey",
> >     percent = "Percentage of the age group",
> >     group = "Women who"
> >   )
> >
> > whickham_age |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = age, y = percent, colour = group, shape = group, group = group
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_point(size = 3)
> > ```
> >
> > [![Two lines across the seven age groups. The percentage of women who died rises from about 2 percent at ages 18 to 24 to 100 percent at 75 and over. The percentage who smoked is highest, above 60 percent, at ages 45 to 54, and falls to about 17 percent at 75 and over.](stratified-tables_files/figure-html/whickham-age-plot-1.png)](stratified-tables_files/figure-html/whickham-age-plot-1.png "Figure 2: The percentage of each age group who smoked at the first survey, and the percentage who died within 20 years.")
> >
> > Figure 2: The percentage of each age group who smoked at the first survey, and the percentage who died within 20 years.

# 3 One odds ratio for all strata

> **NOTE:**
>
> **Definition 4 (Mantel-Haenszel odds ratio)**
>
> With the cells of [Definition 2](#def-stratum-odds-ratio), the **Mantel-Haenszel odds ratio** is one [estimate](estimation.llms.md#def-estimate) of an [odds ratio](categorical-tests.llms.md#def-odds-ratio) that all $G$ [strata](#def-stratum) share [\[2\]](#ref-wikipedia_cmh), [\[3\]](#ref-wikipedia_odds_ratio), [\[6\]](#ref-mantel1959statistical):
>
> $${\hat{\text{ϙ}_{\omega}}_{\text{MH}}}
> \stackrel{\text{def}}{=}\frac{\sum_{g=1}^{G} {a_{g}} {d_{g}} / {n_{g}}}{\sum_{g=1}^{G} {b_{g}} {c_{g}} / {n_{g}}}.
> \tag{3}$$

> **NOTE:**
>
> **Example 3 (Smoking and death in Whickham, within age groups)**
>
> Show code
>
> ``` downlit
> mh <- strata |>
>   dplyr::mutate(agreeing = a * d / n, opposing = b * c / n) |>
>   dplyr::summarize(
>     numerator = sum(agreeing),
>     denominator = sum(opposing)
>   ) |>
>   dplyr::mutate(odds_ratio = numerator / denominator)
> mh
> ```
>
> Among women of the same age group, the [estimated](estimation.llms.md#def-estimate) [odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) of death within 20 years are 1.52 times as large for smokers. The combined table’s 0.68 pointed the other way. The oldest group adds 0 to both [sums](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation), so it does not change the estimate. [Figure 3](#fig-whickham-mh) shows the estimate among the [odds ratios](categorical-tests.llms.md#def-odds-ratio) it combines.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > strata_plot |>
> >   labelled::set_variable_labels(n = "Women") |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = odds_ratio, y = age, size = n) +
> >   ggplot2::geom_point() +
> >   ggplot2::geom_vline(xintercept = mh$odds_ratio, linetype = "dotted") +
> >   ggplot2::geom_vline(xintercept = crude$odds_ratio, linetype = "dashed") +
> >   ggplot2::scale_x_log10()
> > ```
> >
> > [![The dots of the six age groups' odds ratios again, on a logarithmic axis, with the size of a dot growing with the number of women. A dotted line at the Mantel-Haenszel odds ratio, about 1.5, passes close to the four middle dots. The dashed line for all women together is far to its left.](stratified-tables_files/figure-html/whickham-mh-plot-1.png)](stratified-tables_files/figure-html/whickham-mh-plot-1.png "Figure 3: The dotted line marks the Mantel-Haenszel odds ratio, and the dashed line marks the odds ratio for the women of every age together.")
> >
> > Figure 3: The dotted line marks the [Mantel-Haenszel odds ratio](#def-mantel-haenszel-odds-ratio), and the dashed line marks the [odds ratio](categorical-tests.llms.md#def-odds-ratio) for the women of every age together.

> **NOTE:**
>
> **Exercise 3 (The Mantel-Haenszel odds ratio in terms of the stratum odds ratios)** Let every [stratum](#def-stratum) have a positive product ${b_{g}} {c_{g}}$, and let ${w_{g}} \stackrel{\text{def}}{=}{b_{g}} {c_{g}} / {n_{g}}$.
>
> Express the [Mantel-Haenszel odds ratio](#def-mantel-haenszel-odds-ratio) in terms of the weights ${w_{g}}$ and the [stratum-specific odds ratios](#def-stratum-odds-ratio) ${\hat{\text{ϙ}_{\omega}}_{g}}$.

> **NOTE:**
>
> *Solution 3*. First, each term of the [numerator](https://morrison-lab.github.io/mds/algebra-sums.html#def-quotient):
>
> $$\begin{aligned}
> \frac{{a_{g}} {d_{g}}}{{n_{g}}}
> &= \frac{{b_{g}} {c_{g}}}{{n_{g}}} \cdot \frac{{a_{g}} {d_{g}}}{{b_{g}} {c_{g}}}
> && \text{(multiply and divide by } {b_{g}} {c_{g}} > 0 \text{)}
> \\ &= {w_{g}} \cdot \frac{{a_{g}} {d_{g}}}{{b_{g}} {c_{g}}}
> && \text{(definition of } {w_{g}} \text{)}
> \\ &= {w_{g}} \, {\hat{\text{ϙ}_{\omega}}_{g}}
> && \text{(stratum-specific odds ratio)}
> \end{aligned}
> \tag{4}$$
>
> Then the [estimate](estimation.llms.md#def-estimate):
>
> $$\begin{aligned}
> {\hat{\text{ϙ}_{\omega}}_{\text{MH}}}
> &= \frac{\sum_{g=1}^{G} {a_{g}} {d_{g}} / {n_{g}}}{\sum_{g=1}^{G} {b_{g}} {c_{g}} / {n_{g}}}
> && \text{(Mantel-Haenszel odds ratio)}
> \\ &= \frac{\sum_{g=1}^{G} {w_{g}} \, {\hat{\text{ϙ}_{\omega}}_{g}}}{\sum_{g=1}^{G} {b_{g}} {c_{g}} / {n_{g}}}
> && \text{(each term of the numerator)}
> \\ &= \frac{\sum_{g=1}^{G} {w_{g}} \, {\hat{\text{ϙ}_{\omega}}_{g}}}{\sum_{g=1}^{G} {w_{g}}}
> && \text{(definition of } {w_{g}} \text{)}
> \end{aligned}
> \tag{5}$$

> **NOTE:**
>
> **Proposition 1 (The Mantel-Haenszel odds ratio is a weighted average of the stratum odds ratios)** Let every [stratum](#def-stratum) have a positive product ${b_{g}} {c_{g}}$. The [Mantel-Haenszel odds ratio](#def-mantel-haenszel-odds-ratio) is the [weighted average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-average) of the [stratum-specific odds ratios](#def-stratum-odds-ratio) with weights ${w_{g}} = {b_{g}} {c_{g}} / {n_{g}}$:
>
> $${\hat{\text{ϙ}_{\omega}}_{\text{MH}}}
> = \frac{\sum_{g=1}^{G} {w_{g}} \, {\hat{\text{ϙ}_{\omega}}_{g}}}{\sum_{g=1}^{G} {w_{g}}}.
> \tag{6}$$

> **NOTE:**
>
> *Proof*. By [Solution 3](#sol-mantel-haenszel-weights).

> **NOTE:**
>
> **Example 4 (The weights of the age groups in Whickham)** In the six age groups with ${b_{g}} {c_{g}} > 0$, [Proposition 1](#prp-mantel-haenszel-weights) gives the same [estimate](estimation.llms.md#def-estimate) as [Example 3](#exm-mantel-haenszel-odds-ratio):
>
> Show code
>
> ``` downlit
> mh_weights <- strata |>
>   dplyr::filter(b * c > 0) |>
>   dplyr::mutate(weight = b * c / n, share = weight / sum(weight)) |>
>   dplyr::select(age, odds_ratio, weight, share)
> mh_weights
> ```
>
> Show code
>
> ``` downlit
>
> mh_weights |>
>   dplyr::summarize(weighted_average = stats::weighted.mean(odds_ratio, weight))
> ```
>
> [Figure 4](#fig-whickham-weights) shows each group’s share of the weight. The youngest group has the largest [odds ratio](categorical-tests.llms.md#def-odds-ratio), 2.68, and almost no weight, because only 3 of its women died.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > weights_plot <- mh_weights |>
> >   dplyr::mutate(percent = 100 * share) |>
> >   labelled::set_variable_labels(
> >     age = "Age at first survey",
> >     percent = "Percentage of the total weight"
> >   )
> >
> > weights_plot |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = percent, y = age) +
> >   ggplot2::geom_col()
> > ```
> >
> > [![A bar for each of six age groups with its share of the total weight. The bar for ages 18 to 24 is the shortest, near 1 percent. The bar for ages 55 to 64 is the longest.](stratified-tables_files/figure-html/whickham-weights-plot-1.png)](stratified-tables_files/figure-html/whickham-weights-plot-1.png "Figure 4: The share of each age group in the Mantel-Haenszel odds ratio.")
> >
> > Figure 4: The share of each age group in the [Mantel-Haenszel odds ratio](#def-mantel-haenszel-odds-ratio).

# 4 Tests for stratified tables

## 4.1 Independence within strata

> **NOTE:**
>
> **Definition 5 (Mantel-Haenszel test)**
>
> The **Mantel-Haenszel test** (also called the **Cochran-Mantel-Haenszel test**) assesses the [null hypothesis](inference.llms.md#def-null-hypothesis) that exposure and [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) within every [stratum](#def-stratum) [\[2\]](#ref-wikipedia_cmh), [\[6\]](#ref-mantel1959statistical). It compares each cell ${a_{g}}$ of [Definition 2](#def-stratum-odds-ratio) with its [expected count under independence](categorical-tests.llms.md#def-expected-count), ${E_{g}}$. Its [statistic](sufficiency.llms.md#def-statistic) is
>
> $${X^{2}_{\text{MH}}}
> \stackrel{\text{def}}{=}\frac{{\mathopen{}\left({\sum_{g=1}^{G} \mathopen{}\left({a_{g}} - {E_{g}}\right)\mathclose{}}\right)\mathclose{}}^{2}}{\sum_{g=1}^{G} {V_{g}}}.
> \tag{7}$$
>
> In it, ${E_{g}}$ is $\mathopen{}\left({a_{g}} + {b_{g}}\right)\mathclose{} \mathopen{}\left({a_{g}} + {c_{g}}\right)\mathclose{} / {n_{g}}$, and ${V_{g}}$ is the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of ${a_{g}}$ under the null hypothesis, with the margins of the table held fixed:
>
> $${V_{g}} \stackrel{\text{def}}{=}\frac{\mathopen{}\left({a_{g}} + {b_{g}}\right)\mathclose{} \mathopen{}\left({c_{g}} + {d_{g}}\right)\mathclose{} \mathopen{}\left({a_{g}} + {c_{g}}\right)\mathclose{} \mathopen{}\left({b_{g}} + {d_{g}}\right)\mathclose{}}{{n_{g}}^2 \mathopen{}\left({n_{g}} - 1\right)\mathclose{}}. \tag{8}$$
>
> Its [p-value](inference.llms.md#def-p-value) is ${\Pr\mathopen{}\left(W \ge {X^{2}_{\text{MH}}}\right)\mathclose{}}$, where $W$ has the [chi-square distribution](inference.llms.md#def-chi-square-dist) $\chi^{2}_{1}$.

> **NOTE:**
>
> **Example 5 (Testing smoking and death in Whickham, within age groups)**
>
> Show code
>
> ``` downlit
> mh_test <- strata |>
>   dplyr::mutate(
>     expected = (a + b) * (a + c) / n,
>     variance = (a + b) * (c + d) * (a + c) * (b + d) / (n^2 * (n - 1))
>   ) |>
>   dplyr::summarize(statistic = sum(a - expected)^2 / sum(variance)) |>
>   dplyr::mutate(p_value = stats::pchisq(statistic, df = 1, lower.tail = FALSE))
> mh_test
> ```
>
> [`mantelhaen.test()`](https://rdrr.io/r/stats/mantelhaen.test.html) with `correct = FALSE` reports the same [statistic](sufficiency.llms.md#def-statistic) and [p-value](inference.llms.md#def-p-value), and the [estimate](estimation.llms.md#def-estimate) of [Example 3](#exm-mantel-haenszel-odds-ratio):
>
> Show code
>
> ``` downlit
> n_strata <- nrow(strata)
> table_dim <- c(2, 2, n_strata)
> tables <- strata |>
>   dplyr::select(a, c, b, d) |>
>   as.matrix() |>
>   t() |>
>   array(dim = table_dim)
> mantelhaen.test(tables, correct = FALSE)
> #> 
> #>  Mantel-Haenszel chi-squared test without continuity correction
> #> 
> #> data:  tables
> #> Mantel-Haenszel X-squared = 5.545, df = 1, p-value = 0.0185
> #> alternative hypothesis: true common odds ratio is not equal to 1
> #> 95 percent confidence interval:
> #>  1.07223 2.16292
> #> sample estimates:
> #> common odds ratio 
> #>           1.52287
> ```
>
> A p-value this small would be unusual if smoking and death were [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) among women of the same age group. [Figure 5](#fig-whickham-mh-test) shows which groups had more deaths of smokers than their [expected counts](categorical-tests.llms.md#def-expected-count).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > excess <- strata |>
> >   dplyr::mutate(excess = a - (a + b) * (a + c) / n) |>
> >   labelled::set_variable_labels(
> >     age = "Age at first survey",
> >     excess = "Deaths of smokers, observed minus expected"
> >   )
> >
> > excess |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = excess, y = age) +
> >   ggplot2::geom_col() +
> >   ggplot2::geom_vline(xintercept = 0)
> > ```
> >
> > [![A bar for each of the seven age groups with the observed minus the expected number of deaths of smokers. The bars for ages 45 to 54 and 55 to 64 are the longest and point right. The bar for ages 25 to 34 points slightly left, and there is no bar at 75 and over.](stratified-tables_files/figure-html/whickham-mh-test-plot-1.png)](stratified-tables_files/figure-html/whickham-mh-test-plot-1.png "Figure 5: The observed number of deaths of smokers in each age group minus the expected count. The Mantel-Haenszel test uses the sum of these differences.")
> >
> > Figure 5: The observed number of deaths of smokers in each age group minus the [expected count](categorical-tests.llms.md#def-expected-count). The [Mantel-Haenszel test](#def-mantel-haenszel-test) uses the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of these differences.

> **NOTE:**
>
> *Remark 1* (The hypergeometric mean and variance). Hold the four margins of the table of [stratum](#def-stratum) $g$ fixed. If exposure and [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt), its top-left cell then has the hypergeometric [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of [Fisher’s exact test](categorical-tests.llms.md#def-fishers-exact), and ${E_{g}}$ and ${V_{g}}$ are the mean and the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of that distribution.

## 4.2 The same odds ratio in every stratum

> **NOTE:**
>
> **Definition 6 (Woolf’s test of homogeneity)**
>
> **Woolf’s test** assesses the [null hypothesis](inference.llms.md#def-null-hypothesis) that the [odds ratio](categorical-tests.llms.md#def-odds-ratio) is the same in every [stratum](#def-stratum), for strata in which no cell is 0 [\[7\]](#ref-woolf1955estimating). Let $\ell_{g} = {\operatorname{log}\mathopen{}\left\{{\hat{\text{ϙ}_{\omega}}_{g}}\right\}\mathclose{}}$ be the [logarithm](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) of the [stratum-specific odds ratio](#def-stratum-odds-ratio). Its [estimated](estimation.llms.md#def-estimate) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\hat{V}_{g}}$ is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the [reciprocals](https://morrison-lab.github.io/mcs/chapters/sets.html#def-reciprocal) of the cells, and its weight is ${u_{g}} = 1 / {\hat{V}_{g}}$:
>
> $${\hat{V}_{g}} \stackrel{\text{def}}{=}
> \frac{1}{{a_{g}}} + \frac{1}{{b_{g}}} + \frac{1}{{c_{g}}} + \frac{1}{{d_{g}}}.
> \tag{9}$$
>
> With the [weighted average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-average) $\hat{\ell} = \sum_{g=1}^{G} {u_{g}} \ell_{g} / \sum_{g=1}^{G} {u_{g}}$, the [statistic](sufficiency.llms.md#def-statistic) is
>
> $${X^{2}_{\text{W}}}\stackrel{\text{def}}{=}\sum_{g=1}^{G} {u_{g}} {\mathopen{}\left(\ell_{g} - \hat{\ell}\right)\mathclose{}}^{2}.
> \tag{10}$$
>
> Its [p-value](inference.llms.md#def-p-value) is ${\Pr\mathopen{}\left(W \ge {X^{2}_{\text{W}}}\right)\mathclose{}}$, where $W$ has the [chi-square distribution](inference.llms.md#def-chi-square-dist) $\chi^{2}_{G-1}$.

> **NOTE:**
>
> **Example 6 (Comparing the odds ratios of the age groups in Whickham)**
>
> Show code
>
> ``` downlit
> woolf <- strata |>
>   dplyr::filter(a * b * c * d > 0) |>
>   dplyr::mutate(
>     log_or = log(odds_ratio),
>     weight = 1 / (1 / a + 1 / b + 1 / c + 1 / d)
>   ) |>
>   dplyr::summarize(
>     average = stats::weighted.mean(log_or, weight),
>     statistic = sum(weight * (log_or - average)^2),
>     df = dplyr::n() - 1
>   ) |>
>   dplyr::mutate(p_value = stats::pchisq(statistic, df = df, lower.tail = FALSE))
> woolf
> ```
>
> The calculation leaves out the oldest group, in which no woman survived. The [p-value](inference.llms.md#def-p-value) is 0.98, so differences as large as those in [Figure 1](#fig-whickham-odds-ratios) often happen by chance when all six age groups share one [odds ratio](categorical-tests.llms.md#def-odds-ratio). One [Mantel-Haenszel odds ratio](#def-mantel-haenszel-odds-ratio) is then a reasonable summary of them.

> **NOTE:**
>
> *Remark 2* (A large p-value does not show that the odds ratios are equal). Each [stratum](#def-stratum) holds only part of the [sample](exploratory-descriptive.llms.md#def-sample), so [Woolf’s test](#def-woolf-test) often misses a real difference between [odds ratios](categorical-tests.llms.md#def-odds-ratio). Read a plot such as [Figure 1](#fig-whickham-odds-ratios) beside the [p-value](inference.llms.md#def-p-value). When some odds ratios are far below 1 and others far above it, one summary would mislead.

# 5 Further reading

- Vittinghoff et al. [\[8\]](#ref-vittinghoff2e) is a textbook on regression in biostatistics, the next step when there are several variables to adjust for.
- The *Regression Models for Epidemiology* notes explain [collapsibility](https://morrison-lab.github.io/rme/chapters/odds-ratio-alternatives.html#def-collapsibility): an [odds ratio](categorical-tests.llms.md#def-odds-ratio) can change when a variable is adjusted for, even without confounding.

# Definitions on this page

- [Definition 1 (Stratum)](#def-stratum)
- [Definition 2 (Stratum-specific odds ratio)](#def-stratum-odds-ratio)
- [Definition 3 (Simpson’s paradox)](#def-simpsons-paradox)
- [Definition 4 (Mantel-Haenszel odds ratio)](#def-mantel-haenszel-odds-ratio)
- [Definition 5 (Mantel-Haenszel test)](#def-mantel-haenszel-test)
- [Definition 6 (Woolf’s test of homogeneity)](#def-woolf-test)

# References

\[1\]

D. R. Appleton, J. M. French, and M. P. J. Vanderpump, “Ignoring a covariate: An example of Simpson’s paradox,” *The American Statistician*, vol. 50, no. 4, pp. 340–341, 1996, doi: [10.1080/00031305.1996.10473563](https://doi.org/10.1080/00031305.1996.10473563).

\[2\]

Wikipedia contributors, “Cochran–Mantel–Haenszel statistics — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Cochran%E2%80%93Mantel%E2%80%93Haenszel_statistics>

\[3\]

Wikipedia contributors, “Odds ratio — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Odds_ratio>

\[4\]

Wikipedia contributors, “Simpson’s paradox — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Simpson%27s_paradox>

\[5\]

Wiktionary contributors, “Simpson’s paradox — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/Simpson%27s_paradox>

\[6\]

N. Mantel and W. Haenszel, “Statistical aspects of the analysis of data from retrospective studies of disease,” *Journal of the National Cancer Institute*, vol. 22, no. 4, pp. 719–748, 1959, doi: [10.1093/jnci/22.4.719](https://doi.org/10.1093/jnci/22.4.719).

\[7\]

B. Woolf, “On estimating the relation between blood group and disease,” *Annals of Human Genetics*, vol. 19, no. 4, pp. 251–253, 1955, doi: [10.1111/j.1469-1809.1955.tb01348.x](https://doi.org/10.1111/j.1469-1809.1955.tb01348.x).

\[8\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

Back to top
