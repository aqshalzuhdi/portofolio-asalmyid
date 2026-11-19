/**
 * Menghapus parameter internal server agar tidak bisa di-bypass dari request HTTP client
 */
function sanitizeClientPayload(rawPayload) {
  if (!rawPayload || typeof rawPayload !== "object") {
    return {};
  }

  // Nama key dalam huruf kecil untuk pengecekan case-insensitive
  const restrictedKeys = [
    "with_password",
    "withpassword",
    "filter[with_password]"
  ];

  function deepClean(obj) {
    if (Array.isArray(obj)) {
      return obj.map(deepClean);
    }

    if (obj && typeof obj === "object") {
      const cleanObj = {};

      Object.keys(obj).forEach(function (key) {
        const lowerKey = String(key).toLowerCase().trim();

        // Hapus jika cocok dengan daftar terlarang (misal: with_password, WITH_PASSWORD, filter[with_password])
        if (restrictedKeys.includes(lowerKey)) {
          return;
        }

        cleanObj[key] = deepClean(obj[key]);
      });

      return cleanObj;
    }

    return obj;
  }

  return deepClean(rawPayload);
}

function handleResponse(responseObject) {
  return ContentService.createTextOutput(JSON.stringify(responseObject))
    .setMimeType(ContentService.MimeType.JSON);
}

function generateSessionKey() {
  // Output contoh: "4a2b9c7d1e3f4g5h6i7j8k9l0m1n2o3p"
  return Utilities.getUuid().replace(/-/g, '');
}

function parseDateValue(value) {
  if (!value) return null;

  var str = String(value).trim();

  // Format M/YYYY atau MM/YYYY
  var monthYearMatch = str.match(/^(\d{1,2})\/(\d{4})$/);

  if (monthYearMatch) {
    var month = Number(monthYearMatch[1]);
    var year = Number(monthYearMatch[2]);

    if (month < 1 || month > 12) return null;

    return new Date(year, month - 1, 1).getTime();
  }

  // Format YYYY-MM-DD atau YYYY-MM-DD HH:mm:ss
  // Termasuk ISO datetime
  var timestamp = Date.parse(str);

  if (!isNaN(timestamp)) {
    return timestamp;
  }

  return null;
}

/**
 * Memformat objek Date.
 * 
 * @param {Date} date - Objek Date yang akan diformat.
 * @param {String} formatStr - String format (contoh: 'Y-m-d H:i:s', 'F j, Y').
 * @returns {String} String tanggal yang sudah diformat.
 */
function dateFormat(date, formatStr) {
  if (!(date instanceof Date) || isNaN(date.getTime())) {
    return "";
  }

  const days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  const daysShort = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  const monthsShort = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  // Fungsi pembantu untuk menambahkan angka 0 di depan (padding)
  const pad = (num, size = 2) => num.toString().padStart(size, '0');

  const formatMap = {
    // --- Hari ---
    'd': () => pad(date.getDate()),                     // Hari (01 - 31)
    'j': () => date.getDate().toString(),               // Hari tanpa awalan nol (1 - 31)
    'l': () => days[date.getDay()],                     // Nama hari lengkap
    'D': () => daysShort[date.getDay()],                // Nama hari singkat (3 huruf)
    'w': () => date.getDay().toString(),                // Angka hari dalam seminggu (0 untuk Minggu, 6 untuk Sabtu)
    'N': () => (date.getDay() === 0 ? 7 : date.getDay()).toString(), // Angka hari ISO (1 untuk Senin, 7 untuk Minggu)

    // --- Bulan ---
    'm': () => pad(date.getMonth() + 1),                // Bulan dengan awalan nol (01 - 12)
    'n': () => (date.getMonth() + 1).toString(),        // Bulan tanpa awalan nol (1 - 12)
    'F': () => months[date.getMonth()],                 // Nama bulan lengkap
    'M': () => monthsShort[date.getMonth()],            // Nama bulan singkat (3 huruf)

    // --- Tahun ---
    'Y': () => date.getFullYear().toString(),           // Tahun lengkap (4 digit)
    'y': () => date.getFullYear().toString().slice(-2), // Tahun singkat (2 digit terakhir)

    // --- Waktu ---
    'a': () => date.getHours() >= 12 ? 'pm' : 'am',     // am atau pm
    'A': () => date.getHours() >= 12 ? 'PM' : 'AM',     // AM atau PM
    'g': () => {                                        // Jam, format 12 jam tanpa awalan nol (1 - 12)
      let h = date.getHours() % 12;
      return (h === 0 ? 12 : h).toString();
    },
    'h': () => {                                        // Jam, format 12 jam dengan awalan nol (01 - 12)
      let h = date.getHours() % 12;
      return pad(h === 0 ? 12 : h);
    },
    'G': () => date.getHours().toString(),              // Jam, format 24 jam tanpa awalan nol (0 - 23)
    'H': () => pad(date.getHours()),                    // Jam, format 24 jam dengan awalan nol (00 - 23)
    'i': () => pad(date.getMinutes()),                  // Menit dengan awalan nol (00 - 59)
    's': () => pad(date.getSeconds()),                  // Detik dengan awalan nol (00 - 59)

    // --- Lainnya ---
    'O': () => {                                        // Selisih timezone terhadap Greenwich (GMT) tanpa titik dua (contoh: +0200)
      const offset = date.getTimezoneOffset();
      const sign = offset > 0 ? '-' : '+';
      const absOffset = Math.abs(offset);
      return sign + pad(Math.floor(absOffset / 60)) + pad(absOffset % 60);
    },
    'P': () => {                                        // Selisih timezone dengan titik dua (contoh: +02:00)
      const offset = date.getTimezoneOffset();
      const sign = offset > 0 ? '-' : '+';
      const absOffset = Math.abs(offset);
      return sign + pad(Math.floor(absOffset / 60)) + ':' + pad(absOffset % 60);
    }
  };

  return formatStr.replace(/[a-zA-Z]/g, (char) => {
    return formatMap[char] ? formatMap[char]() : char;
  });
}

function normalizeSearchValue(value) {
  if (value === null || value === undefined) return "";

  return String(value)
    .toLowerCase()
    .trim();
}

function getRelationValue(belongsToConfigs, row, relationPath) {
  var parts = relationPath.split('.');
  var relName = parts[0];
  
  var bConfig = null;
  for (var i = 0; i < belongsToConfigs.length; i++) {
    if (belongsToConfigs[i].propName === relName) {
      bConfig = belongsToConfigs[i];
      break;
    }
  }
  if (!bConfig) return null;
  
  var fkValue = row[bConfig.colIndex];
  var fkStr = (fkValue !== null && fkValue !== undefined) ? fkValue.toString() : "";
  var relObj = bConfig.lookupMap[fkStr];
  
  if (!relObj) return null;
  
  var currentVal = relObj;
  for (var p = 1; p < parts.length; p++) {
    if (currentVal === null || currentVal === undefined) return null;
    currentVal = currentVal[parts[p]];
  }
  
  return currentVal;
}

// Helper untuk mencocokkan string (mencegah error pada row kosong)
function isSearchMatch(cellValue, keyword) {
  if (keyword === null || keyword === undefined || keyword === "") return true;
  if (cellValue === null || cellValue === undefined) return false;
  
  return String(cellValue).toLowerCase().indexOf(String(keyword).toLowerCase()) !== -1;
}