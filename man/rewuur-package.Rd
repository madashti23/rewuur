\name{rewuur-package}
\alias{rewuur}
\alias{rewuur-package}
\docType{package}
\title{R Client for the Rewuu Feedback Forms API}
\description{
A small client for the Rewuu Feedback Forms REST API. Rewuu Feedback Forms is
AI customer feedback software. This package lists and reads customer feedback
conversations and sends events to a published form, directly from R.
}
\details{
The REST API is at \code{https://rewuu.com/api/rest/v1}. Set the
\code{REWUU_API_KEY} environment variable to a Rewuu API key, created under
Settings, Integrations, API keys in the Rewuu dashboard. A read-only key can
list and read conversations; sending events needs a full-access key.

The main functions are \code{\link{rewuu_list_conversations}},
\code{\link{rewuu_get_conversation}}, and \code{\link{rewuu_send_event}}.
}
\seealso{
\code{\link{rewuu_list_conversations}}, \code{\link{rewuu_get_conversation}},
\code{\link{rewuu_send_event}}
}
\keyword{package}
