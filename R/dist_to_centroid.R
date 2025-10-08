#' Calculate Distance to Group Centroids for Respondersig Object
#'
#' Computes Euclidean distances from test samples to group centroids
#' (based on the `Group` variable, which may be any factor — not limited to "Responder"/"Non_Responder")
#' across one or more data transformations (e.g., Uncorrected, Log-transformed, PLSDA, sPLSDA).
#'
#' @param rsig.ob A respondersig object (named list) containing:
#'   \describe{
#'     \item{Dataset}{A vector specifying dataset label (e.g., "Experimental", "Reference") for each sample.}
#'     \item{Group}{A vector specifying sample grouping, used to define centroids.}
#'     \item{Clinical}{A dataframe containing all other clinical information.}
#'     \item{Uncorrected}{A data frame with samples as rows and features as columns, representing the uncorrected data.}
#'     \item{Log.transformed}{(Optional) A data frame representing log-transformed data.}
#'     \item{PLSDA}{(Optional) A data frame representing PLS-DA transformed data.}
#'     \item{sPLSDA}{(Optional) A data frame representing sparse PLS-DA transformed data.}
#'   }
#'   Note: The object must include at least "Dataset", "Group", and one data matrix (e.g., "Uncorrected").
#'
#' @return A tibble (data frame) in long format containing:
#'   \describe{
#'     \item{Sample}{Sample identifiers (rownames of input matrices).}
#'     \item{Dataset}{Dataset label for each sample (e.g., "Experimental" or "Reference").}
#'     \item{Centroid}{Indicates the group whose centroid the distance corresponds to.}
#'     \item{Distance}{Euclidean distance from the sample to the specified centroid.}
#'     \item{Method}{The name of the data transformation method (e.g., "Uncorrected", "PLSDA").}
#'   }
#'
#' @examples
#' \dontrun{
#' dist_df <- dist_to_centroid(rsig_input)
#' ggplot(dist_df, aes(x = Centroid, y = Distance, fill = Dataset)) +
#'   geom_boxplot() +
#'   facet_wrap(~ Method)
#' }
#'
#' @export
#'
dist_to_centroid <- function(rsig.ob) {

  # identify which transformed matrices are available
  data_matrices <- rsig.ob[setdiff(names(rsig.ob), c("Dataset", "Group", "Clinical"))]

  # function to calculate distances for a single matrix
  calculate_distances <- function(data_matrix, method_name) {
    data_matrix <- as.matrix(data_matrix)
    mode(data_matrix) <- "numeric"

    centroid_groups <- unique(rsig.ob$Group)

    # calculate centroids for each group
    centroids <- lapply(centroid_groups, function(g) {
      colMeans(data_matrix[rsig.ob$Group == g, , drop = FALSE], na.rm = TRUE)
    })
    names(centroids) <- centroid_groups

    # for all samples, compute distance to each centroid
    dist_df_list <- lapply(centroid_groups, function(g) {
      centroid_vec <- centroids[[g]]
      distances <- apply(data_matrix, 1, function(x)
        sqrt(sum((x - centroid_vec) ^ 2))
      )
      data.frame(
        Sample = rownames(data_matrix),
        Dataset = rsig.ob$Dataset,
        Centroid = g,
        Distance = distances,
        Method = method_name
      )
    })

    bind_rows(dist_df_list)
  }

  # compute for all transformations
  results_list <- mapply(
    calculate_distances,
    data_matrix = data_matrices,
    method_name = names(data_matrices),
    SIMPLIFY = FALSE
  )

  bind_rows(results_list)
}

