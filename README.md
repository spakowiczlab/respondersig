<h1>
respondersig
<a href="https://doi.org/10.5281/zenodo.24667846"><img src="https://zenodo.org/badge/github/925425044.png" alt="DOI" height="20"></a>
<img src="man/figures/logo.png" align="right" width="156" alt="respondersig hex sticker: public microbiome studies are processed uniformly so a small trial can be compared with the larger literature">
<br clear="all">
</h1>

Place a gut microbiome cohort on the same scale as a uniformly processed reference of immune-checkpoint inhibitor (ICI) trials, then compare its responder and non-responder communities with that larger body of work.

## Overview

Small ICI trials and prospective studies are hard to interpret on their own. Published cohorts differ in sequencing, taxonomic profiling, and clinical annotation, so a result in one study does not sit on the same scale as the rest of the field.

respondersig packages those published cohorts after a common MetaPhlAn profile, and provides functions to bind a new study to that reference. Study-of-origin is treated as a batch effect. Batch structure can be removed while the response grouping is retained, so samples from a new cohort can be plotted with the reference and measured against responder and non-responder centroids derived from the published data.

## Reference data

The package ships three data objects, all in long form for the abundance tables:

- `met4ra` holds MetaPhlAn 4 relative abundances (`clade_name`, `relative_abundance`, `sample`, plus taxonomic identifiers).
- `met3ra` is the same collection profiled with MetaPhlAn 3.
- `metadata` is the sample-level table: source study, pre- or post-treatment timepoint, response, and clinical fields such as age, sex, BMI, immunotherapy regimen, immune-related adverse events, antibiotic exposure, melanoma features, and outcome measures (including RECIST, progression-free survival, and overall survival).

When a new cohort is added, its samples are labeled `Experimental`. Reference samples keep their source-study labels: Frankel 2017, Gopalakrishnan 2019, Matson 2019, Peters 2019, and McCulloch 2022. Relative-abundance matrices are included. Count matrices are not available yet, and requesting `data.type = "Counts"` stops with an error.

## Combine a cohort with the reference

`prep_input()` binds a user table to the chosen reference and, by default, batch-corrects it.

The abundance table `tax` should follow aggregated MetaPhlAn output, with `sample`, `clade_name`, and `relative_abundance`. The metadata `meta` needs `sample` and a grouping column. That column defaults to `response`, and if the values `Responder` and `Non_Responder` are present they are placed first in the factor.

Other choices:

- `met.version`: `"Metaphlan4"` (default) or `"Metaphlan3"`.
- `tax.level`: a single rank from kingdom through strain, or `"All"`. The default is `"Genus"`.
- `timepoint`: `"Pre-treatment"` (default), `"Post-treatment"`, or `"All"`.
- `batch.correct`: `TRUE` by default.

The reference is filtered to the requested timepoint, and reference samples missing the grouping variable are dropped. User and reference rows are stacked, clade names are trimmed to the requested rank, and the table is pivoted to a sample-by-taxon matrix. Relative abundances are rescaled from percentages to proportions. Metadata columns the reference does not recognize are dropped with a warning, and the two metadata tables are row-bound into `Clinical`.

With `batch.correct = FALSE`, the result is the merged matrix only. With batch correction on, the matrix is CLR-transformed (`mixOmics::logratio.transfo`, offset `0.01`). `PLSDAbatch::PLSDA_batch` then removes variation associated with source study while protecting the grouping variable. A sparse version does the same after `tune.splsda` chooses how many taxa to keep; the response model uses two components so the corrected data can be viewed in a plane. While it runs, `prep_input()` draws a four-panel PCA of the uncorrected matrix, the CLR transform, PLSDA-batch, and sparse PLSDA-batch, with points separated by study.

The return value is an object of class `respondersigInput`:

| Element | Contents |
| --- | --- |
| `Group` | Grouping factor, aligned to the merged samples |
| `Dataset` | Source study, or `Experimental` for the new cohort |
| `Clinical` | Combined metadata |
| `Uncorrected` | Sample-by-taxon matrix before correction |
| `Log.transformed` | CLR matrix (only if batch correction ran) |
| `PLSDA` | PLSDA-batch corrected matrix |
| `sPLSDA` | Sparse PLSDA-batch corrected matrix |

## Plot the combined cohort

`rsig_plot()` draws a PCA of one matrix in the object. `batch.correction` selects it: `"Uncorrected"`, `"Log.transformed"`, `"PLSDA"`, or `"sPLSDA"`.

Points are colored by group and shaped by study. Ellipses outline the groups. Density curves along the top and right show the same color and line-type encoding. Pass `batch`, `resp`, or `hull` to override the defaults taken from `Dataset` and `Group`.

## Compare new samples with the reference

`dist_to_centroid()` measures how the new cohort sits relative to the published ones.

For every matrix stored in the object, centroids are the column means of the reference samples (everything whose dataset is not `Experimental`) within each group. Each experimental sample then gets a Euclidean distance to each of those centroids. The result is a long data frame with the sample, its own group, the centroid it was measured against, the distance, and the matrix name (`Uncorrected`, `Log.transformed`, `PLSDA`, or `sPLSDA`).

```r
library(respondersig)

rsig <- prep_input(
  tax = my_metaphlan,
  meta = my_meta,
  met.version = "Metaphlan4",
  tax.level = "Genus",
  timepoint = "Pre-treatment"
)

rsig_plot(rsig, batch.correction = "sPLSDA")

distances <- dist_to_centroid(rsig)
```

## Installation

`PLSDAbatch` comes from Bioconductor and should be installed first.

```r
if (!require("BiocManager", quietly = TRUE))
    install.packages("BiocManager")

BiocManager::install("PLSDAbatch")

install.packages("devtools")
devtools::install_github("spakowiczlab/respondersig")
```

## License

Licensed under the [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0). See [LICENSE](LICENSE).
