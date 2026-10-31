<script setup>
// Gunakan useFetch untuk GET request
// Ganti URL dengan endpoint API Cloudflare/GAS Anda
const { data: apiResponse, pending, error, refresh } = await useFetch('https://api.asal.my.id/company', {
    method: 'GET',
    // Jika API GAS Anda butuh parameter query seperti ?action=read, tambahkan di sini:
    query: {
        action: 'read'
    }
})
</script>

<template>
    <article class="about active" data-page="about">
        <header>
            <h2 class="h2 article-title">About me</h2>
        </header>

        <!-- 2. STATE LOADING -->
        <div v-if="pending" class="text-center py-5">
            <p style="color: #fff;">Sedang memuat data...</p>
        </div>

        <!-- 3. STATE ERROR -->
        <div v-else-if="error" class="alert alert-danger">
            <div style="color: #fff;">
                Terjadi kesalahan: {{ error.message }}
            </div>
        </div>

        <!-- 4. STATE SUKSES (v-else DITARUH DI SINI) -->
        <div v-else>
            <button @click="refresh" style="color: #fff;" class="btn btn-sm btn-outline-primary mb-3">
                Refresh Data
            </button>

            <!-- Tampilan JSON Mentah untuk Testing -->
            <div style="background-color: #222; color: #0f0; padding: 15px; border-radius: 5px; overflow-x: auto;">
                <pre>{{ apiResponse }}</pre>
            </div>

            <!-- Nanti desain tabel atau list diletakkan di bawah sini -->

            <section class="about-text">
                <!-- BUNGKUS DENGAN SATU DIV PERMANEN DI SINI -->
                <div>
                    <p>
                        I'm Creative Director and UI/UX Designer from Sydney, Australia, working in web development and
                        print
                        media.
                        I enjoy
                        turning complex problems into simple, beautiful and intuitive designs.
                    </p>

                    <p>
                        My job is to build your website so that it is functional and user-friendly but at the same time
                        attractive.
                        Moreover, I
                        add personal touch to your product and make sure that is eye-catching and easy to use. My aim is
                        to
                        bring
                        across your
                        message and identity in the most creative way. I created web design for many famous brand
                        companies.
                    </p>
                </div>
            </section>

            <section class="service">
                <!-- BUNGKUS DENGAN SATU DIV PERMANEN DI SINI -->
                <div>

                    <h3 class="h3 service-title">What i'm doing</h3>

                    <ul class="service-list">

                        <li class="service-item">

                            <div class="service-icon-box">
                                <img src="/assets/images/icon-design.svg" alt="design icon" width="40">
                            </div>

                            <div class="service-content-box">
                                <h4 class="h4 service-item-title">Web design</h4>

                                <p class="service-item-text">
                                    The most modern and high-quality design made at a professional level.
                                </p>
                            </div>

                        </li>

                        <li class="service-item">

                            <div class="service-icon-box">
                                <img src="/assets/images/icon-dev.svg" alt="Web development icon" width="40">
                            </div>

                            <div class="service-content-box">
                                <h4 class="h4 service-item-title">Web development</h4>

                                <p class="service-item-text">
                                    High-quality development of sites at the professional level.
                                </p>
                            </div>

                        </li>

                        <li class="service-item">

                            <div class="service-icon-box">
                                <img src="/assets/images/icon-app.svg" alt="mobile app icon" width="40">
                            </div>

                            <div class="service-content-box">
                                <h4 class="h4 service-item-title">Mobile apps</h4>

                                <p class="service-item-text">
                                    Professional development of applications for iOS and Android.
                                </p>
                            </div>

                        </li>

                        <li class="service-item">

                            <div class="service-icon-box">
                                <img src="/assets/images/icon-photo.svg" alt="camera icon" width="40">
                            </div>

                            <div class="service-content-box">
                                <h4 class="h4 service-item-title">Photography</h4>

                                <p class="service-item-text">
                                    I make high-quality photos of any category at a professional level.
                                </p>
                            </div>

                        </li>

                    </ul>
                </div>
            </section>

            <section class="testimonials">
                <!-- BUNGKUS DENGAN SATU DIV PERMANEN DI SINI -->
                <div>
                    <h3 class="h3 testimonials-title">Testimonials</h3>

                    <ul class="testimonials-list has-scrollbar">

                        <li class="testimonials-item">
                            <div class="content-card" data-testimonials-item>

                                <figure class="testimonials-avatar-box">
                                    <img src="/assets/images/avatar-1.png" alt="Daniel lewis" width="60"
                                        data-testimonials-avatar>
                                </figure>

                                <h4 class="h4 testimonials-item-title" data-testimonials-title>Daniel lewis</h4>

                                <div class="testimonials-text" data-testimonials-text>
                                    <p>
                                        Richard was hired to create a corporate identity. We were very pleased with the
                                        work
                                        done. She has a
                                        lot of experience
                                        and is very concerned about the needs of client. Lorem ipsum dolor sit amet,
                                        ullamcous
                                        cididt
                                        consectetur adipiscing
                                        elit, seds do et eiusmod tempor incididunt ut laborels dolore magnarels alia.
                                    </p>
                                </div>

                            </div>
                        </li>

                        <li class="testimonials-item">
                            <div class="content-card" data-testimonials-item>

                                <figure class="testimonials-avatar-box">
                                    <img src="/assets/images/avatar-2.png" alt="Jessica miller" width="60"
                                        data-testimonials-avatar>
                                </figure>

                                <h4 class="h4 testimonials-item-title" data-testimonials-title>Jessica miller</h4>

                                <div class="testimonials-text" data-testimonials-text>
                                    <p>
                                        Richard was hired to create a corporate identity. We were very pleased with the
                                        work
                                        done. She has a
                                        lot of experience
                                        and is very concerned about the needs of client. Lorem ipsum dolor sit amet,
                                        ullamcous
                                        cididt
                                        consectetur adipiscing
                                        elit, seds do et eiusmod tempor incididunt ut laborels dolore magnarels alia.
                                    </p>
                                </div>

                            </div>
                        </li>

                        <li class="testimonials-item">
                            <div class="content-card" data-testimonials-item>

                                <figure class="testimonials-avatar-box">
                                    <img src="/assets/images/avatar-3.png" alt="Emily evans" width="60"
                                        data-testimonials-avatar>
                                </figure>

                                <h4 class="h4 testimonials-item-title" data-testimonials-title>Emily evans</h4>

                                <div class="testimonials-text" data-testimonials-text>
                                    <p>
                                        Richard was hired to create a corporate identity. We were very pleased with the
                                        work
                                        done. She has a
                                        lot of experience
                                        and is very concerned about the needs of client. Lorem ipsum dolor sit amet,
                                        ullamcous
                                        cididt
                                        consectetur adipiscing
                                        elit, seds do et eiusmod tempor incididunt ut laborels dolore magnarels alia.
                                    </p>
                                </div>

                            </div>
                        </li>

                        <li class="testimonials-item">
                            <div class="content-card" data-testimonials-item>

                                <figure class="testimonials-avatar-box">
                                    <img src="/assets/images/avatar-4.png" alt="Henry william" width="60"
                                        data-testimonials-avatar>
                                </figure>

                                <h4 class="h4 testimonials-item-title" data-testimonials-title>Henry william</h4>

                                <div class="testimonials-text" data-testimonials-text>
                                    <p>
                                        Richard was hired to create a corporate identity. We were very pleased with the
                                        work
                                        done. She has a
                                        lot of experience
                                        and is very concerned about the needs of client. Lorem ipsum dolor sit amet,
                                        ullamcous
                                        cididt
                                        consectetur adipiscing
                                        elit, seds do et eiusmod tempor incididunt ut laborels dolore magnarels alia.
                                    </p>
                                </div>

                            </div>
                        </li>

                    </ul>
                </div>
            </section>

            <div class="modal-container" data-modal-container>

                <div class="overlay" data-overlay></div>

                <section class="testimonials-modal">
                    <!-- BUNGKUS DENGAN SATU DIV PERMANEN DI SINI -->
                    <div>
                        <button class="modal-close-btn" data-modal-close-btn>
                            <ion-icon name="close-outline"></ion-icon>
                        </button>

                        <div class="modal-img-wrapper">
                            <figure class="modal-avatar-box">
                                <img src="/assets/images/avatar-1.png" alt="Daniel lewis" width="80" data-modal-img>
                            </figure>

                            <img src="/assets/images/icon-quote.svg" alt="quote icon">
                        </div>

                        <div class="modal-content">

                            <h4 class="h3 modal-title" data-modal-title>Daniel lewis</h4>

                            <time datetime="2021-06-14">14 June, 2021</time>

                            <div data-modal-text>
                                <p>
                                    Richard was hired to create a corporate identity. We were very pleased with the work
                                    done.
                                    She has a
                                    lot of experience
                                    and is very concerned about the needs of client. Lorem ipsum dolor sit amet,
                                    ullamcous
                                    cididt
                                    consectetur adipiscing
                                    elit, seds do et eiusmod tempor incididunt ut laborels dolore magnarels alia.
                                </p>
                            </div>

                        </div>
                    </div>
                </section>

            </div>

            <section class="clients">
                <!-- BUNGKUS DENGAN SATU DIV PERMANEN DI SINI -->
                <div>
                    <h3 class="h3 clients-title">Clients</h3>

                    <ul class="clients-list has-scrollbar">

                        <li class="clients-item">
                            <a href="#">
                                <img src="/assets/images/logo-1-color.png" alt="client logo">
                            </a>
                        </li>

                        <li class="clients-item">
                            <a href="#">
                                <img src="/assets/images/logo-2-color.png" alt="client logo">
                            </a>
                        </li>

                        <li class="clients-item">
                            <a href="#">
                                <img src="/assets/images/logo-3-color.png" alt="client logo">
                            </a>
                        </li>

                        <li class="clients-item">
                            <a href="#">
                                <img src="/assets/images/logo-4-color.png" alt="client logo">
                            </a>
                        </li>

                        <li class="clients-item">
                            <a href="#">
                                <img src="/assets/images/logo-5-color.png" alt="client logo">
                            </a>
                        </li>

                        <li class="clients-item">
                            <a href="#">
                                <img src="/assets/images/logo-6-color.png" alt="client logo">
                            </a>
                        </li>

                    </ul>
                </div>
            </section>

        </div>
    </article>
</template>