// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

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
