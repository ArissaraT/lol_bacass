// Import generic module functions
include { initOptions; saveFiles; getSoftwareName } from './functions'

params.options = [:]
options        = initOptions(params.options)

process UNICYCLER {
    tag "$meta.id"
    label 'process_cpu'
    label 'process_long'
    label 'process_high_memory'
    label 'error_retry'
    publishDir "${params.outdir}",
        mode: params.publish_dir_mode,
        saveAs: { filename -> saveFiles(filename:filename, options:params.options, publish_dir:getSoftwareName(task.process), meta:meta, publish_by_meta:['id']) }

    conda (params.enable_conda ? 'bioconda::unicycler=0.4.8' : null)
    if (workflow.containerEngine == 'singularity' && !params.singularity_pull_docker_container) {
        container "https://depot.galaxyproject.org/singularity/unicycler:0.5.1--py311hc84137b_4"
    } else {
        container "quay.io/biocontainers/unicycler:0.5.1--py311hc84137b_4"
    }

    input:
    tuple val(meta), file(reads), file(longreads)

    output:
    tuple val(meta), path('*.unicycler.assembly.fasta'), emit: assembly
    tuple val(meta), path('*.unicycler.assembly.gfa'), emit: gfa
    tuple val(meta), path('*.log')         , emit: log
    path  '*.version.txt'                  , emit: version

    script:
    def software    = getSoftwareName(task.process)
    def prefix      = options.suffix ? "${meta.id}${options.suffix}" : "${meta.id}"
    if(params.assembly_type == 'long'){
        input_reads = "-l $longreads"
    } else if (params.assembly_type == 'short'){
        input_reads = "-1 ${reads[0]} -2 ${reads[1]}"
    } else if (params.assembly_type == 'hybrid'){
        input_reads = "-1 ${reads[0]} -2 ${reads[1]} -l $longreads"
    }
    """
    unicycler \\
        --threads $task.cpus \\
        $options.args \\
        $input_reads \\
        --out ./

    mv assembly.fasta ${prefix}.unicycler.assembly.fasta
    mv assembly.gfa ${prefix}.unicycler.assembly.gfa
    mv unicycler.log ${prefix}.unicycler.log

    echo \$(unicycler --version 2>&1) | sed 's/^.*Unicycler v//; s/ .*\$//' > ${software}.version.txt
    """
}
