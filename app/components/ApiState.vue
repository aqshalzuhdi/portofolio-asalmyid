<template>
    <div class="api-state-container">

        <!-- STATE 1: LOADING -->
        <div v-if="pending">
            <ul class="about-text">
                <li v-for="n in 3" :key="n" class="contact-item skeleton-item">
                    <div class="skeleton-icon"></div>
                    <div class="skeleton-text-group">
                        <div class="skeleton-title"></div>
                        <div class="skeleton-subtitle"></div>
                    </div>
                </li>
            </ul>
        </div>

        <!-- STATE 2: ERROR -->
        <div v-else-if="error" class="error-wrapper">
            <div class="error-card">
                <div class="error-icon-box">
                    <!-- Menggunakan icon awan terputus dari Ionicons -->
                    <ion-icon name="cloud-offline-outline"></ion-icon>
                </div>

                <h3 class="h3 error-title">Oops! Koneksi Gagal</h3>

                <p class="error-text">
                    Kami tidak dapat mengambil data dari server. <br>
                    <span class="error-detail">{{ error.message }}</span>
                </p>

                <!-- Tombol untuk memanggil ulang API (refresh) -->
                <button @click="refresh" class="error-btn">
                    <ion-icon name="refresh-outline"></ion-icon>
                    <span>Coba Muat Ulang</span>
                </button>
            </div>
        </div>

        <!-- STATE 3: KOSONG (Opsional) -->
        <div v-else-if="isEmpty" class="empty-wrapper">
            <!-- <p class="error-text">Tidak ada data yang ditemukan.</p> -->
        </div>

        <!-- STATE 4: SUKSES -->
        <div v-else>
            <!-- Tempat komponen/HTML asli Anda disuntikkan -->
            <slot />
        </div>

    </div>
</template>

<script setup>
// Menangkap data dari halaman induk
const props = defineProps({
    pending: { type: Boolean, required: true },
    error: { type: [Object, Boolean, null], default: null },
    // Menerima langsung objek data dari useLazyFetch
    data: { type: [Object, Array, null], default: null }
})

// Mendaftarkan event agar tombol refresh berfungsi
defineEmits(['retry'])

const isEmpty = computed(() => {
    // Jika data null atau belum ada, anggap tidak kosong (biarkan loading jalan)
    if (!props.data) return false;

    if(!props.data.status) return false;

    // Jika API mengembalikan properti 'data' berupa array (umum pada API REST)
    if (props.data.data && Array.isArray(props.data.data)) {
        return props.data.data.length === 0;
    }

    // Jika API langsung mengembalikan array utama tanpa bungkus 'data'
    if (Array.isArray(props.data)) {
        return props.data.length === 0;
    }

    // Jika bentuknya object tunggal tapi kosong
    if (typeof props.data === 'object' && Object.keys(props.data).length === 0) {
        return true;
    }

    return false;
})
</script>