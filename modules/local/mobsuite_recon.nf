// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process MOBSUITE_RECON {
    tag "$meta.id"
    label 'process_medium'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? "mob_suite=3.1.5" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/mob_suite:3.1.5--pyhdfd78af_0"
    } else {
        container "quay.io/biocontainers/mob_suite:3.1.5--pyhdfd78af_0"
    }

    input:
    tuple val(meta), path(fasta)
    path db

    output:
    tuple val(meta), path("*.*")   , emit: reads
    tuple val(meta), path("*.chromosome.fasta")  , emit: chromosome
    tuple val(meta), path("*.plasmid_*.fasta")   , emit: plasmids        , optional: true
    path "*.version.txt"                         , emit: version

    when:
    task.ext.when == null || task.ext.when

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    """
    mob_recon \\
        --infile $fasta \\
        --num_threads $task.cpus \\
        --outdir results \\
        --sample_id $prefix \\
        -d $db

    for f in results/*; do mv \$f $prefix.\$(basename \$f); done
    rm -r results

    echo \$(mob_recon --version 2>&1) | sed 's/^.*mob_recon //; s/ .*\$//' > "${software}.version.txt"

    """
}
