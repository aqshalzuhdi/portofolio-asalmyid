<script setup>
const config = useRuntimeConfig()

const {
    data: educationResponse,
    pending: educationPending,
    error: educationError,
    refresh: educationRefresh
} = await useLazyFetch('/education', {
    baseURL: config.public.apiBase,
    method: 'GET',
    server: false,
    query: {
        sort: '-end_date',
    }
});

const {
    data: workExperienceResponse,
    pending: workExperiencePending,
    error: workExperienceError,
    refresh: workExperienceRefresh
} = await useLazyFetch('/work-experience', {
    baseURL: config.public.apiBase,
    method: 'GET',
    server: false,
    query: {
        sort: '-end_date',
    }
});

const formatDate = (dateString) => {
    if (!dateString) return '';

    const [month, year] = dateString.split('/').map(Number);

    if (
        !Number.isInteger(month) ||
        !Number.isInteger(year) ||
        month < 1 ||
        month > 12 ||
        year < 1
    ) {
        return '';
    }

    const date = new Date(year, month - 1);

    return new Intl.DateTimeFormat('en-US', {
        month: 'short',
        year: 'numeric'
    }).format(date);
};
</script>

<template>
    <article class="resume active" data-page="resume">

        <header>
            <h2 class="h2 article-title">Resume</h2>
        </header>

        <ApiState :pending="workExperiencePending" :error="workExperienceError" :data="workExperienceResponse"
            @retry="workExperienceRefresh">

            <section class="timeline">
                <div class="title-wrapper">
                    <div class="icon-box">
                        <ion-icon name="briefcase-outline"></ion-icon>
                    </div>

                    <h3 class="h3">Experience</h3>
                </div>

                <ol class="timeline-list">
                    <li v-for="workExperience in workExperienceResponse?.data ?? []"
                        :key="workExperience.id" class="timeline-item">
                        <template v-if="workExperience.company?.name">
                            <h4 class="h4 timeline-item-title">
                                {{ workExperience.company?.name ?? 'Company not specified' }}
                                - {{ workExperience.location }} |
                                {{ formatDate(workExperience.start_date) }}
                                -
                                {{ formatDate(workExperience.end_date) }}
                            </h4>

                            <span>{{ workExperience.position }}</span>

                            <div class="timeline-text" style="margin-top: 18px; margin-bottom: 24px;">
                                <!-- {{ workExperience.description }} -->
                                <ol v-if="workExperience?.work_experience_details?.length" class="timeline-list">
                                    <template 
                                        v-for="workExperienceDetail in [...workExperience.work_experience_details]
                                            .sort((a, b) => a.display_order - b.display_order)"
                                        :key="workExperienceDetail.id">
                                    
                                        <li v-if="workExperienceDetail?.visibility == 1" class="timeline-item">
                                            <p class="timeline-text">
                                                {{ workExperienceDetail.content }}
                                            </p>
                                        </li>
                                    </template>
                                </ol>
                            </div>
                        </template>
                    </li>
                </ol>
            </section>
        </ApiState>

        <ApiState :pending="educationPending" :error="educationError" :data="educationResponse"
            @retry="educationRefresh">
            <!-- <button @click="skillHighlightRefresh" style="color: #fff;" class="btn btn-sm btn-outline-primary mb-3">
                Refresh Data
            </button>

            <div style="background-color: #222; color: #0f0; padding: 15px; border-radius: 5px; overflow-x: auto;">
                <pre>{{ skillHighlightResponse }}</pre>
            </div> -->


            <section class="timeline">

                <div class="title-wrapper">
                    <div class="icon-box">
                        <ion-icon name="book-outline"></ion-icon>
                    </div>

                    <h3 class="h3">Education</h3>
                </div>

                <ol v-for="education in educationResponse?.data ?? []" :key="education.id" class="timeline-list">
                    <li class="timeline-item">
                        <h4 class="h4 timeline-item-title">
                            {{ education.institution }} - {{ education.location }} |
                            {{ education.start_date }} - {{ education.end_date }}
                        </h4>
                        <span style="margin-bottom: 24px;">
                            {{ education.major }} {{ (education.gpa != '0') ? " | GPA: " + education.gpa : "" }}
                        </span>
                        <!-- <p class="timeline-text" style="margin-bottom: 24px;">
                            Duis aute irure dolor in reprehenderit in voluptate, quila voluptas mag odit aut fugit, sed
                            consequuntur
                            magni dolores
                            eos.
                        </p> -->
                    </li>
                </ol>
            </section>
        </ApiState>

        <section class="skill" style="display: none;">

            <h3 class="h3 skills-title">My skills</h3>

            <ul class="skills-list content-card">

                <li class="skills-item">

                    <div class="title-wrapper">
                        <h5 class="h5">Web design</h5>
                        <data value="80">80%</data>
                    </div>

                    <div class="skill-progress-bg">
                        <div class="skill-progress-fill" style="width: 80%;"></div>
                    </div>

                </li>

                <li class="skills-item">

                    <div class="title-wrapper">
                        <h5 class="h5">Graphic design</h5>
                        <data value="70">70%</data>
                    </div>

                    <div class="skill-progress-bg">
                        <div class="skill-progress-fill" style="width: 70%;"></div>
                    </div>

                </li>

                <li class="skills-item">

                    <div class="title-wrapper">
                        <h5 class="h5">Branding</h5>
                        <data value="90">90%</data>
                    </div>

                    <div class="skill-progress-bg">
                        <div class="skill-progress-fill" style="width: 90%;"></div>
                    </div>

                </li>

                <li class="skills-item">

                    <div class="title-wrapper">
                        <h5 class="h5">WordPress</h5>
                        <data value="50">50%</data>
                    </div>

                    <div class="skill-progress-bg">
                        <div class="skill-progress-fill" style="width: 50%;"></div>
                    </div>

                </li>

            </ul>

        </section>

    </article>
</template>