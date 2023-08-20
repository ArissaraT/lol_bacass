// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

process MINIMAP2_BAM {
    tag "$meta.id"
    label 'process_high'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda "bioconda::mulled-v2-66534bcbb7031a148b13e2ad42583020b9cd25c4==7e6194c85b2f194e301c71cdda1c002a754e8cc1-0"
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/mulled-v2-66534bcbb7031a148b13e2ad42583020b9cd25c4:1679e915ddb9d6b4abda91880c4b48857d471bd8-0' :
        'quay.io/biocontainers/mulled-v2-66534bcbb7031a148b13e2ad42583020b9cd25c4:7e6194c85b2f194e301c71cdda1c002a754e8cc1-0' }"

    input:
    tuple val(meta), path(reads), path(assembly)

    output:
    tuple val(meta), path("*.bam") , emit: bam
    path  "*version.txt"           , emit: versions

    script:
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    def software    = getSoftwareName(task.process)

    """

    minimap2 -t ${task.cpus} --secondary=no -ax map-ont $assembly $reads | samtools view -Sb -F1028 | samtools sort -T tmp.sort -o aln.bam
    minimap2 --version | sed 's/.* //' > ${software}.version.txt

    """
}
