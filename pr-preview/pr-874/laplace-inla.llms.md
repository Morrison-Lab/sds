# Laplace Approximation and INLA

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 08:59:45 (PST)

A [Markov chain Monte Carlo](https://morrison-lab.github.io/rme/chapters/mcmc.html#def-mcmc) sampler avoids the [normalizing constant](https://morrison-lab.github.io/pds/random-variables.html#def-normalizing-constant) of a [posterior distribution](bayesian-inference.llms.md#def-posterior) by drawing from it. The methods on this page draw nothing: they replace a posterior distribution, or part of one, with a [Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-normal) whose normalizing constant is known.

# 1 The Laplace approximation

> **NOTE:**
>
> **Definition 1 (Laplace approximation, quadratic approximation)** Let a parameter $\theta\in \mathbb{R}$ have the [posterior density](bayesian-inference.llms.md#def-posterior) $\mathbb{p}(\theta\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})$, and let the [second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) $\frac{\partial^2 }{\partial \theta^2} {\operatorname{log}\mathopen{}\left\{\mathbb{p}(\theta\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})\right\}\mathclose{}}$ of its [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) be negative at the [MAP estimate](bayesian-inference.llms.md#def-map) $\hat{\theta}_{\text{MAP}}$. The **Laplace approximation**, or **quadratic approximation**, of the [posterior distribution](bayesian-inference.llms.md#def-posterior) is the [Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-normal) ${\operatorname{N}\mathopen{}\left(\hat{\theta}_{\text{MAP}},\, \sigma^2_{\text{LA}}\right)\mathclose{}}$ [\[1\]](#ref-wikipedia_laplace_approximation). Its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2_{\text{LA}}$ is
>
> $$\sigma^2_{\text{LA}} \stackrel{\text{def}}{=}{\mathopen{}\left(-\left.{\frac{\partial^2 }{\partial \theta^2} {\operatorname{log}\mathopen{}\left\{\mathbb{p}(\theta\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})\right\}\mathclose{}}}\right|_{\theta= \hat{\theta}_{\text{MAP}}}\right)\mathclose{}}^{-1} \tag{1}$$

> **NOTE:**
>
> **Example 1 (The Laplace approximation for a proportion)** Let $r$ be the number of successes in $n$ trials, with $r \in \{1, \ldots, n - 1\}$, and give the [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) $\pi$ a [uniform prior](bayesian-inference.llms.md#def-flat-prior). By [the Beta-Bernoulli example](bayesian-inference.llms.md#exm-beta-bernoulli), the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) of the [posterior density](bayesian-inference.llms.md#def-posterior) is $r {\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + (n - r) {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$ plus a constant, and its [MAP estimate is the sample proportion](bayesian-inference.llms.md#exm-map-beta-bernoulli), $\hat{\pi}_{\text{MAP}} = r / n$. The [second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) of the log posterior density there is
>
> $$\begin{aligned}
> &\left.{\frac{\partial^2 }{\partial \pi^2} {\operatorname{log}\mathopen{}\left\{\mathbb{p}(\pi\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})\right\}\mathclose{}}}\right|_{\pi= r/n}\\
> &\quad= -\frac{r}{{\mathopen{}\left(r/n\right)\mathclose{}}^{2}} - \frac{n - r}{{\mathopen{}\left(1 - r/n\right)\mathclose{}}^{2}}
> && \text{(derive)}
> \\
> &\quad= -\frac{n (r/n)}{{\mathopen{}\left(r/n\right)\mathclose{}}^{2}} - \frac{n (1 - r/n)}{{\mathopen{}\left(1 - r/n\right)\mathclose{}}^{2}}
> && \text{(rewrite)}
> \\
> &\quad= -\frac{n}{r/n} - \frac{n}{1 - r/n}
> && \text{(divide)}
> \\
> &\quad= -\frac{n (1 - r/n) + n (r/n)}{(r/n)(1 - r/n)}
> && \text{(combine)}
> \\
> &\quad= -\frac{n}{(r/n)(1 - r/n)}
> && \text{(add)}
> \end{aligned}
> \tag{2}$$
>
> so the [Laplace approximation](#def-laplace-approximation) has [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $r/n$ and [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\frac{(r/n)(1 - r/n)}{n}$. [Figure 1](#fig-laplace-proportion) compares it with the [exact posterior](bayesian-inference.llms.md#def-posterior) for two [samples](exploratory-descriptive.llms.md#def-sample):
>
> - With $r = 55$ and $n = 91$, the two [densities](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) nearly coincide: the approximation has [standard deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-sd) $0.0513$, and the exact posterior has $0.0505$.
> - With $r = 3$ and $n = 5$, they do not: the exact posterior is skewed, and the approximation puts [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $0.03$ on proportions greater than $1$.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > samples <- tibble::tribble(
> >   ~sample, ~successes, ~trials,
> >   "3 successes in 5 trials", 3, 5,
> >   "55 successes in 91 trials", 55, 91
> > )
> > proportion_grid <- seq(0, 1.3, length.out = 521)
> > curve_names <- c("Exact", "Laplace")
> > curve_colors <- c("#0072B2", "#D55E00")
> >
> > laplace_densities <- samples |>
> >   tidyr::expand_grid(proportion = proportion_grid) |>
> >   dplyr::mutate(
> >     map_estimate = successes / trials,
> >     laplace_sd = sqrt(map_estimate * (1 - map_estimate) / trials),
> >     Exact = stats::dbeta(
> >       proportion, 1 + successes, 1 + trials - successes
> >     ),
> >     Laplace = stats::dnorm(proportion, map_estimate, laplace_sd)
> >   ) |>
> >   tidyr::pivot_longer(
> >     cols = tidyselect::all_of(curve_names),
> >     names_to = "posterior",
> >     values_to = "density"
> >   ) |>
> >   labelled::set_variable_labels(
> >     proportion = "Proportion",
> >     density = "Posterior density",
> >     posterior = "Posterior"
> >   )
> >
> > laplace_densities |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = proportion,
> >     y = density,
> >     color = posterior,
> >     linetype = posterior
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::scale_color_manual(values = curve_colors) +
> >   ggplot2::facet_wrap(ggplot2::vars(sample), scales = "free_y") +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Two panels of density curves for a proportion. With 91 trials, the exact posterior and its Laplace approximation are narrow and nearly the same. With 5 trials, both are wide, and the Laplace approximation is symmetric and extends past 1, while the exact posterior is skewed left and stops at 1.](laplace-inla_files/figure-revealjs/laplace-proportion-1.png)](laplace-inla_files/figure-revealjs/laplace-proportion-1.png "Figure 1: The exact posterior density of a proportion and its Laplace approximation, for a small sample and a larger one")
> >
> > Figure 1: The [exact posterior density](bayesian-inference.llms.md#def-posterior) of a [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) and its [Laplace approximation](#def-laplace-approximation), for a small [sample](exploratory-descriptive.llms.md#def-sample) and a larger one

> **NOTE:**
>
> **Theorem 1 (The Laplace approximation is a quadratic approximation of the log posterior density)** Let $g(\theta) \stackrel{\text{def}}{=}{\operatorname{log}\mathopen{}\left\{\mathbb{p}(\theta\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})\right\}\mathclose{}}$ be twice [differentiable at](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-differentiable) the [MAP estimate](bayesian-inference.llms.md#def-map) $\hat{\theta}_{\text{MAP}}$, with $g'(\hat{\theta}_{\text{MAP}}) = 0$ and $g''(\hat{\theta}_{\text{MAP}}) < 0$. Let $\tilde{g}$ be the second-degree [Taylor polynomial](https://morrison-lab.github.io/mds/calculus-taylor-series.html#def-taylor-polynomial) of $g$ at $\hat{\theta}_{\text{MAP}}$. Then, up to an added constant that does not depend on the parameter, this [Taylor polynomial](https://morrison-lab.github.io/mds/calculus-taylor-series.html#def-taylor-polynomial) $\tilde{g}$ is the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of the [Laplace approximation](#def-laplace-approximation). It is
>
> $$\tilde{g}(\theta) = g(\hat{\theta}_{\text{MAP}}) - \frac{{\mathopen{}\left(\theta- \hat{\theta}_{\text{MAP}}\right)\mathclose{}}^{2}}{2 \sigma^2_{\text{LA}}} \tag{3}$$

> **NOTE:**
>
> *Proof*. A second-degree [Taylor polynomial](https://morrison-lab.github.io/mds/calculus-taylor-series.html#def-taylor-polynomial) has three terms. The [slope](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) $g'(\hat{\theta}_{\text{MAP}})$ is $0$, and the [second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) $g''(\hat{\theta}_{\text{MAP}})$ is $-1 / \sigma^2_{\text{LA}}$ by [Equation 1](#eq-laplace-approximation):
>
> $$\begin{aligned}
> &\tilde{g}(\theta)\\
> &\quad= g(\hat{\theta}_{\text{MAP}}) + g'(\hat{\theta}_{\text{MAP}}) {\mathopen{}\left(\theta - \hat{\theta}_{\text{MAP}}\right)\mathclose{}}\\
> &\qquad + \frac{g''(\hat{\theta}_{\text{MAP}})}{2} {\mathopen{}\left(\theta- \hat{\theta}_{\text{MAP}}\right)\mathclose{}}^{2}\\
> &\quad= g(\hat{\theta}_{\text{MAP}}) - \frac{{\mathopen{}\left(\theta- \hat{\theta}_{\text{MAP}}\right)\mathclose{}}^{2}}{2 \sigma^2_{\text{LA}}}
> \end{aligned}
> \tag{4}$$
>
> The [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of ${\operatorname{N}\mathopen{}\left(\hat{\theta}_{\text{MAP}},\, \sigma^2_{\text{LA}}\right)\mathclose{}}$ is
>
> $$-\frac{1}{2} {\operatorname{log}\mathopen{}\left\{2 \pi \sigma^2_{\text{LA}}\right\}\mathclose{}} - \frac{{\mathopen{}\left(\theta- \hat{\theta}_{\text{MAP}}\right)\mathclose{}}^{2}}{2 \sigma^2_{\text{LA}}} \tag{5}$$
>
> It differs from $\tilde{g}(\theta)$ by $g(\hat{\theta}_{\text{MAP}}) + \frac{1}{2} {\operatorname{log}\mathopen{}\left\{2 \pi \sigma^2_{\text{LA}}\right\}\mathclose{}}$, and that difference does not depend on $\theta$.

> **NOTE:**
>
> **Example 2 (The quadratic approximation for three successes in five trials)** In [Example 1](#exm-laplace-proportion) with 3 successes in 5 trials, [Figure 2](#fig-laplace-taylor) draws the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) [posterior density](bayesian-inference.llms.md#def-posterior) of the [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) and its second-degree [Taylor polynomial](https://morrison-lab.github.io/mds/calculus-taylor-series.html#def-taylor-polynomial) at the [MAP estimate](bayesian-inference.llms.md#def-map) $0.6$. At $0.6$ the two curves agree in height, in [first derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) and in [second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative). Away from it they separate: the log posterior density goes to $-\infty$ at $0$ and $1$, and the [parabola](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-parabola) does not.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > map_estimate <- 0.6
> > laplace_variance <- map_estimate * (1 - map_estimate) / 5
> > log_density_peak <- stats::dbeta(map_estimate, 4, 3, log = TRUE)
> > inner_proportions <- seq(0.01, 0.99, by = 0.01)
> > curve_names <- c("Log posterior density", "Quadratic approximation")
> > curve_colors <- c("#0072B2", "#D55E00")
> >
> > quadratic_curves <- tibble::tibble(proportion = inner_proportions) |>
> >   dplyr::mutate(
> >     "Log posterior density" = stats::dbeta(
> >       proportion, 4, 3,
> >       log = TRUE
> >     ),
> >     "Quadratic approximation" = log_density_peak -
> >       (proportion - map_estimate)^2 / (2 * laplace_variance)
> >   ) |>
> >   tidyr::pivot_longer(
> >     cols = tidyselect::all_of(curve_names),
> >     names_to = "curve",
> >     values_to = "log_density"
> >   ) |>
> >   labelled::set_variable_labels(
> >     proportion = "Proportion",
> >     log_density = "Log density",
> >     curve = "Curve"
> >   )
> >
> > quadratic_curves |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = proportion,
> >     y = log_density,
> >     color = curve,
> >     linetype = curve
> >   ) +
> >   ggplot2::geom_vline(
> >     xintercept = map_estimate,
> >     linetype = "dotted"
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::scale_color_manual(values = curve_colors) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Two curves against the proportion from 0 to 1. The log posterior density and a downward parabola touch at their common peak at 0.6, where a dotted vertical line stands. Toward 0 and toward 1, the log posterior density falls below the parabola.](laplace-inla_files/figure-revealjs/laplace-taylor-1.png)](laplace-inla_files/figure-revealjs/laplace-taylor-1.png "Figure 2: The log posterior density of a proportion after 3 successes in 5 trials, and its second-degree Taylor polynomial at the MAP estimate (dotted line)")
> >
> > Figure 2: The [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) [posterior density](bayesian-inference.llms.md#def-posterior) of a [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) after 3 successes in 5 trials, and its second-degree [Taylor polynomial](https://morrison-lab.github.io/mds/calculus-taylor-series.html#def-taylor-polynomial) at the [MAP estimate](bayesian-inference.llms.md#def-map) (dotted line)

> **NOTE:**
>
> **Theorem 2 (A quadratic approximation of the log posterior density gives an approximate marginal likelihood)** Let $h(\theta) \stackrel{\text{def}}{=}{\operatorname{log}\mathopen{}\left\{\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\mid\theta)\, \mathbb{p}(\theta)\right\}\mathclose{}}$, and let $\tilde{h}$ be its second-degree [Taylor polynomial](https://morrison-lab.github.io/mds/calculus-taylor-series.html#def-taylor-polynomial) at the [MAP estimate](bayesian-inference.llms.md#def-map) $\hat{\theta}_{\text{MAP}}$, under the conditions of [Theorem 1](#thm-laplace-taylor). Replacing $h$ with $\tilde{h}$ in the [marginal likelihood](bayesian-inference.llms.md#def-marginal-likelihood) $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}) = \int_{\mathbb{R}} {\operatorname{exp}\mathopen{}\left\{h(\theta)\right\}\mathclose{}}\, d\theta$ gives the approximate marginal likelihood
>
> $$\begin{aligned}
> &\int_{\mathbb{R}} {\operatorname{exp}\mathopen{}\left\{\tilde{h}(\theta)\right\}\mathclose{}}\, d\theta\\
> &\quad= \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\mid\hat{\theta}_{\text{MAP}})\, \mathbb{p}(\hat{\theta}_{\text{MAP}}) \sqrt{2 \pi \sigma^2_{\text{LA}}}
> \end{aligned}
> \tag{6}$$

> **NOTE:**
>
> *Proof*. [Bayes’ theorem](https://morrison-lab.github.io/pds/probability-basics.html#thm-bayes) splits $h$ into two terms:
>
> $$h(\theta) = {\operatorname{log}\mathopen{}\left\{\mathbb{p}(\theta\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})\right\}\mathclose{}} \tag{7}$$
>
> The last term does not depend on $\theta$, so $h$ has the same [derivatives](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) as the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) of the [posterior density](bayesian-inference.llms.md#def-posterior). [Theorem 1](#thm-laplace-taylor) then gives
>
> $$\tilde{h}(\theta) = h(\hat{\theta}_{\text{MAP}}) - \frac{{\mathopen{}\left(\theta- \hat{\theta}_{\text{MAP}}\right)\mathclose{}}^{2}}{2 \sigma^2_{\text{LA}}} \tag{8}$$
>
> A [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal) has [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) $1$, so
>
> $$\int_{\mathbb{R}} {\operatorname{exp}\mathopen{}\left\{-\frac{{\mathopen{}\left(\theta- \hat{\theta}_{\text{MAP}}\right)\mathclose{}}^{2}}{2 \sigma^2_{\text{LA}}}\right\}\mathclose{}}\, d\theta= \sqrt{2 \pi \sigma^2_{\text{LA}}} \tag{9}$$
>
> Take the constant $h(\hat{\theta}_{\text{MAP}})$ out of the integral, and then use [Equation 9](#eq-laplace-gaussian-integral):
>
> $$\begin{aligned}
> &\int_{\mathbb{R}} {\operatorname{exp}\mathopen{}\left\{\tilde{h}(\theta)\right\}\mathclose{}}\, d\theta\\
> &\quad= {\operatorname{exp}\mathopen{}\left\{h(\hat{\theta}_{\text{MAP}})\right\}\mathclose{}}\\
> &\qquad \cdot \int_{\mathbb{R}} {\operatorname{exp}\mathopen{}\left\{-\frac{{\mathopen{}\left(\theta- \hat{\theta}_{\text{MAP}}\right)\mathclose{}}^{2}}{2 \sigma^2_{\text{LA}}}\right\}\mathclose{}}\, d\theta\\
> &\quad= {\operatorname{exp}\mathopen{}\left\{h(\hat{\theta}_{\text{MAP}})\right\}\mathclose{}} \sqrt{2 \pi \sigma^2_{\text{LA}}}
> \end{aligned}
> \tag{10}$$
>
> Since $h$ is the log of a product, the factor ${\operatorname{exp}\mathopen{}\left\{h(\hat{\theta}_{\text{MAP}})\right\}\mathclose{}}$ is $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\mid\hat{\theta}_{\text{MAP}})\, \mathbb{p}(\hat{\theta}_{\text{MAP}})$, which gives [Equation 6](#eq-laplace-marginal-likelihood).

> **NOTE:**
>
> **Example 3 (The approximate marginal likelihood for a proportion)** In [Example 1](#exm-laplace-proportion), the [marginal likelihood](bayesian-inference.llms.md#def-marginal-likelihood) of the $n$ [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) is $\int_0^1 \pi^{r} (1 - \pi)^{n - r}\, d\pi$, a value of the [Beta function](https://morrison-lab.github.io/pds/beta-distribution.html#def-beta-function), and [Theorem 2](#thm-laplace-marginal-likelihood) approximates it by $\hat{\pi}^{r} (1 - \hat{\pi})^{n - r} \sqrt{2 \pi\, \hat{\pi}(1 - \hat{\pi}) / n}$, where $\hat{\pi}= r / n$. The approximation is the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) of a multiple of a [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal) over all [real numbers](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers), including those outside $(0, 1)$. The [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) of the approximation to the [exact marginal likelihood](bayesian-inference.llms.md#def-marginal-likelihood) is $1.14$ for the small [sample](exploratory-descriptive.llms.md#def-sample) and $1.01$ for the larger one:
>
> Show code
>
> ``` downlit
> tibble::tribble(
>   ~successes, ~trials,
>   3, 5,
>   55, 91
> ) |>
>   dplyr::mutate(
>     map_estimate = successes / trials,
>     laplace_variance = map_estimate * (1 - map_estimate) / trials,
>     likelihood = map_estimate^successes *
>       (1 - map_estimate)^(trials - successes),
>     approximate = likelihood * sqrt(2 * pi * laplace_variance),
>     exact = beta(successes + 1, trials - successes + 1),
>     ratio = approximate / exact
>   ) |>
>   dplyr::select(successes, trials, ratio) |>
>   dplyr::mutate(ratio = round(ratio, 3))
> ```

# 2 Integrated nested Laplace approximation

> **NOTE:**
>
> **Definition 2 (Latent Gaussian model)** A **latent Gaussian model** is a [hierarchical model](bayesian-inference.llms.md#def-hierarchical-model) for $n$ [observations](exploratory-descriptive.llms.md#def-observation) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}= (y_1, \ldots, y_n)$ with [hyperparameters](bayesian-inference.llms.md#def-hyperparameter) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ and unobserved variables $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}= (z_1, \ldots, z_m)$, $m \geq n$, that have the [multivariate Gaussian distribution](https://morrison-lab.github.io/pds/multivariate-gaussian.html#def-mvn) ${\operatorname{N}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\mu}}\vphantom{\mu}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}),\, \Sigma(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}$ given $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ [\[2\]](#ref-rue2009inla):
>
> $$\begin{aligned}
> &\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\\
> &\quad\stackrel{\text{def}}{=}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\, \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}) \prod_{i=1}^n\mathbb{p}(y_i\mid z_i, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> \end{aligned}
> \tag{11}$$
>
> Each observation has its own unobserved variable, but that variable can be a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of others. In a model with several effects, $z_i$ is the sum of the effects on observation $i$, and the effects themselves are among $z_{n+ 1}, \ldots, z_m$.

> **NOTE:**
>
> **Example 4 (Failures of ten pumps)** Ten pumps at the Farley 1 nuclear plant ran for between 1,050 and 126,000 hours, and each failed at least once [\[3\]](#ref-gaver1987robust). [Table 1](#tbl-pump-failures) shows the [data](model-validation.llms.md#def-data-set), and [Figure 3](#fig-pump-failures) shows how far apart the failure [rates](https://morrison-lab.github.io/pds/distributions.html#def-event-rate) are.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > pumps <- tibble::tribble(
> >   ~pump, ~failures, ~hours,
> >   1, 5, 94.3,
> >   2, 1, 15.7,
> >   3, 5, 62.9,
> >   4, 14, 126,
> >   5, 3, 5.24,
> >   6, 19, 31.4,
> >   7, 1, 1.05,
> >   8, 1, 1.05,
> >   9, 4, 2.1,
> >   10, 22, 10.5
> > )
> > pumps |>
> >   dplyr::rename(
> >     Pump = pump,
> >     Failures = failures,
> >     "Thousands of hours" = hours
> >   ) |>
> >   knitr::kable(format = "pipe")
> > ```
> >
> > | Pump | Failures | Thousands of hours |
> > |-----:|---------:|-------------------:|
> > |    1 |        5 |              94.30 |
> > |    2 |        1 |              15.70 |
> > |    3 |        5 |              62.90 |
> > |    4 |       14 |             126.00 |
> > |    5 |        3 |               5.24 |
> > |    6 |       19 |              31.40 |
> > |    7 |        1 |               1.05 |
> > |    8 |        1 |               1.05 |
> > |    9 |        4 |               2.10 |
> > |   10 |       22 |              10.50 |
> >
> > Table 1: Failures and running time of ten pumps, from Gaver and O’Muircheartaigh [\[3\]](#ref-gaver1987robust)
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > pumps |>
> >   dplyr::mutate(
> >     pump = factor(pump),
> >     observed_rate = failures / hours
> >   ) |>
> >   labelled::set_variable_labels(
> >     pump = "Pump",
> >     observed_rate = "Failures per thousand hours (log scale)"
> >   ) |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = observed_rate,
> >     y = pump
> >   ) +
> >   ggplot2::geom_point(size = 2) +
> >   ggplot2::scale_x_log10()
> > ```
> >
> > [![Dot plot of failures per thousand hours for ten pumps, on a log scale. Pumps 1 to 4 are between 0.05 and 0.12, pumps 5 to 8 are between 0.5 and 1, and pumps 9 and 10 are near 2.](laplace-inla_files/figure-revealjs/pump-failure-rates-1.png)](laplace-inla_files/figure-revealjs/pump-failure-rates-1.png "Figure 3: Failures per thousand hours of each pump")
> >
> > Figure 3: Failures per thousand hours of each pump
>
> Let $y_i$ be the number of failures of pump $i$, let $t_i$ be its time in thousands of hours, and let $z_i$ be the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) of its unknown failure rate. Our [latent Gaussian model](#def-latent-gaussian-model) is
>
> $$\begin{aligned}
> y_i\mid z_i&\sim \operatorname{Poisson}\mathopen{}\left(t_i{\operatorname{exp}\mathopen{}\left\{z_i\right\}\mathclose{}}\right)\mathclose{}
> && \text{(data)}
> \\
> z_i\mid\mu, \sigma&\ \sim_{\operatorname{iid}}\ {\operatorname{N}\mathopen{}\left(\mu, \sigma^2\right)\mathclose{}}
> && \text{(rates)}
> \\
> \mu&\sim {\operatorname{N}\mathopen{}\left(0, 2^2\right)\mathclose{}}
> && \text{(prior)}
> \\
> \mathbb{p}(\sigma) &= {\operatorname{exp}\mathopen{}\left\{-\sigma\right\}\mathclose{}}, \quad \sigma> 0
> && \text{(prior)}
> \end{aligned}
> \tag{12}$$
>
> with [hyperparameters](bayesian-inference.llms.md#def-hyperparameter) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}= (\mu, \sigma)$. The two [priors](bayesian-inference.llms.md#def-prior) are our choice. The one for $\sigma$ is an [exponential distribution](https://morrison-lab.github.io/pds/random-variables.html#def-exponential) with rate 1.

> **NOTE:**
>
> **Exercise 1 (The Laplace variance of one log rate)** Fix the [hyperparameters](bayesian-inference.llms.md#def-hyperparameter) $\mu$ and $\sigma$ of the model in [Example 4](#exm-pump-model), and let $\hat{z}_i$ be the [mode](https://morrison-lab.github.io/pds/random-variables.html#def-mode) of $\mathbb{p}(z_i\mid y_i, \mu, \sigma)$.
>
> Express the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2_{\text{LA}}$ of the [Laplace approximation](#def-laplace-approximation) of that [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) in terms of $t_i$, $\hat{z}_i$, and $\sigma$.

> **NOTE:**
>
> *Solution 1*. By [Bayes’ theorem](https://morrison-lab.github.io/pds/probability-basics.html#thm-bayes) and then the [distributions](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) in [Equation 12](#eq-pump-model), the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) of $z_i$ given $(y_i, \mu, \sigma)$ is as follows, where the [constants](https://morrison-lab.github.io/mcs/chapters/functions.html#def-constant) do not depend on $z_i$:
>
> $$\begin{aligned}
> &{\operatorname{log}\mathopen{}\left\{\mathbb{p}(z_i\mid y_i, \mu, \sigma)\right\}\mathclose{}}\\
> &\quad= {\operatorname{log}\mathopen{}\left\{\mathbb{p}(y_i\mid z_i)\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{\mathbb{p}(z_i\mid\mu, \sigma)\right\}\mathclose{}}\\
> &\qquad + \text{constant}
> \\
> &\quad= y_iz_i- t_i{\operatorname{exp}\mathopen{}\left\{z_i\right\}\mathclose{}} - \frac{{\mathopen{}\left(z_i- \mu\right)\mathclose{}}^{2}}{2 \sigma^2}\\
> &\qquad + \text{constant}
> \end{aligned}
> \tag{13}$$
>
> The first two [derivatives](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of that log density are
>
> $$\begin{aligned}
> &\frac{\partial}{\partial z_i} {\operatorname{log}\mathopen{}\left\{\mathbb{p}(z_i\mid y_i, \mu, \sigma)\right\}\mathclose{}}\\
> &\quad= y_i- t_i{\operatorname{exp}\mathopen{}\left\{z_i\right\}\mathclose{}} - \frac{z_i- \mu}{\sigma^2}
> \\
> &\frac{\partial^2 }{\partial z_i^2} {\operatorname{log}\mathopen{}\left\{\mathbb{p}(z_i\mid y_i, \mu, \sigma)\right\}\mathclose{}}\\
> &\quad= - t_i{\operatorname{exp}\mathopen{}\left\{z_i\right\}\mathclose{}} - \frac{1}{\sigma^2}
> \end{aligned}
> \tag{14}$$
>
> Substituting the [second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) at the [mode](https://morrison-lab.github.io/pds/random-variables.html#def-mode) $\hat{z}_i$ into [Equation 1](#eq-laplace-approximation) gives
>
> $$\sigma^2_{\text{LA}} = \frac{1}{t_i{\operatorname{exp}\mathopen{}\left\{\hat{z}_i\right\}\mathclose{}} + 1 / \sigma^2} \tag{15}$$

> **NOTE:**
>
> **Definition 3 (Integrated nested Laplace approximation, INLA)** Take a [latent Gaussian model](#def-latent-gaussian-model) and an evenly spaced grid of [hyperparameter](bayesian-inference.llms.md#def-hyperparameter) values $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_1, \ldots, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_K$. At each one, use [Laplace approximations](#def-laplace-approximation) to get an approximate [posterior density](bayesian-inference.llms.md#def-posterior) $\tilde{\mathbb{p}}(z_i\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_k)$ of $z_i$ and an approximate [marginal likelihood](bayesian-inference.llms.md#def-marginal-likelihood) $\tilde{\mathbb{p}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_k)$. The **integrated nested Laplace approximation**, or **INLA**, of the [posterior density](bayesian-inference.llms.md#def-posterior) of $z_i$ is the following [weighted average](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-average) [\[2\]](#ref-rue2009inla), [\[4\]](#ref-wikipedia_inla):
>
> $$\begin{aligned}
> \tilde{\mathbb{p}}(z_i\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}) &\stackrel{\text{def}}{=}\sum_{k=1}^{K} w_k\, \tilde{\mathbb{p}}(z_i\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_k)\\
> w_k &\stackrel{\text{def}}{=}\frac{\tilde{\mathbb{p}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_k)\, \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_k)}{\sum_{j=1}^{K} \tilde{\mathbb{p}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_j)\, \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_j)}
> \end{aligned}
> \tag{16}$$

> **NOTE:**
>
> *Remark 1* (The sum over the grid approximates an integral). The [exact posterior density](bayesian-inference.llms.md#def-posterior) of $z_i$ is the [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) $\int \mathbb{p}(z_i\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\, \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})\, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, by the [law of total probability for densities](https://morrison-lab.github.io/pds/random-vectors.html#cor-total-prob-density). [Definition 3](#def-inla) puts an approximation in place of each of the two densities inside that integral, $w_k$ standing for $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_k \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})$ times the width of a grid cell, and puts the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) over the grid in place of the integral. The [Laplace approximations](#def-laplace-approximation) are thus [nested](https://en.wiktionary.org/wiki/nested) inside a numerical integral.

> **NOTE:**
>
> **Example 5 (INLA with Gaussian densities for the ten pumps)** For the model of [Example 4](#exm-pump-model), given $(\mu, \sigma)$ the ten [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) [rates](https://morrison-lab.github.io/pds/distributions.html#def-event-rate) are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) in the [posterior](bayesian-inference.llms.md#def-posterior), so each one gets its own [Laplace approximation](#def-laplace-approximation), with the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) in [Equation 15](#eq-pump-laplace-variance), and the approximate [marginal likelihood](bayesian-inference.llms.md#def-marginal-likelihood) is a product of ten factors, each from [Theorem 2](#thm-laplace-marginal-likelihood). The code finds each [mode](https://morrison-lab.github.io/pds/random-variables.html#def-mode) with [Newton’s method](mle-data-examples.llms.md#def-newton-raphson) for each of 2,050 values of the [hyperparameters](bayesian-inference.llms.md#def-hyperparameter) $(\mu, \sigma)$:
>
> Code: INLA by hand
>
> ``` downlit
> mean_grid <- seq(-5, 3, length.out = 41)
> sd_grid <- seq(0.1, 5, length.out = 50)
> hyperparameters <- tidyr::expand_grid(
>   mean = mean_grid,
>   sd = sd_grid
> )
>
> laplace_fits <- hyperparameters |>
>   tidyr::expand_grid(pumps) |>
>   dplyr::mutate(log_rate = log((failures + 0.5) / hours))
>
> # Newton's method, on every pump and grid value at once;
> # no step may be longer than 1
> for (iteration in 1:50) {
>   laplace_fits <- laplace_fits |>
>     dplyr::mutate(
>       expected = hours * exp(log_rate),
>       slope = failures - expected - (log_rate - mean) / sd^2,
>       laplace_variance = 1 / (expected + 1 / sd^2),
>       newton_step = slope * laplace_variance,
>       log_rate = log_rate + pmin(pmax(newton_step, -1), 1)
>     )
> }
>
> # the approximate log marginal likelihood of each pump,
> # with every term taken at the final value of log_rate
> laplace_fits <- laplace_fits |>
>   dplyr::mutate(
>     expected = hours * exp(log_rate),
>     laplace_variance = 1 / (expected + 1 / sd^2),
>     log_likelihood = stats::dpois(failures, expected, log = TRUE),
>     log_latent = stats::dnorm(log_rate, mean, sd, log = TRUE),
>     log_marginal = log_likelihood + log_latent +
>       0.5 * log(2 * pi * laplace_variance)
>   )
>
> # the weight of each grid value
> grid_weights <- laplace_fits |>
>   dplyr::summarise(
>     log_marginal = sum(log_marginal),
>     .by = c("mean", "sd")
>   ) |>
>   dplyr::mutate(
>     log_prior = stats::dnorm(mean, 0, 2, log = TRUE) +
>       stats::dexp(sd, 1, log = TRUE),
>     log_weight = log_marginal + log_prior,
>     unscaled = exp(log_weight - max(log_weight)),
>     weight = unscaled / sum(unscaled)
>   ) |>
>   dplyr::select("mean", "sd", "weight")
> ```
>
> This model is small enough to check: given $(\mu, \sigma)$, the [exact posterior](bayesian-inference.llms.md#def-posterior) of each log rate needs only one one-dimensional [integral](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral), which the code for [Figure 4](#fig-inla-pumps) computes numerically. The [INLA](#def-inla) [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) and the [exact density](bayesian-inference.llms.md#def-posterior) nearly coincide for pump 10, which failed 22 times. Pump 7 failed once. Its exact density is skewed left, and its INLA density has [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $-0.50$ instead of $-0.71$. Given $(\mu, \sigma)$, that skew comes from the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) [likelihood](intro-MLEs.llms.md#def-lik) of a single failure, and the [Gaussian densities](https://morrison-lab.github.io/pds/random-variables.html#def-normal) in this example cannot follow it.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > grid_step <- 0.1
> > latent_grid <- seq(-9, 5, by = grid_step)
> > grid_keys <- c("mean", "sd")
> > visible_rates <- c(-5, 3)
> > curve_names <- c("Exact", "INLA")
> > curve_colors <- c("#0072B2", "#D55E00")
> >
> > conditional_densities <- laplace_fits |>
> >   dplyr::select("pump", "failures", "hours", "mean", "sd", "log_rate",
> >                 "laplace_variance") |>
> >   tidyr::expand_grid(latent = latent_grid) |>
> >   dplyr::mutate(
> >     likelihood = stats::dpois(failures, hours * exp(latent)),
> >     joint = likelihood * stats::dnorm(latent, mean, sd),
> >     laplace = stats::dnorm(latent, log_rate, sqrt(laplace_variance))
> >   ) |>
> >   dplyr::mutate(
> >     marginal = sum(joint) * grid_step,
> >     .by = c("pump", "mean", "sd")
> >   )
> >
> > # the exact weights: each marginal likelihood integrated numerically
> > exact_weights <- conditional_densities |>
> >   dplyr::distinct(pump, mean, sd, marginal) |>
> >   dplyr::summarise(
> >     likelihood = prod(marginal),
> >     .by = c("mean", "sd")
> >   ) |>
> >   dplyr::mutate(
> >     prior = stats::dnorm(mean, 0, 2) * stats::dexp(sd, 1),
> >     unscaled = likelihood * prior,
> >     exact_weight = unscaled / sum(unscaled)
> >   ) |>
> >   dplyr::select("mean", "sd", "exact_weight")
> >
> > pump_densities <- conditional_densities |>
> >   dplyr::filter(pump %in% c(7, 10)) |>
> >   dplyr::left_join(
> >     grid_weights,
> >     by = grid_keys,
> >     relationship = "many-to-one"
> >   ) |>
> >   dplyr::left_join(
> >     exact_weights,
> >     by = grid_keys,
> >     relationship = "many-to-one"
> >   ) |>
> >   dplyr::summarise(
> >     Exact = sum(exact_weight * joint / marginal),
> >     INLA = sum(weight * laplace),
> >     .by = c("pump", "failures", "latent")
> >   ) |>
> >   tidyr::pivot_longer(
> >     cols = tidyselect::all_of(curve_names),
> >     names_to = "posterior",
> >     values_to = "density"
> >   ) |>
> >   dplyr::mutate(
> >     panel = paste0("Pump ", pump, " (failures: ", failures, ")"),
> >     panel = stats::reorder(panel, pump)
> >   ) |>
> >   labelled::set_variable_labels(
> >     latent = "Log failure rate",
> >     density = "Posterior density",
> >     posterior = "Posterior"
> >   )
> >
> > pump_densities |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = latent,
> >     y = density,
> >     color = posterior,
> >     linetype = posterior
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::scale_color_manual(values = curve_colors) +
> >   ggplot2::facet_wrap(ggplot2::vars(panel)) +
> >   ggplot2::coord_cartesian(xlim = visible_rates) +
> >   ggplot2::theme(legend.position = "bottom")
> > ```
> >
> > [![Two panels of posterior density curves for a pump's log failure rate. For pump 10, with 22 failures, the exact curve and the INLA curve nearly coincide. For pump 7, with 1 failure, the exact curve is skewed to the left, and the INLA curve is nearly symmetric and sits to the right of the exact curve.](laplace-inla_files/figure-revealjs/inla-pumps-densities-1.png)](laplace-inla_files/figure-revealjs/inla-pumps-densities-1.png "Figure 4: The INLA and exact posterior densities of the log failure rates of two pumps")
> >
> > Figure 4: The [INLA](#def-inla) and [exact posterior densities](bayesian-inference.llms.md#def-posterior) of the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-natural-log) failure [rates](https://morrison-lab.github.io/pds/distributions.html#def-event-rate) of two pumps

The [R-INLA](https://www.r-inla.org/whatisinla/) package fits [latent Gaussian models](#def-latent-gaussian-model), including models with thousands of latent variables that depend on one another, such as those for spatial [data](model-validation.llms.md#def-data-set). For dependent latent variables, [INLA](#def-inla) approximates their [joint](https://morrison-lab.github.io/pds/joint-conditional.html#def-joint-pdf) [posterior distribution](bayesian-inference.llms.md#def-posterior) given each [hyperparameter](bayesian-inference.llms.md#def-hyperparameter) value with a [multivariate Gaussian distribution](https://morrison-lab.github.io/pds/multivariate-gaussian.html#def-mvn), and gets the approximate [marginal likelihood](bayesian-inference.llms.md#def-marginal-likelihood) of that value from it. For the [posterior density](bayesian-inference.llms.md#def-posterior) of each latent variable given the hyperparameters, Rue et al. [\[2\]](#ref-rue2009inla) compare the [Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-normal) used in [Example 5](#exm-inla-pumps) with two others that follow skew better.

# 3 Further reading

- Rue et al. [\[2\]](#ref-rue2009inla), the paper that introduced [INLA](#def-inla), compares it with [Markov chain Monte Carlo](https://morrison-lab.github.io/rme/chapters/mcmc.html#def-mcmc).
- Gómez-Rubio [\[5\]](#ref-gomezrubio2020inla), a book on fitting Bayesian models with R-INLA, is [free online](https://becarioprecario.bitbucket.io/inla-gitbook/index.html).
- Moraga [\[6\]](#ref-moraga2019geospatial), a book on spatial [data](model-validation.llms.md#def-data-set) in public health, introduces INLA in Chapter 3 and is [free online](https://www.paulamoraga.com/book-geospatial/index.html).
- The R-INLA project [explains what INLA is](https://www.r-inla.org/whatisinla/) and how to install the software.

Zhengyu Lu suggested the last three.

# Definitions on this page

- [Definition 1 (Laplace approximation, quadratic approximation)](#def-laplace-approximation)
- [Definition 2 (Latent Gaussian model)](#def-latent-gaussian-model)
- [Definition 3 (Integrated nested Laplace approximation, INLA)](#def-inla)

# References

\[1\]

Wikipedia contributors, “Laplace’s approximation — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Laplace_approximation>

\[2\]

H. Rue, S. Martino, and N. Chopin, “Approximate Bayesian inference for latent Gaussian models by using integrated nested Laplace approximations,” *Journal of the Royal Statistical Society: Series B (Statistical Methodology)*, vol. 71, no. 2, pp. 319–392, 2009, doi: [10.1111/j.1467-9868.2008.00700.x](https://doi.org/10.1111/j.1467-9868.2008.00700.x).

\[3\]

D. P. Gaver and I. G. O’Muircheartaigh, “Robust empirical Bayes analyses of event rates,” *Technometrics*, vol. 29, no. 1, pp. 1–15, 1987, doi: [10.1080/00401706.1987.10488178](https://doi.org/10.1080/00401706.1987.10488178).

\[4\]

Wikipedia contributors, “Integrated nested laplace approximations — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Integrated_nested_Laplace_approximations>

\[5\]

V. Gómez-Rubio, *Bayesian inference with INLA*. Boca Raton, FL: Chapman; Hall/CRC, 2020. doi: [10.1201/9781315175584](https://doi.org/10.1201/9781315175584).

\[6\]

P. Moraga, *Geospatial health data: Modeling and visualization with R-INLA and Shiny*. Boca Raton, FL: Chapman; Hall/CRC, 2019. doi: [10.1201/9780429341823](https://doi.org/10.1201/9780429341823).

Back to top
