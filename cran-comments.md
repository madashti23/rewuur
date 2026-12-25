## Submission

This is the first submission of `rewuur` 0.1.0, a small R client for the
Rewuu Feedback Forms REST API. It lists and reads customer feedback
conversations and sends events to a published form.

## R CMD check results

R CMD check results are filled in from the GitHub Actions run below.

## Notes

The package reads the API key from the `REWUU_API_KEY` environment variable
and contains no credentials. Examples are wrapped in `\dontrun{}` and the
tests make no network requests to the Rewuu API.
