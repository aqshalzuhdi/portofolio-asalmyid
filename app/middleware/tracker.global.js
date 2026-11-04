export default defineNuxtRouteMiddleware((to, from) => {
    if (import.meta.server) return;

    const config = useRuntimeConfig();
    
    // 1. Ambil parameter identity dan amankan ke variabel
    let identity = to.query.i || from.query.i || localStorage.getItem('job_identity') || '';
    if (identity) localStorage.setItem('job_identity', identity);

    const pathName = (to.path === '/') ? '/index' : to.path;

    // 2. Bungkus SEMUA proses dalam SATU fungsi async
    const processTracking = async () => {
        // Ambil IP
        let ipAddress = localStorage.getItem('visitor_ip');
        if (!ipAddress) {
            try {
                const res = await fetch('https://api.ipify.org?format=json');
                const data = await res.json();
                ipAddress = data.ip;
                localStorage.setItem('visitor_ip', ipAddress);
            } catch (e) {
                ipAddress = 'unknown_ip';
            }
        }

        // Buat payload SETELAH ipAddress dipastikan nilainya ada
        let payload = {
            action: 'hr_view',
            data: {
                job_identity: identity,
                activity_type: 'PAGE_VIEW',
                path: pathName,
                ip_address: ipAddress, // Sekarang variabel ini terbaca
                user_agent: navigator.userAgent
            }
        };

        // 3. Kirim data
        try {
            await fetch(config.public.apiBase + "/job-application/activity", {
                method: 'POST',
                headers: {'Content-Type': 'application/json'},
                body: JSON.stringify(payload)
            });
        } catch (err) {
            console.log("Tracking error:", err);
        }
    };

    // Jalankan fungsinya (fire and forget, tidak memblokir navigasi halaman)
    processTracking();
});