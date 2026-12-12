# Chronofix simulation study & Ebola analysis

Analysis code for the chronofix simulation study and the application to West
African Ebola line list data. We use the [chronofix](https://github.com/epic-ic/chronofix)
R package to estimate delay distributions from line lists that contain errors
and missing dates.

The analysis is an [orderly](https://mrc-ide.github.io/orderly/) project, and
each step in the workflow can be found under `src/`. We ran the full study on a
high-performance computing cluster with `workflow_cluster.R`. You can run it on
your local machine by following `workflow_local.R`.

## Requirements

```r
install.packages("pak")
pak::pkg_install(c("epic-ic/chronofix", "mrc-ide/monty"))
pak::pkg_install(c("orderly", "tibble", "dplyr", "tidyr", "purrr",
                   "patchwork", "ggplot2", "glue", "posterior", "bayesplot",
                   "stringr", "scales", "ggrastr", "forcats", "abind",
                   "rmarkdown"))
pak::pkg_install("hipercow") # only needed for workflow_cluster.R
```

## Run on the cluster (`workflow_cluster.R`)

This is how the results in the paper were produced. It uses
[hipercow](https://mrc-ide.github.io/hipercow/) to submit jobs to the Imperial
DIDE cluster, which is only accessible to Imperial DIDE staff and students.
 
Open R in the root of the repository, on a network share the cluster can see,
and run each section of `workflow_cluster.R` in turn. Each section submits
jobs and waits for them to finish before the next section starts.

## Run locally (`workflow_local.R`)

`workflow_local.R` runs the same steps one after another on your own machine,
without hipercow. Open R in the root of the repository and run:

```r
source("workflow_local.R")
```
 
**This will take a long time.** `sim_estim` fits the model 2,000 times
(20 scenarios × 100 datasets), and each fit runs 4 MCMC chains. We strongly
recommend running `sim_estim` in parallel on your own high-performance computing
cluster. Each fit is an independent call:

```r
orderly::orderly_run("sim_estim",
                     parameters = list(scenario = scenario, dataset = dataset))
```

so each row of `fits` in `workflow_local.R` can be submitted as a separate job.
The other steps are much quicker.

The Ebola analysis is independent of the simulation study, so you can run just
the Ebola section at the end of `workflow_local.R` (`ebola_fit` then `ebola_results`).

## How the analysis fits together

**Simulation study:**

```
┌────────────┐   ┌────────────┐   ┌─────────────┐   ┌─────────────┐   ┌────────────────┐
│ sim_params │ → │  sim_data  │ → │  sim_estim  │ → │ sim_collate │ → │ sim_comparison │
└────────────┘   └────────────┘   └─────────────┘   └─────────────┘   └────────────────┘
                  per scenario     per scenario      per scenario
                                   × dataset
```

| Step | Report | Parameters | What it does |
|:-|:--|:---|:----|
| 1 | `sim_params` |  | Builds the parameters for every simulation scenario |
| 2 | `sim_data` | `scenario`, `nsims` | Simulates 100 line-list datasets for a scenario |
| 3 | `sim_estim` | `scenario`, `dataset` | Fits the model to one dataset (4 chains, 3000 steps, 1000 burn-in, thinning 8) |
| 4 | `sim_collate` | `scenario` | Combines the 100 fits for a scenario |
| 5 | `sim_comparison` | `comparison` (`main_scenarios` or `misspecification_scenarios`) | Produces the figures and summary results tables |

**Ebola analysis:**

```
┌───────────┐   ┌───────────────┐
│ ebola_fit │ → │ ebola_results │
└───────────┘   └───────────────┘
```

| Report | What it does |
|:---|:---|
| `ebola_fit` | Fits the model to the Ebola line list |
| `ebola_results` | Produces the Ebola figures, exports the chronofix line list and summary results tables |

Each report picks up the **latest** run of the reports it depends on. If you
re-run a step, re-run everything after it too.

### Simulation scenarios
 
The scenario lists used by both workflows are in `workflow_setup.R`. The
parameters for each scenario are set in `src/sim_params/sim_params.R`. The
descriptions below are the labels used in the figures.
 
#### Main simulation scenarios
 
In these scenarios, the model fitted is the one used to simulate the data.
They are shown in the `main_scenarios` figures.
 
| Scenario | Description |
|:-|:---|
| `baseline` | Baseline |
| `low_missingness` | Low missingness (0.05) |
| `no_missing` | Errors only (0.05) |
| `no_error` | Missing dates only (0.2) |
| `no_error_no_missing` | No errors or missing dates |
| `low_error` | Low error (0.02) |
| `high_error` | High error (0.2) |
| `very_small_sample` | Very small groups (n = 10) |
| `small_sample` | Small groups (n = 20) |
| `moderate_sample` | Moderate groups (n = 50) |
| `very_large_sample` | Very large groups (n = 250) |
| `long_delays` | Long delays (2x baseline) |
| `short_delays` | Short delays (0.5x baseline) |
| `high_variability` | High variability (2x baseline cv) |
| `low_variability` | Low variability (0.5x baseline cv) |
| `lognormal_delays` | Lognormal delays |
| `same_means` | Same mean delay (7 days) |
 
#### Misspecification scenarios
 
In these scenarios, the model fitted differs from the one used to simulate the
data. They are shown in the `misspecification_scenarios` figures, alongside
`baseline` and `lognormal_delays` for comparison.
 
| Scenario | Data simulated under | Model fitted |
|:---|:---|:---|
| `misspecify_gamma` | `lognormal_delays` | `baseline` (gamma delays) |
| `misspecify_lognormal` | `baseline` (gamma delays) | `lognormal_delays` |
| `misspecify_independent` | `dependent_delays` | `baseline` (independent delays) |
 
## Outputs
 
Each completed report is saved in `archive/<report>/<id>/`. To find the
latest one:
 
```r
orderly::orderly_search("latest", name = "sim_comparison")
```
 
## Data
 
`src/ebola_fit/rstb20160308supp1.csv` is the West African Ebola line list
published as supplementary material to Garske et al.,
*Phil. Trans. R. Soc. B* (2017), doi:10.1098/rstb.2016.0308.
 
## Licence
 
MIT. See [LICENSE](LICENSE).
