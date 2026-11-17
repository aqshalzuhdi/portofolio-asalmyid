export const useDateFormat = () => {
    const monthYearFormat = (date, locale = 'id-ID') => {
        if (!date) return '';

        const [month, year] = date.split('/').map(Number);

        if (
            !Number.isInteger(month) ||
            !Number.isInteger(year) ||
            month < 1 ||
            month > 12 ||
            year < 1
        ) {
            return '';
        }

        const formatted = new Date(year, month - 1);

        return new Intl.DateTimeFormat('en-US', {
            month: 'short',
            year: 'numeric'
        }).format(formatted);
    }

    const fullDateTimeFormat = (date, locale = 'id-ID') => {
        if (!date) return '-';

        const parsedDate = new Date(date);

        if (isNaN(parsedDate.getTime())) {
            if (config.public.appEnv != 'production') console.log('Invalid date:', date)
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