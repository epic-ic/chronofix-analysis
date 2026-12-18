# Run the chronofix analysis locally, without the cluster.
#
# This runs the same steps as workflow_cluster.R, one after another on your own
# machine. Run it from the root of the repository.
#
# This will take a long time. Step 3 fits the model 2,000 times (20 scenarios x
# 100 datasets) and each fit tuns 4 MCMC chains. We strongly recommend running
# step 3 in parallel on your own high-performance computing cluster: each fit
# is an independent call to
#   orderly_run("sim_estim", parameters = list(scenario = ..., dataset = ...))
# so the rows of `fits` can be submitted as separate jobs. Steps 1, 2, 4 and 5
# are much quicker.

library(orderly)
source("workflow_setup.R")

# Setup -----------------------------------------------------------------------

# First time only, in this directory:
# orderly_init()

# 1) Simulation parameters ----------------------------------------------------

orderly_run("sim_params")

# 2) Simulate data for all scenarios ------------------------------------------

for (scenario in data_scenarios) {
  orderly_run("sim_data",
              parameters = list(scenario = scenario, nsims = nsims))
}

# 3) Fit the model ------------------------------------------------------------
# One fit per scenario and dataset (20 scenarios x 100 datasets). This is the
# slow step (see the note at the top of this file).

fits <- expand.grid(scenario = fit_scenarios, dataset = seq_len(nsims),
                    stringsAsFactors = FALSE)

for (i in seq_len(nrow(fits))) {
  orderly_run("sim_estim",
              parameters = list(scenario = fits$scenario[i],
                                dataset = fits$dataset[i]))
}

# 4) Collate fits for each scenario -------------------------------------------

for (scenario in fit_scenarios) {
  orderly_run("sim_collate", parameters = list(scenario = scenario))
}

# 5) Visualisations and results quoted in text --------------------------------

for (comparison in comparisons) {
  orderly_run("sim_comparison", parameters = list(comparison = comparison))
}

# Ebola analysis --------------------------------------------------------------

orderly_run("ebola_fit")
orderly_run("ebola_results")
