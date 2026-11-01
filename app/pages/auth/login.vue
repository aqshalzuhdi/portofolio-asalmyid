<!-- pages/login.vue -->
<script setup>
import { ref } from 'vue'

const config = useRuntimeConfig()
const router = useRouter()

const username = ref('')
const password = ref('')
const isLoading = ref(false)
const errorMessage = ref('')

definePageMeta({
    // layout: 'blank' // Memanggil layout blank.vue yang baru dibuat
    layout: false // Mematikan layout utama secara total
})

const sessionCookie = useCookie('session', {
    maxAge: 60 * 60,
    path: '/',
    sameSite: 'lax',
    // secure: import.meta.env.PROD
})

const accountCookie = useCookie('account', {
    maxAge: 60 * 60,
    path: '/',
    sameSite: 'lax',
    // secure: import.meta.env.PROD
})

const handleLogin = async () => {
    isLoading.value = true
    errorMessage.value = ''

    const isVerified = useState('session-verified', () => false);

    try {
        // Request POST ke API login backend
        const response = await $fetch(`${config.public.apiBase}/auth/login`, {
            method: 'POST',
            // headers: {
            //     'Accept': 'application/json',
            //     'Content-Type': 'application/json'
            // },
            // credentials: 'include',
            body: {
                username: username.value,
                password: password.value
            }
        })

        if (response && response.status) {
            // Simpan session/token ke cookie Nuxt (misal bertahan 7 hari)
            accountCookie.value = response.data || {};
            sessionCookie.value = response.session || '';

            // Redirect ke halaman dashboard utama
            // router.push('/') // fungsi ini mematikan sidebar saat di mode hp
            // window.location.href = '/';

            isVerified.value = true;
            window.location.assign('/'); // Full page redirect
            // await router.replace('/');
        } else {
            errorMessage.value = response.message || 'Email atau password salah.'
        }
    } catch (error) {
        console.error('Login error:', error)
        errorMessage.value = error.data?.message || 'Terjadi kesalahan koneksi ke server.'
    } finally {
        isLoading.value = false
    }
}
</script>

<template>
    <div class="account-pages pt-2 pt-sm-5 pb-4 pb-sm-5">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-xxl-4 col-lg-5">
                    <div class="card">
                        <!-- Logo Header -->
                        <div class="card-header pt-4 pb-4 text-center bg-primary">
                            <NuxtLink to="/">
                                <span><img src="/images/logo-asalmyid.png" alt="logo" height="22"></span>
                            </NuxtLink>
                        </div>

                        <div class="card-body p-4">
                            <!-- <div class="text-center w-75 m-auto">
                                <h4 class="text-dark-50 text-center pb-0 fw-bold">Sign In</h4>
                                <p class="text-muted mb-4">Masukkan email dan password Anda untuk masuk ke panel
                                    backoffice.</p>
                            </div> -->

                            <!-- Alert Error -->
                            <div v-if="errorMessage" class="alert alert-danger alert-dismissible fade show"
                                role="alert">
                                {{ errorMessage }}
                            </div>

                            <form @submit.prevent="handleLogin">
                                <div class="mb-3">
                                    <label for="emailaddress" class="form-label">Username</label>
                                    <input v-model="username" class="form-control" type="text" id="username"
                                        placeholder="Username" required>
                                </div>

                                <div class="mb-3">
                                    <label for="password" class="form-label">Password</label>
                                    <div class="input-group input-group-merge">
                                        <input v-model="password" class="form-control" type="password" id="password"
                                            placeholder="Password" required>
                                    </div>
                                </div>

                                <div class="mb-3 mb-0 text-center">
                                    <button class="btn btn-primary w-100" type="submit" :disabled="isLoading">
                                        <span v-if="isLoading" class="spinner-border spinner-border-sm me-1"
                                            role="status" aria-hidden="true"></span>
                                        {{ isLoading ? 'Loading...' : 'Log In' }}
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</template>