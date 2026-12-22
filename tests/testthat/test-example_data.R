test_that("arabidopsis_genes is a list of 20 TAIR gene IDs", {
    expect_type(arabidopsis_genes, "character")
    expect_length(arabidopsis_genes, 20)
    expect_true(all(grepl("^AT[1-5]G[0-9]{5}$", arabidopsis_genes)))
    expect_false(anyDuplicated(arabidopsis_genes) > 0)
})

test_that("example data of pathdb 0.1.0 are still available", {
    expect_equal(dim(hypoxia_deseq), c(13108L, 6L))
    expect_named(hypoxia_T2G, c("description", "gene"))
    expect_true(mean(grepl("^ENSG", rownames(hypoxia_deseq))) > 0.9)
})
