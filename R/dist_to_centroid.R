#' Calculate Distance to Responder & Non-Responder Centroids for Respondersig Object
#'
#' Computes Euclidean distances from test samples to group centroids ("Responder" and "Non_Responder")
#' across one or more data transformations (e.g., Uncorrected, Log-transformed, PLSDA, sPLSDA).
#' The function accepts a respondersig object as input.
#'
#' @param rsig.ob A respondersig object (named list) containing:
#'   \describe{
#'     \item{Group}{A vector specifying experimental group for each sample.}
#'     \item{Response}{A vector indicating response status, used to define centroids ("Responder" and "Non_Responder").}
#'     \item{Uncorrected}{A data frame with samples as rows and features as columns, representing the uncorrected data.}
#'     \item{Log.transformed}{(Optional) A data frame representing log-transformed data.}
#'     \item{PLSDA}{(Optional) A data frame representing PLS-DA transformed data.}
#'     \item{sPLSDA}{(Optional) A data frame representing sparse PLS-DA transformed data.}
#'   }
#'   Note: The object must include at least "Group", "Response", and one data matrix (e.g., "Uncorrected").
#'
#' @return A tibble (data frame) in long format containing:
#'   \describe{
#'     \item{Sample}{Sample identifiers (rownames of input matrices).}
#'     \item{ExperimentalGroup}{Response group label for each test sample (e.g., "R", "NR", or other labels).}
#'     \item{Centroid}{Indicates the centroid the distance corresponds to ("rsig.responder" or "rsig.nonresponder").}
#'     \item{Distance}{Euclidean distance from the sample to the specified centroid.}
#'     \item{Method}{The name of the data transformation method (e.g., "Uncorrected", "PLSDA").}
#'   }
#'
#' @examples
#' \dontrun{
#' # Assuming rsig_input is a respondersig object as described
#' dist_df <- dist_to_centroid(rsig_input)
#' ggplot(dist_df, aes(x = Centroid, y = Distance, fill = ExperimentalGroup)) +
#'   geom_boxplot() +
#'   facet_wrap(~ Method)
#' }
#'
#' @export
dist_to_centroid <- function(rsig.ob) {

  # identify which transformed matrices are available
  # should work for 'Uncorrected' or batch corrected input
  data_matrices <- rsig.ob[setdiff(names(rsig.ob), c("Group", "Response"))]

  # function to calculate distances for a single matrix
  calculate_distances <- function(data_matrix, method_name) {
    centroid_groups <- c("Responder", "Non_Responder")
    centroid_matrix <- data_matrix[rsig.ob$Response %in% centroid_groups, , drop = FALSE]
    centroid_labels <- rsig.ob$Response[rsig.ob$Response %in% centroid_groups]

    # centroids for Responder and Non_Responder
    responder_centroid <- colMeans(centroid_matrix[centroid_labels == "Responder", , drop = FALSE])
    nonresponder_centroid <- colMeans(centroid_matrix[centroid_labels == "Non_Responder", , drop = FALSE])

    # identify test samples: everything not used in centroids
    is_centroid_sample <- rsig.ob$Response %in% centroid_groups
    test_matrix <- data_matrix[!is_centroid_sample, , drop = FALSE]
    test_labels <- rsig.ob$Group[!is_centroid_sample]

    # response group labels
    experiment_group <- rsig.ob$Response[!is_centroid_sample]

    # euclidean distances
    dist_to_responder <- apply(test_matrix, 1, function(x) dist(rbind(x, responder_centroid), method = "euclidean"))
    dist_to_nonresponder <- apply(test_matrix, 1, function(x) dist(rbind(x, nonresponder_centroid), method = "euclidean"))

    # formatted df with OriginalGroup column
    data.frame(
      Sample = rownames(test_matrix),
      ExperimentalGroup = experiment_group,
      rsig.responder = dist_to_responder,
      rsig.non_responder = dist_to_nonresponder,
      Method = method_name
    )
  }

  # distance calc for each df
  results_list <- mapply(
    calculate_distances,
    data_matrix = data_matrices,
    method_name = names(data_matrices),
    SIMPLIFY = FALSE
  )

  # object to return
  bind_rows(results_list) %>%
    pivot_longer(cols = starts_with("rsig"), names_to = "Centroid", values_to = "Distance")
}

