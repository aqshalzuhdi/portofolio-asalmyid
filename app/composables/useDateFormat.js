export const useDateFormat = () => {
    const monthYearFormat = (date, locale = 'id-ID') => {
        if(!date) return '-';

        return new Intl.DateTimeFormat(locale, {
            month: 'numeric',
            year: 'numeric',
            timeZone: 'Asia/Jakarta',
        }).format(new Date(date));
    }

    return {
        monthYearFormat
    }
}