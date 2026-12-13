# Computing exercises

| Topic | Approach and result |
| --- | --- |
| [Shakespeare word counts](word-count/words.dag) | Our group used HTCondor DAGMan to prepare the texts, sort the words in each play in parallel and merge the counts. The [frequency table](word-count/countsOfWords) contains 28,941 distinct tokens. The most common, `the`, occurs 29,831 times. |
| [Parallel minimum](mtcars) | Three Slurm tasks selected cars with three forward gears from separate partitions of `mtcars`. Sorting the combined weights identified the lightest at 2,465 lb. |
| [Bash pattern matching](digits.sh) | Summing the integers from 1,000 through 2,000 whose decimal representations contain only zeros and ones gives 8,444. |
| [Emacs and R](emacs/hw1.txt) | The editing exercise includes a one-sample t-test function that checks the statistic, degrees of freedom and two-sided p-value against R’s `t.test()`. |

[Back to the projects](../README.md)
