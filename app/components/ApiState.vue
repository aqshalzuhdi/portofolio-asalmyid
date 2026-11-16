<template>
    <div class="api-state-container">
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

        <div v-else-if="error" class="error-wrapper">
            <div class="error-card">
                <div class="error-icon-box">
                    <ion-icon name="cloud-offline-outline"></ion-icon>
                </div>

                <h3 class="h3 error-title">Oops! Koneksi Gagal</h3>

                <p class="error-text">
                    Kami tidak dapat mengambil data dari server. <br>
                    <span class="error-detail">{{ error.message }}</span>
                </p>
                
                <button @click="refresh" class="error-btn">
                    <ion-icon name="refresh-outline"></ion-icon>
                    <span>Coba Muat Ulang</span>
                </button>
            </div>
        </div>

        <div v-else-if="isEmpty" class="empty-wrapper">
            <!-- <p class="error-text">Tidak ada data yang ditemukan.</p> -->
        </div>

        <div v-else>
            <slot />
        </div>

    </div>
</template>

<script setup>
const props = defineProps({
    pending: { type: Boolean, required: true },
    error: { type: [Object, Boolean], default: null },
    data: { type: [Object, Array], default: null }
});

const emit = defineEmits(['retry']);

const isEmpty = computed(() => {
    if (!props.data) return false;

    if (props.data.data && Array.isArray(props.data.data)) {
        return props.data.data.length === 0;
    }

    if (Array.isArray(props.data)) {
        return props.data.length === 0;
    }

    if (typeof props.data === 'object') {
        return Object.keys(props.data).length === 0;
    }

    return false;
});
</script>