import '../models/materi_model.dart';

class MateriData {
  MateriData._();

  static final List<ChapterModel> chapters = [
    // 1. TIPOGRAFI
    const ChapterModel(
      id: 'tipografi',
      title: 'Tipografi',
      introText:
          'Pernah melihat desain yang bagus, tapi tulisannya malah susah dibaca? Nah, di sinilah tipografi berperan.\n\nDengan mempelajari tipografi, kamu akan memahami cara memilih jenis huruf, mengatur ukuran, jarak, dan susunan teks agar desain tidak hanya terlihat menarik, tetapi juga mudah dipahami.',
      calloutText:
          'Yuk, pelajari tipografi dan temukan bagaimana huruf bisa memengaruhi sebuah desain!',
      subTopics: [
        SubTopicModel(
          id: 'fungsi_tipografi',
          title: 'Fungsi Tipografi',
          subtitle: 'Ketahui alasan utama mengapa pengaturan huruf sangat vital dalam desain.',
          slides: [
            MateriSlide(
              title: 'Fungsi Tipografi',
              subtitle: 'Tipografi tidak hanya membuat tulisan terlihat bagus. Tipografi berfungsi untuk:',
              bulletPoints: [
                'Memudahkan membaca — teks yang tertata membuat informasi lebih nyaman dibaca.',
                'Menunjukkan informasi penting — ukuran atau ketebalan huruf dapat membuat bagian tertentu lebih menonjol.',
                'Membangun karakter desain — pilihan font dapat memberikan kesan formal, modern, santai, elegan, dan sebagainya.',
                'Menyampaikan pesan — bentuk dan susunan huruf dapat membantu memperkuat makna dari sebuah desain.',
              ],
            ),
            MateriSlide(
              title: 'Fungsi Tipografi',
              subtitle: 'Contoh sederhana:',
              exampleText:
                  'Bayangkan tulisan:\n\nPROMO BESAR!\n\nKalau dibuat besar dan tebal → perhatian kita langsung tertuju ke tulisan tersebut.\n\nSedangkan tulisan:\nBerlaku sampai 30 September\ndibuat lebih kecil karena sifatnya hanya informasi tambahan.',
              calloutText:
                  'Tipografi bukan sekadar memilih font yang bagus, tetapi membuat tulisan bekerja dengan baik dalam sebuah desain.',
              posterType: 'promo_besar',
            ),
          ],
        ),
        SubTopicModel(
          id: 'jenis_font',
          title: 'Jenis Font',
          subtitle: 'Pahami karakteristik Serif, Sans Serif, Script, dan Display.',
          slides: [
            MateriSlide(
              title: 'Jenis Tipografi',
              subtitle:
                  'Font memiliki karakter yang berbeda-beda. Karena itu, font harus dipilih sesuai dengan tujuan dan suasana desain.',
              comparisonCards: [
                ComparisonCardModel(
                  title: 'Serif',
                  description: 'Memiliki garis kecil atau kait di ujung huruf.',
                  kesan: 'klasik, elegan, formal, terpercaya.',
                  contoh: 'Times New Roman, Georgia.',
                  visualSamples: ['Georgia', 'Times New Roman'],
                ),
                ComparisonCardModel(
                  title: 'Sans Serif',
                  description: 'Tidak memiliki kait pada ujung huruf.',
                  kesan: 'sederhana, modern, bersih, dan mudah dibaca.',
                  contoh: 'Arial, Helvetica, Poppins.',
                  visualSamples: ['Arial', 'Helvetica', 'Poppins'],
                ),
              ],
            ),
            MateriSlide(
              title: 'Jenis Tipografi',
              subtitle:
                  'Font memiliki karakter yang berbeda-beda. Karena itu, font harus dipilih sesuai dengan tujuan dan suasana desain.',
              comparisonCards: [
                ComparisonCardModel(
                  title: 'Script',
                  description: 'Bentuknya menyerupai tulisan tangan atau tulisan sambung.',
                  kesan: 'elegan, personal, kreatif.',
                  contoh: 'tulisan pada undangan pernikahan atau logo tertentu.',
                  visualSamples: ['Coca-Cola', 'Max & Gaby'],
                ),
                ComparisonCardModel(
                  title: 'Display / Decorative',
                  description: 'Memiliki bentuk yang unik dan mencolok.',
                  kesan: 'playful, kreatif, berani, atau sesuai tema tertentu.',
                  contoh: 'judul poster film, poster acara, atau desain bertema khusus.',
                  visualSamples: ['Harry Potter', 'Festival Banner'],
                ),
              ],
              calloutText:
                  'Tidak ada font yang selalu paling bagus. Font yang tepat adalah font yang sesuai dengan pesan dan karakter desain.',
            ),
          ],
        ),
        SubTopicModel(
          id: 'headline',
          title: 'Headline',
          subtitle: 'Cara menyusun judul utama agar memikat pandangan pertama pembaca.',
          slides: [
            MateriSlide(
              title: 'Headline',
              subtitle:
                  'Headline adalah teks utama yang dibuat paling menonjol untuk menarik perhatian dan memberi tahu orang tentang inti informasi.\n\nBiasanya headline berada di bagian awal atau paling terlihat dalam sebuah desain. Headline berfungsi untuk:',
              bulletPoints: [
                '👀 Menarik perhatian pembaca.',
                '📌 Menunjukkan informasi utama.',
                '🧠 Memberikan gambaran singkat tentang isi desain.',
                '🗂️ Membantu pembaca mengetahui mana informasi yang paling penting.',
              ],
              posterType: 'dimsum',
            ),
            MateriSlide(
              title: 'Headline',
              subtitle: 'Misalnya kamu membuat poster makanan:',
              exampleText:
                  'DISKON 50% HARI INI!\nSemua menu pilihan\nBerlaku sampai pukul 21.00\n\n“DISKON 50% HARI INI!” adalah headline karena menjadi informasi yang paling ingin dilihat oleh pembaca.\n\nSedangkan:\nSemua menu pilihan\nBerlaku sampai pukul 21.00\nmerupakan informasi pendukung.',
              posterType: 'diskon',
            ),
            MateriSlide(
              title: 'Headline',
              subtitle: 'Bagaimana membuat Headline menarik?',
              exampleText:
                  'Gunakan ukuran, ketebalan, posisi, atau kontras yang membuat headline lebih menonjol dibandingkan teks lainnya.\n\nTapi ingat:',
              calloutText:
                  'Headline tidak harus besar dan ramai. Yang penting, pembaca langsung tahu: “Ini informasi utamanya.”',
            ),
          ],
        ),
      ],
    ),

    // 2. TATA LETAK
    const ChapterModel(
      id: 'tata_letak',
      title: 'Tata Letak',
      introText:
          'Pernah melihat desain yang isinya sudah lengkap, tapi kok tetap terasa berantakan? Bisa jadi masalahnya ada pada tata letak.\n\nDengan mempelajari tata letak, kamu akan memahami bagaimana mengatur posisi setiap elemen, menentukan mana yang harus lebih menonjol, dan membuat alur pandangan yang nyaman bagi pembaca.',
      calloutText:
          'Siap belajar menyusun elemen agar desainmu lebih rapi, jelas, dan enak dilihat?',
      subTopics: [
        SubTopicModel(
          id: 'hierarchy',
          title: 'Hierarchy',
          subtitle: 'Atur tingkatan informasi agar mata pembaca mengalir mulus.',
          slides: [
            MateriSlide(
              title: 'Hierarchy',
              subtitle:
                  'Hierarchy atau hierarki visual adalah cara mengatur elemen desain berdasarkan tingkat kepentingannya, sehingga mata pembaca tahu harus melihat bagian mana terlebih dahulu.\n\nDalam desain, tidak semua informasi harus terlihat sama besar atau sama mencolok. Fungsinya:',
              bulletPoints: [
                '👀 Menentukan fokus utama dalam desain.',
                '📌 Membedakan informasi penting dan pendukung.',
                '🧠 Membuat informasi lebih mudah dipahami.',
              ],
              posterType: 'hierarchy_demo',
            ),
            MateriSlide(
              title: 'Hierarchy',
              subtitle: 'Contoh Penerapan Hierarchy pada Poster Promo:',
              exampleText:
                  'Bayangkan poster promo:\n\nDISKON 50% ← paling besar\nSemua menu hari ini ← lebih kecil\nBerlaku sampai 21.00 ← paling kecil\n\nMata kita otomatis melihat “DISKON 50%” terlebih dahulu. Itulah hierarchy.',
              calloutText:
                  'Hierarchy membuat pembaca tahu: “Mana yang harus aku lihat dulu?”',
              posterType: 'pizza',
            ),
          ],
        ),
        SubTopicModel(
          id: 'alignment',
          title: 'Alignment',
          subtitle: 'Kerapian dan keterikatan visual antar teks dan grafis.',
          slides: [
            MateriSlide(
              title: 'Alignment',
              subtitle:
                  'Alignment adalah cara menyelaraskan posisi elemen-elemen desain agar memiliki hubungan yang jelas dan terlihat rapi. Elemen seperti teks, gambar, tombol, atau ikon sebaiknya tidak diletakkan secara asal.\n\nFungsinya — Alignment membantu:',
              bulletPoints: [
                'Membuat desain terlihat rapi dan teratur.',
                'Memudahkan mata mengikuti informasi.',
                'Membuat elemen-elemen terasa saling berhubungan.',
              ],
              calloutText:
                  'Alignment membuat elemen terlihat seperti memiliki “aturan tempat”.',
            ),
            MateriSlide(
              title: 'Alignment',
              subtitle: 'Contoh Alignment:',
              bulletPoints: [
                '1. Alignment Kiri + Icon — Semua elemen teks judul dan icon informasi disusun mulai dari sisi kiri agar lebih rapi dan mudah dibaca serta dipahami.',
                '2. Alignment Tengah (Center Alignment) — Tombol ajakan (misal: DAFTAR SEKARANG! / Quota Terbatas) dan teks pendukung diletakkan di tengah agar menjadi fokus utama.',
              ],
              calloutText:
                  'Alignment membuat elemen terlihat seperti memiliki “aturan tempat”.',
              posterType: 'alignment_demo',
            ),
          ],
        ),
        SubTopicModel(
          id: 'white_space',
          title: 'White Space',
          subtitle: 'Ruang bernapas yang membuat desain terasa elegan dan lega.',
          slides: [
            MateriSlide(
              title: 'White Space',
              subtitle:
                  'White Space adalah ruang kosong di antara elemen-elemen desain.\nDisebut white space, tetapi tidak harus berwarna putih. Yang dimaksud adalah area yang sengaja dibiarkan kosong agar desain tidak terlalu penuh.\n\nWhite space membantu:',
              bulletPoints: [
                'Membuat desain terasa lebih lega.',
                'Membantu pembaca fokus pada informasi penting.',
                'Memisahkan satu informasi dengan informasi lainnya.',
                'Membuat desain terlihat lebih bersih dan nyaman.',
              ],
            ),
            MateriSlide(
              title: 'White Space',
              subtitle: 'Contoh White Space:',
              bulletPoints: [
                '1. Macro White Space (ruang antar elemen utama) — Ruang kosong di sekitar elemen utama seperti judul dan gambar, memberikan jarak yang cukup agar elemen tidak berdesakan.',
                '2. Micro White Space (jarak detail) — Jarak yang lebih kecil seperti spasi antar baris teks (leading), spasi antar paragraf, dan jarak antar ikon serta teks pendukungnya agar lebih rapi.',
              ],
              calloutText:
                  'Ruang kosong bukan berarti ruang yang terbuang. Justru ruang kosong membantu elemen penting terlihat lebih jelas.',
              posterType: 'white_space_demo',
            ),
          ],
        ),
      ],
    ),

    // 3. KOMPOSISI VISUAL
    const ChapterModel(
      id: 'komposisi_visual',
      title: 'Komposisi Visual',
      introText:
          'Pernah melihat sebuah desain yang elemennya sudah lengkap, tapi tetap terasa “kurang pas”? Bisa jadi masalahnya ada pada komposisi visual.\n\nDengan mempelajari komposisi visual, kamu akan memahami bagaimana membuat setiap elemen saling mendukung, sehingga desain tidak terasa terlalu kosong, terlalu penuh, atau membingungkan.',
      calloutText:
          'Siap belajar menyusun elemen agar desainmu lebih rapi, jelas, dan enak dilihat?',
      subTopics: [
        SubTopicModel(
          id: 'focal_point',
          title: 'Focal Point',
          subtitle: 'Titik pusat daya tarik yang menyedot perhatian pertama kali.',
          slides: [
            MateriSlide(
              title: 'Focal Point',
              subtitle:
                  'Focal point adalah bagian utama dalam desain yang paling menarik perhatian mata. Dalam sebuah desain, kita perlu menentukan elemen mana yang ingin dilihat terlebih dahulu oleh orang yang melihatnya.\n\nFungsinya — Focal point membantu:',
              bulletPoints: [
                'Menentukan pusat perhatian.',
                'Menonjolkan informasi atau objek yang paling penting.',
                'Membantu orang memahami pesan utama desain dengan cepat.',
              ],
              posterType: 'focal_demo',
            ),
            MateriSlide(
              title: 'Focal Point',
              subtitle: 'Contoh:',
              exampleText:
                  'Bayangkan poster makanan dengan banyak elemen.\nKalau gambar burger dibuat paling besar dan paling menonjol, mata kita akan langsung melihat burger tersebut sebelum melihat teks lainnya.\n\n➡️ Burger = focal point',
              calloutText:
                  'Focal point menjawab pertanyaan: “Apa yang harus dilihat pertama kali?”',
              posterType: 'focal_demo',
            ),
          ],
        ),
        SubTopicModel(
          id: 'keseimbangan',
          title: 'Keseimbangan',
          subtitle: 'Distribusi bobot visual simetris dan asimetris.',
          slides: [
            MateriSlide(
              title: 'Keseimbangan',
              subtitle:
                  'Keseimbangan adalah cara membagi atau menempatkan elemen visual agar desain terasa stabil dan tidak berat sebelah.\nKeseimbangan bukan berarti semua elemen harus memiliki ukuran yang sama.\n\nFungsinya — Keseimbangan membantu:',
              bulletPoints: [
                'Membuat desain terasa stabil dan nyaman dilihat.',
                'Menghindari satu sisi desain terasa terlalu penuh.',
                'Membuat hubungan antar elemen terasa lebih harmonis.',
              ],
              posterType: 'simetris_demo',
            ),
            MateriSlide(
              title: 'Keseimbangan',
              subtitle: 'Contoh Keseimbangan:',
              bulletPoints: [
                '1. Keseimbangan Simetris — Elemen visual didistribusikan secara merata di kedua sisi sumbu tengah, memberikan kesan formal, stabil, dan teratur.',
                '2. Keseimbangan Asimetris — Distribusi elemen visual yang tidak merata di sumbu tengah, namun tetap memiliki bobot visual yang sama (contoh: penggunaan gambar besar di satu sisi mengimbangi blok teks di sisi lain). Menciptakan kesan dinamis, modern, dan menarik.',
              ],
              calloutText:
                  'Keseimbangan bukan berarti sama rata, tetapi membuat keseluruhan desain terasa stabil.',
              posterType: 'asimetris_demo',
            ),
          ],
        ),
        SubTopicModel(
          id: 'irama',
          title: 'Irama',
          subtitle: 'Pengulangan dan aliran pandangan yang memandu pembaca.',
          slides: [
            MateriSlide(
              title: 'Irama',
              subtitle:
                  'Irama adalah pengulangan elemen visual secara teratur atau berpola sehingga mata dapat mengikuti alur dalam sebuah desain.\nElemen yang bisa diulang misalnya warna, bentuk, garis, gambar, atau ukuran.\n\nFungsinya — Irama membantu:',
              bulletPoints: [
                'Mengarahkan pergerakan mata.',
                'Membuat elemen-elemen terasa saling berhubungan.',
                'Memberikan kesan dinamis dan tidak monoton.',
              ],
            ),
            MateriSlide(
              title: 'Irama',
              subtitle: 'Contoh:',
              exampleText:
                  'Misalnya dalam sebuah poster terdapat pola:\n● ● ● ● ●\natau:\n★ → ★ → ★ → ★\n\nPengulangan tersebut menciptakan pola yang membuat mata mengikuti arah tertentu.',
              calloutText:
                  'Irama membuat desain terasa memiliki alur, seperti mata sedang “diajak berjalan” dari satu elemen ke elemen lainnya.',
              posterType: 'irama_demo',
            ),
          ],
        ),
      ],
    ),
  ];
}
