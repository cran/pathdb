test_that("get_DEG checks its input", {
    counts <- as.matrix(hypoxia_reads[1:50, ])
    expect_error(get_DEG(counts[, 1, drop = FALSE]), "one column")
    expect_error(get_DEG(counts, groups = c("a", "a", "b")), "one value per column")
    expect_error(get_DEG(counts, groups = c("a", "b", "c", "c")), "two groups")
    expect_error(get_DEG(counts, groups = c("a", "a", "b", "b"), ref = "x"),
                 "ref must be one of")
    expect_error(get_DEG(counts, groups = c("a", "a", "b", "b"),
                         independent_filtering = NA),
                 "TRUE or FALSE")
    counts[1, 1] <- NA
    expect_error(get_DEG(counts, groups = c("a", "a", "b", "b")), "missing values")
})

test_that("get_DEG compares two groups with DESeq2", {
    skip_on_cran()
    skip_if_not_installed("DESeq2")

    counts <- process_data(hypoxia_reads[1:2000, ], min_cpm = 0.5,
                           n_min_samples = 2)
    res <- suppressMessages(
        get_DEG(counts, groups = c("MRS1220", "MRS1220", "vehicle", "vehicle"),
            ref = "vehicle"))
    expect_s3_class(res, "data.frame")
    expect_identical(rownames(res), rownames(counts))
    expect_named(res, c("baseMean", "log2FoldChange", "lfcSE", "stat",
                        "pvalue", "padj"))

    # groups from the column names give the same result
    auto <- suppressMessages(get_DEG(counts, ref = "vehicle_hypoxia"))
    expect_equal(auto$padj, res$padj)

    # the reference group sets the sign of the fold change
    flipped <- suppressMessages(
        get_DEG(counts, groups = c("MRS1220", "MRS1220", "vehicle", "vehicle"),
            ref = "MRS1220"))
    # (DESeq2 fits the model numerically: equal up to ~1e-6)
    expect_equal(flipped$log2FoldChange, -res$log2FoldChange,
                 tolerance = 1e-4)

    # without independent filtering, every gene with a p-value has a padj
    unfiltered <- suppressMessages(
        get_DEG(counts, groups = c("MRS1220", "MRS1220", "vehicle", "vehicle"),
            ref = "vehicle", independent_filtering = FALSE))
    expect_equal(unfiltered$pvalue, res$pvalue)
    expect_identical(is.na(unfiltered$padj), is.na(unfiltered$pvalue))
})
