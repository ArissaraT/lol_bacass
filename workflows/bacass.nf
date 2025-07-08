/*
========================================================================================
    VALIDATE INPUTS
========================================================================================
*/

def summary_params = NfcoreSchema.paramsSummaryMap(workflow, params)

// Validate input parameters
WorkflowBacass.initialise(params, log)

// Check input path parameters to see if they exist
def checkPathParamList = [ params.input, params.multiqc_config, params.kraken2db, params.dfast_config ]
for (param in checkPathParamList) { if (param) { file(param, checkIfExists: true) } }

// Check mandatory parameters
if (params.input) { ch_input = file(params.input) } // else { exit 1, 'Input samplesheet not specified!' }

// Create channel for medaka model if it is provied by user
if (params.basecaller_cfg)  { 
    if ( params.basecaller_cfg == "r1041_e82_400bps_hac_v4.2.0" ) {
        ch_basecaller_cfg  = Channel.fromPath(file("$projectDir/assets/medaka_model/r1041_e82_400bps_hac_v4.2.0_model_pt.tar.gz", checkIfExists: true))
    } else if ( params.basecaller_cfg == "r1041_e82_400bps_hac_v4.3.0" ) {
        ch_basecaller_cfg  = Channel.fromPath(file("$projectDir/assets/medaka_model/r1041_e82_400bps_hac_v4.3.0_model_pt.tar.gz", checkIfExists: true))
    } else if ( params.basecaller_cfg == "r1041_e82_400bps_hac_v5.0.0" ) {
        ch_basecaller_cfg  = Channel.fromPath(file("$projectDir/assets/medaka_model/r1041_e82_400bps_hac_v5.0.0_model_pt.tar.gz", checkIfExists: true))
    } else if ( params.basecaller_cfg == "r1041_e82_400bps_sup_v4.2.0" ) {
        ch_basecaller_cfg  = Channel.fromPath(file("$projectDir/assets/medaka_model/r1041_e82_400bps_sup_v4.2.0_model_pt.tar.gz", checkIfExists: true))
    } else if ( params.basecaller_cfg == "r1041_e82_400bps_sup_v4.3.0" ) {
        ch_basecaller_cfg  = Channel.fromPath(file("$projectDir/assets/medaka_model/r1041_e82_400bps_sup_v4.3.0_model_pt.tar.gz", checkIfExists: true))
    } else if ( params.basecaller_cfg == "r1041_e82_400bps_sup_v5.0.0" ) {
        ch_basecaller_cfg  = Channel.fromPath(file("$projectDir/assets/medaka_model/r1041_e82_400bps_sup_v5.0.0_model_pt.tar.gz", checkIfExists: true))
    }      
} else { 
    ch_basecaller_cfg = Channel.empty()
}
if (params.consensus_model) { ch_consensus_model = Channel.fromPath(file(params.consensus_model), checkIfExists: true) } else { ch_consensus_model = Channel.empty() }

/*
========================================================================================
    CHECKING DATABASES
========================================================================================
*/
// Check kraken2_db
if( params.kraken2db != ''){
    kraken2db = file(params.kraken2db)
    if (!kraken2db.exists() && !kraken2db.isDirectory()) {
        println "Directory does not exist or is not a directory at ${kraken2db}"
        exit 1, "Missing Kraken2 DB"
    }
}
// Check dfast_db

