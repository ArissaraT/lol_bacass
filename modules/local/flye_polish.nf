// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process FLYE_POLISH {
    tag "$meta.id"
    label 'process_high'
    label 'process_long'
    label 'process_high_memory'
    label 'error_retry'

    conda (params.enable_conda ? 'bioconda::flye=2.9.2=py39h6935b12_0' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/flye:2.9.2--py39h6935b12_0"
    } else {
        container "quay.io/biocontainers/flye:2.9.2--py39h6935b12_0"
    }

    input:
    tuple val(meta), file(assembly), val(reads), file(longreads)

    output:
    tuple val(meta), val(reads), path("${prefix}.flye.polished.fasta") , emit: assembly
    path  '*.version.txt'                     , emit: version

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    """
    flye -i 2 --polish-target ${assembly} --nano-hq "${longreads}" -t "${task.cpus}" --out-dir ./

    mv polished_2.fasta ${prefix}.flye.polished.fasta

    echo \$(flye --version 2>&1) > ${software}.version.txt
    """
}
