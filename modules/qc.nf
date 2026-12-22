/*
 * QC worker — runs qc_scanpy.py inside a Docker lunchbox
 */
process QC_SCANPY {

    container 'gcfntnu/scanpy:latest'
    tag "${sample_id}"
    publishDir "${params.outdir}/qc", mode: 'copy'

    input:
    tuple val(sample_id), path(h5_file)

    output:
    path "${sample_id}_qc_summary.csv", emit: summary
    path "${sample_id}_filtered.h5ad",      emit: h5ad

    script:
    """
    qc_scanpy.py \
        --input "${h5_file}" \
        --sample "${sample_id}" \
        --outdir .
    """
}
