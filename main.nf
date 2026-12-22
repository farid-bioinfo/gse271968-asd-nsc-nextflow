#!/usr/bin/env nextflow

/*
 * GSE271968 — ASD vs Control neural stem cell scRNA-seq QC pipeline
 *
 * Dataset: https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE271968
 */

include { QC_SCANPY } from './modules/qc.nf'

workflow {

    /*
     * Read samplesheet.csv and build a channel of:
     *   [sample_id, h5_file_path]
     */
    samples = channel
        .fromPath(params.samplesheet)
        .splitCsv(header: true)
        .map { row ->
            def h5_path = file("${params.data_dir}/${row.h5_file}")
            tuple(row.sample_id, h5_path)
        }

    /*
     * Run QC per sample (fan-out: 6 samples -> 6 tasks)
     */
    QC_SCANPY(samples)

    /*
     * Combine per-sample summaries into one table
     */
    QC_SCANPY.out.summary
        .collectFile(
            name: 'all_samples_qc_summary.csv',
            storeDir: "${params.outdir}/qc",
            seed: "sample_id,n_cells_before,n_cells_after,n_genes_before,n_genes_after,median_genes_per_cell,median_counts_per_cell\n",
            skip: 1
        )
}
