function doLogin() {
  const testUsername = "admin"; // Ganti dengan username di sheet users
  const testPassword = "admin"; // Ganti dengan password plain-text saat register

  // Step 1: Tes Hash mandiri di memori (tanpa lewat Sheets)
  const freshHash = Hash.make(testPassword);
  Logger.log("1. Test Memori (Harus true): " + Hash.check(testPassword, freshHash));

  // Step 2: Cek hasil pembacaan dari fungsi read() Anda
  const result = read("users", { username: testUsername, with_password: true });
  Logger.log("2. Raw read() result: " + JSON.stringify(result));

  if (!result.status || !result.data || result.data.length === 0) {
    Logger.log("STOP: User tidak ditemukan oleh fungsi read(). Cek nama kolom atau filter read().");
    return;
  }

  const user = result.data[0];
  Logger.log("3. Keys objek user: " + Object.keys(user).join(", "));
  Logger.log("4. Tipe data user.password: " + typeof user.password);
  Logger.log("5. Isi persis user.password: [" + user.password + "]");

  // Step 3: Pecah komponen hash yang terbaca dari sheet
  const parts = String(user.password || "").split("$");
  Logger.log("6. Jumlah bagian split('$') (Harus 5): " + parts.length);
  parts.forEach((p, idx) => Logger.log(`   parts[${idx}]: "${p}" (len: ${p.length})`));

  // Step 4: Tes Hash.check dengan data dari sheet
  Logger.log("7. Hasil Hash.check(sheet): " + Hash.check(testPassword, user.password));
}