if(params.mobsuite_db != ''){
    mobsuite_db = file(params.mobsuite_db)
    if (!mobsuite_db.exists() && !mobsuite_db.isDirectory()) {
        println "Directory does not exist or is not a directory at ${mobsuite_db}"
        exit 1, "Missing Dfast DB"
    }
}
// Check gtdb_db
if( params.gtdb_db != '' ){
    gtdb_db = file(params.gtdb_db)
    if (!gtdb_db.exists() && !gtdb_db.isDirectory()) {
        println "Directory does not exist or is not a directory at ${gtdb_db}"
        exit 1, "Missing GTDB DB"
    }
}
// Check checkm_db
if(params.checkm_db != ''){
    checkm_db = file(params.checkm_db)
    if (!checkm_db.exists() && !checkm_db.isDirectory()) {
        println "Directory does not exist or is not a directory at ${checkm_db}"
        exit 1, "Missing CheckM DB"
    }
}
// Check rgi_db
if(params.rgi_db != ''){
    rgi_db = file(params.rgi_db)
    if (!rgi_db.exists() && !rgi_db.isDirectory()) {
        println "Directory does not exist or is not a directory at ${rgi_db}"
        exit 1, "Missing CARD DB"
    }
}
// Check amrfinderdb
if(params.amrfinderdb != ''){
    amrfinderdb = file(params.amrfinderdb)
    if (!amrfinderdb.exists() && !amrfinderdb.isDirectory()) {
        println "Directory does not exist or is not a directory at ${amrfinderdb}"
        exit 1, "Missing AMRFinderPlus DB"
    }
}
/*
========================================================================================
    CONFIG FILES
========================================================================================
*/

ch_multiqc_config        = file("$projectDir/assets/multiqc_config.yaml", checkIfExists: true)
ch_multiqc_custom_config = params.multiqc_config ? Channel.fromPath(params.multiqc_config) : Channel.empty()

// header file
ch_metadata_header       = file("$projectDir/assets/pathogenwatch-metadata-header.txt", checkIfExists: true)

/*
========================================================================================
    IMPORT LOCAL MODULES/SUBWORKFLOWS
========================================================================================
*/

// Don't overwrite global params.modules, create a copy instead and use that within the main script.
def modules = params.modules.clone()

def unicycler_options = modules['unicycler']
unicycler_options.args       += " $params.unicycler_args"

def flye_options = modules['flye']
flye_options.args       += " $params.flye_args"

def prokka_options   = modules['prokka']
prokka_options.args  += " $params.prokka_args"

def multiqc_options   = modules['multiqc']
multiqc_options.args += params.multiqc_title ? Utils.joinModuleArgs(["--title \"$params.multiqc_title\""]) : ''

//
// MODULE: DB
//
include { KRAKEN2_DB_LOAD       } from '../modules/local/kraken2_db_preparation'
include { MOBSUITE_DB_LOAD      } from '../modules/local/mobsuite_db_preparation'
include { GTDB_DB_LOAD          } from '../modules/local/gtdb_db_preparation'
include { CHECKM_DB_LOAD        } from '../modules/local/checkm_db_preparation'
include { RGI_DB_LOAD           } from '../modules/local/rgi_db_preparation'
include { AMRFINDERPLUS_DB_LOAD } from '../modules/local/amrfinderplus_db_preparation'

//
// MODULE: QC
//
include { GET_SOFTWARE_VERSIONS2 } from '../modules/local/get_software_versions_2' addParams( options: modules['software_versions'] )
include { GET_SOFTWARE_VERSIONS } from '../modules/local/get_software_versions'    addParams( options: [publish_files : ['tsv':'']] )
include { FASTP                 } from '../modules/local/fastp'                    addParams( options: modules['fastp']             )
include { NANOPLOT              } from '../modules/local/nanoplot'                 addParams( options: modules['nanoplot']          )
include { PORECHOP              } from '../modules/local/porechop'                 addParams( options: modules['porechop']          )
include { MULTIQC               } from '../modules/local/multiqc'                  addParams( options: multiqc_options              )
include { FILTLONG              } from '../modules/local/filtlong'                 addParams( options: modules['filtlong']          )
include { FILTLONG_HYBRID       } from '../modules/local/filtlong_hybrid'          addParams( options: modules['filtlong']          )
include { BANDAGE_IMAGE         } from '../modules/local/bandage'                  addParams( options: modules['bandage']           )

