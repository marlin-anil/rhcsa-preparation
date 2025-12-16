diff "$NEW_LIST" "$OLD_LIST" >/dev/null

diff = membandingkan isi dua file baris demi baris.

$NEW_LIST = daftar terbaru file SUID/SGID hasil pencarian sekarang.

$OLD_LIST = daftar lama (hasil sebelumnya, disimpan di /root/sugidfiles.txt).

>/dev/null = artinya jangan tampilkan output ke layar (dibuang).
Jadi hanya hasil status exit-nya yang dipakai (0 = sama, 1 = beda).

2️⃣ if ! diff ...

Tanda seru ! artinya "tidak".

Jadi logikanya:

Jika hasil diff tidak sama (ada perbedaan) → jalankan perintah di dalam blok then.

Dengan kata lain:

“Kalau daftar baru berbeda dengan daftar lama, berarti ada file SUID/SGID baru yang muncul.”

3️⃣ logger "NEW SUID OR SGID FILES WERE FOUND"

Mengirim pesan ke system log (biasanya /var/log/messages atau bisa dicek dengan journalctl).

Jadi pesan ini akan muncul di log sistem agar administrator tahu ada file baru yang mencurigakan.

4️⃣ cp "$NEW_LIST" "$OLD_LIST"

Menyalin daftar terbaru ke daftar lama.

Tujuannya agar file referensi lama (sugidfiles.txt) ikut diperbarui dengan hasil terbaru.

5️⃣ fi

Menandakan akhir dari blok if.
