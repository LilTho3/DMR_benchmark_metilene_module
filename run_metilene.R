library(argparse) 
library(system2) 

parser <- ArgumentParser(description = "Benchmarking entrypoint")


parser$add_argument(
  "--output_dir", "-o",
  dest = "output_dir", type = "character",
  help = "output directory where files will be saved",
  default = getwd(), required = TRUE
)
parser$add_argument(
  "--name", "-n",
  dest = "name", type = "character",
  help = "name of the module",
  required = TRUE
)
parser$add_argument(
  "--input_dir", "-i",
  dest = "input_dir", type = "character",
  help = "input directory containing raw data",
  required = TRUE
)
parser$add_argument(
    "--output", 
    action = "append", 
    default = character(0),
    help = "key=path, repeatable (e.g. data.neurons=/path/file)"
)

# get arguments
args <- parser$parse_args()
input_dir <- args$input_dir
output_dir <- args$output_dir
name <- args$name



#Run metilene 

system2(
    command = "./metilene_v0.2-9/metilene",
    args = c("-a", "BL", "-b", "FL", input_dir),
    stdout = paste0(input_dir, "/metilene_DMRs.bed")
)