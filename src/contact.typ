#import "i18n.typ": translation
#import "links.typ": strip-scheme, web-text, web-url

// The kinds of contact values. Each turns a field's value into
// (shown, url, label): the text the header shows, the link behind it (none for
// plain text), and the name of the service, which labels a text that doesn't
// name the service itself (none for a text that does).

// Text shown as given.
#let plain(value) = (value, none, none)

// A value linked through a URI scheme, e.g. "tel:" for a phone number.
#let uri(scheme) = value => (value, scheme + value, none)

// A web address, e.g. a personal website or a profile on a self-hosted site
// (Forgejo).
#let web-address(value) = (web-text(value), web-url(value), none)

// A profile on a site with a fixed address, e.g. base "github.com/". Takes a
// bare username or ID ("stuxf"), or any address on the site ("github.com/stuxf",
// with or without https:// or www.), and shows the address without the scheme.
#let profile(base) = value => {
  let address = strip-scheme(value)
  let domain = lower(base.split("/").first())
  let folded = lower(address).trim("www.", at: start, repeat: false)
  let on-site = folded == domain or folded.starts-with(domain + "/")
  if not on-site { address = base + address.trim("@", at: start, repeat: false) }
  (address, if on-site { web-url(value) } else { "https://" + address }, none)
}

// A Mastodon account: @user@server, user@server or server/@user.
#let mastodon-account(value) = {
  let address = strip-scheme(value)
  let parts = if address.contains("/@") {
    address.split("/@").rev()
  } else {
    address.trim("@", at: start, repeat: false).split("@")
  }
  assert(parts.len() == 2, message: "mastodon must look like @user@server or server/@user, got: " + repr(value))
  let (user, server) = parts
  ("@" + user + "@" + server, "https://" + server + "/@" + user, none)
}

// A Bluesky handle: stuxf.bsky.social, @stuxf.bsky.social or bsky.app/profile/stuxf.bsky.social.
#let bluesky-handle(value) = {
  let handle = strip-scheme(value)
  if lower(handle).starts-with("bsky.app/profile/") { handle = handle.slice("bsky.app/profile/".len()) }
  handle = handle.trim("@", at: start, repeat: false)
  ("@" + handle, "https://bsky.app/profile/" + handle, none)
}

// A Matrix ID: @user:server, user:server or matrix.to/#/@user:server.
#let matrix-id(value) = {
  let id = strip-scheme(value)
  if lower(id).starts-with("matrix.to/#/") { id = id.slice("matrix.to/#/".len()) }
  id = "@" + id.trim("@", at: start, repeat: false)
  assert(id.contains(":"), message: "matrix must look like @user:server, got: " + repr(value))
  (id, "https://matrix.to/#/" + id, none)
}

// A Threema ID, or its threema.id address.
#let threema-id(value) = {
  let id = strip-scheme(value)
  if lower(id).starts-with("threema.id/") { id = id.slice("threema.id/".len()) }
  (id, "https://threema.id/" + id, "Threema")
}

// A Google Scholar profile: the user ID, or the profile address containing user=ID.
#let scholar-profile(value) = {
  let id = if value.contains("user=") { value.split("user=").at(1).split("&").first() } else { value }
  (id, "https://scholar.google.com/citations?user=" + id, "Google Scholar")
}

// A Signal or Discord username, shown as plain text. Neither link can be built
// from the username, so a link can be passed along: ("name", "https://..."),
// and the username shows with the link behind it.
#let messenger(label) = value => {
  if type(value) != array { return (value, none, label) }
  assert(
    value.len() == 2 and value.all(part => type(part) == str),
    message: lower(label) + " must be a username or (username, link), got: " + repr(value),
  )
  (value.at(0), value.at(1), label)
}

// Every contact field of resume(), in the order the header shows them, with
// the kind of value it takes. A field's name also names its icon in
// assets/icons/ and the icon's alt text under [icons] in lang/*.toml.
#let contact-fields = (
  pronouns: plain,
  phone: uri("tel:"),
  location: plain,
  nationality: plain,
  email: uri("mailto:"),
  github: profile("github.com/"),
  gitlab: profile("gitlab.com/"),
  codeberg: profile("codeberg.org/"),
  forgejo: web-address,
  linkedin: profile("linkedin.com/in/"),
  mastodon: mastodon-account,
  bluesky: bluesky-handle,
  matrix: matrix-id,
  signal: messenger("Signal"),
  threema: threema-id,
  discord: messenger("Discord"),
  personal-site: web-address,
  google-scholar: scholar-profile,
  researchgate: profile("researchgate.net/profile/"),
  dblp: profile("dblp.org/pid/"),
  orcid: profile("orcid.org/"),
)

// One contact field as the header shows it, or none for an empty value.
// labeled puts the service's name before a text that doesn't name it:
// "Signal: stuxf" instead of "stuxf".
#let contact-link(name, value, labeled: false) = {
  if value == "" { return none }
  let kind = contact-fields.at(name)
  let (shown, url, label) = kind(value)
  if labeled and label != none { shown = label + ": " + shown }
  if url == none { shown } else { link(url, shown) }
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

// The header's contact line: the fields of `values` (name: value) that are
// set, in the order of contact-fields. With icons, each item starts with its
// field's icon in `color`, its alt text in `lang`. Without, the services the
// text doesn't name get a label. A line can break only after a separator, so
// a wrapped line ends with "|" (or the bar) instead of starting with it.
#let contact-line(values, icons: true, color: black, lang: "en") = {
  for name in values.keys() {
    assert(name in contact-fields, message: "not a contact field: " + repr(name))
  }
  let items = contact-fields
    .keys()
    .map(name => (name, contact-link(name, values.at(name, default: ""), labeled: not icons)))
    .filter(((name, item)) => item != none)
  if not icons { return items.map(((name, item)) => box(item)).join("\u{a0}\u{a0}|  ") }
  let alt = translation(lang).icons
  items
    .enumerate()
    .map(((i, (name, item))) => box[#contact-icon(name, color, alt.at(name), separator: i > 0)#item])
    .join(contact-separator)
}
