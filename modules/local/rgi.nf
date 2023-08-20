// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process RGI_MAIN {
    tag "$meta.id"
    label 'process_medium'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda "bioconda::rgi=6.0.2"
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/rgi:6.0.2--pyha8f3691_0':
        'quay.io/biocontainers/rgi:6.0.2--pyha8f3691_0' }"

    input:
    tuple val(meta), path(fasta)
    path db

    output:
    tuple val(meta), path("*.json"), emit: json
    tuple val(meta), path("*.txt") , emit: tsv
    // tuple val(meta), path("temp/")  , emit: tmp
    path "*version.txt"            , emit: version

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def software  = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    """
    rgi load --card_json ${db}/card.json --local

    rgi main \\
        $args \\
        --local --clean \\
        --num_threads $task.cpus \\
        --output_file ${prefix}.card-rgi \\
        --input_sequence $fasta

    VER=\$(rgi main --version)
    DBVER=\$(cat localDB/loaded_databases.json | perl -pe 's/.*"(\\d.\\d.\\d)".*/\\1/')

    echo \$VER > rgi.version.txt
    echo \$DBVER > rgi-data.version.txt
    """
}
