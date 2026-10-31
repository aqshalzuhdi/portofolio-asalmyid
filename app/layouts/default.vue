<script setup>
import { ref, onMounted } from 'vue'
const nuxtApp = useNuxtApp()

// Set true agar preloader langsung menutupi layar saat pertama kali diakses
const isLoading = ref(true)

onMounted(() => {
    // Matikan preloader saat komponen layout pertama kali selesai di-mount di browser
    isLoading.value = false
})

// Nyalakan preloader setiap kali user klik menu/pindah rute halaman
nuxtApp.hook('page:start', () => {
    isLoading.value = true
})

// Matikan preloader setelah halaman tujuan selesai dirender
nuxtApp.hook('page:finish', () => {
    isLoading.value = false
})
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