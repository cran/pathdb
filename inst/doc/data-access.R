## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>"
)

## ----install, eval = FALSE----------------------------------------------------
# install.packages("pathdb")
# # or the development version:
# # remotes::install_github("aidanfred24/pathdb")

## ----setup--------------------------------------------------------------------
library(pathdb)

## ----data---------------------------------------------------------------------
head(hypoxia_reads)

## ----search_species, eval = FALSE---------------------------------------------
# search_species("Human")

## ----print_srch, echo = FALSE-------------------------------------------------
pathdb:::srch_all

## ----more_srch, eval = FALSE--------------------------------------------------
# search_species("Homo sapiens", name_type = "academic")   # scientific name
# search_species(9606)                                     # taxonomy ID: Human
# search_species("7955")                                   # Zebrafish

## ----more_srch_print, echo = FALSE--------------------------------------------
pathdb:::srch_academic
pathdb:::srch_taxon$human
pathdb:::srch_taxon$zebrafish

## ----org_dataset--------------------------------------------------------------
org_dataset <- "hsapiens_gene_ensembl"

## ----list_tables, eval=FALSE--------------------------------------------------
# list_tables(org_dataset = org_dataset)

## ----table_print, echo = FALSE------------------------------------------------
pathdb:::human_tables

## ----get_table, eval=FALSE----------------------------------------------------
# gene_info <- get_table(org_dataset = org_dataset, table = "geneInfo")
# head(gene_info[, c("ensembl_gene_id", "symbol", "chromosome_name",
#                  "start_position", "gene_biotype")])

## ----print_genes, echo=FALSE--------------------------------------------------
head(pathdb:::human_genes[, c("ensembl_gene_id", "symbol", "chromosome_name",
                            "start_position", "gene_biotype")])

## ----small_tables, eval = FALSE-----------------------------------------------
# head(get_table(org_dataset = org_dataset, table = "idIndex"))
# 
# src <- get_table(org_dataset = org_dataset, table = "source")
# head(src[, c("Category", "Source", "Version")])

## ----small_tables_print, echo = FALSE-----------------------------------------
pathdb:::id_index
pathdb:::src

## ----gene_info, eval=FALSE----------------------------------------------------
# gene_info <- get_genes(org_dataset = org_dataset, genes = rownames(hypoxia_reads))
# head(gene_info[, 1:5])

## ----print_info, echo=FALSE---------------------------------------------------
head(pathdb:::hypoxia_genes[, 1:5])

## ----get_categories, eval = FALSE---------------------------------------------
# categories <- path_categories(org_dataset = org_dataset)
# head(categories, n = 10)
# nrow(categories)

## ----print_categories, echo=FALSE---------------------------------------------
head(pathdb:::categories, n = 10)
nrow(pathdb:::categories)

## ----gene_paths, eval=FALSE---------------------------------------------------
# path_info <- get_pathways(org_dataset = org_dataset,
#                           genes = rownames(hypoxia_reads),
#                           category = "GOBP")
# head(path_info[, c("category", "description", "n")])

## ----print_paths, echo=FALSE--------------------------------------------------
head(pathdb:::hypoxia_paths[, c("category", "description", "n")])

## ----keep_genes, eval = FALSE-------------------------------------------------
# path <- get_pathways(org_dataset = org_dataset,
#                      genes = c("TP53", "BRCA1", "EGFR"),
#                      category = "KEGG",
#                      keep_genes = TRUE)
# head(path[, c("gene", "description")])

## ----keep_genes_print, echo = FALSE-------------------------------------------
pathdb:::keep_genes

## ----gene_names---------------------------------------------------------------
head(rownames(hypoxia_reads))

## ----conv_vector, eval=FALSE--------------------------------------------------
# conv_table <- convert_id(genes = rownames(hypoxia_reads), org_dataset = org_dataset)
# head(conv_table)

## ----print_conv_vector, echo=FALSE--------------------------------------------
head(pathdb:::conversion_vector)

## ----conv_entrez, eval=FALSE--------------------------------------------------
# conv_entrez <- convert_id(genes = rownames(hypoxia_reads), org_dataset = org_dataset,
#                           id_type = "entrez")
# head(conv_entrez)

## ----print_conv_entrez, echo = FALSE------------------------------------------
pathdb:::conv_entrez

## ----conv_data, eval=FALSE----------------------------------------------------
# hypoxia_conv <- convert_id(
#   genes = rownames(hypoxia_reads),
#   data = hypoxia_reads,
#   org_dataset = org_dataset,
#   multiple_map = "sum",  # or "mean", "median", "max", "max_sd"
#   keep_unmatched = TRUE  # default; FALSE removes genes that cannot be converted
# )
# head(hypoxia_conv)

## ----print_conv_data, echo=FALSE----------------------------------------------
hypoxia_conv <- pathdb:::conversion_data
head(hypoxia_conv)

## ----process_example----------------------------------------------------------
nrow(hypoxia_conv)

processed_data <- process_data(
  data = hypoxia_conv,
  missing_value = "geneMedian",
  min_cpm = 0.5,
  n_min_samples = 2
)

nrow(processed_data)

## ----cache, eval = FALSE------------------------------------------------------
# conn <- connect_database("nnaja_gene_ensembl")   # Indian cobra: small, quick
# DBI::dbGetQuery(conn, "select symbol, chromosome_name from geneInfo limit 5;")
# DBI::dbDisconnect(conn)                          # close when done
# 
# pathdb_cache()                                   # downloaded files and their size
# clear_cache("nnaja_gene_ensembl")                # delete one database
# clear_cache(all = TRUE)                          # delete all downloaded files

## ----deprecated, eval = FALSE-------------------------------------------------
# # pathdb 0.1.0 code still works, with warnings:
# pf <- path_filter(species_id = 99, category = "GOBP")   # Indian cobra
# 
# # Now: use the dataset name, from search_species("Indian cobra")
# gene_sets <- T2G_prep("nnaja_gene_ensembl", category = "GOBP")

