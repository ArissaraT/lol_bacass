// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

    conda (params.enable_conda ? 'medaka:1.8.0' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/medaka:1.8.0--py310hb7fe8e6_0"
    } else {
        container "quay.io/biocontainers/medaka:1.8.0--py310hb7fe8e6_0"
    }
    
process MEDAKA_MODEL_CONSENSUS {

    input:
        val basecall_model

    output:
        stdout emit: consensus

    script:
    """
    ## run medaka_model_consensus
    resolve_medaka_model.py --model_tsv $projectDir/data/medaka_models.tsv --basecaller_cfg "$basecall_model" --model_type "medaka_consensus" 
    """
}
