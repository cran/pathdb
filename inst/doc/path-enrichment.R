## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>"
)

## ----setup, message=FALSE, warning=FALSE--------------------------------------
library(pathdb)
# BiocManager::install(c("DESeq2", "clusterProfiler"))

## ----data---------------------------------------------------------------------
head(hypoxia_reads)

## ----org_dataset--------------------------------------------------------------
org_dataset <- "hsapiens_gene_ensembl"   # Human, from search_species("Human")

## ----convert_ids, eval=FALSE--------------------------------------------------
# counts <- convert_id(
#   genes = rownames(hypoxia_reads),
#   data = hypoxia_reads,
#   org_dataset = org_dataset,
#   keep_unmatched = TRUE  # default; FALSE removes unconverted genes
# )

## ----convert_load, echo = FALSE-----------------------------------------------
counts <- pathdb:::conversion_data

## ----process------------------------------------------------------------------
counts <- process_data(
  data = counts,
  missing_value = "geneMedian",
  min_cpm = 0.5,
  n_min_samples = 2
)
dim(counts)
# converted to Ensembl IDs; the others keep their own IDs
sum(grepl("^ENSG", rownames(counts)))

## ----deseq, eval = FALSE------------------------------------------------------
# deg <- get_DEG(
#   counts,
#   groups = c("MRS1220", "MRS1220", "vehicle", "vehicle"),
#   ref = "vehicle",
#   independent_filtering = TRUE  # default; FALSE adjusts the p-values of all genes
# )
# #> MRS1220 vs vehicle: 147 genes with adjusted p-value < 0.05 (89 up, 58 down)

## ----deseq_load---------------------------------------------------------------
deg <- hypoxia_deseq
head(deg)

## ----deg_lists----------------------------------------------------------------
sig <- deg[which(deg$padj < 0.05), ]
deg_lists <- list(UP = rownames(sig)[sig$log2FoldChange > 0],
                  DOWN = rownames(sig)[sig$log2FoldChange < 0])
lengths(deg_lists)

## ----t2g_prep, eval = FALSE---------------------------------------------------
# bg_genes <- T2G_prep(
#   org_dataset = org_dataset,
#   category = "GOBP",
#   genes = rownames(deg)
# )

## ----t2g_load-----------------------------------------------------------------
bg_genes <- hypoxia_GOBP
head(bg_genes)
# number of gene sets and of gene-set/gene pairs
c(pathways = length(unique(bg_genes$description)), pairs = nrow(bg_genes))

## ----no_cp, echo = FALSE, results = "asis", eval = !requireNamespace("clusterProfiler", quietly = TRUE)----
# cat("*The package clusterProfiler is not installed, so the ORA and GSEA",
#     "below were not run when this vignette was built.*
# ")

## ----run_ora, eval = requireNamespace("clusterProfiler", quietly = TRUE)------
res <- lapply(deg_lists, function(genes) {
  clusterProfiler::enricher(
    gene = genes,
    TERM2GENE = bg_genes,
    universe = rownames(deg),
    pvalueCutoff = 0.1,
    minGSSize = 5,
    maxGSSize = 2000
  )
})

# Significant pathways of each direction, by adjusted p-value
ora <- lapply(res, function(x) {
  result <- as.data.frame(x)
  rownames(result) <- NULL
  result[order(result$p.adjust), ]
})
sapply(ora, nrow)

cols <- c("Description", "GeneRatio", "BgRatio", "FoldEnrichment", "p.adjust")
head(ora$UP[, cols])
head(ora$DOWN[, cols])

## ----gsea_prep----------------------------------------------------------------
geneList <- setNames(deg$log2FoldChange, rownames(deg))
geneList <- sort(geneList[!is.na(geneList)], decreasing = TRUE)
head(geneList)

## ----run_gsea, eval = requireNamespace("clusterProfiler", quietly = TRUE), warning = FALSE, message = FALSE----
set.seed(1)
gsea <- clusterProfiler::GSEA(
  geneList = geneList,
  TERM2GENE = bg_genes,
  pvalueCutoff = 0.1,
  minGSSize = 5,
  maxGSSize = 2000,
  seed = TRUE
)

# Significant pathways, by adjusted p-value
gsea_res <- as.data.frame(gsea)
rownames(gsea_res) <- NULL
nrow(gsea_res)
head(gsea_res[order(gsea_res$p.adjust),
              c("Description", "enrichmentScore", "setSize", "NES", "p.adjust")])

## ----arab_list----------------------------------------------------------------
arabidopsis_genes

## ----arab_ora, eval = FALSE---------------------------------------------------
# kegg_sets <- T2G_prep(org_dataset = "athaliana_eg_gene", category = "KEGG")
# head(kegg_sets)
# 
# ora <- clusterProfiler::enricher(
#   gene = arabidopsis_genes,
#   TERM2GENE = kegg_sets,
#   pvalueCutoff = 0.1,
#   minGSSize = 5,
#   maxGSSize = 2000
# )
# 
# # Significant pathways, by adjusted p-value
# result <- as.data.frame(ora)
# rownames(result) <- NULL
# nrow(result)
# cols <- c("Description", "GeneRatio", "BgRatio", "FoldEnrichment", "p.adjust")
# result[order(result$p.adjust), cols]

## ----arab_ora_show, echo = FALSE----------------------------------------------
pathdb:::arab_sets
nrow(pathdb:::arab_ora_p01)
pathdb:::arab_ora_p01

## ----arab_result, echo = FALSE------------------------------------------------
# stored result of the enrichment above; Count is the first number of GeneRatio
result <- pathdb:::arab_ora_p01
result$Count <- as.integer(sub("/.*", "", result$GeneRatio))

## ----no_ggplot, echo = FALSE, results = "asis", eval = !requireNamespace("ggplot2", quietly = TRUE)----
# cat("*The package ggplot2 is not installed, so the chart below was not",
#     "drawn when this vignette was built.*
# ")

## ----lollipop, eval = requireNamespace("ggplot2", quietly = TRUE), fig.width = 7, fig.height = 3.5, fig.alt = "Lollipop chart of the KEGG pathways enriched in arabidopsis_genes"----
library(ggplot2)
result$Pathway <- sub("^[^ ]+ ", "", result$Description)   # drop the ID
result$Pathway <- reorder(result$Pathway, result$FoldEnrichment)
ggplot(result, aes(FoldEnrichment, Pathway, color = -log10(p.adjust))) +
  geom_segment(aes(x = 0, xend = FoldEnrichment, yend = Pathway),
               linewidth = 1) +
  geom_point(aes(size = Count)) +
  scale_color_gradient(low = "blue", high = "red") +
  labs(x = "Fold Enrichment", y = NULL, size = "Number of genes",
       color = "-log10(FDR)")

