// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

process KRAKEN2_DB_PREPARATION {
    publishDir "${db}", mode: 'copy', overwrite: true
    tag "${db.simpleName}"
    label 'process_low'

    conda (params.enable_conda ? "conda-forge::sed=4.7" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://containers.biocontainers.pro/s3/SingImgsRepo/biocontainers/v1.2.0_cv1/biocontainers_v1.2.0_cv1.img"
    } else {
        container "biocontainers/biocontainers:v1.2.0_cv1"
    }

    input:
    path db
    path kraken2db

    output:
    path("kraken2_db")

    script:
    """
    mkdir db_tmp
    tar -xzf "${kraken2db}" -C db_tmp
    mkdir kraken2_db
    mv `find db_tmp/ -name "*.k2d"` kraken2_db/
    """
}

process KRAKEN2_DB_LOAD {
    tag "${db.simpleName}"
    label 'process_low'

    input:
    path db

    output:
    tuple val("${db.simpleName}"), path("kraken2_db"), emit: db

    script:
    """

    """
}
