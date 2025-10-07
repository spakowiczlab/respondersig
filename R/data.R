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
#' It includes sample timepoints, response categories, and originating datasets,
#' and a variety of other clinical variables, such as age, irAE, and BMI.
#'
#' @format A data frame with 250 rows and 4 columns:
#' \describe{
#'   \item{sample}{Sample identifier}
#'   \item{timepoint}{Timepoint of collection (e.g., pre, post)}
#'   \item{response}{Response type (e.g., responder, non-responder)}
#'   \item{city}{}
#'   \item{country}{}
#'   \item{dataset}{Study from which the sample originated}
#'   \item{age}{}
#'   \item{sex}{}
#'   \item{bmi}{}
#'   \item{irAE}{}
#'   \item{days}{Days of samples collection from C1D1}
#'   \item{immunotherapy}{}
#'   \item{drug.regimen}{}
#'   \item{ldh}{}
#'   \item{ifn}{}
#'   \item{stage}{}
#'   \item{progressed}{}
#'   \item{vital_status}{}
#'   \item{pfs}{}
#'   \item{os}{}
#'   \item{RECIST}{}
#'   \item{ppi}{}
#'   \item{h2ra}{}
#'   \item{patient_id}{}
#'   \item{met_site}{}
#'   \item{race}{}
#'   \item{ethnicity}{}
#'   \item{adjuvant}{}
#'   \item{week}{}
#'   \item{months_to_progression}{}
#'   \item{months_followed}{}
#'   \item{any_prog}{}
#'   \item{months_to_death}{}
#'   \item{antibio_flag_6mo}{}
#'   \item{antibio_flag_1mo}{}
#'   \item{mel.type}{}
#'   \item{muts}{}
#'   \item{numberofbaselinemets}{}
#'   \item{age.bin}{age < 70 = 0 'Young', age >=70 = 1 'Old'}
#' }
#' @name metadata
#' @docType data
"metadata"

