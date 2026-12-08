#import "/src/lib.typ": *

// Entries with their optional fields left out, below a header without contact fields.
#show: resume.with(author: "Minimal Resume")

== Education

#edu(institution: "Example University", degree: "Computer Science")

== Projects

#project(name: "Name only")

#project(name: "URL only", url: "example.org")

#project(name: "Dates only", dates: "2024")

#project(name: "URL and dates", url: "example.org", dates: "2024")

#certificates(name: "Certificate", issuer: "Example Institute")
