# rewuur --- R client for the Rewuu Feedback Forms REST API
# API documentation: https://rewuu.com/docs/api

.rewuu_default_base <- "https://rewuu.com"
.rewuu_user_agent <- "rewuur/0.1.0"

.rewuu_is_string <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
}

.rewuu_check_string <- function(x, name) {
  if (!.rewuu_is_string(x)) {
    stop(sprintf("`%s` must be a single non-empty string.", name), call. = FALSE)
  }
  x
}

.rewuu_api_base <- function(api_base = NULL) {
  if (is.null(api_base) || !.rewuu_is_string(api_base)) {
    api_base <- Sys.getenv("REWUU_API_BASE", unset = .rewuu_default_base)
  }
  api_base <- sub("/+$", "", api_base)
  if (!grepl("^https://[A-Za-z0-9.-]+(:[0-9]+)?$", api_base)) {
    stop(
      "`api_base` must be an https:// URL with no path, e.g. \"https://rewuu.com\".",
      call. = FALSE
    )
  }
  api_base
}

.rewuu_api_url <- function(base, path) {
  paste0(base, "/api/rest/v1", path)
}

.rewuu_api_key <- function(api_key = NULL) {
  if (!.rewuu_is_string(api_key)) {
    api_key <- Sys.getenv("REWUU_API_KEY", unset = "")
  }
  if (!.rewuu_is_string(api_key)) {
    stop(
      paste(
        "A Rewuu API key is required. Set the REWUU_API_KEY environment",
        "variable (create a key at",
        "https://rewuu.com/dashboard/settings?section=integrations&view=keys)."
      ),
      call. = FALSE
    )
  }
  if (grepl("[[:space:]]", api_key)) {
    stop("`api_key` must not contain whitespace.", call. = FALSE)
  }
  api_key
}

.rewuu_uuid <- function() {
  old_seed <- if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
    get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  } else {
    NULL
  }
  on.exit({
    if (is.null(old_seed)) {
      if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
        rm(".Random.seed", envir = .GlobalEnv)
      }
    } else {
      assign(".Random.seed", old_seed, envir = .GlobalEnv)
    }
  }, add = TRUE)

  hex <- function(n) {
    paste(sample(c(0:9, letters[1:6]), n, replace = TRUE), collapse = "")
  }
  paste(
    hex(8),
    hex(4),
    paste0("4", hex(3)),
    paste0(sample(c("8", "9", "a", "b"), 1L), hex(3)),
    hex(12),
    sep = "-"
  )
}

.rewuu_request <- function(path, api_key = NULL, api_base = NULL) {
  base <- .rewuu_api_base(api_base)
  key <- .rewuu_api_key(api_key)
  req <- httr2::request(.rewuu_api_url(base, path))
  req <- httr2::req_headers(
    req,
    Authorization = paste("Bearer", key),
    Accept = "application/json"
  )
  httr2::req_user_agent(req, .rewuu_user_agent)
}

.rewuu_perform <- function(req) {
  req <- httr2::req_error(req, is_error = function(resp) FALSE)
  resp <- tryCatch(
    httr2::req_perform(req),
    error = function(e) {
      stop(
        sprintf("Could not reach the Rewuu API: %s", conditionMessage(e)),
        call. = FALSE
      )
    }
  )
  status <- httr2::resp_status(resp)
  if (status >= 400L) {
    body <- tryCatch(
      httr2::resp_body_json(resp, simplifyVector = FALSE),
      error = function(e) NULL
    )
    code <- NULL
    message <- NULL
    if (is.list(body) && is.list(body$error)) {
      if (.rewuu_is_string(body$error$code)) code <- body$error$code
      if (.rewuu_is_string(body$error$message)) message <- body$error$message
    }
    detail <- if (!is.null(code) && !is.null(message)) {
      sprintf("%s: %s", code, message)
    } else if (!is.null(message)) {
      message
    } else if (!is.null(code)) {
      code
    } else {
      "no error details returned"
    }
    stop(
      sprintf("Rewuu API error (HTTP %d, %s).", status, detail),
      call. = FALSE
    )
  }
  httr2::resp_body_json(resp, simplifyVector = FALSE)
}

