# Classification and Diagnostic Tests

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-02 02:50:56 (PST)

# 1 Introduction

Classification is a core problem in statistics and machine learning: we seek to assign individuals or observations to one of several discrete categories based on available data. In medicine and epidemiology, classification problems arise constantly; for example, a clinician decides whether a patient has a disease based on evidence such as:

- test results;
- biomarkers;
- clinical signs.

A test can look highly accurate in isolation, yet its predictive value for an individual patient depends heavily on the prevalence of the condition in the population being tested. Understanding this interplay requires [Bayes’ theorem](https://morrison-lab.github.io/pds/probability-basics.html#thm-bayes) and the [law of total probability](https://morrison-lab.github.io/pds/probability-basics.html#thm-total-prob) [\[1\]](#ref-wikipedia_bayes_theorem).

> **NOTE:**
>
> **Definition 1 (Classification)** A **classification problem** is a statistical problem in which we seek to assign each observation to one of two or more discrete categories based on its observed features or predictors $x$.
>
> Source: Wikipedia contributors [\[2\]](#ref-wikipedia_statistical_classification).

> **NOTE:**
>
> **Definition 2 (Class)** The discrete categories of a classification problem ([Definition 1](#def-classification)) are its **classes**. Let $\mathcal{C}$ be a set of $K$ classes (for example, $\mathcal{C}= {\mathopen{}\left\{1, \dots, K\right\}\mathclose{}}$, or a set of text labels).

> **NOTE:**
>
> **Definition 3 (Classification rule)** A **classification rule** $c$ maps features to classes ([Definition 2](#def-class)):
>
> $$c: x \mapsto c(x) \in \mathcal{C} \tag{1}$$

> **NOTE:**
>
> **Definition 4 (Predicted probability)** The **predicted probability** of [class](#def-class) $k$ at [features](model-validation.llms.md#def-feature) $x$ is the [conditional probability](https://morrison-lab.github.io/pds/probability-basics.html#def-conditional-prob) of that class given those features, under a model:
>
> $${\hat{p}_{k}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}{\Pr\mathopen{}\left(Y= k\mid x\right)\mathclose{}} \tag{2}$$
>
> When the model is [fitted](model-validation.llms.md#def-fitted-model), the predicted probability is an [estimate](estimation.llms.md#def-estimate) of the true conditional probability. The two can differ, by the [estimation error](estimation.llms.md#def-estimation-error).

> **NOTE:**
>
> **Definition 5 (Binary classification)** A **binary classification problem** is a [classification problem](#def-classification) whose set of [classes](#def-class) $\mathcal{C}$ consists of $K = 2$ distinct categories, one representing the presence of a condition of interest ($k_1$) and the other representing its absence ($k_0$):
>
> $$\mathcal{C}= {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}}, \quad \mathopen{}\left|\mathcal{C}\right|\mathclose{} = 2 \tag{3}$$
>
> Source: Wikipedia contributors [\[2\]](#ref-wikipedia_statistical_classification).

> **NOTE:**
>
> *Remark 1* (Further reading on classification terms). The [DATA 571 notes](https://morrison-lab.github.io/lds/) define the terms above with examples on spam and car data, and [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) the number of [classes](#def-class) by $C$ instead of $K$:
>
> - [classification](https://morrison-lab.github.io/lds/chapters/learning-with-and-without-labels.html#def-classification) and [binary classification](https://morrison-lab.github.io/lds/chapters/first-model.html#def-binary-classification);
> - [classes](https://morrison-lab.github.io/lds/chapters/first-model.html#def-class);
> - [classification rules](https://morrison-lab.github.io/lds/chapters/first-model.html#def-classification-rule);
> - [predicted probabilities](https://morrison-lab.github.io/lds/chapters/first-model.html#def-predicted-probability).

> **NOTE:**
>
> **Definition 6 (Diagnostic test)** A **diagnostic test** for a disease (also called a **test**) is a [classification rule](#def-classification-rule) $c$ for the [binary classification problem](#def-binary-classification) in which $k_1$ is “has the disease” and $k_0$ is “does not have the disease” [\[3\]](#ref-wikipedia_diagnostic_test), [\[4\]](#ref-wikipedia_sensitivity_and_specificity):
>
> $$c: x\mapsto {c\mathopen{}\left(x\right)\mathclose{}} \in {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}} \tag{4}$$

> **NOTE:**
>
> **Definition 7 (Positive classification)** In a [binary classification problem](#def-binary-classification) with $\mathcal{C}= {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}}$, for an observation drawn from a [population](exploratory-descriptive.llms.md#def-population) and assigned [class](#def-class) $Y \in \mathcal{C}$ (for example, $Y = c(X)$ when a [classification rule](#def-classification-rule) $c$ classifies the observation from its feature $X$), a **positive classification** (also called **positive**, and written ${+}$) is the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the observation is assigned to $k_1$:
>
> $${+}\stackrel{\text{def}}{=}{\mathopen{}\left\{Y = k_1\right\}\mathclose{}} \tag{5}$$
>
> Source: Wikipedia contributors [\[2\]](#ref-wikipedia_statistical_classification); Wikipedia contributors [\[4\]](#ref-wikipedia_sensitivity_and_specificity).

> **NOTE:**
>
> **Definition 8 (Negative classification)** In a [binary classification problem](#def-binary-classification) with $\mathcal{C}= {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}}$, for an observation drawn from a [population](exploratory-descriptive.llms.md#def-population) and assigned [class](#def-class) $Y \in \mathcal{C}$ (for example, $Y = c(X)$ when a [classification rule](#def-classification-rule) $c$ classifies the observation from its feature $X$), a **negative classification** (also called **negative**, and written ${-}$) is the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the observation is assigned to $k_0$:
>
> $${-}\stackrel{\text{def}}{=}{\mathopen{}\left\{Y = k_0\right\}\mathclose{}} \tag{6}$$
>
> Source: Wikipedia contributors [\[2\]](#ref-wikipedia_statistical_classification); Wikipedia contributors [\[4\]](#ref-wikipedia_sensitivity_and_specificity).

> **NOTE:**
>
> **Example 1 (A diagnostic test as a classification rule)** In a [binary classification problem](#def-binary-classification), a COVID-19 [test](#def-diagnostic-test) assigns each person tested to one of $K = 2$ [classes](#def-class), “has COVID-19” ($k_1$) or “does not have COVID-19” ($k_0$), based on a single feature $x$: whether the test’s result is “[positive](#def-positive-classification)” or “[negative](#def-negative-classification)”. The test is the [classification rule](#def-classification-rule) that assigns a positive result to $k_1$ and a negative result to $k_0$:
>
> $$c(x) \stackrel{\text{def}}{=}
> \begin{cases}
> \text{has COVID-19} & \text{if } x = \text{positive} \\
> \text{does not have COVID-19} & \text{if } x = \text{negative}
> \end{cases}
> \tag{7}$$
>
> For a person drawn from a [population](exploratory-descriptive.llms.md#def-population) with test result $X$, the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the test is positive is ${+}= {\mathopen{}\left\{c(X) = \text{has COVID-19}\right\}\mathclose{}}$, and the event that the test is negative is ${-}= {\mathopen{}\left\{c(X) = \text{does not have COVID-19}\right\}\mathclose{}}$.

> **NOTE:**
>
> **Exercise 1 (Negative classification as a complement)** In a [binary classification problem](#def-binary-classification) with $\mathcal{C}= {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}}$, show that when each observation is assigned a [class](#def-class) $Y \in \mathcal{C}$, the [negative classification](#def-negative-classification) [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) ${-}$ is the [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) of the [positive classification](#def-positive-classification) event ${+}$: ${-}= \neg {+}$.

> **NOTE:**
>
> *Solution 1*. Because $\mathcal{C}= {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}}$ with $\mathopen{}\left|\mathcal{C}\right|\mathclose{} = 2$ ([Definition 5](#def-binary-classification)), the [classes](#def-class) $k_1$ and $k_0$ are distinct, so $Y \in \mathcal{C}$ equals $k_0$ if and only if $Y \neq k_1$:
>
> $$\begin{aligned}
> {-}
> &= {\mathopen{}\left\{Y = k_0\right\}\mathclose{}}
> && \text{(definition of negative classification)} \\
> &= {\mathopen{}\left\{Y \neq k_1\right\}\mathclose{}}
> && \text{(since } Y \in {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}} \text{ with } k_1 \neq k_0\text{)} \\
> &= \neg {\mathopen{}\left\{Y = k_1\right\}\mathclose{}}
> && \text{(definition of complement)} \\
> &= \neg {+}
> && \text{(definition of positive classification)}
> \end{aligned}
> \tag{8}$$

> **NOTE:**
>
> **Theorem 1 (Negative classification is the complement of positive classification)**
>
> In a [binary classification problem](#def-binary-classification) with $\mathcal{C}= {\mathopen{}\left\{k_1, k_0\right\}\mathclose{}}$, when each observation is assigned a [class](#def-class) $Y \in \mathcal{C}$, the [negative classification](#def-negative-classification) [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) ${-}$ is the [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) of the [positive classification](#def-positive-classification) event ${+}$:
>
> $${-}= \neg {+} \tag{9}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 1](#exr-negative-classification-complement), worked in [Solution 1](#sol-negative-classification-complement).

> **NOTE:**
>
> *Remark 2* (Labels in binary classification). In a [binary classification problem](#def-binary-classification), the two [classes](#def-class) $k_1$ and $k_0$ are often labeled “[positive](#def-positive-classification)” and “[negative](#def-negative-classification)”, or, in medical diagnostic testing, “has the disease” and “does not have the disease”.

# 2 Diagnostic tests

## 2.1 The four outcomes of a test

> **NOTE:**
>
> **Exercise 2 (Outcomes of a diagnostic test)** A [diagnostic test](#def-diagnostic-test) is either [positive](#def-positive-classification) or [negative](#def-negative-classification), and the person tested either has the disease or does not have it.
>
> State every combination of its result and the person’s disease status.

> **NOTE:**
>
> *Solution 2*. There are $2 \times 2 = 4$ combinations. The [test](#def-diagnostic-test) is right in two of them:
>
> - it is [positive](#def-positive-classification) and the person has the disease;
> - it is [negative](#def-negative-classification) and the person does not have the disease.
>
> The test is wrong in the other two:
>
> - it is positive and the person does not have the disease;
> - it is negative and the person has the disease.

> **NOTE:**
>
> **Definition 9 (True positive)** A **true positive** is the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that a [diagnostic test](#def-diagnostic-test) is [positive](#def-positive-classification) (${+}$) and the person tested has the disease ($D$) [\[4\]](#ref-wikipedia_sensitivity_and_specificity), [\[5\]](#ref-wikipedia_true_positive):
>
> $$\text{true positive} \stackrel{\text{def}}{=}{+}\cap D \tag{10}$$
>
> A person for whom this event [occurs](https://morrison-lab.github.io/pds/probability-basics.html#def-occurs) is also called a true positive.

> **NOTE:**
>
> **Example 2 (True positives of a COVID-19 test)** Suppose 10,000 people take a COVID-19 [test](#def-diagnostic-test), and 700 of them have COVID-19. The test is [positive](#def-positive-classification) for 693 of these 700. Each of the 693 has COVID-19 and tested positive, so the test gives 693 [true positives](#def-true-positive). [Figure 1](#fig-true-positive) puts them in a grid of disease status and test result.
>
> Code: draw the true positives of the test
>
> ``` downlit
> outcome_counts <- tibble::tribble(
>   ~step, ~disease,       ~result,    ~verdict, ~cell_text,
>   1,     "Has COVID-19", "Positive", "Right",  "693 true positives",
>   2,     "No COVID-19",  "Positive", "Wrong",  "93 false positives",
>   3,     "Has COVID-19", "Negative", "Wrong",  "7 false negatives",
>   4,     "No COVID-19",  "Negative", "Right",  "9,207 true negatives"
> ) |>
>   labelled::set_variable_labels(
>     disease = "True disease status",
>     result = "Test result",
>     verdict = "The test is"
>   )
>
> verdicts <- c("Right", "Wrong")
> tile_colors <- c(Right = "#08519c", Wrong = "#fdd0a2")
> text_colors <- c(Right = "white", Wrong = "black")
> no_lines <- ggplot2::element_blank()
>
> # The empty grid: four gray cells, which each example fills one at a time.
> outcome_grid <- outcome_counts |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = disease, y = result) +
>   ggplot2::geom_tile(fill = "grey90", color = "white", linewidth = 2) +
>   ggplot2::scale_x_discrete(position = "top") +
>   ggplot2::scale_fill_manual(values = tile_colors, limits = verdicts) +
>   ggplot2::scale_color_manual(values = text_colors, guide = "none") +
>   ggplot2::theme_minimal(base_size = 14) +
>   ggplot2::theme(panel.grid = no_lines, legend.position = "bottom")
>
> outcomes_so_far <- outcome_counts |>
>   dplyr::filter(step <= 1)
>
> outcome_grid +
>   ggplot2::geom_tile(
>     data = outcomes_so_far,
>     mapping = ggplot2::aes(fill = verdict),
>     color = "white",
>     linewidth = 2,
>     show.legend = TRUE
>   ) +
>   ggplot2::geom_text(
>     data = outcomes_so_far,
>     mapping = ggplot2::aes(label = cell_text, color = verdict),
>     size = 5
>   )
> ```
>
> > **NOTE:**
> >
> > [![A grid with two columns, for people with and without COVID-19, and two rows, for positive and negative tests. Three cells are gray and empty. The cell for people with COVID-19 who test positive reads 693 true positives, in the dark color for a test that is right.](classification_files/figure-html/fig-true-positive-1.png)](classification_files/figure-html/fig-true-positive-1.png "Figure 1: The 693 true positives among 10,000 people who take a COVID-19 test. The three gray cells are still to be counted.")
> >
> > Figure 1: The 693 true positives among 10,000 people who take a COVID-19 test. The three gray cells are still to be counted.

> **NOTE:**
>
> **Definition 10 (False positive)** A **false positive** is the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that a [diagnostic test](#def-diagnostic-test) is [positive](#def-positive-classification) (${+}$) and the person tested does not have the disease ($\neg D$, the [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) of having it, $D$) [\[4\]](#ref-wikipedia_sensitivity_and_specificity), [\[6\]](#ref-wiktionary_false_positive):
>
> $$\text{false positive} \stackrel{\text{def}}{=}{+}\cap \neg D \tag{11}$$
>
> A person for whom this event [occurs](https://morrison-lab.github.io/pds/probability-basics.html#def-occurs) is also called a false positive.

> **NOTE:**
>
> **Example 3 (False positives of a COVID-19 test)** Of the 10,000 people in [Example 2](#exm-true-positive), $10{,}000 - 700 = 9{,}300$ do not have COVID-19. The [test](#def-diagnostic-test) is [positive](#def-positive-classification) for 93 of these 9,300. Each of the 93 tested positive without having COVID-19, so the test gives 93 [false positives](#def-false-positive). [Figure 2](#fig-false-positive) adds them to the grid.
>
> Code: draw the true and false positives of the test
>
> ``` downlit
> outcomes_so_far <- outcome_counts |>
>   dplyr::filter(step <= 2)
>
> outcome_grid +
>   ggplot2::geom_tile(
>     data = outcomes_so_far,
>     mapping = ggplot2::aes(fill = verdict),
>     color = "white",
>     linewidth = 2,
>     show.legend = TRUE
>   ) +
>   ggplot2::geom_text(
>     data = outcomes_so_far,
>     mapping = ggplot2::aes(label = cell_text, color = verdict),
>     size = 5
>   )
> ```
>
> > **NOTE:**
> >
> > [![The same grid with the row for positive tests filled and the row for negative tests gray. People with COVID-19: 693 true positives, in the dark color for a test that is right. People without COVID-19: 93 false positives, in the light color for a test that is wrong.](classification_files/figure-html/fig-false-positive-1.png)](classification_files/figure-html/fig-false-positive-1.png "Figure 2: The 693 true positives and the 93 false positives among 10,000 people who take a COVID-19 test. The two gray cells, for negative tests, are still to be counted.")
> >
> > Figure 2: The 693 true positives and the 93 false positives among 10,000 people who take a COVID-19 test. The two gray cells, for negative tests, are still to be counted.

> **NOTE:**
>
> **Definition 11 (False negative)** A **false negative** is the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that a [diagnostic test](#def-diagnostic-test) is [negative](#def-negative-classification) (${-}$) and the person tested has the disease ($D$) [\[4\]](#ref-wikipedia_sensitivity_and_specificity), [\[7\]](#ref-wiktionary_false_negative):
>
> $$\text{false negative} \stackrel{\text{def}}{=}{-}\cap D \tag{12}$$
>
> A person for whom this event [occurs](https://morrison-lab.github.io/pds/probability-basics.html#def-occurs) is also called a false negative.

> **NOTE:**
>
> **Example 4 (False negatives of a COVID-19 test)** In [Example 2](#exm-true-positive), 700 people have COVID-19, and the [test](#def-diagnostic-test) is [positive](#def-positive-classification) for 693 of them. It is [negative](#def-negative-classification) for the other $700 - 693 = 7$. Each of the 7 has COVID-19 and tested negative, so the test gives 7 [false negatives](#def-false-negative). [Figure 3](#fig-false-negative) adds them to the grid.
>
> Code: draw the true positives, false positives, and false negatives of the test
>
> ``` downlit
> outcomes_so_far <- outcome_counts |>
>   dplyr::filter(step <= 3)
>
> outcome_grid +
>   ggplot2::geom_tile(
>     data = outcomes_so_far,
>     mapping = ggplot2::aes(fill = verdict),
>     color = "white",
>     linewidth = 2,
>     show.legend = TRUE
>   ) +
>   ggplot2::geom_text(
>     data = outcomes_so_far,
>     mapping = ggplot2::aes(label = cell_text, color = verdict),
>     size = 5
>   )
> ```
>
> > **NOTE:**
> >
> > [![The same grid with three cells filled. Top row, positive tests: 693 true positives in the dark color and 93 false positives in the light color. Under the true positives is a light cell of 7 false negatives, the people with COVID-19 who test negative. The cell for people without COVID-19 who test negative is gray and empty.](classification_files/figure-html/fig-false-negative-1.png)](classification_files/figure-html/fig-false-negative-1.png "Figure 3: The 693 true positives, 93 false positives, and 7 false negatives among 10,000 people who take a COVID-19 test. The gray cell, for people without COVID-19 who test negative, is still to be counted.")
> >
> > Figure 3: The 693 true positives, 93 false positives, and 7 false negatives among 10,000 people who take a COVID-19 test. The gray cell, for people without COVID-19 who test negative, is still to be counted.

> **NOTE:**
>
> **Definition 12 (True negative)** A **true negative** is the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that a [diagnostic test](#def-diagnostic-test) is [negative](#def-negative-classification) (${-}$) and the person tested does not have the disease ($\neg D$, the [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) of having it, $D$) [\[4\]](#ref-wikipedia_sensitivity_and_specificity), [\[8\]](#ref-wikipedia_true_negative):
>
> $$\text{true negative} \stackrel{\text{def}}{=}{-}\cap \neg D \tag{13}$$
>
> A person for whom this event [occurs](https://morrison-lab.github.io/pds/probability-basics.html#def-occurs) is also called a true negative.

> **NOTE:**
>
> **Example 5 (True negatives of a COVID-19 test)** In [Example 3](#exm-false-positive), 9,300 people do not have COVID-19, and the [test](#def-diagnostic-test) is [positive](#def-positive-classification) for 93 of them. It is [negative](#def-negative-classification) for the other $9{,}300 - 93 = 9{,}207$. Each of the 9,207 tested negative and does not have COVID-19, so the test gives 9,207 [true negatives](#def-true-negative). [Figure 4](#fig-true-negative) completes the grid. Each of the 10,000 people is in exactly one cell:
>
> $$693 + 93 + 7 + 9{,}207 = 10{,}000 \tag{14}$$
>
> Code: draw the four outcomes of the test
>
> ``` downlit
> outcome_grid +
>   ggplot2::geom_tile(
>     data = outcome_counts,
>     mapping = ggplot2::aes(fill = verdict),
>     color = "white",
>     linewidth = 2,
>     show.legend = TRUE
>   ) +
>   ggplot2::geom_text(
>     data = outcome_counts,
>     mapping = ggplot2::aes(label = cell_text, color = verdict),
>     size = 5
>   )
> ```
>
> > **NOTE:**
> >
> > [![A grid with all four cells filled. Top row, positive tests: 693 true positives and 93 false positives. Bottom row, negative tests: 7 false negatives and 9,207 true negatives. The true positive and true negative cells are dark, and the other two are light.](classification_files/figure-html/fig-true-negative-1.png)](classification_files/figure-html/fig-true-negative-1.png "Figure 4: The 10,000 people who take the COVID-19 test, counted by true disease status (columns) and test result (rows). Dark cells are the people whose test is right, and light cells are the people whose test is wrong.")
> >
> > Figure 4: The 10,000 people who take the COVID-19 test, counted by true disease status (columns) and test result (rows). Dark cells are the people whose test is right, and light cells are the people whose test is wrong.

## 2.2 Diagnostic test characteristics

> **NOTE:**
>
> **Definition 13 (Sensitivity)** The **sensitivity** of a [diagnostic test](#def-diagnostic-test) is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that the test is [positive](#def-positive-classification) (${+}$), given that the person tested has the disease ($D$):
>
> $$\text{sensitivity} \stackrel{\text{def}}{=}\Pr({+}\mid D) \tag{15}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_sensitivity_and_specificity).

> **NOTE:**
>
> **Example 6 (Sensitivity of a COVID-19 test)** Suppose a COVID-19 test is [positive](#def-positive-classification) for 99% of the people who have COVID-19. Let $D$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) “the person has COVID-19” and ${+}$ the event “the test is positive”. Then the test’s sensitivity ([Definition 13](#def-sensitivity)) is:
>
> $$\Pr({+}\mid D) = 0.99 \tag{16}$$

> **NOTE:**
>
> **Definition 14 (Specificity)** The **specificity** of a [diagnostic test](#def-diagnostic-test) is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that the test is [negative](#def-negative-classification) (${-}$), given that the person tested does not have the disease ($\neg D$):
>
> $$\text{specificity} \stackrel{\text{def}}{=}\Pr({-}\mid \neg D) \tag{17}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_sensitivity_and_specificity).

> **NOTE:**
>
> **Example 7 (Specificity of a COVID-19 test)** Suppose the COVID-19 test of [Example 6](#exm-sensitivity) is [negative](#def-negative-classification) for 99% of the people who do not have COVID-19. Then its specificity ([Definition 14](#def-specificity)) is:
>
> $$\Pr({-}\mid \neg D) = 0.99 \tag{18}$$
>
> By the [complement rule](https://morrison-lab.github.io/pds/probability-basics.html#cor-p-neg0) and [Theorem 1](#thm-negative-classification-complement), its false positive rate is:
>
> $$\begin{aligned}
> \Pr({+}\mid \neg D)
> &= 1 - \Pr(\neg {+}\mid \neg D)
> && \text{(complement rule, conditional on } \neg D \text{)} \\
> &= 1 - \Pr({-}\mid \neg D)
> && \text{(negative classification is the complement of positive)} \\
> &= 1 - 0.99
> && \text{(substitute the specificity)} \\
> &= 0.01
> && \text{(subtract)}
> \end{aligned}
> \tag{19}$$

> **NOTE:**
>
> **Definition 15 (Prevalence)** The **prevalence** of a disease in a population is the probability that a person drawn from that population has the disease ($D$):
>
> $$\text{prevalence} \stackrel{\text{def}}{=}\Pr(D) \tag{20}$$
>
> Source: Wikipedia contributors [\[9\]](#ref-wikipedia_prevalence).

> **NOTE:**
>
> **Example 8 (Prevalence of COVID-19)** Suppose 7% of the population being tested with the COVID-19 test of [Example 6](#exm-sensitivity) has COVID-19. Then the prevalence ([Definition 15](#def-prevalence)) is:
>
> $$\Pr(D) = 0.07 \tag{21}$$
>
> and, by the [complement rule](https://morrison-lab.github.io/pds/probability-basics.html#cor-p-neg0), the probability that a person drawn from that population does not have COVID-19 is:
>
> $$\begin{aligned}
> \Pr(\neg D)
> &= 1 - \Pr(D)
> && \text{(complement rule)} \\
> &= 1 - 0.07
> && \text{(substitute the prevalence)} \\
> &= 0.93
> && \text{(subtract)}
> \end{aligned}
> \tag{22}$$

## 2.3 Predictive values

> **NOTE:**
>
> **Definition 16 (Positive predictive value (PPV))** The **positive predictive value** of a [diagnostic test](#def-diagnostic-test) is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that the person tested has the disease ($D$), given that the test is [positive](#def-positive-classification) (${+}$):
>
> $$\mathrm{PPV}\stackrel{\text{def}}{=}{{\Pr\mathopen{}\left(D \mid{+}\right)\mathclose{}}} \tag{23}$$
>
> Source: Wikipedia contributors [\[10\]](#ref-wikipedia_positive_and_negative_predictive_values).

> **NOTE:**
>
> **Example 9 (PPV of a COVID-19 test)** For the COVID-19 test of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity), used in the [population](exploratory-descriptive.llms.md#def-population) of [Example 8](#exm-prevalence), [Bayes’ theorem](https://morrison-lab.github.io/pds/probability-basics.html#exm-bayes) gives the positive predictive value ([Definition 16](#def-ppv)):
>
> $$\Pr(D \mid {+}) \approx 0.88 \tag{24}$$
>
> Even with a highly accurate test (99% sensitive and 99% specific), only about 88% of the people who test [positive](#def-positive-classification) have COVID-19, because the [prevalence](#def-prevalence) (7%) is low enough that [false positives](#def-false-positive) make up a meaningful fraction of all positive tests.

> **NOTE:**
>
> **Example 10 (Predicted probability of COVID-19 after a positive test)** Consider the model that gives every person with a [positive](#def-positive-classification) test ($x= {+}$) the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of having COVID-19 that [Example 9](#exm-ppv) computes. That probability is the [positive predictive value](#def-ppv), which is the [predicted probability](#def-predicted-probability) of the [class](#def-class) “has COVID-19” ($k= 1$):
>
> $${\hat{p}_{1}\mathopen{}\left({+}\right)\mathclose{}} \approx 0.88 \tag{25}$$
>
> The [classification rule](#def-classification-rule) of [Example 1](#exm-classification) [predicts](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) “has COVID-19” for this person, and the predicted probability says how sure that [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) is: about 88%, not 100%.

> **NOTE:**
>
> **Definition 17 (Negative predictive value (NPV))** The **negative predictive value** of a [diagnostic test](#def-diagnostic-test) is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that the person tested does not have the disease ($\neg D$), given that the test is [negative](#def-negative-classification) (${-}$):
>
> $$\mathrm{NPV}\stackrel{\text{def}}{=}{{\Pr\mathopen{}\left(\neg D \mid{-}\right)\mathclose{}}} \tag{26}$$
>
> Source: Wikipedia contributors [\[10\]](#ref-wikipedia_positive_and_negative_predictive_values).

> **NOTE:**
>
> **Example 11 (NPV of a COVID-19 test)** For the COVID-19 test of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity), used in the [population](exploratory-descriptive.llms.md#def-population) of [Example 8](#exm-prevalence), the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of a [negative](#def-negative-classification) test for a person with COVID-19 is, by the [complement rule](https://morrison-lab.github.io/pds/probability-basics.html#cor-p-neg0) and [Theorem 1](#thm-negative-classification-complement):
>
> $$\begin{aligned}
> \Pr({-}\mid D)
> &= \Pr(\neg {+}\mid D)
> && \text{(negative classification is the complement of positive)} \\
> &= 1 - \Pr({+}\mid D)
> && \text{(complement rule, conditional on } D \text{)} \\
> &= 1 - 0.99
> && \text{(substitute the sensitivity)} \\
> &= 0.01
> && \text{(subtract)}
> \end{aligned}
> \tag{27}$$
>
> By [Bayes’ theorem](https://morrison-lab.github.io/pds/probability-basics.html#thm-bayes), with the denominator expanded by the [law of total probability](https://morrison-lab.github.io/pds/probability-basics.html#thm-total-prob) over the partition ${\mathopen{}\left\{D, \neg D\right\}\mathclose{}}$, the negative predictive value ([Definition 17](#def-npv)) is:
>
> $$\begin{aligned}
> \Pr(\neg D \mid {-})
> &= \frac{\Pr({-}\mid \neg D) \cdot\Pr(\neg D)}{\Pr({-})}
> && \text{(Bayes' theorem)} \\
> &= \frac{\Pr({-}\mid \neg D) \cdot\Pr(\neg D)}{\Pr({-}\mid \neg D) \cdot\Pr(\neg D) + \Pr({-}\mid D) \cdot\Pr(D)}
> && \text{(law of total probability)} \\
> &= \frac{0.99 \cdot 0.93}{0.99 \cdot 0.93 + 0.01 \cdot 0.07}
> && \text{(substitute the given values)} \\
> &= \frac{0.9207}{0.9207 + 0.0007}
> && \text{(multiply each term in the numerator and denominator)} \\
> &= \frac{0.9207}{0.9214}
> && \text{(add the denominator's two terms)} \\
> &\approx 0.9992
> && \text{(divide)}
> \end{aligned}
> \tag{28}$$
>
> A negative result from this test is very reliable: only about 8 in 10,000 people who test negative have COVID-19.

## 2.4 PPV in terms of sensitivity, specificity, and prevalence

> **NOTE:**
>
> **Exercise 3 (Probability of a positive test)** Derive an expression for the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\Pr({+})$ that a diagnostic test is [positive](#def-positive-classification) in terms of:
>
> - the test’s [sensitivity](#def-sensitivity);
> - the test’s [specificity](#def-specificity);
> - the [prevalence](#def-prevalence) of the disease.

> **NOTE:**
>
> *Solution 3*. By the [law of total probability](https://morrison-lab.github.io/pds/probability-basics.html#thm-total-prob) over the partition ${\mathopen{}\left\{D, \neg D\right\}\mathclose{}}$, the [complement rule](https://morrison-lab.github.io/pds/probability-basics.html#cor-p-neg0), and [Theorem 1](#thm-negative-classification-complement):
>
> $$\begin{aligned}
> \Pr({+})
> &= \Pr({+}\mid D) \cdot\Pr(D) + \Pr({+}\mid \neg D) \cdot\Pr(\neg D)
> && \text{(law of total probability)} \\
> &= \text{sensitivity} \cdot\Pr(D) + \Pr({+}\mid \neg D) \cdot\Pr(\neg D)
> && \text{(definition of sensitivity)} \\
> &= \text{sensitivity} \cdot\text{prevalence} + \Pr({+}\mid \neg D) \cdot\Pr(\neg D)
> && \text{(definition of prevalence)} \\
> &= \text{sensitivity} \cdot\text{prevalence} + \mathopen{}\left(1 - \Pr(\neg {+}\mid \neg D)\right)\mathclose{} \cdot\Pr(\neg D)
> && \text{(complement rule, conditional on } \neg D \text{)} \\
> &= \text{sensitivity} \cdot\text{prevalence} + \mathopen{}\left(1 - \Pr({-}\mid \neg D)\right)\mathclose{} \cdot\Pr(\neg D)
> && \text{(negative classification is the complement of positive)} \\
> &= \text{sensitivity} \cdot\text{prevalence} + \mathopen{}\left(1 - \text{specificity}\right)\mathclose{} \cdot\Pr(\neg D)
> && \text{(definition of specificity)} \\
> &= \text{sensitivity} \cdot\text{prevalence} + \mathopen{}\left(1 - \text{specificity}\right)\mathclose{} \cdot\mathopen{}\left(1 - \Pr(D)\right)\mathclose{}
> && \text{(complement rule)} \\
> &= \text{sensitivity} \cdot\text{prevalence} + \mathopen{}\left(1 - \text{specificity}\right)\mathclose{} \cdot\mathopen{}\left(1 - \text{prevalence}\right)\mathclose{}
> && \text{(definition of prevalence)}
> \end{aligned}
> \tag{29}$$

> **NOTE:**
>
> **Theorem 2 (Probability of a positive test)** Let $\mathrm{sens}$ be the [sensitivity](#def-sensitivity) of a [diagnostic test](#def-diagnostic-test), $\mathrm{spec}$ its [specificity](#def-specificity), and $\pi$ the [prevalence](#def-prevalence) of the disease. Then the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\Pr({+})$ that the test is [positive](#def-positive-classification) is:
>
> $$\Pr({+}) =
> \mathrm{sens}\cdot\pi
> + {\mathopen{}\left(1 - \mathrm{spec}\right)\mathclose{}} \cdot{\mathopen{}\left(1 - \pi\right)\mathclose{}}
> \tag{30}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 3](#exr-prob-positive), worked in [Solution 3](#sol-prob-positive).

> **NOTE:**
>
> **Exercise 4 (PPV from Bayes’ theorem)** Derive an expression for the [positive predictive value](#def-ppv) of a diagnostic test in terms of:
>
> - its [sensitivity](#def-sensitivity);
> - its [specificity](#def-specificity);
> - the [prevalence](#def-prevalence) of the disease.

> **NOTE:**
>
> *Solution 4*. Abbreviate the [sensitivity](#def-sensitivity) as $\mathrm{sens}$, the [specificity](#def-specificity) as $\mathrm{spec}$, and the [prevalence](#def-prevalence) as $\pi$. By [Bayes’ theorem](https://morrison-lab.github.io/pds/probability-basics.html#thm-bayes), with the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of a [positive](#def-positive-classification) test from [Exercise 3](#exr-prob-positive):
>
> $$\begin{aligned}
> \mathrm{PPV}
> &\stackrel{\text{def}}{=}{{\Pr\mathopen{}\left(D \mid{+}\right)\mathclose{}}}
> && \text{(definition of PPV)} \\
> &= \frac{{{\Pr\mathopen{}\left({+} \mid D\right)\mathclose{}}} \cdot{\Pr\mathopen{}\left(D\right)\mathclose{}}}{{\Pr\mathopen{}\left({+}\right)\mathclose{}}}
> && \text{(Bayes' theorem)} \\
> &= \frac{\mathrm{sens}\cdot{\Pr\mathopen{}\left(D\right)\mathclose{}}}{{\Pr\mathopen{}\left({+}\right)\mathclose{}}}
> && \text{(definition of sensitivity)} \\
> &= \frac{\mathrm{sens}\cdot\pi}{{\Pr\mathopen{}\left({+}\right)\mathclose{}}}
> && \text{(definition of prevalence)} \\
> &= \frac{\mathrm{sens}\cdot\pi}{\mathrm{sens}\cdot\pi+ {\mathopen{}\left(1 - \mathrm{spec}\right)\mathclose{}} \cdot{\mathopen{}\left(1 - \pi\right)\mathclose{}}}
> && \text{(probability of a positive test)}
> \end{aligned}
> \tag{31}$$

> **NOTE:**
>
> **Theorem 3 (PPV from Bayes’ theorem)** Let $\mathrm{sens}$ be the [sensitivity](#def-sensitivity) of a [diagnostic test](#def-diagnostic-test), $\mathrm{spec}$ its [specificity](#def-specificity), and $\pi$ the [prevalence](#def-prevalence) of the disease. If the probability of a positive test is positive, $\mathrm{sens}\cdot\pi+ {\mathopen{}\left(1 - \mathrm{spec}\right)\mathclose{}} \cdot{\mathopen{}\left(1 - \pi\right)\mathclose{}} > 0$, then the [positive predictive value](#def-ppv) of the test is:
>
> $$\mathrm{PPV}=
> \frac{\mathrm{sens}\cdot\pi}
> {\mathrm{sens}\cdot\pi+ {\mathopen{}\left(1 - \mathrm{spec}\right)\mathclose{}} \cdot{\mathopen{}\left(1 - \pi\right)\mathclose{}}}
> \tag{32}$$
>
> Source: Wikipedia contributors [\[1\]](#ref-wikipedia_bayes_theorem).

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 4](#exr-ppv-bayes), worked in [Solution 4](#sol-ppv-bayes), which builds on [Theorem 2](#thm-prob-positive).

> **NOTE:**
>
> **Exercise 5 (PPV in terms of two ratios)** Rewrite the expression for the positive predictive value from [Theorem 3](#thm-ppv-bayes) so that the sensitivity, specificity, and prevalence appear only through the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $\frac{1 - \mathrm{spec}}{\mathrm{sens}}$ of the false positive rate to the sensitivity and the ratio $\frac{1 - \pi}{\pi}$ of non-diseased to diseased people in the population.

> **NOTE:**
>
> *Solution 5*. Write $a \stackrel{\text{def}}{=}\mathrm{sens}\cdot\pi$ and $b \stackrel{\text{def}}{=}{\mathopen{}\left(1 - \mathrm{spec}\right)\mathclose{}} \cdot{\mathopen{}\left(1 - \pi\right)\mathclose{}}$, so that [Theorem 3](#thm-ppv-bayes) reads $\mathrm{PPV}= \frac{a}{a + b}$, with $a > 0$ whenever the sensitivity and prevalence are positive. Then:
>
> $$\begin{aligned}
> \mathrm{PPV}
> &= \frac{a}{a + b}
> && \text{(PPV from Bayes' theorem)} \\
> &= \frac{1}{\mathopen{}\left(\frac{a + b}{a}\right)\mathclose{}}
> && \text{(a fraction equals one over its reciprocal, since } a > 0 \text{)} \\
> &= \frac{1}{\frac{a}{a} + \frac{b}{a}}
> && \text{(distribute the division over the sum in the numerator)} \\
> &= \frac{1}{1 + \frac{b}{a}}
> && \text{(} \tfrac{a}{a} = 1 \text{)} \\
> &= \frac{1}{1 + \frac{{\mathopen{}\left(1 - \mathrm{spec}\right)\mathclose{}} \cdot{\mathopen{}\left(1 - \pi\right)\mathclose{}}}{\mathrm{sens}\cdot\pi}}
> && \text{(substitute the definitions of } a \text{ and } b \text{)} \\
> &= \frac{1}{1 + \frac{1 - \mathrm{spec}}{\mathrm{sens}} \cdot\frac{1 - \pi}{\pi}}
> && \text{(a quotient of products is the product of the quotients)}
> \end{aligned}
> \tag{33}$$

> **NOTE:**
>
> **Theorem 4 (PPV in terms of sensitivity, specificity, and prevalence)** The [positive predictive value](#def-ppv) of a [diagnostic test](#def-diagnostic-test) with positive [sensitivity](#def-sensitivity), used in a population with positive [prevalence](#def-prevalence), depends on its sensitivity, its [specificity](#def-specificity), and the prevalence of the disease only through two ratios:
>
> - the ratio of the false positive rate to the sensitivity;
> - the ratio of non-diseased to diseased people in the population.
>
> Specifically:
>
> $$\mathrm{PPV}=
> \frac{1}{1 + \frac{1 - \mathrm{spec}}{\mathrm{sens}} \cdot\frac{1 - \pi}{\pi}}
> \tag{34}$$

> **NOTE:**
>
> *Proof*. This result is the solution to [Exercise 5](#exr-ppv-ratio-form), worked in [Solution 5](#sol-ppv-ratio-form), which builds on [Theorem 3](#thm-ppv-bayes) and [Theorem 2](#thm-prob-positive).

> **NOTE:**
>
> **Example 12 (PPV of a COVID-19 test, from the two ratios)** For the COVID-19 test of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity), used in the population of [Example 8](#exm-prevalence), [Theorem 4](#thm-ppv-sens-spec-prev) gives:
>
> $$\begin{aligned}
> \mathrm{PPV}
> &= \frac{1}{1 + \frac{1 - 0.99}{0.99} \cdot\frac{1 - 0.07}{0.07}}
> && \text{(PPV in terms of the two ratios, with the given values)} \\
> &= \frac{1}{1 + \frac{0.01}{0.99} \cdot\frac{0.93}{0.07}}
> && \text{(subtract in each numerator)} \\
> &\approx \frac{1}{1 + 0.0101 \cdot\frac{0.93}{0.07}}
> && \text{(divide $0.01 / 0.99$)} \\
> &\approx \frac{1}{1 + 0.0101 \cdot 13.29}
> && \text{(divide $0.93 / 0.07$)} \\
> &\approx \frac{1}{1 + 0.134}
> && \text{(multiply)} \\
> &= \frac{1}{1.134}
> && \text{(add)} \\
> &\approx 0.88
> && \text{(divide)}
> \end{aligned}
> \tag{35}$$
>
> This value matches [Example 9](#exm-ppv).
>
> If the same test were used in a population with prevalence 0.1% instead, and its sensitivity and specificity were still 99% in that population, the ratio of non-diseased to diseased people would be $0.999 / 0.001 = 999$, and the PPV would fall to
>
> $$\begin{aligned}
> \mathrm{PPV}
> &= \frac{1}{1 + \frac{0.01}{0.99} \cdot 999}
> && \text{(PPV in terms of the two ratios, with the new prevalence)} \\
> &\approx \frac{1}{1 + 0.0101 \cdot 999}
> && \text{(divide)} \\
> &\approx \frac{1}{1 + 10.09}
> && \text{(multiply)} \\
> &= \frac{1}{11.09}
> && \text{(add)} \\
> &\approx 0.09
> && \text{(divide)}
> \end{aligned}
> \tag{36}$$
>
> so about 9 in 10 positive results would be [false positives](#def-false-positive).
>
> [Figure 5](#fig-ppv-prevalence) shows the PPV of this test at every prevalence, with the two prevalences above marked.
>
> Show code
>
> ``` downlit
> # false positive rate over sensitivity, at 99% sensitivity and specificity
> test_ratio <- 0.01 / 0.99
>
> log10_prevalences <- seq(-4, 0, length.out = 400)
>
> ppv_curve <-
>   tibble::tibble(log10_prevalence = log10_prevalences) |>
>   dplyr::mutate(
>     prevalence = 10^log10_prevalence,
>     odds_against = (1 - prevalence) / prevalence,
>     ppv = 1 / (1 + test_ratio * odds_against)
>   ) |>
>   dplyr::select(
>     `prevalence of the disease` = prevalence,
>     `positive predictive value` = ppv
>   )
>
> ppv_marks <-
>   dplyr::tribble(
>     ~prevalence,
>     0.07,
>     0.001
>   ) |>
>   dplyr::mutate(
>     odds_against = (1 - prevalence) / prevalence,
>     ppv = 1 / (1 + test_ratio * odds_against)
>   ) |>
>   dplyr::select(
>     `prevalence of the disease` = prevalence,
>     `positive predictive value` = ppv
>   )
>
> ppv_plot <-
>   ppv_curve |>
>   ggplot2::ggplot() +
>   ggplot2::aes(
>     x = `prevalence of the disease`,
>     y = `positive predictive value`
>   ) +
>   ggplot2::geom_line() +
>   ggplot2::geom_point(data = ppv_marks, size = 3) +
>   ggplot2::scale_x_log10()
>
> ppv_plot
> ```
>
> > **NOTE:**
> >
> > [![An S-shaped curve on a logarithmic prevalence axis from 0.0001 to 1. The PPV is near 0 at prevalence 0.0001, about 0.09 at the marked prevalence 0.001, about 0.88 at the marked prevalence 0.07, and approaches 1 as the prevalence approaches 1. ](classification_files/figure-html/fig-ppv-prevalence-1.png)](classification_files/figure-html/fig-ppv-prevalence-1.png "Figure 5: PPV of a test with 99% sensitivity and 99% specificity, against the prevalence of the disease, on a log scale, with the prevalences 7% and 0.1% marked")
> >
> > Figure 5: PPV of a test with 99% sensitivity and 99% specificity, against the prevalence of the disease, on a log scale, with the prevalences 7% and 0.1% marked

> **NOTE:**
>
> *Remark 3* (The PPV depends on the population, not only on the test). The sensitivity and specificity describe the test’s performance in a specified setting, and may differ across settings (for example, with the case mix of the people tested or the threshold used to assign a [positive classification](#def-positive-classification)), but the ratio $\frac{1 - \pi}{\pi}$ in [Theorem 4](#thm-ppv-sens-spec-prev) describes the population being tested. When the disease is rare, that ratio is large, so even a small false positive rate can make the PPV low, as [Example 12](#exm-ppv-sens-spec-prev) shows.

## 2.5 Number needed to evaluate

> **NOTE:**
>
> **Exercise 6 (Positive tests per person with the disease)** In [Figure 2](#fig-false-positive), $693 + 93 = 786$ people [test](#def-diagnostic-test) [positive](#def-positive-classification) for COVID-19, and 693 of them have it. A clinic examines everyone who tests positive.
>
> Compute how many people the clinic examines for each person it finds to have COVID-19.

> **NOTE:**
>
> *Solution 6*. Divide the number of people examined by the number of them who have COVID-19:
>
> $$\begin{aligned}
> \frac{693 + 93}{693}
> &= \frac{786}{693}
> && \text{(add)} \\
> &\approx 1.13
> && \text{(divide)}
> \end{aligned}
> \tag{37}$$
>
> The clinic examines about 113 people for every 100 it finds to have COVID-19.

> **NOTE:**
>
> **Definition 18 (Number needed to evaluate, NNE, workup to detection ratio)**
>
> The **number needed to evaluate** (**NNE**, also called the **workup to detection ratio**) of a [diagnostic test](#def-diagnostic-test) with a nonzero [positive predictive value](#def-ppv) is the [reciprocal](https://morrison-lab.github.io/mcs/chapters/sets.html#def-reciprocal) of that positive predictive value:
>
> $$\mathrm{NNE}\stackrel{\text{def}}{=}\frac{1}{\mathrm{PPV}} \tag{38}$$
>
> Source: Romero-Brufau et al. [\[11\]](#ref-romerobrufau2015cstatistic).

> **NOTE:**
>
> **Example 13 (NNE of a COVID-19 test in two populations)** [Example 12](#exm-ppv-sens-spec-prev) uses one COVID-19 [test](#def-diagnostic-test) in two [populations](exploratory-descriptive.llms.md#def-population). Where the [prevalence](#def-prevalence) is 7%, its [positive predictive value](#def-ppv) is about $1 / 1.134$, so its [number needed to evaluate](#def-number-needed-to-evaluate) is:
>
> $$\begin{aligned}
> \mathrm{NNE}
> &= \frac{1}{\mathrm{PPV}}
> && \text{(definition of NNE)} \\
> &\approx \frac{1}{\mathopen{}\left(1 / 1.134\right)\mathclose{}}
> && \text{(substitute the PPV)} \\
> &= 1.134
> && \text{(reciprocal of a reciprocal)}
> \end{aligned}
> \tag{39}$$
>
> Where the prevalence is 0.1%, the positive predictive value is about $1 / 11.09$, and the same steps give:
>
> $$\mathrm{NNE}\approx 11.09 \tag{40}$$
>
> [Figure 6](#fig-number-needed-to-evaluate) draws 100 people who test positive in each population. The [NNE](#def-number-needed-to-evaluate) is about the number of tiles in a panel for each dark tile.
>
> Code: draw 100 people who test positive in each population
>
> ``` downlit
> populations <- tibble::tribble(
>   ~population,       ~prevalence,
>   "Prevalence 7%",   0.07,
>   "Prevalence 0.1%", 0.001
> ) |>
>   dplyr::mutate(
>     false_per_true = 0.01 / 0.99 * (1 - prevalence) / prevalence,
>     cases = 100 / (1 + false_per_true)
>   )
>
> positive_people <- populations |>
>   tidyr::expand_grid(row = 1:10, column = 1:10) |>
>   dplyr::mutate(
>     population = forcats::fct_inorder(population),
>     person = 10 * (row - 1) + column,
>     status = dplyr::if_else(person <= cases, "Has COVID-19", "No COVID-19")
>   ) |>
>   labelled::set_variable_labels(status = "Person who tests positive")
>
> status_colors <- c("Has COVID-19" = "#08519c", "No COVID-19" = "#fdd0a2")
>
> positive_people |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = column, y = -row, fill = status) +
>   ggplot2::geom_tile(color = "white", linewidth = 1) +
>   ggplot2::facet_wrap("population") +
>   ggplot2::scale_fill_manual(values = status_colors) +
>   ggplot2::coord_equal() +
>   ggplot2::theme_void(base_size = 14) +
>   ggplot2::theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![Two grids of 100 tiles, one tile for each person who tests positive. With a prevalence of 7%, 88 tiles are dark, for people with COVID-19, and 12 are light. With a prevalence of 0.1%, only 9 tiles are dark and 91 are light.](classification_files/figure-html/fig-number-needed-to-evaluate-1.png)](classification_files/figure-html/fig-number-needed-to-evaluate-1.png "Figure 6: Of 100 people who test positive for COVID-19, about 88 have it where the prevalence is 7%, and about 9 have it where the prevalence is 0.1%. Each tile is one person who tests positive. The test has a sensitivity and a specificity of 99% in both populations.")
> >
> > Figure 6: Of 100 people who test positive for COVID-19, about 88 have it where the prevalence is 7%, and about 9 have it where the prevalence is 0.1%. Each tile is one person who tests positive. The test has a sensitivity and a specificity of 99% in both populations.

> **NOTE:**
>
> **Exercise 7 (Expected true positives among people who test positive)** A hospital examines $n$ people, drawn [at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from those in a [population](exploratory-descriptive.llms.md#def-population) who [test](#def-diagnostic-test) [positive](#def-positive-classification). The [diagnostic test](#def-diagnostic-test) has a nonzero [positive predictive value](#def-ppv) in that population.
>
> Derive the [expected](https://morrison-lab.github.io/pds/expectation.html#def-expectation) number of [true positives](#def-true-positive) among them, in terms of the [number needed to evaluate](#def-number-needed-to-evaluate).

> **NOTE:**
>
> *Solution 7*. Let $D_i$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that person $i$ has the disease, and $\mathbb{1}_{D_i}$ its [indicator](https://morrison-lab.github.io/mds/indicator-functions.html#def-indicator-function): 1 if the person has the disease, and 0 if not. Each person is drawn [at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from those who [test](#def-diagnostic-test) [positive](#def-positive-classification), so $\mathbb{1}_{D_i}$ is 1 with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\mathrm{PPV}$, and the number of [true positives](#def-true-positive) is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the $n$ indicators. [Expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is [linear over finite sums](https://morrison-lab.github.io/pds/expectation.html#lem-linearity-finite-sum), and the [mean of an indicator](https://morrison-lab.github.io/pds/expectation.html#thm-bernoulli-mean) is its probability of being 1, so:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\sum_{i=1}^n\mathbb{1}_{D_i}\right]\mathclose{}}
> &= \sum_{i=1}^n{\mathbb{E}\mathopen{}\left[\mathbb{1}_{D_i}\right]\mathclose{}}
> && \text{(linearity of expectation)} \\
> &= \sum_{i=1}^n\mathrm{PPV}
> && \text{(mean of an indicator)} \\
> &= n\cdot\mathrm{PPV}
> && \text{(add } n\text{ equal terms)} \\
> &= \frac{n}{\mathrm{NNE}}
> && \text{(definition of NNE)}
> \end{aligned}
> \tag{41}$$
>
> The [expected](https://morrison-lab.github.io/pds/expectation.html#def-expectation) number of true positives is the number of people examined, divided by the [NNE](#def-number-needed-to-evaluate).

> **NOTE:**
>
> **Theorem 5 (The expected number of true positives is the number of positive tests divided by the NNE)** Draw $n$ people [at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from those in a [population](exploratory-descriptive.llms.md#def-population) who [test](#def-diagnostic-test) [positive](#def-positive-classification) on a [diagnostic test](#def-diagnostic-test) with a nonzero [positive predictive value](#def-ppv) there. Let $D_i$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that person $i$ has the disease, and $\mathbb{1}_{D_i}$ its [indicator](https://morrison-lab.github.io/mds/indicator-functions.html#def-indicator-function). The [expected](https://morrison-lab.github.io/pds/expectation.html#def-expectation) number of [true positives](#def-true-positive) among them is $n$ divided by the [number needed to evaluate](#def-number-needed-to-evaluate):
>
> $${\mathbb{E}\mathopen{}\left[\sum_{i=1}^n\mathbb{1}_{D_i}\right]\mathclose{}} = \frac{n}{\mathrm{NNE}}
> \tag{42}$$

> **NOTE:**
>
> *Proof*. Each person is drawn [at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from those who [test](#def-diagnostic-test) positive, so each $\mathbb{1}_{D_i}$ has a [Bernoulli distribution](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) that takes the value 1 with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) equal to the [positive predictive value](#def-ppv). [Expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is [linear over finite sums](https://morrison-lab.github.io/pds/expectation.html#lem-linearity-finite-sum), and the [mean of a Bernoulli variable](https://morrison-lab.github.io/pds/expectation.html#thm-bernoulli-mean) is its probability of being 1, so:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\sum_{i=1}^n\mathbb{1}_{D_i}\right]\mathclose{}}
> &= \sum_{i=1}^n{\mathbb{E}\mathopen{}\left[\mathbb{1}_{D_i}\right]\mathclose{}}
> && \text{(linearity of expectation)} \\
> &= \sum_{i=1}^n\mathrm{PPV}
> && \text{(Bernoulli mean)} \\
> &= n\cdot\mathrm{PPV}
> && \text{(add } n\text{ equal terms)} \\
> &= n\cdot\frac{1}{\mathrm{NNE}}
> && \text{(definition of NNE)} \\
> &= \frac{n}{\mathrm{NNE}}
> && \text{(multiply)}
> \end{aligned}
> \tag{43}$$

> **NOTE:**
>
> **Example 14 (Expected true positives among 100 positive COVID-19 tests)** For the COVID-19 [test](#def-diagnostic-test) of [Example 13](#exm-number-needed-to-evaluate), [Theorem 5](#thm-nne-expected-true-positives) gives the [expected](https://morrison-lab.github.io/pds/expectation.html#def-expectation) number of [true positives](#def-true-positive) among $n= 100$ people who test [positive](#def-positive-classification).
>
> Where the [prevalence](#def-prevalence) is 7%, the [NNE](#def-number-needed-to-evaluate) is about 1.134:
>
> $${\mathbb{E}\mathopen{}\left[\sum_{i=1}^n\mathbb{1}_{D_i}\right]\mathclose{}} \approx \frac{100}{1.134} \approx 88 \tag{44}$$
>
> Where the prevalence is 0.1%, the NNE is about 11.09:
>
> $${\mathbb{E}\mathopen{}\left[\sum_{i=1}^n\mathbb{1}_{D_i}\right]\mathclose{}} \approx \frac{100}{11.09} \approx 9 \tag{45}$$
>
> [Figure 6](#fig-number-needed-to-evaluate) shows the same counts, as 88 and 9 dark tiles.

> **NOTE:**
>
> **Exercise 8 (NNE in terms of two ratios)** Suppose a [diagnostic test](#def-diagnostic-test) has nonzero [sensitivity](#def-sensitivity) and the disease has nonzero [prevalence](#def-prevalence).
>
> Derive an [expression](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-expression) for the [number needed to evaluate](#def-number-needed-to-evaluate) of the [test](#def-diagnostic-test) from the expression for its [positive predictive value](#def-ppv) in [Theorem 4](#thm-ppv-sens-spec-prev).

> **NOTE:**
>
> *Solution 8*. $$\begin{aligned}
> \mathrm{NNE}
> &= \frac{1}{\mathrm{PPV}}
> && \text{(definition of NNE)} \\
> &= \frac{1}{\mathopen{}\left(\frac{1}{1 + \frac{1 - \mathrm{spec}}{\mathrm{sens}} \cdot\frac{1 - \pi}{\pi}}\right)\mathclose{}}
> && \text{(PPV in terms of the two ratios)} \\
> &= 1 + \frac{1 - \mathrm{spec}}{\mathrm{sens}} \cdot\frac{1 - \pi}{\pi}
> && \text{(reciprocal of a reciprocal)}
> \end{aligned}
> \tag{46}$$

> **NOTE:**
>
> **Theorem 6 (The NNE is one plus the product of two ratios)** Take a [diagnostic test](#def-diagnostic-test) with [specificity](#def-specificity) $\mathrm{spec}$ and nonzero [sensitivity](#def-sensitivity) $\mathrm{sens}$, for a disease with nonzero [prevalence](#def-prevalence) $\pi$. The [number needed to evaluate](#def-number-needed-to-evaluate) is one plus the product of two [ratios](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio):
>
> - one minus the specificity, divided by the sensitivity;
> - one minus the prevalence, divided by the prevalence.
>
> $$\mathrm{NNE}=
> 1 + \frac{1 - \mathrm{spec}}{\mathrm{sens}} \cdot\frac{1 - \pi}{\pi}
> \tag{47}$$

> **NOTE:**
>
> *Proof*. By [Theorem 4](#thm-ppv-sens-spec-prev), the [positive predictive value](#def-ppv) is one over a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) that is at least 1, so it is nonzero, and the [NNE](#def-number-needed-to-evaluate) is defined. Then:
>
> $$\begin{aligned}
> \mathrm{NNE}
> &= \frac{1}{\mathrm{PPV}}
> && \text{(definition of NNE)} \\
> &= \frac{1}{\mathopen{}\left(\frac{1}{1 + \frac{1 - \mathrm{spec}}{\mathrm{sens}} \cdot\frac{1 - \pi}{\pi}}\right)\mathclose{}}
> && \text{(PPV in terms of the two ratios)} \\
> &= 1 + \frac{1 - \mathrm{spec}}{\mathrm{sens}} \cdot\frac{1 - \pi}{\pi}
> && \text{(reciprocal of a reciprocal)}
> \end{aligned}
> \tag{48}$$

> **NOTE:**
>
> **Example 15 (NNE of a COVID-19 test as the prevalence falls)** Suppose the [prevalence](#def-prevalence) of COVID-19 is 1%, and the [test](#def-diagnostic-test) of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity) keeps its 99% [sensitivity](#def-sensitivity) and 99% [specificity](#def-specificity). [Theorem 6](#thm-nne-ratio-form) gives the test’s [number needed to evaluate](#def-number-needed-to-evaluate):
>
> $$\begin{aligned}
> \mathrm{NNE}
> &= 1 + \frac{1 - 0.99}{0.99} \cdot\frac{1 - 0.01}{0.01}
> && \text{(substitute the given values)} \\
> &= 1 + \frac{0.01}{0.99} \cdot\frac{0.99}{0.01}
> && \text{(subtract in each numerator)} \\
> &= 1 + 1
> && \text{(multiply reciprocals)} \\
> &= 2
> && \text{(add)}
> \end{aligned}
> \tag{49}$$
>
> Half of the people who test [positive](#def-positive-classification) have COVID-19. [Figure 7](#fig-nne-prevalence) shows the [NNE](#def-number-needed-to-evaluate) at other prevalences, and for two more tests, with specificities of 95% and 90%.
>
> Code: plot the NNE against the prevalence
>
> ``` downlit
> three_tests <- tibble::tribble(
>   ~specificity, ~specificity_label,
>   0.90,         "90%",
>   0.95,         "95%",
>   0.99,         "99%"
> )
>
> # Evenly spaced on the logarithmic axis, from 0.1% to about 50%.
> log10_prevalences <- seq(-3, -0.3, by = 0.01)
>
> nne_curves <- three_tests |>
>   tidyr::expand_grid(prevalence = 10^log10_prevalences) |>
>   dplyr::mutate(
>     error_ratio = (1 - specificity) / 0.99,
>     false_per_true = error_ratio * (1 - prevalence) / prevalence,
>     nne = 1 + false_per_true
>   ) |>
>   labelled::set_variable_labels(
>     prevalence = "Prevalence",
>     nne = "Number needed to evaluate",
>     specificity_label = "Specificity"
>   )
>
> worked_test <- tibble::tibble(
>   prevalence = 0.01,
>   nne = 2,
>   specificity_label = "99%"
> )
>
> test_colors <- c("90%" = "#D55E00", "95%" = "#009E73", "99%" = "#0072B2")
> percent_labels <- scales::label_percent(drop0trailing = TRUE)
>
> nne_curves |>
>   ggplot2::ggplot() +
>   ggplot2::aes(
>     x = prevalence,
>     y = nne,
>     color = specificity_label,
>     linetype = specificity_label
>   ) +
>   ggplot2::geom_line(linewidth = 1) +
>   ggplot2::geom_point(data = worked_test, size = 3, show.legend = FALSE) +
>   ggplot2::scale_x_log10(labels = percent_labels) +
>   ggplot2::scale_y_log10() +
>   ggplot2::scale_color_manual(values = test_colors) +
>   ggplot2::theme_bw(base_size = 14) +
>   ggplot2::theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![Three falling curves of the number needed to evaluate against prevalence, from 0.1% to 50%. At a prevalence of 0.1% the curves start near 11, 51 and 102, for specificities of 99%, 95% and 90%. All three approach 1 as the prevalence rises. A point marks 2 on the lowest curve, at 1%.](classification_files/figure-html/fig-nne-prevalence-1.png)](classification_files/figure-html/fig-nne-prevalence-1.png "Figure 7: The number needed to evaluate of three tests, each with a sensitivity of 99%, against the prevalence of the disease. Both axes have logarithmic scales. The point marks a prevalence of 1% and a specificity of 99%, where the number needed to evaluate is 2.")
> >
> > Figure 7: The number needed to evaluate of three tests, each with a sensitivity of 99%, against the prevalence of the disease. Both axes have logarithmic scales. The point marks a prevalence of 1% and a specificity of 99%, where the number needed to evaluate is 2.

# 3 Agreement between two classifiers

So far, we have compared a test with the true disease status. The same tools apply whenever we compare two classifiers that label the same observations: for example, a new diagnostic test against a reference test, or an automated grader (an “agent”) against a human grader. We call the classifier being evaluated the **agent** and the one we compare it with the **reference**.

> **NOTE:**
>
> **Definition 19 (Agreement table)** For $n$ observations that an agent and a reference each classify as [positive](#def-positive-classification) or [negative](#def-negative-classification), the **agreement table** counts the four combinations:
>
> |                    | Reference positive | Reference negative |   Total |
> |--------------------|-------------------:|-------------------:|--------:|
> | **Agent positive** |                $a$ |                $b$ | $a + b$ |
> | **Agent negative** |                $c$ |                $d$ | $c + d$ |
> | **Total**          |            $a + c$ |            $b + d$ |     $n$ |
>
> The cells $a$ and $d$ count agreements, the cells $b$ and $c$ count disagreements, and the four cells together count every observation:
>
> $$n \stackrel{\text{def}}{=}a + b + c + d \tag{50}$$
>
> Source: Wikipedia contributors [\[12\]](#ref-wikipedia_confusion_matrix).

> **NOTE:**
>
> **Example 16 (Agreement table for a COVID-19 test)** Apply the COVID-19 test of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity) to $n = 10{,}000$ people from the population of [Example 8](#exm-prevalence), with the true disease status as the reference. With 7% prevalence, $0.07 \times 10{,}000 = 700$ people have COVID-19 and $10{,}000 - 700 = 9{,}300$ do not. With 99% sensitivity, the test is positive for $0.99 \times 700 = 693$ of the 700; with 99% specificity, it is negative for $0.99 \times 9{,}300 = 9{,}207$ of the 9,300. So the test is positive for $9{,}300 - 9{,}207 = 93$ people without COVID-19 and negative for $700 - 693 = 7$ people with it. The agreement table ([Definition 19](#def-agreement-table)) is:
>
> |                   |  COVID-19 |   No COVID-19 |      Total |
> |-------------------|----------:|--------------:|-----------:|
> | **Test positive** | $a = 693$ |      $b = 93$ |      $786$ |
> | **Test negative** |   $c = 7$ | $d = 9{,}207$ |  $9{,}214$ |
> | **Total**         |     $700$ |     $9{,}300$ | $10{,}000$ |
>
> Show code
>
> ``` downlit
> agree_covid <- c(a = 693, b = 93, c = 7, d = 9207)
> agree_covid
> #>    a    b    c    d 
> #>  693   93    7 9207
> ```

## 3.1 Agreement proportions

> **NOTE:**
>
> **Definition 20 (Overall agreement)** Let:
>
> - $A$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the agent makes a [positive classification](#def-positive-classification) for an observation drawn from a [population](exploratory-descriptive.llms.md#def-population), with [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) $\neg A$.
> - $R$ be the event that the reference makes a positive classification for the same observation, with complement $\neg R$.
>
> The **overall agreement** of the agent and the reference on that population is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that they assign the same class to the observation:
>
> $$p_o \stackrel{\text{def}}{=}{\Pr\mathopen{}\left(A \cap R\right)\mathclose{}} + {\Pr\mathopen{}\left(\neg A \cap \neg R\right)\mathclose{}} \tag{51}$$
>
> Source: Cohen [\[13\]](#ref-cohen1960coefficient).

> **NOTE:**
>
> **Example 17 (Overall agreement for the COVID-19 test)** Apply the COVID-19 test of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity) to the [population](exploratory-descriptive.llms.md#def-population) of [Example 8](#exm-prevalence), with the test as the agent ($A = {+}$) and the disease status as the reference ($R = D$). By the [multiplication rule for conditional probability](https://morrison-lab.github.io/pds/probability-basics.html#thm-law-conditional-prob), with [sensitivity](#def-sensitivity) ${\Pr\mathopen{}\left({+}\mid D\right)\mathclose{}} = 0.99$, [specificity](#def-specificity) ${\Pr\mathopen{}\left({-}\mid \neg D\right)\mathclose{}} = 0.99$, [prevalence](#def-prevalence) ${\Pr\mathopen{}\left(D\right)\mathclose{}} = 0.07$, and ${\Pr\mathopen{}\left(\neg D\right)\mathclose{}} = 0.93$ ([Example 8](#exm-prevalence)), the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that a person has COVID-19 and tests [positive](#def-positive-classification) is:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}}
> &= {\Pr\mathopen{}\left({+}\mid D\right)\mathclose{}} \cdot{\Pr\mathopen{}\left(D\right)\mathclose{}}
> && \text{(multiplication rule for conditional probability)} \\
> &= 0.99 \cdot 0.07
> && \text{(substitute the sensitivity and prevalence)} \\
> &= 0.0693
> && \text{(multiply)}
> \end{aligned}
> \tag{52}$$
>
> and the probability that a person does not have COVID-19 and tests [negative](#def-negative-classification) is:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left({-}\cap \neg D\right)\mathclose{}}
> &= {\Pr\mathopen{}\left({-}\mid \neg D\right)\mathclose{}} \cdot{\Pr\mathopen{}\left(\neg D\right)\mathclose{}}
> && \text{(multiplication rule for conditional probability)} \\
> &= 0.99 \cdot 0.93
> && \text{(substitute the specificity and } {\Pr\mathopen{}\left(\neg D\right)\mathclose{}} \text{)} \\
> &= 0.9207
> && \text{(multiply)}
> \end{aligned}
> \tag{53}$$
>
> Then the [overall agreement](#def-overall-agreement) is:
>
> $$\begin{aligned}
> p_o
> &= {\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}} + {\Pr\mathopen{}\left({-}\cap \neg D\right)\mathclose{}}
> && \text{(definition of } p_o \text{)} \\
> &= 0.0693 + 0.9207
> && \text{(substitute the two joint probabilities)} \\
> &= 0.99
> && \text{(add)}
> \end{aligned}
> \tag{54}$$

> **NOTE:**
>
> **Definition 21 (Estimated overall agreement)** The **estimated overall agreement** of an [agreement table](#def-agreement-table) is the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) of observations on which the agent and the reference assign the same [class](#def-class), which [estimates](estimation.llms.md#def-estimate) the [overall agreement](#def-overall-agreement) $p_o$:
>
> $$\widehat{p}_o \stackrel{\text{def}}{=}\frac{a + d}{n} \tag{55}$$
>
> Source: Cohen [\[13\]](#ref-cohen1960coefficient).

> **NOTE:**
>
> **Example 18 (Estimated overall agreement for the COVID-19 test)** For the [agreement table](#def-agreement-table) of [Example 16](#exm-agreement-table-covid), the [estimated overall agreement](#def-estimated-overall-agreement) is:
>
> $$\begin{aligned}
> \widehat{p}_o
> &= \frac{693 + 9{,}207}{10{,}000}
> && \text{(definition of } \widehat{p}_o \text{, with the table's counts)} \\
> &= \frac{9{,}900}{10{,}000}
> && \text{(add)} \\
> &= 0.99
> && \text{(divide)}
> \end{aligned}
> \tag{56}$$
>
> This [estimate](estimation.llms.md#def-estimate) equals the [overall agreement](#def-overall-agreement) $p_o = 0.99$ of [Example 17](#exm-overall-agreement), because the table’s cell [sample proportions](exploratory-descriptive.llms.md#def-sample-proportion) $a / n = 0.0693$ and $d / n = 0.9207$ equal the joint [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}}$ and ${\Pr\mathopen{}\left({-}\cap \neg D\right)\mathclose{}}$.

> **NOTE:**
>
> **Definition 22 (Positive agreement)**
>
> Let:
>
> - $A$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the agent makes a [positive classification](#def-positive-classification) for an [observation](exploratory-descriptive.llms.md#def-observation) drawn from a [population](exploratory-descriptive.llms.md#def-population), with [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) $\neg A$.
> - $R$ be the event that the reference makes a positive classification for the same observation, with complement $\neg R$.
>
> Suppose ${\Pr\mathopen{}\left(A\right)\mathclose{}} + {\Pr\mathopen{}\left(R\right)\mathclose{}} > 0$. The **positive agreement** (also called the *average positive agreement*) of the agent and the reference on that population is twice the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\Pr\mathopen{}\left(A \cap R\right)\mathclose{}}$ that both of them make a [positive classification](#def-positive-classification), divided by the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the probabilities ${\Pr\mathopen{}\left(A\right)\mathclose{}}$ and ${\Pr\mathopen{}\left(R\right)\mathclose{}}$ that each of them makes one:
>
> $$p_{\text{pos}} \stackrel{\text{def}}{=}\frac{2 {\Pr\mathopen{}\left(A \cap R\right)\mathclose{}}}{{\Pr\mathopen{}\left(A\right)\mathclose{}} + {\Pr\mathopen{}\left(R\right)\mathclose{}}} \tag{57}$$
>
> Source: Cicchetti and Feinstein [\[14\]](#ref-cicchetti1990high).

> **NOTE:**
>
> **Example 19 (Positive agreement for the COVID-19 test)**
>
> Apply the COVID-19 [test](#def-diagnostic-test) of [Example 17](#exm-overall-agreement) to the [population](exploratory-descriptive.llms.md#def-population) there, with the test as the agent ($A = {+}$) and the disease status as the reference ($R = D$). By [Example 17](#exm-overall-agreement), ${\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}} = 0.0693$. By [Example 11](#exm-npv), ${\Pr\mathopen{}\left({-}\right)\mathclose{}} = 0.9214$. [A negative classification is the complement of a positive one](#thm-negative-classification-complement). The [complement rule](https://morrison-lab.github.io/pds/probability-basics.html#cor-p-neg0) then gives ${\Pr\mathopen{}\left({+}\right)\mathclose{}} = 1 - 0.9214$. The difference is $0.0786$. By [Example 8](#exm-prevalence), ${\Pr\mathopen{}\left(D\right)\mathclose{}} = 0.07$. Then the [positive agreement](#def-positive-agreement) is:
>
> $$\begin{aligned}
> p_{\text{pos}}
> &= \frac{2 {\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}}}{{\Pr\mathopen{}\left({+}\right)\mathclose{}} + {\Pr\mathopen{}\left(D\right)\mathclose{}}}
> && \text{(definition of } p_{\text{pos}} \text{)} \\
> &= \frac{2 \cdot 0.0693}{{\Pr\mathopen{}\left({+}\right)\mathclose{}} + {\Pr\mathopen{}\left(D\right)\mathclose{}}}
> && \text{(probability of both calls)} \\
> &= \frac{2 \cdot 0.0693}{0.0786 + 0.07}
> && \text{(probabilities of each call)} \\
> &= \frac{0.1386}{0.0786 + 0.07}
> && \text{(multiply)} \\
> &= \frac{0.1386}{0.1486}
> && \text{(add)} \\
> &\approx 0.933
> && \text{(divide)}
> \end{aligned}
> \tag{58}$$

> **NOTE:**
>
> **Definition 23 (Estimated positive agreement)**
>
> The **estimated positive agreement** of an [agreement table](#def-agreement-table) with $2a + b + c > 0$ is the number of [positive classifications](#def-positive-classification) the agent and the reference share, counted once for each classifier, as a [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) of all their positive classifications. It [estimates](estimation.llms.md#def-estimate) the [positive agreement](#def-positive-agreement) $p_{\text{pos}}$:
>
> $$\widehat{p}_{\text{pos}} \stackrel{\text{def}}{=}\frac{2a}{2a + b + c} \tag{59}$$
>
> Source: Cicchetti and Feinstein [\[14\]](#ref-cicchetti1990high).

> **NOTE:**
>
> **Example 20 (Estimated positive agreement for the COVID-19 test)**
>
> For the agreement table of [Example 16](#exm-agreement-table-covid), the [estimated positive agreement](#def-estimated-positive-agreement) is:
>
> $$\begin{aligned}
> \widehat{p}_{\text{pos}}
> &= \frac{2 \times 693}{2 \times 693 + 93 + 7}
> && \text{(definition of } \widehat{p}_{\text{pos}} \text{, with the table's counts)} \\
> &= \frac{1{,}386}{1{,}386 + 93 + 7}
> && \text{(multiply)} \\
> &= \frac{1{,}386}{1{,}486}
> && \text{(add)} \\
> &\approx 0.933
> && \text{(divide)}
> \end{aligned}
> \tag{60}$$
>
> The estimated positive agreement is less than the [estimated overall agreement](#def-estimated-overall-agreement) ([Example 18](#exm-estimated-overall-agreement)), because the 93 [false positives](#def-false-positive) are large relative to the 693 [true positives](#def-true-positive).

> **NOTE:**
>
> **Definition 24 (Negative agreement)**
>
> Let:
>
> - $A$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the agent makes a [positive classification](#def-positive-classification) for an [observation](exploratory-descriptive.llms.md#def-observation) drawn from a [population](exploratory-descriptive.llms.md#def-population), with [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) $\neg A$.
> - $R$ be the event that the reference makes a positive classification for the same observation, with complement $\neg R$.
>
> Suppose ${\Pr\mathopen{}\left(\neg A\right)\mathclose{}} + {\Pr\mathopen{}\left(\neg R\right)\mathclose{}} > 0$. The **negative agreement** (also called the *average negative agreement*) of the agent and the reference on that population is twice the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\Pr\mathopen{}\left(\neg A \cap \neg R\right)\mathclose{}}$ that both of them make a [negative classification](#def-negative-classification), divided by the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the probabilities ${\Pr\mathopen{}\left(\neg A\right)\mathclose{}}$ and ${\Pr\mathopen{}\left(\neg R\right)\mathclose{}}$ that each of them makes one:
>
> $$p_{\text{neg}} \stackrel{\text{def}}{=}\frac{2 {\Pr\mathopen{}\left(\neg A \cap \neg R\right)\mathclose{}}}{{\Pr\mathopen{}\left(\neg A\right)\mathclose{}} + {\Pr\mathopen{}\left(\neg R\right)\mathclose{}}} \tag{61}$$
>
> Source: Cicchetti and Feinstein [\[14\]](#ref-cicchetti1990high).

> **NOTE:**
>
> **Example 21 (Negative agreement for the COVID-19 test)**
>
> Apply the COVID-19 [test](#def-diagnostic-test) of [Example 17](#exm-overall-agreement) to the [population](exploratory-descriptive.llms.md#def-population) there, with the test as the agent ($A = {+}$) and the disease status as the reference ($R = D$). By [Example 17](#exm-overall-agreement), ${\Pr\mathopen{}\left({-}\cap \neg D\right)\mathclose{}} = 0.9207$. By [Example 11](#exm-npv), ${\Pr\mathopen{}\left({-}\right)\mathclose{}} = 0.9214$. By [Example 8](#exm-prevalence), ${\Pr\mathopen{}\left(\neg D\right)\mathclose{}} = 0.93$. Then the [negative agreement](#def-negative-agreement) is:
>
> $$\begin{aligned}
> p_{\text{neg}}
> &= \frac{2 {\Pr\mathopen{}\left({-}\cap \neg D\right)\mathclose{}}}{{\Pr\mathopen{}\left({-}\right)\mathclose{}} + {\Pr\mathopen{}\left(\neg D\right)\mathclose{}}}
> && \text{(definition of } p_{\text{neg}} \text{)} \\
> &= \frac{2 \cdot 0.9207}{{\Pr\mathopen{}\left({-}\right)\mathclose{}} + {\Pr\mathopen{}\left(\neg D\right)\mathclose{}}}
> && \text{(probability of both calls)} \\
> &= \frac{2 \cdot 0.9207}{0.9214 + 0.93}
> && \text{(probabilities of each call)} \\
> &= \frac{1.8414}{0.9214 + 0.93}
> && \text{(multiply)} \\
> &= \frac{1.8414}{1.8514}
> && \text{(add)} \\
> &\approx 0.995
> && \text{(divide)}
> \end{aligned}
> \tag{62}$$

> **NOTE:**
>
> **Definition 25 (Estimated negative agreement)**
>
> The **estimated negative agreement** of an [agreement table](#def-agreement-table) with $2d + b + c > 0$ is the number of [negative classifications](#def-negative-classification) the agent and the reference share, counted once for each classifier, as a [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) of all their negative classifications. It [estimates](estimation.llms.md#def-estimate) the [negative agreement](#def-negative-agreement) $p_{\text{neg}}$:
>
> $$\widehat{p}_{\text{neg}} \stackrel{\text{def}}{=}\frac{2d}{2d + b + c} \tag{63}$$
>
> Source: Cicchetti and Feinstein [\[14\]](#ref-cicchetti1990high).

> **NOTE:**
>
> **Example 22 (Estimated negative agreement for the COVID-19 test)**
>
> For the agreement table of [Example 16](#exm-agreement-table-covid), the [estimated negative agreement](#def-estimated-negative-agreement) is:
>
> $$\begin{aligned}
> \widehat{p}_{\text{neg}}
> &= \frac{2 \times 9{,}207}{2 \times 9{,}207 + 93 + 7}
> && \text{(definition of } \widehat{p}_{\text{neg}} \text{, with the table's counts)} \\
> &= \frac{18{,}414}{18{,}414 + 93 + 7}
> && \text{(multiply)} \\
> &= \frac{18{,}414}{18{,}514}
> && \text{(add)} \\
> &\approx 0.995
> && \text{(divide)}
> \end{aligned}
> \tag{64}$$
>
> The estimated negative agreement is even higher than the [estimated overall agreement](#def-estimated-overall-agreement) ([Example 18](#exm-estimated-overall-agreement)), because the 100 disagreements are small relative to the 9,207 shared negative calls.

> **NOTE:**
>
> **Definition 26 (Agent-only rate)**
>
> Let:
>
> - $A$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the agent makes a [positive classification](#def-positive-classification) for an [observation](exploratory-descriptive.llms.md#def-observation) drawn from a [population](exploratory-descriptive.llms.md#def-population), with [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) $\neg A$.
> - $R$ be the event that the reference makes a positive classification for the same observation, with complement $\neg R$.
>
> The **agent-only rate** of the agent and the reference on that population is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\Pr\mathopen{}\left(A \cap \neg R\right)\mathclose{}}$ that the agent makes a positive classification and the reference makes a [negative classification](#def-negative-classification):
>
> $$p_{\text{agent}} \stackrel{\text{def}}{=}{\Pr\mathopen{}\left(A \cap \neg R\right)\mathclose{}} \tag{65}$$

> **NOTE:**
>
> **Example 23 (Agent-only rate for the COVID-19 test)**
>
> Apply the COVID-19 [test](#def-diagnostic-test) of [Example 17](#exm-overall-agreement) to the [population](exploratory-descriptive.llms.md#def-population) there, with the test as the agent ($A = {+}$) and the disease status as the reference ($R = D$). By [Example 17](#exm-overall-agreement), ${\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}} = 0.0693$. By [Example 11](#exm-npv), ${\Pr\mathopen{}\left({-}\right)\mathclose{}} = 0.9214$. [A negative classification is the complement of a positive one](#thm-negative-classification-complement). The [complement rule](https://morrison-lab.github.io/pds/probability-basics.html#cor-p-neg0) then gives ${\Pr\mathopen{}\left({+}\right)\mathclose{}} = 1 - 0.9214$. The difference is $0.0786$. The [law of total probability](https://morrison-lab.github.io/pds/probability-basics.html#thm-total-prob) gives ${\Pr\mathopen{}\left({+}\right)\mathclose{}} = {\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}} + {\Pr\mathopen{}\left({+}\cap \neg D\right)\mathclose{}}$. Then the [agent-only rate](#def-agent-only-rate) is:
>
> $$\begin{aligned}
> p_{\text{agent}}
> &= {\Pr\mathopen{}\left({+}\cap \neg D\right)\mathclose{}}
> && \text{(definition of } p_{\text{agent}} \text{)} \\
> &= {\Pr\mathopen{}\left({+}\right)\mathclose{}} - {\Pr\mathopen{}\left({+}\cap D\right)\mathclose{}}
> && \text{(law of total probability, solved for the second term)} \\
> &= 0.0786 - 0.0693
> && \text{(substitute the two probabilities)} \\
> &= 0.0093
> && \text{(subtract)}
> \end{aligned}
> \tag{66}$$
>
> so about 9 of every 1,000 people in that population would be called positive by the test and negative by the reference.

> **NOTE:**
>
> **Definition 27 (Estimated agent-only rate)**
>
> The **estimated agent-only rate** of an [agreement table](#def-agreement-table) is the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) of [observations](exploratory-descriptive.llms.md#def-observation) that the agent assigns a [positive classification](#def-positive-classification) and the reference assigns a [negative classification](#def-negative-classification). It [estimates](estimation.llms.md#def-estimate) the [agent-only rate](#def-agent-only-rate) $p_{\text{agent}}$:
>
> $$\widehat{p}_{\text{agent}} \stackrel{\text{def}}{=}\frac{b}{n} \tag{67}$$

> **NOTE:**
>
> **Example 24 (Estimated agent-only rate for the COVID-19 test)**
>
> For the agreement table of [Example 16](#exm-agreement-table-covid), the [estimated agent-only rate](#def-estimated-agent-only-rate) is:
>
> $$\begin{aligned}
> \widehat{p}_{\text{agent}}
> &= \frac{93}{10{,}000}
> && \text{(definition of } \widehat{p}_{\text{agent}} \text{, with the table's counts)} \\
> &= 0.0093
> && \text{(divide)}
> \end{aligned}
> \tag{68}$$
>
> so about 9 of every 1,000 people in the table were called positive by the [test](#def-diagnostic-test) and negative by the reference.

> **NOTE:**
>
> **Definition 28 (Test measures estimated from an agreement table)** Treating the reference as the truth, an agreement table ([Definition 19](#def-agreement-table)) estimates four measures of the agent:
>
> - its [sensitivity](#def-sensitivity);
> - its [specificity](#def-specificity);
> - its [positive predictive value](#def-ppv);
> - its [negative predictive value](#def-npv).
>
> Each estimate is the matching proportion of the table’s cells, defined when its denominator is positive:
>
> $$\begin{aligned}
> \widehat{\text{sensitivity}} &\stackrel{\text{def}}{=}\frac{a}{a + c},
> \\
> \widehat{\text{specificity}} &\stackrel{\text{def}}{=}\frac{d}{b + d},
> \\
> \widehat{\mathrm{PPV}} &\stackrel{\text{def}}{=}\frac{a}{a + b},
> \\
> \widehat{\mathrm{NPV}} &\stackrel{\text{def}}{=}\frac{d}{c + d}.
> \end{aligned}
> \tag{69}$$

> **NOTE:**
>
> **Example 25 (Test measures for the COVID-19 test)** For the agreement table of [Example 16](#exm-agreement-table-covid), [Definition 28](#def-agreement-test-measures) gives:
>
> ``` downlit
> test_measures <- with(as.list(agree_covid), c(
>   sensitivity = a / (a + c),
>   specificity = d / (b + d),
>   ppv = a / (a + b),
>   npv = d / (c + d)
> ))
> round(test_measures, 4)
> #> sensitivity specificity         ppv         npv 
> #>      0.9900      0.9900      0.8817      0.9992
> ```
>
> These estimates match the test’s sensitivity (0.99) and specificity (0.99), its positive predictive value (about 0.88, [Example 9](#exm-ppv)), and its negative predictive value (about 0.999, [Example 11](#exm-npv)), because the table’s counts are the expected counts for those values.

## 3.2 Estimated positive and negative agreement as harmonic means

> **NOTE:**
>
> **Exercise 9 (Estimated positive agreement from PPV and sensitivity)** Suppose that cell $a$ of an [agreement table](#def-agreement-table) is positive.
>
> Express the [harmonic mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-harmonic-mean) of the estimated positive predictive value and sensitivity ([Definition 28](#def-agreement-test-measures)) in terms of the table’s cells.

> **NOTE:**
>
> *Solution 9*. Because $a > 0$, both $a + b$ and $a + c$ are positive, so both estimates are defined and positive:
>
> $$\begin{aligned}
> H\mathopen{}\left(\widehat{\mathrm{PPV}}, \widehat{\text{sensitivity}}\right)\mathclose{}
> &= \frac{2}{\frac{1}{\widehat{\mathrm{PPV}}} + \frac{1}{\widehat{\text{sensitivity}}}}
> && \text{(definition of } H \text{)} \\
> &= \frac{2}{\frac{1}{a / (a + b)} + \frac{1}{\widehat{\text{sensitivity}}}}
> && \text{(definition of } \widehat{\mathrm{PPV}} \text{)} \\
> &= \frac{2}{\frac{1}{a / (a + b)} + \frac{1}{a / (a + c)}}
> && \text{(definition of } \widehat{\text{sensitivity}} \text{)} \\
> &= \frac{2}{\frac{a + b}{a} + \frac{1}{a / (a + c)}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{a + b}{a} + \frac{a + c}{a}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{(a + b) + (a + c)}{a}}
> && \text{(add fractions with a common denominator)} \\
> &= \frac{2}{\frac{a + b + a + c}{a}}
> && \text{(remove parentheses)} \\
> &= \frac{2}{\frac{a + a + b + c}{a}}
> && \text{(reorder terms)} \\
> &= \frac{2}{\frac{2a + b + c}{a}}
> && \text{(} a + a = 2a \text{)} \\
> &= 2 \cdot\frac{a}{2a + b + c}
> && \text{(dividing by a fraction multiplies by its reciprocal)} \\
> &= \frac{2a}{2a + b + c}
> && \text{(multiply)}
> \end{aligned}
> \tag{70}$$

> **NOTE:**
>
> **Theorem 7 (Estimated positive agreement is a harmonic mean)** For an [agreement table](#def-agreement-table) with a positive number $a$ of [observations](exploratory-descriptive.llms.md#def-observation) that both the agent and the reference classify as [positive](#def-positive-classification), the [estimated positive agreement](#def-estimated-positive-agreement) is the [harmonic mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-harmonic-mean) of the estimated positive predictive value and sensitivity ([Definition 28](#def-agreement-test-measures)):
>
> $$\widehat{p}_{\text{pos}} = H\mathopen{}\left(\widehat{\mathrm{PPV}}, \widehat{\text{sensitivity}}\right)\mathclose{}
> \tag{71}$$

> **NOTE:**
>
> *Proof*. By [Exercise 9](#exr-pos-agreement-harmonic), the harmonic mean equals $2a / (2a + b + c)$, which is $\widehat{p}_{\text{pos}}$ by [Definition 23](#def-estimated-positive-agreement).

> **NOTE:**
>
> **Example 26 (Estimated positive agreement of the COVID-19 test as a harmonic mean)**
>
> For the agreement table of [Example 16](#exm-agreement-table-covid), the estimated positive predictive value is $693 / 786$ and the estimated sensitivity is $693 / 700$ ([Example 25](#exm-agreement-test-measures)). [Theorem 7](#thm-pos-agreement-harmonic) gives:
>
> $$\begin{aligned}
> \widehat{p}_{\text{pos}}
> &= \frac{2}{\frac{1}{693 / 786} + \frac{1}{693 / 700}}
> && \text{(harmonic mean of the two estimates)} \\
> &= \frac{2}{\frac{786}{693} + \frac{1}{693 / 700}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{786}{693} + \frac{700}{693}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{1{,}486}{693}}
> && \text{(add fractions with a common denominator)} \\
> &= 2 \cdot\frac{693}{1{,}486}
> && \text{(dividing by a fraction multiplies by its reciprocal)} \\
> &= \frac{1{,}386}{1{,}486}
> && \text{(multiply)} \\
> &\approx 0.933
> && \text{(divide)}
> \end{aligned}
> \tag{72}$$
>
> which matches [Example 20](#exm-estimated-positive-agreement). The lower positive predictive value (about 0.88) pulls the [estimated positive agreement](#def-estimated-positive-agreement) down from the sensitivity (0.99), as in [the harmonic mean of 0.5 and 1](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#exm-harmonic-mean).

> **NOTE:**
>
> **Exercise 10 (Estimated negative agreement from NPV and specificity)** Suppose that cell $d$ of an [agreement table](#def-agreement-table) is positive.
>
> Express the [harmonic mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-harmonic-mean) of the estimated negative predictive value and specificity ([Definition 28](#def-agreement-test-measures)) in terms of the table’s cells.

> **NOTE:**
>
> *Solution 10*. Because $d > 0$, both $c + d$ and $b + d$ are positive, so both estimates are defined and positive:
>
> $$\begin{aligned}
> H\mathopen{}\left(\widehat{\mathrm{NPV}}, \widehat{\text{specificity}}\right)\mathclose{}
> &= \frac{2}{\frac{1}{\widehat{\mathrm{NPV}}} + \frac{1}{\widehat{\text{specificity}}}}
> && \text{(definition of } H \text{)} \\
> &= \frac{2}{\frac{1}{d / (c + d)} + \frac{1}{\widehat{\text{specificity}}}}
> && \text{(definition of } \widehat{\mathrm{NPV}} \text{)} \\
> &= \frac{2}{\frac{1}{d / (c + d)} + \frac{1}{d / (b + d)}}
> && \text{(definition of } \widehat{\text{specificity}} \text{)} \\
> &= \frac{2}{\frac{c + d}{d} + \frac{1}{d / (b + d)}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{c + d}{d} + \frac{b + d}{d}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{(c + d) + (b + d)}{d}}
> && \text{(add fractions with a common denominator)} \\
> &= \frac{2}{\frac{c + d + b + d}{d}}
> && \text{(remove parentheses)} \\
> &= \frac{2}{\frac{d + d + b + c}{d}}
> && \text{(reorder terms)} \\
> &= \frac{2}{\frac{2d + b + c}{d}}
> && \text{(} d + d = 2d \text{)} \\
> &= 2 \cdot\frac{d}{2d + b + c}
> && \text{(dividing by a fraction multiplies by its reciprocal)} \\
> &= \frac{2d}{2d + b + c}
> && \text{(multiply)}
> \end{aligned}
> \tag{73}$$

> **NOTE:**
>
> **Theorem 8 (Estimated negative agreement is a harmonic mean)** For an [agreement table](#def-agreement-table) with a positive number $d$ of [observations](exploratory-descriptive.llms.md#def-observation) that both the agent and the reference classify as [negative](#def-negative-classification), the [estimated negative agreement](#def-estimated-negative-agreement) is the [harmonic mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-harmonic-mean) of the estimated negative predictive value and specificity ([Definition 28](#def-agreement-test-measures)):
>
> $$\widehat{p}_{\text{neg}} = H\mathopen{}\left(\widehat{\mathrm{NPV}}, \widehat{\text{specificity}}\right)\mathclose{}
> \tag{74}$$

> **NOTE:**
>
> *Proof*. By [Exercise 10](#exr-neg-agreement-harmonic), the harmonic mean equals $2d / (2d + b + c)$, which is $\widehat{p}_{\text{neg}}$ by [Definition 25](#def-estimated-negative-agreement).

> **NOTE:**
>
> **Example 27 (Estimated negative agreement of the COVID-19 test as a harmonic mean)**
>
> For the agreement table of [Example 16](#exm-agreement-table-covid), the estimated negative predictive value is $9{,}207 / 9{,}214$ and the estimated specificity is $9{,}207 / 9{,}300$ ([Example 25](#exm-agreement-test-measures)). [Theorem 8](#thm-neg-agreement-harmonic) gives:
>
> $$\begin{aligned}
> \widehat{p}_{\text{neg}}
> &= \frac{2}{\frac{1}{9{,}207 / 9{,}214} + \frac{1}{9{,}207 / 9{,}300}}
> && \text{(harmonic mean of the two estimates)} \\
> &= \frac{2}{\frac{9{,}214}{9{,}207} + \frac{1}{9{,}207 / 9{,}300}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{9{,}214}{9{,}207} + \frac{9{,}300}{9{,}207}}
> && \text{(reciprocal of a fraction)} \\
> &= \frac{2}{\frac{18{,}514}{9{,}207}}
> && \text{(add fractions with a common denominator)} \\
> &= 2 \cdot\frac{9{,}207}{18{,}514}
> && \text{(dividing by a fraction multiplies by its reciprocal)} \\
> &= \frac{18{,}414}{18{,}514}
> && \text{(multiply)} \\
> &\approx 0.995
> && \text{(divide)}
> \end{aligned}
> \tag{75}$$
>
> which matches [Example 22](#exm-estimated-negative-agreement).

## 3.3 Cohen’s kappa

> **NOTE:**
>
> **Definition 29 (Chance agreement)** Let:
>
> - $A$ be the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) that the agent makes a [positive classification](#def-positive-classification) for an observation drawn from a [population](exploratory-descriptive.llms.md#def-population), with [complement](https://morrison-lab.github.io/pds/probability-basics.html#def-complement) $\neg A$.
> - $R$ be the event that the reference makes a positive classification for the same observation, with complement $\neg R$.
>
> The **chance agreement** of the agent and the reference on that population is the [overall agreement](#def-overall-agreement) they would have if $A$ and $R$ were [statistically independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) with their marginal [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\Pr\mathopen{}\left(A\right)\mathclose{}}$ and ${\Pr\mathopen{}\left(R\right)\mathclose{}}$:
>
> $$p_e \stackrel{\text{def}}{=}{\Pr\mathopen{}\left(A\right)\mathclose{}} \cdot{\Pr\mathopen{}\left(R\right)\mathclose{}} + {\Pr\mathopen{}\left(\neg A\right)\mathclose{}} \cdot{\Pr\mathopen{}\left(\neg R\right)\mathclose{}} \tag{76}$$
>
> Source: Cohen [\[13\]](#ref-cohen1960coefficient).

> **NOTE:**
>
> **Example 28 (Chance agreement for the COVID-19 test)**
>
> Apply the COVID-19 test of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity) to the [population](exploratory-descriptive.llms.md#def-population) of [Example 8](#exm-prevalence), with the test as the agent ($A = {+}$) and the disease status as the reference ($R = D$). By [Theorem 2](#thm-prob-positive), with [sensitivity](#def-sensitivity) $\mathrm{sens}= 0.99$, [specificity](#def-specificity) $\mathrm{spec}= 0.99$, and [prevalence](#def-prevalence) $\pi= {\Pr\mathopen{}\left(D\right)\mathclose{}} = 0.07$, the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of a [positive](#def-positive-classification) test is:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left({+}\right)\mathclose{}}
> &= \mathrm{sens}\cdot\pi+ {\mathopen{}\left(1 - \mathrm{spec}\right)\mathclose{}} \cdot{\mathopen{}\left(1 - \pi\right)\mathclose{}}
> && \text{(probability of a positive test)} \\
> &= 0.99 \cdot 0.07 + \mathopen{}\left(1 - 0.99\right)\mathclose{} \cdot\mathopen{}\left(1 - 0.07\right)\mathclose{}
> && \text{(substitute the given values)} \\
> &= 0.99 \cdot 0.07 + 0.01 \cdot 0.93
> && \text{(subtract inside each pair of parentheses)} \\
> &= 0.0693 + 0.0093
> && \text{(multiply each product)} \\
> &= 0.0786
> && \text{(add)}
> \end{aligned}
> \tag{77}$$
>
> By the [complement rule](https://morrison-lab.github.io/pds/probability-basics.html#cor-p-neg0) and [Theorem 1](#thm-negative-classification-complement), the probability of a [negative](#def-negative-classification) test is:
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left({-}\right)\mathclose{}}
> &= {\Pr\mathopen{}\left(\neg {+}\right)\mathclose{}}
> && \text{(negative classification is the complement of positive)} \\
> &= 1 - {\Pr\mathopen{}\left({+}\right)\mathclose{}}
> && \text{(complement rule)} \\
> &= 1 - 0.0786
> && \text{(substitute } {\Pr\mathopen{}\left({+}\right)\mathclose{}} \text{)} \\
> &= 0.9214
> && \text{(subtract)}
> \end{aligned}
> \tag{78}$$
>
> With ${\Pr\mathopen{}\left(D\right)\mathclose{}} = 0.07$ and ${\Pr\mathopen{}\left(\neg D\right)\mathclose{}} = 0.93$ ([Example 8](#exm-prevalence)), the [chance agreement](#def-chance-agreement) is:
>
> $$\begin{aligned}
> p_e
> &= {\Pr\mathopen{}\left({+}\right)\mathclose{}} \cdot{\Pr\mathopen{}\left(D\right)\mathclose{}} + {\Pr\mathopen{}\left({-}\right)\mathclose{}} \cdot{\Pr\mathopen{}\left(\neg D\right)\mathclose{}}
> && \text{(definition of } p_e \text{)} \\
> &= 0.0786 \cdot 0.07 + 0.9214 \cdot 0.93
> && \text{(substitute the marginal probabilities)} \\
> &= 0.005502 + 0.856902
> && \text{(multiply each product)} \\
> &= 0.862404
> && \text{(add)}
> \end{aligned}
> \tag{79}$$
>
> Because nearly everyone tests negative and does not have COVID-19, two [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) classifiers with ${\Pr\mathopen{}\left({+}\right)\mathclose{}} = 0.0786$ and ${\Pr\mathopen{}\left(D\right)\mathclose{}} = 0.07$ would agree on about 86% of people by chance alone.

> **NOTE:**
>
> **Definition 30 (Estimated chance agreement)** The **estimated chance agreement** of an [agreement table](#def-agreement-table) [estimates](estimation.llms.md#def-estimate) the [chance agreement](#def-chance-agreement) $p_e$ by replacing the marginal [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\Pr\mathopen{}\left(A\right)\mathclose{}}$, ${\Pr\mathopen{}\left(R\right)\mathclose{}}$, ${\Pr\mathopen{}\left(\neg A\right)\mathclose{}}$, and ${\Pr\mathopen{}\left(\neg R\right)\mathclose{}}$ with the table’s marginal [sample proportions](exploratory-descriptive.llms.md#def-sample-proportion) $(a + b) / n$, $(a + c) / n$, $(c + d) / n$, and $(b + d) / n$:
>
> $$\widehat{p}_e \stackrel{\text{def}}{=}\frac{(a + b)(a + c) + (c + d)(b + d)}{n^2} \tag{80}$$
>
> Source: Cohen [\[13\]](#ref-cohen1960coefficient).

> **NOTE:**
>
> **Example 29 (Estimated chance agreement for the COVID-19 test)** For the [agreement table](#def-agreement-table) of [Example 16](#exm-agreement-table-covid), the [estimated chance agreement](#def-estimated-chance-agreement) is:
>
> $$\begin{aligned}
> \widehat{p}_e
> &= \frac{786 \times 700 + 9{,}214 \times 9{,}300}{10{,}000^2}
> && \text{(definition of } \widehat{p}_e \text{, with the table's counts)} \\
> &= \frac{550{,}200 + 85{,}690{,}200}{10{,}000^2}
> && \text{(multiply)} \\
> &= \frac{86{,}240{,}400}{10{,}000^2}
> && \text{(add)} \\
> &= \frac{86{,}240{,}400}{100{,}000{,}000}
> && \text{(square)} \\
> &= 0.862404
> && \text{(divide)}
> \end{aligned}
> \tag{81}$$
>
> This [estimate](estimation.llms.md#def-estimate) equals the [chance agreement](#def-chance-agreement) $p_e = 0.862404$ of [Example 28](#exm-chance-agreement), because the table’s marginal [sample proportions](exploratory-descriptive.llms.md#def-sample-proportion) equal the marginal [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) ${\Pr\mathopen{}\left({+}\right)\mathclose{}}$, ${\Pr\mathopen{}\left(D\right)\mathclose{}}$, ${\Pr\mathopen{}\left({-}\right)\mathclose{}}$, and ${\Pr\mathopen{}\left(\neg D\right)\mathclose{}}$.

> **NOTE:**
>
> **Definition 31 (Cohen’s kappa)** For an agent and a reference with [chance agreement](#def-chance-agreement) $p_e < 1$, **Cohen’s kappa** is the agreement beyond chance, as a fraction of the largest possible agreement beyond chance, built from the [overall agreement](#def-overall-agreement) $p_o$ and the chance agreement $p_e$:
>
> $$\kappa \stackrel{\text{def}}{=}\frac{p_o - p_e}{1 - p_e} \tag{82}$$
>
> Source: Cohen [\[13\]](#ref-cohen1960coefficient); Wikipedia contributors [\[15\]](#ref-wikipedia_cohens_kappa).

> **NOTE:**
>
> **Example 30 (Cohen’s kappa for the COVID-19 test)** For the COVID-19 test of [Example 6](#exm-sensitivity) and [Example 7](#exm-specificity) in the [population](exploratory-descriptive.llms.md#def-population) of [Example 8](#exm-prevalence), the [overall agreement](#def-overall-agreement) is $p_o = 0.99$ ([Example 17](#exm-overall-agreement)) and the [chance agreement](#def-chance-agreement) is $p_e = 0.862404$ ([Example 28](#exm-chance-agreement)), so [Cohen’s kappa](#def-cohen-kappa) is:
>
> $$\begin{aligned}
> \kappa
> &= \frac{0.99 - 0.862404}{1 - 0.862404}
> && \text{(definition of } \kappa \text{)} \\
> &= \frac{0.127596}{1 - 0.862404}
> && \text{(subtract in the numerator)} \\
> &= \frac{0.127596}{0.137596}
> && \text{(subtract in the denominator)} \\
> &\approx 0.927
> && \text{(divide)}
> \end{aligned}
> \tag{83}$$

> **NOTE:**
>
> **Definition 32 (Estimated Cohen’s kappa)** For an [agreement table](#def-agreement-table) with [estimated chance agreement](#def-estimated-chance-agreement) $\widehat{p}_e < 1$, the **estimated Cohen’s kappa** [estimates](estimation.llms.md#def-estimate) [Cohen’s kappa](#def-cohen-kappa) $\kappa$ from the [estimated overall agreement](#def-estimated-overall-agreement) $\widehat{p}_o$ and the estimated chance agreement $\widehat{p}_e$:
>
> $$\hat{\kappa}\stackrel{\text{def}}{=}\frac{\widehat{p}_o - \widehat{p}_e}{1 - \widehat{p}_e} \tag{84}$$
>
> Source: Cohen [\[13\]](#ref-cohen1960coefficient); Wikipedia contributors [\[15\]](#ref-wikipedia_cohens_kappa).

> **NOTE:**
>
> **Example 31 (Estimated Cohen’s kappa for the COVID-19 test)** For the [agreement table](#def-agreement-table) of [Example 16](#exm-agreement-table-covid), the [estimated overall agreement](#def-estimated-overall-agreement) is $\widehat{p}_o = 0.99$ ([Example 18](#exm-estimated-overall-agreement)) and the [estimated chance agreement](#def-estimated-chance-agreement) is $\widehat{p}_e = 0.862404$ ([Example 29](#exm-estimated-chance-agreement)), so the [estimated Cohen’s kappa](#def-estimated-cohen-kappa) is:
>
> $$\begin{aligned}
> \hat{\kappa}
> &= \frac{0.99 - 0.862404}{1 - 0.862404}
> && \text{(definition of } \hat{\kappa}\text{)} \\
> &= \frac{0.127596}{1 - 0.862404}
> && \text{(subtract in the numerator)} \\
> &= \frac{0.127596}{0.137596}
> && \text{(subtract in the denominator)} \\
> &\approx 0.927
> && \text{(divide)}
> \end{aligned}
> \tag{85}$$
>
> ``` downlit
> kappa_from_table <- function(a, b, c, d) {
>   n <- a + b + c + d
>   p_o_hat <- (a + d) / n
>   p_e_hat <- ((a + b) * (a + c) + (c + d) * (b + d)) / n^2
>   (p_o_hat - p_e_hat) / (1 - p_e_hat)
> }
> do.call(kappa_from_table, as.list(agree_covid))
> #> [1] 0.927323
> ```
>
> This [estimate](estimation.llms.md#def-estimate) equals [Cohen’s kappa](#def-cohen-kappa) $\kappa \approx 0.927$ of [Example 30](#exm-cohen-kappa-covid), because $\widehat{p}_o = p_o$ and $\widehat{p}_e = p_e$.

> **NOTE:**
>
> **Example 32 (High agreement but low kappa)**
>
> Now apply the same test to $n = 100{,}000$ people in a [population](exploratory-descriptive.llms.md#def-population) where the [prevalence](#def-prevalence) is only 0.5%. Then:
>
> - $0.005 \times 100{,}000 = 500$ people have COVID-19 and $100{,}000 - 500 = 99{,}500$ do not;
> - with 99% [sensitivity](#def-sensitivity), the test is positive for $a = 0.99 \times 500 = 495$ people with COVID-19 and negative for $c = 500 - 495 = 5$;
> - with 99% [specificity](#def-specificity), the false positive rate is $1 - 0.99 = 0.01$, so the test is positive for $b = 0.01 \times 99{,}500 = 995$ people without COVID-19 and negative for $d = 99{,}500 - 995 = 98{,}505$.
>
> ``` downlit
> agree_rare <- c(a = 495, b = 995, c = 5, d = 98505)
> rare_metrics <- with(as.list(agree_rare), c(
>   overall = (a + d) / (a + b + c + d),
>   positive = 2 * a / (2 * a + b + c),
>   negative = 2 * d / (2 * d + b + c),
>   kappa = kappa_from_table(a, b, c, d)
> ))
> round(rare_metrics, 4)
> #>  overall positive negative    kappa 
> #>   0.9900   0.4975   0.9949   0.4937
> ```
>
> The [estimated overall agreement](#def-estimated-overall-agreement) is still 0.99, but the [estimated Cohen’s kappa](#def-estimated-cohen-kappa) drops to about 0.49 and the [estimated positive agreement](#def-estimated-positive-agreement) to about 0.50, while the [estimated negative agreement](#def-estimated-negative-agreement) stays at about 0.995. Comparing the last two [estimates](estimation.llms.md#def-estimate) shows where the classifiers disagree: the test and the reference agree on negatives and disagree on about half of the positive calls.
>
> Source: Feinstein and Cicchetti [\[16\]](#ref-feinstein1990high) (the first paradox).

> **NOTE:**
>
> *Remark 4* (Kappa depends on prevalence).
>
> When both classifiers call one [class](#def-class) rarely, the [chance agreement](#def-chance-agreement) $p_e$ is close to 1, so the same [overall agreement](#def-overall-agreement) leaves little room for agreement beyond chance, and [Cohen’s kappa](#def-cohen-kappa) can be low even when the overall agreement is high, as [Example 32](#exm-kappa-paradox) shows. Cicchetti and Feinstein [\[14\]](#ref-cicchetti1990high) recommend reporting the [estimated positive agreement](#def-estimated-positive-agreement) and [estimated negative agreement](#def-estimated-negative-agreement) alongside Cohen’s kappa, so that poor agreement on the rarer class is not hidden.
>
> Source: Feinstein and Cicchetti [\[16\]](#ref-feinstein1990high); Cicchetti and Feinstein [\[14\]](#ref-cicchetti1990high).

# Definitions on this page

- [Definition 1 (Classification)](#def-classification)
- [Definition 2 (Class)](#def-class)
- [Definition 3 (Classification rule)](#def-classification-rule)
- [Definition 4 (Predicted probability)](#def-predicted-probability)
- [Definition 5 (Binary classification)](#def-binary-classification)
- [Definition 6 (Diagnostic test)](#def-diagnostic-test)
- [Definition 7 (Positive classification)](#def-positive-classification)
- [Definition 8 (Negative classification)](#def-negative-classification)
- [Definition 9 (True positive)](#def-true-positive)
- [Definition 10 (False positive)](#def-false-positive)
- [Definition 11 (False negative)](#def-false-negative)
- [Definition 12 (True negative)](#def-true-negative)
- [Definition 13 (Sensitivity)](#def-sensitivity)
- [Definition 14 (Specificity)](#def-specificity)
- [Definition 15 (Prevalence)](#def-prevalence)
- [Definition 16 (Positive predictive value (PPV))](#def-ppv)
- [Definition 17 (Negative predictive value (NPV))](#def-npv)
- [Definition 18 (Number needed to evaluate, NNE, workup to detection ratio)](#def-number-needed-to-evaluate)
- [Definition 19 (Agreement table)](#def-agreement-table)
- [Definition 20 (Overall agreement)](#def-overall-agreement)
- [Definition 21 (Estimated overall agreement)](#def-estimated-overall-agreement)
- [Definition 22 (Positive agreement)](#def-positive-agreement)
- [Definition 23 (Estimated positive agreement)](#def-estimated-positive-agreement)
- [Definition 24 (Negative agreement)](#def-negative-agreement)
- [Definition 25 (Estimated negative agreement)](#def-estimated-negative-agreement)
- [Definition 26 (Agent-only rate)](#def-agent-only-rate)
- [Definition 27 (Estimated agent-only rate)](#def-estimated-agent-only-rate)
- [Definition 28 (Test measures estimated from an agreement table)](#def-agreement-test-measures)
- [Definition 29 (Chance agreement)](#def-chance-agreement)
- [Definition 30 (Estimated chance agreement)](#def-estimated-chance-agreement)
- [Definition 31 (Cohen’s kappa)](#def-cohen-kappa)
- [Definition 32 (Estimated Cohen’s kappa)](#def-estimated-cohen-kappa)

# References

\[1\]

Wikipedia contributors, “Bayes’ theorem — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Bayes%27_theorem>

\[2\]

Wikipedia contributors, “Statistical classification — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Statistical_classification>

\[3\]

Wikipedia contributors, “Medical test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Diagnostic_test>

\[4\]

Wikipedia contributors, “Sensitivity and specificity — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Sensitivity_and_specificity>

\[5\]

Wikipedia contributors, “True positive (redirects to ‘false positives and false negatives’) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/True_positive>

\[6\]

Wiktionary contributors, “False positive — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/false_positive>

\[7\]

Wiktionary contributors, “False negative — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/false_negative>

\[8\]

Wikipedia contributors, “True negative (redirects to ‘false positives and false negatives’) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/True_negative>

\[9\]

Wikipedia contributors, “Prevalence — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Prevalence>

\[10\]

Wikipedia contributors, “Positive and negative predictive values — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Positive_and_negative_predictive_values>

\[11\]

S. Romero-Brufau, J. M. Huddleston, G. J. Escobar, and M. Liebow, “Why the C-statistic is not informative to evaluate early warning scores and what metrics to use,” *Critical Care*, vol. 19, p. 285, 2015, doi: [10.1186/s13054-015-0999-1](https://doi.org/10.1186/s13054-015-0999-1).

\[12\]

Wikipedia contributors, “Confusion matrix — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Confusion_matrix>

\[13\]

J. Cohen, “A coefficient of agreement for nominal scales,” *Educational and Psychological Measurement*, vol. 20, no. 1, pp. 37–46, 1960, doi: [10.1177/001316446002000104](https://doi.org/10.1177/001316446002000104).

\[14\]

D. V. Cicchetti and A. R. Feinstein, “High agreement but low kappa: II. Resolving the paradoxes,” *Journal of Clinical Epidemiology*, vol. 43, no. 6, pp. 551–558, 1990, doi: [10.1016/0895-4356(90)90159-M](https://doi.org/10.1016/0895-4356(90)90159-M).

\[15\]

Wikipedia contributors, “Cohen’s kappa — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Cohen%27s_kappa>

\[16\]

A. R. Feinstein and D. V. Cicchetti, “High agreement but low kappa: I. The problems of two paradoxes,” *Journal of Clinical Epidemiology*, vol. 43, no. 6, pp. 543–549, 1990, doi: [10.1016/0895-4356(90)90158-L](https://doi.org/10.1016/0895-4356(90)90158-L).

Back to top
