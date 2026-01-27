#Load data from OSC using path from gpmtg
#For now, only loading the baseline .csv files with "humann" in the name

#Data in PRJEB22893 directory
PRJEB22893 <- "/fs/ess/PAS1695/projects/respondersig/data/PRJEB22893"
PRJEB22893_files <- list.files(PRJEB22893, pattern = "\\.csv$", full.names = TRUE)
PRJEB22893_humann <- read.csv(PRJEB22893_files[1])

#Data in PRJNA397906
PRJNA397906 <- "/fs/ess/PAS1695/projects/respondersig/data/PRJNA397906"
PRJNA397906_files <- list.files(PRJNA397906, pattern = "\\.csv$", full.names = TRUE)
PRJNA397906_humann <- read.csv(PRJNA397906_files[2]) #Using baseline, change to 1 for post

#Data in PRJNA399742
PRJNA399742 <- "/fs/ess/PAS1695/projects/respondersig/data/PRJNA399742"
PRJNA399742_files <- list.files(PRJNA399742, pattern = "\\.csv$", full.names = TRUE)
PRJNA399742_humann <- read.csv(PRJNA399742_files[1])

#Data in PRJNA762360
PRJNA762360 <- "/fs/ess/PAS1695/projects/respondersig/data/PRJNA762360"
PRJNA762360_files <- list.files(PRJNA762360, pattern = "\\.csv$", full.names = TRUE)
PRJNA762360_humann <- read.csv(PRJNA762360_files[1])

#Data in PRJNA541981
PRJNA541981 <- "/fs/ess/PAS1695/projects/respondersig/data/PRJNA541981"
PRJNA541981_files <- list.files(PRJNA541981, pattern = "\\.csv$", full.names = TRUE)
PRJNA541981_humann <- read.csv(PRJNA541981_files[2]) #Using baseline, change to 1 for post



# Try and combine data into a matrix
all_humann_respondersig <- list(PRJEB22893_humann, PRJNA397906_humann, PRJNA399742_humann, PRJNA762360_humann,PRJNA541981_humann)


# Combine all data
combined_data <- do.call(rbind, all_humann_respondersig)

# Check it
head(combined_data)
colnames(combined_data)
dim(combined_data)  #595,739 by 3

# Convert to wide matrix format (samples as columns)
pathway_matrix <- reshape(combined_data,
                          idvar = "Pathway",
                          timevar = "sample",
                          direction = "wide")

# View result
head(pathway_matrix)
dim(pathway_matrix)
