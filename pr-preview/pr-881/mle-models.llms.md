# Maximum Likelihood for Bernoulli and Gaussian Models

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 23:23:11 (PST)

# 1 Maximum likelihood for a Bernoulli model without covariates

## 1.1 Likelihood and log-likelihood

### 1.1.1 The likelihood

> **NOTE:**
>
> **Exercise 1 (Likelihood of binary outcomes with one event probability)** A binary outcome $Y$ with event probability $\pi$ has
>
> $$\begin{aligned}
> \Pr(Y = 1) &= \pi
> && \text{(definition of the event probability)}\\
> \Pr(Y = 0) &= 1 - \pi
> && \text{(complement rule)}\\
> \Pr(Y = y) &= \pi^y (1 - \pi)^{1 - y}, \quad y \in \mathopen{}\left\{0, 1\right\}\mathclose{}
> && \text{(combine the two cases)}
> \end{aligned}$$
>
> Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\stackrel{\text{def}}{=}(y_1, \ldots, y_n)$ be a dataset of mutually independent binary outcomes, all with the same event probability $\pi$: $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$. Derive the [likelihood](intro-MLEs.llms.md#def-lik) of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$.

> **NOTE:**
>
> *Solution 1*. $$\begin{aligned}
> \mathcal{L}(\pi; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})
> &= \prod_{i=1}^n\mathcal{L}_i(\pi)
> && \text{(product of likelihood components)}\\
> &= \prod_{i=1}^n\Pr(Y_i= y_i)
> && \text{(definition of likelihood components)}\\
> &= \prod_{i=1}^n\pi^{y_i} (1 - \pi)^{1 - y_i}
> && \text{(Bernoulli PMF)}\\
> &= \mathopen{}\left(\prod_{i=1}^n\pi^{y_i}\right)\mathclose{} \mathopen{}\left(\prod_{i=1}^n(1 - \pi)^{1 - y_i}\right)\mathclose{}
> && \text{(regroup the factors of the product)}\\
> &= \pi^{\sum_{i=1}^ny_i} (1 - \pi)^{\sum_{i=1}^n(1 - y_i)}
> && \text{(product of powers of a common base)}\\
> &= \pi^{\sum_{i=1}^ny_i} (1 - \pi)^{\sum_{i=1}^n1 - \sum_{i=1}^ny_i}
> && \text{(distribute the sum over the terms in the exponent)}\\
> &= \pi^{\sum_{i=1}^ny_i} (1 - \pi)^{n - \sum_{i=1}^ny_i}
> && \text{($\textstyle\sum_{i=1}^n1 = n$)}\\
> &= \pi^{{s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}} (1 - \pi)^{n - {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}}
> && \text{(definition of ${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} \stackrel{\text{def}}{=}\textstyle\sum_{i=1}^ny_i$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 1 (Likelihood of binary outcomes with one event probability)** Let $Y_1, \dots, Y_n$ be mutually independent binary random variables, each with the same event probability $\pi$: $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$. For observed outcomes $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\stackrel{\text{def}}{=}(y_1, \ldots, y_n)$, with each $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$, the likelihood $\mathcal{L}(\pi; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})$ of $\pi$ depends on the data only through the number of outcomes equal to 1, which is the sum of the elements ${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} \stackrel{\text{def}}{=}\sum_{i=1}^ny_i$ of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$:
>
> $$\mathcal{L}(\pi; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}) = \pi^{{s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}} (1 - \pi)^{n - {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 1](#exr-bernoulli-likelihood-one-group), worked in [Solution 1](#sol-bernoulli-likelihood-one-group).

### 1.1.2 Log-likelihood contributions

> **NOTE:**
>
> **Exercise 2 (Log-likelihood contribution of one binary outcome)** Let:
>
> - $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$ for $i= 1, \dots, n$, with no [covariates](model-validation.llms.md#def-covariate);
> - $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$ be the observed value of $Y_i$.
>
> Derive the [log-likelihood](intro-MLEs.llms.md#def-loglik) contribution $\ell_i(\pi)$ of observation $i$, the [log](intro-MLEs.llms.md#def-loglik) of its [likelihood component](intro-MLEs.llms.md#def-lik-factor).

> **NOTE:**
>
> *Solution 2*. $$\begin{aligned}
> \ell_i(\pi)
> &= {\operatorname{log}\mathopen{}\left\{\Pr(Y_i= y_i)\right\}\mathclose{}}
> && \text{(log of the likelihood component)}\\
> &= {\operatorname{log}\mathopen{}\left\{\pi^{y_i} (1 - \pi)^{1 - y_i}\right\}\mathclose{}}
> && \text{(Bernoulli PMF)}\\
> &= {\operatorname{log}\mathopen{}\left\{\pi^{y_i}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{(1 - \pi)^{1 - y_i}\right\}\mathclose{}}
> && \text{(log of a product)}\\
> &= y_i{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + (1 - y_i) {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(log of a power)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 2 (Log-likelihood contribution of one binary outcome)** If $Y_i\sim \operatorname{Ber}(\pi)$ has observed value $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$, its [log-likelihood](intro-MLEs.llms.md#def-loglik) contribution is:
>
> $$\ell_i(\pi) = y_i{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + (1 - y_i) {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 2](#exr-bernoulli-loglik-contribution), worked in [Solution 2](#sol-bernoulli-loglik-contribution).

> **NOTE:**
>
> **Exercise 3 (Log-likelihood contribution of one binary outcome in terms of the log-odds)** In the setting of [Exercise 2](#exr-bernoulli-loglik-contribution), write the [log-likelihood](intro-MLEs.llms.md#def-loglik) contribution $\ell_i(\pi)$ using the [log-odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) $\eta\stackrel{\text{def}}{=}\operatorname{logit}(\pi)$.

> **NOTE:**
>
> *Solution 3*. Starting from [Theorem 2](#thm-bernoulli-loglik-contribution):
>
> $$\begin{aligned}
> \ell_i(\pi)
> &= y_i{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + (1 - y_i) {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(the contribution from the theorem above)}\\
> &= y_i{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}} - y_i{\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(distribute ${\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$)}\\
> &= y_i{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} - y_i{\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(reorder the terms)}\\
> &= y_i\mathopen{}\left({\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}\right)\mathclose{} + {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(collect the terms in $y_i$)}\\
> &= y_i{\operatorname{log}\mathopen{}\left\{\frac{\pi}{1 - \pi}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(log of a quotient)}\\
> &= y_i\eta+ {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(definition of $\eta\stackrel{\text{def}}{=}\operatorname{logit}(\pi)$)}
> \end{aligned}$$

> **NOTE:**
>
> **Corollary 1 (Log-likelihood contribution of one binary outcome in terms of the log-odds)** If $Y_i\sim \operatorname{Ber}(\pi)$ has observed value $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$, its [log-likelihood](intro-MLEs.llms.md#def-loglik) contribution is, with the [log-odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) $\eta\stackrel{\text{def}}{=}\operatorname{logit}(\pi)$:
>
> $$\ell_i(\pi) = y_i\eta+ {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 3](#exr-bernoulli-loglik-contribution-logodds), worked in [Solution 3](#sol-bernoulli-loglik-contribution-logodds). It follows from [Theorem 2](#thm-bernoulli-loglik-contribution).

### 1.1.3 The log-likelihood of the sample

> **NOTE:**
>
> **Exercise 4 (Log-likelihood of binary outcomes with one event probability)** Derive the [log-likelihood](intro-MLEs.llms.md#def-loglik) of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$ from [Exercise 1](#exr-bernoulli-likelihood-one-group).

> **NOTE:**
>
> *Solution 4*. Starting from the [likelihood](intro-MLEs.llms.md#def-lik) in [Theorem 1](#thm-bernoulli-likelihood-one-group), where ${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} \stackrel{\text{def}}{=}\sum_{i=1}^ny_i$:
>
> $$\begin{aligned}
> \ell(\pi; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})
> &= {\operatorname{log}\mathopen{}\left\{\pi^{{s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}} (1 - \pi)^{n - {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}}\right\}\mathclose{}}
> && \text{(log of the likelihood)}\\
> &= {\operatorname{log}\mathopen{}\left\{\pi^{{s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{(1 - \pi)^{n - {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}}\right\}\mathclose{}}
> && \text{(log of a product)}\\
> &= {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} {\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + \mathopen{}\left(n - {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}\right)\mathclose{} {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(log of a power)}\\
> &= {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} {\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + n {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}} - {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(distribute ${\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$)}\\
> &= {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} {\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} - {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}} + n {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(reorder the terms)}\\
> &= {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}\right)\mathclose{} + n {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(collect the terms in ${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}$)}\\
> &= {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} {\operatorname{log}\mathopen{}\left\{\frac{\pi}{1 - \pi}\right\}\mathclose{}} + n {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(log of a quotient)}\\
> &= {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} \eta+ n {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(definition of $\eta\stackrel{\text{def}}{=}\operatorname{logit}(\pi)$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 3 (Log-likelihood of binary outcomes with one event probability)** Let $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$ for $i = 1, \dots, n$, with observed outcomes $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}\stackrel{\text{def}}{=}(y_1, \ldots, y_n)$, each $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$. The log-likelihood $\ell(\pi; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}})$ of the event probability $\pi$, written with the [log-odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) $\eta\stackrel{\text{def}}{=}\operatorname{logit}(\pi)$, is:
>
> $$\ell(\pi; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}) = {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} \eta+ n {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 4](#exr-bernoulli-loglik-one-group), worked in [Solution 4](#sol-bernoulli-loglik-one-group). It builds on [Theorem 1](#thm-bernoulli-likelihood-one-group).

## 1.2 Score function

### 1.2.1 Score contributions

> **NOTE:**
>
> **Example 1 (Precision of a Bernoulli variable)** If $Y$ is a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) variable, $Y\sim \operatorname{Ber}(\pi)$ with $\pi\in (0, 1)$, then ${\operatorname{Var}\mathopen{}\left(Y\right)\mathclose{}} = \pi(1 - \pi)$, so the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) of $Y$ is $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$.

> **NOTE:**
>
> **Exercise 5 (Score function of a Bernoulli variable)** Let $X \sim \operatorname{Ber}(\pi)$ have observed value $x \in \mathopen{}\left\{0, 1\right\}\mathclose{}$.
>
> Derive the [score](intro-MLEs.llms.md#def-score) of $x$. In other words, differentiate the [log-likelihood](intro-MLEs.llms.md#def-loglik) of $x$ with respect to the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) parameter $\pi$, starting from the log-likelihood in terms of the [log-odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) $\eta\stackrel{\text{def}}{=}\operatorname{logit}(\pi)$ in [Corollary 1](#cor-bernoulli-loglik-contribution-logodds).

> **NOTE:**
>
> *Solution 5*. With $y_i= x$, [Corollary 1](#cor-bernoulli-loglik-contribution-logodds) gives $\ell= x \eta+ {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$, so:
>
> $$\begin{aligned}
> \ell'
> &\stackrel{\text{def}}{=}\frac{\partial}{\partial \pi} \ell
> && \text{(definition of the score)}\\
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(x \eta+ {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log-likelihood in terms of the log-odds)}\\
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(x \eta\right)\mathclose{} + \frac{\partial}{\partial \pi} {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(linearity of differentiation)}\\
> &= x \frac{\partial}{\partial \pi} \eta+ \frac{\partial}{\partial \pi} {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(constant multiple rule)}
> \end{aligned}$$
>
> The inner derivative in the second term is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi}(1 - \pi)
> &= \frac{\partial}{\partial \pi} 1 - \frac{\partial}{\partial \pi} \pi
> && \text{(linearity of differentiation)}\\
> &= 0 - 1
> && \text{(derivatives of a constant and of $\pi$)}\\
> &= -1
> && \text{(subtract)}
> \end{aligned}$$
>
> The second term is then:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi} {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> &= \frac{1}{1 - \pi} \frac{\partial}{\partial \pi}(1 - \pi)
> && \text{(chain rule and derivative of $\log$)}\\
> &= \frac{1}{1 - \pi} (-1)
> && \text{(inner derivative is $-1$)}\\
> &= -\frac{1}{1 - \pi}
> && \text{(multiply by $-1$)}
> \end{aligned}$$
>
> The derivative of the [log-odds](https://morrison-lab.github.io/pds/probability-basics.html#def-odds) is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi} \eta
> &= \frac{\partial}{\partial \pi} {\operatorname{log}\mathopen{}\left\{\frac{\pi}{1 - \pi}\right\}\mathclose{}}
> && \text{(definition of $\eta$)}\\
> &= \frac{\partial}{\partial \pi} \mathopen{}\left({\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a quotient)}\\
> &= \frac{\partial}{\partial \pi} {\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} - \frac{\partial}{\partial \pi} {\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}
> && \text{(linearity of differentiation)}\\
> &= \frac{1}{\pi} - \mathopen{}\left(-\frac{1}{1 - \pi}\right)\mathclose{}
> && \text{(derivative of $\log$, and the second term above)}\\
> &= \frac{1}{\pi} + \frac{1}{1 - \pi}
> && \text{(subtracting a negative)}\\
> &= \frac{1 - \pi}{\pi(1 - \pi)} + \frac{\pi}{\pi(1 - \pi)}
> && \text{(write both terms over the common denominator)}\\
> &= \frac{1}{\pi(1 - \pi)}
> && \text{(add the numerators)}
> \end{aligned}$$
>
> Substituting both derivatives back in:
>
> $$\begin{aligned}
> \ell'
> &= x \mathopen{}\left(\frac{1}{\pi(1 - \pi)}\right)\mathclose{} + \mathopen{}\left(-\frac{1}{1 - \pi}\right)\mathclose{}
> && \text{(substitute the two derivatives)}\\
> &= \frac{x}{\pi(1 - \pi)} + \mathopen{}\left(-\frac{1}{1 - \pi}\right)\mathclose{}
> && \text{(multiply $x$ into the numerator)}\\
> &= \frac{x}{\pi(1 - \pi)} - \frac{1}{1 - \pi}
> && \text{(adding a negative is subtracting)}\\
> &= \frac{x}{\pi(1 - \pi)} - \frac{\pi}{\pi(1 - \pi)}
> && \text{(multiply the numerator and denominator of the second term by $\pi$)}\\
> &= \frac{x - \pi}{\pi(1 - \pi)}
> && \text{(combine the fractions)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 6 (Score of a Bernoulli variable in terms of deviation and precision)** In the setting of [Exercise 5](#exr-derive-bernoulli-score), let $\mathbb{d}\stackrel{\text{def}}{=}x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$ be the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) of $x$ from the mean of $X$, and let $\kappa\stackrel{\text{def}}{=}1 / {\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}$ be the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) of $X$. Write the [score](intro-MLEs.llms.md#def-score) using $\mathbb{d}$ and $\kappa$.

> **NOTE:**
>
> *Solution 6*. Starting from [Solution 5](#sol-derive-bernoulli-score):
>
> $$\begin{aligned}
> \ell'
> &= \frac{x - \pi}{\pi(1 - \pi)}
> && \text{(score)}\\
> &= \frac{x - \pi}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}}
> && \text{(${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = \pi(1 - \pi)$)}\\
> &= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}}
> && \text{(${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}} = \pi$)}\\
> &= \frac{\mathbb{d}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}}
> && \text{(definition of $\mathbb{d}$)}\\
> &= \kappa\mathbb{d}
> && \text{(definition of $\kappa$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 4 (Score function of a Bernoulli variable)** Let $X \sim \operatorname{Ber}(\pi)$, with event probability $\pi$ and observed value $x \in \mathopen{}\left\{0, 1\right\}\mathclose{}$. The [score](intro-MLEs.llms.md#def-score) $\ell'$ of the single observation $x$ is the derivative of its log-likelihood $\ell$ with respect to $\pi$. It equals the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / {\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}$ of $X$ times the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}\stackrel{\text{def}}{=}x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$ of $x$ from the mean ${\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}$:
>
> $$\ell'= \kappa\mathbb{d}= \frac{\mathbb{d}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}} = \frac{x - \pi}{\pi(1 - \pi)}$$

> **NOTE:**
>
> *Proof*. The [score](intro-MLEs.llms.md#def-score) as $(x - \pi) / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$ is the solution to [Exercise 5](#exr-derive-bernoulli-score), worked in [Solution 5](#sol-derive-bernoulli-score). Writing the score as $\mathbb{d}/ {\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}$ and then as $\kappa\mathbb{d}$ is the solution to [Exercise 6](#exr-derive-bernoulli-score-deviation), worked in [Solution 6](#sol-derive-bernoulli-score-deviation). The proof builds on [Corollary 1](#cor-bernoulli-loglik-contribution-logodds).

> **NOTE:**
>
> **Example 2 (Score of one Bernoulli observation)** For a Bernoulli variable with [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\pi$ and observed value $x \in \mathopen{}\left\{0, 1\right\}\mathclose{}$, the [score](intro-MLEs.llms.md#def-score) in [Theorem 4](#thm-bernoulli-score) is $1 / \pi$ when $x = 1$ and $-1 / (1 - \pi)$ when $x = 0$. When the event occurs, the [log-likelihood](intro-MLEs.llms.md#def-loglik) increases as $\pi$ increases. When the event does not occur, the log-likelihood decreases as $\pi$ increases.

In all four examples ([Bernoulli score](#thm-bernoulli-score), [Poisson score](intro-MLEs.llms.md#thm-pois-score), [Gaussian score](intro-MLEs.llms.md#thm-gauss-score), and [exponential score](intro-MLEs.llms.md#thm-exp-score)), the score function with respect to the mean turned out to be:

$$\ell'= \frac{x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}}$$

> **NOTE:**
>
> *Remark 1* (The score function in natural exponential families). This pattern is no coincidence. With the mean as the parameter, each of these four models is a one-parameter *natural* (or linear) exponential family, whose log-density is linear in $x$; for every such family, the score with respect to the mean is $(x - {\mathbb{E}\mathopen{}\left[X\right]\mathclose{}})/{\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}}$. Other members of the broader [exponential family](exponential-families.llms.md#def-exponential-family), such as the Weibull distribution with known shape $k \ne 1$, do not have this form. Exponential-family distributions share many special properties [\[1, Sec. 6.7\]](#ref-hoggtanis2015), [\[2, Ch. 3\]](#ref-dobson4e).

> **NOTE:**
>
> **Exercise 7 (Score contribution of one binary outcome)** In the setting of [Exercise 2](#exr-bernoulli-loglik-contribution), derive the [score](intro-MLEs.llms.md#def-score) contribution $\ell'_i(\pi) \stackrel{\text{def}}{=}\frac{\partial}{\partial \pi} \ell_i(\pi)$ of [observation](exploratory-descriptive.llms.md#def-observation) $i$.

> **NOTE:**
>
> *Solution 7*. The [score](intro-MLEs.llms.md#def-score) contribution is the score of the single [observation](exploratory-descriptive.llms.md#def-observation) $y_i$, so [Theorem 4](#thm-bernoulli-score) with $x = y_i$ gives
>
> $$\begin{aligned}
> \ell'_i(\pi)
> &= \frac{\partial}{\partial \pi} \ell_i(\pi)
> && \text{(definition of the score contribution)}\\
> &= \frac{y_i- \pi}{\pi(1 - \pi)}
> && \text{(score of a Bernoulli variable)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 8 (Score contribution in terms of deviation and precision)** In the setting of [Exercise 7](#exr-bernoulli-score-contribution), let:
>
> - $\mathbb{d}_i\stackrel{\text{def}}{=}y_i- \pi$ be the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) of $y_i$ from the mean $\pi$ of $Y_i$;
> - $\kappa\stackrel{\text{def}}{=}1 / {\operatorname{Var}\mathopen{}\left(Y_i\right)\mathclose{}}$ be the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) of $Y_i$.
>
> Write the [score](intro-MLEs.llms.md#def-score) contribution using $\mathbb{d}_i$ and $\kappa$.

> **NOTE:**
>
> *Solution 8*. Starting from [Solution 7](#sol-bernoulli-score-contribution):
>
> $$\begin{aligned}
> \ell'_i(\pi)
> &= \frac{y_i- \pi}{\pi(1 - \pi)}
> && \text{(score contribution)}\\
> &= \frac{y_i- \pi}{{\operatorname{Var}\mathopen{}\left(Y_i\right)\mathclose{}}}
> && \text{(${\operatorname{Var}\mathopen{}\left(Y_i\right)\mathclose{}} = \pi(1 - \pi)$)}\\
> &= \frac{y_i- {\mathbb{E}\mathopen{}\left[Y_i\right]\mathclose{}}}{{\operatorname{Var}\mathopen{}\left(Y_i\right)\mathclose{}}}
> && \text{(${\mathbb{E}\mathopen{}\left[Y_i\right]\mathclose{}} = \pi$)}\\
> &= \frac{\mathbb{d}_i}{{\operatorname{Var}\mathopen{}\left(Y_i\right)\mathclose{}}}
> && \text{(definition of $\mathbb{d}_i$)}\\
> &= \kappa\mathbb{d}_i
> && \text{(definition of $\kappa$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 5 (Score contribution of one binary outcome)** If $Y_i\sim \operatorname{Ber}(\pi)$ has observed value $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$ and [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / {\operatorname{Var}\mathopen{}\left(Y_i\right)\mathclose{}} = 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$, its [score](intro-MLEs.llms.md#def-score) contribution is the precision times the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}_i\stackrel{\text{def}}{=}y_i- \pi$ of $y_i$ from its mean $\pi$:
>
> $$\ell'_i(\pi) = \kappa\mathbb{d}_i$$
>
> The precision $\kappa$ is the same for every $i$, because all $Y_i$ share the [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\pi$.

> **NOTE:**
>
> *Proof*. The [score](intro-MLEs.llms.md#def-score) contribution as $(y_i- \pi) / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$ is the solution to [Exercise 7](#exr-bernoulli-score-contribution), worked in [Solution 7](#sol-bernoulli-score-contribution). The form in terms of the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) is the solution to [Exercise 8](#exr-bernoulli-score-contribution-deviation), worked in [Solution 8](#sol-bernoulli-score-contribution-deviation).

### 1.2.2 The score function of the sample

> **NOTE:**
>
> **Exercise 9 (Sample mean of the deviations of a binary sample)** In the setting of [Exercise 7](#exr-bernoulli-score-contribution), let:
>
> - ${\bar{y}}\stackrel{\text{def}}{=}\frac{1}{n}\sum_{i=1}^ny_i$ be the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the observed outcomes;
> - ${\bar{\mathbb{d}}}\stackrel{\text{def}}{=}\frac{1}{n}\sum_{i=1}^n\mathbb{d}_i$ be the sample mean of the [deviations](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}_i$.
>
> Write ${\bar{\mathbb{d}}}$ using ${\bar{y}}$ and $\pi$.

> **NOTE:**
>
> *Solution 9*. $$\begin{aligned}
> {\bar{\mathbb{d}}}
> &= \frac{1}{n}\sum_{i=1}^n\mathbb{d}_i
> && \text{(definition of ${\bar{\mathbb{d}}}$)}\\
> &= \frac{1}{n}\sum_{i=1}^n(y_i- \pi)
> && \text{(definition of $\mathbb{d}_i$)}\\
> &= \frac{1}{n} \mathopen{}\left(\sum_{i=1}^ny_i- \sum_{i=1}^n\pi\right)\mathclose{}
> && \text{(distribute the sum over the difference)}\\
> &= \frac{1}{n} \mathopen{}\left({s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} - \sum_{i=1}^n\pi\right)\mathclose{}
> && \text{(definition of ${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}$)}\\
> &= \frac{1}{n} \mathopen{}\left(n {\bar{y}}- n \pi\right)\mathclose{}
> && \text{(${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} = n {\bar{y}}$ and $\textstyle\sum_{i=1}^n\pi= n \pi$)}\\
> &= \frac{1}{n} \cdot n ({\bar{y}}- \pi)
> && \text{(factor out $n$)}\\
> &= {\bar{y}}- \pi
> && \text{($\frac{1}{n} \cdot n = 1$)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 10 (Score function of a binary sample)** In the setting of [Exercise 9](#exr-bernoulli-sample-mean-deviation), assemble the [score function](intro-MLEs.llms.md#def-score) $\ell'(\pi)$ of the whole [sample](exploratory-descriptive.llms.md#def-sample) from the [score](intro-MLEs.llms.md#def-score) contributions, and write it using ${\bar{\mathbb{d}}}$ and $\kappa$.

> **NOTE:**
>
> *Solution 10*. $$\begin{aligned}
> \ell'(\pi)
> &= \sum_{i=1}^n\ell'_i(\pi)
> && \text{(score of an independent sample is the sum of the score contributions)}\\
> &= \sum_{i=1}^n\kappa\mathbb{d}_i
> && \text{(score contribution of a binary outcome)}\\
> &= \kappa\sum_{i=1}^n\mathbb{d}_i
> && \text{($\kappa$ is the same for every $i$)}\\
> &= \kappa\cdot n {\bar{\mathbb{d}}}
> && \text{($\textstyle\sum_{i=1}^n\mathbb{d}_i= n {\bar{\mathbb{d}}}$, from the definition of ${\bar{\mathbb{d}}}$)}\\
> &= n \kappa{\bar{\mathbb{d}}}
> && \text{(reorder the factors)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 6 (Score function of a binary sample)** If $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$ for $i= 1, \dots, n$, with observed [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{y}}$, [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$, and sample mean ${\bar{\mathbb{d}}}\stackrel{\text{def}}{=}\frac{1}{n}\sum_{i=1}^n\mathbb{d}_i$ of the [deviations](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}_i= y_i- \pi$, the [score function](intro-MLEs.llms.md#def-score) is:
>
> $$\ell'(\pi) = n \kappa{\bar{\mathbb{d}}}= n \kappa({\bar{y}}- \pi)$$

> **NOTE:**
>
> *Proof*. The first equality is the solution to [Exercise 10](#exr-bernoulli-score-sum), worked in [Solution 10](#sol-bernoulli-score-sum). The second is the solution to [Exercise 9](#exr-bernoulli-sample-mean-deviation), worked in [Solution 9](#sol-bernoulli-sample-mean-deviation).

### 1.2.3 Solving the score equation

> **NOTE:**
>
> **Exercise 11 (Solving the score equation of a binary sample)** In the setting of [Exercise 10](#exr-bernoulli-score-sum), assume ${\bar{y}}\in (0, 1)$: the [sample](exploratory-descriptive.llms.md#def-sample) has at least one [event](https://morrison-lab.github.io/pds/probability-basics.html#def-event) and at least one non-event. Solve the [score equation](intro-MLEs.llms.md#def-score-equation) $\ell'(\pi) = 0$ for $\pi\in (0, 1)$.

> **NOTE:**
>
> *Solution 11*. For $\pi\in (0, 1)$, $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$ is finite and positive, and $n > 0$, so $n \kappa\neq 0$.
>
> $$\begin{aligned}
> 0 &= \ell'(\pi)
> && \text{(score equation)}\\
> 0 &= n \kappa({\bar{y}}- \pi)
> && \text{(score function of a binary sample)}\\
> 0 &= {\bar{y}}- \pi
> && \text{(divide both sides by $n \kappa\neq 0$)}\\
> \pi&= {\bar{y}}
> && \text{(add $\pi$ to both sides)}
> \end{aligned}$$
>
> Since ${\bar{y}}\in (0, 1)$, this solution lies in $(0, 1)$.

> **NOTE:**
>
> **Theorem 7 (Solution of the score equation of a binary sample)** If $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$ for $i= 1, \dots, n$ and the observed [sample mean](exploratory-descriptive.llms.md#def-sample-mean) satisfies ${\bar{y}}\in (0, 1)$, then the [score equation](intro-MLEs.llms.md#def-score-equation) $\ell'(\pi) = 0$ has exactly one solution in $(0, 1)$: the sample mean $\pi= {\bar{y}}$.

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 11](#exr-bernoulli-score-equation), worked in [Solution 11](#sol-bernoulli-score-equation).

> **NOTE:**
>
> **Example 3 (Score equation of a Bernoulli sample)**
>
> For $n$ [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) [observations](exploratory-descriptive.llms.md#def-observation) with $r = \sum_{i=1}^ny_i$ successes, the score is $\sum_{i=1}^n(y_i- \pi)/\mathopen{}\left(\pi(1 - \pi)\right)\mathclose{} = (r - n\pi)/\mathopen{}\left(\pi(1-\pi)\right)\mathclose{}$ (summing [Bernoulli score](#thm-bernoulli-score) over the observations), so for $0 < r < n$ the score equation $(r - n\pi)/\mathopen{}\left(\pi(1-\pi)\right)\mathclose{} = 0$ has the single solution $\pi= r/n$.

## 1.3 Hessian

### 1.3.1 Hessian contributions

> **NOTE:**
>
> **Exercise 12 (Hessian contribution of one binary outcome)** In the setting of [Exercise 7](#exr-bernoulli-score-contribution), derive the [Hessian](intro-MLEs.llms.md#def-hessian) contribution $\ell''_i(\pi) \stackrel{\text{def}}{=}\frac{\partial}{\partial \pi} \ell'_i(\pi)$ of observation $i$. Start from the [score](intro-MLEs.llms.md#def-score) contribution written as a difference of two fractions, $\ell'_i(\pi) = y_i/ \pi- (1 - y_i) / (1 - \pi)$, the form in [Solution 5](#sol-derive-bernoulli-score) before its fractions are combined.

> **NOTE:**
>
> *Solution 12*. $$\begin{aligned}
> \ell''_i(\pi)
> &= \frac{\partial}{\partial \pi} \ell'_i(\pi)
> && \text{(definition of the Hessian contribution)}\\
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(\frac{y_i}{\pi} - \frac{1 - y_i}{1 - \pi}\right)\mathclose{}
> && \text{(score contribution as a difference of fractions)}\\
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(y_i\pi^{-1} - (1 - y_i) (1 - \pi)^{-1}\right)\mathclose{}
> && \text{(write each fraction as a negative power)}\\
> &= y_i\frac{\partial}{\partial \pi} \pi^{-1} - (1 - y_i) \frac{\partial}{\partial \pi} (1 - \pi)^{-1}
> && \text{(linearity and constant multiple rule)}
> \end{aligned}$$
>
> The first derivative is:
>
> $$\frac{\partial}{\partial \pi} \pi^{-1}
> = -\pi^{-2}
> \qquad \text{(power rule)}$$
>
> The second derivative needs the chain rule:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi} (1 - \pi)^{-1}
> &= -(1 - \pi)^{-2} \frac{\partial}{\partial \pi} (1 - \pi)
> && \text{(chain rule and power rule)}\\
> &= -(1 - \pi)^{-2} (-1)
> && \text{($\frac{\partial}{\partial \pi} (1 - \pi) = -1$, as in the score exercise)}\\
> &= (1 - \pi)^{-2}
> && \text{(multiply)}
> \end{aligned}$$
>
> Substituting both derivatives back in:
>
> $$\begin{aligned}
> \ell''_i(\pi)
> &= y_i\mathopen{}\left(-\pi^{-2}\right)\mathclose{} - (1 - y_i) (1 - \pi)^{-2}
> && \text{(substitute the two derivatives)}\\
> &= -\frac{y_i}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} - \frac{1 - y_i}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}
> && \text{(write the negative powers as fractions)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 8 (Hessian contribution of one binary outcome)** If $Y_i\sim \operatorname{Ber}(\pi)$ has observed value $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$, its [Hessian](intro-MLEs.llms.md#def-hessian) contribution is:
>
> $$\ell''_i(\pi) = -\frac{y_i}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} - \frac{1 - y_i}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 12](#exr-bernoulli-hessian-contribution), worked in [Solution 12](#sol-bernoulli-hessian-contribution).

> **NOTE:**
>
> **Lemma 1 (Derivative of the Bernoulli precision)** If $Y$ is a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) variable, $Y\sim \operatorname{Ber}(\pi)$ with $\pi\in (0, 1)$ and [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$, then the derivative of $\kappa$ with respect to $\pi$ is
>
> $$\frac{\partial}{\partial \pi} \kappa= -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathopen{}\left(1 - 2 \pi\right)\mathclose{}$$

> **NOTE:**
>
> *Proof*. The derivative needs the chain rule:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi} \kappa
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}^{-1}
> && \text{(definition of $\kappa$ as a negative power)}\\
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(\pi- {\mathopen{}\left(\pi\right)\mathclose{}}^{2}\right)\mathclose{}^{-1}
> && \text{(distribute $\pi$)}\\
> &= -\mathopen{}\left(\pi- {\mathopen{}\left(\pi\right)\mathclose{}}^{2}\right)\mathclose{}^{-2} \frac{\partial}{\partial \pi} \mathopen{}\left(\pi- {\mathopen{}\left(\pi\right)\mathclose{}}^{2}\right)\mathclose{}
> && \text{(chain rule and power rule)}\\
> &= -\mathopen{}\left(\pi- {\mathopen{}\left(\pi\right)\mathclose{}}^{2}\right)\mathclose{}^{-2} \mathopen{}\left(1 - 2 \pi\right)\mathclose{}
> && \text{(linearity and power rule)}\\
> &= -\mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}^{-2} \mathopen{}\left(1 - 2 \pi\right)\mathclose{}
> && \text{(factor $\pi- {\mathopen{}\left(\pi\right)\mathclose{}}^{2} = \pi(1 - \pi)$)}\\
> &= -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathopen{}\left(1 - 2 \pi\right)\mathclose{}
> && \text{(definition of $\kappa$)}
> \end{aligned}$$

> **NOTE:**
>
> **Example 4 (Derivative of the precision at** $\pi= 1/4$) At $\pi= 1/4$, the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) is
>
> $$\begin{aligned}
> \kappa
> &= \frac{1}{\pi(1 - \pi)}
> && \text{(definition of $\kappa$)}\\
> &= \frac{1}{\frac{1}{4} \cdot \frac{3}{4}}
> && \text{(substitute $\pi= 1/4$)}\\
> &= \frac{16}{3}
> && \text{(multiply the fractions and take the reciprocal)}
> \end{aligned}$$
>
> so by [Lemma 1](#lem-bernoulli-precision-deriv),
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi} \kappa
> &= -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathopen{}\left(1 - 2 \pi\right)\mathclose{}
> && \text{(}\href{#lem-bernoulli-precision-deriv}{\text{Lemma~1}}\text{)}\\
> &= -{\mathopen{}\left(\mathopen{}\left(\frac{16}{3}\right)\mathclose{}\right)\mathclose{}}^{2} \mathopen{}\left(1 - \frac{1}{2}\right)\mathclose{}
> && \text{(substitute $\kappa= 16/3$ and $\pi= 1/4$)}\\
> &= -\frac{256}{9} \cdot \frac{1}{2}
> && \text{(square and subtract)}\\
> &= -\frac{128}{9}
> && \text{(multiply the fractions)}
> \end{aligned}$$
>
> The precision falls as $\pi$ rises toward $1/2$, where it is smallest, which matches a derivative below zero.

> **NOTE:**
>
> **Exercise 13 (Hessian contribution of one binary outcome in terms of the precision and deviation)** In the setting of [Exercise 12](#exr-bernoulli-hessian-contribution), derive the [Hessian](intro-MLEs.llms.md#def-hessian) contribution $\ell''_i(\pi)$ starting from the simplified [score](intro-MLEs.llms.md#def-score) contribution $\ell'_i(\pi) = \kappa\mathbb{d}_i$ in [Theorem 5](#thm-bernoulli-score-contribution), with the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$ and the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}_i\stackrel{\text{def}}{=}y_i- \pi$. Both $\kappa$ and $\mathbb{d}_i$ depend on $\pi$, while the observed value $y_i$ does not.

> **NOTE:**
>
> *Solution 13*. $$\begin{aligned}
> \ell''_i(\pi)
> &= \frac{\partial}{\partial \pi} \ell'_i(\pi)
> && \text{(definition of the Hessian contribution)}\\
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(\kappa\mathbb{d}_i\right)\mathclose{}
> && \text{(score contribution)}\\
> &= \mathopen{}\left(\frac{\partial}{\partial \pi} \kappa\right)\mathclose{} \mathbb{d}_i+ \kappa\frac{\partial}{\partial \pi} \mathbb{d}_i
> && \text{(product rule)}
> \end{aligned}$$
>
> The derivative of the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi} \mathbb{d}_i
> &= \frac{\partial}{\partial \pi} \mathopen{}\left(y_i- \pi\right)\mathclose{}
> && \text{(definition of $\mathbb{d}_i$)}\\
> &= \frac{\partial}{\partial \pi} y_i- \frac{\partial}{\partial \pi} \pi
> && \text{(linearity of differentiation)}\\
> &= 0 - 1
> && \text{(derivatives of a constant and of $\pi$)}\\
> &= -1
> && \text{(subtract)}
> \end{aligned}$$
>
> The derivative of the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) is given by [Lemma 1](#lem-bernoulli-precision-deriv):
>
> $$\frac{\partial}{\partial \pi} \kappa= -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathopen{}\left(1 - 2 \pi\right)\mathclose{}$$
>
> Substituting both derivatives back in:
>
> $$\begin{aligned}
> \ell''_i(\pi)
> &= \mathopen{}\left(-{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathopen{}\left(1 - 2 \pi\right)\mathclose{}\right)\mathclose{} \mathbb{d}_i+ \kappa(-1)
> && \text{(substitute the two derivatives)}\\
> &= -\kappa- \mathopen{}\left(1 - 2 \pi\right)\mathclose{} {\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathbb{d}_i
> && \text{(multiply by $-1$ and reorder the terms)}
> \end{aligned}$$

> **NOTE:**
>
> **Corollary 2 (Hessian contribution of one binary outcome in terms of the precision and deviation)** If $Y_i\sim \operatorname{Ber}(\pi)$ has observed value $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$ and [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$, its [Hessian](intro-MLEs.llms.md#def-hessian) contribution is, with the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}_i\stackrel{\text{def}}{=}y_i- \pi$:
>
> $$\ell''_i(\pi) = -\kappa- \mathopen{}\left(1 - 2 \pi\right)\mathclose{} {\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathbb{d}_i$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 13](#exr-bernoulli-hessian-contribution-precision), worked in [Solution 13](#sol-bernoulli-hessian-contribution-precision). It follows from [Theorem 8](#thm-bernoulli-hessian-contribution).

> **NOTE:**
>
> **Exercise 14 (Hessian contribution of one binary outcome as a squared deviation)** In the setting of [Exercise 13](#exr-bernoulli-hessian-contribution-precision), starting from the [Hessian](intro-MLEs.llms.md#def-hessian) contribution $\ell''_i(\pi)$ in [Corollary 2](#cor-bernoulli-hessian-contribution-precision), write $\ell''_i(\pi)$ with the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$ as a multiple of ${\mathopen{}\left(\kappa\right)\mathclose{}}^{2}$ times the square of the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}_i\stackrel{\text{def}}{=}y_i- \pi$. Hint: because $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$, ${\mathopen{}\left(y_i\right)\mathclose{}}^{2} = y_i$.

> **NOTE:**
>
> *Solution 14*. Starting from [Corollary 2](#cor-bernoulli-hessian-contribution-precision), factor out ${\mathopen{}\left(\kappa\right)\mathclose{}}^{2}$. The reciprocal of the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) is $1 / \kappa= \pi(1 - \pi)$, so:
>
> $$\begin{aligned}
> \ell''_i(\pi)
> &= -\kappa- \mathopen{}\left(1 - 2 \pi\right)\mathclose{} {\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathbb{d}_i
> && \text{(the contribution from the corollary)}\\
> &= -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \frac{1}{\kappa} - \mathopen{}\left(1 - 2 \pi\right)\mathclose{} {\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathbb{d}_i
> && \text{($\kappa= {\mathopen{}\left(\kappa\right)\mathclose{}}^{2} / \kappa$)}\\
> &= -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} \mathopen{}\left(\pi(1 - \pi) + \mathopen{}\left(1 - 2 \pi\right)\mathclose{} \mathbb{d}_i\right)\mathclose{}
> && \text{(factor out $-{\mathopen{}\left(\kappa\right)\mathclose{}}^{2}$)}
> \end{aligned}$$
>
> The factor in parentheses is:
>
> $$\begin{aligned}
> \pi(1 - \pi) + \mathopen{}\left(1 - 2 \pi\right)\mathclose{} \mathbb{d}_i
> &= \pi- {\mathopen{}\left(\pi\right)\mathclose{}}^{2} + \mathopen{}\left(1 - 2 \pi\right)\mathclose{} \mathopen{}\left(y_i- \pi\right)\mathclose{}
> && \text{(distribute $\pi$; definition of $\mathbb{d}_i$)}\\
> &= \pi- {\mathopen{}\left(\pi\right)\mathclose{}}^{2} + y_i- \pi- 2 \pi y_i+ 2 {\mathopen{}\left(\pi\right)\mathclose{}}^{2}
> && \text{(distribute $1 - 2 \pi$)}\\
> &= y_i- 2 \pi y_i+ \mathopen{}\left(2 {\mathopen{}\left(\pi\right)\mathclose{}}^{2} - {\mathopen{}\left(\pi\right)\mathclose{}}^{2}\right)\mathclose{} + \mathopen{}\left(\pi- \pi\right)\mathclose{}
> && \text{(reorder and group the terms)}\\
> &= y_i- 2 \pi y_i+ {\mathopen{}\left(\pi\right)\mathclose{}}^{2} + 0
> && \text{($2 a - a = a$ and $a - a = 0$)}\\
> &= y_i- 2 \pi y_i+ {\mathopen{}\left(\pi\right)\mathclose{}}^{2}
> && \text{($a + 0 = a$)}\\
> &= {\mathopen{}\left(y_i\right)\mathclose{}}^{2} - 2 \pi y_i+ {\mathopen{}\left(\pi\right)\mathclose{}}^{2}
> && \text{($y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$, so $y_i= {\mathopen{}\left(y_i\right)\mathclose{}}^{2}$)}\\
> &= {\mathopen{}\left(\mathopen{}\left(y_i- \pi\right)\mathclose{}\right)\mathclose{}}^{2}
> && \text{(square of a difference)}\\
> &= {\mathopen{}\left(\mathbb{d}_i\right)\mathclose{}}^{2}
> && \text{(definition of $\mathbb{d}_i$)}
> \end{aligned}$$
>
> Substituting the factor back in:
>
> $$\ell''_i(\pi)
> = -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} {\mathopen{}\left(\mathbb{d}_i\right)\mathclose{}}^{2}
> \qquad \text{(substitute ${\mathopen{}\left(\mathbb{d}_i\right)\mathclose{}}^{2}$)}$$

> **NOTE:**
>
> **Corollary 3 (Hessian contribution of one binary outcome as a squared deviation)** If $Y_i\sim \operatorname{Ber}(\pi)$ has observed value $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$, its [Hessian](intro-MLEs.llms.md#def-hessian) contribution, written with the [precision](https://morrison-lab.github.io/pds/variance-covariance.html#def-precision) $\kappa= 1 / \mathopen{}\left(\pi(1 - \pi)\right)\mathclose{}$ and the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $\mathbb{d}_i\stackrel{\text{def}}{=}y_i- \pi$, is:
>
> $$\ell''_i(\pi) = -{\mathopen{}\left(\kappa\right)\mathclose{}}^{2} {\mathopen{}\left(\mathbb{d}_i\right)\mathclose{}}^{2}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 14](#exr-bernoulli-hessian-contribution-fraction), worked in [Solution 14](#sol-bernoulli-hessian-contribution-fraction). It follows from [Corollary 2](#cor-bernoulli-hessian-contribution-precision).

### 1.3.2 The Hessian of the sample

> **NOTE:**
>
> **Exercise 15 (Hessian of a binary sample)** In the setting of [Exercise 10](#exr-bernoulli-score-sum), assemble the [Hessian](intro-MLEs.llms.md#def-hessian) $\ell''(\pi)$ of the whole [sample](exploratory-descriptive.llms.md#def-sample) from the Hessian contributions.

> **NOTE:**
>
> *Solution 15*. $$\begin{aligned}
> \ell''(\pi)
> &= \sum_{i=1}^n\ell''_i(\pi)
> && \text{(the derivative of a sum is the sum of the derivatives)}\\
> &= \sum_{i=1}^n\mathopen{}\left(-\frac{y_i}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} - \frac{1 - y_i}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}\right)\mathclose{}
> && \text{(Hessian contribution of a binary outcome)}\\
> &= -\frac{1}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} \sum_{i=1}^ny_i- \frac{1}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}} \sum_{i=1}^n(1 - y_i)
> && \text{(distribute the sum over the terms; the denominators do not depend on $i$)}\\
> &= -\frac{1}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} {s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} - \frac{1}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}} \sum_{i=1}^n(1 - y_i)
> && \text{(definition of ${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}}$)}\\
> &= -\frac{n {\bar{y}}}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} - \frac{1}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}} \mathopen{}\left(n - n {\bar{y}}\right)\mathclose{}
> && \text{(${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} = n {\bar{y}}$ and $\textstyle\sum_{i=1}^n1 = n$)}\\
> &= -\frac{n {\bar{y}}}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} - \frac{n (1 - {\bar{y}})}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}
> && \text{(factor out $n$)}\\
> &= -n \mathopen{}\left(\frac{{\bar{y}}}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} + \frac{1 - {\bar{y}}}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}\right)\mathclose{}
> && \text{(factor out $-n$)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 9 (Hessian of a binary sample)** If $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$ for $i= 1, \dots, n$, with observed [sample mean](exploratory-descriptive.llms.md#def-sample-mean) ${\bar{y}}$, the [Hessian](intro-MLEs.llms.md#def-hessian) of the [log-likelihood](intro-MLEs.llms.md#def-loglik) is the $1 \times 1$ matrix whose only entry is:
>
> $$\ell''(\pi) = -n \mathopen{}\left(\frac{{\bar{y}}}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} + \frac{1 - {\bar{y}}}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}\right)\mathclose{}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 15](#exr-bernoulli-hessian-sum), worked in [Solution 15](#sol-bernoulli-hessian-sum).

### 1.3.3 Checking that the Hessian is negative definite

> **NOTE:**
>
> **Exercise 16 (Negative definiteness of the Hessian of a binary sample)** In the setting of [Exercise 15](#exr-bernoulli-hessian-sum), show that the [Hessian](intro-MLEs.llms.md#def-hessian) $\ell''(\pi)$ is negative definite for every $\pi\in (0, 1)$.

> **NOTE:**
>
> *Solution 16*. A $1 \times 1$ matrix is negative definite exactly when its only entry is negative, so it is enough to show $\ell''(\pi) < 0$.
>
> Fix $\pi\in (0, 1)$. Then:
>
> - ${\mathopen{}\left(\pi\right)\mathclose{}}^{2} > 0$ and ${\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2} > 0$;
> - ${\bar{y}}\ge 0$ and $1 - {\bar{y}}\ge 0$, because $y_i\in \mathopen{}\left\{0, 1\right\}\mathclose{}$;
> - ${\bar{y}}$ and $1 - {\bar{y}}$ are not both zero, because they sum to $1$.
>
> So ${\bar{y}}/ {\mathopen{}\left(\pi\right)\mathclose{}}^{2} + (1 - {\bar{y}}) / {\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}$ is a sum of two nonnegative terms, at least one of them positive. It is therefore positive, and with $n > 0$:
>
> $$\ell''(\pi) = -n \mathopen{}\left(\frac{{\bar{y}}}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} + \frac{1 - {\bar{y}}}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}\right)\mathclose{} < 0$$
>
> This holds for every $\pi\in (0, 1)$.

> **NOTE:**
>
> **Theorem 10 (Negative definiteness of the Hessian of a binary sample)** If $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$ for $i= 1, \dots, n$, the [Hessian](intro-MLEs.llms.md#def-hessian) $\ell''(\pi)$ of the [log-likelihood](intro-MLEs.llms.md#def-loglik) is negative definite for every $\pi\in (0, 1)$, whatever the observed outcomes. Hence the log-likelihood is strictly concave on $(0, 1)$.

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 16](#exr-bernoulli-hessian-nd), worked in [Solution 16](#sol-bernoulli-hessian-nd). It builds on [Theorem 9](#thm-bernoulli-hessian-sum).

## 1.4 The maximum likelihood estimate

> **NOTE:**
>
> **Exercise 17 (Maximum likelihood estimate of a binary sample)** In the setting of [Exercise 11](#exr-bernoulli-score-equation), use [Theorem 10](#thm-bernoulli-hessian-nd) to find the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) $\hat{\pi}_{\text{ML}}$ of $\pi$.

> **NOTE:**
>
> *Solution 17*. By [Theorem 10](#thm-bernoulli-hessian-nd), $\ell$ is strictly concave on $(0, 1)$. A strictly concave [function](https://morrison-lab.github.io/mcs/functions.html#def-function) that has a [critical point](intro-MLEs.llms.md#def-critical-point) is maximized there, and nowhere else. With ${\bar{y}}\in (0, 1)$, [Theorem 7](#thm-bernoulli-score-equation) says the only critical point of $\ell$ in $(0, 1)$ is ${\bar{y}}$. So $\ell$ is maximized at $\pi= {\bar{y}}$.

> **NOTE:**
>
> **Theorem 11 (Maximum likelihood estimate of a binary sample)** If $Y_i\ \sim_{\perp\!\!\!\perp}\ \operatorname{Ber}(\pi)$ for $i= 1, \dots, n$ and the observed [sample mean](exploratory-descriptive.llms.md#def-sample-mean) satisfies ${\bar{y}}\in (0, 1)$, the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of $\pi$ is the sample mean:
>
> $$\hat{\pi}_{\text{ML}} = {\bar{y}}$$

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 17](#exr-bernoulli-mle), worked in [Solution 17](#sol-bernoulli-mle). It builds on [Theorem 7](#thm-bernoulli-score-equation) and [Theorem 10](#thm-bernoulli-hessian-nd).

> **NOTE:**
>
> **Example 5 (Maximum likelihood estimate of the proportion of low birth weights)** The `birthwt` [data](model-validation.llms.md#def-data-set) hold births at Baystate Medical Center in Springfield, Massachusetts [\[3\]](#ref-hosmer1989applied). Model the births as [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) variables. Each birth has [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\pi$ of a weight below 2.5 kg:
>
> Show code
>
> ``` downlit
> births <- readr::read_csv("data/birthwt.csv", show_col_types = FALSE)
> low_weight <- births$low
> n_births <- length(low_weight)
> n_low <- sum(low_weight)
> c(births = n_births, low = n_low, proportion = n_low / n_births)
> #>     births        low proportion 
> #> 189.000000  59.000000   0.312169
> ```
>
> The [maximum likelihood estimate is the sample mean](#thm-bernoulli-mle):
>
> $$\begin{aligned}
> \hat{\pi}_{\text{ML}}
> &= {\bar{y}}&& \text{(sample mean)}
> \\
> &= \frac{59}{189} && \text{(counts from the data)}
> \\
> &\approx 0.312 && \text{(round to three places)}
> \end{aligned}
> \tag{1}$$
>
> [Figure 1](#fig-bernoulli-mle) shows that the [log-likelihood](intro-MLEs.llms.md#def-loglik) peaks there.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > prob_grid <- seq(0.15, 0.5, by = 0.002)
> >
> > loglik_curve <- dplyr::tibble(
> >   `Probability of a low birth weight` = prob_grid,
> >   `Log-likelihood` =
> >     n_low * log(prob_grid) +
> >     (n_births - n_low) * log(1 - prob_grid)
> > )
> >
> > loglik_curve |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(
> >     x = `Probability of a low birth weight`,
> >     y = `Log-likelihood`
> >   ) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_vline(xintercept = n_low / n_births, linetype = "dashed")
> > ```
> >
> > [![A curve of the log-likelihood against the probability of low weight. It climbs to a single peak and falls on the other side. A dashed vertical line at the sample proportion goes through the peak.](mle-models_files/figure-html/birthwt-loglik-curve-1.png)](mle-models_files/figure-html/birthwt-loglik-curve-1.png "Figure 1: Log-likelihood of the birthwt data against the probability of a low birth weight.  The dashed line marks the sample mean.")
> >
> > Figure 1: [Log-likelihood](intro-MLEs.llms.md#def-loglik) of the `birthwt` [data](model-validation.llms.md#def-data-set) against the [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) of a low birth weight. The dashed line marks the [sample mean](exploratory-descriptive.llms.md#def-sample-mean).

> **NOTE:**
>
> Stats with Brian [\[4\]](#ref-statswithbrian_videos) explains [maximum likelihood estimation](https://www.youtube.com/watch?v=66FqSpf1trA).

# 2 Maximum likelihood for univariate Gaussian models

Suppose $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ {\operatorname{N}\mathopen{}\left(\mu, \sigma^2\right)\mathclose{}}$, and let $x_1, \ldots, x_n$ be the observed values. The parameter vector is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}= (\mu, \sigma^2)$. We treat $\sigma^2$, rather than $\sigma$, as the second parameter, and differentiate with respect to $\sigma^2$ directly.

By [the likelihood of independent data](intro-MLEs.llms.md#thm-lik-iid), the likelihood is:

$$\mathcal{L}(\mu, \sigma^2) = \prod_{i=1}^n(2\pi\sigma^2)^{-1/2}
{\operatorname{exp}\mathopen{}\left\{-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}$$

and by [the log-likelihood of independent data](intro-MLEs.llms.md#thm-loglik-iid), the log-likelihood is:

$$\begin{aligned}
\ell(\mu, \sigma^2)
&= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{(2\pi\sigma^2)^{-1/2}
{\operatorname{exp}\mathopen{}\left\{-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}\right\}\mathclose{}}
&& \text{(log of each Gaussian density)}\\
&= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{(2\pi\sigma^2)^{-1/2}\right\}\mathclose{}}
+ {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}\right\}\mathclose{}}\right)\mathclose{}
&& \text{(log of a product)}\\
&= \sum_{i=1}^n\mathopen{}\left(-\frac{1}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
+ {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}\right\}\mathclose{}}\right)\mathclose{}
&& \text{(log of a power)}\\
&= \sum_{i=1}^n\mathopen{}\left(-\frac{1}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} - \frac{(x_i- \mu)^2}{2\sigma^2}\right)\mathclose{}
&& \text{($\operatorname{log}$ undoes $\operatorname{exp}$)}\\
&= \sum_{i=1}^n\mathopen{}\left(-\frac{1}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}\right)\mathclose{}
- \sum_{i=1}^n\frac{(x_i- \mu)^2}{2\sigma^2}
&& \text{(distribute the sum over the terms)}\\
&= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
- \sum_{i=1}^n\frac{(x_i- \mu)^2}{2\sigma^2}
&& \text{(sum of $n$ identical terms)}\\
&= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
- \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(factor the constant $\tfrac{1}{2\sigma^2}$ out of the sum)}\\
&= -\frac{n}{2}\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right)\mathclose{}
- \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(log of a product)}\\
&= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} - \frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
- \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(distribute $-\tfrac{n}{2}$)}
\end{aligned}
\tag{2}$$

## 2.1 The score function

The score function is the vector of the two partial derivatives:

$$\ell'(\mu, \sigma^2) =
\begin{pmatrix}
\frac{\partial}{\partial \mu}\ell(\mu, \sigma^2) \\
\frac{\partial}{\partial \sigma^2}\ell(\mu, \sigma^2)
\end{pmatrix}$$

For the first entry, only the last term of $\ell$ depends on $\mu$:

$$\begin{aligned}
\frac{\partial}{\partial \mu}\ell
&= \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} - \frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
- \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(Gaussian log-likelihood)}\\
&= \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}}\right)\mathclose{} + \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right)\mathclose{}
+ \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(linearity of differentiation)}\\
&= 0 + 0 + \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(derivative of a constant)}\\
&= \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(drop the zero terms)}\\
&= -\frac{1}{2\sigma^2}\frac{\partial}{\partial \mu}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(constant multiple rule)}\\
&= -\frac{1}{2\sigma^2}\sum_{i=1}^n\frac{\partial}{\partial \mu}(x_i- \mu)^2
&& \text{(derivative of a sum is the sum of derivatives)}\\
&= -\frac{1}{2\sigma^2}\sum_{i=1}^n2(x_i- \mu)\frac{\partial}{\partial \mu}(x_i- \mu)
&& \text{(chain rule, outer function $u^2$)}
\end{aligned}$$

The inner derivative is:

$$\begin{aligned}
\frac{\partial}{\partial \mu}(x_i- \mu)
&= \frac{\partial}{\partial \mu} x_i- \frac{\partial}{\partial \mu} \mu
&& \text{(linearity of differentiation)}\\
&= 0 - \frac{\partial}{\partial \mu} \mu
&& \text{($x_i$ does not depend on $\mu$)}\\
&= 0 - 1
&& \text{(derivative of $\mu$ with respect to itself)}\\
&= -1
&& \text{(subtract)}
\end{aligned}$$

Substituting the inner derivative back in:

$$\begin{aligned}
\frac{\partial}{\partial \mu}\ell
&= -\frac{1}{2\sigma^2}\sum_{i=1}^n2(x_i- \mu) \cdot (-1)
&& \text{(inner derivative is $-1$)}\\
&= -\frac{1}{2\sigma^2}\sum_{i=1}^n-2(x_i- \mu)
&& \text{(multiply)}\\
&= -\frac{1}{2\sigma^2} \cdot (-2) \sum_{i=1}^n(x_i- \mu)
&& \text{(factor the constant $-2$ out of the sum)}\\
&= \frac{1}{\sigma^2}\sum_{i=1}^n(x_i- \mu)
&& \text{(multiply the constants)}\\
&= \frac{1}{\sigma^2}\mathopen{}\left(\sum_{i=1}^nx_i- \sum_{i=1}^n\mu\right)\mathclose{}
&& \text{(distribute the sum over the terms)}\\
&= \frac{1}{\sigma^2}\mathopen{}\left(\sum_{i=1}^nx_i- n\mu\right)\mathclose{}
&& \text{(sum of $n$ copies of $\mu$)}
\end{aligned}
\tag{3}$$

For the second entry, write the [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ as a single variable $v$, so that the [log-likelihood](intro-MLEs.llms.md#def-loglik) $\ell$ contains $-\frac{n}{2}\log v$ and $-\frac{1}{2}v^{-1} S$, where the sum of squared [deviations](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) $S = {\sum_{i=1}^n\mathopen{}\left({\mathopen{}\left(\mathbb{D}_{\mu}\mathopen{}\left(x_i\right)\mathclose{}\right)\mathclose{}}^{2}\right)\mathclose{}}$ from the mean parameter $\mu$ does not depend on $\sigma^2$:

$$\begin{aligned}
\frac{\partial}{\partial \sigma^2}\ell
&= \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} - \frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
- \frac{1}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}S\right)\mathclose{}
&& \text{(Gaussian log-likelihood)}\\
&= \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}}\right)\mathclose{} + \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right)\mathclose{}
+ \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{1}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}S\right)\mathclose{}
&& \text{(linearity of differentiation)}\\
&= 0 + \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right)\mathclose{}
+ \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{1}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}S\right)\mathclose{}
&& \text{(derivative of a constant)}\\
&= \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right)\mathclose{}
+ \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{1}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}S\right)\mathclose{}
&& \text{(drop the zero term)}\\
&= \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right)\mathclose{}
+ \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{1}{2}S {\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}\right)\mathclose{}
&& \text{(reorder the factors)}\\
&= -\frac{n}{2}\frac{\partial}{\partial \sigma^2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
- \frac{1}{2}S \frac{\partial}{\partial \sigma^2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}
&& \text{(constant multiple rule)}\\
&= -\frac{n}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}
- \frac{1}{2}S \frac{\partial}{\partial \sigma^2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}
&& \text{(derivative of $\log v$)}\\
&= -\frac{n}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}
- \frac{1}{2}S \mathopen{}\left(-{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-2}\right)\mathclose{}
&& \text{(power rule for $v^{-1}$)}\\
&= -\frac{n}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}
+ \frac{1}{2}S {\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-2}
&& \text{(multiply)}\\
&= -\frac{n}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-1}
+ \frac{1}{2}{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{-2}S
&& \text{(reorder the factors)}
\end{aligned}
\tag{4}$$

## 2.2 MLE of $\mu$

Setting $\frac{\partial}{\partial \mu}\ell= 0$:

$$\begin{aligned}
0 &= \frac{1}{\sigma^2}\mathopen{}\left(\sum_{i=1}^nx_i- n\mu\right)\mathclose{}
&& \text{(score for $\mu$)}\\
0 &= \sum_{i=1}^nx_i- n\mu
&& \text{(multiply both sides by $\sigma^2$)}\\
n\mu&= \sum_{i=1}^nx_i
&& \text{(add $n\mu$ to both sides)}\\
\mu&= \frac{1}{n}\sum_{i=1}^nx_i
&& \text{(divide by $n$)}\\
\mu&= \bar x
&& \text{(definition of $\bar x$)}
\end{aligned}$$

This solution does not depend on $\sigma^2$. [Differentiate](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) the [score](intro-MLEs.llms.md#def-score) for the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) once more:

$$\begin{aligned}
\frac{\partial^2 \ell}{\partial \mu^2}
&= \frac{\partial}{\partial \mu}\mathopen{}\left(\frac{1}{\sigma^2}\mathopen{}\left(\sum_{i=1}^nx_i- n\mu\right)\mathclose{}\right)\mathclose{}
&& \text{(differentiate the score for $\mu$)}\\
&= \frac{1}{\sigma^2}\frac{\partial}{\partial \mu}\mathopen{}\left(\sum_{i=1}^nx_i- n\mu\right)\mathclose{}
&& \text{(constant multiple rule)}\\
&= \frac{1}{\sigma^2}\mathopen{}\left(\frac{\partial}{\partial \mu}\sum_{i=1}^nx_i- \frac{\partial}{\partial \mu}\mathopen{}\left(n\mu\right)\mathclose{}\right)\mathclose{}
&& \text{(linearity of differentiation)}\\
&= \frac{1}{\sigma^2}\mathopen{}\left(0 - \frac{\partial}{\partial \mu}\mathopen{}\left(n\mu\right)\mathclose{}\right)\mathclose{}
&& \text{($\textstyle\sum_{i=1}^nx_i$ does not depend on $\mu$)}\\
&= \frac{1}{\sigma^2}\mathopen{}\left(0 - n\frac{\partial}{\partial \mu}\mu\right)\mathclose{}
&& \text{(constant multiple rule)}\\
&= \frac{1}{\sigma^2}\mathopen{}\left(0 - n\right)\mathclose{}
&& \text{(derivative of $\mu$ with respect to itself)}\\
&= \frac{1}{\sigma^2}\mathopen{}\left(-n\right)\mathclose{}
&& \text{(subtract)}\\
&= -\frac{n}{\sigma^2}
&& \text{(multiply)}\\
&< 0,
&& \text{($n > 0$ and $\sigma^2> 0$)}
\end{aligned}
\tag{5}$$

The [second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) is negative for every value of the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). So the [log-likelihood](intro-MLEs.llms.md#def-loglik) has its [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) over the mean at the [sample mean](exploratory-descriptive.llms.md#def-sample-mean):

$$\hat{\mu}= {\bar{x}}
\tag{6}$$

## 2.3 The profile log-likelihood

> **NOTE:**
>
> **Definition 1 (Profile log-likelihood)** Split a parameter vector into $(\psi, \lambda)$, and for each fixed value of $\psi$ let $\hat{\lambda}(\psi)$ maximize $\ell(\psi, \lambda)$ over $\lambda$. The **profile log-likelihood** of $\psi$ is
>
> $$\ell_p(\psi) \stackrel{\text{def}}{=}{\ell\mathopen{}\left(\psi, \hat{\lambda}(\psi)\right)\mathclose{}}.$$

> **NOTE:**
>
> **Example 6 (Profile log-likelihood of a Gaussian variance)** In the Gaussian model, $\hat{\mu}= \bar x$ maximizes $\ell$ over $\mu$ for every value of $\sigma^2$ ([Gaussian MLEs](#sec-gaussian-mle)), so the profile log-likelihood of $\sigma^2$ is
>
> $$\begin{aligned}
> \ell_p(\sigma^2)
> &= \ell(\bar x, \sigma^2)
> && \text{(definition of the profile log-likelihood)}\\
> &= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} - \frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
> - \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \bar x)^2
> && \text{(Gaussian log-likelihood at $\mu= \bar x$)}
> \end{aligned}$$

## 2.4 MLE of $\sigma^2$

Setting $\frac{\partial}{\partial \sigma^2}\ell= 0$:

$$\begin{aligned}
0 &= -\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}
+ \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(score for $\sigma^2$)}\\
\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}
&= \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(add $\tfrac{n}{2}(\sigma^2)^{-1}$)}\\
n\sigma^2&= \sum_{i=1}^n(x_i- \mu)^2
&& \text{(multiply both sides by $2(\sigma^2)^2$)}\\
\sigma^2&= \frac{1}{n}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(divide both sides by $n$)}
\end{aligned}$$

Substituting the maximizer $\mu= \bar x$, which does not depend on $\sigma^2$, maximizes the [profile log-likelihood](#def-profile-loglik) of [the Gaussian example](#exm-profile-loglik), and gives:

$$\hat{\sigma}^2_{\text{ML}} = \frac{1}{n}\sum_{i=1}^n(x_i- \bar x)^2$$

The profile log-likelihood, $\ell_p(\sigma^2) = -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} - \frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}} - \frac{n\hat{\sigma}^2_{\text{ML}}}{2\sigma^2}$, increases for $\sigma^2< \hat{\sigma}^2_{\text{ML}}$ and decreases for $\sigma^2> \hat{\sigma}^2_{\text{ML}}$, because its derivative, $\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\mathopen{}\left(\hat{\sigma}^2_{\text{ML}} - \sigma^2\right)\mathclose{}$, has the sign of $\hat{\sigma}^2_{\text{ML}} - \sigma^2$. So $(\bar x, \hat{\sigma}^2_{\text{ML}})$ is the global maximizer, provided the $x_i$ are not all equal.

> **NOTE:**
>
> *Remark 2* (Differentiating with respect to the variance or the precision). Differentiating with respect to $\sigma^2$ as a single variable, rather than with respect to $\sigma$, keeps the algebra short. Replacing $\sigma^2$ with the precision $\kappa\stackrel{\text{def}}{=}1/\sigma^2$ and differentiating with respect to $\kappa$ can be shorter still, because $\kappa$ enters the log-likelihood as $\frac{n}{2}\log\kappa- \frac{\kappa}{2}\sum_{i=1}^n(x_i- \mu)^2$. By the invariance of maximum likelihood estimates, $\hat{\kappa}_{\text{ML}} = 1/\hat{\sigma}^2_{\text{ML}}$.

> **NOTE:**
>
> *Remark 3* (The Gaussian variance MLE is biased). This MLE divides by $n$, so it is a biased estimator of $\sigma^2$ ([bias of the divide-by-](estimation.llms.md#exm-biased-variance-mle)$n$ estimator).

## 2.5 Second derivatives

The remaining [second derivatives](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) both come from the [score](intro-MLEs.llms.md#def-score) for $\sigma^2$. First, [differentiate](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) that score in $\sigma^2$:

$$\begin{aligned}
\frac{\partial^2 \ell}{\partial (\sigma^2)^2}
&= \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}
+ \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(differentiate the score for $\sigma^2$)}\\
&= \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}\right)\mathclose{}
+ \frac{\partial}{\partial \sigma^2}\mathopen{}\left(\frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(linearity of differentiation)}\\
&= \frac{\partial}{\partial \sigma^2}\mathopen{}\left(-\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}\right)\mathclose{}
+ \frac{\partial}{\partial \sigma^2}\mathopen{}\left(\frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 \mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\right)\mathclose{}
&& \text{(reorder the factors)}\\
&= -\frac{n}{2}\frac{\partial}{\partial \sigma^2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}
+ \frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 \frac{\partial}{\partial \sigma^2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}
&& \text{(constant multiple rule)}\\
&= -\frac{n}{2}\mathopen{}\left(-\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\right)\mathclose{}
+ \frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 \frac{\partial}{\partial \sigma^2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}
&& \text{(power rule for $v^{-1}$)}\\
&= -\frac{n}{2}\mathopen{}\left(-\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\right)\mathclose{}
+ \frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 \mathopen{}\left(-2\mathopen{}\left(\sigma^2\right)\mathclose{}^{-3}\right)\mathclose{}
&& \text{(power rule for $v^{-2}$)}\\
&= \frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2} - \sum_{i=1}^n(x_i- \mu)^2 \mathopen{}\left(\sigma^2\right)\mathclose{}^{-3}
&& \text{(multiply the constants)}\\
&= \frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2} - \mathopen{}\left(\sigma^2\right)\mathclose{}^{-3}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(reorder the factors)}
\end{aligned}
\tag{7}$$

Next, differentiate the score for $\sigma^2$ in $\mu$:

$$\begin{aligned}
\frac{\partial^2 \ell}{\partial \mu \partial \sigma^2}
&= \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}
+ \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(differentiate the score for $\sigma^2$)}\\
&= \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{n}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-1}\right)\mathclose{}
+ \frac{\partial}{\partial \mu}\mathopen{}\left(\frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(linearity of differentiation)}\\
&= 0 + \frac{\partial}{\partial \mu}\mathopen{}\left(\frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(derivative of a constant)}\\
&= \frac{\partial}{\partial \mu}\mathopen{}\left(\frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)^2\right)\mathclose{}
&& \text{(drop the zero term)}\\
&= \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\frac{\partial}{\partial \mu}\sum_{i=1}^n(x_i- \mu)^2
&& \text{(constant multiple rule)}\\
&= \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n\frac{\partial}{\partial \mu}(x_i- \mu)^2
&& \text{(derivative of a sum is the sum of derivatives)}\\
&= \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n-2(x_i- \mu)
&& \text{(chain-rule result from the score for $\mu$)}\\
&= \frac{1}{2}\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2} \cdot (-2) \sum_{i=1}^n(x_i- \mu)
&& \text{(factor the constant $-2$ out of the sum)}\\
&= -\mathopen{}\left(\sigma^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \mu)
&& \text{(multiply the constants)}
\end{aligned}
\tag{8}$$

At the MLE, $\sum_{i=1}^n(x_i- \bar x) = 0$ and $\sum_{i=1}^n(x_i- \bar x)^2 = n\hat{\sigma}^2$ (writing $\hat{\sigma}^2$ for $\hat{\sigma}^2_{\text{ML}}$), so:

$$\begin{aligned}
\left.{\frac{\partial^2 \ell}{\partial (\sigma^2)^2}}\right|_{\text{MLE}}
&= \frac{n}{2}\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2} - \mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-3}\sum_{i=1}^n(x_i- \bar x)^2
&& \text{(evaluate at $\mu= \bar x$, $\sigma^2= \hat{\sigma}^2$)}\\
&= \frac{n}{2}\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2} - \mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-3} n\hat{\sigma}^2
&& \text{(substitute $\textstyle\sum_{i=1}^n(x_i- \bar x)^2 = n\hat{\sigma}^2$)}\\
&= \frac{n}{2}\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2} - n\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-3}\hat{\sigma}^2
&& \text{(reorder the factors)}\\
&= \frac{n}{2}\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2} - n\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2}
&& \text{(cancel one factor of $\hat{\sigma}^2$)}\\
&= -\frac{n}{2}\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2}
&& \text{(combine like terms)}\\
\left.{\frac{\partial^2 \ell}{\partial \mu \partial \sigma^2}}\right|_{\text{MLE}}
&= -\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2}\sum_{i=1}^n(x_i- \bar x)
&& \text{(evaluate at $\mu= \bar x$, $\sigma^2= \hat{\sigma}^2$)}\\
&= -\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^{-2} \cdot 0
&& \text{(substitute $\textstyle\sum_{i=1}^n(x_i- \bar x) = 0$)}\\
&= 0
&& \text{(multiply by zero)}
\end{aligned}$$

## 2.6 Information matrix and standard errors

Collecting the second derivatives at the MLE, the [observed information](intro-MLEs.llms.md#def-oinf) is

$$I(\hat{\mu}, \hat{\sigma}^2) =
\begin{bmatrix}
\frac{n}{\hat{\sigma}^2} & 0 \\
0 & \frac{n}{2\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^2}
\end{bmatrix}
\tag{9}$$

Its diagonal entries are positive and its off-diagonal entries are zero, so it is positive definite, consistent with the MLE being a maximum. The inverse of a diagonal matrix inverts each diagonal entry, so:

$${\mathopen{}\left(I(\hat{\mu}, \hat{\sigma}^2)\right)\mathclose{}}^{-1} =
\begin{bmatrix}
\frac{\hat{\sigma}^2}{n} & 0 \\
0 & \frac{2\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}^2}{n}
\end{bmatrix}
\tag{10}$$

By [the asymptotic distribution of the MLE](intro-MLEs.llms.md#thm-dist-mle), the estimated standard errors are ${\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\mu}\right)\mathclose{}} = \hat{\sigma}/\sqrt{n}$ and ${\mathop{\widehat{\operatorname{SE}}}\nolimits\mathopen{}\left(\hat{\sigma}^2\right)\mathclose{}} = \hat{\sigma}^2\sqrt{2/n}$, and the two estimates are approximately uncorrelated in large samples.

See also [\[5, Example 7.2.12\]](#ref-CaseBerg01).

# 3 The two models side by side

[Table 1](#tbl-bernoulli-gaussian-mle) sets the same quantities for the two models side by side. From the [log-likelihood](intro-MLEs.llms.md#def-loglik) on, each entry links to its [derivation](https://morrison-lab.github.io/mcs/chapters/direct-proof.html#def-derivation). In both models, the [score](intro-MLEs.llms.md#def-score) for the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is $n$ times the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) of the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) from the mean, divided by the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of one [observation](exploratory-descriptive.llms.md#def-observation). So in both models the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of the mean is the sample mean. The last two entries for the [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) model are left for you to work out.

> **NOTE:**
>
> | Quantity | [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) model | [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) model |
> |:---|:---|:---|
> | Model for one [observation](exploratory-descriptive.llms.md#def-observation) | $Y_i\sim \operatorname{Ber}(\pi)$ | $X_i\sim {\operatorname{N}\mathopen{}\left(\mu, \sigma^2\right)\mathclose{}}$ |
> | [Mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) | $\pi$ | $\mu$ |
> | [Variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) | $\pi\cdot \mathopen{}\left(1 - \pi\right)\mathclose{}$ | $\sigma^2$ |
> | [Log-likelihood](intro-MLEs.llms.md#def-loglik) | ${s_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}}} {\operatorname{logit}\mathopen{}\left\{\pi\right\}\mathclose{}} + n{\operatorname{log}\mathopen{}\left\{1 - \pi\right\}\mathclose{}}$ | $-\frac{n}{2} {\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}} - \frac{1}{2\sigma^2} \sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2}$ |
> | [Score](intro-MLEs.llms.md#def-score) for the mean | $\frac{n\mathopen{}\left({\bar{y}}- \pi\right)\mathclose{}}{\pi\cdot \mathopen{}\left(1 - \pi\right)\mathclose{}}$ | $\frac{n\mathopen{}\left({\bar{x}}- \mu\right)\mathclose{}}{\sigma^2}$ |
> | Score for the variance | not a separate parameter | $-\frac{n}{2\sigma^2} + \frac{1}{2{\mathopen{}\left(\sigma^2\right)\mathclose{}}^{2}} \sum_{i=1}^n{\mathopen{}\left(x_i- \mu\right)\mathclose{}}^{2}$ |
> | [Maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of the mean | ${\bar{y}}$ | ${\bar{x}}$ |
> | Maximum likelihood estimate of the variance | not a separate parameter | $\frac{1}{n}\sum_{i=1}^n{\mathopen{}\left(x_i- {\bar{x}}\right)\mathclose{}}^{2}$ |
> | [Second derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-second-derivative) of the log-likelihood in the mean | $-n\mathopen{}\left(\frac{{\bar{y}}}{{\mathopen{}\left(\pi\right)\mathclose{}}^{2}} + \frac{1 - {\bar{y}}}{{\mathopen{}\left(1 - \pi\right)\mathclose{}}^{2}}\right)\mathclose{}$ | $-\frac{n}{\sigma^2}$ |
> | [Observed information](intro-MLEs.llms.md#def-oinf) about the mean, at the [estimate](estimation.llms.md#def-estimate) | (exercise) | $\frac{n}{\hat{\sigma}^2}$ |
> | [Estimated standard error](linear-regression-inference.llms.md#def-estimated-standard-error) of the estimated mean | (exercise) | $\frac{\hat{\sigma}}{\sqrt{n}}$ |
>
> Table 1: [Maximum likelihood](intro-MLEs.llms.md#def-mle) for a [sample](exploratory-descriptive.llms.md#def-sample) of $n$ [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) observations, under a Bernoulli and a Gaussian model.

# 4 Practice exercises

> **NOTE:**
>
> **Exercise 18 (Binomial likelihood (adapted from Dobson and Barnett [\[2\]](#ref-dobson4e), Chapter 3))** Let $Y \sim \text{Binomial}(n, \pi)$, so that
>
> $$\mathbb{p}(Y = y \mid \pi) = \binom{n}{y} \pi^y (1-\pi)^{n-y},
> \quad y \in \{0, 1, \ldots, n\}.$$
>
> Assume $0 < y < n$ so the MLE lies in the interior of $(0, 1)$.
>
> **(a)** Write the log-likelihood $\ell(\pi; y)$ for a single observation $y$.
>
> **(b)** Derive the score function $\ell'(\pi; y) \stackrel{\text{def}}{=}\frac{\partial}{\partial \pi}\ell(\pi; y)$.
>
> **(c)** Set the score equal to zero and solve for $\hat{\pi}_{ML}$. Confirm that $\hat{\pi}_{ML} = y/n$.
>
> **(d)** Compute the second derivative $\ell''(\pi; y)$ and verify that it is negative, confirming a maximum.

> **NOTE:**
>
> *Solution 18*. **(a)**
>
> $$\begin{aligned}
> \ell(\pi; y)
> &= {\operatorname{log}\mathopen{}\left\{\binom{n}{y} \pi^y (1-\pi)^{n-y}\right\}\mathclose{}}
> && \text{(log of the binomial PMF)}
> \\
> &= {\operatorname{log}\mathopen{}\left\{\binom{n}{y}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{\pi^y\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{(1-\pi)^{n-y}\right\}\mathclose{}}
> && \text{(log of a product)}
> \\
> &= {\operatorname{log}\mathopen{}\left\{\binom{n}{y}\right\}\mathclose{}} + y{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + (n-y){\operatorname{log}\mathopen{}\left\{1-\pi\right\}\mathclose{}}
> && \text{(log of a power)}
> \end{aligned}$$
>
> The first term does not depend on $\pi$, so it drops out of every derivative with respect to $\pi$.
>
> **(b)**
>
> $$\begin{aligned}
> \ell'(\pi; y)
> &= \frac{\partial}{\partial \pi}\mathopen{}\left[{\operatorname{log}\mathopen{}\left\{\binom{n}{y}\right\}\mathclose{}} + y{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + (n-y){\operatorname{log}\mathopen{}\left\{1-\pi\right\}\mathclose{}}\right]\mathclose{}
> && \text{(log-likelihood from (a))}
> \\
> &= \frac{\partial}{\partial \pi}{\operatorname{log}\mathopen{}\left\{\binom{n}{y}\right\}\mathclose{}} + \frac{\partial}{\partial \pi}\mathopen{}\left[y{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}}\right]\mathclose{} + \frac{\partial}{\partial \pi}\mathopen{}\left[(n-y){\operatorname{log}\mathopen{}\left\{1-\pi\right\}\mathclose{}}\right]\mathclose{}
> && \text{(linearity of differentiation)}
> \\
> &= 0 + \frac{\partial}{\partial \pi}\mathopen{}\left[y{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}}\right]\mathclose{} + \frac{\partial}{\partial \pi}\mathopen{}\left[(n-y){\operatorname{log}\mathopen{}\left\{1-\pi\right\}\mathclose{}}\right]\mathclose{}
> && \text{(derivative of a constant)}
> \\
> &= \frac{\partial}{\partial \pi}\mathopen{}\left[y{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}}\right]\mathclose{} + \frac{\partial}{\partial \pi}\mathopen{}\left[(n-y){\operatorname{log}\mathopen{}\left\{1-\pi\right\}\mathclose{}}\right]\mathclose{}
> && \text{(drop the zero term)}
> \\
> &= y\frac{\partial}{\partial \pi}{\operatorname{log}\mathopen{}\left\{\pi\right\}\mathclose{}} + (n-y)\frac{\partial}{\partial \pi}{\operatorname{log}\mathopen{}\left\{1-\pi\right\}\mathclose{}}
> && \text{(constant multiple rule)}
> \\
> &= y\frac{1}{\pi} + (n-y)\frac{\partial}{\partial \pi}{\operatorname{log}\mathopen{}\left\{1-\pi\right\}\mathclose{}}
> && \text{(derivative of $\log$)}
> \\
> &= y\frac{1}{\pi} + (n-y)\frac{1}{1-\pi}\frac{\partial}{\partial \pi}(1-\pi)
> && \text{(chain rule)}
> \end{aligned}$$
>
> The inner derivative is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \pi}(1-\pi)
> &= \frac{\partial}{\partial \pi} 1 - \frac{\partial}{\partial \pi} \pi
> && \text{(linearity of differentiation)}
> \\
> &= 0 - \frac{\partial}{\partial \pi} \pi
> && \text{(derivative of a constant)}
> \\
> &= 0 - 1
> && \text{(derivative of $\pi$ with respect to itself)}
> \\
> &= -1
> && \text{(subtract)}
> \end{aligned}$$
>
> Substituting the inner derivative back in:
>
> $$\begin{aligned}
> \ell'(\pi; y)
> &= y\frac{1}{\pi} + (n-y)\frac{1}{1-\pi}(-1)
> && \text{(inner derivative is $-1$)}
> \\
> &= y\frac{1}{\pi} - (n-y)\frac{1}{1-\pi}
> && \text{(multiply by $-1$)}
> \\
> &= \frac{y}{\pi} - \frac{n-y}{1-\pi}
> && \text{(multiply)}
> \\
> &= \frac{y(1-\pi)}{\pi(1-\pi)} - \frac{(n-y)\pi}{\pi(1-\pi)}
> && \text{(write both terms over the common denominator)}
> \\
> &= \frac{y(1-\pi) - (n-y)\pi}{\pi(1-\pi)}
> && \text{(combine the fractions)}
> \\
> &= \frac{y - y\pi- n\pi+ y\pi}{\pi(1-\pi)}
> && \text{(expand the numerator)}
> \\
> &= \frac{y - n\pi}{\pi(1-\pi)}
> && \text{(cancel $y\pi$)}
> \end{aligned}$$
>
> **(c)**
>
> Setting $\ell'(\pi; y) = 0$:
>
> $$\begin{aligned}
> 0 &= \frac{y - n\pi}{\pi(1-\pi)}
> && \text{(score from (b))}
> \\
> 0 &= y - n\pi
> && \text{(multiply both sides by $\pi(1-\pi)$)}
> \\
> y &= n\pi
> && \text{(add $n\pi$ to both sides)}
> \\
> \hat{\pi}_{ML} &= \frac{y}{n}
> && \text{(divide both sides by $n$)}
> \end{aligned}$$
>
> **(d)**
>
> $$\begin{aligned}
> \ell''(\pi; y)
> &= \frac{\partial}{\partial \pi}\mathopen{}\left[\frac{y}{\pi} - \frac{n-y}{1-\pi}\right]\mathclose{}
> && \text{(score from (b))}
> \\
> &= \frac{\partial}{\partial \pi}\mathopen{}\left[y\pi^{-1} - (n-y)(1-\pi)^{-1}\right]\mathclose{}
> && \text{(write the fractions as negative powers)}
> \\
> &= \frac{\partial}{\partial \pi}\mathopen{}\left[y\pi^{-1}\right]\mathclose{} - \frac{\partial}{\partial \pi}\mathopen{}\left[(n-y)(1-\pi)^{-1}\right]\mathclose{}
> && \text{(linearity of differentiation)}
> \\
> &= y\frac{\partial}{\partial \pi}\pi^{-1} - (n-y)\frac{\partial}{\partial \pi}(1-\pi)^{-1}
> && \text{(constant multiple rule)}
> \\
> &= y\mathopen{}\left(-\pi^{-2}\right)\mathclose{} - (n-y)\frac{\partial}{\partial \pi}(1-\pi)^{-1}
> && \text{(power rule)}
> \\
> &= y\mathopen{}\left(-\pi^{-2}\right)\mathclose{} - (n-y)\mathopen{}\left(-(1-\pi)^{-2}\right)\mathclose{}\frac{\partial}{\partial \pi}(1-\pi)
> && \text{(chain rule, outer function $u^{-1}$)}
> \\
> &= y\mathopen{}\left(-\pi^{-2}\right)\mathclose{} - (n-y)\mathopen{}\left(-(1-\pi)^{-2}\right)\mathclose{}(-1)
> && \text{(inner derivative from (b) is $-1$)}
> \\
> &= -y\pi^{-2} - (n-y)(1-\pi)^{-2}
> && \text{(multiply)}
> \\
> &= -\frac{y}{\pi^2} - \frac{n-y}{(1-\pi)^2}
> && \text{(write the negative powers as fractions)}
> \end{aligned}$$
>
> Since $y \geq 0$, $n - y \geq 0$, and $y$ and $n - y$ are not both zero, $\ell''(\pi; y) < 0$ for every $\pi\in (0,1)$. So $\ell$ is strictly concave, and its critical point $\hat{\pi}_{ML} = y/n$ is its global maximum.

> **NOTE:**
>
> **Exercise 19 (Gaussian likelihood (adapted from Kleinbaum et al. [\[6\]](#ref-kleinbaum2014applied), Chapter 21))** Let $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{N}(\mu, \sigma^2)$.
>
> State the [likelihood](intro-MLEs.llms.md#def-lik) $\mathcal{L}(\mu, \sigma^2; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ for the observed data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}= (x_1, \ldots, x_n)$.

> **NOTE:**
>
> *Solution 19*.
>
> The [likelihood](intro-MLEs.llms.md#def-lik) is:
>
> $$\begin{aligned}
> \mathcal{L}(\mu, \sigma^2; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \prod_{i=1}^n(2\pi\sigma^2)^{-1/2}
>   {\operatorname{exp}\mathopen{}\left\{-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}
> \\ &\quad \text{(likelihood of an $\operatorname{iid}$ sample)}
> \\
> &= \mathopen{}\left(\prod_{i=1}^n(2\pi\sigma^2)^{-1/2}\right)\mathclose{}
>   \mathopen{}\left(\prod_{i=1}^n{\operatorname{exp}\mathopen{}\left\{-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}\right)\mathclose{}
> \\ &\quad \text{(regroup the factors of the product)}
> \\
> &= (2\pi\sigma^2)^{-n/2}
>   \prod_{i=1}^n{\operatorname{exp}\mathopen{}\left\{-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}
> \\ &\quad \text{(product of $n$ copies of a power)}
> \\
> &= (2\pi\sigma^2)^{-n/2}
>   {\operatorname{exp}\mathopen{}\left\{\sum_{i=1}^n-\frac{(x_i- \mu)^2}{2\sigma^2}\right\}\mathclose{}}
> \\ &\quad \text{(product of exponentials)}
> \\
> &= (2\pi\sigma^2)^{-n/2}
>   {\operatorname{exp}\mathopen{}\left\{-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i-\mu)^2\right\}\mathclose{}}
> \\ &\quad \text{(factor the constant out of the sum)}
> \end{aligned}
> \tag{11}$$

> **NOTE:**
>
> **Exercise 20 (Gaussian log-likelihood)** [Exercise 19](#exr-prac-gauss-iid-lik) describes the [sample](exploratory-descriptive.llms.md#def-sample).
>
> Express the [log-likelihood](intro-MLEs.llms.md#def-loglik) $\ell(\mu, \sigma^2; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ in simplified form, as the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of a term that depends on the [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) only through $n$ and a term that depends on the observed values only through $\sum_{i=1}^n(x_i- \mu)^2$.

> **NOTE:**
>
> *Solution 20*.
>
> The [log-likelihood](intro-MLEs.llms.md#def-loglik) is:
>
> $$\begin{aligned}
> \ell(\mu, \sigma^2; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= {\operatorname{log}\mathopen{}\left\{\mathcal{L}(\mu, \sigma^2; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})\right\}\mathclose{}}
> \\ &\quad \text{(definition of the log-likelihood)}
> \\
> &= {\operatorname{log}\mathopen{}\left\{(2\pi\sigma^2)^{-n/2}
>   {\operatorname{exp}\mathopen{}\left\{-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i-\mu)^2\right\}\mathclose{}}\right\}\mathclose{}}
> \\ &\quad \text{(}\href{#eq-prac-gauss-iid-lik}{\text{Equation~11}}\text{)}
> \\
> &= {\operatorname{log}\mathopen{}\left\{(2\pi\sigma^2)^{-n/2}\right\}\mathclose{}}
>   + {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i-\mu)^2\right\}\mathclose{}}\right\}\mathclose{}}
> \\ &\quad \text{(log of a product)}
> \\
> &= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
>   + {\operatorname{log}\mathopen{}\left\{{\operatorname{exp}\mathopen{}\left\{-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i-\mu)^2\right\}\mathclose{}}\right\}\mathclose{}}
> \\ &\quad \text{(log of a power)}
> \\
> &= -\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
>    - \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2
> \\ &\quad \text{($\operatorname{log}$ undoes $\operatorname{exp}$)}
> \end{aligned}
> \tag{12}$$

> **NOTE:**
>
> **Exercise 21 (Maximum likelihood estimate of a Gaussian mean)** [Exercise 19](#exr-prac-gauss-iid-lik) describes the [sample](exploratory-descriptive.llms.md#def-sample).
>
> Derive the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) $\hat{\mu}_{ML}$ of $\mu$ from the [log-likelihood](intro-MLEs.llms.md#def-loglik) in [Equation 12](#eq-prac-gauss-iid-loglik).

> **NOTE:**
>
> *Solution 21*.
>
> The [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [log-likelihood](intro-MLEs.llms.md#def-loglik) with respect to $\mu$ is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mu}\ell
> &= \frac{\partial}{\partial \mu}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
>    - \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(}\href{#eq-prac-gauss-iid-loglik}{\text{Equation~12}}\text{)}
> \\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}\right]\mathclose{}
>    + \frac{\partial}{\partial \mu}\mathopen{}\left[-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(linearity of differentiation)}
> \\
> &= 0 + \frac{\partial}{\partial \mu}\mathopen{}\left[-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(derivative of a constant)}
> \\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left[-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(drop the zero term)}
> \\
> &= -\frac{1}{2\sigma^2}\frac{\partial}{\partial \mu}\sum_{i=1}^n(x_i- \mu)^2
> \\ &\quad \text{(constant multiple rule)}
> \\
> &= -\frac{1}{2\sigma^2}\sum_{i=1}^n\frac{\partial}{\partial \mu}(x_i- \mu)^2
> \\ &\quad \text{(derivative of a sum is the sum of derivatives)}
> \\
> &= -\frac{1}{2\sigma^2}\sum_{i=1}^n2(x_i- \mu)\frac{\partial}{\partial \mu}(x_i- \mu)
> \\ &\quad \text{(chain rule, outer function $u^2$)}
> \end{aligned}
> \tag{13}$$
>
> The inner derivative is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mu}(x_i- \mu)
> &= \frac{\partial}{\partial \mu} x_i- \frac{\partial}{\partial \mu} \mu
> && \text{(linearity of differentiation)}
> \\
> &= 0 - \frac{\partial}{\partial \mu} \mu
> && \text{($x_i$ does not depend on $\mu$)}
> \\
> &= 0 - 1
> && \text{(derivative of $\mu$ with respect to itself)}
> \\
> &= -1
> && \text{(subtract)}
> \end{aligned}
> \tag{14}$$
>
> Substituting the inner derivative back in:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \mu}\ell
> &= -\frac{1}{2\sigma^2}\sum_{i=1}^n2(x_i- \mu) \cdot (-1)
> && \text{(inner derivative is $-1$)}
> \\
> &= -\frac{1}{2\sigma^2}\sum_{i=1}^n-2(x_i- \mu)
> && \text{(multiply)}
> \\
> &= -\frac{1}{2\sigma^2} \cdot (-2) \sum_{i=1}^n(x_i- \mu)
> && \text{(factor the constant $-2$ out of the sum)}
> \\
> &= \frac{1}{\sigma^2}\sum_{i=1}^n(x_i- \mu)
> && \text{(multiply the constants)}
> \\
> &= \frac{1}{\sigma^2}\mathopen{}\left(\sum_{i=1}^nx_i- \sum_{i=1}^n\mu\right)\mathclose{}
> && \text{(distribute the sum over the terms)}
> \\
> &= \frac{1}{\sigma^2}\mathopen{}\left(\sum_{i=1}^nx_i- n\mu\right)\mathclose{}
> && \text{(sum of $n$ copies of $\mu$)}
> \end{aligned}
> \tag{15}$$
>
> Setting this derivative to zero:
>
> $$\begin{aligned}
> 0
> &= \frac{1}{\sigma^2}\mathopen{}\left(\sum_{i=1}^nx_i- n\hat{\mu}_{ML}\right)\mathclose{}
> && \text{(set the derivative to zero)}
> \\
> 0
> &= \sum_{i=1}^nx_i- n\hat{\mu}_{ML}
> && \text{(multiply both sides by $\sigma^2$)}
> \\
> n\hat{\mu}_{ML}
> &= \sum_{i=1}^nx_i
> && \text{(add $n\hat{\mu}_{ML}$ to both sides)}
> \\
> \hat{\mu}_{ML}
> &= \frac{1}{n}\sum_{i=1}^nx_i
> && \text{(divide both sides by $n$)}
> \\
> &= {\bar{x}}
> && \text{(definition of the sample mean)}
> \end{aligned}
> \tag{16}$$
>
> The derivative in [Equation 15](#eq-prac-gauss-mean-score) is positive when $\mu< {\bar{x}}$ and negative when $\mu> {\bar{x}}$, so the log-likelihood has its [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum) at $\hat{\mu}_{ML} = {\bar{x}}$. This maximum is at the same place for every value of $\sigma^2$.

> **NOTE:**
>
> **Exercise 22 (Maximum likelihood estimate of a Gaussian variance)** [Exercise 19](#exr-prac-gauss-iid-lik) describes the [sample](exploratory-descriptive.llms.md#def-sample).
>
> Derive the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) $\hat{\sigma}^2_{ML}$ of $\sigma^2$ from the [log-likelihood](intro-MLEs.llms.md#def-loglik) in [Equation 12](#eq-prac-gauss-iid-loglik) and the [estimate](estimation.llms.md#def-estimate) $\hat{\mu}_{ML} = {\bar{x}}$ from [Equation 16](#eq-prac-gauss-mean-mle).

> **NOTE:**
>
> *Solution 22*.
>
> The [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [log-likelihood](intro-MLEs.llms.md#def-loglik) with respect to $\sigma^2$ is:
>
> $$\begin{aligned}
> \frac{\partial}{\partial \sigma^2}\ell
> &= \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\sigma^2\right\}\mathclose{}}
>    - \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(}\href{#eq-prac-gauss-iid-loglik}{\text{Equation~12}}\text{)}
> \\
> &= \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}\mathopen{}\left({\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right)\mathclose{}
>    - \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(log of a product)}
> \\
> &= \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} - \frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
>    - \frac{1}{2\sigma^2}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(distribute $-\tfrac{n}{2}$)}
> \\
> &= \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}} - \frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
>    - \frac{1}{2}(\sigma^2)^{-1}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(write $\tfrac{1}{2\sigma^2}$ as $\tfrac{1}{2}(\sigma^2)^{-1}$)}
> \\
> &= \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{2\pi\right\}\mathclose{}}\right]\mathclose{}
>    + \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right]\mathclose{}
> \\ &\quad
>    + \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{1}{2}(\sigma^2)^{-1}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(linearity of differentiation)}
> \\
> &= 0 + \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right]\mathclose{}
>    + \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{1}{2}(\sigma^2)^{-1}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(derivative of a constant)}
> \\
> &= \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right]\mathclose{}
>    + \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{1}{2}(\sigma^2)^{-1}\sum_{i=1}^n(x_i- \mu)^2\right]\mathclose{}
> \\ &\quad \text{(drop the zero term)}
> \\
> &= \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{n}{2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}\right]\mathclose{}
>    + \frac{\partial}{\partial \sigma^2}\mathopen{}\left[-\frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 (\sigma^2)^{-1}\right]\mathclose{}
> \\ &\quad \text{(reorder the factors)}
> \\
> &= -\frac{n}{2}\frac{\partial}{\partial \sigma^2}{\operatorname{log}\mathopen{}\left\{\sigma^2\right\}\mathclose{}}
>    - \frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 \frac{\partial}{\partial \sigma^2}(\sigma^2)^{-1}
> \\ &\quad \text{(constant multiple rule)}
> \\
> &= -\frac{n}{2}(\sigma^2)^{-1}
>    - \frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 \frac{\partial}{\partial \sigma^2}(\sigma^2)^{-1}
> \\ &\quad \text{(derivative of $\log$)}
> \\
> &= -\frac{n}{2}(\sigma^2)^{-1}
>    - \frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 \mathopen{}\left(-(\sigma^2)^{-2}\right)\mathclose{}
> \\ &\quad \text{(power rule)}
> \\
> &= -\frac{n}{2}(\sigma^2)^{-1}
>    + \frac{1}{2}\sum_{i=1}^n(x_i- \mu)^2 (\sigma^2)^{-2}
> \\ &\quad \text{(multiply)}
> \\
> &= -\frac{n}{2}(\sigma^2)^{-1}
>    + \frac{1}{2}(\sigma^2)^{-2}\sum_{i=1}^n(x_i- \mu)^2
> \\ &\quad \text{(reorder the factors)}
> \end{aligned}
> \tag{17}$$
>
> Setting this derivative to zero and solving for $\sigma^2$:
>
> $$\begin{aligned}
> 0
> &= -\frac{n}{2}(\sigma^2)^{-1} + \frac{1}{2}(\sigma^2)^{-2}\sum_{i=1}^n(x_i- \mu)^2
> && \text{(set to zero)}
> \\
> \frac{n}{2}(\sigma^2)^{-1}
> &= \frac{1}{2}(\sigma^2)^{-2}\sum_{i=1}^n(x_i- \mu)^2
> && \text{(add $\tfrac{n}{2}(\sigma^2)^{-1}$)}
> \\
> n(\sigma^2)^{-1}(\sigma^2)^2
> &= (\sigma^2)^{-2}(\sigma^2)^2\sum_{i=1}^n(x_i- \mu)^2
> && \text{(multiply by $2(\sigma^2)^2$)}
> \\
> n\sigma^2
> &= (\sigma^2)^{-2}(\sigma^2)^2\sum_{i=1}^n(x_i- \mu)^2
> && \text{($(\sigma^2)^{-1}(\sigma^2)^2 = \sigma^2$)}
> \\
> n\sigma^2
> &= \sum_{i=1}^n(x_i- \mu)^2
> && \text{($(\sigma^2)^{-2}(\sigma^2)^2 = 1$)}
> \\
> \sigma^2
> &= \frac{1}{n}\sum_{i=1}^n(x_i- \mu)^2
> && \text{(divide by $n$)}
> \end{aligned}
> \tag{18}$$
>
> This solution holds for each fixed value of $\mu$. The log-likelihood is largest at $\mu= \hat{\mu}_{ML}$ for every value of $\sigma^2$, since the [estimate](estimation.llms.md#def-estimate) in [Equation 16](#eq-prac-gauss-mean-mle) does not depend on it. Substituting $\hat{\mu}_{ML} = {\bar{x}}$:
>
> $$\hat{\sigma}^2_{ML} = \frac{1}{n}\sum_{i=1}^n(x_i- {\bar{x}})^2
> \tag{19}$$
>
> When the [observed values](https://morrison-lab.github.io/pds/random-variables.html#def-realization) are not all equal, the derivative in [Equation 17](#eq-prac-gauss-variance-score) is positive for every $\sigma^2$ below the solution and negative for every $\sigma^2$ above the solution, so the solution is a [maximum](https://morrison-lab.github.io/mds/algebra-basics.html#def-maximum).
>
> This [maximum likelihood](intro-MLEs.llms.md#def-mle) [estimator](estimation.llms.md#def-estimator) of $\sigma^2$ is [biased](estimation.llms.md#def-bias), as [Example: A biased estimator of the variance](estimation.llms.md#exm-biased-variance-mle) shows. The [unbiased](estimation.llms.md#def-unbiased) [sample variance](exploratory-descriptive.llms.md#def-sample-variance) divides by $n-1$.

> **NOTE:**
>
> **Exercise 23 (Score at the MLE (adapted from Dobson and Barnett [\[2\]](#ref-dobson4e), Chapter 3))** Let $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$.
>
> **(a)** Write the log-likelihood $\ell({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.
>
> **(b)** Derive the score function $\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.
>
> **(c)** Find the MLE $\hat{\lambda}_{ML}$, and evaluate the score at the MLE.
>
> **(d)** Provide an intuitive interpretation of the value of the score at $\hat{\lambda}_{ML}$.

> **NOTE:**
>
> *Solution 23*. **(a)**
>
> $$\begin{aligned}
> \ell({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= {\operatorname{log}\mathopen{}\left\{\prod_{i=1}^n\frac{{\lambda}^{x_i} e^{-{\lambda}}}{x_i!}\right\}\mathclose{}}
> && \text{(log of the likelihood of an $\operatorname{iid}$ sample)}
> \\
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{\frac{{\lambda}^{x_i} e^{-{\lambda}}}{x_i!}\right\}\mathclose{}}
> && \text{(log of a product)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{\lambda}^{x_i} e^{-{\lambda}}\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a quotient)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{{\lambda}^{x_i}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{e^{-{\lambda}}\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a product)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left(x_i{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{e^{-{\lambda}}\right\}\mathclose{}} - {\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a power)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left(x_i{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - {\lambda}- {\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right)\mathclose{}
> && \text{($\operatorname{log}$ undoes $\operatorname{exp}$)}
> \\
> &= \sum_{i=1}^nx_i{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - \sum_{i=1}^n{\lambda}- \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}
> && \text{(distribute the sum over the terms)}
> \\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - \sum_{i=1}^n{\lambda}- \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}
> && \text{(factor ${\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}$ out of the first sum)}
> \\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - n{\lambda}- \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}
> && \text{(sum of $n$ copies of ${\lambda}$)}
> \end{aligned}$$
>
> **(b)**
>
> $$\begin{aligned}
> \ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[\mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - n{\lambda}- \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right]\mathclose{}
> && \text{(log-likelihood from (a))}
> \\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[\mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}\right]\mathclose{} - \frac{\partial}{\partial {\lambda}}\mathopen{}\left[n{\lambda}\right]\mathclose{}
>    - \frac{\partial}{\partial {\lambda}}\mathopen{}\left[\sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{x_i!\right\}\mathclose{}}\right]\mathclose{}
> && \text{(linearity of differentiation)}
> \\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[\mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}\right]\mathclose{} - \frac{\partial}{\partial {\lambda}}\mathopen{}\left[n{\lambda}\right]\mathclose{} - 0
> && \text{(derivative of a constant)}
> \\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[\mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}}\right]\mathclose{} - \frac{\partial}{\partial {\lambda}}\mathopen{}\left[n{\lambda}\right]\mathclose{}
> && \text{(drop the zero term)}
> \\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}\frac{\partial}{\partial {\lambda}}{\operatorname{log}\mathopen{}\left\{{\lambda}\right\}\mathclose{}} - n\frac{\partial}{\partial {\lambda}}{\lambda}
> && \text{(constant multiple rule)}
> \\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\lambda}^{-1} - n\frac{\partial}{\partial {\lambda}}{\lambda}
> && \text{(derivative of $\log$)}
> \\
> &= \mathopen{}\left(\sum_{i=1}^nx_i\right)\mathclose{}{\lambda}^{-1} - n
> && \text{(derivative of ${\lambda}$ with respect to itself)}
> \\
> &= \frac{\sum_{i=1}^nx_i}{{\lambda}} - n
> && \text{(write the negative power as a fraction)}
> \\
> &= \frac{n{\bar{x}}}{{\lambda}} - n
> && \text{($\textstyle\sum_{i=1}^nx_i= n{\bar{x}}$)}
> \end{aligned}$$
>
> **(c)**
>
> The MLE solves $\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = 0$, so evaluating the score there afterwards is a check on the algebra. Setting $\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = 0$:
>
> $$\begin{aligned}
> 0 &= \frac{n{\bar{x}}}{{\lambda}} - n
> && \text{(score from (b))}
> \\
> \frac{n{\bar{x}}}{{\lambda}} &= n
> && \text{(add $n$ to both sides)}
> \\
> n{\bar{x}}&= n{\lambda}
> && \text{(multiply both sides by ${\lambda}$)}
> \\
> \hat{\lambda}_{ML} &= {\bar{x}}
> && \text{(divide both sides by $n$)}
> \end{aligned}$$
>
> If ${\bar{x}}> 0$ (equivalently, at least one $x_i> 0$), then
>
> $$\begin{aligned}
> \ell'({\bar{x}}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{n{\bar{x}}}{{\bar{x}}} - n
> && \text{(score from (b) at ${\lambda}= {\bar{x}}$)}
> \\
> &= n - n
> && \text{(cancel ${\bar{x}}$, since ${\bar{x}}> 0$)}
> \\
> &= 0
> && \text{(subtract)}
> \end{aligned}$$
>
> If instead all $x_i= 0$, then ${\bar{x}}= 0$ and $\hat{\lambda}_{ML} = 0$ is a boundary value. In that case, the score formula $\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = \frac{n{\bar{x}}}{{\lambda}} - n$ is not defined at ${\lambda}= 0$, so the usual interior verification $\ell'(\hat{\lambda}_{ML}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = 0$ does not apply.
>
> **(d)**
>
> The score measures the rate of change of the log-likelihood. When it equals zero, increasing or decreasing ${\lambda}$ slightly would not improve the fit; we are at a “flat” point. Intuitively, $\hat{\lambda}_{ML} = {\bar{x}}$ is the value of ${\lambda}$ that makes the expected count per observation (${\lambda}$) exactly equal to the observed sample average count (${\bar{x}}$).

> **NOTE:**
>
> **Exercise 24 (Standard error of an MLE (adapted from Dobson and Barnett [\[2\]](#ref-dobson4e), Chapter 5))** Let $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \operatorname{Pois}({\lambda})$.
>
> **(a)** Derive the Hessian $\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = \frac{\partial}{\partial [}2]{{\lambda}}\ell({\lambda};\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.
>
> **(b)** Derive the observed information $I({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = -\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.
>
> **(c)** Evaluate $I(\hat{\lambda}_{ML}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.
>
> **(d)** Give an approximate 95% confidence interval for ${\lambda}$ using the asymptotic normal distribution of the MLE.

> **NOTE:**
>
> *Solution 24*. **(a)**
>
> From [Exercise 23](#exr-prac-score-zero), $\ell'({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = \frac{n{\bar{x}}}{{\lambda}} - n$.
>
> $$\begin{aligned}
> \ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[\frac{n{\bar{x}}}{{\lambda}} - n\right]\mathclose{}
> && \text{(Poisson score)}
> \\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[n{\bar{x}}{\lambda}^{-1} - n\right]\mathclose{}
> && \text{(write $\tfrac{n{\bar{x}}}{{\lambda}}$ as $n{\bar{x}}{\lambda}^{-1}$)}
> \\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[n{\bar{x}}{\lambda}^{-1}\right]\mathclose{} - \frac{\partial}{\partial {\lambda}} n
> && \text{(linearity of differentiation)}
> \\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[n{\bar{x}}{\lambda}^{-1}\right]\mathclose{} - 0
> && \text{(derivative of a constant)}
> \\
> &= \frac{\partial}{\partial {\lambda}}\mathopen{}\left[n{\bar{x}}{\lambda}^{-1}\right]\mathclose{}
> && \text{(drop the zero term)}
> \\
> &= n{\bar{x}}\frac{\partial}{\partial {\lambda}}{\lambda}^{-1}
> && \text{(constant multiple rule)}
> \\
> &= n{\bar{x}}\mathopen{}\left(-{\lambda}^{-2}\right)\mathclose{}
> && \text{(power rule)}
> \\
> &= -n{\bar{x}}{\lambda}^{-2}
> && \text{(multiply)}
> \\
> &= -\frac{n{\bar{x}}}{{\lambda}^2}
> && \text{(write the negative power as a fraction)}
> \end{aligned}$$
>
> **(b)**
>
> $$\begin{aligned}
> I({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= -\ell''({\lambda}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> && \text{(observed information is the negative Hessian)}
> \\
> &= -\mathopen{}\left(-\frac{n{\bar{x}}}{{\lambda}^2}\right)\mathclose{}
> && \text{(Hessian from (a))}
> \\
> &= \frac{n{\bar{x}}}{{\lambda}^2}
> && \text{(two negatives make a positive)}
> \end{aligned}$$
>
> **(c)**
>
> Assuming ${\bar{x}}> 0$ (i.e., at least one $x_i> 0$), substituting $\hat{\lambda}_{ML} = {\bar{x}}$:
>
> $$\begin{aligned}
> I(\hat{\lambda}_{ML}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{n{\bar{x}}}{{\bar{x}}^2}
> && \text{(observed information at ${\lambda}= {\bar{x}}$)}
> \\
> &= \frac{n}{{\bar{x}}}
> && \text{(cancel one factor of ${\bar{x}}$)}
> \end{aligned}$$
>
> **(d)**
>
> By the asymptotic theory of MLEs:
>
> $$\hat{\lambda}_{ML}
> \;\dot\sim\;
> \operatorname{N}\!\mathopen{}\left({\lambda},\; {\mathopen{}\left(\mathcal{I}({\lambda})\right)\mathclose{}}^{-1}\right)\mathclose{}$$
>
> We estimate this asymptotic variance using the observed information evaluated at the MLE. Since $I(\hat{\lambda}_{ML};\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})^{-1} = {\bar{x}}/n$:
>
> $${\operatorname{SE}\mathopen{}\left(\hat{\lambda}_{ML}\right)\mathclose{}} \approx \sqrt{\frac{{\bar{x}}}{n}}$$
>
> An approximate 95% CI for ${\lambda}$ is:
>
> $$\hat{\lambda}_{ML} \pm 1.96 \times \sqrt{\frac{{\bar{x}}}{n}}
> = {\bar{x}}\pm 1.96\sqrt{\frac{{\bar{x}}}{n}}$$

> **NOTE:**
>
> **Exercise 25 (Exponential MLE (adapted from Dobson and Barnett [\[2\]](#ref-dobson4e), Chapter 3))** Let $X_1, \ldots, X_n \ \sim_{\operatorname{iid}}\ \text{Exponential}(\mu)$, so that $$\mathbb{p}(X = x \mid \mu) = \frac{1}{\mu} e^{-x/\mu},
> \quad x > 0, \quad \mu> 0.$$
>
> Write the [log-likelihood](intro-MLEs.llms.md#def-loglik) $\ell(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ for the observed data $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}= (x_1, \ldots, x_n)$.

> **NOTE:**
>
> *Solution 25*. $$\begin{aligned}
> \ell(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= {\operatorname{log}\mathopen{}\left\{\prod_{i=1}^n\frac{1}{\mu} e^{-x_i/\mu}\right\}\mathclose{}}
> && \text{(log of the likelihood of an $\operatorname{iid}$ sample)}
> \\
> &= \sum_{i=1}^n{\operatorname{log}\mathopen{}\left\{\frac{1}{\mu} e^{-x_i/\mu}\right\}\mathclose{}}
> && \text{(log of a product)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left({\operatorname{log}\mathopen{}\left\{\frac{1}{\mu}\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{e^{-x_i/\mu}\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a product)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} + {\operatorname{log}\mathopen{}\left\{e^{-x_i/\mu}\right\}\mathclose{}}\right)\mathclose{}
> && \text{(log of a reciprocal)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - \frac{x_i}{\mu}\right)\mathclose{}
> && \text{($\operatorname{log}$ undoes $\operatorname{exp}$)}
> \\
> &= \sum_{i=1}^n\mathopen{}\left(-{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}}\right)\mathclose{} - \sum_{i=1}^n\frac{x_i}{\mu}
> && \text{(distribute the sum over the terms)}
> \\
> &= -n{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - \sum_{i=1}^n\frac{x_i}{\mu}
> && \text{(sum of $n$ identical terms)}
> \\
> &= -n{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - \frac{1}{\mu}\sum_{i=1}^nx_i
> && \text{(factor the constant $\tfrac{1}{\mu}$ out of the sum)}
> \\
> &= -n{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - \frac{n{\bar{x}}}{\mu}
> && \text{($\textstyle\sum_{i=1}^nx_i= n{\bar{x}}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 26 (Score function of the exponential)** In the setting of [Exercise 25](#exr-prac-exp-mle), derive the [score function](intro-MLEs.llms.md#def-score) $\ell'(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = \frac{\partial}{\partial \mu}\ell(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.

> **NOTE:**
>
> *Solution 26*.
>
> $$\begin{aligned}
> \ell'(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-n{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - \frac{n{\bar{x}}}{\mu}\right)\mathclose{}
> && \text{(log-likelihood)}
> \\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-n{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - n{\bar{x}}\mu^{-1}\right)\mathclose{}
> && \text{(write $\tfrac{n{\bar{x}}}{\mu}$ as $n{\bar{x}}\mu^{-1}$)}
> \\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-n{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}}\right)\mathclose{} - \frac{\partial}{\partial \mu}\mathopen{}\left(n{\bar{x}}\mu^{-1}\right)\mathclose{}
> && \text{(linearity of differentiation)}
> \\
> &= -n\frac{\partial}{\partial \mu}{\operatorname{log}\mathopen{}\left\{\mu\right\}\mathclose{}} - n{\bar{x}}\frac{\partial}{\partial \mu}\mu^{-1}
> && \text{(constant multiple rule)}
> \\
> &= -n\mu^{-1} - n{\bar{x}}\frac{\partial}{\partial \mu}\mu^{-1}
> && \text{(derivative of $\log$)}
> \\
> &= -n\mu^{-1} - n{\bar{x}}\mathopen{}\left(-\mu^{-2}\right)\mathclose{}
> && \text{(power rule)}
> \\
> &= -n\mu^{-1} + n{\bar{x}}\mu^{-2}
> && \text{(multiply)}
> \\
> &= -\frac{n}{\mu} + \frac{n{\bar{x}}}{\mu^2}
> && \text{(write the negative powers as fractions)}
> \\
> &= -\frac{n\mu}{\mu^2} + \frac{n{\bar{x}}}{\mu^2}
> && \text{(write both terms over the common denominator)}
> \\
> &= \frac{-n\mu+ n{\bar{x}}}{\mu^2}
> && \text{(combine the fractions)}
> \\
> &= \frac{n{\bar{x}}- n\mu}{\mu^2}
> && \text{(reorder the numerator)}
> \\
> &= \frac{n}{\mu^2}\mathopen{}\left({\bar{x}}- \mu\right)\mathclose{}
> && \text{(factor out $\tfrac{n}{\mu^2}$)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 27 (Maximum likelihood estimate of the exponential mean)** In the setting of [Exercise 25](#exr-prac-exp-mle), solve the [score equation](intro-MLEs.llms.md#def-score-equation) $\ell'(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = 0$ with the [score](intro-MLEs.llms.md#def-score) from [Exercise 26](#exr-prac-exp-mle-score), to show that $\hat\mu_{ML} = {\bar{x}}$.

> **NOTE:**
>
> *Solution 27*.
>
> Setting $\ell'(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = 0$:
>
> $$\begin{aligned}
> 0 &= \frac{n}{\mu^2}\mathopen{}\left({\bar{x}}- \mu\right)\mathclose{}
> && \text{(score)}
> \\
> 0 &= {\bar{x}}- \mu
> && \text{(multiply both sides by $\tfrac{\mu^2}{n}$)}
> \\
> \hat\mu_{ML} &= {\bar{x}}
> && \text{(add $\mu$ to both sides)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 28 (Second derivative of the exponential log-likelihood)** In the setting of [Exercise 25](#exr-prac-exp-mle), compute the second derivative $\ell''(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$ of the [log-likelihood](intro-MLEs.llms.md#def-loglik).

> **NOTE:**
>
> *Solution 28*. The second derivative is:
>
> $$\begin{aligned}
> \ell''(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-\frac{n}{\mu} + \frac{n{\bar{x}}}{\mu^2}\right)\mathclose{}
> && \text{(score, before factoring)}
> \\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-n\mu^{-1} + n{\bar{x}}\mu^{-2}\right)\mathclose{}
> && \text{(write the fractions as negative powers)}
> \\
> &= \frac{\partial}{\partial \mu}\mathopen{}\left(-n\mu^{-1}\right)\mathclose{} + \frac{\partial}{\partial \mu}\mathopen{}\left(n{\bar{x}}\mu^{-2}\right)\mathclose{}
> && \text{(linearity of differentiation)}
> \\
> &= -n\frac{\partial}{\partial \mu}\mu^{-1} + n{\bar{x}}\frac{\partial}{\partial \mu}\mu^{-2}
> && \text{(constant multiple rule)}
> \\
> &= -n\mathopen{}\left(-\mu^{-2}\right)\mathclose{} + n{\bar{x}}\frac{\partial}{\partial \mu}\mu^{-2}
> && \text{(power rule for $\mu^{-1}$)}
> \\
> &= -n\mathopen{}\left(-\mu^{-2}\right)\mathclose{} + n{\bar{x}}\mathopen{}\left(-2\mu^{-3}\right)\mathclose{}
> && \text{(power rule for $\mu^{-2}$)}
> \\
> &= n\mu^{-2} - 2n{\bar{x}}\mu^{-3}
> && \text{(multiply)}
> \\
> &= \frac{n}{\mu^2} - \frac{2n{\bar{x}}}{\mu^3}
> && \text{(write the negative powers as fractions)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 29 (Check the critical point is a maximum)** In the setting of [Exercise 25](#exr-prac-exp-mle), use the second derivative from [Exercise 28](#exr-prac-exp-mle-second-derivative) to verify that the [critical point](intro-MLEs.llms.md#def-critical-point) $\hat\mu_{ML}$ from [Exercise 27](#exr-prac-exp-mle-mle) is a maximum.

> **NOTE:**
>
> *Solution 29*. Evaluated at $\hat\mu_{ML} = {\bar{x}}$:
>
> $$\begin{aligned}
> \ell''({\bar{x}}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{n}{{\bar{x}}^2} - \frac{2n{\bar{x}}}{{\bar{x}}^3}
> && \text{(second derivative at $\mu= {\bar{x}}$)}
> \\
> &= \frac{n}{{\bar{x}}^2} - \frac{2n}{{\bar{x}}^2}
> && \text{(cancel one factor of ${\bar{x}}$)}
> \\
> &= -\frac{n}{{\bar{x}}^2}
> && \text{(combine like terms)}
> \end{aligned}$$
>
> Since $n > 0$ and ${\bar{x}}^2 > 0$, the second derivative is negative, so $\hat\mu_{ML} = {\bar{x}}$ is a maximum.

> **NOTE:**
>
> **Exercise 30 (Observed information for the exponential mean)** In the setting of [Exercise 25](#exr-prac-exp-mle), use the second derivative from [Exercise 28](#exr-prac-exp-mle-second-derivative) to derive the [observed information](intro-MLEs.llms.md#def-oinf) $I(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = -\ell''(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})$.

> **NOTE:**
>
> *Solution 30*.
>
> The observed information is:
>
> $$\begin{aligned}
> I(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= -\ell''(\mu; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> && \text{(observed information is the negative Hessian)}
> \\
> &= -\mathopen{}\left(\frac{n}{\mu^2} - \frac{2n{\bar{x}}}{\mu^3}\right)\mathclose{}
> && \text{(second derivative)}
> \\
> &= -\frac{n}{\mu^2} + \frac{2n{\bar{x}}}{\mu^3}
> && \text{(distribute the minus sign)}
> \\
> &= \frac{2n{\bar{x}}}{\mu^3} - \frac{n}{\mu^2}
> && \text{(reorder the terms)}
> \end{aligned}$$

> **NOTE:**
>
> **Exercise 31 (Observed information at the MLE)** In the setting of [Exercise 25](#exr-prac-exp-mle), evaluate the [observed information](intro-MLEs.llms.md#def-oinf) from [Exercise 30](#exr-prac-exp-mle-oinf) at $\hat\mu_{ML}$ from [Exercise 27](#exr-prac-exp-mle-mle).

> **NOTE:**
>
> *Solution 31*. Evaluated at $\hat\mu_{ML} = {\bar{x}}$:
>
> $$\begin{aligned}
> I(\hat\mu_{ML}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})
> &= \frac{2n{\bar{x}}}{{\bar{x}}^3} - \frac{n}{{\bar{x}}^2}
> && \text{(observed information at $\mu= {\bar{x}}$)}
> \\
> &= \frac{2n}{{\bar{x}}^2} - \frac{n}{{\bar{x}}^2}
> && \text{(cancel one factor of ${\bar{x}}$)}
> \\
> &= \frac{n}{{\bar{x}}^2}
> && \text{(combine like terms)}
> \end{aligned}$$
>
> So ${\operatorname{SE}\mathopen{}\left(\hat\mu_{ML}\right)\mathclose{}} \approx \sqrt{I(\hat\mu_{ML}; \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}})^{-1}} = \frac{{\bar{x}}}{\sqrt{n}}$.

> **NOTE:**
>
> **Exercise 32 (Approximate confidence interval for the exponential mean)** In the setting of [Exercise 25](#exr-prac-exp-mle), use the [observed information](intro-MLEs.llms.md#def-oinf) at the MLE from [Exercise 31](#exr-prac-exp-mle-oinf-at-mle) to give an [approximate 95% confidence interval](inference.llms.md#def-approximate-ci) for $\mu$.

> **NOTE:**
>
> *Solution 32*. An [approximate](inference.llms.md#def-approximate-ci) 95% CI for $\mu$ is:
>
> $$\hat\mu_{ML} \pm 1.96 \times \frac{{\bar{x}}}{\sqrt{n}}
> = {\bar{x}}\pm \frac{1.96{\bar{x}}}{\sqrt{n}}$$
>
> Note: the exponential distribution has ${\operatorname{Var}\mathopen{}\left(X\right)\mathclose{}} = \mu^2$, so ${\operatorname{SE}\mathopen{}\left(\hat\mu_{ML}\right)\mathclose{}} = \mu/\sqrt{n}$, which is estimated by ${\bar{x}}/\sqrt{n}$. More generally, the standard error of a sample mean is ${\operatorname{SD}\mathopen{}\left(X\right)\mathclose{}}/\sqrt{n}$; here the standard error reduces to $\mu/\sqrt{n}$ because ${\operatorname{SD}\mathopen{}\left(X\right)\mathclose{}} = \mu$ for the exponential distribution.

# Definitions on this page

- [Definition 1 (Profile log-likelihood)](#def-profile-loglik)

# References

\[1\]

R. V. Hogg, E. A. Tanis, and D. L. Zimmerman, *Probability and statistical inference*, Tenth edition. Boston: Pearson, 2019.

\[2\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[3\]

D. W. Hosmer and S. Lemeshow, *Applied logistic regression*. New York: Wiley, 1989.

\[4\]

Stats with Brian, “Statistics videos.” Video channel on YouTube. Accessed: Dec. 29, 2026. \[Online\]. Available: <https://www.youtube.com/@statswithbrian>

\[5\]

G. Casella and R. Berger, *Statistical inference*, 2nd ed. Cengage Learning, 2002. Available: <https://www.cengage.com/c/statistical-inference-2e-casella-berger/9780534243128/>

\[6\]

D. G. Kleinbaum, L. L. Kupper, A. Nizam, K. Muller, and E. Rosenberg, *Applied regression analysis and other multivariable methods*, 5th ed. Cengage Learning, 2014. Available: <https://www.cengage.com/c/applied-regression-analysis-and-other-multivariable-methods-5e-kleinbaum/9781285051086/>

Back to top
