#import "../../src/contact.typ": contact-link

// Every accepted input form of a contact field gives the same link and shown text.
#let check(name, value, dest, shown, labeled: false) = {
  let item = contact-link(name, value, labeled: labeled)
  assert.eq(item.dest, dest)
  assert.eq(item.body.text, shown)
}

#for value in ("stuxf", "@stuxf", "github.com/stuxf", "https://github.com/stuxf") {
  check("github", value, "https://github.com/stuxf", "github.com/stuxf")
}
#check("github", "HTTPS://GitHub.com/stuxf", "HTTPS://GitHub.com/stuxf", "GitHub.com/stuxf")
#check("github", "www.github.com/stuxf", "https://www.github.com/stuxf", "www.github.com/stuxf")
#check("gitlab", "http://gitlab.com/stuxf", "http://gitlab.com/stuxf", "gitlab.com/stuxf")
#check("linkedin", "stuxf", "https://linkedin.com/in/stuxf", "linkedin.com/in/stuxf")
#check("dblp", "l/YannLeCun", "https://dblp.org/pid/l/YannLeCun", "dblp.org/pid/l/YannLeCun")
#check("dblp", "dblp.org/pid/l/YannLeCun", "https://dblp.org/pid/l/YannLeCun", "dblp.org/pid/l/YannLeCun")
#assert.eq(contact-link("github", ""), none)

#check("forgejo", "git.example.org/stuxf", "https://git.example.org/stuxf", "git.example.org/stuxf")
#check("forgejo", "https://git.example.org/stuxf", "https://git.example.org/stuxf", "git.example.org/stuxf")
#check("personal-site", "https://stuxf.dev/", "https://stuxf.dev/", "stuxf.dev")

#for value in (
  "@stuxf@mastodon.social",
  "stuxf@mastodon.social",
  "mastodon.social/@stuxf",
  "https://mastodon.social/@stuxf",
) {
  check("mastodon", value, "https://mastodon.social/@stuxf", "@stuxf@mastodon.social")
}
#for value in ("stuxf.bsky.social", "@stuxf.bsky.social", "https://bsky.app/profile/stuxf.bsky.social") {
  check("bluesky", value, "https://bsky.app/profile/stuxf.bsky.social", "@stuxf.bsky.social")
}
#for value in ("@stuxf:matrix.org", "stuxf:matrix.org", "https://matrix.to/#/@stuxf:matrix.org") {
  check("matrix", value, "https://matrix.to/#/@stuxf:matrix.org", "@stuxf:matrix.org")
}

#for value in ("AbC123xyz", "https://scholar.google.com/citations?user=AbC123xyz&hl=en") {
  let dest = "https://scholar.google.com/citations?user=AbC123xyz"
  check("google-scholar", value, dest, "Google Scholar: AbC123xyz", labeled: true)
}
#for value in ("ABCD1234", "https://threema.id/ABCD1234") {
  check("threema", value, "https://threema.id/ABCD1234", "Threema: ABCD1234", labeled: true)
}
#assert.eq(contact-link("signal", "stuxf.01", labeled: true), "Signal: stuxf.01")
#let discord = ("stuxf", "https://discord.com/users/123456789012345678")
#check("discord", discord, "https://discord.com/users/123456789012345678", "Discord: stuxf", labeled: true)

#assert.eq(contact-link("discord", ""), none)
