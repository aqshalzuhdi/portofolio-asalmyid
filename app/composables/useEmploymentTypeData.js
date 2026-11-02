export const useEmploymentTypeData = () => {
    const employmentTypeOptions = [
        { id: 'Full-time', text: 'Full-time (Penuh Waktu)' },
        { id: 'Part-time', text: 'Part-time (Paruh waktu)' },
        { id: 'Contract', text: 'Contract (Kontrak)' },
        { id: 'Freelance', text: 'Freelance (Pekerja Lepas)' },
        { id: 'Internship', text: 'Internship (Magang)' },
        { id: 'Apprenticeship', text: 'Apprenticeship (Program pemagangan)' },
        { id: 'Temporary', text: 'Temporary (Pekerjaan sementara)' },
        { id: 'Casual', text: 'Casual (Pekerjaan berdasarkan kebutuhan)' },
        { id: 'Self-employed', text: 'Self-employed (Bekerja mandiri)' },
        { id: 'Seasonal', text: 'Seasonal (Pekerjaan musiman)' },
        { id: 'Volunteer', text: 'Volunteer (Sukarelawan)' },
    ];

    return {
        employmentTypeOptions
    }
}