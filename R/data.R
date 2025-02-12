#' Metaphlan3 RA Dataset
#'
#' This dataset contains the Metaphlan3 RA data for microbial taxonomic profiles.
#'
#' @format A data frame with [162662] rows and [5] columns:
#' \describe{
#'   \item{clade_name}{Microbial taxon name}
#'   \item{TaxNum}{}
#'   \item{relative_abundance}{Relative abundance of the clade in the sample}
#'   \item{Alternative.Tax}{Alternative microbial taxon name}
#'   \item{sample}{Sample identifiers}
#'
#'   ...
#' }
#' @name met3-ra
#' @docType data
NULL

#' Metaphlan4 RA Dataset
#'
#' This dataset contains the Metaphlan4 data for microbial taxonomic profiles.
#'
#' @format A data frame with [181225] rows and [5] columns:
#' \describe{
#'   \item{clade_name}{Microbial taxon name}
#'   \item{TaxNum}{}
#'   \item{relative_abundance}{Relative abundance of the clade in the sample}
#'   \item{Alternative.Tax}{Alternative microbial taxon name}
#'   \item{sample}{Sample identifiers}
#'   ...
#' }
#' @name met4-ra
#' @docType data
NULL

#' Metadata Dataset
#'
#' This dataset contains metadata associated with the respondersig data.
#' It includes sample sample timepoints, response, and origin dataset.
#'
#' @format A data frame with [number] rows and [number] columns:
#' \describe{
#'   \item{sample}{Sample identifiers}
#'   \item{timepoint}{Timepoint of collection (e.g., pre, post)}
#'   \item{response}{Response type (e.g., responder, non-responder)}
#'   \item{dataset}{Study from which the sample originated}
#'   ...
#' }
#' @name meta
#' @docType data
NULL
