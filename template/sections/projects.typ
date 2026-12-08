#import "../package.typ": *

#section("projects")

#project(
  name: "Hyperschedule",
  // Role is optional. German has no text of its own here, so it gets the English one.
  role: tr(en: "Maintainer", id: "Pengelola"),
  // Dates is optional
  dates: dates-helper(start-date: "2023-11", end-date: "present"),
  // URL is also optional
  url: "hyperschedule.io",
)
#tr(
  en: [
    - Maintain open-source scheduler used by 7000+ users at the Claremont Consortium with TypeScript, React and MongoDB
      - Manage PR reviews, bug fixes, and coordinate with college for releasing scheduling data and over \$1500 of yearly funding
    - Ensure 99.99% uptime during peak loads of 1M daily requests during course registration through redundant servers
  ],
  de: [
    - Pflege eines quelloffenen Stundenplaners mit über 7000 Nutzern im Claremont Consortium, mit TypeScript, React und MongoDB
      - Verwaltung von PR-Reviews und Bugfixes; Abstimmung mit dem College über die Freigabe der Stundenplandaten und über 1500 US-Dollar Fördermittel im Jahr
    - Sicherstellung von 99,99~% Verfügbarkeit bei 1 Mio. Anfragen täglich zur Kurswahl dank redundanter Server
  ],
  id: [
    - Mengelola penjadwal sumber terbuka yang digunakan 7000+ pengguna di Claremont Consortium dengan TypeScript, React, dan MongoDB
      - Menangani tinjauan PR dan perbaikan bug, serta berkoordinasi dengan kampus untuk merilis data jadwal dan pendanaan tahunan lebih dari \$1500
    - Menjamin ketersediaan 99,99% untuk 1 juta permintaan harian saat pendaftaran kuliah lewat server redundan
  ],
)
