// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process POLCA {
    tag "$meta.id"
    label 'process_medium'
    label 'process_high'
    label 'process_long'
    label 'process_high_memory'
    label 'error_retry'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? 'bioconda::masurca==4.1.0--pl5321hb5bd705_1' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/masurca:4.1.0--pl5321hb5bd705_1"
    } else {
        container "quay.io/biocontainers/masurca:4.1.0--pl5321hb5bd705_1"
    }

    input:
    tuple val(meta), path(reads), file(assembly)

    output:
    tuple val(meta), path("*.polca.polished.fasta") , emit: polished
    path  '*.version.txt'                       , emit: version

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    """
    polca_mod.sh -a ${assembly} -r '${reads[0]} ${reads[1]}' -t ${task.cpus} -m 16G
    mv *.PolcaCorrected.fa ${prefix}.polca.polished.fasta
    echo \$(masurca --version 2>&1) | sed 's/^.* version //' > ${software}.version.txt
    """
}
