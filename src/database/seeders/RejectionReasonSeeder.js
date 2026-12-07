Seeder.register("RejectionReasonSeeder", {
    run: function () {
        var initialReasons = [
            {
                code: "qualification_gap",
                label: "Kualifikasi & Tech Stack",
                keywords: "kualifikasi|skill|stack|tech stack|requirement|kriteria teknis|tidak memenuhi syarat",
                is_actionable: 1,
                is_active: 1,
                sort_order: 1
            },
            {
                code: "experience_level",
                label: "Tingkat Pengalaman",
                keywords: "tahun pengalaman|years of experience|senior|kurang berpengalaman|overqualified|masa kerja",
                is_actionable: 1,
                is_active: 1,
                sort_order: 2
            },
            {
                code: "salary_mismatch",
                label: "Ekspektasi Gaji",
                keywords: "gaji|salary|budget|kompensasi|benefit|rate|over budget|ekspektasi",
                is_actionable: 1,
                is_active: 1,
                sort_order: 3
            },
            {
                code: "technical_test_failed",
                label: "Hasil Tes & Interview",
                keywords: "technical test|live coding|psikotes|interview user|hasil tes|assessment|wawancara",
                is_actionable: 1,
                is_active: 1,
                sort_order: 4
            },
            {
                code: "location_onsite",
                label: "Lokasi & Sistem Kerja",
                keywords: "lokasi|domisili|onsite|wfo|relokasi|jarak|remote|hybrid|penempatan",
                is_actionable: 0,
                is_active: 1,
                sort_order: 5
            },
            {
                code: "position_closed",
                label: "Posisi Ditutup / Dibatalkan",
                keywords: "posisi ditutup|lowongan ditutup|position closed|cancelled|dibatalkan|on hold|ditunda",
                is_actionable: 0,
                is_active: 1,
                sort_order: 6
            },
            {
                code: "quota_filled",
                label: "Kuota Terpenuhi",
                keywords: "kandidat lain|more qualified|kuota terpenuhi|sudah terisi|filled|selected another",
                is_actionable: 0,
                is_active: 1,
                sort_order: 7
            },
            {
                code: "headcount_freeze",
                label: "Hiring Freeze / Efisiensi",
                keywords: "hiring freeze|efisiensi|restrukturisasi|pembekuan rekrutmen|pending internal",
                is_actionable: 0,
                is_active: 1,
                sort_order: 8
            },
            {
                code: "ghosted_expired",
                label: "Tanpa Kabar / Kedaluwarsa",
                keywords: "ghosted|tanpa kabar|tidak ada respon|no response|auto reject|expired|kadaluarsa",
                is_actionable: 0,
                is_active: 1,
                sort_order: 9
            },
            {
                code: "uncategorized",
                label: "Alasan Umum / Lainnya",
                keywords: "belum berjodoh|tidak lolos|unfortunately|regret to inform|belum dapat melanjutkan",
                is_actionable: 0,
                is_active: 1,
                sort_order: 99
            }
        ];

        var seeded = [];
        var skipped = [];

        for (var i = 0; i < initialReasons.length; i++) {
            var reason = initialReasons[i];
            var existing = read("rejection_reasons", { code: reason.code, with_trashed: 1, with: "none" });

            if (existing.status && existing.data && existing.data.length > 0) {
                skipped.push(reason.code);
                continue;
            }

            var insertRes = create("rejection_reasons", {
                data: {
                    code: reason.code,
                    label: reason.label,
                    keywords: reason.keywords,
                    is_actionable: reason.is_actionable,
                    is_active: reason.is_active,
                    sort_order: reason.sort_order
                }
            });

            if (!insertRes.status) {
                throw new Error("Failed to seed rejection reason '" + reason.code + "': " + insertRes.message);
            }
            seeded.push(reason.code);
        }

        return { table: "rejection_reasons", seeded: seeded, skipped: skipped };
    }
});
