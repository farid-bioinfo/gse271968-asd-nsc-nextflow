# GSE271968 — ASD vs Control Neural Stem Cell scRNA-seq QC Pipeline

A reproducible **Nextflow DSL2** pipeline for per-sample QC of public single-cell RNA-seq data from human iPSC-derived neural stem cells (NSCs) of **autism spectrum disorder (ASD)** and **unaffected control** donors.

## Dataset

- **GEO accession:** [GSE271968](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE271968)
- **Title:** *Early Developmental Origins of Cortical Disorders Modeled in Human Neural Stem Cells*
- **Data type:** 10x Genomics scRNA-seq — filtered feature-barcode matrices (`.h5`)
- **Samples:** 6 donor lines at 8 days in vitro (D8)
  - **ASD:** #375, #384, #434
  - **Control:** #290, #311, #317
- **Cell type:** iPSC-derived neural stem cells

## Biological question

Do ASD-derived neural stem cells show differences in cellular quality/complexity compared with unaffected controls at an early developmental timepoint?

> ⚠️ **Note:** This pipeline performs **QC only**. With **n = 3 per group** and no normalization/differential expression, outputs are descriptive quality metrics — **not** biological conclusions.

## Pipeline overview

    samplesheet.csv
          │ splitCsv(header: true)
          ▼
    channel of [sample_id, h5_file]
          │ QC_SCANPY (Docker: gcfntnu/scanpy:latest)
          ▼
    6 tasks → per-sample QC + filtered .h5ad
          │ collectFile
          ▼
    results/qc/all_samples_qc_summary.csv

### Process

| Process | Container | Description |
|---|---|---|
| QC_SCANPY | gcfntnu/scanpy:latest | Reads .h5, computes QC metrics, filters cells (min_genes=200) and genes (min_cells=3), writes summary CSV and filtered .h5ad |

## Quick start

    # 1. Download the 6 .h5 files and series matrix into data/
    #    (see the GEO accession page)

    # 2. Run the pipeline
    nextflow run main.nf

### Requirements

- Nextflow 24.x or newer
- Docker (Linux containers) enabled
- ~4 GB RAM and ~2 GB free disk for the Scanpy container

## Outputs

| File | Description |
|---|---|
| results/qc/<sample>_qc_summary.csv | Per-sample QC metrics |
| results/qc/<sample>_filtered.h5ad | Filtered AnnData object |
| results/qc/all_samples_qc_summary.csv | Combined QC table (6 samples) |
| docs/qc_summary.csv | Small copy of the combined table (version-controlled) |

## QC summary (6 samples)

| Sample | Condition | Cells before | Cells after | Median genes/cell | Median counts/cell |
|---|---|---:|---:|---:|---:|
| Ctrl_290 | Control | 5,422 | 5,361 | 2,964.0 | 9,214.0 |
| Ctrl_311 | Control | 7,982 | 7,947 | 2,701.0 | 7,993.0 |
| Ctrl_317 | Control | 10,310 | 10,267 | 2,358.0 | 6,559.0 |
| ASD_375 | ASD | 9,907 | 9,828 | 2,247.5 | 6,312.0 |
| ASD_384 | ASD | 11,125 | 11,106 | 2,110.0 | 5,583.5 |
| ASD_434 | ASD | 12,114 | 12,103 | 1,620.0 | 3,847.0 |

> **Observation (not conclusion):** ASD samples show lower median genes and counts per cell in this small dataset, especially ASD_434. This may reflect biological differences or technical factors such as sequencing depth or cell state. Normalization and differential expression analysis are required.

## Repository structure

    .
    ├── main.nf
    ├── nextflow.config
    ├── samplesheet.csv
    ├── modules/
    │   └── qc.nf
    ├── bin/
    │   └── qc_scanpy.py
    ├── docs/
    │   └── qc_summary.csv
    └── data/          # ignored by git (large .h5 files)

## Tools and versions

- Nextflow 26.04.4
- Docker (Linux containers)
- Scanpy via gcfntnu/scanpy:latest

## Future work

- [ ] Normalization and integration across samples
- [ ] PCA / UMAP / clustering
- [ ] Differential expression (ASD vs Control)
- [ ] MultiQC-style report
- [ ] Add profiles for local and HPC execution
