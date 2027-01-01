# Exploratory Data Analysis

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 08:59:45 (PST)

# 1 Introduction

Before fitting a model, it is good practice to explore and summarize the data. Exploratory data analysis (EDA) serves several purposes:

- understanding the distribution of each variable individually;
- detecting unusual values, outliers, and missing data;
- identifying patterns and relationships among variables;
- motivating choices of model structure, such as transformations;
- providing context for interpreting model results.

This page is adapted from [\[1, Ch. 2\]](#ref-vittinghoff2e).

## 1.1 Loading the data

Exploratory data analysis of the [WCGS data](data.llms.md#sec-wcgs-data) starts by loading them into R.

The WCGS data are distributed with Vittinghoff et al. [\[1\]](#ref-vittinghoff2e) on the book’s companion website, as a Stata file that R can read directly:

``` downlit
# one unbroken string, so that link checkers test the whole URL:
url <- "https://regression.ucsf.edu/sites/g/files/tkssra16191/files/wysiwyg/home/data/wcgs.dta" # nolint: line_length_linter.
wcgs <- haven::read_dta(url)
```

The `rmb` R package includes the same file, which these notes use so that rendering does not depend on the website. [`haven::as_factor()`](https://forcats.tidyverse.org/reference/as_factor.html) converts the Stata value labels to factors:

``` downlit
wcgs <- rmb::wcgs |> haven::as_factor()
wcgs |> head()
```

Show code

``` downlit
# attach a descriptive label to each variable;
# gtsummary tables print these labels instead of the column names:
wcgs_labels <- c(
  age = "Age (years)",
  chol = "Cholesterol (mg/dL)",
  sbp = "Systolic BP (mmHg)",
  dbp = "Diastolic BP (mmHg)",
  bmi = "BMI (kg/m^2)",
  weight = "Weight (lbs)",
  ncigs = "Cigarettes per day",
  chd69 = "CHD event by 1969",
  smoke = "Current smoker",
  arcus = "Arcus senilis",
  dibpat = "Behavioral pattern (A/B)",
  behpat = "Behavioral pattern (A1/A2/B3/B4)",
  wghtcat = "Weight category",
  agec = "Age group"
)
for (var in names(wcgs_labels)) {
  attr(wcgs[[var]], "label") <- wcgs_labels[[var]]
}

wcgs_labels
#>                                age                               chol 
#>                      "Age (years)"              "Cholesterol (mg/dL)" 
#>                                sbp                                dbp 
#>               "Systolic BP (mmHg)"              "Diastolic BP (mmHg)" 
#>                                bmi                             weight 
#>                     "BMI (kg/m^2)"                     "Weight (lbs)" 
#>                              ncigs                              chd69 
#>               "Cigarettes per day"                "CHD event by 1969" 
#>                              smoke                              arcus 
#>                   "Current smoker"                    "Arcus senilis" 
#>                             dibpat                             behpat 
#>         "Behavioral pattern (A/B)" "Behavioral pattern (A1/A2/B3/B4)" 
#>                            wghtcat                               agec 
#>                  "Weight category"                        "Age group"
```

The dataset has one row per participant:

``` downlit
dplyr::glimpse(wcgs)
#> Rows: 3,154
#> Columns: 22
#> $ age      <dbl> 50, 51, 59, 51, 44, 47, 40, 41, 50, 43, 59, 54, 48, 39, 49, 5…
#> $ arcus    <dbl> 1, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1…
#> $ behpat   <fct> A1, A1, A1, A1, A1, A1, A1, A1, A1, A1, A1, A1, A1, A1, A1, A…
#> $ bmi      <dbl> 31.3210, 25.3286, 28.6939, 22.1487, 22.3130, 27.1177, 23.2420…
#> $ chd69    <fct> No, No, No, No, No, No, No, No, No, No, No, No, No, Yes, No, …
#> $ chol     <dbl> 249, 194, 258, 173, 214, 206, 190, 212, 130, 233, 181, 214, 2…
#> $ dbp      <dbl> 90, 74, 94, 80, 80, 76, 78, 84, 70, 80, 86, 76, 78, 74, 80, 7…
#> $ dibpat   <fct> Type A, Type A, Type A, Type A, Type A, Type A, Type A, Type …
#> $ height   <dbl> 67, 73, 70, 69, 71, 64, 70, 70, 71, 68, 72, 67, 71, 70, 73, 7…
#> $ id       <dbl> 2343, 3656, 3526, 22057, 12927, 16029, 3894, 11389, 12681, 10…
#> $ lnsbp    <dbl> 4.88280, 4.78749, 5.06259, 4.83628, 4.83628, 4.75359, 4.80402…
#> $ lnwght   <dbl> 5.29832, 5.25750, 5.29832, 5.01064, 5.07517, 5.06259, 5.08760…
#> $ ncigs    <dbl> 25, 25, 0, 0, 0, 80, 0, 25, 0, 25, 10, 0, 20, 0, 4, 0, 0, 20,…
#> $ sbp      <dbl> 132, 120, 158, 126, 126, 116, 122, 130, 112, 120, 130, 118, 1…
#> $ smoke    <fct> Yes, Yes, No, No, No, Yes, No, Yes, No, Yes, Yes, No, Yes, No…
#> $ t1       <dbl> -1.633353, -4.063366, 0.639729, 1.121768, 2.425011, -0.787520…
#> $ time169  <dbl> 1367, 2991, 2960, 3069, 3081, 2114, 2929, 3010, 3104, 2861, 2…
#> $ typchd69 <dbl> 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0…
#> $ uni      <dbl> 0.4860738, 0.1859543, 0.7277991, 0.6244636, 0.3789776, 0.7355…
#> $ weight   <dbl> 200, 192, 200, 150, 160, 158, 162, 160, 195, 187, 206, 152, 1…
#> $ wghtcat  <fct> 170-200, 170-200, 170-200, 140-170, 140-170, 140-170, 140-170…
#> $ agec     <fct> 46-50, 51-55, 56-60, 51-55, 41-45, 46-50, 35-40, 41-45, 46-50…
```

## 1.2 Populations and samples

> **NOTE:**
>
> **Definition 1 (Population)** A **population** is the entire collection of units (people, animals, objects, or events) that a study aims to learn about.
>
> Source: Wikipedia contributors [\[2\]](#ref-wikipedia_statistical_population).

> **NOTE:**
>
> **Definition 2 (Population distribution)** The **population distribution** of a variable $X$ is the distribution of $X$ for a unit [chosen at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from a population ([Definition 1](#def-population)): the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that $X$ falls in a set $A$ is
>
> $${\mathbb{P}\mathopen{}\left(A\right)\mathclose{}} \stackrel{\text{def}}{=}\Pr(X \in A),$$
>
> where the probability refers to the random choice of the unit.

> **NOTE:**
>
> *Remark*. A population may be finite or infinite. For a finite population $U$ of $N$ units, with $X(u)$ the value of $X$ for unit $u$, the random choice gives each unit probability $1/N$, so
>
> $${\mathbb{P}\mathopen{}\left(A\right)\mathclose{}} = \frac{\mathopen{}\left|{\mathopen{}\left\{u \in U : X(u) \in A\right\}\mathclose{}}\right|\mathclose{}}{N}.$$
>
> An infinite population, such as all the coin flips a coin could ever produce, is described directly by a distribution. The population distribution can equally be described by its cumulative distribution function ${\mathbb{F}\mathopen{}\left(t\right)\mathclose{}} = {\mathbb{P}\mathopen{}\left((-\infty, t]\right)\mathclose{}}$ or, when it has one, by its probability mass or density function.

> **NOTE:**
>
> **Definition 3 (Observation)** An **[observation](https://en.wiktionary.org/wiki/observation)** is the [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable), or tuple of random variables, that gives the values of a study’s variables on one unit [chosen at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from a [population](#def-population).
>
> Source: Casella and Berger [\[3, Sec. 5.1\]](#ref-CaseBerg01).

> **NOTE:**
>
> *Remark 1* (Observation and observed value). An [observation](#def-observation) is random: its value depends on which unit the [random choice](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) picks. The values recorded on the unit that the study actually picked are the observation’s [observed value](https://morrison-lab.github.io/pds/random-variables.html#def-realization), also called its [realization](https://morrison-lab.github.io/pds/random-variables.html#def-realization). An upper-case letter, such as $X_i$, denotes an observation, and the matching lower-case letter, such as $x_i$, denotes its observed value.

> **NOTE:**
>
> **Example 1 (One observation in the WCGS)**
>
> Each [row of](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) the `wcgs` data frame holds the [observed value](https://morrison-lab.github.io/pds/random-variables.html#def-realization) of one [observation](#def-observation): the values recorded for one participant. The [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) is not the observation itself, which is the tuple of [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) that gives those values for a participant [chosen at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice). The first participant’s observed value has age 50 years and cholesterol 249 mg/dL.

> **NOTE:**
>
> **Definition 4 (Sample)** A **sample** of size $n$ is the data $x_1, \ldots, x_n$ observed on $n$ units drawn from a population ([Definition 1](#def-population)).

> **NOTE:**
>
> **Definition 5 (Random sample)** A sample ([Definition 4](#def-sample)) is a **random sample** when the units are chosen by a chance mechanism such that the observations are [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid) draws from the population distribution ([Definition 2](#def-population-distribution)):
>
> $$X_1, \ldots, X_n \operatorname{iid}\ \mathbb{P},$$
>
> where $\mathbb{P}$ is the population distribution.
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_simple_random_sample).

> **NOTE:**
>
> *Remark*. Drawing without replacement from a finite population gives observations that are only approximately independent, and nearly so when the population is much larger than the sample. Few real studies draw a perfectly random sample, so conclusions about the population rest on how well the sampling mechanism approximates one.

> **NOTE:**
>
> **Example 2 (Population and sample in the WCGS)** In 1960, the WCGS recruited employed men aged 39 to 59 years in California. Take that group of men as the study’s population ([Definition 1](#def-population)), so the population distribution ([Definition 2](#def-population-distribution)) of cholesterol is its distribution among those men. The `wcgs` data frame is the sample ([Definition 4](#def-sample)): it holds 3154 of the men in that population. The men volunteered, through 10 companies, so the sample is not a random sample ([Definition 5](#def-random-sample)) of the population. Its sample mean cholesterol, 226.4 mg/dL, describes these 3154 men exactly, but it estimates the population mean well only to the extent that the volunteers resemble the rest of the population.

> **NOTE:**
>
> **Definition 6 (Subpopulation)** A **subpopulation** of a [population](#def-population) is a [subset](https://morrison-lab.github.io/mcs/sets.html#def-subset) of the population’s units.

> **NOTE:**
>
> **Example 3 (Smokers in the WCGS)** The men in the WCGS [population](#def-population) of [Example 2](#exm-population-sample-wcgs) who smoked when they were recruited form a [subpopulation](#def-subpopulation). The `wcgs` [sample](#def-sample) holds 1502 of those smokers, out of its 3154 men, as [Figure 1](#fig-bar-smoke-subpopulation) shows.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > wcgs |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = smoke) +
> >   ggplot2::geom_bar(fill = "steelblue")
> > ```
> >
> > [![Bar chart of the number of men in the WCGS sample by smoking status at recruitment; the Yes bar counts the sample's members of the smokers subpopulation.](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-1-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-1-1.png "Figure 1: Number of men in the WCGS sample by smoking status; the “Yes” bar counts the members of the smokers subpopulation in the sample")
> >
> > Figure 1: Number of men in the WCGS [sample](#def-sample) by smoking status; the “Yes” bar counts the members of the smokers [subpopulation](#def-subpopulation) in the sample

> **NOTE:**
>
> **Definition 7 (Population parameter)** A **population parameter** is a number computed from the population distribution ([Definition 2](#def-population-distribution)), such as its [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation).

> **NOTE:**
>
> **Example 4 (A population parameter in the WCGS)** In [Example 2](#exm-population-sample-wcgs), the [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of cholesterol is a [population parameter](#def-population-parameter). It describes all the men in the study’s population ([Definition 1](#def-population)). We know only the mean cholesterol of the sample ([Definition 4](#def-sample)) of the `wcgs` data, 226.4 mg/dL.

> **NOTE:**
>
> *Remark 2* (Population parameters are fixed and usually unknown). A population parameter is fixed. It is usually unknown.

# 2 Summarizing a single variable

## 2.1 Measures of center

> **NOTE:**
>
> **Definition 8 (Sample mean)** The **sample mean** of $n$ observations $x_1, \ldots, x_n$ is:
>
> $${\bar{x}}\stackrel{\text{def}}{=}\frac{1}{n}\sum_{i=1}^nx_i$$

> **NOTE:**
>
> **Example 5 (Sample mean cholesterol in the WCGS)** Total cholesterol (`chol`) is missing for 12 of the 3154 WCGS participants. The sample mean of the remaining 3142 values is:
>
> ``` downlit
> mean(wcgs$chol, na.rm = TRUE)
> #> [1] 226.372
> ```

> **NOTE:**
>
> **Example 6 (Sample mean versus population mean of cholesterol)** The [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of cholesterol is the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the population distribution ([Definition 2](#def-population-distribution)). It is a fixed number that we do not know. The sample mean ([Definition 8](#def-sample-mean)) of the `wcgs` data, 226.4 mg/dL, is computed from the observed data. A different [sample](#def-sample) from the same [population](#def-population) would give a different sample mean, while the population mean would not change.

> **NOTE:**
>
> **Definition 9 (Sample median)** The **sample median** is the middle value when the observations are sorted in increasing order. In terms of the [order statistics](nonparametric-models.llms.md#def-order-statistics) $x_{(1)} \le \cdots \le x_{(n)}$:
>
> - if $n$ is odd, the median is $x_{((n+1)/2)}$;
> - if $n$ is even, the median is $\frac{1}{2}\mathopen{}\left(x_{(n/2)} + x_{(n/2 + 1)}\right)\mathclose{}$.
>
> Source: Wikipedia contributors [\[5\]](#ref-wikipedia_median).

> **NOTE:**
>
> **Example 7 (Median cholesterol in the WCGS)**
>
> ``` downlit
> median(wcgs$chol, na.rm = TRUE)
> #> [1] 223
> ```
>
> The median cholesterol is a little lower than the sample mean ([Example 5](#exm-sample-mean)). Cholesterol has a longer right tail than left tail (the maximum is 645 mg/dL), and the large values in that tail pull the sample mean upward but barely change which value is in the middle. A median is less sensitive to extreme values than a sample mean.

## 2.2 Measures of spread

> **NOTE:**
>
> **Definition 10 (Sample variance)** The **sample variance** of $n \ge 2$ observations is:
>
> $$s^2 \stackrel{\text{def}}{=}\frac{1}{n-1} \sum_{i=1}^n(x_i- {\bar{x}})^2$$
>
> Source: Wikipedia contributors [\[6\]](#ref-wikipedia_variance).

> **NOTE:**
>
> **Definition 11 (Sample standard deviation)** The **sample standard deviation** is the square root of the [sample variance](#def-sample-variance):
>
> $$s \stackrel{\text{def}}{=}\sqrt{s^2}$$
>
> Source: Wikipedia contributors [\[7\]](#ref-wikipedia_standard_deviation).

> **NOTE:**
>
> *Remark 3* (Units of the standard deviation). The standard deviation has the same units as the observations, which makes it easier to interpret than the variance, whose units are squared.

> **NOTE:**
>
> **Example 8 (Variance and standard deviation of cholesterol in the WCGS)**
>
> ``` downlit
> var(wcgs$chol, na.rm = TRUE)
> #> [1] 1885.33
> sd(wcgs$chol, na.rm = TRUE)
> #> [1] 43.4204
> ```
>
> The sample variance is in (mg/dL)², and the sample standard deviation is in mg/dL, like the cholesterol values themselves.

> **NOTE:**
>
> **Definition 12 (Quartiles (first quartile, third quartile, 25th percentile, 75th percentile))** The **quartiles** are the **first quartile** $Q_1$ and the **third quartile** $Q_3$, the sample 0.25 and 0.75 quantiles ([sample quantile](nonparametric-models.llms.md#def-sample-quantile)). The first quartile is also called the **25th percentile**, and the third quartile is also called the **75th percentile**.
>
> Source: Wikipedia contributors [\[8\]](#ref-wikipedia_quartile).

> **NOTE:**
>
> *Remark 4* (Quartiles in software). With an odd number of observations, the sample 0.5 quantile equals the [sample median](#def-sample-median); with an even number they can differ, because the median averages the two middle order statistics. Software packages compute quartiles with different quantile definitions, so they can disagree slightly for the same data ([quantile conventions](nonparametric-models.llms.md#rem-quantile-conventions)); R’s `quantile(type = 1)` matches this definition, and R’s default, `type = 7`, interpolates.

> **NOTE:**
>
> **Definition 13 (Interquartile range)** The **interquartile range** (IQR) is the difference between the third and first [quartiles](#def-quartiles):
>
> $$\text{IQR} \stackrel{\text{def}}{=}Q_3 - Q_1$$
>
> Source: Wikipedia contributors [\[9\]](#ref-wikipedia_interquartile_range).

> **NOTE:**
>
> **Example 9 (Quartiles and IQR of cholesterol in the WCGS)**
>
> ``` downlit
> quantile(wcgs$chol, probs = c(0.25, 0.75), na.rm = TRUE, type = 1)
> #> 25% 75% 
> #> 197 253
> IQR(wcgs$chol, na.rm = TRUE, type = 1)
> #> [1] 56
> ```
>
> The middle half of the cholesterol values span 56 mg/dL. Like the median, the IQR does not depend on the most extreme values, so it is less sensitive to outliers than the standard deviation.

## 2.3 Summary statistics in R

The [`summary()`](https://rdrr.io/r/base/summary.html) function reports the minimum, quartiles, mean, maximum, and number of missing values in one call; its quartiles use R’s default interpolating quantile rule (`type = 7`), so they can differ slightly from [Definition 12](#def-quartiles):

``` downlit
summary(wcgs$chol)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max.     NAs 
#>     103     197     223     226     253     645      12
```

For a formatted table of several variables at once, [`gtsummary::tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html) is useful ([Table 1](#tbl-wcgs-summary-continuous)).

> **NOTE:**
>
> ``` downlit
> wcgs |>
>   dplyr::select(age, chol, sbp, dbp, bmi, weight) |>
>   gtsummary::tbl_summary(
>     statistic = list(
>       gtsummary::all_continuous() ~
>         "{mean} ({sd}); {median} [{p25}, {p75}]"
>     ),
>     digits = gtsummary::all_continuous() ~ 1
>   )
> ```
>
> | **Characteristic**             | **N = 3,154**¹                       |
> |--------------------------------|--------------------------------------|
> | Age (years)                    | 46.3 (5.5); 45.0 \[42.0, 50.0\]      |
> | Cholesterol (mg/dL)            | 226.4 (43.4); 223.0 \[197.0, 253.0\] |
> |     Unknown                    | 12                                   |
> | Systolic BP (mmHg)             | 128.6 (15.1); 126.0 \[120.0, 136.0\] |
> | Diastolic BP (mmHg)            | 82.0 (9.7); 80.0 \[76.0, 86.0\]      |
> | BMI (kg/m^2)                   | 24.5 (2.6); 24.4 \[23.0, 25.8\]      |
> | Weight (lbs)                   | 170.0 (21.1); 170.0 \[155.0, 182.0\] |
> | ¹ Mean (SD); Median \[Q1, Q3\] |                                      |
>
> Table 1: WCGS: descriptive statistics for continuous variables

## 2.4 Binary and categorical variables

> **NOTE:**
>
> **Definition 14 (Sample proportion)** For a binary variable with values coded 1 (“success”) and 0, the **sample proportion** of successes is:
>
> $$\hat{p} \stackrel{\text{def}}{=}\frac{k}{n}$$
>
> where $k$ is the number of successes and $n$ is the number of observations.

> **NOTE:**
>
> **Example 10 (Proportion of WCGS participants with a CHD event)**
>
> ``` downlit
> table(wcgs$chd69)
> #> 
> #>   No  Yes 
> #> 2897  257
> mean(wcgs$chd69 == "Yes")
> #> [1] 0.0814838
> ```
>
> 257 of the 3154 participants had a CHD event by 1969, a sample proportion of 0.081.

For categorical variables with more than two levels, the natural descriptive statistics are the count of observations in each category and the corresponding proportions ([Table 2](#tbl-wcgs-summary-cat)).

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   dplyr::select(chd69, smoke, dibpat, behpat, wghtcat) |>
>   gtsummary::tbl_summary()
> ```
>
> [TABLE]
>
> Table 2: Frequency table for categorical variables in the WCGS dataset

> **NOTE:**
>
> - Hogg et al. [\[10, Sec. 6.1, pp. 233–244\]](#ref-hoggtanis2015) covers descriptive statistics.
> - Rice [\[11, Secs. 10.4–10.5, pp. 392–401\]](#ref-rice2007mathematical) covers measures of location and dispersion.

# 3 Graphical methods

Graphs can reveal features of a distribution that summary statistics miss, such as skewness, multiple peaks, and outliers. Different types of graph suit different types of variable.

## 3.1 Histograms

> **NOTE:**
>
> **Definition 15 (Histogram)** A **histogram** displays the distribution of a continuous variable by dividing the variable’s range into intervals and drawing a bar over each interval whose height is the number (or proportion) of observations in that interval.
>
> Source: Wikipedia contributors [\[12\]](#ref-wikipedia_histogram).

> **NOTE:**
>
> **Definition 16 (Bin)** A **bin** of a histogram is one of its intervals.

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = chol) +
>   ggplot2::geom_histogram(bins = 30, fill = "steelblue", color = "white") +
>   ggplot2::labs(x = "Cholesterol (mg/dL)", y = "Count")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-9-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-9-1.png "Figure 2: Histogram of total cholesterol in the WCGS dataset")
>
> Figure 2: Histogram of total cholesterol in the WCGS dataset

[Figure 2](#fig-hist-chol) shows a single-peaked distribution with a longer right tail than left tail: 97% of the values lie between 150 and 350 mg/dL, but the largest value is 645 mg/dL.

## 3.2 Density plots

> **NOTE:**
>
> **Definition 17 (Density plot)** A **density plot** draws a smooth curve that estimates the probability density of a continuous variable, scaled so that the area under the curve is 1.
>
> Source: Wikipedia contributors [\[13\]](#ref-wikipedia_kernel_density_estimation).

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = chol) +
>   ggplot2::geom_density(fill = "steelblue", alpha = 0.5) +
>   ggplot2::labs(x = "Cholesterol (mg/dL)", y = "Density")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-10-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-10-1.png "Figure 3: Density plot of total cholesterol in the WCGS dataset")
>
> Figure 3: Density plot of total cholesterol in the WCGS dataset

## 3.3 Box plots

> **NOTE:**
>
> **Definition 18 (Box plot (box-and-whisker plot))** A **box plot** (or **box-and-whisker plot**) summarizes the distribution of a [continuous variable](data.llms.md#def-continuous-var):
>
> - the box spans the first to the third [quartile](#def-quartiles), so its length is the [IQR](#def-IQR);
> - a line inside the box marks the [median](#def-sample-median);
> - the whiskers extend from the box to the most extreme observations within $1.5 \times \text{IQR}$ of the box;
> - observations beyond the whiskers are plotted individually, as potential outliers.
>
> Source: Wikipedia contributors [\[14\]](#ref-wikipedia_box_plot).

> **NOTE:**
>
> *Remark 5* (Whisker rules). The $1.5 \times \text{IQR}$ whisker rule is the default in R’s [`boxplot()`](https://rdrr.io/r/graphics/boxplot.html) and [`ggplot2::geom_boxplot()`](https://ggplot2.tidyverse.org/reference/geom_boxplot.html); other software and authors use other rules, such as whiskers that run to the minimum and maximum.

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(y = chol) +
>   ggplot2::geom_boxplot(fill = "steelblue") +
>   ggplot2::labs(y = "Cholesterol (mg/dL)") +
>   ggplot2::theme(axis.text.x = ggplot2::element_blank())
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-11-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-11-1.png "Figure 4: Box plot of total cholesterol in the WCGS dataset")
>
> Figure 4: Box plot of total cholesterol in the WCGS dataset

## 3.4 Bar charts

> **NOTE:**
>
> **Definition 19 (Bar chart)** A **bar chart** displays the number or proportion of observations in each category of a categorical variable, as one bar per category.
>
> Source: Wikipedia contributors [\[15\]](#ref-wikipedia_bar_chart).

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = behpat) +
>   ggplot2::geom_bar(fill = "steelblue") +
>   ggplot2::labs(x = "Behavioral pattern", y = "Count")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-12-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-12-1.png "Figure 5: Bar chart of behavioral pattern in the WCGS dataset")
>
> Figure 5: Bar chart of behavioral pattern in the WCGS dataset

## 3.5 Normal quantile-quantile plots

> **NOTE:**
>
> **Definition 20 (Normal quantile-quantile plot)** A **normal quantile-quantile (Q-Q) plot** plots the sorted observations ([order statistics](nonparametric-models.llms.md#def-order-statistics)) against the corresponding quantiles of a standard Gaussian distribution. If the variable is approximately Gaussian, the points fall close to a straight line.
>
> Source: Wikipedia contributors [\[16\]](#ref-wikipedia_q_q_plot).

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(sample = chol) +
>   ggplot2::stat_qq() +
>   ggplot2::stat_qq_line(color = "red") +
>   ggplot2::labs(x = "Standard Gaussian quantiles", y = "Cholesterol (mg/dL)")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-13-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-13-1.png "Figure 6: Normal Q-Q plot for total cholesterol in the WCGS dataset")
>
> Figure 6: Normal Q-Q plot for total cholesterol in the WCGS dataset

In [Figure 6](#fig-qq-chol), the points curve above the reference line at the right, which matches the long right tail in [Figure 2](#fig-hist-chol).

> **NOTE:**
>
> - Hogg et al. [\[10, Sec. 6.2, pp. 245–255\]](#ref-hoggtanis2015) covers exploratory data analysis.
> - Rice [\[11, Sec. 10.2.3, pp. 385–388\]](#ref-rice2007mathematical) covers quantile-quantile plots.
> - Rice [\[11, Sec. 10.3, pp. 389–391\]](#ref-rice2007mathematical) covers histograms, density curves and stem-and-leaf plots.
> - Rice [\[11, Sec. 10.6, pp. 402–403\]](#ref-rice2007mathematical) covers boxplots.

# 4 Bivariate relationships

## 4.1 Two continuous variables

> **NOTE:**
>
> **Definition 21 (Scatter plot)** A **scatter plot** displays the joint distribution of two continuous variables by plotting each observation as a point, with one variable on each axis.
>
> Source: Wikipedia contributors [\[17\]](#ref-wikipedia_scatter_plot).

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = sbp, y = chol) +
>   ggplot2::geom_point(alpha = 0.3) +
>   ggplot2::geom_smooth(
>     method = "lm",
>     formula = y ~ x,
>     se = TRUE,
>     color = "red"
>   ) +
>   ggplot2::labs(x = "Systolic BP (mmHg)", y = "Cholesterol (mg/dL)")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-14-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-14-1.png "Figure 7: Cholesterol versus systolic blood pressure in the WCGS dataset, with a least-squares line")
>
> Figure 7: Cholesterol versus systolic blood pressure in the WCGS dataset, with a least-squares line

> **NOTE:**
>
> **Definition 22 (Pearson correlation coefficient)** The **Pearson correlation coefficient** of $n$ paired observations $(x_1, y_1), \ldots, (x_n, y_n)$ is:
>
> $$r \stackrel{\text{def}}{=}\frac{\sum_{i=1}^n(x_i- {\bar{x}})(y_i- {\bar{y}})}
> {\sqrt{\sum_{i=1}^n(x_i- {\bar{x}})^2} \sqrt{\sum_{i=1}^n(y_i- {\bar{y}})^2}}$$
>
> It is defined when neither variable is constant, so that both sums of squares are positive.
>
> Source: Wikipedia contributors [\[18\]](#ref-wikipedia_pearson_correlation_coefficient).

> **NOTE:**
>
> *Remark 6* (The Pearson correlation coefficient estimates the population correlation). The Pearson correlation coefficient is a sample estimate of the [population correlation](correlation-regression.llms.md#def-population-correlation).

> **NOTE:**
>
> **Theorem 1 (Range of the correlation coefficient)** The Pearson correlation coefficient satisfies $-1 \le r \le 1$. Moreover, $r = 1$ if and only if the points $(x_i, y_i)$ lie on a straight line with positive slope, and $r = -1$ if and only if they lie on a straight line with negative slope.

> **NOTE:**
>
> *Proof*. Write $a_i \stackrel{\text{def}}{=}x_i- \bar x$ and $b_i \stackrel{\text{def}}{=}y_i- \bar y$, so that $r = \sum_{i=1}^na_i b_i / \mathopen{}\left(\sqrt{\sum_{i=1}^na_i^2} \sqrt{\sum_{i=1}^nb_i^2}\right)\mathclose{}$. The Cauchy–Schwarz inequality states that $\mathopen{}\left|\sum_{i=1}^na_i b_i\right|\mathclose{} \le \sqrt{\sum_{i=1}^na_i^2} \sqrt{\sum_{i=1}^nb_i^2}$, with equality if and only if one of the vectors $(a_1, \ldots, a_n)$ and $(b_1, \ldots, b_n)$ is a scalar multiple of the other. Dividing both sides by the (positive) right-hand side gives $\mathopen{}\left|r\right|\mathclose{} \le 1$.
>
> Equality $\mathopen{}\left|r\right|\mathclose{} = 1$ therefore holds if and only if $b_i = c \, a_i$ for some constant $c \ne 0$ and every $i$, that is, $y_i= \bar y + c(x_i- \bar x)$: the points lie on a line with slope $c$. Then $\sum_{i=1}^na_i b_i = c \sum_{i=1}^na_i^2$ has the sign of $c$, so $r = 1$ when $c > 0$ and $r = -1$ when $c < 0$.

> **NOTE:**
>
> **Example 11 (Correlation between cholesterol and blood pressure in the WCGS)**
>
> ``` downlit
> cor(wcgs$chol, wcgs$sbp, use = "complete.obs")
> #> [1] 0.123061
> ```
>
> The correlation is positive but small: cholesterol tends to be slightly higher in participants with higher systolic blood pressure, consistent with the shallow slope and wide scatter in [Figure 7](#fig-scatter-chol-sbp).

> **CAUTION:**
>
> Two variables can be strongly related and still have a correlation near zero, if the relationship is not linear. For example, if $y_i= x_i^2$, the $x_i$ are symmetric around 0, and the $\mathopen{}\left|x_i\right|\mathclose{}$ are not all equal, then $r = 0$, although $y$ is a function of $x$. Correlation also does not imply causation.

> **NOTE:**
>
> Rice [\[11, Sec. 10.7, pp. 404–406\]](#ref-rice2007mathematical) covers scatterplots.

## 4.2 A continuous variable by a categorical variable

Side-by-side [box plots](#def-boxplot) compare the distribution of a continuous variable across the groups defined by a categorical variable ([Figure 8](#fig-box-chol-by-smoke) and [Figure 9](#fig-box-chol-by-behpat)).

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = smoke, y = chol, fill = smoke) +
>   ggplot2::geom_boxplot() +
>   ggplot2::labs(x = "Current smoker", y = "Cholesterol (mg/dL)") +
>   ggplot2::theme(legend.position = "none")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-15-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-15-1.png "Figure 8: Box plots of cholesterol by smoking status in the WCGS dataset")
>
> Figure 8: Box plots of cholesterol by smoking status in the WCGS dataset

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = behpat, y = chol, fill = behpat) +
>   ggplot2::geom_boxplot() +
>   ggplot2::labs(x = "Behavioral pattern", y = "Cholesterol (mg/dL)") +
>   ggplot2::theme(legend.position = "none")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-16-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-16-1.png "Figure 9: Box plots of cholesterol by behavioral pattern in the WCGS dataset")
>
> Figure 9: Box plots of cholesterol by behavioral pattern in the WCGS dataset

[Table 3](#tbl-chol-by-chd) computes summary statistics separately for each group.

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   dplyr::select(chol, sbp, bmi, chd69) |>
>   gtsummary::tbl_summary(
>     by = chd69,
>     statistic = list(
>       gtsummary::all_continuous() ~
>         "{mean} ({sd})"
>     ),
>     digits = gtsummary::all_continuous() ~ 1
>   ) |>
>   gtsummary::add_overall()
> ```
>
> [TABLE]
>
> Table 3: Cholesterol, systolic blood pressure, and BMI by CHD status in the WCGS

## 4.3 Two categorical variables

> **NOTE:**
>
> **Definition 23 (Contingency table (cross-tabulation))** A **contingency table** (or **cross-tabulation**) displays the joint frequencies of two [categorical variables](data.llms.md#def-categorical-var): each cell counts the observations with one combination of categories. For two binary variables, the contingency table is a $2 \times 2$ table with cells $a$, $b$, $c$, and $d$:
>
> |              | Outcome = 1 | Outcome = 0 |  Total  |
> |--------------|:-----------:|:-----------:|:-------:|
> | Exposure = 1 |     $a$     |     $b$     | $a + b$ |
> | Exposure = 0 |     $c$     |     $d$     | $c + d$ |
> | Total        |   $a + c$   |   $b + d$   |   $n$   |
>
> Source: Wikipedia contributors [\[19\]](#ref-wikipedia_contingency_table).

> **NOTE:**
>
> **Example 12 (Smoking and CHD in the WCGS)**
>
> ``` downlit
> table(Smoking = wcgs$smoke, CHD = wcgs$chd69)
> #>        CHD
> #> Smoking   No  Yes
> #>     No  1554   98
> #>     Yes 1343  159
> ```
>
> Row proportions give the distribution of CHD status within each smoking group:
>
> ``` downlit
> table(Smoking = wcgs$smoke, CHD = wcgs$chd69) |>
>   prop.table(margin = 1)
> #>        CHD
> #> Smoking       No      Yes
> #>     No  0.940678 0.059322
> #>     Yes 0.894141 0.105859
> ```
>
> [Table 4](#tbl-gtsummary-smoke-chd) shows the same counts as a formatted table.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > wcgs |>
> >   dplyr::select(smoke, chd69) |>
> >   gtsummary::tbl_summary(by = chd69) |>
> >   gtsummary::add_overall()
> > ```
> >
> > [TABLE]
> >
> > Table 4: Smoking status and CHD event in the WCGS

## 4.4 Covariate patterns

> **NOTE:**
>
> **Definition 24 (Covariate pattern)**
>
> A **covariate pattern** is a distinct value of the predictor vector among the [observations](#def-observation) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_1, \dots, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_n$. Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}^{(1)}, \dots, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}^{(K)}$ [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) the $K$ distinct values, so $K\le n$.

> **NOTE:**
>
> **Definition 25 (Replicates)**
>
> The **replicates** of the [covariate pattern](#def-covariate-pattern) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}^{(k)}$ are the [observations](#def-observation) that have this pattern. Let $m_k$ [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) their number:
>
> $$m_k \stackrel{\text{def}}{=}{\mathopen{}\left|{{\mathopen{}\left\{i : \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}^{(k)}\right\}\mathclose{}}}\right|\mathclose{}}
> \tag{1}$$
>
> Each observation has one covariate pattern, so these numbers add up to the number of observations: $\sum_{k=1}^{K}m_k = n$.

> **NOTE:**
>
> **Example 13 (Covariate patterns of smoking and behavior in the WCGS)** Take two variables of the [WCGS data](#sec-load-wcgs):
>
> - smoking status;
> - behavioral pattern.
>
> Each [row of the next table](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) is one [covariate pattern](#def-covariate-pattern), and `replicates` [counts](data.llms.md#def-count) its men:
>
> Show code
>
> ``` downlit
> wcgs_patterns <- wcgs |>
>   dplyr::count(
>     behpat,
>     smoke,
>     name = "replicates"
>   )
> wcgs_patterns
> ```
>
> There are $K= 8$ covariate patterns among the 3,154 men. [Figure 10](#fig-covariate-patterns-wcgs) draws one bar for each of them. The pattern with the most [replicates](#def-replicates) is smokers with behavioral pattern A2: it has 671 men.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > behavior_label <- "Behavioral pattern"
> > replicates_label <- "Number of men"
> > smoke_label <- "Smoker"
> > smoke_colors <- c("#56B4E9", "#D55E00")
> > wcgs_patterns |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = behpat,
> >     y = replicates,
> >     fill = smoke
> >   ) +
> >   ggplot2::geom_col(position = "dodge") +
> >   ggplot2::scale_fill_manual(values = smoke_colors) +
> >   ggplot2::labs(
> >     x = behavior_label,
> >     y = replicates_label,
> >     fill = smoke_label
> >   ) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Bar chart with a pair of bars, nonsmokers and smokers, for each of the four behavioral patterns. The tallest bar has 671 men: smokers with pattern A2.](exploratory-descriptive_files/figure-revealjs/covariate-patterns-wcgs-plot-1.png)](exploratory-descriptive_files/figure-revealjs/covariate-patterns-wcgs-plot-1.png "Figure 10: Number of replicates of each covariate pattern of smoking and behavior in the WCGS")
> >
> > Figure 10: Number of [replicates](#def-replicates) of each [covariate pattern](#def-covariate-pattern) of smoking and behavior in the WCGS

> **NOTE:**
>
> Dobson and Barnett [\[20, Sec. 5.5\]](#ref-dobson4e) introduces both terms: observations that share a combination of factor levels and the same values of any continuous predictors have the same covariate pattern, and are called replicates.

# 5 Data transformations

When a continuous variable has a right-skewed distribution (a longer tail to the right than to the left), a logarithmic transformation often makes the distribution more symmetric. A log-transformed variable also has a multiplicative interpretation: an increase of 1 in $\log(x)$ corresponds to multiplying $x$ by $e \approx 2.72$, because $\log(x) + 1 = \log(e \cdot x)$.

The WCGS dataset already contains log-transformed versions of two variables:

- `lnsbp`: $\log(\text{SBP})$;
- `lnwght`: $\log(\text{weight})$.

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = sbp) +
>   ggplot2::geom_histogram(bins = 30, fill = "steelblue", color = "white") +
>   ggplot2::labs(x = "Systolic BP (mmHg)", y = "Count")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-20-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-20-1.png "Figure 11 (a): Raw scale")
>
> \(a\) Raw scale
>
> Show code
>
> ``` downlit
> wcgs |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = sbp) +
>   ggplot2::geom_histogram(bins = 30, fill = "coral", color = "white") +
>   ggplot2::scale_x_log10(breaks = c(100, 140, 200)) +
>   ggplot2::labs(x = "Systolic BP (mmHg), log scale", y = "Count")
> ```
>
> [![](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-21-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-21-1.png "Figure 11 (b): Log scale")
>
> \(b\) Log scale
>
> Figure 11: Distribution of systolic blood pressure in the WCGS, on two scales. Both panels label the axis in mmHg; the right panel spaces the values logarithmically, so its histogram is the histogram of `lnsbp`.

Show code

``` downlit
# sample skewness: mean cubed deviation, divided by the cubed SD
skewness <- function(x) {
  x <- x[!is.na(x)]
  mean((x - mean(x))^3) / sd(x)^3
}
sbp_skew <- c(
  raw = skewness(wcgs$sbp),
  log = skewness(wcgs$lnsbp)
)
sbp_skew
#>      raw      log 
#> 1.203824 0.739911
```

The log-transformed SBP is less skewed than the raw SBP (sample skewness 0.74 versus 1.2), but still not symmetric. Whether to transform a variable in a regression model depends on the assumptions of that model and on the scientific question.

## 5.1 Rescaling a variable

> **NOTE:**
>
> **Exercise 1 (A standardized cholesterol value)** In the WCGS data, cholesterol (`chol`) is measured in mg/dL.
>
> 1.  Compute the sample mean and sample standard deviation of `chol`.
> 2.  A man has `chol` equal to 250 mg/dL. By how many standard deviations does his value differ from the sample mean, and in which direction?
> 3.  What are the units of your answer to part 2?

> **NOTE:**
>
> *Solution 1*.
>
> ``` downlit
> chol_mean <- mean(wcgs$chol, na.rm = TRUE)
> chol_sd <- sd(wcgs$chol, na.rm = TRUE)
> chol_z <- (250 - chol_mean) / chol_sd
> c(mean = chol_mean, sd = chol_sd, z_250 = chol_z)
> #>       mean         sd      z_250 
> #> 226.372374  43.420426   0.544159
> ```
>
> 1.  The sample mean is 226.4 mg/dL and the sample standard deviation is 43.4 mg/dL.
>
> 2.  $(250 - \bar x) / s$ is 0.54: his cholesterol is 0.54 standard deviations above the sample mean.
>
> 3.  The numerator is in mg/dL and the denominator is in mg/dL, so the answer has no units.

> **NOTE:**
>
> **Definition 26 (Standardization (z-scoring, standard scaling))** Let $x_1, \ldots, x_n$ be $n \ge 2$ observations of a variable with [sample mean](#def-sample-mean) $\bar x$ and [sample standard deviation](#def-sample-sd) $s > 0$. The **standardized value** of $x_i$ is
>
> $$z_i \stackrel{\text{def}}{=}\frac{x_i- \bar x}{s}$$
>
> Standardization is also called **z-scoring** or **standard scaling**.
>
> Source: Wikipedia contributors [\[21\]](#ref-wikipedia_standard_score).

> **NOTE:**
>
> *Remark 8* (Source: Standardization). James et al. [\[22, Sec. 4.7.6, p. 183\]](#ref-james2021islr2e). Géron [\[23, Ch. 2\]](#ref-geron2017hands) describes the same operation but says it divides by the variance; the standard deviation is used here, as in James et al. [\[22\]](#ref-james2021islr2e).

> **NOTE:**
>
> *Remark 9* (Standardized values have no units). In [Exercise 1](#exr-standardize), the standardized value of a cholesterol of 250 mg/dL is the number of sample standard deviations between 250 and the sample mean. Standardizing puts variables measured in different units on a comparable scale. For example, a salary in dollars and an age in years both become unitless numbers of standard deviations.

> **NOTE:**
>
> **Theorem 2 (Standardized values have sample mean 0)** For $n\ge 2$ [observations](#def-observation) $x_1, \ldots, x_n$ with [sample standard deviation](#def-sample-sd) $s > 0$, the [sample mean](#def-sample-mean) of the [standardized values](#def-standardization) $z_1, \ldots, z_n$ is $0$:
>
> $$\frac{1}{n}\sum_{i=1}^nz_i= 0
> \tag{2}$$

> **NOTE:**
>
> *Proof*. $$\begin{aligned}
> \frac{1}{n}\sum_{i=1}^nz_i
> &= \frac{1}{n}\sum_{i=1}^n\frac{x_i- {\bar{x}}}{s}
> && \text{(definition of $z_i$)}\\
> &= \frac{1}{s} \cdot \frac{1}{n}\sum_{i=1}^n\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}
> && \text{($s$ does not depend on $i$)}\\
> &= \frac{1}{s} \mathopen{}\left(\frac{1}{n}\sum_{i=1}^nx_i- \frac{1}{n}\sum_{i=1}^n{\bar{x}}\right)\mathclose{}
> && \text{(split the sum)}\\
> &= \frac{1}{s} \mathopen{}\left({\bar{x}}- \frac{1}{n}\sum_{i=1}^n{\bar{x}}\right)\mathclose{}
> && \text{(definition of ${\bar{x}}$)}\\
> &= \frac{1}{s} \mathopen{}\left({\bar{x}}- {\bar{x}}\right)\mathclose{}
> && \text{(average a constant)}\\
> &= 0
> && \text{(${\bar{x}}- {\bar{x}}= 0$)}
> \end{aligned}
> \tag{3}$$

> **NOTE:**
>
> **Theorem 3 (Standardized values have sample standard deviation 1)** For $n\ge 2$ [observations](#def-observation) $x_1, \ldots, x_n$ with [sample standard deviation](#def-sample-sd) $s > 0$, the sample standard deviation of the [standardized values](#def-standardization) $z_1, \ldots, z_n$ is $1$:
>
> $$\sqrt{\frac{1}{n- 1} \sum_{i=1}^n{\mathopen{}\left(z_i- {\bar{z}}\right)\mathclose{}}^{2}} = 1
> \tag{4}$$
>
> Here ${\bar{z}}$ is the [sample mean](#def-sample-mean) of the standardized values.

> **NOTE:**
>
> *Proof*. [The standardized values have sample mean](#thm-standardized-mean) ${\bar{z}} = 0$. Their [sample variance](#def-sample-variance) is
>
> $$\begin{aligned}
> \frac{1}{n- 1} \sum_{i=1}^n{\mathopen{}\left(z_i- {\bar{z}}\right)\mathclose{}}^{2}
> &= \frac{1}{n- 1} \sum_{i=1}^nz_i^2
> && \text{(${\bar{z}} = 0$)}\\
> &= \frac{1}{n- 1} \sum_{i=1}^n\frac{{\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}}{s^2}
> && \text{(definition of $z_i$)}\\
> &= \frac{1}{s^2} \cdot \frac{1}{n- 1} \sum_{i=1}^n{\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}
> && \text{($s$ does not depend on $i$)}\\
> &= \frac{1}{s^2} \cdot s^2
> && \text{(definition of $s^2$)}\\
> &= 1
> && \text{($s^2 > 0$)}
> \end{aligned}
> \tag{5}$$
>
> The [square root](https://morrison-lab.github.io/mds/algebra-basics.html#def-square-root) of $1$ is $1$, so their [sample standard deviation](#def-sample-sd) is also $1$.

> **NOTE:**
>
> *Remark 10* (Source: Standardized values have sample mean 0 and sample standard deviation 1). Stated for the standardized Caravan variables in James et al. [\[22, Sec. 4.7.6, p. 183\]](#ref-james2021islr2e); the proof is the elementary calculation.

> **NOTE:**
>
> **Example 14 (Standardizing cholesterol in R)** In R, [`scale()`](https://rdrr.io/r/base/scale.html) returns the [standardized values](#def-standardization) of a column, as a one-column [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix). [`drop()`](https://rdrr.io/r/base/drop.html) turns that into a [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector). For the WCGS cholesterol values:
>
> Show code
>
> ``` downlit
> scaled_chol <- scale(wcgs$chol)
> z <- drop(scaled_chol)
> mean(z, na.rm = TRUE)
> #> [1] 2.79926e-16
> sd(z, na.rm = TRUE)
> #> [1] 1
> ```
>
> The [sample mean](#def-sample-mean) is $0$ up to rounding error, by [Theorem 2](#thm-standardized-mean). The [sample standard deviation](#def-sample-sd) is $1$, by [Theorem 3](#thm-standardized-mean-sd). The `na.rm = TRUE` is needed, because 12 of the cholesterol values are missing.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > chol_mean <- mean(wcgs$chol, na.rm = TRUE)
> > chol_sd <- sd(wcgs$chol, na.rm = TRUE)
> > chol_label <- "Cholesterol (mg/dL)"
> > standardized_label <- "Standardized cholesterol (no units)"
> > count_label <- "Number of men"
> > standardized_axis <- ggplot2::sec_axis(
> >   transform = ~ (. - chol_mean) / chol_sd,
> >   name = standardized_label
> > )
> > wcgs |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = chol) +
> >   ggplot2::geom_histogram(
> >     bins = 30,
> >     fill = "steelblue",
> >     color = "white",
> >     na.rm = TRUE
> >   ) +
> >   ggplot2::geom_vline(
> >     xintercept = chol_mean,
> >     linetype = "dashed"
> >   ) +
> >   ggplot2::scale_x_continuous(sec.axis = standardized_axis) +
> >   ggplot2::labs(
> >     x = chol_label,
> >     y = count_label
> >   )
> > ```
> >
> > [![Histogram of cholesterol in the WCGS with two horizontal axes. The bottom axis is in milligrams per deciliter. The top axis is the standardized cholesterol. A dashed line marks the sample mean, at 0 on the top axis.](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-24-1.png)](exploratory-descriptive_files/figure-revealjs/unnamed-chunk-24-1.png "Figure 12: Cholesterol of the men in the WCGS, in mg/dL (bottom axis) and standardized (top axis). The dashed line is the sample mean. There are 30 bins, so that the bars match those of Figure 2.")
> >
> > Figure 12: Cholesterol of the men in the WCGS, in mg/dL (bottom axis) and standardized (top axis). The dashed line is the [sample mean](#def-sample-mean). There are 30 [bins](#def-histogram), so that the bars match those of [Figure 2](#fig-hist-chol).
>
> [Figure 12](#fig-scale-chol) is the [histogram](#def-histogram) of [Figure 2](#fig-hist-chol), with a second axis. Standardizing changes the axis and not the bars.

> **NOTE:**
>
> **Definition 27 (Min-max scaling)** Let $x_1, \ldots, x_n$ be observations of a variable with minimum $x_{\min}$ and maximum $x_{\max} > x_{\min}$. The **min-max scaled value** of $x_i$ is
>
> $$\frac{x_i- x_{\min}}{x_{\max} - x_{\min}}$$
>
> Source: Géron [\[23, Ch. 2\]](#ref-geron2017hands); Wikipedia contributors [\[24\]](#ref-wikipedia_feature_scaling).

> **NOTE:**
>
> *Remark 11* (Min-max scaling and outliers). Every min-max scaled value lies in $[0, 1]$: the minimum maps to $0$ and the maximum maps to $1$. For example, if median incomes range from 0 to 15, an income of 0 maps to $0$, and an income of 15 maps to $1$.
>
> Min-max scaling is sensitive to outliers. For example, suppose one income of 100 is recorded by mistake. The maximum is then 100, so min-max scaling maps all the other incomes into $[0, 0.15]$. [Standardization](#def-standardization) changes them much less [\[23, Ch. 2, “Feature Scaling”\]](#ref-geron2017hands).

> **NOTE:**
>
> **Example 15 (Min-max scaling of cholesterol in the WCGS)**
>
> ``` downlit
> chol_range <- range(wcgs$chol, na.rm = TRUE)
> chol_minmax <- (wcgs$chol - chol_range[1]) / diff(chol_range)
> range(chol_minmax, na.rm = TRUE)
> #> [1] 0 1
> ```
>
> The smallest cholesterol value maps to 0 and the largest maps to 1. The scaled values keep the shape of the distribution but have no units.

# 6 An exploratory data analysis workflow

A typical exploratory data analysis proceeds as follows:

1.  **Understand the dataset**: the number of observations and variables, and each variable’s type.
2.  **Examine each variable individually**:
    - continuous: histogram, box plot, mean, SD, median, IQR;
    - categorical: bar chart, frequency table;
    - note missing values, unusual values, and outliers.
3.  **Examine relationships between variables**:
    - two continuous variables: scatter plot, correlation;
    - continuous by categorical: side-by-side box plots, group means;
    - two categorical variables: contingency table.
4.  **Consider transformations** for skewed continuous variables.
5.  **Summarize the findings** to guide model-building decisions.

[Table 5](#tbl-wcgs-all-summary) summarizes selected WCGS variables in one table.

> **NOTE:**
>
> Show code
>
> ``` downlit
> wcgs |>
>   dplyr::select(
>     age, chol, sbp, dbp, bmi, weight, ncigs,
>     chd69, smoke, dibpat, behpat
>   ) |>
>   gtsummary::tbl_summary()
> ```
>
> [TABLE]
>
> Table 5: Summary of selected WCGS variables

# 7 Further reading

[Plotting a Binary Outcome](https://morrison-lab.github.io/pdv/chapters/binary-outcomes.html) shows how to plot a 0/1 outcome against a [continuous](data.llms.md#def-continuous-var) feature, where [scatterplot](exploratory-descriptive.llms.md#def-scatterplot) dots would pile into two stripes. It draws a rug and two [histograms](exploratory-descriptive.llms.md#def-histogram) of the WCGS data, in R and Python.

# Definitions on this page

- [Definition 1 (Population)](#def-population)
- [Definition 2 (Population distribution)](#def-population-distribution)
- [Definition 3 (Observation)](#def-observation)
- [Definition 4 (Sample)](#def-sample)
- [Definition 5 (Random sample)](#def-random-sample)
- [Definition 6 (Subpopulation)](#def-subpopulation)
- [Definition 7 (Population parameter)](#def-population-parameter)
- [Definition 8 (Sample mean)](#def-sample-mean)
- [Definition 9 (Sample median)](#def-sample-median)
- [Definition 10 (Sample variance)](#def-sample-variance)
- [Definition 11 (Sample standard deviation)](#def-sample-sd)
- [Definition 12 (Quartiles (first quartile, third quartile, 25th percentile, 75th percentile))](#def-quartiles)
- [Definition 13 (Interquartile range)](#def-IQR)
- [Definition 14 (Sample proportion)](#def-sample-proportion)
- [Definition 15 (Histogram)](#def-histogram)
- [Definition 16 (Bin)](#def-bin)
- [Definition 17 (Density plot)](#def-density-plot)
- [Definition 18 (Box plot (box-and-whisker plot))](#def-boxplot)
- [Definition 19 (Bar chart)](#def-bar-chart)
- [Definition 20 (Normal quantile-quantile plot)](#def-qq-plot)
- [Definition 21 (Scatter plot)](#def-scatterplot)
- [Definition 22 (Pearson correlation coefficient)](#def-pearson-r)
- [Definition 23 (Contingency table (cross-tabulation))](#def-contingency-table)
- [Definition 24 (Covariate pattern)](#def-covariate-pattern)
- [Definition 25 (Replicates)](#def-replicates)
- [Definition 26 (Standardization (z-scoring, standard scaling))](#def-standardization)
- [Definition 27 (Min-max scaling)](#def-min-max-scaling)

# References

\[1\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

\[2\]

Wikipedia contributors, “Statistical population — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Statistical_population>

\[3\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[4\]

Wikipedia contributors, “Simple random sample — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Simple_random_sample>

\[5\]

Wikipedia contributors, “Median — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Median>

\[6\]

Wikipedia contributors, “Variance — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Variance>

\[7\]

Wikipedia contributors, “Standard deviation — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Standard_deviation>

\[8\]

Wikipedia contributors, “Quartile — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Quartile>

\[9\]

Wikipedia contributors, “Interquartile range — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Interquartile_range>

\[10\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[11\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[12\]

Wikipedia contributors, “Histogram — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Histogram>

\[13\]

Wikipedia contributors, “Kernel density estimation — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Kernel_density_estimation>

\[14\]

Wikipedia contributors, “Box plot — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Box_plot>

\[15\]

Wikipedia contributors, “Bar chart — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Bar_chart>

\[16\]

Wikipedia contributors, “Q–q plot — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Q%E2%80%93Q_plot>

\[17\]

Wikipedia contributors, “Scatter plot — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Scatter_plot>

\[18\]

Wikipedia contributors, “Pearson correlation coefficient — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Pearson_correlation_coefficient>

\[19\]

Wikipedia contributors, “Contingency table — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Contingency_table>

\[20\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[21\]

Wikipedia contributors, “Standard score — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Standard_score>

\[22\]

G. James, D. Witten, T. Hastie, and R. Tibshirani, *An introduction to statistical learning: With applications in R*, 2nd ed. Springer, 2021. doi: [10.1007/978-1-0716-1418-1](https://doi.org/10.1007/978-1-0716-1418-1).

\[23\]

A. Géron, *Hands-on machine learning with Scikit-Learn and TensorFlow*, 1st ed. O’Reilly Media, 2017.

\[24\]

Wikipedia contributors, “Feature scaling — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Feature_scaling>

Back to top
