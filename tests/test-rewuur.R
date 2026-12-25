# Base R tests for rewuur: no test framework dependency, no network access.

library(rewuur)

expect_error <- function(expr, pattern) {
  message <- tryCatch(
    {
      expr
      NULL
    },
    error = function(e) conditionMessage(e)
  )
  stopifnot(!is.null(message), grepl(pattern, message))
  invisible(message)
}

# URL construction
stopifnot(identical(
  rewuur:::.rewuu_api_url("https://rewuu.com", "/conversations"),
  "https://rewuu.com/api/rest/v1/conversations"
))

# Base URL validation
expect_error(rewuur:::.rewuu_api_base("http://example.com"), "https://")
expect_error(rewuur:::.rewuu_api_base("https://example.com/api"), "https://")
stopifnot(identical(
  rewuur:::.rewuu_api_base("https://rewuu.com/"),
  "https://rewuu.com"
))

# UUID shape for generated idempotency keys
uuid <- rewuur:::.rewuu_uuid()
stopifnot(grepl(
  "^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$",
  uuid
))

# A missing API key is reported before any request is made
old_key <- Sys.getenv("REWUU_API_KEY", unset = NA_character_)
old_base <- Sys.getenv("REWUU_API_BASE", unset = NA_character_)
Sys.unsetenv("REWUU_API_KEY")
Sys.unsetenv("REWUU_API_BASE")

expect_error(rewuu_list_conversations(), "REWUU_API_KEY")
expect_error(rewuu_get_conversation("abc"), "REWUU_API_KEY")
expect_error(rewuu_send_event("form", "order.delivered", "text"), "REWUU_API_KEY")

# Inputs are validated before any request is made
expect_error(rewuu_list_conversations(api_key = "test-key", limit = 0), "limit")
expect_error(rewuu_list_conversations(api_key = "test-key", limit = 51), "limit")
expect_error(rewuu_list_conversations(api_key = "test-key", limit = 1.5), "limit")
expect_error(rewuu_list_conversations(api_key = "test-key", limit = "10"), "limit")
expect_error(rewuu_list_conversations(api_key = "test-key", form_id = ""), "form_id")
expect_error(rewuu_list_conversations(api_key = "test-key", since = 1), "since")
expect_error(rewuu_get_conversation("", api_key = "test-key"), "id")
expect_error(rewuu_send_event("", "order.delivered", "x", api_key = "test-key"), "form_id")
expect_error(rewuu_send_event("form", "", "x", api_key = "test-key"), "type")
expect_error(rewuu_send_event("form", "bad type", "x", api_key = "test-key"), "type")
expect_error(rewuu_send_event("form", "order.delivered", NULL, api_key = "test-key"), "details")
expect_error(rewuu_send_event("form", "order.delivered", 1, api_key = "test-key"), "details")
expect_error(
  rewuu_send_event("form", "order.delivered", "x", customer = "nope", api_key = "test-key"),
  "customer"
)
expect_error(
  rewuu_send_event("form", "order.delivered", "x", references = "nope", api_key = "test-key"),
  "references"
)
expect_error(
  rewuu_send_event(
    "form", "order.delivered", "x",
    idempotency_key = "has,comma", api_key = "test-key"
  ),
  "idempotency_key"
)
expect_error(
  rewuu_send_event(
    "form", "order.delivered", "x",
    idempotency_key = "has space", api_key = "test-key"
  ),
  "idempotency_key"
)

# A valid idempotency key is accepted and the call reaches network handling
expect_error(
  rewuu_send_event(
    "form", "order.delivered", "x",
    idempotency_key = "visit_42", api_key = "test-key",
    api_base = "https://127.0.0.1:1"
  ),
  "Could not reach the Rewuu API"
)

if (is.na(old_key)) {
  Sys.unsetenv("REWUU_API_KEY")
} else {
  Sys.setenv(REWUU_API_KEY = old_key)
}
if (is.na(old_base)) {
  Sys.unsetenv("REWUU_API_BASE")
} else {
  Sys.setenv(REWUU_API_BASE = old_base)
}
