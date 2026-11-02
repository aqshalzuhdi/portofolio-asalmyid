export const useDateFormat = () => {
    const monthYearFormat = (date, locale = 'id-ID') => {
        if (!date) return '-';

        return new Intl.DateTimeFormat(locale, {
            month: 'numeric',
            year: 'numeric',
            timeZone: 'Asia/Jakarta',
        }).format(new Date(date));
    }

    const fullDateTimeFormat = (date, locale = 'id-ID') => {
        if (!date) return '-';

        const parsedDate = new Date(date);

        if (isNaN(parsedDate.getTime())) {
            if(config.public.appEnv != 'production') console.log('Invalid date:', date)
            return '-';
        }

        const parts = new Intl.DateTimeFormat(locale, {
            day: 'numeric',
            month: 'short',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            hourCycle: 'h23',
            timeZone: 'Asia/Jakarta',
        }).formatToParts(parsedDate);

        const get = (type) => parts.find(p => p.type === type)?.value;

        return `${get('day')}-${get('month')}-${get('year')} ${get('hour')}:${get('minute')}`;
    }

    return {
        monthYearFormat,
        fullDateTimeFormat,
    }
}