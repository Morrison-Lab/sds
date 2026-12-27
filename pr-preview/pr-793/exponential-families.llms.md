# Exponential Families

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-26 17:40:01 (PST)

Many of the distributions in this course, such as the [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli), [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) and [Normal](https://morrison-lab.github.io/pds/random-variables.html#def-normal) distributions, share one algebraic form for their [probability mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) or [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf). Distributions with that form are called an [exponential family](#def-exponential-family), and they share properties that make estimation easier. This page defines the form and its [natural parameter](#def-natural-parameter), and checks the form for the [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson) on data.

# 1 The exponential family form

> **NOTE:**
>
> **Definition 1 (Exponential family)** Let $X$ be a random variable whose distribution depends on one parameter $\eta$, and let $\mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}$ be its [probability mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) or [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf). The distributions of $X$ form an **exponential family** if there are a nonnegative [function](https://morrison-lab.github.io/mcs/functions.html#def-function) $h$ and a function $T$ of $x$ alone, and a function $A$ of $\eta$ alone, such that
>
> $$\mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}
> = {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> \tag{1}$$
>
> for every value $x$ and every allowed $\eta$.

> **NOTE:**
>
> *Remark 1* (Source: Exponential family). Casella and Berger [\[1, Sec. 3.4\]](#ref-CaseBerg01), Eq. 3.4.1 write the family as a sum of $k$ terms inside the exponential, each a [function](https://morrison-lab.github.io/mcs/functions.html#def-function) of the parameter times a function of $x$; Dobson and Barnett [\[2, Sec. 3.2\]](#ref-dobson4e), Eq. 3.3 write it in the form ${\operatorname{exp}\mathopen{}\left\{a(y) b(\theta) + c(\theta) + d(y)\right\}\mathclose{}}$. [Equation 1](#eq-exponential-family) is the case of one term. It is Dobson and Barnett’s canonical form when ${T\mathopen{}\left(x\right)\mathclose{}} = x$, and the [natural parameter](#def-natural-parameter) $\eta$ plays the role of their $b(\theta)$. See the [notation choices](https://morrison-lab.github.io/macros/notation-choices.html#sec-exponential-family-notation) for how the symbols line up.

> **NOTE:**
>
> **Example 1 (The Poisson distribution is an exponential family)** Let $X\sim \operatorname{Pois}({\lambda})$, the [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson) with rate ${\lambda}> 0$. Its [probability mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) has one factor free of ${\lambda}$, and the factors ${\lambda}^{x}$ and ${\operatorname{exp}\mathopen{}\left\{-{\lambda}\right\}\mathclose{}}$. We rewrite it in the form of [Equation 1](#eq-exponential-family) by writing ${\lambda}^{x}$ as an exponential of a logarithm:
>
> $$\begin{aligned}
> \mathbb{f}\mathopen{}\left(x; {\lambda}\right)\mathclose{}
> &= \frac{{\lambda}^{x} \, {\operatorname{exp}\mathopen{}\left\{-{\lambda}\right\}\mathclose{}}}{x!}
> && \text{(Poisson mass function)}\\
> &= \frac{1}{x!} \, {\operatorname{exp}\mathopen{}\left\{{\operatorname{log}\mathopen{}\left\{{\lambda}^{x}\right\}\mathclose{}}\right\}\mathclose{}} \, {\operatorname{exp}\mathopen{}\left\{-{\lambda}\right\}\mathclose{}}
> && \text{(a positive number is the exponential of its logarithm)}\\
> &= \frac{1}{x!} \, {\operatorname{exp}\mathopen{}\left\{x\, {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}\right\}\mathclose{}} \, {\operatorname{exp}\mathopen{}\left\{-{\lambda}\right\}\mathclose{}}
> && \text{(the logarithm of a power is the exponent times the logarithm)}\\
> &= \frac{1}{x!} \, {\operatorname{exp}\mathopen{}\left\{x\, {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - {\lambda}\right\}\mathclose{}}
> && \text{(the product of exponentials is the exponential of the sum)}
> \end{aligned}$$
>
> So the Poisson distributions are an [exponential family](#def-exponential-family) with ${{h\mathopen{}\left(x\right)\mathclose{}}} = 1 / x!$, ${T\mathopen{}\left(x\right)\mathclose{}} = x$, [natural parameter](#def-natural-parameter) $\eta= {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}$, and ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\lambda}= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}$.
>
> To check the algebra on data, we use the number of tropical cyclones in northeastern Australia in each of 13 seasons [\[2, Sec. 1.6.5\]](#ref-dobson4e), with the rate set to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean). We evaluate both sides of [Equation 1](#eq-exponential-family) at every observed count.
>
> ## R
>
> ``` downlit
> cyclones <- c(6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4)
> rate <- mean(cyclones)
>
> base_measure <- function(x) 1 / factorial(x)
> natural_parameter <- log(rate)
> log_partition <- function(eta) exp(eta)
>
> exponential_form <- base_measure(cyclones) *
>   exp(natural_parameter * cyclones - log_partition(natural_parameter))
>
> data.frame(
>   count = cyclones,
>   poisson = dpois(cyclones, rate),
>   exponential_form = exponential_form
> )
> ```
>
> ``` downlit
> max(abs(dpois(cyclones, rate) - exponential_form))
> #> [1] 1.11022e-16
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> from scipy.special import factorial
> from scipy.stats import poisson
>
> cyclones = np.array([6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4])
> rate = cyclones.mean()
>
> natural_parameter = np.log(rate)
> exponential_form = (1 / factorial(cyclones)) * np.exp(
>     natural_parameter * cyclones - np.exp(natural_parameter)
> )
>
> table = pd.DataFrame(
>     {
>         "count": cyclones,
>         "poisson": poisson.pmf(cyclones, rate),
>         "exponential_form": exponential_form,
>     }
> )
> print(table)
> #>     count   poisson  exponential_form
> #> 0       6  0.157645          0.157645
> #> 1       5  0.170782          0.170782
> #> 2       4  0.154178          0.154178
> #> 3       6  0.157645          0.157645
> #> 4       6  0.157645          0.157645
> #> 5       3  0.111351          0.111351
> #> 6      12  0.006839          0.006839
> #> 7       7  0.124730          0.124730
> #> 8       4  0.154178          0.154178
> #> 9       2  0.060315          0.060315
> #> 10      6  0.157645          0.157645
> #> 11      7  0.124730          0.124730
> #> 12      4  0.154178          0.154178
> print(np.max(np.abs(poisson.pmf(cyclones, rate) - exponential_form)))
> #> 5.551115123125783e-17
> ```
>
> The two columns agree to within rounding error: the largest difference is 1.1e-16.

> **NOTE:**
>
> **Definition 2 (Natural parameter)** In the form of [Equation 1](#eq-exponential-family) of an [exponential family](#def-exponential-family), the parameter $\eta$ that multiplies the [statistic](sufficiency.llms.md#def-statistic) ${T\mathopen{}\left(x\right)\mathclose{}}$ inside the exponential is the **natural parameter**, also called the **canonical parameter** [\[2, Sec. 3.2\]](#ref-dobson4e).

> **NOTE:**
>
> **Example 2 (The natural parameter of the Poisson distribution is the log rate)** In [Example 1](#exm-poisson-exponential-family), the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) rate ${\lambda}$ and the [natural parameter](#def-natural-parameter) $\eta$ are related by
>
> $$\eta= {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}
> \qquad \text{and} \qquad
> {\lambda}= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}$$
>
> For the cyclone data, the rate set to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) is 5.538 cyclones per season, so the natural parameter is $\eta= 1.712$. The natural parameter can be any real number, while the rate must be greater than zero.

> **NOTE:**
>
> **Example 3 (The Bernoulli distribution is an exponential family)**  
>
> Let $X\sim \operatorname{Bernoulli}(\pi)$, the [Bernoulli distribution](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) with success [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\pi\in (0, 1)$. Its [probability mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) is $\pi^{x} \mathopen{}\left(1 - \pi\right)\mathclose{}^{1 - x}$ for $x\in {\mathopen{}\left\{0, 1\right\}\mathclose{}}$. We rewrite it in the form of [Equation 1](#eq-exponential-family) by collecting the factors that have the [exponent](https://morrison-lab.github.io/mds/algebra-basics.html#def-power-exponent) $x$:
>
> $$\begin{aligned}
> \mathbb{f}\mathopen{}\left(x; \pi\right)\mathclose{}
> &= \pi^{x} \mathopen{}\left(1 - \pi\right)\mathclose{}^{1 - x}
> && \text{(Bernoulli mass function)}\\
> &= \pi^{x} \mathopen{}\left(1 - \pi\right)\mathclose{}^{-x} \mathopen{}\left(1 - \pi\right)\mathclose{}
> && \text{(a power with a sum of exponents is the product of the powers)}\\
> &= \mathopen{}\left(\frac{\pi}{1 - \pi}\right)\mathclose{}^{x} \mathopen{}\left(1 - \pi\right)\mathclose{}
> && \text{(powers with the same exponent combine)}\\
> &= {\operatorname{exp}\mathopen{}\left\{{\operatorname{log}\mathopen{}\left\{\mathopen{}\left(\frac{\pi}{1 - \pi}\right)\mathclose{}^{x}\right\}\mathclose{}}\right\}\mathclose{}} \mathopen{}\left(1 - \pi\right)\mathclose{}
> && \text{(a positive number is the exponential of its logarithm)}\\
> &= {\operatorname{exp}\mathopen{}\left\{x\, {\operatorname{log}\mathopen{}\left\{\frac{\pi}{1 - \pi}\right\}\mathclose{}}\right\}\mathclose{}} \mathopen{}\left(1 - \pi\right)\mathclose{}
> && \text{(the logarithm of a power is the exponent times the logarithm)}\\
> &= {\operatorname{exp}\mathopen{}\left\{x\, {\operatorname{log}\mathopen{}\left\{\frac{\pi}{1 - \pi}\right\}\mathclose{}}\right\}\mathclose{}} {\operatorname{exp}\mathopen{}\left\{{\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}\right\}\mathclose{}}
> && \text{(a positive number is the exponential of its logarithm)}\\
> &= {\operatorname{exp}\mathopen{}\left\{x\, {\operatorname{log}\mathopen{}\left\{\frac{\pi}{1 - \pi}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}\right\}\mathclose{}}
> && \text{(the product of exponentials is the exponential of the sum)}
> \end{aligned}$$
>
> The [statistic](sufficiency.llms.md#def-statistic) is ${T\mathopen{}\left(x\right)\mathclose{}} = x$, and ${{h\mathopen{}\left(x\right)\mathclose{}}} = 1$. The [natural parameter](#def-natural-parameter) is the [log odds](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds), $\eta= {\operatorname{log}\mathopen{}\left\{\pi/ \mathopen{}\left(1 - \pi\right)\mathclose{}\right\}\mathclose{}}$. Inverting it gives $\pi= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} / \mathopen{}\left(1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}\right)\mathclose{}$, so $1 - \pi= 1 / \mathopen{}\left(1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}\right)\mathclose{}$, and the last term in the exponent is ${\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}} = -{\operatorname{log}\mathopen{}\left\{1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}\right\}\mathclose{}}$. Hence the Bernoulli distributions are an [exponential family](#def-exponential-family) with ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\operatorname{log}\mathopen{}\left\{1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}\right\}\mathclose{}}$.
>
> To check the algebra on data, we use the `birthwt` data, which record the birth weight of babies born at Baystate Medical Center in Springfield, Massachusetts [\[3\]](#ref-hosmer1989applied), as distributed in R’s `MASS` package [\[4\]](#ref-venables2002modern). The variable `low` is 1 for a baby with low birth weight and 0 otherwise. We set the success probability to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of `low`, and evaluate both sides of [Equation 1](#eq-exponential-family) at the two possible values of $x$.
>
> ## R
>
> ``` downlit
> low <- MASS::birthwt$low
> prob <- mean(low)
>
> natural_parameter <- log(prob / (1 - prob))
> exp_natural_parameter <- exp(natural_parameter)
> log_partition <- log(1 + exp_natural_parameter)
>
> x <- c(0, 1)
> exponent <- natural_parameter * x - log_partition
> exponential_form <- exp(exponent)
> bernoulli <- dbinom(x, size = 1, prob = prob)
>
> abs_difference <- abs(bernoulli - exponential_form)
> max_difference <- max(abs_difference)
>
> tibble::tibble(x, bernoulli, exponential_form)
> ```
>
> ``` downlit
> max_difference
> #> [1] 1.11022e-16
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> from scipy.stats import bernoulli
>
> birthwt = pd.read_csv("data/birthwt.csv")
> prob = birthwt["low"].mean()
>
> natural_parameter = np.log(prob / (1 - prob))
> log_partition = np.log(1 + np.exp(natural_parameter))
>
> x = np.array([0, 1])
> exponential_form = np.exp(natural_parameter * x - log_partition)
>
> table = pd.DataFrame(
>     {
>         "x": x,
>         "bernoulli": bernoulli.pmf(x, prob),
>         "exponential_form": exponential_form,
>     }
> )
> print(table)
> #>    x  bernoulli  exponential_form
> #> 0  0   0.687831          0.687831
> #> 1  1   0.312169          0.312169
> print(np.max(np.abs(bernoulli.pmf(x, prob) - exponential_form)))
> #> 2.220446049250313e-16
> ```
>
> The value of `prob` is 0.312, so the natural parameter is $\eta= -0.79$. The two columns agree to within rounding error: the largest difference is 1.1e-16.

> **NOTE:**
>
> **Example 4 (The Gaussian distribution with known variance is an exponential family)**  
>
> Let $X\sim \operatorname{N}(\mu, \sigma^2)$, the [Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu\in \mathbb{R}$ and a [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2> 0$ that we treat as known. Its [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) is $\mathopen{}\left(2 \pi \sigma^2\right)\mathclose{}^{-1/2} {\operatorname{exp}\mathopen{}\left\{-\mathopen{}\left(x- \mu\right)\mathclose{}^2 / \mathopen{}\left(2 \sigma^2\right)\mathclose{}\right\}\mathclose{}}$. We rewrite it in the form of [Equation 1](#eq-exponential-family) by expanding the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) in the [exponent](https://morrison-lab.github.io/mds/algebra-basics.html#def-power-exponent) and separating the factors that involve $\mu$:
>
> $$\begin{aligned}
> \mathbb{f}\mathopen{}\left(x; \mu\right)\mathclose{}
> &= \frac{1}{\sqrt{2 \pi \sigma^2}} \, {\operatorname{exp}\mathopen{}\left\{-\frac{\mathopen{}\left(x- \mu\right)\mathclose{}^2}{2 \sigma^2}\right\}\mathclose{}}
> && \text{(Gaussian density)}\\
> &= \frac{1}{\sqrt{2 \pi \sigma^2}} \, {\operatorname{exp}\mathopen{}\left\{-\frac{x^2 - 2 x\mu+ \mu^2}{2 \sigma^2}\right\}\mathclose{}}
> && \text{(the square of a difference)}\\
> &= \frac{1}{\sqrt{2 \pi \sigma^2}} \, {\operatorname{exp}\mathopen{}\left\{-\frac{x^2}{2 \sigma^2} + \frac{x\mu}{\sigma^2} - \frac{\mu^2}{2 \sigma^2}\right\}\mathclose{}}
> && \text{(divide each term by the denominator)}\\
> &= \frac{1}{\sqrt{2 \pi \sigma^2}} \, {\operatorname{exp}\mathopen{}\left\{-\frac{x^2}{2 \sigma^2}\right\}\mathclose{}} \, {\operatorname{exp}\mathopen{}\left\{\frac{\mu}{\sigma^2} x- \frac{\mu^2}{2 \sigma^2}\right\}\mathclose{}}
> && \text{(the exponential of a sum is the product of the exponentials)}
> \end{aligned}$$
>
> The [statistic](sufficiency.llms.md#def-statistic) is ${T\mathopen{}\left(x\right)\mathclose{}} = x$, and ${{h\mathopen{}\left(x\right)\mathclose{}}} = {\operatorname{exp}\mathopen{}\left\{-x^2 / \mathopen{}\left(2 \sigma^2\right)\mathclose{}\right\}\mathclose{}} / \sqrt{2 \pi \sigma^2}$, which does not involve $\mu$. The [natural parameter](#def-natural-parameter) is $\eta= \mu/ \sigma^2$. Inverting it gives $\mu= \sigma^2\eta$, so $\mu^2 / \mathopen{}\left(2 \sigma^2\right)\mathclose{} = \sigma^2\eta^2 / 2$. Hence the Gaussian distributions with a known variance are an [exponential family](#def-exponential-family) with ${A\mathopen{}\left(\eta\right)\mathclose{}} = \sigma^2\eta^2 / 2$.
>
> To check the algebra on data, we use the birth weights in grams from the `birthwt` data [\[3\]](#ref-hosmer1989applied), as distributed in R’s `MASS` package [\[4\]](#ref-venables2002modern). We set $\mu$ to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) and $\sigma^2$ to the [sample variance](exploratory-descriptive.llms.md#def-sample-variance) of the birth weights, and evaluate both sides of [Equation 1](#eq-exponential-family) at every observed birth weight.
>
> ## R
>
> ``` downlit
> bwt <- MASS::birthwt$bwt
> mean_bwt <- mean(bwt)
> sd_bwt <- sd(bwt)
> variance <- sd_bwt^2
>
> natural_parameter <- mean_bwt / variance
> log_partition <- variance * natural_parameter^2 / 2
>
> base_exponent <- -bwt^2 / (2 * variance)
> base_scale <- sqrt(2 * pi * variance)
> base_measure <- exp(base_exponent) / base_scale
>
> exponent <- natural_parameter * bwt - log_partition
> exponential_form <- base_measure * exp(exponent)
> normal <- dnorm(bwt, mean = mean_bwt, sd = sd_bwt)
>
> relative_difference <- abs(normal - exponential_form) / normal
> max_relative_difference <- max(relative_difference)
>
> tibble::tibble(bwt, normal, exponential_form)
> ```
>
> ``` downlit
> max_relative_difference
> #> [1] 3.52031e-15
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> from scipy.stats import norm
>
> birthwt = pd.read_csv("data/birthwt.csv")
> bwt = birthwt["bwt"]
> mean_bwt = bwt.mean()
> variance = bwt.var(ddof=1)
>
> natural_parameter = mean_bwt / variance
> log_partition = variance * natural_parameter**2 / 2
>
> base_measure = np.exp(-bwt**2 / (2 * variance)) / np.sqrt(2 * np.pi * variance)
> exponential_form = base_measure * np.exp(natural_parameter * bwt - log_partition)
> normal = norm.pdf(bwt, loc=mean_bwt, scale=np.sqrt(variance))
>
> table = pd.DataFrame(
>     {"bwt": bwt, "normal": normal, "exponential_form": exponential_form}
> )
> print(table.head())
> #>     bwt    normal  exponential_form
> #> 0  2523  0.000463          0.000463
> #> 1  2551  0.000473          0.000473
> #> 2  2557  0.000475          0.000475
> #> 3  2594  0.000487          0.000487
> #> 4  2600  0.000489          0.000489
> print(np.max(np.abs(normal - exponential_form) / normal))
> #> 3.324739754359985e-15
> ```
>
> For these data, $\eta= 0.00554$ per gram. The two columns agree to within rounding error: the largest relative difference is 3.5e-15.

> **NOTE:**
>
> **Example 5 (The uniform distribution on** ${[0, \beta]}$ is not an exponential family)  
>
> Let $X\sim \operatorname{Uniform}(0, \beta)$, the [uniform distribution](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) on the [interval](https://morrison-lab.github.io/mcs/sets.html#def-interval) from $0$ to $\beta> 0$. Its [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) is
>
> $$\mathbb{f}\mathopen{}\left(x; \beta\right)\mathclose{}
> = \begin{cases}
> \dfrac{1}{\beta}, & 0 \le x\le \beta\\
> 0, & \text{otherwise.}
> \end{cases}$$
>
> Suppose these densities were those of an [exponential family](#def-exponential-family), indexed by some parameter $\eta$ that determines $\beta$. Then [Equation 1](#eq-exponential-family) would give
>
> $$\mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}
> = {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}.$$
>
> The [exponential function](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-exponential-function) is positive for every $\eta$ and every $x$, so $\mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} > 0$ exactly when ${{h\mathopen{}\left(x\right)\mathclose{}}} > 0$. The set of values $x$ with a positive density would then be the same for every parameter value.
>
> The uniform density does depend on it. At $x= 3/2$, the density is $1/2$ when $\beta= 2$ and $0$ when $\beta= 1$. So the uniform densities on $[0, \beta]$ are not an exponential family. The set of values $x$ with a positive density depends on the parameter, which the form of [Equation 1](#eq-exponential-family) does not allow.

# 2 The log-partition function

> **NOTE:**
>
> **Exercise 1 (The exponential of the log-partition function is a normalizing integral)** Let $X$ be a [continuous random variable](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) whose [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) has the form of [Equation 1](#eq-exponential-family). Use the fact that a density integrates to one to show that
>
> $${\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> = \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx.$$
>
> For a [discrete random variable](https://morrison-lab.github.io/pds/random-variables.html#def-discrete-rv), replace the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) with a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) over the possible values.

> **NOTE:**
>
> *Solution 1*. We start from the fact that the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) integrates to one, and isolate the factor ${\operatorname{exp}\mathopen{}\left\{-{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}$ that does not depend on $x$:
>
> $$\begin{aligned}
> 1
> &= \int \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx
> && \text{(a density integrates to one)}\\
> &= \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(definition of an exponential family)}\\
> &= \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, {\operatorname{exp}\mathopen{}\left\{-{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(the exponential of a sum is the product of the exponentials)}\\
> &= {\operatorname{exp}\mathopen{}\left\{-{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(a factor free of the integration variable moves out of the integral)}
> \end{aligned}$$
>
> Multiplying both sides by ${\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}$ gives
>
> $$\begin{aligned}
> {\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> &= {\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, {\operatorname{exp}\mathopen{}\left\{-{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(multiply both sides by } {\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \text{)}\\
> &= {\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(the product of exponentials is the exponential of the sum)}\\
> &= {\operatorname{exp}\mathopen{}\left\{0\right\}\mathclose{}} \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(a number minus itself is zero)}\\
> &= \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(the exponential of zero is one)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 2 (The derivative of the log-partition function is the mean of the statistic)** In the setting of [Exercise 1](#exr-log-partition-normalization), differentiate both sides of
>
> $${\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> = \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx$$
>
> with respect to $\eta$. Assume that the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) is the integral of the derivative. Show that
>
> $$\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta} = {\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}.$$

> **NOTE:**
>
> *Solution 2*. The left side of [Exercise 1](#exr-log-partition-normalization) is a function of $\eta$ alone, and its [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) is
>
> $$\begin{aligned}
> \frac{d {\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}}{d \eta}
> &= {\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(chain rule)}
> \end{aligned}$$
>
> The derivative of the right side moves inside the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral), where only the [exponential function](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-exponential-function) depends on $\eta$:
>
> $$\begin{aligned}
> \frac{d }{d \eta} \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> &= \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, \frac{d {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}}}{d \eta} \, dx
> && \text{(the derivative of the integral is the integral of the derivative)}\\
> &= \int {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, {T\mathopen{}\left(x\right)\mathclose{}} \, dx
> && \text{(chain rule)}\\
> &= \int {T\mathopen{}\left(x\right)\mathclose{}} \, {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(multiplication is commutative)}
> \end{aligned}$$
>
> The two derivatives are equal, because the two sides of [Exercise 1](#exr-log-partition-normalization) are equal:
>
> $${\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> = \int {T\mathopen{}\left(x\right)\mathclose{}} \, {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx.$$
>
> Solving for the derivative of the log-partition function:
>
> $$\begin{aligned}
> \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> &= \frac{1}{{\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}} \int {T\mathopen{}\left(x\right)\mathclose{}} \, {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(divide both sides by } {\operatorname{exp}\mathopen{}\left\{{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \text{)}\\
> &= {\operatorname{exp}\mathopen{}\left\{-{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \int {T\mathopen{}\left(x\right)\mathclose{}} \, {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(the reciprocal of an exponential is the exponential of the negative)}\\
> &= \int {\operatorname{exp}\mathopen{}\left\{-{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, {T\mathopen{}\left(x\right)\mathclose{}} \, {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(a factor free of the integration variable moves into the integral)}\\
> &= \int {T\mathopen{}\left(x\right)\mathclose{}} \, {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}}\right\}\mathclose{}} \, {\operatorname{exp}\mathopen{}\left\{-{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(multiplication is commutative)}\\
> &= \int {T\mathopen{}\left(x\right)\mathclose{}} \, {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, dx
> && \text{(the product of exponentials is the exponential of the sum)}\\
> &= \int {T\mathopen{}\left(x\right)\mathclose{}} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx
> && \text{(definition of an exponential family)}\\
> &= {\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}
> && \text{(definition of the expectation)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 1 (The mean of the statistic is the derivative of the log-partition function)** Let $X$ have a [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$, and let $\eta$ be in the interior of the allowed values. Then
>
> $${\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}} = \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}.$$

> **NOTE:**
>
> *Proof*. The solution to [Exercise 2](#exr-log-partition-derivative), worked in [Solution 2](#sol-log-partition-derivative), proves the statement. It uses the solution to [Exercise 1](#exr-log-partition-normalization), worked in [Solution 1](#sol-log-partition-normalization).

> **NOTE:**
>
> **Example 6 (The mean of the Poisson distribution from its log-partition function)**  
>
> In [Example 1](#exm-poisson-exponential-family), the [statistic](sufficiency.llms.md#def-statistic) is ${T\mathopen{}\left(x\right)\mathclose{}} = x$ and the log-partition function is ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}$. By [Theorem 1](#thm-log-partition-mean),
>
> $${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}
> = {\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}
> = \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> = {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}.$$
>
> Since ${\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} = {\lambda}$, we have ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}} = {\lambda}$, the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson).
>
> To check [Theorem 1](#thm-log-partition-mean) on data, we compute its two sides separately for the cyclone counts of [Example 1](#exm-poisson-exponential-family), with ${\lambda}$ set to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean). The left side adds $x\, \mathbb{f}\mathopen{}\left(x; {\lambda}\right)\mathclose{}$ over the counts from 0 to 100, and the right side is a central difference of ${A\mathopen{}\left(\eta\right)\mathclose{}}$ at $\eta= {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}$.
>
> ## R
>
> ``` downlit
> cyclones <- c(6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4)
> rate <- mean(cyclones)
> natural_parameter <- log(rate)
>
> counts <- 0:100
> weighted_masses <- counts * dpois(counts, rate)
> mean_statistic <- sum(weighted_masses)
>
> log_partition <- exp
> step <- 1e-6
> log_partition_up <- log_partition(natural_parameter + step)
> log_partition_down <- log_partition(natural_parameter - step)
> derivative <- (log_partition_up - log_partition_down) / (2 * step)
>
> tibble::tibble(mean_statistic, derivative)
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> from scipy.stats import poisson
>
> cyclones = np.array([6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4])
> rate = cyclones.mean()
> natural_parameter = np.log(rate)
>
> counts = np.arange(0, 101)
> mean_statistic = np.sum(counts * poisson.pmf(counts, rate))
>
> log_partition = np.exp
> step = 1e-6
> log_partition_up = log_partition(natural_parameter + step)
> log_partition_down = log_partition(natural_parameter - step)
> derivative = (log_partition_up - log_partition_down) / (2 * step)
>
> pd.DataFrame({"mean_statistic": [mean_statistic], "derivative": [derivative]})
> #>    mean_statistic  derivative
> #> 0        5.538462    5.538462
> ```
>
> The two sides agree at 5.538, and differ by 1.8e-10. That difference is numerical error.

> **NOTE:**
>
> **Exercise 3 (The second derivative of the log-partition function is the variance of the statistic)** In the setting of [Exercise 2](#exr-log-partition-derivative), differentiate both sides of
>
> $$\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> = \int {T\mathopen{}\left(x\right)\mathclose{}} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx$$
>
> with respect to $\eta$. Assume that the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) is the integral of the derivative. Use [Theorem 1](#thm-log-partition-mean) and the [second moment](https://morrison-lab.github.io/pds/variance-covariance.html#lem-second-moment-variance) to show that
>
> $$\frac{d ^2 {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta^2} = {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}.$$

> **NOTE:**
>
> *Solution 3*. The left side of [Exercise 3](#exr-log-partition-second-derivative) differentiates to the [second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) of ${A\mathopen{}\left(\eta\right)\mathclose{}}$. On the right side, the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) moves inside the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral), where only the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) depends on $\eta$:
>
> $$\begin{aligned}
> \frac{d }{d \eta} \int {T\mathopen{}\left(x\right)\mathclose{}} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx
> &= \int {T\mathopen{}\left(x\right)\mathclose{}} \, \frac{d \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}}{d \eta} \, dx
> && \text{(the derivative of the integral is the integral of the derivative)}
> \end{aligned}$$
>
> The derivative of the density follows from its form in [Equation 1](#eq-exponential-family):
>
> $$\begin{aligned}
> \frac{d \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}}{d \eta}
> &= \frac{d }{d \eta} {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> && \text{(definition of an exponential family)}\\
> &= {{h\mathopen{}\left(x\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \, \frac{d \mathopen{}\left(\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right)\mathclose{}}{d \eta}
> && \text{(chain rule)}\\
> &= \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, \frac{d \mathopen{}\left(\eta\, {T\mathopen{}\left(x\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right)\mathclose{}}{d \eta}
> && \text{(definition of an exponential family)}\\
> &= \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, \mathopen{}\left({T\mathopen{}\left(x\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(the derivative of a difference is the difference of the derivatives)}
> \end{aligned}$$
>
> Substituting this derivative into the integral gives
>
> $$\begin{aligned}
> \int {T\mathopen{}\left(x\right)\mathclose{}} \, \frac{d \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}}{d \eta} \, dx
> &= \int {T\mathopen{}\left(x\right)\mathclose{}} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, \mathopen{}\left({T\mathopen{}\left(x\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{} \, dx
> && \text{(substitute the derivative of the density)}\\
> &= \int \mathopen{}\left({\mathopen{}\left({T\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta} \, {T\mathopen{}\left(x\right)\mathclose{}} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}\right)\mathclose{} \, dx
> && \text{(distribute the product over the difference)}\\
> &= \int {\mathopen{}\left({T\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx- \int \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta} \, {T\mathopen{}\left(x\right)\mathclose{}} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx
> && \text{(the integral of a difference is the difference of the integrals)}\\
> &= \int {\mathopen{}\left({T\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx- \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta} \int {T\mathopen{}\left(x\right)\mathclose{}} \, \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{} \, dx
> && \text{(a factor free of the integration variable moves out of the integral)}\\
> &= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta} \, {\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}
> && \text{(definition of the expectation)}\\
> &= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}} - {\mathopen{}\left({\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}\right)\mathclose{}}^{2}
> && \text{(the derivative of the log-partition function is the mean of the statistic)}\\
> &= {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(the second moment is the variance plus the squared mean)}
> \end{aligned}$$
>
> The last line rearranges the second moment of ${T\mathopen{}\left(X\right)\mathclose{}}$, which is its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) plus the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of its [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation). Equating the two sides of [Exercise 3](#exr-log-partition-second-derivative) gives the result.

> **NOTE:**
>
> **Theorem 2 (The variance of the statistic is the second derivative of the log-partition function)** Let $X$ have a [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$, and let $\eta$ be in the interior of the allowed values. Then
>
> $${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}} = \frac{d ^2 {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta^2}.$$

> **NOTE:**
>
> *Proof*. The solution to [Exercise 3](#exr-log-partition-second-derivative), worked in [Solution 3](#sol-log-partition-second-derivative), proves the statement. It uses [Theorem 1](#thm-log-partition-mean).

> **NOTE:**
>
> **Example 7 (The variance of the Poisson distribution from its log-partition function)**  
>
> In [Example 6](#exm-poisson-log-partition-mean), the log-partition function is ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}$, and the [statistic](sufficiency.llms.md#def-statistic) is ${T\mathopen{}\left(x\right)\mathclose{}} = x$. By [Theorem 2](#thm-log-partition-variance),
>
> $${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}
> = {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> = \frac{d ^2 {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta^2}
> = {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}.$$
>
> Since ${\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} = {\lambda}$, we have ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = {\lambda}$, the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of the [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson).
>
> To check [Theorem 2](#thm-log-partition-variance) on data, we compute its two sides separately for the cyclone counts of [Example 1](#exm-poisson-exponential-family), with ${\lambda}$ set to the [sample mean](exploratory-descriptive.llms.md#def-sample-mean). The left side adds ${\mathopen{}\left(x- {\lambda}\right)\mathclose{}}^{2} \, \mathbb{f}\mathopen{}\left(x; {\lambda}\right)\mathclose{}$ over the counts from 0 to 100, and the right side is a second central difference of ${A\mathopen{}\left(\eta\right)\mathclose{}}$ at $\eta= {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}$.
>
> ## R
>
> ``` downlit
> cyclones <- c(6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4)
> rate <- mean(cyclones)
> natural_parameter <- log(rate)
>
> counts <- 0:100
> squared_deviations <- (counts - rate)^2
> weighted_deviations <- squared_deviations * dpois(counts, rate)
> variance_statistic <- sum(weighted_deviations)
>
> log_partition <- exp
> step <- 1e-4
> log_partition_up <- log_partition(natural_parameter + step)
> log_partition_mid <- log_partition(natural_parameter)
> log_partition_down <- log_partition(natural_parameter - step)
> second_diff <- log_partition_up - 2 * log_partition_mid + log_partition_down
> second_derivative <- second_diff / step^2
>
> tibble::tibble(variance_statistic, second_derivative)
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> from scipy.stats import poisson
>
> cyclones = np.array([6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4])
> rate = cyclones.mean()
> natural_parameter = np.log(rate)
>
> counts = np.arange(0, 101)
> squared_deviations = (counts - rate) ** 2
> variance_statistic = np.sum(squared_deviations * poisson.pmf(counts, rate))
>
> log_partition = np.exp
> step = 1e-4
> log_partition_up = log_partition(natural_parameter + step)
> log_partition_mid = log_partition(natural_parameter)
> log_partition_down = log_partition(natural_parameter - step)
> second_diff = log_partition_up - 2 * log_partition_mid + log_partition_down
> second_derivative = second_diff / step**2
>
> pd.DataFrame(
>     {
>         "variance_statistic": [variance_statistic],
>         "second_derivative": [second_derivative],
>     }
> )
> #>    variance_statistic  second_derivative
> #> 0            5.538462           5.538462
> ```
>
> The two sides agree at 5.538, and differ by 6.2e-08. That difference is numerical error, from stopping the counts at 100 and from the finite step of the second difference.

# 3 Sufficiency in an exponential family

> **NOTE:**
>
> **Exercise 4 (The joint mass function of an exponential family sample factors through the sum of the statistic)** Let $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}$ be a [sample](exploratory-descriptive.llms.md#def-sample) of a [discrete random variable](https://morrison-lab.github.io/pds/random-variables.html#def-discrete-rv) whose [probability mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) has the form of [Equation 1](#eq-exponential-family). Show that the joint [mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) of the sample is
>
> $$\mathbb{f}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; \eta\right)\mathclose{}
> = {\operatorname{exp}\mathopen{}\left\{\eta\sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n \, {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}}.$$

> **NOTE:**
>
> *Solution 4*. The [observations](exploratory-descriptive.llms.md#def-observation) are [independent](https://morrison-lab.github.io/pds/independence.html#def-independence), so the joint [mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) multiplies the individual mass functions. Each factor has the form of [Equation 1](#eq-exponential-family):
>
> $$\begin{aligned}
> \mathbb{f}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; \eta\right)\mathclose{}
> &= \prod_{i=1}^n\mathbb{f}\mathopen{}\left(x_i; \eta\right)\mathclose{}
> && \text{(independent observations)}\\
> &= \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> && \text{(definition of an exponential family)}\\
> &= \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}} \prod_{i=1}^n{\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> && \text{(a product of two-factor terms is the product of the first factors times the product of the second factors)}\\
> &= \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\sum_{i=1}^n\mathopen{}\left(\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right)\mathclose{}\right\}\mathclose{}}
> && \text{(the product of exponentials is the exponential of the sum)}\\
> &= \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\sum_{i=1}^n\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - \sum_{i=1}^n{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> && \text{(the sum of a difference is the difference of the sums)}\\
> &= \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - \sum_{i=1}^n{A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> && \text{(a factor free of the index moves out of the sum)}\\
> &= \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n \, {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}
> && \text{(a sum of } n \text{ equal terms is } n \text{ times the term)}\\
> &= {\operatorname{exp}\mathopen{}\left\{\eta\sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n \, {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}} \prod_{i=1}^n{{h\mathopen{}\left(x_i\right)\mathclose{}}}
> && \text{(multiplication is commutative)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 3 (The sum of the statistic is sufficient in an exponential family)** Let $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \mathbb{f}\mathopen{}\left(x; \eta\right)\mathclose{}$ be a [sample](exploratory-descriptive.llms.md#def-sample) of a [discrete random variable](https://morrison-lab.github.io/pds/random-variables.html#def-discrete-rv) whose [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) is in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$ and [statistic](sufficiency.llms.md#def-statistic) $T$. Then the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) $\sum_{i=1}^n{T\mathopen{}\left(X_i\right)\mathclose{}}$ is [sufficient](sufficiency.llms.md#def-sufficient) for $\eta$.

> **NOTE:**
>
> *Proof*. The solution to [Exercise 4](#exr-sample-factorization), worked in [Solution 4](#sol-sample-factorization), writes the joint [mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) as a function of $\eta$ and the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation), times a function of the data alone. That form is the one in the [factorization theorem](sufficiency.llms.md#thm-factorization), which proves the statement.

> **NOTE:**
>
> **Example 8 (Two sets of Poisson counts with the same total have a mass function quotient free of the parameter)**  
>
> By [Theorem 3](#thm-exponential-family-sufficient), the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the counts is [sufficient](sufficiency.llms.md#def-sufficient) for the [natural parameter](#def-natural-parameter) of the [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson). So two sets of counts with the same sum differ in their joint [mass functions](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) only by a factor that does not depend on the parameter. To check the result on data, we take the first three cyclone counts of [Example 1](#exm-poisson-exponential-family), 6, 5 and 4, and the counts 5, 5 and 5. Each set adds up to 15. We divide the joint mass function of the first set by that of the second at four values of ${\lambda}$.
>
> ## R
>
> ``` downlit
> sample_a <- c(6, 5, 4)
> sample_b <- c(5, 5, 5)
>
> rates <- c(2, 4, 6, 8)
> n_obs <- length(sample_a)
> n_rates <- length(rates)
>
> counts_a <- rep(sample_a, times = n_rates)
> counts_b <- rep(sample_b, times = n_rates)
> rates_rep <- rep(rates, each = n_obs)
>
> log_mass_a <- dpois(counts_a, rates_rep, log = TRUE)
> log_mass_b <- dpois(counts_b, rates_rep, log = TRUE)
> log_matrix_a <- matrix(log_mass_a, nrow = n_obs)
> log_matrix_b <- matrix(log_mass_b, nrow = n_obs)
>
> log_joint_a <- colSums(log_matrix_a)
> log_joint_b <- colSums(log_matrix_b)
> masses_a <- exp(log_joint_a)
> masses_b <- exp(log_joint_b)
> ratio <- masses_a / masses_b
>
> tibble::tibble(rates, masses_a, masses_b, ratio)
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> from scipy.stats import poisson
>
> sample_a = np.array([6, 5, 4])
> sample_b = np.array([5, 5, 5])
>
> rates = np.array([2, 4, 6, 8])
> masses_a = [np.prod(poisson.pmf(sample_a, r)) for r in rates]
> masses_b = [np.prod(poisson.pmf(sample_b, r)) for r in rates]
> ratio = np.array(masses_a) / np.array(masses_b)
>
> pd.DataFrame(
>     {
>         "rates": rates,
>         "masses_a": masses_a,
>         "masses_b": masses_b,
>         "ratio": ratio,
>     }
> )
> #>    rates  masses_a  masses_b     ratio
> #> 0      2  0.000039  0.000047  0.833333
> #> 1      4  0.003182  0.003818  0.833333
> #> 2      6  0.003453  0.004144  0.833333
> #> 3      8  0.000641  0.000769  0.833333
> ```
>
> At every value of ${\lambda}$, the first [mass function](https://morrison-lab.github.io/pds/random-variables.html#def-pmf) is 0.8333 times the second. That factor is $\mathopen{}\left(5!\right)\mathclose{}^3 / \mathopen{}\left(6! \, 5! \, 4!\right)\mathclose{}$, which is free of ${\lambda}$.

# 4 Generalized linear models

> **NOTE:**
>
> **Definition 3 (Link function)** Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ be a [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) of [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) values, and let an [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $Y$ have [conditional mean](https://morrison-lab.github.io/pds/conditional-expectation.html#def-cond-expectation) ${{\mathbb{E}\mathopen{}\left[Y \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right]\mathclose{}}}$ given $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$. A **link function** is a [differentiable function](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-differentiable) $g$, with an [inverse function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-inverse-function) ${g^{-1}}$, that takes this conditional mean to a [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) of the predictor values, with a coefficient vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$:
>
> $${g\mathopen{}\left({{\mathbb{E}\mathopen{}\left[Y \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right]\mathclose{}}}\right)\mathclose{}} = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}.
> \tag{2}$$
>
> Source: [\[2, Ch. 3\]](#ref-dobson4e), [\[5\]](#ref-wikipedia_link_function).

> **NOTE:**
>
> **Example 9 (The identity, log, and logit links)**  
>
> Suppose that $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}} = 1.2$ for some [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ of [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) values. Each [link function](#def-link-function) below gives a different [conditional mean](https://morrison-lab.github.io/pds/conditional-expectation.html#def-cond-expectation) ${{\mathbb{E}\mathopen{}\left[Y \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right]\mathclose{}}}$, found by applying its [inverse](https://morrison-lab.github.io/mcs/chapters/functions.html#def-inverse-function) ${g^{-1}}$ to $1.2$.
>
> - **Identity link.** For a [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome), whose mean can be any [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers), the identity link is ${g\mathopen{}\left(\mu\right)\mathclose{}} = \mu$. It is its own inverse, so the conditional mean is $1.2$.
>
> - **[Log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) link.** For a [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) outcome, whose mean is positive, the log link is ${g\mathopen{}\left(\mu\right)\mathclose{}} = {\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}}$. Its inverse is the [exponential function](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-exponential-function), so the conditional mean is:
>
>   $$\begin{aligned}
>   {{g^{-1}}\mathopen{}\left(1.2\right)\mathclose{}}
>   &= {\operatorname{exp}\mathopen{}\left\{1.2\right\}\mathclose{}}
>   && \text{(the exponential function inverts the logarithm)}\\
>   &\approx 3.320
>   && \text{(evaluate the exponential)}
>   \end{aligned}
>   \tag{3}$$
>
> - **[Logit](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds) link.** For a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) outcome, whose mean is a [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) between $0$ and $1$, the logit link is ${g\mathopen{}\left(\mu\right)\mathclose{}} = {\operatorname{logit}\mathopen{}\left\{\mu\right\}\mathclose{}}$. Its inverse is the [logistic function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-logistic-function), so the conditional mean is:
>
>   $$\begin{aligned}
>   {{g^{-1}}\mathopen{}\left(1.2\right)\mathclose{}}
>   &= \frac{1}{1 + {\operatorname{exp}\mathopen{}\left\{-1.2\right\}\mathclose{}}}
>   && \text{(the logistic function inverts the logit)}\\
>   &\approx \frac{1}{1 + 0.3012}
>   && \text{(evaluate the exponential)}\\
>   &= \frac{1}{1.3012}
>   && \text{(add)}\\
>   &\approx 0.7685
>   && \text{(divide)}
>   \end{aligned}
>   \tag{4}$$

> **NOTE:**
>
> **Definition 4 (Generalized linear model, GLM)** A **generalized linear model** (**GLM**) for an [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $Y$ given a [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ of [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) values makes three assumptions:
>
> - given $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$, $Y$ has a [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) in one [exponential family](#def-exponential-family), the same family for every $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$;
>
> - a [link function](#def-link-function) $g$ takes the [conditional mean](https://morrison-lab.github.io/pds/conditional-expectation.html#def-cond-expectation) of $Y$ to a [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) of the predictor values:
>
>   $${g\mathopen{}\left({{\mathbb{E}\mathopen{}\left[Y \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right]\mathclose{}}}\right)\mathclose{}} = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}};
>   \tag{5}$$
>
> - the outcomes of different [observations](exploratory-descriptive.llms.md#def-observation) are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) given their predictor values.
>
> Source: [\[2, Ch. 3\]](#ref-dobson4e), [\[6\]](#ref-wiktionary_glm), [\[7\]](#ref-wikipedia_generalized_linear_model).

> **NOTE:**
>
> **Example 10 (A Poisson GLM with the log link)**  
>
> Let $Y$ be a count, and let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}= {\mathopen{}\left(1, x\right)\mathclose{}}^{\top}$, where the leading $1$ gives the model an [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term). Take the [GLM](#def-glm) whose [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) is [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson), which is an [exponential family](#def-exponential-family) by [Example 1](#exm-poisson-exponential-family), with the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) link of [Example 9](#exm-link-functions). It says that, given $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$, $Y$ has a [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson) with mean ${\operatorname{exp}\mathopen{}\left\{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right\}\mathclose{}}$.
>
> Take $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}= {\mathopen{}\left(0.5, 0.2\right)\mathclose{}}^{\top}$ and $x= 3$. The mean count is:
>
> $$\begin{aligned}
> {{\mathbb{E}\mathopen{}\left[Y \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right]\mathclose{}}}
> &= {\operatorname{exp}\mathopen{}\left\{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right\}\mathclose{}}
> && \text{(the inverse of the log link)}\\
> &= {\operatorname{exp}\mathopen{}\left\{0.5 \cdot 1 + 0.2 \cdot 3\right\}\mathclose{}}
> && \text{(the dot product)}\\
> &= {\operatorname{exp}\mathopen{}\left\{0.5 + 0.6\right\}\mathclose{}}
> && \text{(multiply)}\\
> &= {\operatorname{exp}\mathopen{}\left\{1.1\right\}\mathclose{}}
> && \text{(add)}\\
> &\approx 3.004
> && \text{(evaluate the exponential)}
> \end{aligned}
> \tag{6}$$

> **NOTE:**
>
> **Definition 5 (Interaction term, product term)** An **interaction term** (also called a **product term**) between two [predictors](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $x_1$ and $x_2$ is $x_1 x_2$, the result of multiplying them, added to the [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $\eta= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ of a [generalized linear model](#def-glm) as one more predictor, with a [coefficient](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $\beta_{12}$ of its own. With two predictors and their interaction term, the predictor [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}= {\mathopen{}\left(1, x_1, x_2, x_1 x_2\right)\mathclose{}}^{\top}$. The linear combination is then:
>
> $$\eta= \beta_{0}+ \beta_{1} x_1 + \beta_{2} x_2 + \beta_{12} x_1 x_2.
> \tag{7}$$
>
> Source: [\[2, Ch. 6\]](#ref-dobson4e), [\[8\]](#ref-wikipedia_interaction_term), [\[9\]](#ref-wikipedia_product_term).

> **NOTE:**
>
> **Example 11 (Evaluating a linear combination with an interaction term)**  
>
> Take the [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $\eta$ of [Equation 7](#eq-interaction-term), with [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $\beta_{0}= 1$, $\beta_{1} = 2$, $\beta_{2} = 3$, and $\beta_{12} = 0.5$, at $x_1 = 2$ and $x_2 = 4$:
>
> $$\begin{aligned}
> \eta
> &= 1 + 2 \cdot 2 + 3 \cdot 4 + 0.5 \cdot 2 \cdot 4
> && \text{(substitute into }\href{#eq-interaction-term}{\text{Equation~7}}\text{)}\\
> &= 1 + 4 + 12 + 4
> && \text{(multiply)}\\
> &= 21
> && \text{(add)}
> \end{aligned}
> \tag{8}$$
>
> The [interaction term](#def-interaction-term) contributes $4$ of the $21$.

> **NOTE:**
>
> **Definition 6 (Interaction)** A [generalized linear model](#def-glm) has an **interaction** between two [predictors](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $x_1$ and $x_2$ when the difference in its [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $\eta= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ per unit difference in $x_1$, with the other predictors held fixed, depends on the value of $x_2$. The difference is measured on the scale of $\eta$, which can differ from the scale of the [conditional mean](https://morrison-lab.github.io/pds/conditional-expectation.html#def-cond-expectation) ${{\mathbb{E}\mathopen{}\left[Y \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right]\mathclose{}}}$.
>
> Source: [\[2, Ch. 6\]](#ref-dobson4e), [\[10\]](#ref-wiktionary_interaction).

> **NOTE:**
>
> **Example 12 (An interaction term makes one predictor’s effect depend on another)**  
>
> Take the [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $\eta$ of [Example 11](#exm-interaction-term), and raise $x_1$ from $2$ to $3$ at two values of $x_2$.
>
> At $x_2 = 0$, the $x_2$ term and the [interaction term](#def-interaction-term) are both zero, so $\eta$ is $1 + 2 \cdot 2 = 5$ at $x_1 = 2$ and $1 + 2 \cdot 3 = 7$ at $x_1 = 3$. The difference is $7 - 5 = 2$.
>
> At $x_2 = 4$, [Example 11](#exm-interaction-term) gives $\eta= 21$ at $x_1 = 2$. At $x_1 = 3$:
>
> $$\begin{aligned}
> \eta
> &= 1 + 2 \cdot 3 + 3 \cdot 4 + 0.5 \cdot 3 \cdot 4
> && \text{(substitute into }\href{#eq-interaction-term}{\text{Equation~7}}\text{)}\\
> &= 1 + 6 + 12 + 6
> && \text{(multiply)}\\
> &= 25
> && \text{(add)}
> \end{aligned}
> \tag{9}$$
>
> The difference is $25 - 21 = 4$. The same one-unit difference in $x_1$ raises $\eta$ by $2$ at $x_2 = 0$ and by $4$ at $x_2 = 4$, so the model has an [interaction](#def-interaction) between $x_1$ and $x_2$.

> **NOTE:**
>
> **Definition 7 (Saturated model of a GLM, full model, maximal model)**  
>
> Let ${{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}}^{(1)}}, \dots, {{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}}^{(K)}}$ be the distinct values of the [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) among the [observations](exploratory-descriptive.llms.md#def-observation), and fix an [exponential family](#def-exponential-family). The **saturated model** for those observations and that family, also called the **full model** or **maximal model**, gives each distinct value its own free [conditional mean](https://morrison-lab.github.io/pds/conditional-expectation.html#def-cond-expectation):
>
> $${{\mathbb{E}\mathopen{}\left[Y \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= {{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}}^{(k)}}\right]\mathclose{}}} \stackrel{\text{def}}{=}\mu_k, \qquad k = 1, \dots, K, \tag{10}$$
>
> with the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) given the predictors, and with any other parameter of the family shared by all $K$ values.
>
> Source: [\[2, Ch. 5\]](#ref-dobson4e), [\[11\]](#ref-wikipedia_saturated_model), [\[12\]](#ref-wiktionary_full), [\[13\]](#ref-wiktionary_maximal), [\[14\]](#ref-wiktionary_model).

> **NOTE:**
>
> **Example 13 (A saturated Poisson model with two patterns)**  
>
> Take three counts $y_1 = 1$, $y_2 = 3$, and $y_3 = 4$, with one [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) whose values are $x_1 = 0$, $x_2 = 0$, and $x_3 = 1$. The predictor takes $K= 2$ distinct values: $0$ and $1$. The [saturated model](#def-glm-saturated-model) for the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) family says that $Y_1$ and $Y_2$ have a [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson) with mean $\mu_1$, that $Y_3$ has a Poisson distribution with mean $\mu_2$, and that the three counts are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt). It has one free parameter for each distinct predictor value: $\mu_1$ and $\mu_2$.

> **NOTE:**
>
> **Definition 8 (Deviance of a GLM, residual deviance)**  
>
> Let ${\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}$ be the maximized [log-likelihood](intro-MLEs.llms.md#def-loglik) of a [GLM](#def-glm) for a set of [observations](exploratory-descriptive.llms.md#def-observation), and let $\ell_{\mathrm{sat}}$ be the maximized log-likelihood of the [saturated model](#def-glm-saturated-model) for the same observations and the same family, both evaluated at the same value of any other parameter of the family. The **deviance** of the GLM at its [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}$, also called the **residual deviance**, is
>
> $$\operatorname{dev}_{\mathrm{sat}}\stackrel{\text{def}}{=}2 {\mathopen{}\left(\ell_{\mathrm{sat}} - {\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}\right)\mathclose{}}.
> \tag{11}$$
>
> Source: [\[2, Ch. 5\]](#ref-dobson4e), [\[15\]](#ref-wikipedia_deviance_statistics), [\[16\]](#ref-wiktionary_residual), [\[17\]](#ref-wiktionary_deviance).

> **NOTE:**
>
> **Example 14 (The deviance of an intercept-only Poisson GLM)**  
>
> Take two counts $y_1 = 2$ and $y_2 = 4$, with [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) values $x_1 = 0$ and $x_2 = 1$. Fit the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) [GLM](#def-glm) with the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) link and an [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term) only. Its two counts share one mean, whose [maximum likelihood estimate is the sample mean](intro-MLEs.llms.md#exm-dist-mle-poisson), $\mathopen{}\left(2 + 4\right)\mathclose{}/2 = 3$. The predictor takes two distinct values, so the [saturated model](#def-glm-saturated-model) gives each count its own mean, whose maximum likelihood estimate is that count.
>
> A Poisson count $y$ with mean $\mu$ contributes $y{\ln\mathopen{}\left(\mu\right)\mathclose{}} - \mu- {\ln\mathopen{}\left(y!\right)\mathclose{}}$ to the [log-likelihood](intro-MLEs.llms.md#def-loglik). The ${\ln\mathopen{}\left(y!\right)\mathclose{}}$ terms are the same in both models, so they cancel in the [deviance](#def-glm-deviance):
>
> $$\begin{aligned}
> \operatorname{dev}_{\mathrm{sat}}
> &= 2 {\mathopen{}\left(\ell_{\mathrm{sat}} - {\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\right)\mathclose{}}\right)\mathclose{}}
> && \text{(definition of the deviance)}\\
> &= 2 \mathopen{}\left(\mathopen{}\left\{2 {\ln\mathopen{}\left(2\right)\mathclose{}} - 2 + 4 {\ln\mathopen{}\left(4\right)\mathclose{}} - 4\right\}\mathclose{} - \mathopen{}\left\{2 {\ln\mathopen{}\left(3\right)\mathclose{}} - 3 + 4 {\ln\mathopen{}\left(3\right)\mathclose{}} - 3\right\}\mathclose{}\right)\mathclose{}
> && \text{(the two log-likelihoods, without the } {\ln\mathopen{}\left(y!\right)\mathclose{}} \text{ terms)}\\
> &= 2 \mathopen{}\left(2 {\ln\mathopen{}\left(2\right)\mathclose{}} - 2 {\ln\mathopen{}\left(3\right)\mathclose{}} + 4 {\ln\mathopen{}\left(4\right)\mathclose{}} - 4 {\ln\mathopen{}\left(3\right)\mathclose{}} - 6 + 6\right)\mathclose{}
> && \text{(remove the braces)}\\
> &= 2 \mathopen{}\left(2 {\ln\mathopen{}\left(2\right)\mathclose{}} - 2 {\ln\mathopen{}\left(3\right)\mathclose{}} + 4 {\ln\mathopen{}\left(4\right)\mathclose{}} - 4 {\ln\mathopen{}\left(3\right)\mathclose{}}\right)\mathclose{}
> && \text{(} {-6} + 6 = 0 \text{)}\\
> &= 2 \mathopen{}\left(2 {\ln\mathopen{}\left(2/3\right)\mathclose{}} + 4 {\ln\mathopen{}\left(4/3\right)\mathclose{}}\right)\mathclose{}
> && \text{(difference of logarithms)}\\
> &\approx 2 \mathopen{}\left(-0.8109 + 1.1507\right)\mathclose{}
> && \text{(evaluate the logarithms)}\\
> &\approx 0.680.
> && \text{(add and double)}
> \end{aligned}
> \tag{12}$$

> **NOTE:**
>
> **Definition 9 (Null deviance of a GLM)**  
>
> Let $\ell_0$ be the maximized [log-likelihood](intro-MLEs.llms.md#def-loglik) of the [GLM](#def-glm) with the same family and [link function](#def-link-function) whose only [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) is an [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term). The **null deviance** of a GLM is the [deviance](#def-glm-deviance) of that intercept-only GLM:
>
> $$\operatorname{dev}_0\stackrel{\text{def}}{=}2 {\mathopen{}\left(\ell_{\mathrm{sat}} - \ell_0\right)\mathclose{}}.
> \tag{13}$$
>
> Source: [\[2, Ch. 5\]](#ref-dobson4e), [\[15\]](#ref-wikipedia_deviance_statistics).

> **NOTE:**
>
> **Example 15 (The null deviance of a Poisson GLM with one slope)**  
>
> Take the two counts of [Example 14](#exm-glm-deviance). The count $y_1 = 2$ has [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) value $x_1 = 0$. The count $y_2 = 4$ has predictor value $x_2 = 1$. Fit the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) [GLM](#def-glm) with the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) link, an [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), and a [slope](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) on $x$. Its [null deviance](#def-glm-null-deviance) is the [deviance](#def-glm-deviance) of the intercept-only GLM, which [Example 14](#exm-glm-deviance) computes as $\operatorname{dev}_0\approx 0.680$.
>
> Its own deviance is $0$. The [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $\mathopen{}\left({\ln\mathopen{}\left(2\right)\mathclose{}}, {\ln\mathopen{}\left(2\right)\mathclose{}}\right)\mathclose{}$ give the [means](https://morrison-lab.github.io/pds/expectation.html#def-expectation) ${\operatorname{exp}\mathopen{}\left\{{\ln\mathopen{}\left(2\right)\mathclose{}}\right\}\mathclose{}} = 2$ and ${\operatorname{exp}\mathopen{}\left\{{\ln\mathopen{}\left(2\right)\mathclose{}} + {\ln\mathopen{}\left(2\right)\mathclose{}}\right\}\mathclose{}} = 4$. The means $2$ and $4$ are the [saturated model](#def-glm-saturated-model)’s [estimates](estimation.llms.md#def-estimate). The GLM is a special case of the saturated model, so its maximized [log-likelihood](intro-MLEs.llms.md#def-loglik) cannot be larger than the saturated model’s. So adding the slope takes the deviance from about $0.680$ down to $0$.

# 5 The canonical link function

> **NOTE:**
>
> **Definition 10 (Canonical link function)** Let $X$ have a [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) ${T\mathopen{}\left(x\right)\mathclose{}} = x$, and log-partition function $A$. By [Theorem 1](#thm-log-partition-mean), the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of $X$ is $\mu= \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}$. The **canonical link function** is the function that takes the mean to the natural parameter, the [inverse function](https://morrison-lab.github.io/mcs/functions.html#def-inverse-function) of that [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative):
>
> $$\eta= {\mathopen{}\left(\frac{d A}{d \eta}\right)\mathclose{}}^{-1}\mathopen{}\left(\mu\right)\mathclose{}.$$

> **NOTE:**
>
> **Example 16 (The canonical links of the Poisson and Bernoulli distributions)**  
>
> In each case, [Theorem 1](#thm-log-partition-mean) says the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the log-partition function, so we differentiate it and then solve for $\eta$:
>
> - **[Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson).** In [Example 1](#exm-poisson-exponential-family), ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}$, so the mean is:
>
>   $$\begin{aligned}
>   \mu
>   &= \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
>   && \text{(the mean is the derivative of the log-partition function)}\\
>   &= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}
>   && \text{(the derivative of ${\operatorname{exp}\mathopen{}\left\{u\right\}\mathclose{}}$ is ${\operatorname{exp}\mathopen{}\left\{u\right\}\mathclose{}}$)}
>   \end{aligned}$$
>
>   The [logarithm](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) inverts the [exponential function](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-exponential-function), so $\eta= {\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}}$. The [canonical link function](#def-canonical-link) is the logarithm.
>
> - **[Bernoulli distribution](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli).** In [Example 3](#exm-bernoulli-exponential-family), ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\operatorname{log}\mathopen{}\left\{1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}\right\}\mathclose{}}$, so the mean is:
>
>   $$\begin{aligned}
>   \mu
>   &= \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
>   && \text{(the mean is the derivative of the log-partition function)}\\
>   &= \frac{{\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}}{1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}}
>   && \text{(chain rule: the derivative of } {\operatorname{log}\mathopen{}\left\{u\right\}\mathclose{}} \text{ is } 1/u \text{ times the derivative of } u \text{)}
>   \end{aligned}$$
>
>   We solve this equation for $\eta$, one operation per line:
>
>   $$\begin{aligned}
>   \mu\mathopen{}\left(1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}\right)\mathclose{} &= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}
>   && \text{(multiply both sides by } 1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} \text{)}\\
>   \mu+ \mu\, {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} &= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}
>   && \text{(distribute } \mu\text{ over the sum)}\\
>   \mu&= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} - \mu\, {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}
>   && \text{(subtract } \mu\, {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} \text{ from both sides)}\\
>   \mu&= {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} \mathopen{}\left(1 - \mu\right)\mathclose{}
>   && \text{(factor out } {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} \text{)}\\
>   {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}} &= \frac{\mu}{1 - \mu}
>   && \text{(divide both sides by } 1 - \mu\text{)}\\
>   \eta&= {\operatorname{log}\mathopen{}\left\{\frac{\mu}{1 - \mu}\right\}\mathclose{}}
>   && \text{(take the logarithm of both sides)}
>   \end{aligned}$$
>
>   The canonical link function is the [logit](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds), the function that takes a [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) to its [log odds](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds). The [diagram linking probability, odds, and log-odds](https://morrison-lab.github.io/pds/probability-basics.html#fig-prob-odds-log-odds) shows the logit as its two upper arrows, and the [expit](https://morrison-lab.github.io/mcs/functions.html#def-logistic-function), which converts back, as its two lower arrows.

# 6 Maximum likelihood in an exponential family

> **NOTE:**
>
> **Exercise 5 (The score function of an exponential family sample)** Let $X_1, \ldots, X_n$ be [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), each with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) of a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$. Let that distribution be in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$. Let the set $\Theta$ of allowed values of $\eta$ be an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval).
>
> Derive the [score function](intro-MLEs.llms.md#def-score) of the [sample](exploratory-descriptive.llms.md#def-sample) with respect to $\eta$, in terms of $T$ and $A$.

> **NOTE:**
>
> *Solution 5*. The [log-likelihood](intro-MLEs.llms.md#def-loglik) of [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [observations](exploratory-descriptive.llms.md#def-observation) is the [sum of their log-likelihoods](intro-MLEs.llms.md#thm-loglik-iid). We substitute [Equation 1](#eq-exponential-family):
>
> $$\begin{aligned}
> {\ell\mathopen{}\left(\eta\right)\mathclose{}}
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{\mathbb{f}\mathopen{}\left(x_i; \eta\right)\mathclose{}\right\}\mathclose{}}
> && \text{(independence)}\\
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}\right\}\mathclose{}}
> && \text{(}\href{#eq-exponential-family}{\text{Equation~1}}\text{)}\\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a product)}\\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}} + \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right)\mathclose{}
> && \text{(log of an exponential)}
> \end{aligned}
> \tag{14}$$
>
> We [differentiate](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) one summand with respect to $\eta$:
>
> $$\begin{aligned}
> &\frac{d }{d \eta} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}} + \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right)\mathclose{}
> && \text{(one summand)}\\
> &= \frac{d {\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}}}{d \eta} + \frac{d \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}}}{d \eta} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(derivative of a sum)}\\
> &= 0 + \frac{d \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}}}{d \eta} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(free of } \eta\text{)}\\
> &= 0 + {T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(derivative of a line)}\\
> &= {T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(add 0)}
> \end{aligned}
> \tag{15}$$
>
> The [score function](intro-MLEs.llms.md#def-score) adds these terms:
>
> $$\begin{aligned}
> {\ell'\mathopen{}\left(\eta\right)\mathclose{}}
> &= \frac{d {\ell\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(}\href{intro-MLEs.html#def-score}{\text{Definition: Score function}}\text{)}\\
> &= \sum_{i=1}^n\mathopen{}\left({T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(derivative of a sum)}\\
> &= \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - \sum_{i=1}^n\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(sum of a difference)}\\
> &= \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(add } n\text{ equal terms)}
> \end{aligned}
> \tag{16}$$

> **NOTE:**
>
> **Theorem 4 (The score of an exponential family sample is the sum of the statistic minus its mean)** Let $X_1, \ldots, X_n$ be [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), each with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) of a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$. Let that distribution be in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$. Let the set $\Theta$ of allowed values of $\eta$ be an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval). Then the [score function](intro-MLEs.llms.md#def-score) ${\ell'\mathopen{}\left(\eta\right)\mathclose{}}$ of the [sample](exploratory-descriptive.llms.md#def-sample) is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the statistic over the [observations](exploratory-descriptive.llms.md#def-observation), $\sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}}$, minus the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $n\, {\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}$ of that sum:
>
> $${\ell'\mathopen{}\left(\eta\right)\mathclose{}}
> = \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> = \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, {\mathbb{E}\mathopen{}\left[{T\mathopen{}\left(X\right)\mathclose{}}\right]\mathclose{}}
> \quad \forall\eta\in \Theta.
> \tag{17}$$
>
> Source: Dobson and Barnett [\[2, Sec. 3.3\]](#ref-dobson4e), for one observation. The same score can also be written [with the mean as the parameter](mle-models.llms.md#rem-score-natural-exponential-family).

> **NOTE:**
>
> *Proof*. The [log-likelihood](intro-MLEs.llms.md#def-loglik) of [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [observations](exploratory-descriptive.llms.md#def-observation) is the [sum of their log-likelihoods](intro-MLEs.llms.md#thm-loglik-iid). We substitute [Equation 1](#eq-exponential-family):
>
> $$\begin{aligned}
> {\ell\mathopen{}\left(\eta\right)\mathclose{}}
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{\mathbb{f}\mathopen{}\left(x_i; \eta\right)\mathclose{}\right\}\mathclose{}}
> && \text{(independence)}\\
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}} \, {\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}\right\}\mathclose{}}
> && \text{(}\href{#eq-exponential-family}{\text{Equation~1}}\text{)}\\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{\eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right\}\mathclose{}}\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a product)}\\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}} + \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right)\mathclose{}
> && \text{(log of an exponential)}
> \end{aligned}
> \tag{18}$$
>
> We [differentiate](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) one summand with respect to $\eta$:
>
> $$\begin{aligned}
> &\frac{d }{d \eta} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}} + \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}} - {A\mathopen{}\left(\eta\right)\mathclose{}}\right)\mathclose{}
> && \text{(one summand)}\\
> &= \frac{d {\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(x_i\right)\mathclose{}}}\right\}\mathclose{}}}{d \eta} + \frac{d \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}}}{d \eta} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(derivative of a sum)}\\
> &= 0 + \frac{d \eta\, {T\mathopen{}\left(x_i\right)\mathclose{}}}{d \eta} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(free of } \eta\text{)}\\
> &= 0 + {T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(derivative of a line)}\\
> &= {T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(add 0)}
> \end{aligned}
> \tag{19}$$
>
> The [score function](intro-MLEs.llms.md#def-score) adds these terms:
>
> $$\begin{aligned}
> {\ell'\mathopen{}\left(\eta\right)\mathclose{}}
> &= \frac{d {\ell\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(}\href{intro-MLEs.html#def-score}{\text{Definition: Score function}}\text{)}\\
> &= \sum_{i=1}^n\mathopen{}\left({T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(derivative of a sum)}\\
> &= \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - \sum_{i=1}^n\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(sum of a difference)}\\
> &= \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(add } n\text{ equal terms)}
> \end{aligned}
> \tag{20}$$
>
> By [Theorem 1](#thm-log-partition-mean), the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the log-partition function is the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [statistic](sufficiency.llms.md#def-statistic), which gives the second equality of [Equation 17](#eq-exponential-family-score).

> **NOTE:**
>
> **Example 17 (The score function of the cyclone counts)** The [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson) of [Example 1](#exm-poisson-exponential-family) has [natural parameter](#def-natural-parameter) $\eta= {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}$, [statistic](sufficiency.llms.md#def-statistic) ${T\mathopen{}\left(x\right)\mathclose{}} = x$, and log-partition function ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}$. The natural parameter can be any [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers). The $n= 13$ seasons had $\sum_{i=1}^nx_i= 72$ cyclones. By [Theorem 4](#thm-exponential-family-score), the [score function](intro-MLEs.llms.md#def-score) is
>
> $${\ell'\mathopen{}\left(\eta\right)\mathclose{}}
> = \sum_{i=1}^nx_i- n\, {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}
> = 72 - 13 \, {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}
> \quad \forall\eta\in \mathbb{R}.
> \tag{21}$$
>
> [Figure 1](#fig-poisson-exponential-family-score) shows this function. Where the score is positive, the model expects fewer than the 72 cyclones observed, and increasing $\eta$ increases the [likelihood](intro-MLEs.llms.md#def-lik).
>
> Code: plot the score function of the cyclone counts
>
> ``` downlit
> cyclones <- c(6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4)
> n_seasons <- length(cyclones)
> total <- sum(cyclones)
> sample_mean <- total / n_seasons
> log_sample_mean <- log(sample_mean)
> natural_parameters <- seq(1, 2.4, by = 0.01)
>
> score_curve <- tibble::tibble(
>   `Natural parameter` = natural_parameters,
>   Score = total - n_seasons * exp(natural_parameters)
> )
> zero_score <- tibble::tibble(
>   `Natural parameter` = log_sample_mean,
>   Score = 0
> )
>
> score_curve |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = `Natural parameter`, y = Score) +
>   ggplot2::geom_hline(yintercept = 0, linetype = "dashed") +
>   ggplot2::geom_line(linewidth = 1, color = "#0072B2") +
>   ggplot2::geom_point(data = zero_score, size = 3) +
>   ggplot2::theme_bw(base_size = 14)
> ```
>
> > **NOTE:**
> >
> > [![A falling curve of the score against the natural parameter, from 1 to 2.4. The score is about 37 at 1 and about -71 at 2.4. A point on the horizontal zero line marks where the curve crosses it, near 1.71.](exponential-families_files/figure-html/fig-poisson-exponential-family-score-1.png)](exponential-families_files/figure-html/fig-poisson-exponential-family-score-1.png "Figure 1: The score function of the 13 cyclone counts, against the natural parameter of the Poisson distribution. The score is the 72 cyclones observed minus the number that the model expects at each value of the natural parameter. The point marks where the score is zero.")
> >
> > Figure 1: The score function of the 13 cyclone counts, against the natural parameter of the Poisson distribution. The score is the 72 cyclones observed minus the number that the model expects at each value of the natural parameter. The point marks where the score is zero.

> **NOTE:**
>
> **Exercise 6 (The derivative of the score of an exponential family sample)** In the setting of [Theorem 4](#thm-exponential-family-score), let $n$ be the number of [observations](exploratory-descriptive.llms.md#def-observation).
>
> Express the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [score function](intro-MLEs.llms.md#def-score) ${\ell'\mathopen{}\left(\eta\right)\mathclose{}}$ in terms of $n$ and the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ of the [statistic](sufficiency.llms.md#def-statistic).

> **NOTE:**
>
> *Solution 6*. We [differentiate](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) the [score function](intro-MLEs.llms.md#def-score) and then use [Theorem 2](#thm-log-partition-variance):
>
> $$\begin{aligned}
> \frac{d {\ell'\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> &= \frac{d }{d \eta} \mathopen{}\left(\sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(}\href{#thm-exponential-family-score}{\text{Theorem~4}}\text{)}\\
> &= \frac{d }{d \eta} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d }{d \eta} \mathopen{}\left(n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(derivative of a difference)}\\
> &= 0 - \frac{d }{d \eta} \mathopen{}\left(n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(free of } \eta\text{)}\\
> &= - \frac{d }{d \eta} \mathopen{}\left(n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(subtract from 0)}\\
> &= - n\, \frac{d ^2 {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta^2}
> && \text{(constant factor)}\\
> &= - n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(}\href{#thm-log-partition-variance}{\text{Theorem~2}}\text{)}
> \end{aligned}
> \tag{22}$$

> **NOTE:**
>
> **Lemma 1 (The derivative of the score is minus the sample size times the variance of the statistic)** Let $X_1, \ldots, X_n$ be [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), each with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) of a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$. Let that distribution be in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$. Let the set $\Theta$ of allowed values of $\eta$ be an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval). Then the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [score function](intro-MLEs.llms.md#def-score) ${\ell'\mathopen{}\left(\eta\right)\mathclose{}}$ is minus the number of [observations](exploratory-descriptive.llms.md#def-observation), $n$, times the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ of the statistic:
>
> $$\frac{d {\ell'\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta} = - n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> \quad \forall\eta\in \Theta.
> \tag{23}$$

> **NOTE:**
>
> *Proof*. By [Theorem 4](#thm-exponential-family-score) and [Theorem 2](#thm-log-partition-variance):
>
> $$\begin{aligned}
> \frac{d {\ell'\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> &= \frac{d }{d \eta} \mathopen{}\left(\sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(}\href{#thm-exponential-family-score}{\text{Theorem~4}}\text{)}\\
> &= \frac{d }{d \eta} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - \frac{d }{d \eta} \mathopen{}\left(n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(derivative of a difference)}\\
> &= 0 - \frac{d }{d \eta} \mathopen{}\left(n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(free of } \eta\text{)}\\
> &= - \frac{d }{d \eta} \mathopen{}\left(n\, \frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}\right)\mathclose{}
> && \text{(subtract from 0)}\\
> &= - n\, \frac{d ^2 {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta^2}
> && \text{(constant factor)}\\
> &= - n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(}\href{#thm-log-partition-variance}{\text{Theorem~2}}\text{)}
> \end{aligned}
> \tag{24}$$

> **NOTE:**
>
> **Exercise 7 (The maximum likelihood estimate of a natural parameter)** In the setting of [Lemma 1](#lem-exponential-family-score-derivative), let the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ be positive at every value of $\eta$ in the set $\Theta$ of allowed values.
>
> Consider this equation in $\hat{\eta} \in \Theta$:
>
> $$\frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta} = \frac{1}{n} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}}.
> \tag{25}$$
>
> Show that the [solutions](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution) of [Equation 25](#eq-exponential-family-mle-exr) are the [maximum likelihood estimates](intro-MLEs.llms.md#def-mle) of $\eta$.

> **NOTE:**
>
> *Solution 7*. By [Theorem 4](#thm-exponential-family-score), the [score equation](intro-MLEs.llms.md#def-score-equation) ${\ell'\mathopen{}\left(\hat{\eta}\right)\mathclose{}} = 0$ can be rewritten one step at a time, and each step can be reversed:
>
> $$\begin{aligned}
> \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, \frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta} &= 0
> && \text{(}\href{intro-MLEs.html#def-score-equation}{\text{Definition: Score equation}}\text{)}\\
> \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} &= n\, \frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta}
> && \text{(add to both sides)}\\
> \frac{1}{n} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} &= \frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta}
> && \text{(divide both sides by } n\text{)}
> \end{aligned}
> \tag{26}$$
>
> So $\hat{\eta}$ satisfies the equation in the statement [if and only if](https://morrison-lab.github.io/mcs/chapters/propositional-logic.html#def-iff) the [score](intro-MLEs.llms.md#def-score) is zero there.
>
> **A [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) has a score of zero.** The [log-likelihood](intro-MLEs.llms.md#def-loglik) has a [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative), the score, at every allowed value. The set $\Theta$ is an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval), so the log-likelihood can have a [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) only at a [critical point](https://morrison-lab.github.io/vcods/optimization-critical-points.html#def-critical-point), where the score is zero.
>
> **A value with a score of zero is a maximum likelihood estimate.** By [Lemma 1](#lem-exponential-family-score-derivative), the derivative of the score is $- n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$, which is negative at every allowed value. So the score falls as $\eta$ increases: if it is zero at $\hat{\eta}$, then it is positive at the allowed values less than $\hat{\eta}$, and negative at the allowed values greater than $\hat{\eta}$. The log-likelihood therefore rises up to $\hat{\eta}$ and falls after it, so it is greater at $\hat{\eta}$ than at every other allowed value. A value that maximizes the log-likelihood also maximizes the [likelihood](intro-MLEs.llms.md#def-lik), by the [theorem on using the log-likelihood](intro-MLEs.llms.md#thm-mle-use-log).

> **NOTE:**
>
> **Theorem 5 (The maximum likelihood estimate makes the mean of the statistic equal its sample mean)** Let $X_1, \ldots, X_n$ be [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), each with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) of a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$. Let that distribution be in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$. Let the set $\Theta$ of allowed values of $\eta$ be an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval), and let the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ of the statistic be positive at every allowed value.
>
> An allowed value $\hat{\eta}$ is a [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of $\eta$ [if and only if](https://morrison-lab.github.io/mcs/chapters/propositional-logic.html#def-iff) the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta}$ of the statistic at that value equals the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the statistic:
>
> $$\frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta}
> = \frac{1}{n} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}}.
> \tag{27}$$

> **NOTE:**
>
> *Proof*. By [Theorem 4](#thm-exponential-family-score), the [score equation](intro-MLEs.llms.md#def-score-equation) ${\ell'\mathopen{}\left(\hat{\eta}\right)\mathclose{}} = 0$ can be rewritten one step at a time, and each step can be reversed:
>
> $$\begin{aligned}
> \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} - n\, \frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta} &= 0
> && \text{(}\href{intro-MLEs.html#def-score-equation}{\text{Definition: Score equation}}\text{)}\\
> \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} &= n\, \frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta}
> && \text{(add to both sides)}\\
> \frac{1}{n} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}} &= \frac{d {A\mathopen{}\left(\hat{\eta}\right)\mathclose{}}}{d \eta}
> && \text{(divide both sides by } n\text{)}
> \end{aligned}
> \tag{28}$$
>
> So $\hat{\eta}$ satisfies the equation in the statement [if and only if](https://morrison-lab.github.io/mcs/chapters/propositional-logic.html#def-iff) the [score](intro-MLEs.llms.md#def-score) is zero there.
>
> **A [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) has a score of zero.** The [log-likelihood](intro-MLEs.llms.md#def-loglik) has a [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative), the score, at every allowed value. The set $\Theta$ is an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval), so the log-likelihood can have a [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) only at a [critical point](https://morrison-lab.github.io/vcods/optimization-critical-points.html#def-critical-point), where the score is zero.
>
> **A value with a score of zero is a maximum likelihood estimate.** By [Lemma 1](#lem-exponential-family-score-derivative), the derivative of the score is $- n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$, which is negative at every allowed value. So the score falls as $\eta$ increases: if it is zero at $\hat{\eta}$, then it is positive at the allowed values less than $\hat{\eta}$, and negative at the allowed values greater than $\hat{\eta}$. The log-likelihood therefore rises up to $\hat{\eta}$ and falls after it, so it is greater at $\hat{\eta}$ than at every other allowed value. A value that maximizes the log-likelihood also maximizes the [likelihood](intro-MLEs.llms.md#def-lik), by the [theorem on using the log-likelihood](intro-MLEs.llms.md#thm-mle-use-log).

> **NOTE:**
>
> **Exercise 8 (The number of maximum likelihood estimates of a natural parameter)** Consider the setting of [Theorem 5](#thm-exponential-family-mle).
>
> Show that $\eta$ has no more than one [maximum likelihood estimate](intro-MLEs.llms.md#def-mle).

> **NOTE:**
>
> *Solution 8*. Let $\hat{\eta}_1$ and $\hat{\eta}_2$ be [maximum likelihood estimates](intro-MLEs.llms.md#def-mle) of $\eta$. By [Theorem 5](#thm-exponential-family-mle), both make the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [statistic](sufficiency.llms.md#def-statistic) equal its [sample mean](exploratory-descriptive.llms.md#def-sample-mean):
>
> $$\frac{d {A\mathopen{}\left(\hat{\eta}_1\right)\mathclose{}}}{d \eta}
> = \frac{1}{n} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}}
> = \frac{d {A\mathopen{}\left(\hat{\eta}_2\right)\mathclose{}}}{d \eta}.
> \tag{29}$$
>
> By [Theorem 2](#thm-log-partition-variance), the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of $\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}$ is the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$, which is positive at every allowed value. So $\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}$ rises as $\eta$ increases, and it takes different values at different allowed values. It takes the same value at the two [estimates](estimation.llms.md#def-estimate), so they are equal:
>
> $$\hat{\eta}_1 = \hat{\eta}_2.
> \tag{30}$$

> **NOTE:**
>
> **Corollary 1 (A natural parameter has no more than one maximum likelihood estimate)** Let $X_1, \ldots, X_n$ be [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), each with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) of a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$. Let that distribution be in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$. Let the set $\Theta$ of allowed values of $\eta$ be an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval), and let the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ of the statistic be positive at every allowed value. Then $\eta$ has no more than one [maximum likelihood estimate](intro-MLEs.llms.md#def-mle): any two maximum likelihood estimates $\hat{\eta}_1$ and $\hat{\eta}_2$ of $\eta$ are equal.
>
> $$\hat{\eta}_1 = \hat{\eta}_2
> \tag{31}$$

> **NOTE:**
>
> *Proof*. Let $\hat{\eta}_1$ and $\hat{\eta}_2$ be [maximum likelihood estimates](intro-MLEs.llms.md#def-mle) of $\eta$. By [Theorem 5](#thm-exponential-family-mle), both make the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of the [statistic](sufficiency.llms.md#def-statistic) equal its [sample mean](exploratory-descriptive.llms.md#def-sample-mean):
>
> $$\frac{d {A\mathopen{}\left(\hat{\eta}_1\right)\mathclose{}}}{d \eta}
> = \frac{1}{n} \sum_{i=1}^n{T\mathopen{}\left(x_i\right)\mathclose{}}
> = \frac{d {A\mathopen{}\left(\hat{\eta}_2\right)\mathclose{}}}{d \eta}.
> \tag{32}$$
>
> By [Theorem 2](#thm-log-partition-variance), the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of $\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}$ is the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$, which is positive at every allowed value. So $\frac{d {A\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}$ rises as $\eta$ increases, and it takes different values at different allowed values. It takes the same value at the two [estimates](estimation.llms.md#def-estimate), so they are equal:
>
> $$\hat{\eta}_1 = \hat{\eta}_2.
> \tag{33}$$

> **NOTE:**
>
> **Example 18 (The maximum likelihood estimate of the log odds of low birth weight)** In the births of [Example 3](#exm-bernoulli-exponential-family), 59 of the 189 babies had low birth weight. For the [Bernoulli distribution](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli), the [natural parameter](#def-natural-parameter) is the [log odds](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds), the [statistic](sufficiency.llms.md#def-statistic) is ${T\mathopen{}\left(x\right)\mathclose{}} = x$, and the log-partition function is ${A\mathopen{}\left(\eta\right)\mathclose{}} = {\operatorname{log}\mathopen{}\left\{1 + {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}\right\}\mathclose{}}$. The log odds can be any [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers), and the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of the statistic, ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = \pi\mathopen{}\left(1 - \pi\right)\mathclose{}$, is positive at each one, so [Theorem 5](#thm-exponential-family-mle) applies. [Example 16](#exm-canonical-links) finds the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the log-partition function, so [Equation 27](#eq-exponential-family-mle) becomes
>
> $$\frac{{\operatorname{exp}\mathopen{}\left\{\hat{\eta}\right\}\mathclose{}}}{1 + {\operatorname{exp}\mathopen{}\left\{\hat{\eta}\right\}\mathclose{}}}
> = \frac{1}{n} \sum_{i=1}^nx_i
> = \frac{59}{189}.
> \tag{34}$$
>
> The left side is the success [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) at log odds $\hat{\eta}$. So the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) is the log odds of the [sample mean](exploratory-descriptive.llms.md#def-sample-mean):
>
> $$\begin{aligned}
> \hat{\eta}
> &= {\operatorname{log}\mathopen{}\left\{\frac{59 / 189}{1 - 59 / 189}\right\}\mathclose{}}
> && \text{(log odds of the sample mean)}\\
> &= {\operatorname{log}\mathopen{}\left\{\frac{59 / 189}{130 / 189}\right\}\mathclose{}}
> && \text{(subtract)}\\
> &= {\operatorname{log}\mathopen{}\left\{\frac{59}{130}\right\}\mathclose{}}
> && \text{(multiply numerator and denominator by 189)}\\
> &\approx -0.79
> && \text{(take the logarithm)}
> \end{aligned}
> \tag{35}$$
>
> By [Corollary 1](#cor-exponential-family-mle-unique), ${\operatorname{log}\mathopen{}\left\{59 / 130\right\}\mathclose{}}$ is the only maximum likelihood estimate.
>
> [Figure 2](#fig-bernoulli-exponential-family-mle) shows how the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) curve and the sample mean fix the [estimate](estimation.llms.md#def-estimate).
>
> Code: plot the mean against the natural parameter
>
> ``` downlit
> low <- MASS::birthwt$low
> sample_mean <- mean(low)
> sample_log_odds <- qlogis(sample_mean)
> log_odds_grid <- seq(-5, 5, by = 0.05)
> model_means <- plogis(log_odds_grid)
>
> mean_curve <- tibble::tibble(
>   `Natural parameter` = log_odds_grid,
>   Mean = model_means
> )
> estimate <- tibble::tibble(
>   `Natural parameter` = sample_log_odds,
>   Mean = sample_mean
> )
>
> mean_curve |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = `Natural parameter`, y = Mean) +
>   ggplot2::geom_hline(yintercept = sample_mean, linetype = "dashed") +
>   ggplot2::geom_segment(
>     data = estimate,
>     ggplot2::aes(xend = `Natural parameter`),
>     yend = 0,
>     linetype = "dotted"
>   ) +
>   ggplot2::geom_line(linewidth = 1, color = "#0072B2") +
>   ggplot2::geom_point(data = estimate, size = 3) +
>   ggplot2::theme_bw(base_size = 14)
> ```
>
> > **NOTE:**
> >
> > [![A rising S-shaped curve of the mean against the natural parameter, from near 0 at -5 to near 1 at 5. A dashed horizontal line at 0.31 meets the curve at a point, and a dotted vertical line drops from there to -0.79 on the horizontal axis.](exponential-families_files/figure-html/fig-bernoulli-exponential-family-mle-1.png)](exponential-families_files/figure-html/fig-bernoulli-exponential-family-mle-1.png "Figure 2: The mean of a Bernoulli distribution against its natural parameter, the log odds. The dashed horizontal line is the sample mean of the low birth weight indicator, 59/189. The curve reaches that height at the maximum likelihood estimate, marked by the point and the dotted vertical line.")
> >
> > Figure 2: The mean of a Bernoulli distribution against its natural parameter, the log odds. The dashed horizontal line is the sample mean of the low birth weight indicator, 59/189. The curve reaches that height at the maximum likelihood estimate, marked by the point and the dotted vertical line.

> **NOTE:**
>
> **Exercise 9 (The observed information about a natural parameter)** The [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [score function](intro-MLEs.llms.md#def-score) of a [sample](exploratory-descriptive.llms.md#def-sample) from an [exponential family](#def-exponential-family), with respect to the [natural parameter](#def-natural-parameter) $\eta$, is given by [Lemma 1](#lem-exponential-family-score-derivative).
>
> Find the [observed information](intro-MLEs.llms.md#def-oinf) ${I\mathopen{}\left(\eta\right)\mathclose{}}$ of the sample.

> **NOTE:**
>
> *Solution 9*. With one parameter, the [Hessian](intro-MLEs.llms.md#def-hessian) of the [log-likelihood](intro-MLEs.llms.md#def-loglik) is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [score function](intro-MLEs.llms.md#def-score), by the [theorem on the Hessian and the score](intro-MLEs.llms.md#thm-hessian-score). So the [observed information](intro-MLEs.llms.md#def-oinf) is:
>
> $$\begin{aligned}
> {I\mathopen{}\left(\eta\right)\mathclose{}}
> &= - \frac{d {\ell'\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(}\href{intro-MLEs.html#def-oinf}{\text{Definition: Observed information matrix}}\text{)}\\
> &= - \mathopen{}\left(- n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}\right)\mathclose{}
> && \text{(}\href{#lem-exponential-family-score-derivative}{\text{Lemma~1}}\text{)}\\
> &= n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(two negatives make a positive)}
> \end{aligned}
> \tag{36}$$

> **NOTE:**
>
> **Theorem 6 (The observed information about a natural parameter is the sample size times the variance of the statistic)** Let $X_1, \ldots, X_n$ be [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), each with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) of a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$. Let that distribution be in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$. Let the set $\Theta$ of allowed values of $\eta$ be an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval). Then the [observed information](intro-MLEs.llms.md#def-oinf) ${I\mathopen{}\left(\eta\right)\mathclose{}}$ is the number of [observations](exploratory-descriptive.llms.md#def-observation), $n$, times the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ of the statistic:
>
> $${I\mathopen{}\left(\eta\right)\mathclose{}} = n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> \quad \forall\eta\in \Theta.
> \tag{37}$$

> **NOTE:**
>
> *Proof*. With one parameter, the [Hessian](intro-MLEs.llms.md#def-hessian) of the [log-likelihood](intro-MLEs.llms.md#def-loglik) is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [score function](intro-MLEs.llms.md#def-score), by the [theorem on the Hessian and the score](intro-MLEs.llms.md#thm-hessian-score). So the [observed information](intro-MLEs.llms.md#def-oinf) is:
>
> $$\begin{aligned}
> {I\mathopen{}\left(\eta\right)\mathclose{}}
> &= - \frac{d {\ell'\mathopen{}\left(\eta\right)\mathclose{}}}{d \eta}
> && \text{(}\href{intro-MLEs.html#def-oinf}{\text{Definition: Observed information matrix}}\text{)}\\
> &= - \mathopen{}\left(- n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}\right)\mathclose{}
> && \text{(}\href{#lem-exponential-family-score-derivative}{\text{Lemma~1}}\text{)}\\
> &= n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(two negatives make a positive)}
> \end{aligned}
> \tag{38}$$

> **NOTE:**
>
> **Exercise 10 (The expected information about a natural parameter)** Consider the setting of [Theorem 6](#thm-exponential-family-observed-information).
>
> Find the [expected information](intro-MLEs.llms.md#def-einf) ${\mathcal{I}\mathopen{}\left(\eta\right)\mathclose{}}$ of the [sample](exploratory-descriptive.llms.md#def-sample).

> **NOTE:**
>
> *Solution 10*. The [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ depends on $\eta$, but not on the [observations](exploratory-descriptive.llms.md#def-observation). So by [Theorem 6](#thm-exponential-family-observed-information), the [observed information](intro-MLEs.llms.md#def-oinf) is not random, and it equals its own [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation), the [expected information](intro-MLEs.llms.md#def-einf):
>
> $$\begin{aligned}
> {\mathcal{I}\mathopen{}\left(\eta\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{I\mathopen{}\left(\eta\right)\mathclose{}}\right]\mathclose{}}
> && \text{(definition of the expected information)}\\
> &= {\mathbb{E}\mathopen{}\left[n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}\right]\mathclose{}}
> && \text{(}\href{#thm-exponential-family-observed-information}{\text{Theorem~6}}\text{)}\\
> &= n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(the mean of a constant is the constant)}
> \end{aligned}
> \tag{39}$$

> **NOTE:**
>
> **Corollary 2 (The expected information about a natural parameter is the sample size times the variance of the statistic)** Let $X_1, \ldots, X_n$ be [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), each with the [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) of a [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) $X$. Let that distribution be in an [exponential family](#def-exponential-family) with [natural parameter](#def-natural-parameter) $\eta$, [statistic](sufficiency.llms.md#def-statistic) $T$, and log-partition function $A$. Let the set $\Theta$ of allowed values of $\eta$ be an [open interval](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-open-interval). Then the [expected information](intro-MLEs.llms.md#def-einf) ${\mathcal{I}\mathopen{}\left(\eta\right)\mathclose{}}$ is the number of [observations](exploratory-descriptive.llms.md#def-observation), $n$, times the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ of the statistic:
>
> $${\mathcal{I}\mathopen{}\left(\eta\right)\mathclose{}} = n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> \quad \forall\eta\in \Theta.
> \tag{40}$$
>
> Source: Dobson and Barnett [\[2, Sec. 3.3\]](#ref-dobson4e), for one observation.

> **NOTE:**
>
> *Proof*. The [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}$ depends on $\eta$, but not on the [observations](exploratory-descriptive.llms.md#def-observation). So by [Theorem 6](#thm-exponential-family-observed-information), the [observed information](intro-MLEs.llms.md#def-oinf) is not random, and it equals its own [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation), the [expected information](intro-MLEs.llms.md#def-einf):
>
> $$\begin{aligned}
> {\mathcal{I}\mathopen{}\left(\eta\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{I\mathopen{}\left(\eta\right)\mathclose{}}\right]\mathclose{}}
> && \text{(definition of the expected information)}\\
> &= {\mathbb{E}\mathopen{}\left[n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}\right]\mathclose{}}
> && \text{(}\href{#thm-exponential-family-observed-information}{\text{Theorem~6}}\text{)}\\
> &= n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(the mean of a constant is the constant)}
> \end{aligned}
> \tag{41}$$

> **NOTE:**
>
> **Example 19 (The information about the natural parameter in the cyclone counts)**  
>
> For the [Poisson distribution](https://morrison-lab.github.io/pds/distributions.html#def-poisson), the [statistic](sufficiency.llms.md#def-statistic) is the count itself, ${T\mathopen{}\left(X\right)\mathclose{}} = X$. By [Example 7](#exm-poisson-log-partition-variance), its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) is ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = {\operatorname{exp}\mathopen{}\left\{\eta\right\}\mathclose{}}$, which is positive at every [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) $\eta$. By [Theorem 5](#thm-exponential-family-mle), the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) from the 13 cyclone counts satisfies ${\operatorname{exp}\mathopen{}\left\{\hat{\eta}\right\}\mathclose{}} = 72 / 13$. At $\hat{\eta}$, [Corollary 2](#cor-exponential-family-expected-information) gives:
>
> $$\begin{aligned}
> {\mathcal{I}\mathopen{}\left(\hat{\eta}\right)\mathclose{}}
> &= n\, {\operatorname{Var}\mathopen{}\left({T\mathopen{}\left(X\right)\mathclose{}}\right)\mathclose{}}
> && \text{(}\href{#cor-exponential-family-expected-information}{\text{Corollary~2}}\text{)}\\
> &= n\, {\operatorname{exp}\mathopen{}\left\{\hat{\eta}\right\}\mathclose{}}
> && \text{(}\href{#exm-poisson-log-partition-variance}{\text{Example~7}}\text{)}\\
> &= 13 \cdot\frac{72}{13}
> && \text{(substitute the counts)}\\
> &= 72
> && \text{(multiply)}
> \end{aligned}
> \tag{42}$$
>
> By the [central limit theorem for maximum likelihood estimates](intro-MLEs.llms.md#thm-dist-mle), the [estimator](estimation.llms.md#def-estimator) has a variance of about $1 / {\mathcal{I}\mathopen{}\left(\eta\right)\mathclose{}}$ when the number of [observations](exploratory-descriptive.llms.md#def-observation) is large. Evaluating the information at $\hat{\eta}$ [estimates](estimation.llms.md#def-estimate) that variance as $1 / 72$. Software for [generalized linear models](#def-glm) finds the same number. We fit a [generalized linear model](#def-glm) that has only an [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term), which is $\eta$, and take the [reciprocal](https://morrison-lab.github.io/mcs/chapters/sets.html#def-reciprocal) of the estimated variance that the software reports.
>
> ## R
>
> Show code
>
> ``` downlit
> cyclones <- c(6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4)
> fit <- glm(cyclones ~ 1, family = poisson)
>
> coefficients <- coef(fit)
> estimate <- unname(coefficients)
> covariance <- vcov(fit)
> estimated_variance <- covariance[1, 1]
> information <- 1 / estimated_variance
>
> tibble::tibble(estimate, information)
> ```
>
> ## Python
>
> Show code
>
> ``` python
> import numpy as np
> import pandas as pd
> import statsmodels.api as sm
>
> cyclones = np.array([6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4])
> intercept_column = np.ones_like(cyclones)
> family = sm.families.Poisson()
> fit = sm.GLM(cyclones, intercept_column, family=family).fit()
>
> covariance = fit.cov_params()
> estimated_variance = np.diag(covariance)
>
> pd.DataFrame(
>     {
>         "estimate": fit.params,
>         "information": 1 / estimated_variance,
>     }
> )
> #>    estimate  information
> #> 0  1.711717    72.000002
> ```
>
> The estimate is 1.712, which is the [logarithm](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) of 72/13, and the information is 72.

# 7 Further reading

- The [logistic regression](https://morrison-lab.github.io/rme/chapters/logistic-regression.html) chapter of the regression notes uses the [log odds](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds) as its link. Linear models with a link function are called generalized linear models [\[2, Ch. 3\]](#ref-dobson4e).

- The [Fall 2024 course site for UC Berkeley’s Stat 210A, *Theoretical Statistics*](https://stat210a.berkeley.edu/fall-2024/) (Will Fithian) has a course reader on exponential families, sufficiency, completeness and [unbiased](estimation.llms.md#def-unbiased) estimation.

# Definitions on this page

- [Definition 1 (Exponential family)](#def-exponential-family)
- [Definition 2 (Natural parameter)](#def-natural-parameter)
- [Definition 3 (Link function)](#def-link-function)
- [Definition 4 (Generalized linear model, GLM)](#def-glm)
- [Definition 5 (Interaction term, product term)](#def-interaction-term)
- [Definition 6 (Interaction)](#def-interaction)
- [Definition 7 (Saturated model of a GLM, full model, maximal model)](#def-glm-saturated-model)
- [Definition 8 (Deviance of a GLM, residual deviance)](#def-glm-deviance)
- [Definition 9 (Null deviance of a GLM)](#def-glm-null-deviance)
- [Definition 10 (Canonical link function)](#def-canonical-link)

# References

\[1\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[2\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[3\]

D. W. Hosmer and S. Lemeshow, *Applied logistic regression*. New York: Wiley, 1989.

\[4\]

W. N. Venables and B. D. Ripley, *Modern applied statistics with S*, 4th ed. New York: Springer, 2002. doi: [10.1007/978-0-387-21706-2](https://doi.org/10.1007/978-0-387-21706-2).

\[5\]

Wikipedia contributors, “Link function — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Link_function>

\[6\]

Wiktionary contributors, “GLM — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/GLM>

\[7\]

Wikipedia contributors, “Generalized linear model — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Generalized_linear_model>

\[8\]

Wikipedia contributors, “Interaction (statistics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Interaction_(statistics)>

\[9\]

Wikipedia contributors, “Product term — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Product_term>

\[10\]

Wiktionary contributors, “Interaction — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/interaction>

\[11\]

Wikipedia contributors, “Saturated model — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Saturated_model>

\[12\]

Wiktionary contributors, “Full — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/full>

\[13\]

Wiktionary contributors, “Maximal — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/maximal>

\[14\]

Wiktionary contributors, “Model — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/model>

\[15\]

Wikipedia contributors, “Deviance (statistics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Deviance_%28statistics%29>

\[16\]

Wiktionary contributors, “Residual — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/residual>

\[17\]

Wiktionary contributors, “Deviance — Wiktionary, the free dictionary.” 2026. Available: <https://en.wiktionary.org/wiki/deviance>

Back to top
