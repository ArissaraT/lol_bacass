// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process CREATE_PATHOGENWATCH_METADATA {
    tag "$meta.id"
    label 'process_low'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? 'conda-forge::sed=4.7' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/ubuntu:20.04"
    } else {
        container "quay.io/biocontainers/ubuntu:20.04"
    }

    input:
    tuple val(meta), path(polished_fasta)
    path(header)

    output:
    tuple val(meta), path(polished_fasta)  , emit: genome
    tuple val(meta), path("*.csv")         , emit: meta_data
    path  "*.version.txt"                  , emit: version

    script:
    // def software = getSoftwareName(task.process)
    """
    ## meta data for a single FASTA file
    cat $header > pathogenwatch-metadata.csv
    echo -e "${meta.id},${polished_fasta.name},,,,,,,,,,,," >> pathogenwatch-metadata.csv
    echo \$(echo \$(sed --version 2>&1) | sed 's/^.*GNU sed) //; s/ .*\$//') > sed.version.txt
    """
}
