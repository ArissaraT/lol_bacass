// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)


process CHECKM_DB_LOAD {
    tag "${db.simpleName}"
    label 'process_low'

    input:
    path db

    output:
    tuple val("${db.simpleName}"), path("checkm_db"), emit: db

    script:
    """

    """
}