#' List Rewuu feedback conversations
#'
#' Lists conversations for the business that owns the API key, newest first,
#' using `GET /api/rest/v1/conversations`.
#'
#' @param form_id Optional form id. Limits the result to conversations for one
#'   form.
#' @param since Optional ISO 8601 date and time string, for example
#'   `"2026-11-21T00:00:00Z"`. Returns conversations that reached the business
#'   at or after this time.
#' @param limit A whole number from 1 to 50. Defaults to 20.
#' @param cursor Optional value of `next_cursor` from a previous page.
#' @param api_key Optional Rewuu API key. Defaults to the `REWUU_API_KEY`
#'   environment variable.
#' @param api_base Optional API base URL, an `https://` URL with no path.
#'   Defaults to the `REWUU_API_BASE` environment variable, or
#'   `"https://rewuu.com"`.
#' @return A list parsed from the JSON response. `data` holds the conversations
#'   and `next_cursor` is a cursor for the next page, or `NULL` on the last
#'   page.
#' @seealso [rewuu_get_conversation()], [rewuu_send_event()]
#' @examples
#' \dontrun{
#' conversations <- rewuu_list_conversations(limit = 10)
#' conversations$data
#' }
#' @export
rewuu_list_conversations <- function(form_id = NULL, since = NULL, limit = 20,
                                     cursor = NULL, api_key = NULL,
                                     api_base = NULL) {
  if (!is.null(form_id)) {
    form_id <- .rewuu_check_string(form_id, "form_id")
  }
  if (!is.null(since)) {
    since <- .rewuu_check_string(since, "since")
  }
  if (!is.null(cursor)) {
    cursor <- .rewuu_check_string(cursor, "cursor")
  }
  if (!is.numeric(limit) || length(limit) != 1L || is.na(limit) ||
      !is.finite(limit) || limit < 1 || limit > 50 ||
      limit != as.integer(limit)) {
    stop("`limit` must be a whole number from 1 to 50.", call. = FALSE)
  }
  req <- .rewuu_request(
    "/conversations",
    api_key = api_key,
    api_base = api_base
  )
  query <- list(limit = as.integer(limit))
  if (!is.null(form_id)) query$form_id <- form_id
  if (!is.null(since)) query$since <- since
  if (!is.null(cursor)) query$cursor <- cursor
  req <- do.call(httr2::req_url_query, c(list(req), query))
  .rewuu_perform(req)
}

#' Get one Rewuu feedback conversation
#'
#' Reads one conversation with the questions the form asked, the customer's
#' own answers and any details the customer chose to share, using
#' `GET /api/rest/v1/conversations/{id}`.
#'
#' @param id The conversation id.
#' @param api_key Optional Rewuu API key. Defaults to the `REWUU_API_KEY`
#'   environment variable.
#' @param api_base Optional API base URL, an `https://` URL with no path.
#'   Defaults to the `REWUU_API_BASE` environment variable, or
#'   `"https://rewuu.com"`.
#' @return A list parsed from the JSON response, with elements such as `id`,
#'   `form`, `status`, `submitted_at`, `customer`, `event`, `messages`, and
#'   `url`.
#' @seealso [rewuu_list_conversations()], [rewuu_send_event()]
#' @examples
#' \dontrun{
#' conversation <- rewuu_get_conversation(
#'   "6f1d2c4a-8b3e-4f7a-9c21-5d0e8a7b3f14"
#' )
#' conversation$messages
#' }
#' @export
rewuu_get_conversation <- function(id, api_key = NULL, api_base = NULL) {
  id <- .rewuu_check_string(id, "id")
  req <- .rewuu_request(
    "/conversations",
    api_key = api_key,
    api_base = api_base
  )
  req <- httr2::req_url_path_append(req, id)
  .rewuu_perform(req)
}

