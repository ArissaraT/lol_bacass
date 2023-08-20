// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process GTDBTK_CLASSIFYWF {
    tag "$meta.id"
    label 'process_medium'
    label 'process_high'
    label 'process_long'
    label 'process_high_memory'
    label 'error_retry'
    
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? "gtdbtk=2.3.2" : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/gtdbtk:2.3.2--pyhdfd78af_0"
    } else {
        container "quay.io/biocontainers/gtdbtk:2.3.2--pyhdfd78af_0"
    }

    input:
    tuple val(meta), path(fasta)
    path  db

    output:
    path "*.summary.tsv"             , emit: summary
    path "*version.txt"              , emit: version


    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"

    """
    export GTDBTK_DATA_PATH="\${PWD}/gtdb_db"
    mkdir genome
    mv $fasta genome
    gtdbtk classify_wf --prefix ${prefix}.gtdbtk \\
    --cpu $task.cpus --pplacer_cpus $task.cpus \\
    --genome_dir genome --out_dir . \\
    --mash_db \${GTDBTK_DATA_PATH}/mash

    gtdbtk --version | sed "s/gtdbtk: version //; s/ Copyright.*//" > ${software}.version.txt

    """

    stub:
    def VERSION = '2.3.2' // WARN: Version information not provided by tool on CLI. Please update this string when bumping container versions.

    """
    touch ${prefix}.gtdbtk.stub.summary.tsv
    gtdbtk --version | sed "s/gtdbtk: version //; s/ Copyright.*//" > ${software}.version.txt

    """
}
