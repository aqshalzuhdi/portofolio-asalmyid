<script setup>
import { ref, nextTick, onMounted, onBeforeUnmount } from 'vue'

const router = useRouter()
const nuxtApp = useNuxtApp()

const isLoading = ref(true)
let loadingTimeout = null

const hidePreloader = () => {
    clearTimeout(loadingTimeout)

    loadingTimeout = setTimeout(() => {
        isLoading.value = false
    }, 500)
}

router.beforeEach(async (to, from) => {
    if (to.path !== from.path) {
        clearTimeout(loadingTimeout)
        isLoading.value = true

        await nextTick()
    }
})

router.afterEach((to, from, failure) => {
    if (failure) {
        hidePreloader()
    }
})

nuxtApp.hook('page:finish', () => {
    hidePreloader()
})

onMounted(() => {
    hidePreloader()
})

onBeforeUnmount(() => {
    clearTimeout(loadingTimeout)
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

            <div class="content-page">
                <div class="content">
                    <slot />
                </div>

                <AppFooter />
            </div>
        </div>

        <ThemeSetting />
    </div>
</template>