#' Send an event to a published Rewuu form
#'
#' Tells Rewuu about something that happened, using `POST /api/rest/v1/events`.
#' The named form's rules decide whether a conversation starts, and Rewuu
#' returns the link for your system to send. A full-access API key is
#' required.
#'
#' @param form_id The id of one of your published forms.
#' @param type Your event type, such as `"order.delivered"`. Letters, digits
#'   and `. _ : / -`, starting with a letter or digit, up to 200 characters.
#' @param details The facts the conversation is about, as a string of up to
#'   4,000 characters or a JSON object given as a list. Send only the facts
#'   the conversation is about, never names, contact details, health data or
#'   payment data.
#' @param occurred_at Optional date and time in ISO 8601 with a time zone.
#' @param customer Optional list with a `reference`, `email` and/or `phone`
#'   field, put here and not in `details`.
#' @param references Optional named list of IDs that come back with the
#'   conversation, up to 20 keys with text values.
#' @param idempotency_key Optional key of 1 to 128 visible ASCII characters
#'   without commas or spaces. A UUID is generated when this is `NULL`; send
#'   the same key again when retrying the same event.
#' @param api_key Optional Rewuu API key. Defaults to the `REWUU_API_KEY`
#'   environment variable.
#' @param api_base Optional API base URL, an `https://` URL with no path.
#'   Defaults to the `REWUU_API_BASE` environment variable, or
#'   `"https://rewuu.com"`.
#' @return A list parsed from the JSON response, with elements such as `event`,
#'   `started`, and `conversation` (including `link` and `expires_at`).
#' @seealso [rewuu_list_conversations()], [rewuu_get_conversation()]
#' @examples
#' \dontrun{
#' event <- rewuu_send_event(
#'   form_id = "2b9e7c1f-4d5a-4e8b-a3c6-7f0d1e2b9a58",
#'   type = "order.delivered",
#'   details = list(order_id = "1234")
#' )
#' event
#' }
#' @export
rewuu_send_event <- function(form_id, type, details, occurred_at = NULL,
                             customer = NULL, references = NULL,
                             idempotency_key = NULL, api_key = NULL,
                             api_base = NULL) {
  form_id <- .rewuu_check_string(form_id, "form_id")
  type <- .rewuu_check_string(type, "type")
  if (!grepl("^[A-Za-z0-9][A-Za-z0-9._:/-]{0,199}$", type)) {
    stop(
      paste(
        "`type` must start with a letter or digit and contain only letters,",
        "digits and . _ : / - (up to 200 characters)."
      ),
      call. = FALSE
    )
  }
  if (is.null(details) || !(is.character(details) || is.list(details))) {
    stop("`details` must be a string or a JSON object given as a list.", call. = FALSE)
  }
  if (is.character(details) &&
      (!.rewuu_is_string(details) || nchar(details) > 4000L)) {
    stop(
      "`details` text must be a single string of up to 4000 characters.",
      call. = FALSE
    )
  }
  if (!is.null(occurred_at)) {
    occurred_at <- .rewuu_check_string(occurred_at, "occurred_at")
  }
  if (!is.null(customer) && !is.list(customer)) {
    stop("`customer` must be a list.", call. = FALSE)
  }
  if (!is.null(references) && !is.list(references)) {
    stop("`references` must be a list.", call. = FALSE)
  }
  if (is.null(idempotency_key)) {
    idempotency_key <- .rewuu_uuid()
  } else {
    idempotency_key <- .rewuu_check_string(idempotency_key, "idempotency_key")
    if (nchar(idempotency_key, type = "bytes") > 128L ||
        grepl(",", idempotency_key, fixed = TRUE) ||
        grepl("[[:space:]]", idempotency_key) ||
        grepl("[^!-~]", idempotency_key)) {
      stop(
        paste(
          "`idempotency_key` must be 1 to 128 visible ASCII characters",
          "without commas or spaces."
        ),
        call. = FALSE
      )
    }
  }
  body <- list(form_id = form_id, type = type)
  if (!is.null(occurred_at)) body$occurred_at <- occurred_at
  body$details <- details
  if (!is.null(customer)) body$customer <- customer
  if (!is.null(references)) body$references <- references
  json <- jsonlite::toJSON(body, auto_unbox = TRUE, null = "null")
  req <- .rewuu_request("/events", api_key = api_key, api_base = api_base)
  req <- httr2::req_headers(req, `Idempotency-Key` = idempotency_key)
  req <- httr2::req_body_raw(req, as.character(json), type = "application/json")
  .rewuu_perform(req)
}
