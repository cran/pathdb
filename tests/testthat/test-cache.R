# options and IDEP_DATABASE before a test, to restore them afterwards
save_settings <- function() {
    list(opts = options(pathdb.db_version = NULL, pathdb.cache_dir = NULL),
         idep = Sys.getenv("IDEP_DATABASE", unset = NA))
}
restore_settings <- function(s) {
    options(s$opts)
    if (is.na(s$idep)) Sys.unsetenv("IDEP_DATABASE") else
        Sys.setenv(IDEP_DATABASE = s$idep)
}

test_that("each non-default release gets its own folder", {
    s <- save_settings()
    on.exit(restore_settings(s))
    Sys.unsetenv("IDEP_DATABASE")

    base <- tools::R_user_dir("pathdb", which = "cache")

    # default data115 in a subfolder, data113 in the base folder
    expect_equal(cache_dir(create = FALSE), file.path(base, "data115"))
    options(pathdb.db_version = "data113")
    expect_equal(cache_dir(create = FALSE), base)
    options(pathdb.db_version = "data115")
    expect_equal(cache_dir(create = FALSE), file.path(base, "data115"))

    # a folder chosen with options(pathdb.cache_dir) works the same way
    options(pathdb.cache_dir = "C:/my/folder")
    expect_equal(cache_dir(create = FALSE), "C:/my/folder/data115")
    options(pathdb.db_version = "data113")
    expect_equal(cache_dir(create = FALSE), "C:/my/folder")
})

# a fake local iDEP folder: IDEP_DATABASE/data115/demo/orgInfo.db and
# IDEP_DATABASE/data115/db/<species>.db, with one species "fake_gene_ensembl"
make_idep <- function(root, species_file = TRUE, release = "data115") {
    rel <- file.path(root, release)
    dir.create(file.path(rel, "demo"), recursive = TRUE)
    dir.create(file.path(rel, "db"))
    conn <- DBI::dbConnect(RSQLite::SQLite(),
                           file.path(rel, "demo", "orgInfo.db"))
    DBI::dbWriteTable(conn, "orgInfo", data.frame(
        ensembl_dataset = "fake_gene_ensembl", file = "fake__Fake.db"))
    DBI::dbDisconnect(conn)
    if (species_file) make_species_db(file.path(rel, "db", "fake__Fake.db"))
    rel
}
make_species_db <- function(path) {
    conn <- DBI::dbConnect(RSQLite::SQLite(), path)
    DBI::dbWriteTable(conn, "geneInfo", data.frame(ensembl_gene_id = "G1"))
    DBI::dbDisconnect(conn)
}
# IDEP_DATABASE and pathdb's own folder in temporary folders;
# undo with end_idep()
start_idep <- function() {
    d <- list(settings = save_settings(), root = tempfile("idep"),
              own = tempfile("pathdb_own"))
    dir.create(d$own)
    Sys.setenv(IDEP_DATABASE = d$root)
    options(pathdb.cache_dir = d$own, pathdb.db_version = "data115")
    d
}
end_idep <- function(d) {
    restore_settings(d$settings)
    unlink(c(d$root, d$own), recursive = TRUE)
}

test_that("the iDEP folder is used only if iDEP installed the release", {
    d <- start_idep()
    on.exit(end_idep(d))
    expect_null(idep_dir())                     # folder missing
    rel <- make_idep(d$root)
    expect_equal(idep_dir(), rel)
    options(pathdb.db_version = "data113")      # release not installed
    expect_null(idep_dir())
    rel113 <- make_idep(d$root, release = "data113")
    expect_equal(idep_dir(), rel113)           # each release on its own
    Sys.unsetenv("IDEP_DATABASE")
    options(pathdb.db_version = "data115")
    expect_null(idep_dir())
})

