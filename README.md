<p align="center">
  <img src="man/figures/logo.png" alt="respondersig hex sticker: public microbiome studies are processed uniformly so a small trial can be compared with the larger literature" width="220">
</p>

# respondersig

## Defining responder/non-responder microbiome signatures with meta-analysis

## Overview

This package contains functions to combine user data with respondersig dataset, plot, and calculate distances.

`prepInput` Combines user data with respondersig data per user specifications.


## Installation

``` r
# Install PLSDAbatch prior to respondersig
if (!require("BiocManager", quietly = TRUE))
    install.packages("BiocManager")

BiocManager::install("PLSDAbatch")

# Currently available as the development version on GitHub
install.packages("devtools")
devtools::install_github("spakowiczlab/respondersig")
```

## References
