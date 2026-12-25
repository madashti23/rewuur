\name{rewuu_list_conversations}
\alias{rewuu_list_conversations}
\title{List Rewuu Feedback Conversations}
\description{
Lists conversations for the business that owns the API key, newest first,
using \code{GET /api/rest/v1/conversations}.
}
\usage{
rewuu_list_conversations(
  form_id = NULL,
  since = NULL,
  limit = 20,
  cursor = NULL,
  api_key = NULL,
  api_base = NULL
)
}
\arguments{
  \item{form_id}{Optional form id. Limits the result to conversations for one form.}
  \item{since}{Optional ISO 8601 date and time string, for example \code{"2026-11-21T00:00:00Z"}. Returns conversations that reached the business at or after this time.}
  \item{limit}{A whole number from 1 to 50. Defaults to 20.}
  \item{cursor}{Optional value of \code{next_cursor} from a previous page.}
  \item{api_key}{Optional Rewuu API key. Defaults to the \code{REWUU_API_KEY} environment variable.}
  \item{api_base}{Optional API base URL, an \code{https://} URL with no path. Defaults to the \code{REWUU_API_BASE} environment variable, or \code{"https://rewuu.com"}.}
}
\value{
A list parsed from the JSON response. \code{data} holds the conversations and
\code{next_cursor} is a cursor for the next page, or \code{NULL} on the last
page.
}
\details{
The API key is sent as a bearer token from R, never from a web page. A
read-only key can list and read conversations; sending events needs a
full-access key.
}
\seealso{
\code{\link{rewuu_get_conversation}}, \code{\link{rewuu_send_event}}
}
\examples{
\dontrun{
conversations <- rewuu_list_conversations(limit = 10)
conversations$data
}
}
\keyword{connector}
