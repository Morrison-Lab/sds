# Stub of the Multiple Testing Lab page: the exercises, without the solutions. Solutions: https://morrison-lab.github.io/sds/multiple-testing-lab.html

# Exercise 1
# #### Lab: the first manager's mean return
#
# Use the [`Fund` data](https://morrison-lab.github.io/sds/multiple-testing-lab.html#dat-fund).
#
# What is the [sample mean](https://morrison-lab.github.io/sds/exploratory-descriptive.html#def-sample-mean) of the excess returns of `Manager1`?
#
# #### Hint
#
# [Load the data](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-pandas) into a table,
# then apply a summary function to one [column](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column).



# Exercise 2
# #### Lab: the spread of the first manager's returns
#
# Use the [`Fund` data](https://morrison-lab.github.io/sds/multiple-testing-lab.html#dat-fund).
#
# What is the [sample standard deviation](https://morrison-lab.github.io/sds/exploratory-descriptive.html#def-sample-sd) of the excess returns of `Manager1`?
#
# #### Hint
#
# Apply a summary function to the `Manager1` [column](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column),
# as in Exercise 1.



# Exercise 3
# #### Lab: a histogram of the managers' mean returns
#
# Use the [`Fund` data](https://morrison-lab.github.io/sds/multiple-testing-lab.html#dat-fund).
#
# Draw a [histogram](https://morrison-lab.github.io/sds/exploratory-descriptive.html#def-histogram) of the [sample mean](https://morrison-lab.github.io/sds/exploratory-descriptive.html#def-sample-mean) excess return of each of the managers.
#
# #### Hint
#
# [Summarize each column of the table](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-pandas) to get one value per manager,
# then [draw a histogram](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-plots) of those values.



# Exercise 4
# #### Lab: test the first manager
#
# Use the [`Fund` data](https://morrison-lab.github.io/sds/multiple-testing-lab.html#dat-fund).
#
# What [p-value](https://morrison-lab.github.io/sds/inference.html#def-p-value) does a [one-sample t-test](https://morrison-lab.github.io/sds/basic-statistical-methods.html#def-one-sample-t-test) give
# for the [null hypothesis](https://morrison-lab.github.io/sds/inference.html#def-null-hypothesis) that `Manager1` has no skill?
#
# #### Hint
#
# In Python, `scipy.stats.ttest_1samp()` runs a [one-sample t-test](https://morrison-lab.github.io/sds/basic-statistical-methods.html#def-one-sample-t-test),
# while R has `t.test()`.



# Exercise 5
# #### Lab: test every manager
#
# Use the [`Fund` data](https://morrison-lab.github.io/sds/multiple-testing-lab.html#dat-fund).
#
# For how many managers does the [test](https://morrison-lab.github.io/sds/basic-statistical-methods.html#def-one-sample-t-test) of Exercise 4
# give a [p-value](https://morrison-lab.github.io/sds/inference.html#def-p-value) of at most $0.05$?
#
# #### Hint
#
# In Python, the `ttest_1samp()` function of the [`scipy.stats` module](https://morrison-lab.github.io/lds/chapters/programming-primer-functions-libraries.html#exm-prog-scipy) [tests](https://morrison-lab.github.io/sds/basic-statistical-methods.html#def-one-sample-t-test) every [column](https://morrison-lab.github.io/lads/linear-algebra-matrices.html#def-matrix-column) of a table at once,
# while in R you can [apply the test to each column](https://morrison-lab.github.io/lds/chapters/programming-primer-data-frames-plots.html#exm-prog-tidyverse-more).



# Exercise 6
# #### Lab: the Bonferroni correction
#
# Use the [p-values](https://morrison-lab.github.io/sds/inference.html#def-p-value) of Exercise 5.
#
# How many managers does the [Bonferroni correction](https://morrison-lab.github.io/sds/multiple-testing.html#def-bonferroni) reject
# when it holds the [family-wise error rate](https://morrison-lab.github.io/sds/multiple-testing.html#def-fwer) at $0.05$?
#
# #### Hint
#
# Multiply each [p-value](https://morrison-lab.github.io/sds/inference.html#def-p-value) by the count of [tests](https://morrison-lab.github.io/sds/basic-statistical-methods.html#def-one-sample-t-test),
# then compare it with $0.05$.
# In R, `p.adjust()` with the method `"bonferroni"` does the multiplication.



