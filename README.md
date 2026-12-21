# Metilene 3 analysis module
Runs the metilene tool on WGBS data to predict DMRs. Used in an omnibenchmark workflow.

## Omnibenchmark
Entrypoint in `run_metilene.R`. This script parses arguments, extracts the correct input file and runs the metilene binaries. Results are post-processed into a format unified with the other analysis modules.

Debugging script:
```bash
# quick: cyberDMR data
Rscript run_metilene.R --output_dir output --name metilene --output methods.called_DMRs=data/cyberdmr_output_dmrs.bed --data data/cyberDMR_sim.tar.gz

# slower: neurons data
Rscript run_metilene.R --output_dir output --name metilene --output methods.called_DMRs=data/neurons_output_dmrs.bed --data data/neurons.tar.gz
```