# Multiple Testing Lab

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-22 13:25:36 (PST)

Show code

``` downlit
# The Python chunks on this page import ISLP, matplotlib, numpy, pandas,
# scipy and statsmodels; reticulate provisions them.
py_packages <- c(
  "ISLP", "matplotlib", "numpy", "pandas", "scipy", "statsmodels"
)
library(reticulate) # nolint: undesirable_function_linter
library(tidymodels) # nolint: undesirable_function_linter
py_require(py_packages)
```

# 1 The Chapter 13 lab of *An Introduction to Statistical Learning*

This page holds the code lab for the [multiple testing](multiple-testing.llms.md) notes.

Each solution shows the code in Python and in R.

Source: Section 13.6 of the book [\[1\]](#ref-james2023introduction) is the source of these exercises. The Python code uses pandas, matplotlib, NumPy, SciPy, plus statsmodels, while the R code uses the tidyverse.

# 2 Exploring the Fund data

Monthly excess returns of 2000 fund managers over 50 months make up the `Fund` [data](model-validation.llms.md#def-data-set) [\[1, Sec. 13.6\]](#ref-james2023introduction). The data ship as the `Fund` data frame in the R package [`ISLR2`](https://CRAN.R-project.org/package=ISLR2) [\[2\]](#ref-james2022islr2) and in the Python package [`ISLP`](https://pypi.org/project/ISLP/) [\[3\]](#ref-hastie2026islp), with one [column](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column) per manager and one [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) per month, so the code on this page loads them from those packages. The returns are simulated, not observed [\[2\]](#ref-james2022islr2), help page for`Fund`. A manager’s excess return is the manager’s return minus a benchmark’s, so a manager with no skill has an excess return of zero on average.

Dataset 1: The fund manager (`Fund`) data

## R

Code: load the Fund data and show it

``` downlit
fund_preview <- ISLR2::Fund |>
  tibble::as_tibble()
fund_preview
```

Code: summarize the managers’ excess returns in the Fund data

``` downlit
dim(fund_preview)
#> [1]   50 2000
fund_preview |>
  is.na() |>
  sum()
#> [1] 0
# With one column per manager, a table of each variable would have
# 2,000 rows, so compute each manager's mean and standard deviation
# and summarize how those two vary across the managers.
fund_preview |>
  tidyr::pivot_longer(
    dplyr::everything(),
    names_to = "manager",
    values_to = "excess_return"
  ) |>
  dplyr::summarise(
    mean = mean(excess_return, na.rm = TRUE),
    sd = sd(excess_return, na.rm = TRUE),
    .by = manager
  ) |>
  gtsummary::tbl_summary(
    include = -manager,
    type = gtsummary::everything() ~ "continuous",
    missing_text = "Missing"
  ) |>
  gtsummary::add_stat_label() |>
  gtsummary::as_flex_table()
```

| Characteristic        | N = 2,000           |
|-----------------------|---------------------|
| mean, Median (Q1, Q3) | -0.04 (-0.74, 0.68) |
| sd, Median (Q1, Q3)   | 7.04 (5.05, 8.62)   |

## Python

Code: load the Fund data and show it

``` python
import pandas as pd
from ISLP import load_data

fund_preview = load_data("Fund")
fund_preview
#>      Manager1   Manager2   Manager3  ...  Manager1998  Manager1999  Manager2000
#> 0   -3.341992  -4.167469   9.389223  ...    -1.534710    -3.359419     6.585654
#> 1    3.759627  12.525254   3.403366  ...    -0.073008    -8.547683    -2.382629
#> 2   12.970091  -2.581061  -0.824734  ...     0.005562    -5.105035     2.292429
#> 3   -4.874630   7.981743  -4.026743  ...    -1.048299    -0.016154     1.196832
#> 4    2.019279  -5.370236  -4.854669  ...     2.488612     0.032060    -7.510032
#> 5    3.415439 -10.647755  16.549797  ...    -0.137823    10.510394     2.984115
#> 6    7.193738  -1.205938   8.399702  ...     0.974756    -2.400597    -2.840203
#> 7    0.972538   6.028601  16.260359  ...     1.695807    -0.356199    10.418316
#> 8   15.573899   7.197357  -1.612454  ...     1.117535    -4.636334     0.508280
#> 9    1.635003  10.257006  -1.093647  ...    -1.883687    -0.718631     7.474730
#> 10   5.287935  -9.626878  -6.069565  ...     0.758881     1.212687     5.116861
#> 11   8.991182  12.323770  -0.355840  ...     1.658391    -5.789563     2.888022
#> 12  -0.031867  -3.390801   4.957171  ...    -0.650920    -1.745500    -3.492869
#> 13  -4.279154   1.559158  11.481544  ...    -0.438436     5.993660     2.015643
#> 14  14.246191   3.559523   5.636094  ...    -1.287517     0.213635     1.358994
#> 15 -12.625709  -4.062344   4.840380  ...     0.979046     1.148703    -6.122679
#> 16   8.314030 -10.837227  10.540220  ...    -0.324227    -0.370287    -1.229661
#> 17   2.781186  -2.104321   9.923757  ...    -0.125676     2.646920     1.418817
#> 18   9.195191   1.133966   2.270716  ...    -1.223979    -2.105299     3.716732
#> 19   5.383877  -4.496195  -4.274503  ...    -1.977991     1.586593     1.620753
#> 20  16.272040  -4.644405  10.615580  ...    -0.486475     1.288131     3.754551
#> 21  -5.331217   2.549282   2.507987  ...     0.164515     1.693974     2.110926
#> 22  12.981861  -0.163945  14.068196  ...     1.338773    -1.403556     8.304788
#> 23  15.378120   3.149261  -1.680615  ...    -0.109284    -0.115596    -5.000039
#> 24   2.578536   0.341438  -6.193488  ...    -0.421611    -3.803831    -5.554884
#> 25 -13.548972  -4.562997   5.440534  ...     1.610055    -0.446852    -1.313333
#> 26   5.679112   8.141491  -3.438028  ...     1.724273    -0.575970     4.923144
#> 27  -1.370197   5.085672   6.185040  ...    -0.470642    -2.794902     3.409684
#> 28   7.746818   6.699066 -11.193045  ...     1.830010     1.915032     0.765964
#> 29   4.447542  -7.453333 -11.328671  ...    -0.584934     2.433682    -5.425927
#> 30   7.397143   6.374124   6.560129  ...     1.412398     4.981741     4.050216
#> 31   4.640048  -9.095409   3.920895  ...     1.576177    -1.146223   -11.407383
#> 32   9.610980  -2.415117   7.893301  ...     0.110111     1.111660    -3.577596
#> 33   0.680666  -7.236275 -13.342552  ...     1.491945    -4.818450    -6.808762
#> 34  -2.552639 -12.038772  10.405078  ...     0.317574    -4.156702    -3.908504
#> 35  -1.364304  11.121954  10.316198  ...     0.168052     6.458413    -3.455227
#> 36  -8.784683  -3.104881   9.077442  ...     0.634679     1.115192    10.298176
#> 37  -3.379215  -0.985886   7.270655  ...     1.000359    -6.686276     6.681286
#> 38  -1.124039  -1.573624  17.006044  ...     0.637291    -2.495912    -2.766528
#> 39   0.927801   2.872526  -9.205903  ...     1.048537     1.610299    -4.179105
#> 40   0.027933   9.847658  -2.801962  ...     0.181790     3.586991     4.577482
#> 41 -10.315104  10.311810   4.500172  ...     1.788593    -1.898624    -2.080827
#> 42  -2.979550  -6.152025  -4.448557  ...    -0.490541    -1.768348     1.002764
#> 43  15.042629  -7.156896   2.115913  ...     1.275383     0.661441    -4.182573
#> 44   6.632701  -8.043164   6.975231  ...    -1.294427    -0.373932    -5.548404
#> 45  15.616219  -6.551434  -3.320990  ...    -0.233766    -4.885333     2.256023
#> 46   0.540664  11.910643   6.319637  ...     1.071470    -3.789881    -8.273449
#> 47   1.949741   0.694124   5.531218  ...     1.232276     2.526714    -3.757178
#> 48   1.337127  -4.192342  -4.446701  ...     0.795808     7.523841     2.254758
#> 49  -5.323614  -2.804695  -5.848912  ...     2.052304    -3.432752     6.680242
#> 
#> [50 rows x 2000 columns]
```

Code: summarize the managers’ excess returns in the Fund data

``` python
fund_preview.info()
#> <class 'pandas.DataFrame'>
#> RangeIndex: 50 entries, 0 to 49
#> Columns: 2000 entries, Manager1 to Manager2000
#> dtypes: float64(2000)
#> memory usage: 781.4 KB
print(fund_preview.isna().sum().sum())
#> 0
managers = pd.DataFrame({
    "mean": fund_preview.mean(),
    "sd": fund_preview.std(),
})
print(managers.describe())
#>               mean           sd
#> count  2000.000000  2000.000000
#> mean     -0.030184     6.673242
#> std       1.360138     2.331240
#> min      -4.809103     0.221510
#> 25%      -0.736572     5.054096
#> 50%      -0.036087     7.040215
#> 75%       0.680520     8.618827
#> max       4.873134     9.997874
```

> **NOTE:**
>
> **Exercise 1 (Lab: the first manager’s mean return)** Use the [`Fund` data](#dat-fund).
>
> What is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the excess returns of `Manager1`?
>
> > **TIP:**
> >
> > [Load the data](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-pandas) into a table, then apply a summary function to one [column](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column).

> **NOTE:**
>
> *Solution 1*.
>
> ## Python
>
> Show code
>
> ``` python
> from ISLP import load_data
>
> fund = load_data("Fund")
> fund_mean = fund["Manager1"].mean().item()
> round(fund_mean, 2)
> #> 3.0
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> fund <- ISLR2::Fund
> fund_mean <- mean(fund$Manager1)
> fund_mean
> #> [1] 3
> ```
>
> Over 50 months, `Manager1` has a [mean](exploratory-descriptive.llms.md#def-sample-mean) excess return of 3.

> **NOTE:**
>
> **Exercise 2 (Lab: the spread of the first manager’s returns)** Use the [`Fund` data](#dat-fund).
>
> What is the [sample standard deviation](exploratory-descriptive.llms.md#def-sample-sd) of the excess returns of `Manager1`?
>
> > **TIP:**
> >
> > Apply a summary function to the `Manager1` [column](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column), as in [Solution 1](#sol-lab-fund-mean).

> **NOTE:**
>
> *Solution 2*. This solution continues [Solution 1](#sol-lab-fund-mean).
>
> ## Python
>
> Show code
>
> ``` python
> fund_sd = fund["Manager1"].std().item()
> round(fund_sd, 2)
> #> 7.42
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> fund_sd <- sd(fund$Manager1)
> fund_sd
> #> [1] 7.4162
> ```
>
> `Manager1`’s excess returns have a [standard deviation](exploratory-descriptive.llms.md#def-sample-sd) of 7.42.

> **NOTE:**
>
> **Exercise 3 (Lab: a histogram of the managers’ mean returns)** Use the [`Fund` data](#dat-fund).
>
> Draw a [histogram](exploratory-descriptive.llms.md#def-histogram) of the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) excess return of each of the managers.
>
> > **TIP:**
> >
> > [Summarize each column of the table](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-pandas) to get one value per manager, then [draw a histogram](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-plots) of those values.

> **NOTE:**
>
> *Solution 3*. This solution continues [Solution 1](#sol-lab-fund-mean).
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` python
> > import matplotlib.pyplot as plt
> >
> > fund_means = fund.mean()
> > fig, ax = plt.subplots(figsize=(6, 4), layout="constrained")
> > ax.hist(fund_means, bins=30);
> > ax.set_xlabel("Sample mean excess return");
> > ax.set_ylabel("Number of managers");
> > plt.show()
> > ```
> >
> > Show code
> >
> > ``` downlit
> > library(ggplot2) # nolint: undesirable_function_linter
> >
> > fund_means <- map_dbl(fund, mean)
> > fund_means_tbl <- tibble(`Sample mean excess return` = fund_means)
> > means_histogram <- fund_means_tbl |>
> >   ggplot() +
> >   aes(x = `Sample mean excess return`) +
> >   geom_histogram(bins = 30)
> > means_histogram
> > ```
> >
> > ## Python
> >
> > [![Histogram of the sample mean excess return of each of 2000 fund managers, with most bars near zero and a few far out on both sides.](multiple-testing-lab_files/figure-html/unnamed-chunk-10-1.png)](multiple-testing-lab_files/figure-html/unnamed-chunk-10-1.png "Figure 1: Bars counting the fund managers at each level of excess return, averaged over the months.")
> >
> > ## R
> >
> > [![Histogram of the sample mean excess return of each of 2000 fund managers, with most bars near zero and a few far out on both sides.](multiple-testing-lab_files/figure-html/unnamed-chunk-11-3.png)](multiple-testing-lab_files/figure-html/unnamed-chunk-11-3.png "Figure 1: Bars counting the fund managers at each level of excess return, averaged over the months.")
> >
> > Figure 1: Bars counting the fund managers at each level of excess return, averaged over the months.
>
> Show code
>
> ``` downlit
> fund_per_bin <- length(fund_means) / 30
> fund_probs <- c(0.25, 0.75)
> fund_quartiles <- quantile(fund_means, fund_probs) |>
>   round(2)
> fund_range <- range(fund_means) |>
>   round(2)
> ```
>
> In [Figure 1](#fig-lab-fund-histogram), half of the managers’ [means](exploratory-descriptive.llms.md#def-sample-mean) lie between -0.74 and 0.68, while the most extreme reach -4.81 and 4.87.
>
> The [histogram](exploratory-descriptive.llms.md#def-histogram) uses 30 [bins](exploratory-descriptive.llms.md#def-bin), which is 67 managers per bar on [average](exploratory-descriptive.llms.md#def-sample-mean). Far fewer bins would hide the shape inside a few wide bars, and far more would leave most bars with only a few managers, so the outline would look ragged. So 30 bins is a compromise between too few bins and too many.

# 3 Testing the managers

> **NOTE:**
>
> **Exercise 4 (Lab: test the first manager)** Use the [`Fund` data](#dat-fund).
>
> What [p-value](inference.llms.md#def-p-value) does a [one-sample t-test](basic-statistical-methods.llms.md#def-one-sample-t-test) give for the [null hypothesis](inference.llms.md#def-null-hypothesis) that `Manager1` has no skill?
>
> > **TIP:**
> >
> > The [`scipy.stats` module](https://morrison-lab.github.io/lds/chapters/programming-primer-functions-libraries.html#exm-prog-scipy) has a [t-test](basic-statistical-methods.llms.md#def-one-sample-t-test) in Python, while R has [`t.test()`](https://rdrr.io/r/stats/t.test.html).

> **NOTE:**
>
> *Solution 4*. This solution continues [Solution 3](#sol-lab-fund-histogram).
>
> ## Python
>
> Show code
>
> ``` python
> from scipy import stats
>
> fund_test = stats.ttest_1samp(fund["Manager1"], 0)
> fund_p = float(fund_test.pvalue)
> round(fund_p, 4)
> #> 0.0062
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> fund_test <- t.test(fund$Manager1)
> fund_p <- fund_test$p.value
> round(fund_p, 4)
> #> [1] 0.0062
> ```
>
> The [p-value](inference.llms.md#def-p-value) is 0.0062. At [significance level](inference.llms.md#def-significance-level) $0.05$, the [test](basic-statistical-methods.llms.md#def-one-sample-t-test) rejects the [null hypothesis](inference.llms.md#def-null-hypothesis) for this one manager.

> **NOTE:**
>
> **Exercise 5 (Lab: test every manager)** Use the [`Fund` data](#dat-fund).
>
> For how many managers does the [test](basic-statistical-methods.llms.md#def-one-sample-t-test) of [Solution 4](#sol-lab-fund-ttest) give a [p-value](inference.llms.md#def-p-value) below $0.05$?
>
> > **TIP:**
> >
> > The [test routine](https://morrison-lab.github.io/lds/chapters/programming-primer-functions-libraries.html#exm-prog-scipy) in Python takes a whole table plus an axis, while in R you can [apply the test to each column](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-tidyverse-more).

> **NOTE:**
>
> *Solution 5*. This solution continues [Solution 4](#sol-lab-fund-ttest).
>
> ## Python
>
> Show code
>
> ``` python
> fund_all = stats.ttest_1samp(fund, 0)
> fund_ps = fund_all.pvalue
> fund_ps_below = fund_ps < 0.05
> fund_ps_below.sum().item()
> #> 289
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> fund_pvalues <- map_dbl(fund, \(x) t.test(x)$p.value)
> sum(fund_pvalues < 0.05)
> #> [1] 289
> ```
>
> Show code
>
> ``` downlit
> fund_rejected <- sum(fund_pvalues < 0.05)
> fund_expected <- 0.05 * length(fund_pvalues)
> ```
>
> The [test](basic-statistical-methods.llms.md#def-one-sample-t-test) rejects for 289 of the 2000 managers. If no manager had any skill, each test would reject $5\%$ of the time, so about 100 managers would be rejected by chance alone. This $5\%$ figure is why a count of rejected managers at level $0.05$ cannot by itself identify skilled managers.

# 4 Family-wise error rate

> **NOTE:**
>
> **Exercise 6 (Lab: the Bonferroni correction)** Use the [p-values](inference.llms.md#def-p-value) of [Solution 5](#sol-lab-fund-all).
>
> How many managers does the [Bonferroni correction](multiple-testing.llms.md#def-bonferroni) reject when it holds the [family-wise error rate](multiple-testing.llms.md#def-fwer) at $0.05$?
>
> > **TIP:**
> >
> > Multiply each [p-value](inference.llms.md#def-p-value) by the count of [tests](basic-statistical-methods.llms.md#def-one-sample-t-test), then compare it with $0.05$. In R, [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) does the multiplication.

> **NOTE:**
>
> *Solution 6*. This solution continues [Solution 5](#sol-lab-fund-all).
>
> ## Python
>
> Show code
>
> ``` python
> fund_bonf = fund_ps * len(fund_ps)
> fund_bonf_below = fund_bonf < 0.05
> fund_bonf_below.sum().item()
> #> 0
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> fund_bonf <- p.adjust(fund_pvalues, method = "bonferroni")
> sum(fund_bonf < 0.05)
> #> [1] 0
> ```
>
> The correction rejects 0 of the 2000 managers. It rejects far fewer managers than the uncorrected [test](basic-statistical-methods.llms.md#def-one-sample-t-test) did, because it guards against any wrong call across all the tests.

> **NOTE:**
>
> **Exercise 7 (Lab: Holm’s method on five managers)** The first five managers’ [p-values](inference.llms.md#def-p-value) are among those of [Solution 5](#sol-lab-fund-all). Treat these five p-values as the whole family of [tests](basic-statistical-methods.llms.md#def-one-sample-t-test).
>
> With the [family-wise error rate](multiple-testing.llms.md#def-fwer) held at $0.05$, how many more of these five managers does [Holm’s method](multiple-testing.llms.md#def-holm) reject than the [Bonferroni correction](multiple-testing.llms.md#def-bonferroni)?
>
> > **TIP:**
> >
> > In Python, call `multipletests()` from `statsmodels.stats.multitest` with `method="bonferroni"` or `method="holm"`, and take the corrected [p-values](inference.llms.md#def-p-value) it returns second. In R, call [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) with the same method names.

> **NOTE:**
>
> *Solution 7*. This solution continues [Solution 6](#sol-lab-fund-bonferroni).
>
> ## Python
>
> Code: adjust the first five p-values
>
> ``` python
> from statsmodels.stats.multitest import multipletests
>
> fund_five = fund_ps[:5]
> fund_five_bonf = multipletests(fund_five, method="bonferroni")[1]
> fund_five_holm = multipletests(fund_five, method="holm")[1]
> fund_five_bonf.round(4), fund_five_holm.round(4)
> #> (array([0.031, 1.   , 0.058, 1.   , 1.   ]), array([0.031 , 1.    , 0.0464, 1.    , 1.    ]))
> ```
>
> ## R
>
> Code: adjust the first five p-values
>
> ``` downlit
> fund_five <- fund_pvalues[1:5]
> fund_five_bonf <- p.adjust(fund_five, method = "bonferroni")
> fund_five_holm <- p.adjust(fund_five, method = "holm")
> round(fund_five_bonf, 4)
> #> Manager1 Manager2 Manager3 Manager4 Manager5 
> #>    0.031    1.000    0.058    1.000    1.000
> round(fund_five_holm, 4)
> #> Manager1 Manager2 Manager3 Manager4 Manager5 
> #>   0.0310   1.0000   0.0464   1.0000   1.0000
> ```
>
> Code: name the rejected managers
>
> ``` downlit
> fund_five_bonf_rejects <- fund_five_bonf[fund_five_bonf < 0.05] |> names()
> fund_five_holm_rejects <- fund_five_holm[fund_five_holm < 0.05] |> names()
> ```
>
> The [Bonferroni correction](multiple-testing.llms.md#def-bonferroni) rejects Manager1, and [Holm’s method](multiple-testing.llms.md#def-holm) rejects Manager1, Manager3. Holm’s method rejects at least as many managers as the Bonferroni correction does, and it holds the [family-wise error rate](multiple-testing.llms.md#def-fwer) at the same level, so it is never less powerful. Here it rejects 1 more.

# 5 False discovery rate

> **NOTE:**
>
> **Exercise 8 (Lab: the Benjamini–Hochberg procedure)** Use the [p-values](inference.llms.md#def-p-value) of [Solution 5](#sol-lab-fund-all).
>
> How many managers does the [Benjamini–Hochberg procedure](multiple-testing.llms.md#thm-bh-fdr) reject when it holds the [false discovery rate](multiple-testing.llms.md#def-fdr) at $0.1$?
>
> > **TIP:**
> >
> > The [`scipy.stats` module](https://morrison-lab.github.io/lds/chapters/programming-primer-functions-libraries.html#exm-prog-scipy) adjusts [p-values](inference.llms.md#def-p-value) in Python, while R’s [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) takes the method `"BH"`.

> **NOTE:**
>
> *Solution 8*. This solution continues [Solution 7](#sol-lab-fund-holm).
>
> ## Python
>
> Show code
>
> ``` python
> fund_bh = stats.false_discovery_control(fund_ps)
> fund_bh_below = fund_bh < 0.1
> fund_bh_below.sum().item()
> #> 146
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> fund_bh <- p.adjust(fund_pvalues, method = "BH")
> sum(fund_bh < 0.1)
> #> [1] 146
> ```
>
> The method rejects 146 managers, more than the correction of [Solution 6](#sol-lab-fund-bonferroni) does, because holding the [false discovery rate](multiple-testing.llms.md#def-fdr) at $0.1$ is a weaker aim than holding the [family-wise error rate](multiple-testing.llms.md#def-fwer) at $0.05$.

> **NOTE:**
>
> **Exercise 9 (Lab: the Benjamini–Hochberg cutoff rank)** The managers’ [p-values](inference.llms.md#def-p-value) are those of [Solution 5](#sol-lab-fund-all).
>
> Find the [Benjamini–Hochberg cutoff rank](multiple-testing.llms.md#def-bh-cutoff) at [false discovery rate](multiple-testing.llms.md#def-fdr) $0.1$ directly from the sorted p-values.
>
> > **TIP:**
> >
> > Sort the [p-values](inference.llms.md#def-p-value), compare each one with $0.1$ times its position in the sorted order, divided by the number of managers, and take the last position at which the p-value is at most that [bound](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-bound).

> **NOTE:**
>
> *Solution 9*. This solution continues [Solution 8](#sol-lab-fund-bh).
>
> ## Python
>
> Code: find the cutoff rank from the sorted p-values
>
> ``` python
> import numpy as np
>
> fund_sorted = np.sort(fund_ps)
> fund_ranks = np.arange(1, len(fund_sorted) + 1)
> fund_bounds = 0.1 * fund_ranks / len(fund_sorted)
> fund_below = np.nonzero(fund_sorted <= fund_bounds)[0]
> int(fund_below.max() + 1)
> #> 146
> ```
>
> ## R
>
> Code: find the cutoff rank from the sorted p-values
>
> ``` downlit
> fund_sorted <- sort(fund_pvalues)
> fund_ranks <- seq_along(fund_sorted)
> fund_bounds <- 0.1 * fund_ranks / length(fund_sorted)
> fund_below <- which(fund_sorted <= fund_bounds)
> max(fund_below)
> #> [1] 146
> ```
>
> The [cutoff](multiple-testing.llms.md#def-bh-cutoff) is 146, and it matches the 146 managers that [Solution 8](#sol-lab-fund-bh) rejects. The method rejects every manager whose [p-value](inference.llms.md#def-p-value) is at most the p-value at the cutoff, so the number of managers rejected is the cutoff itself.

# 6 A re-sampling approach

> **NOTE:**
>
> **Exercise 10 (Lab: a permutation test for one gene)** Activity levels of $2308$ genes in tissue [samples](exploratory-descriptive.llms.md#def-sample) from children with four types of small round blue cell tumors make up the `Khan` [data](model-validation.llms.md#def-data-set) [\[1, Sec. 13.6\]](#ref-james2023introduction). They ship in the R package [`ISLR2`](https://CRAN.R-project.org/package=ISLR2) [\[2\]](#ref-james2022islr2) and in the Python package [`ISLP`](https://pypi.org/project/ISLP/) [\[3\]](#ref-hastie2026islp). The two-sample t-[statistic](sufficiency.llms.md#def-statistic) compares the eleventh gene’s activity between tumor types $2$ and $4$ in `xtrain`.
>
> Find a [permutation p-value](permutation-tests.llms.md#def-permutation-p-value) for it from $10{,}000$ shuffles of the tumor types.
>
> > **TIP:**
> >
> > In Python, call `scipy.stats.permutation_test()` with the two sets of values and a function that returns the t-statistic. In R, the `infer` package in tidymodels shuffles the tumor types: use `specify()`, `hypothesize()`, `generate()`, and `calculate()`, then `get_p_value()`.

> **NOTE:**
>
> *Solution 10*.
>
> ## Python
>
> Code: run the permutation test for one gene
>
> ``` python
> import numpy as np
> from scipy import stats
> from ISLP import load_data
>
> khan = load_data("Khan")
> khan_x = khan["xtrain"].to_numpy()
> khan_y = np.asarray(khan["ytrain"]).ravel()
> khan_a = khan_x[khan_y == 2, 10]
> khan_b = khan_x[khan_y == 4, 10]
> khan_t = stats.ttest_ind(khan_a, khan_b, equal_var=False)
> khan_perm = stats.permutation_test(
>     (khan_a, khan_b),
>     lambda u, v: stats.ttest_ind(u, v, equal_var=False).statistic,
>     n_resamples=10000,
>     rng=1,
> )
> float(khan_t.statistic), float(khan_t.pvalue), float(khan_perm.pvalue)
> #> (-1.6879380827853139, 0.10033846519298392, 0.09359064093590641)
> ```
>
> ## R
>
> Code: run the permutation test for one gene
>
> ``` downlit
> set.seed(1)
> khan <- ISLR2::Khan
> khan_keep <- khan$ytrain %in% c(2, 4)
> khan_type <- khan$ytrain[khan_keep]
> khan_order <- c("2", "4")
> khan_factor <- factor(khan_type)
> khan_gene <- tibble(
>   activity = khan$xtrain[khan_keep, 11],
>   type = khan_factor
> )
> khan_spec <- khan_gene |>
>   specify(activity ~ type)
> khan_t <- khan_spec |>
>   calculate(stat = "t", order = khan_order)
> khan_null <- khan_spec |>
>   hypothesize(null = "independence") |>
>   generate(reps = 10000, type = "permute") |>
>   calculate(stat = "t", order = khan_order)
> khan_perm_p <- khan_null |>
>   get_p_value(obs_stat = khan_t, direction = "two-sided")
> khan_t_test <- t.test(activity ~ type, data = khan_gene)
> c(khan_t$stat, khan_t_test$p.value, khan_perm_p$p_value)
> #>         t                     
> #> -1.687938  0.100338  0.099200
> ```
>
> The t-[statistic](sufficiency.llms.md#def-statistic) is -1.69, with [p-value](inference.llms.md#def-p-value) 0.1. The [permutation p-value](permutation-tests.llms.md#def-permutation-p-value) is 0.099, close to the [t-test](basic-statistical-methods.llms.md#def-two-sample-t-test)’s. Shuffling the tumor types shows how the t-statistic varies when the two types do not differ in activity. Here that shuffled variation is close to the t curve that the t-test assumes, so the two p-values agree. The permutation approach does not rely on that assumption, so it also serves when the t curve fits poorly.

# References

\[1\]

G. James, D. Witten, T. Hastie, R. Tibshirani, and J. Taylor, *An introduction to statistical learning: With applications in Python*. Springer, 2023. doi: [10.1007/978-3-031-38747-0](https://doi.org/10.1007/978-3-031-38747-0).

\[2\]

G. James, D. Witten, T. Hastie, and R. Tibshirani, *ISLR2: Introduction to statistical learning, second edition*. 2022. doi: [10.32614/CRAN.package.ISLR2](https://doi.org/10.32614/CRAN.package.ISLR2).

\[3\]

T. Hastie, G. James, J. Taylor, R. Tibshirani, and D. Witten, “ISLP: Library for ISLP labs.” Python package version 0.6.0, 2026. Available: <https://pypi.org/project/ISLP/>

Back to top
