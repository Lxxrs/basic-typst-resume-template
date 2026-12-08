#import "/src/lib.typ": *

// Indonesian: months, "Sekarang" for an ongoing role, "IPK" for the GPA, and section headings.
#show: resume.with(
  author: "Siti Rahayu",
  lang: "id",
  location: "Jakarta",
  email: "siti@example.org",
  profile-image: read("/template/assets/profile.jpg", encoding: none),
)

#section("education")

#edu(
  institution: "Universitas Indonesia",
  location: "Depok",
  dates: dates-helper(start-date: "2018-08", end-date: "2022-08"),
  degree: "Sarjana Ilmu Komputer",
  gpa: "3,85/4,00",
)

#section("work")

#work(
  title: "Pengembang Perangkat Lunak",
  company: "Contoh Teknologi",
  location: "Jakarta",
  dates: dates-helper(start-date: "2022-08", end-date: "present"),
)
- Membangun layanan pembayaran
#work(
  title: "Magang",
  company: "Startup Contoh",
  location: "Bandung",
  dates: dates-helper(start-date: "2021-06", end-date: "2021-12"),
)
