// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process POLYPOLISH {
    tag "$meta.id"
    label 'process_medium'
    label 'process_high'
    label 'process_long'
    label 'process_high_memory'
    label 'error_retry'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? 'bioconda::polypolish==0.5.0--h87f3376_3' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/polypolish:0.5.0--h87f3376_3"
    } else {
        container "quay.io/biocontainers/polypolish:0.5.0--h87f3376_3"
    }

    input:
    tuple val(meta), path(reads), file(assembly)

    output:
    tuple val(meta), path("*.polypolish.polished.fasta") , emit: polished
    path  '*.version.txt'                       , emit: version

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    """
    polypolish_insert_filter.py --in1 ${reads[0]} --in2 ${reads[1]} --out1 filtered_1.sam --out2 filtered_2.sam
    polypolish ${assembly} filtered_1.sam filtered_2.sam | sed 's/_polypolish//g' > ${prefix}.polypolish.polished.fasta
    polypolish --version | cut -f2 -d" " > ${software}.version.txt

    """
}