//
// MODULE: Annotation
//
include { DFAST                 } from '../modules/local/dfast'                    addParams( options: modules['dfast']             )
include { PROKKA                } from '../modules/local/prokka'                   addParams( options: modules['prokka']            )
include { RGI_MAIN              } from '../modules/local/rgi'                      addParams( options: modules['rgi']     )
include { AMRFINDERPLUS_RUN     } from '../modules/local/amrfinderplus'            addParams( options: modules['amrfinderplus']     )
include { QUAST                 } from '../modules/local/quast'                    addParams( options: modules['quast']             )
include { GTDBTK_CLASSIFYWF     } from '../modules/local/gtdbtk_classifywf'        addParams( options: modules['gtdbtk']            )
include { CHECKM_LINEAGEWF      } from '../modules/local/checkm_lineagewf'         addParams( options: modules['checkm']             )
include { MLST                  } from '../modules/local/mlst'                     addParams( options: modules['mlst']             )
include { MOBSUITE_RECON        } from '../modules/local/mobsuite_recon'           addParams( options: modules['mobsuite']          )

//
// MODULE: Assembly
//
include { FLYE                  } from '../modules/local/flye'                     addParams( options: flye_options                 )
include { UNICYCLER             } from '../modules/local/unicycler'                addParams( options: unicycler_options            )

//
// MODULE: Polishing
//
include { MEDAKA                } from '../modules/local/medaka'                   addParams( options: modules['medaka']            )
include { POLYPOLISH            } from '../modules/local/polypolish'               addParams( options: modules['polypolish']            )
include { POLCA                 } from '../modules/local/polca'                    addParams( options: modules['polca']            )
include { NO_POLISHED           } from '../modules/local/functions'
include { MEDAKA_MODEL_CONSENSUS } from '../modules/local/medaka_model_consensus'

//
// MODULE: Alignment
//
include { BWAMEM_SAM            } from '../modules/local/bwamemsam'                    addParams( options: modules['bwamemsam']     )
include { MINIMAP2_ALIGN        } from '../modules/local/minimap_align'                addParams( options: modules['minimap_align']     )
include { MINIMAP2_ALIGN as MINIMAP2_CONSENSUS } from '../modules/local/minimap_align' addParams( options: modules['minimap_consensus'])
include { MINIMAP2_ALIGN as MINIMAP2_POLISH    } from '../modules/local/minimap_align' addParams( options: modules['minimap_polish'])
include { BWAMEM2_MEM    as BWA_DEPTH_ALIGN      } from '../modules/local/bwamem2'     addParams( options: modules['bwamem2'])
include { MINIMAP2_BAM   as MINIMAP2_DEPTH_ALIGN    } from '../modules/local/minimap_bam' addParams( options: modules['minimap_align'])

//
// MODULE: Pathogen watch meta data
//
include { CREATE_PATHOGENWATCH_METADATA } from '../modules/local/create_pathogenwatch_metadata' addParams( options: modules['create_pathogenwatch_metadata'] )

//
// SUBWORKFLOW: Consisting of a mix of local and nf-core/modules
//
include { INPUT_CHECK } from '../subworkflows/local/input_check' addParams( options: [:] )

/*
========================================================================================
    IMPORT NF-CORE MODULES/SUBWORKFLOWS
========================================================================================
*/


//
// MODULE: Installed directly from nf-core/modules
//
include { FASTQC    } from '../modules/nf-core/modules/fastqc/main'          addParams( options: modules['fastqc']    )
include { SAMTOOLS_SORT    } from '../modules/nf-core/modules/samtools/sort/main' addParams( options: [publish_files : false] )
include { SAMTOOLS_INDEX   } from '../modules/nf-core/modules/samtools/index/main' addParams( options: [publish_files : false] )
include { KRAKEN2_KRAKEN2 as KRAKEN2 } from '../modules/nf-core/modules/kraken2/kraken2/main' addParams( options: modules['kraken2_short'] )
include { KRAKEN2_KRAKEN2 as KRAKEN2_LONG } from '../modules/nf-core/modules/kraken2/kraken2/main' addParams( options: modules['kraken2_long'] )
// include { PROKKA    } from '../modules/nf-core/modules/prokka/main'          addParams( options: prokka_options       )
// include { MULTIQC   } from '../modules/nf-core/modules/multiqc/main'         addParams( options: multiqc_options      )


/*
========================================================================================
    RUN MAIN WORKFLOW
========================================================================================
*/

// Info required for completion email and summary
def multiqc_report = []

