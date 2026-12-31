# Maximum Likelihood Examples with Data

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2026-12-31 13:00:48 (PST)

# 1 Example: maximum likelihood for tropical cyclones in Australia

Adapted from [\[1, Sec. 1.6.5\]](#ref-dobson4e).

### 1.0.1 Data

[Table 1](#tbl-cyclones-data) records the number of tropical cyclones in northeastern Australia during 13 November-to-April cyclone seasons, from 1956/57 to 1968/69 [\[1, Sec. 1.6.5\]](#ref-dobson4e). [Figure 1](#fig-dobson-cyclone-time-series) graphs the number of cyclones by season. Let $X_i$ represent the number of cyclones in season $i$, and $x_i$ its observed value.

> **NOTE:**
>
> Show code
>
> ``` downlit
> cyclones <- tibble::tibble(
>   years = c(
>     "1956/7", "1957/8", "1958/9", "1959/60", "1960/1", "1961/2", "1962/3",
>     "1963/4", "1964/5", "1965/6", "1966/7", "1967/8", "1968/9"
>   ),
>   season = 1:13,
>   number = c(6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4)
> )
> cyclones |> knitr::kable()
> ```
>
> | years   | season | number |
> |:--------|-------:|-------:|
> | 1956/7  |      1 |      6 |
> | 1957/8  |      2 |      5 |
> | 1958/9  |      3 |      4 |
> | 1959/60 |      4 |      6 |
> | 1960/1  |      5 |      6 |
> | 1961/2  |      6 |      3 |
> | 1962/3  |      7 |     12 |
> | 1963/4  |      8 |      7 |
> | 1964/5  |      9 |      4 |
> | 1965/6  |     10 |      2 |
> | 1966/7  |     11 |      6 |
> | 1967/8  |     12 |      7 |
> | 1968/9  |     13 |      4 |
>
> Table 1: Number of tropical cyclones during each November-to-April season in northeastern Australia [\[1, Sec. 1.6.5\]](#ref-dobson4e)

### 1.0.2 Exploratory analysis

Suppose we want to learn how many cyclones to expect per season.

> **NOTE:**
>
> Show code
>
> ``` downlit
> cyclones |>
>   dplyr::mutate(years = factor(years, levels = years)) |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = years, y = number, group = 1) +
>   ggplot2::geom_point() +
>   ggplot2::geom_line() +
>   ggplot2::xlab("Season") +
>   ggplot2::ylab("Number of cyclones") +
>   ggplot2::expand_limits(y = 0) +
>   ggplot2::theme(axis.text.x = ggplot2::element_text(vjust = .5, angle = 45))
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-2-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-2-1.png "Figure 1: Number of tropical cyclones per season in northeastern Australia, 1956/57 to 1968/69")
>
> Figure 1: Number of tropical cyclones per season in northeastern Australia, 1956/57 to 1968/69

[Figure 1](#fig-dobson-cyclone-time-series) shows no obvious trend, and no obvious correlation between adjacent seasons, so we assume that the seasons’ counts are mutually independent. We also assume that they are identically distributed, with a common distribution $\Pr(X = x)$; the expression has no index $i$, because the distribution is the same for every season.

[Figure 2](#fig-cyclones-bar-plot) shows the empirical distribution of the counts.

> **NOTE:**
>
> Show code
>
> ``` downlit
> cyclones |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = number) +
>   ggplot2::geom_bar() +
>   ggplot2::expand_limits(x = 0) +
>   ggplot2::xlab("Number of cyclones") +
>   ggplot2::ylab("Count (number of seasons)")
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-3-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-3-1.png "Figure 2: Bar plot of cyclones per season")
>
> Figure 2: Bar plot of cyclones per season

[Table 2](#tbl-dobson-cyclones-sumstat) provides summary statistics.

> **NOTE:**
>
> Show code
>
> ``` downlit
> n <- nrow(cyclones)
> sumx <- sum(cyclones$number)
> xbar <- mean(cyclones$number)
> tibble::tibble(
>   seasons = n,
>   total = sumx,
>   mean = xbar,
>   variance = var(cyclones$number)
> ) |>
>   knitr::kable(digits = 2)
> ```
>
> | seasons | total | mean | variance |
> |--------:|------:|-----:|---------:|
> |      13 |    72 | 5.54 |      6.1 |
>
> Table 2: Summary statistics for the `cyclones` data

### 1.0.3 Model

We want to estimate $\Pr(X = x)$; that is, $\Pr(X = x)$ is our [estimand](estimation.llms.md#def-estimand).

We could estimate $\Pr(X = x)$ for each value of $x$ in $0, 1, 2, \ldots$ separately (“nonparametrically”), using the fraction of our data with $X_i= x$; but then we would be estimating an infinite set of parameters from 13 observations, and each estimate would be imprecise. A parametric model, with a few parameters, will probably do better.

> **NOTE:**
>
> **Exercise 1 (Choosing a distribution family)** What parametric family of probability distributions might we use to model this empirical distribution?

> **NOTE:**
>
> *Solution 1*. The Poisson family. The data are counts, which can take any non-negative integer value. The binomial family also models counts, but a binomial count has an upper limit (its number of trials), and there is no natural upper limit on the number of cyclones in a season.

> **NOTE:**
>
> **Exercise 2 (The Poisson probability mass function)** Write down the Poisson distribution’s probability mass function.

> **NOTE:**
>
> *Solution 2*. $$\Pr(X = x) = \frac{{\lambda}^{x} e^{-{\lambda}}}{x!}, \quad x \in \mathopen{}\left\{0, 1, 2, \ldots\right\}\mathclose{} \tag{1}$$

### 1.0.4 Estimating the model parameters using maximum likelihood

We can estimate the parameter ${\lambda}$ using maximum likelihood estimation.

> **NOTE:**
>
> **Exercise 3 (Likelihood of one observation)** Write down the [likelihood](intro-MLEs.llms.md#def-lik-obs) of a single observation $x$, according to the Poisson model.

> **NOTE:**
>
> *Solution 3*. $$\begin{aligned}
> \mathcal{L}({\lambda}; x)
> &\stackrel{\text{def}}{=}\Pr(X = x)
> && \text{(definition of likelihood)}\\
> &= \frac{{\lambda}^x e^{-{\lambda}}}{x!}
> && \text{(Poisson PMF)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 4 (Model parameters)** Write down the vector of parameters in the model.

> **NOTE:**
>
> *Solution 4*. There is only one parameter, ${\lambda}$:
>
> $$\theta= ({\lambda})$$

> **NOTE:**
>
> **Exercise 5 (Mean and variance)** Write down the population mean and variance of a single observation from the model, as functions of the parameters.

> **NOTE:**
>
> *Solution 5*.
>
> - Population mean: ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}} = {\lambda}$.
> - Population variance: ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = {\lambda}$.
>
> The sample mean and variance in [Table 2](#tbl-dobson-cyclones-sumstat) are of similar size, as the model implies.

> **NOTE:**
>
> **Exercise 6 (Likelihood of the dataset)** Write down the likelihood of the full dataset.

> **NOTE:**
>
> *Solution 6*. $$\begin{aligned}
> \mathcal{L}({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &\stackrel{\text{def}}{=}\Pr(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> && \text{(definition of likelihood)}\\
> &= \Pr(X_1 = x_1, X_2 = x_2, \ldots, X_{13} = x_{13})
> && \text{(write out the vector)}\\
> &= \prod_{i=1}^{13} \Pr(X_i= x_i)
> && \text{(independence)}\\
> &= \prod_{i=1}^{13} \frac{{\lambda}^{x_i} e^{-{\lambda}}}{x_i!}
> && \text{(Poisson PMF)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 7 (Graphing the likelihood)** Graph the likelihood as a function of ${\lambda}$.

> **NOTE:**
>
> *Solution 7*.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > # `cyclones` is defined earlier on the page:
> > # nolint next: object_usage_linter.
> > lik <- function(lambda, y = cyclones$number, n = length(y)) {
> >   lambda^sum(y) * exp(-n * lambda) / prod(factorial(y))
> > }
> >
> > lik_plot <-
> >   ggplot2::ggplot() +
> >   ggplot2::geom_function(fun = lik, n = 1001) +
> >   ggplot2::xlim(min(cyclones$number), max(cyclones$number)) +
> >   ggplot2::ylab("likelihood") +
> >   ggplot2::xlab("lambda")
> >
> > print(lik_plot)
> > ```
> >
> > [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-5-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-5-1.png "Figure 3: Likelihood of the cyclone data")
> >
> > Figure 3: Likelihood of the cyclone data

> **NOTE:**
>
> **Exercise 8 (Log-likelihood of the dataset)** Write down the log-likelihood of the full dataset.

> **NOTE:**
>
> *Solution 8*. $$\begin{aligned}
> \ell({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &\stackrel{\text{def}}{=}{\operatorname{log}\mathopen{}\left\{\mathcal{L}({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})\right\}\mathclose{}}
> && \text{(definition of log-likelihood)}\\
> &= {\operatorname{log}\mathopen{}\left\{\prod_{i=1}^n\frac{{\lambda}^{x_i} e^{-{\lambda}}}{x_i!}\right\}\mathclose{}}
> && \text{(likelihood of the dataset)}\\
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{\frac{{\lambda}^{x_i} e^{-{\lambda}}}{x_i!}\right\}\mathclose{}}
> && \text{(log of a product)}\\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{\lambda}^{x_i}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{e^{-{\lambda}}\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a product and of a quotient)}\\
> &= \sum_{i=1}^n\mathopen{}\left(x_i{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - {\lambda}- {\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a power; $\log e^{a} = a$)}\\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{} {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - n{\lambda}- \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}
> && \text{(distribute the sum over the terms)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 9 (Graphing the log-likelihood)** Graph the log-likelihood as a function of ${\lambda}$.

> **NOTE:**
>
> *Solution 9*.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > # `cyclones` is defined earlier on the page:
> > # nolint next: object_usage_linter.
> > loglik <- function(lambda, y = cyclones$number, n = length(y)) {
> >   sum(y) * log(lambda) - n * lambda - sum(lfactorial(y))
> > }
> >
> > ll_plot <- ggplot2::ggplot() +
> >   ggplot2::geom_function(fun = loglik, n = 1001) +
> >   ggplot2::xlim(min(cyclones$number), max(cyclones$number)) +
> >   ggplot2::ylab("log-likelihood") +
> >   ggplot2::xlab("lambda")
> > ll_plot
> > ```
> >
> > [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-6-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-6-1.png "Figure 4: Log-likelihood of the cyclone data")
> >
> > Figure 4: Log-likelihood of the cyclone data

#### 1.0.4.1 The score function

> **NOTE:**
>
> **Exercise 10 (Score function of the dataset)** Derive the [score function](intro-MLEs.llms.md#def-score) for the dataset.

> **NOTE:**
>
> *Solution 10*. The score function is the first derivative of the log-likelihood from [Exercise 8](#exr-sample-llik):
>
> $$\begin{aligned}
> \ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &\stackrel{\text{def}}{=}\frac{\partial}{\partial {\lambda}}\mathopen{}\left(\mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - n{\lambda}- \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right)\mathclose{}
> && \text{(definition of the score)}\\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}\frac{\partial}{\partial {\lambda}}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - n\frac{\partial}{\partial {\lambda}}{\lambda}- \frac{\partial}{\partial {\lambda}}\sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}
> && \text{(linearity of differentiation)}\\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}\frac{1}{{\lambda}} - n - 0
> && \text{(derivatives of $\log {\lambda}$, ${\lambda}$, and a constant)}\\
> &= \frac{n \bar x}{{\lambda}} - n
> && \text{($\textstyle\sum_{i=1}^nx_i= n \bar x$)}
> \end{aligned}$$
>
> For the cyclone data, $n = 13$ and $n \bar x = 72$, so $\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = 72/{\lambda}- 13$.

> **NOTE:**
>
> **Exercise 11 (Graphing the score function)** Graph the score function.

> **NOTE:**
>
> *Solution 11*.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > # `cyclones` is defined earlier on the page:
> > # nolint next: object_usage_linter.
> > score <- function(lambda, y = cyclones$number, n = length(y)) {
> >   (sum(y) / lambda) - n
> > }
> >
> > ggplot2::ggplot() +
> >   ggplot2::geom_function(fun = score, n = 1001) +
> >   ggplot2::xlim(min(cyclones$number), max(cyclones$number)) +
> >   ggplot2::ylab("l'(lambda)") +
> >   ggplot2::xlab("lambda") +
> >   ggplot2::geom_hline(yintercept = 0, col = "red")
> > ```
> >
> > [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-7-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-7-1.png "Figure 5: Score function of the cyclone data")
> >
> > Figure 5: Score function of the cyclone data

#### 1.0.4.2 The Hessian

> **NOTE:**
>
> **Exercise 12 (Hessian)** Derive the [Hessian](intro-MLEs.llms.md#def-hessian).

> **NOTE:**
>
> *Solution 12*. With one parameter, the Hessian is the second derivative of the log-likelihood, which is the derivative of the score from [Exercise 10](#exr-cyclone-score-fn):
>
> $$\begin{aligned}
> \ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left(\frac{n \bar x}{{\lambda}} - n\right)\mathclose{}
> && \text{(differentiate the score)}\\
> &= n \bar x \frac{\partial}{\partial {\lambda}}\frac{1}{{\lambda}} - \frac{\partial}{\partial {\lambda}} n
> && \text{(linearity of differentiation)}\\
> &= -\frac{n \bar x}{{\lambda}^2}
> && \text{($\tfrac{d}{d{\lambda}}{\lambda}^{-1} = -{\lambda}^{-2}$; $n$ is constant)}
> \end{aligned}$$
>
> For the cyclone data, $\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = -72/{\lambda}^2$.

> **NOTE:**
>
> **Exercise 13 (Graphing the Hessian)** Graph the Hessian.

> **NOTE:**
>
> *Solution 13*.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > # `cyclones` is defined earlier on the page:
> > # nolint next: object_usage_linter.
> > hessian <- function(lambda, y = cyclones$number, n = length(y)) {
> >   -sum(y) / (lambda^2)
> > }
> >
> > ggplot2::ggplot() +
> >   ggplot2::geom_function(fun = hessian, n = 1001) +
> >   ggplot2::xlim(min(cyclones$number), max(cyclones$number)) +
> >   ggplot2::ylab("l''(lambda)") +
> >   ggplot2::xlab("lambda") +
> >   ggplot2::geom_hline(yintercept = 0, col = "red")
> > ```
> >
> > [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-8-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-8-1.png "Figure 6: Hessian of the cyclone data’s log-likelihood")
> >
> > Figure 6: Hessian of the cyclone data’s log-likelihood

> **NOTE:**
>
> **Exercise 14 (Score equation)** State the [score equation](intro-MLEs.llms.md#def-score-equation).

> **NOTE:**
>
> *Solution 14*. $$\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = 0$$

### 1.0.5 Finding the MLE analytically

In this example, we can find the MLE of ${\lambda}$ by solving the score equation algebraically.

> **NOTE:**
>
> **Exercise 15 (Solving the score equation)** Solve the score equation from [Exercise 14](#exr-score-equation) for ${\lambda}$, using the score from [Exercise 10](#exr-cyclone-score-fn).

> **NOTE:**
>
> *Solution 15*. $$\begin{aligned}
> 0 &= \frac{n \bar x}{{\lambda}} - n
> && \text{(score of the dataset)}\\
> n &= \frac{n \bar x}{{\lambda}}
> && \text{(add $n$ to both sides)}\\
> n{\lambda}&= n \bar x
> && \text{(multiply both sides by ${\lambda}> 0$)}\\
> {\lambda}&= \bar x
> && \text{(divide both sides by $n$)}
> \end{aligned}$$

Call this solution of the score equation $\tilde {\lambda}$ for now:

$$\tilde {\lambda}\stackrel{\text{def}}{=}\bar x$$

> **NOTE:**
>
> **Exercise 16 (Checking the second derivative)** Confirm that the Hessian $\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ is negative when evaluated at $\tilde {\lambda}$, using [Exercise 12](#exr-hessian).

> **NOTE:**
>
> *Solution 16*. $$\begin{aligned}
> \ell''(\tilde{\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= -\frac{n \bar x}{\tilde{\lambda}^2}
> && \text{(Hessian of the log-likelihood)}\\
> &= -\frac{n \bar x}{\bar x^2}
> && \text{(substitute $\tilde{\lambda}= \bar x$)}\\
> &= -\frac{n}{\bar x}
> && \text{(cancel one factor of $\bar x$)}\\
> &< 0
> && \text{($n > 0$ and $\bar x > 0$)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 17 (Identifying the MLE)** Draw conclusions about the MLE of ${\lambda}$.

> **NOTE:**
>
> *Solution 17*. Since $\ell''(\tilde {\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) < 0$, $\tilde {\lambda}$ is a local maximizer of the log-likelihood. Moreover, $\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = -n\bar x/{\lambda}^2 < 0$ for every ${\lambda}> 0$, so the log-likelihood is strictly concave, and a local maximizer of a strictly concave function is its unique global maximizer. So $\tilde {\lambda}$ maximizes $\ell$, and therefore $\mathcal{L}$:
>
> ``` downlit
> mle <- mean(cyclones$number)
> mle
> #> [1] 5.53846
> ```
>
> $$\begin{aligned}
> \hat{{\lambda}}_{\text{ML}}
> &= \bar x\\
> &= 5.538
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 18 (Graphing the MLE)** Graph the log-likelihood with the MLE superimposed.

> **NOTE:**
>
> *Solution 18*.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > mle_data <- tibble::tibble(x = mle, y = loglik(mle))
> > ll_plot +
> >   ggplot2::geom_point(data = mle_data, ggplot2::aes(x = x, y = y), col = "red")
> > ```
> >
> > [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-9-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-9-1.png "Figure 7: Log-likelihood of the cyclone data, with the MLE marked in red")
> >
> > Figure 7: Log-likelihood of the cyclone data, with the MLE marked in red

[Figure 8](#fig-obs-inf-matrix) graphs the [observed information](intro-MLEs.llms.md#def-oinf), $I({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = -\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.

> **NOTE:**
>
> Show code
>
> ``` downlit
> obs_inf <- function(...) -hessian(...) # nolint: object_usage_linter.
> ggplot2::ggplot() +
>   ggplot2::geom_function(fun = obs_inf, n = 1001) +
>   ggplot2::xlim(min(cyclones$number), max(cyclones$number)) +
>   ggplot2::ylab("I(lambda)") +
>   ggplot2::xlab("lambda") +
>   ggplot2::geom_hline(yintercept = 0, col = "red")
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-10-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-10-1.png "Figure 8: Observed information of the cyclone data")
>
> Figure 8: Observed information of the cyclone data

> **NOTE:**
>
> **Example 1 (More seasons give more information)** [Figure 9](#fig-cyclone-information-seasons) graphs the [log-likelihood](intro-MLEs.llms.md#def-loglik) of the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) model, minus its [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) value, for the first 4 [observations](exploratory-descriptive.llms.md#def-observation) of the cyclone [data set](model-validation.llms.md#def-data-set) alone and for all 13 seasons. By the [Information for Poisson data](intro-MLEs.llms.md#exm-information-poisson) example, the [observed information](intro-MLEs.llms.md#def-oinf) at the MLE $\hat{{\lambda}}= {\bar{x}}$ is $\sum_{i=1}^nx_i/ \hat{{\lambda}}^2 = n/ \hat{{\lambda}}$. It is 0.76 for the first 4 seasons and 2.35 for all 13. So the 13-season curve falls away from its peak more steeply. It drops below $-4$ for values of ${\lambda}$ well inside the plotted range, while the 4-season curve stays above $-4$ across the whole range. The remark on [why the negative Hessian is called information](intro-MLEs.llms.md#rem-why-information), on the overview page, explains what that steeper fall means.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > cyclone_rel_llik |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = `mean cyclones per season`,
> >     y = `log-likelihood minus its maximum`,
> >     linetype = data
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::coord_cartesian(ylim = llik_floor)
> > ```
> >
> > [![Two downward-opening curves of the log-likelihood minus its maximum against the mean number of cyclones per season, from 3 to 9. Each curve peaks at 0 at its maximum likelihood estimate, 5.25 for the first 4 seasons and 5.54 for all 13. The curve for all 13 seasons is narrower and falls below -4 well inside the range, while the curve for 4 seasons stays above -4 across the whole range.](mle-data-examples_files/figure-revealjs/unnamed-chunk-12-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-12-1.png "Figure 9: Log-likelihood of the Poisson model for the cyclone data set,  minus its maximum, using the first 4 observations and using all 13")
> >
> > Figure 9: [Log-likelihood](intro-MLEs.llms.md#def-loglik) of the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) model for the cyclone [data set](model-validation.llms.md#def-data-set), minus its [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum), using the first 4 [observations](exploratory-descriptive.llms.md#def-observation) and using all 13

### 1.0.6 Finding the MLE using the Newton-Raphson algorithm

#### 1.0.6.1 Iterative maximization

When we cannot solve the score equation $\ell'(\theta) = 0$ algebraically, we can search for its solution numerically [\[1, Ch. 4\]](#ref-dobson4e).

> **NOTE:**
>
> **Definition 1 (Newton-Raphson algorithm)** The **Newton-Raphson algorithm** for solving the score equation $\ell'(\theta) = 0$ starts from an initial guess ${\widehat{\theta}}^*$ and repeats the update
>
> $$\begin{aligned}
> {\widehat{\theta}}^*
> &\leftarrow {\widehat{\theta}}^* - {\mathopen{}\left({\ell''\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; {\widehat{\theta}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; {\widehat{\theta}}^*\right)\mathclose{}}\\
> &= {\widehat{\theta}}^* + {\mathopen{}\left({I\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; {\widehat{\theta}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; {\widehat{\theta}}^*\right)\mathclose{}}
> \end{aligned}$$
>
> until the estimate stops changing.

The second line of the update uses $I= -\ell''$ ([observed information](intro-MLEs.llms.md#def-oinf)). The algorithm is [Newton’s method](https://morrison-lab.github.io/vcods/optimization-newton.html#def-newton-method) from the [vector calculus](https://morrison-lab.github.io/vcods/) notes, applied to the negative of the [log-likelihood](intro-MLEs.llms.md#def-loglik).

The update comes from approximating the score function near ${\widehat{\theta}}^*$ by its first-order [Taylor polynomial](https://en.wikipedia.org/wiki/Taylor%27s_theorem):

$$\begin{aligned}
\ell'(\theta)
&\approx \ell'^*(\theta)\\
&\stackrel{\text{def}}{=}\ell'({\widehat{\theta}}^*) + \ell''({\widehat{\theta}}^*)(\theta- {\widehat{\theta}}^*)
\end{aligned}$$

The approximate score function $\ell'^*(\theta)$ is linear in $\theta$, so the approximate score equation $\ell'^*(\theta) = 0$ is easy to solve:

$$\begin{aligned}
0 &= \ell'({\widehat{\theta}}^*) + \ell''({\widehat{\theta}}^*)(\theta- {\widehat{\theta}}^*)
&& \text{(set $\ell'^*(\theta) = 0$)}\\
-\ell'({\widehat{\theta}}^*) &= \ell''({\widehat{\theta}}^*)(\theta- {\widehat{\theta}}^*)
&& \text{(subtract $\ell'({\widehat{\theta}}^*)$)}\\
-{\mathopen{}\left(\ell''({\widehat{\theta}}^*)\right)\mathclose{}}^{-1}\ell'({\widehat{\theta}}^*) &= \theta- {\widehat{\theta}}^*
&& \text{(multiply by ${\mathopen{}\left(\ell''({\widehat{\theta}}^*)\right)\mathclose{}}^{-1}$ on the left)}\\
\theta&= {\widehat{\theta}}^* - {\mathopen{}\left(\ell''({\widehat{\theta}}^*)\right)\mathclose{}}^{-1}\ell'({\widehat{\theta}}^*)
&& \text{(add ${\widehat{\theta}}^*$)}
\end{aligned}$$

and the solution becomes the next guess.

> **NOTE:**
>
> **Definition 2 (Fisher scoring (method of scoring))** **Fisher scoring** (also called the **method of scoring**) is the [Newton-Raphson algorithm](#def-newton-raphson) with the observed information $I(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; {\widehat{\theta}}^*)$ in the update replaced by the [expected information](intro-MLEs.llms.md#def-einf) $\mathcal{I}({\widehat{\theta}}^*)$:
>
> $${\widehat{\theta}}^* \leftarrow {\widehat{\theta}}^* + {\mathopen{}\left({\mathcal{I}\mathopen{}\left({\widehat{\theta}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; {\widehat{\theta}}^*\right)\mathclose{}}$$

The expected information is sometimes simpler to compute than the observed information.

> **NOTE:**
>
> **Example 2 (Fisher scoring for Poisson data)** For $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$, the score is $\ell'({\lambda}) = n\bar x/{\lambda}- n$ and the expected information is $\mathcal{I}({\lambda}) = n/{\lambda}$ ([Information for Poisson data](intro-MLEs.llms.md#exm-information-poisson)), so one [Fisher scoring](#def-fisher-scoring) step from any ${\widehat{\lambda}}^*> 0$ gives:
>
> $$\begin{aligned}
> {\widehat{\lambda}}^*+ {\mathopen{}\left(\mathcal{I}({\widehat{\lambda}}^*)\right)\mathclose{}}^{-1} \ell'({\widehat{\lambda}}^*)
> &= {\widehat{\lambda}}^*+ \frac{{\widehat{\lambda}}^*}{n}\mathopen{}\left(\frac{n\bar x}{{\widehat{\lambda}}^*} - n\right)\mathclose{}
> && \text{(substitute $\mathcal{I}$ and $\ell'$)}\\
> &= {\widehat{\lambda}}^*+ \bar x - {\widehat{\lambda}}^*
> && \text{(distribute ${\widehat{\lambda}}^*/n$)}\\
> &= \bar x
> && \text{(cancel ${\widehat{\lambda}}^*$)}
> \end{aligned}$$
>
> So Fisher scoring reaches the MLE $\bar x$ in one step, while Newton-Raphson needs several ([Table 3](#tbl-mle-converge)).
>
> [Figure 10](#fig-fisher-scoring-poisson) illustrates this result for the cyclone data. Each method replaces the [score function](intro-MLEs.llms.md#def-score) by a line through $\mathopen{}\left({\widehat{\lambda}}^*, \ell'({\widehat{\lambda}}^*)\right)\mathclose{}$ and takes the line’s zero as its next [estimate](estimation.llms.md#def-estimate). Newton-Raphson’s line has [slope](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-slope) $\ell''({\widehat{\lambda}}^*)$, the tangent to the score function. Fisher scoring’s line has slope $-\mathcal{I}({\widehat{\lambda}}^*)$, and for Poisson data that line crosses zero exactly at ${\bar{x}}$.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > # score(), hessian(), n and xbar are defined earlier on the page
> > # nolint start: object_usage_linter.
> > fs_start <- 3 # the fig-alt text names this starting value
> > start_score <- score(fs_start)
> > nr_slope <- hessian(fs_start)
> > lambda_grid <- seq(2.5, 7, length.out = 1001)
> > grid_scores <- score(lambda_grid)
> > # nolint end
> > fs_slope <- -n / fs_start
> > nr_next <- fs_start - start_score / nr_slope
> > fs_next <- fs_start - start_score / fs_slope
> >
> > score_curve <- tibble::tibble(
> >   lambda = lambda_grid,
> >   score = grid_scores,
> >   method = "score function"
> > )
> > step_lines <- tibble::tribble(
> >   ~method, ~slope, ~intercept,
> >   "Newton-Raphson", nr_slope, start_score - nr_slope * fs_start,
> >   "Fisher scoring", fs_slope, start_score - fs_slope * fs_start
> > )
> > next_estimates <- tibble::tribble(
> >   ~method, ~lambda, ~score,
> >   "Newton-Raphson", nr_next, 0,
> >   "Fisher scoring", fs_next, 0
> > )
> > y_window <- c(-5, 16)
> >
> > score_curve |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = lambda, y = score, col = method) +
> >   ggplot2::geom_hline(yintercept = 0) +
> >   ggplot2::geom_vline(xintercept = xbar, linetype = "dashed") +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_abline(
> >     data = step_lines,
> >     ggplot2::aes(slope = slope, intercept = intercept, col = method),
> >     linewidth = 1
> >   ) +
> >   ggplot2::geom_point(data = next_estimates, size = 4) +
> >   ggplot2::annotate("point", x = fs_start, y = start_score, size = 4) +
> >   ggplot2::coord_cartesian(ylim = y_window) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Plot of the score (vertical axis, about -5 to 16) against lambda (horizontal axis, about 2.5 to 7) for the cyclone data. The score function is a decreasing curve that crosses zero at the MLE, about 5.5, marked by a dashed vertical line. A black point marks the starting value, lambda = 3, score = 11. Two straight lines pass through it: the steeper Newton-Raphson tangent line crosses zero at about 4.4, well short of the MLE, and the shallower Fisher scoring line crosses zero exactly at the MLE. A colored point marks each line's zero.](mle-data-examples_files/figure-revealjs/unnamed-chunk-13-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-13-1.png "Figure 10: One step of each method from {\widehat{\lambda}}^*= 3 (black point) on the score function of the cyclone data:  Newton-Raphson moves to 4.375, while Fisher scoring moves to the MLE {\bar{x}}= 5.538 (dashed line)")
> >
> > Figure 10: One step of each method from ${\widehat{\lambda}}^*= 3$ (black [point](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-real-coordinate-space)) on the [score function](intro-MLEs.llms.md#def-score) of the cyclone data: Newton-Raphson moves to $4.375$, while [Fisher scoring](#def-fisher-scoring) moves to the MLE ${\bar{x}}= 5.538$ (dashed line)

> **NOTE:**
>
> **Definition 3 (Empirical information matrix)** For mutually independent observations, the **empirical information matrix** is [\[2\]](#ref-mclachlan2007em):
>
> $$I_e(\theta; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) \stackrel{\text{def}}{=}
> \sum_{i=1}^n\ell'_i{\ell'_i}^{\top}
> - \frac{1}{n} \ell'{\ell'}^{\top}$$
>
> where $\ell'_i$ is the score of the $i$th observation’s log-likelihood, and $\ell'= \sum_{i=1}^n\ell'_i$.

For $\operatorname{iid}$ data, $\frac{1}{n}I_e(\theta; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ is the [sample covariance matrix](model-validation.llms.md#def-sample-covariance-matrix) of the observations’ scores, except that it divides by $n$ and not by $n- 1$, so it estimates the covariance matrix of one observation’s score, $\mathcal{I}(\theta)/n$ ([Mean and variance of the score](intro-MLEs.llms.md#thm-information-equality)). The empirical information needs only first derivatives, so it can be easier to compute than the observed information, and it can replace the observed information in the Newton-Raphson update.

> **NOTE:**
>
> *Remark 1* (The empirical information as an outer product of gradients). Each term $\ell'_i{\ell'_i}^{\top}$ of the [empirical information matrix](#def-empirical-information) is the [self outer product](https://morrison-lab.github.io/lads/linear-algebra-orthonormal-bases.html#def-self-outer-product) of the $i$th [observation](exploratory-descriptive.llms.md#def-observation)’s [score](intro-MLEs.llms.md#def-score). At a [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) that solves the [score equation](intro-MLEs.llms.md#def-score-equation), the score $\ell'$ of the whole [sample](exploratory-descriptive.llms.md#def-sample) is the [zero vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-zero-vector), so the second term of the empirical information is the [zero matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-zero-matrix), and the empirical information is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of these self outer products. Econometrics sources call this sum the [outer product](https://morrison-lab.github.io/lads/linear-algebra-orthonormal-bases.html#def-outer-product) of [gradients](https://morrison-lab.github.io/vcods/vector-calculus-gradients.html#def-vector-derivative), and the Berndt-Hall-Hall-Hausman (BHHH) algorithm uses it in place of the [observed information](intro-MLEs.llms.md#def-oinf) in each Newton-Raphson step [\[3\]](#ref-wikipedia_bhhh).

#### 1.0.6.2 Applying Newton-Raphson to the cyclone data

> **NOTE:**
>
> **Example 3 (Finding the MLE using the Newton-Raphson algorithm)** We found the MLE $\hat{{\lambda}}= {\bar{x}}$ by solving the score equation $\ell'({\lambda}) = 0$ algebraically ([Exercise 15](#exr-solve-score-equation)). If we could not have solved it, we could instead start from an initial guess such as ${\widehat{\lambda}}^*= 3$ and apply the [Newton-Raphson algorithm](#sec-newton-raphson).
>
> ``` downlit
> cur_lambda_est <- 3
> cur_lambda_est
> #> [1] 3
> ```

From [Exercise 10](#exr-cyclone-score-fn) and [Exercise 12](#exr-hessian), the score function and Hessian are:

$$\begin{aligned}
\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) &= \frac{72}{{\lambda}} - 13\\
\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) &= -\frac{72}{{\lambda}^2}
\end{aligned}$$

So the first-order Taylor approximation of the score function around ${\widehat{\lambda}}^*$ is:

$$\begin{aligned}
\ell'({\lambda})
&\approx \ell'^*({\lambda})\\
&\stackrel{\text{def}}{=}\ell'({\widehat{\lambda}}^*) + \ell''({\widehat{\lambda}}^*)({\lambda}- {\widehat{\lambda}}^*)\\
&= \mathopen{}\left(\frac{72}{{\widehat{\lambda}}^*} - 13\right)\mathclose{}
+ \mathopen{}\left(-\frac{72}{{\mathopen{}\left({\widehat{\lambda}}^*\right)\mathclose{}}^{2}}\right)\mathclose{} ({\lambda}- {\widehat{\lambda}}^*)
\end{aligned}$$

[Figure 11](#fig-cyclone-newton-step1) compares the score function and the approximate score function at ${\widehat{\lambda}}^*= 3$.

> **NOTE:**
>
> Show code
>
> ``` downlit
> # score(), hessian() and loglik() are defined earlier on the page
> # nolint start: object_usage_linter.
> approx_score <- function(lambda, lhat, ...) {
>   score(lambda = lhat, ...) +
>     hessian(lambda = lhat, ...) * (lambda - lhat)
> }
> # nolint end
>
> point_size <- 5
>
> plot1 <- ggplot2::ggplot() +
>   ggplot2::geom_function(
>     fun = score,
>     ggplot2::aes(col = "score function"),
>     n = 1001
>   ) +
>   ggplot2::geom_function(
>     fun = approx_score,
>     ggplot2::aes(col = "approximate score function"),
>     n = 1001,
>     args = list(lhat = cur_lambda_est)
>   ) +
>   ggplot2::geom_point(
>     size = point_size,
>     ggplot2::aes(
>       x = cur_lambda_est, y = score(lambda = cur_lambda_est),
>       col = "current estimate"
>     )
>   ) +
>   ggplot2::geom_point(
>     size = point_size,
>     ggplot2::aes(x = xbar, y = 0, col = "MLE")
>   ) +
>   ggplot2::xlim(min(cyclones$number), max(cyclones$number)) +
>   ggplot2::ylab("l'(lambda)") +
>   ggplot2::xlab("lambda") +
>   ggplot2::geom_hline(yintercept = 0)
>
> print(plot1)
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-14-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-14-1.png "Figure 11: Score function of the cyclone data and its first-order approximation at the initial guess")
>
> Figure 11: Score function of the cyclone data and its first-order approximation at the initial guess

Approximating the score function by a linear function is equivalent to approximating the log-likelihood by a second-order Taylor polynomial ([Figure 12](#fig-cyclone-newton-step1-loglik)):

$$\ell^*({\lambda}) \stackrel{\text{def}}{=}
\ell({\widehat{\lambda}}^*) +
({\lambda}- {\widehat{\lambda}}^*) \ell'({\widehat{\lambda}}^*) +
\frac{1}{2}\ell''({\widehat{\lambda}}^*)({\lambda}- {\widehat{\lambda}}^*)^2$$

> **NOTE:**
>
> Show code
>
> ``` downlit
> # nolint start: object_usage_linter.
> approx_loglik <- function(lambda, lhat, ...) {
>   loglik(lambda = lhat, ...) +
>     score(lambda = lhat, ...) * (lambda - lhat) +
>     1 / 2 * hessian(lambda = lhat, ...) * (lambda - lhat)^2
> }
> # nolint end
>
> plot_loglik <- ggplot2::ggplot() +
>   ggplot2::geom_function(
>     fun = loglik,
>     ggplot2::aes(col = "log-likelihood"),
>     n = 1001
>   ) +
>   ggplot2::geom_function(
>     fun = approx_loglik,
>     ggplot2::aes(col = "approximate log-likelihood"),
>     n = 1001,
>     args = list(lhat = cur_lambda_est)
>   ) +
>   ggplot2::geom_point(
>     size = point_size,
>     ggplot2::aes(
>       x = cur_lambda_est, y = loglik(lambda = cur_lambda_est),
>       col = "current estimate"
>     )
>   ) +
>   ggplot2::geom_point(
>     size = point_size,
>     ggplot2::aes(x = xbar, y = loglik(xbar), col = "MLE")
>   ) +
>   ggplot2::xlim(min(cyclones$number) - 1, max(cyclones$number)) +
>   ggplot2::ylab("log-likelihood") +
>   ggplot2::xlab("lambda")
>
> print(plot_loglik)
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-15-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-15-1.png "Figure 12: Log-likelihood of the cyclone data and its second-order approximation at the initial guess")
>
> Figure 12: Log-likelihood of the cyclone data and its second-order approximation at the initial guess

Solving the approximate score equation $\ell'^*({\lambda}) = 0$ gives the next estimate:

$$\begin{aligned}
{\lambda}
&= {\widehat{\lambda}}^*- \ell'({\widehat{\lambda}}^*) \cdot{\mathopen{}\left(\ell''({\widehat{\lambda}}^*)\right)\mathclose{}}^{-1}\\
&= 4.375
\end{aligned}$$

``` downlit
new_lambda_est <-
  cur_lambda_est - score(cur_lambda_est) / hessian(cur_lambda_est)
new_lambda_est
#> [1] 4.375
```

> **NOTE:**
>
> Show code
>
> ``` downlit
> plot2 <- plot1 +
>   ggplot2::geom_point(
>     size = point_size,
>     ggplot2::aes(x = new_lambda_est, y = 0, col = "new estimate")
>   ) +
>   ggplot2::geom_segment(
>     arrow = grid::arrow(),
>     linewidth = 2,
>     alpha = .7,
>     ggplot2::aes(
>       x = cur_lambda_est,
>       y = approx_score(lhat = cur_lambda_est, lambda = cur_lambda_est),
>       xend = new_lambda_est,
>       yend = 0,
>       col = "update"
>     )
>   )
> print(plot2)
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-16-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-16-1.png "Figure 13: The first Newton-Raphson update: the new estimate is where the approximate score function crosses zero")
>
> Figure 13: The first Newton-Raphson update: the new estimate is where the approximate score function crosses zero

We update ${\widehat{\lambda}}^*\leftarrow 4.375$ and repeat the process ([Figure 14](#fig-cyclone-newton-step2)).

> **NOTE:**
>
> Show code
>
> ``` downlit
> plot2 +
>   ggplot2::geom_function(
>     fun = approx_score,
>     ggplot2::aes(col = "new approximate score function"),
>     n = 1001,
>     args = list(lhat = new_lambda_est)
>   ) +
>   ggplot2::geom_point(
>     size = point_size,
>     ggplot2::aes(
>       x = new_lambda_est, y = score(lambda = new_lambda_est),
>       col = "new estimate"
>     )
>   )
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-17-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-17-1.png "Figure 14: The approximate score function at the updated estimate")
>
> Figure 14: The approximate score function at the updated estimate

We repeat this process until the log-likelihood stops changing ([Table 3](#tbl-mle-converge)).

> **NOTE:**
>
> ``` downlit
> cur_lambda_est <- 3 # restart from the initial guess
> tolerance <- 10^-4
> max_iter <- 100
> nr_info <- tibble::tibble(
>   iteration = 0,
>   lambda = cur_lambda_est,
>   `log(likelihood)` = loglik(cur_lambda_est),
>   score = score(cur_lambda_est),
>   hessian = hessian(cur_lambda_est)
> )
>
> for (cur_iter in 1:max_iter) {
>   new_lambda_est <-
>     cur_lambda_est - score(cur_lambda_est) / hessian(cur_lambda_est)
>
>   diff_loglik <- loglik(new_lambda_est) - loglik(cur_lambda_est)
>
>   nr_info <- nr_info |>
>     dplyr::bind_rows(
>       tibble::tibble(
>         iteration = cur_iter,
>         lambda = new_lambda_est,
>         `log(likelihood)` = loglik(new_lambda_est),
>         score = score(new_lambda_est),
>         hessian = hessian(new_lambda_est),
>         `diff(loglik)` = diff_loglik
>       )
>     )
>
>   cur_lambda_est <- new_lambda_est
>
>   if (abs(diff_loglik) < tolerance) {
>     break
>   }
> }
>
> nr_info |> knitr::kable(digits = 5)
> ```
>
> | iteration |  lambda | log(likelihood) |    score |  hessian | diff(loglik) |
> |----------:|--------:|----------------:|---------:|---------:|-------------:|
> |         0 | 3.00000 |        -40.0610 | 11.00000 | -8.00000 |           NA |
> |         1 | 4.37500 |        -30.7708 |  3.45714 | -3.76163 |      9.29018 |
> |         2 | 5.29405 |        -28.9897 |  0.60016 | -2.56895 |      1.78110 |
> |         3 | 5.52768 |        -28.9176 |  0.02537 | -2.35639 |      0.07210 |
> |         4 | 5.53844 |        -28.9175 |  0.00005 | -2.34724 |      0.00014 |
> |         5 | 5.53846 |        -28.9175 |  0.00000 | -2.34722 |      0.00000 |
>
> Table 3: Convergence of the Newton-Raphson algorithm to the MLE for the cyclone data

The final estimate matches the closed-form MLE, $\bar x = 5.53846$ ([Exercise 17](#exr-find-mle)).

> **NOTE:**
>
> Show code
>
> ``` downlit
> ll_plot +
>   ggplot2::geom_segment(
>     data = nr_info,
>     arrow = grid::arrow(),
>     alpha = .7,
>     ggplot2::aes(
>       x = lambda,
>       xend = dplyr::lead(lambda),
>       y = `log(likelihood)`,
>       yend = dplyr::lead(`log(likelihood)`),
>       col = factor(iteration)
>     )
>   ) +
>   ggplot2::labs(col = "iteration")
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-19-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-19-1.png "Figure 15: Newton-Raphson steps toward the MLE of the Poisson model (Equation 1) for the cyclone data")
>
> Figure 15: Newton-Raphson steps toward the MLE of the Poisson model ([Equation 1](#eq-iid-model)) for the cyclone data

# 2 Example: hormone therapy study

This example fits a Gaussian model to real data by maximum likelihood, and then uses simulation to examine the properties of maximum likelihood estimation for that model.

### 2.0.1 Data

The “heart and estrogen/progestin study” (HERS) was a clinical trial of hormone therapy for prevention of recurrent heart attacks and death among 2,763 post-menopausal women with existing coronary heart disease (CHD) [\[4\]](#ref-HulleyStephen1998RToE).

The trial was conducted at 20 US clinical centers. Participants were randomized to receive either conjugated equine estrogens (0.625 mg/day) plus medroxyprogesterone acetate (2.5 mg/day) or a matching placebo [\[4\]](#ref-HulleyStephen1998RToE). Women were followed for an average of 4.1 years [\[4\]](#ref-HulleyStephen1998RToE).

The primary outcome was nonfatal myocardial infarction or CHD death [\[4\]](#ref-HulleyStephen1998RToE).

We model the distribution of fasting glucose among HERS participants who do not have diabetes and do not exercise.

The HERS data are distributed with Vittinghoff et al. [\[5\]](#ref-vittinghoff2e) on the book’s companion website:

``` downlit
# one unbroken string, so that link checkers test the whole URL:
url <- "https://regression.ucsf.edu/sites/g/files/tkssra16191/files/wysiwyg/home/data/hersdata.dta" # nolint: line_length_linter.
hers <- haven::read_dta(url)
```

The `rmb` R package includes the same file, which these notes use so that rendering does not depend on the website ([Table 4](#tbl-HERS)):

> **NOTE:**
>
> ``` downlit
> hers <- rmb::hers |> haven::zap_labels()
> hers |> head()
> ```
>
> Table 4: The first rows of the HERS dataset

To keep the likelihood graphs readable, we use only the first 100 eligible participants ([Figure 16](#fig-hers-glucose-hist)); with the whole subset, the likelihood would be too concentrated to graph clearly.

Show code

``` downlit
n_obs <- 100

data1 <-
  hers |>
  dplyr::filter(
    diabetes == 0,
    exercise == 0
  ) |>
  head(n_obs)

glucose_data <- data1$glucose

summary(glucose_data)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>    80.0    91.5    98.0    98.7   105.0   125.0
```

> **NOTE:**
>
> Show code
>
> ``` downlit
> plot1 <-
>   data1 |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = glucose) +
>   ggplot2::geom_histogram(
>     ggplot2::aes(y = ggplot2::after_stat(density)),
>     bins = 20
>   ) +
>   ggplot2::xlab("Fasting glucose (mg/dL)")
>
> print(plot1)
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-23-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-23-1.png "Figure 16: Fasting glucose among 100 HERS participants without diabetes who do not exercise")
>
> Figure 16: Fasting glucose among 100 HERS participants without diabetes who do not exercise

The histogram is irregular, as histograms of 100 observations often are, with a somewhat longer right tail than left tail. A Gaussian model is a rough but usable starting point.

### 2.0.2 Maximum likelihood estimates

By the [Gaussian MLEs](mle-models.llms.md#sec-gaussian-mle), $\hat{\mu}_{\text{ML}} = \bar x$ and $\hat{\sigma}^2_{\text{ML}} = \frac{1}{n}\sum_{i=1}^n(x_i- \bar x)^2$:

``` downlit
mu_hat <- mean(glucose_data)
sigma_sq_hat <- mean((glucose_data - mu_hat)^2)
sigma_hat <- sqrt(sigma_sq_hat)
c(mu_hat = mu_hat, sigma_sq_hat = sigma_sq_hat)
#>       mu_hat sigma_sq_hat 
#>       98.660      104.744
```

[Figure 17](#fig-hers-fitted) superimposes the fitted Gaussian density on the histogram.

> **NOTE:**
>
> Show code
>
> ``` downlit
> plot1 +
>   ggplot2::geom_function(
>     fun = function(x) dnorm(x, mean = mu_hat, sd = sigma_hat),
>     col = "red"
>   )
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-25-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-25-1.png "Figure 17: Fasting glucose, with the fitted Gaussian density in red")
>
> Figure 17: Fasting glucose, with the fitted Gaussian density in red

The fitted curve follows the overall shape of the histogram, but it underestimates the frequency of values between 110 and 122 mg/dL, consistent with the histogram’s longer right tail.

### 2.0.3 Likelihood and log-likelihood functions

It is numerically better to compute the log-likelihood first and exponentiate it to get the likelihood, because a product of 100 densities can underflow to zero:

``` downlit
loglik <- function(mu, sigma, x) {
  n <- length(x)
  normalizing_constant <- -n / 2 * log(2 * pi * sigma^2)
  # written with sum(x), sum(x^2) so that `mu` can be a vector of values:
  kernel <- -1 / (2 * sigma^2) * (sum(x^2) - 2 * sum(x) * mu + n * mu^2)
  normalizing_constant + kernel
}

lik <- function(...) exp(loglik(...))

# log-likelihood at the MLEs:
loglik(mu = mu_hat, sigma = sigma_hat, x = glucose_data)
#> [1] -374.47
```

In [Figure 18](#fig-hers-lik-mu), both curves peak at $\hat{\mu}_{\text{ML}}$. [Figure 18 (a)](#fig-likelihood-mu) is the [graph](https://morrison-lab.github.io/mcs/chapters/functions.html#def-graph) of the [likelihood](intro-MLEs.llms.md#def-lik), and [Figure 18 (b)](#fig-loglik-mu) is the graph of the [log-likelihood](intro-MLEs.llms.md#def-loglik). Both fix $\sigma$ at $\hat{\sigma}_{\text{ML}}$.

Show code

``` downlit
mean_args <- list(sigma = sigma_hat, x = glucose_data)
# plotmath draws the Greek letter in every output format
mean_label <- quote("Mean," ~ mu)
lik_label <- "Likelihood"
loglik_label <- "Log-likelihood"
# the horizontal range of both panels
mean_limits <- mu_hat + c(-1, 1) * sigma_hat
mean_limits
#> [1]  88.4255 108.8945
```

> **NOTE:**
>
> Show code
>
> ``` downlit
> ggplot2::ggplot() +
>   ggplot2::geom_function(
>     fun = lik,
>     args = mean_args
>   ) +
>   ggplot2::xlim(mean_limits) +
>   ggplot2::xlab(mean_label) +
>   ggplot2::ylab(lik_label) +
>   ggplot2::geom_vline(
>     xintercept = mu_hat,
>     col = "red"
>   )
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-28-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-28-1.png "Figure 18 (a): Likelihood")
>
> \(a\) Likelihood
>
> Show code
>
> ``` downlit
> ggplot2::ggplot() +
>   ggplot2::geom_function(
>     fun = loglik,
>     args = mean_args
>   ) +
>   ggplot2::xlim(mean_limits) +
>   ggplot2::xlab(mean_label) +
>   ggplot2::ylab(loglik_label) +
>   ggplot2::geom_vline(
>     xintercept = mu_hat,
>     col = "red"
>   )
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-29-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-29-1.png "Figure 18 (b): Log-likelihood")
>
> \(b\) Log-likelihood
>
> Figure 18: Likelihood and log-likelihood of the HERS glucose data as functions of $\mu$, with $\sigma= \hat{\sigma}_{\text{ML}}$. The red line marks $\hat{\mu}_{\text{ML}}$.

In [Figure 19](#fig-hers-lik-sigma), both curves peak at $\hat{\sigma}_{\text{ML}}$. [Figure 19 (a)](#fig-hers-lik-sigma-lik) is the [graph](https://morrison-lab.github.io/mcs/chapters/functions.html#def-graph) of the [likelihood](intro-MLEs.llms.md#def-lik), and [Figure 19 (b)](#fig-hers-lik-sigma-llik) is the graph of the [log-likelihood](intro-MLEs.llms.md#def-loglik). Both fix $\mu$ at $\hat{\mu}_{\text{ML}}$.

Show code

``` downlit
sd_args <- list(mu = mu_hat, x = glucose_data)
sd_label <- quote("Standard deviation," ~ sigma)
# the horizontal range of both panels
sd_limits <- sigma_hat * c(0.9, 1.1)
sd_limits
#> [1]  9.21102 11.25792
```

> **NOTE:**
>
> Show code
>
> ``` downlit
> ggplot2::ggplot() +
>   ggplot2::geom_function(
>     fun = lik,
>     args = sd_args
>   ) +
>   ggplot2::xlim(sd_limits) +
>   ggplot2::xlab(sd_label) +
>   ggplot2::ylab(lik_label) +
>   ggplot2::geom_vline(
>     xintercept = sigma_hat,
>     col = "red"
>   )
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-31-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-31-1.png "Figure 19 (a): Likelihood")
>
> \(a\) Likelihood
>
> Show code
>
> ``` downlit
> ggplot2::ggplot() +
>   ggplot2::geom_function(
>     fun = loglik,
>     args = sd_args
>   ) +
>   ggplot2::xlim(sd_limits) +
>   ggplot2::xlab(sd_label) +
>   ggplot2::ylab(loglik_label) +
>   ggplot2::geom_vline(
>     xintercept = sigma_hat,
>     col = "red"
>   )
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-32-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-32-1.png "Figure 19 (b): Log-likelihood")
>
> \(b\) Log-likelihood
>
> Figure 19: Likelihood and log-likelihood of the HERS glucose data as functions of $\sigma$, with $\mu= \hat{\mu}_{\text{ML}}$. The red line marks $\hat{\sigma}_{\text{ML}}$.

### 2.0.4 Log-likelihood surface

[Figure 20](#fig-3d-llik) graphs the log-likelihood over both parameters at once.

> **NOTE:**
>
> Show code
>
> ``` downlit
> n_points <- 25
> mu_grid <- seq(94, 104, length.out = n_points)
> sigma_grid <- seq(7, 15, length.out = n_points)
> lliks <- outer(mu_grid, sigma_grid, loglik, x = glucose_data)
>
> plotly::plot_ly(
>   type = "surface",
>   x = ~mu_grid,
>   y = ~sigma_grid,
>   # plot_ly() expects rows of z to correspond to y values,
>   # so the matrix is transposed;
>   # see https://stackoverflow.com/questions/69472185
>   z = ~ t(lliks)
> ) |>
>   plotly::layout(
>     scene = list(
>       xaxis = list(title = "Mean, μ"),
>       yaxis = list(title = "sigma"),
>       zaxis = list(title = "log-likelihood")
>     )
>   )
> ```
>
> Figure 20: Log-likelihood of the HERS glucose data as a function of $\mu$ and $\sigma$ (interactive: drag to rotate)

### 2.0.5 Standard errors by sample size

By the [covariance matrix of the Gaussian MLEs](mle-models.llms.md#sec-covariance-matrix), the estimated standard error of $\hat{\mu}_{\text{ML}}$ is

$$\begin{aligned}
{\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\mu}\right)\mathclose{}}
&= \sqrt{\mathopen{}\left[{\mathopen{}\left(I(\hat{\mu}, \hat{\sigma}^2)\right)\mathclose{}}^{-1}\right]\mathclose{}_{11}}
&& \text{(estimated standard error from the inverse information)}\\
&= \sqrt{\frac{\hat{\sigma}^2}{n}}
&& \text{(first diagonal entry of the inverse information)}\\
&= \frac{\hat{\sigma}}{\sqrt{n}}
&& \text{(square root of a quotient)}
\end{aligned}$$

which shrinks in proportion to $1/\sqrt{n}$ ([Figure 21](#fig-hers-se-by-n)).

> **NOTE:**
>
> Show code
>
> ``` downlit
> se_mu_hat <- function(n, sigma) sigma / sqrt(n)
> ggplot2::ggplot() +
>   ggplot2::geom_function(fun = se_mu_hat, args = list(sigma = sigma_hat)) +
>   ggplot2::scale_x_log10(
>     limits = c(10, 10^5), name = "Sample size",
>     labels = scales::label_comma()
>   ) +
>   ggplot2::ylab("Standard error of mu-hat (mg/dL)")
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-35-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-35-1.png "Figure 21: Standard error of \hat{\mu}_{\text{ML}} as a function of sample size, with \sigma= \hat{\sigma}_{\text{ML}}")
>
> Figure 21: Standard error of $\hat{\mu}_{\text{ML}}$ as a function of sample size, with $\sigma= \hat{\sigma}_{\text{ML}}$

### 2.0.6 Power

Suppose we test the null hypothesis $H_0: \mu= \mu_0$, with $\mu_0 = 95$ mg/dL, at significance level $\alpha= 0.05$, and suppose for simplicity that $\sigma$ is known, equal to $\hat{\sigma}_{\text{ML}}$. Then under $H_0$, $\bar X \sim {\operatorname{N}\mathopen{}\left(\mu_0, \sigma^2/n\right)\mathclose{}}$, and the test rejects $H_0$ when $\bar x$ falls outside the non-rejection interval

$$\mu_0 \pm z_{1 - \alpha/2} \frac{\sigma}{\sqrt{n}}$$

``` downlit
mu0 <- 95
se <- se_mu_hat(n = n_obs, sigma = sigma_hat)
margin <- qnorm(0.975) * se
bounds <- mu0 + c(lower = -1, upper = 1) * margin
bounds
#>   lower   upper 
#> 92.9941 97.0059
```

> **NOTE:**
>
> **Definition 4 (Power)** The **power** of a test of a null hypothesis $H_0$ about a parameter $\theta$, against an alternative value $\theta_1$, is the probability that the test rejects $H_0$ when $\theta$ equals $\theta_1$:
>
> $$\text{power}(\theta_1) \stackrel{\text{def}}{=}{\Pr\mathopen{}\left(\text{reject } H_0 \mid \theta= \theta_1\right)\mathclose{}}.$$

For this test, under $\mu= \mu_1$, $\bar X \sim {\operatorname{N}\mathopen{}\left(\mu_1, \sigma^2/n\right)\mathclose{}}$, so:

$$\text{power}(\mu_1) =
\Phi\mathopen{}\left(\frac{\mu_0 - z_{1-\alpha/2}\,\sigma/\sqrt{n} - \mu_1}{\sigma/\sqrt{n}}\right)\mathclose{}
+ 1 - \Phi\mathopen{}\left(\frac{\mu_0 + z_{1-\alpha/2}\,\sigma/\sqrt{n} - \mu_1}{\sigma/\sqrt{n}}\right)\mathclose{}$$

where $\Phi$ is the standard Gaussian CDF. For example, the power against $\mu_1 = 100$ mg/dL is:

``` downlit
power <- function(n, null, alt, sigma) {
  se <- sigma / sqrt(n)
  lower <- null - qnorm(0.975) * se
  upper <- null + qnorm(0.975) * se
  pnorm((lower - alt) / se) + pnorm((upper - alt) / se, lower.tail = FALSE)
}
mu1 <- 100
power(n = n_obs, null = mu0, alt = mu1, sigma = sigma_hat)
#> [1] 0.99828
```

[Figure 22](#fig-hers-power) graphs the power as a function of the sample size.

> **NOTE:**
>
> Show code
>
> ``` downlit
> ggplot2::ggplot() +
>   ggplot2::geom_function(
>     fun = power,
>     args = list(null = mu0, alt = mu1, sigma = sigma_hat),
>     n = 199
>   ) +
>   ggplot2::xlim(c(2, 200)) +
>   ggplot2::ylim(0, 1) +
>   ggplot2::ylab("Power") +
>   ggplot2::xlab("Sample size, n")
> ```
>
> [![](mle-data-examples_files/figure-revealjs/unnamed-chunk-38-1.png)](mle-data-examples_files/figure-revealjs/unnamed-chunk-38-1.png "Figure 22: Power of the test of H_0: \mu= 95 against \mu_1 = 100 mg/dL, by sample size")
>
> Figure 22: Power of the test of $H_0: \mu= 95$ against $\mu_1 = 100$ mg/dL, by sample size

> **NOTE:**
>
> *Remark 2* (Choosing the alternative, and observed power). The alternative $\mu_1$ should be chosen before seeing the data, as a difference worth detecting. Power computed at $\mu_1 = \hat{\mu}$ (“observed power”) is a function of the p-value, so it adds no information about the data already analyzed [\[6\]](#ref-hoenig2001abuse).

### 2.0.7 Simulation

To check how maximum likelihood estimation behaves for this model, we simulate many datasets from a Gaussian distribution whose parameters equal the HERS estimates, analyze each one, and summarize the results.

`do_one_sim()` simulates and analyzes one dataset: it computes $\hat{\mu}$, its estimated standard error, a 95% $t$-based confidence interval for $\mu$, and the $t$-test of $H_0: \mu= \mu_0$.

``` downlit
do_one_sim <- function(n, mu, mu0, sigma2, return_data = FALSE) {
  # generate data
  x <- rnorm(n = n, mean = mu, sd = sqrt(sigma2))

  # analyze data
  est <- mean(x)
  se_est <- sd(x) / sqrt(n)
  confint <- est + c(-1, 1) * se_est * qt(0.975, df = n - 1)
  tstat <- abs(est - mu0) / se_est
  pval <- 2 * pt(q = tstat, df = n - 1, lower.tail = FALSE)

  results <- tibble::tibble(
    mu_hat = est,
    sigma_hat = sd(x),
    se_hat = se_est,
    confint_left = confint[1],
    confint_right = confint[2],
    tstat = tstat,
    pval = pval,
    confint_covers = dplyr::between(mu, confint[1], confint[2]),
    test_rejects = pval < 0.05
  )

  if (return_data) {
    list(data = x, results = results)
  } else {
    results
  }
}

# one small example dataset:
set.seed(0)
do_one_sim(n = 10, mu = 0, mu0 = 0, sigma2 = 1)
```

To check `do_one_sim()`, we compare its output with [`stats::t.test()`](https://rdrr.io/r/stats/t.test.html) on the same simulated data:

``` downlit
set.seed(1)
sim_output <- do_one_sim(
  n = 100, mu = mu_hat, mu0 = 80, sigma2 = sigma_sq_hat,
  return_data = TRUE
)
t_test <- t.test(sim_output$data, mu = 80)

dplyr::bind_rows(
  `do_one_sim()` = sim_output$results |>
    dplyr::select(mu_hat, se_hat, confint_left, confint_right, pval),
  `t.test()` = tibble::tibble(
    mu_hat = unname(t_test$estimate),
    se_hat = t_test$stderr,
    confint_left = t_test$conf.int[1],
    confint_right = t_test$conf.int[2],
    pval = t_test$p.value
  ),
  .id = "source"
)
```

The two rows agree.

`do_n_sims()` repeats the simulation `n_sims` times, with a different random seed for each dataset:

``` downlit
do_n_sims <- function(n_sims = 1000, ...) {
  lapply(seq_len(n_sims), function(i) {
    set.seed(i)
    do_one_sim(...) |>
      dplyr::mutate(sim_number = i, .before = dplyr::everything())
  }) |>
    dplyr::bind_rows()
}

sim_results <- do_n_sims(
  n_sims = 1000,
  n = 100, mu = mu_hat, mu0 = 0.9 * mu_hat, sigma2 = sigma_sq_hat
)
sim_results
```

`summarize_sim()` compares the simulation results with the true data-generating parameters:

``` downlit
summarize_sim <- function(sim_results, mu, sigma2, n) {
  true_se <- sqrt(sigma2 / n)
  tibble::tibble(
    bias_mu_hat = mean(sim_results$mu_hat) - mu,
    sd_mu_hat = sd(sim_results$mu_hat),
    true_se = true_se,
    bias_se_hat = mean(sim_results$se_hat) - true_se,
    coverage = mean(sim_results$confint_covers),
    power = mean(sim_results$test_rejects)
  )
}

sim_summary <- summarize_sim(
  sim_results,
  mu = mu_hat, sigma2 = sigma_sq_hat, n = 100
)
sim_summary
```

Across 1000 simulated datasets:

- the sample mean of the estimation error of $\hat{\mu}$ over these datasets is -0.005 mg/dL, small relative to its standard error of 1.02 mg/dL, consistent with $\hat{\mu}$ being unbiased;
- the standard deviation of the $\hat{\mu}$ values, 0.996, is close to the true standard error;
- the 95% confidence intervals covered the true $\mu$ in 95.9% of datasets, close to their nominal 95%;
- the test of $H_0: \mu= 0.9\,\hat{\mu}$ rejected in 100% of datasets: with $n = 100$, a 10% difference in the population mean is easy to detect.

Changing the sample size, the true $\mu$, or $\sigma^2$ in `do_n_sims()` shows how these properties depend on them.

# 3 Steps that climb the log-likelihood

[Newton-Raphson](#def-newton-raphson) divides the [score](intro-MLEs.llms.md#def-score) by the [observed information](intro-MLEs.llms.md#def-oinf), which can be negative when the guess is far from the [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum), and the step then leads downhill. [Fisher scoring](#def-fisher-scoring) divides by the [expected information](intro-MLEs.llms.md#def-einf), which for one parameter is [the mean of the squared score](intro-MLEs.llms.md#thm-score-second-moment) and so is never negative.

> **NOTE:**
>
> **Theorem 1 (A short enough step in the Fisher scoring direction increases the log-likelihood)** Let the [log-likelihood](intro-MLEs.llms.md#def-loglik) ${\ell\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}\right)\mathclose{}}$ of a parameter [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ have [continuous](https://morrison-lab.github.io/vcods/vector-calculus-hessian.html#def-continuous-on) first [partial derivatives](https://morrison-lab.github.io/vcods/vector-calculus-gradients.html#def-partial-derivative). Suppose the [score](intro-MLEs.llms.md#def-score) ${\ell'\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}}$ is not $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$ and the [expected information](intro-MLEs.llms.md#def-einf) ${\mathcal{I}\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}}$ [is positive definite](https://morrison-lab.github.io/lads/linear-algebra-definite-matrices.html#def-positive-definite). Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}$ be the step that [Fisher scoring](#def-fisher-scoring) takes:
>
> $$\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}} = {\mathopen{}\left({\mathcal{I}\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}} \tag{2}$$
>
> Then there is a positive number $s_0$ such that, for every $s \in (0, s_0)$,
>
> $${\ell\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^* + s \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}\right)\mathclose{}} > {\ell\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}} \tag{3}$$

> **NOTE:**
>
> *Proof*. The score is ${\mathcal{I}\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}$ by [Equation 2](#eq-fisher-scoring-direction). The score is not $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$, so $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}$ is not $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$ either. Let $h(s) = {\ell\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^* + s \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}\right)\mathclose{}}$. Its [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) at $0$ is
>
> $$\begin{aligned}
> &h'(0)\\
> &\quad= {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}}^{\top} {\ell'\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}}
> && \text{(chain rule)}\\
> &\quad= {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}}^{\top} {\mathcal{I}\mathopen{}\left({\widehat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}}^*\right)\mathclose{}} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}}
> && \text{(insert)}\\
> &\quad> 0
> && \text{($\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{d}}\vphantom{d}} \ne \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$)}
> \end{aligned}
> \tag{4}$$
>
> The derivative $h'(0)$ is the [limit](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-limit) of $(h(s) - h(0)) / s$ as $s$ approaches $0$, so there is a positive $s_0$ for which that [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) is positive for every $s \in (0, s_0)$. So $h(s)$ exceeds $h(0)$ for those $s$, as [Equation 3](#eq-fisher-scoring-uphill) says.

> **NOTE:**
>
> **Example 4 (Newton-Raphson and Fisher scoring on Darwin’s maize)** Darwin grew maize plants in 15 [pairs](https://morrison-lab.github.io/mcs/chapters/cartesian-products.html#def-ordered-pair), one plant of each pair cross-fertilized and the other self-fertilized. The `darwin` [data](model-validation.llms.md#def-data-set) in the `boot` package hold the difference in height of each pair, in eighths of an inch [\[7\]](#ref-fisher1935design). In 13 pairs the cross-fertilized plant was taller, and in the other two the self-fertilized plant was taller by 6 and 8.4 inches, so we model the differences as [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) draws from a [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) that allows extreme values, the Cauchy distribution. With center $\theta$ and scale $\gamma$, it has the [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf)
>
> $$\mathbb{p}(x \mid\theta) = \frac{1}{\pi \gamma \mathopen{}\left(1 + (x - \theta)^2 / \gamma^2\right)\mathclose{}} \tag{5}$$
>
> To keep one unknown parameter, we fix $\gamma$ at half the [interquartile range](exploratory-descriptive.llms.md#def-IQR) of the data, since the [quartiles](exploratory-descriptive.llms.md#def-quartiles) of a Cauchy distribution are $\theta- \gamma$ and $\theta+ \gamma$. The [score](intro-MLEs.llms.md#def-score) and the [Hessian](intro-MLEs.llms.md#def-hessian) of the $n= 15$ differences are
>
> $$\begin{aligned}
> {\ell'\mathopen{}\left(\theta\right)\mathclose{}} &= \sum_{i=1}^n\frac{2 (x_i - \theta)}{\gamma^2 + (x_i - \theta)^2}\\
> {\ell''\mathopen{}\left(\theta\right)\mathclose{}} &= \sum_{i=1}^n\frac{2 \mathopen{}\left((x_i - \theta)^2 - \gamma^2\right)\mathclose{}}{{\mathopen{}\left(\gamma^2 + (x_i - \theta)^2\right)\mathclose{}}^{2}}
> \end{aligned}
> \tag{6}$$
>
> A difference farther than $\gamma$ from $\theta$ adds a positive term to the Hessian, so the Hessian can be positive when the guess is far from most of the data. The [expected information](intro-MLEs.llms.md#def-einf) is the second moment of the score. For one difference, let $\phi$ be the number between $-\pi/2$ and $\pi/2$ for which $X - \theta= \gamma \tan \phi$. This $\phi$ is [uniform](https://morrison-lab.github.io/pds/random-variables.html#def-uniform) between those two numbers, so
>
> $$\begin{aligned}
> &{\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\frac{2 (X - \theta)}{\gamma^2 + (X - \theta)^2}\right)\mathclose{}}^{2}\right]\mathclose{}}\\
> &\quad= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\frac{2 \gamma \tan \phi}{\gamma^2 + \gamma^2 \tan^2 \phi}\right)\mathclose{}}^{2}\right]\mathclose{}}
> && \text{(insert)}\\
> &\quad= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\frac{2 \gamma \tan \phi}{\gamma^2 \mathopen{}\left(1 + \tan^2 \phi\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}}
> && \text{(factor)}\\
> &\quad= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\frac{\gamma}{\gamma} \cdot\frac{2 \tan \phi}{\gamma \mathopen{}\left(1 + \tan^2 \phi\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}}
> && \text{(group)}\\
> &\quad= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\frac{2 \tan \phi}{\gamma \mathopen{}\left(1 + \tan^2 \phi\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}}
> && \text{(divide)}\\
> &\quad= \frac{1}{\gamma^2} {\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\frac{2 \tan \phi}{1 + \tan^2 \phi}\right)\mathclose{}}^{2}\right]\mathclose{}}
> && \text{(factor)}\\
> &\quad= \frac{1}{\gamma^2} {\mathbb{E}\mathopen{}\left[\sin^2 (2 \phi)\right]\mathclose{}}
> && \text{(sine)}\\
> &\quad= \frac{1}{2 \gamma^2}
> && \text{(mean)}
> \end{aligned}
> \tag{7}$$
>
> The step marked “[sine](https://morrison-lab.github.io/mds/algebra-trigonometry.html#def-sine)” uses $2 \tan \phi / \mathopen{}\left(1 + \tan^2 \phi\right)\mathclose{} = \sin (2 \phi)$. The last step uses the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of $\sin^2 (2 \phi)$, which is $\tfrac12$.
>
> Information adds over independent [observations](exploratory-descriptive.llms.md#def-observation), so ${\mathcal{I}\mathopen{}\left(\theta\right)\mathclose{}} = n/ (2 \gamma^2)$. This value is positive at every $\theta$.
>
> Start both methods at ${\widehat{\theta}}^* = -10$, to the left of most of the differences:
>
> Show code
>
> ``` downlit
> darwin_differences <- boot::darwin$y
> cauchy_scale <- IQR(darwin_differences) / 2
> theta_start <- -10
> gap <- darwin_differences - theta_start
> score_start <- sum(2 * gap / (cauchy_scale^2 + gap^2))
> hessian_start <- sum(
>   2 * (gap^2 - cauchy_scale^2) / (cauchy_scale^2 + gap^2)^2
> )
> information <- length(gap) / (2 * cauchy_scale^2)
> nr_darwin <- theta_start - score_start / hessian_start
> fs_darwin <- theta_start + score_start / information
> c(
>   score = score_start,
>   hessian = hessian_start,
>   newton_raphson = nr_darwin,
>   fisher_scoring = fs_darwin
> )
> #>          score        hessian newton_raphson fisher_scoring 
> #>      0.4772632      0.0079668    -69.9065274      8.3905439
> ```
>
> The score is positive, so the [log-likelihood](intro-MLEs.llms.md#def-loglik) rises to the right. The Hessian is positive too, so [Newton-Raphson](#def-newton-raphson) divides by a number of the wrong sign and steps left, to $-69.9$. [Fisher scoring](#def-fisher-scoring) steps right, to $8.4$ ([Figure 23](#fig-darwin-uphill)). [Theorem 1](#thm-fisher-scoring-uphill) promises an increase only for a short enough part of that step. Here the whole step increases the log-likelihood too.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > theta_grid <- seq(-90, 90, by = 0.5)
> > step_ends <- dplyr::tribble(
> >   ~point, ~theta,
> >   "Start", theta_start,
> >   "Newton-Raphson", nr_darwin,
> >   "Fisher scoring", fs_darwin
> > )
> > theta_values <- union(theta_grid, step_ends$theta)
> > cauchy_curve <- tidyr::expand_grid(
> >   theta = theta_values,
> >   difference = darwin_differences
> > ) |>
> >   dplyr::summarise(
> >     log_likelihood = sum(
> >       dcauchy(difference, theta, cauchy_scale, log = TRUE)
> >     ),
> >     .by = theta
> >   ) |>
> >   labelled::set_variable_labels(
> >     theta = "Center of the Cauchy model (eighths of an inch)",
> >     log_likelihood = "Log-likelihood"
> >   )
> > step_points <- step_ends |>
> >   dplyr::left_join(
> >     cauchy_curve,
> >     by = "theta", relationship = "one-to-one"
> >   )
> >
> > cauchy_curve |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = theta, y = log_likelihood) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_point(
> >     data = step_points,
> >     ggplot2::aes(color = point, shape = point),
> >     size = 4
> >   ) +
> >   ggplot2::labs(color = NULL, shape = NULL)
> > ```
> >
> > [![The log-likelihood of the center of a Cauchy model for Darwin's 15 height differences, a curve with one peak near 25. From the starting value of -10, on the left slope, the Newton-Raphson step lands near -70, lower on the curve, and the Fisher scoring step lands near 8, higher on it.](mle-data-examples_files/figure-revealjs/darwin-uphill-curve-1.png)](mle-data-examples_files/figure-revealjs/darwin-uphill-curve-1.png "Figure 23: One step of each method from {\widehat{\theta}}^* = -10 on the log-likelihood of the Cauchy model for Darwin’s height differences. Newton-Raphson moves down the curve and Fisher scoring moves up.")
> >
> > Figure 23: One step of each method from ${\widehat{\theta}}^* = -10$ on the [log-likelihood](intro-MLEs.llms.md#def-loglik) of the Cauchy model for Darwin’s height differences. [Newton-Raphson](#def-newton-raphson) moves down the curve and [Fisher scoring](#def-fisher-scoring) moves up.

> **NOTE:**
>
> *Remark 3* (Two safeguards for iterative maximization). The [Newton-Raphson algorithm](#def-newton-raphson) is [Newton’s method](https://morrison-lab.github.io/vcods/optimization-newton.html#def-newton-method) applied to the negative [log-likelihood](intro-MLEs.llms.md#def-loglik). Its step can decrease the log-likelihood in two ways. It can lead downhill, as in [Example 4](#exm-darwin-uphill), when the negative [Hessian](intro-MLEs.llms.md#def-hessian) at the guess is not a [positive definite matrix](https://morrison-lab.github.io/lads/linear-algebra-definite-matrices.html#def-positive-definite). The usual remedy is to replace the negative Hessian by a nearby positive definite [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix), as in the [shifted Newton step](https://morrison-lab.github.io/vcods/optimization-newton-safeguards.html#def-shifted-newton-step). [Fisher scoring](#def-fisher-scoring) uses the [expected information](intro-MLEs.llms.md#def-einf), and [Theorem 1](#thm-fisher-scoring-uphill) shows that its direction is uphill. A step in an uphill direction can also be too long and pass the peak to where the log-likelihood is smaller than at the start. The usual remedy is to halve the step until the log-likelihood increases, a simple form of [damped Newton’s method](https://morrison-lab.github.io/vcods/optimization-newton-safeguards.html#def-damped-newton-method). Fisher scoring needs that safeguard too, since [Theorem 1](#thm-fisher-scoring-uphill) covers only short enough steps. The two failures and their remedies follow Zhou [\[8\]](#ref-zhou2025newton).

# Definitions on this page

- [Definition 1 (Newton-Raphson algorithm)](#def-newton-raphson)
- [Definition 2 (Fisher scoring (method of scoring))](#def-fisher-scoring)
- [Definition 3 (Empirical information matrix)](#def-empirical-information)
- [Definition 4 (Power)](#def-power)

# References

\[1\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[2\]

G. J. McLachlan and T. Krishnan, *The EM algorithm and extensions*, 2nd ed. John Wiley & Sons, 2007. doi: [10.1002/9780470191613](https://doi.org/10.1002/9780470191613).

\[3\]

Wikipedia contributors, “Berndt–hall–hall–hausman algorithm — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Berndt%E2%80%93Hall%E2%80%93Hall%E2%80%93Hausman_algorithm>

\[4\]

S. Hulley *et al.*, “Randomized trial of estrogen plus progestin for secondary prevention of coronary heart disease in postmenopausal women,” *JAMA : the journal of the American Medical Association*, vol. 280, no. 7, pp. 605–613, 1998, doi: [10.1001/jama.280.7.605](https://doi.org/10.1001/jama.280.7.605).

\[5\]

E. Vittinghoff, D. V. Glidden, S. C. Shiboski, and C. E. McCulloch, *Regression methods in biostatistics: Linear, logistic, survival, and repeated measures models*, 2nd ed. Springer, 2012. doi: [10.1007/978-1-4614-1353-0](https://doi.org/10.1007/978-1-4614-1353-0).

\[6\]

J. M. Hoenig and D. M. Heisey, “The abuse of power: The pervasive fallacy of power calculations for data analysis,” *The American Statistician*, vol. 55, no. 1, pp. 19–24, 2001, doi: [10.1198/000313001300339897](https://doi.org/10.1198/000313001300339897).

\[7\]

R. A. Fisher, *The design of experiments*. Edinburgh: Oliver; Boyd, 1935.

\[8\]

H. Zhou, “Newton’s method and Fisher scoring.” Lecture notes for Biostat M257, Statistical Computing, University of California, Los Angeles, 2025. Accessed: Oct. 26, 2026. \[Online\]. Available: <https://ucla-biostat-257.github.io/2025spring/slides/23-newton/newton.html>

Back to top
