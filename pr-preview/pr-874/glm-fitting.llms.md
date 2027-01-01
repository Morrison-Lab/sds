# Fitting Generalized Linear Models

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 08:59:45 (PST)

[Logistic regression](https://morrison-lab.github.io/rme/chapters/logistic-regression.html#def-logistic-regression) and [Poisson regression](https://morrison-lab.github.io/rme/chapters/count-regression.html#def-poisson-reg) are two [generalized linear models](exponential-families.llms.md#def-glm). The [score](intro-MLEs.llms.md#def-score) and the [expected information](intro-MLEs.llms.md#def-einf) have the same form for every such model, and one [algorithm](#def-glm-irls) fits them all.

# 1 A model without a canonical link

> **NOTE:**
>
> **Definition 1 (Probit link)** For a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) with [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu$ strictly between $0$ and $1$, the **probit link** is the [link function](exponential-families.llms.md#def-link-function) that inverts the [cumulative distribution function](https://morrison-lab.github.io/pds/cumulative-distributions.html#def-cdf) $\Phi$ of the [standard Gaussian distribution](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal):
>
> $${g\mathopen{}\left(\mu\right)\mathclose{}} = {\mathopen{}\left(\Phi\right)\mathclose{}}^{-1}\mathopen{}\left(\mu\right)\mathclose{}.
> \tag{1}$$
>
> Source: Dobson and Barnett [\[1, Ch. 7\]](#ref-dobson4e).

> **NOTE:**
>
> **Example 1 (A probit model for beetle deaths)** In 1935 Bliss published the numbers of flour beetles that died after five hours in carbon disulfide gas, at eight doses of the gas [\[1, Table 7.2\]](#ref-dobson4e), [\[2\]](#ref-bliss1935calculation). The [data](model-validation.llms.md#def-data-set) are in [`data/beetle.csv`](data/beetle.csv), one line per dose, with the dose as a base-10 [logarithm](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-logarithm) of milligrams per liter. Let $y_i$ be $1$ if beetle $i$ died and $0$ if it lived, and let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i= {\mathopen{}\left(1, x_i\right)\mathclose{}}^{\top}$, where $x_i$ is that logarithm minus $1.8$.
>
> Take the [GLM](exponential-families.llms.md#def-glm) for a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) with the [probit link](#def-probit-link):
>
> $${{\mathbb{E}\mathopen{}\left[Y_i \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}_i= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i\right]\mathclose{}}} = \Phi\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i\right)\mathclose{}.
> \tag{2}$$
>
> The probit link is not the [canonical link](exponential-families.llms.md#def-canonical-link) of the [Bernoulli distribution](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli). [Example: The canonical links of the Poisson and Bernoulli distributions](exponential-families.llms.md#exm-canonical-links) shows that the canonical link is the [logit function](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds). [Figure 1](#fig-beetle-data) shows the [proportion](https://morrison-lab.github.io/mds/algebra-sums.html#def-proportion) of beetles that died at each dose.
>
> Show code
>
> ``` downlit
> beetle <- readr::read_csv("data/beetle.csv", show_col_types = FALSE) |>
>   dplyr::mutate(prop_killed = killed / beetles)
> # one row per beetle: the first `killed` rows at each dose are deaths
> beetle_rows <- beetle |>
>   tidyr::uncount(beetles, .id = "beetle") |>
>   dplyr::mutate(
>     y = as.numeric(beetle <= killed),
>     x = log10_dose - 1.8
>   )
> beetle_y <- beetle_rows$y
> beetle_x <- model.matrix(~x, data = beetle_rows)
> beetle
> ```
>
> Show code
>
> ``` downlit
> dose_label <- "Dose (log base 10 of milligrams per liter)"
> probability_limits <- c(0, 1)
> killed_label <- "Proportion of beetles that died"
> beetle |>
>   ggplot() +
>   aes(
>     x = log10_dose,
>     y = prop_killed
>   ) +
>   geom_point(size = 2.5) +
>   coord_cartesian(ylim = probability_limits) +
>   labs(
>     x = dose_label,
>     y = killed_label
>   )
> ```
>
> > **NOTE:**
> >
> > [![Scatterplot of the proportion of beetles that died, 0 to 1, against the log base 10 dose, about 1.69 to 1.88. The eight points rise from 0.10 at the lowest dose through 0.50 near 1.78 to 1 at the highest dose, in an S shape.](glm-fitting_files/figure-revealjs/fig-beetle-data-1.png)](glm-fitting_files/figure-revealjs/fig-beetle-data-1.png "Figure 1: Proportion of the beetles that died at each of eight doses of carbon disulfide.")
> >
> > Figure 1: Proportion of the beetles that died at each of eight doses of carbon disulfide.

# 2 The score

> **NOTE:**
>
> **Theorem 1 (The score of a GLM is a weighted sum of the predictor vectors)** Let the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $y_1, \ldots, y_n$ follow a [GLM](exponential-families.llms.md#def-glm) with coefficient vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$, [link function](exponential-families.llms.md#def-link-function) $g$, and [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) [vectors](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_1, \ldots, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_n$. Let the [exponential family](exponential-families.llms.md#def-exponential-family) have the [statistic](sufficiency.llms.md#def-statistic) ${T\mathopen{}\left(y\right)\mathclose{}} = y$. For [observation](exploratory-descriptive.llms.md#def-observation) $i$, let
>
> - $u_i= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$ be the [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) of its predictor values,
> - $\mu_i= {{g^{-1}}\mathopen{}\left(u_i\right)\mathclose{}}$ be its [conditional mean](https://morrison-lab.github.io/pds/conditional-expectation.html#def-cond-expectation),
> - $d_i= \frac{d \mu_i}{d u_i}$ be the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of the [inverse](https://morrison-lab.github.io/mcs/chapters/functions.html#def-inverse-function) link at $u_i$,
> - $v_i= {{\operatorname{Var}\mathopen{}\left(Y_i \mid\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{X}}\vphantom{X}}_i= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i\right)\mathclose{}}}$ be its [conditional variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-cond-variance).
>
> Suppose that the inverse link is [differentiable](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-differentiable), that each $v_i$ is positive, and that each [natural parameter](exponential-families.llms.md#def-natural-parameter) is in the interior of its allowed values. Then the [score](intro-MLEs.llms.md#def-score) is a [weighted sum](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) of the predictor vectors:
>
> $${\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\right)\mathclose{}} = \sum_{i=1}^n\frac{d_i}{v_i} {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} \, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i.
> \tag{3}$$
>
> Source: Dobson and Barnett [\[1, Ch. 4\]](#ref-dobson4e).

> **NOTE:**
>
> *Proof*. Let $\eta_i$ be the [natural parameter](exponential-families.llms.md#def-natural-parameter) of [observation](exploratory-descriptive.llms.md#def-observation) $i$, let $A$ be the log-partition [function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-function), and let $h$ be the function of the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) alone in the form that defines an [exponential family](exponential-families.llms.md#def-exponential-family). The [log-likelihood](intro-MLEs.llms.md#def-loglik) of observation $i$ is
>
> $$\ell_i= {\operatorname{log}\mathopen{}\left\{{{h\mathopen{}\left(y_i\right)\mathclose{}}}\right\}\mathclose{}} + \eta_iy_i- {A\mathopen{}\left(\eta_i\right)\mathclose{}}.
> \tag{4}$$
>
> The [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) change $\ell_i$ through a chain of four quantities:
>
> $$\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\to u_i\to \mu_i\to \eta_i\to \ell_i
> \tag{5}$$
>
> The [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of each arrow is known:
>
> - [Theorem: The mean of the statistic is the derivative of the log-partition function](exponential-families.llms.md#thm-log-partition-mean) says that the derivative of $A$ at $\eta_i$ is $\mu_i$, and the derivative of $\eta_iy_i$ is $y_i$. The derivative of $\ell_i$ in $\eta_i$ is therefore ${\mathopen{}\left(y_i - \mu_i\right)\mathclose{}}$.
> - [Theorem: The variance of the statistic is the second derivative of the log-partition function](exponential-families.llms.md#thm-log-partition-variance) says that the derivative of $\mu_i$ in $\eta_i$ is $v_i$. Since $v_i$ is positive, the derivative of the [inverse function](https://morrison-lab.github.io/mcs/chapters/functions.html#def-inverse-function), $\eta_i$ in $\mu_i$, is $1 / v_i$.
> - The derivative of $\mu_i$ in $u_i$ is $d_i$ by definition.
> - The [partial derivative](https://morrison-lab.github.io/vcods/vector-calculus-gradients.html#def-partial-derivative) of $u_i$ in $\beta_{j}$ is $x_{ij}$, entry $j$ of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$.
>
> The [chain rule](https://morrison-lab.github.io/mds/calculus-derivatives.html#thm-chain-rule) multiplies them:
>
> $$\begin{aligned}
> &\frac{\partial}{\partial \beta_{j}} \ell_i\\
> &\quad= \frac{d \ell_i}{d \eta_i} \, \frac{d \eta_i}{d \mu_i} \, \frac{d \mu_i}{d u_i} \, \frac{\partial}{\partial \beta_{j}} u_i
> && \text{(chain)}\\
> &\quad= {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} \cdot\frac{1}{v_i} \cdot d_i\cdot x_{ij}
> && \text{(insert)}\\
> &\quad= \frac{d_i}{v_i} {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} \, x_{ij}
> && \text{(reorder)}
> \end{aligned}
> \tag{6}$$
>
> The outcomes are [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) given their [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) values, so [the log-likelihood of the sample is the sum of the log-likelihoods of its observations](intro-MLEs.llms.md#thm-loglik-iid). Entry $j$ of the score is then the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of [Equation 6](#eq-glm-score-one) over $i$. Those entries together are the [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) in [Equation 3](#eq-glm-score).

> **NOTE:**
>
> **Example 2 (The score of the beetle model at zero coefficients)**
>
> In the model of [Example 1](#exm-beetle-probit), take $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$. Every beetle then has the same values:
>
> - The [linear combination](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-linear-combination) $u_i$ is $0$, and the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $\mu_i= \Phi\mathopen{}\left(0\right)\mathclose{}$ is $1/2$.
> - The [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of $\Phi$ is the [standard Gaussian density](https://morrison-lab.github.io/pds/random-variables.html#def-std-normal) $\phi$. So $d_i= \phi\mathopen{}\left(0\right)\mathclose{}$, which is $1 / \sqrt{2 \pi} \approx 0.3989$.
> - The [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of a [Bernoulli](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli) [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) with mean $1/2$ is $v_i= 1/4$.
>
> The factor $d_i/ v_i$ is $4 / \sqrt{2 \pi} \approx 1.596$ for every beetle. Of the 481 beetles, 291 died, so the errors ${\mathopen{}\left(y_i - \mu_i\right)\mathclose{}}$ add up to $291 - 481 / 2 = 50.5$. Multiplied by $x_i$ before adding, they come to $9.885$. [Theorem 1](#thm-glm-score) gives the [score](intro-MLEs.llms.md#def-score):
>
> $${\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}\right)\mathclose{}}
> \approx 1.596
> \begin{bmatrix} 50.5 \\ 9.885 \end{bmatrix}
> \approx
> \begin{bmatrix} 80.6 \\ 15.8 \end{bmatrix}
> \tag{7}$$
>
> Both entries are positive, so a small increase in either [coefficient](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) raises the [log-likelihood](intro-MLEs.llms.md#def-loglik).

# 3 The information

> **NOTE:**
>
> **Theorem 2 (The expected information of a GLM is a weighted sum of outer products)** Let the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) follow a [GLM](exponential-families.llms.md#def-glm) that meets the requirements of [Theorem 1](#thm-glm-score), and define $u_i$, $\mu_i$, $d_i$, and $v_i$ as in that result. Suppose also that $d_i/ v_i$ is a [differentiable function](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-differentiable) of $u_i$. Give [observation](exploratory-descriptive.llms.md#def-observation) $i$ the [weight](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) $w_i= d_i^2 / v_i$. Let $X$ be the [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix) whose [rows](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) are ${\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i}^{\top}$, and let $W$ be the [diagonal matrix](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#def-diagonal-matrix) of the weights. Then the [expected information](intro-MLEs.llms.md#def-einf), given the [predictor](https://morrison-lab.github.io/pds/loss-risk.html#def-input) values, is
>
> $${\mathcal{I}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\right)\mathclose{}} = \sum_{i=1}^nw_i\, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i}^{\top} = {X}^{\top} W X.
> \tag{8}$$
>
> Source: Dobson and Barnett [\[1, Ch. 4\]](#ref-dobson4e).

> **NOTE:**
>
> *Proof*. Let $r_i= d_i/ v_i$. By [Equation 3](#eq-glm-score), one term of entry $j$ of the [score](intro-MLEs.llms.md#def-score) is $r_i{\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} x_{ij}$. Of the factors, only $r_i$ and $\mu_i$ vary with $\beta_{k}$. The [product rule](https://morrison-lab.github.io/mds/calculus-derivatives.html#thm-product-rule) gives
>
> $$\begin{aligned}
> &\frac{\partial}{\partial \beta_{k}} \mathopen{}\left[r_i{\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} x_{ij}\right]\mathclose{}\\
> &\quad= \mathopen{}\left(\frac{\partial}{\partial \beta_{k}} r_i\right)\mathclose{} {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} x_{ij}\\
> &\qquad - r_i\mathopen{}\left(\frac{\partial}{\partial \beta_{k}} \mu_i\right)\mathclose{} x_{ij}
> \end{aligned}
> \tag{9}$$
>
> For the [expected information](intro-MLEs.llms.md#def-einf), replace $y_i$ by the [random](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $Y_i$, and take the [conditional mean](https://morrison-lab.github.io/pds/conditional-expectation.html#def-cond-expectation) of the negative of [Equation 9](#eq-glm-hessian-one). The [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of $Y_i$ is $\mu_i$, so the first term has mean $0$. The second term does not involve the outcome. Its [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) is $\frac{\partial}{\partial \beta_{k}} \mu_i= d_ix_{ik}$ by the [chain rule](https://morrison-lab.github.io/mds/calculus-derivatives.html#thm-chain-rule). The negative of the second term is then
>
> $$\begin{aligned}
> &r_i\mathopen{}\left(\frac{\partial}{\partial \beta_{k}} \mu_i\right)\mathclose{} x_{ij}\\
> &\quad= \frac{d_i}{v_i} \cdot d_ix_{ik} \cdot x_{ij}
> && \text{(insert)}\\
> &\quad= \frac{d_i^2}{v_i} x_{ij} x_{ik}
> && \text{(multiply)}\\
> &\quad= w_ix_{ij} x_{ik}
> && \text{(weight)}
> \end{aligned}
> \tag{10}$$
>
> This product is entry $(j, k)$ of $w_i\, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i}^{\top}$. Adding over the [observations](exploratory-descriptive.llms.md#def-observation) gives the first equality of [Equation 8](#eq-glm-information), and the second equality writes that [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) as a product of three [matrices](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix).

> **NOTE:**
>
> **Example 3 (The information of the beetle model at zero coefficients)**
>
> In the model of [Example 1](#exm-beetle-probit) at $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$, [Example 2](#exm-glm-score-beetle) found $d_i= 1 / \sqrt{2 \pi}$ and $v_i= 1/4$ for every beetle. The [weight](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) of each beetle is
>
> $$\begin{aligned}
> w_i
> &= \frac{d_i^2}{v_i}
> && \text{(weight)}\\
> &= \frac{1 / (2 \pi)}{1/4}
> && \text{(insert)}\\
> &= \frac{2}{\pi}
> && \text{(divide)}\\
> &\approx 0.6366
> && \text{(evaluate)}
> \end{aligned}
> \tag{11}$$
>
> The weights are equal, so [Theorem 2](#thm-glm-information) gives the [expected information](intro-MLEs.llms.md#def-einf) as that number times ${X}^{\top} X$:
>
> $$\begin{aligned}
> {\mathcal{I}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}\right)\mathclose{}}
> &\approx 0.6366
> \begin{bmatrix} 481 & -2.954 \\ -2.954 & 1.929 \end{bmatrix}\\
> &\approx
> \begin{bmatrix} 306.2 & -1.88 \\ -1.88 & 1.23 \end{bmatrix}
> \end{aligned}
> \tag{12}$$

> **NOTE:**
>
> **Corollary 1 (With the canonical link, the observed information equals the expected information)** Let the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) follow a [GLM](exponential-families.llms.md#def-glm) that meets the requirements of [Theorem 2](#thm-glm-information), with the notation of that result. Suppose that the link is the [canonical link function](exponential-families.llms.md#def-canonical-link) of the [exponential family](exponential-families.llms.md#def-exponential-family). Then each [weight](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) $w_i$ is the [conditional variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-cond-variance) $v_i$, and the [observed information](intro-MLEs.llms.md#def-oinf) is the same [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix) as the [expected information](intro-MLEs.llms.md#def-einf), for every set of outcomes:
>
> $$\begin{aligned}
> {I\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\right)\mathclose{}}
> &= {\mathcal{I}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\right)\mathclose{}}\\
> &= \sum_{i=1}^nv_i\, \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i}^{\top}
> \end{aligned}
> \tag{13}$$

> **NOTE:**
>
> *Proof*. The [canonical link](exponential-families.llms.md#def-canonical-link) takes the [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) to the [natural parameter](exponential-families.llms.md#def-natural-parameter), so $u_i$ is the natural parameter of [observation](exploratory-descriptive.llms.md#def-observation) $i$. By [Theorem: The mean of the statistic is the derivative of the log-partition function](exponential-families.llms.md#thm-log-partition-mean) and [Theorem: The variance of the statistic is the second derivative of the log-partition function](exponential-families.llms.md#thm-log-partition-variance), the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) of $\mu_i$ in the natural parameter is $v_i$. The derivative $d_i$ is therefore the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $v_i$, and the [weight](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) $d_i^2 / v_i$ is also $v_i$. Putting these weights in [Equation 8](#eq-glm-information) gives the second equality of [Equation 13](#eq-glm-canonical-information).
>
> The [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $r_i= d_i/ v_i$ in the proof of [Theorem 2](#thm-glm-information) is $1$ for every $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$, so its derivative is $0$ and the first term of [Equation 9](#eq-glm-hessian-one) is $0$. The only term left does not involve the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome), so the negative [Hessian](intro-MLEs.llms.md#def-hessian) equals its own mean.

> **NOTE:**
>
> **Example 4 (Logit and probit weights)** [Example: The canonical links of the Poisson and Bernoulli distributions](exponential-families.llms.md#exm-canonical-links) shows that the [logit function](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds) is the [canonical link](exponential-families.llms.md#def-canonical-link) of the [Bernoulli distribution](https://morrison-lab.github.io/pds/random-variables.html#def-bernoulli). [Corollary 1](#cor-glm-canonical-information) then says how much [weight](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) a [logistic regression model](https://morrison-lab.github.io/rme/chapters/logistic-regression.html#def-logistic-regression) gives an [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $\mu_i$: the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $w_i= \mu_i\mathopen{}\left(1 - \mu_i\right)\mathclose{}$. The [algorithm for logistic regression](https://morrison-lab.github.io/rme/chapters/fitting-logistic-regression-models.html#def-irls) uses the same weight.
>
> The [probit link](#def-probit-link) is not canonical, so [Theorem 2](#thm-glm-information) gives its weight: $w_i= {\mathopen{}\left(\phi\mathopen{}\left(u_i\right)\mathclose{}\right)\mathclose{}}^{2} / \mathopen{}\left[\mu_i\mathopen{}\left(1 - \mu_i\right)\mathclose{}\right]\mathclose{}$. [Figure 2](#fig-glm-weights) compares the two weights. Both are largest at probability $1/2$, where the [logit](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds) weight is $1/4$ and the probit weight is $2/\pi \approx 0.637$ ([Equation 11](#eq-beetle-weight)). [Observations](exploratory-descriptive.llms.md#def-observation) with a [mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) near $0$ or $1$ get little weight under either link.
>
> Show code
>
> ``` downlit
> probability <- seq(0.001, 0.999, length.out = 401)
> bernoulli_variance <- probability * (1 - probability)
> probit_input <- qnorm(probability)
> probit_density <- dnorm(probit_input)
> logit_curve <- tibble::tibble(
>   probability,
>   weight = bernoulli_variance,
>   link = "Logit (canonical)"
> )
> probit_curve <- tibble::tibble(
>   probability,
>   weight = probit_density^2 / bernoulli_variance,
>   link = "Probit"
> )
> link_types <- c(
>   "Logit (canonical)" = "solid",
>   "Probit" = "dashed"
> )
> probability_label <- "Probability that the outcome is 1"
> weight_label <- "Weight of the observation"
> dplyr::bind_rows(logit_curve, probit_curve) |>
>   ggplot() +
>   aes(
>     x = probability,
>     y = weight,
>     color = link,
>     linetype = link
>   ) +
>   geom_line(linewidth = 1) +
>   scale_linetype_manual(values = link_types) +
>   labs(
>     x = probability_label,
>     y = weight_label,
>     color = NULL,
>     linetype = NULL
>   ) +
>   theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![Line plot of the weight, 0 to about 0.64, against the probability, 0 to 1. Both curves are symmetric humps that are highest at probability 0.5 and fall to 0 at both ends. The dashed probit curve peaks at 0.64 and the solid logit curve at 0.25.](glm-fitting_files/figure-revealjs/fig-glm-weights-1.png)](glm-fitting_files/figure-revealjs/fig-glm-weights-1.png "Figure 2: Weight of one observation with a Bernoulli outcome, for the logit link and the probit link.")
> >
> > Figure 2: Weight of one observation with a Bernoulli outcome, for the logit link and the probit link.

# 4 Iteratively reweighted least squares

> **NOTE:**
>
> **Definition 2 (Iteratively reweighted least squares for a GLM)** Let the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) follow a [GLM](exponential-families.llms.md#def-glm) that meets the requirements of [Theorem 2](#thm-glm-information), with the notation of that result. **Iteratively reweighted least squares for a GLM** is an [algorithm](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-algorithm) for the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$. From a current [estimate](estimation.llms.md#def-estimate) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$ at which every $d_i$ is nonzero, it computes $u_i$, $\mu_i$, $d_i$, and the [weight](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) $w_i$ for each [observation](exploratory-descriptive.llms.md#def-observation), and the working response $z_i= u_i+ {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}} / d_i$. With these numbers held fixed, it replaces $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$ by the [coefficient vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ with the smallest [weighted sum](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-weighted-sum) of [squares](https://morrison-lab.github.io/mds/algebra-basics.html#def-square):
>
> $$\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* \leftarrow \arg \min_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}} \sum_{i=1}^nw_i{\mathopen{}\left(z_i- \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}} \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i\right)\mathclose{}}^{2}.
> \tag{14}$$
>
> It repeats these steps until the estimate stops changing.
>
> Source: Dobson and Barnett [\[1, Ch. 4\]](#ref-dobson4e); Zhou [\[3\]](#ref-zhou2025newton).

> **NOTE:**
>
> **Example 5 (Fitting the beetle model by iteratively reweighted least squares)** The code fits the probit model of [Example 1](#exm-beetle-probit) with the [algorithm](#def-glm-irls), starting from $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$. Each pass computes the numbers in the definition for every beetle, and then does one weighted [least squares](correlation-regression.llms.md#def-ols) fit.
>
> ## R
>
> Show code
>
> ``` downlit
> n_steps <- 6
> glm_coef <- c(0, 0)
> glm_path <- matrix(
>   0,
>   nrow = n_steps + 1,
>   ncol = 2
> )
> for (step in seq_len(n_steps)) {
>   u <- drop(beetle_x %*% glm_coef)
>   fitted_mean <- pnorm(u)
>   slope <- dnorm(u)
>   outcome_var <- fitted_mean * (1 - fitted_mean)
>   w <- slope^2 / outcome_var
>   z <- u + (beetle_y - fitted_mean) / slope
>   step_fit <- lm.wfit(beetle_x, z, w)
>   glm_coef <- step_fit$coefficients
>   glm_path[step + 1, ] <- glm_coef # nolint: base_subset_linter.
> }
> glm_steps <- tibble::tibble(
>   step = 0:n_steps,
>   intercept = glm_path[, 1], # nolint: base_subset_linter.
>   slope = glm_path[, 2] # nolint: base_subset_linter.
> )
> glm_steps
> ```
>
> ## Python
>
> Show code
>
> ``` python
> import numpy as np
> import pandas as pd
> from scipy.stats import norm
>
> beetle = pd.read_csv("data/beetle.csv")
> # one row per beetle: the first `killed` rows at each dose are deaths
> row_dose = beetle.index.repeat(beetle["beetles"])
> beetle_rows = beetle.loc[row_dose]
> row_number = beetle_rows.groupby("log10_dose").cumcount()
> died = row_number < beetle_rows["killed"]
> y = died.to_numpy(dtype=float)
> x = beetle_rows["log10_dose"].to_numpy() - 1.8
> ones = np.ones_like(x)
> X = np.column_stack([ones, x])
>
> n_steps = 6
> coef = np.zeros(2)
> path = [[0, 0.0, 0.0]]
> for step in range(1, n_steps + 1):
>     u = X @ coef
>     fitted_mean = norm.cdf(u)
>     slope = norm.pdf(u)
>     outcome_var = fitted_mean * (1 - fitted_mean)
>     w = slope**2 / outcome_var
>     z = u + (y - fitted_mean) / slope
>     # weighted least squares: scale each row by the root of its weight
>     root_w = np.sqrt(w)
>     scaled_x = X * root_w[:, None]
>     scaled_z = z * root_w
>     coef = np.linalg.lstsq(scaled_x, scaled_z)[0]
>     path.append([step, coef[0], coef[1]])
>
> step_columns = ["step", "intercept", "slope"]
> glm_steps = pd.DataFrame(path, columns=step_columns)
> glm_steps.round(4)
> #>    step  intercept    slope
> #> 0     0     0.0000   0.0000
> #> 1     1     0.3453  13.3713
> #> 2     2     0.5002  17.9691
> #> 3     3     0.5642  19.5301
> #> 4     4     0.5745  19.7211
> #> 5     5     0.5750  19.7276
> #> 6     6     0.5750  19.7279
> ```
>
> [Figure 3](#fig-glm-irls-beetle) draws the curve $\Phi\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right)\mathclose{}$ after each of the first three steps. The starting curve has height $1/2$ at every dose, and the curves after the second and third steps are close together.
>
> Show code
>
> ``` downlit
> dose_range <- range(beetle$log10_dose)
> dose_grid <- seq(dose_range[[1]], dose_range[[2]], length.out = 201)
> step_curves <- glm_steps |>
>   dplyr::filter(step <= 3) |>
>   tidyr::expand_grid(log10_dose = dose_grid) |>
>   dplyr::mutate(
>     linear = intercept + slope * (log10_dose - 1.8),
>     fitted = pnorm(linear),
>     step = factor(step)
>   )
> death_label <- "Probability of death"
> step_label <- "Step"
> step_curves |>
>   ggplot() +
>   aes(
>     x = log10_dose,
>     y = fitted
>   ) +
>   geom_line(
>     aes(
>       color = step,
>       linetype = step
>     ),
>     linewidth = 1
>   ) +
>   geom_point(
>     data = beetle,
>     aes(y = prop_killed),
>     size = 2.5
>   ) +
>   coord_cartesian(ylim = probability_limits) +
>   labs(
>     x = dose_label,
>     y = death_label,
>     color = step_label,
>     linetype = step_label
>   ) +
>   theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![Line plot of the probability of death, 0 to 1, against the log base 10 dose, with the eight observed proportions as points. The curve for step 0 is flat at 0.5. The curves for steps 1, 2 and 3 are S-shaped, each steeper than the last, and the curves for steps 2 and 3 pass close to the points.](glm-fitting_files/figure-revealjs/fig-glm-irls-beetle-1.png)](glm-fitting_files/figure-revealjs/fig-glm-irls-beetle-1.png "Figure 3: Fitted probability of death after each step of iteratively reweighted least squares, with the observed proportions as points.")
> >
> > Figure 3: Fitted probability of death after each step of iteratively reweighted least squares, with the observed proportions as points.
>
> The last step changes the [slope](correlation-regression.llms.md#def-slr-slope) by less than $0.001$, so six steps are enough here.

> **NOTE:**
>
> **Theorem 3 (A step of iteratively reweighted least squares is a Fisher scoring step)** Let the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) follow a [GLM](exponential-families.llms.md#def-glm) that meets the requirements of [Theorem 2](#thm-glm-information), with the notation of that result. Let every $d_i$ be nonzero at the current [estimate](estimation.llms.md#def-estimate) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$, and let ${X}^{\top} W X$ be [invertible](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#def-matrix-inverse) there. Then one step of [iteratively reweighted least squares](#def-glm-irls) from $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$ gives the same estimate as one step of [Fisher scoring](mle-data-examples.llms.md#def-fisher-scoring):
>
> $$\begin{aligned}
> &{\mathopen{}\left({X}^{\top} W X\right)\mathclose{}}^{-1} {X}^{\top} W \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}\\
> &\quad= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* + {\mathopen{}\left({\mathcal{I}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}},
> \end{aligned}
> \tag{15}$$
>
> where $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}$ is the [vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) of working responses in [Definition 2](#def-glm-irls).
>
> Source: Dobson and Barnett [\[1, Ch. 4\]](#ref-dobson4e); Zhou [\[3\]](#ref-zhou2025newton).

> **NOTE:**
>
> *Proof*. The [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix) ${X}^{\top} W X$ is [invertible](https://morrison-lab.github.io/lads/linear-algebra-special-matrices.html#def-matrix-inverse), so the left-hand side of [Equation 15](#eq-glm-irls-scoring) is the [coefficient vector](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) of the weighted fit in [Equation 14](#eq-glm-irls).
>
> First find ${X}^{\top} W \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}$. It adds the [vectors](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-column-vector) $w_iz_i\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$ over the [observations](exploratory-descriptive.llms.md#def-observation). The number in front of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$ is
>
> $$\begin{aligned}
> &w_iz_i\\
> &\quad= w_iu_i+ w_i\cdot\frac{y_i- \mu_i}{d_i}
> && \text{(insert)}\\
> &\quad= w_iu_i+ \frac{d_i^2}{v_i} \cdot\frac{y_i- \mu_i}{d_i}
> && \text{(weight)}\\
> &\quad= w_iu_i+ \frac{d_i}{v_i} {\mathopen{}\left(y_i - \mu_i\right)\mathclose{}}
> && \text{(divide)}
> \end{aligned}
> \tag{16}$$
>
> Multiply each term by $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$, and add over the observations. Since $u_i$ is entry $i$ of $X \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$, the first terms add up to ${X}^{\top} W X \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$. The second terms add up to the [score](intro-MLEs.llms.md#def-score) in [Equation 3](#eq-glm-score). So
>
> $${X}^{\top} W \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}} = {X}^{\top} W X \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* + {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}}.
> \tag{17}$$
>
> A product with ${\mathopen{}\left({X}^{\top} W X\right)\mathclose{}}^{-1}$ on the left gives
>
> $$\begin{aligned}
> &{\mathopen{}\left({X}^{\top} W X\right)\mathclose{}}^{-1} {X}^{\top} W \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}\\
> &\quad= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* + {\mathopen{}\left({X}^{\top} W X\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}}
> && \text{(multiply)}\\
> &\quad= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* + {\mathopen{}\left({\mathcal{I}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}}
> && \text{(insert)}
> \end{aligned}
> \tag{18}$$
>
> where the last [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) uses [Theorem 2](#thm-glm-information).

> **NOTE:**
>
> **Example 6 (The first step for the beetles, and the built-in fit)**
>
> [Example 2](#exm-glm-score-beetle) and [Example 3](#exm-glm-information-beetle) give the [score](intro-MLEs.llms.md#def-score) and the [expected information](intro-MLEs.llms.md#def-einf) at $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$. The [Fisher scoring](mle-data-examples.llms.md#def-fisher-scoring) step from there is
>
> $${\mathopen{}\left({\mathcal{I}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}\right)\mathclose{}}
> \approx
> \begin{bmatrix} 0.345 \\ 13.37 \end{bmatrix}
> \tag{19}$$
>
> As [Theorem 3](#thm-glm-irls-scoring) says, the table in [Example 5](#exm-glm-irls-beetle) has the same [coefficients](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-lincom-coefficient) in its [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) for step 1. The software for a [GLM](exponential-families.llms.md#def-glm) in R and in Python uses the same [algorithm](https://morrison-lab.github.io/mcs/chapters/expressions-algorithms.html#def-algorithm) by default, and it returns the coefficients of the last row, up to rounding:
>
> ## R
>
> Show code
>
> ``` downlit
> probit_family <- binomial(link = "probit")
> glm_fit <- glm(
>   y ~ x,
>   family = probit_family,
>   data = beetle_rows
> )
> coef(glm_fit) |>
>   round(3)
> #> (Intercept)           x 
> #>       0.575      19.728
> ```
>
> ## Python
>
> Show code
>
> ``` python
> import statsmodels.api as sm
>
> probit_link = sm.families.links.Probit()
> probit_family = sm.families.Binomial(link=probit_link)
> glm_fit = sm.GLM(y, X, family=probit_family).fit()
> glm_fit.params.round(3)
> #> array([ 0.575, 19.728])
> ```

> **NOTE:**
>
> **Corollary 2 (With the canonical link, a step of iteratively reweighted least squares is a Newton-Raphson step)** Let the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) follow a [GLM](exponential-families.llms.md#def-glm) that meets the requirements of [Theorem 3](#thm-glm-irls-scoring), with the notation of that result. Suppose that the link is the [canonical link function](exponential-families.llms.md#def-canonical-link) of the [exponential family](exponential-families.llms.md#def-exponential-family). Then one step of [iteratively reweighted least squares](#def-glm-irls) from $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$ gives the same result as one [Newton-Raphson](mle-data-examples.llms.md#def-newton-raphson) step:
>
> $$\begin{aligned}
> &{\mathopen{}\left({X}^{\top} W X\right)\mathclose{}}^{-1} {X}^{\top} W \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{z}}\vphantom{z}}\\
> &\quad= \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^* + {\mathopen{}\left({I\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}}\right)\mathclose{}}^{-1} {\ell'\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*\right)\mathclose{}}.
> \end{aligned}
> \tag{20}$$

> **NOTE:**
>
> *Proof*. [Corollary 1](#cor-glm-canonical-information) says that the [observed information](intro-MLEs.llms.md#def-oinf) equals the [expected information](intro-MLEs.llms.md#def-einf) for this link. Put it in place of the expected information in [Equation 15](#eq-glm-irls-scoring).

> **NOTE:**
>
> **Example 7 (Two kinds of step for the beetles, with each link)**
>
> The code takes a second step for the beetles in two ways, starting from the [estimate](estimation.llms.md#def-estimate) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}^*$ after one step of [iteratively reweighted least squares](#def-glm-irls). The [Fisher scoring](mle-data-examples.llms.md#def-fisher-scoring) step uses the [expected information](intro-MLEs.llms.md#def-einf), and the [Newton-Raphson](mle-data-examples.llms.md#def-newton-raphson) step uses the [observed information](intro-MLEs.llms.md#def-oinf). The observed information is minus the [derivative](https://morrison-lab.github.io/mds/calculus-derivatives.html#def-derivative) in [Equation 9](#eq-glm-hessian-one), so it has one more term, with a minus sign. That term subtracts ${\mathopen{}\left(y_i - \mu_i\right)\mathclose{}}$ times the derivative of the [ratio](https://morrison-lab.github.io/mds/algebra-sums.html#def-ratio) $r_i= d_i/ v_i$. For the [probit link](#def-probit-link), that derivative in $u_i$ is $-r_iu_i- r_i^2 \mathopen{}\left(1 - 2 \mu_i\right)\mathclose{}$. For the [logit function](https://morrison-lab.github.io/pds/probability-basics.html#def-log-odds), it is $0$.
>
> ## R
>
> Show code
>
> ``` downlit
> # probit link, from the estimate after one step
> probit_start <- glm_path[2, ] # nolint: base_subset_linter.
> u <- drop(beetle_x %*% probit_start)
> fitted_mean <- pnorm(u)
> slope <- dnorm(u)
> ratio <- slope / (fitted_mean * (1 - fitted_mean))
> residual <- beetle_y - fitted_mean
> probit_score <- crossprod(beetle_x, ratio * residual)
> expected_weight <- ratio * slope
> ratio_slope <- -ratio * u - ratio^2 * (1 - 2 * fitted_mean)
> observed_weight <- expected_weight - residual * ratio_slope
> expected_info <- crossprod(beetle_x, expected_weight * beetle_x)
> observed_info <- crossprod(beetle_x, observed_weight * beetle_x)
> probit_fisher <- probit_start + solve(expected_info, probit_score)
> probit_newton <- probit_start + solve(observed_info, probit_score)
>
> # logit link: the first step from zero has mean 1/2 and weight 1/4
> logit_info <- crossprod(beetle_x) / 4
> logit_score <- crossprod(beetle_x, beetle_y - 1 / 2)
> logit_start <- solve(logit_info, logit_score) |>
>   drop()
> u <- drop(beetle_x %*% logit_start)
> fitted_mean <- plogis(u)
> logit_weight <- fitted_mean * (1 - fitted_mean)
> logit_info <- crossprod(beetle_x, logit_weight * beetle_x)
> logit_score <- crossprod(beetle_x, beetle_y - fitted_mean)
> logit_step <- logit_start + solve(logit_info, logit_score)
>
> second_steps <- tibble::tribble(
>   ~link, ~step, ~intercept, ~slope,
>   "probit", "Fisher scoring", probit_fisher[[1]], probit_fisher[[2]],
>   "probit", "Newton-Raphson", probit_newton[[1]], probit_newton[[2]],
>   "logit", "both", logit_step[[1]], logit_step[[2]]
> )
> second_steps
> ```
>
> ## Python
>
> Show code
>
> ``` python
> from scipy.special import expit
>
> # probit link, from the estimate after one step
> probit_start = glm_steps[["intercept", "slope"]].to_numpy()[1]
> u = X @ probit_start
> fitted_mean = norm.cdf(u)
> slope = norm.pdf(u)
> ratio = slope / (fitted_mean * (1 - fitted_mean))
> residual = y - fitted_mean
> probit_score = X.T @ (ratio * residual)
> expected_weight = ratio * slope
> ratio_slope = -ratio * u - ratio**2 * (1 - 2 * fitted_mean)
> observed_weight = expected_weight - residual * ratio_slope
> expected_info = (X.T * expected_weight) @ X
> observed_info = (X.T * observed_weight) @ X
> fisher_change = np.linalg.solve(expected_info, probit_score)
> newton_change = np.linalg.solve(observed_info, probit_score)
> probit_fisher = probit_start + fisher_change
> probit_newton = probit_start + newton_change
>
> # logit link: the first step from zero has mean 1/2 and weight 1/4
> logit_info = X.T @ X / 4
> logit_score = X.T @ (y - 1 / 2)
> logit_start = np.linalg.solve(logit_info, logit_score)
> fitted_mean = expit(X @ logit_start)
> logit_weight = fitted_mean * (1 - fitted_mean)
> logit_info = (X.T * logit_weight) @ X
> logit_score = X.T @ (y - fitted_mean)
> logit_step = logit_start + np.linalg.solve(logit_info, logit_score)
>
> step_rows = [
>     ["probit", "Fisher scoring", *probit_fisher],
>     ["probit", "Newton-Raphson", *probit_newton],
>     ["logit", "both", *logit_step],
> ]
> row_names = ["link", "step", "intercept", "slope"]
> second_steps = pd.DataFrame(step_rows, columns=row_names)
> second_steps.round(4)
> #>      link            step  intercept    slope
> #> 0  probit  Fisher scoring     0.5002  17.9691
> #> 1  probit  Newton-Raphson     0.5225  18.4361
> #> 2   logit            both     0.8371  30.3835
> ```
>
> With the probit link the two steps differ: the [slope](correlation-regression.llms.md#def-slr-slope) becomes 17.97 by Fisher scoring and 18.44 by Newton-Raphson. The logit function is the [canonical link](exponential-families.llms.md#def-canonical-link) here, so [Corollary 2](#cor-glm-canonical-newton) says that the two steps are the same step, and the table needs one [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) for it.

# Definitions on this page

- [Definition 1 (Probit link)](#def-probit-link)
- [Definition 2 (Iteratively reweighted least squares for a GLM)](#def-glm-irls)

# References

\[1\]

A. J. Dobson and A. G. Barnett, *An introduction to generalized linear models*, 4th ed. CRC press, 2018. doi: [10.1201/9781315182780](https://doi.org/10.1201/9781315182780).

\[2\]

C. I. Bliss, “The calculation of the dosage-mortality curve,” *Annals of Applied Biology*, vol. 22, no. 1, pp. 134–167, 1935, doi: [10.1111/j.1744-7348.1935.tb07713.x](https://doi.org/10.1111/j.1744-7348.1935.tb07713.x).

\[3\]

H. Zhou, “Newton’s method and Fisher scoring.” Lecture notes for Biostat M257, Statistical Computing, University of California, Los Angeles, 2025. Accessed: Oct. 26, 2026. \[Online\]. Available: <https://ucla-biostat-257.github.io/2025spring/slides/23-newton/newton.html>

Back to top
