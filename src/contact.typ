#import "links.typ": strip-scheme, web-url

// Contact helpers. Each takes the value of one contact field and returns the
// linked text shown in the header, or none for an empty value.

// A profile on a site with a fixed address, e.g. base "github.com/". Takes a
// bare username or ID ("stuxf"), or any address on the site ("github.com/stuxf",
// with or without https:// or www.), and shows the address without the scheme.
#let profile-item(value, base) = {
  if value == "" { return none }
  let address = strip-scheme(value)
  let domain = lower(base.split("/").first())
  let folded = lower(address).trim("www.", at: start, repeat: false)
  let on-site = folded == domain or folded.starts-with(domain + "/")
  if not on-site { address = base + address.trim("@", at: start, repeat: false) }
  link(if on-site { web-url(value) } else { "https://" + address }, address)
}

// A Mastodon account: @user@server, user@server or server/@user.
#let mastodon-item(value) = {
  if value == "" { return none }
  let address = strip-scheme(value)
  let parts = if address.contains("/@") {
    address.split("/@").rev()
  } else {
    address.trim("@", at: start, repeat: false).split("@")
  }
  assert(parts.len() == 2, message: "mastodon must look like @user@server or server/@user, got: " + repr(value))
  let (user, server) = parts
  link("https://" + server + "/@" + user, "@" + user + "@" + server)
}

// A Bluesky handle: stuxf.bsky.social, @stuxf.bsky.social or bsky.app/profile/stuxf.bsky.social.
#let bluesky-item(value) = {
  if value == "" { return none }
  let handle = strip-scheme(value)
  if lower(handle).starts-with("bsky.app/profile/") { handle = handle.slice("bsky.app/profile/".len()) }
  handle = handle.trim("@", at: start, repeat: false)
  link("https://bsky.app/profile/" + handle, "@" + handle)
}

// A Matrix ID: @user:server, user:server or matrix.to/#/@user:server.
#let matrix-item(value) = {
  if value == "" { return none }
  let id = strip-scheme(value)
  if lower(id).starts-with("matrix.to/#/") { id = id.slice("matrix.to/#/".len()) }
  id = "@" + id.trim("@", at: start, repeat: false)
  assert(id.contains(":"), message: "matrix must look like @user:server, got: " + repr(value))
  link("https://matrix.to/#/" + id, id)
}

// A service whose profile address isn't readable, shown as "Label: ID", or
// as the ID alone when labeled is false (an icon then names the service).
#let label-text(label, id, labeled) = if labeled { label + ": " + id } else { id }
#let labeled-item(label, id, url, labeled: true) = link(url, label-text(label, id, labeled))

// A Google Scholar profile: the user ID, or the profile address containing user=ID.
#let google-scholar-item(value, labeled: true) = {
  if value == "" { return none }
  let id = if value.contains("user=") { value.split("user=").at(1).split("&").first() } else { value }
  labeled-item("Google Scholar", id, "https://scholar.google.com/citations?user=" + id, labeled: labeled)
}

// A Threema ID, or its threema.id address.
#let threema-item(value, labeled: true) = {
  if value == "" { return none }
  let id = strip-scheme(value)
  if lower(id).starts-with("threema.id/") { id = id.slice("threema.id/".len()) }
  labeled-item("Threema", id, "https://threema.id/" + id, labeled: labeled)
}

// A Signal or Discord username, shown as plain text. Neither link can be built
// from the username, so a link can be passed along: ("name", "https://..."),
// and the username shows with the link behind it.
#let messenger-item(label, value, labeled: true) = {
  if value == "" { return none }
  if type(value) == array {
    assert(
      value.len() == 2 and value.all(part => type(part) == str),
      message: lower(label) + " must be a username or (username, link), got: " + repr(value),
    )
    labeled-item(label, value.at(0), value.at(1), labeled: labeled)
  } else {
    label-text(label, value, labeled)
  }
}

// With icons, contact items are separated by a drawn bar with contact-gap on
// each side, instead of the text "|".
#let contact-gap = 0.5em
#let contact-bar = 0.04em
#let contact-separator = context [#h(contact-gap)#box(
    baseline: 0.25em,
    width: contact-bar,
    height: 1em,
    fill: text.fill,
  )#h(contact-gap)#text(spacing: 0%)[ ]]

// The icon of a contact field, followed by a small gap. The icons in
// assets/icons/ (Font Awesome Free, CC BY 4.0, and dblp from Simple Icons, CC0)
// are drawn in the given color, with alt as the text screen readers read.
//
// After a separator, an invisible text "|" sits in the middle of the gap
// between the two items' text. PDF text extraction (pdftotext, pdfminer) starts
// a new block at a gap of about 1em, and the icon leaves a wider one, so
// without it an ATS would read each item as a block of its own, out of order.
// With it, the text reads "a | b", as on a resume without icons. Each half of
// the gap is (2 * contact-gap + contact-bar + 0.8em + 0.3em - the "|") / 2,
// about 0.93em, so contact-gap can't grow past 0.5em.
#let contact-icon(name, color, alt, separator: true) = {
  let svg = read("assets/icons/" + name + ".svg").replace("currentColor", color.to-hex())
  // Every icon fits a 0.8em square, so the gaps stay within the budget below.
  let icon = box(
    baseline: 0.1em,
    width: 0.8em,
    height: 0.8em,
    image(bytes(svg), format: "svg", width: 100%, height: 100%, fit: "contain", alt: alt),
  )
  let after = 0.3em
  if not separator { return [#icon#h(after)] }
  context {
    let pipe = text(fill: rgb(0, 0, 0, 0))[|]
    let (icon-width, pipe-width) = (measure(icon).width, measure(pipe).width)
    let before = 2 * contact-gap + contact-bar
    let shift = (before + icon-width + after - pipe-width) / 2 - before
    [#h(shift)#pipe#h(-shift - pipe-width)#icon#h(after)]
  }
}
