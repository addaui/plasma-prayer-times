.pragma library
.import "CityNames.js" as CityNames

// Offline city presets for the settings page. Coordinates are city centres;
// prayer times still use the device's local time zone.
var CITIES = [
    { id: "makkah", en: "Makkah", ar: "مكة المكرمة", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 21.4225, lon: 39.8262 },
    { id: "madinah", en: "Madinah", ar: "المدينة المنورة", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 24.4672, lon: 39.6111 },
    { id: "riyadh", en: "Riyadh", ar: "الرياض", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 24.7136, lon: 46.6753 },
    { id: "jeddah", en: "Jeddah", ar: "جدة", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 21.4858, lon: 39.1925 },
    { id: "dammam", en: "Dammam", ar: "الدمام", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 26.4207, lon: 50.0888 },
    { id: "taif", en: "Taif", ar: "الطائف", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 21.2703, lon: 40.4158 },
    { id: "abha", en: "Abha", ar: "أبها", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 18.2164, lon: 42.5053 },
    { id: "tabuk", en: "Tabuk", ar: "تبوك", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 28.3835, lon: 36.5662 },
    { id: "buraydah", en: "Buraydah", ar: "بريدة", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 26.3260, lon: 43.9750 },
    { id: "jazan", en: "Jazan", ar: "جازان", countryEn: "Saudi Arabia", countryAr: "السعودية", lat: 16.8892, lon: 42.5511 },

    { id: "cairo", en: "Cairo", ar: "القاهرة", countryEn: "Egypt", countryAr: "مصر", lat: 30.0444, lon: 31.2357 },
    { id: "alexandria", en: "Alexandria", ar: "الإسكندرية", countryEn: "Egypt", countryAr: "مصر", lat: 31.2001, lon: 29.9187 },
    { id: "dubai", en: "Dubai", ar: "دبي", countryEn: "UAE", countryAr: "الإمارات", lat: 25.2048, lon: 55.2708 },
    { id: "abudhabi", en: "Abu Dhabi", ar: "أبوظبي", countryEn: "UAE", countryAr: "الإمارات", lat: 24.4539, lon: 54.3773 },
    { id: "doha", en: "Doha", ar: "الدوحة", countryEn: "Qatar", countryAr: "قطر", lat: 25.2854, lon: 51.5310 },
    { id: "kuwait", en: "Kuwait City", ar: "مدينة الكويت", countryEn: "Kuwait", countryAr: "الكويت", lat: 29.3759, lon: 47.9774 },
    { id: "manama", en: "Manama", ar: "المنامة", countryEn: "Bahrain", countryAr: "البحرين", lat: 26.2285, lon: 50.5860 },
    { id: "muscat", en: "Muscat", ar: "مسقط", countryEn: "Oman", countryAr: "عُمان", lat: 23.5880, lon: 58.3829 },
    { id: "amman", en: "Amman", ar: "عمّان", countryEn: "Jordan", countryAr: "الأردن", lat: 31.9539, lon: 35.9106 },
    { id: "jerusalem", en: "Jerusalem", ar: "القدس", countryEn: "Palestine", countryAr: "فلسطين", lat: 31.7683, lon: 35.2137 },
    { id: "beirut", en: "Beirut", ar: "بيروت", countryEn: "Lebanon", countryAr: "لبنان", lat: 33.8938, lon: 35.5018 },
    { id: "damascus", en: "Damascus", ar: "دمشق", countryEn: "Syria", countryAr: "سوريا", lat: 33.5138, lon: 36.2765 },
    { id: "baghdad", en: "Baghdad", ar: "بغداد", countryEn: "Iraq", countryAr: "العراق", lat: 33.3152, lon: 44.3661 },
    { id: "sanaa", en: "Sanaa", ar: "صنعاء", countryEn: "Yemen", countryAr: "اليمن", lat: 15.3694, lon: 44.1910 },
    { id: "khartoum", en: "Khartoum", ar: "الخرطوم", countryEn: "Sudan", countryAr: "السودان", lat: 15.5007, lon: 32.5599 },

    { id: "casablanca", en: "Casablanca", ar: "الدار البيضاء", countryEn: "Morocco", countryAr: "المغرب", lat: 33.5731, lon: -7.5898 },
    { id: "algiers", en: "Algiers", ar: "الجزائر", countryEn: "Algeria", countryAr: "الجزائر", lat: 36.7538, lon: 3.0588 },
    { id: "tunis", en: "Tunis", ar: "تونس", countryEn: "Tunisia", countryAr: "تونس", lat: 36.8065, lon: 10.1815 },
    { id: "istanbul", en: "Istanbul", ar: "إسطنبول", countryEn: "Türkiye", countryAr: "تركيا", lat: 41.0082, lon: 28.9784 },
    { id: "ankara", en: "Ankara", ar: "أنقرة", countryEn: "Türkiye", countryAr: "تركيا", lat: 39.9334, lon: 32.8597 },
    { id: "tehran", en: "Tehran", ar: "طهران", countryEn: "Iran", countryAr: "إيران", lat: 35.6892, lon: 51.3890 },

    { id: "karachi", en: "Karachi", ar: "كراتشي", countryEn: "Pakistan", countryAr: "باكستان", lat: 24.8607, lon: 67.0011 },
    { id: "lahore", en: "Lahore", ar: "لاهور", countryEn: "Pakistan", countryAr: "باكستان", lat: 31.5204, lon: 74.3587 },
    { id: "islamabad", en: "Islamabad", ar: "إسلام آباد", countryEn: "Pakistan", countryAr: "باكستان", lat: 33.6844, lon: 73.0479 },
    { id: "delhi", en: "Delhi", ar: "دلهي", countryEn: "India", countryAr: "الهند", lat: 28.6139, lon: 77.2090 },
    { id: "mumbai", en: "Mumbai", ar: "مومباي", countryEn: "India", countryAr: "الهند", lat: 19.0760, lon: 72.8777 },
    { id: "hyderabad", en: "Hyderabad", ar: "حيدر آباد", countryEn: "India", countryAr: "الهند", lat: 17.3850, lon: 78.4867 },
    { id: "dhaka", en: "Dhaka", ar: "دكا", countryEn: "Bangladesh", countryAr: "بنغلاديش", lat: 23.8103, lon: 90.4125 },
    { id: "colombo", en: "Colombo", ar: "كولومبو", countryEn: "Sri Lanka", countryAr: "سريلانكا", lat: 6.9271, lon: 79.8612 },
    { id: "male", en: "Malé", ar: "مالي", countryEn: "Maldives", countryAr: "المالديف", lat: 4.1755, lon: 73.5093 },

    { id: "jakarta", en: "Jakarta", ar: "جاكرتا", countryEn: "Indonesia", countryAr: "إندونيسيا", lat: -6.2088, lon: 106.8456 },
    { id: "kualalumpur", en: "Kuala Lumpur", ar: "كوالالمبور", countryEn: "Malaysia", countryAr: "ماليزيا", lat: 3.1390, lon: 101.6869 },
    { id: "singapore", en: "Singapore", ar: "سنغافورة", countryEn: "Singapore", countryAr: "سنغافورة", lat: 1.3521, lon: 103.8198 },

    { id: "london", en: "London", ar: "لندن", countryEn: "United Kingdom", countryAr: "المملكة المتحدة", lat: 51.5074, lon: -0.1278 },
    { id: "paris", en: "Paris", ar: "باريس", countryEn: "France", countryAr: "فرنسا", lat: 48.8566, lon: 2.3522 },
    { id: "berlin", en: "Berlin", ar: "برلين", countryEn: "Germany", countryAr: "ألمانيا", lat: 52.5200, lon: 13.4050 },
    { id: "newyork", en: "New York", ar: "نيويورك", countryEn: "United States", countryAr: "الولايات المتحدة", lat: 40.7128, lon: -74.0060 },
    { id: "chicago", en: "Chicago", ar: "شيكاغو", countryEn: "United States", countryAr: "الولايات المتحدة", lat: 41.8781, lon: -87.6298 },
    { id: "toronto", en: "Toronto", ar: "تورونتو", countryEn: "Canada", countryAr: "كندا", lat: 43.6532, lon: -79.3832 },
    { id: "sydney", en: "Sydney", ar: "سيدني", countryEn: "Australia", countryAr: "أستراليا", lat: -33.8688, lon: 151.2093 },
    { id: "melbourne", en: "Melbourne", ar: "ملبورن", countryEn: "Australia", countryAr: "أستراليا", lat: -37.8136, lon: 144.9631 },
    { id: "auckland", en: "Auckland", ar: "أوكلاند", countryEn: "New Zealand", countryAr: "نيوزيلندا", lat: -36.8509, lon: 174.7645 },
    { id: "capetown", en: "Cape Town", ar: "كيب تاون", countryEn: "South Africa", countryAr: "جنوب أفريقيا", lat: -33.9249, lon: 18.4241 },
    { id: "lagos", en: "Lagos", ar: "لاغوس", countryEn: "Nigeria", countryAr: "نيجيريا", lat: 6.5244, lon: 3.3792 },
    { id: "nairobi", en: "Nairobi", ar: "نيروبي", countryEn: "Kenya", countryAr: "كينيا", lat: -1.2921, lon: 36.8219 }
];

