#' Example Data: RNA-seq Read Counts of Human Cells under Hypoxia
#'
#' Raw RNA-seq read counts of Human glioblastoma stem-like cells (U87MG cell
#' line) under hypoxia, treated with MRS1220 (an A3 adenosine receptor
#' antagonist) or a vehicle control, two samples each. Your own read counts
#' should have the same layout: one row per gene, one column per sample.
#'
#' @format A data frame with 35,238 rows (genes, named by gene symbol) and
#'   4 columns (samples) of read counts:
#' \describe{
#'   \item{MRS1220_hypoxia_rep1, MRS1220_hypoxia_rep2}{Treated with
#'     MRS1220, replicates 1 and 2.}
#'   \item{vehicle_hypoxia_rep1, vehicle_hypoxia_rep2}{Vehicle control,
#'     replicates 1 and 2.}
#' }
#' @source GEO
#'   \href{https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE100146}{GSE100146}.
#' @seealso The example of [get_DEG()] uses it for a complete enrichment
#'   analysis.
#' @family example data
#' @examples
#' dim(hypoxia_reads)
#' head(hypoxia_reads)
"hypoxia_reads"

#' Example Data: A List of Arabidopsis Genes of Flavonoid Production
#'
#' 20 *Arabidopsis thaliana* genes of the phenylpropanoid and
#' flavonoid/anthocyanin pathway and its regulators, such as TT4 (chalcone
#' synthase), DFR, LDOX, PAP1 and TT8. Your own gene list should look the
#' same: a character vector of gene IDs.
#'
#' @format A character vector of 20 TAIR gene IDs, e.g. `"AT5G13930"`.
#' @seealso `vignette("path-enrichment", package = "pathdb")` tests it for
#'   enriched pathways.
#' @family example data
#' @examples
#' arabidopsis_genes
"arabidopsis_genes"

#' Example Data: DESeq2 Results for the Hypoxia Read Counts
#'
#' Differentially expressed genes of [hypoxia_reads], MRS1220 compared with
#' the vehicle control: the result of [get_DEG()] in
#' `vignette("path-enrichment", package = "pathdb")`, made with database
#' release data115. With [hypoxia_GOBP] it lets you run the enrichment
#' analysis of the vignette without downloading a database.
#'
#' The read counts were converted with [convert_id()] (genes that cannot
#' be converted keep their own IDs, as in iDEP), cleaned with
#' [process_data()] (`min_cpm = 0.5`, `n_min_samples = 2`) and compared with
#' DESeq2. 147 genes have an adjusted p-value below 0.05 (89 up, 58 down),
#' as in iDEP.
#' In pathdb 0.1.0 this dataset was made with release data113 and had
#' 13,818 genes.
#'
#' @format A data frame with 13,108 rows (genes, sorted from the most to the
#'   least variable gene) and 6 columns. The row names are Ensembl gene IDs
#'   (12,103 genes), or the gene's own ID for the 1,005 genes that could not
#'   be converted.
#' \describe{
#'   \item{baseMean}{Mean of the normalized counts of all samples.}
#'   \item{log2FoldChange}{Log2 fold change, MRS1220 vs vehicle.}
#'   \item{lfcSE}{Standard error of the log2 fold change.}
#'   \item{stat}{Wald statistic.}
#'   \item{pvalue}{Wald test p-value.}
#'   \item{padj}{Benjamini-Hochberg adjusted p-value; `NA` for genes removed
#'     by independent filtering.}
#' }
#' @source GEO
#'   \href{https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE100146}{GSE100146}.
#' @family example data
#' @examples
#' head(hypoxia_deseq)
#' # significant genes
#' table(hypoxia_deseq$padj < 0.05)
"hypoxia_deseq"

#' Example Data: GO Biological Process Gene Sets for the Hypoxia Genes
#'
#' GO Biological Process gene sets in the TERM2GENE format of
#' clusterProfiler, for the genes of [hypoxia_deseq]: the result of
#' `T2G_prep("hsapiens_gene_ensembl", "GOBP", genes = rownames(hypoxia_deseq))`
#' with database release data115. The ORA and GSEA of
#' `vignette("path-enrichment", package = "pathdb")` use it.
#'
#' @format A data frame with 823,119 rows (one per gene and gene set; 12,168
#'   gene sets) and 2 columns:
#' \describe{
#'   \item{description}{Gene set name, with its GO ID.}
#'   \item{gene}{Ensembl gene ID.}
#' }
#' @family example data
#' @examples
#' head(hypoxia_GOBP)
#' # size of the gene sets
#' summary(as.vector(table(hypoxia_GOBP$description)))
"hypoxia_GOBP"

#' Example Data: KEGG Gene Sets for the Hypoxia Genes
#'
#' KEGG gene sets in the TERM2GENE format of clusterProfiler, for the genes
#' of [hypoxia_deseq]: the result of
#' `T2G_prep("hsapiens_gene_ensembl", "KEGG", genes = rownames(hypoxia_deseq))`
#' with database release data115. In pathdb 0.1.0 it was made with release
#' data113 and had 25,291 rows.
#'
#' @format A data frame with 24,314 rows (one per gene and pathway; 367
#'   pathways) and 2 columns:
#' \describe{
#'   \item{description}{Pathway name, with its KEGG ID.}
#'   \item{gene}{Ensembl gene ID.}
#' }
#' @family example data
#' @examples
#' head(hypoxia_T2G)
"hypoxia_T2G"
