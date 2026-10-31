<style scoped>
/* 1. Tampilan HP & Tablet (< 1024px) 
   Layout Horizontal: Rata Kiri sejajar dengan foto */
.name {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    text-align: left;
    gap: 2px;

    font-size: 1.2rem;
    font-weight: 600;
    color: #fafafa;
    line-height: 1.2;
}

.name span {
    font-size: 0.9rem;
    font-weight: 400;
    color: #ffdb70;
}

/* 2. Tampilan Laptop / Desktop Kecil (1024px hingga 1249px) 
   Layout Vertikal Sempit: Rata Tengah tapi ukuran font DIPERKECIL */
@media (min-width: 1024px) and (max-width: 1249px) {
    .name span {
        font-size: 0.95rem;
    }
}

/* 3. Tampilan Monitor / Desktop Besar (1250px ke atas) 
   Layout Vertikal Lebar: Rata Tengah, ukuran font BESAR & LEGA */
@media (min-width: 1250px) {
    .name {
        align-items: center;
        text-align: center;
        font-size: 1.5rem;
        gap: 4px;
    }

    .name span {
        font-size: 1.1rem;
    }
}
</style>

<script setup>
import { ref } from 'vue'

// Variabel untuk melacak status sidebar di HP
const isSidebarActive = ref(false)

// Fungsi untuk membalikkan status (buka/tutup)
const toggleSidebar = () => {
    isSidebarActive.value = !isSidebarActive.value
}
</script>

<template>
    <aside class="sidebar" :class="{ active: isSidebarActive }">
        <div class="sidebar-info">

            <figure class="avatar-box">
                <img src="/assets/images/my-avatar.png" alt="Aqshal" class="avatar-img">
            </figure>

            <div class="info-content">
                <h1 class="name" title="Muhammad Aqshal Falasifah Zuhdi">
                    Muhammad Aqshal
                    <span>Falasifah Zuhdi</span>
                </h1>

                <p class="title">Software Engineer</p>
            </div>

            <!-- Tombol Show Contacts -->
            <button class="info_more-btn" @click="toggleSidebar">
                <span>Show Contacts</span>
                <ion-icon name="chevron-down"></ion-icon>
            </button>
        </div>

        <div class="sidebar-info_more">

            <div class="separator"></div>

            <ul class="contacts-list">
                <li class="contact-item">
                    <div class="icon-box">
                        <ion-icon name="mail-outline"></ion-icon>
                    </div>

                    <div class="contact-info">
                        <p class="contact-title">Email</p>
                        <a href="mailto:aqshalzuhdi2837@gmail.com" class="contact-link">aqshalzuhdi2837@gmail.com</a>
                    </div>
                </li>

                <li class="contact-item">
                    <div class="icon-box">
                        <ion-icon name="location-outline"></ion-icon>
                    </div>

                    <div class="contact-info">
                        <p class="contact-title">Location</p>
                        <address>Pasuruan, East Java</address>
                    </div>
                </li>
            </ul>

            <div class="separator"></div>

            <ul class="social-list">
                <li class="social-item">
                    <a href="https://github.com/aqshalzuhdi" target="_blank" class="social-link">
                        <ion-icon name="logo-github"></ion-icon>
                    </a>
                </li>
                <li class="social-item">
                    <a href="https://linkedin.com/in/aqshalzuhdi" target="_blank" class="social-link">
                        <ion-icon name="logo-linkedin"></ion-icon>
                    </a>
                </li>
                <li class="social-item">
                    <a href="https://instagram.com/yaelahshal" target="_blank" class="social-link">
                        <ion-icon name="logo-instagram"></ion-icon>
                    </a>
                </li>
            </ul>
        </div>
    </aside>
</template>