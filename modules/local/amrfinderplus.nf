// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options    = initOptions(params.options)

process AMRFINDERPLUS_RUN {
    tag "$meta.id"
    label 'process_medium'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda "bioconda::ncbi-amrfinderplus=3.11.17"
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/ncbi-amrfinderplus:3.11.17--h283d18e_0':
        'quay.io/biocontainers/ncbi-amrfinderplus:3.11.17--h283d18e_0' }"

    input:
    tuple val(meta), path(fasta)
    path db

    output:
    tuple val(meta), path("*.amrfinderplus.tsv")          , emit: report
    tuple val(meta), path("*-mutations.tsv"), emit: mutation_report, optional: true
    path "*version.txt"                     , emit: version


    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def software  = getSoftwareName(task.process)
    def is_compressed = fasta.getName().endsWith(".gz") ? true : false
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    organism_param = meta.containsKey("organism") ? "--organism ${meta.organism} --mutation_all ${prefix}-mutations.tsv" : ""
    fasta_name = fasta.getName().replace(".gz", "")
    fasta_param = "-n"
    if (meta.containsKey("is_proteins")) {
        if (meta.is_proteins) {
            fasta_param = "-p"
        }
    }
    """
    if [ "$is_compressed" == "true" ]; then
        gzip -c -d $fasta > $fasta_name
    fi

    amrfinder \\
        $fasta_param $fasta_name \\
        $organism_param \\
        $args \\
        --database ${db}/latest \\
        --threads $task.cpus > ${prefix}.amrfinderplus.tsv

    VER=\$(amrfinder --version)
    DBVER=\$(echo \$(amrfinder --database ${db}/latest --database_version 2> stdout) | sed 's/^.* Database version: //; s/ .*\$//')

    echo \$VER > amrfinderplus.version.txt
    echo \$DBVER > amrfinderplus-database.version.txt
    """
}
