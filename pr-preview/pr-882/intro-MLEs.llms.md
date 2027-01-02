# Introduction to Maximum Likelihood Inference

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-02 00:16:26 (PST)

# 1 Overview of maximum likelihood estimation

These notes are derived primarily from [\[1, Ch. 1–5\]](#ref-dobson4e), with some material from [\[2\]](#ref-mclachlan2007em) and [\[3\]](#ref-CaseBerg01).

## 1.1 The likelihood function

> **NOTE:**
>
> **Definition 1 (Likelihood of a single observation)** Let $X$ be a random variable, with observed value $x$, and let $\mathbb{p}_{\Theta}(X = x)$ be a probability model for the distribution of $X$, with parameter vector $\Theta$. The **likelihood** of the parameter value $\theta$, for model $\mathbb{p}_{\Theta}(X = x)$ and data $X = x$, is the probability of the event $X = x$ when $\Theta= \theta$:
>
> $$\mathcal{L}(\theta) \stackrel{\text{def}}{=}\mathbb{p}_{\theta}(X = x)$$
>
> For a continuous random variable, the likelihood is the probability density of $X$ at $x$ instead.

> **NOTE:**
>
> **Example 1 (Likelihood of one Bernoulli observation)** If $X$ is a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) variable, $X \sim \operatorname{Ber}(\pi)$, then
>
> $$\mathbb{p}_{\pi}(X = x) = \pi^x (1 - \pi)^{1 - x}$$
>
> for $x \in \mathopen{}\left\{0, 1\right\}\mathclose{}$. If we observe $x = 1$, the likelihood is $\mathcal{L}(\pi) = \pi$: for example, $\mathcal{L}(0.2) = 0.2$ and $\mathcal{L}(0.7) = 0.7$, so the observation $x = 1$ is more likely under $\pi= 0.7$ than under $\pi= 0.2$.

> **NOTE:**
>
> **Definition 2 (Likelihood of a dataset)** Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\stackrel{\text{def}}{=}x_1, \ldots, x_n$ be a dataset with corresponding random vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$, and let $\mathbb{p}_{\Theta}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ be a probability model for the distribution of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$, with unknown parameter vector $\Theta$. The **likelihood** of the parameter value $\theta$, for model $\mathbb{p}_{\Theta}$ and data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$, is the *joint probability* (or joint density) of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ when $\Theta= \theta$:
>
> $$\begin{aligned}
> \mathcal{L}(\theta) &\stackrel{\text{def}}{=}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \Theta= \theta)
> && \text{(definition of the likelihood)}\\
> &= \mathbb{p}(X_1 = x_1, \ldots, X_n = x_n \mid \Theta= \theta)
> && \text{(write $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ componentwise)}
> \end{aligned}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_likelihood_function).

