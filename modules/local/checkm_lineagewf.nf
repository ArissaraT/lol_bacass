// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process CHECKM_LINEAGEWF {
    tag "$meta.id"
    label 'process_medium'
    label 'process_high'
    maxForks 4
    maxRetries 5
    
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? "bioconda::checkm-genome=1.2.1" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/checkm-genome:1.2.1--pyhdfd78af_0"
    } else {
        container "quay.io/biocontainers/checkm-genome:1.2.1--pyhdfd78af_0"
    }

    input:
    tuple val(meta), path(fasta, stageAs: "input_bins/*")
    val fasta_ext
    path db

    output:
    tuple val(meta), path("*.lineage.ms")       , emit: marker_file
    tuple val(meta), path("*.checkm.tsv")       , emit: checkm_tsv
    path "*version.txt"                         , emit: version

    when:
    task.ext.when == null || task.ext.when

    script:
    def software  = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    checkm_db = db ? "export CHECKM_DATA_PATH=${db}" : ""

    """
    $checkm_db

    checkm \\
        lineage_wf \\
        -t $task.cpus \\
        -f ${prefix}.checkm.tsv \\
        --tab_table \\
        --pplacer_threads $task.cpus \\
        -x $fasta_ext \\
        input_bins/ \\
        $prefix

    cp ${prefix}/lineage.ms ${prefix}.lineage.ms

    checkm | grep '...:::' | sed 's/.*CheckM v//;s/ .*//' > "${software}.version.txt"
    """
}
