export default defineNuxtRouteMiddleware((to, from) => {
    if (import.meta.server) return;

    // 1. Ambil parameter dari URL tujuan atau sebelumnya
    let identity = to.query.i || from.query.i;

    // 2. Jika tidak ada di URL, coba ambil dari localStorage (data lama)
    if (!identity) {
        identity = localStorage.getItem('job_identity');
    }

    if (identity) {
        // 3. Simpan ke localStorage agar permanen tanpa batas waktu
        localStorage.setItem('job_identity', identity);

        // Eksekusi fungsi async di background agar TIDAK memblokir UI saat pindah halaman
        (async () => {
            // Ambil IP (cek cache lokal dulu agar tidak buang-buang request)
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

            const pathName = (to.path === '/') ? '/index' : to.path;

            const config = useRuntimeConfig();
            const payload = {
                action: 'hr_view',
                data: {
                    job_identity: identity,
                    activity_type: 'PAGE_VIEW',
                    path: pathName,
                    ip_address: ipAddress,
                    user_agent: navigator.userAgent
                }
            };

            fetch(config.public.apiBase + "/job-application/activity", {
                method: 'POST',
                headers: {'Content-Type': 'application/json'},
                body: JSON.stringify(payload)
            }).catch((err) => {
                console.log(err)
            });
        })();
    }
});