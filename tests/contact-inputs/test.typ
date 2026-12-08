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
#check("codeberg", "stuxf", "https://codeberg.org/stuxf", "codeberg.org/stuxf")
#check("linkedin", "stuxf", "https://linkedin.com/in/stuxf", "linkedin.com/in/stuxf")
#check(
  "researchgate",
  "Stephen-Xu",
  "https://researchgate.net/profile/Stephen-Xu",
  "researchgate.net/profile/Stephen-Xu",
)
#check("dblp", "l/YannLeCun", "https://dblp.org/pid/l/YannLeCun", "dblp.org/pid/l/YannLeCun")
#check("dblp", "dblp.org/pid/l/YannLeCun", "https://dblp.org/pid/l/YannLeCun", "dblp.org/pid/l/YannLeCun")
#check("orcid", "0000-0002-1825-0097", "https://orcid.org/0000-0002-1825-0097", "orcid.org/0000-0002-1825-0097")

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

// The services whose text doesn't name them get a label without icons.
#for value in ("AbC123xyz", "https://scholar.google.com/citations?user=AbC123xyz&hl=en") {
  let dest = "https://scholar.google.com/citations?user=AbC123xyz"
  check("google-scholar", value, dest, "Google Scholar: AbC123xyz", labeled: true)
  check("google-scholar", value, dest, "AbC123xyz")
}
#for value in ("ABCD1234", "https://threema.id/ABCD1234") {
  check("threema", value, "https://threema.id/ABCD1234", "Threema: ABCD1234", labeled: true)
  check("threema", value, "https://threema.id/ABCD1234", "ABCD1234")
}
#assert.eq(contact-link("signal", "stuxf.01", labeled: true), "Signal: stuxf.01")
#assert.eq(contact-link("signal", "stuxf.01"), "stuxf.01")
#let discord = ("stuxf", "https://discord.com/users/123456789012345678")
#check("discord", discord, "https://discord.com/users/123456789012345678", "Discord: stuxf", labeled: true)
#check("discord", discord, "https://discord.com/users/123456789012345678", "stuxf")

// A label is only for a text that doesn't name its service.
#check("github", "stuxf", "https://github.com/stuxf", "github.com/stuxf", labeled: true)

#check("phone", "+1 (xxx) xxx-xxxx", "tel:+1 (xxx) xxx-xxxx", "+1 (xxx) xxx-xxxx")
#check("email", "stxu@hmc.edu", "mailto:stxu@hmc.edu", "stxu@hmc.edu")
#assert.eq(contact-link("location", "San Diego, CA"), "San Diego, CA")
#assert.eq(contact-link("pronouns", [they/them]), [they/them])

#for name in ("github", "discord", "location", "phone") { assert.eq(contact-link(name, ""), none) }
