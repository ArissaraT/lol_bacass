// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

process PROKKA {
    tag "$meta.id"
    label 'process_low'
    label 'process_medium'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? "bioconda::prokka=1.14.6" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/prokka:1.14.6--pl526_0"
    } else {
        container "quay.io/biocontainers/prokka:1.14.6--pl526_0"
    }

    input:
    tuple val(meta), path(fasta)
    path proteins
    path prodigal_tf

    output:
    tuple val(meta), path("*.prokka.*"), emit: reads
    tuple val(meta), path("*.prokka.fna"), emit: genome

    path "*.version.txt", emit: version

    script:
    def software = getSoftwareName(task.process)
    prefix   = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    def proteins_opt = proteins ? "--proteins ${proteins[0]}" : ""
    def prodigal_opt = prodigal_tf ? "--prodigaltf ${prodigal_tf[0]}" : ""
    """
    prokka \\
        $options.args \\
        --cpus $task.cpus \\
        --prefix $prefix \\
        $proteins_opt \\
        $prodigal_tf \\
        $fasta

    mv ${prefix}/* .
    rm -r ${prefix}
    mv ${prefix}.err ${prefix}.prokka.err
    mv ${prefix}.faa ${prefix}.prokka.faa
    mv ${prefix}.ffn ${prefix}.prokka.ffn
    mv ${prefix}.fna ${prefix}.prokka.fna
    mv ${prefix}.fsa ${prefix}.prokka.fsa
    mv ${prefix}.gbk ${prefix}.prokka.gbk
    mv ${prefix}.gff ${prefix}.prokka.gff
    mv ${prefix}.log ${prefix}.prokka.log
    mv ${prefix}.sqn ${prefix}.prokka.sqn
    mv ${prefix}.tbl ${prefix}.prokka.tbl
    mv ${prefix}.tsv ${prefix}.prokka.tsv
    mv ${prefix}.txt ${prefix}.prokka.txt

    echo \$(prokka --version 2>&1) | sed 's/^.*prokka //' > ${software}.version.txt
    """
}
