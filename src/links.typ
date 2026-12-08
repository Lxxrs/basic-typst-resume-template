// Web addresses: a link carries the full address, while its text shows the
// address without https://. Used by contact fields and by the URLs of
// projects and certificates.

// The full address for a link: https:// is added unless the value has a scheme.
#let web-url(url) = {
  let folded = lower(url)
  if folded.starts-with("http://") or folded.starts-with("https://") {
    url
  } else {
    "https://" + url
  }
}

// Removes a leading http:// or https:// (any case).
#let strip-scheme(url) = {
  let folded = lower(url)
  if folded.starts-with("https://") { url.slice(8) } else if folded.starts-with("http://") { url.slice(7) } else { url }
}

// A web address as the resume shows it: without https:// and a trailing "/".
#let web-text(url) = strip-scheme(url).trim("/", at: end)

// A web address, e.g. of a project, shown as web-text, while the link carries
// the full address.
#let web-link(value) = {
  if value == "" { return none }
  link(web-url(value), web-text(value))
}
