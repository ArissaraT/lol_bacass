// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process MEDAKA {
    tag "$meta.id"
    label 'process_high'
    label 'process_long'
    label 'process_high_memory'
    label 'error_retry'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? 'medaka:2.1.0' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/medaka:2.1.0--py38ha0c3a46_0"
    } else {
        container "quay.io/biocontainers/medaka:2.1.0--py38ha0c3a46_0"
    }

    input:
    tuple val(meta), file(assembly), val(reads), file(longreads), file(basecaller_cfg), file(consensus_model)

    output:
    tuple val(meta), path("*.medaka.polished.fasta"), emit: polished
    path  '*.version.txt'                           , emit: version

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}" 
    def consensus_model_args =  ""
    // def download_model = basecaller_cfg ? "medaka tools download_models --models ${basecaller_cfg}": ""
    if (basecaller_cfg) {
        consensus_model_args = "-m $basecaller_cfg"
    } else if (consensus_model) {
        consensus_model_args = "-m $consensus_model"
    } 
    if (basecaller_cfg && consensus_model) {
        error "Two models are specified: $basecaller_cfg and $consensus_model, please specify one of them"
    }
    """
    medaka_consensus ${options.args} \
        -i ${longreads} \
        -d ${assembly} \
        -o medaka_consensus \
        -t ${task.cpus} \
        --bacteria \
        $consensus_model_args

    mv medaka_consensus/consensus.fasta ${prefix}.medaka.polished.fasta

    echo \$(medaka --version 2>&1) | sed -e 's/medaka //g' > ${software}.version.txt
    """
}
