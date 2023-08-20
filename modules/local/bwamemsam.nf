// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

process BWAMEM_SAM {
    tag "$meta.id"
    label 'process_medium'
    label 'process_high'
    
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda "bioconda::bwa==0.7.17--he4a0461_11"
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/bwa:0.7.17--he4a0461_11' :
        'quay.io/biocontainers/bwa:0.7.17--he4a0461_11' }"

    input:
    tuple val(meta), path(reads), path(assembly)

    output:
    tuple val(meta), path("*alignments_{1,2}.sam"), path(assembly) , emit: sam
    path  "*version.txt"           , emit: versions

    script:
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    def software    = getSoftwareName(task.process)

    """

    bwa index ${assembly}
    bwa mem -t ${task.cpus} -a ${assembly} ${reads[0]} > ${prefix}.alignments_1.sam
    bwa mem -t ${task.cpus} -a ${assembly} ${reads[1]} > ${prefix}.alignments_2.sam
    echo \$(bwa 2>&1) | sed 's/^.* Version: //; s/ .*\$//' > ${software}.version.txt

    """
}
