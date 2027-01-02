# Statistics for Data Science

Code

Published

Last modified: 2027-01-02 02:52:54 (PST)

These notes collect the statistics that data science courses assume.

# 1 Topics

The notes are organized in four groups of pages.

Describing data:

- [Types of variables](data.llms.md): numerical and categorical variables, scales of measurement, the taxonomy of data types, and binary and count random variables;
- [Nonparametric models](nonparametric-models.llms.md): the empirical CDF, order statistics, and sample quantiles;
- [Exploratory data analysis](exploratory-descriptive.llms.md): sample statistics, graphs, correlation, and contingency tables, illustrated with the WCGS data.

Inference:

- [Estimation](estimation.llms.md): estimands, estimators, bias, mean squared error, and standard error;
- [Constructing estimators](constructing-estimators.llms.md): [plug-in estimates](constructing-estimators.llms.md#def-plug-in-estimate), the [method of moments](constructing-estimators.llms.md#def-method-of-moments), [maximum likelihood](intro-MLEs.llms.md#def-mle), [loss minimization](constructing-estimators.llms.md#def-m-estimate), [estimating equations](constructing-estimators.llms.md#def-estimating-equation), [penalized estimates](constructing-estimators.llms.md#def-penalized-estimate), [posterior means](constructing-estimators.llms.md#def-posterior-mean), and [weighting by inclusion probabilities](constructing-estimators.llms.md#def-ipw-estimate);
- [Statistical inference](inference.llms.md): hypothesis tests, p-values, the $t$, chi-square, and $F$ distributions, confidence intervals, and how to interpret negative findings;
- [Prediction intervals](prediction-intervals.llms.md): [intervals](https://morrison-lab.github.io/mcs/chapters/subsets.html#def-interval) that contain the next [observation](exploratory-descriptive.llms.md#def-observation), with and without a [Gaussian](https://morrison-lab.github.io/pds/random-variables.html#def-normal) assumption;
- [Maximum likelihood inference](intro-MLEs.llms.md): likelihood, score, information, the asymptotic distribution of MLEs, Wald and likelihood ratio tests, and Newton-Raphson, with worked examples;
- [Properties of estimators](estimator-properties.llms.md): consistency, relative efficiency, and the Cramér–Rao lower bound.
- [Sufficiency and the Rao–Blackwell theorem](sufficiency.llms.md): sufficient statistics, the factorization theorem, and improving an unbiased estimator.

Methods:

- [Comparing means](basic-statistical-methods.llms.md): t-tests and one-way ANOVA;
- [Comparing proportions](categorical-tests.llms.md): the [chi-square test](categorical-tests.llms.md#def-chi-square-test) and [Fisher’s exact test](categorical-tests.llms.md#def-fishers-exact), and the [Cochran-Armitage test for trend](categorical-tests.llms.md#def-cochran-armitage-test) across ordered groups;
- [Stratified tables](stratified-tables.llms.md): [Simpson’s paradox](stratified-tables.llms.md#def-simpsons-paradox), the [Mantel-Haenszel odds ratio](stratified-tables.llms.md#def-mantel-haenszel-odds-ratio), and tests for tables divided into [strata](stratified-tables.llms.md#def-stratum);
- [Correlation and simple linear regression](correlation-regression.llms.md);
- [R-squared and nested regression models](r-squared-nested-models.llms.md): the [coefficient of determination](r-squared-nested-models.llms.md#def-r-squared) and the [partial F-test](r-squared-nested-models.llms.md#def-partial-f-test);
- [The bootstrap](bootstrap.llms.md);
- [Multiple testing](multiple-testing.llms.md): the family-wise error rate, the false discovery rate, the Bonferroni, Holm, and Benjamini–Hochberg procedures, and adjusted p-values;
- [Permutation tests](permutation-tests.llms.md): exchangeability, the permutation distribution, and exact and Monte Carlo permutation p-values;
- [Validating predictions](model-validation.llms.md): overfitting, generalization error, training/validation/test splits, $k$-fold and leave-one-out cross-validation, and choosing a model by cross-validation;
- [Classification and diagnostic tests](classification.llms.md): sensitivity, specificity, prevalence, and [positive](classification.llms.md#def-ppv) and [negative predictive values](classification.llms.md#def-npv);
- [Fitting generalized linear models](glm-fitting.llms.md): the score, the [expected information](intro-MLEs.llms.md#def-einf), and [iteratively reweighted least squares](glm-fitting.llms.md#def-glm-irls).

Bayesian:

- [Bayesian inference](bayesian-inference.llms.md): the Bayesian paradigm, priors, posteriors, and hierarchical models;
- [Laplace approximation and INLA](laplace-inla.llms.md): [Laplace approximations](laplace-inla.llms.md#def-laplace-approximation) of [posterior distributions](bayesian-inference.llms.md#def-posterior), and [integrated nested Laplace approximation](laplace-inla.llms.md#def-inla).

The [Markov chain Monte Carlo](https://morrison-lab.github.io/rme/chapters/mcmc.html#def-mcmc) pages moved to *Regression Models for Epidemiology*:

- [Markov Chain Monte Carlo](https://morrison-lab.github.io/rme/chapters/mcmc.html);
- [Checking MCMC Output](https://morrison-lab.github.io/rme/chapters/mcmc-diagnostics.html);
- [Fitting Models with JAGS](https://morrison-lab.github.io/rme/chapters/bayesian-examples.html);
- [Bayesian Model Averaging](https://morrison-lab.github.io/rme/chapters/bayesian-model-averaging.html).

# Comparable courses

Stanford’s statistics department posts the materials of several courses that cover the same inference topics at a more mathematical level:

- **STATS 200**, [*Introduction to Statistical Inference*](https://web.stanford.edu/class/archive/stats/stats200/stats200.1172/lectures.html) (Zhou Fan, Autumn 2016): 29 lecture PDFs on testing, maximum likelihood, the bootstrap, Bayesian analysis and regression, following Rice’s *Mathematical Statistics and Data Analysis*.
- **STATS 300A**, [*Theory of Statistics*](https://web.stanford.edu/class/stats300a/) (Andrea Montanari, Autumn 2018; see also [Lester Mackey’s 2015 scribed notes](https://web.stanford.edu/~lmackey/stats300a/)): finite-sample optimality, exponential families, and testing theory.
- **STATS 300B**, [*Theory of Statistics II*](https://web.stanford.edu/class/stats300b/lectures.html) (John Duchi, Winter 2021): slides on asymptotic statistics and concentration.
- **STATS 305B**, [*Methods for Applied Statistics*](https://web.stanford.edu/class/stats305b/) (Jonathan Taylor): contingency tables, logistic regression and generalized linear models.

UCLA’s biostatistics department posts the materials of several graduate courses on GitHub:

- [Biostat 200C, *Methods in Biostatistics C*](https://ucla-biostat-200c.github.io/2026spring/syllabus/syllabus.html) (Jin Zhou, Spring 2026): [logistic regression](https://morrison-lab.github.io/rme/chapters/logistic-regression.html#def-logistic-regression), [Poisson regression](https://morrison-lab.github.io/rme/chapters/count-regression.html#def-poisson-reg), [generalized linear models](exponential-families.llms.md#def-glm), regression trees, and mixed effects models in R.
- [Biostat 202C, *Bayesian Theory*](https://ucla-biostats-202c.github.io/schedule/schedule.html) (Andrew Holbrook): notes and slides on [conjugate priors](bayesian-inference.llms.md#def-conjugate-prior), variational inference, and [Markov chain Monte Carlo](https://morrison-lab.github.io/rme/chapters/mcmc.html#def-mcmc).
- [Biostat 203B, *Introduction to Data Science*](https://ucla-biostat-203b.github.io/2027winter/syllabus/syllabus.html) (Hua Zhou, Winter 2027): computing skills and software for large medical and public health [data sets](model-validation.llms.md#def-data-set).
- [Biostat 212A, *Statistical Learning A*](https://ucla-biostat-212a.github.io/2026winter/schedule/schedule.html) (Jin Zhou, Winter 2026): slides in R that follow *An Introduction to Statistical Learning* chapter by chapter.
- [Biostat 216, *Mathematical Methods for Biostatistics*](https://ucla-biostat-216.github.io/2024fall/syllabus/syllabus.html) (Hua Zhou, Fall 2024): linear algebra and multivariate calculus, with applications such as optimization and clustering.
- [Biostat 218, *Observational Health Data Science and Informatics*](https://ucla-biostat-218.github.io/syllabus/syllabus.html) (Marc Suchard): studies of patients that use insurance claims and electronic health records.
- [Biostat 270, *Stochastic Processes*](https://ucla-biostats-270.github.io/syllabus/syllabus.html) (Andrew Holbrook, Spring 2024): simulation methods for Brownian motion and other processes that change over time.
- [Biostat 285](https://ucla-biostats-285.github.io/syllabus/syllabus.html) (Andrew Holbrook): recent [Markov chain Monte Carlo](https://morrison-lab.github.io/rme/chapters/mcmc.html#def-mcmc) methods for large data sets and high-dimensional models.
- [Biostat M257, *Statistical Computing*](https://ucla-biostat-257.github.io/2026spring/syllabus/syllabus.html) (Hua Zhou, Spring 2026): numerical linear algebra and numerical optimization in Julia.

# 2 Origin

These notes began as the statistics appendices of [*Regression Models for Epidemiology*](https://morrison-lab.github.io/rme/), and keep those chapters’ file names, except that two long chapters are now split into several pages. Most results keep their rme `#id` anchors on the same page; the exceptions are:

- the maximum likelihood practice exercises (`exr-prac-*`), which moved from the estimation page to the maximum likelihood page;
- the null and alternative hypothesis definitions, which moved from basic statistical methods to statistical inference;
- the sample statistics (mean, median, variance, standard deviation, interquartile range, proportion, correlation) and the contingency table, which rme defined on two pages; they are now defined once, on the exploratory data analysis page, under the ids rme used on its basic statistical methods page (such as `def-sample-mean`), so the exploratory-descriptive ids from rme `def-mean`, `def-median`, `def-eda-variance`, `def-eda-sd`, `def-quantile`, `def-iqr`, and `def-correlation` are retired;
- the basic statistical methods sections on categorical outcomes, correlation and simple linear regression, and the bootstrap (such as `sec-two-group-categorical`, `sec-correlation`, `sec-simple-linear-regression`, and `sec-bootstrap-ci`), which moved to their own pages, with their ids;
- the Bayesian inference sections on computation (`sec-foundations` through `sec-dic`) and the worked examples (`sec-bayes-examples` and the sections after it), which moved back to rme.

Where these notes rely on probability or calculus, they link to the lab’s notes on [probability](https://morrison-lab.github.io/pds/) and [mathematics](https://morrison-lab.github.io/mds/) for data science, which are the canonical home for the probability and mathematics appendices of rme.

# 3 Using these notes in another site

Course sites link to these pages by URL; they do not include this repository as a git submodule. A host site that keeps a copy of this repository at its root, named `sds`, can still include fragments with paths that start with `sds/`, for example `{{< include sds/_subfiles/intro-MLEs/_def_mle.qmd >}}`. This site includes its own fragments the same way, through an `sds` symlink that points at the repository root.

Quarto resolves `@id` cross-references only within one rendered page, so a host site that links to a result here uses an explicit link, such as `[text](estimation.qmd#def-bias)`.

Back to top
