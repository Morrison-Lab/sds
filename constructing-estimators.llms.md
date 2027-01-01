# Constructing Estimators

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-31 16:21:25 (PST)

# 1 Estimation strategies

An [estimator](estimation.llms.md#def-estimator) can be any [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of the data, so its definition does not say where a good one comes from. Statisticians rarely invent an estimator for one problem. They apply a general strategy, which turns the problem into a [formula](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) or a computation.

> **NOTE:**
>
> **Definition 1 (Estimation strategy, method of estimation)** An **estimation strategy** $S$, or **method of estimation**, is a rule that takes a [set](https://morrison-lab.github.io/mcs/chapters/sets.html#def-set) $\mathcal{M}$ of possible [population distributions](exploratory-descriptive.llms.md#def-population-distribution) and an [estimand](estimation.llms.md#def-estimand) $\theta$, and returns an [estimator](estimation.llms.md#def-estimator) $\hat{\theta}$ of that estimand:
>
> $$S: \mathopen{}\left(\mathcal{M}, \theta\right)\mathclose{} \mapsto \hat{\theta}(\cdot).
> \tag{1}$$
>
> Some strategies also need a choice from you, such as a [loss function](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function). Each choice gives its own rule $S$.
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
> Let $y_i= 1$ if man $i$ developed CHD, and $y_i= 0$ otherwise. Model these [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) of $n= 81$ men as a [random sample](exploratory-descriptive.llms.md#def-random-sample) from a [population](exploratory-descriptive.llms.md#def-population) of similar men, $Y_1, \ldots, Y_n \ \sim_{\operatorname{iid}}\ \operatorname{Bernoulli}(\pi)$. The [estimand](estimation.llms.md#def-estimand) is $\pi$, the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) that a man from that population develops CHD.
>
> This page applies one [estimation strategy](#def-estimation-strategy) after another to this estimand. With [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) as the [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) for [loss minimization](#def-m-estimate), each strategy on this page turns out to choose the same [estimate](estimation.llms.md#def-estimate), the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion) $\hat{\pi}= 12/81 \approx 0.148$.

> **NOTE:**
>
> *Remark 1* (A formula for an estimate is a result, not its definition). An [estimation strategy](#def-estimation-strategy) defines an [estimate](estimation.llms.md#def-estimate) as the answer to a problem, such as finding the value that [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) an [average](exploratory-descriptive.llms.md#def-sample-mean). A [formula for](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) that answer needs a proof. Some of these problems have no such [formula](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression), and then a computer finds the estimate numerically.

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
> *Remark 2* (Assumptions behind a plug-in estimate). A [plug-in estimate](#def-plug-in-estimate) needs no model for the shape of the [population distribution](exploratory-descriptive.llms.md#def-population-distribution). It needs two conditions:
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
> *Remark 3* (Assumptions behind the method of moments). The [method of moments](#def-method-of-moments) assumes that:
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
> > [![A curve of the likelihood, divided by its largest value, against the probability of heart disease from 0 to 0.4. It has one peak, marked by a dashed vertical line near 0.15, and is close to zero below 0.05 and above 0.3.](constructing-estimators_files/figure-html/ml-chd-1.png)](constructing-estimators_files/figure-html/ml-chd-1.png "Figure 1: The likelihood of the probability of heart disease among men with a body mass index above 30,  divided by its largest value. The dashed line marks the maximum likelihood estimate. ")
> >
> > Figure 1: The [likelihood](intro-MLEs.llms.md#def-lik) of the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of heart disease among men with a [body mass index](https://en.wikipedia.org/wiki/Body_mass_index) above 30, divided by its largest value. The dashed line marks the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle).

> **NOTE:**
>
> *Remark 4* (Assumptions behind maximum likelihood). [Maximum likelihood](intro-MLEs.llms.md#def-mle) assumes a model for the whole [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) of the data, up to its [parameters](exploratory-descriptive.llms.md#def-population-parameter). In return, it uses all of the information that the model says the data hold. When the model is correct, and under regularity conditions, [the estimator is approximately Gaussian around the true value in large samples](intro-MLEs.llms.md#thm-dist-mle).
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
> > [![A curve of average squared error against the probability of heart disease. It falls slightly from about 0.15 at probability 0 to its lowest point, marked by a dashed vertical line near 0.15, and then rises to about 0.85 at probability 1.](constructing-estimators_files/figure-html/average-loss-1.png)](constructing-estimators_files/figure-html/average-loss-1.png "Figure 2: The average squared error of each value of the probability of heart disease, over the men with a body mass index above 30. The dashed line marks the sample proportion.")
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
> *Remark 5* (Familiar estimates that minimize an average). Several [estimates](estimation.llms.md#def-estimate) are [M-estimates](#def-m-estimate), or minimize an [average](exploratory-descriptive.llms.md#def-sample-mean) in the same way:
>
> - **[Ordinary least squares](correlation-regression.llms.md#def-ols)** uses the [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) of a regression model’s [prediction](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction).
> - **The [sample median](exploratory-descriptive.llms.md#def-sample-median)** [minimizes](https://morrison-lab.github.io/mds/algebra-basics.html#def-global-minimizer) the average [absolute error loss](https://morrison-lab.github.io/pds/loss-risk.html#def-absolute-error-loss).
> - **[Maximum likelihood](intro-MLEs.llms.md#def-mle)** for [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid) [observations](exploratory-descriptive.llms.md#def-observation) minimizes the average of $-\log {\mathbb{p}_{\theta}\mathopen{}\left(x_i\right)\mathclose{}}$, where $\mathbb{p}_{\theta}$ is the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) or [mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) that the model gives at the parameter value $\theta$.
> - A trained prediction model is often the one with the smallest [empirical risk](model-validation.llms.md#def-empirical-risk).

> **NOTE:**
>
> *Remark 6* (Assumptions behind loss minimization). An [M-estimate](#def-m-estimate) assumes that the [observations](exploratory-descriptive.llms.md#def-observation) are draws from the [population](exploratory-descriptive.llms.md#def-population) that the [risk](https://morrison-lab.github.io/pds/loss-risk.html#def-risk) describes, and that the [average](exploratory-descriptive.llms.md#def-sample-mean) [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) is close to the risk near its [minimum](https://morrison-lab.github.io/mds/algebra-basics.html#def-minimum). It does not need a model for the whole [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution).
>
> The loss decides what is [estimated](estimation.llms.md#def-estimate): [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) leads to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean), and absolute error leads to the [sample median](exploratory-descriptive.llms.md#def-sample-median). So choose the loss from the question, before looking at the answer that it gives.

# 4 Solving an estimating equation

> **NOTE:**
>
> **Definition 6 (Estimating equation)** Let $\psi$ be a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) of a parameter value and an [observation](exploratory-descriptive.llms.md#def-observation). An **estimating equation** for $\theta$ sets the [sum of](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) $\psi$ over the [sample](exploratory-descriptive.llms.md#def-sample) to zero:
>
> $$\sum_{i=1}^n{\psi\mathopen{}\left(\hat{\theta} ; x_i\right)\mathclose{}} = 0.
> \tag{16}$$
>
> The [estimate](estimation.llms.md#def-estimate) $\hat{\theta}$ is a [solution of](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution) this equation.
>
> Sources: Wikipedia contributors [\[4\]](#ref-wikipedia_estimating_equations); Casella and Berger [\[1, Sec. 10.2.2, p. 485\]](#ref-CaseBerg01).

> **NOTE:**
>
> **Example 10 (An estimating equation for a Bernoulli probability)** In [Example 1](#exm-chd-bmi), use the [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) ${\psi\mathopen{}\left(\pi ; y\right)\mathclose{}} = y- \pi$. Its [estimating equation](#def-estimating-equation) has one [solution](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution):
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
> \tag{17}$$
>
> So the [estimate](estimation.llms.md#def-estimate) is $\hat{\pi}= 12/81$, where the line in [Figure 3](#fig-estimating-equation) crosses zero.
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
> > [![A straight line that falls from 12 at probability 0 to about minus 20 at probability 0.4. It crosses the horizontal line at zero where a dashed vertical line marks a probability near 0.15.](constructing-estimators_files/figure-html/estimating-equation-1.png)](constructing-estimators_files/figure-html/estimating-equation-1.png "Figure 3: The sum that the estimating equation sets to zero, at each value of the probability of heart disease. The dashed line marks the solution, which is the sample proportion.")
> >
> > Figure 3: The [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) that the [estimating equation](#def-estimating-equation) sets to zero, at each value of the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of heart disease. The dashed line marks the [solution](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution), which is the [sample proportion](exploratory-descriptive.llms.md#def-sample-proportion).

> **NOTE:**
>
> *Remark 7* (Other strategies as estimating equations). Three strategies on this page often lead to an [estimating equation](#def-estimating-equation):
>
> - **[Maximum likelihood](intro-MLEs.llms.md#def-mle)**: the [score equation](intro-MLEs.llms.md#def-score-equation), when the [observations](exploratory-descriptive.llms.md#def-observation) are [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), where $\psi$ is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of one observation’s [log-likelihood](intro-MLEs.llms.md#def-loglik).
> - **[The method of moments](#def-method-of-moments)**: with one parameter, ${\psi\mathopen{}\left(\theta ; x\right)\mathclose{}} = x- \mathbb{E}_{\theta}\mathopen{}\left[X\right]\mathclose{}$.
> - **[Loss minimization](#def-m-estimate)**: with a [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) that has a derivative, ${\psi\mathopen{}\left(\theta ; x\right)\mathclose{}} = \frac{\partial}{\partial \theta} {L\mathopen{}\left(x, \theta\right)\mathclose{}}$.
>
> An equation that comes from setting a derivative to zero can also have [solutions](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution) that do not optimize the criterion, so check which solution is the [estimate](estimation.llms.md#def-estimate).

> **NOTE:**
>
> *Remark 8* (Assumption behind an estimating equation). An [estimating equation](#def-estimating-equation) assumes that the [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) $\psi$ that it sums has [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) zero at the true value of the parameter:
>
> $${\mathbb{E}\mathopen{}\left[{\psi\mathopen{}\left(\theta ; X\right)\mathclose{}}\right]\mathclose{}} = 0.
> \tag{18}$$
>
> [The score has expectation zero when the model is correct](intro-MLEs.llms.md#thm-score-mean-zero), under regularity conditions. The function $Y- \pi$ has expectation zero whenever the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) is $\pi$. So an estimating equation can rest on one feature of the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution), such as its mean, and leave the rest unspecified.

# 5 Comparing the strategies

[Table 1](#tbl-strategies) compares the strategies on this page. In [Example 1](#exm-chd-bmi) they all give $12/81$, with [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) as the [loss](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function). They agree because the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) variable is also its only parameter. In other problems, or with another loss, they can give different [estimates](estimation.llms.md#def-estimate).

> **NOTE:**
>
> | Strategy | You supply | It assumes | Consider it when |
> |:---|:---|:---|:---|
> | [Plug-in](#def-plug-in-estimate) | a [functional](https://morrison-lab.github.io/mcs/chapters/functions.html#def-functional) | draws from the target [population](exploratory-descriptive.llms.md#def-population) | the [estimand](estimation.llms.md#def-estimand) is a simple feature of the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) |
> | [Method of moments](#def-method-of-moments) | [formulas](https://morrison-lab.github.io/mcs/chapters/recurrences-growth.html#def-closed-form-expression) for the model’s [moments](https://morrison-lab.github.io/pds/moments.html#def-moment) | correct moment formulas | you need a quick answer or a starting value |
> | [Maximum likelihood](intro-MLEs.llms.md#def-mle) | a model for the whole distribution | a correct model | you trust the model and want to use all of its information |
> | [Loss minimization](#def-m-estimate) | a [loss function](https://morrison-lab.github.io/pds/loss-risk.html#def-loss-function) | draws from the target population | you know the cost of each error, as in [prediction](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction) |
> | [Estimating equation](#def-estimating-equation) | a [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function) to [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) | [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) zero at the true value | you trust one feature of the model, such as its mean |
>
> Table 1: Five [estimation strategies](#def-estimation-strategy).

> **NOTE:**
>
> - Casella and Berger [\[1, Sec. 7.2, pp. 312–329\]](#ref-CaseBerg01) covers methods of finding estimators.
> - Wasserman [\[2, Secs. 7.2 and 9.2, pp. 99–104 and 120–122\]](#ref-wasserman2004all) covers [plug-in](#def-plug-in-estimate) estimators and the [method of moments](#def-method-of-moments).
> - Hogg et al. [\[5, Sec. 6.4, pp. 264–276\]](#ref-hoggtanis2015) covers maximum likelihood and method of moments estimation.
> - Rice [\[6, Secs. 8.3–8.4, pp. 257–266\]](#ref-rice2007mathematical) covers parameter estimation and the method of moments.

# Definitions on this page

- [Definition 1 (Estimation strategy, method of estimation)](#def-estimation-strategy)
- [Definition 2 (Plug-in estimate)](#def-plug-in-estimate)
- [Definition 3 (Sample moment)](#def-sample-moment)
- [Definition 4 (Method of moments)](#def-method-of-moments)
- [Definition 5 (M-estimate)](#def-m-estimate)
- [Definition 6 (Estimating equation)](#def-estimating-equation)

# References

\[1\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[2\]

L. Wasserman, *All of statistics: A concise course in statistical inference*. Springer, 2004. doi: [10.1007/978-0-387-21736-9](https://doi.org/10.1007/978-0-387-21736-9).

\[3\]

Wikipedia contributors, “M-estimator — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/M-estimator>

\[4\]

Wikipedia contributors, “Estimating equations — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Estimating_equations>

\[5\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[6\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

Back to top
