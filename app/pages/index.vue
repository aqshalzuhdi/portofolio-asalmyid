<script setup>
import { ref } from 'vue'

const config = useRuntimeConfig()

const slider = ref(null)
const isDown = ref(false)
const startX = ref(0)
const scrollLeft = ref(0)

const startDrag = (e) => {
    isDown.value = true
    slider.value.style.scrollBehavior = 'auto'
    startX.value = e.pageX - slider.value.offsetLeft
    scrollLeft.value = slider.value.scrollLeft
}

const stopDrag = () => {
    isDown.value = false

    if (slider.value) {
        slider.value.style.scrollBehavior = 'smooth'
    }
}

const doDrag = (e) => {
    if (!isDown.value) return
    e.preventDefault()

    window.requestAnimationFrame(() => {
        const x = e.pageX - slider.value.offsetLeft
        const walk = (x - startX.value)
        slider.value.scrollLeft = scrollLeft.value - walk
    })
}

const {
    data: skillHighlightResponse,
    pending: skillHighlightPending,
    error: skillHighlightError,
    refresh: skillHighlightRefresh
} = await useLazyFetch('/skill', {
    baseURL: config.public.apiBase,
    method: 'GET',
    server: false,
    query: {
        'filter[category][operator]': '=',
        'filter[category][value]': 'FRAMEWORK',
        'filter[is_active][operator]': '=',
        'filter[is_active][value]': 1,
    }
});

const {
    data: familiarWithResponse,
    pending: familiarWithPending,
    error: familiarWithError,
    refresh: familiarWithRefresh
} = await useLazyFetch('/skill', {
    baseURL: config.public.apiBase,
    method: 'GET',
    server: false,
    query: {
        'filter[category][operator]': '=',
        'filter[category][value]': 'PROGRAMMING_LANGUAGE',
        'filter[is_active][operator]': '=',
        'filter[is_active][value]': 1,
        'filter[image][operator]': '!=',
        'filter[image][value]': ""
    }
});
</script>

<style scoped>
.drag-slider {
    cursor: grab;
    user-select: none;
    -webkit-overflow-scrolling: touch;
    scroll-snap-type: x mandatory;
    scroll-behavior: smooth;
    -ms-overflow-style: none;
}

.drag-slider:active {
    cursor: grabbing;
    scroll-snap-type: none;
}

.testimonials-item,
.clients-item {
    scroll-snap-align: center;
}

.text-justify {
    text-align: justify;
    hyphens: auto;
}

.fw-logo {
    width: 100px !important;
    height: 100px !important;
    object-fit: contain !important;
    margin: 0 auto;
    filter: grayscale(1);
    opacity: 0.7;
    transition: all 0.3s ease;
}

/* (Opsional) Efek menyala saat di-hover/disentuh */
.clients-item:hover .fw-logo {
    filter: grayscale(0);
    opacity: 1;
}
</style>

<template>
    <article class="about active" data-page="about">
        <header>
            <h2 class="h2 article-title">About me</h2>
        </header>

        <ApiState :pending="skillHighlightPending" :error="skillHighlightError" :data="skillHighlightResponse"
            @retry="skillHighlightRefresh">
            <!-- <button @click="skillHighlightRefresh" style="color: #fff;" class="btn btn-sm btn-outline-primary mb-3">
                Refresh Data
            </button>

            <div style="background-color: #222; color: #0f0; padding: 15px; border-radius: 5px; overflow-x: auto;">
                <pre>{{ skillHighlightResponse }}</pre>
            </div> -->

            <section class="about-text">
                <div>
                    <p class="text-justify">
                        Full-stack developer (Laravel, Flutter) with 2+ years owning features from database design to
                        real-time UI,
                        including WebSocket, MQTT, or TCP communication with device integration. My previous role is
                        mainained 96%+ of
                        tickets resolved within target time across 8+ departments with a real-time ticketing system, cut
                        supplier forecast
                        preparation for 50+ suppliers from ~1 day to ~30 minutes, and built the TCP calling system behind 2+
                        AMRs. Also experienced
                        in hardware integration (ESP32, TCP, RS485).
                    </p>
                </div>
            </section>

            <section class="service">
                <div>
                    <h3 class="h3 service-title">Frameworks & Runtime</h3>
                    <ul class="service-list">
                        <li v-for="skill in skillHighlightResponse?.data" :key="skill.id" class="service-item">
                            <div class="service-icon-box">
                                <img :src="skill.image || '/assets/images/icon-app.svg'" :alt="skill.name"
                                    class="skill-icon" width="50"
                                    @error="$event.target.src = '/assets/images/icon-app.svg'; $event.target.onerror = null">
                            </div>

                            <div class="service-content-box">
                                <!-- Menampilkan nama skill dan deskripsinya -->
                                <h4 class="h4 service-item-title">{{ skill.name }}</h4>
                                <p class="service-item-text">
                                    {{ skill.description }}
                                </p>
                            </div>
                        </li>
                    </ul>
                </div>
            </section>
        </ApiState>

        <ApiState :pending="familiarWithPending" :error="familiarWithError" :data="familiarWithResponse"
            @retry="familiarWithRefresh">
            <!-- <button @click="skillHighlightRefresh" style="color: #fff;" class="btn btn-sm btn-outline-primary mb-3">
                Refresh Data
            </button>

            <div style="background-color: #222; color: #0f0; padding: 15px; border-radius: 5px; overflow-x: auto;">
                <pre>{{ skillHighlightResponse }}</pre>
            </div> -->

            <section class="clients">
                <div>
                    <h3 class="h3 clients-title">Familiar With</h3>

                    <ul class="clients-list has-scrollbar drag-slider" ref="slider" @mousedown="startDrag"
                        @mouseleave="stopDrag" @mouseup="stopDrag" @mousemove="doDrag">

                         <li v-for="fw in familiarWithResponse?.data" :key="fw.id" class="clients-item">
                            <img 
                                :src="fw.image || '/assets/images/icon-app.svg'"
                                :alt="fw.name"
                                class="fw-logo"
                                @error="$event.target.src = '/assets/images/icon-app.svg'; $event.target.onerror = null"
                            >
                            <!-- <a href="#"></a> -->
                        </li>
                    </ul>
                </div>
            </section>
        </ApiState>
    </article>
</template>