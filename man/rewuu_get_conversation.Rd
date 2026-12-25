\name{rewuu_get_conversation}
\alias{rewuu_get_conversation}
\title{Get One Rewuu Feedback Conversation}
\description{
Reads one conversation with the questions the form asked, the customer's own
answers and any details the customer chose to share, using
\code{GET /api/rest/v1/conversations/\{id\}}.
}
\usage{
rewuu_get_conversation(id, api_key = NULL, api_base = NULL)
}
\arguments{
  \item{id}{The conversation id.}
  \item{api_key}{Optional Rewuu API key. Defaults to the \code{REWUU_API_KEY} environment variable.}
  \item{api_base}{Optional API base URL, an \code{https://} URL with no path. Defaults to the \code{REWUU_API_BASE} environment variable, or \code{"https://rewuu.com"}.}
}
\value{
A list parsed from the JSON response, with elements such as \code{id},
\code{form}, \code{status}, \code{submitted_at}, \code{customer},
\code{event}, \code{messages}, and \code{url}.
}
\details{
The \code{messages} element holds the form's questions (\code{from} equal to
\code{"rewuu"}) and the customer's answers (\code{from} equal to
\code{"customer"}), in order.
}
\seealso{
\code{\link{rewuu_list_conversations}}, \code{\link{rewuu_send_event}}
}
\examples{
\dontrun{
conversation <- rewuu_get_conversation(
  "6f1d2c4a-8b3e-4f7a-9c21-5d0e8a7b3f14"
)
conversation$messages
}
}
\keyword{connector}
