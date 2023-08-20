// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process FILTLONG_HYBRID {
    tag "$meta.id"
    label 'process_low'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? "bioconda::filtlong=0.2.1" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/filtlong:0.2.1--h9a82719_0"
    } else {
        container "quay.io/biocontainers/filtlong:0.2.1--h9a82719_0"
    }

    input:
    tuple val(meta), path(shortreads), path(longreads)

    output:
    tuple val(meta), path("*.filtlong.fastq.gz"), emit: reads
    tuple val(meta), path("*.log")              , emit: log
    path "*.version.txt"                       , emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def software    = getSoftwareName(task.process)
    def args = task.ext.args ?: ''
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    def short_reads = !shortreads ? "" : meta.single_end ? "-1 $shortreads" : "-1 ${shortreads[0]} -2 ${shortreads[1]}"
    """

    filtlong \\
        $short_reads \\
        $options.args \\
        $longreads \\
        2> ${prefix}.filtlong.log \\
        | gzip -n > ${prefix}.filtlong.fastq.gz

    filtlong --version | sed -e "s/Filtlong //g" > ${software}.version.txt
    """
}
