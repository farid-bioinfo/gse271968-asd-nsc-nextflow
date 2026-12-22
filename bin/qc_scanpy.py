#!/usr/bin/env python3
"""
QC for GSE271968 10x .h5 count matrices.
Reads a Cell Ranger .h5, computes per-cell QC metrics,
filters low-quality cells and genes, writes:
  - <sample>_qc_summary.csv
  - <sample>_filtered.h5ad
"""
import argparse
import scanpy as sc
import pandas as pd

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--input", required=True)
    p.add_argument("--sample", required=True)
    p.add_argument("--outdir", default=".")
    p.add_argument("--min-genes", type=int, default=200)
    p.add_argument("--min-cells", type=int, default=3)
    args = p.parse_args()

    adata = sc.read_10x_h5(args.input)
    adata.var_names_make_unique()
    adata.obs["sample"] = args.sample

    n_cells_before = adata.n_obs
    n_genes_before = adata.n_vars

    sc.pp.calculate_qc_metrics(adata, percent_top=None, log1p=False, inplace=True)
    sc.pp.filter_cells(adata, min_genes=args.min_genes)
    sc.pp.filter_genes(adata, min_cells=args.min_cells)

    summary = pd.DataFrame([{
        "sample": args.sample,
        "n_cells_before": n_cells_before,
        "n_cells_after": adata.n_obs,
        "n_genes_before": n_genes_before,
        "n_genes_after": adata.n_vars,
        "median_genes_per_cell": float(adata.obs["n_genes_by_counts"].median()),
        "median_counts_per_cell": float(adata.obs["total_counts"].median()),
    }])

    summary.to_csv(f"{args.outdir}/{args.sample}_qc_summary.csv", index=False)
    adata.write_h5ad(f"{args.outdir}/{args.sample}_filtered.h5ad")

if __name__ == "__main__":
    main()
