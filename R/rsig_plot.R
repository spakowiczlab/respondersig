
#' Plot a respondersig object as PCA with batch and response overlays
#'
#' This function creates a PCA plot from a \code{respondersig} rsig.ob using
#' components derived from mixOmics. It overlays batch and response group
#' information, adds confidence ellipses, and optionally includes top and right
#' density plots. The function supports multiple versions of batch correction.
#'
#' @param rsig.ob A \code{respondersig} object (named list) containing:
#'   \describe{
#'     \item{Dataset}{A character vector specifying the dataset label for each sample
#'       (e.g., "Experimental", "Reference").}
#'     \item{Group}{A factor or character vector specifying the primary grouping
#'       variable (e.g., responder vs. non-responder).}
#'     \item{Clinical}{A data frame containing other clinical or metadata variables.}
#'     \item{Uncorrected}{A data frame with samples as rows and features as columns,
#'       representing the uncorrected data.}
#'     \item{Log.transformed}{(Optional) A data frame representing log-transformed data.}
#'     \item{PLSDA}{(Optional) A data frame representing PLS-DA transformed data.}
#'     \item{sPLSDA}{(Optional) A data frame representing sparse PLS-DA transformed data.}
#'   }
#' @param batch.correction A character string specifying which batch correction to
#'   use as input to the plot.Must be one of \code{"Uncorrected"}, \code{"Log.transformed"},
#'   \code{"PLSDA"}, or \code{"sPLSDA"} (default is \code{"Uncorrected"}).
#' @param batch A character or factor vector specifying the batch assignment
#'   for each sample. Must match the length of samples in \code{rsig.ob} Optional.
#' @param resp A character or factor vector specifying the response group
#'   (e.g., responder vs non-responder) for each sample. Optional.
#' @param hull A character or factor vector used to draw group-wise confidence
#'   ellipses. Optional.
#' @param xlim A numeric vector of length 2 to specify the x-axis limits
#'   for the main PCA plot. Optional.
#' @param ylim A numeric vector of length 2 to specify the y-axis limits
#'   for the main PCA plot. Optional.
#' @param color.set A vector of colors to manually assign to response groups.
#'   If \code{NULL}, a default palette is used.
#' @param batch.legend.title A character string for the legend title of the batch variable.
#'   Default is \code{"Batch"}.
#' @param resp.legend.title A character string for the legend title of the response variable.
#'   Default is \code{"Response"}.
#' @param density.lwd A numeric value controlling the line width of the density plots.
#'   Default is \code{0.2}.
#' @param title A character string used as the plot title above the top density plot.
#'   Default is \code{NULL}.
#' @param title.cex A numeric value controlling the size of the plot title text.
#'   Default is \code{1.5}.
#' @param legend.cex A numeric value controlling the size of the legend text.
#'   Default is \code{0.7}.
#' @param legend.title.cex A numeric value controlling the size of the legend title text.
#'   Default is \code{0.75}.
#'
#' @import tidyverse mixOmics ggplot2
#' @importFrom gridExtra grid.arrange
#' @importFrom cowplot get_legend
#' @importFrom grid grid.rect gpar
#'
#' @return A ggplot2-based PCA plot with optional density plots and group ellipses.
#' @export
rsig_plot <- function(rsig.ob, batch.correction = "Uncorrected",
                              batch = NULL, resp = NULL, hull = NULL,
                              xlim = NULL, ylim = NULL,
                              color.set = NULL,
                              batch.legend.title = 'Batch',
                              resp.legend.title = 'Response',
                              density.lwd = 0.2,
                              title = NULL, title.cex = 1.5,
                              legend.cex = 0.7, legend.title.cex = 0.75){

  # # check input values and return error if not valid
  # if (!batch %in% c("Uncorrected", "Log.transformed", "PLSDA", "sPLSDA")) {
  #   stop("'met.version' argument must be one of: 'Metaphlan3','Metaphlan4'")
  # }
  if (!batch.correction %in% names(rsig.ob)) {
    stop(paste0("'", batch.correction, "' not found in rsig.ob. ",
                "Valid options are: ", paste(names(rsig.ob)[!(names(rsig.ob) %in% c('Dataset','Group','Clinical'))], collapse = ', ')))
  }

  pca <- mixOmics::pca(rsig.ob[[batch.correction]], ncomp = 3, scale = TRUE)
  data <- as.data.frame(pca[['variates']][['X']])
  expl.var <- pca[['prop_expl_var']][['X']]

  # rename columns for plotting
  names(data)[1:3] <- c("PC1", "PC2", "PC3")

  if(is.null(batch)){batch <- rsig.ob[["Dataset"]]}else{batch <- as.factor(batch)}
  if(is.null(resp)){resp <- rsig.ob[["Group"]]}else{resp <- as.factor(resp)}
  if(is.null(hull)){hull <- rsig.ob[["Group"]]}else{hull <- as.factor(hull)}

  # # Then attach these to your data
  data$batch <- batch
  data$resp <- resp
  data$hull <- hull

  # if (!is.null(batch)) batch <- as.factor(batch)
  # if (!is.null(resp)) resp <- as.factor(resp)
  # if (!is.null(hull)) hull <- as.factor(hull)
  #
  # # Then attach these to your data
  # data$batch <- batch
  # data$resp <- resp
  # data$hull <- hull

  # color set
  if(is.null(color.set)){
    color.set <- c("#3B9AB2", "#E69F00", "#CC6677", "#F21A00", "#EBCC2A","#999933","#009E73")
    #color.set <- color.mixo(seq_len(10))
    #color.set <- c('#D55E00','#999999', "red3", '#388ECC', '#F0E442', "purple4", "purple4", "burlywood3")
  }else{
    color.set <- color.set
  }

  # main plot
  pMain <- ggplot(data = data, aes(x = data[ ,1], y = data[ ,2],
                                   color = resp)) +
    geom_point(aes(shape = batch)) +
    xlab(paste0('PC1: ', round(as.numeric(expl.var[1])*100),
                '% expl.var')) +
    ylab(paste0('PC2: ', round(as.numeric(expl.var[2])*100),
                '% expl.var')) +
    scale_shape_manual(values = c(0, 1, 2, 6, 4, 19)) +
    scale_color_manual(values = color.set) +
    stat_ellipse(
      data = subset(data, !is.na(hull)),      # only non-NA hulls
      aes(x = PC1, y = PC2, group = hull, color = hull),
      size = 0.2
    ) +
    theme_bw() +
    labs(colour = resp.legend.title, shape = batch.legend.title) +
    scale_x_continuous(limits = xlim) +
    scale_y_continuous(limits = ylim) +
    theme(legend.position = 'right', legend.box = 'horizontal',
          legend.direction = 'vertical',
          legend.key.height = unit(0.2, 'cm'),
          legend.key.width = unit(0.1, 'cm'),
          legend.title = element_text(size = rel(legend.title.cex)),
          legend.spacing.x = unit(0.1, 'cm'),
          legend.spacing.y = unit(0.1, 'cm'),
          legend.text = element_text(size = rel(legend.cex)))

  xlim.update <- layer_scales(pMain)$x$get_limits()
  ylim.update <- layer_scales(pMain)$y$get_limits()

  # top density plot
  pTop <- ggplot(data = data, aes(x = data[ ,1], fill = resp,
                                  linetype = batch)) +
    geom_density(linewidth = density.lwd, alpha = 0.5) +
    ylab('Density') +
    theme(axis.title.x = element_blank(),
          axis.title.y = element_text(size = rel(0.8)),
          plot.title = element_text(hjust = 0.5, size = rel(title.cex)),
          axis.line = element_blank(), axis.text = element_blank(),
          axis.ticks = element_blank(),
          panel.background = element_blank(), legend.position = 'none') +
    scale_fill_manual(values = color.set) +
    scale_x_continuous(limits = xlim.update) + labs(title = title)

  # right density plot
  pRight <- ggplot(data = data, aes(x = data[ ,2],
                                    fill = resp, linetype = batch)) +
    geom_density(linewidth = density.lwd, alpha = 0.5) +
    coord_flip() +
    ylab('Density') +
    theme(axis.title.x = element_text(size = rel(0.8)),
          axis.title.y = element_blank(), axis.line = element_blank(),
          axis.text = element_blank(), axis.ticks = element_blank(),
          panel.background = element_blank(), legend.position = 'none') +
    scale_fill_manual(values = color.set) +
    scale_x_continuous(limits = ylim.update)

  if(is.null(batch) && is.null(resp)){legend <-
    grid.rect(gp = gpar(col="white"))}else{
      legend <- get_legend(pMain)
    }

  grid.arrange(pTop, legend, pMain + theme(legend.position = 'none'),
               pRight, ncol = 2, nrow = 2,
               widths = c(3, 1), heights = c(1, 3))

}
