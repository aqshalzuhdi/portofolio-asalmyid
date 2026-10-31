<script setup>
import { ref, onMounted } from 'vue'
const nuxtApp = useNuxtApp();
const router = useRouter();

// Set true agar preloader langsung menutupi layar saat pertama kali diakses
const isLoading = ref(true)

router.beforeEach((to, from, next) => {
    // Jangan eksekusi jika rutenya sama persis (hanya beda query/hash)
    if (to.path !== from.path) {
        // isLoading.value = true;
    }
    next()
})

router.afterEach((to, from) => {
    if (to.path !== from.path) {
        // Gunakan setTimeout selama 1 detik setelah halaman selesai/mounted
        setTimeout(() => {
            // isLoading.value = false;
        }, 1000)
    }
})

onMounted(() => {
    // Matikan preloader setelah layout utama selesai di-mount di browser
    setTimeout(() => {
        isLoading.value = false
    }, 500)
})

// // Nyalakan preloader setiap kali user klik menu/pindah rute halaman
// nuxtApp.hook('page:start', () => {
//     isLoading.value = true
// })

// // Matikan preloader setelah halaman tujuan selesai dirender
// nuxtApp.hook('page:finish', () => {
//     isLoading.value = false
// })
</script>

<template>
    <div>
        <!-- Preloader Start -->
        <div v-show="isLoading" id="preloader">
            <div id="status">
                <div class="bouncing-loader">
                    <div></div>
                    <div></div>
                    <div></div>
                </div>
            </div>
        </div>
        <!-- Preloader End -->

        <!-- Begin page -->
        <div class="wrapper">
            <AppHeader />
            <AppSidebar />

            <!-- Start Page Content here -->
            <div class="content-page">
                <div class="content">
                    <!-- Area dinamis untuk konten halaman -->
                    <slot />
                </div>
                <AppFooter />
            </div>
            <!-- End Page content -->
        </div>

        <ThemeSetting />
    </div>
</template>