# Exercise 7
# #### Lab: Holm's method on five managers
#
# The first five managers' [p-values](https://morrison-lab.github.io/sds/inference.html#def-p-value) are among those of Exercise 5.
# Treat these five p-values as the whole family of [tests](https://morrison-lab.github.io/sds/basic-statistical-methods.html#def-one-sample-t-test).
#
# With the [family-wise error rate](https://morrison-lab.github.io/sds/multiple-testing.html#def-fwer) held at $0.05$,
# how many more of these five managers does [Holm's method](https://morrison-lab.github.io/sds/multiple-testing.html#def-holm) reject
# than the [Bonferroni correction](https://morrison-lab.github.io/sds/multiple-testing.html#def-bonferroni)?
#
# #### Hint
#
# In Python, call `multipletests()` from `statsmodels.stats.multitest` with `method="bonferroni"` or `method="holm"`,
# and take the corrected [p-values](https://morrison-lab.github.io/sds/inference.html#def-p-value) it returns second.
# In R, call `p.adjust()` with the same method names.



# Exercise 8
# #### Lab: the Benjamini--Hochberg procedure
#
# Use the [p-values](https://morrison-lab.github.io/sds/inference.html#def-p-value) of Exercise 5.
#
# How many managers does the [Benjamini--Hochberg procedure](https://morrison-lab.github.io/sds/multiple-testing.html#def-bh) reject
# when it holds the [false discovery rate](https://morrison-lab.github.io/sds/multiple-testing.html#def-fdr) at $0.1$?
#
# #### Hint
#
# In Python, `scipy.stats.false_discovery_control()` adjusts [p-values](https://morrison-lab.github.io/sds/inference.html#def-p-value) by the [Benjamini--Hochberg procedure](https://morrison-lab.github.io/sds/multiple-testing.html#def-bh),
# while R's `p.adjust()` takes the method `"BH"`.



# Exercise 9
# #### Lab: the Benjamini--Hochberg cutoff rank
#
# The managers' [p-values](https://morrison-lab.github.io/sds/inference.html#def-p-value) are those of Exercise 5.
#
# Find the [Benjamini--Hochberg cutoff rank](https://morrison-lab.github.io/sds/multiple-testing.html#def-bh-cutoff) at [false discovery rate](https://morrison-lab.github.io/sds/multiple-testing.html#def-fdr) $0.1$ directly from the sorted p-values.
#
# #### Hint
#
# Sort the [p-values](https://morrison-lab.github.io/sds/inference.html#def-p-value),
# compare each one with $0.1$ times its position in the sorted order, divided by the number of managers,
# and take the last position at which the p-value is at most that threshold.



# Exercise 10
# #### Lab: a permutation test for one gene
#
# Activity levels of $2308$ genes in tissue [samples](https://morrison-lab.github.io/sds/exploratory-descriptive.html#def-sample) from children with four types of small round blue cell tumors make up the `Khan` [data](https://morrison-lab.github.io/sds/model-validation.html#def-data-set).
# The measurements come from the study of Khan et al. (2001).
# They ship in the R package [`ISLR2`](https://CRAN.R-project.org/package=ISLR2) and in the Python package [`ISLP`](https://pypi.org/project/ISLP/).
# The t-[statistic](https://morrison-lab.github.io/sds/sufficiency.html#def-statistic) of [Welch's two-sample t-test](https://morrison-lab.github.io/sds/basic-statistical-methods.html#def-two-sample-t-test) compares the eleventh gene's activity between tumor types $2$ and $4$ in `xtrain`.
#
# Find a [permutation p-value](https://morrison-lab.github.io/sds/permutation-tests.html#def-permutation-p-value) for it from $10{,}000$ shuffles of the tumor types.
#
# #### Hint
#
# In Python, call `scipy.stats.permutation_test()` with the two sets of values and a function that returns the t-statistic.
# In R, the `infer` package in tidymodels shuffles the tumor types:
# use `specify()`, `hypothesize()`, `generate()`, and `calculate()`, then `get_p_value()`.


