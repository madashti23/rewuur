## Submission

This is the first submission of `rewuur` 0.1.0, a small R client for the
Rewuu Feedback Forms REST API. It lists and reads customer feedback
conversations and sends events to a published form.

## R CMD check results

Status: OK (0 errors, 0 warnings, 0 notes) with R 4.6.2 on Ubuntu,
`R CMD check --as-cran` via r-lib/actions/check-r-package@v2:

- GitHub Actions run: https://github.com/madashti23/rewuur/actions/runs/51818309362

## Notes

The package reads the API key from the `REWUU_API_KEY` environment variable
and contains no credentials. Examples are wrapped in `\dontrun{}` and the
tests make no network requests to the Rewuu API.
