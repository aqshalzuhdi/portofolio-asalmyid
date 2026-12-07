export const useJobApplicationStatus = () => {
    const jobApplicationStatusOptions = [
        { id: 0, text: 'Rejected (Ditolak)', color: 'bg-danger' }, //bg-danger
        { id: 1, text: 'Applied (Dikirim)', color: 'bg-primary' }, // bg-primary
        { id: 2, text: 'Under Review (Ditinjau manual)', color: 'bg-success' }, // bg-success
        { id: 3, text: 'Portfolio Review (Ditinjau HR)', color: 'bg-info' }, // bg-info
        { id: 4, text: 'Shortlisted (Seleksi)', color: 'bg-info' }, // bg-info
        { id: 5, text: 'Assesment (Psikotest)', color: 'bg-warning' }, // bg-warning
        { id: 6, text: 'Interview HR', color: 'bg-warning' }, // bg-warning
        { id: 7, text: 'Interview User/Technical test', color: 'bg-warning' }, // bg-warning
        { id: 8, text: 'Offering', color: 'bg-success' }, // bg-success
        { id: 9, text: 'Hired (Diterima)', color: 'bg-success' }, // bg-success
        { id: 10, text: 'Withdrawn (Tidak melanjutkan)', color: 'bg-secondary' }, // bg-secondary
        { id: 11, text: 'On Hold (Ditunda)', color: 'bg-secondary' }, // bg-secondary
        { id: 12, text: 'Ghosted / No Response (30D+)', color: 'bg-secondary' },
        { id: 13, text: 'Talent Pool', color: 'bg-info' },
        { id: 14, text: 'Re-Opened (Diproses Ulang)', color: 'bg-primary' },
        { id: 15, text: 'Position Closed (Posisi Ditutup)', color: 'bg-secondary' },
    ];

    const jobApplicationStatusToHtml = (id) => {
        const status = jobApplicationStatusOptions.find(item => item.id == id);
        if(!status) return `<span class="badge bg-danger rounded-pill">Status Not Available</span>`;

        return `<span class="badge ${status.color} rounded-pill">${status.text}</span>`
    }

    return {
        jobApplicationStatusOptions,
        jobApplicationStatusToHtml
    }
}