> **NOTE:**
>
> These notes mostly write $\mathcal{L}(\theta)$, leaving the data implicit. The [notation choices page](https://morrison-lab.github.io/macros/notation-choices.html#sec-likelihood-notation) explains why, and lists the other ways sources write the likelihood function.

> **NOTE:**
>
> **Exercise 1 (Likelihood of an independent sample)** For [mutually independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) data $X_1, \ldots, X_n$, write the [likelihood](#def-lik) $\mathcal{L}(\theta)$ in terms of the distributions of the individual $X_i$.

> **NOTE:**
>
> *Solution 1*. $$\begin{aligned}
> \mathcal{L}(\theta)
> &\stackrel{\text{def}}{=}\mathbb{p}(X_1 = x_1, \ldots, X_n = x_n \mid \theta)
> && \text{(definition of likelihood)}\\
> &= \prod_{i=1}^n\mathbb{p}(X_i= x_i\mid \theta)
> && \text{(definition of mutual independence)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 1 (Likelihood of an independent sample)** For [mutually independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) data $X_1, \ldots, X_n$:
>
> $$\mathcal{L}(\theta) = \prod_{i=1}^n\mathbb{p}(X_i= x_i\mid \theta) \tag{1}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 1](#exr-lik-iid).

> **NOTE:**
>
> **Definition 3 (Likelihood component (likelihood factor))** For a dataset $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ of mutually independent observations, the **likelihood component** (or **likelihood factor**) of observation $X_i= x_i$ is the likelihood of that observation alone:
>
> $$\mathcal{L}_i(\theta) \stackrel{\text{def}}{=}\mathbb{p}(X_i= x_i\mid \theta)$$

> **NOTE:**
>
> **Exercise 2 (Dataset likelihood from likelihood components)** For mutually independent data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\stackrel{\text{def}}{=}x_1, \ldots, x_n$, use [Theorem 1](#thm-lik-iid) to write the likelihood of the dataset in terms of the observations’ [likelihood components](#def-lik-factor).

> **NOTE:**
>
> *Solution 2*. $$\begin{aligned}
> \mathcal{L}(\theta)
> &= \prod_{i=1}^n\mathbb{p}(X_i= x_i\mid \theta)
> && \text{(likelihood of an independent sample)}\\
> &= \prod_{i=1}^n\mathcal{L}_i(\theta)
> && \text{(definition of likelihood components)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 2 (Dataset likelihood as a product of observation likelihoods)** For mutually independent data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\stackrel{\text{def}}{=}x_1, \ldots, x_n$, the likelihood of the dataset is the product of the observations’ [likelihood components](#def-lik-factor):
>
> $$\mathcal{L}(\theta) = \prod_{i=1}^n\mathcal{L}_i(\theta)$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 2](#exr-ds-lik-obs-lik).

## 1.2 The maximum likelihood estimate

> **NOTE:**
>
> **Definition 4 (Maximum likelihood estimate)** The **maximum likelihood estimate** (MLE) of a parameter vector $\Theta$, written $\hat\theta_{\text{ML}}$, is the value of $\Theta$ that maximizes the [likelihood](#def-lik):
>
> $$\hat\theta_{\text{ML}}\stackrel{\text{def}}{=}\arg \max_\Theta\mathcal{L}(\Theta) \tag{2}$$
>
> Source: Wikipedia contributors [\[5\]](#ref-wikipedia_maximum_likelihood_estimation).

> **NOTE:**
>
> **Example 2 (MLE for one Bernoulli observation)** In [Example 1](#exm-lik-obs), the likelihood of the observation $x = 1$ is $\mathcal{L}(\pi) = \pi$ for $\pi\in [0, 1]$. This function is increasing, so it is maximized at the upper edge of the parameter space: $\hat{\pi}_{\text{ML}} = 1$.

> **NOTE:**
>
> 5MinuteAI explains [maximum likelihood estimation](https://www.youtube.com/watch?v=Pa-GWE5JuH4) and works [examples](https://www.youtube.com/watch?v=w3a08digzfw) in five minutes each, following the University of Washington’s CSE 312 [\[6\]](#ref-fiveminuteai_probstat).

> **NOTE:**
>
> - Hogg et al. [\[7, Sec. 6.4, pp. 264–276\]](#ref-hoggtanis2015) covers maximum likelihood and method of moments estimation.
> - Casella and Berger [\[3, Sec. 7.2.2, pp. 315–323\]](#ref-CaseBerg01) covers maximum likelihood estimators.
> - Rice [\[8, Sec. 8.5, pp. 267–284\]](#ref-rice2007mathematical) covers the method of maximum likelihood.

## 1.3 Finding the maximum of a function

A [critical point](https://morrison-lab.github.io/vcods/optimization-critical-points.html#def-critical-point) of a [differentiable function](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-differentiable) of one [real number](https://morrison-lab.github.io/mcs/chapters/sets.html#def-real-numbers) is a value where its [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) is zero. For a differentiable function of a [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector), the counterpart is a [stationary point](https://morrison-lab.github.io/vcods/optimization-optimality.html#def-stationary-point), where the function’s [gradient](https://morrison-lab.github.io/vcods/vector-calculus-gradients.html#def-vector-derivative) is the [zero vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-zero-vector).

From calculus: if $f(x)$ is differentiable, its maximum over an interval of input values can occur only at an endpoint of the interval or at a [critical point](#def-critical-point). At a critical point $x_0$, $f''(x_0) < 0$ is sufficient for $x_0$ to be a local maximum, but not necessary: $f(x) = -x^4$ has a maximum at $x_0 = 0$, where $f''(0) = 0$. For a function of a vector, a negative definite Hessian matrix at a critical point is sufficient for a local maximum.

## 1.4 Directly maximizing the likelihood function for independent data

To find the maximizer of the likelihood function, we solve $\mathcal{L}'(\theta) = 0$ for $\theta$. For mutually independent data, [Equation 1](#eq-Lik) gives:

$$\begin{aligned}
\mathcal{L}'(\theta)
&= \frac{\partial}{\partial \theta} \mathcal{L}(\theta)
&& \text{(notation for the derivative)}\\
&= \frac{\partial}{\partial \theta} \prod_{i=1}^n\mathbb{p}(X_i= x_i\mid \theta)
&& \text{(likelihood of mutually independent data)}
\end{aligned}
\tag{3}$$

[Equation 3](#eq-deriv-Lik) is the derivative of a product of $n$ factors, which takes $n - 1$ applications of the [product rule](https://morrison-lab.github.io/mds/calculus.html#thm-product-rule) and produces $n$ terms. The log-likelihood avoids this work.

## 1.5 The log-likelihood function

> **NOTE:**
>
> **Definition 5 (Log-likelihood)** The **log-likelihood** of parameter value $\theta$, for model $\mathbb{p}_{\Theta}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})$ and data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$, is the natural logarithm of the likelihood:
>
> $$\ell\stackrel{\text{def}}{=}{\operatorname{log}\mathopen{}\left\{\mathcal{L}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}|\theta)\right\}\mathclose{}} \tag{4}$$

> **NOTE:**
>
> **Example 3 (Log-likelihood of one Bernoulli observation)** In [Example 1](#exm-lik-obs), $\mathcal{L}(\pi) = \pi$, so $\ell(\pi) = \log \pi$; for example, $\ell(0.7) = \log 0.7 \approx -0.357$.

> **NOTE:**
>
> **Exercise 3 (Comparing likelihoods through log-likelihoods)** Suppose $\mathcal{L}(\theta) > 0$ for every $\theta$. Determine how the parameter values that maximize the likelihood $\mathcal{L}$ relate to the parameter values that maximize the [log-likelihood](#def-loglik) $\ell$.

> **NOTE:**
>
> *Solution 3*. Let $\theta^*$ be a parameter value. The natural logarithm is strictly increasing on $(0, \infty)$, so for any $\theta_1$ and $\theta_2$, $\mathcal{L}(\theta_1) \ge \mathcal{L}(\theta_2)$ if and only if $\log \mathcal{L}(\theta_1) \ge \log \mathcal{L}(\theta_2)$, that is, $\ell(\theta_1) \ge \ell(\theta_2)$. So $\theta^*$ satisfies $\mathcal{L}(\theta^*) \ge \mathcal{L}(\theta)$ for every $\theta$ if and only if it satisfies $\ell(\theta^*) \ge \ell(\theta)$ for every $\theta$. So a parameter value $\theta^*$ maximizes $\mathcal{L}$ if and only if it maximizes $\ell$.

> **NOTE:**
>
> **Theorem 3 (Maximize the log-likelihood instead of the likelihood)** If $\mathcal{L}(\theta) > 0$ for every $\theta$, the likelihood and log-likelihood have the same maximizers:
>
> $$\arg \max_\theta\mathcal{L}(\theta) = \arg \max_\theta\ell(\theta)$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 3](#exr-mle-use-log).

> **NOTE:**
>
> **Exercise 4 (Log-likelihood of an independent sample)** For mutually independent data $X_1, \ldots, X_n$, use [Theorem 1](#thm-lik-iid) to write the [log-likelihood](#def-loglik) $\ell(\theta)$ as a sum over the observations. What does each term become if the $X_i$ also share a common distribution $\mathbb{p}(X = x \mid \theta)$?

> **NOTE:**
>
> *Solution 4*. $$\begin{aligned}
> \ell(\theta)
> &\stackrel{\text{def}}{=}\log{\mathcal{L}(\theta)}
> && \text{(definition of log-likelihood)}\\
> &= \log{\prod_{i=1}^n\mathbb{p}(X_i= x_i\mid \theta)}
> && \text{(likelihood of an independent sample)}\\
> &= \sum_{i=1}^n\log{\mathbb{p}(X_i= x_i\mid \theta)}
> && \text{(log of a product is a sum of logs)}
> \end{aligned}$$
>
> With a common distribution,
>
> $$\mathbb{p}(X_i= x_i\mid \theta) = \mathbb{p}(X = x_i\mid \theta),$$
>
> so each term is $\log{\mathbb{p}(X = x_i\mid \theta)}$.

> **NOTE:**
>
> **Theorem 4 (Log-likelihood of an independent sample)** For mutually independent data $X_1, \ldots, X_n$:
>
> $$\ell(\theta) = \sum_{i=1}^n\log{\mathbb{p}(X_i= x_i\mid \theta)} \tag{5}$$
>
> If the $X_i$ also share a common distribution $\mathbb{p}(X = x \mid \theta)$, each term is $\log{\mathbb{p}(X = x_i\mid \theta)}$.

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 4](#exr-loglik-iid).

> **NOTE:**
>
> **Exercise 5 (Derivative of the log-likelihood for** $\operatorname{iid}$ data) For $\operatorname{iid}$ data, use [Theorem 4](#thm-loglik-iid) to write the derivative $\ell'(\theta)$ of the log-likelihood as a sum over the observations.

> **NOTE:**
>
> *Solution 5*. $$\begin{aligned}
> \ell'(\theta)
> &= \frac{\partial}{\partial \theta} \ell(\theta)
> && \text{(notation for the derivative)}\\
> &= \frac{\partial}{\partial \theta} \sum_{i=1}^n\log{\mathbb{p}(X = x_i\mid \theta)}
> && \text{(log-likelihood of an $\operatorname{iid}$ sample)}\\
> &= \sum_{i=1}^n\frac{\partial}{\partial \theta} \log{\mathbb{p}(X = x_i\mid \theta)}
> && \text{(derivative of a sum is the sum of derivatives)}
> \end{aligned}$$
>
> Unlike [Equation 3](#eq-deriv-Lik), each term involves only one observation, so no product rule is needed.

> **NOTE:**
>
> **Theorem 5 (Derivative of the log-likelihood function for** $\operatorname{iid}$ data) For $\operatorname{iid}$ data:
>
> $$\ell'(\theta) = \sum_{i=1}^n\frac{\partial}{\partial \theta} \log{\mathbb{p}(X = x_i\mid \theta)} \tag{6}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 5](#exr-deriv-llik-iid).

## 1.6 The score function

> **NOTE:**
>
> **Definition 6 (Score function)** The **score function** of a statistical model $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ is the gradient (vector of first derivatives) of the model’s log-likelihood with respect to the parameters:
>
> $$\ell'\stackrel{\text{def}}{=}\frac{\partial}{\partial \theta} \ell(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}|\theta) \tag{7}$$
>
> Source: Wikipedia contributors [\[9\]](#ref-wikipedia_informant_function).

> **NOTE:**
>
> *Remark 1* (Notation for the score function). We often omit the arguments $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ and $\theta$, writing $\ell'\stackrel{\text{def}}{=}\ell'(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \stackrel{\text{def}}{=}\ell'(\theta)$. Some sources write $U$ or $S$ for the score function instead of $\ell'$; for example, Dobson and Barnett [\[1\]](#ref-dobson4e) write $U$. The [notation choices page](https://morrison-lab.github.io/macros/notation-choices.html#sec-score-notation) explains why these notes use $\ell'$.

> **NOTE:**
>
> *Remark 2* (Why the score function is called “score”). Statisticians call the [score function](#def-score) by that name because of its origin in genetics. Fisher [\[10\]](#ref-fisher1935linkage) gave each family in a study of linkage a “score”, which summarized what the family showed about the linkage parameter. He compared that scoring rule with an “ideal score”, the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [log](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) of the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of the data as the linkage parameter varies, which is the score function of these notes [\[9\]](#ref-wikipedia_informant_function). For [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [observations](exploratory-descriptive.llms.md#def-observation), the [log-likelihood](#def-loglik) is a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) with one contribution from each of them, so its derivative is also a sum. Rao [\[11\]](#ref-rao1948large), who had worked on estimating linkage parameters in Fisher’s genetics laboratory, based a test on the score function, with one score for each parameter, and called it a score test [\[12\]](#ref-bera2024score). The name then spread to the derivative itself.
>
> In other settings, “score” refers to a different quantity. These notes call a classifier’s raw output the [log-odds](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds), never a “score”, so that “score” always refers to the derivative of the log-likelihood.

> **NOTE:**
>
> **Exercise 6 (Score function of a Poisson variable)** Derive the score function for a single Poisson random variable $X$, with respect to its mean parameter ${\lambda}$.

> **NOTE:**
>
> *Solution 6*. The log-likelihood of one Poisson observation is $\ell= x {\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - {\lambda}- {\operatorname{log}\mathopen{}\left\{x!\right\}\mathclose{}}$, so:
>
> $$\begin{aligned}
> \ell'
> &\stackrel{\text{def}}{=}\frac{\partial}{\partial {\lambda}}\ell
> && \text{(definition of the score)}\\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left(x{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - {\lambda}- {\operatorname{log}\mathopen{}\left\{x!\right\}\mathclose{}}\right)\mathclose{}
> && \text{(Poisson log-likelihood)}\\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left(x{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}\right)\mathclose{} - \frac{\partial}{\partial {\lambda}}{\lambda}- \frac{\partial}{\partial {\lambda}}{\operatorname{log}\mathopen{}\left\{x!\right\}\mathclose{}}
> && \text{(linearity of differentiation)}\\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left(x{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}\right)\mathclose{} - \frac{\partial}{\partial {\lambda}}{\lambda}- 0
> && \text{(derivative of a constant)}\\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left(x{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}\right)\mathclose{} - \frac{\partial}{\partial {\lambda}}{\lambda}
> && \text{(drop the zero term)}\\
> &= x\frac{\partial}{\partial {\lambda}}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - \frac{\partial}{\partial {\lambda}}{\lambda}
> && \text{(constant multiple rule)}\\
> &= x{\lambda}^{-1} - \frac{\partial}{\partial {\lambda}}{\lambda}
> && \text{(derivative of $\log {\lambda}$)}\\
> &= x{\lambda}^{-1} - 1
> && \text{(derivative of ${\lambda}$ with respect to itself)}\\
> &= \frac{x}{{\lambda}} - 1
> && \text{(write the negative power as a fraction)}\\
> &= \frac{x}{{\lambda}} - \frac{{\lambda}}{{\lambda}}
> && \text{(write both terms over the common denominator)}\\
> &= \frac{x - {\lambda}}{{\lambda}}
> && \text{(combine the fractions)}\\
> &= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\lambda}}
> && \text{(${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}} = {\lambda}$)}\\
> &= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}}
> && \text{(${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = {\lambda}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 6 (Score function of a Poisson variable)** Let $X \sim \operatorname{Pois}({\lambda})$, with mean ${\lambda}$ and observed count $x$. The [score](#def-score) $\ell'$ of the single observation $x$ is the derivative of its log-likelihood $\ell$ with respect to ${\lambda}$. It equals the deviation of $x$ from the mean ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$, divided by the variance ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}$:
>
> $$\ell'= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}} = \frac{x - {\lambda}}{{\lambda}}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 6](#exr-pois-score-fn), worked in [Solution 6](#sol-pois-score-fn).

> **NOTE:**
>
> **Exercise 7 (Score function of a Gaussian variable)** Derive the score function for a single Gaussian random variable $X$, with respect to the mean parameter $\mu$, treating the variance $\sigma^2$ as known.

> **NOTE:**
>
> *Solution 7*. $$\begin{aligned}
> \ell'
> &\stackrel{\text{def}}{=}\frac{\partial}{\partial \mu}\ell
> && \text{(definition of the score)}\\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(\frac{-1}{2}\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} + \frac{(x - \mu)^2}{\sigma^2}\right)\mathclose{}\right)\mathclose{}
> && \text{(Gaussian log-likelihood)}\\
> &= \frac{-1}{2}\frac{\partial}{\partial \mu}\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} + \frac{(x - \mu)^2}{\sigma^2}\right)\mathclose{}
> && \text{(constant multiple rule)}\\
> &= \frac{-1}{2}\mathopen{}\left(\frac{\partial}{\partial \mu}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} + \frac{\partial}{\partial \mu}\frac{(x - \mu)^2}{\sigma^2}\right)\mathclose{}
> && \text{(linearity of differentiation)}\\
> &= \frac{-1}{2}\mathopen{}\left(0 + \frac{\partial}{\partial \mu}\frac{(x - \mu)^2}{\sigma^2}\right)\mathclose{}
> && \text{(derivative of a constant)}\\
> &= \frac{-1}{2}\mathopen{}\left(0 + \frac{1}{\sigma^2}\frac{\partial}{\partial \mu}(x - \mu)^2\right)\mathclose{}
> && \text{(constant multiple rule)}\\
> &= \frac{-1}{2}\mathopen{}\left(0 + \frac{1}{\sigma^2} \cdot 2(x - \mu) \frac{\partial}{\partial \mu}(x - \mu)\right)\mathclose{}
> && \text{(chain rule, outer function $u^2$)}
> \end{aligned}$$
>
> The inner derivative is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mu}(x - \mu)
> &= \frac{\partial}{\partial \mu} x - \frac{\partial}{\partial \mu} \mu
> && \text{(linearity of differentiation)}\\
> &= 0 - \frac{\partial}{\partial \mu} \mu
> && \text{($x$ does not depend on $\mu$)}\\
> &= 0 - 1
> && \text{(derivative of $\mu$ with respect to itself)}\\
> &= -1
> && \text{(subtract)}
> \end{aligned}$$
>
> Substituting the inner derivative back in:
>
> $$\begin{aligned}
> \ell'
> &= \frac{-1}{2}\mathopen{}\left(0 + \frac{1}{\sigma^2} \cdot 2(x - \mu) \cdot (-1)\right)\mathclose{}
> && \text{(inner derivative is $-1$)}\\
> &= \frac{-1}{2}\mathopen{}\left(0 + \frac{-2(x - \mu)}{\sigma^2}\right)\mathclose{}
> && \text{(multiply)}\\
> &= \frac{-1}{2} \cdot \frac{-2(x - \mu)}{\sigma^2}
> && \text{(drop the zero term)}\\
> &= \frac{x - \mu}{\sigma^2}
> && \text{(multiply)}\\
> &= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{\sigma^2}
> && \text{(${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}} = \mu$)}\\
> &= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}}
> && \text{(${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = \sigma^2$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 7 (Score function of a Gaussian variable)** Let $X \sim {\operatorname{N}\mathopen{}\left(\mu, \sigma^2\right)\mathclose{}}$, with mean $\mu$, known variance $\sigma^2$, and observed value $x$. The [score](#def-score) $\ell'$ of the single observation $x$ is the derivative of its log-likelihood $\ell$ with respect to $\mu$. It equals the deviation of $x$ from the mean ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$, divided by the variance ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}$:
>
> $$\ell'= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}} = \frac{x - \mu}{\sigma^2}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 7](#exr-gauss-score-fn), worked in [Solution 7](#sol-gauss-score-fn).

> **NOTE:**
>
> **Exercise 8 (Score function of an exponential variable)** Derive the score function for a single exponential random variable $X$, with respect to the mean parameter $\mu$.

> **NOTE:**
>
> *Solution 8*. The exponential density with mean $\mu$ is
>
> $$\mathbb{p}(X = x) = \mu^{-1} e^{-x/\mu}$$
>
> for $x > 0$, so $\ell= -{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - \frac{x}{\mu}$, and:
>
> $$\begin{aligned}
> \ell'
> &\stackrel{\text{def}}{=}\frac{\partial}{\partial \mu}\ell
> && \text{(definition of the score)}\\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - \frac{x}{\mu}\right)\mathclose{}
> && \text{(exponential log-likelihood)}\\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - x \mu^{-1}\right)\mathclose{}
> && \text{(write $\frac{x}{\mu}$ as $x \mu^{-1}$)}\\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}}\right)\mathclose{} - \frac{\partial}{\partial \mu}\mathopen{}\left(x \mu^{-1}\right)\mathclose{}
> && \text{(linearity of differentiation)}\\
> &= -\frac{\partial}{\partial \mu}{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - x \frac{\partial}{\partial \mu} \mu^{-1}
> && \text{(constant multiple rule)}\\
> &= -\mu^{-1} - x \frac{\partial}{\partial \mu} \mu^{-1}
> && \text{(derivative of $\log \mu$)}\\
> &= -\mu^{-1} - x \mathopen{}\left(-\mu^{-2}\right)\mathclose{}
> && \text{(power rule)}\\
> &= -\mu^{-1} + x \mu^{-2}
> && \text{(multiply)}\\
> &= -\frac{1}{\mu} + \frac{x}{\mu^2}
> && \text{(write the negative powers as fractions)}\\
> &= -\frac{\mu}{\mu^2} + \frac{x}{\mu^2}
> && \text{(write both terms over the common denominator)}\\
> &= \frac{-\mu+ x}{\mu^2}
> && \text{(combine the fractions)}\\
> &= \frac{x - \mu}{\mu^2}
> && \text{(reorder the numerator)}\\
> &= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{\mu^2}
> && \text{(${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}} = \mu$)}\\
> &= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}}
> && \text{(${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = \mu^2$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 8 (Score function of an exponential variable)** Let $X$ be an exponential random variable with mean $\mu$ and observed value $x > 0$. The [score](#def-score) $\ell'$ of the single observation $x$ is the derivative of its log-likelihood $\ell$ with respect to $\mu$. It equals the deviation of $x$ from the mean ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$, divided by the variance ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}$:
>
> $$\ell'= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}} = \frac{x - \mu}{\mu^2}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 8](#exr-exp-score-fn), worked in [Solution 8](#sol-exp-score-fn).

> **NOTE:**
>
> **Definition 7 (Score equation)** The **score equation** is the equation that sets the [score function](#def-score) to zero:
>
> $$\ell'(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}) = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$$

> **NOTE:**
>
> **Example 4 (Score equation for cyclone counts)** Northeastern Australia had these [counts](data.llms.md#def-count) of tropical cyclones in 13 seasons, from 1956/57 to 1968/69 [\[1, Sec. 1.6.5\]](#ref-dobson4e):
>
> Show code
>
> ``` downlit
> cyclone_counts <- c(6, 5, 4, 6, 6, 3, 12, 7, 4, 2, 6, 7, 4)
> season_count <- length(cyclone_counts)
> total_cyclones <- sum(cyclone_counts)
> tibble::tibble(
>   seasons = season_count,
>   cyclones = total_cyclones
> )
> ```
>
> Model the counts as [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) $\operatorname{Pois}({\lambda})$ variables. [Theorem 6](#thm-pois-score) shows that each [observation](exploratory-descriptive.llms.md#def-observation) adds $(x_i- {\lambda})/{\lambda}$ to the [score](#def-score). The [score equation](#def-score-equation) has one [solution](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution):
>
> $$\begin{aligned}
> \sum_{i=1}^n\frac{x_i- \hat{{\lambda}}}{\hat{{\lambda}}} &= 0\\
> \sum_{i=1}^n\mathopen{}\left(x_i- \hat{{\lambda}}\right)\mathclose{} &= 0
> && \text{(multiply both sides by $\hat{{\lambda}}$)}\\
> \sum_{i=1}^nx_i- n\hat{{\lambda}}&= 0
> && \text{(split the sum)}\\
> \sum_{i=1}^nx_i&= n\hat{{\lambda}}
> && \text{(add $n\hat{{\lambda}}$ to both sides)}\\
> \frac{\sum_{i=1}^nx_i}{n} &= \hat{{\lambda}}
> && \text{(divide both sides by $n$)}
> \end{aligned}
> \tag{8}$$
>
> So $\hat{{\lambda}}= 72/13 \approx 5.54$ cyclones per season. In [Figure 1](#fig-score-equation-cyclones), the score crosses zero at the [rate](https://morrison-lab.github.io/mds/algebra-sums.html#def-rate) where the [log-likelihood](#def-loglik) peaks.
>
> > **NOTE:**
> >
> > Show the plotting code
> >
> > ``` downlit
> > panel_names <- c("Log-likelihood", "Score")
> > log_factorials <- lfactorial(cyclone_counts)
> > log_factorial_total <- sum(log_factorials)
> > rate_grid <- seq(
> >   3,
> >   9,
> >   length.out = 200
> > )
> >
> > score_curves <- tidyr::expand_grid(
> >   panel = panel_names,
> >   rate = rate_grid
> > ) |>
> >   dplyr::mutate(
> >     curve_height = dplyr::if_else(
> >       panel == "Score",
> >       total_cyclones / rate - season_count,
> >       total_cyclones * log(rate) - season_count * rate - log_factorial_total
> >     )
> >   ) |>
> >   labelled::set_variable_labels(
> >     rate = "Cyclones per season",
> >     curve_height = "Value at each rate"
> >   )
> > zero_line <- tibble::tibble(
> >   panel = "Score",
> >   zero = 0
> > )
> >
> > score_curves |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = rate,
> >     y = curve_height
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_hline(
> >     data = zero_line,
> >     mapping = ggplot2::aes(yintercept = zero)
> >   ) +
> >   ggplot2::geom_vline(
> >     xintercept = total_cyclones / season_count,
> >     linetype = "dashed"
> >   ) +
> >   ggplot2::facet_grid(
> >     panel ~ .,
> >     scales = "free_y"
> >   )
> > ```
> >
> > [![Two stacked panels over rates from 3 to 9 cyclones per season. In the top panel the log-likelihood rises to a peak and falls again. In the bottom panel the score falls from positive to negative. It crosses the horizontal line at zero directly below the peak, where a dashed vertical line through both panels marks a rate near 5.5.](intro-MLEs_files/figure-html/score-equation-cyclones-plot-1.png)](intro-MLEs_files/figure-html/score-equation-cyclones-plot-1.png "Figure 1: The log-likelihood of the Poisson rate for the cyclone counts, and the score, which is its derivative. The dashed line marks the solution of the score equation.")
> >
> > Figure 1: The [log-likelihood](#def-loglik) of the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) [rate](https://morrison-lab.github.io/mds/algebra-sums.html#def-rate) for the cyclone [counts](data.llms.md#def-count), and the [score](#def-score), which is its [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative). The dashed line marks the [solution of](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-equation-solution) the [score equation](#def-score-equation).

> **NOTE:**
>
> *Remark 3* (The score equation as an estimating equation). When the [observations](exploratory-descriptive.llms.md#def-observation) are [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid), the [score equation](#def-score-equation) is one example of an [estimating equation](constructing-estimators.llms.md#def-estimating-equation). An estimating equation need not come from a [likelihood](#def-lik): [Remark: Other strategies as estimating equations](constructing-estimators.llms.md#rem-estimating-equation-cases) names other strategies that lead to one.

## 1.7 Information matrices

> **NOTE:**
>
> **Definition 8 (Hessian)** The **Hessian matrix** of the log-likelihood function (the [Hessian](https://morrison-lab.github.io/vcods/vector-calculus-hessian.html#def-hessian) of the log-likelihood as a function of the parameters) is the matrix of its second derivatives with respect to the parameters:
>
> $$\ell''\stackrel{\text{def}}{=}\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}^{\top}} \ell(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}| \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> \tag{9}$$
>
> Source: Wikipedia contributors [\[13\]](#ref-wikipedia_hessian_matrix).

The Hessian is named after the mathematician [Otto Hesse](https://en.wikipedia.org/wiki/Otto_Hesse).

> **NOTE:**
>
> **Exercise 9 (Entries of the Hessian)** If $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ is a $p \times 1$ vector, find the dimensions of the [Hessian](#def-hessian) $\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}^{\top}}\ell$ and an expression for its $ij$th entry.

> **NOTE:**
>
> *Solution 9*. $\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}^{\top}}\ell$ is the $1 \times p$ row vector whose $j$th entry is $\frac{\partial}{\partial \theta_j}\ell$. Differentiating each entry with respect to the $p \times 1$ vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ gives a $p \times 1$ column of derivatives per entry, so $\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}^{\top}}\ell$ is $p \times p$, with $ij$th entry $\frac{\partial}{\partial \theta_i}\frac{\partial}{\partial \theta_j}\ell$.

> **NOTE:**
>
> **Theorem 9 (Elements of the Hessian matrix)** If $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ is a $p \times 1$ vector, then the Hessian is a $p \times p$ matrix, whose $ij$th entry is:
>
> $$\ell_{ij}''=
> \frac{\partial}{\partial \theta_i}\frac{\partial}{\partial \theta_j} \ell(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}| \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> \tag{10}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 9](#exr-hessian-elements).

> **NOTE:**
>
> **Exercise 10 (Hessian from the score)** Express the [Hessian](#def-hessian) $\ell''$ as a derivative of the [score function](#def-score) $\ell'$.

> **NOTE:**
>
> *Solution 10*. By [Definition 6](#def-score), $\ell'= \frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\ell$, so ${\mathopen{}\left(\ell'\right)\mathclose{}}^{\top} = \frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}^{\top}}\ell$. Then:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}{\mathopen{}\left(\ell'\right)\mathclose{}}^{\top}
> &= \frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}^{\top}}\ell
> && \text{(transpose of the score)}\\
> &= \ell''
> && \text{(definition of the Hessian)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 10 (Hessian is the derivative of the transposed score)** $$\ell''(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}) = \frac{\partial}{\partial \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}} {\mathopen{}\left(\ell'(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{\top}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 10](#exr-hessian-score).

> **NOTE:**
>
> **Definition 9 (Expected information matrix (Fisher information matrix, information matrix))** The **expected information matrix**, also called the **Fisher information matrix** or just the **information matrix**, is written $\mathcal{I}$, and is the expected value of the negative [Hessian](#def-hessian) of the log-likelihood, with the data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ treated as random:
>
> $$\mathcal{I}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}) \stackrel{\text{def}}{=}{\mathbb{E}\mathopen{}\left[-\ell''(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right]\mathclose{}} \tag{11}$$
>
> Source: Wikipedia contributors [\[14\]](#ref-wikipedia_fisher_information).

> **NOTE:**
>
> **Definition 10 (Observed information matrix)** The **observed information matrix**, written $I$, is the negative of the [Hessian](#def-hessian) of the log-likelihood, evaluated at the observed data:
>
> $$I\stackrel{\text{def}}{=}-\ell''(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}|\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}) \tag{12}$$

> **NOTE:**
>
> *Remark 4* (The expected information is a function of the parameter alone). The expected information is a function of the parameter alone, so it is the quantity that the [observed information](#def-oinf) estimates from one data set.

> **NOTE:**
>
> *Remark 5* (The observed information is the sample counterpart of the expected information). The observed information matrix is the sample counterpart of the [expected information](#def-einf), which averages the same quantity over possible data sets.

> **NOTE:**
>
> **Example 5 (Information for Poisson data)** For $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$, one observation’s score is $x/{\lambda}- 1$ ([Theorem 6](#thm-pois-score)), whose derivative with respect to ${\lambda}$ is $-x/{\lambda}^2$. Summing over the observations ([Theorem 5](#thm-deriv-llik-iid)), the Hessian is $\ell''= -\sum_{i=1}^nx_i/ {\lambda}^2$, so:
>
> $$\begin{aligned}
> I({\lambda})
> &= -\ell''
> && \text{(observed information: negative Hessian)}\\
> &= -\mathopen{}\left(-\frac{\sum_{i=1}^nx_i}{{\lambda}^2}\right)\mathclose{}
> && \text{(substitute the Hessian)}\\
> &= \frac{\sum_{i=1}^nx_i}{{\lambda}^2}
> && \text{(two negatives make a positive)}\\
> \mathcal{I}({\lambda})
> &= {\mathbb{E}\mathopen{}\left[\frac{\sum_{i=1}^nX_i}{{\lambda}^2}\right]\mathclose{}}
> && \text{(expected information)}\\
> &= \frac{{\mathbb{E}\mathopen{}\left[\sum_{i=1}^nX_i\right]\mathclose{}}}{{\lambda}^2}
> && \text{(factor the constant $\tfrac{1}{{\lambda}^2}$ out of the expectation)}\\
> &= \frac{\sum_{i=1}^n{\mathbb{E}\mathopen{}\left[X_i\right]\mathclose{}}}{{\lambda}^2}
> && \text{(linearity of expectation)}\\
> &= \frac{\sum_{i=1}^n{\lambda}}{{\lambda}^2}
> && \text{(${\mathbb{E}\mathopen{}\left[X_i\right]\mathclose{}} = {\lambda}$)}\\
> &= \frac{n{\lambda}}{{\lambda}^2}
> && \text{(sum of $n$ copies of ${\lambda}$)}\\
> &= \frac{n}{{\lambda}}
> && \text{(cancel one factor of ${\lambda}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 11 (Derivative of a density through its logarithm)** Let $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ be a density that is positive and differentiable in a scalar parameter $\theta$. Express $\frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ in terms of $\frac{\partial}{\partial \theta}\log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$.

> **NOTE:**
>
> *Solution 11*. By the chain rule, with outer function $\log u$ and inner function $u = \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$:
>
> $$\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)
> = \left.{\mathopen{}\left(\frac{d}{du} \log u\right)\mathclose{}}\right|_{u = \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)} \frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta).$$
>
> The inner derivative $\frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ is the quantity we want, so only the outer derivative needs working out:
>
> $$\begin{aligned}
> \frac{d}{du} \log u
> &= \frac{1}{u}
> && \text{(derivative of the natural logarithm)}
> \end{aligned}$$
>
> Plugging the outer derivative back in:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)
> &= \frac{1}{\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)} \frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)
> && \text{(outer derivative is $1/u$)}\\
> \frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)
> &= \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)
> && \text{(multiply both sides by $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) > 0$)}
> \end{aligned}$$

> **NOTE:**
>
> **Lemma 1 (Derivative of a density through its logarithm)** Let $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ be a density that is positive and differentiable in a scalar parameter $\theta$. Then its derivative with respect to $\theta$ is the derivative of its logarithm times the density:
>
> $$\frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) = \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 11](#exr-deriv-log-density), worked in [Solution 11](#sol-deriv-log-density).

> **NOTE:**
>
> **Exercise 12 (Mean of the score)** Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ be continuous with density $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ for a scalar parameter $\theta$. Suppose that $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ has a [range](https://morrison-lab.github.io/pds/random-variables.html#def-range) $\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})$ that does not depend on $\theta$, and the order of differentiation with respect to $\theta$ and integration over the data can be exchanged. Find the mean of the [score](#def-score).

> **NOTE:**
>
> *Solution 12*. The step that rewrites the derivative of $\log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ uses [Lemma 1](#lem-deriv-log-density):
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\ell'\right]\mathclose{}}
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \ell'\, \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(definition of expectation)}\\
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(definition of the score)}\\
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \frac{\frac{\partial}{\partial \theta} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)}{\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(chain rule for $\log$)}\\
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \frac{\partial}{\partial \theta} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(cancel $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$)}\\
> &= \frac{\partial}{\partial \theta} \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(exchange derivative and integral)}\\
> &= \frac{\partial}{\partial \theta} 1
> && \text{(a density integrates to 1)}\\
> &= 0
> && \text{(derivative of a constant)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 11 (Mean of the score)** Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ be a continuous random vector with density $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ for a scalar parameter $\theta$. Suppose the set of possible data values does not depend on $\theta$, and the order of differentiation with respect to $\theta$ and integration over the data can be exchanged. Then the [score](#def-score) $\ell'$, the derivative of the log-likelihood with respect to $\theta$, has expectation zero:
>
> $${\mathbb{E}\mathopen{}\left[\ell'\right]\mathclose{}} = 0$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 12](#exr-score-mean-zero), worked in [Solution 12](#sol-score-mean-zero). It builds on [Lemma 1](#lem-deriv-log-density).

> **NOTE:**
>
> **Exercise 13 (Second moment of the score)** Under the assumptions of [Exercise 12](#exr-score-mean-zero), show that ${\mathbb{E}\mathopen{}\left[\ell'^2\right]\mathclose{}} = \mathcal{I}(\theta)$, the [expected information](#def-einf).

> **NOTE:**
>
> *Solution 13*.
>
> By [Theorem 11](#thm-score-mean-zero), $0 = \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ for every $\theta$. Differentiate this identity with respect to $\theta$; the step that substitutes for $\frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ uses [Lemma 1](#lem-deriv-log-density):
>
> $$\begin{aligned}
> \frac{\partial}{\partial \theta} 0
> &= \frac{\partial}{\partial \theta} \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(differentiate both sides)}\\
> 0
> &= \frac{\partial}{\partial \theta} \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(derivative of a constant)}\\
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \frac{\partial}{\partial \theta}\mathopen{}\left[\mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right]\mathclose{} d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(exchange derivative and integral)}\\
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial^2}{\partial \theta^2} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> + \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \frac{\partial}{\partial \theta}\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(product rule)}\\
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial^2}{\partial \theta^2} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> + \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathopen{}\left(\frac{\partial}{\partial \theta}\log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{($\frac{\partial}{\partial \theta}\mathbb{p}= \mathopen{}\left(\frac{\partial}{\partial \theta}\log \mathbb{p}\right)\mathclose{} \mathbb{p}$)}\\
> &= \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial^2}{\partial \theta^2} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{} \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> + \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{}^2 \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(product of two equal factors is a square)}\\
> &= {\mathbb{E}\mathopen{}\left[\frac{\partial^2}{\partial \theta^2} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid \theta)\right]\mathclose{}}
> + \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{}^2 \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(definition of expectation)}\\
> &= {\mathbb{E}\mathopen{}\left[\ell''\right]\mathclose{}} + \int_{\mathcal{R}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}})} \mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)\right)\mathclose{}^2 \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta) \, d\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}
> && \text{(definition of the Hessian)}\\
> &= {\mathbb{E}\mathopen{}\left[\ell''\right]\mathclose{}} + {\mathbb{E}\mathopen{}\left[\mathopen{}\left(\frac{\partial}{\partial \theta} \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid \theta)\right)\mathclose{}^2\right]\mathclose{}}
> && \text{(definition of expectation)}\\
> &= {\mathbb{E}\mathopen{}\left[\ell''\right]\mathclose{}} + {\mathbb{E}\mathopen{}\left[\ell'^2\right]\mathclose{}}
> && \text{(definition of the score)}
> \end{aligned}$$
>
> Rearranging:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\ell'^2\right]\mathclose{}}
> &= -{\mathbb{E}\mathopen{}\left[\ell''\right]\mathclose{}}
> && \text{(subtract ${\mathbb{E}\mathopen{}\left[\ell''\right]\mathclose{}}$ from both sides)}\\
> &= {\mathbb{E}\mathopen{}\left[-\ell''\right]\mathclose{}}
> && \text{(move the constant factor $-1$ into the expectation)}\\
> &= {\mathbb{E}\mathopen{}\left[I\right]\mathclose{}}
> && \text{(observed information is the negative Hessian)}\\
> &= \mathcal{I}(\theta)
> && \text{(definition of expected information)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 12 (Second moment of the score)** Under the assumptions of [Theorem 11](#thm-score-mean-zero), the second moment ${\mathbb{E}\mathopen{}\left[\ell'^2\right]\mathclose{}}$ of the [score](#def-score) $\ell'$ is the [expected information](#def-einf) $\mathcal{I}(\theta)$, the expected negative second derivative of the log-likelihood:
>
> $${\mathbb{E}\mathopen{}\left[\ell'^2\right]\mathclose{}} = \mathcal{I}(\theta)$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 13](#exr-score-second-moment), worked in [Solution 13](#sol-score-second-moment). It builds on [Theorem 11](#thm-score-mean-zero) and [Lemma 1](#lem-deriv-log-density).

> **NOTE:**
>
> **Theorem 13 (The score vector has expectation zero)** Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ be a parameter [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector). Suppose the [set](https://morrison-lab.github.io/mcs/chapters/sets.html#def-set) of possible values of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ does not depend on $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, and the order of differentiation with respect to $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ and [integration](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) over $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ can be exchanged. Then the [expectation of](https://morrison-lab.github.io/pds/expectation.html#def-expectation) the [score](#def-score) $\ell'(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ is the [zero vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-zero-vector):
>
> $${\mathbb{E}\mathopen{}\left[\ell'(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right]\mathclose{}} = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}} \tag{13}$$

> **NOTE:**
>
> *Proof*. Entry $j$ of the score is the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [log-likelihood](#def-loglik) with respect to the [scalar](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-scalar) $\theta_j$, with the other entries of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$ held fixed. So by [Theorem 11](#thm-score-mean-zero), applied to $\theta_j$, each entry has [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) zero. That [theorem](https://morrison-lab.github.io/mcs/chapters/direct-proof.html#def-theorem) is stated for a [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$. A [discrete](https://morrison-lab.github.io/pds/random-variables.html#def-discrete-rv) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ replaces the [integrals](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) in its proof with [sums](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation).

> **NOTE:**
>
> **Theorem 14 (The covariance matrix of the score is the expected information)** Under the assumptions of [Theorem 13](#thm-score-vector-mean-zero), the [covariance matrix](https://morrison-lab.github.io/pds/covariance-matrix.html#def-cov-vec-x) of the [score](#def-score) is the [expected information](#def-einf):
>
> $${\operatorname{Cov}\mathopen{}\left(\ell'(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}} = \mathcal{I}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> \tag{14}$$

> **NOTE:**
>
> *Proof*. Let $\ell'$ [denote](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-denotes) $\ell'(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$. The first step uses [the outer-product form of a covariance matrix](https://morrison-lab.github.io/pds/covariance-matrix.html#thm-vcov-outer-product), the second uses [Theorem 13](#thm-score-vector-mean-zero), and the third uses [Theorem 12](#thm-score-second-moment):
>
> $$\begin{aligned}
> {\operatorname{Cov}\mathopen{}\left(\ell'\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[\mathopen{}\left(\ell'- {\mathbb{E}\mathopen{}\left[\ell'\right]\mathclose{}}\right)\mathclose{} {\mathopen{}\left(\ell'- {\mathbb{E}\mathopen{}\left[\ell'\right]\mathclose{}}\right)\mathclose{}}^{\top}\right]\mathclose{}}
> && \text{(outer-product form)}\\
> &= {\mathbb{E}\mathopen{}\left[\ell' {\ell'}^{\top}\right]\mathclose{}}
> && \text{(${\mathbb{E}\mathopen{}\left[\ell'\right]\mathclose{}} = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$)}\\
> &= \mathcal{I}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})
> && \text{(second moment, for each entry)}
> \end{aligned}
> \tag{15}$$
>
> [Theorem 12](#thm-score-second-moment) is stated for a [scalar](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-scalar) $\theta$ and a [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$. Entry $(j, k)$ of the [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix) takes the same steps, with one [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) in $\theta_j$ and one in $\theta_k$:
>
> $${\mathbb{E}\mathopen{}\left[\ell'_j \ell'_k\right]\mathclose{}} = -{\mathbb{E}\mathopen{}\left[\frac{\partial}{\partial \theta_j} \frac{\partial}{\partial \theta_k} \ell(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right]\mathclose{}}
> \tag{16}$$
>
> A [discrete](https://morrison-lab.github.io/pds/random-variables.html#def-discrete-rv) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ replaces the [integrals](https://morrison-lab.github.io/mds/measures-integrals.html#def-integral) with [sums](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation).

> **NOTE:**
>
> **Example 6 (Checking the information equality for Poisson data)** For $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$, the score is $\ell'= \sum_{i=1}^nX_i/{\lambda}- n$ ([Example 5](#exm-information-poisson)). Then:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\ell'\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[\frac{\sum_{i=1}^nX_i}{{\lambda}} - n\right]\mathclose{}}
> && \text{(Poisson score)}\\
> &= {\mathbb{E}\mathopen{}\left[\frac{\sum_{i=1}^nX_i}{{\lambda}}\right]\mathclose{}} - {\mathbb{E}\mathopen{}\left[n\right]\mathclose{}}
> && \text{(linearity of expectation)}\\
> &= {\mathbb{E}\mathopen{}\left[\frac{\sum_{i=1}^nX_i}{{\lambda}}\right]\mathclose{}} - n
> && \text{(the expectation of a constant is that constant)}\\
> &= \frac{{\mathbb{E}\mathopen{}\left[\sum_{i=1}^nX_i\right]\mathclose{}}}{{\lambda}} - n
> && \text{(factor the constant $\tfrac{1}{{\lambda}}$ out of the expectation)}\\
> &= \frac{\sum_{i=1}^n{\mathbb{E}\mathopen{}\left[X_i\right]\mathclose{}}}{{\lambda}} - n
> && \text{(linearity of expectation)}\\
> &= \frac{\sum_{i=1}^n{\lambda}}{{\lambda}} - n
> && \text{(${\mathbb{E}\mathopen{}\left[X_i\right]\mathclose{}} = {\lambda}$)}\\
> &= \frac{n{\lambda}}{{\lambda}} - n
> && \text{(sum of $n$ copies of ${\lambda}$)}\\
> &= n - n
> && \text{(cancel ${\lambda}$)}\\
> &= 0
> && \text{(subtract)}\\
> {\operatorname{Var}\mathopen{}\left(\ell'\right)\mathclose{}}
> &= {\operatorname{Var}\mathopen{}\left(\frac{\sum_{i=1}^nX_i}{{\lambda}} - n\right)\mathclose{}}
> && \text{(Poisson score)}\\
> &= {\operatorname{Var}\mathopen{}\left(\frac{\sum_{i=1}^nX_i}{{\lambda}}\right)\mathclose{}}
> && \text{(subtracting a constant does not change a variance)}\\
> &= \frac{{\operatorname{Var}\mathopen{}\left(\sum_{i=1}^nX_i\right)\mathclose{}}}{{\lambda}^2}
> && \text{(${\operatorname{Var}\mathopen{}\left(aY\right)\mathclose{}} = a^2 {\operatorname{Var}\mathopen{}\left(Y\right)\mathclose{}}$)}\\
> &= \frac{\sum_{i=1}^n{\operatorname{Var}\mathopen{}\left(X_i\right)\mathclose{}}}{{\lambda}^2}
> && \text{(variance of a sum of independent variables)}\\
> &= \frac{\sum_{i=1}^n{\lambda}}{{\lambda}^2}
> && \text{(${\operatorname{Var}\mathopen{}\left(X_i\right)\mathclose{}} = {\lambda}$)}\\
> &= \frac{n{\lambda}}{{\lambda}^2}
> && \text{(sum of $n$ copies of ${\lambda}$)}\\
> &= \frac{n}{{\lambda}}
> && \text{(cancel one factor of ${\lambda}$)}
> \end{aligned}$$
>
> which matches $\mathcal{I}({\lambda}) = n/{\lambda}$ from [Example 5](#exm-information-poisson).

> **NOTE:**
>
> **Example 7 (When the support depends on the parameter)** Let $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \text{Uniform}(0, \theta)$. The likelihood is $\mathcal{L}(\theta) = \theta^{-n}$ for $\theta\ge \max_i x_i$ (and 0 otherwise), so on that range $\ell(\theta) = -n \log \theta$ and $\ell'(\theta) = -n/\theta$. The score is a nonzero constant, so ${\mathbb{E}\mathopen{}\left[\ell'\right]\mathclose{}} = -n/\theta\ne 0$: [Equation 13](#eq-score-mean-zero) fails, because the set of possible data values, $(0, \theta)$, depends on $\theta$.

> **NOTE:**
>
> *Remark 6* (The score is the negative derivative of the surprisal). For a [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ with [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$, the [surprisal](https://morrison-lab.github.io/pds/entropy.html#def-surprisal-continuous) of the data value $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ under parameter value $\theta$ is $-\log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$, which is minus the [log-likelihood](#def-loglik) $-\ell(\theta)$. So the [score](#def-score) is minus the derivative of the surprisal with respect to $\theta$. [The second moment of the score is the expected information](#thm-score-second-moment). So the [expected information](#def-einf) is the [expected](https://morrison-lab.github.io/pds/expectation.html#def-expectation) [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) derivative of the surprisal, with the expectation taken over the data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ when the parameter is $\theta$: $\mathcal{I}(\theta) = {\mathbb{E}\mathopen{}\left[\ell'^2\right]\mathclose{}}$.

> **NOTE:**
>
> **Definition 11 (Kullback–Leibler divergence between two parameter values)** Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}$ be a [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv) random vector with [density](https://morrison-lab.github.io/pds/random-variables.html#def-pdf) $\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\mid \theta)$ for a scalar parameter $\theta$, and let $\theta_0$ be the true parameter value. The [Kullback–Leibler divergence](https://morrison-lab.github.io/pds/expectation.html#def-kl-divergence) of the model with parameter $\theta$ from the model with parameter $\theta_0$ is the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation), under $\theta_0$, of the logarithm of the ratio of the two densities. As a [function](https://morrison-lab.github.io/mcs/functions.html#def-function) of $\theta$, it is written
>
> $${{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}}
> \stackrel{\text{def}}{=}\mathbb{E}_{\theta_0}\mathopen{}\left[\log \frac{\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid \theta_0)}{\mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid \theta)}\right]\mathclose{}.$$

> **NOTE:**
>
> **Example 8 (Divergence between two Poisson rates)** For one [observation](exploratory-descriptive.llms.md#def-observation) $X\sim \operatorname{Pois}({\lambda}_0)$, $\log \mathbb{p}(x \mid {\lambda}) = x \log {\lambda}- {\lambda}- \log x!$, so
>
> $$\begin{aligned}
> {{D_{\mathrm{KL}}}\mathopen{}\left({\lambda}_0 \,\Vert\, {\lambda}\right)\mathclose{}}
> &= \mathbb{E}_{{\lambda}_0}\mathopen{}\left[X\log \frac{{\lambda}_0}{{\lambda}} - {\lambda}_0 + {\lambda}\right]\mathclose{}\\
> &= {\lambda}_0 \log \frac{{\lambda}_0}{{\lambda}} - {\lambda}_0 + {\lambda}.
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 14 (Derivative of the divergence)** Under the assumptions of [Theorem 11](#thm-score-mean-zero), show that the derivative of the divergence of [Definition 11](#def-model-kl-divergence) is
>
> $$\frac{\partial}{\partial \theta} {{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}} = -\mathbb{E}_{\theta_0}\mathopen{}\left[\ell'(\theta)\right]\mathclose{},$$
>
> where $\ell'(\theta)$ is the [score](#def-score) evaluated at $\theta$, and the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is taken with the data generated under $\theta_0$.

> **NOTE:**
>
> *Solution 14*. Write $\ell(\theta) = \log \mathbb{p}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}\mid \theta)$.
>
> $$\begin{aligned}
> {{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}}
> &= \mathbb{E}_{\theta_0}\mathopen{}\left[\ell(\theta_0) - \ell(\theta)\right]\mathclose{}
> && \text{(log of a ratio is a difference of logs)}\\
> &= \mathbb{E}_{\theta_0}\mathopen{}\left[\ell(\theta_0)\right]\mathclose{} - \mathbb{E}_{\theta_0}\mathopen{}\left[\ell(\theta)\right]\mathclose{}
> && \text{(linearity of expectation)}\\
> \frac{\partial}{\partial \theta} {{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}}
> &= -\frac{\partial}{\partial \theta} \mathbb{E}_{\theta_0}\mathopen{}\left[\ell(\theta)\right]\mathclose{}
> && \text{(the first term does not depend on $\theta$)}\\
> &= -\mathbb{E}_{\theta_0}\mathopen{}\left[\frac{\partial}{\partial \theta} \ell(\theta)\right]\mathclose{}
> && \text{(exchange derivative and expectation)}\\
> &= -\mathbb{E}_{\theta_0}\mathopen{}\left[\ell'(\theta)\right]\mathclose{}
> && \text{(definition of the score)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 15 (Second derivative of the divergence)** Under the assumptions of [Exercise 14](#exr-kl-slope), show that the second derivative of the divergence of [Definition 11](#def-model-kl-divergence) is
>
> $$\frac{\partial^2}{\partial \theta^2} {{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}}
> = \mathbb{E}_{\theta_0}\mathopen{}\left[-\ell''(\theta)\right]\mathclose{},$$
>
> where $\ell''(\theta)$ is the [Hessian](#def-hessian) of the [log-likelihood](#def-loglik) evaluated at $\theta$.

> **NOTE:**
>
> *Solution 15*. $$\begin{aligned}
> \frac{\partial^2}{\partial \theta^2} {{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}}
> &= \frac{\partial}{\partial \theta} \mathopen{}\left(-\mathbb{E}_{\theta_0}\mathopen{}\left[\ell'(\theta)\right]\mathclose{}\right)\mathclose{}
> && \text{(}\href{#sol-kl-slope}{\text{Solution~14}}\text{)}\\
> &= -\mathbb{E}_{\theta_0}\mathopen{}\left[\frac{\partial}{\partial \theta} \ell'(\theta)\right]\mathclose{}
> && \text{(exchange derivative and expectation)}\\
> &= -\mathbb{E}_{\theta_0}\mathopen{}\left[\ell''(\theta)\right]\mathclose{}
> && \text{(the Hessian is the derivative of the score)}\\
> &= \mathbb{E}_{\theta_0}\mathopen{}\left[-\ell''(\theta)\right]\mathclose{}
> && \text{(move the sign inside the expectation)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 15 (The expected information is the curvature of the Kullback–Leibler divergence)** Under the assumptions of [Theorem 11](#thm-score-mean-zero), the second derivative at $\theta= \theta_0$ of the divergence ${{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}}$ of [Definition 11](#def-model-kl-divergence) is the [expected information](#def-einf):
>
> $$\left.{\frac{\partial^2}{\partial \theta^2} {{D_{\mathrm{KL}}}\mathopen{}\left(\theta_0 \,\Vert\, \theta\right)\mathclose{}}}\right|_{\theta= \theta_0} = \mathcal{I}(\theta_0)$$

> **NOTE:**
>
> *Proof*. By [Solution 15](#sol-kl-curvature), the second derivative is $\mathbb{E}_{\theta_0}\mathopen{}\left[-\ell''(\theta)\right]\mathclose{}$ at every $\theta$. Setting $\theta= \theta_0$ gives the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation), under the true parameter $\theta_0$, of minus the [Hessian](#def-hessian) of the [log-likelihood](#def-loglik), which is $\mathcal{I}(\theta_0)$ by [Definition 9](#def-einf).

> **NOTE:**
>
> **Example 9 (Curvature of the divergence for Poisson data)** Differentiating the divergence of [Example 8](#exm-model-kl-poisson) twice with respect to ${\lambda}$ gives $\frac{\partial}{\partial {\lambda}} {{D_{\mathrm{KL}}}\mathopen{}\left({\lambda}_0 \,\Vert\, {\lambda}\right)\mathclose{}} = 1 - {\lambda}_0 / {\lambda}$ and $\frac{\partial^2}{\partial {\lambda}^2} {{D_{\mathrm{KL}}}\mathopen{}\left({\lambda}_0 \,\Vert\, {\lambda}\right)\mathclose{}} = {\lambda}_0 / {\lambda}^2$, so at ${\lambda}= {\lambda}_0$ the second derivative is $1/{\lambda}_0$, which is the [expected information](#def-einf) of one [observation](exploratory-descriptive.llms.md#def-observation) ([Example 5](#exm-information-poisson)). A finite-difference second derivative of the divergence, summed directly over the [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) [probabilities](https://morrison-lab.github.io/pds/probability-basics.html#def-probability), agrees:
>
> ``` downlit
> rate_true <- 3
> kl_div <- function(rate) {
>   x <- 0:200
>   log_ratio <- dpois(x, rate_true, log = TRUE) - dpois(x, rate, log = TRUE)
>   sum(dpois(x, rate_true) * log_ratio)
> }
> h <- 1e-3
> kl_values <- c(
>   kl_div(rate_true - h),
>   kl_div(rate_true),
>   kl_div(rate_true + h)
> )
> c(
>   second_difference = sum(kl_values * c(1, -2, 1)) / h^2,
>   expected_information = 1 / rate_true
> )
> #>    second_difference expected_information 
> #>             0.333333             0.333333
> ```

These notes write the [observed information](intro-MLEs.llms.md#def-oinf) as $I$ and the [expected information](intro-MLEs.llms.md#def-einf) as $\mathcal{I}$. Sources disagree on these symbols. The [Notation Across Sources page](https://morrison-lab.github.io/macros/notation-across-sources.html#sec-notation-information) of the macros site lists them side by side.

## 1.8 Asymptotic distribution of the maximum likelihood estimate

> **NOTE:**
>
> **Theorem 16 (Central limit theorem for MLEs)** For $\operatorname{iid}$ data from a correctly specified model satisfying regularity conditions (including those of [Theorem 14](#thm-information-equality), an identifiable parameter, a true parameter value in the interior of the parameter space, and a positive definite information matrix), a consistent solution $\hat\theta_{\text{ML}}$ of the [score equation](#def-score-equation) exists, and for large $n$ it has approximately a Gaussian distribution, centered at the true parameter value $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, with covariance matrix equal to the inverse of the expected information:
>
> $$\hat\theta_{\text{ML}}\ \dot{\sim} \ {\operatorname{N}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}, {\mathopen{}\left(\mathcal{I}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})\right)\mathclose{}}^{-1}\right)\mathclose{}}
> \tag{17}$$

> **NOTE:**
>
> *Proof*. The proof is beyond the scope of these notes; see [\[15, Theorem 7.5.2, p. 501\]](#ref-lehmannELST) and [\[16\]](#ref-newey1994large).

> **NOTE:**
>
> *Remark 7* (Consistent roots and global maximizers). These conditions guarantee a consistent root of the score equation; that root is the global maximizer of the likelihood under further conditions, for example when the log-likelihood is strictly concave, as for Poisson data, whose Hessian is negative for every ${\lambda}$ ([Example 5](#exm-information-poisson)).

> **NOTE:**
>
> **Example 10 (Approximate distribution of the Poisson MLE)** For $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$, setting the score $\sum_{i=1}^nX_i/{\lambda}- n$ ([Example 6](#exm-information-equality)) to zero gives $\hat{\lambda}_{\text{ML}} = \bar X$, and $\mathcal{I}({\lambda}) = n/{\lambda}$ ([Example 5](#exm-information-poisson)), so [Theorem 16](#thm-dist-mle) says that for large $n$:
>
> $$\hat{\lambda}_{\text{ML}} \ \dot{\sim} \ {\operatorname{N}\mathopen{}\left({\lambda}, \frac{{\lambda}}{n}\right)\mathclose{}}$$
>
> In this example the mean and variance are exact: ${\mathbb{E}\mathopen{}\left[\bar X\right]\mathclose{}} = {\lambda}$ and ${\operatorname{Var}\mathopen{}\left(\bar X\right)\mathclose{}} = {\lambda}/n$. The approximation is in the Gaussian shape.

> **NOTE:**
>
> *Remark 8* (Information measures how sharply the log-likelihood pins down the parameter). The [observed information](#def-oinf) is minus the curvature of the [log-likelihood](#def-loglik). When it is large, the log-likelihood falls steeply on either side of its peak. Then the [observations](exploratory-descriptive.llms.md#def-observation) make parameter values even slightly away from the peak much less likely than the peak itself. When it is small, the log-likelihood is nearly flat, and the observations barely tell nearby parameter values apart. So a larger information means that the observations say more about the parameter, which is what the name describes.
>
> [Theorem 16](#thm-dist-mle) states this relationship exactly. By that [theorem](https://morrison-lab.github.io/mcs/proof-writing.html#def-theorem), the approximate [covariance matrix](https://morrison-lab.github.io/pds/variance-covariance.html#def-cov-vec-x) of the MLE is the [inverse](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#def-matrix-inverse) of the [expected information](#def-einf). So more information means a smaller [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). In [Example 10](#exm-dist-mle-poisson), the expected information $n/{\lambda}$ is [proportional](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportional) to the number of observations $n$, and the variance ${\lambda}/n$ shrinks by the same factor as $n$ grows.
>
> The name also fits [information theory](https://en.wikipedia.org/wiki/Information_theory), whose measure of how far one [distribution](https://morrison-lab.github.io/pds/random-variables.html#def-distribution) is from another is the [Kullback–Leibler divergence](#def-model-kl-divergence). By [Theorem 15](#thm-fisher-kl-curvature), the expected information is the curvature of [that divergence](#def-model-kl-divergence) at the true parameter value. So a larger information means that the distributions at nearby parameter values are easier to tell apart.
>
> Source: Wikipedia contributors [\[14\]](#ref-wikipedia_fisher_information).

[Theorem 16](#thm-dist-mle) involves the unknown $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$, so to use it we estimate $\mathcal{I}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$, by either the expected information at the MLE, $\mathcal{I}(\hat\theta_{\text{ML}})$, or the observed information at the MLE, $I(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}; \hat\theta_{\text{ML}})$. Either way, the estimated standard error of the $k$th entry of $\hat\theta_{\text{ML}}$ is:

$${\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\theta}_k\right)\mathclose{}} = \sqrt{\mathopen{}\left[{\mathopen{}\left(\hat{\mathcal{I}}\right)\mathclose{}}^{-1}\right]\mathclose{}_{kk}}$$

where $\hat{\mathcal{I}}$ is whichever estimate of $\mathcal{I}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}})$ we chose.

> **NOTE:**
>
> *Remark 9* (Observed versus expected information). Using the observed information is often more convenient, and there are settings where it is provably better by some criteria [\[17\]](#ref-efron1978assessing).

> **NOTE:**
>
> - Hogg et al. [\[7, Sec. 6.6, pp. 285–289\]](#ref-hoggtanis2015) covers asymptotic distributions of maximum likelihood estimators.
> - Rice [\[8, Sec. 8.5.2, pp. 274–278\]](#ref-rice2007mathematical) covers large-sample theory for maximum likelihood estimators.

## 1.9 Quantifying uncertainty about MLEs

### 1.9.1 Confidence intervals for MLEs

> **NOTE:**
>
> **Definition 12 (Wald confidence interval)** The approximate $100(1-\alpha)\%$ **Wald confidence interval** for the $k$th entry $\theta_k$ of a parameter vector is
>
> $$\hat{\theta}_k \pm z_{1 - \alpha/2} \times {\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\theta}_k\right)\mathclose{}}$$
>
> where $\hat{\theta}_k$ is the $k$th entry of $\hat\theta_{\text{ML}}$, ${\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\theta}_k\right)\mathclose{}}$ is its estimated standard error, and $z_{\beta}$ is the $\beta$ quantile of the standard Gaussian distribution.

By [Theorem 16](#thm-dist-mle), $(\hat{\theta}_k - \theta_k)/{\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\theta}_k\right)\mathclose{}}$ has approximately a standard Gaussian distribution in large samples, so the Wald interval is an [approximate confidence interval](inference.llms.md#def-approximate-ci) for $\theta_k$. For a 95% interval, $z_{0.975} \approx 1.96$.

> **NOTE:**
>
> - Casella and Berger [\[3, Sec. 10.4.1, pp. 496–498\]](#ref-CaseBerg01) covers approximate maximum likelihood intervals.
> - Rice [\[8, Sec. 8.5.3, pp. 279–284\]](#ref-rice2007mathematical) covers confidence intervals from maximum likelihood estimators.

### 1.9.2 Wald tests

> **NOTE:**
>
> **Definition 13 (Wald test)** The **Wald test** of $H_0: \theta_k = \theta_{k,0}$ uses the [test statistic](inference.llms.md#def-test-statistic)
>
> $$Z \stackrel{\text{def}}{=}\frac{\hat{\theta}_k - \theta_{k,0}}{{\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\theta}_k\right)\mathclose{}}}.$$
>
> Source: Wikipedia contributors [\[18\]](#ref-wikipedia_wald_test).

> **NOTE:**
>
> **Definition 14 (Wald statistic for several constraints)** For $q$ constraints $H_0: \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_{(q)} = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_{(q),0}$ on a $q \times 1$ subvector, the **Wald statistic** is ${\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}_{(q)} - \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_{(q),0}\right)\mathclose{}}^{\top}\,{\mathopen{}\left(\hat{V}_{(q)}\right)\mathclose{}}^{-1}\,\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}_{(q)} - \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}_{(q),0}\right)\mathclose{}$, where $\hat V_{(q)}$ is the corresponding $q \times q$ block of ${\mathopen{}\left(\hat{\mathcal{I}}\right)\mathclose{}}^{-1}$.

> **NOTE:**
>
> **Example 11 (Wald interval and test for a Poisson rate)** For $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$, $\hat{\lambda}_{\text{ML}} = \bar x$ and $\mathcal{I}({\lambda}) = n/{\lambda}$ ([Example 10](#exm-dist-mle-poisson)), so ${\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\lambda}\right)\mathclose{}} = \sqrt{\bar x/n}$. With $n = 13$ and $\bar x = 72/13$, the 95% Wald interval for ${\lambda}$, and the Wald test of $H_0: {\lambda}= 4$, are:
>
> ``` downlit
> n_obs <- 13
> xbar_obs <- 72 / 13
> se_rate <- sqrt(xbar_obs / n_obs)
> z_wald <- (xbar_obs - 4) / se_rate
> c(
>   lower = xbar_obs - qnorm(0.975) * se_rate,
>   upper = xbar_obs + qnorm(0.975) * se_rate,
>   z = z_wald,
>   p_value = 2 * pnorm(-abs(z_wald))
> )
> #>     lower     upper         z   p_value 
> #> 4.2591657 6.8177574 2.3570226 0.0184221
> ```

> **NOTE:**
>
> *Remark 10* (Null distributions of the Wald statistics). By [Theorem 16](#thm-dist-mle), the statistic $Z$ of the [Wald test](#def-wald-test) has approximately a standard Gaussian distribution under $H_0$ in large samples. The Wald statistic for $q$ constraints ([Definition 14](#def-wald-statistic-q)) has approximately a $\chi^2_q$ distribution under $H_0$.

### 1.9.3 Likelihood ratio tests for MLEs

> **NOTE:**
>
> **Definition 15 (Likelihood ratio statistic)** Suppose a null hypothesis $H_0$ imposes $q$ constraints on the parameter vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$. Let $\hat\theta_{\text{ML}}$ be the unrestricted MLE and $\hat{\theta}_0$ the MLE under $H_0$. The **likelihood ratio statistic** is
>
> $$\Lambda\stackrel{\text{def}}{=}2\mathopen{}\left(\ell(\hat\theta_{\text{ML}}) - \ell(\hat{\theta}_0)\right)\mathclose{}$$
>
> Source: Wikipedia contributors [\[19\]](#ref-wikipedia_likelihood_ratio_test).

> **NOTE:**
>
> **Exercise 16 (Quadratic approximation to the log-likelihood)** Let $\theta$ be a scalar parameter, and suppose the MLE $\hat\theta_{\text{ML}}$ maximizes $\ell$ at an interior point of the parameter space, where $\ell$ is twice differentiable. Use a second-order Taylor expansion around $\hat\theta_{\text{ML}}$ to approximate $\ell(\theta_0)$ in terms of $\ell(\hat\theta_{\text{ML}})$ and the [Hessian](#def-hessian) $\ell''(\hat\theta_{\text{ML}})$.

> **NOTE:**
>
> *Solution 16*. The MLE maximizes $\ell$ at an interior point, so $\ell'(\hat\theta_{\text{ML}}) = 0$. A second-order Taylor expansion of $\ell(\theta_0)$ around $\hat\theta_{\text{ML}}$ gives:
>
> $$\begin{aligned}
> \ell(\theta_0)
> &\approx \ell(\hat\theta_{\text{ML}}) + \ell'(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})
> + \frac{1}{2}\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2
> && \text{(Taylor expansion)}\\
> &= \ell(\hat\theta_{\text{ML}}) + 0 \cdot (\theta_0 - \hat\theta_{\text{ML}})
> + \frac{1}{2}\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2
> && \text{($\ell'(\hat\theta_{\text{ML}}) = 0$)}\\
> &= \ell(\hat\theta_{\text{ML}}) + \frac{1}{2}\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2
> && \text{(drop the zero term)}
> \end{aligned}$$

> **NOTE:**
>
> **Lemma 2 (Quadratic approximation to the log-likelihood)** Let $\theta$ be a scalar parameter with log-likelihood $\ell$, and suppose the MLE $\hat\theta_{\text{ML}}$ maximizes $\ell$ at an interior point of the parameter space, where $\ell$ is twice differentiable with [Hessian](#def-hessian) $\ell''$. Then the log-likelihood at any nearby value $\theta_0$ is approximately quadratic around $\hat\theta_{\text{ML}}$:
>
> $$\ell(\theta_0) \approx \ell(\hat\theta_{\text{ML}}) + \frac{1}{2}\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 16](#exr-wilks-taylor), worked in [Solution 16](#sol-wilks-taylor).

> **NOTE:**
>
> **Exercise 17 (Likelihood ratio statistic for a point null hypothesis)** With a scalar parameter $\theta$, the point null hypothesis $H_0: \theta= \theta_0$ imposes $q = 1$ constraint. Use [Exercise 16](#exr-wilks-taylor) to approximate the [likelihood ratio statistic](#def-lrt-stat) $\Lambda$ in terms of the [observed information](#def-oinf) $I(\hat\theta_{\text{ML}})$.

> **NOTE:**
>
> *Solution 17*. Under $H_0$, the only allowed value is $\theta_0$, so the restricted MLE is $\hat{\theta}_0 = \theta_0$. Substituting the approximation from [Lemma 2](#lem-wilks-taylor):
>
> $$\begin{aligned}
> \Lambda
> &= 2\mathopen{}\left(\ell(\hat\theta_{\text{ML}}) - \ell(\hat{\theta}_0)\right)\mathclose{}
> && \text{(definition of $\Lambda$)}\\
> &= 2\mathopen{}\left(\ell(\hat\theta_{\text{ML}}) - \ell(\theta_0)\right)\mathclose{}
> && \text{($\hat{\theta}_0 = \theta_0$)}\\
> &\approx 2\mathopen{}\left(\ell(\hat\theta_{\text{ML}}) - \mathopen{}\left(\ell(\hat\theta_{\text{ML}}) + \frac{1}{2}\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2\right)\mathclose{}\right)\mathclose{}
> && \text{(substitute the expansion)}\\
> &= 2\mathopen{}\left(\ell(\hat\theta_{\text{ML}}) - \ell(\hat\theta_{\text{ML}}) - \frac{1}{2}\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2\right)\mathclose{}
> && \text{(distribute the minus sign)}\\
> &= 2\mathopen{}\left(-\frac{1}{2}\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2\right)\mathclose{}
> && \text{(cancel $\ell(\hat\theta_{\text{ML}})$)}\\
> &= -\ell''(\hat\theta_{\text{ML}})(\theta_0 - \hat\theta_{\text{ML}})^2
> && \text{(multiply by 2)}\\
> &= -\ell''(\hat\theta_{\text{ML}})(\hat\theta_{\text{ML}}- \theta_0)^2
> && \text{($(a - b)^2 = (b - a)^2$)}\\
> &= I(\hat\theta_{\text{ML}})(\hat\theta_{\text{ML}}- \theta_0)^2
> && \text{(observed information is the negative Hessian)}
> \end{aligned}$$

> **NOTE:**
>
> **Lemma 3 (Likelihood ratio statistic for a point null hypothesis)** Under the conditions of [Lemma 2](#lem-wilks-taylor), consider the point null hypothesis $H_0: \theta= \theta_0$, which imposes $q = 1$ constraint. Then the [likelihood ratio statistic](#def-lrt-stat) $\Lambda$ is approximately the [observed information](#def-oinf) $I(\hat\theta_{\text{ML}})$ at the MLE $\hat\theta_{\text{ML}}$ times the squared distance from the MLE to $\theta_0$:
>
> $$\Lambda\approx I(\hat\theta_{\text{ML}})(\hat\theta_{\text{ML}}- \theta_0)^2$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 17](#exr-wilks-lrt-quadratic), worked in [Solution 17](#sol-wilks-lrt-quadratic). It builds on [Lemma 2](#lem-wilks-taylor).

> **NOTE:**
>
> **Exercise 18 (Standardizing an approximately Gaussian estimate)** Suppose $\hat\theta_{\text{ML}}\ \dot{\sim} \ {\operatorname{N}\mathopen{}\left(\theta_0, \mathcal{I}(\theta_0)^{-1}\right)\mathclose{}}$, and define $Z \stackrel{\text{def}}{=}\sqrt{\mathcal{I}(\theta_0)}\,(\hat\theta_{\text{ML}}- \theta_0)$. Find the approximate distributions of $Z$ and of $Z^2$.

> **NOTE:**
>
> *Solution 18*. $Z$ is a linear function of $\hat\theta_{\text{ML}}$, so it is approximately Gaussian, with approximate mean and variance:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[Z\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[\sqrt{\mathcal{I}(\theta_0)}\,(\hat\theta_{\text{ML}}- \theta_0)\right]\mathclose{}}
> && \text{(definition of $Z$)}\\
> &= \sqrt{\mathcal{I}(\theta_0)}\,{\mathbb{E}\mathopen{}\left[\hat\theta_{\text{ML}}- \theta_0\right]\mathclose{}}
> && \text{(factor the constant $\sqrt{\mathcal{I}(\theta_0)}$ out of the expectation)}\\
> &= \sqrt{\mathcal{I}(\theta_0)}\,\mathopen{}\left({\mathbb{E}\mathopen{}\left[\hat\theta_{\text{ML}}\right]\mathclose{}} - {\mathbb{E}\mathopen{}\left[\theta_0\right]\mathclose{}}\right)\mathclose{}
> && \text{(linearity of expectation)}\\
> &= \sqrt{\mathcal{I}(\theta_0)}\,\mathopen{}\left({\mathbb{E}\mathopen{}\left[\hat\theta_{\text{ML}}\right]\mathclose{}} - \theta_0\right)\mathclose{}
> && \text{(the expectation of a constant is that constant)}\\
> &\approx \sqrt{\mathcal{I}(\theta_0)}\,(\theta_0 - \theta_0)
> && \text{(approximate mean of $\hat\theta_{\text{ML}}$)}\\
> &= \sqrt{\mathcal{I}(\theta_0)} \cdot 0
> && \text{(subtract)}\\
> &= 0
> && \text{(multiply by zero)}
> \end{aligned}$$
>
> $$\begin{aligned}
> {\operatorname{Var}\mathopen{}\left(Z\right)\mathclose{}}
> &= {\operatorname{Var}\mathopen{}\left(\sqrt{\mathcal{I}(\theta_0)}\,(\hat\theta_{\text{ML}}- \theta_0)\right)\mathclose{}}
> && \text{(definition of $Z$)}\\
> &= \mathcal{I}(\theta_0) {\operatorname{Var}\mathopen{}\left(\hat\theta_{\text{ML}}\right)\mathclose{}}
> && \text{(${\operatorname{Var}\mathopen{}\left(aY + b\right)\mathclose{}} = a^2 {\operatorname{Var}\mathopen{}\left(Y\right)\mathclose{}}$)}\\
> &\approx \mathcal{I}(\theta_0) \mathcal{I}(\theta_0)^{-1}
> && \text{(approximate variance of $\hat\theta_{\text{ML}}$)}\\
> &= 1
> && \text{(a number times its inverse is 1)}
> \end{aligned}$$
>
> So $Z \ \dot{\sim} \ {\operatorname{N}\mathopen{}\left(0, 1\right)\mathclose{}}$. The square of a standard Gaussian variable has a $\chi^2_1$ distribution, so $Z^2$ has approximately a $\chi^2_1$ distribution.

> **NOTE:**
>
> **Lemma 4 (Standardizing an approximately Gaussian estimate)** Suppose the MLE $\hat\theta_{\text{ML}}$ is approximately Gaussian with mean $\theta_0$ and variance $\mathcal{I}(\theta_0)^{-1}$, the inverse of the [expected information](#def-einf): $\hat\theta_{\text{ML}}\ \dot{\sim} \ {\operatorname{N}\mathopen{}\left(\theta_0, \mathcal{I}(\theta_0)^{-1}\right)\mathclose{}}$. Define $Z \stackrel{\text{def}}{=}\sqrt{\mathcal{I}(\theta_0)}\,(\hat\theta_{\text{ML}}- \theta_0)$. Then $Z$ is approximately standard Gaussian, so $Z^2$ is approximately $\chi^2_1$:
>
> $$Z^2 \ \dot{\sim} \ \chi^2_1$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 18](#exr-wilks-std-gaussian), worked in [Solution 18](#sol-wilks-std-gaussian).

> **NOTE:**
>
> **Theorem 17 (Wilks’ theorem)** Suppose the conditions of [Theorem 16](#thm-dist-mle) hold, and a null hypothesis $H_0$ imposes $q$ constraints on the parameter vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}$. Then, if $H_0$ is true, as $n \to \infty$, the [likelihood ratio statistic](#def-lrt-stat) $\Lambda$ satisfies:
>
> $$\Lambda
> \overset{d}{\to}
> \chi^2_q$$
>
> Source: Wikipedia contributors [\[20\]](#ref-wikipedia_wilks_theorem).

> **NOTE:**
>
> *Proof*. We sketch the argument for a scalar parameter and the point null hypothesis $H_0: \theta= \theta_0$, which imposes $q = 1$ constraint. For the full proof, see [\[21\]](#ref-wilks1938) or [\[1, Sec. 5.7\]](#ref-dobson4e).
>
> By [Lemma 3](#lem-wilks-lrt-quadratic), $\Lambda\approx I(\hat\theta_{\text{ML}})(\hat\theta_{\text{ML}}- \theta_0)^2$. Under the regularity conditions, $I(\hat\theta_{\text{ML}})/\mathcal{I}(\theta_0) \to 1$ in probability, by the law of large numbers and the consistency of $\hat\theta_{\text{ML}}$; this sketch assumes that step rather than proving it. So, with $Z$ as in [Lemma 4](#lem-wilks-std-gaussian):
>
> $$\begin{aligned}
> \Lambda
> &\approx I(\hat\theta_{\text{ML}})(\hat\theta_{\text{ML}}- \theta_0)^2
> && \text{(quadratic approximation to $\Lambda$)}\\
> &\approx \mathcal{I}(\theta_0)(\hat\theta_{\text{ML}}- \theta_0)^2
> && \text{($I(\hat\theta_{\text{ML}})/\mathcal{I}(\theta_0) \to 1$)}\\
> &= \mathopen{}\left(\sqrt{\mathcal{I}(\theta_0)}\,(\hat\theta_{\text{ML}}- \theta_0)\right)\mathclose{}^2
> && \text{(write the product as a square)}\\
> &= Z^2
> && \text{(definition of $Z$)}
> \end{aligned}$$
>
> By [Theorem 16](#thm-dist-mle), $\hat\theta_{\text{ML}}\ \dot{\sim} \ {\operatorname{N}\mathopen{}\left(\theta_0, \mathcal{I}(\theta_0)^{-1}\right)\mathclose{}}$ under $H_0$, so by [Lemma 4](#lem-wilks-std-gaussian), $\Lambda\approx Z^2$ has approximately a $\chi^2_1$ distribution.
>
> With $q$ constraints, the same argument in matrix form makes $\Lambda$ approximately a sum of $q$ squared, independent standard Gaussian variables, which has a $\chi^2_q$ distribution; this sketch does not derive the matrix form.

> **NOTE:**
>
> *Remark 11* (Wilks’ theorem for nested models). Equivalently, in terms of nested models: if a full model $M_1$ has $p$ free parameters, and a nested model $M_0 \subset M_1$, obtained by imposing $q$ constraints on $M_1$, has $p_0 = p - q$ free parameters, then when $M_0$ is true, $\Lambda= 2\mathopen{}\left(\ell_{M_1}(\hat\theta_{\text{ML}}) - \ell_{M_0}(\hat{\theta}_0)\right)\mathclose{}$ converges in distribution to $\chi^2_q$.

> **NOTE:**
>
> **Example 12 (Likelihood ratio test for a Poisson rate)**
>
> For $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$ and $H_0: {\lambda}= {\lambda}_0$, the [log-likelihood](intro-MLEs.llms.md#def-loglik) is $\ell({\lambda}) = n\bar x \log{\lambda}- n{\lambda}- \sum_{i=1}^n\log x_i!$ and $\hat{{\lambda}}_{\text{ML}} = \bar x$, so:
>
> $$\begin{aligned}
> \Lambda
> &= 2\mathopen{}\left(\ell(\bar x) - \ell({\lambda}_0)\right)\mathclose{}
> && \text{(definition of $\Lambda$)}\\
> &= 2\mathopen{}\left(\mathopen{}\left(n\bar x \log \bar x - n\bar x - \sum_{i=1}^n\log x_i!\right)\mathclose{}
> - \mathopen{}\left(n\bar x \log{\lambda}_0 - n{\lambda}_0 - \sum_{i=1}^n\log x_i!\right)\mathclose{}\right)\mathclose{}
> && \text{(substitute $\ell(\bar x)$ and $\ell({\lambda}_0)$)}\\
> &= 2\mathopen{}\left(n\bar x \log \bar x - n\bar x - \sum_{i=1}^n\log x_i!
> - n\bar x \log{\lambda}_0 + n{\lambda}_0 + \sum_{i=1}^n\log x_i!\right)\mathclose{}
> && \text{(distribute the minus sign)}\\
> &= 2\mathopen{}\left(n\bar x \log \bar x - n\bar x - n\bar x \log{\lambda}_0 + n{\lambda}_0\right)\mathclose{}
> && \text{(the $\log x_i!$ terms cancel)}\\
> &= 2n\mathopen{}\left(\bar x \log \bar x - \bar x - \bar x \log{\lambda}_0 + {\lambda}_0\right)\mathclose{}
> && \text{(factor out $n$)}\\
> &= 2n\mathopen{}\left(\bar x \log \bar x - \bar x \log{\lambda}_0 - \bar x + {\lambda}_0\right)\mathclose{}
> && \text{(reorder the terms)}\\
> &= 2n\mathopen{}\left(\bar x \mathopen{}\left(\log \bar x - \log{\lambda}_0\right)\mathclose{} - \bar x + {\lambda}_0\right)\mathclose{}
> && \text{(factor $\bar x$ out of the two log terms)}\\
> &= 2n\mathopen{}\left(\bar x \log\frac{\bar x}{{\lambda}_0} - \bar x + {\lambda}_0\right)\mathclose{}
> && \text{(log of a quotient)}
> \end{aligned}$$
>
> For example, with $n = 13$, $\bar x = 72/13$, and ${\lambda}_0 = 4$:
>
> ``` downlit
> n_obs <- 13
> xbar_obs <- 72 / 13
> lambda0 <- 4
> lr_stat <- 2 * n_obs *
>   (xbar_obs * log(xbar_obs / lambda0) - xbar_obs + lambda0)
> c(
>   statistic = lr_stat,
>   p_value = pchisq(lr_stat, df = 1, lower.tail = FALSE)
> )
> #>  statistic    p_value 
> #> 6.86082566 0.00881058
> ```

See also [\[1, Sec. 5.7\]](#ref-dobson4e) and <https://online.stat.psu.edu/stat504/Lesson02>.

> **NOTE:**
>
> - Casella and Berger [\[3, Sec. 10.3.1, pp. 488–491\]](#ref-CaseBerg01) covers asymptotic distribution of likelihood ratio tests.
> - Rice [\[8, Sec. 9.4, pp. 339–340\]](#ref-rice2007mathematical) covers generalized likelihood ratio tests.

### 1.9.4 Exact and approximate tests

> **NOTE:**
>
> | Inference goal | Exact test (Gaussian outcomes) | Null distribution | Approximate test (MLE) | Approximate null distribution |
> |----|----|----|----|----|
> | Single coefficient | t-test | $T_{n-p}$ | [Wald](#def-wald-test) z-test | $Z \sim N(0,1)$ |
> | Linear combination of coefficients | t-test | $T_{n-p}$ | [Wald](#def-wald-test) z-test | $Z \sim N(0,1)$ |
> | Nested models ($q$ constraints) | Partial F-test | $F_{q,\, n-p}$ | [Likelihood ratio test](#thm-wilks) or [Wald test](#def-wald-test) | $\chi^2_q$ |
> | One-sample population mean | One-sample t-test | $T_{n-1}$ | z-test | $Z \sim N(0,1)$ |
> | Two-sample population means | Two-sample t-test (pooled variance) | $T_{n_1+n_2-2}$ | z-test | $Z \sim N(0,1)$ |
> | $K$-group population means (ANOVA) | F-test | $F_{K-1,\, n-K}$ | [Likelihood ratio test](#thm-wilks) or [Wald test](#def-wald-test) | $\chi^2_{K-1}$ |
>
> Table 1: Exact tests that assume Gaussian outcomes, and their approximate, large-sample counterparts based on maximum likelihood. $p$ is the number of regression coefficients.

> **NOTE:**
>
> *Remark 12* (Exact and approximate tests). The $t$ and $F$ distributions are defined in [Statistical Inference](inference.llms.md#sec-reference-distributions). The exact tests assume $Y_i\ \sim_{\perp\!\!\!\perp}\ N(\mu_i, \sigma^2)$, with a common variance. The approximate tests hold asymptotically, for any model that is correctly specified and satisfies the regularity conditions of [Theorem 16](#thm-dist-mle), Gaussian or not.

# 2 Worked examples

Two more pages work through [maximum likelihood estimation](#def-mle) step by step:

- The [Maximum Likelihood for Bernoulli and Gaussian Models](mle-models.llms.md) page derives the [estimates](estimation.llms.md#def-estimate) for a Bernoulli model and for univariate Gaussian models, and ends with practice exercises.
- The [Maximum Likelihood Examples with Data](mle-data-examples.llms.md) page fits a [Poisson](https://morrison-lab.github.io/pds/distributions.html#def-poisson) model to the tropical cyclone counts and analyzes a hormone therapy study.

# 3 Further reading

- Josh Starmer’s StatQuest video [*Maximum Likelihood, clearly explained!!!*](https://www.youtube.com/watch?v=XepXtl9YKwc) introduces the idea of [maximum likelihood estimation](#def-mle) [\[22\]](#ref-starmer2017mle).

# Definitions on this page

- [Definition 1 (Likelihood of a single observation)](#def-lik-obs)
- [Definition 2 (Likelihood of a dataset)](#def-lik)
- [Definition 3 (Likelihood component (likelihood factor))](#def-lik-factor)
- [Definition 4 (Maximum likelihood estimate)](#def-mle)
- [Definition 5 (Log-likelihood)](#def-loglik)
- [Definition 6 (Score function)](#def-score)
- [Definition 7 (Score equation)](#def-score-equation)
- [Definition 8 (Hessian)](#def-hessian)
- [Definition 9 (Expected information matrix (Fisher information matrix, information matrix))](#def-einf)
- [Definition 10 (Observed information matrix)](#def-oinf)
- [Definition 11 (Kullback–Leibler divergence between two parameter values)](#def-model-kl-divergence)
- [Definition 12 (Wald confidence interval)](#def-wald-ci)
- [Definition 13 (Wald test)](#def-wald-test)
- [Definition 14 (Wald statistic for several constraints)](#def-wald-statistic-q)
- [Definition 15 (Likelihood ratio statistic)](#def-lrt-stat)

# References

\[1\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[2\]

G. J. McLachlan and T. Krishnan, *The EM algorithm and extensions*, 2nd ed. John Wiley & Sons, 2007. doi: [10.1002/9780470191613](https://doi.org/10.1002/9780470191613).

\[3\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[4\]

Wikipedia contributors, “Likelihood function — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Likelihood_function>

\[5\]

Wikipedia contributors, “Maximum likelihood estimation — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Maximum_likelihood_estimation>

\[6\]

5MinuteAI, “Probability & statistics.” Video playlist on YouTube. Accessed: Oct. 12, 2026. \[Online\]. Available: <https://www.youtube.com/playlist?list=PLeB45KifGiuHesi4PALNZSYZFhViVGQJK>

\[7\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[8\]

J. A. Rice, *Mathematical statistics and data analysis*, 3rd ed. Belmont, CA: Cengage Learning, 2007.

\[9\]

Wikipedia contributors, “Informant function — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Informant_function>

\[10\]

R. A. Fisher, “The detection of linkage with ‘dominant’ abnormalities,” *Annals of Eugenics*, vol. 6, no. 2, pp. 187–201, 1935, doi: [10.1111/j.1469-1809.1935.tb02227.x](https://doi.org/10.1111/j.1469-1809.1935.tb02227.x).

\[11\]

C. R. Rao, “Large sample tests of statistical hypotheses concerning several parameters with applications to problems of estimation,” *Mathematical Proceedings of the Cambridge Philosophical Society*, vol. 44, no. 1, pp. 50–57, 1948, doi: [10.1017/S0305004100023987](https://doi.org/10.1017/S0305004100023987).

\[12\]

A. K. Bera and Y. Bilias, “Three score and 15 years (1948–2023) of Rao’s score test: A brief history.” arXiv:2406.19956, 2024. doi: [10.48550/arXiv.2406.19956](https://doi.org/10.48550/arXiv.2406.19956).

\[13\]

Wikipedia contributors, “Hessian matrix — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Hessian_matrix>

\[14\]

Wikipedia contributors, “Fisher information — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Fisher_information>

\[15\]

E. L. Lehmann, *Elements of large-sample theory*. in Springer texts in statistics. New York: Springer, 1999. doi: [10.1007/b98855](https://doi.org/10.1007/b98855).

\[16\]

W. K. Newey and D. McFadden, “Large sample estimation and hypothesis testing,” in *Handbook of econometrics*, vol. 4, R. Engle and D. McFadden, Eds., Elsevier, 1994, pp. 2111–2245. doi: [10.1016/S1573-4412(05)80005-4](https://doi.org/10.1016/S1573-4412(05)80005-4).

\[17\]

B. Efron and D. V. Hinkley, “Assessing the accuracy of the maximum likelihood estimator: Observed versus expected Fisher information,” *Biometrika*, vol. 65, no. 3, pp. 457–483, 1978, doi: [10.1093/biomet/65.3.457](https://doi.org/10.1093/biomet/65.3.457).

\[18\]

Wikipedia contributors, “Wald test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Wald_test>

\[19\]

Wikipedia contributors, “Likelihood-ratio test — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Likelihood-ratio_test>

\[20\]

Wikipedia contributors, “Wilks’ theorem — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Wilks%27_theorem>

\[21\]

S. S. Wilks, “The large-sample distribution of the likelihood ratio for testing composite hypotheses,” *The Annals of Mathematical Statistics*, vol. 9, no. 1, pp. 60–62, 1938, doi: [10.1214/aoms/1177732360](https://doi.org/10.1214/aoms/1177732360).

\[22\]

J. Starmer, “Maximum likelihood, clearly explained.” StatQuest, video on YouTube, 2017. Available: <https://www.youtube.com/watch?v=XepXtl9YKwc>

Back to top
