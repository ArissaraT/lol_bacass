// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process SEQKIT {
    tag "$meta.id"
    label 'process_low'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? 'bioconda::seqkit==2.9.0--h9ee0642_0' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "quay.io/biocontainers/seqkit:2.9.0--h9ee0642_0"
    } else {
        container "quay.io/biocontainers/seqkit:2.9.0--h9ee0642_0"
    }

    input:
    tuple val(meta), path(ontfile)

    output:
    tuple val(meta), path("*.stats.txt")        , emit: multiqc
    path  "*.version.txt"                       , emit: version

    script:
    def software = getSoftwareName(task.process)
    def fname = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    """
    seqkit stats -T -b --threads $task.cpus --all $ontfile > ${fname}.${software}.stats.txt

    echo seqkit 2.9.0--h9ee0642_0 > ${software}.version.txt
    """   
}