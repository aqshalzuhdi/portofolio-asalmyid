export const useJobApplicationStatus = () => {
    const jobApplicationStatusOptions = [
        { id: 0, text: 'Rejected (Ditolak)', color: 'bg-danger', primary: '#E11D48', textColor: '#9F1239', defaultNote: 'Application was not selected to proceed.' },
        { id: 1, text: 'Applied (Dikirim)', color: 'bg-primary', primary: '#6366F1', textColor: '#3730A3', defaultNote: 'Application submitted and logged.' },
        { id: 2, text: 'Under Review (Ditinjau manual)', color: 'bg-success', primary: '#8B5CF6', textColor: '#5B21B6', defaultNote: 'Application is currently under review by the recruitment team.' },
        { id: 3, text: 'Portfolio Visit (Ditinjau HR)', color: 'bg-info', primary: '#0284C7', textColor: '#075985', defaultNote: 'Recruiter visited portfolio link; status updated to Portfolio Review.' },
        { id: 4, text: 'Shortlisted (Seleksi)', color: 'bg-info', primary: '#0284C7', textColor: '#075985', defaultNote: 'Candidate shortlisted for the next selection stage.' },
        { id: 5, text: 'Assesment (Psikotest)', color: 'bg-warning', primary: '#0284C7', textColor: '#075985', defaultNote: 'Technical assessment or test stage assigned.' },
        { id: 6, text: 'Interview HR', color: 'bg-warning', primary: '#0284C7', textColor: '#075985', defaultNote: 'HR interview stage scheduled.' },
        { id: 7, text: 'Interview User/Technical test', color: 'bg-warning', primary: '#0284C7', textColor: '#075985', defaultNote: 'User interview stage scheduled.' },
        { id: 8, text: 'Offering', color: 'bg-success', primary: '#059669', textColor: '#065F46', defaultNote: 'Job offer extended to candidate.' },
        { id: 9, text: 'Hired (Diterima)', color: 'bg-success', primary: '#0284C7', textColor: '#075985', defaultNote: 'Candidate officially hired.' },
        { id: 10, text: 'Withdrawn (Tidak melanjutkan)', color: 'bg-secondary', primary: '#64748B', textColor: '#334155', defaultNote: 'Application withdrawn by candidate.' },
        { id: 11, text: 'On Hold (Ditunda)', color: 'bg-secondary', primary: '#64748B', textColor: '#334155', defaultNote: 'Recruitment process is temporarily on hold.' },
        { id: 12, text: 'No Response (30D+) (Tidak Ada Respon)', color: 'bg-secondary', primary: '#64748B', textColor: '#334155', defaultNote: 'No response received after 30+ days since last activity.' },
        { id: 13, text: 'Talent Pool (Cadangan Kandidat)', color: 'bg-success', primary: '#15803D', textColor: '#14532D', defaultNote: 'Candidate profile saved in company talent pool for future openings.' },
        { id: 14, text: 'Re-Opened (Dibuka Kembali)', color: 'bg-primary', primary: '#1D4ED8', textColor: '#1E3A8A', defaultNote: 'Previously inactive application re-opened by recruiter.' },
        { id: 15, text: 'Position Closed (Posisi Ditutup)', color: 'bg-secondary', primary: '#64748B', textColor: '#334155', defaultNote: 'Recruitment closed or position frozen by the company.' },
        { id: 16, text: 'Job Discovered (Career-Ops)', color: 'bg-warning', primary: '#D97706', textColor: '#92400E', defaultNote: 'Job discovered via Career-Ops; awaiting candidate review before applying.' },
        { id: 17, text: 'Skipped Pre-Apply (Dilewati)', color: 'bg-secondary', primary: '#71717A', textColor: '#3F3F46', defaultNote: 'Skipped during candidate review prior to applying.' },
    ];

    const jobApplicationStatusDefaultNote = (id) => {
        const status = jobApplicationStatusOptions.find(item => item.id == id);
        return status ? status.defaultNote : '';
    }

    const jobApplicationStatusToHtml = (id) => {
        const status = jobApplicationStatusOptions.find(item => item.id == id);
        if (!status) return `<span class="badge bg-danger rounded-pill">Status Not Available</span>`;

        const bgStyle = `background-color: ${status.primary}33; color: ${status.textColor};`;
        return `<span class="badge rounded-pill" style="${bgStyle}">${status.text}</span>`
    }

    return {
        jobApplicationStatusOptions,
        jobApplicationStatusDefaultNote,
        jobApplicationStatusToHtml
    }
}
