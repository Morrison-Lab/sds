# Validating Predictions

Code

- [Show All Code](javascript:void(0))

- [Hide All Code](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [View Source](javascript:void(0))

Published

Last modified: 2027-01-01 08:09:30 (PST)

# 1 Data sets, input matrices and outcome vectors

> **NOTE:**
>
> **Definition 1 (Data set)** A **data set** is a finite collection of $n$ labeled observations, that is, $n$ pairs $(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i, y_i)$, where $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$ is an input vector and $y_i$ is the corresponding outcome:
>
> $$\mathcal{D}\stackrel{\text{def}}{=}{\mathopen{}\left\{(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i, y_i) : i = 1, \ldots, n\right\}\mathclose{}} .
> \tag{1}$$

> **NOTE:**
>
> *Remark 1* (The sets we split a data set into). We divide a [data set](#def-data-set) into subsets, each with its own job. “Set” in the names training set, validation set and test set is short for “subset of the data set”. A [training/validation/test split](#def-data-splits) assigns each observation to one of them, and the [training set](#def-training-set) is the subset a fitting procedure is applied to.

> **NOTE:**
>
> **Definition 2 (Input matrix)** The **input matrix** $\mathbf{X}$ of a [data set](#def-data-set) $\mathcal{D}$ stacks the $n$ inputs $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$ as rows, with one column for each of the $p$ input variables:
>
> $$\mathbf{X}= \begin{bmatrix}
>   {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_1}^{\top} \\
>   \vdots \\
>   {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_{n}}^{\top}
> \end{bmatrix} .
> \tag{2}$$

> **NOTE:**
>
> **Definition 3 (Outcome vector)** The **outcome vector** $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}$ of a [data set](#def-data-set) $\mathcal{D}$ stacks its $n$ outcomes $y_i$:
>
> $$\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{y}}\vphantom{y}}= \begin{bmatrix} y_1 \\ \vdots \\ y_{n} \end{bmatrix} .
> \tag{3}$$

> **NOTE:**
>
> **Example 1 (The input matrix and outcome vector of the first five cars)** In the `mtcars` data frame, take the fuel economy `mpg` as the outcome $y$ and the gross horsepower `hp` and weight `wt` as the $p= 2$ inputs. The first five cars give a [data set](#def-data-set) of $n= 5$ observations.
>
> ``` downlit
> # take the first five cars from the mtcars data frame
> cars5 <- head(mtcars, 5)
>
> # stack the two inputs as columns, one row per car
> X_cars5 <- as.matrix(cars5[, c("hp", "wt")])
>
> # stack the outcomes into one vector
> y_cars5 <- cars5$mpg
>
> # show the input matrix and the outcome vector side by side
> cbind(X_cars5, mpg = y_cars5)
> #>                    hp    wt  mpg
> #> Mazda RX4         110 2.620 21.0
> #> Mazda RX4 Wag     110 2.875 21.0
> #> Datsun 710         93 2.320 22.8
> #> Hornet 4 Drive    110 3.215 21.4
> #> Hornet Sportabout 175 3.440 18.7
> ```
>
> The [input matrix](#def-input-matrix) `X_cars5` has 5 rows, one per car, and 2 columns, one per input variable. The [outcome vector](#def-outcome-vector) `y_cars5` has 5 entries, one per car.

# 2 Fitting and scoring models

> **NOTE:**
>
> **Definition 4 (Covariate)** A **[covariate](https://en.wiktionary.org/wiki/covariate)** $x$ is a variable whose value is used to [predict](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) $y$.

> **NOTE:**
>
> **Example 2 (A car’s weight)** To predict a car’s fuel economy $y$, the car’s weight is a [covariate](#def-covariate) $x$.

> **NOTE:**
>
> **Definition 5 (Mean function)** The **mean function** $\mu$ of an outcome $Y$ given a covariate $X$ maps each covariate value $x$ to the [mean of](https://morrison-lab.github.io/pds/expectation.html#def-cond-expectation) $Y$ given $X= x$:
>
> $${\mu\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}{\mathbb{E}\mathopen{}\left[Y\mid X= x\right]\mathclose{}}.
> \tag{4}$$

> **NOTE:**
>
> **Definition 6 (Mean-function model family)** A **mean-function model family** $\mathcal{M}$ is a set of functions, each of which maps a [covariate](#def-covariate) value $x$ to a candidate for the value ${\mu\mathopen{}\left(x\right)\mathclose{}}$ of the [mean function](#def-mean-function) at $x$.

> **NOTE:**
>
> **Example 3 (Polynomials of degree at most** $d$) The polynomials of degree at most $d$ form a [mean-function model family](#def-model-family) $\mathcal{M}$: each polynomial maps a [covariate](#def-covariate) value $x$ to a candidate for the value of the [mean function](#def-mean-function) at $x$, and the members differ in their coefficients.

> **NOTE:**
>
> **Definition 7 (Objective function)** An **objective function** $\mathcal{J}$ is a rule that gives each member $m$ of a [model family](#def-model-family) $\mathcal{M}$ a number computed from a [data set](#def-data-set) $\mathcal{D}$, where a smaller number means a better fit to the data:
>
> $$m\mapsto {\mathcal{J}\mathopen{}\left(m; \mathcal{D}\right)\mathclose{}}, \quad m\in \mathcal{M}.
> \tag{5}$$

> **NOTE:**
>
> **Example 4 (Residual sum of squares)** For the polynomials $m$ in [Example 3](#exm-model-family), the [residual sum of squares](correlation-regression.llms.md#def-rss) is an [objective function](#def-objective-function) $\mathcal{J}$: it gives each polynomial the sum over the observations of its squared difference from the observed outcome.

> **NOTE:**
>
> **Example 5 (Exact and exhaustive searches)** For the residual sum of squares over the polynomials in [Example 4](#exm-objective-function), solving the [normal equations](correlation-regression.llms.md#def-normal-equations) is an [optimization algorithm](https://morrison-lab.github.io/vcods/optimization-constrained.html#def-optimization-algorithm) $\mathcal{A}$ that finds the unique minimizer in one step.
>
> Trying every member of a finite model family and keeping the one with the smallest value of the objective function is another, and it ends after the last member.

> **NOTE:**
>
> **Definition 8 (Random seed)** A **random seed** $\mathfrak{s}$ is a number that fixes the sequence of random numbers a computer generates: the same seed gives the same sequence.
>
> Source: Wikipedia contributors [\[1\]](#ref-wikipedia_random_seed).

> **NOTE:**
>
> **Example 6 (Reproducing a random split)** Randomly splitting a [data set](#def-data-set) in half twice with the same [random seed](#def-random-seed) $\mathfrak{s}$ gives the same two halves. Splitting it with two different seeds gives two different splits.

> **NOTE:**
>
> **Definition 9 (Preprocessing)** The **preprocessing** $D$ of a fitting procedure is the map from [covariate](#def-covariate) values $x$ to the features $D\mathopen{}\left(x\right)\mathclose{}$ that the procedure’s [model family](#def-model-family) uses as inputs.

> **NOTE:**
>
> **Example 7 (Standardizing a covariate)** [Standardization](exploratory-descriptive.llms.md#def-standardization) is a [preprocessing](#def-preprocessing) $D$: it maps each covariate value $x$ to its standardized value.

> **NOTE:**
>
> **Definition 10 (Feature)** A **feature** is one entry of the output $D\mathopen{}\left(x\right)\mathclose{}$ of the [preprocessing](#def-preprocessing) $D$: a value that the [model family](#def-model-family) receives as input. With no preprocessing, the features are the [covariates](#def-covariate).

> **NOTE:**
>
> **Example 8 (Features of a quadratic fit)** Let the one [covariate](#def-covariate) be a patient’s age $x$. The [preprocessing](#def-preprocessing) $D\mathopen{}\left(x\right)\mathclose{} = {\mathopen{}\left[1, x, x^2\right]\mathclose{}}^{\top}$ has three [features](#def-feature): $1$, $x$ and $x^2$. The covariate is one number, and the [model family](#def-model-family) receives three.

> **NOTE:**
>
> **Definition 11 (Design vector (model vector, regressor vector))** The **design vector** of an [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\in \mathbb{R}^{p}$, also called its **model vector** or its **regressor vector**, for a [mean-function model family](#def-model-family) whose members are indexed by a coefficient vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}\in \mathbb{R}^{p^{*}}$ and whose value at each input is a [linear function](https://morrison-lab.github.io/lads/linear-algebra-linear-maps.html#def-linear-map) of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$, is the vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{D}}\vphantom{D}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) \in \mathbb{R}^{p^{*}}$ whose [dot product](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-dot-product) with every $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ is the value at $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ of the member that $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ indexes:
>
> $$\mu_{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}}\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}\right)\mathclose{} = \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{D}}\vphantom{D}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) \cdot \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}. \tag{6}$$

> **NOTE:**
>
> **Example 9 (The design vector of the first car in `mtcars`)**
>
> The [linear regression models](correlation-regression.llms.md#def-linear-regression) of fuel economy `mpg` on gross horsepower `hp` and weight `wt`, as in [Example 1](#exm-input-matrix), are indexed by the coefficient vector $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}= {\mathopen{}\left[\beta_{0}, \beta_{\text{hp}}, \beta_{\text{wt}}\right]\mathclose{}}^{\top}$, so $p^{*}= 3$. At the [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}= {\mathopen{}\left[\text{hp}, \text{wt}\right]\mathclose{}}^{\top}$, the [mean function](#def-mean-function) that $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$ indexes has the value $\beta_{0}+ \beta_{\text{hp}} \cdot \text{hp} + \beta_{\text{wt}} \cdot \text{wt}$, so the [design vector](#def-design-vector) of $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}$ is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{D}}\vphantom{D}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = {\mathopen{}\left[1, \text{hp}, \text{wt}\right]\mathclose{}}^{\top}$. The first [observation](exploratory-descriptive.llms.md#def-observation) in `mtcars`, the Mazda RX4, has $\text{hp} = 110$ and $\text{wt} = 2.62$, so its design vector is:
>
> ``` downlit
> first_input <- c(mtcars$hp[1], mtcars$wt[1])
> first_design_vector <- c(1, first_input)
> first_design_vector
> #> [1]   1.00 110.00   2.62
> ```

> **NOTE:**
>
> **Example 10 (An input that is not its own design vector)**
>
> For the [linear regression models](correlation-regression.llms.md#def-linear-regression) with an [intercept](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept) in [Example 9](#exm-design-vector), the [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}= {\mathopen{}\left[110, 2.62\right]\mathclose{}}^{\top}$ of the first car is not its own [design vector](#def-design-vector). It has $p= 2$ entries, not $p^{*}= 3$, so it has no [dot product](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-dot-product) with $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\beta}}\vphantom{\beta}}$, and it has no entry to pair with the [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term) $\beta_{0}$. The design vector of this input is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{D}}\vphantom{D}}(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}) = {\mathopen{}\left[1, 110, 2.62\right]\mathclose{}}^{\top}$.

> **NOTE:**
>
> *Remark 2* (Covariates, features and the design vector). A [covariate](#def-covariate) is a variable as it was measured, such as a person’s age. The [preprocessing](#def-preprocessing) $D$ turns the covariates into the [features](#def-feature), and in a [model family](#def-model-family) that uses features, the [design vector](#def-design-vector) lists one [input](https://morrison-lab.github.io/pds/loss-risk.html#def-input)’s features. In a model family with an [intercept term](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-intercept-term) $\beta_{0}$, the design vector also has the entry $1$, which multiplies $\beta_{0}$, and these notes count that $1$ as a feature too. For the quadratic fit in [Example 8](#exm-feature), the covariate is age, and the design vector is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{D}}\vphantom{D}}(x) = {\mathopen{}\left[1, x, x^2\right]\mathclose{}}^{\top}$.
>
> James et al. [\[2, p. 15\]](#ref-james2023introduction) names the inputs “predictors, independent variables, features, or sometimes just variables”. The book calls a constructed term, such as $\text{age} \cdot \text{income}$ or $\text{age}^2$, another [predictor](#def-feature) [\[2, pp. 95, 294\]](#ref-james2023introduction). So the book does not separate covariates from features. These notes keep them apart where the difference changes the count or the meaning of the inputs.

> **NOTE:**
>
> **Definition 12 (Tuning parameter)** A **tuning parameter** is a setting $\lambda$ that the analyst fixes before the model is fitted, rather than one computed from the data, and that selects one [prediction function](https://morrison-lab.github.io/pds/expectation.html#def-prediction) from a family:
>
> $${\hat{y}\mathopen{}\left(x\right)\mathclose{}} = {{\hat{y}_{\lambda}}\mathopen{}\left(x\right)\mathclose{}}.
> \tag{7}$$
>
> Source: Wikipedia contributors [\[3\]](#ref-wikipedia_hyperparameter_machine_learning).

> **NOTE:**
>
> **Definition 13 (Fitted model)** A **fitted model** $\hat{m}$ is a member of a [model family](#def-model-family) $\mathcal{M}$ that has been chosen to describe a [data set](#def-data-set) $\mathcal{D}$.

> **NOTE:**
>
> **Example 11 (A fitted line)** A line chosen to describe the weights and fuel economies of the cars in the `mtcars` [data set](#def-data-set) $\mathcal{D}$ is a [fitted model](#def-fitted-model) $\hat{m}$.

> **NOTE:**
>
> **Definition 14 (Prediction rule )**
>
> A **prediction rule** is a [fitted model](#def-fitted-model) $\hat{m}$ that is used to [predict](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) at a new [covariate](#def-covariate) value $x$. Its [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) is $\hat{m}\mathopen{}\left(x\right)\mathclose{}$.
>
> In words, the prediction rule takes a new covariate value and returns the fitted model’s value there.

> **NOTE:**
>
> **Example 12 (A fitted line used to predict )** Take the line from [Example 11](#exm-fitted-model). Using it to [predict](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) the fuel economy of a car that is not in the `mtcars` [data set](#def-data-set) makes it a [prediction rule](#def-prediction-rule). Using it only to describe the cars in the data set makes no [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value), so there it is a [fitted model](#def-fitted-model) and not a prediction rule.

> **NOTE:**
>
> **Definition 15 (Fitting procedure)** A **fitting procedure** $g$ is a [function](https://morrison-lab.github.io/mcs/functions.html#def-function) that, given any [data set](#def-data-set) $\mathcal{D}$, produces the [fitted model](#def-fitted-model) $\hat{m}= {g\mathopen{}\left(\mathcal{D}\right)\mathclose{}}$:
>
> $$\mathcal{D}
> \mapsto
> \hat{m}
> = {g\mathopen{}\left(\mathcal{D}\right)\mathclose{}}.
> \tag{8}$$
>
> A fitting procedure is specified by these inputs:
>
> - [model family](#def-model-family) $\mathcal{M}$;
> - [objective function](#def-objective-function) $\mathcal{J}$;
> - [optimization algorithm](https://morrison-lab.github.io/vcods/optimization-constrained.html#def-optimization-algorithm) $\mathcal{A}$;
> - [random seed](#def-random-seed) $\mathfrak{s}$;
> - [tuning parameters](#def-tuning-parameter) $\lambda$;
> - [preprocessing](#def-preprocessing) $D$.

> **NOTE:**
>
> **Example 13 (Inputs of least-squares polynomial fitting)** The least-squares [fitting procedure](#def-fitting-procedure) $g$ for polynomials of degree $d$ is specified by these inputs:
>
> - [model family](#def-model-family) $\mathcal{M}$: the polynomials of degree at most $d$;
> - [objective function](#def-objective-function) $\mathcal{J}$: the [residual sum of squares](correlation-regression.llms.md#def-rss);
> - [optimization algorithm](https://morrison-lab.github.io/vcods/optimization-constrained.html#def-optimization-algorithm) $\mathcal{A}$: solving the [normal equations](correlation-regression.llms.md#def-normal-equations);
> - [random seed](#def-random-seed) $\mathfrak{s}$: none, since nothing is random;
> - [tuning parameter](#def-tuning-parameter) $\lambda$: the degree $d$;
> - [preprocessing](#def-preprocessing) $D$: none.

> **NOTE:**
>
> **Definition 16 (Training set)** A **training set** is the data to which a [fitting procedure](#def-fitting-procedure) is applied: $n$ observations, written as an ordered list indexed by a set $I$ of $n$ observation numbers:
>
> $$\mathcal{T}\stackrel{\text{def}}{=}\mathopen{}\left((\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_{i}, y_{i})\right)\mathclose{}_{i\in I}, \quad \mathopen{}\left|I\right|\mathclose{} = n.
> \tag{9}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_training_validation_and_test_data_sets).

> **NOTE:**
>
> *Remark 3* (Source: Training set). Hastie et al. [\[5, Sec. 7.2\]](#ref-hastie2009elements), who also write the training set as $\mathcal{T}$.

> **NOTE:**
>
> *Remark 4* (Notation for the fitted model from a training set). The [fitted model](#def-fitted-model) ${\hat{y}_{\mathcal{T}}}$ that a [fitting procedure](#def-fitting-procedure) $g$ produces from the [training set](#def-training-set) $\mathcal{T}$ is written $\hat{y}$, without the subscript when the training set is the one in use:
>
> $$\hat{y}\stackrel{\text{def}}{=}{\hat{y}_{\mathcal{T}}}.
> \tag{10}$$

> **NOTE:**
>
> **Definition 17 (Prediction function family (hypothesis class, hypothesis space))** A **prediction function family** $\mathcal{Y}$ (also called a **hypothesis class** or a **hypothesis space**) is a set of functions, each of which maps a [covariate](#def-covariate) value $x$ to a [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) of the [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome).

> **NOTE:**
>
> **Example 14 (Polynomials as prediction functions)** Predicting the outcome at a covariate value $x$ by the value at $x$ of a polynomial of degree at most $d$ makes the polynomials of [Example 3](#exm-model-family) a [prediction function family](#def-prediction-function-family) $\mathcal{Y}$. The same functions are the members of a [mean-function model family](#def-model-family) $\mathcal{M}$ when each one is a candidate for the mean function, and the members of $\mathcal{Y}$ when each one is a candidate for how to predict.

> **NOTE:**
>
> **Definition 18 (New observation)** A **new observation** $(X_{*}, Y_{*})$ relative to a [training set](#def-training-set) $\mathcal{T}$ is a covariate value and an outcome drawn from the same population as the observations of $\mathcal{T}$, and [statistically independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of $\mathcal{T}$. The subscript $*$ marks a quantity of the new observation, as in $X_{*}$ and $Y_{*}$, and distinguishes it from the indexed observations $(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_{i}, y_{i})$ of $\mathcal{T}$. It is the [new observation](https://morrison-lab.github.io/pds/expectation.html#def-new-observation) of the pds notes, where the data used to choose the [prediction function](https://morrison-lab.github.io/pds/expectation.html#def-prediction) is $\mathcal{T}$, to which a [fitting procedure](#def-fitting-procedure) is applied.

> **NOTE:**
>
> **Example 15 (A new observation for the first five cars)** Take the first five cars of `mtcars` as the [training set](#def-training-set), with the gross horsepower `hp` and weight `wt` as the covariate values and the fuel economy `mpg` as the outcome, as in [Example 1](#exm-input-matrix). Treat the sixth car as a new observation: a car from the same population that was not used to form the training set.
>
> ``` downlit
> # the sixth car is not among the five training cars
> new_car <- mtcars |>
>   dplyr::slice(6) |>
>   dplyr::select(hp, wt, mpg)
> new_car
> ```
>
> Its covariate value is $X_{*}= (105, 3.46)$ and its outcome is $Y_{*}= 18.1$.

> **NOTE:**
>
> **Definition 19 (Predictive model)** A **[predictive model](https://en.wikipedia.org/wiki/Predictive_modelling)** is a [model family](#def-model-family) or [fitted model](#def-fitted-model) whose purpose is to [predict](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) the [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) of [new observations](#def-new-observation). Its quality is judged by its [prediction error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) on new observations, not by whether its form describes how the outcome arises.

> **NOTE:**
>
> **Example 16 (Polynomials as predictive models)** The [polynomials](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-polynomial) of [Example 14](#exm-prediction-function-family) are a [predictive model](#def-predictive-model) when we choose among them by their [prediction error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) on [new observations](#def-new-observation). They are not a [scientific model](estimation.llms.md#def-scientific-model) of the outcome: a polynomial of high [degree](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-polynomial-degree) can [predict](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) well without describing any physical condition or change.

> **NOTE:**
>
> **Definition 20 (Noise of an outcome conditional on covariates)** Let $\mathopen{}\left(X, Y\right)\mathclose{}$ be the [covariate](#def-covariate) and the outcome of one observation from a [population](exploratory-descriptive.llms.md#def-population), and let $\mu$ be the [mean function](#def-mean-function) of $Y$ given $X$.
>
> The **[noise](https://en.wiktionary.org/wiki/noise)** $\varepsilon$ of $Y$ [conditional on](https://morrison-lab.github.io/pds/expectation.html#def-cond-expectation) $X$ is the [deviation](https://morrison-lab.github.io/pds/variance-covariance.html#def-deviation-pop-mean) of the outcome $Y$ from the mean function value ${\mu\mathopen{}\left(X\right)\mathclose{}}$ at the observation’s own covariate value:
>
> $$\varepsilon\stackrel{\text{def}}{=}Y- {\mu\mathopen{}\left(X\right)\mathclose{}}.
> \tag{11}$$

> **NOTE:**
>
> **Example 17 (The noise of one observation)** Suppose an observation has the [covariate](#def-covariate) value $X= x$ with [mean function](#def-mean-function) value ${\mu\mathopen{}\left(x\right)\mathclose{}} = 5$. If its outcome is $Y= 5.3$, its [noise](#def-noise) is $\varepsilon= 5.3 - 5 = 0.3$. If its outcome is $Y= 4.6$, its noise is $\varepsilon= 4.6 - 5 = -0.4$. The observation may belong to a [training set](#def-training-set) or be a [new observation](#def-new-observation): the definition does not distinguish them.

> **NOTE:**
>
> *Remark 5* (The noise depends on which covariates it is conditional on). The [covariate](#def-covariate) $X$ in the definition of the [noise](#def-noise) can be a vector of several covariates. The noise is defined only once the covariates in $X$ are chosen. Adding a covariate to $X$ can change the [mean function](#def-mean-function) $\mu$, and with it the noise of the same [observation](exploratory-descriptive.llms.md#def-observation). With no covariates, the mean function is the [constant](https://morrison-lab.github.io/mds/algebra-exponentials.html#def-constant-function) ${\mathbb{E}\mathopen{}\left[Y\right]\mathclose{}}$, and the noise is the [marginal noise](https://morrison-lab.github.io/pds/variance-covariance.html#rem-conditional-marginal-noise) $Y- {\mathbb{E}\mathopen{}\left[Y\right]\mathclose{}}$.

> **NOTE:**
>
> **Theorem 1 (The noise has population mean zero)** Given $X_{*}= x$, the [noise](#def-noise) $\varepsilon$ has [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $0$:
>
> $${\mathbb{E}\mathopen{}\left[\varepsilon\mid X_{*}= x\right]\mathclose{}} = 0.
> \tag{12}$$

> **NOTE:**
>
> *Proof*. Take every expectation to be [conditional](https://morrison-lab.github.io/pds/expectation.html#def-cond-expectation) on $X_{*}= x$. The value ${\mu\mathopen{}\left(x\right)\mathclose{}}$ is a constant given $X_{*}= x$.
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\varepsilon\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[Y_{*}- {\mu\mathopen{}\left(x\right)\mathclose{}}\right]\mathclose{}}
> && \text{(definition of the noise)} \\
> &= {\mathbb{E}\mathopen{}\left[Y_{*}\right]\mathclose{}} - {\mu\mathopen{}\left(x\right)\mathclose{}}
> && \text{(linearity of expectation; a constant is its own mean)} \\
> &= {\mu\mathopen{}\left(x\right)\mathclose{}} - {\mu\mathopen{}\left(x\right)\mathclose{}}
> && \text{(definition of the mean function)} \\
> &= 0
> && \text{(} a - a = 0 \text{)}
> \end{aligned}$$

> **NOTE:**
>
> **Example 18 (A new outcome that is 4 or 6 with equal probability)** Suppose a new outcome at $x$ is $4$ or $6$, each with [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) $1/2$. Its [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) is ${\mu\mathopen{}\left(x\right)\mathclose{}} = 5$, so its [noise](#def-noise) is $-1$ or $+1$, each with probability $1/2$. The population mean of the noise is $\mathopen{}\left(-1\right)\mathclose{} \cdot \frac{1}{2} + 1 \cdot \frac{1}{2} = 0$, as [Theorem 1](#thm-noise-mean-zero) says.

> **NOTE:**
>
> **Definition 21 (Loss of a fitted model on an observation)** The **loss** of a [fitted model](#def-fitted-model) $\hat{y}$ on an observation $(x_{i}, y_{i})$ is the cost, under a [loss function](https://morrison-lab.github.io/pds/expectation.html#def-loss-function) $L$, of its prediction ${\hat{y}\mathopen{}\left(x_{i}\right)\mathclose{}}$ of the outcome $y_{i}$:
>
> $$\ell_{i}\mathopen{}\left(\hat{y}\right)\mathclose{} \stackrel{\text{def}}{=}{L\mathopen{}\left(y_{i}, {\hat{y}\mathopen{}\left(x_{i}\right)\mathclose{}}\right)\mathclose{}}.
> \tag{13}$$
>
> The subscript names the observation, a member of a family of losses, and the parentheses hold the fitted model the loss is evaluated at. The index $*$ names the new observation $(X_{*}, Y_{*})$, so $\ell_{*}\mathopen{}\left(\hat{y}\right)\mathclose{} = {L\mathopen{}\left(Y_{*}, {\hat{y}\mathopen{}\left(X_{*}\right)\mathclose{}}\right)\mathclose{}}$. When the [fitted model](#def-fitted-model) is clear from context, we write $\ell_{i}$ for $\ell_{i}\mathopen{}\left(\hat{y}\right)\mathclose{}$.

> **NOTE:**
>
> *Remark 6* (Squared-error loss). Each error that this page defines can use any [loss](#def-observation-loss). The examples, the exercises, and the bias-variance decomposition use [*squared-error loss*](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss) unless they say otherwise:
>
> $${L\mathopen{}\left(y, \hat{y}\right)\mathclose{}} = {\mathopen{}\left(\hat{y} - y\right)\mathclose{}}^{2}
> \tag{14}$$
>
> Then the loss on an [observation](exploratory-descriptive.llms.md#def-observation) is the [square](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of its [prediction error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error):
>
> $$\ell_{i} = {{\mathbb{e}_{i}\mathopen{}\left(\hat{y}\right)\mathclose{}}}^2
> \tag{15}$$
>
> So each average loss below is a [sample mean squared error](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse).

> **NOTE:**
>
> **Definition 22 (Generalization error)** The **generalization error** of a [fitted model](#def-fitted-model) $\hat{y}$ fitted to a [training set](#def-training-set) $\mathcal{T}$ is its expected [loss](#def-observation-loss) $\ell_{*}$ on a [new observation](#def-new-observation) $(X_{*}, Y_{*})$, with $\mathcal{T}$ held fixed:
>
> $$\operatorname{Err}_{\mathcal{T}} \stackrel{\text{def}}{=}{\mathbb{E}\mathopen{}\left[\ell_{*} \mid \mathcal{T}\right]\mathclose{}}.
> \tag{16}$$
>
> Source: Wikipedia contributors [\[6\]](#ref-wikipedia_generalization_error).

> **NOTE:**
>
> *Remark 7* (Source: Generalization error). The risk form follows Brian Hutchinson’s Fall 2025 lecture notes; the conditional form, with the training set held fixed, follows Hastie et al. [\[5, Sec. 7.2\]](#ref-hastie2009elements).

> **NOTE:**
>
> **Definition 23 (Held-out set (hold-out set))** A **held-out set** for a [training set](#def-training-set) $\mathcal{T}$ is a list of $m$ further observations, none of them in $\mathcal{T}$, that the [fitting procedure](#def-fitting-procedure) does not use and on which the [fitted model](#def-fitted-model) $\hat{y}$ is scored:
>
> $$\mathopen{}\left((x_{*,1}, y_{*,1}), \ldots, (x_{*,m}, y_{*,m})\right)\mathclose{}.
> \tag{17}$$

> **NOTE:**
>
> *Remark 8* (Source: Held-out set (hold-out set)). Also called a **hold-out set** [\[7, Sec. 5.1.1\]](#ref-james2021islr2e).

> **NOTE:**
>
> **Definition 24 (Root mean squared error of predictions)** The **sample root mean squared error (sRMSE)** of predictions, also called their **root mean squared error**, $\hat{y}_1, \ldots, \hat{y}_n$ of observed outcomes $y_1, \ldots, y_n$ is the [square root](https://morrison-lab.github.io/mds/algebra-basics.html#def-square-root) of their [sMSE](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse):
>
> $${\operatorname{sRMSE}\mathopen{}\left(\hat{y}\right)\mathclose{}} \stackrel{\text{def}}{=}\sqrt{{\operatorname{sMSE}\mathopen{}\left(\hat{y}\right)\mathclose{}}}.
> \tag{18}$$

> **NOTE:**
>
> **Definition 25 (Empirical risk)** The **empirical risk** of a [fitted model](#def-fitted-model) $\hat{y}$ on a set of $n$ observations is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of its [loss](#def-observation-loss) on those observations, the data counterpart of the [risk](https://morrison-lab.github.io/pds/expectation.html#def-risk), which is the expected loss:
>
> $${\hat{R}\mathopen{}\left(\hat{y}\right)\mathclose{}} \stackrel{\text{def}}{=}\frac{1}{n} \sum_{i=1}^n\ell_{i}\mathopen{}\left(\hat{y}\right)\mathclose{}.
> \tag{19}$$
>
> A subscript names the set the empirical risk is evaluated on, as in $\hat{R}_{\mathcal{T}}$ for a [training set](#def-training-set) $\mathcal{T}$.

> **NOTE:**
>
> **Example 19 (Empirical risk of a birth-weight model under squared error)**
>
> The `birthwt` data record the birth weight in grams of babies born at Baystate Medical Center in Springfield, Massachusetts [\[8\]](#ref-hosmer1989applied), as distributed in R’s `MASS` package [\[9\]](#ref-venables2002modern). We fit a [linear regression](correlation-regression.llms.md#def-linear-regression) of birth weight on the mother’s weight at her last menstrual period and her smoking status. We use every third row as the [held-out set](#def-held-out-set) and fit on the remaining rows, the [training set](#def-training-set). The [loss](#def-observation-loss) is the [squared error](https://morrison-lab.github.io/pds/loss-risk.html#def-squared-error-loss), so the [empirical risk](#def-empirical-risk) is the mean of the [squared prediction errors](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-squared-prediction-error).
>
> ## R
>
> ``` downlit
> birthwt <- read.csv("data/birthwt.csv")
> is_held_out <- seq_len(nrow(birthwt)) %% 3 == 0
>
> fit_bwt <- lm(bwt ~ lwt + smoke, data = birthwt[!is_held_out, ])
>
> empirical_risk <- function(data) {
>   mean((data$bwt - predict(fit_bwt, newdata = data))^2)
> }
>
> empirical_risks <- c(
>   training = empirical_risk(birthwt[!is_held_out, ]),
>   held_out = empirical_risk(birthwt[is_held_out, ])
> )
> empirical_risks
> #> training held_out 
> #>   488365   503649
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> import statsmodels.formula.api as smf
>
> birthwt = pd.read_csv("data/birthwt.csv")
> is_held_out = (np.arange(1, len(birthwt) + 1) % 3 == 0)
>
> fit_bwt = smf.ols("bwt ~ lwt + smoke", data=birthwt[~is_held_out]).fit()
>
>
> def empirical_risk(data):
>     return ((data["bwt"] - fit_bwt.predict(data)) ** 2).mean()
>
>
> empirical_risks = {
>     "training": empirical_risk(birthwt[~is_held_out]),
>     "held_out": empirical_risk(birthwt[is_held_out]),
> }
> empirical_risks
> #> {'training': np.float64(488364.99564830225), 'held_out': np.float64(503648.7535191132)}
> ```
>
> Of the 189 babies, 126 are in the [training set](#def-training-set). The [fitted model](#def-fitted-model) has an [empirical risk](#def-empirical-risk) of 488,365 squared grams on the training set and 503,649 squared grams on the [held-out set](#def-held-out-set). On the training set, the [root mean squared error](#def-prediction-rmse) is 699 grams, the root of the training empirical risk.

> **NOTE:**
>
> **Definition 26 (Training error)** The **training error** of a [fitted model](#def-fitted-model) $\hat{y}$ is its [empirical risk](#def-empirical-risk) $\hat{R}_{\mathcal{T}}\mathopen{}\left(\hat{y}\right)\mathclose{}$ on the [training set](#def-training-set) $\mathcal{T}$ used to fit it:
>
> $$\overline{\operatorname{err}}\stackrel{\text{def}}{=}\hat{R}_{\mathcal{T}}\mathopen{}\left(\hat{y}\right)\mathclose{}.
> \tag{20}$$

> **NOTE:**
>
> *Remark 9* (Source: Training error). Hastie et al. [\[5, Sec. 7.2\]](#ref-hastie2009elements), who write the training error as $\overline{\text{err}}$ and define it for any loss.

# 3 Overfitting

> **NOTE:**
>
> **Exercise 1 (Training error versus error on new cars)** The built-in `mtcars` data frame has $n= 32$ cars. Fit four models for fuel efficiency `mpg` as a polynomial in weight `wt`, of degree 1, 2, 3, and 4, using only the first 20 rows as the [training set](#def-training-set). For each model, compute the [sRMSE](#def-prediction-rmse) of its predictions on the 20 training rows and on the remaining 12 rows, a [held-out set](#def-held-out-set).
>
> 1.  Which degree has the smallest training sRMSE?
> 2.  Which degree has the smallest sRMSE on the 12 held-out rows?
> 3.  Do the terms added beyond degree 2 improve predictions for the held-out cars?

> **NOTE:**
>
> *Solution 1*.
>
> ``` downlit
> train_cars <- mtcars[1:20, ]
> held_out_cars <- mtcars[21:32, ]
>
> prediction_mse <- function(model, data) {
>   response_only <- stats::update(stats::formula(model), . ~ 1)
>   y <- stats::model.response(stats::model.frame(response_only, data))
>   mean((predict(model, newdata = data) - y)^2)
> }
>
> rmse <- function(model, data) {
>   sqrt(prediction_mse(model, data))
> }
>
> overfitting_results <- tibble::tibble(degree = 1:4) |>
>   dplyr::mutate(
>     fit = purrr::map(
>       degree,
>       \(d) lm(mpg ~ poly(wt, d, raw = TRUE), data = train_cars)
>     ),
>     training_RMSE = purrr::map_dbl(fit, rmse, data = train_cars),
>     held_out_RMSE = purrr::map_dbl(fit, rmse, data = held_out_cars)
>   ) |>
>   dplyr::select(-fit)
>
> overfitting_results
> ```
>
> Show code
>
> ``` downlit
> best_train <- overfitting_results$degree[
>   which.min(overfitting_results$training_RMSE)
> ]
> best_held_out <- overfitting_results$degree[
>   which.min(overfitting_results$held_out_RMSE)
> ]
>
> c(best_train = best_train, best_held_out = best_held_out)
> #>    best_train best_held_out 
> #>             4             2
> ```
>
> 1.  The smallest training sRMSE is at degree 4. Each model contains the previous one as a special case, so its training sRMSE cannot increase as the degree grows.
>
> 2.  The smallest held-out sRMSE is at degree 2.
>
> 3.  No. Going from degree 2 to degree 3 or 4 lowers the training sRMSE a little but leaves the held-out sRMSE essentially unchanged (it does not fall below its degree-2 value). The terms beyond degree 2 improve the fit to the 20 training cars without improving predictions for the 12 held-out cars. Degree 1 to degree 2 is different: there the held-out sRMSE also falls.

> **NOTE:**
>
> **Definition 27 (Overfitting)** **Overfitting** occurs when a [fitted model](#def-fitted-model) fits its [training set](#def-training-set) well but predicts poorly for [new observations](#def-new-observation).
>
> Source: Wikipedia contributors [\[10\]](#ref-wikipedia_overfitting).

> **NOTE:**
>
> **Example 20 (Overfitting in polynomial fits to cars)** In [Exercise 1](#exr-overfitting), the terms beyond degree 2 fit the 20 training cars more closely but do not predict the 12 held-out cars better. The effect is small here: it is the beginning of overfitting, not a dramatic case.

> **NOTE:**
>
> **Example 21 (Polynomial degree)** In [Exercise 1](#exr-overfitting), least squares computes the coefficients of each polynomial from the 20 training cars, but the degree $d$ is fixed before the fit. So the degree is a [tuning parameter](#def-tuning-parameter) of least-squares polynomial fitting, and the four fits are $g_{1}, g_{2}, g_{3}, g_{4}$ with $\lambda= d$.

# 4 Generalization error

> **NOTE:**
>
> **Exercise 2 (Score a fitted model on a car it has not seen)** A [fitted model](#def-fitted-model) $\hat{y}$ has been fitted to a [training set](#def-training-set) $\mathcal{T}$ of $n$ observations, such as the 20 training cars of [Exercise 1](#exr-overfitting). A new car $(X_{*}, Y_{*})$ is then drawn from the same population, independently of $\mathcal{T}$.
>
> 1.  Holding $\mathcal{T}$ fixed, write the average [loss](#def-observation-loss) $\ell_{*}$ that $\hat{y}$ would incur over all such new cars, as an expectation. Then write it for squared-error loss, as the average [squared prediction error](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-squared-prediction-error).
> 2.  Which parts of your expression do you know, and which do you not know?
> 3.  The training sRMSE of [Exercise 1](#exr-overfitting) is the square root of the [training error](#def-training-mse) $\overline{\operatorname{err}}$ under squared-error loss. What does $\overline{\operatorname{err}}$ use in place of your expectation?

> **NOTE:**
>
> *Solution 2*.
>
> 1.  Average the loss over the distribution of $(X_{*}, Y_{*})$, with $\mathcal{T}$, and so the [fitted model](#def-fitted-model) $\hat{y}$, held fixed:
>
>     $${\mathbb{E}\mathopen{}\left[\ell_{*} \mid \mathcal{T}\right]\mathclose{}}.$$
>
>     For squared-error loss, the loss is the squared prediction error:
>
>     $${\mathbb{E}\mathopen{}\left[{{\mathbb{e}_{*}\mathopen{}\left(\hat{y}\right)\mathclose{}}}^2 \mid \mathcal{T}\right]\mathclose{}}. \tag{21}$$
>
> 2.  The fitted model $\hat{y}$ is known, because we fitted it. The joint distribution of $(X_{*}, Y_{*})$ is unknown, so the expectation cannot be computed. If we knew that distribution, we would not need data to [estimate](estimation.llms.md#def-estimate) the [true mean function](#def-mean-function) ${\mu\mathopen{}\left(x\right)\mathclose{}}$ of the outcome variable given the input value $x$.
>
> 3.  The training error $\overline{\operatorname{err}}$ replaces the expectation over new cars with an average over the $n$ training cars. Those cars are draws from the same population, but they are not independent of $\mathcal{T}$: they *are* $\mathcal{T}$, and $\hat{y}$ was chosen to fit them.

> **NOTE:**
>
> **Definition 28 (Expected generalization error (expected prediction error, expected test error))** The **expected generalization error** of a [fitting procedure](#def-fitting-procedure) $g$ at training-set size $n$ is the mean, over [training sets](#def-training-set) $\mathcal{T}$ of $n$ observations drawn independently from the population, of the [generalization error](#def-generalization-error) of the [fitted model](#def-fitted-model) that $g$ produces from $\mathcal{T}$:
>
> $${\operatorname{Err}^{g}\mathopen{}\left(n\right)\mathclose{}} \stackrel{\text{def}}{=}{\mathbb{E}\mathopen{}\left[\operatorname{Err}_{\mathcal{T}}\right]\mathclose{}},
> \quad
> \mathcal{T}= \mathopen{}\left((X_{i}, Y_{i})\right)\mathclose{}_{i\in I}, \quad \mathopen{}\left|I\right|\mathclose{} = n.
> \tag{22}$$

> **NOTE:**
>
> *Remark 10* (Source: Expected generalization error (expected prediction error, expected test error)). Also called the **expected prediction error** or **expected test error** [\[5, Sec. 7.2\]](#ref-hastie2009elements). Hastie et al. write the quantity as $\operatorname{Err}$, without the argument $n$.

> **NOTE:**
>
> **Definition 29 (Distribution model)** A **distribution model** $P$ for an outcome $Y$ given a [covariate](#def-covariate) $X$ gives each covariate value $x$ a probability distribution for $Y$ given $X= x$, specified by its [cumulative distribution function](https://morrison-lab.github.io/pds/random-variables.html#def-cdf). The [mean function](#def-mean-function) $\mu_{P}$ of $P$ maps each covariate value $x$ to the mean of that distribution:
>
> $${\mu_{P}\mathopen{}\left(x\right)\mathclose{}}
> \stackrel{\text{def}}{=}{\mathbb{E}_{P}\mathopen{}\left[Y\mid X= x\right]\mathclose{}}.
> \tag{23}$$

> **NOTE:**
>
> **Example 22 (A normal distribution model with a mean function)** Let $m$ be a [mean-function model](#def-model-family) (a line, for instance) and $\sigma^2> 0$ a variance. The distribution model $P$ that gives each covariate value $x$ the [normal distribution](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with mean ${m\mathopen{}\left(x\right)\mathclose{}}$ and variance $\sigma^2$ is
>
> $$Y\mid X= x
> \sim {\operatorname{N}\mathopen{}\left({m\mathopen{}\left(x\right)\mathclose{}}, \sigma^2\right)\mathclose{}}.
> \tag{24}$$
>
> The mean parameter of a normal distribution is its mean, so [Equation 27](#eq-distribution-model-mean-function) gives
>
> $${\mu_{P}\mathopen{}\left(x\right)\mathclose{}}
> = {m\mathopen{}\left(x\right)\mathclose{}}.
> \tag{25}$$
>
> The mean function $m$ is the component of $P$ that says where the outcome is centered, and $\sigma^2$ is the component that says how far it spreads.

> **NOTE:**
>
> **Definition 30 (Distribution model family)** A **distribution model family** $\mathcal{P}$ is a set of [distribution models](#def-distribution-model). The [mean functions](#def-mean-function) of its members form the set
>
> $$\mathopen{}\left\{\mu_{P} : P\in \mathcal{P}\right\}\mathclose{}.
> \tag{26}$$

> **NOTE:**
>
> **Example 23 (Normal distribution models with polynomial mean functions)** The normal distribution models of [Example 25](#exm-distribution-model) whose mean function $m$ is a polynomial of degree at most $d$, with any variance $\sigma^2> 0$, form a [distribution model family](#def-distribution-model-family) $\mathcal{P}$. By [Equation 29](#eq-normal-distribution-model-mean-function), the set of mean functions in [Equation 30](#eq-distribution-model-family-mean-functions) is the set of polynomials of degree at most $d$ of [Example 3](#exm-model-family).

> **NOTE:**
>
> **Definition 31 (Fitted distribution model)** A **fitted distribution model** $\hat{P}$ is a member of a [distribution model family](#def-distribution-model-family) $\mathcal{P}$ that has been chosen to describe a [data set](#def-data-set) $\mathcal{D}$.

> **NOTE:**
>
> **Example 24 (A fitted normal distribution model)** Choosing both a line and a variance to describe the weights and fuel economies of the cars in the `mtcars` [data set](#def-data-set) $\mathcal{D}$ gives a [fitted distribution model](#def-fitted-distribution-model) $\hat{P}$ in the family of [Example 26](#exm-distribution-model-family) with polynomial degree $d= 1$. Its mean function $\mu_{\hat{P}}$ is the fitted line of [Example 11](#exm-fitted-model).

> **NOTE:**
>
> **Definition 32 (Distribution model)** A **distribution model** $P$ for an outcome $Y$ given a [covariate](#def-covariate) $X$ gives each covariate value $x$ a probability distribution for $Y$ given $X= x$, specified by its [cumulative distribution function](https://morrison-lab.github.io/pds/random-variables.html#def-cdf). The [mean function](#def-mean-function) $\mu_{P}$ of $P$ maps each covariate value $x$ to the mean of that distribution:
>
> $${\mu_{P}\mathopen{}\left(x\right)\mathclose{}}
> \stackrel{\text{def}}{=}{\mathbb{E}_{P}\mathopen{}\left[Y\mid X= x\right]\mathclose{}}.
> \tag{27}$$

> **NOTE:**
>
> **Example 25 (A normal distribution model with a mean function)** Let $m$ be a [mean-function model](#def-model-family) (a line, for instance) and $\sigma^2> 0$ a variance. The distribution model $P$ that gives each covariate value $x$ the [normal distribution](https://morrison-lab.github.io/pds/random-variables.html#def-normal) with mean ${m\mathopen{}\left(x\right)\mathclose{}}$ and variance $\sigma^2$ is
>
> $$Y\mid X= x
> \sim {\operatorname{N}\mathopen{}\left({m\mathopen{}\left(x\right)\mathclose{}}, \sigma^2\right)\mathclose{}}.
> \tag{28}$$
>
> The mean parameter of a normal distribution is its mean, so [Equation 27](#eq-distribution-model-mean-function) gives
>
> $${\mu_{P}\mathopen{}\left(x\right)\mathclose{}}
> = {m\mathopen{}\left(x\right)\mathclose{}}.
> \tag{29}$$
>
> The mean function $m$ is the component of $P$ that says where the outcome is centered, and $\sigma^2$ is the component that says how far it spreads.

> **NOTE:**
>
> **Definition 33 (Distribution model family)** A **distribution model family** $\mathcal{P}$ is a set of [distribution models](#def-distribution-model). The [mean functions](#def-mean-function) of its members form the set
>
> $$\mathopen{}\left\{\mu_{P} : P\in \mathcal{P}\right\}\mathclose{}.
> \tag{30}$$

> **NOTE:**
>
> **Example 26 (Normal distribution models with polynomial mean functions)** The normal distribution models of [Example 25](#exm-distribution-model) whose mean function $m$ is a polynomial of degree at most $d$, with any variance $\sigma^2> 0$, form a [distribution model family](#def-distribution-model-family) $\mathcal{P}$. By [Equation 29](#eq-normal-distribution-model-mean-function), the set of mean functions in [Equation 30](#eq-distribution-model-family-mean-functions) is the set of polynomials of degree at most $d$ of [Example 3](#exm-model-family).

> **NOTE:**
>
> **Definition 34 (Fitted distribution model)** A **fitted distribution model** $\hat{P}$ is a member of a [distribution model family](#def-distribution-model-family) $\mathcal{P}$ that has been chosen to describe a [data set](#def-data-set) $\mathcal{D}$.

> **NOTE:**
>
> **Example 27 (A fitted normal distribution model)** Choosing both a line and a variance to describe the weights and fuel economies of the cars in the `mtcars` [data set](#def-data-set) $\mathcal{D}$ gives a [fitted distribution model](#def-fitted-distribution-model) $\hat{P}$ in the family of [Example 26](#exm-distribution-model-family) with polynomial degree $d= 1$. Its mean function $\mu_{\hat{P}}$ is the fitted line of [Example 11](#exm-fitted-model).

> **NOTE:**
>
> **Definition 35 (Expected prediction loss at a covariate value)** The **expected prediction loss at** $x$ of a [fitted model](#def-fitted-model) $\hat{y}= {\hat{y}_{\mathcal{T}}}$ is the expected [loss](#def-observation-loss) $\ell_{*}\mathopen{}\left(\hat{y}\right)\mathclose{}$ of the fitted model at a [new observation](#def-new-observation) $(X_{*}, Y_{*})$ with $X_{*}= x$. The fitted model comes from a [fitting procedure](#def-fitting-procedure) $g$ applied to a random [training set](#def-training-set) $\mathcal{T}$ of $n$ [observations](exploratory-descriptive.llms.md#def-observation), drawn independently of $(X_{*}, Y_{*})$, so the fitted model is random. The expected loss is taken over $\mathcal{T}$ and over $Y_{*}$, so its value depends on $g$ and $n$:
>
> $${\operatorname{EPL}^{g}_{n}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}{\mathbb{E}\mathopen{}\left[\ell_{*}\mathopen{}\left({\hat{y}_{\mathcal{T}}}\right)\mathclose{} \mid X_{*}= x\right]\mathclose{}}.
> \tag{31}$$

> **NOTE:**
>
> *Remark 11* (The expected prediction loss and the generalization error). The [generalization error](#def-generalization-error) $\operatorname{Err}_{\mathcal{T}}$ holds the training set fixed and averages the loss over new covariate values too. The expected prediction loss at $x$ averages over training sets as well, and holds the covariate value fixed. Neither is the [test error](#def-test-error): the test error is an average over a finite test set, so it estimates the generalization error without equalling it.

> **NOTE:**
>
> **Definition 36 (Expected prediction error at a covariate value)** The **expected prediction error at** $x$ (**EPE**; also the **expected squared prediction error**, **ESPE**) of a [fitted model](#def-fitted-model) $\hat{y}= {\hat{y}_{\mathcal{T}}}$ is the [expected value](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of its [squared prediction error](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-squared-prediction-error) ${\mathbb{e}_{*}\mathopen{}\left(\hat{y}\right)\mathclose{}} = {\hat{y}\mathopen{}\left(X_{*}\right)\mathclose{}} - Y_{*}$ at a [new observation](#def-new-observation) with $X_{*}= x$. The fitted model comes from a [fitting procedure](#def-fitting-procedure) $g$ applied to a random [training set](#def-training-set) $\mathcal{T}$ of $n$ [observations](exploratory-descriptive.llms.md#def-observation), drawn independently of $(X_{*}, Y_{*})$, so the fitted model is random. The expected value is taken over $\mathcal{T}$ and over $Y_{*}$, so its value depends on $g$ and $n$:
>
> $${\operatorname{EPE}^{g}_{n}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}{\mathbb{E}\mathopen{}\left[{\mathbb{e}_{*}\mathopen{}\left({\hat{y}_{\mathcal{T}}}\right)\mathclose{}}^2 \mid X_{*}= x\right]\mathclose{}}.
> \tag{32}$$

> **NOTE:**
>
> *Remark 12* (The expected prediction error is a population mean squared error). The expected prediction error is the [pMSE](estimation.llms.md#def-mse) of the prediction ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ as a prediction of the new outcome $Y_{*}$. With squared-error loss, ${\operatorname{EPL}^{g}_{n}\mathopen{}\left(x\right)\mathclose{}} = {\operatorname{EPE}^{g}_{n}\mathopen{}\left(x\right)\mathclose{}}$.
>
> It differs from the pMSE of the same prediction as an estimator of the [mean function](#def-mean-function) value ${\mu\mathopen{}\left(x\right)\mathclose{}}$: [Theorem 6](#thm-epe-decomposition) shows that it exceeds that pMSE by the noise variance. The acronym omits “squared” because “error” already means squared error here. Another loss gives an expected prediction loss, not an EPE.

> **NOTE:**
>
> *Remark 13* (Source: Expected prediction error at a covariate value). Hastie et al. [\[5, Sec. 7.3\]](#ref-hastie2009elements) write this quantity as $\operatorname{Err}(x_0)$ for squared-error loss.

> **NOTE:**
>
> **Exercise 3 (The expected generalization error, covariate value by covariate value)** Let $g$ be a [fitting procedure](#def-fitting-procedure), and let the random [training set](#def-training-set) $\mathcal{T}$ of $n$ observations be independent of the new observation $(X_{*}, Y_{*})$. Derive an expression for the [expected generalization error](#def-expected-generalization-error) ${\operatorname{Err}^{g}\mathopen{}\left(n\right)\mathclose{}}$ in terms of the [expected prediction loss at](#def-epl) $x$, ${\operatorname{EPL}^{g}_{n}\mathopen{}\left(x\right)\mathclose{}}$, and the distribution of $X_{*}$.

> **NOTE:**
>
> *Solution 3*. $$\begin{aligned}
> & {\operatorname{Err}^{g}\mathopen{}\left(n\right)\mathclose{}}
> \\
> &\quad = {\mathbb{E}\mathopen{}\left[\operatorname{Err}_{\mathcal{T}}\right]\mathclose{}}
> && \text{(definition)}
> \\
> &\quad = {\mathbb{E}\mathopen{}\left[{\mathbb{E}\mathopen{}\left[\ell_{*} \mid \mathcal{T}\right]\mathclose{}}\right]\mathclose{}}
> && \text{(definition)}
> \\
> &\quad = {\mathbb{E}\mathopen{}\left[\ell_{*}\right]\mathclose{}}
> && \text{(iterated expectations)}
> \\
> &\quad = {\mathbb{E}\mathopen{}\left[{\mathbb{E}\mathopen{}\left[\ell_{*} \mid X_{*}\right]\mathclose{}}\right]\mathclose{}}
> && \text{(iterated expectations)}
> \\
> &\quad = {\mathbb{E}\mathopen{}\left[{\operatorname{EPL}^{g}_{n}\mathopen{}\left(X_{*}\right)\mathclose{}}\right]\mathclose{}}
> && \text{(definition)}
> \end{aligned}$$
>
> The steps labeled “definition” apply [Equation 22](#eq-expected-generalization-error), [Equation 16](#eq-generalization-error) and [Equation 31](#eq-epl), in that order. Here $\ell_{*}$ abbreviates $\ell_{*}\mathopen{}\left(\hat{y}\right)\mathclose{}$, the [loss](#def-observation-loss) of the [fitted model](#def-fitted-model) ${\hat{y}\mathopen{}\left(X_{*}\right)\mathclose{}} = {{\hat{y}_{\mathcal{T}}}\mathopen{}\left(X_{*}\right)\mathclose{}}$ ([Equation 10](#eq-prediction-rule)) on the new observation. The two steps labeled “iterated expectations” use the [law of iterated expectations](https://morrison-lab.github.io/pds/expectation.html#thm-lie), the first conditioning on $\mathcal{T}$ and the second on $X_{*}$. The last line needs $\mathcal{T}$ to be independent of $(X_{*}, Y_{*})$: then, given $X_{*}= x$, $\mathcal{T}$ still has its unconditional distribution, as [Definition 35](#def-epl) requires.

> **NOTE:**
>
> **Theorem 2 (The expected generalization error averages the loss at each covariate value)** If the random [training set](#def-training-set) $\mathcal{T}$ is independent of the new observation $(X_{*}, Y_{*})$, the [expected generalization error](#def-expected-generalization-error) of a [fitting procedure](#def-fitting-procedure) $g$ is the mean of its [expected prediction loss at](#def-epl) $x$ over the distribution of $X_{*}$:
>
> $${\operatorname{Err}^{g}\mathopen{}\left(n\right)\mathclose{}} = {\mathbb{E}\mathopen{}\left[{\operatorname{EPL}^{g}_{n}\mathopen{}\left(X_{*}\right)\mathclose{}}\right]\mathclose{}}.
> \tag{33}$$

> **NOTE:**
>
> *Proof*. This is [Solution 3](#sol-expected-error-epe).

> **NOTE:**
>
> **Definition 37 (Expected prediction)** Let $g$ be a [fitting procedure](#def-fitting-procedure), and let $\mathcal{T}$ be a random [training set](#def-training-set). The **expected prediction** of $g$ at a covariate value $x$ is the value ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ of the [fitted model](#def-fitted-model) $\hat{y}$ at $x$, averaged over the population distribution of all training sets that might have been collected:
>
> $${\mu_{\hat{y}}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}{{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[{\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right]\mathclose{}}}.
> \tag{34}$$

> **NOTE:**
>
> *Remark*. The expected prediction is not the prediction of any one analysis, because an analysis has one training set, not the whole distribution of them. It is a reference point for measuring how far the predictions are from the [mean function](#def-mean-function) and from each other.

> **NOTE:**
>
> **Example 28 (Computing the expected prediction)** Suppose the predictions ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ at $x$ take the values $9$, $11$ and $13$ with equal probability. Then
>
> $$\begin{aligned}
> {\mu_{\hat{y}}\mathopen{}\left(x\right)\mathclose{}} &= \frac{9 + 11 + 13}{3} \\
> &= 11.
> \end{aligned}$$

> **NOTE:**
>
> **Example 29 (The expected prediction of a line on cylinders)** Treat the 392 cars of the `Auto` data [\[7\]](#ref-james2021islr2e) as the whole world of cars. A [training set](#def-training-set) is 30 cars drawn at random from it, and the learning algorithm fits the line of `mpg` on `cylinders`. Draw 2000 [training sets](#def-training-set), fit a line to each, and record each line’s [intercept term](correlation-regression.llms.md#def-slr-intercept), [slope](correlation-regression.llms.md#def-slr-slope), and [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) at 4 cylinders. Both tabs draw with the `SyncRNG` package [\[11\]](#ref-vandenburg2024syncrng), a random number generator with the same algorithm in R and Python, from the same seed, so they pick the same cars:
>
> ## Python
>
> Show code
>
> ``` python
> import numpy as np
> import pandas as pd
> from SyncRNG import SyncRNG
>
> auto_af = pd.read_csv("data/auto.csv").dropna(subset=["horsepower"])
> cyl_af = auto_af["cylinders"].to_numpy(float)
> mpg_af = auto_af["mpg"].to_numpy(float)
>
> rng_af = SyncRNG(seed=1)
> coefs_af = np.empty((2000, 2))
> for s_af in range(2000):
>     # One training set: the first 30 rows of a shuffle of all the rows (Python counts from 0), and the line fitted to it.
>     pick_af = rng_af.shuffle(list(range(len(mpg_af))))[:30]
>     slope_af, intercept_af = np.polyfit(cyl_af[pick_af], mpg_af[pick_af], 1)
>     coefs_af[s_af] = intercept_af, slope_af
>
> preds_af = coefs_af[:, 0] + coefs_af[:, 1] * 4
>
> # The expected prediction at 4 cylinders is the mean of those predictions.
> # The Monte Carlo standard error of that mean is the spread of the predictions over sqrt(2000).
> mc_se_af = preds_af.std(ddof=1) / np.sqrt(2000)
> print(preds_af.mean().round(2), preds_af.min().round(2), preds_af.max().round(2), mc_se_af.round(3))
> #> 28.72 23.89 32.74 0.031
> ```
>
> ## R
>
> Show code
>
> ``` downlit
> auto_af <- read.csv("data/auto.csv")
> auto_af <- na.omit(auto_af[, c("mpg", "cylinders", "horsepower")])
>
> # SyncRNG is a random number generator with the same algorithm
> # in R and Python, so the draws match the Python tab.
> library(SyncRNG)
> rng_af <- SyncRNG(seed = 1)
> coefs_af <- t(replicate(2000, {
>   # One training set: the first 30 rows of a shuffle of all the rows,
>   # and the line fitted to it.
>   rows <- rng_af$shuffle(seq_len(nrow(auto_af)))[1:30]
>   coef(lm(mpg ~ cylinders, data = auto_af[rows, ]))
> }))
>
> preds_af <- coefs_af[, 1] + coefs_af[, 2] * 4
>
> # The expected prediction at 4 cylinders is the mean of those predictions.
> # The Monte Carlo standard error of that mean is the spread of the
> # predictions over sqrt(2000).
> mc_se_af <- sd(preds_af) / sqrt(2000)
> summary_af <- c(
>   mean = mean(preds_af),
>   min = min(preds_af),
>   max = max(preds_af)
> )
> c(round(summary_af, 2), mc_se = round(mc_se_af, 3))
> #>   mean    min    max  mc_se 
> #> 28.720 23.890 32.740  0.031
> ```
>
> No single [training set](#def-training-set) produces the [expected prediction](#def-average-fit). The 2000 lines [predict](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) anywhere from 23.9 to 32.7 miles per gallon for a four-cylinder car, and their mean, 28.7, is the expected prediction ${\mu_{\hat{y}}\mathopen{}\left(4\right)\mathclose{}}$ of [Equation 34](#eq-average-fit), with a 95% Monte Carlo [confidence interval](inference.llms.md#def-confidence-interval) of 28.66 to 28.78 (1.96 Monte Carlo [standard errors](estimation.llms.md#def-SE) either side). The two tabs print the same numbers up to rounding.
>
> [Figure 1](#fig-average-fit-auto) plots 100 of the 2000 lines, their pointwise average, and the true [mean function](#def-mean-function):
>
> ## Python
>
> Show code
>
> ``` python
> import numpy as np
> import matplotlib.pyplot as plt
>
> grid_af = np.arange(3, 9)
> # The pointwise expected prediction is the mean of the fitted lines at each cylinder count.
> avg_af = (coefs_af[:, [0]] + coefs_af[:, [1]] * grid_af).mean(axis=0)
> # The true mean function is the mean mpg of the cars with each cylinder count.
> truth_af = auto_af.groupby("cylinders")["mpg"].mean()
>
> fig, ax = plt.subplots(figsize=(6, 3.5), layout="constrained")
> for intercept_af, slope_af in coefs_af[:100]:
>     ax.plot(grid_af, intercept_af + slope_af * grid_af, color="grey", alpha=0.3, linewidth=0.8)
> # One legend entry for the 100 grey lines, with a solid line to stand for them.
> ax.plot([], [], color="grey", label="One fitted line (100 shown)")
> ax.plot(grid_af, avg_af, color="steelblue", linewidth=2.5, label="Expected prediction")
> ax.plot(truth_af.index, truth_af.values, color="darkorange", linewidth=2.5, marker="o", label="True mean function")
> ax.set_xlabel("cylinders")
> ax.set_ylabel("miles per gallon")
> fig.legend(loc="outside lower center", ncol=3, frameon=False)
> plt.show()
> ```
>
> > **NOTE:**
> >
> > [![A plot of miles per gallon against cylinders, from 3 to 8. One hundred faint grey lines slope downward and fan out, most widely at 3 and 8 cylinders and most narrowly between 6 and 7 cylinders. A thick blue line, the average of all 2000 fitted lines, runs down through the middle of the grey lines. A thick orange line with points at 3, 4, 5, 6 and 8 cylinders, the mean mpg of the cars with that many cylinders, is not straight: it starts well below the blue line at 3 cylinders, rises above it at 4 and 5, and then follows it down to 8. A legend below the plot names the three: one fitted line, expected prediction, and true mean function.](model-validation_files/figure-html/fig-average-fit-auto-1.png)](model-validation_files/figure-html/fig-average-fit-auto-1.png "Figure 1: The fitted lines of 100 of the 2000 training sets (grey), their pointwise expected prediction (blue), and the true mean function (orange), for mpg against cylinders.")
> >
> > Figure 1: The fitted lines of 100 of the 2000 training sets (grey), their pointwise expected prediction (blue), and the true mean function (orange), for `mpg` against `cylinders`.
>
> ## R
>
> Show code
>
> ``` downlit
> library(ggplot2)
>
> grid_af <- 3:8
> # One row per fitted line and cylinder count;
> # the pointwise expected prediction is the mean over lines.
> lines_af <- data.frame(
>   line = rep(seq_len(nrow(coefs_af)), each = length(grid_af)),
>   cylinders = grid_af,
>   fit = as.vector(t(coefs_af[, 1] + outer(coefs_af[, 2], grid_af)))
> )
> avg_af <- aggregate(fit ~ cylinders, data = lines_af, FUN = mean)
> # The true mean function is the mean mpg of the cars with each cylinder count.
> truth_af <- aggregate(mpg ~ cylinders, data = auto_af, FUN = mean)
>
> line_name_af <- "One fitted line (100 shown)"
> avg_name_af <- "Expected prediction"
> truth_name_af <- "True mean function"
>
> ggplot() +
>   geom_line(
>     data = subset(lines_af, line <= 100),
>     aes(cylinders, fit, group = line, colour = line_name_af),
>     alpha = 0.3
>   ) +
>   geom_line(
>     data = avg_af,
>     aes(cylinders, fit, colour = avg_name_af),
>     linewidth = 1.5
>   ) +
>   geom_line(
>     data = truth_af,
>     aes(cylinders, mpg, colour = truth_name_af),
>     linewidth = 1.5
>   ) +
>   geom_point(
>     data = truth_af,
>     aes(cylinders, mpg, colour = truth_name_af),
>     size = 3
>   ) +
>   scale_colour_manual(
>     values = c("grey60", "steelblue", "darkorange"),
>     breaks = c(line_name_af, avg_name_af, truth_name_af)
>   ) +
>   guides(colour = guide_legend(override.aes = list(alpha = 1))) +
>   labs(x = "cylinders", y = "miles per gallon", colour = NULL) +
>   theme_minimal() +
>   theme(legend.position = "bottom")
> ```
>
> [![A plot of miles per gallon against cylinders, from 3 to 8. One hundred faint grey lines slope downward and fan out, most widely at 3 and 8 cylinders and most narrowly between 6 and 7 cylinders. A thick blue line, the average of all 2000 fitted lines, runs down through the middle of the grey lines. A thick orange line with points at 3, 4, 5, 6 and 8 cylinders, the mean mpg of the cars with that many cylinders, is not straight: it starts well below the blue line at 3 cylinders, rises above it at 4 and 5, and then follows it down to 8. A legend below the plot names the three: one fitted line, expected prediction, and true mean function.](model-validation_files/figure-html/unnamed-chunk-3-3.png)](model-validation_files/figure-html/unnamed-chunk-3-3.png)

> **NOTE:**
>
> **Definition 38 (Bias of a prediction)**
>
> Let $g$ be a [fitting procedure](#def-fitting-procedure), and let $\mathcal{T}$ be a random [training set](#def-training-set). At a covariate value $x$, the prediction ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ is a random variable, because it depends on the random training data. Let $\mathopen{}\left(X_{*}, Y_{*}\right)\mathclose{}$ be a [new observation](#def-new-observation) with $X_{*}= x$. The **bias** of the prediction is the expected [prediction error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) of the prediction ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ of the new outcome $Y_{*}$. The expectation averages over [training sets](#def-training-set) and over the new outcome:
>
> $${\operatorname{Bias}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}
> = {\mathbb{E}\mathopen{}\left[{\mathbb{e}_{*}\mathopen{}\left({\hat{y}_{\mathcal{T}}}\right)\mathclose{}} \mid X_{*}= x\right]\mathclose{}}.
> \tag{35}$$

> **NOTE:**
>
> *Remark 14* (The bias is signed, not squared). The [bias](#def-prediction-bias) is an expected [prediction error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error), so it is signed, not squared. It is not the [expected squared prediction error](#def-epe).

> **NOTE:**
>
> *Remark 15* (The bias as an iterated expectation and as integrals).
>
> The [new observation](#def-new-observation) is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the [training set](#def-training-set). So by the [law of iterated expectations](https://morrison-lab.github.io/pds/expectation.html#thm-lie), the expectation in [Equation 35](#eq-prediction-bias) can be taken in two steps: first over the new outcome with the training set fixed, then over the [training sets](#def-training-set).
>
> $${\operatorname{Bias}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}
> = {\mathbb{E}_{\mathcal{T}}\mathopen{}\left[{\mathbb{E}_{Y_{*}}\mathopen{}\left[{\mathbb{e}_{*}\mathopen{}\left({\hat{y}_{\mathcal{T}}}\right)\mathclose{}} \mid \mathcal{T}, X_{*}= x\right]\mathclose{}}\right]\mathclose{}}.
> \tag{36}$$
>
> The training set consists of $n$ [independent and identically distributed](https://morrison-lab.github.io/pds/independence.html#def-iid) pairs $\mathopen{}\left(X_i, Y_i\right)\mathclose{}$, so its density is the product of the densities of its pairs. When the variables are [continuous](https://morrison-lab.github.io/pds/random-variables.html#def-continuous-rv), the two steps are integrals. The inner integral runs over the new outcome $y$, and the outer integral runs over the values $\mathopen{}\left(x_i, y_i\right)\mathclose{}$ of the training pairs, which determine the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$:
>
> $${\operatorname{Bias}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}
> = \int_{\mathcal{R}(X, Y)} \cdots \int_{\mathcal{R}(X, Y)}
> \mathopen{}\left(\int_{\mathcal{R}(Y)} \mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}} - y\right)\mathclose{} \mathbb{p}(Y_{*}= y\mid X_{*}= x) \, dy\right)\mathclose{}
> \prod_{i= 1}^{n} \mathbb{p}(X_i= x_i,\, Y_i= y_i)
> \, dx_1 \, dy_1 \cdots dx_n\, dy_n.
> \tag{37}$$
>
> Here, $\mathcal{R}(Y)$ is the [range of](https://morrison-lab.github.io/pds/random-variables.html#def-range) the outcome, and $\mathcal{R}(X, Y)$ is the range of a predictor-outcome pair.
>
> For [discrete variables](https://morrison-lab.github.io/pds/random-variables.html#def-discrete-rv), the integrals are sums.

> **NOTE:**
>
> **Theorem 3 (The bias as the expected prediction minus the mean function)** The [bias](#def-prediction-bias) of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) at $x$ is the [expected prediction](#def-average-fit) minus the [mean function](#def-mean-function) value:
>
> $${\operatorname{Bias}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}
> = {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mu\mathopen{}\left(x\right)\mathclose{}}.
> \tag{38}$$

> **NOTE:**
>
> *Proof*. The new outcome is [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the [training set](#def-training-set), and its mean is ${\mu\mathopen{}\left(x\right)\mathclose{}}$ because the [noise has mean zero](#thm-noise-mean-zero).
>
> $$\begin{aligned}
> {\operatorname{Bias}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{\mathbb{e}_{*}\mathopen{}\left({\hat{y}_{\mathcal{T}}}\right)\mathclose{}} \mid X_{*}= x\right]\mathclose{}} && \text{(definition of bias)} \\
> &= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}} - Y_{*}\right)\mathclose{}}\right]\mathclose{}} && \text{(definition of prediction error)} \\
> &= {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mathbb{E}\mathopen{}\left[Y_{*}\right]\mathclose{}} && \text{(linearity of expectation)} \\
> &= {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mu\mathopen{}\left(x\right)\mathclose{}} && \text{(the noise has mean zero)} .
> \end{aligned}
> \tag{39}$$

> **NOTE:**
>
> *Remark*. In [expected prediction error](#def-epe) decompositions [\[7, Sec. 2.2.2\]](#ref-james2021islr2e), the [bias](#def-prediction-bias) reflects the approximation error that comes from approximating a real-world relationship by a model.

> **NOTE:**
>
> **Example 30 (Computing the bias of a prediction)** Suppose ${\mu\mathopen{}\left(x\right)\mathclose{}} = 10$, and the [predictions](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$, over repeated [training sets](#def-training-set), average $11$. Then
>
> $$\begin{aligned}
> {\operatorname{Bias}\mathopen{}\left(\hat{y}\right)\mathclose{}}
> &= {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mu\mathopen{}\left(x\right)\mathclose{}} && \text{(}\href{#thm-prediction-bias-average-fit}{\text{Theorem~3}}\text{)} \\
> &= 11 - 10 \\
> &= 1.
> \end{aligned}$$
>
> The squared [bias](#def-prediction-bias) is $1^2 = 1$, the value in [Exercise 5](#exr-epe-three-sources).

> **NOTE:**
>
> **Definition 39 (Residual variance)** Let $\mathopen{}\left(X, Y\right)\mathclose{}$ be the [covariate](#def-covariate) and the outcome of one observation from a [population](exploratory-descriptive.llms.md#def-population), and let $\varepsilon$ be its [noise](#def-noise).
>
> The **[residual](https://en.wiktionary.org/wiki/residual) [variance](https://en.wiktionary.org/wiki/variance)** (or **irreducible error**) at the covariate value $x$ is the [conditional population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-cond-variance) of the noise given $X= x$:
>
> $$\sigma^2\stackrel{\text{def}}{=}{\operatorname{Var}\mathopen{}\left(\varepsilon\mid X= x\right)\mathclose{}}.
> \tag{40}$$
>
> It is a [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), a component of the [expected squared prediction error](#def-epe), and not an error. It is irreducible only given the [covariates](#def-covariate) the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) uses: a further covariate that [predicts](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) the outcome moves part of the spread out of the noise and into the [mean function](#def-mean-function), so the residual variance depends on which covariates are measured. Because ${\operatorname{Var}\mathopen{}\left(\varepsilon\mid X= x\right)\mathclose{}} = {\operatorname{Var}\mathopen{}\left(Y\mid X= x\right)\mathclose{}}$, the residual variance averaged over the covariate values of [new observations](#def-new-observation) is ${\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}\right]\mathclose{}}$. It is a population quantity, not the [estimate](estimation.llms.md#def-estimate) computed from the [residuals](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-residual) of a [fitted model](#def-fitted-model).
>
> Source: Wikipedia contributors [\[12\]](#ref-wikipedia_bias_variance_tradeoff); James et al. [\[7, Sec. 2.2.2\]](#ref-james2021islr2e).

> **NOTE:**
>
> **Example 31 (The residual variance of a normal population)** Take a [population](exploratory-descriptive.llms.md#def-population) whose outcome given the [covariate](#def-covariate) value $x$ has the [normal distribution](https://morrison-lab.github.io/pds/random-variables.html#def-normal) ${\operatorname{N}\mathopen{}\left(\sin(2 \pi x), \sigma^2\right)\mathclose{}}$, where $\sigma^2= \sigma^2$ and $\sigma= 0.3$. Its [noise](#def-noise) $\varepsilon= Y- \sin(2 \pi X)$, given $X= x$, has the normal distribution with mean $0$ and [conditional variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-cond-variance) $\sigma^2$. The [residual variance](#def-irreducible-error) at every $x$ is therefore $\sigma^2= \sigma^2 = 0.09$.

> **NOTE:**
>
> *Remark 16* (What the residual variance does and does not depend on). The [residual variance](#def-irreducible-error) $\sigma^2$ does not depend on the [fitting procedure](#def-fitting-procedure) $g$, so no choice of [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) using the same [covariates](#def-covariate) can remove it. It is defined at the single [covariate](#def-covariate) value $x$, so it may differ from one covariate value to another: it does not assume constant [noise](#def-noise) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) across covariate values. For example, in [Example 31](#exm-irreducible-error), every prediction has [expected squared prediction error](#def-epe) at least $\sigma^2$.

> **NOTE:**
>
> **Exercise 4 (Condition on one more covariate)** Let $X$ and $Z$ be [covariates](#def-covariate) of one [observation](exploratory-descriptive.llms.md#def-observation) from a [population](exploratory-descriptive.llms.md#def-population), and let $Y$ be its [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome), with ${\mathbb{E}\mathopen{}\left[Y^2\right]\mathclose{}} < \infty$. The [residual variance](#def-irreducible-error) given $X$, averaged over the covariate values, is ${\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}\right]\mathclose{}}$. Measuring the further covariate $Z$ replaces it by ${\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}}\right]\mathclose{}}$. Comparing the two says whether measuring $Z$ can shrink the part of the outcome that no [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) removes.
>
> > **TIP:**
> >
> > Apply the [law of total variance](https://morrison-lab.github.io/pds/variance-covariance.html#thm-total-variance) [conditional on](https://morrison-lab.github.io/pds/expectation.html#def-cond-expectation) $X= x$, with $Z$ in the role of the conditioning variable, and then take the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) over $X$ with the [law of iterated expectations](https://morrison-lab.github.io/pds/expectation.html#thm-lie).
>
> Show that
>
> $${\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}\right]\mathclose{}}
> = {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}}\right]\mathclose{}} + {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left({\mathbb{E}\mathopen{}\left[Y\mid X, Z\right]\mathclose{}} \mid X\right)\mathclose{}}\right]\mathclose{}}.$$

> **NOTE:**
>
> *Solution 4*. Fix a [covariate](#def-covariate) value $x$ at which the [conditional](https://morrison-lab.github.io/pds/expectation.html#def-cond-expectation) second moment ${\mathbb{E}\mathopen{}\left[Y^2 \mid X= x\right]\mathclose{}}$ is finite. Because ${\mathbb{E}\mathopen{}\left[Y^2\right]\mathclose{}} < \infty$, the values of $X$ where it is infinite have [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) zero. The [law of total variance](https://morrison-lab.github.io/pds/variance-covariance.html#thm-total-variance) holds for every [random variable](https://morrison-lab.github.io/pds/random-variables.html#def-random-variable) with a finite second moment, so it holds for $Y$ given $X= x$. With $Z$ in the role of the conditioning variable, it gives
>
> $${\operatorname{Var}\mathopen{}\left(Y\mid X= x\right)\mathclose{}}
> = {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X= x, Z\right)\mathclose{}} \mid X= x\right]\mathclose{}}
> + {\operatorname{Var}\mathopen{}\left({\mathbb{E}\mathopen{}\left[Y\mid X= x, Z\right]\mathclose{}} \mid X= x\right)\mathclose{}}.$$
>
> The equation holds at each such $x$, so it holds with probability one with the random $X$ in place of $x$:
>
> $${\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}
> = {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}} \mid X\right]\mathclose{}}
> + {\operatorname{Var}\mathopen{}\left({\mathbb{E}\mathopen{}\left[Y\mid X, Z\right]\mathclose{}} \mid X\right)\mathclose{}}.
> \tag{41}$$
>
> Take the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of both sides of [Equation 41](#eq-total-variance-given-covariate) over $X$. Two random variables that agree with probability one have the same expectation:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}} \mid X\right]\mathclose{}} + {\operatorname{Var}\mathopen{}\left({\mathbb{E}\mathopen{}\left[Y\mid X, Z\right]\mathclose{}} \mid X\right)\mathclose{}}\right]\mathclose{}}
> && \text{(expectation of both sides)} \\
> &= {\mathbb{E}\mathopen{}\left[{\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}} \mid X\right]\mathclose{}}\right]\mathclose{}} + {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left({\mathbb{E}\mathopen{}\left[Y\mid X, Z\right]\mathclose{}} \mid X\right)\mathclose{}}\right]\mathclose{}}
> && \text{(linearity of expectation)} \\
> &= {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}}\right]\mathclose{}} + {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left({\mathbb{E}\mathopen{}\left[Y\mid X, Z\right]\mathclose{}} \mid X\right)\mathclose{}}\right]\mathclose{}}
> && \text{(law of iterated expectations)}
> \end{aligned}$$

> **NOTE:**
>
> **Theorem 4 (A further covariate cannot raise the average residual variance)** Let $X$ and $Z$ be [covariates](#def-covariate) of one [observation](exploratory-descriptive.llms.md#def-observation) from a [population](exploratory-descriptive.llms.md#def-population), and let $Y$ be its [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome), with ${\mathbb{E}\mathopen{}\left[Y^2\right]\mathclose{}} < \infty$.
>
> The [residual variance](#def-irreducible-error) of $Y$ given $X$ and $Z$, averaged over the covariate values, is at most the residual variance given $X$ alone, averaged in the same way:
>
> $${\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}}\right]\mathclose{}} \le {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}\right]\mathclose{}}.
> \tag{42}$$

> **NOTE:**
>
> *Proof*. [Exercise 4](#exr-residual-variance-more-covariates) splits the [residual variance](#def-irreducible-error) given $X$, averaged over $X$, into two terms. The second term is the [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) of a [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), which is never negative.
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}}\right]\mathclose{}} + {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left({\mathbb{E}\mathopen{}\left[Y\mid X, Z\right]\mathclose{}} \mid X\right)\mathclose{}}\right]\mathclose{}}
> && \text{(the split of the exercise)} \\
> &\ge {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}}\right]\mathclose{}} + 0
> && \text{(a variance is nonnegative, so its expectation is too)} \\
> &= {\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X, Z\right)\mathclose{}}\right]\mathclose{}}
> && \text{(} a + 0 = a \text{)}
> \end{aligned}$$

> **NOTE:**
>
> **Example 32 (The residual variance of mpg given cylinders, with and without origin)** Treat the 392 cars of the `Auto` data [\[7\]](#ref-james2021islr2e) as the whole [population](exploratory-descriptive.llms.md#def-population) of cars, with [outcome](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) `mpg`. The [mean function](#def-mean-function) of `mpg` given `cylinders` is then the [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) `mpg` of the cars with each number of cylinders, and the [residual variance](#def-irreducible-error) at each number of cylinders is the [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of `mpg` among those cars. Averaging the residual variance over the cars gives ${\mathbb{E}\mathopen{}\left[{\operatorname{Var}\mathopen{}\left(Y\mid X\right)\mathclose{}}\right]\mathclose{}}$, with $X$ the number of cylinders. Adding the [covariate](#def-covariate) $Z$, `origin` (American, European or Japanese), splits each group of cars by where they were built:
>
> ## R
>
> Show code
>
> ``` downlit
> auto_rv <- readr::read_csv("data/auto.csv", show_col_types = FALSE) |>
>   dplyr::filter(!is.na(horsepower))
>
> # Each car's squared deviation from the mean mpg of its group.
> # The mean of these over all cars is the average of the groups'
> # population variances, each group counted by its number of cars.
> avg_rv <- auto_rv |>
>   dplyr::mutate(dev_cyl = mpg - mean(mpg), .by = cylinders) |>
>   dplyr::mutate(dev_cyl_origin = mpg - mean(mpg), .by = c(cylinders, origin)) |>
>   dplyr::summarize(
>     cylinders = mean(dev_cyl^2),
>     cylinders_and_origin = mean(dev_cyl_origin^2)
>   )
> avg_rv
> ```
>
> ## Python
>
> Show code
>
> ``` python
> import pandas as pd
>
> auto_rv = pd.read_csv("data/auto.csv").dropna(subset=["horsepower"])
>
> # Each car's squared deviation from the mean mpg of its group.
> # The mean of these over all cars is the average of the groups'
> # population variances, each group counted by its number of cars.
> dev_cyl = auto_rv["mpg"] - auto_rv.groupby("cylinders")["mpg"].transform("mean")
> dev_cyl_origin = auto_rv["mpg"] - auto_rv.groupby(["cylinders", "origin"])["mpg"].transform("mean")
> print("cylinders:", round((dev_cyl**2).mean(), 2))
> #> cylinders: 21.8
> print("cylinders and origin:", round((dev_cyl_origin**2).mean(), 2))
> #> cylinders and origin: 20.1
> ```
>
> The [residual variance](#def-irreducible-error) of `mpg` given `cylinders` alone, averaged over the cars, is 21.80. Given `cylinders` and `origin`, it falls to 20.10, as [Theorem 4](#thm-residual-variance-more-covariates) requires. [Figure 2](#fig-residual-variance-more-covariates-auto) shows where the drop comes from: among the cars with 4 or 6 cylinders, the Japanese cars have a higher [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) `mpg` than the American and European cars, so part of the spread within each cylinder count is a difference between origins.
>
> ## R
>
> Show code
>
> ``` downlit
> # Name the origin codes, as the Auto documentation does.
> origin_names <- c("1" = "American", "2" = "European", "3" = "Japanese")
> auto_plot <- auto_rv |>
>   dplyr::mutate(origin = origin_names[as.character(origin)])
>
> # Spread the cars sideways, never up or down, so no mpg value moves.
> jitter_sideways <- ggplot2::position_jitter(width = 0.25, height = 0, seed = 1)
>
> auto_plot |>
>   ggplot2::ggplot() +
>   ggplot2::aes(x = cylinders, y = mpg, colour = origin) +
>   ggplot2::geom_point(position = jitter_sideways, alpha = 0.7) +
>   ggplot2::labs(x = "cylinders", y = "miles per gallon", colour = "origin") +
>   ggplot2::theme_minimal() +
>   ggplot2::theme(legend.position = "bottom")
> ```
>
> > **NOTE:**
> >
> > [![A strip plot of miles per gallon, from 9 to about 47, against cylinders, at 3, 4, 5, 6 and 8. Each car is a point, colored by origin: American, European or Japanese. The cars with 8 cylinders are all American, between 9 and about 27 miles per gallon. Among the cars with 4 cylinders, which span 18 to about 47, the Japanese cars sit higher on average than the American and European cars, which overlap. Most cars with 6 cylinders are American, and the few Japanese ones sit above the middle of the group. The cars with 3 cylinders are all Japanese, and the cars with 5 cylinders are all European.](model-validation_files/figure-html/fig-residual-variance-more-covariates-auto-1.png)](model-validation_files/figure-html/fig-residual-variance-more-covariates-auto-1.png "Figure 2: Miles per gallon against cylinders for the 392 cars of the Auto data, colored by origin. Each car is a point, spread sideways within its cylinder count so that the points do not overlap.")
> >
> > Figure 2: Miles per gallon against cylinders for the 392 cars of the `Auto` data, colored by origin. Each car is a point, spread sideways within its cylinder count so that the points do not overlap.
>
> ## Python
>
> Show code
>
> ``` python
> import matplotlib.pyplot as plt
> import numpy as np
>
> # Name the origin codes, as the Auto documentation does.
> origin_names = {1: "American", 2: "European", 3: "Japanese"}
> # Spread each car sideways within its cylinder count, so the points do not overlap.
> offset = np.random.default_rng(1).uniform(-0.25, 0.25, len(auto_rv))
>
> fig, ax = plt.subplots(figsize=(6, 3.5), layout="constrained")
> for code, name in origin_names.items():
>     cars = (auto_rv["origin"] == code).to_numpy()
>     ax.scatter(auto_rv["cylinders"][cars] + offset[cars], auto_rv["mpg"][cars], alpha=0.7, s=12, label=name)
> ax.set_xlabel("cylinders")
> ax.set_ylabel("miles per gallon")
> fig.legend(loc="outside lower center", ncol=3, frameon=False, title="origin")
> plt.show()
> ```
>
> [![The same strip plot as in the R tab: miles per gallon against cylinders, one point per car, colored by origin (American, European or Japanese). The cars with 8 cylinders are all American; among the cars with 4 or 6 cylinders the Japanese cars sit higher than the others.](model-validation_files/figure-html/unnamed-chunk-6-1.png)](model-validation_files/figure-html/unnamed-chunk-6-1.png)

> **NOTE:**
>
> **Exercise 5 (Expected squared prediction error from three sources)** Let:
>
> - $\mathopen{}\left(X_{*}, Y_{*}\right)\mathclose{}$ be a [new observation](#def-new-observation), [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the random [training set](#def-training-set) $\mathcal{T}$, and
> - ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ be a [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) at the [covariate](#def-covariate) value $x$.
>
> Assume:
>
> - $X_{*}= x$,
> - the squared [bias](#def-prediction-bias) of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ is ${\mathopen{}\left({\operatorname{Bias}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}\right)\mathclose{}}^{2} = 1$,
> - the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ is ${\operatorname{Var}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}} = 2$, and
> - the [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ of the [noise](#def-noise) of $Y_{*}$ is $3$.
>
> What is the [expected squared prediction error](#def-epe) ${\operatorname{ESPE}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}$?

> **NOTE:**
>
> *Solution 5*. The [expected squared prediction error](#def-epe) is the sum of the three sources: $1 + 2 + 3 = 6$.

> **NOTE:**
>
> **Exercise 6 (Expected squared prediction error without bias or variance)** Make the assumptions of [Exercise 5](#exr-epe-three-sources). If we could remove all [bias](#def-prediction-bias) and all [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$, what would the [expected squared prediction error](#def-epe) at $x$ be?

> **NOTE:**
>
> *Solution 6*. $0 + 0 + 3 = 3$. The [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2= 3$ of the [noise](#def-noise) remains, so $3$ is the smallest [expected squared prediction error](#def-epe) any [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) can have here.

> **NOTE:**
>
> **Exercise 7 (Which sources of error a better method can reduce)** Make the assumptions of [Exercise 5](#exr-epe-three-sources).
>
> Which of the three quantities (the squared [bias](#def-prediction-bias), the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$, and the [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$ of the [noise](#def-noise)) can a better [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) method reduce, and which cannot?

> **NOTE:**
>
> *Solution 7*. A better method can reduce the squared [bias](#def-prediction-bias) and the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$, because both depend on how $g$ is built. It cannot reduce $\sigma^2$, which is the variance of the [noise](#def-noise) $\varepsilon$ in the new outcome.

> **NOTE:**
>
> **Exercise 8 (Separate the noise)** Let:
>
> - $\mathopen{}\left(X_{*}, Y_{*}\right)\mathclose{}$ be a [new observation](#def-new-observation), [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the random [training set](#def-training-set) $\mathcal{T}$,
> - $\varepsilon$ be the [noise](#def-noise) of $Y_{*}$, and
> - $\sigma^2\stackrel{\text{def}}{=}{\operatorname{Var}\mathopen{}\left(\varepsilon\right)\mathclose{}}$ be its [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance).
>
> Assume:
>
> - the new [covariate](#def-covariate) value $X_{*}$ equals the covariate value $x$ of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) and
> - the population variance $\sigma^2$ is finite.
>
> Take every expectation below to be conditional on $X_{*}= x$. Add and subtract ${\mu\mathopen{}\left(x\right)\mathclose{}}$ inside the square of the [expected prediction error](#def-epe),
>
> $${\mathbb{E}\mathopen{}\left[{\mathopen{}\left(Y_{*}- {\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}},$$
>
> expand it, and take the expectation term by term.
>
> Two of the three terms simplify. Say what each becomes, and name which facts about the noise hold by definition and which hypothesis makes the cross term zero.

> **NOTE:**
>
> *Solution 8*. Express the [prediction error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) as [noise](#def-noise) plus the error of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value), used as an [estimator](estimation.llms.md#def-estimator) of the [mean function](#def-mean-function) value ${\mu\mathopen{}\left(x\right)\mathclose{}}$:
>
> $$\begin{aligned}
> Y_{*}- {\hat{y}\mathopen{}\left(x\right)\mathclose{}}
> &= \mathopen{}\left(Y_{*}- {\mu\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{} + \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}
> && \text{(add and subtract } {\mu\mathopen{}\left(x\right)\mathclose{}} \text{)} \\
> &= \varepsilon+ \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}
> && \text{(definition of } Y_{*}\text{)}
> \end{aligned}$$
>
> Square it:
>
> $$\begin{aligned}
> {\mathopen{}\left(Y_{*}- {\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2}
> &= \varepsilon^2
> + 2 \varepsilon\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}
> + {\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2}
> && \text{(expand the square of a sum)}
> \end{aligned}$$
>
> Take the expectation of each term in turn, using [linearity of expectation](https://morrison-lab.github.io/pds/expectation.html#thm-linearity-expectation) to distribute the expectation over the sum.
>
> For the noise term, the [variance identity](https://morrison-lab.github.io/pds/variance-covariance.html#thm-variance) gives $\sigma^2= {\mathbb{E}\mathopen{}\left[\varepsilon^2\right]\mathclose{}} - {\mathopen{}\left({\mathbb{E}\mathopen{}\left[\varepsilon\right]\mathclose{}}\right)\mathclose{}}^{2}$:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[\varepsilon^2\right]\mathclose{}}
> &= \sigma^2+ {\mathopen{}\left({\mathbb{E}\mathopen{}\left[\varepsilon\right]\mathclose{}}\right)\mathclose{}}^{2}
> && \text{(variance identity)} \\
> &= \sigma^2+ 0^2
> && \text{(the noise has population mean } 0 \text{)} \\
> &= \sigma^2
> && \text{(} 0^2 = 0 \text{, and } \sigma^2+ 0 = \sigma^2\text{)}
> \end{aligned}$$
>
> For the cross term, $\varepsilon= Y_{*}- {\mu\mathopen{}\left(x\right)\mathclose{}}$ shifts $Y_{*}$ by a constant, and $Y_{*}$ is independent of $\mathcal{T}$, so $\varepsilon$ is independent of $\mathcal{T}$, and hence of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ and of ${\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}$. The expectation of a product of independent random variables is the product of their expectations:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[2 \varepsilon\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}\right]\mathclose{}}
> &= 2 {\mathbb{E}\mathopen{}\left[\varepsilon\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}\right]\mathclose{}}
> && \text{(constant factor 2)} \\
> &= 2 {\mathbb{E}\mathopen{}\left[\varepsilon\right]\mathclose{}} {\mathbb{E}\mathopen{}\left[{\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right]\mathclose{}}
> && \text{(independence)} \\
> &= 2 \cdot 0 \cdot {\mathbb{E}\mathopen{}\left[{\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right]\mathclose{}}
> && \text{(the noise has population mean } 0 \text{)} \\
> &= 0
> && \text{(zero times a number)}
> \end{aligned}$$
>
> Adding the three expectations,
>
> $${\mathbb{E}\mathopen{}\left[{\mathopen{}\left(Y_{*}- {\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}}
> = \sigma^2+ {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2}\right]\mathclose{}}.
> \tag{43}$$
>
> The noise has [population mean](https://morrison-lab.github.io/pds/expectation.html#def-expectation) $0$ by [Theorem 1](#thm-noise-mean-zero), so the algebra used only one hypothesis about the [new observation](#def-new-observation): it is independent of the [training set](#def-training-set). Independence holds for a fresh observation, and it fails for an observation the procedure was trained on, whose noise helped determine the prediction. It also fails when the new observation depends on the training data (for example, a later time in the same series), or when the same [test set](#def-test-set) was used to choose the procedure.
>
> The algebra did not use that the new pair has the same [population distribution](exploratory-descriptive.llms.md#def-population-distribution) as the training data. Suppose the new pair came from a [population](exploratory-descriptive.llms.md#def-population) whose mean function differed from the training population’s. Then [Equation 43](#eq-epe-after-noise) would still hold, with the new population’s mean function and noise variance. Its [estimation-error](estimation.llms.md#def-estimation-error) term would include the [bias](estimation.llms.md#def-bias) from that difference. So it would no longer measure how well the procedure [estimates](estimation.llms.md#def-estimate) the training population’s mean function.

> **NOTE:**
>
> **Theorem 5 (The pMSE of a prediction is the pMSE of the mean estimate plus the noise variance)** Let:
>
> - $\mathopen{}\left(X_{*}, Y_{*}\right)\mathclose{}$ be a [new observation](#def-new-observation), [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the random [training set](#def-training-set) $\mathcal{T}$,
> - $\varepsilon$ be the [noise](#def-noise) of $Y_{*}$, and
> - $\sigma^2\stackrel{\text{def}}{=}{\operatorname{Var}\mathopen{}\left(\varepsilon\right)\mathclose{}}$ be its [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance).
>
> Assume:
>
> - the new [covariate](#def-covariate) value $X_{*}$ equals the covariate value $x$ of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$, and
> - the population variance $\sigma^2$ is finite.
>
> Then, given $X_{*}= x$, the [expected squared prediction error](#def-epe) (ESPE) of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ is the sum of two terms. The first is the [residual variance](#def-irreducible-error) $\sigma^2$. The second is the [expected squared estimation error](estimation.llms.md#def-mse) (ESEE) of ${\hat{y}\mathopen{}\left(x\right)\mathclose{}}$ as an [estimator](estimation.llms.md#def-estimator) of ${\mu\mathopen{}\left(x\right)\mathclose{}}$:
>
> $${\operatorname{ESPE}\mathopen{}\left({\hat{y}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}
> = \sigma^2+ {\operatorname{ESEE}\mathopen{}\left({\hat{\mu}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}.
> \tag{44}$$

> **NOTE:**
>
> *Proof*. This is [Solution 8](#sol-epe-split-noise).

> **NOTE:**
>
> **Example 33 (The two pMSEs differ by the noise variance)** Take a population whose mean function is known: $Y\mid X= x\sim {\operatorname{N}\mathopen{}\left(\sin(2 \pi x), \sigma^2\right)\mathclose{}}$ with $\sigma= 0.3$. Let the [covariate](#def-covariate) value be $x= 0.25$, where the mean function value is ${\mu\mathopen{}\left(x\right)\mathclose{}} = 1$, and fit a cubic polynomial by least squares to $n= 30$ observations. We draw $5{,}000$ training sets, each with its own new outcome at $x$, and average the squared errors of the two targets over them.
>
> ``` downlit
> split_x0 <- 0.25
> split_reps <- 5000
> split_sigma <- 0.3
> split_truth <- function(x) sin(2 * pi * x)
> split_draw <- function(n) {
>   x <- stats::runif(n)
>   tibble::tibble(x = x, y = split_truth(x) + stats::rnorm(n, sd = split_sigma))
> }
>
> set.seed(2)
> split_errors <- purrr::map(seq_len(split_reps), \(i) {
>   train <- split_draw(30)
>   fit <- predict(lm(y ~ poly(x, 3), data = train), tibble::tibble(x = split_x0))
>   new_y <- split_truth(split_x0) + stats::rnorm(1, sd = split_sigma)
>   tibble::tibble(
>     new_outcome = (new_y - fit)^2,
>     mean_estimate = (split_truth(split_x0) - fit)^2
>   )
> }) |>
>   dplyr::bind_rows()
>
> split_pmse <- colMeans(split_errors)
> ```
>
> The pMSE of the prediction of the new outcome is 0.099. The pMSE of the prediction as an estimate of the mean is 0.011. Their difference, 0.087, is close to $\sigma^2=$ 0.09, as [Theorem 5](#thm-epe-split-noise) says. It is not exactly equal because $5{,}000$ training sets give only a Monte Carlo approximation to each expectation.

> **NOTE:**
>
> **Exercise 9 (Separate the bias)** [Equation 43](#eq-epe-after-noise) leaves one term that still mixes two ideas:
>
> $${\mathbb{E}\mathopen{}\left[{\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - \hat{y}\right)\mathclose{}}^{2}\right]\mathclose{}}.$$
>
> A prediction can miss ${\mu\mathopen{}\left(x\right)\mathclose{}}$ because its [expected prediction](#def-average-fit) is off, or because it gives a different result for every training set. These are different failures with different fixes, so the term should split into one piece for each.
>
> Split it with the same technique as before: add and subtract the expected prediction ${{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}$ ([Equation 34](#eq-average-fit)), expand, and take the expectation term by term.
>
> Which of the three terms is not random at all, and what makes the cross term zero this time?

> **NOTE:**
>
> *Solution 9*. Insert the expected prediction:
>
> $$\begin{aligned}
> {\mu\mathopen{}\left(x\right)\mathclose{}} - \hat{y}
> &= \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} + \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}
> && \text{(add and subtract } {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\text{)}
> \end{aligned}$$
>
> Square it:
>
> $$\begin{aligned}
> {\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - \hat{y}\right)\mathclose{}}^{2}
> &= {\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}}^{2}
> + 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}
> + {\mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}}^{2}
> && \text{(expand the square of a sum)}
> \end{aligned}$$
>
> Take the expectation of each term in turn.
>
> The first term does not depend on $\mathcal{T}$: ${\mu\mathopen{}\left(x\right)\mathclose{}}$ is a constant, and ${{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}$ has already been averaged over training sets. The expectation of a constant is that constant:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}}^{2}\right]\mathclose{}}
> &= {\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}}^{2}
> && \text{(expectation of a constant)} \\
> &= {\mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mu\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2}
> && \text{(a number and its negative have the same square)} \\
> &= {\mathopen{}\left({\operatorname{Bias}\mathopen{}\left(\hat{y}\right)\mathclose{}}\right)\mathclose{}}^{2}
> && \text{(} {\operatorname{Bias}\mathopen{}\left(\hat{y}\right)\mathclose{}} = {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mu\mathopen{}\left(x\right)\mathclose{}} \text{, }\href{#thm-prediction-bias-average-fit}{\text{Theorem~3}}\text{)}
> \end{aligned}$$
>
> The cross term vanishes, and this time not by independence but because the expected prediction is the expectation of the prediction. The first factor is a constant, so it comes out of the expectation:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}\right]\mathclose{}}
> &= 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} {\mathbb{E}\mathopen{}\left[{{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right]\mathclose{}}
> && \text{(constant factors)} \\
> &= 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({\mathbb{E}\mathopen{}\left[{{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right]\mathclose{}} - {\mathbb{E}\mathopen{}\left[\hat{y}\right]\mathclose{}}\right)\mathclose{}
> && \text{(linearity)} \\
> &= 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mathbb{E}\mathopen{}\left[\hat{y}\right]\mathclose{}}\right)\mathclose{}
> && \text{(expectation of a constant)} \\
> &= 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}
> && \text{(definition of the expected prediction)} \\
> &= 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \cdot 0
> && \text{(} a - a = 0 \text{)} \\
> &= 0
> && \text{(a number times zero)}
> \end{aligned}$$
>
> The third term is the expectation of the squared deviation of the prediction from its mean, which is the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of the prediction:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}}^{2}\right]\mathclose{}}
> &= {\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\hat{y}- {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}}^{2}\right]\mathclose{}}
> && \text{(a number and its negative have the same square)} \\
> &= {\operatorname{Var}\mathopen{}\left(\hat{y}\right)\mathclose{}}
> && \text{(definition of variance)}
> \end{aligned}$$
>
> Adding the three expectations,
>
> $${\mathbb{E}\mathopen{}\left[{\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - \hat{y}\right)\mathclose{}}^{2}\right]\mathclose{}}
> = {\mathopen{}\left({\operatorname{Bias}\mathopen{}\left(\hat{y}\right)\mathclose{}}\right)\mathclose{}}^{2} + {\operatorname{Var}\mathopen{}\left(\hat{y}\right)\mathclose{}}.
> \tag{45}$$
>
> Neither cross term needed the noise to be normal, and neither assumed anything about the fitting procedure: $g$ can be a line, a tree or a neural network. This split is specific to squared-error loss, the loss of this chapter’s examples.

> **NOTE:**
>
> **Theorem 6 (Bias, variance and noise)** Let:
>
> - $\mathopen{}\left(X_{*}, Y_{*}\right)\mathclose{}$ be a [new observation](#def-new-observation), [independent](https://morrison-lab.github.io/pds/independence.html#def-indpt) of the random [training set](#def-training-set) $\mathcal{T}$,
> - $\varepsilon$ be the [noise](#def-noise) of $Y_{*}$, and
> - $\sigma^2\stackrel{\text{def}}{=}{\operatorname{Var}\mathopen{}\left(\varepsilon\right)\mathclose{}}$ be its [population variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), and
> - ${\mathbb{B}\mathopen{}\left[\hat{y}\right]\mathclose{}}$ and ${\mathbb{V}\mathopen{}\left[\hat{y}\right]\mathclose{}}$ be short forms of the [bias](#def-prediction-bias) ${\operatorname{Bias}\mathopen{}\left(\hat{y}\right)\mathclose{}}$ and the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) ${\operatorname{Var}\mathopen{}\left(\hat{y}\right)\mathclose{}}$ of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value).
>
> Assume:
>
> - the new [covariate](#def-covariate) value $X_{*}$ equals the covariate value $x$ of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value),
> - the population variance $\sigma^2$ is finite, and
> - the expected squared prediction ${\mathbb{E}\mathopen{}\left[{\mathopen{}\left(\hat{y}\right)\mathclose{}}^{2}\right]\mathclose{}}$ is finite.
>
> Then the [expected prediction error at](#def-epe) $x$ is the squared [bias](#def-prediction-bias) of the prediction $\hat{y}$, plus its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), plus $\sigma^2$:
>
> $${\operatorname{EPE}^{g}_{n}\mathopen{}\left(x\right)\mathclose{}} = {\mathopen{}\left({\mathbb{B}\mathopen{}\left[\hat{y}\right]\mathclose{}}\right)\mathclose{}}^{2}
> + {\mathbb{V}\mathopen{}\left[\hat{y}\right]\mathclose{}} + \sigma^2.
> \tag{46}$$

> **NOTE:**
>
> *Proof*. Every [expectation](https://morrison-lab.github.io/pds/expectation.html#def-expectation) below is taken given $X_{*}= x$. By [Theorem 5](#thm-epe-split-noise), the [expected squared prediction error](#def-epe) is the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) of the [noise](#def-noise) plus the [pMSE](estimation.llms.md#def-mse) of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value), used as an [estimator](estimation.llms.md#def-estimator) of ${\mu\mathopen{}\left(x\right)\mathclose{}}$. That pMSE is the squared [bias](#def-prediction-bias) plus the [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). To see this, add and subtract the [expected prediction](#def-average-fit) ${{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}$ inside the square and expand it:
>
> $$\begin{aligned}
> {\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - \hat{y}\right)\mathclose{}}^{2}
> &= {\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}}^{2}
> + 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}
> + {\mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}}^{2}.
> \end{aligned}$$
>
> This choice splits the error about ${{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}$, the center of the prediction’s distribution, so the pieces are the bias and the variance. Take the expectation of the three terms, one at a time:
>
> $$\begin{aligned}
> {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}}^{2}\right]\mathclose{}}
> &= {\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{}}^{2}
> && \text{(a constant is its own expectation)} \\
> &= {\mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mu\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}^{2} = {\mathopen{}\left({\mathbb{B}\mathopen{}\left[\hat{y}\right]\mathclose{}}\right)\mathclose{}}^{2}
> && \text{(squaring ignores the sign; the bias is ${{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mu\mathopen{}\left(x\right)\mathclose{}}$)} \\
> {\mathbb{E}\mathopen{}\left[2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}\right]\mathclose{}}
> &= 2 \mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - {{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}\right)\mathclose{} \mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- {\mathbb{E}\mathopen{}\left[\hat{y}\right]\mathclose{}}\right)\mathclose{}
> && \text{(constants come out of the expectation)} \\
> &= 0
> && \text{(${{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}$ is the expectation of $\hat{y}$)} \\
> {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({{\mathbb{E}_{\mathsf{T}}\mathopen{}\left[\hat{y}\right]\mathclose{}}}- \hat{y}\right)\mathclose{}}^{2}\right]\mathclose{}}
> &= {\mathbb{V}\mathopen{}\left[\hat{y}\right]\mathclose{}}
> && \text{(definition of the variance)}
> \end{aligned}$$
>
> Substituting the split of the pMSE into [Equation 44](#eq-epe-split-noise):
>
> $$\begin{aligned}
> {\operatorname{EPE}^{g}_{n}\mathopen{}\left(x\right)\mathclose{}}
> &= \sigma^2+ {\mathbb{E}\mathopen{}\left[{\mathopen{}\left({\mu\mathopen{}\left(x\right)\mathclose{}} - \hat{y}\right)\mathclose{}}^{2}\right]\mathclose{}}
> && \text{(separating the noise)} \\
> &= \sigma^2+ {\mathopen{}\left({\mathbb{B}\mathopen{}\left[\hat{y}\right]\mathclose{}}\right)\mathclose{}}^{2} + {\mathbb{V}\mathopen{}\left[\hat{y}\right]\mathclose{}}
> && \text{(separating the bias)} \\
> &= {\mathopen{}\left({\mathbb{B}\mathopen{}\left[\hat{y}\right]\mathclose{}}\right)\mathclose{}}^{2} + {\mathbb{V}\mathopen{}\left[\hat{y}\right]\mathclose{}} + \sigma^2
> && \text{(reorder the terms)}
> \end{aligned}$$

> **NOTE:**
>
> *Remark 17* (Other names, and how the expected error splits). Hastie et al. [\[5, Sec. 7.2\]](#ref-hastie2009elements) also call $\operatorname{Err}_{\mathcal{T}}$ the *test error*, and in sec. 7.12 the *conditional* test error. It is the [risk](https://morrison-lab.github.io/pds/expectation.html#def-risk) of the prediction ${\hat{y}\mathopen{}\left(X_{*}\right)\mathclose{}}$ under the [loss](https://morrison-lab.github.io/pds/expectation.html#def-loss-function) $L$, computed with the training set held fixed.
>
> The argument $n$ of the [expected generalization error](#def-expected-generalization-error) ${\operatorname{Err}^{g}\mathopen{}\left(n\right)\mathclose{}}$ of a fitting procedure $g$ records that it depends on how many observations each training set has. By [Theorem 2](#thm-expected-error-epe), ${\operatorname{Err}^{g}\mathopen{}\left(n\right)\mathclose{}}$ averages the expected prediction error at each covariate value, and [Theorem 6](#thm-epe-decomposition) splits each of those expected prediction errors, under squared-error loss, into a squared bias, a variance and a noise variance.

> **NOTE:**
>
> **Definition 40 (Flexibility)** Let $g_{1}$ and $g_{2}$ be [fitting procedures](#def-fitting-procedure) that each choose, by least squares, a [fitted model](#def-fitted-model) from a set of candidate [functions](https://morrison-lab.github.io/mcs/functions.html#def-function), $\mathcal{G}_{1}$ and $\mathcal{G}_{2}$ respectively. The procedure $g_{2}$ is **at least as flexible** as $g_{1}$ if every candidate of $g_{1}$ is also a candidate of $g_{2}$:
>
> $$\mathcal{G}_{1} \subseteq \mathcal{G}_{2}.
> \tag{47}$$

> **NOTE:**
>
> *Remark 18* (Source: Flexibility). James et al. [\[7, Sec. 2.1.3\]](#ref-james2021islr2e) use flexibility without a formal definition.

> **NOTE:**
>
> *Remark 19* (Polynomial degree orders flexibility). Least-squares polynomial fits are ordered by degree: a polynomial of degree $d$ is also a polynomial of degree $d+ 1$ whose coefficient of $x^{d+ 1}$ is zero, so the fit of degree $d+ 1$ is [at least as flexible](#def-flexibility) as the fit of degree $d$. The four fits of [Exercise 1](#exr-overfitting) are ordered this way. [Definition 40](#def-flexibility) is narrower than the informal use of the word in James et al. [\[7, Sec. 2.1.3\]](#ref-james2021islr2e): it orders only procedures whose candidate sets are nested. Other procedures can be compared by other measures, such as the effective number of parameters [\[5, Sec. 7.6\]](#ref-hastie2009elements).

> **NOTE:**
>
> **Definition 41 (Bias–variance trade-off)** Let $g_{1}, \ldots, g_{L}$ be [fitting procedures](#def-fitting-procedure), each [at least as flexible](#def-flexibility) as the one before, and let $\mathcal{T}$ be a random [training set](#def-training-set). At a covariate value $x$, with $\mu$ the [mean function](#def-mean-function), there is a **[bias](https://en.wiktionary.org/wiki/bias)–[variance](https://en.wiktionary.org/wiki/variance) [trade-off](https://en.wiktionary.org/wiki/trade-off)** among them when, from each procedure to the next, the squared [bias](#def-prediction-bias) of the [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) does not rise and its [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) does not fall:
>
> $$\begin{aligned}
> {\mathopen{}\left({\operatorname{Bias}\mathopen{}\left({{\hat{y}_{\mathcal{M}+ 1}}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}\right)\mathclose{}}^{2} &\le {\mathopen{}\left({\operatorname{Bias}\mathopen{}\left({{\hat{y}_{\mathcal{M}}}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}}\right)\mathclose{}}^{2},
> \\
> {\operatorname{Var}\mathopen{}\left({{\hat{y}_{\mathcal{M}+ 1}}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}} &\ge {\operatorname{Var}\mathopen{}\left({{\hat{y}_{\mathcal{M}}}\mathopen{}\left(x\right)\mathclose{}}\right)\mathclose{}},
> \qquad \mathcal{M}= 1, \ldots, L- 1.
> \end{aligned}
> \tag{48}$$
>
> Source: James et al. [\[7, Sec. 2.2.2\]](#ref-james2021islr2e); Wikipedia contributors [\[12\]](#ref-wikipedia_bias_variance_tradeoff).

> **NOTE:**
>
> *Remark 20* (Overfitting and the trade-off). By [Theorem 6](#thm-epe-decomposition), ${\operatorname{EPE}^{g_{\mathcal{M}}}_{n}\mathopen{}\left(x\right)\mathclose{}}$ is the squared bias plus the variance plus $\sigma^2$. Under a [bias–variance trade-off](#def-bias-variance-tradeoff) among ${\hat{y}_{1}}, \ldots, {\hat{y}_{L}}$, moving from ${\hat{y}_{\mathcal{M}}}$ to ${\hat{y}_{\mathcal{M}+ 1}}$ lowers the expected squared prediction error at $x$ when the squared bias falls by more than the variance rises, and raises it otherwise. The smallest of ${\operatorname{EPE}^{g_{1}}_{n}\mathopen{}\left(x\right)\mathclose{}}, \ldots, {\operatorname{EPE}^{g_{L}}_{n}\mathopen{}\left(x\right)\mathclose{}}$ is often at some $g_{\mathcal{M}}$ with $1 < \mathcal{M}< L$ [\[7, Sec. 2.2.2\]](#ref-james2021islr2e), but not always: if the mean function $\mu$ is among the functions that candidate $1$ can fit, the squared bias of ${\hat{y}_{1}}$ can be zero, and then no more flexible ${\hat{y}_{\mathcal{M}}}$ has a smaller squared bias and, under the trade-off, none has a smaller variance, so none has a smaller expected squared prediction error. Past the candidate with the smallest expected squared prediction error, the more flexible candidates have lowered their squared bias by less than they have raised their variance, and their fitted models tend to [overfit](#def-overfitting): they fit their training sets more closely than the fitted model of the candidate with the smallest expected squared prediction error but predict new observations worse.

> **NOTE:**
>
> *Remark 21* (Coefficients per observation). Adding coefficients to a least-squares fit makes it [at least as flexible](#def-flexibility) as before. With few observations per coefficient, the variance this adds can outweigh the squared bias it removes, which is the overfitting side of [Remark 20](#rem-overfitting-tradeoff). In [Exercise 1](#exr-overfitting), each added power of `wt`, like an added predictor, is one more coefficient fitted to the same 20 cars: the degree-4 fit has five coefficients for those 20 cars.

> **NOTE:**
>
> **Exercise 10 (Held-out predictions and the generalization error)** A [fitted model](#def-fitted-model) $\hat{y}$ is fitted to a [training set](#def-training-set) $\mathcal{T}$. A [held-out set](#def-held-out-set) of $m$ observations $(X_{*,1}, Y_{*,1}), \ldots, (X_{*,m}, Y_{*,m})$ is drawn from the same population as the new observation $(X_{*}, Y_{*})$ of [Definition 22](#def-generalization-error), each independently of $\mathcal{T}$. Write $\ell_{*,j}$ for the [loss](#def-observation-loss) of $\hat{y}$ on held-out observation $j$.
>
> Find, given $\mathcal{T}$, the expected sample mean loss of the held-out predictions, in terms of the generalization error $\operatorname{Err}_{\mathcal{T}}$:
>
> $${\mathbb{E}\mathopen{}\left[\frac{1}{m}\sum_{j=1}^{m} \ell_{*,j} \mid \mathcal{T}\right]\mathclose{}}.$$

> **NOTE:**
>
> *Solution 10*. Given $\mathcal{T}$, the [fitted model](#def-fitted-model) $\hat{y}$ is fixed. Each held-out pair has the same distribution as $(X_{*}, Y_{*})$ and is independent of $\mathcal{T}$, so each loss has conditional expectation ${\mathbb{E}\mathopen{}\left[\ell_{*,j} \mid \mathcal{T}\right]\mathclose{}} = \operatorname{Err}_{\mathcal{T}}$ by [Equation 16](#eq-generalization-error). Then
>
> $$\begin{aligned}
> & {\mathbb{E}\mathopen{}\left[\frac{1}{m}\sum_{j=1}^{m} \ell_{*,j} \mid \mathcal{T}\right]\mathclose{}}
> \\
> &\quad = \frac{1}{m} {\mathbb{E}\mathopen{}\left[\sum_{j=1}^{m} \ell_{*,j} \mid \mathcal{T}\right]\mathclose{}}
> && \text{(constant } 1/m\text{ out)}
> \\
> &\quad = \frac{1}{m} \sum_{j=1}^{m} {\mathbb{E}\mathopen{}\left[\ell_{*,j} \mid \mathcal{T}\right]\mathclose{}}
> && \text{(linearity of } \mathbb{E}\text{)}
> \\
> &\quad = \frac{1}{m} \sum_{j=1}^{m} \operatorname{Err}_{\mathcal{T}}
> && \text{(each term, as above)}
> \\
> &\quad = \frac{1}{m} \mathopen{}\left(m\, \operatorname{Err}_{\mathcal{T}}\right)\mathclose{}
> && \text{(} m\text{ equal terms)}
> \\
> &\quad = \mathopen{}\left(\frac{1}{m} \cdot m\right)\mathclose{} \operatorname{Err}_{\mathcal{T}}
> && \text{(regroup the product)}
> \\
> &\quad = 1 \cdot \operatorname{Err}_{\mathcal{T}}
> && (\tfrac{1}{m} \cdot m= 1)
> \\
> &\quad = \operatorname{Err}_{\mathcal{T}}
> && \text{(multiplying by 1 changes nothing)}
> \end{aligned}$$
>
> The step labeled “each term, as above” is the one that needs the held-out set to be independent of $\mathcal{T}$.

> **NOTE:**
>
> **Theorem 7 (The held-out sample mean loss estimates the generalization error)** Let a [fitted model](#def-fitted-model) $\hat{y}$ be fitted to a [training set](#def-training-set) $\mathcal{T}$, and let a [held-out set](#def-held-out-set) of $m$ observations $(X_{*,1}, Y_{*,1}), \ldots, (X_{*,m}, Y_{*,m})$ be drawn from the same population as $(X_{*}, Y_{*})$, each independently of $\mathcal{T}$. Write $\ell_{*,j}$ for the [loss](#def-observation-loss) of $\hat{y}$ on held-out observation $j$. Then, given $\mathcal{T}$, the expected sample mean loss of the held-out predictions is the [generalization error](#def-generalization-error):
>
> $${\mathbb{E}\mathopen{}\left[\frac{1}{m}\sum_{j=1}^{m} \ell_{*,j} \mid \mathcal{T}\right]\mathclose{}}
> = \operatorname{Err}_{\mathcal{T}}.$$

> **NOTE:**
>
> *Proof*. This is [Solution 10](#sol-held-out-unbiased).

> **NOTE:**
>
> *Remark 22* (Training error is optimistic). The same argument fails for the training set. The training pairs are not independent of $\mathcal{T}$: they are $\mathcal{T}$, and $\hat{y}$ was fitted to make their prediction errors small. So the argument of [Theorem 7](#thm-held-out-unbiased), that each loss has conditional expectation $\operatorname{Err}_{\mathcal{T}}$, does not hold for them, and the [training error](#def-training-mse) $\overline{\operatorname{err}}$ is typically *smaller* than $\operatorname{Err}_{\mathcal{T}}$ [\[5, Sec. 7.4\]](#ref-hastie2009elements). [Exercise 1](#exr-overfitting) shows the pattern: training sRMSE keeps falling as the degree grows, while held-out sRMSE does not.

> **NOTE:**
>
> **Example 34 (Training error and generalization error by degree)** Real data never reveal $\operatorname{Err}_{\mathcal{T}}$, but a simulation can, because it can draw as many new observations as we like. Here the population is known: $X\sim \operatorname{Uniform}(0, 1)$ and $Y\mid X= x\sim {\operatorname{N}\mathopen{}\left(\sin(2 \pi x), \sigma^2\right)\mathclose{}}$, with $\sigma= 0.3$. We draw one training set of $n= 30$ observations, fit a polynomial in $x$ of each degree from 1 to 10 by least squares, and score each fit on the training set and on $10{,}000$ new observations. By [Theorem 7](#thm-held-out-unbiased), the second score has expectation $\operatorname{Err}_{\mathcal{T}}$ given the training set, and with $10{,}000$ observations it is a precise estimate of it.
>
> ``` downlit
> sim_sigma <- 0.3
> sim_truth <- function(x) sin(2 * pi * x)
> sim_draw <- function(n) {
>   x <- stats::runif(n)
>   tibble::tibble(x = x, y = sim_truth(x) + stats::rnorm(n, sd = sim_sigma))
> }
>
> set.seed(1)
> sim_train <- sim_draw(30)
> sim_new <- sim_draw(10000)
> sim_degrees <- 1:10
>
> sim_errors <- tibble::tibble(degree = sim_degrees) |>
>   dplyr::mutate(
>     fit = purrr::map(degree, \(d) lm(y ~ poly(x, d), data = sim_train)),
>     training = purrr::map_dbl(fit, rmse, data = sim_train),
>     generalization = purrr::map_dbl(fit, rmse, data = sim_new)
>   ) |>
>   dplyr::select(-fit)
>
> sim_errors
> ```
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > sim_errors |>
> >   tidyr::pivot_longer(
> >     c(training, generalization),
> >     names_to = "error",
> >     values_to = "rmse"
> >   ) |>
> >   ggplot2::ggplot(ggplot2::aes(degree, rmse, colour = error, shape = error)) +
> >   ggplot2::geom_hline(yintercept = sim_sigma, linetype = "dashed") +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_point(size = 2) +
> >   ggplot2::scale_x_continuous(breaks = sim_degrees) +
> >   ggplot2::scale_y_log10() +
> >   ggplot2::labs(
> >     x = "polynomial degree",
> >     y = "root mean squared error (log scale)",
> >     colour = NULL,
> >     shape = NULL
> >   ) +
> >   ggplot2::theme_bw() +
> >   ggplot2::theme(legend.position = "top")
> > ```
> >
> > [![Root mean squared error against polynomial degree from 1 to 10. The training error falls as the degree grows. The estimated generalization error falls at the low degrees, then levels off and rises slightly. A dashed horizontal line marks the noise standard deviation, 0.3.](model-validation_files/figure-html/train-test-error-plot-1.png)](model-validation_files/figure-html/train-test-error-plot-1.png "Figure 3: Training sRMSE and estimated generalization error (sRMSE on 10{,}000 new observations) of polynomial fits to one simulated training set of n= 30. The dashed line is the noise standard deviation \sigma, the square root of the residual variance.")
> >
> > Figure 3: Training sRMSE and estimated generalization error (sRMSE on $10{,}000$ new observations) of polynomial fits to one simulated training set of $n= 30$. The dashed line is the noise standard deviation $\sigma$, the square root of the [residual variance](#def-irreducible-error).
>
> Show code
>
> ``` downlit
> sim_best_generalization <-
>   sim_errors$degree[which.min(sim_errors$generalization)]
> sim_best_training <- sim_errors$degree[which.min(sim_errors$training)]
> sim_n_below <- c(
>   training = sum(sim_errors$training < sim_sigma),
>   generalization = sum(sim_errors$generalization < sim_sigma)
> )
> c(
>   best_by_training = sim_best_training,
>   best_by_generalization = sim_best_generalization,
>   n_below_sigma2 = sim_n_below
> )
> #>              best_by_training        best_by_generalization 
> #>                            10                             5 
> #>       n_below_sigma2.training n_below_sigma2.generalization 
> #>                             8                             0
> ```
>
> The training error is smallest at degree 10 and never rises as the degree grows, because each polynomial family contains the one before it. The estimated generalization error is smallest at degree 5. No [fitted model](#def-fitted-model) can have generalization [pRMSE](estimation.llms.md#def-rmse) below $\sigma= 0.3$. Yet the training sRMSE falls below $\sigma$ at 8 of the ten degrees, while the estimated generalization error falls below it at 0 of them: the training error is [optimistic](#rem-training-mse-optimistic).

# 5 Training, validation, and test sets

> **NOTE:**
>
> **Exercise 11 (Sizes of a three-way split)** The `mtcars` data frame has $n= 32$ cars. Suppose we assign $\lfloor 0.6 n\rfloor$ cars to a training set, $\lfloor 0.2 n\rfloor$ cars to a validation set, and all remaining cars to a test set. How many cars are in each set?

> **NOTE:**
>
> *Solution 11*. $$\begin{aligned}
>   \lfloor 0.6 \cdot 32 \rfloor &= \lfloor 19.2 \rfloor \\
>   &= 19
> \end{aligned}$$
>
> training cars,
>
> $$\begin{aligned}
>   \lfloor 0.2 \cdot 32 \rfloor &= \lfloor 6.4 \rfloor \\
>   &= 6
> \end{aligned}$$
>
> validation cars, and $32 - 19 - 6 = 7$ test cars.

> **NOTE:**
>
> **Definition 42 (Training/validation/test split)** A **training/validation/test split** divides the observations $1, \ldots, n$ of a data set into three disjoint sets of indices, $I_{\text{train}}$, $I_{\text{val}}$ and $I_{\text{test}}$, and takes the observations in $I_{\text{train}}$ as the [training set](#def-training-set):
>
> $$\begin{aligned}
> & I_{\text{train}}\cup I_{\text{val}}\cup I_{\text{test}}= {\mathopen{}\left\{1, \ldots, n\right\}\mathclose{}},
> \\
> & I_{\text{train}}\cap I_{\text{val}}= \emptyset,
> \\
> & I_{\text{train}}\cap I_{\text{test}}= \emptyset,
> \\
> & I_{\text{val}}\cap I_{\text{test}}= \emptyset,
> \\
> & \mathcal{T}= \mathopen{}\left((x_{i}, y_{i})\right)\mathclose{}_{i\in I_{\text{train}}}.
> \end{aligned}
> \tag{49}$$
>
> Source: James et al. [\[7, pp. 198–201\]](#ref-james2021islr2e); Wikipedia contributors [\[4\]](#ref-wikipedia_training_validation_and_test_data_sets).

> **NOTE:**
>
> **Example 35 (Split sizes for 32 cars)** In [Exercise 11](#exr-data-splits), a rule of 60% / 20% / 20% on $n= 32$ cars gives sets of 19, 6, and 7 cars, and the 7 test cars are used only once, after the model is chosen. [Figure 4](#fig-data-splits-sizes) shows one random split with those sizes.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > set_sizes <- c(training = 19, validation = 6, test = 7)
> > set_names <- names(set_sizes)
> > set.seed(1)
> > split_cars <-
> >   datasets::mtcars |>
> >   tibble::rownames_to_column("car") |>
> >   dplyr::mutate(
> >     row = dplyr::row_number(),
> >     `assigned to` = set_names |>
> >       rep(times = set_sizes) |>
> >       sample() |>
> >       factor(levels = set_names)
> >   ) |>
> >   dplyr::select(row, `assigned to`, car, mpg, wt, hp)
> > split_cells <-
> >   split_cars |>
> >   dplyr::mutate(dplyr::across(mpg:hp, as.character)) |>
> >   tidyr::pivot_longer(
> >     car:hp,
> >     names_to = "variable",
> >     values_to = "value"
> >   ) |>
> >   dplyr::mutate(variable = forcats::fct_inorder(variable))
> > set_colors <- c(training = "#9ECAE9", validation = "#F2C14E", test = "#E8A0BF")
> > no_gap <- ggplot2::expansion()
> > blank <- ggplot2::element_blank()
> >
> > split_cells |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = variable, y = row, fill = `assigned to`) +
> >   ggplot2::geom_tile(color = "white") +
> >   ggplot2::geom_text(ggplot2::aes(label = value), size = 3) +
> >   ggplot2::scale_x_discrete(position = "top") +
> >   ggplot2::scale_y_reverse(breaks = split_cars$row, expand = no_gap) +
> >   ggplot2::scale_fill_manual(values = set_colors) +
> >   ggplot2::theme_minimal() +
> >   ggplot2::theme(
> >     legend.position = "bottom",
> >     axis.title.x = blank,
> >     panel.grid = blank
> >   )
> > ```
> >
> > [![A table of the 32 cars in the mtcars data, one row per car, with its fuel economy, weight and horsepower. Each row is shaded by the set it is assigned to, 19 training, 6 validation and 7 test. The three colors are mixed through the table, because the assignment is random.](model-validation_files/figure-html/data-splits-sizes-plot-1.png)](model-validation_files/figure-html/data-splits-sizes-plot-1.png "Figure 4: The rows of the mtcars data set, colored by the set that each car is assigned to. A different random assignment would color different rows, but the three sets would keep their sizes.")
> >
> > Figure 4: The [rows](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) of the `mtcars` [data set](#def-data-set), colored by the set that each car is assigned to. A different random assignment would color different rows, but the three sets would keep their sizes.

> **NOTE:**
>
> **Definition 43 (Model selection)** **Model selection** is choosing one [fitted model](#def-fitted-model) from a set of candidate fitted models from different [model families](#def-model-family), using observations that were [held out](#def-held-out-set) from fitting.
>
> Source: Wikipedia contributors [\[13\]](#ref-wikipedia_model_selection).

> **NOTE:**
>
> **Example 36 (Choosing a polynomial degree)** In [Example 21](#exm-tuning-parameter), the candidates are the least-squares fitted models from four polynomial model families, the families of degree $1$ (“linear”), $2$ (“quadratic”), $3$ (“cubic”) and $4$ (“quartic”). Choosing among these four fitted models is model selection, and the observations it uses are cars held out from fitting.

> **NOTE:**
>
> **Definition 44 (Validation set)** The **validation set** of a [training/validation/test split](#def-data-splits) is the [held-out set](#def-held-out-set) of observations indexed by $I_{\text{val}}$, used for [model selection](#def-model-selection) among candidate [fitted models](#def-fitted-model) fitted to the training set:
>
> $$\mathopen{}\left((x_{i}, y_{i})\right)\mathclose{}_{i\in I_{\text{val}}}.
> \tag{50}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_training_validation_and_test_data_sets).

> **NOTE:**
>
> **Definition 45 (Validation error)** The **validation error** of a [fitted model](#def-fitted-model) $\hat{y}$ fitted to a [training set](#def-training-set) $\mathcal{T}$ is its sample mean [loss](#def-observation-loss) $\ell_{i}$ on the [validation set](#def-validation-set), indexed by $I_{\text{val}}$:
>
> $$\overline{\operatorname{err}}_{\text{val}}\stackrel{\text{def}}{=}\frac{1}{\mathopen{}\left|I_{\text{val}}\right|\mathclose{}}\sum_{i\in I_{\text{val}}} \ell_{i}.
> \tag{51}$$

> **NOTE:**
>
> **Definition 46 (Validation choice)** Given candidate [fitting procedures](#def-fitting-procedure) $g_{1}, \ldots, g_{L}$, the **validation choice** $\hat{\mathcal{M}}$ is the index of the candidate whose [fitted model](#def-fitted-model), fitted to the training set $\mathcal{T}$, has the smallest [validation error](#def-validation-error):
>
> $$\hat{\mathcal{M}} \stackrel{\text{def}}{=}\arg \min_{\mathcal{M}} \frac{1}{\mathopen{}\left|I_{\text{val}}\right|\mathclose{}}\sum_{i\in I_{\text{val}}}
> {L\mathopen{}\left(y_{i}, {{\hat{y}_{\mathcal{M}}}\mathopen{}\left(x_{i}\right)\mathclose{}}\right)\mathclose{}}.
> \tag{52}$$

> **NOTE:**
>
> **Definition 47 (Test set)** The **test set** of a [training/validation/test split](#def-data-splits) is the [held-out set](#def-held-out-set) of observations indexed by $I_{\text{test}}$, on which the [fitted model](#def-fitted-model) ${\hat{y}_{\hat{\mathcal{M}}}}$ that the [validation choice](#def-validation-choice) picks is scored:
>
> $$\mathopen{}\left((x_{i}, y_{i})\right)\mathclose{}_{i\in I_{\text{test}}}.
> \tag{53}$$
>
> Source: Wikipedia contributors [\[4\]](#ref-wikipedia_training_validation_and_test_data_sets).

> **NOTE:**
>
> **Definition 48 (Test error)** The **test error** of a [fitted model](#def-fitted-model) $\hat{y}$ fitted to a [training set](#def-training-set) $\mathcal{T}$ is its sample mean [loss](#def-observation-loss) $\ell_{i}$ on the [test set](#def-test-set), indexed by $I_{\text{test}}$:
>
> $$\overline{\operatorname{err}}_{\text{test}}\stackrel{\text{def}}{=}\frac{1}{\mathopen{}\left|I_{\text{test}}\right|\mathclose{}}\sum_{i\in I_{\text{test}}} \ell_{i}.
> \tag{54}$$

> **NOTE:**
>
> **Definition 49 (Error rate (misclassification rate))** The **error rate** of a [fitted model](#def-fitted-model) $\hat{y}$ for a [categorical](data.llms.md#def-categorical-var) outcome on a set of observations is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean) of the [loss](#def-observation-loss) under 0-1 loss, ${L\mathopen{}\left(y, \hat{y}\right)\mathclose{}} = \mathbb{1}_{y\neq \hat{y}}$, which is 1 for a wrong [prediction](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) and 0 for a correct one. The error rate is the proportion of observations in the set whose predicted category differs from the observed category.

> **NOTE:**
>
> **Example 37 (Test error rate of a low-birth-weight classifier)** The `birthwt` data hold births at Baystate Medical Center in Springfield, Massachusetts [\[8\]](#ref-hosmer1989applied), as distributed in R’s `MASS` package [\[9\]](#ref-venables2002modern). The outcome `low` is 1 for a birth weight under 2.5 kg and 0 otherwise. We fit a [logistic regression](https://morrison-lab.github.io/rme/chapters/logistic-regression.html#def-logistic-regression) of `low` on the mother’s age, weight at her last menstrual period, smoking status, history of hypertension, and presence of uterine irritability. The [fitted model](#def-fitted-model) [predicts](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) `low = 1` when its fitted [probability](https://morrison-lab.github.io/pds/probability-basics.html#def-probability) exceeds 0.5. We use every third row as the [test set](#def-test-set) and fit on the remaining rows, the [training set](#def-training-set).
>
> ## R
>
> ``` downlit
> birthwt <- read.csv("data/birthwt.csv")
> is_test <- seq_len(nrow(birthwt)) %% 3 == 0
>
> fit_low <- glm(
>   low ~ age + lwt + smoke + ht + ui,
>   family = binomial,
>   data = birthwt[!is_test, ]
> )
>
> predicted_low <- function(data) {
>   as.integer(predict(fit_low, newdata = data, type = "response") > 0.5)
> }
>
> error_rates <- c(
>   training = mean(predicted_low(birthwt[!is_test, ]) != birthwt$low[!is_test]),
>   test = mean(predicted_low(birthwt[is_test, ]) != birthwt$low[is_test])
> )
> error_rates
> #> training     test 
> #> 0.261905 0.396825
> ```
>
> ## Python
>
> ``` python
> import numpy as np
> import pandas as pd
> import statsmodels.formula.api as smf
>
> birthwt = pd.read_csv("data/birthwt.csv")
> is_test = (np.arange(1, len(birthwt) + 1) % 3 == 0)
>
> fit_low = smf.logit(
>     "low ~ age + lwt + smoke + ht + ui", data=birthwt[~is_test]
> ).fit(disp=False)
>
>
> def predicted_low(data):
>     return (fit_low.predict(data) > 0.5).astype(int)
>
>
> error_rates = {
>     "training": (predicted_low(birthwt[~is_test]) != birthwt["low"][~is_test]).mean(),
>     "test": (predicted_low(birthwt[is_test]) != birthwt["low"][is_test]).mean(),
> }
> error_rates
> #> {'training': np.float64(0.2619047619047619), 'test': np.float64(0.3968253968253968)}
> ```
>
> Of the 189 births, 63 are in the [test set](#def-test-set). The [covariates](#def-covariate) are chosen for simplicity, not for predictive quality. The [fitted model](#def-fitted-model) gets the wrong birth-weight category for 39.7% of the test births, so its [test error rate](https://morrison-lab.github.io/lds/chapters/generalization.html#def-test-error-rate) is 0.397. Its [training error rate](https://morrison-lab.github.io/lds/chapters/generalization.html#def-training-error-rate) is 0.262.

> **NOTE:**
>
> *Remark 23* (What each set is for). Each set of a [training/validation/test split](#def-data-splits) has one job:
>
> - the training set is used to fit each candidate model, which estimates its parameters;
> - the validation set is used to compare the candidates, choose transformations, or choose values of a [tuning parameter](#def-tuning-parameter);
> - the test set is used once, after the validation choice is made, to estimate the [generalization error](#def-generalization-error) of the chosen fitted model.
>
> The chosen fitted model won on the validation set partly because of that particular validation sample, so its prediction error on the validation set is optimistic as an estimate of its generalization error. Keeping the test set out of every choice is what makes its score free of that optimism.
>
> For further reading, the machine learning notes define the same three sets in their own notation: the [training set](https://morrison-lab.github.io/lds/chapters/big-ideas.html#def-training-set), the [validation set](https://morrison-lab.github.io/lds/chapters/big-ideas.html#def-validation-set), and the [test set](https://morrison-lab.github.io/lds/chapters/big-ideas.html#def-test-set). They use a different symbol for the training set and a parenthesized observation index, but the same three-way split.

> **NOTE:**
>
> *Remark 24* (What the validation and test errors estimate). The [validation error](#def-validation-error) and the [test error](#def-test-error) differ from the [training error](#def-training-mse) $\overline{\operatorname{err}}$ only in the set on which the [fitted model](#def-fitted-model) is evaluated. The model was not fitted to the validation or [test set](#def-test-set), so each [estimates](estimation.llms.md#def-estimate) the [generalization error](#def-generalization-error) of the fitted model without the optimism of the training error. The [validation choice](#def-validation-choice) selects the model with the smallest validation error, so the validation error of the chosen model is still optimistic; the test error is computed once, after the choice, so it is not.
>
> Hastie et al. [\[5, Sec. 7.2\]](#ref-hastie2009elements) use “test error” for the generalization error of the fitted model itself. Here the test error is the number computed from the test set, and the generalization error is what it estimates.
>
> Each definition holds for any [loss](#def-observation-loss). Under squared-error loss, they are sample mean squared errors; under absolute-error loss, they are sample mean absolute errors.

> **NOTE:**
>
> **Example 38 (Numerical example)** This example ([Example 38](#exm-train-validation-test-split)) uses R’s built-in `mtcars` dataset ($n=32$ cars) to predict fuel efficiency (`mpg`) from vehicle weight (`wt`). It uses one random split to compare linear, quadratic, cubic, and quartic models (`mpg ~ wt`, `mpg ~ wt + I(wt^2)`, `mpg ~ wt + I(wt^2) + I(wt^3)`, and `mpg ~ wt + I(wt^2) + I(wt^3) + I(wt^4)`) on a validation set, then reports the chosen model’s test sRMSE on untouched test data [\[7, p. 213\]](#ref-james2021islr2e).
>
> > **NOTE:**
> >
> > ``` downlit
> > set.seed(108)
> > n <- nrow(mtcars)
> >
> > n_train <- floor(0.6 * n)
> > n_valid <- floor(0.2 * n)
> >
> > idx_train <- sample.int(n, size = n_train)
> > idx_remaining <- setdiff(seq_len(n), idx_train)
> > idx_valid <- sample(idx_remaining, size = n_valid)
> > idx_test <- setdiff(idx_remaining, idx_valid)
> >
> > split_sizes <- tibble::tibble(
> >   split = c("training", "validation", "test"),
> >   n = c(length(idx_train), length(idx_valid), length(idx_test))
> > )
> >
> > split_sizes
> > ```
> >
> > Table 1: Sizes of the training, validation, and test splits
>
> Show code
>
> ``` downlit
> train_dat <- mtcars[idx_train, ]
> valid_dat <- mtcars[idx_valid, ]
> test_dat <- mtcars[idx_test, ]
>
> model_linear <- lm(mpg ~ wt, data = train_dat)
> model_quadratic <- lm(mpg ~ wt + I(wt^2), data = train_dat)
> model_cubic <- lm(mpg ~ wt + I(wt^2) + I(wt^3), data = train_dat)
> model_quartic <- lm(
>   mpg ~ wt + I(wt^2) + I(wt^3) + I(wt^4),
>   data = train_dat
> )
>
> candidate_models <- list(
>   linear = model_linear,
>   quadratic = model_quadratic,
>   cubic = model_cubic,
>   quartic = model_quartic
> )
>
> validation_results <- tibble::tibble(
>   model = names(candidate_models)
> ) |>
>   dplyr::mutate(
>     training_RMSE = purrr::map_dbl(
>       model,
>       \(model_name) rmse(candidate_models[[model_name]], train_dat)
>     ),
>     validation_RMSE = purrr::map_dbl(
>       model,
>       \(model_name) rmse(candidate_models[[model_name]], valid_dat)
>     )
>   )
>
> model_labels <- c(
>   linear = "linear model",
>   quadratic = "quadratic model",
>   cubic = "cubic model",
>   quartic = "quartic model"
> )
>
> chosen_model_name <-
>   validation_results |>
>   dplyr::arrange(validation_RMSE) |>
>   dplyr::slice(1) |>
>   dplyr::pull(model)
>
> chosen_model_label <- model_labels[[chosen_model_name]]
>
> chosen_model <- candidate_models[[chosen_model_name]]
> chosen_model_validation_rmse <- rmse(chosen_model, valid_dat)
>
> performance_comparison <- tibble::tibble(
>   split = c("validation", "test"),
>   model = chosen_model_name,
>   RMSE = c(
>     chosen_model_validation_rmse,
>     rmse(chosen_model, test_dat)
>   )
> )
>
> chosen_model_name
> #> [1] "linear"
> ```
>
> Show code
>
> ``` downlit
> partition_colors <- c(
>   training = "#1b9e77",
>   validation = "#d95f02",
>   test = "#7570b3"
> )
> partition_shapes <- c(
>   training = 16,
>   validation = 17,
>   test = 15
> )
> wt_range <- range(c(train_dat$wt, valid_dat$wt, test_dat$wt))
> mpg_range <- range(c(train_dat$mpg, valid_dat$mpg, test_dat$mpg))
> wt_grid <- seq(wt_range[1], wt_range[2], length.out = 200)
>
> partition_data <- dplyr::bind_rows(
>   training = train_dat,
>   validation = valid_dat,
>   test = test_dat,
>   .id = "series"
> )
>
> plot_partitions_with_fit <- function(model, fit_label) {
>   series_levels <- c(names(partition_colors), fit_label)
>   partition_data <- partition_data |>
>     dplyr::mutate(
>       series = factor(partition_data$series, levels = series_levels)
>     )
>   grid_data <- tibble::tibble(wt = wt_grid)
>   fitted_curve <- tibble::tibble(
>     wt = wt_grid,
>     mpg = predict(model, newdata = grid_data),
>     series = factor(fit_label, levels = series_levels)
>   )
>   # nolint start: object_usage_linter.
>   ggplot2::ggplot(
>     partition_data,
>     ggplot2::aes(
>       x = wt,
>       y = mpg,
>       color = series,
>       shape = series
>     )
>   ) +
>     ggplot2::geom_point() +
>     ggplot2::geom_line(
>       ggplot2::aes(linetype = series),
>       data = fitted_curve,
>       linewidth = 1
>     ) +
>     ggplot2::scale_color_manual(
>       limits = series_levels,
>       values = c(partition_colors, stats::setNames("blue", fit_label))
>     ) +
>     ggplot2::scale_shape_manual(
>       limits = series_levels,
>       values = c(partition_shapes, stats::setNames(NA, fit_label))
>     ) +
>     ggplot2::scale_linetype_manual(
>       limits = series_levels,
>       values = stats::setNames(c(0, 0, 0, 1), series_levels)
>     ) +
>     ggplot2::coord_cartesian(xlim = wt_range, ylim = mpg_range) +
>     ggplot2::labs(color = NULL, shape = NULL, linetype = NULL) +
>     ggplot2::theme_minimal() +
>     ggplot2::theme(
>       legend.position = "inside",
>       legend.position.inside = c(0.85, 0.8)
>     )
>   # nolint end
> }
>
> rbind(wt = wt_range, mpg = mpg_range)
> #>       [,1]   [,2]
> #> wt   1.513  5.424
> #> mpg 10.400 33.900
> ```
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > plot_partitions_with_fit(model_linear, "linear fit")
> > ```
> >
> > [![Scatterplot of miles per gallon versus vehicle weight. Points are colored and shaped by training, validation, and test partitions, with a legend naming them and the fit. The fitted linear regression line is superimposed.](model-validation_files/figure-html/unnamed-chunk-9-1.png)](model-validation_files/figure-html/unnamed-chunk-9-1.png "Figure 5: Linear model fit superimposed on data partitions")
> >
> > Figure 5: Linear model fit superimposed on data partitions
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > plot_partitions_with_fit(model_quadratic, "quadratic fit")
> > ```
> >
> > [![Scatterplot of miles per gallon versus vehicle weight. Points are colored and shaped by training, validation, and test partitions, with a legend naming them and the fit. The fitted quadratic curve is superimposed.](model-validation_files/figure-html/unnamed-chunk-10-1.png)](model-validation_files/figure-html/unnamed-chunk-10-1.png "Figure 6: Quadratic model fit superimposed on data partitions")
> >
> > Figure 6: Quadratic model fit superimposed on data partitions
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > plot_partitions_with_fit(model_cubic, "cubic fit")
> > ```
> >
> > [![Scatterplot of miles per gallon versus vehicle weight. Points are colored and shaped by training, validation, and test partitions, with a legend naming them and the fit. The fitted cubic curve is superimposed.](model-validation_files/figure-html/unnamed-chunk-11-1.png)](model-validation_files/figure-html/unnamed-chunk-11-1.png "Figure 7: Cubic model fit superimposed on data partitions")
> >
> > Figure 7: Cubic model fit superimposed on data partitions
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > plot_partitions_with_fit(model_quartic, "quartic fit")
> > ```
> >
> > [![Scatterplot of miles per gallon versus vehicle weight. Points are colored and shaped by training, validation, and test partitions, with a legend naming them and the fit. The fitted quartic curve is superimposed.](model-validation_files/figure-html/unnamed-chunk-12-1.png)](model-validation_files/figure-html/unnamed-chunk-12-1.png "Figure 8: Quartic model fit superimposed on data partitions")
> >
> > Figure 8: Quartic model fit superimposed on data partitions
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > validation_results
> > ```
> >
> > Table 2: Training and validation sRMSE for candidate models
>
> The chosen model is the linear model, because it has the lowest validation sRMSE of the four. This split uses different cars from [Exercise 1](#exr-overfitting), and its validation set has only 6 cars, so the model it picks can differ from the one chosen there.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > performance_comparison
> > ```
> >
> > Table 3: Validation and test sRMSE for the chosen model
>
> > **NOTE:**
> >
> > The validation-set lab of James et al. [\[7, p. 213\]](#ref-james2021islr2e).

# 6 $k$-fold cross-validation

> **NOTE:**
>
> **Definition 50 (Folds)** A division of a [training set](#def-training-set) $\mathcal{T}$, indexed by $I$, into $k$ **folds** is a partition of $I$ into $k$ nonempty, disjoint subsets $\mathcal{F}_{1}, \ldots, \mathcal{F}_{k}$:
>
> $$\mathcal{F}_{1} \cup \cdots \cup \mathcal{F}_{k} = I.
> \tag{55}$$

> **NOTE:**
>
> *Remark 25* (Source: Folds). James et al. [\[7, Sec. 5.1.3\]](#ref-james2021islr2e) and Hastie et al. [\[5, Sec. 7.10.1\]](#ref-hastie2009elements), who split the data into $k$ roughly equal-sized parts.

[Observation](exploratory-descriptive.llms.md#def-observation) $i$’s [fold assignment](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-assignment), denoted ${\kappa\mathopen{}\left(i\right)\mathclose{}}$, is the index of the [fold](#def-folds) that holds that observation. Fold $\mathcal{F}_{j}$’s [fold size](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-size), denoted $n_{j}$, is the number of observations in that fold.

> **NOTE:**
>
> **Definition 51 (Fold-out fitted model)** For [fold](#def-folds) $\mathcal{F}_{j}$, the **fold-out fitted model** ${\hat{y}^{(-j)}\mathopen{}\left(\cdot\right)\mathclose{}}$ is the [fitted model](#def-fitted-model) that a [fitting procedure](#def-fitting-procedure) $g$ produces from the observations outside that fold:
>
> $${\hat{y}^{(-j)}\mathopen{}\left(x\right)\mathclose{}} \stackrel{\text{def}}{=}{{\hat{y}_{\mathopen{}\left((x_{i}, y_{i})\right)\mathclose{}_{i\in I\setminus \mathcal{F}_{j}}}}\mathopen{}\left(x\right)\mathclose{}}.
> \tag{56}$$

> **NOTE:**
>
> *Remark 26* (Source: Fold-out fitted model). Hastie et al. [\[5, Sec. 7.10.1\]](#ref-hastie2009elements), who write the fitted function with the $k$th part of the data removed as $\hat f^{-k}$.

> **NOTE:**
>
> **Definition 52 (**$k$-fold cross-validation) In $k$-fold cross-validation:
>
> 1.  The data are randomly divided into $k$ [folds](#def-folds) of equal, or nearly equal, size.
> 2.  For each fold $\mathcal{F}_{j}$, $j= 1, \ldots, k$:
>     - Fit the model to all data *except* fold $\mathcal{F}_{j}$, giving the [fold-out fitted model](#def-fold-out-fitted-model) ${\hat{y}^{(-j)}\mathopen{}\left(\cdot\right)\mathclose{}}$.
>     - Compute predicted values for the observations in fold $\mathcal{F}_{j}$.
> 3.  Compute a summary prediction-error measure across all folds.
>
> Source: Wikipedia contributors [\[14\]](#ref-wikipedia_cross_validation_statistics).

> **NOTE:**
>
> *Remark 27* (Cross-validation instead of a single validation set). If data are limited, $k$-fold cross-validation can replace the single validation set of [Definition 42](#def-data-splits) for more stable tuning. For example, dividing the 32 cars of `mtcars` into $k= 4$ [folds](#def-folds) of 8 cars each gives 4 fits on 24 cars each, and every car is in the validation fold of exactly one of them.

The summary [prediction-error](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) measure in the last step of [Definition 52](#def-kfold) is usually the $k$-fold cross-validation estimate, which is the [sample mean](exploratory-descriptive.llms.md#def-sample-mean), over all observations, of [the loss of each observation under the model fit without its fold](https://morrison-lab.github.io/lds/chapters/resampling.html#thm-cv-estimate-by-pair).

A fold’s [fold mean squared error](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-mse) is the [mean squared error](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-prediction-mse) on that fold of the model fit without it.

[Cross-validation](#def-kfold) targets the [expected generalization error](#def-expected-generalization-error) of a model fit to the $n- n_{j}$ observations outside fold $\mathcal{F}_{j}$, [not the generalization error of the model fit to all](https://morrison-lab.github.io/lds/chapters/resampling.html#rem-cv-estimate) $n$, and [the number of folds changes its bias, its variance and the number of fits it needs](https://morrison-lab.github.io/lds/chapters/resampling.html#rem-choosing-k).

> **NOTE:**
>
> **Example 39 (Cross-validation versus the generalization error)** This example applies $k$-fold cross-validation with $k= 5$ to the simulated training set of [Example 34](#exm-train-test-error-simulated), using only those 30 observations. The function `assign_folds()` assigns each observation to a fold at random, `cv_squared_errors()` fits the model once per fold without that fold and returns each observation’s squared prediction error, and `cv_mse()` takes their [sample mean](exploratory-descriptive.llms.md#def-sample-mean), which is [the per-pair form of the cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#eq-cv-estimate-by-pair).
>
> ``` downlit
> assign_folds <- function(n, k) {
>   sample(rep_len(seq_len(k), n))
> }
>
> cv_squared_errors <- function(formula, data, folds) {
>   y <- stats::model.response(stats::model.frame(formula, data))
>   sq_errors <- numeric(nrow(data))
>   for (j in unique(folds)) {
>     in_fold <- folds == j
>     fit <- lm(formula, data = data[!in_fold, ])
>     pred <- predict(fit, newdata = data[in_fold, ])
>     sq_errors[in_fold] <- (pred - y[in_fold])^2
>   }
>   sq_errors
> }
>
> cv_mse <- function(formula, data, folds) {
>   mean(cv_squared_errors(formula, data, folds))
> }
>
> set.seed(5)
> sim_folds <- assign_folds(nrow(sim_train), k = 5)
> table(fold = sim_folds)
> #> fold
> #> 1 2 3 4 5 
> #> 6 6 6 6 6
> ```
>
> The same fold assignment is used for every degree, so the degrees are compared on the same splits. The table and figure report the square root of each cross-validation estimate, so that it is in the same unit as the training sRMSE and generalization pRMSE of [Example 34](#exm-train-test-error-simulated).
>
> Show code
>
> ``` downlit
> sim_errors_cv <- sim_errors |>
>   dplyr::mutate(
>     cv_5 = purrr::map_dbl(
>       degree,
>       \(d) sqrt(cv_mse(y ~ poly(x, d), sim_train, sim_folds))
>     )
>   )
>
> sim_errors_cv
> ```
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > sim_errors_cv |>
> >   tidyr::pivot_longer(
> >     c(training, generalization, cv_5),
> >     names_to = "error",
> >     values_to = "rmse"
> >   ) |>
> >   dplyr::mutate(
> >     error = factor(
> >       error,
> >       levels = c("training", "cv_5", "generalization"),
> >       labels = c("training", "5-fold CV", "generalization")
> >     )
> >   ) |>
> >   ggplot2::ggplot(ggplot2::aes(degree, rmse, colour = error, shape = error)) +
> >   ggplot2::geom_hline(yintercept = sim_sigma, linetype = "dashed") +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_point(size = 2) +
> >   ggplot2::scale_x_continuous(breaks = sim_degrees) +
> >   ggplot2::scale_y_log10() +
> >   ggplot2::labs(
> >     x = "polynomial degree",
> >     y = "root mean squared error (log scale)",
> >     colour = NULL,
> >     shape = NULL
> >   ) +
> >   ggplot2::theme_bw() +
> >   ggplot2::theme(legend.position = "top")
> > ```
> >
> > [![Root mean squared error against polynomial degree from 1 to 10, with three curves for the training error, the estimated generalization error, and the 5-fold cross-validation estimate. The training error falls as the degree grows. The other two curves fall at the low degrees, then level off; the cross-validation curve rises sharply at the highest degrees.](model-validation_files/figure-html/cv-simulated-plot-1.png)](model-validation_files/figure-html/cv-simulated-plot-1.png "Figure 9: Figure 3 with the 5-fold cross-validation estimate added. Only the training and cross-validation curves could be computed from real data.")
> >
> > Figure 9: [Figure 3](#fig-train-test-error) with the 5-fold cross-validation estimate added. Only the training and cross-validation curves could be computed from real data.
>
> Show code
>
> ``` downlit
> sim_best_cv <- sim_errors_cv$degree[which.min(sim_errors_cv$cv_5)]
> sim_n_fit <- nrow(sim_train) - max(table(sim_folds))
> sim_top <- dplyr::filter(sim_errors_cv, degree == max(sim_degrees))
> sim_cv_ratio_top <- sim_top$cv_5 / sim_top$generalization
> c(
>   best_by_cv = sim_best_cv,
>   best_by_generalization = sim_best_generalization,
>   n_per_fit = sim_n_fit,
>   cv_over_generalization_at_top_degree = sim_cv_ratio_top
> )
> #>                           best_by_cv               best_by_generalization 
> #>                              3.00000                              5.00000 
> #>                            n_per_fit cv_over_generalization_at_top_degree 
> #>                             24.00000                              4.07316
> ```
>
> The cross-validation estimate is smallest at degree 3, and the estimated generalization error at degree 5. Unlike the training error, the cross-validation estimate does not keep falling as the degree grows, so it does not simply reward higher degrees. It is not an [estimate](estimation.llms.md#def-estimate) of $\operatorname{Err}_{\mathcal{T}}$ for the fit to all 30 [observations](exploratory-descriptive.llms.md#def-observation), though, because each of its fits uses only 24 observations. At degree 10, polynomials fitted to 24 points predict their held-out points much worse than the fit to all 30 predicts new data: the cross-validation estimate is 4.1 times the estimated generalization pRMSE.
>
> Part of that gap has a known cause. [Cross-validation](#def-kfold) [targets the expected generalization error](#rem-cv-estimate) of a fit to the observations outside a [fold](#def-folds). So, with $g$ the [least-squares](correlation-regression.llms.md#def-ols) fit of a degree-10 polynomial, the cross-validation estimate here targets ${\operatorname{Err}^{g}\mathopen{}\left(24\right)\mathclose{}}$, not the expected generalization error of a fit to 30 points. A simulation of many training sets of each size shows how much the size alone matters at this degree.
>
> Show code
>
> ``` downlit
> sim_generalization_draws <- function(
>   n_train, degree, n_reps, draw, new_data, score
> ) {
>   purrr::map_dbl(seq_len(n_reps), \(r) {
>     fit <- lm(y ~ poly(x, degree), data = draw(n_train))
>     score(fit, new_data)
>   })
> }
>
> sim_n_reps <- 500
> set.seed(24)
> sim_size_effect <- tibble::tibble(
>   n_train = c(sim_n_fit, nrow(sim_train))
> ) |>
>   dplyr::mutate(
>     draws = purrr::map(
>       n_train,
>       \(n) {
>         sim_generalization_draws(
>           n, max(sim_degrees), sim_n_reps,
>           draw = sim_draw, new_data = sim_new, score = prediction_mse
>         )
>       }
>     ),
>     median = purrr::map_dbl(draws, stats::median),
>     quantile_90 = purrr::map_dbl(draws, \(v) stats::quantile(v, 0.9)),
>     mean = purrr::map_dbl(draws, mean),
>     largest = purrr::map_dbl(draws, max),
>     top_two_share = purrr::map_dbl(
>       draws,
>       \(v) sum(sort(v, decreasing = TRUE)[1:2]) / sum(v)
>     )
>   ) |>
>   dplyr::select(-draws)
>
> sim_size_effect
> ```
>
> Over 500 simulated training sets of each size, degree-10 fits to 24 points have median generalization pMSE 1.14, against 0.27 for fits to 30 points, and 90th percentiles of 207.31 and 40.65. The sample means are no guide to ${\operatorname{Err}^{g}\mathopen{}\left(24\right)\mathclose{}}$ here: the largest single value among the fits to 24 points is 18,000,000, from one fit that is wildly wrong away from the data, and the two largest values supply 97% and 51% of the two means. So fits of this degree to 24 points are much worse than fits to 30 points, and a large cross-validation estimate here is no surprise. How much of this particular gap comes from the training-set size, and how much from the chance of this one data set, a single run cannot say. The estimate also jumps around from one degree to the next, because it rests on only 30 observations rather than on $10{,}000$ new ones.

> **NOTE:**
>
> **Example 40 (Four-fold cross-validation of the `mtcars` polynomials)** This example divides all $n= 32$ cars into $k= 4$ [folds](#def-folds) of 8 cars each, and applies $k$-fold cross-validation to the four [polynomial](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-polynomial) models of [Exercise 1](#exr-overfitting), using the `cv_mse()` function of [Example 39](#exm-kfold-simulated). The fold assignment is random, so the estimate is too; to show how much, we repeat the whole procedure with 5 different random fold assignments.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > mtcars_degrees <- 1:4
> > n_repeats <- 5
> >
> > set.seed(32)
> > mtcars_cv <-
> >   tidyr::expand_grid(repeat_id = seq_len(n_repeats), degree = mtcars_degrees) |>
> >   dplyr::mutate(
> >     rmse = {
> >       folds <- assign_folds(nrow(mtcars), k = 4)
> >       purrr::map_dbl(
> >         degree,
> >         \(d) sqrt(cv_mse(mpg ~ poly(wt, d), mtcars, folds))
> >       )
> >     },
> >     .by = repeat_id
> >   ) |>
> >   tidyr::pivot_wider(
> >     names_from = degree,
> >     values_from = rmse,
> >     names_prefix = "degree_"
> >   )
> >
> > mtcars_cv
> > ```
> >
> > Table 4: Square root of the 4-fold cross-validation estimate, by degree, for each of 5 random fold assignments
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > mtcars_cv_best <-
> >   mtcars_cv |>
> >   tidyr::pivot_longer(
> >     -repeat_id,
> >     names_to = "degree",
> >     names_prefix = "degree_",
> >     values_to = "rmse"
> >   ) |>
> >   dplyr::slice_min(rmse, n = 1, by = repeat_id)
> >
> > mtcars_cv_best
> > ```
> >
> > Table 5: Degree with the smallest 4-fold cross-validated sRMSE in each of 5 random fold assignments
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > mtcars_cv_long <-
> >   mtcars_cv |>
> >   tidyr::pivot_longer(
> >     -repeat_id,
> >     names_to = "degree",
> >     names_prefix = "degree_",
> >     values_to = "rmse"
> >   ) |>
> >   dplyr::mutate(
> >     degree = as.integer(degree),
> >     repeat_id = factor(repeat_id)
> >   )
> > attr(mtcars_cv_long$degree, "label") <- "Polynomial degree"
> > attr(mtcars_cv_long$rmse, "label") <-
> >   "Square root of the cross-validation estimate (mpg)"
> > attr(mtcars_cv_long$repeat_id, "label") <- "Fold assignment"
> >
> > mtcars_cv_long |>
> >   ggplot2::ggplot() +
> >   ggplot2::aes(x = degree, y = rmse, colour = repeat_id) +
> >   ggplot2::geom_line() +
> >   ggplot2::geom_point()
> > ```
> >
> > [![Line plot of the square root of the 4-fold cross-validation estimate, in mpg, against polynomial degree 1 to 4, with one line for each of 5 random fold assignments. The lines differ in level and shape, so the estimate for a degree depends on the fold assignment.](model-validation_files/figure-html/cv-mtcars-repeats-plot-1.png)](model-validation_files/figure-html/cv-mtcars-repeats-plot-1.png "Figure 10: Square root of the 4-fold cross-validation estimate against degree, one line for each of 5 random fold assignments")
> >
> > Figure 10: [Square root](https://morrison-lab.github.io/mds/algebra-basics.html#def-square-root) of the 4-fold [cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) against [degree](https://morrison-lab.github.io/mds/algebra-polynomials.html#def-polynomial-degree), one line for each of 5 random [fold assignments](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-assignment)
>
> Show code
>
> ``` downlit
> mtcars_cv_range <-
>   mtcars_cv |>
>   dplyr::summarise(
>     dplyr::across(dplyr::starts_with("degree_"), \(v) diff(range(v)))
>   )
> mtcars_chosen <- sort(unique(mtcars_cv_best$degree))
> mtcars_choice_text <- if (length(mtcars_chosen) == 1) {
>   paste0(
>     "but every assignment chose degree ", mtcars_chosen,
>     ": the estimates moved, and the winner did not"
>   )
> } else {
>   paste0(
>     "and the chosen degree was ",
>     knitr::combine_words(mtcars_chosen, and = " or "),
>     ", depending on how the cars happened to be split"
>   )
> }
> mtcars_cv_range
> ```
>
> Each row of [Table 4](#tbl-cv-mtcars-repeats) holds, for each degree, the [square root](https://morrison-lab.github.io/mds/algebra-basics.html#def-square-root) of the [cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) $\widehat{\operatorname{Err}}_{\text{CV}(4)}$ for one [fold assignment](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-assignment). [Figure 10](#fig-cv-mtcars-repeats) plots the same [estimates](estimation.llms.md#def-estimate), one line per fold assignment. Across fold assignments, the estimate for one degree varied by as much as 0.32 mpg, but every assignment chose degree 2: the estimates moved, and the winner did not. A single run of $k$-fold cross-validation reports one of these rows, so a small difference between two models’ estimates may not survive a different split.

# 7 Leave-one-out cross-validation

> **NOTE:**
>
> **Exercise 12 (The largest number of folds)** Suppose we take $k= n$ in $k$-fold cross-validation on the $n= 32$ cars in `mtcars`.
>
> 1.  How many cars are in each fold?
> 2.  How many models are fit, and how many cars is each fitted to?
> 3.  If we run the procedure twice, with two different random fold assignments, can the two [cross-validation estimates](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) $\widehat{\operatorname{Err}}_{\text{CV}(32)}$ differ?

> **NOTE:**
>
> *Solution 12*.
>
> 1.  $32 / 32 = 1$ car per fold.
> 2.  One model per fold, so $32$ models, each fitted to the $32 - 1 = 31$ other cars.
> 3.  No. With one car per fold, every assignment of cars to folds produces the same 32 fits, only numbered differently, and [the per-pair form of the cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#eq-cv-estimate-by-pair) does not depend on the numbering. Unlike [Example 40](#exm-kfold-mtcars), the estimate is not random.

> **NOTE:**
>
> **Definition 53 (Leave-one-out cross-validation)** **Leave-one-out cross-validation (LOOCV)** is $k$-fold cross-validation with $k= n$, so that each of the $n$ [folds](#def-folds) holds one observation, and the [fold-out fitted model](#def-fold-out-fitted-model) ${\hat{y}^{(-{\kappa\mathopen{}\left(i\right)\mathclose{}})}\mathopen{}\left(\cdot\right)\mathclose{}}$ of observation $i$’s [fold](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-assignment) is fitted to all observations except observation $i$. Its [cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) is [the per-pair form of the cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#eq-cv-estimate-by-pair) with $k= n$:
>
> $$\widehat{\operatorname{Err}}_{\text{CV}(n)} = \frac{1}{n} \sum_{i\in I} {\mathopen{}\left({\hat{y}^{(-{\kappa\mathopen{}\left(i\right)\mathclose{}})}\mathopen{}\left(x_{i}\right)\mathclose{}} - y_{i}\right)\mathclose{}}^{2}.
> \tag{57}$$
>
> Source: James et al. [\[7, Sec. 5.1.2\]](#ref-james2021islr2e); Wikipedia contributors [\[14\]](#ref-wikipedia_cross_validation_statistics).

> **NOTE:**
>
> **Lemma 1 (Leave-one-out cross-validation does not depend on the fold assignment)** Let $\mathcal{T}= \mathopen{}\left((x_i, y_i)\right)\mathclose{}_{i \in I}$ be a [training set](#def-training-set) of $n = \mathopen{}\left|I\right|\mathclose{}$ observations, indexed by $I$. Then the [cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) $\widehat{\operatorname{Err}}_{\text{CV}(n)}$ of [leave-one-out cross-validation](#def-loocv) ($k = n$) is the same for every [fold assignment](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-assignment) ${\kappa\mathopen{}\left(i\right)\mathclose{}}$.

> **NOTE:**
>
> *Proof*. This is the solution to [Exercise 12](#exr-loocv), part 3, worked in [Solution 12](#sol-loocv). It uses [the per-pair form of the cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#eq-cv-estimate-by-pair) and [Equation 56](#eq-fold-out-fitted-model).
>
> Each step below changes one thing.
>
> 1.  With $k = n$, the $n$ nonempty, disjoint [folds](#def-folds) of [Equation 55](#eq-folds) partition the $n$ indices of $I$, so each fold holds exactly one index. (A partition of $n$ indices into $n$ nonempty, disjoint subsets has one index per subset.)
>
> 2.  For [observation](exploratory-descriptive.llms.md#def-observation) $i$, [the fold assignment](https://morrison-lab.github.io/lds/chapters/resampling.html#eq-fold-assignment) gives $i \in \mathcal{F}_{{\kappa\mathopen{}\left(i\right)\mathclose{}}}$, so $\mathcal{F}_{{\kappa\mathopen{}\left(i\right)\mathclose{}}} = {\mathopen{}\left\{i\right\}\mathclose{}}$. (Fold ${\kappa\mathopen{}\left(i\right)\mathclose{}}$ holds one index, and that index is $i$.)
>
> 3.  Let $g$ be the [fitting procedure](#def-fitting-procedure), which maps a [training set](#def-training-set) to a [fitted model](#def-fitted-model). The [fold-out fitted model](#def-fold-out-fitted-model) of observation $i$ is then ${\hat{y}^{(-{\kappa\mathopen{}\left(i\right)\mathclose{}})}\mathopen{}\left(x\right)\mathclose{}} = {{\hat{y}_{\mathopen{}\left((x_{i'}, y_{i'})\right)\mathclose{}_{i' \in I \setminus {\mathopen{}\left\{i\right\}\mathclose{}}}}}\mathopen{}\left(x\right)\mathclose{}}$. ([Equation 56](#eq-fold-out-fitted-model) with $\mathcal{F}_{{\kappa\mathopen{}\left(i\right)\mathclose{}}} = {\mathopen{}\left\{i\right\}\mathclose{}}$.)
>
> 4.  This model is fitted to every observation except observation $i$, and it does not involve ${\kappa\mathopen{}\left(i\right)\mathclose{}}$ itself. (Step 3 depends on $i$ and $g$ only.)
>
> 5.  Hence each term ${\mathopen{}\left({\hat{y}^{(-{\kappa\mathopen{}\left(i\right)\mathclose{}})}\mathopen{}\left(x_i\right)\mathclose{}} - y_i\right)\mathclose{}}^{2}$ of [the per-pair form of the cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#eq-cv-estimate-by-pair) is the same for every fold assignment. (Each term depends only on the fitted model in step 4, $x_i$ and $y_i$.)
>
> 6.  Therefore the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) over $i \in I$ in [the per-pair form of the cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#eq-cv-estimate-by-pair), and its factor $1/n$, are the same for every fold assignment:
>
>     $$\widehat{\operatorname{Err}}_{\text{CV}(n)} = \frac{1}{n} \sum_{i \in I} {\mathopen{}\left({\hat{y}^{(-{\kappa\mathopen{}\left(i\right)\mathclose{}})}\mathopen{}\left(x_i\right)\mathclose{}} - y_i\right)\mathclose{}}^{2}.$$
>
>     Different assignments give the same $n$ fits, with the folds numbered differently.

> **NOTE:**
>
> **Definition 54 (Term vector)** Consider a model whose mean is a linear combination of $p^{*}$ terms $t_{1}(x), \ldots, t_{p^{*}}(x)$ of the covariate value, such as $1$, $x$ and $x^2$. The **term vector** $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}$ of observation $i$ is the column of its terms:
>
> $$\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i} \stackrel{\text{def}}{=}{\mathopen{}\left(t_{1}(x_{i}), \ldots, t_{p^{*}}(x_{i})\right)\mathclose{}}^{\top}.
> \tag{58}$$

> **NOTE:**
>
> *Remark 28* (The term vector of simple linear regression). In simple linear regression the terms are $1$ and $x$, so the [term vector](#def-term-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}$ is the [covariate vector](correlation-regression.llms.md#def-slr-covariate-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{x}}\vphantom{x}}_i$.

> **NOTE:**
>
> **Definition 55 (Cross-product matrix (sum-of-squares and cross-products matrix))** The **cross-product matrix** $A$ of [term vectors](#def-term-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}$, $i\in I$, of a training set indexed by $I$, is the sum of their outer products:
>
> $$A\stackrel{\text{def}}{=}\sum_{i\in I} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i} {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}}^{\top}.
> \tag{59}$$

> **NOTE:**
>
> *Remark 29* (Source: Cross-product matrix (sum-of-squares and cross-products matrix)). Also called a **sum-of-squares and cross-products matrix** [\[15, Ch. “Matrix Cross-Products”\]](#ref-sanchez2020matrix4sl) (see [the chapter online](https://www.gastonsanchez.com/matrix4sl/cross-products.html#cross-products)).

> **NOTE:**
>
> **Corollary 1 (The cross-product matrix is the transposed design matrix times the design matrix)** Let $\mathbf{D}$ be the [design matrix](correlation-regression.llms.md#def-design-matrix) whose [rows](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) are the transposed [term vectors](#def-term-vector) ${\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}}^{\top}$, one for each of the [observations](exploratory-descriptive.llms.md#def-observation) $i\in I$. The [cross-product matrix](#def-cross-product-matrix) of these term vectors is
>
> $$A= {\mathbf{D}}^{\top} \mathbf{D}.
> \tag{60}$$

> **NOTE:**
>
> *Proof*. [Theorem 5 in Column Space and Null Space (Linear Algebra for Data Science)](https://morrison-lab.github.io/lads/linear-algebra-column-null-space.html#thm-cross-product-sum-outer) turns the product ${\mathbf{D}}^{\top} \mathbf{D}$ into a [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) with one [outer product](https://morrison-lab.github.io/lads/linear-algebra-orthonormal-bases.html#def-outer-product) for each [observation](exploratory-descriptive.llms.md#def-observation). The term for observation $i$ comes from the [row](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-row) ${\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}}^{\top}$, so it is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i} {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}}^{\top}$. The sum of these outer products is $A$, by [Equation 59](#eq-cross-product-matrix).

> **NOTE:**
>
> **Example 41 (The cross-product matrix of three observations)**
>
> In [Example: The design matrix of a simple linear regression](correlation-regression.llms.md#exm-design-matrix) the terms are $1$ and $x$, and the three [covariate](#def-covariate) values are $1$, $2$, and $3$. [Corollary 1](#cor-cross-product-matrix-product) gives the [cross-product matrix](#def-cross-product-matrix) of its three [term vectors](#def-term-vector):
>
> $$\begin{aligned}
> A
> &= \begin{bmatrix} 1 & 1 & 1 \\ 1 & 2 & 3 \end{bmatrix}
> \begin{bmatrix} 1 & 1 \\ 1 & 2 \\ 1 & 3 \end{bmatrix}
> \\
> &= \begin{bmatrix} 3 & 6 \\ 6 & 14 \end{bmatrix}.
> \end{aligned}
> \tag{61}$$
>
> The entry $14 = 1^2 + 2^2 + 3^2$ is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the [squared](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) covariate values. The entry $6 = 1 + 2 + 3$ is the sum of the products of the two terms.

> **NOTE:**
>
> *Remark 30* (The name sum-of-squares and cross-products matrix). The product in [Corollary 1](#cor-cross-product-matrix-product) shows what each entry adds up. Each [diagonal entry](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-diagonal-entry) of the [cross-product matrix](#def-cross-product-matrix) $A$ is the [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) of the [squares](https://morrison-lab.github.io/mds/algebra-basics.html#def-square) of one term over the [training set](#def-training-set). Each entry off the [main diagonal](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-main-diagonal) is the sum of the products of two different terms. Statisticians therefore call $A$ the sum-of-squares and cross-products (SSCP) matrix of the terms.
>
> > **NOTE:**
> >
> > I restated the SSCP reading from Sanchez [\[15, Matrix Cross-Products\]](#ref-sanchez2020matrix4sl). The chapter is [online](https://www.gastonsanchez.com/matrix4sl/cross-products.html#cross-products). The book carries a non-commercial, share-alike license, so I paraphrased it and copied none of its text.

> **NOTE:**
>
> **Definition 56 (Sample covariance matrix)** Let $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}$, $i\in I$, be the [term vectors](#def-term-vector) of a [training set](#def-training-set) with at least two [observations](exploratory-descriptive.llms.md#def-observation), and let ${\bar{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}}}$ be their [mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean). The **sample covariance matrix** $\hat{\Sigma}$ of the terms is the following [matrix](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix) [\[16\]](#ref-wikipedia_sample_mean_and_covariance):
>
> $$\hat{\Sigma}\stackrel{\text{def}}{=}\frac{1}{\mathopen{}\left|I\right|\mathclose{} - 1}
> \sum_{i\in I}
> \mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i} - {\bar{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}}}\right)\mathclose{}
> {\mathopen{}\left(\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i} - {\bar{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}}}\right)\mathclose{}}^{\top}.
> \tag{62}$$

> **NOTE:**
>
> **Example 42 (The sample covariance matrix of weight and horsepower)** The [data set](#def-data-set) `mtcars` in R holds two terms for each of 32 cars: `wt`, in 1,000 pounds, and `hp`, the horsepower. Subtract its [mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) from each term. The code computes the [sample covariance matrix](#def-sample-covariance-matrix) of the two terms: [`crossprod()`](https://rdrr.io/r/base/crossprod.html) adds up the [outer products](https://morrison-lab.github.io/lads/linear-algebra-orthonormal-bases.html#def-outer-product) in [Equation 62](#eq-sample-covariance-matrix), and the next line divides by one less than the number of cars. The result matches R’s [`cov()`](https://rdrr.io/r/stats/cor.html).
>
> Show code
>
> ``` downlit
> car_columns <- mtcars[c("wt", "hp")]
> cars <- as.matrix(car_columns)
> centered_cars <- scale(
>   cars,
>   center = TRUE,
>   scale = FALSE
> )
> outer_products <- crossprod(centered_cars)
> cars_cov <- outer_products / (nrow(centered_cars) - 1)
> builtin_cov <- cov(cars)
> same_matrix <- all.equal(cars_cov, builtin_cov)
> stopifnot(same_matrix)
> weight_power_cov <- cov(
>   mtcars$wt,
>   mtcars$hp
> )
> cars_cov
> #>           wt        hp
> #> wt  0.957379   44.1927
> #> hp 44.192661 4700.8669
> ```
>
> The entry 44.2 is positive. [Figure 11](#fig-sample-covariance-matrix) shows the reason: most cars are above the mean in both terms or below it in both, and those cars have a positive product.
>
> Show code
>
> ``` downlit
> weight_label <- "Weight minus its mean (1,000 pounds)"
> horsepower_label <- "Horsepower minus its mean"
> cars_product <- apply(centered_cars, 1, prod)
> same_side <- mean(cars_product > 0)
> stopifnot(same_side > 0.7)
>
> tibble::as_tibble(centered_cars) |>
>   ggplot2::ggplot() +
>   ggplot2::aes(
>     x = wt,
>     y = hp
>   ) +
>   ggplot2::geom_hline(
>     yintercept = 0,
>     linetype = "dashed"
>   ) +
>   ggplot2::geom_vline(
>     xintercept = 0,
>     linetype = "dashed"
>   ) +
>   ggplot2::geom_point() +
>   ggplot2::labs(
>     x = weight_label,
>     y = horsepower_label
>   )
> ```
>
> > **NOTE:**
> >
> > [![Scatter plot of centered horsepower against centered weight, with dashed lines at zero that cut it into four parts. Most of the 32 points are in the lower left and upper right parts. The points rise from left to right.](model-validation_files/figure-html/fig-sample-covariance-matrix-1.png)](model-validation_files/figure-html/fig-sample-covariance-matrix-1.png "Figure 11: Weight and horsepower of 32 cars, each minus its mean. The dashed lines are at zero.")
> >
> > Figure 11: Weight and horsepower of 32 cars, each minus its mean. The dashed lines are at zero.

> **NOTE:**
>
> **Proposition 1 (For terms with mean zero, the sample covariance matrix is the cross-product matrix divided by the number of observations minus one)** Suppose that every term has [mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) zero over a [training set](#def-training-set) indexed by $I$, which has at least two [observations](exploratory-descriptive.llms.md#def-observation). Then the [sample covariance matrix](#def-sample-covariance-matrix) $\hat{\Sigma}$ of the terms is a multiple of their [cross-product matrix](#def-cross-product-matrix) $A$:
>
> $$\hat{\Sigma}= \frac{1}{\mathopen{}\left|I\right|\mathclose{} - 1}\,A.
> \tag{63}$$
>
> Source: Sanchez [\[15, Matrix Cross-Products\]](#ref-sanchez2020matrix4sl).

> **NOTE:**
>
> *Proof*. Every term has [mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) zero, so ${\bar{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}}}$ is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{0}}\vphantom{0}}$. Then $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i} - {\bar{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}}}$ in [Equation 62](#eq-sample-covariance-matrix) is $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}$ for every [observation](exploratory-descriptive.llms.md#def-observation). The [sum](https://morrison-lab.github.io/mds/algebra-sums.html#def-summation) there is the one in [Equation 59](#eq-cross-product-matrix), which is $A$.

> **NOTE:**
>
> **Example 43 (The sample covariance matrix of two terms with mean zero)**
>
> Suppose that three [observations](exploratory-descriptive.llms.md#def-observation) have the [term vectors](#def-term-vector) $(-1, -1)$, $(0, -1)$, and $(1, 2)$. Each of the two terms has [mean](https://morrison-lab.github.io/lads/linear-algebra-vectors.html#def-mean) zero. Their [cross-product matrix](#def-cross-product-matrix) is
>
> $$A= \begin{bmatrix} 2 & 3 \\ 3 & 6 \end{bmatrix}.
> \tag{64}$$
>
> [Proposition 1](#prp-cross-product-covariance) divides it by $3 - 1 = 2$ to give the [sample covariance matrix](#def-sample-covariance-matrix):
>
> $$\hat{\Sigma}= \begin{bmatrix} 1 & 1.5 \\ 1.5 & 3 \end{bmatrix}.
> \tag{65}$$

> **NOTE:**
>
> **Definition 57 (Leverage)** Consider a linear model fitted by [ordinary least squares](correlation-regression.llms.md#def-ols), with [term vectors](#def-term-vector) $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}$, $i\in I$, and an invertible [cross-product matrix](#def-cross-product-matrix) $A$. The **leverage** of observation $i$ is [\[17\]](#ref-wikipedia_leverage_statistics)
>
> $$h_{i} \stackrel{\text{def}}{=}{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}}^{\top} A^{-1} \mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}.
> \tag{66}$$
>
> Source: Wikipedia contributors [\[17\]](#ref-wikipedia_leverage_statistics).

> **NOTE:**
>
> *Remark 31* (Source: Leverage). James et al. [\[7, Sec. 3.3.3\]](#ref-james2021islr2e), written here with term vectors and the matrix $A$, as in [the vector form of the OLS estimates](correlation-regression.llms.md#thm-ols-slr-vector).

> **NOTE:**
>
> **Theorem 8 (Leave-one-out cross-validation for least squares)** For a linear model fitted by [ordinary least squares](correlation-regression.llms.md#def-ols) with every [leverage](#def-leverage) $h_{i} < 1$, the [leave-one-out estimate](#def-loocv) can be computed from the single fit to all $n$ observations, from its [fitted values](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-fitted-value) $\hat{y}_{i}$, their [prediction errors](https://morrison-lab.github.io/pds/loss-risk.html#def-prediction-error) ${{\mathbb{e}_{i}\mathopen{}\left(\hat{y}\right)\mathclose{}}} = \hat{y}_{i} - y_{i}$, and the leverages:
>
> $$\widehat{\operatorname{Err}}_{\text{CV}(n)} = \frac{1}{n} \sum_{i\in I} {\mathopen{}\left(\frac{{{\mathbb{e}_{i}\mathopen{}\left(\hat{y}\right)\mathclose{}}}}{1 - h_{i}}\right)\mathclose{}}^{2}.
> \tag{67}$$

> **NOTE:**
>
> *Proof*. Not derived here; see the sources named under the theorem. The derivation needs a formula for how the inverse of the [cross-product matrix](#def-cross-product-matrix) $A$ changes when one observation’s outer product $\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i} {\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{t}}\vphantom{t}}_{i}}^{\top}$ is removed from it (the Sherman–Morrison formula), which this page does not develop.

> **NOTE:**
>
> *Remark 32* (Source: Leave-one-out cross-validation for least squares). James et al. [\[7, Sec. 5.1.2\]](#ref-james2021islr2e) states this formula for least squares linear or polynomial regression, and Hastie et al. [\[5, Sec. 7.10.1\]](#ref-hastie2009elements) for many linear fitting methods.

> **NOTE:**
>
> **Example 44 (Leave-one-out cross-validation of the `mtcars` polynomials)** This example computes $\widehat{\operatorname{Err}}_{\text{CV}(32)}$ for the four `mtcars` polynomials of [Exercise 1](#exr-overfitting) in two ways: by fitting each model 32 times, as in [Equation 57](#eq-loocv), and by the single-fit formula of [Theorem 8](#thm-loocv-shortcut), with the leverages from [`hatvalues()`](https://rdrr.io/r/stats/influence.measures.html).
>
> ``` downlit
> loocv_by_formula <- function(formula, data) {
>   fit <- lm(formula, data = data)
>   pred_error <- fitted(fit) - stats::model.response(model.frame(fit))
>   mean((pred_error / (1 - hatvalues(fit)))^2)
> }
>
> mtcars_loocv <- tibble::tibble(degree = mtcars_degrees) |>
>   dplyr::mutate(
>     refitting = purrr::map_dbl(
>       degree,
>       \(d) cv_mse(mpg ~ poly(wt, d), mtcars, folds = seq_len(nrow(mtcars)))
>     ),
>     formula = purrr::map_dbl(
>       degree,
>       \(d) loocv_by_formula(mpg ~ poly(wt, d), mtcars)
>     ),
>     loocv_rmse = sqrt(formula)
>   )
>
> mtcars_loocv
> ```
>
> Show code
>
> ``` downlit
> loocv_max_diff <- max(abs(mtcars_loocv$refitting - mtcars_loocv$formula))
> mtcars_best_loocv <-
>   mtcars_loocv$degree[which.min(mtcars_loocv$formula)]
> c(max_difference = loocv_max_diff, best_degree = mtcars_best_loocv)
> #> max_difference    best_degree 
> #>    8.88178e-15    2.00000e+00
> ```
>
> The two columns differ by at most 8.9e-15, which is rounding error. The single-fit formula needs one fit per model instead of 32. LOOCV picks degree 2, and because LOOCV is not random ([Lemma 1](#lem-loocv-not-random)), rerunning it always gives the same choice.

> **NOTE:**
>
> *Remark 33* (When to use leave-one-out cross-validation). [LOOCV](#def-loocv) uses the largest possible number of [folds](#def-folds), $k= n$, so it sits at one end of [the choice of the number of folds](https://morrison-lab.github.io/lds/chapters/resampling.html#rem-choosing-k). [Cross-validation](#def-kfold) [targets the expected generalization error](#rem-cv-estimate) of a fit to the [observations](exploratory-descriptive.llms.md#def-observation) outside a fold, so $\widehat{\operatorname{Err}}_{\text{CV}(n)}$ [estimates](estimation.llms.md#def-estimate) ${\operatorname{Err}^{g}\mathopen{}\left(n- 1\right)\mathclose{}}$ for the [fitting procedure](#def-fitting-procedure) $g$: each [fitted model](#def-fitted-model) is fitted to $n- 1$ observations, so the bias of $\widehat{\operatorname{Err}}_{\text{CV}(n)}$ as an estimate of ${\operatorname{Err}^{g}\mathopen{}\left(n\right)\mathclose{}}$ is the smallest of any $k$. But the $n$ training sets are nearly identical, so the variance of $\widehat{\operatorname{Err}}_{\text{CV}(n)}$ can be larger than that of 5- or 10-fold cross-validation [\[7, Sec. 5.1.4\]](#ref-james2021islr2e). For least squares fits, [Theorem 8](#thm-loocv-shortcut) computes LOOCV from a single fit; for most other fitting methods, LOOCV requires $n$ fits.

# 8 Choosing a model by cross-validation

> **NOTE:**
>
> **Definition 58 (Cross-validation estimate of a named procedure)** Let a [training set](#def-training-set) $\mathcal{T}$, indexed by $I$, be divided into [folds](#def-folds) $\mathcal{F}_{1}, \ldots, \mathcal{F}_{k}$. The **cross-validation estimate of procedure** $g$ on $\mathcal{T}$, ${\widehat{\operatorname{Err}}^{g}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}}$, is the [cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) computed with [fold-out fitted models](#def-fold-out-fitted-model) that $g$ produces from $\mathcal{T}$:
>
> $${\widehat{\operatorname{Err}}^{g}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}} \stackrel{\text{def}}{=}\frac{1}{n} \sum_{i\in I}
> {\mathopen{}\left({\hat{y}^{(-{\kappa\mathopen{}\left(i\right)\mathclose{}})}\mathopen{}\left(x_{i}\right)\mathclose{}} - y_{i}\right)\mathclose{}}^{2}.
> \tag{68}$$

> **NOTE:**
>
> **Definition 59 (Cross-validation choice procedure)** Given candidate [fitting procedures](#def-fitting-procedure) $g_{1}, \ldots, g_{L}$, the **cross-validation choice procedure** $g^{\text{CV}}$ is the fitting procedure that, applied to a [training set](#def-training-set) $\mathcal{T}$, divides $\mathcal{T}$ into $k$ [folds](#def-folds), computes each candidate’s [cross-validation estimate](#def-cv-estimate-indexed) on $\mathcal{T}$ with those folds, and applies to $\mathcal{T}$ the candidate with the smallest estimate, taking the smallest $\mathcal{M}$ if several tie:
>
> $${g^{\text{CV}}\mathopen{}\left(\mathcal{T}\right)\mathclose{}} \stackrel{\text{def}}{=}
> {\hat{y}_{\min \arg \min_{\mathcal{M}} {\widehat{\operatorname{Err}}^{g_{\mathcal{M}}}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}}}}.
> \tag{69}$$

> **NOTE:**
>
> **Example 45 (Inputs of the cross-validation choice procedure)** The [cross-validation choice procedure](#def-cv-choice) $g$ over polynomials of several degrees is specified by these inputs:
>
> - [model family](#def-model-family) $\mathcal{M}$: the polynomials of every candidate degree;
> - [objective function](#def-objective-function) $\mathcal{J}$: the residual sum of squares within each candidate, and the [cross-validation estimate](#def-cv-estimate-indexed) between candidates;
> - [optimization algorithm](https://morrison-lab.github.io/vcods/optimization-constrained.html#def-optimization-algorithm) $\mathcal{A}$: the [normal equations](correlation-regression.llms.md#def-normal-equations) for each candidate, then keeping the candidate with the smallest cross-validation estimate of its [expected generalization error](#def-expected-generalization-error) ${\operatorname{Err}^{g_{d}}\mathopen{}\left(n\right)\mathclose{}}$;
> - [random seed](#def-random-seed) $\mathfrak{s}$: fixes the random [fold assignment](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-assignment);
> - [tuning parameter](#def-tuning-parameter) $\lambda$: none, since cross-validation chooses the degree;
> - [preprocessing](#def-preprocessing) $D$: none.

> **NOTE:**
>
> **Definition 60 (Nested cross-validation)** **Nested cross-validation** is $k$-fold cross-validation of the [cross-validation choice procedure](#def-cv-choice) $g^{\text{CV}}$: its estimate on a training set $\mathcal{T}$ is
>
> $${\widehat{\operatorname{Err}}^{g^{\text{CV}}}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}}.
> \tag{70}$$

> **NOTE:**
>
> *Remark 34* (Source: Nested cross-validation). Hastie et al. [\[5, Sec. 7.10.2\]](#ref-hastie2009elements) for cross-validating every step of a procedure, choices included.

> **NOTE:**
>
> *Remark 35* (What is nested). Each [fold-out fitted model](#def-fold-out-fitted-model) of $g^{\text{CV}}$ is computed from the observations outside one outer [fold](#def-folds) $\mathcal{F}_{j}$, so the whole choice, including the cross-validation that $g^{\text{CV}}$ runs inside those observations, never sees $\mathcal{F}_{j}$. That inner cross-validation is the nested one.

> **NOTE:**
>
> *Remark 36* (Cross-validation replaces the validation set, not the test set). Used to choose between models, cross-validation takes the place of the *validation* set of [Definition 42](#def-data-splits), the one consulted again and again, and not of the test set, which stays unused until the end. The cross-validation estimate of the winning model is optimistic: that model won partly because the particular sample and split happened to favor it, so its estimate is the smallest of several noisy estimates. An honest estimate of the chosen model’s error needs data that took no part in the choice [\[5, Sec. 7.2\]](#ref-hastie2009elements), such as a [test set](#def-test-set), or the outer folds of [nested cross-validation](#def-nested-cv).
>
> > **NOTE:**
> >
> > Based on a Spring 2025 lecture on generalization by Logan Sizemore.

> **NOTE:**
>
> **Definition 61 (Fold-based standard error)** The **fold-based standard error** $\operatorname{SE}_{\text{CV}(k)}$ of a $k$-fold [cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) is the [sample standard deviation](exploratory-descriptive.llms.md#def-sample-sd) of the $k$ [fold sMSEs](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-mse), divided by $\sqrt{k}$:
>
> $$\operatorname{SE}_{\text{CV}(k)} \stackrel{\text{def}}{=}\frac{{\mathop{\widehat{\operatorname{SD}}}\nolimits\mathopen{}\left(\operatorname{MSE}_{1}, \ldots, \operatorname{MSE}_{k}\right)\mathclose{}}}{\sqrt{k}}.
> \tag{71}$$

> **NOTE:**
>
> *Remark 37* (Source: Fold-based standard error). Hastie et al. [\[5, Sec. 7.10.1\]](#ref-hastie2009elements), who call the result a standard error.

> **NOTE:**
>
> *Remark 38* (The fold-based standard error is only a rough guide). Hastie et al. [\[5, Sec. 7.10.1\]](#ref-hastie2009elements) draw standard-error bars computed from the per-fold errors as in [Equation 71](#eq-cv-se). That formula treats the $k$ fold errors as if they were independent, which they are not: every pair of folds shares $k- 2$ folds of training data. So $\operatorname{SE}_{\text{CV}(k)}$ is a rough indication of how much $\widehat{\operatorname{Err}}_{\text{CV}(k)}$ might change with a different sample, not a [standard error](estimation.llms.md#def-SE) of $\widehat{\operatorname{Err}}_{\text{CV}(k)}$.

> **NOTE:**
>
> **Definition 62 (Fold mean squared error of a named procedure)** The **fold mean squared error of procedure** $g$ for [fold](#def-folds) $\mathcal{F}_{j}$ of a training set $\mathcal{T}$, indexed by $I$, is the [fold mean squared error](https://morrison-lab.github.io/lds/chapters/resampling.html#def-fold-mse) computed with the [fold-out fitted model](#def-fold-out-fitted-model) that $g$ produces:
>
> $${\operatorname{MSE}^{g}_{j}\mathopen{}\left(\mathcal{T}\right)\mathclose{}} \stackrel{\text{def}}{=}\frac{1}{n_{j}} \sum_{i\in \mathcal{F}_{j}}
> {\mathopen{}\left({\hat{y}^{(-j)}\mathopen{}\left(x_{i}\right)\mathclose{}} - y_{i}\right)\mathclose{}}^{2}.
> \tag{72}$$

> **NOTE:**
>
> **Definition 63 (Fold-based standard error of a named procedure)** The **fold-based standard error of procedure** $g$ on a training set $\mathcal{T}$, ${\operatorname{SE}^{g}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}}$, is the [fold-based standard error](#def-cv-se) computed from the [fold sMSEs of](#def-fold-mse-indexed) $g$:
>
> $${\operatorname{SE}^{g}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}} \stackrel{\text{def}}{=}\frac{{\mathop{\widehat{\operatorname{SD}}}\nolimits\mathopen{}\left({\operatorname{MSE}^{g}_{1}\mathopen{}\left(\mathcal{T}\right)\mathclose{}}, \ldots, {\operatorname{MSE}^{g}_{k}\mathopen{}\left(\mathcal{T}\right)\mathclose{}}\right)\mathclose{}}}{\sqrt{k}}.
> \tag{73}$$

> **NOTE:**
>
> **Definition 64 (One-standard-error rule)** Let $g_{1}, \ldots, g_{L}$ be candidate [fitting procedures](#def-fitting-procedure) (candidate models), each [at least as flexible](#def-flexibility) as the one before, cross-validated on a training set $\mathcal{T}$ with the same folds, and let $g_{\mathcal{M}^*}$ be the one with the smallest [cross-validation estimate](#def-cv-estimate-indexed). The **one-standard-error rule** chooses the smallest $\mathcal{M}$ whose estimate is within one [fold-based standard error](#def-cv-se-indexed) of the smallest:
>
> $${\widehat{\operatorname{Err}}^{g_{\mathcal{M}}}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}} \le {\widehat{\operatorname{Err}}^{g_{\mathcal{M}^*}}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}} + {\operatorname{SE}^{g_{\mathcal{M}^*}}_{\text{CV}(k)}\mathopen{}\left(\mathcal{T}\right)\mathclose{}}.
> \tag{74}$$
>
> Source: [\[5, Sec. 7.10.1\]](#ref-hastie2009elements), [\[7, Sec. 6.1.3\]](#ref-james2021islr2e).

> **NOTE:**
>
> **Example 46 (The one-standard-error rule for the simulated polynomials)** This example applies 10-fold cross-validation to the simulated training set of [Example 34](#exm-train-test-error-simulated), records the sMSE in each fold, and applies [Definition 64](#def-one-se-rule) to the ten degrees.
>
> Show code
>
> ``` downlit
> set.seed(10)
> sim_folds_ten <- assign_folds(nrow(sim_train), k = 10)
>
> sim_cv_ten <- tibble::tibble(degree = sim_degrees) |>
>   dplyr::mutate(
>     fold_mse = purrr::map(
>       degree,
>       \(d) {
>         sq_errors <- cv_squared_errors(y ~ poly(x, d), sim_train, sim_folds_ten)
>         as.numeric(tapply(sq_errors, sim_folds_ten, mean))
>       }
>     ),
>     cv = purrr::map_dbl(fold_mse, mean),
>     se = purrr::map_dbl(fold_mse, \(v) sd(v) / sqrt(length(v)))
>   ) |>
>   dplyr::select(-fold_mse)
>
> sim_min <- dplyr::slice_min(sim_cv_ten, cv, n = 1)
> sim_one_se <-
>   sim_cv_ten |>
>   dplyr::filter(cv <= sim_min$cv + sim_min$se) |>
>   dplyr::slice_min(degree, n = 1)
>
> sim_cv_ten
> ```
>
> With 30 observations and 10 folds, each fold holds 3 observations, so all ten folds have equal size and `cv` is the [cross-validation estimate](https://morrison-lab.github.io/lds/chapters/resampling.html#def-cv-estimate) $\widehat{\operatorname{Err}}_{\text{CV}(10)}$.
>
> > **NOTE:**
> >
> > Show code
> >
> > ``` downlit
> > sim_cv_ten |>
> >   ggplot2::ggplot(ggplot2::aes(degree, cv)) +
> >   ggplot2::geom_hline(
> >     yintercept = sim_min$cv + sim_min$se,
> >     linetype = "dashed"
> >   ) +
> >   ggplot2::geom_errorbar(
> >     ggplot2::aes(ymin = cv - se, ymax = cv + se),
> >     width = 0.2
> >   ) +
> >   ggplot2::geom_point(size = 2) +
> >   ggplot2::scale_x_continuous(breaks = sim_degrees) +
> >   ggplot2::scale_y_log10() +
> >   ggplot2::labs(
> >     x = "polynomial degree",
> >     y = "10-fold CV estimate (log scale)"
> >   ) +
> >   ggplot2::theme_bw()
> > ```
> >
> > [![Ten-fold cross-validation estimate against polynomial degree from 1 to 10, with error bars of one fold-based standard error. A dashed horizontal line sits one fold-based standard error above the smallest estimate.](model-validation_files/figure-html/one-se-rule-plot-1.png)](model-validation_files/figure-html/one-se-rule-plot-1.png "Figure 12: 10-fold cross-validation estimates, with bars of one fold-based standard error (Equation 71). The dashed line is one fold-based standard error above the smallest estimate.")
> >
> > Figure 12: 10-fold cross-validation estimates, with bars of one [fold-based standard error](#def-cv-se) ([Equation 71](#eq-cv-se)). The dashed line is one fold-based standard error above the smallest estimate.
>
> The smallest estimate is at degree 8. The lowest degree within one fold-based standard error of it is degree 3, which is the one-standard-error rule’s choice. The rule prefers the simpler model when the data cannot clearly tell it apart from the degree with the smallest estimate. Because the data are simulated, we can check both choices against the estimated generalization pRMSE of [Example 34](#exm-train-test-error-simulated) for each: 0.335 for degree 8 and 0.315 for degree 3.

# 9 Criteria that adjust the training error

> **NOTE:**
>
> **Definition 65 (Adjusted coefficient of determination)** Let a regression model with $p$ predictors and a constant term be fitted to $n$ observations, with $n> p+ 1$. The **adjusted coefficient of determination** of the [fitted model](#def-fitted-model) is
>
> $$R^2_{\text{adj}} \stackrel{\text{def}}{=}1 - \frac{\text{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / (n- p- 1)}{\text{TSS} / (n- 1)},$$
>
> one minus the [residual sum of squares](correlation-regression.llms.md#def-rss) per degree of freedom, divided by the [total sum of squares](r-squared-nested-models.llms.md#def-tss) per degree of freedom. A larger value is better.
>
> Source: James et al. [\[7, Sec. 6.1.3\]](#ref-james2021islr2e).

> **NOTE:**
>
> **Example 47 (Adjusted coefficient of determination of nested `mtcars` models)** The `mtcars` [data set](#def-data-set) has the fuel economy `mpg` of 32 cars from the 1974 *Motor Trend* magazine. This example fits four [nested](r-squared-nested-models.llms.md#def-nested-regression-models) linear models of `mpg`, each adding one predictor to the one before, and computes [Definition 65](#def-adjusted-r-squared) from its formula.
>
> Show code
>
> ``` downlit
> mtcars_formulas <- list(
>   mpg ~ wt,
>   mpg ~ wt + hp,
>   mpg ~ wt + hp + qsec,
>   mpg ~ wt + hp + qsec + drat
> )
> mtcars_fits <- lapply(mtcars_formulas, lm, data = mtcars)
> mtcars_full_sigma2 <- summary(mtcars_fits[[4]])$sigma^2
>
> mtcars_tss <- sum((mtcars$mpg - mean(mtcars$mpg))^2)
> mtcars_criteria <- tibble::tibble(
>   predictors = 1:4,
>   r_squared = vapply(mtcars_fits, \(f) summary(f)$r.squared, numeric(1)),
>   adj_r_squared = vapply(
>     mtcars_fits,
>     \(f) {
>       df <- nrow(mtcars) - length(coef(f))
>       1 - (sum(resid(f)^2) / df) / (mtcars_tss / (nrow(mtcars) - 1))
>     },
>     numeric(1)
>   )
> )
> mtcars_criteria
> ```
>
> The [coefficient of determination](r-squared-nested-models.llms.md#def-r-squared) $R^2$ never falls as a predictor is added, and here it rises from 0.753 to 0.845. The [adjusted coefficient of determination](#def-adjusted-r-squared) rises more slowly, from 0.745 to 0.822, because each added predictor costs a degree of freedom. It is largest for the model with 4 predictors. Its formula matches the `adj.r.squared` that [`summary()`](https://rdrr.io/r/base/summary.html) reports: TRUE.

> **NOTE:**
>
> **Definition 66 (Mallows’** $C_p$) Let a least squares regression model with $p$ predictors be fitted to $n$ observations, and let $\hat{\sigma^2}$ be an [estimate](estimation.llms.md#def-estimate) of the [noise](#def-noise) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) $\sigma^2$, usually the [residual variance](https://morrison-lab.github.io/lds/chapters/noise.html#def-residual-variance) of the model with all the predictors under consideration. **Mallows’** $C_p$ of the [fitted model](#def-fitted-model) is
>
> $$C_p \stackrel{\text{def}}{=}\frac{1}{n} \mathopen{}\left(\text{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) + 2 p\hat{\sigma^2}\right)\mathclose{},$$
>
> the average of the [residual sum of squares](correlation-regression.llms.md#def-rss) plus a penalty of $2 \hat{\sigma^2}$ for each predictor. A smaller value is better.
>
> Source: Mallows [\[18\]](#ref-mallows1973some). This scaling is that of James et al. [\[7, Sec. 6.1.3\]](#ref-james2021islr2e).

> **NOTE:**
>
> **Example 48 (Mallows’** $C_p$ of nested `mtcars` models) This example computes [Definition 66](#def-mallows-cp) for the four models of [Example 47](#exm-adjusted-r-squared). The [estimate](estimation.llms.md#def-estimate) $\hat{\sigma^2}$ of the [noise](#def-noise) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance) is the [residual variance](https://morrison-lab.github.io/lds/chapters/noise.html#def-residual-variance) of the model with all four [predictors](#def-covariate), 6.45.
>
> Show code
>
> ``` downlit
> mtcars_cp <- vapply(
>   seq_along(mtcars_fits),
>   \(k) {
>     rss <- sum(resid(mtcars_fits[[k]])^2)
>     (rss + 2 * k * mtcars_full_sigma2) / nrow(mtcars)
>   },
>   numeric(1)
> )
> tibble::tibble(predictors = 1:4, cp = mtcars_cp)
> ```
>
> The model with 2 predictors has the smallest $C_p$.

> **NOTE:**
>
> **Definition 67 (Akaike information criterion (AIC))** Let a model with $p^{*}$ [estimated](estimation.llms.md#def-estimate) parameters be fitted by [maximum likelihood](intro-MLEs.llms.md#def-mle) to $n$ observations, and let ${\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\right)\mathclose{}}$ be the [log-likelihood](intro-MLEs.llms.md#def-loglik) at the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$. The **Akaike information criterion** of the model is
>
> $$\text{AIC} \stackrel{\text{def}}{=}-2 {\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\right)\mathclose{}} + 2 p^{*}.$$
>
> It is minus twice the maximized log-likelihood, plus two for each estimated parameter. For a Gaussian model, $p^{*}$ includes the [noise](#def-noise) [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance). A smaller AIC is better.
>
> Source: Akaike [\[19\]](#ref-akaike1974new).

> **NOTE:**
>
> **Example 49 (AIC of nested `mtcars` models)** This example computes [Definition 67](#def-aic) for the four models of [Example 47](#exm-adjusted-r-squared), each fitted by [maximum likelihood](intro-MLEs.llms.md#def-mle) with Gaussian [noise](#def-noise). The number of [estimated](estimation.llms.md#def-estimate) parameters is the number of coefficients plus one for the noise [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance).
>
> Show code
>
> ``` downlit
> mtcars_aic <- vapply(
>   mtcars_fits,
>   \(f) -2 * as.numeric(logLik(f)) + 2 * (length(coef(f)) + 1),
>   numeric(1)
> )
> tibble::tibble(
>   predictors = 1:4,
>   aic = mtcars_aic,
>   r_aic = vapply(mtcars_fits, AIC, numeric(1))
> )
> ```
>
> The `aic` column matches the `r_aic` column that [`AIC()`](https://rdrr.io/r/stats/AIC.html) returns: TRUE. The model with 2 predictors has the smallest AIC.

> **NOTE:**
>
> **Definition 68 (Bayesian information criterion (BIC))** Let a model with $p^{*}$ [estimated](estimation.llms.md#def-estimate) parameters be fitted by [maximum likelihood](intro-MLEs.llms.md#def-mle) to $n$ observations, and let ${\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\right)\mathclose{}}$ be the [log-likelihood](intro-MLEs.llms.md#def-loglik) at the [maximum likelihood estimate](intro-MLEs.llms.md#def-mle) $\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}$. The **Bayesian information criterion** of the model is
>
> $$\text{BIC} \stackrel{\text{def}}{=}-2 {\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\right)\mathclose{}} + p^{*}{\operatorname{log}\mathopen{}\left\{n\right\}\mathclose{}}.$$
>
> It is minus twice the maximized log-likelihood, plus ${\operatorname{log}\mathopen{}\left\{n\right\}\mathclose{}}$ for each estimated parameter. A smaller BIC is better.
>
> Source: Schwarz [\[20\]](#ref-schwarz1978estimating).

> **NOTE:**
>
> **Example 50 (BIC of nested `mtcars` models)** This example computes [Definition 68](#def-bic) for the four models of [Example 47](#exm-adjusted-r-squared), with $p^{*}$ counted as in [Example 49](#exm-aic).
>
> Show code
>
> ``` downlit
> mtcars_bic <- vapply(
>   mtcars_fits,
>   \(f) {
>     -2 * as.numeric(logLik(f)) +
>       (length(coef(f)) + 1) * log(nrow(mtcars))
>   },
>   numeric(1)
> )
> tibble::tibble(
>   predictors = 1:4,
>   bic = mtcars_bic,
>   r_bic = vapply(mtcars_fits, BIC, numeric(1))
> )
> ```
>
> The `bic` column matches the `r_bic` column that [`BIC()`](https://rdrr.io/r/stats/AIC.html) returns: TRUE. The model with 2 predictors has the smallest BIC. With $n=$ 32, each parameter costs ${\operatorname{log}\mathopen{}\left\{n\right\}\mathclose{}} =$ 3.47 in BIC against 2 in AIC, so BIC penalizes each added parameter more heavily than AIC does.

> **NOTE:**
>
> *Remark 39* (Criteria that adjust the training error). [Definition 65](#def-adjusted-r-squared), [Definition 66](#def-mallows-cp), [Definition 67](#def-aic) and [Definition 68](#def-bic) each correct a fit measure computed on the [training set](#def-training-set) for the number of parameters. They need no [held-out set](#def-held-out-set), so they cost one fit per model, where [cross-validation](#def-kfold) costs several.
>
> For a least squares model with Gaussian [noise](#def-noise) of known [variance](https://morrison-lab.github.io/pds/variance-covariance.html#def-variance), $-2 {\ell\mathopen{}\left(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}\right)\mathclose{}}$ equals $\text{RSS}(\hat{\mathord{\smash[b]{\underset{\raise.3ex\hbox{$\scriptstyle\sim$}}{\theta}}\vphantom{\theta}}}) / \sigma^2$ plus a constant that does not depend on the model. AIC then equals $nC_p / \sigma^2$ plus a constant, so the two criteria rank models the same way.
>
> Each criterion assumes a [model family](#def-model-family) whose parameter count measures its [flexibility](#def-flexibility). When the [estimate](estimation.llms.md#def-estimate) of the noise variance comes from the [fitted model](#def-fitted-model) itself, it can reach zero, and the criteria then fail. Cross-validation makes no such assumption.

# 10 Cross-validating the whole procedure

> **NOTE:**
>
> **Exercise 13 (Screening predictors before cross-validating)** A data set has $n= 50$ observations of an outcome $Y$ and of $p= 1000$ candidate predictors. In fact every variable is independent standard normal noise, so no predictor carries any information about $Y$.
>
> An analyst
>
> 1.  picks the 10 predictors most correlated with $Y$ in all 50 observations, then
> 2.  estimates the prediction error of a linear model in those 10 predictors by 5-fold cross-validation.
>
> Answer the following:
>
> 1.  What is the smallest possible generalization error ([Equation 16](#eq-generalization-error)) of any [fitted model](#def-fitted-model) for $Y$ here?
> 2.  Simulate the analyst’s procedure. What cross-validation estimate does it report?
> 3.  Repeat the simulation, but carry out step 1 inside each fold, using only that fold’s training observations. What estimate does this give?
>
> > **NOTE:**
> >
> > A regression version of the classification example in Hastie et al. [\[5, Sec. 7.10.2\]](#ref-hastie2009elements), “The Wrong and Right Way to Do Cross-validation”.

> **NOTE:**
>
> *Solution 13*.
>
> 1.  $Y$ is independent of every predictor, with mean 0 and variance 1. The best prediction is the constant 0, and its generalization error is ${\operatorname{Var}\mathopen{}\left(Y\right)\mathclose{}} = 1$. Every other [fitted model](#def-fitted-model) does worse, so any honest estimate should be near or above 1.
>
> 2.  and 3. The function below runs one data set through both procedures. The only difference is whether the screening step sees the whole data set (`"outside"`) or only the training folds (`"inside"`).
>
> ``` downlit
> top_predictors <- function(x, y, n_keep) {
>   order(abs(stats::cor(x, y)), decreasing = TRUE)[seq_len(n_keep)]
> }
>
> screened_cv <- function(x, y, folds, n_keep, screen) {
>   if (screen == "outside") {
>     keep <- top_predictors(x, y, n_keep)
>   }
>   sq_errors <- numeric(length(y))
>   for (j in unique(folds)) {
>     in_fold <- folds == j
>     if (screen == "inside") {
>       keep <- top_predictors(x[!in_fold, ], y[!in_fold], n_keep)
>     }
>     train <- tibble::tibble(
>       y = y[!in_fold],
>       tibble::as_tibble(x[!in_fold, keep])
>     )
>     fit <- lm(y ~ ., data = train)
>     held_out <- tibble::as_tibble(x[in_fold, keep])
>     sq_errors[in_fold] <- (predict(fit, newdata = held_out) - y[in_fold])^2
>   }
>   mean(sq_errors)
> }
>
> set.seed(7102)
> n_obs <- 50
> n_predictors <- 1000
> n_sims <- 50
>
> screening_results <- purrr::map(seq_len(n_sims), \(s) {
>   x <- matrix(stats::rnorm(n_obs * n_predictors), n_obs, n_predictors)
>   colnames(x) <- paste0("x", seq_len(n_predictors))
>   y <- stats::rnorm(n_obs)
>   folds <- assign_folds(n_obs, k = 5)
>   tibble::tibble(
>     sim = s,
>     outside = screened_cv(x, y, folds, n_keep = 10, screen = "outside"),
>     inside = screened_cv(x, y, folds, n_keep = 10, screen = "inside")
>   )
> }) |>
>   purrr::list_rbind()
>
> screening_summary <-
>   screening_results |>
>   dplyr::summarise(
>     dplyr::across(c(outside, inside), mean)
>   )
>
> screening_summary
> ```
>
> Averaged over 50 simulated data sets:
>
> - Screening outside the folds gives a mean CV estimate of 0.54, well below the smallest possible generalization error of 1. The procedure reports that pure noise predicts $Y$.
> - Screening inside the folds gives 1.52, above 1, as an honest estimate for a model built from noise should be.
>
> The 10 predictors chosen from all 50 observations were chosen *because* they happen to correlate with $Y$ in the very observations that later serve as held-out folds. Those observations were not held out from the whole fitting procedure, so the independence that [Theorem 7](#thm-held-out-unbiased) needs fails.

> **NOTE:**
>
> *Remark 40* (Cross-validate the whole procedure). Every step that uses the outcome is part of fitting, and must be repeated inside each fold using only that fold’s training observations [\[5, Sec. 7.10.2\]](#ref-hastie2009elements). Such steps include:
>
> - screening or selecting predictors, as in [Exercise 13](#exr-cv-screening);
> - choosing transformations or a polynomial degree;
> - choosing a penalty or another [tuning parameter](#def-tuning-parameter).
>
> Hastie et al. [\[5, Sec. 7.10.2\]](#ref-hastie2009elements) note that steps using only the predictors, such as dropping predictors with almost no variation, can be done once on all the data before the folds are formed. Repeating such a step inside each fold is never wrong, though, and it scores each held-out fold the way new data would be scored. Examples are estimating the mean and standard deviation used for [standardization](exploratory-descriptive.llms.md#def-standardization), and the values used to fill in missing predictor values, when they are computed without the outcome.

# 11 Further reading

Sanchez [\[15\]](#ref-sanchez2020matrix4sl) reviews the matrix algebra behind statistical learning, including the covariance and correlation matrices that cross-products produce.

For [cross-validation](#def-kfold), see James et al. [\[7, Ch. 5\]](#ref-james2021islr2e) and Hastie et al. [\[5, Sec. 7.10\]](#ref-hastie2009elements). A PDF of each book can be downloaded at no cost from the authors’ webpages: [*An Introduction to Statistical Learning*](https://www.statlearning.com/) and [*The Elements of Statistical Learning*](https://hastie.su.domains/ElemStatLearn/).

Silver [\[21\]](#ref-silver2012signal), a book for a general audience, compares forecasts across many fields, and shows how a forecast that follows the [noise](#def-noise) in past [data](#def-data-set) [predicts](https://morrison-lab.github.io/lds/chapters/course-overview.html#def-predicted-value) new [outcomes](https://morrison-lab.github.io/pds/loss-risk.html#def-outcome) badly.

# Definitions on this page

- [Definition 1 (Data set)](#def-data-set)
- [Definition 2 (Input matrix)](#def-input-matrix)
- [Definition 3 (Outcome vector)](#def-outcome-vector)
- [Definition 4 (Covariate)](#def-covariate)
- [Definition 5 (Mean function)](#def-mean-function)
- [Definition 6 (Mean-function model family)](#def-model-family)
- [Definition 7 (Objective function)](#def-objective-function)
- [Definition 8 (Random seed)](#def-random-seed)
- [Definition 9 (Preprocessing)](#def-preprocessing)
- [Definition 10 (Feature)](#def-feature)
- [Definition 11 (Design vector (model vector, regressor vector))](#def-design-vector)
- [Definition 12 (Tuning parameter)](#def-tuning-parameter)
- [Definition 13 (Fitted model)](#def-fitted-model)
- [Definition 14 (Prediction rule )](#def-prediction-rule)
- [Definition 15 (Fitting procedure)](#def-fitting-procedure)
- [Definition 16 (Training set)](#def-training-set)
- [Definition 17 (Prediction function family (hypothesis class, hypothesis space))](#def-prediction-function-family)
- [Definition 18 (New observation)](#def-new-observation)
- [Definition 19 (Predictive model)](#def-predictive-model)
- [Definition 20 (Noise of an outcome conditional on covariates)](#def-noise)
- [Definition 21 (Loss of a fitted model on an observation)](#def-observation-loss)
- [Definition 22 (Generalization error)](#def-generalization-error)
- [Definition 23 (Held-out set (hold-out set))](#def-held-out-set)
- [Definition 24 (Root mean squared error of predictions)](#def-prediction-rmse)
- [Definition 25 (Empirical risk)](#def-empirical-risk)
- [Definition 26 (Training error)](#def-training-mse)
- [Definition 27 (Overfitting)](#def-overfitting)
- [Definition 28 (Expected generalization error (expected prediction error, expected test error))](#def-expected-generalization-error)
- [Definition 32 (Distribution model)](#def-distribution-model)
- [Definition 33 (Distribution model family)](#def-distribution-model-family)
- [Definition 34 (Fitted distribution model)](#def-fitted-distribution-model)
- [Definition 32 (Distribution model)](#def-distribution-model)
- [Definition 33 (Distribution model family)](#def-distribution-model-family)
- [Definition 34 (Fitted distribution model)](#def-fitted-distribution-model)
- [Definition 35 (Expected prediction loss at a covariate value)](#def-epl)
- [Definition 36 (Expected prediction error at a covariate value)](#def-epe)
- [Definition 37 (Expected prediction)](#def-average-fit)
- [Definition 38 (Bias of a prediction)](#def-prediction-bias)
- [Definition 39 (Residual variance)](#def-irreducible-error)
- [Definition 40 (Flexibility)](#def-flexibility)
- [Definition 41 (Bias–variance trade-off)](#def-bias-variance-tradeoff)
- [Definition 42 (Training/validation/test split)](#def-data-splits)
- [Definition 43 (Model selection)](#def-model-selection)
- [Definition 44 (Validation set)](#def-validation-set)
- [Definition 45 (Validation error)](#def-validation-error)
- [Definition 46 (Validation choice)](#def-validation-choice)
- [Definition 47 (Test set)](#def-test-set)
- [Definition 48 (Test error)](#def-test-error)
- [Definition 49 (Error rate (misclassification rate))](#def-error-rate)
- [Definition 50 (Folds)](#def-folds)
- [Definition 51 (Fold-out fitted model)](#def-fold-out-fitted-model)
- [Definition 52 (](#def-kfold)$k$-fold cross-validation)
- [Definition 53 (Leave-one-out cross-validation)](#def-loocv)
- [Definition 54 (Term vector)](#def-term-vector)
- [Definition 55 (Cross-product matrix (sum-of-squares and cross-products matrix))](#def-cross-product-matrix)
- [Definition 56 (Sample covariance matrix)](#def-sample-covariance-matrix)
- [Definition 57 (Leverage)](#def-leverage)
- [Definition 58 (Cross-validation estimate of a named procedure)](#def-cv-estimate-indexed)
- [Definition 59 (Cross-validation choice procedure)](#def-cv-choice)
- [Definition 60 (Nested cross-validation)](#def-nested-cv)
- [Definition 61 (Fold-based standard error)](#def-cv-se)
- [Definition 62 (Fold mean squared error of a named procedure)](#def-fold-mse-indexed)
- [Definition 63 (Fold-based standard error of a named procedure)](#def-cv-se-indexed)
- [Definition 64 (One-standard-error rule)](#def-one-se-rule)
- [Definition 65 (Adjusted coefficient of determination)](#def-adjusted-r-squared)
- [Definition 66 (Mallows’](#def-mallows-cp) $C_p$)
- [Definition 67 (Akaike information criterion (AIC))](#def-aic)
- [Definition 68 (Bayesian information criterion (BIC))](#def-bic)

# References

\[1\]

Wikipedia contributors, “Random seed — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Random_seed>

\[2\]

G. James, D. Witten, T. Hastie, R. Tibshirani, and J. Taylor, *An introduction to statistical learning: With applications in Python*. Springer, 2023. doi: [10.1007/978-3-031-38747-0](https://doi.org/10.1007/978-3-031-38747-0).

\[3\]

Wikipedia contributors, “Hyperparameter (machine learning) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Hyperparameter_%28machine_learning%29>

\[4\]

Wikipedia contributors, “Training, validation, and test data sets — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Training,_validation,_and_test_data_sets>

\[5\]

T. Hastie, R. Tibshirani, and J. Friedman, *The elements of statistical learning: Data mining, inference, and prediction*, 2nd ed. Springer, 2009. doi: [10.1007/978-0-387-84858-7](https://doi.org/10.1007/978-0-387-84858-7).

\[6\]

Wikipedia contributors, “Generalization error — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Generalization_error>

\[7\]

G. James, D. Witten, T. Hastie, and R. Tibshirani, *An introduction to statistical learning: With applications in R*, 2nd ed. Springer, 2021. doi: [10.1007/978-1-0716-1418-1](https://doi.org/10.1007/978-1-0716-1418-1).

\[8\]

D. W. Hosmer and S. Lemeshow, *Applied logistic regression*. New York: Wiley, 1989.

\[9\]

W. N. Venables and B. D. Ripley, *Modern applied statistics with S*, 4th ed. New York: Springer, 2002. doi: [10.1007/978-0-387-21706-2](https://doi.org/10.1007/978-0-387-21706-2).

\[10\]

Wikipedia contributors, “Overfitting — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Overfitting>

\[11\]

G. van den Burg, *SyncRNG: A synchronized Tausworthe RNG for R and Python*. 2024. doi: [10.32614/CRAN.package.SyncRNG](https://doi.org/10.32614/CRAN.package.SyncRNG).

\[12\]

Wikipedia contributors, “Bias–variance tradeoff — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Bias%E2%80%93variance_tradeoff>

\[13\]

Wikipedia contributors, “Model selection — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Model_selection>

\[14\]

Wikipedia contributors, “Cross-validation (statistics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Cross-validation_%28statistics%29>

\[15\]

G. Sanchez, “A matrix algebra companion for statistical learning (matrix4sl).” Online book, work in progress. Licensed CC BY-NC-SA 4.0, 2020. Available: <https://www.gastonsanchez.com/matrix4sl/>

\[16\]

Wikipedia contributors, “Sample mean and covariance — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Sample_mean_and_covariance>

\[17\]

Wikipedia contributors, “Leverage (statistics) — Wikipedia, the free encyclopedia.” 2026. Available: <https://en.wikipedia.org/wiki/Leverage_%28statistics%29>

\[18\]

C. L. Mallows, “Some comments on $C_p$,” *Technometrics*, vol. 15, no. 4, pp. 661–675, 1973, doi: [10.1080/00401706.1973.10489103](https://doi.org/10.1080/00401706.1973.10489103).

\[19\]

H. Akaike, “A new look at the statistical model identification,” *IEEE Transactions on Automatic Control*, vol. 19, no. 6, pp. 716–723, 1974, doi: [10.1109/TAC.1974.1100705](https://doi.org/10.1109/TAC.1974.1100705).

\[20\]

G. Schwarz, “Estimating the dimension of a model,” *The Annals of Statistics*, vol. 6, no. 2, pp. 461–464, 1978, doi: [10.1214/aos/1176344136](https://doi.org/10.1214/aos/1176344136).

\[21\]

N. Silver, *The signal and the noise: Why so many predictions fail—but some don’t*. Penguin Press, 2012. Available: <https://www.penguinrandomhouse.com/books/305826/the-signal-and-the-noise-by-nate-silver/>

Back to top
