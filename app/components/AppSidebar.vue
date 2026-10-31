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

        <!-- Sidebar Hover Menu Toggle Button -->
        <div class="button-sm-hover" data-bs-toggle="tooltip" data-bs-placement="right" title="Show Full Sidebar">
            <i class="ri-checkbox-blank-circle-line align-middle"></i>
        </div>

        <!-- Full Sidebar Menu Close Button -->
        <div class="button-close-fullsidebar">
            <i class="ri-close-fill align-middle"></i>
        </div>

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

                <!-- <li class="side-nav-item" :class="{ 'menuitem-active': route.path.startsWith('/job') }">
                    <a data-bs-toggle="collapse" href="#sidebarPages" aria-expanded="false" aria-controls="sidebarPages"
                        class="side-nav-link">
                        <i class="uil-suitcase-alt"></i>
                        <span> Job </span>
                        <span class="menu-arrow"></span>
                    </a>
                    <div class="collapse" id="sidebarPages">
                        <ul class="side-nav-second-level">
                            <li :class="{ 'menuitem-active': route.path === '/job/application' }">
                                <NuxtLink
                                    to="/job/application"
                                    :class="{ 'active': route.path === '/job/application' }">
                                    Application
                                </NuxtLink>
                            </li>
                            <li :class="{ 'menuitem-active': route.path === '/job/activity' }">
                                <NuxtLink
                                    to="/job/activity"
                                    :class="{ 'active': route.path === '/job/activity' }">
                                    Activity
                                </NuxtLink>
                            </li>
                        </ul>
                    </div>
                </li> -->
                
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

                <!-- <li class="side-nav-item">
                    <a data-bs-toggle="collapse" href="#sidebarPages" aria-expanded="false" aria-controls="sidebarPages"
                        class="side-nav-link">
                        <i class="uil-copy-alt"></i>
                        <span> Pages </span>
                        <span class="menu-arrow"></span>
                    </a>
                    <div class="collapse" id="sidebarPages">
                        <ul class="side-nav-second-level">
                            <li>
                                <NuxtLink to="/page-faqs" class="side-nav-link" active-class="active">FAQ</NuxtLink>
                            </li>
                            <li>
                                <a href="pages-maintenance.html">Maintenance</a>
                            </li>
                            <li class="side-nav-item">
                                <a data-bs-toggle="collapse" href="#sidebarPagesAuth" aria-expanded="false"
                                    aria-controls="sidebarPagesAuth">
                                    <span> Authentication </span>
                                    <span class="menu-arrow"></span>
                                </a>
                                <div class="collapse" id="sidebarPagesAuth">
                                    <ul class="side-nav-third-level">
                                        <li>
                                            <a href="pages-login.html">Login</a>
                                        </li>
                                        <li>
                                            <a href="pages-login-2.html">Login 2</a>
                                        </li>
                                        <li>
                                            <a href="pages-register.html">Register</a>
                                        </li>
                                        <li>
                                            <a href="pages-register-2.html">Register 2</a>
                                        </li>
                                        <li>
                                            <a href="pages-logout.html">Logout</a>
                                        </li>
                                        <li>
                                            <a href="pages-logout-2.html">Logout 2</a>
                                        </li>
                                        <li>
                                            <a href="pages-recoverpw.html">Recover Password</a>
                                        </li>
                                        <li>
                                            <a href="pages-recoverpw-2.html">Recover Password 2</a>
                                        </li>
                                        <li>
                                            <a href="pages-lock-screen.html">Lock Screen</a>
                                        </li>
                                        <li>
                                            <a href="pages-lock-screen-2.html">Lock Screen 2</a>
                                        </li>
                                        <li>
                                            <a href="pages-confirm-mail.html">Confirm Mail</a>
                                        </li>
                                        <li>
                                            <a href="pages-confirm-mail-2.html">Confirm Mail 2</a>
                                        </li>
                                    </ul>
                                </div>
                            </li>
                            <li class="side-nav-item">
                                <a data-bs-toggle="collapse" href="#sidebarPagesError" aria-expanded="false"
                                    aria-controls="sidebarPagesError">
                                    <span> Error </span>
                                    <span class="menu-arrow"></span>
                                </a>
                                <div class="collapse" id="sidebarPagesError">
                                    <ul class="side-nav-third-level">
                                        <li>
                                            <a href="pages-404.html">Error 404</a>
                                        </li>
                                        <li>
                                            <a href="pages-404-alt.html">Error 404-alt</a>
                                        </li>
                                        <li>
                                            <a href="pages-500.html">Error 500</a>
                                        </li>
                                    </ul>
                                </div>
                            </li>
                            <li>
                                <a href="pages-starter.html">Starter Page</a>
                            </li>
                            <li>
                                <a href="pages-preloader.html">With Preloader</a>
                            </li>
                        </ul>
                    </div>
                </li>

                <li class="side-nav-item">
                    <a href="landing.html" target="_blank" class="side-nav-link">
                        <i class="uil-globe"></i>
                        <span class="badge text-bg-secondary float-end">New</span>
                        <span> Landing </span>
                    </a>
                </li>

                <li class="side-nav-item">
                    <a data-bs-toggle="collapse" href="#sidebarLayouts" aria-expanded="false"
                        aria-controls="sidebarLayouts" class="side-nav-link">
                        <i class="uil-window"></i>
                        <span> Layouts </span>
                        <span class="menu-arrow"></span>
                    </a>
                    <div class="collapse" id="sidebarLayouts">
                        <ul class="side-nav-second-level">
                            <li>
                                <a href="layouts-horizontal.html" target="_blank">Horizontal</a>
                            </li>
                            <li>
                                <a href="layouts-detached.html" target="_blank">Detached</a>
                            </li>
                            <li>
                                <a href="layouts-full.html" target="_blank">Full View</a>
                            </li>
                            <li>
                                <a href="layouts-fullscreen.html" target="_blank">Fullscreen View</a>
                            </li>
                            <li>
                                <a href="layouts-hover.html" target="_blank">Hover Menu</a>
                            </li>
                            <li>
                                <a href="layouts-compact.html" target="_blank">Compact</a>
                            </li>
                            <li>
                                <a href="layouts-icon-view.html" target="_blank">Icon View</a>
                            </li>
                        </ul>
                    </div>
                </li> -->

                <li class="side-nav-title">Other</li>

                <li class="side-nav-item" :class="{ 'menuitem-active': route.path === '/user' }">
                    <NuxtLink to="/user" class="side-nav-link">
                        <i class="uil-user-square"></i>
                        <span> User </span>
                    </NuxtLink>
                </li>

                <!-- <li class="side-nav-item">
                    <a data-bs-toggle="collapse" href="#sidebarMultiLevel" aria-expanded="false"
                        aria-controls="sidebarMultiLevel" class="side-nav-link">
                        <i class="uil-folder-plus"></i>
                        <span> Multi Level </span>
                        <span class="menu-arrow"></span>
                    </a>
                    <div class="collapse" id="sidebarMultiLevel">
                        <ul class="side-nav-second-level">
                            <li class="side-nav-item">
                                <a data-bs-toggle="collapse" href="#sidebarSecondLevel" aria-expanded="false"
                                    aria-controls="sidebarSecondLevel">
                                    <span> Second Level </span>
                                    <span class="menu-arrow"></span>
                                </a>
                                <div class="collapse" id="sidebarSecondLevel">
                                    <ul class="side-nav-third-level">
                                        <li>
                                            <a href="javascript: void(0);">Item 1</a>
                                        </li>
                                        <li>
                                            <a href="javascript: void(0);">Item 2</a>
                                        </li>
                                    </ul>
                                </div>
                            </li>
                            <li class="side-nav-item">
                                <a data-bs-toggle="collapse" href="#sidebarThirdLevel" aria-expanded="false"
                                    aria-controls="sidebarThirdLevel">
                                    <span> Third Level </span>
                                    <span class="menu-arrow"></span>
                                </a>
                                <div class="collapse" id="sidebarThirdLevel">
                                    <ul class="side-nav-third-level">
                                        <li>
                                            <a href="javascript: void(0);">Item 1</a>
                                        </li>
                                        <li class="side-nav-item">
                                            <a data-bs-toggle="collapse" href="#sidebarFourthLevel"
                                                aria-expanded="false" aria-controls="sidebarFourthLevel">
                                                <span> Item 2 </span>
                                                <span class="menu-arrow"></span>
                                            </a>
                                            <div class="collapse" id="sidebarFourthLevel">
                                                <ul class="side-nav-forth-level">
                                                    <li>
                                                        <a href="javascript: void(0);">Item 2.1</a>
                                                    </li>
                                                    <li>
                                                        <a href="javascript: void(0);">Item 2.2</a>
                                                    </li>
                                                </ul>
                                            </div>
                                        </li>
                                    </ul>
                                </div>
                            </li>
                        </ul>
                    </div>
                </li> -->
            </ul>
            <!--- End Sidemenu -->

            <div class="clearfix"></div>
        </div>
    </div>
</template>