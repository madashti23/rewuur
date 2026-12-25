\name{rewuu_send_event}
\alias{rewuu_send_event}
\title{Send an Event to a Published Rewuu Form}
\description{
Tells Rewuu about something that happened, using \code{POST /api/rest/v1/events}.
The named form's rules decide whether a conversation starts, and Rewuu
returns the link for your system to send. A full-access API key is required.
}
\usage{
rewuu_send_event(
  form_id,
  type,
  details,
  occurred_at = NULL,
  customer = NULL,
  references = NULL,
  idempotency_key = NULL,
  api_key = NULL,
  api_base = NULL
)
}
\arguments{
  \item{form_id}{The id of one of your published forms.}
  \item{type}{Your event type, such as \code{"order.delivered"}. Letters, digits and \code{. _ : / -}, starting with a letter or digit, up to 200 characters.}
  \item{details}{The facts the conversation is about, as a string of up to 4,000 characters or a JSON object given as a list. Send only the facts the conversation is about, never names, contact details, health data or payment data.}
  \item{occurred_at}{Optional date and time in ISO 8601 with a time zone.}
  \item{customer}{Optional list with a \code{reference}, \code{email} and/or \code{phone} field, put here and not in \code{details}.}
  \item{references}{Optional named list of IDs that come back with the conversation, up to 20 keys with text values.}
  \item{idempotency_key}{Optional key of 1 to 128 visible ASCII characters without commas or spaces. A UUID is generated when this is \code{NULL}; send the same key again when retrying the same event.}
  \item{api_key}{Optional Rewuu API key. Defaults to the \code{REWUU_API_KEY} environment variable.}
  \item{api_base}{Optional API base URL, an \code{https://} URL with no path. Defaults to the \code{REWUU_API_BASE} environment variable, or \code{"https://rewuu.com"}.}
}
\value{
A list parsed from the JSON response, with elements such as \code{event},
\code{started}, and \code{conversation} (including \code{link} and
\code{expires_at}).
}
\details{
The request sends an \code{Idempotency-Key} header. Retrying with the same key
and body replays the recorded result. A retry can return an expired link, so
check \code{expires_at} before sending it.
}
\seealso{
\code{\link{rewuu_list_conversations}}, \code{\link{rewuu_get_conversation}}
}
\examples{
\dontrun{
event <- rewuu_send_event(
  form_id = "2b9e7c1f-4d5a-4e8b-a3c6-7f0d1e2b9a58",
  type = "order.delivered",
  details = list(order_id = "1234")
)
event
}
}
\keyword{connector}
