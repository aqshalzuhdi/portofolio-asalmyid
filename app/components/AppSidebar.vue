<script setup>
import { useRoute } from 'vue-router'
const route = useRoute()
</script>

<template>
    <div class="leftside-menu">

        <!-- Brand Logo Light -->
        <NuxtLink to="/" class="logo logo-light">
            <span class="logo-lg">
                <img src="/images/logo-asalmyid.png" alt="logo">
            </span>
            <span class="logo-sm">
                <img src="/images/logo-asalmyid-sm.png" alt="small logo">
            </span>
        </NuxtLink>

        <!-- Brand Logo Dark -->
        <NuxtLink to="/" class="logo logo-dark">
            <span class="logo-lg">
                <img src="/images/logo-asalmyid.png" alt="dark logo">
            </span>
            <span class="logo-sm">
                <img src="/images/logo-asalmyid-sm.png" alt="small logo">
            </span>
        </NuxtLink>

        <!-- Sidebar -left -->
        <div class="h-100" id="leftside-menu-container" data-simplebar>
            <!-- Leftbar User -->
            <div class="leftbar-user">
                <NuxtLink to="/profile">
                    <img src="/images/users/avatar-1.jpg" alt="user-image" height="42" class="rounded-circle shadow-sm">
                    <span class="leftbar-user-name mt-2">Dominic Keller</span>
                </NuxtLink>
            </div>

            <!--- Sidemenu -->
            <ul class="side-nav">

                <li class="side-nav-title">Navigation</li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/' }">
                    <NuxtLink to="/" class="side-nav-link">
                        <i class="uil-home-alt"></i>
                        <span> Dashboard </span>
                    </NuxtLink>
                </li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/job-application' }">
                    <NuxtLink to="/job-application" class="side-nav-link">
                        <i class="uil-suitcase-alt"></i>
                        <span> Job Application </span>
                    </NuxtLink>
                </li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/work-experience' }">
                    <NuxtLink to="/work-experience" class="side-nav-link">
                        <i class="uil-notes"></i>
                        <span> Work Experience </span>
                    </NuxtLink>
                </li>

                <li class="side-nav-title">Master Data</li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/company' }">
                    <NuxtLink to="/company" class="side-nav-link">
                        <i class="uil-building"></i>
                        <span> Company </span>
                    </NuxtLink>
                </li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/skill' }">
                    <NuxtLink to="/skill" class="side-nav-link">
                        <i class="uil-award"></i>
                        <span> Skill </span>
                    </NuxtLink>
                </li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/education' }">
                    <NuxtLink to="/education" class="side-nav-link">
                        <i class="uil-book-open"></i>
                        <span> Education </span>
                    </NuxtLink>
                </li>

                <li class="side-nav-title">Other</li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/user' }">
                    <NuxtLink to="/user" class="side-nav-link">
                        <i class="uil-user-square"></i>
                        <span> User </span>
                    </NuxtLink>
                </li>

            </ul>
            <!--- End Sidemenu -->

            <div class="clearfix"></div>
        </div>
    </div>
</template>