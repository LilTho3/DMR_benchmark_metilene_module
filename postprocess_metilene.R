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