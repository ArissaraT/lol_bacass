// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

process FASTP {
    tag "$meta.id"
    label 'process_cpu'
    maxRetries 3
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? "fastp=0.23.2=h5f740d0_3" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/fastp:0.23.2--h5f740d0_3"
    } else {
        container "quay.io/biocontainers/fastp:0.23.2--h5f740d0_3"
    }

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("*_clean_R{1,2}.fastq.gz")  , emit: reads
    path("fastp.json")                                , emit: log
    path "*.version.txt"                              , emit: version

    script:
    def software    = getSoftwareName(task.process)
    """
    fastp --thread ${task.cpus} -l 50 -M 30 -f 7 --cut_tail -i ${reads[0]} -I ${reads[1]} -o ${meta.id}_clean_R1.fastq.gz -O ${meta.id}_clean_R2.fastq.gz

    echo \$(fastp --version 2>&1) | cut -f2 -d" " > ${software}.version.txt
    """
}
