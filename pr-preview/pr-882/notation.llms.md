# Notation

Code

Published

Last modified: 2027-01-02 00:16:26 (PST)

This page gives the symbols that these notes use most. Each entry links to the place that defines what the symbol stands for. The [notation page of *Probability for Data Science*](https://morrison-lab.github.io/pds/notation.html) gives the symbols for [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) and [expectations](https://morrison-lab.github.io/pds/expectation.html#def-expectation).

# 1 Conventions

Letters tell readers what kind of quantity a symbol stands for:

- An uppercase letter, such as $X$, usually [denotes](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable), and the matching lowercase letter, such as $x$, denotes a [realization](https://morrison-lab.github.io/pds/random-variables.html#def-realization) of it.
- A Greek letter, such as $\theta$, usually denotes a [parameter](exploratory-descriptive.llms.md#def-population-parameter). The [noise](model-validation.llms.md#def-noise) $\varepsilon$ and the [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) $\Lambda$ are exceptions.
- A bold uppercase letter, such as $\mathbf{X}$, denotes a [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix).

A mark on a letter says more:

- A hat marks an [estimator](estimation.llms.md#def-estimator) or an [estimate](estimation.llms.md#def-estimate): $\hat{\theta}$ estimates $\theta$.
- A bar marks a [sample mean](exploratory-descriptive.llms.md#def-sample-mean): ${\bar{x}}$ is the sample mean of $x_1, \ldots, x_n$.
- A tilde below a letter, as in $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, marks a [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector).

# 2 Data and estimation

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | $n$ | [sample size](exploratory-descriptive.llms.md#def-sample) |
> | $i$ | [index](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation-index) of an [observation](exploratory-descriptive.llms.md#def-observation), from $1$ to $n$ |
> | $x_1, \ldots, x_n$ | [sample](exploratory-descriptive.llms.md#def-sample) of [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) |
> | ${\bar{x}}$ | [sample mean](exploratory-descriptive.llms.md#def-sample-mean) |
> | $s^2$ | [sample variance](exploratory-descriptive.llms.md#def-sample-variance) |
> | $s$ | [sample standard deviation](exploratory-descriptive.llms.md#def-sample-sd) |
> | $r$ | [sample correlation](exploratory-descriptive.llms.md#def-pearson-r) |
> | $\hat{p}$ | [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) |
>
> Table 1: Symbols for a sample and its summaries

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | $\theta$ | unknown [parameter](exploratory-descriptive.llms.md#def-population-parameter), often the [estimand](estimation.llms.md#def-estimand) |
> | $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ | [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) of several parameters |
> | $\Theta$ | [parameter space](bayesian-inference.llms.md#def-parameter-space) |
> | $\hat{\theta}(X_1, \ldots, X_n)$ | [estimator](estimation.llms.md#def-estimator) of $\theta$, a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) |
> | $\hat{\theta}(x_1, \ldots, x_n)$ | [estimate](estimation.llms.md#def-estimate) of $\theta$, a number |
>
> Table 2: Symbols for parameters and estimators

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | ${\mathbb{e}\mathopen{}\left(\hat{\theta}\right)\mathclose{}}$ | [estimation error](estimation.llms.md#def-estimation-error) |
> | ${\operatorname{Bias}\mathopen{}\left(\hat{\theta}\right)\mathclose{}}$ | [bias](estimation.llms.md#def-bias) |
> | ${\operatorname{SE}\mathopen{}\left(\hat{\theta}\right)\mathclose{}}$ | [standard error](estimation.llms.md#def-SE) |
> | ${\operatorname{pMSE}\mathopen{}\left(\hat{\theta}\right)\mathclose{}}$ | [mean squared error](estimation.llms.md#def-mse) of an [estimator](estimation.llms.md#def-estimator) |
> | ${\operatorname{pRMSE}\mathopen{}\left(\hat{\theta}\right)\mathclose{}}$ | [root mean squared error](estimation.llms.md#def-rmse) of an estimator |
>
> Table 3: Symbols for the error of an estimator

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | $\mathcal{L}(\theta)$ | [likelihood](intro-MLEs.llms.md#def-lik) |
> | $\ell(\theta)$ | [log-likelihood](intro-MLEs.llms.md#def-loglik) |
> | $\ell'(\theta)$ | [score function](intro-MLEs.llms.md#def-score) |
> | $\ell''(\theta)$ | [Hessian](intro-MLEs.llms.md#def-hessian) of the log-likelihood |
> | $I$ | [observed information](intro-MLEs.llms.md#def-oinf) |
> | $\mathcal{I}$ | [expected information](intro-MLEs.llms.md#def-einf) |
> | $\hat{\theta}_{\text{ML}}$ | [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) |
> | $\eta$ | [natural parameter](exponential-families.llms.md#def-natural-parameter) of an [exponential family](exponential-families.llms.md#def-exponential-family) |
>
> Table 4: Symbols for likelihoods

# 3 Models

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | $X$, $x$ | [covariate](model-validation.llms.md#def-covariate), and a value of it |
> | $Y$, $y$ | [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome), and a value of it |
> | ${\mu\mathopen{}\left(x\right)\mathclose{}}$ | [mean function](model-validation.llms.md#def-mean-function) |
> | $\varepsilon$ | [noise](model-validation.llms.md#def-noise) |
> | $\beta_{0}$ | [intercept term](correlation-regression.llms.md#def-slr-intercept) |
> | $\beta_{x}$ | [slope](correlation-regression.llms.md#def-slr-slope) for the covariate $x$ |
> | $R^2$ | [R-squared](r-squared-nested-models.llms.md#def-r-squared) |
>
> Table 5: Symbols for regression models

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ | [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) of all the [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) |
> | $\mathbf{X}$ | [design matrix](correlation-regression.llms.md#def-design-matrix) |
> | $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$ | [outcome vector](model-validation.llms.md#def-outcome-vector) |
> | $\mathbf{H}$ | [hat matrix](correlation-regression.llms.md#def-hat-matrix) |
>
> Table 6: Symbols for regression models in [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix) form

# 4 Inference

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | $H_0$ | [null hypothesis](inference.llms.md#def-null-hypothesis) |
> | $H_1$ or $H_A$ | [alternative hypothesis](inference.llms.md#def-alternative-hypothesis) |
> | $T$, $t$ | [test statistic](inference.llms.md#def-test-statistic), and its [observed value](https://morrison-lab.github.io/pds/random-variables.html#def-realization) |
> | $p$ | [p-value](inference.llms.md#def-p-value) |
> | $\alpha$ | [significance level](inference.llms.md#def-significance-level) |
> | ${\mathopen{}\left[{L\mathopen{}\left(X\right)\mathclose{}}, {U\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ | [confidence interval](inference.llms.md#def-confidence-interval) computed from the [data](model-validation.llms.md#def-data-set) $X$ |
> | $\Lambda$ | [likelihood ratio statistic](intro-MLEs.llms.md#def-lrt-stat) |
>
> Table 7: Symbols for [statistical inference](inference.llms.md#def-inference)

> **NOTE:**
>
> | Symbol | Meaning |
> |:---|:---|
> | $\mathbb{p}(\theta)$ | [prior distribution](bayesian-inference.llms.md#def-prior) of $\theta$ |
> | $\mathbb{p}(\theta\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{Y}}\vphantom{Y}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})$ | [posterior distribution](bayesian-inference.llms.md#def-posterior) of $\theta$ |
> | $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\phi}}\vphantom{\phi}}$ | [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) of [hyperparameters](bayesian-inference.llms.md#def-hyperparameter) |
>
> Table 8: Symbols for Bayesian inference

# 5 Other sources use other symbols

These notes write the [observed information](intro-MLEs.llms.md#def-oinf) as $I$ and the [expected information](intro-MLEs.llms.md#def-einf) as $\mathcal{I}$. Sources disagree on these symbols. The [Notation Across Sources page](https://morrison-lab.github.io/macros/notation-across-sources.html#sec-notation-information) of the macros site lists them side by side.

[Its other sections](https://morrison-lab.github.io/macros/notation-across-sources.html) cover more symbols. Before you read a new textbook, check its own notation section.

Back to top
