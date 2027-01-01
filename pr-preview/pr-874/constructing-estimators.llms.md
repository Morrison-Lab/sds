# Constructing Estimators

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 08:59:45 (PST)

# 1 Estimation strategies

An [estimator](estimation.llms.md#def-estimator) can be any [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of the data, so its definition does not say where a good one comes from. Statisticians rarely invent an estimator for one problem. They apply a general strategy, which turns the problem into a [formula](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) or a computation.

> **NOTE:**
>
> **Definition 1 (Estimation strategy, method of estimation)** An **estimation strategy** $S$, or **method of estimation**, is a rule that takes a [set](https://morrison-lab.github.io/mcs/chapters/sets.html#def-set) $\mathcal{M}$ of possible [population distributions](exploratory-descriptive.llms.md#def-population-distribution) and an [estimand](estimation.llms.md#def-estimand) $\theta$, and returns an [estimator](estimation.llms.md#def-estimator) $\hat{\theta}$ of that estimand:
>
> $$S: \mathopen{}\left(\mathcal{M}, \theta\right)\mathclose{} \mapsto \hat{\theta}(\cdot).
> \tag{1}$$
>
> See Casella and Berger [\[1, Sec. 7.2, p. 312\]](#ref-CaseBerg01) for methods of finding estimators.

> **NOTE:**
>
> **Example 1 (Heart disease among men with a high body mass index)** The [Western Collaborative Group Study](data.llms.md#sec-wcgs-data) followed middle-aged men and recorded who developed coronary heart disease (CHD). Consider the men whose [body mass index](https://en.wikipedia.org/wiki/Body_mass_index) was above 30 at the start of the study:
>
> Show the code
>
> ``` downlit
> high_bmi <- rmb::wcgs |>
>   haven::as_factor() |>
>   dplyr::filter(bmi > 30) |>
>   dplyr::summarize(
>     men = dplyr::n(),
>     chd_events = sum(chd69 == "Yes")
>   )
> high_bmi
> ```
>
> Let $y_i= 1$ if man $i$ developed CHD, and $y_i= 0$ otherwise. Model these [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) of $n= 81$ men as a [random sample](exploratory-descriptive.llms.md#def-random-sample) from a [population](exploratory-descriptive.llms.md#def-population) of similar men, $Y_1, \ldots, Y_n \ \sim_{\operatorname{iid}}\ \operatorname{Bernoulli}(\pi)$. Here $\pi$ [denotes](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that a man from that population develops CHD, and it is the [estimand](estimation.llms.md#def-estimand).
>
> This page applies one [estimation strategy](#def-estimation-strategy) after another to this estimand, until the section on weighting, which uses all the men in the study and a different estimand. With [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) as the [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) for [loss minimization](#def-m-estimate), the strategies that use neither a [penalty](#def-penalty) nor a [prior distribution](bayesian-inference.llms.md#def-prior) all choose the same [estimate](estimation.llms.md#def-estimate), the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) $\hat{\pi}= 12/81 \approx 0.148$.

> **NOTE:**
>
> *Remark 1* (Some strategies need another choice). Some strategies also need a choice from you, such as a [loss function](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function). Later sections add three more choices of this kind: a [penalty](#def-penalty) with its weight, a [prior distribution](bayesian-inference.llms.md#def-prior), and the [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) with which a design selects units. Each choice gives its own rule $S$.

> **NOTE:**
>
> *Remark 2* (A formula for an estimate is a result, not its definition). An [estimation strategy](#def-estimation-strategy) defines an [estimate](estimation.llms.md#def-estimate) as the answer to a problem, such as finding the value that [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) an [average](exploratory-descriptive.llms.md#def-sample-mean). A [formula for](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) that answer needs a proof. Some of these problems have no such [formula](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression), and then a computer finds the estimate numerically.

# 2 Matching the sample

## 2.1 Plug-in estimates

> **NOTE:**
>
> **Definition 2 (Plug-in estimate)** Suppose that the [estimand](estimation.llms.md#def-estimand) is a [functional](https://morrison-lab.github.io/mcs/chapters/functions.html#def-functional) of the [population distribution](exploratory-descriptive.llms.md#def-population-distribution) $P$, so that $\theta= {\mathbb{T}\mathopen{}\left(P\right)\mathclose{}}$. The **plug-in estimate** of $\theta$ is the same functional of the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution) $\widehat{P}$:
>
> $$\hat{\theta}\stackrel{\text{def}}{=}{\mathbb{T}\mathopen{}\left(\widehat{P}\right)\mathclose{}}.
> \tag{2}$$
>
> Source: Wasserman [\[2, Definition 7.7, p. 99\]](#ref-wasserman2004all).

> **NOTE:**
>
> **Example 2 (Plug-in estimate of a probability)** In [Example 1](#exm-chd-bmi), the [estimand](estimation.llms.md#def-estimand) is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that the [population distribution](exploratory-descriptive.llms.md#def-population-distribution) $P$ gives to the value 1. The [plug-in estimate](#def-plug-in-estimate) is the probability that the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution) gives to the value 1. That probability is the [relative frequency](nonparametric-models.llms.md#def-relative-frequency) of 1 in the [sample](exploratory-descriptive.llms.md#def-sample),
>
> $$\begin{aligned}
> \hat{\pi}&= {\mathop{\widehat{\Pr}}\nolimits\mathopen{}\left({\mathopen{}\left\{1\right\}\mathclose{}}\right)\mathclose{}}
> && \text{(definition of the plug-in estimate)}\\
> &= 12/81
> && \text{(definition of the empirical distribution)}\\
> &\approx 0.148.
> && \text{(divide)}
> \end{aligned}
> \tag{3}$$

> **NOTE:**
>
> **Exercise 1 (Find the plug-in estimate of an expectation)** Let $g$ be a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function), and let the [estimand](estimation.llms.md#def-estimand) be the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\theta= {\mathbb{E}\mathopen{}\left[{g\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$, where $X$ has the [population distribution](exploratory-descriptive.llms.md#def-population-distribution).
>
> Find the [plug-in estimate](#def-plug-in-estimate) of $\theta$ from [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$.

> **NOTE:**
>
> *Solution 1* (Find the plug-in estimate of an expectation). The [estimand](estimation.llms.md#def-estimand) is a [functional](https://morrison-lab.github.io/mcs/chapters/functions.html#def-functional) $\mathbb{T}$ of the [population distribution](exploratory-descriptive.llms.md#def-population-distribution) $P$: ${\mathbb{T}\mathopen{}\left(P\right)\mathclose{}}$ is the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${g\mathopen{}\left(X\right)\mathclose{}}$ when $X$ has the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) $P$. So the [plug-in estimate](#def-plug-in-estimate) is the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${g\mathopen{}\left(X\right)\mathclose{}}$ when $X$ has the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution). Let $U$ be the index of an [observation](exploratory-descriptive.llms.md#def-observation) [chosen at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice) from $1, \ldots, n$, so that $x_U$ has the empirical distribution.
>
> $$\begin{aligned}
> {\mathbb{T}\mathopen{}\left(\widehat{P}\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{g\mathopen{}\left(x_U\right)\mathclose{}}\right]\mathclose{}}
> && \text{(definition of the plug-in estimate)}\\
> &= \sum_{i=1}^n{g\mathopen{}\left(x_i\right)\mathclose{}} \cdot{\Pr\mathopen{}\left(U = i\right)\mathclose{}}
> && \text{(expectation of a function of a discrete random variable)}\\
> &= \sum_{i=1}^n{g\mathopen{}\left(x_i\right)\mathclose{}} \cdot\frac{1}{n}
> && \text{(each index is equally likely)}\\
> &= \frac{1}{n}\sum_{i=1}^n{g\mathopen{}\left(x_i\right)\mathclose{}}
> && \text{(move the constant factor)}
> \end{aligned}
> \tag{4}$$

> **NOTE:**
>
> **Theorem 1 (The plug-in estimate of an expectation is a sample average)** Let $g$ be a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function), and let $\theta= {\mathbb{E}\mathopen{}\left[{g\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$, where $X$ has the [population distribution](exploratory-descriptive.llms.md#def-population-distribution). The [plug-in estimate](#def-plug-in-estimate) of $\theta$ from [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$ is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the values of $g$:
>
> $$\hat{\theta}= \frac{1}{n}\sum_{i=1}^n{g\mathopen{}\left(x_i\right)\mathclose{}}.
> \tag{5}$$
>
> Source: Wasserman [\[2, Theorem 7.9, p. 100\]](#ref-wasserman2004all).

> **NOTE:**
>
> *Proof*. Choose one of the $n$ [observations](exploratory-descriptive.llms.md#def-observation) [at random](https://morrison-lab.github.io/pds/probability-basics.html#def-random-choice). By [Definition: Empirical distribution](nonparametric-models.llms.md#def-empirical-distribution), its value has the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution). So the [plug-in estimate](#def-plug-in-estimate) is the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $g$ at the value of the chosen observation. [The expectation of a randomly chosen unit’s value is the average over the units](https://morrison-lab.github.io/pds/expectation.html#prp-population-mean-expectation). Here the units are the $n$ observations, and the value of unit $i$ is ${g\mathopen{}\left(x_i\right)\mathclose{}}$, so that average is $\frac{1}{n}\sum_{i=1}^n{g\mathopen{}\left(x_i\right)\mathclose{}}$.

> **NOTE:**
>
> **Example 3 (Plug-in estimates of a mean and a probability)** Two choices of the [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) in [Theorem 1](#thm-plug-in-expectation) give familiar [estimates](estimation.llms.md#def-estimate):
>
> - **[Mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation)**: with ${g\mathopen{}\left(x\right)\mathclose{}} = x$, the [plug-in estimate](#def-plug-in-estimate) of ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$ is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{x}}$.
> - **[Probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability)**: with ${g\mathopen{}\left(x\right)\mathclose{}} = \mathbb{1}_{x\in A}$, the plug-in estimate of ${\Pr\mathopen{}\left(X\in A\right)\mathclose{}}$ is the [proportion](exploratory-descriptive.llms.md#def-sample-proportion) of the [observations](exploratory-descriptive.llms.md#def-observation) that are in $A$.
>
> In [Example 1](#exm-chd-bmi) the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) is 0 or 1, so its mean is $\pi$, and both choices (with $A= {\mathopen{}\left\{1\right\}\mathclose{}}$) give $\hat{\pi}= {\bar{y}}$, which is $12/81$.

> **NOTE:**
>
> **Exercise 2 (Find the plug-in estimate of a variance)** Find the [plug-in estimate](#def-plug-in-estimate) of the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left(X- {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}}$ from [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$.

> **NOTE:**
>
> *Solution 2* (Find the plug-in estimate of a variance). A [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) uses the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) twice: once for the inner [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$, and once for the outer expectation. [Theorem 1](#thm-plug-in-expectation) covers both. Under the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution), the inner expectation is ${\bar{x}}$. So the outer expectation is that of ${\mathopen{}\left(X- {\bar{x}}\right)\mathclose{}}^{2}$, which is the [average](exploratory-descriptive.llms.md#def-sample-mean) of the [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) ${g\mathopen{}\left(x\right)\mathclose{}} = {\mathopen{}\left(x- {\bar{x}}\right)\mathclose{}}^{2}$ over the [sample](exploratory-descriptive.llms.md#def-sample), $\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}$.

> **NOTE:**
>
> **Corollary 1 (The plug-in estimate of a variance divides by the sample size)** The [plug-in estimate](#def-plug-in-estimate) of the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ from [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$ is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [deviations](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation) from the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{x}}$, divided by $n$:
>
> $$\hat{\sigma}^2= \frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i - {\bar{x}}\right)\mathclose{}}^2.
> \tag{6}$$
>
> Source: Wasserman [\[2, Example 7.11, pp. 100–101\]](#ref-wasserman2004all).

> **NOTE:**
>
> *Proof*. The [plug-in estimate](#def-plug-in-estimate) is the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution). [Theorem 1](#thm-plug-in-expectation) gives the two [expectations](https://morrison-lab.github.io/pds/expectation.html#def-expectation) in that variance: the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the empirical distribution is ${\bar{x}}$, and the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\mathopen{}\left(X- {\bar{x}}\right)\mathclose{}}^{2}$ under it is $\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}$.

> **NOTE:**
>
> **Example 4 (Two estimates of a variance)** Suppose the [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) are $4, 1, 7, 3$, as in [Example: Empirical distribution](nonparametric-models.llms.md#exm-empirical-distribution). The [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of their [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [deviations](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation) from their [mean](exploratory-descriptive.llms.md#def-sample-mean), ${\bar{x}}= 3.75$, is $18.75$. The [plug-in estimate](#def-plug-in-estimate) of the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) is $\hat{\sigma}^2= 18.75 / 4 \approx 4.69$. The [sample variance](exploratory-descriptive.llms.md#def-sample-variance) divides by $n- 1$ instead, and is $18.75 / 3 = 6.25$.
>
> As [Example: A biased estimator of the variance](estimation.llms.md#exm-biased-variance-mle) shows, the sample variance is [unbiased](estimation.llms.md#def-unbiased), and the [plug-in](#def-plug-in-estimate) [estimator](estimation.llms.md#def-estimator) has an [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) that is too small by $\sigma^2/ n$.

> **NOTE:**
>
> *Remark 3* (Assumptions behind a plug-in estimate). A [plug-in estimate](#def-plug-in-estimate) needs no model for the shape of the [population distribution](exploratory-descriptive.llms.md#def-population-distribution). It needs two conditions:
>
> - the [observations](exploratory-descriptive.llms.md#def-observation) are draws from the [population](exploratory-descriptive.llms.md#def-population) that the [estimand](estimation.llms.md#def-estimand) describes;
> - the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution) is close to the population distribution, in the features that the estimand uses.
>
> A larger [sample](exploratory-descriptive.llms.md#def-sample) helps with the second condition. For an [average](exploratory-descriptive.llms.md#def-sample-mean) of [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid) draws with a finite [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), [the estimator converges in probability to the estimand](https://morrison-lab.github.io/pds/limit-theorems.html#thm-wlln). A [plug-in](#def-plug-in-estimate) [estimator](estimation.llms.md#def-estimator) can still be [biased](estimation.llms.md#def-biased), as [Example: A biased estimator of the variance](estimation.llms.md#exm-biased-variance-mle) shows for the estimator in [Corollary 1](#cor-plug-in-variance).

## 2.2 The method of moments

> **NOTE:**
>
> **Definition 3 (Sample moment)** The $j$-th sample moment of [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$, for a [positive integer](https://morrison-lab.github.io/mcs/chapters/sets.html#def-positive-integer) $j$, is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of their $j$-th [powers](https://morrison-lab.github.io/mds/algebra-basics.html#def-power):
>
> $${\mathop{\hat{\mathbb{E}}}\nolimits\mathopen{}\left[X^j\right]\mathclose{}} \stackrel{\text{def}}{=}\frac{1}{n}\sum_{i=1}^nx_i^j.
> \tag{7}$$
>
> Source: Casella and Berger [\[1, Sec. 7.2.1, p. 312\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Example 5 (Sample moments of four numbers)** For the [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $4, 1, 7, 3$, the first two [sample moments](#def-sample-moment) are
>
> $$\begin{aligned}
> {\mathop{\hat{\mathbb{E}}}\nolimits\mathopen{}\left[X\right]\mathclose{}}
> &= \frac{4 + 1 + 7 + 3}{4}\\
> &= 3.75,\\
> {\mathop{\hat{\mathbb{E}}}\nolimits\mathopen{}\left[X^2\right]\mathclose{}}
> &= \frac{16 + 1 + 49 + 9}{4}\\
> &= 18.75.
> \end{aligned}
> \tag{8}$$
>
> These two [averages](exploratory-descriptive.llms.md#def-sample-mean) are also the [plug-in estimates](#def-plug-in-estimate) of the first two [raw moments](https://morrison-lab.github.io/pds/moments.html#def-moment), as [Theorem 1](#thm-plug-in-expectation) shows.

> **NOTE:**
>
> **Definition 4 (Method of moments)** Suppose that a model has $k$ unknown [parameters](exploratory-descriptive.llms.md#def-population-parameter), $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$. The **method of moments** [estimates](estimation.llms.md#def-estimate) them by the value $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ at which the model’s first $k$ [raw moments](https://morrison-lab.github.io/pds/moments.html#def-moment) equal the first $k$ [sample moments](#def-sample-moment):
>
> $$\mathbb{E}_{\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}\mathopen{}\left[X^j\right]\mathclose{} = {\mathop{\hat{\mathbb{E}}}\nolimits\mathopen{}\left[X^j\right]\mathclose{}},
> \quad j = 1, \ldots, k.
> \tag{9}$$
>
> Here $\mathbb{E}_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$ is the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) under the model with parameters $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$.
>
> Source: Casella and Berger [\[1, Sec. 7.2.1, pp. 312–313\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Example 6 (Method of moments for a Bernoulli probability)** The model in [Example 1](#exm-chd-bmi) has one parameter, $\pi$, so the [method of moments](#def-method-of-moments) uses one equation. [The mean of a Bernoulli variable is its probability of success](https://morrison-lab.github.io/pds/expectation.html#thm-bernoulli-mean), so the first [raw moment](https://morrison-lab.github.io/pds/moments.html#def-moment) is $\pi$. The equation sets it equal to the first [sample moment](#def-sample-moment):
>
> $$\begin{aligned}
> \hat{\pi}&= {\bar{y}}\\
> &= 12/81.
> \end{aligned}
> \tag{10}$$

> **NOTE:**
>
> *Remark 4* (Assumptions behind the method of moments). The [method of moments](#def-method-of-moments) assumes that:
>
> - the [observations](exploratory-descriptive.llms.md#def-observation) are [identically distributed](https://morrison-lab.github.io/pds/independence.html#def-ident);
> - the model’s [formulas](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) for its first $k$ [moments](https://morrison-lab.github.io/pds/moments.html#def-moment) are correct;
> - those moments determine the [parameters](exploratory-descriptive.llms.md#def-population-parameter).
>
> It does not use the rest of the model’s shape. So it needs less than [maximum likelihood](intro-MLEs.llms.md#def-mle) does, but it can waste information that the shape holds. It can also give an impossible answer, outside the [parameter space](bayesian-inference.llms.md#def-parameter-space).

# 3 Optimizing a criterion

## 3.1 Maximum likelihood

Some strategies score each possible value of the parameter and choose the value with the best score. [Maximum likelihood](intro-MLEs.llms.md#def-mle) scores a value by the [likelihood](intro-MLEs.llms.md#def-lik) of the observed data. The [maximum likelihood page](intro-MLEs.llms.md) covers this strategy in detail.

> **NOTE:**
>
> **Example 7 (Maximum likelihood estimate of a Bernoulli probability)** In [Example 1](#exm-chd-bmi), the [likelihood](intro-MLEs.llms.md#def-lik) of $\pi$ is
>
> $${\mathcal{L}\mathopen{}\left(\pi\right)\mathclose{}} = \pi^{12} \mathopen{}\left(1 - \pi\right)\mathclose{}^{69}.
> \tag{11}$$
>
> As [Theorem: Maximum likelihood estimate of a binary sample](mle-models.llms.md#thm-bernoulli-mle) shows, the likelihood is largest at the [sample mean](exploratory-descriptive.llms.md#def-sample-mean). So the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) is $\hat{\pi}= {\bar{y}}$, which is $12/81$, where the curve in [Figure 1](#fig-ml-chd) peaks.
>
> > **NOTE:**
> >
> > Show the plotting code
> >
> > ``` downlit
> > likelihood_grid <- seq(
> >   from = 0.001,
> >   to = 0.4,
> >   by = 0.001
> > )
> >
> > chd_likelihood <- tibble::tibble(prob = likelihood_grid) |>
> >   dplyr::mutate(
> >     likelihood = stats::dbinom(
> >       x = high_bmi$chd_events,
> >       size = high_bmi$men,
> >       prob = prob
> >     ),
> >     relative = likelihood / max(likelihood)
> >   ) |>
> >   labelled::set_variable_labels(
> >     prob = "Probability of CHD",
> >     relative = "Likelihood / largest likelihood"
> >   )
> >
> > chd_likelihood |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = prob,
> >     y = relative
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(
> >     xintercept = chd_proportion,
> >     linetype = "dashed"
> >   )
> > ```
> >
> > [![A curve of the likelihood, divided by its largest value, against the probability of heart disease from 0 to 0.4. It has one peak, marked by a dashed vertical line near 0.15, and is close to zero below 0.05 and above 0.3.](constructing-estimators_files/figure-revealjs/ml-chd-1.png)](constructing-estimators_files/figure-revealjs/ml-chd-1.png "Figure 1: The likelihood of the probability of heart disease among men with a body mass index above 30,  divided by its largest value. The dashed line marks the maximum likelihood estimate. ")
> >
> > Figure 1: The [likelihood](intro-MLEs.llms.md#def-lik) of the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of heart disease among men with a [body mass index](https://en.wikipedia.org/wiki/Body_mass_index) above 30, divided by its largest value. The dashed line marks the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle).

> **NOTE:**
>
> *Remark 5* (Assumptions behind maximum likelihood). [Maximum likelihood](intro-MLEs.llms.md#def-mle) assumes a model for the whole [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of the data, up to its [parameters](exploratory-descriptive.llms.md#def-population-parameter). In return, it uses all of the information that the model says the data hold. When the model is correct, and under regularity conditions, [the maximum likelihood estimator is approximately Gaussian around the true value in large samples](intro-MLEs.llms.md#thm-dist-mle).
>
> In [Example 1](#exm-chd-bmi) the shape cannot be wrong, because every distribution on the values 0 and 1 is a [Bernoulli distribution](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli). A model for a [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) is a stronger assumption, which can be wrong.

## 3.2 Loss minimization

> **NOTE:**
>
> **Definition 5 (M-estimate)** Let ${L\mathopen{}\left(x, \theta\right)\mathclose{}}$ be a [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) that scores the parameter value $\theta$ on an [observation](exploratory-descriptive.llms.md#def-observation) $x$, where a smaller number is better. Often $L$ is a [loss function](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function). An **M-estimate** of $\theta$ is a value that [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) the [average](exploratory-descriptive.llms.md#def-sample-mean) of $L$ over the [sample](exploratory-descriptive.llms.md#def-sample):
>
> $$\hat{\theta}\in \arg \min_{\theta} \frac{1}{n}\sum_{i=1}^n{L\mathopen{}\left(x_i, \theta\right)\mathclose{}}.
> \tag{12}$$
>
> Its [estimand](estimation.llms.md#def-estimand) is the value that minimizes the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\mathbb{E}\mathopen{}\left[{L\mathopen{}\left(X, \theta\right)\mathclose{}}\right]\mathclose{}}$.
>
> Source: Wikipedia contributors [\[3\]](#ref-wikipedia_m_estimator).

> **NOTE:**
>
> **Example 8 (Average squared error for a Bernoulli probability)** In [Example 1](#exm-chd-bmi), use the [squared error loss](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) ${L\mathopen{}\left(y, \pi\right)\mathclose{}} = {\mathopen{}\left(y- \pi\right)\mathclose{}}^{2}$. [Figure 2](#fig-average-loss) shows the [average](exploratory-descriptive.llms.md#def-sample-mean) [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) of each value of $\pi$. The curve is lowest at the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) $12/81$, so the sample proportion is the [M-estimate](#def-m-estimate).
>
> > **NOTE:**
> >
> > Show the plotting code
> >
> > ``` downlit
> > loss_grid <- seq(
> >   from = 0,
> >   to = 1,
> >   by = 0.005
> > )
> >
> > average_loss <- tibble::tibble(prob = loss_grid) |>
> >   dplyr::mutate(
> >     loss = chd_proportion * (1 - prob)^2 + (1 - chd_proportion) * prob^2
> >   ) |>
> >   labelled::set_variable_labels(
> >     prob = "Probability of CHD",
> >     loss = "Average squared error"
> >   )
> >
> > average_loss |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = prob,
> >     y = loss
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(
> >     xintercept = chd_proportion,
> >     linetype = "dashed"
> >   ) +
> >   ggplot2::expand_limits(y = 0)
> > ```
> >
> > [![A curve of average squared error against the probability of heart disease. It falls slightly from about 0.15 at probability 0 to its lowest point, marked by a dashed vertical line near 0.15, and then rises to about 0.85 at probability 1.](constructing-estimators_files/figure-revealjs/average-loss-1.png)](constructing-estimators_files/figure-revealjs/average-loss-1.png "Figure 2: The average squared error of each value of the probability of heart disease, over the men with a body mass index above 30. The dashed line marks the sample proportion.")
> >
> > Figure 2: The [average](exploratory-descriptive.llms.md#def-sample-mean) [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) of each value of the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of heart disease, over the men with a [body mass index](https://en.wikipedia.org/wiki/Body_mass_index) above 30. The dashed line marks the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion).

> **NOTE:**
>
> **Exercise 3 (Minimize the average squared error)** Find the value of $\mu$ that [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) the [average](exploratory-descriptive.llms.md#def-sample-mean) [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) $\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2}$ by setting its [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) to zero.

> **NOTE:**
>
> *Solution 3* (Minimize the average squared error). The chain rule needs the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the term inside the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square), $x_i- \mu$:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mu} \mathopen{}\left(x_i- \mu\right)\mathclose{}
> &= \frac{\partial}{\partial \mu} x_i- \frac{\partial}{\partial \mu} \mu
> && \text{(derivative of a difference)}\\
> &= 0 - \frac{\partial}{\partial \mu} \mu
> && \text{($x_i$ does not depend on $\mu$)}\\
> &= 0 - 1
> && \text{(derivative of the identity function)}\\
> &= -1
> && \text{(subtract)}
> \end{aligned}
> \tag{13}$$
>
> So the derivative of the [average](exploratory-descriptive.llms.md#def-sample-mean) [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) is
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mu} \frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2}
> &= \frac{1}{n}\sum_{i=1}^n\frac{\partial}{\partial \mu} {\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2}
> && \text{(derivative of a sum)}\\
> &= \frac{1}{n}\sum_{i=1}^n2 \mathopen{}\left(x_i- \mu\right)\mathclose{} \cdot\frac{\partial}{\partial \mu} \mathopen{}\left(x_i- \mu\right)\mathclose{}
> && \text{(chain rule)}\\
> &= \frac{1}{n}\sum_{i=1}^n2 \mathopen{}\left(x_i- \mu\right)\mathclose{} \cdot\mathopen{}\left(-1\right)\mathclose{}
> && \text{(the derivative above)}\\
> &= -2 \cdot\frac{1}{n}\sum_{i=1}^n\mathopen{}\left(x_i- \mu\right)\mathclose{}
> && \text{(move the constant factor)}\\
> &= -2 \mathopen{}\left(\frac{1}{n}\sum_{i=1}^nx_i- \frac{1}{n}\sum_{i=1}^n\mu\right)\mathclose{}
> && \text{(split the sum)}\\
> &= -2 \mathopen{}\left({\bar{x}}- \frac{1}{n}\sum_{i=1}^n\mu\right)\mathclose{}
> && \text{(definition of the sample mean)}\\
> &= -2 \mathopen{}\left({\bar{x}}- \mu\right)\mathclose{}
> && \text{(the average of $n$ copies of $\mu$ is $\mu$)}
> \end{aligned}
> \tag{14}$$
>
> The [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) is zero only at $\mu= {\bar{x}}$. It is negative for smaller $\mu$ and positive for larger $\mu$, so the [average](exploratory-descriptive.llms.md#def-sample-mean) [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) is smallest at ${\bar{x}}$.

> **NOTE:**
>
> **Theorem 2 (The sample mean minimizes the average squared error)** For [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $x_1, \ldots, x_n$, the only [M-estimate](#def-m-estimate) under [squared error loss](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{x}}$:
>
> $$\arg \min_{\mu} \frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2} = {\mathopen{}\left\{{\bar{x}}\right\}\mathclose{}}.
> \tag{15}$$

> **NOTE:**
>
> *Proof*. An [average](exploratory-descriptive.llms.md#def-sample-mean) [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) is the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\mathopen{}\left(X- \mu\right)\mathclose{}}^{2}$ when $X$ has the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution), [because the expectation of a function under that distribution is its sample average](#thm-plug-in-expectation). [The mean of a distribution is the one constant that minimizes the expected squared error](https://morrison-lab.github.io/pds/loss-risk.html#cor-best-constant). The mean of the empirical distribution is ${\bar{x}}$.

> **NOTE:**
>
> **Example 9 (Two candidates for a center)** For the [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) $4, 1, 7, 3$, the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) is $3.75$, and the [sample median](exploratory-descriptive.llms.md#def-sample-median) is $3.5$. Their [average](exploratory-descriptive.llms.md#def-sample-mean) [squared errors](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) are $18.75 / 4 = 4.6875$ and $19 / 4 = 4.75$. The mean has the smaller one, as [Theorem 2](#thm-squared-error-mean) says that it must.

> **NOTE:**
>
> *Remark 6* (Familiar estimates that minimize an average). Several [estimates](estimation.llms.md#def-estimate) are [M-estimates](#def-m-estimate), or minimize an [average](exploratory-descriptive.llms.md#def-sample-mean) in the same way:
>
> - **[Ordinary least squares](correlation-regression.llms.md#def-ols)** uses the [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) of a regression model’s [prediction](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction).
> - **The [sample median](exploratory-descriptive.llms.md#def-sample-median)** [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) the average [absolute error loss](https://morrison-lab.github.io/pds/loss-risk.html#def-absolute-error-loss).
> - **[Maximum likelihood](intro-MLEs.llms.md#def-mle)** for [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid) [observations](exploratory-descriptive.llms.md#def-observation) minimizes the average of $-\log {\mathbb{p}_{\theta}\mathopen{}\left(x_i\right)\mathclose{}}$, where $\mathbb{p}_{\theta}$ is the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) or [mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) that the model gives at the parameter value $\theta$.
> - A trained prediction model is often the one with the smallest [empirical risk](model-validation.llms.md#def-empirical-risk).

> **NOTE:**
>
> *Remark 7* (Assumptions behind loss minimization). An [M-estimate](#def-m-estimate) assumes that the [observations](exploratory-descriptive.llms.md#def-observation) are draws from the [population](exploratory-descriptive.llms.md#def-population) that the [risk](https://morrison-lab.github.io/pds/loss-risk.html#def-risk) describes, and that the [average](exploratory-descriptive.llms.md#def-sample-mean) [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) is close to the risk near its [minimum](https://morrison-lab.github.io/mds/algebra-basics.html#def-minimum). It does not need a model for the whole [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution).
>
> The loss decides what is [estimated](estimation.llms.md#def-estimate): [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) leads to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean), and absolute error leads to the [sample median](exploratory-descriptive.llms.md#def-sample-median). So choose the loss from the question, before looking at the answer that it gives.

## 3.3 Penalized estimates

> **NOTE:**
>
> **Definition 6 (Penalty)** A **penalty** is a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) $J$ that gives each parameter value $\theta$ a [nonnegative number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) ${J\mathopen{}\left(\theta\right)\mathclose{}}$, which is larger for values that we want to avoid.
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_regularization_mathematics).

> **NOTE:**
>
> **Example 10 (A penalty on distance from one half)** Suppose that we doubt [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) far from one half. The [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [distance](https://morrison-lab.github.io/mds/algebra-basics.html#def-unsigned-difference) from one half is a [penalty](#def-penalty), ${J\mathopen{}\left(\pi\right)\mathclose{}} = {\mathopen{}\left(\pi- 0.5\right)\mathclose{}}^{2}$. It is zero at $\pi= 0.5$, and it grows to $0.25$ at $\pi= 0$ and at $\pi= 1$.

> **NOTE:**
>
> **Definition 7 (Penalized estimate)** Let ${L\mathopen{}\left(x, \theta\right)\mathclose{}}$ be a [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) that scores the parameter value $\theta$ on an [observation](exploratory-descriptive.llms.md#def-observation) $x$, as for an [M-estimate](#def-m-estimate). Let $J$ be a [penalty](#def-penalty), and let $\lambda$ be a [nonnegative number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers), the weight of the penalty. A **penalized estimate** of $\theta$ is a value that [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) the [average](exploratory-descriptive.llms.md#def-sample-mean) of $L$ over the [sample](exploratory-descriptive.llms.md#def-sample) plus the weighted penalty:
>
> $$\hat{\theta}\in \arg \min_{\theta} \mathopen{}\left\{\frac{1}{n}\sum_{i=1}^n{L\mathopen{}\left(x_i, \theta\right)\mathclose{}} + \lambda\cdot{J\mathopen{}\left(\theta\right)\mathclose{}}\right\}\mathclose{}.
> \tag{16}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_regularization_mathematics).

> **NOTE:**
>
> **Example 11 (A penalized average squared error)** In [Example 1](#exm-chd-bmi), use [squared error loss](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) and the [penalty](#def-penalty) in [Example 10](#exm-penalty). The [penalized estimate](#def-penalized-estimate) of $\pi$ [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer)
>
> $$\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(y_i- \pi\right)\mathclose{}}^{2} + \lambda\cdot{\mathopen{}\left(\pi- 0.5\right)\mathclose{}}^{2}.
> \tag{17}$$
>
> With $\lambda= 0$, it is the [M-estimate](#def-m-estimate), $12/81$. As $\lambda$ grows, the second term matters more, and the [estimate](estimation.llms.md#def-estimate) moves toward $0.5$.

> **NOTE:**
>
> **Exercise 4 (Minimize a penalized average squared error)** Penalize the [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [distance](https://morrison-lab.github.io/mds/algebra-basics.html#def-unsigned-difference) between a candidate [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ and a value $\mu_0$ that you choose in advance.
>
> Find the value $\hat{\mu}$ that [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer)
>
> $$\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2} + \lambda\cdot{\mathopen{}\left(\mu- \mu_0\right)\mathclose{}}^{2}.
> \tag{18}$$

> **NOTE:**
>
> *Solution 4* (Minimize a penalized average squared error). [Differentiate](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) with respect to $\mu$:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mu} \mathopen{}\left\{\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2} + \lambda\cdot{\mathopen{}\left(\mu- \mu_0\right)\mathclose{}}^{2}\right\}\mathclose{}
> &= \frac{\partial}{\partial \mu} \frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2} + \lambda\cdot\frac{\partial}{\partial \mu} {\mathopen{}\left(\mu- \mu_0\right)\mathclose{}}^{2}
> && \text{(derivative of a sum)}\\
> &= -2 \mathopen{}\left({\bar{x}}- \mu\right)\mathclose{} + \lambda\cdot\frac{\partial}{\partial \mu} {\mathopen{}\left(\mu- \mu_0\right)\mathclose{}}^{2}
> && \text{(derivative of the average squared error)}\\
> &= -2 \mathopen{}\left({\bar{x}}- \mu\right)\mathclose{} + 2 \lambda\mathopen{}\left(\mu- \mu_0\right)\mathclose{}
> && \text{(chain rule; $\mu- \mu_0$ has derivative 1)}
> \end{aligned}
> \tag{19}$$
>
> [Solution 3](#sol-squared-error-mean) works out the second step. Set the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) to zero at $\hat{\mu}$:
>
> $$\begin{aligned}
> -2 \mathopen{}\left({\bar{x}}- \hat{\mu}\right)\mathclose{} + 2 \lambda\mathopen{}\left(\hat{\mu}- \mu_0\right)\mathclose{} &= 0\\
> -\mathopen{}\left({\bar{x}}- \hat{\mu}\right)\mathclose{} + \lambda\mathopen{}\left(\hat{\mu}- \mu_0\right)\mathclose{} &= 0
> && \text{(divide both sides by 2)}\\
> -{\bar{x}}+ \hat{\mu}+ \lambda\hat{\mu}- \lambda\mu_0 &= 0
> && \text{(expand the products)}\\
> \hat{\mu}+ \lambda\hat{\mu}&= {\bar{x}}+ \lambda\mu_0
> && \text{(add ${\bar{x}}+ \lambda\mu_0$ to both sides)}\\
> \mathopen{}\left(1 + \lambda\right)\mathclose{} \hat{\mu}&= {\bar{x}}+ \lambda\mu_0
> && \text{(factor out $\hat{\mu}$)}\\
> \hat{\mu}&= \frac{{\bar{x}}+ \lambda\mu_0}{1 + \lambda}
> && \text{(divide both sides by $1 + \lambda$, which is positive)}
> \end{aligned}
> \tag{20}$$
>
> As a function of $\mu$, the derivative is a line with the positive [slope](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) $2 \mathopen{}\left(1 + \lambda\right)\mathclose{}$. So it is negative below $\hat{\mu}$ and positive above it, and the penalized average is smallest at $\hat{\mu}$.

> **NOTE:**
>
> **Theorem 3 (The penalized estimate of a mean is a weighted average of the sample mean and the chosen value)** Let $x_1, \ldots, x_n$ be [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization), let $\mu_0$ be a chosen value, and let the [penalty](#def-penalty) be the [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [distance](https://morrison-lab.github.io/mds/algebra-basics.html#def-unsigned-difference) ${J\mathopen{}\left(\mu\right)\mathclose{}} = {\mathopen{}\left(\mu- \mu_0\right)\mathclose{}}^{2}$. Under [squared error loss](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) with weight $\lambda$, there is one [penalized estimate](#def-penalized-estimate) $\hat{\mu}$. It is a [weighted average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-average) of the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{x}}$ and $\mu_0$:
>
> $$\hat{\mu}= \frac{{\bar{x}}+ \lambda\mu_0}{1 + \lambda}.
> \tag{21}$$

> **NOTE:**
>
> *Proof*. Let $X$ be a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with a two-part [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution). With [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $1 / \mathopen{}\left(1 + \lambda\right)\mathclose{}$ it is a draw from the [empirical distribution](nonparametric-models.llms.md#def-empirical-distribution) of the [sample](exploratory-descriptive.llms.md#def-sample), and with probability $\lambda/ \mathopen{}\left(1 + \lambda\right)\mathclose{}$ it is $\mu_0$. The [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\mathopen{}\left(X- \mu\right)\mathclose{}}^{2}$ is the penalized average divided by $1 + \lambda$:
>
> $${\mathbb{E}\mathopen{}\left[{\mathopen{}\left(X- \mu\right)\mathclose{}}^{2}\right]\mathclose{}}
> = \frac{1}{1 + \lambda} \mathopen{}\left\{\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2} + \lambda\cdot{\mathopen{}\left(\mu_0 - \mu\right)\mathclose{}}^{2}\right\}\mathclose{}.
> \tag{22}$$
>
> Dividing by a positive constant does not change where a function is smallest. [The mean of a distribution is the one constant that minimizes the expected squared error](https://morrison-lab.github.io/pds/loss-risk.html#cor-best-constant), and the mean of $X$ is $\mathopen{}\left({\bar{x}}+ \lambda\mu_0\right)\mathclose{} / \mathopen{}\left(1 + \lambda\right)\mathclose{}$.

> **NOTE:**
>
> **Example 12 (A penalty moves the estimated probability of heart disease)** In [Example 11](#exm-penalized-estimate), take $\lambda= 2/81$. [Theorem 3](#thm-penalized-mean) gives the [penalized estimate](#def-penalized-estimate):
>
> $$\begin{aligned}
> \hat{\pi}
> &= \frac{12/81 + (2/81) \cdot 0.5}{1 + 2/81}
> && \text{(weighted average of $12/81$ and $0.5$)}\\
> &= \frac{12 + 2 \cdot 0.5}{81 + 2}
> && \text{(multiply the numerator and the denominator by 81)}\\
> &= \frac{12 + 1}{81 + 2}
> && \text{(multiply)}\\
> &= \frac{13}{83}
> && \text{(add)}\\
> &\approx 0.157.
> && \text{(divide)}
> \end{aligned}
> \tag{23}$$
>
> It is a little closer to $0.5$ than the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion), $0.148$. [Figure 3](#fig-penalized-mean) shows that a larger $\lambda$ pulls the [estimate](estimation.llms.md#def-estimate) farther.
>
> > **NOTE:**
> >
> > Show the plotting code
> >
> > ``` downlit
> > penalty_grid <- seq(
> >   from = 0,
> >   to = 5,
> >   by = 0.05
> > )
> >
> > penalized_estimates <- tibble::tibble(penalty_weight = penalty_grid) |>
> >   dplyr::mutate(
> >     estimate = (chd_proportion + penalty_weight * 0.5) / (1 + penalty_weight)
> >   ) |>
> >   labelled::set_variable_labels(
> >     penalty_weight = "Weight of the penalty",
> >     estimate = "Estimated probability"
> >   )
> >
> > penalized_estimates |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = penalty_weight,
> >     y = estimate
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_hline(
> >     yintercept = 0.5,
> >     linetype = "dashed"
> >   ) +
> >   ggplot2::expand_limits(y = 0)
> > ```
> >
> > [![A rising curve of the penalized estimate against the penalty weight, from 0 to 5. It starts near 0.15 at weight 0, passes 0.32 at weight 1, and flattens as it nears a dashed horizontal line at 0.5.](constructing-estimators_files/figure-revealjs/penalized-mean-1.png)](constructing-estimators_files/figure-revealjs/penalized-mean-1.png "Figure 3: The penalized estimate of the probability of heart disease, for each weight \lambda of the penalty. The dashed line marks the chosen value, 0.5.")
> >
> > Figure 3: The [penalized estimate](#def-penalized-estimate) of the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of heart disease, for each weight $\lambda$ of the [penalty](#def-penalty). The dashed line marks the chosen value, $0.5$.

> **NOTE:**
>
> *Remark 8* (Familiar penalized estimates). Several common [estimates](estimation.llms.md#def-estimate) are [penalized estimates](#def-penalized-estimate) or close to one:
>
> - **[Ridge regression](https://morrison-lab.github.io/lds/chapters/regularization.html#def-ridge-regression)** adds a multiple of the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) [slopes](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) to the [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) of a [linear regression](correlation-regression.llms.md#def-linear-regression).
> - **[The lasso](https://morrison-lab.github.io/lds/chapters/lasso.html#def-lasso)** adds a multiple of the sum of the [absolute values](https://morrison-lab.github.io/mds/algebra-basics.html#def-absolute-value) of the slopes.
> - **[The maximum a posteriori estimate](bayesian-inference.llms.md#def-map)** [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) a criterion of the same form, except that its second term can be negative: it [adds the negative logarithm of a prior density to the negative log-likelihood](bayesian-inference.llms.md#cor-map-penalized).

> **NOTE:**
>
> *Remark 9* (Assumptions behind a penalized estimate). A [penalty](#def-penalty) usually makes an [estimator](estimation.llms.md#def-estimator) [biased](estimation.llms.md#def-biased) and reduces its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). In [Theorem 3](#thm-penalized-mean) with a large weight, the [estimate](estimation.llms.md#def-estimate) stays near $\mu_0$, even when the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is far from it. So a [penalized estimate](#def-penalized-estimate) assumes that the weight suits two features of the problem:
>
> - how far the truth may be from the values that the penalty favors;
> - how much the estimate would vary without the penalty.

# 4 Solving an estimating equation

> **NOTE:**
>
> **Definition 8 (Estimating equation)** Let $\psi$ be a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of a parameter value and an [observation](exploratory-descriptive.llms.md#def-observation). An **estimating equation** for $\theta$ sets the [sum of](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) $\psi$ over the [sample](exploratory-descriptive.llms.md#def-sample) to zero:
>
> $$\sum_{i=1}^n{\psi\mathopen{}\left(\hat{\theta} ; x_i\right)\mathclose{}} = 0.
> \tag{24}$$
>
> The [estimate](estimation.llms.md#def-estimate) $\hat{\theta}$ is a [solution of](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution) this equation.
>
> Sources: Wikipedia contributors [\[5\]](#ref-wikipedia_estimating_equations); Casella and Berger [\[1, Sec. 10.2.2, p. 485\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Example 13 (An estimating equation for a Bernoulli probability)** In [Example 1](#exm-chd-bmi), use the [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) ${\psi\mathopen{}\left(\pi ; y\right)\mathclose{}} = y- \pi$. Its [estimating equation](#def-estimating-equation) has one [solution](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution):
>
> $$\begin{aligned}
> \sum_{i=1}^n\mathopen{}\left(y_i- \hat{\pi}\right)\mathclose{} &= 0\\
> \sum_{i=1}^ny_i- n\hat{\pi}&= 0
> && \text{(split the sum)}\\
> \sum_{i=1}^ny_i&= n\hat{\pi}
> && \text{(add $n\hat{\pi}$ to both sides)}\\
> {\bar{y}}&= \hat{\pi}
> && \text{(divide both sides by $n$)}
> \end{aligned}
> \tag{25}$$
>
> So the [estimate](estimation.llms.md#def-estimate) is $\hat{\pi}= 12/81$, where the line in [Figure 4](#fig-estimating-equation) crosses zero.
>
> > **NOTE:**
> >
> > Show the plotting code
> >
> > ``` downlit
> > estimating_sums <- tibble::tribble(
> >   ~prob,
> >   0,
> >   0.4
> > ) |>
> >   dplyr::mutate(
> >     total = high_bmi$chd_events - high_bmi$men * prob
> >   ) |>
> >   labelled::set_variable_labels(
> >     prob = "Probability of CHD",
> >     total = "Sum of outcome minus probability"
> >   )
> >
> > estimating_sums |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = prob,
> >     y = total
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_hline(yintercept = 0) +
> >   ggplot2::geom_vline(
> >     xintercept = chd_proportion,
> >     linetype = "dashed"
> >   )
> > ```
> >
> > [![A straight line that falls from 12 at probability 0 to about minus 20 at probability 0.4. It crosses the horizontal line at zero where a dashed vertical line marks a probability near 0.15.](constructing-estimators_files/figure-revealjs/estimating-equation-1.png)](constructing-estimators_files/figure-revealjs/estimating-equation-1.png "Figure 4: The sum that the estimating equation sets to zero, at each value of the probability of heart disease. The dashed line marks the solution, which is the sample proportion.")
> >
> > Figure 4: The [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) that the [estimating equation](#def-estimating-equation) sets to zero, at each value of the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of heart disease. The dashed line marks the [solution](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution), which is the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion).

> **NOTE:**
>
> *Remark 10* (Other strategies as estimating equations). Three strategies on this page often lead to an [estimating equation](#def-estimating-equation):
>
> - **[Maximum likelihood](intro-MLEs.llms.md#def-mle)**: the [score equation](intro-MLEs.llms.md#def-score-equation), when the [observations](exploratory-descriptive.llms.md#def-observation) are [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), where $\psi$ is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of one observation’s [log-likelihood](intro-MLEs.llms.md#def-loglik).
> - **[The method of moments](#def-method-of-moments)**: with one parameter, ${\psi\mathopen{}\left(\theta ; x\right)\mathclose{}} = x- \mathbb{E}_{\theta}\mathopen{}\left[X\right]\mathclose{}$.
> - **[Loss minimization](#def-m-estimate)**: with a [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) that has a derivative, ${\psi\mathopen{}\left(\theta ; x\right)\mathclose{}} = \frac{\partial}{\partial \theta} {L\mathopen{}\left(x, \theta\right)\mathclose{}}$.
>
> An equation that comes from setting a derivative to zero can also have [solutions](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution) that do not optimize the criterion, so check which solution is the [estimate](estimation.llms.md#def-estimate).

> **NOTE:**
>
> *Remark 11* (Assumption behind an estimating equation). An [estimating equation](#def-estimating-equation) assumes that the [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) $\psi$ that it sums has [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) zero at the true value of the parameter:
>
> $${\mathbb{E}\mathopen{}\left[{\psi\mathopen{}\left(\theta ; X\right)\mathclose{}}\right]\mathclose{}} = 0.
> \tag{26}$$
>
> [The score has expectation zero when the model is correct](intro-MLEs.llms.md#thm-score-mean-zero), under regularity conditions. The function $Y- \pi$ has expectation zero whenever the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) is $\pi$. So an estimating equation can rest on one feature of the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution), such as its mean, and leave the rest unspecified.

# 5 Using a prior distribution

> **NOTE:**
>
> **Definition 9 (Posterior mean)** Suppose that the parameter $\theta$ has a [prior distribution](bayesian-inference.llms.md#def-prior). The **posterior mean** of $\theta$ is the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) its [posterior distribution](bayesian-inference.llms.md#def-posterior), given the observed data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{Y}}\vphantom{Y}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$:
>
> $$\hat{\theta}\stackrel{\text{def}}{=}{{\mathbb{E}\mathopen{}\left[\theta \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{Y}}\vphantom{Y}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\right]\mathclose{}}}.
> \tag{27}$$
>
> It is an [estimate](estimation.llms.md#def-estimate) of $\theta$.
>
> Sources: Wikipedia contributors [\[6\]](#ref-wikipedia_bayes_estimator); Casella and Berger [\[1, Sec. 7.2.3, p. 324\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Example 14 (Posterior mean of a Bernoulli probability)** In [Example 1](#exm-chd-bmi), give $\pi$ the [uniform prior](bayesian-inference.llms.md#def-flat-prior), ${\operatorname{Beta}\mathopen{}\left(1, 1\right)\mathclose{}}$. The [sample](exploratory-descriptive.llms.md#def-sample) has 12 men who developed CHD and 69 who did not, so [the posterior distribution of](bayesian-inference.llms.md#exm-beta-bernoulli) $\pi$ is ${\operatorname{Beta}\mathopen{}\left(1 + 12, 1 + 69\right)\mathclose{}}$, or ${\operatorname{Beta}\mathopen{}\left(13, 70\right)\mathclose{}}$. [The mean of that distribution](https://morrison-lab.github.io/pds/beta-distribution.html#thm-beta-mean) is the [posterior mean](#def-posterior-mean):
>
> $$\begin{aligned}
> \hat{\pi}
> &= \frac{13}{13 + 70}
> && \text{(mean of a beta distribution)}\\
> &= \frac{13}{83}
> && \text{(add)}\\
> &\approx 0.157.
> && \text{(divide)}
> \end{aligned}
> \tag{28}$$
>
> The [posterior density](bayesian-inference.llms.md#def-posterior) peaks at a different value, the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) $12/81$, because [the maximum a posteriori estimate under a uniform prior is the maximum likelihood estimate](bayesian-inference.llms.md#exm-map-beta-bernoulli).

> **NOTE:**
>
> **Theorem 4 (The posterior mean of a Bernoulli probability is a penalized estimate)** Let $Y_1, \ldots, Y_n \ \sim_{\operatorname{iid}}\ \operatorname{Bernoulli}(\pi)$ given $\pi$, and let $\pi$ have the [prior distribution](bayesian-inference.llms.md#def-prior) ${\operatorname{Beta}\mathopen{}\left(\alpha, \beta\right)\mathclose{}}$, whose mean is $\pi_0 = \alpha/ (\alpha+ \beta)$. The [posterior mean](#def-posterior-mean) of $\pi$ is the [penalized estimate](#def-penalized-estimate) in [Theorem 3](#thm-penalized-mean) that pulls the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) ${\bar{y}}$ toward $\pi_0$ with weight $\lambda= (\alpha+ \beta) / n$:
>
> $${{\mathbb{E}\mathopen{}\left[\pi \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{Y}}\vphantom{Y}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\right]\mathclose{}}}
> = \frac{{\bar{y}}+ \lambda\pi_0}{1 + \lambda}.
> \tag{29}$$

> **NOTE:**
>
> *Proof*. A [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) of ${\bar{y}}$ corresponds to $n{\bar{y}}$ successes and $n- n{\bar{y}}$ failures. [The posterior distribution is](bayesian-inference.llms.md#exm-beta-bernoulli) ${\operatorname{Beta}\mathopen{}\left(\alpha+ n{\bar{y}},\; \beta+ n- n{\bar{y}}\right)\mathclose{}}$, whose two [parameters](exploratory-descriptive.llms.md#def-population-parameter) add up to $\alpha+ \beta+ n$.
>
> $$\begin{aligned}
> {{\mathbb{E}\mathopen{}\left[\pi \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{Y}}\vphantom{Y}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\right]\mathclose{}}}
> &= \frac{\alpha+ n{\bar{y}}}{\alpha+ \beta+ n}
> && \text{(mean of a beta distribution)}\\
> &= \frac{\alpha/ n+ {\bar{y}}}{(\alpha+ \beta) / n+ 1}
> && \text{(divide the numerator and the denominator by $n$)}\\
> &= \frac{\alpha/ n+ {\bar{y}}}{\lambda+ 1}
> && \text{(definition of $\lambda$)}\\
> &= \frac{\lambda\pi_0 + {\bar{y}}}{\lambda+ 1}
> && \text{($\lambda\pi_0 = \alpha/ n$)}
> \end{aligned}
> \tag{30}$$

> **NOTE:**
>
> **Example 15 (A uniform prior counts as two more observations)** The [uniform prior](bayesian-inference.llms.md#def-flat-prior) in [Example 14](#exm-posterior-mean) is ${\operatorname{Beta}\mathopen{}\left(1, 1\right)\mathclose{}}$, so its [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is $\pi_0 = 1/2$ and its weight is $\lambda= 2/81$. The chosen value and the weight in [Example 12](#exm-penalized-mean) are the same, which is why both examples give $13/83$. The [prior](bayesian-inference.llms.md#def-prior) acts as two more men, of whom one developed CHD.

> **NOTE:**
>
> *Remark 12* (Assumptions behind a Bayesian estimate). A Bayesian [estimate](estimation.llms.md#def-estimate) assumes a model for the whole [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of the data, as [maximum likelihood](intro-MLEs.llms.md#def-mle) does. It also needs a [prior distribution](bayesian-inference.llms.md#def-prior), and a different [prior](bayesian-inference.llms.md#def-prior) can give a different estimate. In [Theorem 4](#thm-posterior-mean-penalized) the weight of the prior is $(\alpha+ \beta) / n$, so the prior matters less in a larger [sample](exploratory-descriptive.llms.md#def-sample). The [section on priors](bayesian-inference.llms.md#sec-bayes-priors) covers the choice of a prior in detail.

# 6 Weighting the observations

> **NOTE:**
>
> **Definition 10 (Inclusion probability)** Number the units of a [population](exploratory-descriptive.llms.md#def-population) $1, \ldots, N$. Let $S_i= 1$ if a sampling design selects unit $i$, and let $S_i= 0$ otherwise. The **inclusion probability** of unit $i$ is the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that the design selects it:
>
> $${\pi_{i}} \stackrel{\text{def}}{=}{\Pr\mathopen{}\left(S_i= 1\right)\mathclose{}}.
> \tag{31}$$
>
> Source: Wikipedia contributors [\[7\]](#ref-wikipedia_sampling_probability).

> **NOTE:**
>
> **Example 16 (A design that selects more smokers)** Treat the men in the [Western Collaborative Group Study](data.llms.md#sec-wcgs-data) as a [population](exploratory-descriptive.llms.md#def-population). Suppose that a second study wants a [sample](exploratory-descriptive.llms.md#def-sample) of them that has many smokers. It selects each smoker with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.5$, and each other man with probability $0.05$, [independently](https://morrison-lab.github.io/pds/independence.html#def-indpt):
>
> Show the code
>
> ``` downlit
> wcgs_men <- rmb::wcgs |>
>   haven::as_factor() |>
>   dplyr::mutate(
>     chd = chd69 == "Yes",
>     inclusion = dplyr::if_else(
>       condition = smoke == "Yes",
>       true = 0.5,
>       false = 0.05
>     )
>   ) |>
>   dplyr::select(
>     smoke,
>     chd,
>     inclusion
>   )
>
> wcgs_design <- wcgs_men |>
>   dplyr::summarize(
>     .by = c("smoke", "inclusion"),
>     men = dplyr::n(),
>     chd_events = sum(chd)
>   )
> wcgs_design
> ```
>
> The [inclusion probability](#def-inclusion-probability) is ${\pi_{i}} = 0.5$ for a smoker and ${\pi_{i}} = 0.05$ for another man.

> **NOTE:**
>
> **Definition 11 (Horvitz–Thompson estimate)** Let $y_1, \ldots, y_N$ be the values of a variable for the $N$ units of a [population](exploratory-descriptive.llms.md#def-population), and let the [estimand](estimation.llms.md#def-estimand) be their [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu= \frac{1}{N}\sum_{i=1}^Ny_i$. Suppose that a design selects unit $i$ with the [inclusion probability](#def-inclusion-probability) ${\pi_{i}}$, which is known and positive. Let $s_i$ be the [observed value](https://morrison-lab.github.io/pds/random-variables.html#def-realization) of $S_i$. The **Horvitz–Thompson estimate** $\hat{\mu}$ is the [estimate](estimation.llms.md#def-estimate) of $\mu$ that multiplies the value of each selected unit by a fixed weight $\alpha_i$ and adds the products, with the weights that make its [estimator](estimation.llms.md#def-estimator) [unbiased](estimation.llms.md#def-unbiased) whatever the $N$ values are:
>
> $$\hat{\mu}\stackrel{\text{def}}{=}\sum_{i=1}^N\alpha_i\cdot s_i\cdot y_i,
> \quad \text{where } {\mathbb{E}\mathopen{}\left[\sum_{i=1}^N\alpha_i\cdot S_i\cdot y_i\right]\mathclose{}} = \mu
> \quad \forall y_1, \ldots, y_N.
> \tag{32}$$
>
> A unit that the design does not select has $s_i= 0$, so $\hat{\mu}$ does not use its value.
>
> Source: Wikipedia contributors [\[8\]](#ref-wikipedia_horvitz_thompson_estimator).

> **NOTE:**
>
> **Theorem 5 (The Horvitz–Thompson estimate divides each selected value by its inclusion probability)** If every [inclusion probability](#def-inclusion-probability) ${\pi_{i}}$ is known and positive, then the [Horvitz–Thompson estimate](#def-ipw-estimate) $\hat{\mu}$ of a [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ is
>
> $$\hat{\mu}= \frac{1}{N}\sum_{i=1}^N\frac{s_i\cdot y_i}{{\pi_{i}}}.
> \tag{33}$$
>
> Source: Wikipedia contributors [\[8\]](#ref-wikipedia_horvitz_thompson_estimator).

> **NOTE:**
>
> *Proof*. In [Definition 11](#def-ipw-estimate) each value $y_i$ is fixed, and only the selections $S_i$ are random. [The expectation of a Bernoulli variable is its probability of being 1](https://morrison-lab.github.io/pds/expectation.html#thm-bernoulli-mean), which for $S_i$ is ${\pi_{i}}$.
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\sum_{i=1}^N\alpha_i\cdot S_i\cdot y_i\right]\mathclose{}}
> &= \sum_{i=1}^N\alpha_i\cdot{\mathbb{E}\mathopen{}\left[S_i\right]\mathclose{}} \cdot y_i
> && \text{(linearity of expectation)}\\
> &= \sum_{i=1}^N\alpha_i\cdot{\pi_{i}} \cdot y_i
> && \text{(expectation of a Bernoulli variable)}
> \end{aligned}
> \tag{34}$$
>
> The definition requires this [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) to equal $\mu= \frac{1}{N}\sum_{i=1}^Ny_i$ for every list of values.
>
> - **Only one choice of weights can work.** Take the list in which unit $k$ has the value 1 and every other unit has the value 0. The sum is then $\alpha_k \cdot{\pi_{k}}$, and $\mu$ is $1 / N$. The unit $k$ is arbitrary, so every weight satisfies
>
>   $$\alpha_k = \frac{1}{N \cdot{\pi_{k}}}.
>   \tag{35}$$
>
> - **That choice works.** With these weights, $\alpha_i\cdot{\pi_{i}} = 1 / N$ for each unit, so the sum is $\frac{1}{N}\sum_{i=1}^Ny_i$ for every list of values.
>
> Substituting these weights into [Equation 32](#eq-def-ipw-estimate) gives [Equation 33](#eq-thm-ipw-estimate).

> **NOTE:**
>
> **Example 17 (A Horvitz–Thompson estimate from one sample)** Draw one [sample](exploratory-descriptive.llms.md#def-sample) with the design in [Example 16](#exm-inclusion-probability), and [estimate](estimation.llms.md#def-estimate) the proportion of the [population](exploratory-descriptive.llms.md#def-population) that developed CHD:
>
> Show the code
>
> ``` downlit
> set.seed(1)
>
> one_sample <- wcgs_men |>
>   dplyr::mutate(
>     selected = stats::rbinom(
>       n = dplyr::n(),
>       size = 1,
>       prob = inclusion
>     )
>   ) |>
>   dplyr::filter(selected == 1) |>
>   dplyr::summarize(
>     .by = c("smoke", "inclusion"),
>     men = dplyr::n(),
>     chd_events = sum(chd)
>   ) |>
>   dplyr::arrange(smoke)
> one_sample
> ```
>
> Each selected smoker stands for $1 / 0.5 = 2$ men in the population, and each other selected man stands for $1 / 0.05 = 20$ men. So, by [Theorem 5](#thm-ipw-estimate), the [Horvitz–Thompson estimate](#def-ipw-estimate) is
>
> $$\begin{aligned}
> \hat{\mu}
> &= \frac{2 \cdot 80 + 20 \cdot 5}{3154}
> && \text{(weight each man who developed CHD)}\\
> &= \frac{160 + 100}{3154}
> && \text{(multiply)}\\
> &= \frac{260}{3154}
> && \text{(add)}\\
> &\approx 0.082.
> && \text{(divide)}
> \end{aligned}
> \tag{36}$$
>
> The [proportion of the sample](exploratory-descriptive.llms.md#def-sample-proportion) that developed CHD, without weights, is $0.107$. The proportion of the population is $0.081$. Another sample would give other values.

> **NOTE:**
>
> **Example 18 (Weighting corrects a sample with too many smokers)** [Figure 5](#fig-ipw-estimate) shows two [estimates](estimation.llms.md#def-estimate) from each of 1,000 [samples](exploratory-descriptive.llms.md#def-sample) drawn with the design in [Example 16](#exm-inclusion-probability). In the table of that example, $10.6\%$ of the smokers developed CHD, but only $5.9\%$ of the other men did, and the design selects too many smokers. So the unweighted [sample proportions](exploratory-descriptive.llms.md#def-sample-proportion) are too large: they center near $0.101$. The [Horvitz–Thompson estimates](#def-ipw-estimate) center at the proportion of the [population](exploratory-descriptive.llms.md#def-population), $0.081$. They also vary more, because each selected man who does not smoke stands for 20 men. Each bar is $0.005$ wide, which is narrow enough to separate the two centers and wide enough to give smooth shapes.
>
> > **NOTE:**
> >
> > Show the simulation code
> >
> > ``` downlit
> > set.seed(1)
> >
> > design_estimates <- tibble::tibble(draw = 1:1000) |>
> >   dplyr::cross_join(wcgs_men) |>
> >   dplyr::mutate(
> >     selected = stats::rbinom(
> >       n = dplyr::n(),
> >       size = 1,
> >       prob = inclusion
> >     ),
> >     selected_event = selected * chd,
> >     weighted_event = selected_event / inclusion
> >   ) |>
> >   dplyr::summarize(
> >     .by = "draw",
> >     `Unweighted proportion` = sum(selected_event) / sum(selected),
> >     `Horvitz-Thompson estimate` = mean(weighted_event)
> >   ) |>
> >   tidyr::pivot_longer(
> >     cols = !"draw",
> >     names_to = "method",
> >     values_to = "estimate"
> >   ) |>
> >   labelled::set_variable_labels(
> >     estimate = "Estimated probability of CHD"
> >   )
> >
> > design_estimates |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = estimate) +
> >   ggplot2::geom_histogram(
> >     binwidth = 0.005,
> >     boundary = 0
> >   ) +
> >   ggplot2::expand_limits(x = 0) +
> >   ggplot2::geom_vline(
> >     xintercept = chd_population,
> >     linetype = "dashed"
> >   ) +
> >   ggplot2::facet_wrap(
> >     facets = ggplot2::vars(method),
> >     ncol = 1
> >   )
> > ```
> >
> > [![Two histograms, one above the other, on one horizontal axis from 0 to about 0.13. The unweighted proportions pile up near 0.10, to the right of a dashed line at 0.08. The Horvitz-Thompson estimates are more spread out and are centered on the dashed line.](constructing-estimators_files/figure-revealjs/ipw-estimate-1.png)](constructing-estimators_files/figure-revealjs/ipw-estimate-1.png "Figure 5: Two estimates of the proportion of men who developed heart disease, from 1,000 simulated samples.  The dashed line marks the proportion in the population. ")
> >
> > Figure 5: Two [estimates](estimation.llms.md#def-estimate) of the proportion of men who developed heart disease, from 1,000 simulated [samples](exploratory-descriptive.llms.md#def-sample). The dashed line marks the proportion in the [population](exploratory-descriptive.llms.md#def-population).

> **NOTE:**
>
> *Remark 13* (Assumptions behind weighting). A [Horvitz–Thompson estimate](#def-ipw-estimate) needs no model for the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome). It assumes that every [inclusion probability](#def-inclusion-probability) is positive and known, and that the size of the [population](exploratory-descriptive.llms.md#def-population) is known. When the [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) are unknown, as when people choose whether to respond, a model has to [estimate](estimation.llms.md#def-estimate) them, and the estimate is only as good as that model. Even with known probabilities, a unit with a small inclusion probability gets a large weight, so a few units can dominate the estimate.

# 7 Comparing the strategies

## 7.1 Two estimators of a uniform maximum

> **NOTE:**
>
> **Theorem 6 (The method of moments estimate of a uniform maximum is twice the sample mean)** Let $x_1, \ldots, x_n$ be [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) of [independent](https://morrison-lab.github.io/pds/independence.html#def-iid) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on $[0, \theta]$, where the positive number $\theta$ is unknown. The [method of moments](#def-method-of-moments) [estimate](estimation.llms.md#def-estimate) $\hat{\theta}$ of $\theta$ is twice the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{x}}$:
>
> $$\hat{\theta}= 2 {\bar{x}}.
> \tag{37}$$

> **NOTE:**
>
> *Proof*. [The expectation of a uniform random variable is the midpoint of its interval](https://morrison-lab.github.io/pds/expectation.html#exm-expectation-uniform), $\theta/ 2$. This model has one parameter, so the [estimate](estimation.llms.md#def-estimate) sets the first [raw moment](https://morrison-lab.github.io/pds/moments.html#def-moment) equal to the first [sample moment](#def-sample-moment):
>
> $$\begin{aligned}
> \hat{\theta}/ 2 &= {\bar{x}}\\
> \hat{\theta}&= 2 {\bar{x}}
> && \text{(multiply both sides by 2)}
> \end{aligned}
> \tag{38}$$

> **NOTE:**
>
> **Example 19 (Method of moments estimate from four numbers)** Suppose that $1, 2, 3, 10$ are [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) from the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on $[0, \theta]$. Their [mean](exploratory-descriptive.llms.md#def-sample-mean) is ${\bar{x}}= 16 / 4$, or $4$. The [method of moments](#def-method-of-moments) [estimate](estimation.llms.md#def-estimate) is twice that, $\hat{\theta}= 8$. It is impossible, because the observed value $10$ is not in the [interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) $[0, 8]$.

> **NOTE:**
>
> **Theorem 7 (The maximum likelihood estimate of a uniform maximum is the largest observation)** Let $x_1, \ldots, x_n$ be [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) of [independent](https://morrison-lab.github.io/pds/independence.html#def-iid) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on $[0, \theta]$, where the positive number $\theta$ is unknown. Suppose that at least one observed value is positive. The [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of $\theta$ is the largest [order statistic](nonparametric-models.llms.md#def-order-statistics), $x_{(n)}$:
>
> $$\hat{\theta}= x_{(n)}.
> \tag{39}$$

> **NOTE:**
>
> *Proof*. Each [observation](exploratory-descriptive.llms.md#def-observation) has [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) $1 / \theta$ if it is in $[0, \theta]$, and density zero otherwise. The [likelihood](intro-MLEs.llms.md#def-lik) ${\mathcal{L}\mathopen{}\left(\theta\right)\mathclose{}}$ is the product of the $n$ densities.
>
> - **If** $\theta< x_{(n)}$, then the largest observation has density zero, so the likelihood is zero.
> - **If** $\theta\geq x_{(n)}$, then every density is $1 / \theta$, so the likelihood is $\theta^{-n}$. This number is positive, and it decreases as $\theta$ increases.
>
> So the likelihood is largest at the smallest value of $\theta$ that is at least $x_{(n)}$, which is $x_{(n)}$.

> **NOTE:**
>
> **Example 20 (Two strategies disagree about four numbers)** In [Example 19](#exm-uniform-moments), the largest [observed value](https://morrison-lab.github.io/pds/random-variables.html#def-realization) is $10$. So by [Theorem 7](#thm-uniform-ml), the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) is $\hat{\theta}= 10$. The [method of moments](#def-method-of-moments) [estimate](estimation.llms.md#def-estimate) is $8$. [Figure 6](#fig-uniform-likelihood) shows that the [likelihood](intro-MLEs.llms.md#def-lik) of $8$ is zero.
>
> > **NOTE:**
> >
> > Show the plotting code
> >
> > ``` downlit
> > maximum_grid <- seq(
> >   from = 0.05,
> >   to = 20,
> >   by = 0.05
> > )
> >
> > uniform_likelihood <- tibble::tibble(maximum = maximum_grid) |>
> >   dplyr::mutate(
> >     possible = maximum >= 10,
> >     relative = possible * (10 / maximum)^4
> >   ) |>
> >   labelled::set_variable_labels(
> >     maximum = "Largest possible value",
> >     relative = "Likelihood / largest likelihood"
> >   )
> >
> > uniform_likelihood |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = maximum,
> >     y = relative,
> >     group = possible
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::expand_limits(x = 0) +
> >   ggplot2::geom_vline(
> >     xintercept = 8,
> >     linetype = "dotted"
> >   ) +
> >   ggplot2::geom_vline(
> >     xintercept = 10,
> >     linetype = "dashed"
> >   )
> > ```
> >
> > [![A curve of the likelihood, divided by its largest value, against the parameter from 0 to 20. It is zero below 10, jumps to 1 at 10, and then falls toward zero. A dotted vertical line marks 8 and a dashed vertical line marks 10.](constructing-estimators_files/figure-revealjs/uniform-likelihood-1.png)](constructing-estimators_files/figure-revealjs/uniform-likelihood-1.png "Figure 6: The likelihood of each value of \theta, divided by its largest value.  The dotted line marks the method of moments estimate, and the dashed line marks the maximum likelihood estimate. ")
> >
> > Figure 6: The [likelihood](intro-MLEs.llms.md#def-lik) of each value of $\theta$, divided by its largest value. The dotted line marks the [method of moments](#def-method-of-moments) [estimate](estimation.llms.md#def-estimate), and the dashed line marks the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle).

> **NOTE:**
>
> **Exercise 5 (Find the density of the largest of several uniform variables)** Let $X_1, \ldots, X_n$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-iid) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on $[0, \theta]$, and let $X_{(n)}$ be the largest of them.
>
> Find the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $X_{(n)}$.

> **NOTE:**
>
> *Solution 5* (Find the density of the largest of several uniform variables). Take a number $x\in [0, \theta]$. All $n$ variables are at most $x$ [if and only if](https://morrison-lab.github.io/mcs/chapters/propositional-logic.html#def-iff) the largest one is. So the [cumulative distribution function](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-cdf) of the largest variable is
>
> $$\begin{aligned}
> {\Pr\mathopen{}\left(X_{(n)} \leq x\right)\mathclose{}}
> &= \prod_{i=1}^n{\Pr\mathopen{}\left(X_i\leq x\right)\mathclose{}}
> && \text{(the variables are independent)}\\
> &= \mathopen{}\left(x/ \theta\right)\mathclose{}^{n}.
> && \text{(each variable is uniform on $[0, \theta]$)}
> \end{aligned}
> \tag{40}$$
>
> [The derivative of a cumulative distribution function is a density](https://morrison-lab.github.io/pds/cumulative-distributions.html#thm-cdf-derivative-is-density). So for $x\in [0, \theta]$ the density is
>
> $$\mathbb{p}_{X_{(n)}}(x) = \frac{nx^{n- 1}}{\theta^{n}}.
> \tag{41}$$
>
> It is zero elsewhere.

> **NOTE:**
>
> **Lemma 1 (The moments of the largest of several uniform variables are fractions of powers of the maximum)** Let $X_1, \ldots, X_n$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-iid) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on $[0, \theta]$, and let $j$ be a [positive integer](https://morrison-lab.github.io/mcs/chapters/sets.html#def-positive-integer). The $j$-th [raw moment](https://morrison-lab.github.io/pds/moments.html#def-moment) of the largest variable, $X_{(n)}$, is
>
> $${\mathbb{E}\mathopen{}\left[X_{(n)}^j\right]\mathclose{}} = \frac{n}{n+ j} \cdot\theta^j.
> \tag{42}$$
>
> Source: Casella and Berger [\[1, Example 7.3.13, p. 339\]](#ref-CaseBerg01) derives the first of these [moments](https://morrison-lab.github.io/pds/moments.html#def-moment).

> **NOTE:**
>
> *Proof*. [Independence](https://morrison-lab.github.io/pds/independence.html#def-iid) makes the [cumulative distribution function](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-cdf) of $X_{(n)}$ equal to $\mathopen{}\left(x/ \theta\right)\mathclose{}^{n}$ for $x\in [0, \theta]$, so its [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) there is $nx^{n- 1} / \theta^{n}$.
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[X_{(n)}^j\right]\mathclose{}}
> &= \int_0^{\theta} x^j \cdot\frac{nx^{n- 1}}{\theta^{n}} \, dx
> && \text{(expectation of a function of a random variable)}\\
> &= \frac{n}{\theta^{n}} \int_0^{\theta} x^j \cdot x^{n- 1} \, dx
> && \text{(move the constant factor)}\\
> &= \frac{n}{\theta^{n}} \int_0^{\theta} x^{n+ j - 1} \, dx
> && \text{(add the exponents)}\\
> &= \frac{n}{\theta^{n}} \cdot\frac{\theta^{n+ j}}{n+ j}
> && \text{(integral of a power)}\\
> &= \frac{n}{n+ j} \cdot\theta^j
> && \text{(subtract the exponents)}
> \end{aligned}
> \tag{43}$$

> **NOTE:**
>
> **Theorem 8 (The mean squared error of twice the sample mean is the squared maximum divided by three times the sample size)** Let $X_1, \ldots, X_n$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-iid) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on $[0, \theta]$. The [estimator](estimation.llms.md#def-estimator) $\hat{\theta}= 2 {\bar{X}}$ of $\theta$ has [mean squared error](estimation.llms.md#def-mse)
>
> $${\operatorname{pMSE}\mathopen{}\left(\hat{\theta}\right)\mathclose{}} = \frac{\theta^2}{3 n}.
> \tag{44}$$

> **NOTE:**
>
> *Proof*. For one variable, [Lemma 1](#lem-uniform-max-moments) gives the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\theta/ 2$, and it gives the second [moment](https://morrison-lab.github.io/pds/moments.html#def-moment) $\theta^2 / 3$. So the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of each variable is $\theta^2 / 3 - \mathopen{}\left(\theta/ 2\right)\mathclose{}^2$, which is $\theta^2 / 12$.
>
> [A sample mean of independent and identically distributed variables has their expectation, and their variance divided by](https://morrison-lab.github.io/pds/limit-theorems.html#cor-mean-iid-moments) $n$. So the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $2 {\bar{X}}$ is $\theta$, and $\hat{\theta}$ is [unbiased](estimation.llms.md#def-unbiased). [The mean squared error of an unbiased estimator is its variance](estimation.llms.md#thm-unbiased-props):
>
> $$\begin{aligned}
> {\operatorname{pMSE}\mathopen{}\left(\hat{\theta}\right)\mathclose{}}
> &= {\operatorname{Var}\mathopen{}\left(2 {\bar{X}}\right)\mathclose{}}
> && \text{(the estimator is unbiased)}\\
> &= 4 \cdot{\operatorname{Var}\mathopen{}\left({\bar{X}}\right)\mathclose{}}
> && \text{(variance of a constant multiple)}\\
> &= 4 \cdot\frac{\theta^2 / 12}{n}
> && \text{(variance of a sample mean)}\\
> &= \frac{\theta^2}{3 n}
> && \text{(simplify the fraction)}
> \end{aligned}
> \tag{45}$$

> **NOTE:**
>
> **Theorem 9 (The mean squared error of the largest observation is two over the product of the next two sample sizes, times the squared maximum)** Let $X_1, \ldots, X_n$ be [independent](https://morrison-lab.github.io/pds/independence.html#def-iid) [random variables](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on $[0, \theta]$. The [maximum likelihood estimator](intro-MLEs.llms.md#def-mle) $\hat{\theta}= X_{(n)}$ of $\theta$ has [mean squared error](estimation.llms.md#def-mse)
>
> $${\operatorname{pMSE}\mathopen{}\left(\hat{\theta}\right)\mathclose{}} = \frac{2 \theta^2}{(n+ 1)(n+ 2)}.
> \tag{46}$$

> **NOTE:**
>
> *Proof*. [The expanded mean squared error](estimation.llms.md#thm-mse-expand) needs two [moments](https://morrison-lab.github.io/pds/moments.html#def-moment), which come from [Lemma 1](#lem-uniform-max-moments):
>
> $$\begin{aligned}
> {\operatorname{pMSE}\mathopen{}\left(\hat{\theta}\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[\hat{\theta}^2\right]\mathclose{}} - 2 {\mathbb{E}\mathopen{}\left[\hat{\theta}\right]\mathclose{}} \theta+ \theta^2
> && \text{(expanded mean squared error)}\\
> &= \frac{n}{n+ 2} \theta^2 - \frac{2 n}{n+ 1} \theta^2 + \theta^2
> && \text{(moments of the largest variable)}\\
> &= \frac{n(n+ 1) - 2 n(n+ 2) + (n+ 1)(n+ 2)}{(n+ 1)(n+ 2)} \theta^2
> && \text{(common denominator)}\\
> &= \frac{n^2 + n- 2 n^2 - 4 n+ n^2 + 3 n+ 2}{(n+ 1)(n+ 2)} \theta^2
> && \text{(expand the products)}\\
> &= \frac{2 \theta^2}{(n+ 1)(n+ 2)}
> && \text{(add like terms)}
> \end{aligned}
> \tag{47}$$

> **NOTE:**
>
> **Example 21 (A biased estimator can be the more accurate one)** Compare the two [estimators](estimation.llms.md#def-estimator) of a uniform [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) when $\theta= 1$ and $n= 10$:
>
> - **[Method of moments](#def-method-of-moments)**: the estimator is [unbiased](estimation.llms.md#def-unbiased), and its [mean squared error](estimation.llms.md#def-mse) is $1/30 \approx 0.033$.
> - **[Maximum likelihood](intro-MLEs.llms.md#def-mle)**: the estimator is never above $\theta$, so it is too small on average. Its [bias](estimation.llms.md#def-bias) is $10/11 - 1 \approx -0.091$, but its mean squared error is only $2/132 \approx 0.015$.
>
> [Figure 7](#fig-uniform-mse) shows that the two estimators are equally accurate for one or two [observations](exploratory-descriptive.llms.md#def-observation), and that maximum likelihood is more accurate for the larger [samples](exploratory-descriptive.llms.md#def-sample).
>
> > **NOTE:**
> >
> > Show the plotting code
> >
> > ``` downlit
> > uniform_mse <- tibble::tibble(sample_size = 1:20) |>
> >   dplyr::mutate(
> >     `Method of moments` = 1 / (3 * sample_size),
> >     `Maximum likelihood` = 2 / ((sample_size + 1) * (sample_size + 2))
> >   ) |>
> >   tidyr::pivot_longer(
> >     cols = !"sample_size",
> >     names_to = "Strategy",
> >     values_to = "mse"
> >   ) |>
> >   labelled::set_variable_labels(
> >     sample_size = "Sample size",
> >     mse = "Mean squared error"
> >   )
> >
> > uniform_mse |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = sample_size,
> >     y = mse,
> >     color = Strategy,
> >     linetype = Strategy
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_point() +
> >   ggplot2::expand_limits(
> >     x = 0,
> >     y = 0
> >   ) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Two falling curves of mean squared error against sample size, from 1 to 20. They start together at 0.33 and are equal at sample size 2. After that the maximum likelihood curve is lower, and at sample size 20 it is near 0.004 while the method of moments curve is near 0.017.](constructing-estimators_files/figure-revealjs/uniform-mse-1.png)](constructing-estimators_files/figure-revealjs/uniform-mse-1.png "Figure 7: The mean squared error of the method of moments estimator and the maximum likelihood estimator of a uniform maximum \theta= 1. ")
> >
> > Figure 7: The [mean squared error](estimation.llms.md#def-mse) of the [method of moments](#def-method-of-moments) [estimator](estimation.llms.md#def-estimator) and the [maximum likelihood estimator](intro-MLEs.llms.md#def-mle) of a uniform [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) $\theta= 1$.

## 7.2 Summary of the strategies

[Table 1](#tbl-strategies) compares the strategies on this page. In [Example 1](#exm-chd-bmi) the strategies in the first five rows all give $12/81$, with [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) as the [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function). They agree because the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) variable is also its only parameter. A [penalty](#def-penalty) or a [prior distribution](bayesian-inference.llms.md#def-prior) moves the [estimate](estimation.llms.md#def-estimate) toward a chosen value. In other problems, or with another loss, the strategies can give different estimates, as in [Example 20](#exm-uniform-sample).

> **NOTE:**
>
> | Strategy | You supply | It assumes | Consider it when | Usual properties of the [estimator](estimation.llms.md#def-estimator) |
> |:---|:---|:---|:---|:---|
> | [Plug-in](#def-plug-in-estimate) | a [functional](https://morrison-lab.github.io/mcs/chapters/functions.html#def-functional) | draws from the target [population](exploratory-descriptive.llms.md#def-population) | the [estimand](estimation.llms.md#def-estimand) is a simple feature of the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) | often [consistent](estimator-properties.llms.md#def-consistent), and can be [biased](estimation.llms.md#def-biased) |
> | [Method of moments](#def-method-of-moments) | [formulas](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) for the model’s [moments](https://morrison-lab.github.io/pds/moments.html#def-moment) | correct moment formulas | you need a quick answer or a starting value | often consistent, and can give an impossible value |
> | [Maximum likelihood](intro-MLEs.llms.md#def-mle) | a model for the whole distribution | a correct model | you trust the model and want to use all of its information | consistent, and [approximately Gaussian in large samples, with the inverse information as its variance, under regularity conditions](intro-MLEs.llms.md#thm-dist-mle) |
> | [Loss minimization](#def-m-estimate) | a [loss function](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) | draws from the target population | you know the cost of each error, as in [prediction](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction) | often consistent for the value with the smallest [expected loss](https://morrison-lab.github.io/pds/loss-risk.html#def-risk) |
> | [Estimating equation](#def-estimating-equation) | a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) to [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) | [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) zero at the true value | you trust one feature of the model, such as its mean | often consistent |
> | [Penalized estimate](#def-penalized-estimate) | a loss, a penalty, and a weight | a weight that suits the problem | the estimate varies too much without a penalty | usually biased, with a smaller [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) |
> | [Posterior mean](#def-posterior-mean) | a model and a [prior distribution](bayesian-inference.llms.md#def-prior) | a correct model and a reasonable prior | you know something about the parameter before you see the data | usually biased toward the prior mean |
> | [Horvitz–Thompson estimate](#def-ipw-estimate) | the [inclusion probabilities](#def-inclusion-probability) | known, positive [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability), and a known population size | the design selects some units more often than others | [unbiased](estimation.llms.md#def-unbiased), and can vary a lot |
>
> Table 1: Eight [estimation strategies](#def-estimation-strategy).

> **NOTE:**
>
> - Casella and Berger [\[1, Sec. 7.2, pp. 312–329\]](#ref-CaseBerg01) covers methods of finding estimators.
> - Wasserman [\[2, Secs. 7.2 and 9.2, pp. 99–104 and 120–122\]](#ref-wasserman2004all) covers [plug-in](#def-plug-in-estimate) estimators and the [method of moments](#def-method-of-moments).
> - Hogg et al. [\[9, Sec. 6.4, pp. 264–276\]](#ref-hoggtanis2015) covers maximum likelihood and method of moments estimation.
> - Rice [\[10, Secs. 8.3–8.4, pp. 257–266\]](#ref-rice2007mathematical) covers parameter estimation and the method of moments.

# Definitions on this page

- [Definition 1 (Estimation strategy, method of estimation)](#def-estimation-strategy)
- [Definition 2 (Plug-in estimate)](#def-plug-in-estimate)
- [Definition 3 (Sample moment)](#def-sample-moment)
- [Definition 4 (Method of moments)](#def-method-of-moments)
- [Definition 5 (M-estimate)](#def-m-estimate)
- [Definition 6 (Penalty)](#def-penalty)
- [Definition 7 (Penalized estimate)](#def-penalized-estimate)
- [Definition 8 (Estimating equation)](#def-estimating-equation)
- [Definition 9 (Posterior mean)](#def-posterior-mean)
- [Definition 10 (Inclusion probability)](#def-inclusion-probability)
- [Definition 11 (Horvitz–Thompson estimate)](#def-ipw-estimate)

# References

\[1\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[2\]

L. Wasserman, *All of statistics: A concise course in statistical inference*. Springer, 2004. doi: [10.1007/978-0-387-21736-9](https://doi.org/10.1007/978-0-387-21736-9).

\[3\]

Wikipedia contributors, “M-estimator — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/M-estimator>

\[4\]

Wikipedia contributors, “Regularization (mathematics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Regularization_(mathematics)>

\[5\]

Wikipedia contributors, “Estimating equations — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Estimating_equations>

\[6\]

Wikipedia contributors, “Bayes estimator — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Bayes_estimator>

\[7\]

Wikipedia contributors, “Sampling probability — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Sampling_probability>

\[8\]

Wikipedia contributors, “Horvitz–Thompson estimator — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Horvitz%E2%80%93Thompson_estimator>

\[9\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[10\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

Back to top