var MATCH_TOLERANCE = 0.08; // degrees (~9 km), enough for hand-edited coords.

function find(lat, lon) {
    var la = Number(lat);
    var lo = Number(lon);
    if (!isFinite(la) || !isFinite(lo)) {
        return null;
    }
    var best = null;
    var bestDistance = Infinity;
    var cosLat = Math.cos(la * Math.PI / 180);
    for (var i = 0; i < CITIES.length; i++) {
        var city = CITIES[i];
        var dLat = city.lat - la;
        var dLon = (city.lon - lo) * cosLat;
        var distance = Math.sqrt(dLat * dLat + dLon * dLon);
        if (distance <= MATCH_TOLERANCE && distance < bestDistance) {
            best = city;
            bestDistance = distance;
        }
    }
    return best;
}

function name(city, language) {
    if (!city) {
        return "";
    }
    if (language === "ar") {
        return city.ar;
    }
    var names = CityNames.NAMES[language];
    return names && names.cities[city.id] || city.en;
}

function label(city, language) {
    if (!city) {
        return "";
    }
    var names = CityNames.NAMES[language];
    var country = language === "ar" ? city.countryAr : names && names.countries[city.countryEn] || city.countryEn;
    var comma = language === "zh" ? "，" : language === "ar" || language === "fa" || language === "ur" ? "، " : ", ";
    return name(city, language) + comma + country;
}

function all() {
    return CITIES;
}

// A typed coordinate as a number, or NaN. Takes a dot or a comma as the decimal
// mark and Arabic or Persian digits, whatever the system's own format is.
function parseCoordinate(text, limit) {
    var plain = String(text).trim()
        .replace(/[\u200e\u200f\u061c]/g, "")
        .replace(/[\u0660-\u0669]/g, function (c) { return c.charCodeAt(0) - 0x0660; })
        .replace(/[\u06f0-\u06f9]/g, function (c) { return c.charCodeAt(0) - 0x06f0; })
        .replace(/[,\u066b\u060c]/g, ".")
        .replace(/[\u2212\u2013]/g, "-");
    if (!/^[+-]?(\d+\.?\d*|\.\d+)$/.test(plain)) {
        return NaN;
    }
    var value = Number(plain);
    return Math.abs(value) <= limit ? value : NaN;
}
