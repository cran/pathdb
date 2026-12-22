# Tests use pathdb's own folder, never a real local iDEP folder
# (IDEP_DATABASE); the iDEP tests set it to fake folders themselves.
old_idep <- Sys.getenv("IDEP_DATABASE", unset = NA)
Sys.unsetenv("IDEP_DATABASE")
withr::defer(
    if (!is.na(old_idep)) Sys.setenv(IDEP_DATABASE = old_idep),
    teardown_env()
)
