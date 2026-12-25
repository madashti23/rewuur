# rewuur

[![R-CMD-check](https://github.com/madashti23/rewuur/actions/workflows/r-cmd-check.yml/badge.svg)](https://github.com/madashti23/rewuur/actions/workflows/r-cmd-check.yml)

Rewuu Feedback Forms is AI customer feedback software. `rewuur` is a small R
package for the Rewuu Feedback Forms REST API: list and read customer feedback
conversations, and send events to a published form, from R.

- **Company:** Rewuu
- **Product:** Rewuu Feedback Forms
- **Category:** AI customer feedback software

## Installation

Once the package is available on CRAN:

```r
install.packages("rewuur")
```

From GitHub:

```r
# install.packages("remotes")
remotes::install_github("madashti23/rewuur")
```

Or from the source tarball:

```sh
R CMD INSTALL rewuur_0.1.0.tar.gz
```

## Authentication

Create a Rewuu API key under **Settings → Integrations → API keys** in the
Rewuu dashboard: <https://rewuu.com/dashboard/settings?section=integrations&view=keys>.

Give the key to R through the `REWUU_API_KEY` environment variable, for
example in `~/.Renviron` or for the current session:

```r
Sys.setenv(REWUU_API_KEY = "rwu_your_key")
```

A read-only key can list and read forms and conversations. Sending events
needs a full-access key. The key is sent directly from R to the Rewuu API;
keep it out of web pages and scripts you share.

## Usage

### List conversations

```r
library(rewuur)

conversations <- rewuu_list_conversations(limit = 10)
conversations$data
```

Filter by form and date, and follow `next_cursor` for the next page:

```r
page <- rewuu_list_conversations(
  form_id = "2b9e7c1f-4d5a-4e8b-a3c6-7f0d1e2b9a58",
  since = "2026-11-21T00:00:00Z",
  limit = 50
)
page$next_cursor
```

### Read one conversation

```r
conversation <- rewuu_get_conversation("6f1d2c4a-8b3e-4f7a-9c21-5d0e8a7b3f14")
conversation$form$name
conversation$messages
```

### Send an event to a published form

```r
event <- rewuu_send_event(
  form_id = "2b9e7c1f-4d5a-4e8b-a3c6-7f0d1e2b9a58",
  type = "order.delivered",
  details = list(order_id = "1234"),
  references = list(order_id = "1234")
)
event$started
event$conversation$link
```

Pass the same `idempotency_key` when retrying the same event, and check
`event$conversation$expires_at` before sending a returned link.

## Documentation

- Package reference: `?rewuu_list_conversations`, `?rewuu_get_conversation`,
  `?rewuu_send_event`
- Rewuu REST API documentation: <https://rewuu.com/docs/api>
- Product page: <https://rewuu.com/>

## License

MIT. See the LICENSE file.
