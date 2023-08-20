# ![lol_bacass](docs/images/silol_logo.png)

## lol_bacass: Nextflow's Solution for Comprehensive WGS & AMR Analysis
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.8267272.svg)](https://doi.org/10.5281/zenodo.8267272)


## Introduction

**lol_bacass** pipeline is a revamped bioinformatics tool that is derived from the **nf-core/bacass** standard procedure for efficient bacterial assembly and annotation. It's capable of assembling short, long, or a hybrid of both short and long reads with Unicycler or Flye.

Developed using Nextflow, this pipeline offers a versatile tool for executing tasks across varied computing environments with exceptional portability. With the integration of Docker/Apptainer containers, the setup becomes straightforward and ensures consistent results. In its Nextflow DSL2 design, "lol_bacass" employs individual containers for each process. This strategy not only simplifies maintenance but also eases the software update process. Whenever feasible, these individual processes are modified from and integrated through nf-core/modules. 

## Pipeline summary

### Short Read Assembly

This pipeline is designed to handle the assembly of next-generation bacterial sequencing reads. It starts by refining the quality of reads using [Fastp](https://github.com/OpenGene/fastp) and then undertakes a basic quality check of the sequences with [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/). The actual assembly of the reads is managed by [Unicycler](https://github.com/rrwick/Unicycler). To ensure the sample's purity, potential contaminations are screened using [Kraken2](https://ccb.jhu.edu/software/kraken2/).


### Long Read Assembly

For individuals working exclusively with Nanopore data, this pipeline refines the quality of data with [Filtlong](https://github.com/rrwick/Filtlong) and trims barcodes and adapter within the data with [PoreChop](https://github.com/rrwick/Porechop). A fundamental sequence quality evaluation use tools like [NanoPlot](https://github.com/wdecoster/NanoPlot). For the assembly of long reads, the pipeline offers options like [Unicycler](https://github.com/rrwick/Unicycler) and [Flye](https://github.com/fenderglass/Flye). For further refinement of long-read assemblies, users can polish the assembled genome using [Medaka](https://github.com/nanoporetech/medaka).


### Hybrid Assembly

For users inputting both short-read and long-read (Nanopore) data, the pipeline offers multiple assembly approaches. With [Unicycler](https://github.com/rrwick/Unicycler), it takes advantage of a hybrid assembly method that merges insights from both types of reads. Alternatively, the pipeline can employ [Flye](https://github.com/fenderglass/Flye) for assembly, followed by multiple rounds of polishing ([Medaka](https://github.com/nanoporetech/medaka), [Polypolish](https://github.com/rrwick/Polypolish), and [Polca](https://github.com/alekseyzimin/masurca)) to refine the results. 


### Assembly QC and annotation

In every assembly scenario chosen, it's imperative to gauge the quality and integrity of the results. To this end, tools like [QUAST](http://bioinf.spbau.ru/quast) and [Bandage](https://rrwick.github.io/Bandage) are employed. [QUAST](http://bioinf.spbau.ru/quast) offers detailed reports on assembly metrics such as contig sizes, sequencing depth, and potential misassemblies, while [Bandage](https://rrwick.github.io/Bandage) provides a visual representation, allowing users to explore the assembled sequences graphically.

Once the assembly's quality is assured, annotation becomes the next critical step. Annotation is the process of identifying and mapping regions of the genome that encode genes, as well as other features. Here, users have the choice between [Prokka](https://github.com/tseemann/prokka) and [Dfast](https://github.com/nigyta/dfast_core). 

The pipeline can provides more annotations when specific databases are provided. 

Assuring the quality of the assembled genomes involves more than just measuring their accuracy. It's also essential to ensure that the data isn't contaminated and that the genome is as complete as possible. [CheckM](https://github.com/Ecogenomics/CheckM) offers insights into these aspects by providing metrics on contamination levels and the completeness of the assemblies.

For detailed insights into the bacterial genome's components, [MOB-suite](https://github.com/phac-nml/mob-suite) can differentiate and predict whether specific contigs belong to chromosomes or plasmids, which is crucial for understanding bacterial behavior and antibiotic resistance.

Taxonomy is the classification of living organisms based on their evolutionary relationships. [GTDB-Tk](https://github.com/Ecogenomics/GTDBTk) aids in the taxonomic classification of bacterial sequences. In a more specific manner, [MLST](https://github.com/tseemann/mlst) is employed to identify bacterial subspecies by comparing specific gene sequences against the [PubMLST](https://pubmlst.org/) database.

In the realm of healthcare and disease control, understanding antibiotic resistance is paramount. The pipeline predicts antimicrobial resistance genes using [RGI](https://github.com/arpcard/rgi) in collaboration with the CARD database. Additionally, [AMRFinderPlus](https://github.com/ncbi/amr) provides another layer of depth in predicting resistance genes and their potential implications.

## Quick Start

1. Install [`Nextflow`](https://www.nextflow.io/docs/latest/getstarted.html#installation) (`>=23.0.0`)

2. Install any of [`Docker`](https://docs.docker.com/engine/installation/), [`Apptainer`](https://www.sylabs.io/guides/3.0/user-guide/), [`Singularity`](https://apptainer.org/docs/user/main/quick_start.html#quick-installation) for full pipeline reproducibility _(please only use [`Conda`](https://conda.io/miniconda.html) as a last resort; see [docs](https://nf-co.re/usage/configuration#basic-configuration-profiles))_

3. Download the pipeline and test it on a minimal dataset with a single command:

    - To test pipeline of Flye with long-read data only
        ```bash
        nextflow run nf-core/bacass -profile test,<docker/apptainer/singularity>
        ```
        or
        ```bash
        nextflow run nf-core/bacass -profile test_flye_long,<docker/apptainer/singularity>
        ```

        > * If you are using `singularity` or `apptainer` then the pipeline will auto-detect this and attempt to download the Singularity images directly as opposed to performing a conversion from Docker images. It is an good idea to set the [`NXF_SINGULARITY_CACHEDIR`](https://www.nextflow.io/docs/latest/singularity.html?#singularity-docker-hub) or [`NXF_APPTAINER_CACHEDIR`](https://www.nextflow.io/docs/latest/container.html#id30) as Nextflow options to be able to store and re-use the images from a central location for future pipeline runs.
        > * If you are using `conda`, it is highly recommended to use the [`NXF_CONDA_CACHEDIR` or `conda.cacheDir`](https://www.nextflow.io/docs/latest/conda.html) settings to store the environments in a central location for future pipeline runs.

    - To test pipeline of Flye with hybrid between short-read and long-read data

        ```bash
        nextflow run nf-core/bacass -profile test_flye_hybrid,<docker/apptainer/singularity>
        ```
    - To test pipeline of Unicycler with short-read data only

        ```bash
        nextflow run nf-core/bacass -profile test_unicycler_short,<docker/apptainer/singularity>
        ```
    - To test pipeline of Unicycler with long-read data only

        ```bash
        nextflow run nf-core/bacass -profile test_unicycler_long,<docker/apptainer/singularity>
        ```
    - To test pipeline of Unicycler with hybrid between short-read and long-read data

        ```bash
        nextflow run nf-core/bacass -profile test_unicycler_hybrid,<docker/apptainer/singularity>
        ```

4. Start running your own analysis!

    - To test pipeline of Flye with long-read data only
        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler flye --assembly_type long 
        ```
        
    - To test pipeline of Flye with hybrid between short-read and long-read data

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
        --input samplesheet.csv --assembler flye --assembly_type hybrid 
        ```
    - To test pipeline of Unicycler with short-read data only

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type short
        ```
    - To test pipeline of Unicycler with long-read data only

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type long
        ```
    - To test pipeline of Unicycler with hybrid between short-read and long-read data

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type hybrid
        ```
5. Running your own analysis with more annotations.

    -  Provide [Kraken2](https://benlangmead.github.io/aws-indexes/k2) database and to run the pipeline

        Create [Kraken2](https://benlangmead.github.io/aws-indexes/k2) database
        ```bash
        mkdir db_tmp
        tar -xzf k2_standard_8gb_20210517.tar.gz -C db_tmp
        mkdir kraken2_db
        mv `find db_tmp/ -name "*.k2d"` kraken2_db/
        ```

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type hybrid \
          --kraken2db kraken2_db
        ```
    -  Provide [GTDB](https://gtdb.ecogenomic.org/downloads) database and to run the pipeline

        Create [GTDB](https://gtdb.ecogenomic.org/downloads) database
        ```bash
        mkdir gtdb_db
        tar -xzf gtdbtk_r214_data.tar.gz --strip-components=1 -C gtdb_db
        export GTDBTK_DATA_PATH=$PWD/gtdb_db
        ```

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type hybrid \
          --gtdb_db gtdb_db
        ```
    -  Provide [CheckM](https://github.com/Ecogenomics/CheckM/wiki/Installation#required-reference-data) database and to run the pipeline

        Create [CheckM](https://github.com/Ecogenomics/CheckM/wiki/Installation#required-reference-data) database
        ```bash
        mkdir checkm_db
        tar -xzf checkm_data_2015_01_16.tar.gz -C checkm_db
        ```

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type hybrid \
          --checkm_db checkm_db
        ```
    -  Provide [CARD](https://card.mcmaster.ca/download) database and to run the pipeline

        Create [CARD](https://card.mcmaster.ca/download) database
        ```bash
        wget https://card.mcmaster.ca/latest/data
        mkdir -p rgi_db
        tar -xvf data -C rgi_db
        ```

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type hybrid \
          --rgi_db rgi_db
        ```
    -  Provide [AMRFinderPlus](https://github.com/ncbi/amr/wiki/Upgrading#database-updates) database and to run the pipeline

        Create [AMRFinderPlus](https://github.com/ncbi/amr/wiki/Upgrading#database-updates) database
        ```bash
        mkdir amrfinderdb
        amrfinder_update -d amrfinderdb
        ```

        ```bash
        nextflow run nf-core/bacass -profile <docker/apptainer/singularity> \
          --input samplesheet.csv --assembler unicycler --assembly_type hybrid \
          --amrfinderdb amrfinderdb
        ```
## Documentation

The **lol_bacass** pipeline utilizes the [samplesheet](https://nf-co.re/bacass/usage) format from the nf-core/bacass pipeline, and much of the [output](https://nf-co.re/bacass/output) overlaps between the two.

## Credits

lol_bacass developed by [Piroon Jenjaroenpun /Man](https://gitlab.com/piroonj) was a modified version of nf-core/bacass, which was initiated by [Andreas Wilm](https://github.com/andreas-wilm), originally written by [Alex Peltzer](https://github.com/apeltzer) (DSL1) and rewritten by [Daniel Straub](https://github.com/d4straub) (DSL2).

## Citations
If you use lol_bacass for your analysis, please cite it using the following doi: [10.5281/zenodo.8267272](https://doi.org/10.5281/zenodo.8267272)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.8267272.svg)](https://doi.org/10.5281/zenodo.8267272)

> Jenjaroenpun, Piroon. (2023). lol_bacass: Nextflow's Solution for Comprehensive WGS & AMR Analysis (1.0.0). Zenodo. https://doi.org/10.5281/zenodo.8267272

If you use  nf-core/bacass for your analysis, please cite it using the following doi: [10.5281/zenodo.2669428](https://doi.org/10.5281/zenodo.2669428)

An extensive list of references for the tools used by the pipeline can be found in the [`CITATIONS.md`](CITATIONS.md) file.

