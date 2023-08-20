// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process BEDTOOLS_GENOMECOV {
    tag "$meta.id"
    label 'process_medium'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }


    conda (params.enable_conda ? 'bioconda::bedtools=2.31.0' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/bedtools:2.31.0--hf5e1c6e_2"
    } else {
        container "quay.io/biocontainers/bedtools:2.31.0--hf5e1c6e_2"
    }

    input:
    tuple val(meta),  path(bam)

    output:
    tuple val(meta), path('*.long_reads.depth.txt')    , emit: global_txt
    path  "version.txt"                                , emit: versions

    script:
    def software = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    """
    
    samtools depth -G 1284 $bam -o ${prefix}.long_reads.depth.bdg
    echo $(samtools --version 2>&1) | sed 's/^.*samtools //; s/Using.*$//' "${software}.version.txt"
    """

}