workflow BACASS {

    ch_software_versions = Channel.empty()

    //
    // SUBWORKFLOW: Read in samplesheet, validate and stage input files
    //
    INPUT_CHECK (
        ch_input
    )

    //
    // MODULE: Run FastQC
    //

    if ( params.assembly_type == 'hybrid' || params.assembly_type == 'short' ) {
        FASTQC (
            INPUT_CHECK.out.shortreads
        )
        ch_software_versions = ch_software_versions.mix(FASTQC.out.version.first().ifEmpty(null))

        FASTP (
            INPUT_CHECK.out.shortreads.dump(tag: 'shortreads')
        )
        ch_software_versions = ch_software_versions.mix(FASTP.out.version.first().ifEmpty(null))
    }

    //
    // MODULE: Nanoplot, Porechop, quality check for nanopore reads and Quality/Length Plots
    //
    if ( params.assembly_type == 'hybrid' || params.assembly_type == 'long' ) {

        NANOPLOT (
            INPUT_CHECK.out.longreads
        )
        ch_software_versions = ch_software_versions.mix(NANOPLOT.out.version.first().ifEmpty(null))

 
        ch_for_filtlong = INPUT_CHECK.out.longreads
            .dump(tag: 'longreads')

        FILTLONG (
            ch_for_filtlong
        )
        PORECHOP (
            FILTLONG.out.reads.dump(tag: 'filtlong')
        )

        ch_software_versions = ch_software_versions.mix(PORECHOP.out.version.first().ifEmpty(null))
        ch_software_versions = ch_software_versions.mix(FILTLONG.out.version.first().ifEmpty(null))
    }
  
    //
    // Join channels for assemblers. As samples have the same meta data, we can simply use join() to merge the channels based on this. If we only have one of the channels we insert 'NAs' which are not used in the unicycler process then subsequently, in case of short or long read only assembly.
    // Prepare channel for Kraken2
    //
    if(params.assembly_type == 'hybrid'){
        ch_for_kraken2_short = FASTP.out.reads
        ch_for_kraken2_long = PORECHOP.out.reads.dump(tag: 'porechop')
        FASTP.out.reads
            .dump(tag: 'fastp')
            .join(PORECHOP.out.reads)
            .dump(tag: 'ch_for_assembly')
            .set { ch_for_assembly }
    } else if ( params.assembly_type == 'short' ) {
        ch_for_kraken2_short = FASTP.out.reads
        ch_for_kraken2_long = Channel.empty()
        FASTP.out.reads
            .dump(tag: 'fastp')
            .map{ meta,reads -> tuple(meta,reads,'NA') }
            .dump(tag: 'ch_for_assembly')
            .set { ch_for_assembly }
    } else if ( params.assembly_type == 'long' ) {
        ch_for_kraken2_short = Channel.empty()
        ch_for_kraken2_long = PORECHOP.out.reads
        PORECHOP.out.reads
            .dump(tag: 'porechop')
            .map{ meta,lr -> tuple(meta,'NA',lr) }
            .dump(tag: 'ch_for_assembly')
            .set { ch_for_assembly }
    }

    //
    // MODULE: Kraken2, QC for sample purity
    //
    if ( params.kraken2db != '' ) {
        KRAKEN2_DB_LOAD (
            kraken2db
        )
        if ( params.assembly_type == 'hybrid' || params.assembly_type == 'short' ) {
            KRAKEN2 (
                ch_for_kraken2_short.dump(tag: 'kraken2_short'),
                KRAKEN2_DB_LOAD.out.db.map { info, db -> db }.dump(tag: 'kraken2_db_load')
            )
            ch_software_versions = ch_software_versions.mix(KRAKEN2.out.version.first().ifEmpty(null))
        } 
        if ( params.assembly_type == 'hybrid' || params.assembly_type == 'long') {
            KRAKEN2_LONG (
                ch_for_kraken2_long
                    .map { meta, reads ->
                        info = [:]
                        info.id = meta.id
                        info.single_end = true
                        [ info, reads ]
                    }
                    .dump(tag: 'kraken2_long'),
                KRAKEN2_DB_LOAD.out.db.map { info, db -> db }.dump(tag: 'kraken2_db_load')
            )
            ch_software_versions = ch_software_versions.mix(KRAKEN2_LONG.out.version.first().ifEmpty(null))
        }
    }

    //
    // ASSEMBLY: Unicycler, Flye
    //
    // ch_for_assembly.view()

    ch_assembly = Channel.empty()
    ch_bandage = Channel.empty()

    //
    // MODULE: Unicycler, genome assembly, nf-core module allows only short assembly
    //
    if ( params.assembler == 'unicycler' ) {
        UNICYCLER (
            ch_for_assembly
        )
        ch_assembly = ch_assembly.mix( UNICYCLER.out.assembly.dump(tag: 'unicycler') )
        ch_software_versions = ch_software_versions.mix(UNICYCLER.out.version.first().ifEmpty(null))

        ch_bandage = ch_bandage.mix( UNICYCLER.out.gfa.dump(tag: 'unicycler') )

    }

    if ( params.assembler == 'flye' ) {
        FLYE (
            ch_for_assembly
        )
        ch_assembly = ch_assembly.mix( FLYE.out.assembly.dump(tag: 'flye') )
        ch_software_versions = ch_software_versions.mix(FLYE.out.version.first().ifEmpty(null))

        ch_bandage = ch_bandage.mix( FLYE.out.gfa.dump(tag: 'flye') )
    }

    BANDAGE_IMAGE (
        ch_bandage
    )
    ch_software_versions = ch_software_versions.mix(BANDAGE_IMAGE.out.version.first().ifEmpty(null))

 
    ch_polished = Channel.empty()

    //
    // MODULE: Medaka, polishes assembly - should take either miniasm, canu, flye or unicycler consensus sequence
    //
    if ( !params.skip_polish && params.assembler == 'flye' && params.assembly_type == 'long'  && params.polish_method == 'medaka' ) {
        // MEDAKA_MODEL_CONSENSUS( params.basecaller_cfg )

        ch_assembly
            .join( ch_for_assembly )
            .set { ch_for_medaka }
        
        ch_for_medaka
            .dump(tag: 'into_medaka')
            .combine(ch_basecaller_cfg.ifEmpty([[]]))
            .combine(ch_consensus_model.ifEmpty([[]]))
            .set { ch_input_medaka } 
        
        MEDAKA (
            ch_input_medaka
        )

        ch_polished = ch_polished.mix( MEDAKA.out.polished.dump(tag: 'medaka') )

        ch_software_versions = ch_software_versions.mix(MEDAKA.out.version.first().ifEmpty(null))
    } else if ( !params.skip_polish && params.assembler == 'flye' && params.assembly_type == 'hybrid'  && params.polish_method == 'medaka' ) {
        
        // MEDAKA_MODEL_CONSENSUS( params.basecaller_cfg )

        ch_assembly
            .join( ch_for_assembly )
            .set { ch_for_medaka }
        
        ch_for_medaka
            .dump(tag: 'into_medaka')
            .combine(ch_basecaller_cfg.ifEmpty([[]]))
            .combine(ch_consensus_model.ifEmpty([[]]))
            .set { ch_input_medaka } 
        
        MEDAKA (
            ch_input_medaka
        )   
        
        ch_polished_1round = Channel.empty()
        BWAMEM_SAM (
            ch_polished_1round
                .mix(INPUT_CHECK.out.shortreads)
                .join( MEDAKA.out.polished )
        )
        POLYPOLISH (
            BWAMEM_SAM.out.sam
        )

        ch_polished_2round = Channel.empty()
        POLCA (
            ch_polished_2round
            .mix(INPUT_CHECK.out.shortreads)
            .join( POLYPOLISH.out.polished)
        )
        ch_polished = POLCA.out.polished.dump(tag: 'polca_polish')
        ch_software_versions = ch_software_versions.mix(MEDAKA.out.version.first().ifEmpty(null))
        ch_software_versions = ch_software_versions.mix(POLYPOLISH.out.version.first().ifEmpty(null))
        ch_software_versions = ch_software_versions.mix(POLCA.out.version.first().ifEmpty(null))
    } else if( !params.skip_polish && params.assembly_type == 'long' && params.polish_method == 'medaka' ){
        // MEDAKA_MODEL_CONSENSUS( params.basecaller_cfg )

        ch_assembly
            .join( ch_for_assembly )
            .set { ch_for_medaka }
        
        if( params.consensus_model != ''){
            MEDAKA ( 
                ch_for_medaka.dump(tag: 'into_medaka'), 
                ch_consensus_model.collect()
            )
        }else{
            // MEDAKA_MODEL_CONSENSUS( params.basecaller_cfg )
            MEDAKA ( 
                ch_for_medaka.dump(tag: 'into_medaka'), 
                params.basecaller_cfg 
            )
        }

        ch_polished = MEDAKA.out.polished.dump(tag: 'medaka_polish')
        ch_software_versions = ch_software_versions.mix(MEDAKA.out.version.first().ifEmpty(null))
    } else {
        ch_polished = ch_assembly.dump(tag: 'no_longreads_polish')
    }

    //
    // ANNOTATION: PROKKA, gene annotation
    //
    ch_annoated = Channel.empty()
    //
    // MODULE: PROKKA, gene annotation
    //
    if ( !params.skip_annotation && params.annotation_tool == 'prokka' ) {
        PROKKA (
            ch_polished,
            [],
            []
        )
        ch_annoated = ch_annoated.mix( PROKKA.out.genome.dump(tag: 'prokka') )
        ch_software_versions = ch_software_versions.mix(PROKKA.out.version.first().ifEmpty(null))
    }

    //
    // MODULE: DFAST, gene annotation
    //
    else if ( !params.skip_annotation && params.annotation_tool == 'dfast' ) {
        DFAST (
            ch_polished,
            Channel.value(params.dfast_config ? file(params.dfast_config) : "")
        )
        ch_annoated = ch_annoated.mix( DFAST.out.genome.dump(tag: 'dfast') )
        ch_software_versions = ch_software_versions.mix(DFAST.out.version.first().ifEmpty(null))
    } 

   //
    // MODULE: QUAST, assembly QC
    //

    if ( !params.skip_qa) {
        QUAST (
            ch_annoated
        )
        ch_software_versions = ch_software_versions.mix(QUAST.out.version.ifEmpty(null)) 
    //
    // MODULE: CheckM, assembly QC
    //

        if (params.checkm_db != ''){
            CHECKM_DB_LOAD (
                checkm_db
            )
            CHECKM_LINEAGEWF (
                ch_annoated,
                "fna",
                CHECKM_DB_LOAD.out.db.map { info, db -> db }.dump(tag: 'checkm_db_load')
            )
            ch_software_versions = ch_software_versions.mix(CHECKM_LINEAGEWF.out.version.first().ifEmpty(null))
        }
    }

    //
    // MODULE: MOB-suite Plasmid identification
    //
    
    ch_chrplasmid = Channel.empty()

    if (params.mobsuite_db != ''){
        MOBSUITE_DB_LOAD (
            mobsuite_db
        )
        MOBSUITE_RECON(
            ch_annoated,
            MOBSUITE_DB_LOAD.out.db.map { info, db -> db }.dump(tag: 'mobsuite_db_load')
        )
        ch_software_versions = ch_software_versions.mix(MOBSUITE_RECON.out.version.ifEmpty(null))
    }
    //
    // MODULE: GTDB-Tk Taxonimic classification
    //

    if ( params.gtdb_db != '' ) {
        GTDB_DB_LOAD (
            gtdb_db
        )
        GTDBTK_CLASSIFYWF (
            ch_annoated,
            GTDB_DB_LOAD.out.db.map { info, db -> db }.dump(tag: 'gtdb_db_load')
        )
        ch_software_versions = ch_software_versions.mix(GTDBTK_CLASSIFYWF.out.version.first().ifEmpty(null))
    }

    // MLST
    if ( !params.skip_qa && !params.skip_mlst) {
        MLST (
            ch_annoated
        )
        ch_software_versions = ch_software_versions.mix(MLST.out.version.first().ifEmpty(null))
    }

    // CARDDB
    if( params.rgi_db != '' ){
        RGI_DB_LOAD (
            rgi_db
        )
        RGI_MAIN (
            ch_annoated,
            RGI_DB_LOAD.out.db.map { info, db -> db }.dump(tag: 'rgi_db_load')
        )
        ch_software_versions = ch_software_versions.mix(RGI_MAIN.out.version.first().ifEmpty(null))
    }

    // AMRfinderPlus
    if(params.amrfinderdb != ''){
        AMRFINDERPLUS_DB_LOAD (
            amrfinderdb
        )
        AMRFINDERPLUS_RUN (
            ch_annoated,
            AMRFINDERPLUS_DB_LOAD.out.db.map { info, db -> db }.dump(tag: 'amrfinderplus_db_load')
        )
        ch_software_versions = ch_software_versions.mix(AMRFINDERPLUS_RUN.out.version.first().ifEmpty(null))
    }

    //
    // Create meta data for pathogen watch
    //
    ch_header = Channel.from(ch_metadata_header)

    CREATE_PATHOGENWATCH_METADATA (
        ch_polished,
        ch_header.collect()
    )
    ch_software_versions = ch_software_versions.mix(CREATE_PATHOGENWATCH_METADATA.out.version.first().ifEmpty(null))

    //
    // MODULE: Pipeline reporting
    //

    ch_software_versions
        .map { it -> if (it) [ it.baseName, it ] }
        .groupTuple()
        .map { it[1][0] }
        .flatten()
        .collect()
        .set { ch_software_versions }

    GET_SOFTWARE_VERSIONS (
        ch_software_versions.map { it }.collect()
    )

    ch_software_version_each = Channel.empty()
    ch_software_version_each = ch_software_version_each.mix(INPUT_CHECK.out.multiqc.dump())
    ch_software_version_each = ch_software_version_each
        .merge(GET_SOFTWARE_VERSIONS.out.tsv.collect())


    //
    // MODULE: MultiQC
    //
    workflow_summary    = WorkflowBacass.paramsSummaryMultiqc(workflow, summary_params)
    ch_workflow_summary = Channel.value(workflow_summary)

    ch_multiqc_files = Channel.empty()
    ch_multiqc_files = ch_multiqc_files.mix(Channel.from(ch_multiqc_config))
    ch_multiqc_files = ch_multiqc_files.mix(ch_multiqc_custom_config.collect().ifEmpty([]))
    ch_multiqc_files = ch_multiqc_files.mix(ch_workflow_summary.collectFile(name: 'workflow_summary_mqc.yaml'))
    ch_multiqc_files = ch_multiqc_files.mix(GET_SOFTWARE_VERSIONS.out.yaml.collect())

    ch_multiqc_out = Channel.empty()
    ch_multiqc_out = ch_multiqc_out.mix(INPUT_CHECK.out.multiqc.dump())

    ch_multiqc_out = ch_multiqc_out
        .merge(ch_multiqc_files.collect(flat: true).toList())

    if ( params.assembly_type == 'hybrid' || params.assembly_type == 'short' ) {
        ch_multiqc_out = ch_multiqc_out
            .join(FASTQC.out.zip.dump())
            .map { a,b,c -> [a, b + c]}
    }
    if ( params.assembly_type == 'hybrid' || params.assembly_type == 'long' ) {
        ch_multiqc_out = ch_multiqc_out
            .join(NANOPLOT.out.multiqc.map{ a,b -> [a, [b]]}.dump())
            .map { a,b,c -> [a, b + c]}
    }

    // ch_multiqc_out.view()

    MULTIQC (
        ch_multiqc_out
    )
    multiqc_report       = MULTIQC.out.report.toList()
    ch_software_versions = ch_software_versions.mix(MULTIQC.out.version.ifEmpty(null))

    GET_SOFTWARE_VERSIONS2(
        ch_software_version_each
    )
}

/*
========================================================================================
    COMPLETION EMAIL AND SUMMARY
========================================================================================
*/

workflow.onComplete {
    if (params.email || params.email_on_fail) {
        NfcoreTemplate.email(workflow, params, summary_params, projectDir, log, multiqc_report)
    }
    NfcoreTemplate.summary(workflow, params, log)
}

/*
========================================================================================
    THE END
========================================================================================
*/
