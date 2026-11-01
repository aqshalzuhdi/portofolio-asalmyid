<script setup>
import { ref, nextTick, onMounted } from 'vue'

const router = useRouter()
const isLoading = ref(true)

router.beforeEach(async (to, from) => {
    if (to.path !== from.path) {
        isLoading.value = true
        await nextTick()
    }
})

router.afterEach((to, from, failure) => {
    if (failure) {
        isLoading.value = false
    }
})

const nuxtApp = useNuxtApp()

nuxtApp.hook('page:finish', () => {
    isLoading.value = false
})

onMounted(() => {
    isLoading.value = false
})
</script>

<template>
    <div>
        <!-- Preloader Start -->
        <div v-if="isLoading" id="preloader">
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