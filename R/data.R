#' Metaphlan3 RA Dataset
#'
#' This dataset contains the Metaphlan3 relative abundance (RA) data for microbial taxonomic profiles.
#'
#' @format A data frame with 162,662 rows and 5 columns:
#' \describe{
#'   \item{clade_name}{Microbial taxon name}
#'   \item{TaxNum}{Taxonomic identifier (optional or NA if missing)}
#'   \item{relative_abundance}{Relative abundance of the clade in the sample}
#'   \item{Alternative.Tax}{Alternative microbial taxon name (if available)}
#'   \item{sample}{Sample identifier}
#' }
#' @source Internally compiled from MetaPhlAn3 pipeline
#' @name met3ra
#' @docType data
"met3ra"

#' Metaphlan4 RA Dataset
#'
#' This dataset contains the Metaphlan4 data for microbial taxonomic profiles.
#'
#' @format A data frame with 181225 rows and 5 columns:
#' \describe{
#'   \item{clade_name}{Microbial taxon name}
#'   \item{TaxNum}{Taxonomic ID number (if applicable)}
#'   \item{relative_abundance}{Relative abundance of the clade in the sample}
#'   \item{Alternative.Tax}{Alternative microbial taxon name}
#'   \item{sample}{Sample identifiers}
#' }
#' @source Internally compiled from MetaPhlAn4 pipeline
#' @name met4ra
#' @docType data
"met4ra"

#' Metadata Dataset
#'
#' This dataset contains metadata associated with the respondersig data.
#' It includes sample timepoints, response categories, and originating datasets.
#'
#' @format A data frame with 250 rows and 4 columns:
#' \describe{
#'   \item{sample}{Sample identifier}
#'   \item{timepoint}{Timepoint of collection (e.g., pre, post)}
#'   \item{response}{Response type (e.g., responder, non-responder)}
#'   \item{dataset}{Study from which the sample originated}
#' }
#' @name metadata
#' @docType data
"metadata"

