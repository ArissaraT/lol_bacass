// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process FLYE {
    tag "$meta.id"
    // label 'process_cpu'
    // label 'process_long'
    label 'process_high_cpu'
    label 'process_high_memory'
    label 'error_retry'
    
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? 'bioconda::flye=2.9.2=py39h6935b12_0' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/flye:2.9.2--py39h6935b12_0"
    } else {
        container "quay.io/biocontainers/flye:2.9.2--py39h6935b12_0"
    }

    input:
    tuple val(meta), file(reads), file(longreads)

    output:
    tuple val(meta), path('*assembly.*')          , emit: reads
    tuple val(meta), path("*.flye.assembly.fasta"), emit: assembly
    // tuple val(meta), path(reads), path("${prefix}.flye.assembly.fasta"), emit: flyhybrid
    tuple val(meta), path('*.flye.assembly.gfa'), emit: gfa
    path  '*.version.txt'                  , emit: version

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    input_reads = "--nano-hq $longreads"

    """
    flye \\
        --threads $task.cpus \\
        $options.args \\
        $input_reads \\
        --out-dir ./

    mv assembly.fasta ${prefix}.flye.assembly.fasta
    mv assembly_graph.gfa ${prefix}.flye.assembly.gfa
    mv flye.log ${prefix}.flye.assembly.log
    mv assembly_info.txt ${prefix}.flye.assembly_info.log

    echo \$(flye --version 2>&1) > ${software}.version.txt
    """
}
