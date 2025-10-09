#' Combines user data with respondersig data per user specifications.
#'
#' A detailed description of what the function does.
#'
#'
#' @param tax A dataframe with standard aggregated Metaphlan output, included a `sample` column
#' @param meta A dataframe with 2 columns - `sample` and `response`. `sample` should correspond to `sample` in tax df.
#' @param group.var a character string specifying the variable to split by (default is \code{"response"})
#' @param met.version a character string specifying Metaphlan version. Must be `"Metaphlan3"` or `"Metaphlan4"`. (default is \code{"Metaphlan4"})
#' @param data.type a character string specifying data type. Must be `"RA"` or `"counts"`. (default is \code{"RA"})
#' @param tax.level a character string specifying desired taxonomic level. Must be `"Kingdom"`, `"Phylum"`, `"Class"`, `"Order"`, `"Family"`, `"Genus"`, `"Species"`, `"Strain"`, or `"All"`. (default is \code{"Genus"})
#' @param timepoint a character string specifying the timepoint. Must be `"Pre-treatment"`, `"Post-treatment"`, or `"All"`. (default is \code{"Pre-treatment"})
#' @param batch.correct a logical value value indicating whether you want batch correction `TRUE` or not `FALSE` (default is \code{TRUE})
#'
#' @import tidyverse dplyr tidyr mixOmics PLSDAbatch ggplot2 tibble
#' @importFrom gridExtra grid.arrange
#' @importFrom utils data
#'
#' @return \code{prep_input} returns a respondersig object storing the user data combined with respondersig data, with several batch corrected data options.
#'
#' @export
#'
#'
prep_input <- function(tax,
                      meta,
                      group.var = "response",
                      met.version = "Metaphlan4",
                      data.type = "RA",
                      tax.level = "Genus",
                      timepoint = "Pre-treatment",
                      batch.correct = TRUE
){
  utils::data("met3ra", package = "respondersig")
  utils::data("met4ra", package = "respondersig")
  utils::data("metadata", package = "respondersig")

  # check input values and return error if not valid
  if (!met.version %in% c("Metaphlan3", "Metaphlan4")) {
    stop("'met.version' argument must be one of: 'Metaphlan3','Metaphlan4'")
  }
  if (!data.type %in% c("RA", "Counts")) {
    stop("'data.type' argument must be one of: 'RA','Counts'")
  }
  if (!tax.level %in% c("Kingdom", "Phylum", "Class", "Order", "Family", "Genus", "Species", "Strain", "All")) {
    stop("'tax.level' argument must be one of: 'Kingdom', 'Phylum', 'Class', 'Order', 'Family', 'Genus', 'Species', 'Strain', 'All'")
  }
  if (!timepoint %in% c("Pre-treatment", "Post-treatment", "All")) {
    stop("'timepoint' argument must be one of: 'Pre-treatment', 'Post-treatment', 'All'")
  }

  # get desired respondersig data - options are metaphlan version and data type
  # don't have counts yet
  # currently stored on OSC, need to find long term storage solution
  # changing column names to 'relative_abundance' and 'clade_name' to match
  # standard Metaphlan output
  if(met.version == "Metaphlan3"){
    if(data.type == "Counts"){
      stop("We do not yet have counts available for Metaphlan3")
    }else{
      met.tab <- met3ra
      #met.tab <- get("met3ra", envir = asNamespace("respondersig"))
    }
  }else{
    if(data.type == "Counts"){
      stop("We do not yet have counts available for Metaphlan4")
    }else{
      met.tab <- met4ra
      #met.tab <- get("met4ra", envir = asNamespace("respondersig"))
    }
  }

  # get response and time point info for respondersig data set
  r.meta <- metadata
  #r.meta <- get("metadata", envir = asNamespace("respondersig"))


  # Filter to desired timepoint
  if(timepoint == "Post-treatment"){
    r.meta <- r.meta %>%
      dplyr::filter(timepoint == "post")
  }else if(timepoint == "Pre-treatment"){
    r.meta <- r.meta %>%
      dplyr::filter(timepoint == "pre")
  }

  r.meta <- r.meta %>%
    dplyr::select(-timepoint) %>%
    dplyr::mutate(dataset = as.character(dataset)) %>%
    dplyr::filter(!is.na(.data[[group.var]]))
  meta <- meta %>%
    dplyr::mutate(dataset = "Experimental")

  met.tab <- met.tab %>%
    dplyr::filter(sample %in% r.meta$sample) %>%
    dplyr::select(sample, clade_name, relative_abundance) %>%
    left_join(r.meta) %>%
    dplyr::select(sample, clade_name, relative_abundance, dataset, all_of(group.var))

  tax <- tax %>%
    dplyr::select(sample, clade_name, relative_abundance) %>%
    left_join(meta) %>%
    dplyr::select(sample, clade_name, relative_abundance, dataset, all_of(group.var))

  # combine with input data and filter to desired level
  # would be nice if this could be flexible to input type
  # i.e. straight from metaphlan or further processed, like a count matrix
  comb.tab <- rbind(met.tab, tax) %>%
    dplyr::mutate(clade_name = sub(".*\\|", "", clade_name)) %>%
    dplyr::filter(grepl(paste0(substr(tax.level, 0, 1), "__"), clade_name, ignore.case = T)) %>%
    tidyr::pivot_wider(names_from = clade_name, values_from = relative_abundance, values_fill = 0)

  # get dataset factor
  dataset <- factor(comb.tab$dataset, levels = c('Frankel_2017', 'Gopalakrishnan_2019',
                                                 'Matson_2019', 'McCulloch_2022', 'Peters_2019', 'Experimental'))

  # get response factor w/ first two levels specified
  # v1 <- c('Responder', 'Non_Responder')
  # response <- factor(comb.tab$response, levels = c(v1, sort(setdiff(comb.tab$response, v1))))
  # make general
  group_vec <- comb.tab[[group.var]]

  # ensure it's a factor, putting 'Responder' and 'Non_Responder' first if they exist
  v1 <- c("Responder", "Non_Responder")
  group_levels <- c(v1[v1 %in% unique(group_vec)],
                    sort(setdiff(unique(group_vec), v1)))
  group <- factor(group_vec, levels = group_levels)

  comb.tab <- comb.tab %>%
    dplyr::select(-any_of(c(group.var, "dataset"))) %>%
    tibble::column_to_rownames("sample")

  # rowSums should all be approx 1
  if(data.type == "RA"){
    comb.tab <- comb.tab/100
  }

  # Identify extra columns in user metadata
  extra_cols <- setdiff(names(meta), names(r.meta))

  if(length(extra_cols) > 0){
    warning(paste("The following columns in your metadata are not recognized and will be ignored:",
                  paste(extra_cols, collapse = ", ")))
    # Optionally remove them:
    meta <- meta[, setdiff(names(meta), extra_cols), drop = FALSE]
  }

  # Now ensure missing columns in user metadata get NA
  all_cols <- union(names(r.meta), names(meta))
  for(col in setdiff(all_cols, names(r.meta))) r.meta[[col]] <- NA
  for(col in setdiff(all_cols, names(meta))) meta[[col]] <- NA

  r.meta <- r.meta[, all_cols]
  meta <- meta[, all_cols]

  common_cols <- intersect(names(r.meta), names(meta))

  # Convert common columns to the same type
  for(col in common_cols){
    if(!inherits(r.meta[[col]], class(meta[[col]]))){
      # Coerce both to character
      r.meta[[col]] <- as.character(r.meta[[col]])
      meta[[col]] <- as.character(meta[[col]])
    }
  }

  # Combine metadata
  full_meta <- dplyr::bind_rows(
    r.meta %>% dplyr::mutate(dataset = as.character(dataset)),
    meta %>% dplyr::mutate(dataset = "Experimental")
  )

  # Reorder to match comb.tab rownames
  full_meta <- full_meta[match(rownames(comb.tab), full_meta$sample), , drop = FALSE]

  # Return objects if no batch correction is desired
  if(!batch.correct){
    obs <- structure(
      list(
        Group = group,
        Dataset =  dataset,
        Clinical = full_meta,
        Uncorrected = comb.tab
      ),
      class = "respondersigInput",
      label = "Respondersig Input"
    )
    return(obs)
  }

  # Otherwise continue with batch correction process

  if(data.type == "Counts"){
    # Note: The `PreFL()` function is only dedicated to raw counts, rather than
    # relative abundance data.  We also recommend to start the pre-filtering on raw
    # counts, rather than relative abundance data to mitigate the composition
    # issue.

    # log transform with offset of 1
  }else{
    clr <- mixOmics::logratio.transfo(X = as.matrix(comb.tab), logratio = 'CLR', offset = 0.01)
    class(clr) = 'matrix'
  }

  dataset <- factor(dataset)

  # PLSDA plot function uses mixOmics PCA...maybe we should use vegan pca ?
  # pca.before <- mixOmics::pca(clr, ncomp = 3, scale = TRUE)
  # pca.vegan <- vegan::pca(clr, ncomp=3, scale =TRUE)
  # respondersig plot function not working...
  # respondersig_plot(pca.before, batch = dataset)

  # Show plot before batch correction
  # Could/should change this to my version of the plot function
  # PLSDAbatch::Scatter_Density(object = pca.before, batch = dataset,
  #                title = 'Before Batch Correction')

  # Show top microbe responsible for variation
  # ra.mic.name <- selectVar(pca.before, comp = 1)$name[4]
  # ra.mic_batch <- data.frame(value = clr[,ra.mic.name], batch = response)
  # PLSDAbatch::box_plot(df = ra.mic_batch, title = paste0("Top Microbe ", ra.mic.name),
  #                      x.angle = 30)

  # expect there to be collinearity, but we want to retain response differences,
  # so, okay?
  # factors.df <- data.frame(trt = response, batch = dataset)
  # rda.before <- vegan::varpart(clr, ~ trt, ~ batch,
  #                          data = factors.df, scale = TRUE)
  # rda.before$part$indfract

  # estimate the number of "response" components
  n.r <- 1
  # Iterate through values of n
  repeat {
    trt.tune <- mixOmics::plsda(X = clr,
                                Y = group,
                                ncomp = n.r)
    cumulative_expl_var.r <- sum(trt.tune$prop_expl_var$Y[seq_len(n.r)])
    if (cumulative_expl_var.r >= 1) {
      break
    }
    n.r <- n.r + 1
  }

  # estimate the number of batch components
  n.b <- 1
  repeat {
    batch.tune <- PLSDAbatch::PLSDA_batch(X = clr,
                                          Y.trt = group,
                                          ncomp.trt = n.r,
                                          Y.bat = dataset,
                                          ncomp.bat = n.b)
    cumulative_expl_var.b <- sum(batch.tune$explained_variance.bat$Y[seq_len(n.b)])
    if(cumulative_expl_var.b >= 1) {
      break
    }
    n.b <- n.b + 1
  }

  PLSDA_batch.res <- PLSDAbatch::PLSDA_batch(X = clr,
                                             Y.trt = group,
                                             ncomp.trt = n.r,
                                             Y.bat = dataset,
                                             ncomp.bat = n.b)

  PLSDA_batch <- PLSDA_batch.res$X.nobatch

  # Next try sPLSDA

  set.seed(43210)

  # if ncol is high we should use larger intervals to reduce computational time
  # will depend on taxonomic level selected
  num_features <- ncol(clr)
  test.keep <- c(
    seq(1, min(50, num_features), 1),                      # fine granularity for small # of variables
    if (num_features > 50) seq(51, min(200, num_features), 5) else NULL,  # moderate granularity
    if (num_features > 200) seq(201, min(500, num_features), 10) else NULL, # coarser granularity
    if (num_features > 500) seq(501, num_features, 20) else NULL          # coarsest granularity
  )

  # note ncomp should not exceed the number of levels in response
  # could use nlevels(response)-1 and then find ideal but doesn't
  # seem to matter, optimal ncomp is always 1
  # BUT if end goal is get distance from R centroid in 2D space,
  # we should set ncomp = 2 ... right?

  # get optimal ncomp
  # trt.tune.s <- tune.splsda(X = clr,
  #                           Y = response,
  #                           ncomp = nlevels(response)-1,
  #                           test.keepX = test.keep,
  #                           validation = 'Mfold',
  #                           folds = 5,
  #                           nrepeat = 10)
  # n.rs <- trt.tune.s$choice.ncomp$ncomp

  n.rs <- 2
  # estimate the number of variables to select per treatment component
  # ncomp = 2, since we are interested in representing in 2D space
  trt.tune.s <- mixOmics::tune.splsda(X = clr,
                                      Y = group,
                                      ncomp = n.rs,
                                      test.keepX = test.keep,
                                      validation = 'Mfold',
                                      folds = 5,
                                      nrepeat = 10)

  keepX <- as.numeric(trt.tune.s$choice.keepX)

  # estimate the number of batch components
  n.bs <- 1
  repeat {
    batch.tune.s <- PLSDAbatch::PLSDA_batch(X = clr,
                                            Y.trt = group,
                                            ncomp.trt = n.rs,
                                            keepX.trt = keepX,
                                            Y.bat = dataset,
                                            ncomp.bat = n.bs)
    cumulative_expl_var.bs <- sum(batch.tune.s$explained_variance.bat$Y[seq_len(n.bs)])
    if(cumulative_expl_var.bs >= 1) {
      break
    }
    n.bs <- n.bs + 1
  }

  sPLSDA_batch.res <- PLSDAbatch::PLSDA_batch(X = clr,
                                              Y.trt = group,
                                              Y.bat = dataset,
                                              ncomp.trt = n.rs,
                                              keepX.trt = keepX,
                                              ncomp.bat = n.bs)
  sPLSDA_batch <- sPLSDA_batch.res$X.nobatch

  # visualize
  pca.before <- mixOmics::pca(comb.tab, ncomp = 3, scale = TRUE)
  pca.log <- mixOmics::pca(clr, ncomp = 3, scale = TRUE)
  pca.PLSDA_batch <- mixOmics::pca(PLSDA_batch, ncomp = 3, scale = TRUE)
  pca.sPLSDA_batch <- mixOmics::pca(sPLSDA_batch, ncomp = 3, scale = TRUE)

  grid.plot <- gridExtra::grid.arrange(PLSDAbatch::Scatter_Density(object = pca.before,
                                                                   batch = dataset,
                                                                   title = "Before Correction"),
                                       PLSDAbatch::Scatter_Density(object = pca.log,
                                                                   batch = dataset,
                                                                   title = 'Log-transformed'),
                                       PLSDAbatch::Scatter_Density(object = pca.PLSDA_batch,
                                                                   batch = dataset,
                                                                   title = 'PLSDA-batch'),
                                       PLSDAbatch::Scatter_Density(object = pca.sPLSDA_batch,
                                                                   batch = dataset,
                                                                   title = 'sPLSDA-batch'),
                                       ncol = 2)
  # ScatterDensity doens't return proper ggplot object
  # Can switch this to save once we switch to homemade plotting function
  # ggsave(grid.plot, "respondersig-batch-correct-PCA.png", height = 12, width = 12)

  # return all versions
  obs <- structure(
    list(
      Group = group,
      Dataset =  dataset,
      Clinical = full_meta,
      Uncorrected = comb.tab,
      Log.transformed = as.data.frame(clr),
      PLSDA = as.data.frame(PLSDA_batch),
      sPLSDA = as.data.frame(sPLSDA_batch)
    ),
    class = "respondersigInput",
    label = "Respondersig Input"
  )
  return(obs)
}