test_that("pathdb reads iDEP's files and leaves its own folder empty", {
    d <- start_idep()
    on.exit(end_idep(d))
    rel <- make_idep(d$root)
    before <- file.info(list.files(rel, recursive = TRUE, full.names = TRUE))

    conn <- open_database()
    expect_equal(normalizePath(conn@dbname),
                 normalizePath(file.path(rel, "demo", "orgInfo.db")))
    DBI::dbDisconnect(conn)
    expect_equal(list_tables("fake_gene_ensembl"), "geneInfo")
    conn <- suppressMessages(connect_database("fake_gene_ensembl"))
    expect_error(DBI::dbExecute(conn, "create table x (a integer);"),
                 "readonly")
    DBI::dbDisconnect(conn)

    # nothing in iDEP's folder changed, nothing written to pathdb's folder
    after <- file.info(list.files(rel, recursive = TRUE, full.names = TRUE))
    expect_equal(after[, c("size", "mtime")], before[, c("size", "mtime")])
    expect_length(list.files(d$own, recursive = TRUE), 0)
})

test_that("a missing species is saved in iDEP's db folder", {
    d <- start_idep()
    on.exit(end_idep(d))
    rel <- make_idep(d$root, species_file = FALSE)
    src <- tempfile(fileext = ".db")
    make_species_db(src)
    gz <- R.utils::gzip(src, destname = tempfile(fileext = ".gz"))
    local_mocked_bindings(download_db = function(url, destfile) {
        expect_match(url, "data115/db/fake__Fake.db.gz$")
        file.copy(gz, destfile)
        invisible(destfile)
    })

    conn <- suppressMessages(open_database("fake_gene_ensembl"))
    DBI::dbDisconnect(conn)
    expect_equal(list.files(file.path(rel, "db")), "fake__Fake.db")
    expect_length(list.files(d$own, recursive = TRUE), 0)
})

test_that("pathdb_cache lists iDEP's files; clear_cache never deletes them", {
    d <- start_idep()
    on.exit(end_idep(d))
    rel <- make_idep(d$root)
    expect_message(cache <- pathdb_cache(), "iDEP database folder")
    expect_setequal(cache$file, c("orgInfo.db", "fake__Fake.db"))
    expect_message(clear_cache(all = TRUE, ask = FALSE), "never deleted")
    expect_true(file.exists(file.path(rel, "db", "fake__Fake.db")))
    expect_true(file.exists(file.path(rel, "demo", "orgInfo.db")))
})

test_that("invalid release names are rejected", {
    s <- save_settings()
    on.exit(restore_settings(s))
    options(pathdb.db_version = "latest")
    expect_error(db_release(), "release name")
    options(pathdb.db_version = c("data113", "data115"))
    expect_error(db_release(), "release name")
})

test_that("a folder holding another release is not used", {
    dir <- tempfile("pathdb_release")
    dir.create(dir)
    on.exit(unlink(dir, recursive = TRUE))
    writeLines("data113", file.path(dir, "pathdb_release.txt"))

    expect_silent(check_release(dir, "data113"))
    expect_error(check_release(dir, "data115"),
                 "holds release data113, but release data115")
})

test_that("database files not downloaded by pathdb are refused", {
    s <- save_settings()
    dir <- tempfile("pathdb_local")
    dir.create(dir)
    on.exit({
        restore_settings(s)
        unlink(dir, recursive = TRUE)
    })

    # an empty folder is fine
    expect_silent(check_release(dir, "data113"))
    # a copied local database (no release file) is refused ...
    file.create(file.path(dir, "orgInfo.db"))
    expect_error(check_release(dir, "data113"), "not downloaded by pathdb")

    # ... also by connect_database(), before anything is read or downloaded
    Sys.unsetenv("IDEP_DATABASE")
    options(pathdb.cache_dir = dir)
    options(pathdb.db_version = "data113")
    expect_error(open_database(), "not downloaded by pathdb")
    expect_equal(file.size(file.path(dir, "orgInfo.db")), 0)
})

test_that("pathdb_cache lists files", {
    cache <- suppressMessages(pathdb_cache())
    expect_s3_class(cache, "data.frame")
    expect_named(cache, c("file", "size_MB", "modified"))
})
