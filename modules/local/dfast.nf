// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

process DFAST {
    tag "$meta.id"
    label 'process_medium'
    label 'process_high'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? "dfast=1.2.14" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/dfast:1.2.14--h2e03b76_0"
    } else {
        container "quay.io/biocontainers/dfast:1.2.14--h2e03b76_0"
    }

    input:
    tuple val(meta), path(fasta)
    file (config)

    output:
    tuple val(meta), path("*.dfast.*")  , emit: reads
    tuple val(meta), path("*.dfast.fna"), emit: genome
    path "*.version.txt"                , emit: version

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    """
    dfast_file_downloader.py --protein dfast --dbroot . --use_original_name
    dfast --genome ${fasta} --config $config --cpu ${task.cpus}
    # rename to sampleid
    mv RESULT_TEST/* .
    rm -r RESULT_TEST
    mv genome.embl "${prefix}.dfast.embl"
    mv genome.gbk "${prefix}.dfast.gbk"
    mv genome.fna "${prefix}.dfast.fna"
    mv genome.gff "${prefix}.dfast.gff"
    mv cds.fna "${prefix}.dfast.cds.fna"
    mv protein.faa "${prefix}.dfast.faa"
    mv rna.fna "${prefix}.dfast.rna.fna"
    mv statistics.txt "${prefix}.statistics.txt"
    dfast --version | sed -e "s/DFAST ver. //g"  > "${software}.version.txt"
    """
}
