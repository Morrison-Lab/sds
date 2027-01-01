# Types of Variables

Code

Published

Last modified: 2027-01-01 08:59:45 (PST)

# 1 The WCGS data

## 1.1 Study aims

Many examples in these notes analyze data from the Western Collaborative Group Study (WCGS) [\[1\]](#ref-rosenman1975coronary), a cohort study whose data are distributed with Vittinghoff et al. [\[2\]](#ref-vittinghoff2e). Vittinghoff et al. [\[2, p. 9\]](#ref-vittinghoff2e) describe the study this way:

> The Western Collaborative Group Study (WCGS) was a large epidemiological study designed to investigate the association between the “type A” behavior pattern and coronary heart disease (CHD).

> **NOTE:**
>
> **Exercise 1 (Type A behavior)** What is “type A” behavior?

> **NOTE:**
>
> *Solution 1*. In one theory of personality, “type A” and “type B” name two contrasting kinds of people [\[3\]](#ref-wikipedia_type_a):
>
> > The hypothesis describes Type A individuals as outgoing, ambitious, rigidly organized, highly status-conscious, impatient, anxious, proactive, and concerned with time management.
>
> > The hypothesis is that Type B individuals are noted to live at lower stress levels. They typically work steadily and may enjoy achievement, although they have a greater tendency to disregard physical or mental stress when they do not achieve.

## 1.2 Study design

The WCGS began in 1960 with 3,524 male volunteers employed by 11 California companies. Participants were 39 to 59 years old and free of heart disease, as determined by electrocardiogram. After the initial screening, various exclusions reduced the study population to 3,154 men and the number of companies to 10. The cohort comprised both blue- and white-collar employees. Average follow-up was 8.5 years, with repeat examinations. This description and the description of the measurements paraphrase the help page for `wcgs` in the `faraway` R package [\[4\]](#ref-faraway2025package).

At baseline, the study collected:

- socio-demographic characteristics: age, education, marital status, income, and occupation;
- physical and physiological measurements: height, weight, blood pressure, electrocardiogram, and corneal arcus;
- biochemical measurements: cholesterol and lipoprotein fractions;
- medical and family history, and use of medications;
- behavioral data: the Type A interview, smoking, exercise, and alcohol use.

Later surveys added anthropometry, triglycerides, the Jenkins Activity Survey, and caffeine use.

## 1.3 Outcomes by behavior pattern

[Figure 1](#fig-wcgs-chd-by-behavior) shows the comparison the study was designed for: the share of men who developed CHD by 1969, for each behavior pattern.

> **NOTE:**
>
> Show code
>
> ``` downlit
> chd_by_pattern <- wcgs |>
>   dplyr::count(dibpat, chd69) |>
>   dplyr::mutate(
>     `Share of men` = n / sum(n),
>     .by = dibpat
>   )
>
> percent_labels <- scales::label_percent()
>
> chd_by_pattern |>
>   ggplot2::ggplot() +
>   ggplot2::aes(
>     x = dibpat,
>     y = `Share of men`,
>     fill = chd69
>   ) +
>   ggplot2::geom_col() +
>   ggplot2::scale_y_continuous(labels = percent_labels) +
>   ggplot2::theme(legend.position = "bottom")
> ```
>
> [![Bar chart with one bar for each behavior pattern, type B and type A. Each bar is split into the men who developed CHD by 1969 and the men who did not, as a percentage of that pattern's men. The CHD segment is more than twice as large for type A as for type B.](data_files/figure-revealjs/unnamed-chunk-1-1.png)](data_files/figure-revealjs/unnamed-chunk-1-1.png "Figure 1: Share of WCGS participants who developed coronary heart disease (CHD) by 1969, by behavior pattern")
>
> Figure 1: Share of WCGS participants who developed coronary heart disease (CHD) by 1969, by behavior pattern

# 2 Numerical and categorical variables

Before summarizing data, it helps to identify the **type** of each variable, since the appropriate descriptive methods depend on the type. Variables are broadly classified as either **numerical** or **categorical**, and within each class there are important subtypes.

> **NOTE:**
>
> **Definition 1 (Numerical variable (quantitative variable))** A **numerical** (or **quantitative**) variable is a variable that takes values on a numeric scale, where arithmetic operations such as subtraction (and possibly division) are meaningful.

> **NOTE:**
>
> **Example 1 (Numerical variables in the WCGS)** Age, systolic blood pressure, total cholesterol, and number of cigarettes smoked per day are numerical variables in the WCGS dataset.

> **NOTE:**
>
> **Definition 2 (Interval variable)** An **interval variable** is a numerical variable for which differences between values are meaningful, but there is no natural zero point (so ratios of values are not meaningful).

> **NOTE:**
>
> **Example 2 (Temperature in degrees Celsius)** Temperature in degrees Celsius is an interval variable: a difference of 10 deg C is meaningful, but 30 deg C is not “twice as hot” as 15 deg C because 0 deg C is an arbitrary zero point (the freezing point of water) rather than the complete absence of heat.

> **NOTE:**
>
> **Definition 3 (Ratio variable)** A **ratio variable** is a numerical variable with a natural zero point, so that both differences and ratios of values are meaningful.

> **NOTE:**
>
> **Example 3 (Ratio variables in the WCGS)** Age, weight, cholesterol, blood pressure, and number of cigarettes per day are ratio variables: a value of 0 represents the complete absence of the quantity, so ratios of values are meaningful.

> **NOTE:**
>
> **Definition 4 (Continuous variable)** A **continuous variable** is a numerical variable whose possible values form an interval (or union of intervals) of real numbers. A continuous variable is always numerical.

> **NOTE:**
>
> **Example 4 (Continuous variables in the WCGS)** Age, systolic blood pressure, total cholesterol, and body mass index (BMI) are continuous variables: their possible values form a continuum of real numbers.

> **NOTE:**
>
> **Definition 5 (Discrete variable)** A **discrete variable** is a variable whose possible values form a countable set.

> **NOTE:**
>
> **Example 5 (Discrete variables in the WCGS)** In the WCGS dataset:
>
> - number of cigarettes per day is a discrete numerical variable (count);
> - coronary heart disease event status is a discrete categorical variable (binary).

> **NOTE:**
>
> *Remark 1* (Subtypes of numerical variables). A [numerical variable](#def-numerical-var) may be classified in two ways: as an [interval variable](#def-interval-var) or a [ratio variable](#def-ratio-var), and as a [continuous variable](#def-continuous-var) or a [discrete variable](#def-discrete-var).

> **NOTE:**
>
> *Remark 2* (Types of discrete variables). Discrete variables include both numerical types (such as [count variables](#def-count)) and categorical types (such as binary, nominal, and ordinal variables). In contrast, continuous variables are always numerical.

> **NOTE:**
>
> **Definition 6 (Categorical variable (qualitative variable))** A **categorical** (or **qualitative**) variable is a variable that takes values in a finite set of categories, where arithmetic operations such as differences are not meaningful.

> **NOTE:**
>
> **Example 6 (Categorical variables in the WCGS)** Behavioral pattern (Type A1, A2, B3, B4), smoking status (yes/no), and weight category are categorical variables in the WCGS dataset.

> **NOTE:**
>
> *Remark 3* (Kinds of categorical variables). Categorical variables may be nominal (unordered) or ordinal (ordered), and are always discrete.

> **NOTE:**
>
> **Definition 7 (Nominal variable)** A **nominal variable** is a categorical variable whose categories have no natural ordering.

> **NOTE:**
>
> **Example 7 (Nominal variables in the WCGS)** Behavioral pattern (Type A1, A2, B3, B4), arcus senilis (present/absent), and ABO blood type are nominal variables: there is no natural numerical ordering among the categories.

> **NOTE:**
>
> **Definition 8 (Ordinal variable)** An **ordinal variable** is a categorical variable whose categories have a natural ordering.

> **NOTE:**
>
> **Example 8 (Ordinal variables in the WCGS)** Weight category and age group are ordinal variables: their categories have a natural ordering, though the distances between categories are not measured on a numeric scale.

> **NOTE:**
>
> **Definition 9 (Binary variable)**
>
> A **[binary variable](https://morrison-lab.github.io/mds/indicator-functions.html#def-binary-variable)** takes only two possible values, often coded 0 (absence) and 1 (presence). A binary variable is a special case of a nominal variable.
>
> Source: Wikipedia contributors [\[5\]](#ref-wikipedia_binary_variable).

> **NOTE:**
>
> **Example 9 (Binary variables in the WCGS)** Coronary heart disease event status (`chd69`, yes/no) and current smoking status (`smoke`, yes/no) are binary variables.

# 3 Coding a categorical variable with numbers

> **NOTE:**
>
> **Exercise 2 (Dummy coding)** The Western Collaborative Group Study (WCGS) variable `behpat` (behavioral pattern) has four categories: A1, A2, B3, and B4.
>
> 1.  How many indicator variables are needed to represent `behpat` if A1 is the reference level?
> 2.  Give the values of those indicator variables, in the order A2, B3, B4, for a person in category B3, and for a person in category A1.

> **NOTE:**
>
> *Solution 2*.
>
> 1.  3 indicator variables, one for each non-reference category: A2, B3, and B4.
>
> 2.  In the order (A2, B3, B4): for B3, the values are (0, 1, 0); for A1, the values are (0, 0, 0).
>
> The reference level is the case where all indicators are 0.

> **NOTE:**
>
> **Definition 10 (Dummy variables)** **Dummy variables** are numeric variables that, together, are a numeric representation of a categorical variable.
>
> Source: Dobson and Barnett [\[6, Sec. 2.4\]](#ref-dobson4e).

> **NOTE:**
>
> **Example 10 (Dummy variables for chromosomal sex)** Let $S$ be the chromosomal sex of a newborn, a categorical variable with the categories “female” and “male”. Let $M = 1$ if $S$ is “male” and $M = 0$ if $S$ is “female”, and let $F = 1$ if $S$ is “female” and $F = 0$ if $S$ is “male”. Together, $M$ and $F$ are dummy variables for $S$.

> **NOTE:**
>
> *Remark 4* (Other ways to code dummy variables). There are other ways to construct dummy variables. One is to use the values $-1$ and $1$: for example, $-1$ for “female” and $1$ for “male”. See Dobson and Barnett [\[6\]](#ref-dobson4e), section 2.4, for details.

> **NOTE:**
>
> **Definition 11 (Indicator variable)** An **indicator variable** is a [dummy variable](#def-dummy-variable) whose only values are 0 and 1.
>
> Source: Dobson and Barnett [\[6, Sec. 2.4\]](#ref-dobson4e).

> **NOTE:**
>
> **Example 11 (Indicator variables for chromosomal sex)** In [Example 10](#exm-dummy-sex), $M$ and $F$ are indicator variables: each takes only the values 0 and 1. A dummy variable that uses the values $-1$ and $1$ ([Remark 4](#rem-dummy-other-codings)) is not an indicator variable.

> **NOTE:**
>
> **Definition 12 (Reference level)** The **reference level** of a categorical variable is the category that does not have its own [indicator variable](#def-indicator-variable). An observation in the reference level has the value 0 for every indicator variable of that categorical variable.

> **NOTE:**
>
> *Remark 5* (Source: Reference level). Dobson and Barnett [\[6, Sec. 2.4\]](#ref-dobson4e), who call this the corner point parameterization.

> **NOTE:**
>
> **Example 12 (The reference level for chromosomal sex)** Take chromosomal sex $S$ with the indicator variable $M$ for “male” ([Example 10](#exm-dummy-sex)). The category “female” has no indicator variable, so “female” is the reference level, and a female newborn has $M = 0$. In [Exercise 2](#exr-dummy-coding), category A1 of `behpat` is the reference level.

> **NOTE:**
>
> *Remark 6* (Any category can be the reference level). The choice of reference level changes how we code the categories. It does not change what the data say. For example, in [Example 12](#exm-reference-level-sex), we could instead use “male” as the reference level and the indicator variable $F$ for “female”. Both choices describe the same two groups.

# 4 Taxonomy of variable types

[Figure 2](#fig-var-taxonomy) illustrates the relationships among these variable types.

> **NOTE:**
>
> Show code
>
> ``` downlit
> nodes <- tibble::tribble(
>   ~id,   ~x,    ~y,   ~label,
>   "V",    5,    4.5,  "Variables",
>   "N",    2.5,  3,    "Numerical\n(quantitative)",
>   "C",    7.5,  3,    "Categorical\n(qualitative)",
>   "I",    1,    1.5,  "Interval\n(no true zero)\ne.g. temp. in deg C",
>   "R",    4,    1.5,  "Ratio\n(true zero)\ne.g. age, weight",
>   "CT",   3,    0,    "Continuous\ne.g. age, BMI",
>   "CNT",  5,    0,    "Count\n(discrete)\ne.g. cigs/day",
>   "NOM",  6.5,  1.5,  "Nominal\n(unordered)\ne.g. blood type",
>   "ORD",  8.5,  1.5,  "Ordinal\n(ordered)\ne.g. wt. category",
>   "BIN",  6.5,  0,    "Binary\n(2 categories)\ne.g. CHD event"
> )
> edges <- tibble::tribble(
>   ~from, ~to,
>   "V",   "N",
>   "V",   "C",
>   "N",   "I",
>   "N",   "R",
>   "R",   "CT",
>   "R",   "CNT",
>   "C",   "NOM",
>   "C",   "ORD",
>   "NOM", "BIN"
> ) |>
>   dplyr::left_join(
>     dplyr::select(nodes, id, x, y),
>     by = c("from" = "id")
>   ) |>
>   dplyr::rename(x_from = x, y_from = y) |>
>   dplyr::left_join(
>     dplyr::select(nodes, id, x, y),
>     by = c("to" = "id")
>   ) |>
>   dplyr::rename(x_to = x, y_to = y)
> fill_colors <- c(
>   "V" = "#f0f0f0",
>   "N" = "#d0e8ff", "C" = "#ffe8d0",
>   "I" = "#e8f4ff", "R" = "#e8f4ff",
>   "CT" = "#c8e8ff", "CNT" = "#c8e8ff",
>   "NOM" = "#ffe0c0", "ORD" = "#ffe0c0",
>   "BIN" = "#ffd0a0"
> )
> ggplot2::ggplot() +
>   ggplot2::aes() +
>   ggplot2::geom_segment(
>     data = edges,
>     ggplot2::aes(
>       x = x_from, y = y_from - 0.45,
>       xend = x_to, yend = y_to + 0.45
>     ),
>     color = "grey50"
>   ) +
>   ggplot2::geom_tile(
>     data = nodes,
>     ggplot2::aes(x = x, y = y, fill = id),
>     width = 1.7, height = 0.8,
>     color = "grey40", linewidth = 0.4,
>     show.legend = FALSE
>   ) +
>   ggplot2::geom_text(
>     data = nodes,
>     ggplot2::aes(x = x, y = y, label = label),
>     size = 2.8, lineheight = 0.9
>   ) +
>   ggplot2::scale_fill_manual(values = fill_colors) +
>   ggplot2::scale_y_continuous(
>     limits = c(-0.5, 5.1), expand = c(0, 0)
>   ) +
>   ggplot2::scale_x_continuous(
>     limits = c(0, 10), expand = c(0, 0)
>   ) +
>   ggplot2::theme_void()
> ```
>
> [![Taxonomy of variable types. Variables divide into Numerical (quantitative) and Categorical (qualitative). Numerical variables subdivide into Interval (no true zero) and Ratio (true zero); Ratio variables further divide into Continuous and Count. Categorical variables subdivide into Nominal (unordered) and Ordinal (ordered); Nominal includes Binary as a special case.](data_files/figure-revealjs/unnamed-chunk-2-1.png)](data_files/figure-revealjs/unnamed-chunk-2-1.png "Figure 2: Taxonomy of variable types. Count variables are discrete and numerical; binary, nominal, and ordinal variables are discrete and categorical.")
>
> Figure 2: Taxonomy of variable types. Count variables are discrete and numerical; binary, nominal, and ordinal variables are discrete and categorical.

> **NOTE:**
>
> The continuous/discrete distinction cuts across the numerical/categorical distinction. Continuous variables are always numerical. Discrete variables include both numerical types (such as count variables) and categorical types (such as binary, nominal, and ordinal variables).

# 5 Variables in the WCGS dataset

[Table 1](#tbl-wcgs-vartypes) shows selected variables from the Western Collaborative Group Study (WCGS) dataset and their types.

> **NOTE:**
>
> Show code
>
> ``` downlit
> tibble::tribble(
>   ~Variable, ~Description, ~Type, ~Scale,
>   "`age`", "Age (years)", "Continuous", "Ratio",
>   "`chol`", "Total cholesterol", "Continuous", "Ratio",
>   "`sbp`", "Systolic blood pressure", "Continuous", "Ratio",
>   "`bmi`", "Body mass index (kg/m^2)", "Continuous", "Ratio",
>   "`weight`", "Weight (lbs)", "Continuous", "Ratio",
>   "`ncigs`", "Cigarettes per day", "Count (discrete)", "Ratio",
>   "`chd69`", "CHD event by 1969", "Binary (nominal)", "Nominal",
>   "`smoke`", "Current smoking", "Binary (nominal)", "Nominal",
>   "`arcus`", "Arcus senilis", "Binary (nominal)", "Nominal",
>   "`dibpat`", "Behavioral pattern (A/B)", "Binary (nominal)", "Nominal",
>   "`behpat`", "Behavioral pattern (A1/A2/B3/B4)", "Nominal", "Nominal",
>   "`wghtcat`", "Weight category", "Ordinal", "Ordinal",
>   "`agec`", "Age group", "Ordinal", "Ordinal"
> ) |>
>   knitr::kable()
> ```
>
> | Variable  | Description                      | Type             | Scale   |
> |:----------|:---------------------------------|:-----------------|:--------|
> | `age`     | Age (years)                      | Continuous       | Ratio   |
> | `chol`    | Total cholesterol                | Continuous       | Ratio   |
> | `sbp`     | Systolic blood pressure          | Continuous       | Ratio   |
> | `bmi`     | Body mass index (kg/m^2)         | Continuous       | Ratio   |
> | `weight`  | Weight (lbs)                     | Continuous       | Ratio   |
> | `ncigs`   | Cigarettes per day               | Count (discrete) | Ratio   |
> | `chd69`   | CHD event by 1969                | Binary (nominal) | Nominal |
> | `smoke`   | Current smoking                  | Binary (nominal) | Nominal |
> | `arcus`   | Arcus senilis                    | Binary (nominal) | Nominal |
> | `dibpat`  | Behavioral pattern (A/B)         | Binary (nominal) | Nominal |
> | `behpat`  | Behavioral pattern (A1/A2/B3/B4) | Nominal          | Nominal |
> | `wghtcat` | Weight category                  | Ordinal          | Ordinal |
> | `agec`    | Age group                        | Ordinal          | Ordinal |
>
> Selected WCGS variables and their types {.caption-top .table .table-sm .table-striped .small}
>
> Table 1: Selected WCGS variables and their types

# 6 Random variables

## 6.1 Binary variables

> **NOTE:**
>
> **Definition 13 (Binary random variable)**
>
> A **[binary variable](https://morrison-lab.github.io/mds/indicator-functions.html#def-binary-variable)** is a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$ that has only two possible values in its [range](https://morrison-lab.github.io/pds/random-variables.html#def-range). The two values are usually coded as $0$ and $1$, so that $\mathcal{R}(X) = \{0, 1\}$.

> **NOTE:**
>
> **Exercise 3 (Examples of binary variables)** What are some examples of [binary variables](#def-binary-var) in the health sciences?

> **NOTE:**
>
> *Solution 3*. Examples of binary outcomes include:
>
> - exposure (exposed vs unexposed)
> - disease status (diseased vs healthy)
> - recovery (recovered vs unrecovered)
> - relapse (relapse vs remission)
> - return to hospital (returned vs not returned)
> - vital status (dead vs alive)

## 6.2 Count variables

> **NOTE:**
>
> **Definition 14 (Count variable)** A **count variable** is a random variable whose possible values are some subset of the non-negative integers; specifically, a random variable $X$ such that:
>
> $$\mathcal{R}(X) \subseteq \mathbb{N}$$

> **NOTE:**
>
> **Exercise 4 (Examples of count variables)** What are some examples of count variables?

> **NOTE:**
>
> *Solution 4*. Examples of count variables include:
>
> - number of fish in a pond
> - number of cyclones per season
> - seconds of tooth-brushing per session (when rounded)
> - infections per person-year
> - visits to an emergency room per person-month
> - car accidents per 1,000 miles driven

#### 6.2.0.1 Probability distributions for count outcomes

Standard probability distributions for count outcomes include:

- [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#sec-poisson-dist)
- [Negative binomial distribution](https://morrison-lab.github.io/pds/distributions.html#sec-nb-dist)

# Definitions on this page

- [Definition 1 (Numerical variable (quantitative variable))](#def-numerical-var)
- [Definition 2 (Interval variable)](#def-interval-var)
- [Definition 3 (Ratio variable)](#def-ratio-var)
- [Definition 4 (Continuous variable)](#def-continuous-var)
- [Definition 5 (Discrete variable)](#def-discrete-var)
- [Definition 6 (Categorical variable (qualitative variable))](#def-categorical-var)
- [Definition 7 (Nominal variable)](#def-nominal-var)
- [Definition 8 (Ordinal variable)](#def-ordinal-var)
- [Definition 9 (Binary variable)](#def-binary-var)
- [Definition 10 (Dummy variables)](#def-dummy-variable)
- [Definition 11 (Indicator variable)](#def-indicator-variable)
- [Definition 12 (Reference level)](#def-reference-level)
- [Definition 13 (Binary random variable)](#def-binary)
- [Definition 14 (Count variable)](#def-count)

# References

\[1\]

R. H. Rosenman, R. J. Brand, C. D. Jenkins, M. Friedman, R. Straus, and M. Wurm, “Coronary heart disease in the Western Collaborative Group Study: Final follow-up experience of 8 1/2 years,” *JAMA*, vol. 233, no. 8, pp. 872–877, 1975, doi: [10.1001/jama.1975.03260080034016](https://doi.org/10.1001/jama.1975.03260080034016).

\[2\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

\[3\]

Wikipedia contributors, “Type A and type B personality theory — Wikipedia, the free encyclopedia.” 2027. Available: <https://en.wikipedia.org/wiki/Type_A_and_Type_B_personality_theory>

\[4\]

J. Faraway, *faraway: Datasets and functions for books by Julian Faraway*. 2025. Available: <https://CRAN.R-project.org/package=faraway>

\[5\]

Wikipedia contributors, “Binary variable — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Binary_variable>

\[6\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

Back to top
