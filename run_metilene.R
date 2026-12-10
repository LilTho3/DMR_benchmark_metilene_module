library(argparse) 
options(warn = 1)
parser <- ArgumentParser(description = "Benchmarking entrypoint")

parser$add_argument("--output_dir", "-o", dest = "output_dir", type = "character",
  help = "output directory where files will be saved", default = getwd(), required = TRUE)
  
parser$add_argument("--name", "-n", dest = "name", type = "character",
  help = "name of the module", required = TRUE)
  
parser$add_argument("--data", "-d", dest = "data", type = "character",
  help = "input data file", required = TRUE)

parser$add_argument("--output", action = "append", default = character(0),
	help = "key=path, repeatable (e.g. data.neurons=/path/file)")


# get arguments
args <- parser$parse_args()

#INPUT FILE
input_dir <- tempfile(pattern = "dataset_") #create temporary extraction directory
dir.create(input_dir)

archive_contents <- untar(
    args$data,
    list = TRUE,
    tar = Sys.which("tar")
)

print(archive_contents)

untar(tarfile = args$data,exdir = input_dir, tar = "internal") #input data is .tar.gz !!
print(list.files(
    input_dir,
    recursive = TRUE,
    full.names = TRUE,
    include.dirs = TRUE
))

#metilene_dir <- file.path(input_dir, "simulatedDMRS")
#files <- list.files(metilene_dir,pattern = "\\.metilene$", full.names = TRUE)
#data_file <- files[1]
#already includes the rest of the path file 

#data_file <- file.path(input_dir, "metilene/metilene.tsv")
#this doesn't work because the archive was set up with absolute paths so somehow when i untar it contains my whole architecture ?

#if (!file.exists(data_file)) {stop("Metilene input file not found")}


files <- list.files(
    path = input_dir,
    pattern = "^metilene\\.tsv$",
    recursive = TRUE,
    full.names = TRUE
)

if (length(files) != 1) {
    stop("Expected exactly one metilene.tsv file, found ",
         length(files))
}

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

#Run metilene 
bed_file <- file.path(output_dir, "metilene_DMRs.bed")
system2(
    command = "./metilene_v0.2-9/metilene",
    args = c("-a", group1_name, "-b", group2_name, data_file),
    stdout = bed_file
)

#Zip outputs to format expected by the master yaml 

#MAY NEED EXTRA POSTPROCESSING TO GET TO ONE FORMAT REGARDLESS OF METHOD 

system2(
    command = "gzip",
    args = c("-c", shQuote(bed_file)),
    stdout = output_file_path
)

unlink(bed_file)
unlink(input_dir, recursive = TRUE)