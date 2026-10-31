<template>
    <main>
        <Sidebar />
        <div class="main-content">
            <Navbar />
            <!-- Konten dari folder pages akan masuk ke sini -->
            <slot />
        </div>
    </main>
</template>