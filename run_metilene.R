library(argparse) 
options(warn = 1)

# postprocessing function
postprocess_metilene <- function(input_file, output_file) {
    # Read the bed file
    df <- read.delim(
        input_file,
        sep = "\t",
        header = TRUE,
        check.names = FALSE
    )
	
	#Columns natively exported by metilene: 
	#chr <tab> start <tab> stop <tab> q-value <tab> mean difference: mean g1 - mean g2 <tab> #CpGs <tab> p (MWU) <tab> p (2D KS) <tab> mean g1 <tab> mean g2
    #OG NAMING 
    colnames(df) <- c("chr", "start", "stop", "q_value", "mean_diff", "nb_CpGs", "p_MWU", "p_2D_KS", "mean_g1", "mean_g2")

    #RENAMING
    colnames(df) <- c("chr", "start", "end", "q_value", "delta", "numC", "p_MWU", "p_2D_KS", "mean_Meth1", "mean_Meth2")

    #SHUFFLING
    df <- df[, c("chr", "start", "end", "numC",  "mean_Meth1", "mean_Meth2", "delta",
     "q_value", "p_MWU", "p_2D_KS")]

    #is the q-value what we want in terms of adjusted p-value ??? "Single CpGs are not tested using the 2D KS-test. Here, q-values are (per default) Bonferroni adjusted and based on MWU-test p-values."

    # Save as a BED file
    write.table(
        df,
        file = output_file,
        sep = "\t",
        row.names = FALSE,
        col.names = TRUE,
        quote = FALSE
    )
}

# parse args received from omnibench
parser <- ArgumentParser(description = "Benchmarking entrypoint")
parser$add_argument("--output_dir", "-o", dest = "output_dir", type = "character",
  help = "output directory where files will be saved", default = getwd(), required = TRUE)  
parser$add_argument("--name", "-n", dest = "name", type = "character",
  help = "name of the module", required = TRUE)
parser$add_argument("--data", "-d", dest = "data", type = "character",
  help = "input data file", required = TRUE)
parser$add_argument("--output", action = "append", default = character(0),
	help = "key=path, repeatable (e.g. data.neurons=/path/file)")

args <- parser$parse_args()

#INPUT FILE
input_dir <- tempfile(pattern = "dataset_") #create temporary extraction directory
dir.create(input_dir)

untar(tarfile = args$data,exdir = input_dir, tar = "internal") #input data is .tar.gz !!
print(list.files(input_dir, recursive = TRUE, full.names = TRUE, include.dirs = TRUE)) #for debugging 

#Recursively look for the 'metilene' directory inside the archive (avoid issues with unzipping that includes a big 'neurons' directory at the root) 
# Find all extracted directories
dirs <- list.dirs(path = input_dir, recursive = TRUE, full.names = TRUE)

# Select the metilene directory
metilene_dir <- dirs[basename(dirs) == "metilene"]
if (length(metilene_dir) != 1) {stop("Expected exactly one metilene directory, found ",length(metilene_dir))}

# Retrieve files inside the directory
files <- list.files(path = metilene_dir, full.names = TRUE)
files <- files[basename(files) == "metilene.tsv"]

if (length(files) != 1) {
    stop("Expected exactly one metilene.tsv file in the metilene directory, found ",length(files))}

data_file <- files[1]


#GROUP NAMES
header <- strsplit(readLines(data_file, n = 1), "\t")[[1]]
samples <- header[-c(1, 2)]
groups <- unique(sub("[0-9]+$", "", samples))

group1_name <- groups[1]
group2_name <- groups[2]

#OUTPUT PATH
#Because args$output currentlt looks like yamloutputid_actualpath 
output_file_path <- sub("^methods\\.called_DMRs=","",unlist(args$output))
output_dir <- dirname(output_file_path) #we overwrite the above --outputdir just to make sure we store things in the same location 

# Determine which metilene binary to use based on the platform
platform <- Sys.info()
metilene_binary <- if (
    platform[["sysname"]] == "Linux" &&
        platform[["machine"]] == "x86_64"
) {
    "metilene.x" 
} else if (
    platform[["sysname"]] == "Darwin" &&
        platform[["machine"]] == "arm64"
) {
    "metilene"
} else {
    stop(
        "No metilene binary configured for ",
        platform[["sysname"]],
        " ",
        platform[["machine"]]
    )
}

# Run metilene
metil_out_file <- file.path(output_dir, "metilene_DMRs.bed")
system2(
    command = file.path("metilene_v0.2-9", metilene_binary),
    args = c("-a", group1_name, "-b", group2_name, data_file),
    stdout = metil_out_file
)

# Postprocess format, outputs in metil_out_file in output directory
postprocess_metilene(
    input_file = metil_out_file,
    output_file = output_file_path
)

unlink(input_dir, recursive = TRUE)
